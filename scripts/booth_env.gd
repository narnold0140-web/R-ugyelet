extends Control
class_name BoothEnv
## A fülke: AI-festett belső tér (art/env/interior.png, az ablak helyén átlátszó),
## mögötte az ablakon túli világ (köd, sorompó, lámpa, a látogató), előtte az
## asztal és a tárgyak. Minden éjszakánként változik (data/nights.json → env).

signal prop_tapped(name: String)
signal window_dragged(pos: Vector2)
signal window_released

const W := 1280.0
const H := 720.0
const DESK_Y := 540.0

var window_rect := Rect2(330, 60, 620, 380)
var env_cfg := {}

var window_view: Control
var outside: TextureRect
var fog: ColorRect
var fog_mat: ShaderMaterial
var visitor_root: Node2D
var breath_layer: Node2D
var glass: ColorRect
var glass_mat: ShaderMaterial
var scars: Node2D           ## repedés, tenyérnyomok
var light_cone: Node2D
var interior: TextureRect
var props: Node2D
var cat: Cat
var heater_tex: TextureRect

var guilt_level := 0
var replaced_level := 0
var isolated_level := 0
var cigarettes := 3
var tea_state := "warm"
var rule_sheets := 1
var clock_stopped := false
var heater_lit := true
var lamp_flicker := 1.0
var flashlight_pos: Variant = null

var _t := 0.0
var _prop_rects := {}       ## név -> Rect2
var _drag_in_window := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var cfg = JSON.parse_string(FileAccess.get_file_as_string("res://data/environment.json"))
	if typeof(cfg) == TYPE_DICTIONARY:
		var r: Array = cfg.window
		window_rect = Rect2(r[0], r[1], r[2], r[3])
	_build_window()
	_build_interior()
	_add_tex("res://art/props/desk.png", Rect2(0, DESK_Y, W, H - DESK_Y), Color(0.55, 0.57, 0.52))
	_add_tex("res://art/props/door.png", Rect2(14, 80, 120, 440), Color(0.7, 0.68, 0.62))
	_add_tex("res://art/props/telex.png", Rect2(222, DESK_Y - 112, 170, 136), Color(0.85, 0.85, 0.8))
	_add_tex("res://art/props/radio.png", Rect2(1000, DESK_Y - 78, 112, 98), Color(0.85, 0.85, 0.8))
	heater_tex = _add_tex("res://art/props/heater.png", Rect2(1112, DESK_Y - 66, 96, 90), Color.WHITE)
	props = Node2D.new()
	props.draw.connect(_draw_props)
	add_child(props)
	cat = Cat.new()
	cat.position = Vector2(1232, DESK_Y + 40)
	add_child(cat)
	_prop_rects = {
		"door": Rect2(14, 80, 120, 440),
		"rules": Rect2(150, 70, 90, 200),
		"clock": Rect2(165, 290, 80, 80),
		"photo": Rect2(146, 392, 60, 76),
		"telex": Rect2(222, DESK_Y - 112, 170, 136),
		"wanted": Rect2(214, 382, 72, 80),
		"radio": Rect2(1000, DESK_Y - 78, 112, 98),
		"logbook": Rect2(380, DESK_Y + 8, 300, 66),
		"drawer": Rect2(700, DESK_Y + 8, 60, 66),
		"heater": Rect2(1112, DESK_Y - 66, 96, 90),
		"cat": Rect2(1180, DESK_Y - 70, 100, 140),
	}


# --- Ablak és külvilág ------------------------------------------------------

func _build_window() -> void:
	window_view = Control.new()
	window_view.position = window_rect.position
	window_view.size = window_rect.size
	window_view.clip_contents = true
	window_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(window_view)

	outside = TextureRect.new()
	outside.texture = _tex_or_null("res://art/env/outside.jpg")
	outside.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	outside.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	outside.size = window_rect.size * 1.15
	outside.position = -window_rect.size * 0.075
	outside.modulate = Color(0.75, 0.8, 0.8)
	outside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if outside.texture == null:
		var g := GradientTexture2D.new()
		var grad := Gradient.new()
		grad.colors = PackedColorArray([Color(0.18, 0.21, 0.21), Color(0.33, 0.37, 0.35)])
		g.gradient = grad
		g.fill_to = Vector2(0, 1)
		outside.texture = g
	window_view.add_child(outside)

	var outside_fx := Node2D.new()
	outside_fx.draw.connect(func(): _draw_outside(outside_fx))
	outside_fx.set_meta("redraw", true)
	window_view.add_child(outside_fx)
	set_meta("outside_fx", outside_fx)

	fog = ColorRect.new()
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
	visitor_root.position = Vector2(window_rect.size.x * 0.5, window_rect.size.y + 125)
	window_view.add_child(visitor_root)

	var fog_front := ColorRect.new()
	fog_front.size = window_rect.size
	fog_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ffm := fog_mat.duplicate()
	ffm.set_shader_parameter("density", 0.18)
	fog_front.material = ffm
	window_view.add_child(fog_front)

	breath_layer = Node2D.new()
	window_view.add_child(breath_layer)

	glass = ColorRect.new()
	glass.size = window_rect.size
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glass_mat = ShaderMaterial.new()
	glass_mat.shader = load("res://shaders/glass.gdshader")
	glass.material = glass_mat
	window_view.add_child(glass)

	scars = Node2D.new()
	scars.draw.connect(_draw_scars)
	window_view.add_child(scars)

	light_cone = Node2D.new()
	light_cone.draw.connect(_draw_light)
	window_view.add_child(light_cone)


func _build_interior() -> void:
	interior = TextureRect.new()
	interior.texture = _tex_or_null("res://art/env/interior.png")
	interior.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	interior.stretch_mode = TextureRect.STRETCH_SCALE
	interior.size = Vector2(W, H)
	interior.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if interior.texture == null:
		interior.texture = _fallback_interior()
	add_child(interior)


func _fallback_interior() -> Texture2D:
	var img := Image.create(320, 180, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.13, 0.16, 0.14))
	var r := Rect2i(window_rect.position / 4.0, window_rect.size / 4.0)
	img.fill_rect(r, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)


func _add_tex(path: String, r: Rect2, mod: Color) -> TextureRect:
	var t := TextureRect.new()
	t.texture = _tex_or_null(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if path.ends_with("desk.png") or path.ends_with("door.png"):
		t.stretch_mode = TextureRect.STRETCH_SCALE
	t.position = r.position
	t.size = r.size
	t.modulate = mod
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	return t


func _tex_or_null(p: String) -> Texture2D:
	return load(p) if ResourceLoader.exists(p) else null


# --- Éjszakai állapot -------------------------------------------------------

func apply_night(nd: Dictionary, gs) -> void:
	env_cfg = nd.get("env", {})
	cigarettes = int(env_cfg.get("cigarettes", 3))
	tea_state = String(env_cfg.get("tea", "warm"))
	rule_sheets = int(env_cfg.get("rule_sheets", 1))
	clock_stopped = bool(env_cfg.get("clock_stopped", false))
	var weather := String(nd.get("weather", "drizzle"))
	glass_mat.set_shader_parameter("rain", {"drizzle": 0.35, "rain": 0.85, "snow": 0.05, "still": 0.0}.get(weather, 0.3))
	glass_mat.set_shader_parameter("snow", 1.0 if weather == "snow" else 0.0)
	glass_mat.set_shader_parameter("fog_edge", 0.3 + 0.08 * float(nd.n))
	fog_mat.set_shader_parameter("density", 0.45 + 0.07 * float(nd.n))
	fog_mat.set_shader_parameter("speed", 0.0 if weather == "still" else 0.02)
	update_counters(gs)


func update_counters(gs) -> void:
	guilt_level = gs.effective_guilt()
	replaced_level = gs.replaced
	isolated_level = gs.isolated
	props.queue_redraw()
	scars.queue_redraw()


# --- Rajzolás -----------------------------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	# villódzó lámpa odakint
	lamp_flicker = 1.0 if randf() > 0.03 else randf_range(0.2, 0.7)
	var fx: Node2D = get_meta("outside_fx")
	fx.queue_redraw()
	props.queue_redraw()
	light_cone.queue_redraw()


func _draw_outside(n: Node2D) -> void:
	var s := window_rect.size
	# A túlparti fény: éjszakáról éjszakára közelebb
	var d := float(env_cfg.get("fog_light_distance", 1.0))
	var lp := Vector2(s.x * (0.78 - 0.2 * (1.0 - d)), s.y * (0.42 + 0.25 * (1.0 - d)))
	var lr := 3.0 + 14.0 * (1.0 - d)
	for i in 5:
		n.draw_circle(lp, lr * (1.0 + i * 1.4), Color(1.0, 0.85, 0.55, 0.12 / (i + 1)))
	n.draw_circle(lp, lr * 0.5, Color(1.0, 0.9, 0.7, 0.8))
	# A lámpaoszlop fénykúpja (villódzik)
	var lamp := Vector2(s.x * 0.15, s.y * 0.18)
	for i in 6:
		n.draw_circle(lamp, 18.0 + i * 22.0, Color(1.0, 0.92, 0.7, 0.06 * lamp_flicker / (i * 0.6 + 1)))


func _draw_scars() -> void:
	var s := window_rect.size
	# Repedés: minden visszaküldött ember után nő (bal alsó sarokból)
	if guilt_level > 0:
		var rng := RandomNumberGenerator.new()
		rng.seed = 99
		var base := Vector2(14, s.y - 10)
		for b in guilt_level * 3:
			var p := base
			var dir := Vector2(1, -1).normalized().rotated(rng.randf_range(-0.9, 0.6))
			for seg in 4 + guilt_level:
				var q := p + dir * rng.randf_range(14, 34)
				scars.draw_line(p, q, Color(0.95, 0.97, 0.95, 0.55), 1.4)
				p = q
				dir = dir.rotated(rng.randf_range(-0.5, 0.5))
	# Tenyérnyomok a párás üvegen (bűntudat ≥ 2)
	if guilt_level >= 2:
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = 7
		for i in (guilt_level - 1) * 2:
			var c := Vector2(rng2.randf_range(40, s.x - 40), rng2.randf_range(40, s.y * 0.7))
			_hand(c, rng2.randf_range(-0.4, 0.4))


func _hand(c: Vector2, rot: float) -> void:
	var col := Color(0.85, 0.9, 0.9, 0.22)
	var tr := Transform2D(rot, c)
	scars.draw_set_transform_matrix(tr)
	scars.draw_circle(Vector2.ZERO, 16, col)
	for i in 4:
		var fx := -12.0 + i * 8.0
		scars.draw_rect(Rect2(fx - 3, -38 + absf(i - 1.5) * 4.0, 6, 22), col)
	scars.draw_rect(Rect2(14, -6, 16, 6).abs(), col)
	scars.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_light() -> void:
	if flashlight_pos == null:
		return
	var p: Vector2 = flashlight_pos - window_rect.position
	for i in 8:
		light_cone.draw_circle(p, 26.0 + i * 16.0, Color(1.0, 0.96, 0.8, 0.07))


func _draw_props() -> void:
	var font := ThemeDB.fallback_font
	# --- Falióra ---
	var ck: Rect2 = _prop_rects.clock
	var cc := ck.get_center()
	props.draw_circle(cc, 34, Color(0.8, 0.78, 0.7))
	props.draw_arc(cc, 34, 0, TAU, 32, Color(0.1, 0.1, 0.1), 3.0)
	var sec := 0.0 if clock_stopped else _t
	var minute := 0.8 + sec / 600.0
	props.draw_line(cc, cc + Vector2(0, -26).rotated(minute * TAU), Color(0.1, 0.1, 0.1), 2.0)
	props.draw_line(cc, cc + Vector2(0, -16).rotated(minute * TAU / 12.0 + 4.3), Color(0.1, 0.1, 0.1), 3.0)
	props.draw_line(cc, cc + Vector2(0, -28).rotated(floor(sec) / 60.0 * TAU), Color(0.6, 0.1, 0.1), 1.0)

	# --- Szabálylapok (éjszakánként több) ---
	var rl: Rect2 = _prop_rects.rules
	for i in rule_sheets:
		var r := Rect2(rl.position + Vector2((i % 2) * 18 - 6, i * 26), Vector2(80, 70))
		props.draw_set_transform(r.get_center(), (i % 3 - 1) * 0.06)
		props.draw_rect(Rect2(-r.size / 2, r.size), Color(0.86, 0.83, 0.74))
		for l in 5:
			props.draw_line(Vector2(-30, -22 + l * 10), Vector2(28, -22 + l * 10), Color(0.3, 0.3, 0.3, 0.6), 1.0)
		props.draw_circle(Vector2(0, -30), 3, Color(0.7, 0.1, 0.1))
		props.draw_set_transform(Vector2.ZERO)

	# --- Anyád fényképe (beengedett Hasonmások után elmosódnak az arcok) ---
	var ph: Rect2 = _prop_rects.photo
	props.draw_rect(ph, Color(0.75, 0.72, 0.62))
	props.draw_rect(ph.grow(-6), Color(0.35, 0.33, 0.3))
	var blur := clampf(replaced_level / 3.0, 0.0, 1.0)
	props.draw_circle(ph.position + Vector2(25, 40), 9, Color(0.75, 0.68, 0.6, 1.0 - blur * 0.8))
	props.draw_circle(ph.position + Vector2(46, 44), 8, Color(0.75, 0.68, 0.6, 1.0 - blur * 0.8))

	# --- Körözési tábla ---
	var wb: Rect2 = _prop_rects.wanted
	props.draw_rect(wb, Color(0.5, 0.4, 0.28))
	var wanted: Array = env_cfg.get("wanted", [])
	for i in wanted.size():
		var r2 := Rect2(wb.position + Vector2(4 + (i % 2) * 34, 6 + (i / 2) * 36), Vector2(30, 32))
		props.draw_rect(r2, Color(0.86, 0.84, 0.76))
		props.draw_circle(r2.position + Vector2(14, 14), 7, Color(0.3, 0.3, 0.3))
		if wanted[i] == "lukacs_andras":
			props.draw_rect(r2, Color(0.7, 0.1, 0.1), false, 2.0)
	props.draw_string(font, wb.position + Vector2(4, wb.size.y - 4), "KÖRÖZÖTT", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.1, 0.05, 0.05))

	# --- Az Ellenőr ajtaja: a rés alatti fény az átadásokkal nő ---
	var dd: Rect2 = _prop_rects.door
	props.draw_rect(dd, Color(0.05, 0.04, 0.03), false, 4.0)
	var gap := 3.0 + isolated_level * 2.5
	props.draw_rect(Rect2(dd.position.x, dd.end.y - gap, dd.size.x, gap), Color(1.0, 0.9, 0.7, 0.85))

	# --- Petróleumkályha (pislákoló narancs fény) ---
	var ht: Rect2 = _prop_rects.heater
	var glow := (0.7 + 0.3 * sin(_t * 7.0) * sin(_t * 3.3)) if heater_lit else 0.0
	heater_tex.modulate = Color(0.6 + 0.4 * glow, 0.55 + 0.3 * glow, 0.5 + 0.1 * glow) if heater_lit else Color(0.4, 0.42, 0.42)
	if heater_lit:
		for i in 4:
			props.draw_circle(ht.get_center(), 60.0 + i * 50.0, Color(1.0, 0.55, 0.2, 0.05 * glow))

	# --- Vida sapkája a párkányon ---
	var cap := Vector2(window_rect.position.x + 40, window_rect.end.y + 6)
	props.draw_rect(Rect2(cap + Vector2(-28, -14), Vector2(56, 16)), Color(0.25, 0.3, 0.2))
	props.draw_rect(Rect2(cap + Vector2(-34, 0), Vector2(30, 5)), Color(0.12, 0.12, 0.1))


# --- Érintés ------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if window_rect.has_point(event.position):
				_drag_in_window = true
				window_dragged.emit(event.position)
			for name in _prop_rects:
				if _prop_rects[name].has_point(event.position):
					prop_tapped.emit(name)
					accept_event()
					return
		else:
			if _drag_in_window:
				_drag_in_window = false
				window_released.emit()
	elif event is InputEventMouseMotion and _drag_in_window:
		window_dragged.emit(event.position)


## Lehelet-pára az üvegen (globális pozíció).
func breath_puff(global_pos: Vector2, visible_breath: bool) -> void:
	if not visible_breath:
		return
	var puff := Node2D.new()
	puff.position = global_pos - window_rect.position
	puff.modulate.a = 0.0
	puff.draw.connect(func():
		for i in 7:
			puff.draw_circle(Vector2(randf_range(-6, 6), randf_range(-4, 4)), 30.0 - i * 3.0, Color(0.92, 0.95, 0.95, 0.12)))
	breath_layer.add_child(puff)
	var tw := puff.create_tween()
	tw.tween_property(puff, "modulate:a", 1.0, 0.5)
	tw.parallel().tween_property(puff, "scale", Vector2(1.6, 1.3), 0.8)
	tw.tween_interval(1.4)
	tw.tween_property(puff, "modulate:a", 0.0, 2.0)
	tw.tween_callback(puff.queue_free)
