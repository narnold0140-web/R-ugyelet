extends Node
## Zene: két lejátszó közti áttűnéssel, hurokban. A számok: audio/music/<id>.ogg
## (AI-generált, lásd tools/music_gen.py). Hiányzó szám esetén csendben marad.

const FADE := 1.8
const VOLUME_DB := -6.0

var _players: Array[AudioStreamPlayer] = []
var _active := 0
var current := ""


func _ready() -> void:
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -80.0
		add_child(p)
		_players.append(p)


func play(id: String) -> void:
	if id == current:
		return
	current = id
	var path := "res://audio/music/%s.ogg" % id
	var old := _players[_active]
	_active = 1 - _active
	var nxt := _players[_active]
	var tw := create_tween().set_parallel()
	tw.tween_property(old, "volume_db", -80.0, FADE)
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStreamOggVorbis = load(path)
	stream.loop = true
	nxt.stream = stream
	nxt.volume_db = -80.0
	nxt.play()
	tw.tween_property(nxt, "volume_db", VOLUME_DB, FADE)


func stop() -> void:
	current = ""
	for p in _players:
		create_tween().tween_property(p, "volume_db", -80.0, FADE)
