extends Node
## Globális játékállapot: pecsétek, checkpoint, input-buffer, érintéses bemenet.

signal seals_changed(carried: int)
signal message(text: String, duration: float)
signal rested
signal player_died

const BUFFER_TIME := 0.25

var seals := 0                 ## nálad lévő pecsétek (elveszhetnek)
var level := 1                 ## rangfokozat
var stats := {"kitartas": 0, "fegyelem": 0, "ero": 0}
var mercy := 0                 ## rejtett: hány utazót engedtél át
var confiscations := 0         ## rejtett: hány iratot koboztál el

var spawn_point := Vector3(0, 1, 38)
var bag: Node3D = null         ## az elejtett irattáska (ha van)

# Érintéses bemenet (TouchControls írja, Player olvassa)
var touch_move := Vector2.ZERO
var touch_look := Vector2.ZERO
var touch_roll_held := false
var touch_enabled := false

var _buffer := {}              ## action -> hátralévő idő


func _ready() -> void:
	_setup_input_map()
	touch_enabled = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")


func _process(delta: float) -> void:
	for k in _buffer.keys():
		_buffer[k] -= delta
		if _buffer[k] <= 0.0:
			_buffer.erase(k)


func buffer_action(action: String) -> void:
	_buffer[action] = BUFFER_TIME


func consume_action(action: String) -> bool:
	if _buffer.has(action):
		_buffer.erase(action)
		return true
	return false


func clear_buffer() -> void:
	_buffer.clear()


func add_seals(amount: int) -> void:
	seals += amount
	seals_changed.emit(seals)


func spend_seals(amount: int) -> bool:
	if seals < amount:
		return false
	seals -= amount
	seals_changed.emit(seals)
	return true


func level_cost() -> int:
	return 100 + (level - 1) * 60


func say(text: String, duration := 2.5) -> void:
	message.emit(text, duration)


# --- Input map kódból, hogy a project.godot olvasható maradjon ---------------

func _setup_input_map() -> void:
	_key("move_forward", [KEY_W, KEY_UP])
	_key("move_back", [KEY_S, KEY_DOWN])
	_key("move_left", [KEY_A, KEY_LEFT])
	_key("move_right", [KEY_D, KEY_RIGHT])
	_axis("move_forward", JOY_AXIS_LEFT_Y, -1.0)
	_axis("move_back", JOY_AXIS_LEFT_Y, 1.0)
	_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_axis("move_right", JOY_AXIS_LEFT_X, 1.0)

	_key("look_left", [KEY_J])
	_key("look_right", [KEY_L])
	_key("look_up", [KEY_I])
	_key("look_down", [KEY_K])
	_axis("look_left", JOY_AXIS_RIGHT_X, -1.0)
	_axis("look_right", JOY_AXIS_RIGHT_X, 1.0)
	_axis("look_up", JOY_AXIS_RIGHT_Y, -1.0)
	_axis("look_down", JOY_AXIS_RIGHT_Y, 1.0)

	_key("attack_light", [KEY_U])
	_mouse("attack_light", MOUSE_BUTTON_LEFT)
	_joy("attack_light", JOY_BUTTON_RIGHT_SHOULDER)

	_key("attack_heavy", [KEY_O])
	_mouse("attack_heavy", MOUSE_BUTTON_RIGHT)
	_axis("attack_heavy", JOY_AXIS_TRIGGER_RIGHT, 1.0)

	_key("roll", [KEY_SPACE])
	_joy("roll", JOY_BUTTON_B)

	_key("heal", [KEY_R])
	_joy("heal", JOY_BUTTON_X)

	_key("interact", [KEY_E])
	_joy("interact", JOY_BUTTON_Y)

	_key("lock_on", [KEY_Q, KEY_TAB])
	_mouse("lock_on", MOUSE_BUTTON_MIDDLE)
	_joy("lock_on", JOY_BUTTON_RIGHT_STICK)

	_key("pause", [KEY_ESCAPE])
	_joy("pause", JOY_BUTTON_START)

	_key("toggle_touch", [KEY_F1])


func _ensure(action: String) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.25)


func _key(action: String, keys: Array) -> void:
	_ensure(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)


func _mouse(action: String, button: int) -> void:
	_ensure(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)


func _joy(action: String, button: int) -> void:
	_ensure(action)
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)


func _axis(action: String, axis: int, value: float) -> void:
	_ensure(action)
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	InputMap.action_add_event(action, ev)
