extends Control
class_name BoothEnv
## A fülke: AI-festett belső tér (art/env/interior.png – az ablaktáblák és a
## középső nyílás átlátszó). Mögötte a külvilág és a látogató. A nyílásban
## csúszó üvegtábla: a látogató érkezésekor félrehúzódik.

signal prop_tapped(name: String)
signal window_dragged(pos: Vector2)
signal window_released

const W := 1280.0
const H := 720.0

var window_rect := Rect2(292, 52, 939, 377)
var opening := Rect2(566, 52, 532, 378)
var env_cfg := {}

var window_view: Control
var fog_mat: ShaderMaterial
var visitor_root: Node2D
var breath_layer: Node2D     ## pára az üvegen: a csúszó táblán ül
var air_layer: Node2D
var sash: Control
var glass_mat: ShaderMaterial
var scars: Node2D           ## repedés, tenyérnyomok – az üvegen
var light_cone: Node2D
var props: Node2D
var cat: Cat

var guilt_level := 0
var isolated_level := 0
var heater_lit := true
var heater_tex: TextureRect
var lamp_flicker := 1.0
var flashlight_pos: Variant = null
var sash_open := false

var _t := 0.0
var _drag_in_window := false

var radio_glow := false        ## meghallgatatlan hír a rádióban
var envelope_visible := false:  ## anyád levelei a borítékban
	set(v):
		envelope_visible = v
		if envelope_tex:
			envelope_tex.visible = v
var envelope_tex: TextureRect
var _radio_pulse := 0.0
var dark_overlay: ColorRect
var blackout: ColorRect          ## folytatáskor: a fülke sötétből „gyullad fel” (light_up)
var heater_k := 1.0              ## a kályha fényének szorzója (0 = még nem ég)
var door_k := 1.0                ## az ajtó alatti fény szorzója
var door_dark := false   ## a Lámpás ember hazament: az ajtó alatti fény kialszik

## Érinthető tárgyak (a festett kép valódi tárgyain)
var prop_rects := {
	"door": Rect2(56, 88, 140, 586),
	"radio": Rect2(696, 440, 102, 76),
	"envelope": Rect2(872, 512, 84, 42),
	"heater": Rect2(1032, 514, 104, 96),
	"cat": Rect2(1124, 514, 150, 96),
}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/environment.json"))
	var rp := GameState.rp_mode and ResourceLoader.exists(RP_INTERIOR)
	if rp:  # Rautópálya-fülke: az ablak, a tárgyak és a hátterek az új festett képhez igazítva
		cfg = RP_ENV
		prop_rects = RP_PROPS.duplicate()
	window_rect = Rect2(cfg.window[0], cfg.window[1], cfg.window[2], cfg.window[3])
	opening = Rect2(cfg.opening[0], cfg.opening[1], cfg.opening[2], cfg.opening[3])
	_build_window()
	if rp:
		var it := _add_tex("", Rect2(0, 0, W, H), Color.WHITE, TextureRect.STRETCH_SCALE)
		it.texture = _crop_16_9(load(RP_INTERIOR))
	else:
		_add_tex("res://art/env/interior.png", Rect2(0, 0, W, H), Color.WHITE, TextureRect.STRETCH_SCALE)
	# ha a Lámpás embernek odaadtad a lámpádat: a fülke elsötétül (a kályha és az ajtó fénye marad)
	dark_overlay = ColorRect.new()
	dark_overlay.position = Vector2.ZERO
	dark_overlay.size = Vector2(W, H)
	dark_overlay.color = Color(0, 0, 0, 0.82)
	dark_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark_overlay.visible = false
	add_child(dark_overlay)
	# a rádió és a kályha a festett háttér része (art/env/interior.png); itt csak a fényük rajzolódik
	envelope_tex = _add_tex("res://art/props/envelope.png", prop_rects.envelope, Color(0.82, 0.8, 0.72))
	envelope_tex.rotation = -0.06
	envelope_tex.visible = false
	# a kályha: az asztal jobb vége mellett, a gombsor és a felirat fölött (a festett kályhát takarja)
	heater_tex = _add_tex("res://art/props/heater.png", prop_rects.heater, Color.WHITE)
	if rp:
		heater_tex.self_modulate.a = 0.0  # a kályha az új képre festve van; csak a fénye rajzolódik
	props = Node2D.new()
	props.draw.connect(_draw_props)
	add_child(props)
	blackout = ColorRect.new()
	blackout.size = Vector2(W, H)
	blackout.color = Color(0.01, 0.012, 0.01, 1.0)
	blackout.modulate.a = 0.0
	blackout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(blackout)
	cat = Cat.new()
	# Rautópálya: a pult jobb szélén, a kályha alatt; a festett alvó kép levágott hátsó fele kilóg a képből
	cat.position = Vector2(1198, 600) if not rp else Vector2(1196, 672)
	add_child(cat)


## Rautópálya-fülke (art/rp/env/fulke, 1536×1024 → középről 16:9, 1280×720-ra skálázva; 1 px = 0,8333).
## Az ablak és a tárgyak helye a festett képről mérve.
const RP_INTERIOR := "res://art/rp/env/fulke/fulke_l1_belso.png"
const RP_OUTSIDE := "res://art/rp/env/fulke/fulke_l0_kint.png"
const RP_ENV := {"window": [283, 0, 750, 421], "opening": [433, 0, 450, 421]}
const RP_PROPS := {
	"door": Rect2(-400, 0, 1, 1),           # nincs párnázott ajtó (a router ajtói viszik a helyiségek közt)
	"radio": Rect2(17, 500, 191, 142),      # a telefon a pult bal szélén (a rádió szerepében)
	"envelope": Rect2(872, 560, 84, 42),
	"heater": Rect2(1117, 467, 158, 141),
	"cat": Rect2(1140, 610, 140, 95),
}


## A 3:2-es kép középső 16:9-es sávja (a manifest „region”-je szerint).
static func _crop_16_9(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var a := AtlasTexture.new()
	a.atlas = tex
	var w := float(tex.get_width())
	var h := w * 9.0 / 16.0
	a.region = Rect2(0, (tex.get_height() - h) / 2.0, w, h)
	return a


func _add_tex(path: String, r: Rect2, mod: Color, mode := TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path) if ResourceLoader.exists(path) else null
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = mode
	t.position = r.position
	t.size = r.size
	t.modulate = mod
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	return t


## Az ajtó a festett kép része (tools/inpaint_door.py); itt csak a rés fénye.
const DOOR_SEAM := [Vector2(176, 140), Vector2(176, 600)]
## A festett ajtó lapja (a résekhez, a kulcslyukhoz, a deszkákhoz) – képernyőképről lőve be.
## A festett ajtólap perspektivikusan: bal felső, jobb felső, jobb alsó, bal alsó (a rések fénye ezen fut).
const DOOR_QUAD := [Vector2(79, 120), Vector2(175, 152), Vector2(175, 560), Vector2(79, 593)]
const KEYHOLE := Vector2(91, 321)
var _door_flash := 0.0
var _dust: Array = []


# --- Ablak, külvilág, csúszó üveg ----------------------------------------------

func _build_window() -> void:
	window_view = Control.new()
	window_view.position = window_rect.position
	window_view.size = window_rect.size
	window_view.clip_contents = true
	window_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(window_view)

	var outside := TextureRect.new()
	outside.texture = _crop_16_9(load(RP_OUTSIDE)) if GameState.rp_mode and ResourceLoader.exists(RP_OUTSIDE) \
		else load("res://art/env/outside.jpg")
	outside.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	outside.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	outside.size = window_rect.size
	outside.modulate = Color(0.75, 0.8, 0.8)
	outside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window_view.add_child(outside)

	var fx := Node2D.new()
	fx.draw.connect(func(): _draw_outside(fx))
	fx.set_process(true)
	window_view.add_child(fx)
	set_meta("outside_fx", fx)

	var fog := ColorRect.new()
	fog.size = window_rect.size
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fog_mat = ShaderMaterial.new()
	fog_mat.shader = load("res://shaders/fog.gdshader")
	var nt := NoiseTexture2D.new()
	nt.seamless = true
	nt.width = 256
	nt.height = 256
	var fn := FastNoiseLite.new()
	fn.frequency = 0.012
	nt.noise = fn
	fog_mat.set_shader_parameter("noise_tex", nt)
	fog.material = fog_mat
	window_view.add_child(fog)

	visitor_root = Node2D.new()
	visitor_root.position = Vector2(opening.get_center().x - window_rect.position.x, window_rect.size.y + 60)
	window_view.add_child(visitor_root)

	air_layer = Node2D.new()  # a levegőben (pl. termosz gőze), nem az üvegen
	window_view.add_child(air_layer)

	# Csúszó üvegtábla a nyílásban
	sash = Control.new()
	sash.position = opening.position - window_rect.position
	sash.size = opening.size
	sash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window_view.add_child(sash)
	var glass := ColorRect.new()
	glass.size = opening.size
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glass_mat = ShaderMaterial.new()
	glass_mat.shader = load("res://shaders/glass.gdshader")
	glass.material = glass_mat
	sash.add_child(glass)
	scars = Node2D.new()
	scars.draw.connect(_draw_scars)
	sash.add_child(scars)
	breath_layer = Node2D.new()
	sash.add_child(breath_layer)
	var frame := Node2D.new()
	frame.draw.connect(func(): _draw_sash_frame(frame))
	sash.add_child(frame)

	light_cone = Node2D.new()
	light_cone.draw.connect(_draw_light)
	window_view.add_child(light_cone)


## A csúszó tábla lécei (a tábla saját koordinátáiban): keret + egy függőleges és egy vízszintes keresztléc.
func _sash_bars() -> Array:
	var s := opening.size
	var bars := [Rect2(0, 0, s.x, 16), Rect2(0, s.y - 22, s.x, 22), Rect2(0, 0, 16, s.y), Rect2(s.x - 16, 0, 16, s.y),
		Rect2(0, _bar_y() - 6, s.x, 12)]
	if not GameState.rp_mode:  # Rautópálya: nincs függőleges középborda, ne vágja ketté az átkelőt
		bars.append(Rect2(s.x * 0.5 - 7, 0, 14, s.y))
	return bars


## A vízszintes keresztléc magassága. Rautópálya: az átkelő közelebb, nagyobb, ezért a léc mellmagasságban
## fut (különben csukott ablaknál a száján menne át).
func _bar_y() -> float:
	return opening.size.y * (0.74 if GameState.rp_mode else 0.5)


const PUFF_R := 45.0

## A pára helye az üvegen: a szájhoz legközelebbi tiszta üvegmező, a lécektől PUFF_R+10 távolságra.
func _glass_spot(p: Vector2) -> Vector2:
	var s := opening.size
	var m := PUFF_R + 10.0
	var cx := s.x * 0.5
	var cy := _bar_y()
	var left := p.x < cx
	var x_lo := (16.0 + m) if left else (cx + 7.0 + m)
	var x_hi := (cx - 7.0 - m) if left else (s.x - 16.0 - m)
	var top := p.y < cy
	var y_lo := (16.0 + m) if top else (cy + 6.0 + m)
	var y_hi := (cy - 6.0 - m) if top else (s.y - 22.0 - m)
	return Vector2(clampf(p.x, x_lo, maxf(x_lo, x_hi)), clampf(p.y, y_lo, maxf(y_lo, y_hi)))


func _draw_sash_frame(n: Node2D) -> void:
	## A festett keretekhez illő sötét, vastag, kicsit egyenetlen léc.
	var s := opening.size
	var dark := Color(0.06, 0.08, 0.06)
	var edge := Color(0.2, 0.24, 0.18)
	var bars := _sash_bars()
	for b in bars:
		n.draw_rect(b, dark)
		n.draw_line(b.position + Vector2(2, 2), b.position + Vector2(b.size.x - 2, 2), edge, 1.5)
	n.draw_rect(Rect2(s.x - 60, _bar_y() - 22, 12, 32), Color(0.3, 0.27, 0.2))  # fogantyú


func open_sash() -> void:
	if sash_open:
		return
	sash_open = true
	var tw := create_tween().set_parallel()
	tw.tween_property(sash, "position:x", opening.position.x - window_rect.position.x - opening.size.x * 0.94, 0.9) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func close_sash() -> void:
	if not sash_open:
		return
	sash_open = false
	var tw := create_tween().set_parallel()
	tw.tween_property(sash, "position:x", opening.position.x - window_rect.position.x, 0.9) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# --- Éjszakai állapot -------------------------------------------------------

func apply_night(nd: Dictionary, gs) -> void:
	env_cfg = nd.get("env", {})
	var weather := String(nd.get("weather", "drizzle"))
	glass_mat.set_shader_parameter("rain", {"drizzle": 0.35, "rain": 0.85, "snow": 0.05, "still": 0.0}.get(weather, 0.3))
	glass_mat.set_shader_parameter("snow", 1.0 if weather == "snow" else 0.0)
	glass_mat.set_shader_parameter("fog_edge", 0.3 + 0.08 * float(nd.n))
	fog_mat.set_shader_parameter("density", 0.45 + 0.07 * float(nd.n))
	fog_mat.set_shader_parameter("speed", 0.0 if weather == "still" else 0.02)
	update_counters(gs)


func update_counters(gs) -> void:
	guilt_level = gs.effective_guilt()
	isolated_level = gs.isolated
	if gs.night >= 7 and gs.decisions.get("zold_kabatos", "") == "isolate":
		isolated_level = maxi(isolated_level, 10)  # az Ügyeletet átadtad: az ajtó nyitva maradt
	scars.queue_redraw()


# --- Rajzolás -----------------------------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	lamp_flicker = 1.0 if randf() > 0.03 else randf_range(0.2, 0.7)
	(get_meta("outside_fx") as Node2D).queue_redraw()
	props.queue_redraw()
	light_cone.queue_redraw()


func _draw_outside(n: Node2D) -> void:
	var s := window_rect.size
	# A túlparti fény: éjszakáról éjszakára közelebb
	var d := float(env_cfg.get("fog_light_distance", 1.0))
	var lp := Vector2(s.x * (0.82 - 0.15 * (1.0 - d)), s.y * (0.42 + 0.22 * (1.0 - d)))
	var lr := 3.0 + 14.0 * (1.0 - d)
	for i in 5:
		n.draw_circle(lp, lr * (1.0 + i * 1.4), Color(1.0, 0.85, 0.55, 0.12 / (i + 1)))
	n.draw_circle(lp, lr * 0.5, Color(1.0, 0.9, 0.7, 0.8))
	var lamp := Vector2(s.x * 0.3, s.y * 0.3)
	for i in 6:
		n.draw_circle(lamp, 18.0 + i * 22.0, Color(1.0, 0.92, 0.7, 0.05 * lamp_flicker / (i * 0.6 + 1)))


func _draw_scars() -> void:
	var s := opening.size
	if guilt_level > 0:  # repedés: minden visszaküldött ember után nő
		var rng := RandomNumberGenerator.new()
		rng.seed = 99
		for b in guilt_level * 3:
			var p := Vector2(30, s.y - 30)
			var dir := Vector2(1, -1).normalized().rotated(rng.randf_range(-0.9, 0.6))
			for seg in 4 + guilt_level:
				var q := p + dir * rng.randf_range(14, 34)
				scars.draw_line(p, q, Color(0.95, 0.97, 0.95, 0.5), 1.4)
				p = q
				dir = dir.rotated(rng.randf_range(-0.5, 0.5))
	if guilt_level >= 2:  # tenyérnyomok a párás üvegen
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = 7
		for i in (guilt_level - 1) * 2:
			_hand(Vector2(rng2.randf_range(50, s.x - 50), rng2.randf_range(50, s.y * 0.7)), rng2.randf_range(-0.4, 0.4))


func _hand(c: Vector2, rot: float) -> void:
	var col := Color(0.85, 0.9, 0.9, 0.2)
	scars.draw_set_transform(c, rot)
	scars.draw_circle(Vector2.ZERO, 16, col)
	for i in 4:
		scars.draw_rect(Rect2(-15 + i * 8.0, -38 + absf(i - 1.5) * 4.0, 6, 22), col)
	scars.draw_rect(Rect2(14, -6, 16, 6), col)
	scars.draw_set_transform(Vector2.ZERO)


func _draw_light() -> void:
	if flashlight_pos == null:
		return
	var p: Vector2 = flashlight_pos - window_rect.position
	for i in 8:
		light_cone.draw_circle(p, 26.0 + i * 16.0, Color(1.0, 0.96, 0.8, 0.07))


func _draw_props() -> void:
	_draw_door_light()
	# Rádió: halvány, lüktető fény, amíg van meghallgatatlan hír; forgalmazáskor felvillan
	_radio_pulse = maxf(_radio_pulse - get_process_delta_time() * 0.6, 0.0)
	var rg := (0.5 + 0.5 * sin(_t * 3.0)) * (1.0 if radio_glow else 0.0) + _radio_pulse
	if rg > 0.01:
		var rc: Vector2 = prop_rects.radio.get_center()
		for i in 4:
			props.draw_circle(rc, 30.0 + i * 16.0, Color(1.0, 0.8, 0.4, 0.07 * rg))
	# Kályha: pislákoló narancs fény a padlón
	var glow := ((0.7 + 0.3 * sin(_t * 7.0) * sin(_t * 3.3)) if heater_lit else 0.0) * heater_k
	var cold := Color(0.4, 0.42, 0.42)
	heater_tex.modulate = cold.lerp(Color(0.6 + 0.4 * glow, 0.55 + 0.3 * glow, 0.5 + 0.1 * glow), heater_k) if heater_lit else cold
	if heater_lit:
		var hc: Vector2 = prop_rects.heater.get_center()
		for i in 4:
			props.draw_circle(hc, 60.0 + i * 50.0, Color(1.0, 0.55, 0.2, 0.045 * glow))


# --- Érintés ------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if window_rect.has_point(event.position):
				_drag_in_window = true
				window_dragged.emit(event.position)
			for name in prop_rects:
				if name == "envelope" and not envelope_visible:
					continue
				if prop_rects[name].has_point(event.position):
					prop_tapped.emit(name)
					accept_event()
					return
		elif _drag_in_window:
			_drag_in_window = false
			window_released.emit()
	elif event is InputEventMouseMotion and _drag_in_window:
		window_dragged.emit(event.position)


## Lehelet-pára a hidegben (globális pozíció).
func breath_puff(global_pos: Vector2, visible_breath: bool, on_glass := true) -> void:
	if not visible_breath:
		return
	var puff := Node2D.new()
	var layer := breath_layer if on_glass else air_layer
	puff.position = global_pos - (window_rect.position + sash.position if on_glass else window_rect.position)
	if on_glass:  # ne a keresztléc alá kerüljön
		puff.position = _glass_spot(puff.position)
	puff.modulate.a = 0.0
	puff.draw.connect(func():
		for i in 8:
			puff.draw_circle(Vector2(randf_range(-6, 6), randf_range(-4, 4)), PUFF_R - i * 4.0, Color(0.92, 0.95, 0.95, 0.18))
		puff.draw_line(Vector2(8, 10), Vector2(9, 40), Color(0.9, 0.94, 0.95, 0.35), 3.0))  # lecsorgó csepp
	layer.add_child(puff)
	var tw := puff.create_tween()
	tw.tween_property(puff, "modulate:a", 1.0, 0.5)
	tw.parallel().tween_property(puff, "scale", Vector2(1.6, 1.3), 0.8)
	tw.tween_interval(1.4)
	tw.tween_property(puff, "modulate:a", 0.0, 2.0)
	tw.tween_callback(puff.queue_free)


func radio_pulse() -> void:
	_radio_pulse = 1.0


## Az Ellenőr ajtaja: a fény fokozatonként eszkalálódik az átadások számával (isolated_level).
func _draw_door_light() -> void:
	if door_dark or GameState.rp_mode:  # a Rautópálya fülkéjében nincs párnázott ajtó
		return
	var lv := isolated_level
	var dt := get_process_delta_time()
	_door_flash = maxf(_door_flash - dt / 1.5, 0.0)
	var q: Array = DOOR_QUAD
	var c: Vector2 = (q[0] + q[1] + q[2] + q[3]) / 4.0
	# lüktetés: 3-tól lassú, egyenetlen; 8-tól szívverés
	var pulse := 1.0
	if lv >= 8:
		var ph := fmod(_t, 1.1)
		pulse = 0.75 + 0.5 * (exp(-ph * 9.0) + 0.6 * exp(-maxf(ph - 0.22, 0.0) * 9.0))
	elif lv >= 3:
		pulse = 0.8 + 0.2 * sin(_t * 1.3) * sin(_t * 0.7 + 1.0)
	# 5-től időnként egy árnyék halad el az ajtó mögött: a fény egy pillanatra megszakad
	var shadow := 1.0
	if lv >= 5:
		var cyc := fmod(_t, 15.0)
		if cyc < 0.9:
			shadow = 0.25 + 0.75 * absf(cyc - 0.45) / 0.45
	var k := (pulse * shadow + _door_flash * 2.5) * door_k
	var col := Color(1.0, 0.85, 0.55)
	var base := clampf(0.35 + lv * 0.08, 0.35, 1.0) * k
	var w := 1.5 + minf(lv, 9) * 0.9
	# jobb (távoli) rés mindig
	props.draw_line(q[1], q[2], Color(col, base), w)
	if lv >= 1:  # alsó (küszöb) és felső rés
		props.draw_line(q[3], q[2], Color(col, base), w + 1.0)
		props.draw_line(q[0], q[1], Color(col, base * 0.7), w * 0.7)
	if lv >= 3:  # bal rés és a kulcslyuk
		props.draw_line(q[0], q[3], Color(col, base * 0.8), w * 0.8)
		for i in 4:
			props.draw_circle(KEYHOLE, 3.0 + i * 5.0, Color(col, 0.18 * k / (i + 1)))
	if lv >= 5:  # a lapon átszűrődő csíkok (a perspektívát követve), porszemek a rés előtt
		for i in 4:
			var t := (i + 1) / 5.0
			var top: Vector2 = q[0].lerp(q[1], t)
			var bot: Vector2 = q[3].lerp(q[2], t)
			props.draw_line(top + Vector2(0, 6), bot - Vector2(0, 6), Color(col, 0.12 * k), 1.5)
		if _dust.is_empty():
			for i in 28:
				_dust.append(Vector3(randf_range(q[1].x, q[1].x + 70), randf_range(q[1].y, q[2].y), randf()))
		var hgt: float = q[2].y - q[1].y
		for d in _dust:
			var y: float = fmod(d.y - _t * (6.0 + d.z * 10.0) - q[1].y, hgt) + q[1].y
			if y < q[1].y:
				y += hgt
			var x: float = d.x + sin(_t * 0.5 + d.z * 6.0) * 6.0
			props.draw_circle(Vector2(x, y), 1.3, Color(col, 0.35 * k * (1.0 - (x - q[1].x) / 80.0)))
	# glória a falon az ajtó körül: a négyszög kifelé nagyítva, a fokozattal nő
	var halo := clampf(lv / 8.0, 0.0, 1.0) * k
	if halo > 0.01:
		for i in 6:
			var g := 1.05 + i * 0.08
			var ring := PackedVector2Array()
			for pt in q:
				ring.append(c + (pt - c) * g)
			ring.append(ring[0])
			props.draw_polyline(ring, Color(col, 0.05 * halo / (i * 0.5 + 1.0)), 10.0)
	if lv >= 8:  # az egész keret izzik, a fény kiszivárog a fal mentén
		var rim := PackedVector2Array(q)
		rim.append(q[0])
		props.draw_polyline(rim, Color(col, 0.5 * k), 4.0)
		for i in 5:
			props.draw_circle(c, 160.0 + i * 70.0, Color(col, 0.035 * k))
	if _door_flash > 0.01:  # átadáskor: erős fény önti el a fülkét a küszöb felől
		for i in 6:
			props.draw_circle(q[2].lerp(q[3], 0.3) - Vector2(0, 60), 80.0 + i * 90.0, Color(col, 0.1 * _door_flash))


## Átadáskor: az ajtó felvillan, aztán visszahalványul az új fokozatra.
func door_flash() -> void:
	_door_flash = 1.0


## Folytatáskor a fülke sötétből indul (a fények kialudtak, amíg nem voltál itt).
func lights_off() -> void:
	move_child(blackout, -1)  # mindent takar (a macskát is)
	blackout.modulate.a = 0.86
	heater_k = 0.0
	door_k = 0.0


## A fények egyenként felgyulladnak: rádió → lámpa → kályha → az ajtó alatti fény.
## A rádió zúgását a Booth írja a rádió-sávba; itt csak a fények.
func light_up() -> void:
	radio_pulse()
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(blackout, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)  # a lámpa
	tw.tween_property(self, "heater_k", 1.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)  # a kályha
	tw.tween_property(self, "door_k", 1.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)  # az ajtó
	await tw.finished
