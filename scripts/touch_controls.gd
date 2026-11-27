extends Control
class_name TouchControls
## Többujjas érintéses irányítás telefonra.
## Bal oldal: lebegő joystick. Jobb oldal: gombok ívben a hüvelykujj körül,
## a maradék terület húzással a kamerát forgatja.
## Ütés gomb: koppintás = könnyű ütés, nyomva tartás = nehéz ütés.
## Gurulás gomb: koppintás = gurulás, nyomva tartás = futás.

const JOY_RADIUS := 70.0
const HEAVY_HOLD := 0.32

var buttons := {}            ## név -> {"pos": Vector2, "r": float, "label": String}
var interact_visible := false

var _fingers := {}           ## index -> szerep ("joy", "look", gomb neve)
var _joy_origin := Vector2.ZERO
var _joy_pos := Vector2.ZERO
var _joy_active := false
var _attack_time := -1.0
var _attack_heavy_fired := false
var _pressed := {}           ## gomb neve -> bool (rajzoláshoz)
var _font: Font


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = ThemeDB.fallback_font
	get_viewport().size_changed.connect(_layout)
	_layout()


func _layout() -> void:
	var s := get_viewport_rect().size
	var m := _safe_margin()
	var br := Vector2(s.x - m.y, s.y) # jobb alsó sarok a biztonságos zónán belül
	var k := clampf(s.y / 720.0, 0.75, 1.6)
	buttons = {
		"attack": {"pos": br + Vector2(-130, -130) * k, "r": 72.0 * k, "label": "ÜTÉS"},
		"roll": {"pos": br + Vector2(-290, -80) * k, "r": 52.0 * k, "label": "GURUL"},
		"heal": {"pos": br + Vector2(-100, -300) * k, "r": 44.0 * k, "label": "OLAJ"},
		"interact": {"pos": br + Vector2(-270, -250) * k, "r": 44.0 * k, "label": "E"},
		"lock_on": {"pos": Vector2(s.x - m.y - 70 * k, 120 * k), "r": 38.0 * k, "label": "CÉL"},
	}
	queue_redraw()


func _safe_margin() -> Vector2:
	## x = bal, y = jobb oldali biztonsági margó (notch / Dynamic Island)
	var win := DisplayServer.window_get_size()
	var safe := DisplayServer.get_display_safe_area()
	if win.x <= 0 or safe.size.x <= 0:
		return Vector2(24, 24)
	var scale := get_viewport_rect().size.x / float(win.x)
	var left := maxf(safe.position.x * scale, 24.0)
	var right := maxf((win.x - safe.end.x) * scale, 24.0)
	return Vector2(left, right)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_down(event.index, event.position)
		else:
			_touch_up(event.index)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		_touch_drag(event.index, event.position, event.relative)
		get_viewport().set_input_as_handled()


func _touch_down(idx: int, pos: Vector2) -> void:
	for name in buttons:
		if name == "interact" and not interact_visible:
			continue
		var b: Dictionary = buttons[name]
		if pos.distance_to(b.pos) <= b.r * 1.15:
			_fingers[idx] = name
			_pressed[name] = true
			_button_down(name)
			queue_redraw()
			return
	if pos.x < get_viewport_rect().size.x * 0.45:
		_fingers[idx] = "joy"
		_joy_origin = pos
		_joy_pos = pos
		_joy_active = true
	else:
		_fingers[idx] = "look"
	queue_redraw()


func _touch_drag(idx: int, pos: Vector2, rel: Vector2) -> void:
	var role: String = _fingers.get(idx, "")
	if role == "joy":
		_joy_pos = pos
		var d := _joy_pos - _joy_origin
		if d.length() > JOY_RADIUS * 1.4:
			# a joystick követi az ujjat
			_joy_origin = _joy_pos - d.normalized() * JOY_RADIUS * 1.4
		queue_redraw()
	elif role == "look":
		GameState.touch_look += rel


func _touch_up(idx: int) -> void:
	var role: String = _fingers.get(idx, "")
	_fingers.erase(idx)
	if role == "joy":
		_joy_active = false
		GameState.touch_move = Vector2.ZERO
	elif buttons.has(role):
		_pressed[role] = false
		_button_up(role)
	queue_redraw()


func _button_down(name: String) -> void:
	match name:
		"attack":
			_attack_time = 0.0
			_attack_heavy_fired = false
		"roll":
			GameState.touch_roll_held = true
		_:
			GameState.buffer_action(name)
			Input.vibrate_handheld(15)


func _button_up(name: String) -> void:
	match name:
		"attack":
			if not _attack_heavy_fired:
				GameState.buffer_action("attack_light")
			_attack_time = -1.0
		"roll":
			GameState.touch_roll_held = false


func _process(delta: float) -> void:
	if _joy_active:
		var d := (_joy_pos - _joy_origin) / JOY_RADIUS
		if d.length() > 1.0:
			d = d.normalized()
		GameState.touch_move = d if d.length() > 0.12 else Vector2.ZERO
	if _attack_time >= 0.0:
		_attack_time += delta
		if not _attack_heavy_fired and _attack_time >= HEAVY_HOLD:
			_attack_heavy_fired = true
			GameState.buffer_action("attack_heavy")
			Input.vibrate_handheld(25)


func release_all() -> void:
	_fingers.clear()
	_pressed.clear()
	_joy_active = false
	_attack_time = -1.0
	GameState.touch_move = Vector2.ZERO
	GameState.touch_roll_held = false
	queue_redraw()


func _draw() -> void:
	if _joy_active:
		draw_circle(_joy_origin, JOY_RADIUS, Color(1, 1, 1, 0.08))
		draw_arc(_joy_origin, JOY_RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.35), 2.0)
		var knob := _joy_origin + (_joy_pos - _joy_origin).limit_length(JOY_RADIUS)
		draw_circle(knob, 30, Color(1, 1, 1, 0.35))
	else:
		var hint := Vector2(160, get_viewport_rect().size.y - 160)
		draw_arc(hint, JOY_RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.12), 2.0)
	for name in buttons:
		if name == "interact" and not interact_visible:
			continue
		var b: Dictionary = buttons[name]
		var on: bool = _pressed.get(name, false)
		var fill := Color(0.9, 0.85, 0.7, 0.32 if on else 0.14)
		if name == "attack" and _attack_heavy_fired and on:
			fill = Color(1.0, 0.5, 0.2, 0.4)
		draw_circle(b.pos, b.r, fill)
		draw_arc(b.pos, b.r, 0, TAU, 48, Color(1, 1, 1, 0.5), 2.5)
		var fs := int(b.r * 0.38)
		var tsize := _font.get_string_size(b.label, HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
		draw_string(_font, b.pos + Vector2(-tsize.x / 2.0, fs * 0.35), b.label,
			HORIZONTAL_ALIGNMENT_CENTER, -1, fs, Color(1, 1, 1, 0.85))
