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
var heater_tex: TextureRect
var cat: Cat

var guilt_level := 0
var isolated_level := 0
var heater_lit := true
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

## Érinthető tárgyak (a festett kép valódi tárgyain)
var prop_rects := {
	"door": Rect2(54, 119, 125, 520),
	"radio": Rect2(880, 452, 96, 84),
	"envelope": Rect2(996, 440, 92, 48),
	"heater": Rect2(1030, 520, 100, 94),
	"cat": Rect2(1130, 520, 150, 100),
}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/environment.json"))
	window_rect = Rect2(cfg.window[0], cfg.window[1], cfg.window[2], cfg.window[3])
	opening = Rect2(cfg.opening[0], cfg.opening[1], cfg.opening[2], cfg.opening[3])
	_build_window()
	_add_tex("res://art/env/interior.png", Rect2(0, 0, W, H), Color.WHITE, TextureRect.STRETCH_SCALE)
	_add_tex("res://art/props/radio.png", prop_rects.radio, Color(0.8, 0.8, 0.74))
	envelope_tex = _add_tex("res://art/props/envelope.png", prop_rects.envelope, Color(0.82, 0.8, 0.72))
	envelope_tex.rotation = -0.06
	envelope_tex.visible = false
	heater_tex = _add_tex("res://art/props/heater.png", prop_rects.heater, Color.WHITE)
	props = Node2D.new()
	props.draw.connect(_draw_props)
	add_child(props)
	cat = Cat.new()
	cat.position = Vector2(1200, 602)
	add_child(cat)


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


# --- Ablak, külvilág, csúszó üveg ----------------------------------------------

func _build_window() -> void:
	window_view = Control.new()
	window_view.position = window_rect.position
	window_view.size = window_rect.size
	window_view.clip_contents = true
	window_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(window_view)

	var outside := TextureRect.new()
	outside.texture = load("res://art/env/outside.jpg")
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


func _draw_sash_frame(n: Node2D) -> void:
	## A festett keretekhez illő sötét, vastag, kicsit egyenetlen léc.
	var s := opening.size
	var dark := Color(0.06, 0.08, 0.06)
	var edge := Color(0.2, 0.24, 0.18)
	var bars := [Rect2(0, 0, s.x, 16), Rect2(0, s.y - 22, s.x, 22), Rect2(0, 0, 16, s.y), Rect2(s.x - 16, 0, 16, s.y),
		Rect2(s.x * 0.5 - 7, 0, 14, s.y), Rect2(0, s.y * 0.5 - 6, s.x, 12)]
	for b in bars:
		n.draw_rect(b, dark)
		n.draw_line(b.position + Vector2(2, 2), b.position + Vector2(b.size.x - 2, 2), edge, 1.5)
	n.draw_rect(Rect2(s.x - 60, s.y * 0.5 - 22, 12, 32), Color(0.3, 0.27, 0.2))  # fogantyú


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
	# Az Ellenőr ajtaja: a rés mentén szivárgó fény az átadásokkal nő
	var gap := 1.5 + isolated_level * 1.4
	var a: Vector2 = DOOR_SEAM[0]
	var b: Vector2 = DOOR_SEAM[1]
	props.draw_line(a, b, Color(1.0, 0.88, 0.6, 0.55 + 0.1 * sin(_t * 2.0)), gap)
	# Rádió: halvány, lüktető fény, amíg van meghallgatatlan hír; forgalmazáskor felvillan
	_radio_pulse = maxf(_radio_pulse - get_process_delta_time() * 0.6, 0.0)
	var rg := (0.5 + 0.5 * sin(_t * 3.0)) * (1.0 if radio_glow else 0.0) + _radio_pulse
	if rg > 0.01:
		var rc: Vector2 = prop_rects.radio.get_center()
		for i in 4:
			props.draw_circle(rc, 30.0 + i * 16.0, Color(1.0, 0.8, 0.4, 0.07 * rg))
	# Kályha: pislákoló narancs fény a padlón
	var glow := (0.7 + 0.3 * sin(_t * 7.0) * sin(_t * 3.3)) if heater_lit else 0.0
	heater_tex.modulate = Color(0.6 + 0.4 * glow, 0.55 + 0.3 * glow, 0.5 + 0.1 * glow) if heater_lit else Color(0.4, 0.42, 0.42)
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
	puff.modulate.a = 0.0
	puff.draw.connect(func():
		for i in 7:
			puff.draw_circle(Vector2(randf_range(-6, 6), randf_range(-4, 4)), 30.0 - i * 3.0, Color(0.92, 0.95, 0.95, 0.12)))
	layer.add_child(puff)
	var tw := puff.create_tween()
	tw.tween_property(puff, "modulate:a", 1.0, 0.5)
	tw.parallel().tween_property(puff, "scale", Vector2(1.6, 1.3), 0.8)
	tw.tween_interval(1.4)
	tw.tween_property(puff, "modulate:a", 0.0, 2.0)
	tw.tween_callback(puff.queue_free)


func radio_pulse() -> void:
	_radio_pulse = 1.0
