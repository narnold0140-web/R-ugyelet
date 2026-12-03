class_name RpDread
extends RefCounted
## Feszültség (dread) tiszta, seedelt logikája – UI és hang nélkül.
## Adat: data/rp/dread.json (források, enyhítők az áraikkal, csendes anomáliák, hangjel-feliratok).
## A hívó (fő ágens) a visszaadott szótárak alapján állítja a Duty-t, a hangot és a feliratot;
## ez az osztály maga semmit nem módosít a játékállapotban, csak a saját seedelt RNG-jét és
## éjszakai számlálóit.

const DATA_PATH := "res://data/rp/dread.json"

var data: Dictionary = {}
var rng := RandomNumberGenerator.new()
var active_anomaly := ""     ## az éppen „élő” jel; amíg nincs lezárva, nem jön új
var last_anomaly := ""       ## az előző jel: ugyanaz kétszer egymás után soha
var uses: Dictionary = {}    ## enyhítő id -> hányszor használták ezen az éjszakán

var _relievers: Dictionary = {}
var _sources: Dictionary = {}


func _init(seed_value: int = 0, source_data: Dictionary = {}) -> void:
	data = source_data if not source_data.is_empty() else load_data()
	rng.seed = seed_value
	for r in data.get("relievers", []):
		_relievers[String(r.id)] = r
	for s in data.get("sources", []):
		_sources[String(s.id)] = s


static func load_data(path := DATA_PATH) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Nem olvasható: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


func dread_max() -> int:
	return int(data.get("dread_max", 10))


## Új éjszaka: az enyhítők éjszakai számlálója és az élő jel nullázódik (az RNG folytatódik).
func start_night() -> void:
	uses = {}
	active_anomaly = ""


# --- Források (+) ---------------------------------------------------------------

## Egy forrás hatása. Visszaad: {ok, id, dread_before, dread_after, dread_delta, cue, subtitle, label}.
func apply_source(id: String, dread: int) -> Dictionary:
	if not _sources.has(id):
		return {"ok": false, "id": id, "reason": "Ismeretlen forrás: " + id}
	var s: Dictionary = _sources[id]
	var res := _dread_change(dread, int(s.delta))
	res.merge({"ok": true, "id": id, "label": String(s.get("label", ""))})
	_attach_cue(res, String(s.get("cue", "")))
	return res


# --- Enyhítők (−) ---------------------------------------------------------------

## Egy enyhítő alkalmazása. ctx (mind opcionális):
##   dread:int, night:int, cigs:int, kovacs_at_booth:bool, kovacs_trust:int, heater_on:bool,
##   hasonmas_near:bool, flags:Dictionary (radio_on, light_on)
## Visszaad: {ok, id, reason, dread_before, dread_after, dread_delta, cigs_delta,
##   kovacs_takes_booth, meters:{}, flags:{}, masks:[], cue, subtitle, cost_text, extra:{}}
## ok=false esetén semmi nem változik (a reason a játékosnak szóló magyar szöveg).
func apply_reliever(id: String, ctx: Dictionary = {}) -> Dictionary:
	if not _relievers.has(id):
		return _fail(id, "Ismeretlen enyhítő: " + id, ctx)
	var r: Dictionary = _relievers[id]
	var why := _blocked_reason(r, ctx)
	if why != "":
		return _fail(id, why, ctx)
	var relief := int(r.relief)
	var cue := String(r.get("cue", ""))
	var extra := {}
	match String(r.get("special", "")):
		"kolyok":
			if ctx.get("hasonmas_near", false):
				relief = 0
				cue = String(r.refuses.cue)
				extra["refused"] = true
				extra["source"] = String(r.refuses.source)
		"kettes":
			var k: Dictionary = r.kettes
			var kettes := int(ctx.get("night", 1)) >= int(k.from_night) and rng.randf() < float(k.chance)
			extra["answered_by"] = "kettes" if kettes else "erika"
			if kettes:
				relief = int(k.relief)
				cue = String(k.cue)
		"bizalom":
			extra["story_tier"] = _trust_tier(r, int(ctx.get("kovacs_trust", 0)))
	var cost: Dictionary = r.get("cost", {})
	var res := _dread_change(int(ctx.get("dread", 0)), -relief)
	if extra.has("source"):  # a kölyök nem jön: maga a jel is feszültség
		res = _dread_change(int(ctx.get("dread", 0)), int(_sources[extra.source].delta))
	res.merge({
		"ok": true, "id": id, "reason": "",
		"cigs_delta": -int(cost.get("cigs", 0)),
		"kovacs_takes_booth": bool(cost.get("kovacs_takes_booth", false)),
		"meters": _int_dict(cost.get("meters", {})),
		"flags": (cost.get("flags", {}) as Dictionary).duplicate(),
		"masks": (cost.get("masks", []) as Array).duplicate(),
		"cost_text": String(r.get("cost_text", "")),
		"extra": extra,
	})
	_attach_cue(res, cue)
	uses[id] = int(uses.get(id, 0)) + 1
	return res


## Elérhető-e most az enyhítő (UI-hoz: szürke gomb + indoklás). "" = elérhető.
func reliever_blocked_reason(id: String, ctx: Dictionary = {}) -> String:
	if not _relievers.has(id):
		return "Ismeretlen enyhítő: " + id
	return _blocked_reason(_relievers[id], ctx)


func reliever_ids() -> Array:
	return _relievers.keys()


func _blocked_reason(r: Dictionary, ctx: Dictionary) -> String:
	var fails: Dictionary = r.get("fail_text", {})
	if int(ctx.get("night", 99)) < int(r.get("unlock_night", 1)):
		return "Ez ma éjjel még nem elérhető."
	var limit := int(r.get("per_night_max", 0))
	if limit > 0 and int(uses.get(String(r.id), 0)) >= limit:
		return "Ma éjjel ebből már elég volt."
	var req: Dictionary = r.get("requires", {})
	if req.has("cigs_min") and int(ctx.get("cigs", 0)) < int(req.cigs_min):
		return String(fails.get("cigs_min", "Nem lehet."))
	if req.get("kovacs_away", false) and ctx.get("kovacs_at_booth", false):
		return String(fails.get("kovacs_away", "Nem lehet."))
	if req.get("heater_on", false) and not ctx.get("heater_on", false):
		return String(fails.get("heater_on", "Nem lehet."))
	if req.has("flag_off") and (ctx.get("flags", {}) as Dictionary).get(String(req.flag_off), false):
		return String(fails.get("flag_off", "Nem lehet."))
	return ""


func _trust_tier(r: Dictionary, trust: int) -> int:
	var tier := 0
	for t in r.get("trust_tiers", []):
		if trust >= int(t):
			tier += 1
	return tier


func _fail(id: String, reason: String, ctx: Dictionary) -> Dictionary:
	var res := _dread_change(int(ctx.get("dread", 0)), 0)
	res.merge({"ok": false, "id": id, "reason": reason, "cigs_delta": 0, "kovacs_takes_booth": false,
		"meters": {}, "flags": {}, "masks": [], "cue": "", "subtitle": "", "cost_text": "", "extra": {}})
	return res


func _dread_change(before: int, delta: int) -> Dictionary:
	var b := clampi(before, 0, dread_max())
	var a := clampi(b + delta, 0, dread_max())
	return {"dread_before": b, "dread_after": a, "dread_delta": a - b}


func _int_dict(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d:
		out[k] = int(d[k])
	return out


# --- A rekedtek csendes jelei ---------------------------------------------------

## Az adott állapotban megjelenhető jelek (a feltételek: min_dread, min_kod, min_night).
func eligible_anomalies(dread: int, kod: int, night: int = 99) -> Array:
	return (data.get("anomalies", []) as Array).filter(func(a):
		return dread >= int(a.min_dread) and kod >= int(a.min_kod) and night >= int(a.get("min_night", 1)))


## Egy lehetőség (eseményváltás, helyszínváltás) egy csendes jelre.
## Üres szótár, ha most nincs jel: már él egy, nincs jogosult, vagy a seedelt dobás nem hozta.
## Egyébként: {id, text, cue, subtitle, audible, location, intensity}. Ugyanaz soha nem jön
## kétszer egymás után. A jel nem jelentésköteles és soha nem okoz fegyelmit.
func next_anomaly(dread: int, kod: int, night: int = 99) -> Dictionary:
	if active_anomaly != "":
		return {}
	var pool := eligible_anomalies(dread, kod, night).filter(func(a): return String(a.id) != last_anomaly)
	if pool.is_empty() or rng.randf() >= anomaly_chance(dread):
		return {}
	var a: Dictionary = _weighted_pick(pool)
	active_anomaly = String(a.id)
	last_anomaly = active_anomaly
	var res := {"id": active_anomaly, "text": String(a.text), "audible": String(a.get("audible", "normal")),
		"location": String(a.get("location", "")), "intensity": String(a.get("intensity", "csendes"))}
	_attach_cue(res, String(a.cue))
	return res


## A játékos látta / a jelenet továbblépett: jöhet a következő jel.
func clear_anomaly() -> void:
	active_anomaly = ""


func anomaly_chance(dread: int) -> float:
	var c: Dictionary = data.get("anomaly_chance", {})
	var steps := dread - int(c.get("from_dread", 3)) + 1
	return clampf(steps * float(c.get("per_step", 0.08)), 0.0, float(c.get("max", 0.6)))


func _weighted_pick(pool: Array) -> Dictionary:
	var total := 0.0
	for a in pool:
		total += float(a.get("weight", 1))
	var roll := rng.randf() * total
	for a in pool:
		roll -= float(a.get("weight", 1))
		if roll < 0.0:
			return a
	return pool[-1]


# --- Hang: felirat és mélyáteresztő ---------------------------------------------

## Minden hangjel felirata (akadálymentesség). Ismeretlen jelnél üres.
func subtitle_for(cue_id: String) -> String:
	var c: Variant = (data.get("cues", {}) as Dictionary).get(cue_id)
	return String(c.subtitle) if c is Dictionary else ""


## Elnyomja-e a rádió (vagy más maszk) ezt a hangjelet. Elnyomott jelnél a felirat sem jelenik meg,
## mert a játékos sem hallja; a látható jel (pl. a tea) ettől még ott van.
func cue_masked(cue_id: String, masks: Array) -> bool:
	var c: Variant = (data.get("cues", {}) as Dictionary).get(cue_id)
	return c is Dictionary and String(c.get("audible", "normal")) in masks


func cue_ids() -> Array:
	return (data.get("cues", {}) as Dictionary).keys().filter(func(k): return not String(k).begins_with("_"))


## A környezeti hang mélyáteresztő vágása a Köd sűrűségéből (0..1): 12 kHz → 3 kHz, logaritmikusan
## (fülre egyenletes tompulás). Bekötés: AudioEffectLowPassFilter.cutoff_hz az Ambience buszon.
func lowpass_cutoff_hz(fog_density: float) -> float:
	var lp: Dictionary = data.get("lowpass", {})
	var hi := float(lp.get("max_hz", 12000))
	var lo := float(lp.get("min_hz", 3000))
	return hi * pow(lo / hi, clampf(fog_density, 0.0, 1.0))


func _attach_cue(res: Dictionary, cue: String) -> void:
	res["cue"] = cue
	res["subtitle"] = subtitle_for(cue) if cue != "" else ""


# --- Mentés ---------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {"rng_state": str(rng.state), "active": active_anomaly, "last": last_anomaly, "uses": uses}


func from_dict(d: Dictionary) -> void:
	if d.has("rng_state"):
		rng.state = String(d.rng_state).to_int()
	active_anomaly = String(d.get("active", ""))
	last_anomaly = String(d.get("last", ""))
	uses = {}
	for k in d.get("uses", {}):
		uses[k] = int(d.uses[k])
