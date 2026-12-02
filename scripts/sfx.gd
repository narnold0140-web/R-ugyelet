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
