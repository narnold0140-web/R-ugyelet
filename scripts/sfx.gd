extends Node
## Hangeffektek: audio/sfx/<név>.ogg (tools/sfx_gen.py szintetizálja). Néhány lejátszóból álló készlet,
## szünetben is szól (Cigi szünet). Hiányzó fájlnál csendben marad.

const POOL := 6
const BASE_DB := -4.0

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _cache := {}
var last := ""   ## az utoljára lejátszott hang neve (tesztekhez)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_players.append(p)
	get_tree().node_added.connect(_on_node_added)


## Minden gomb (a fülke, az iratok, a menü): lenyomáskor halk kattanás, és 60 ms-ra 0,95-re húzódik.
func _on_node_added(n: Node) -> void:
	if n is Button and not n.has_meta("no_click"):
		var b: Button = n
		b.button_down.connect(func(): press_feedback(b))


func press_feedback(b: Button) -> void:
	play("ui_click", -6.0, 0.08)
	b.pivot_offset = b.size / 2.0
	var tw := b.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(b, "scale", Vector2(0.95, 0.95), 0.03)
	tw.tween_interval(0.03)
	tw.tween_property(b, "scale", Vector2.ONE, 0.06)


## pitch_var: hangmagasság-szórás (±), hogy az ismétlés ne legyen gépies.
func play(name: String, volume_db := 0.0, pitch_var := 0.06) -> void:
	last = name
	var path := "res://audio/sfx/%s.ogg" % name
	if not _cache.has(name):
		_cache[name] = load(path) if ResourceLoader.exists(path) else null
	if _cache[name] == null:
		return
	var p := _players[_next]
	_next = (_next + 1) % POOL
	p.stream = _cache[name]
	p.volume_db = BASE_DB + volume_db
	p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
	p.play()
