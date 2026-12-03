extends Node
## Rautópálya mozgásnyelve: „papír és köd” (lásd docs/MOTION.md).
## Autoloadnak készült (név: Motion), de minden függvénye statikus, így preload-dal is használható:
##   const M := preload("res://scripts/rp/motion.gd")
## Szándékosan nincs class_name: ütközne a „Motion” autoload nevével.
##
## Három mozgásfajta, soha nem keverve:
##   GÉP    – léptet, valódi ütemben (írógép, telex, tárcsa): MECH, TYPE_*, TELEX_*.
##   EMBER  – sodródik, alacsony, szabálytalan zajjal: human_drift(), tremor_offset().
##   KÖD    – fiókszerűen csúszik, megáll, pihen: DRAWER, EASE_DRAWER, SPRING_FOG.
## Nincs rugózó vagy visszapattanó ív: a rugó kritikusan csillapított, a görbék nem lőnek túl.

signal skip_requested
signal reduced_changed(on: bool)

# --- Időtartamok (másodperc) ---------------------------------------------------------------
const SETTLE := 0.40            ## kötelező teljes mozdulatlanság minden fontos tett után
const AIM := 0.675              ## a pecsét árnyékának közeledése; az ütés ennyinél történik
const DROP := 1.0 / 24.0        ## az ütés egyetlen képkockás lökése (24 fps-es filmkocka)
const DROP_PX := 3.0            ## a lökés mértéke pixelben (a papír lefelé ugrik, majd vissza)
const MECH := 0.150             ## gépi lépés: telex 50 baud = 7,5 bit/karakter = 150 ms
const DRAWER := 2.4             ## egy ködréteg egy fiók-csúszása (teljes út)
const DRAWER_REST_MIN := 4.0    ## pihenő két csúszás között (véletlen, seedből)
const DRAWER_REST_MAX := 9.0
const PAPER_SLIDE := 0.55       ## irat csúszása a pulton (súrlódással lassul)
const PAPER_DROP := 0.32        ## reggeli lap esése a pultra (tompa koppanás a végén)
const PAGE_TURN := 0.70         ## naplólap fordulása (éjszakaváltás)
const DOOR := 0.85              ## ajtónyitás, a következő helyiség fénye beömlik
const BREATH_FADE := 1.2        ## lehelet-pára a képernyő szélén helyszínváltáskor

# --- Gépek ------------------------------------------------------------------------------------
const TELEX_CHAR := MECH        ## telex: karakterenként pontosan ennyi, léptetve, jitter nélkül
const TELEX_LINE_FEED := 2 * MECH
const TYPE_CHAR := 0.075        ## írógép-leütés átlaga (ember üti, gép lépteti)
const TYPE_JITTER := 0.030      ## leütésenkénti szórás (determinisztikus, seedből)
const TYPE_SPACE := 0.11        ## szóköz: a kéz picit tovább áll
const TYPE_CR := 0.38           ## kocsi-vissza a sor végén
const TYPE_CR_JUMP_PX := 2.0    ## a sor végi apró ugrás

# --- Ember ------------------------------------------------------------------------------------
const TREMOR_HZ_A := 8.7        ## élettani kézremegés két komponense
const TREMOR_HZ_B := 10.3
const TREMOR_MAX_PX := 1.6      ## maximális kitérés teljes dread mellett (csak látvány!)
const DOUBLE_ECHO := 0.220      ## a hasonmás tükörképének késése
const DOUBLE_SWAY_HZ := 0.25    ## a hasonmás tökéletes szinuszos ringása
const SHOT_FLASH_FRAMES := 1    ## lövés: egyetlen villanó képkocka …
const SHOT_SILENCE := 3.0       ## … kemény vágás, utána ennyi csend

# --- Görbék: cubic-bezier (x1, y1, x2, y2), mint a CSS-ben. Egyik sem lő túl (y ∈ [0,1]). ---
const EASE_AIM := Vector4(0.55, 0.0, 0.85, 0.35)     ## gyorsuló közeledés, a végén nincs fékezés
const EASE_DROP := Vector4(0.0, 0.0, 1.0, 1.0)       ## lineáris (1 kocka, nincs mit simítani)
const EASE_DRAWER := Vector4(0.25, 0.05, 0.10, 1.0)  ## fiók: lendül, súrlódással megáll, nem pattan
const EASE_PAPER := Vector4(0.20, 0.0, 0.0, 1.0)     ## súrlódásos megállás
const EASE_SETTLE := Vector4(0.0, 0.0, 0.0, 1.0)     ## (a SETTLE alatt semmi nem mozog, ez a ráállás)

# --- Rugók: kritikusan csillapított, omega = sajátkörfrekvencia (1/s). ----------------------
## settle_time ≈ 6.64 / omega (99%-ig). A papír gyorsan ül el, a Köd lomhán.
const SPRING_PAPER := 14.0      ## ~0,47 s alatt ül be
const SPRING_FOG := 1.6         ## ~4,1 s alatt ül be
const SPRING_HAND := 7.0        ## Szabó keze: lassan, a súlya szerint (~0,95 s)

# --- Csökkentett mozgás ---------------------------------------------------------------------
const REDUCED_FOG_SCALE := 0.35 ## a Köd-rétegek lassabbak

var reduced := false: set = set_reduced


func set_reduced(on: bool) -> void:
	if reduced == on:
		return
	reduced = on
	reduced_changed.emit(on)


## Egy érintés: minden futó, megkötött animáció a végállapotára ugrik.
func request_skip() -> void:
	skip_requested.emit()


## A tween átugorhatóvá tétele: skip-re azonnal a végállapotba lép (nem szakad félbe).
func bind_skip(tween: Tween) -> Tween:
	var finish := func() -> void:
		if tween.is_valid() and tween.is_running():
			tween.custom_step(1.0e6)
	skip_requested.connect(finish, CONNECT_ONE_SHOT)
	tween.finished.connect(func() -> void:
		if skip_requested.is_connected(finish):
			skip_requested.disconnect(finish))
	return tween


## A Köd sebesség-szorzója (csökkentett mozgásnál lassabb, sosem áll meg teljesen).
func fog_speed_scale() -> float:
	return REDUCED_FOG_SCALE if reduced else 1.0


## Pecsét-idővonal a jelenlegi beállítással (csökkentett mozgásnál a pecsét azonnal megjelenik).
func stamp_timeline() -> Dictionary:
	return stamp_timeline_for(reduced)


# =============================================================================================
# Statikus segédek
# =============================================================================================

## Kritikusan csillapított rugó egy lépése, zárt alakban: képkocka-sebességtől független
## (két 8 ms-os lépés ugyanoda visz, mint egy 16 ms-os). Visszaad: Vector2(pozíció, sebesség).
static func spring_step(x: float, v: float, target: float, omega: float, dt: float) -> Vector2:
	if dt <= 0.0:
		return Vector2(x, v)
	var y := x - target
	var e := exp(-omega * dt)
	var j := v + omega * y
	return Vector2(target + (y + j * dt) * e, (v - omega * j * dt) * e)


## Ugyanez 2D-ben (pl. irat a pulton). Visszaad: [pozíció: Vector2, sebesség: Vector2].
static func spring_step_v2(x: Vector2, v: Vector2, target: Vector2, omega: float, dt: float) -> Array:
	var sx := spring_step(x.x, v.x, target.x, omega, dt)
	var sy := spring_step(x.y, v.y, target.y, omega, dt)
	return [Vector2(sx.x, sy.x), Vector2(sx.y, sy.y)]


## A beülési időből (99%) számolt omega.
static func omega_for_settle(seconds: float) -> float:
	return 6.64 / maxf(seconds, 0.001)


## Cubic-bezier görbe kiértékelése t ∈ [0,1]-re (Newton + felezés, mint a böngészők).
static func bezier_ease(t: float, curve: Vector4) -> float:
	t = clampf(t, 0.0, 1.0)
	if t == 0.0 or t == 1.0:
		return t
	var s := t
	for i in 8:
		var dx := _bez(s, curve.x, curve.z) - t
		if absf(dx) < 1e-5:
			return _bez(s, curve.y, curve.w)
		var d := _bez_d(s, curve.x, curve.z)
		if absf(d) < 1e-6:
			break
		s -= dx / d
	var lo := 0.0
	var hi := 1.0
	s = t
	for i in 24:
		var x := _bez(s, curve.x, curve.z)
		if absf(x - t) < 1e-5:
			break
		if x < t:
			lo = s
		else:
			hi = s
		s = (lo + hi) * 0.5
	return _bez(s, curve.y, curve.w)


static func _bez(s: float, p1: float, p2: float) -> float:
	var u := 1.0 - s
	return 3.0 * u * u * s * p1 + 3.0 * u * s * s * p2 + s * s * s


static func _bez_d(s: float, p1: float, p2: float) -> float:
	var u := 1.0 - s
	return 3.0 * u * u * p1 + 6.0 * u * s * (p2 - p1) + 3.0 * s * s * (1.0 - p2)


## Tween-be köthető forma: tween.tween_method(func(t): node.x = lerp(a, b, Motion.eased(t, Motion.EASE_DRAWER)), 0.0, 1.0, Motion.DRAWER)
static func eased(t: float, curve: Vector4) -> float:
	return bezier_ease(t, curve)


# --- Pecsét ------------------------------------------------------------------------------------

## A pecsét-sorozat időpontjai (másodperc a mozdulat kezdetétől).
## aim: árnyék közeledik és élesedik; impact: ütés (hang, 1 kockás lökés, tinta megjelenik);
## settle_end: eddig semmi nem mozdulhat; done: a vezérlés visszaadható.
static func stamp_timeline_for(reduced_motion: bool) -> Dictionary:
	if reduced_motion:
		return {"aim": 0.0, "impact": 0.0, "drop_end": 0.0, "settle_end": SETTLE, "done": SETTLE}
	var impact := AIM
	return {"aim": AIM, "impact": impact, "drop_end": impact + DROP,
		"settle_end": impact + DROP + SETTLE, "done": impact + DROP + SETTLE}


## A pecsét állapota t időpontban: az árnyék méretét/élességét és a lökést adja a jelenetnek.
## shadow: 0 = nincs árnyék, 1 = teljes; blur: 1 = nagyon elmosott, 0 = éles (ütéskor);
## scale: az árnyék mérete (közelről kisebb, élesebb); shove: a papír lökése pixelben; inked: látszik-e a lenyomat.
static func stamp_state(t: float, reduced_motion: bool = false) -> Dictionary:
	var tl := stamp_timeline_for(reduced_motion)
	if reduced_motion or t >= float(tl.impact):
		var shove := DROP_PX if (not reduced_motion and t < float(tl.drop_end)) else 0.0
		return {"phase": "impact" if shove > 0.0 else "settle", "shadow": 0.0, "blur": 0.0,
			"scale": 1.0, "shove": shove, "inked": true, "input_locked": t < float(tl.done)}
	var k := bezier_ease(t / AIM, EASE_AIM)
	return {"phase": "aim", "shadow": lerpf(0.15, 0.85, k), "blur": 1.0 - k,
		"scale": lerpf(1.35, 1.0, k), "shove": 0.0, "inked": false, "input_locked": true}


## Egy lenyomat adatként (menthető, determinisztikus): ugyanabból a seedből mindig ugyanaz.
## pos: a papír UV-jében (0..1); a szög pár fokkal ferde, a nyomás és a billenés véletlen.
static func make_stamp(pos: Vector2, seed_value: int, atlas_cell: int = 0, size_uv: float = 0.28) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return {
		"pos": [pos.x, pos.y],
		"angle": deg_to_rad(rng.randf_range(-6.0, 6.0)),
		"pressure": rng.randf_range(0.55, 1.0),
		"tilt": rng.randf_range(-PI, PI),
		"size": size_uv * rng.randf_range(0.97, 1.03),
		"seed": seed_value,
		"cell": clampi(atlas_cell, 0, 3),
	}


## Pecsét-adat → az rp_ink.gdshader egy lenyomat-slotjának két uniformja.
## Visszaad: [stamp_N: Vector4(u, v, szög, méret), stamp_N_ink: Vector4(nyomás, seed01, billenés, cella)].
static func stamp_uniforms(stamp: Dictionary) -> Array:
	var p: Array = stamp.get("pos", [0.5, 0.5])
	var seed01 := float(int(stamp.get("seed", 0)) % 9973) / 9973.0
	return [
		Vector4(float(p[0]), float(p[1]), float(stamp.get("angle", 0.0)), float(stamp.get("size", 0.28))),
		Vector4(float(stamp.get("pressure", 0.8)), seed01, float(stamp.get("tilt", 0.0)), float(stamp.get("cell", 0))),
	]


## Legfeljebb 4 lenyomat feltöltése egy rp_ink anyagba (a legújabb 4 marad).
static func apply_stamps(mat: ShaderMaterial, stamps: Array) -> void:
	var recent := stamps.slice(maxi(0, stamps.size() - 4))
	mat.set_shader_parameter("stamp_count", recent.size())
	for i in recent.size():
		var u := stamp_uniforms(recent[i])
		mat.set_shader_parameter("stamp_%d" % i, u[0])
		mat.set_shader_parameter("stamp_%d_ink" % i, u[1])


# --- Gépek -------------------------------------------------------------------------------------

## Írógép: leütésenkénti várakozás (determinisztikus). A sorvégi '\n' a kocsi-vissza.
static func type_delays(text: String, seed_value: int = 1) -> PackedFloat32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var out := PackedFloat32Array()
	for ch in text:
		match ch:
			"\n":
				out.append(TYPE_CR)
			" ":
				out.append(TYPE_SPACE + rng.randf_range(-TYPE_JITTER, TYPE_JITTER) * 0.5)
			_:
				out.append(maxf(0.03, TYPE_CHAR + rng.randf_range(-TYPE_JITTER, TYPE_JITTER)))
	return out


## Telex: valódi 50 baud, karakterenként 150 ms, sorváltás 2 lépés. Nincs jitter: gép.
static func telex_delays(text: String) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for ch in text:
		out.append(TELEX_LINE_FEED if ch == "\n" else TELEX_CHAR)
	return out


## Gépi léptetés: t időpontban hány lépés történt meg (egész, nincs köztes állapot).
static func mech_steps(t: float, step: float = MECH) -> int:
	return int(floor(maxf(t, 0.0) / step + 1e-6))


# --- Ember -------------------------------------------------------------------------------------

## Szabó kezének remegése (csak a rajzolt kéz! az érintési pontok nem mozdulnak).
## dread01: 0..1. Két élettani frekvencia lassú amplitúdó-ingadozással. Csökkentett mozgásnál 0.
static func tremor_offset(t: float, dread01: float, reduced_motion: bool = false) -> Vector2:
	if reduced_motion or dread01 <= 0.0:
		return Vector2.ZERO
	var amp := TREMOR_MAX_PX * clampf(dread01, 0.0, 1.0)
	var swell := 0.75 + 0.25 * sin(TAU * 0.31 * t) * sin(TAU * 0.17 * t + 1.3)
	var a := TAU * TREMOR_HZ_A * t
	var b := TAU * TREMOR_HZ_B * t
	return Vector2(sin(a) * 0.6 + sin(b + 0.9) * 0.4, sin(a + 2.1) * 0.35 + sin(b) * 0.5) * amp * swell


## Emberi sodródás: alacsony, szabálytalan (nem periodikus) zaj, egységnyi amplitúdóval.
## Három összemérhetetlen frekvencia összege: soha nem ismétlődik láthatóan.
static func human_drift(t: float, seed_value: int = 0) -> Vector2:
	var p := float(seed_value % 1000) * 0.6180339
	var x := sin(t * 0.37 + p) * 0.5 + sin(t * 0.61 + p * 2.0) * 0.3 + sin(t * 1.13 + p * 3.0) * 0.2
	var y := sin(t * 0.29 + p * 1.7) * 0.5 + sin(t * 0.83 + p * 0.4) * 0.3 + sin(t * 1.41 + p) * 0.2
	return Vector2(x, y)


## A hasonmás ringása: tökéletes szinusz (túl gondos utánzás). A tükörkép ezt DOUBLE_ECHO-val később kapja.
static func double_sway(t: float) -> float:
	return sin(TAU * DOUBLE_SWAY_HZ * t)


# --- Köd ---------------------------------------------------------------------------------------

## Egy ködréteg fiók-menetrendje: [csúszás kezdete, vége] párok a seedből, pihenőkkel.
## Determinisztikus, így a Köd ugyanazon a seeden ugyanúgy viselkedik (teszt és mentés).
static func drawer_schedule(seed_value: int, count: int, reduced_motion: bool = false) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var slow := 1.0 / REDUCED_FOG_SCALE if reduced_motion else 1.0
	var t := rng.randf_range(0.0, DRAWER_REST_MAX)
	var out := []
	for i in count:
		var dur := DRAWER * slow
		out.append(Vector2(t, t + dur))
		t += dur + rng.randf_range(DRAWER_REST_MIN, DRAWER_REST_MAX) * slow
	return out


## A réteg eltolása (0..1 egy csúszáson belül) t időpontban a menetrend szerint.
## Csúszások között áll (pihen); a csúszás EASE_DRAWER szerint lendül és megáll.
static func drawer_progress(t: float, schedule: Array) -> float:
	var done := 0.0
	for seg in schedule:
		var s: Vector2 = seg
		if t >= s.y:
			done += 1.0
		elif t > s.x:
			return done + bezier_ease((t - s.x) / (s.y - s.x), EASE_DRAWER)
		else:
			break
	return done
