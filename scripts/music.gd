extends Node
## Zene: két lejátszó közti áttűnéssel, hurokban. A számok: audio/music/<id>.ogg
## (Suno; a korábbiak: tools/music_gen.py). Hiányzó szám esetén csendben marad.
## Szünetben (Cigi szünet / menü) is szól, halkabban (duck). Egyszerre csak egy áttűnés fut:
## az új a lejátszók jelenlegi hangerejéről indul, így a gyors váltások nem oltják ki egymást.

const FADE := 1.8
const VOLUME_DB := -6.0
const DUCK_DB := -6.0   ## szünetben ennyivel halkabb
const SILENT := -80.0

var _players: Array[AudioStreamPlayer] = []
var _active := 0
var current := ""
var _tween: Tween
var _ducked := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # a szünet ne állítsa meg a zenét és az áttűnést
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = SILENT
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_players.append(p)


func _target_db() -> float:
	return VOLUME_DB + (DUCK_DB if _ducked else 0.0)


func play(id: String) -> void:
	var path := "res://audio/music/%s.ogg" % id
	if id == current:
		# biztonsági háló: ha ugyanaz a szám, de valamiért elhalkult vagy megállt, visszaúsztatjuk
		var cur := _players[_active]
		if current != "" and ResourceLoader.exists(path) and (not cur.playing or absf(cur.volume_db - _target_db()) > 0.5):
			if not cur.playing:
				cur.play()
			_fade_to(_active)
		return
	current = id
	var nxt_i := 1 - _active
	var nxt := _players[nxt_i]
	if not ResourceLoader.exists(path):
		_active = nxt_i
		_fade_to(-1)  # minden elhalkul: csend
		return
	var same_stream: bool = nxt.stream != null and nxt.stream.resource_path == path and nxt.playing
	if not same_stream:  # ha a másik lejátszón épp ez a szám halkult el, onnan úszik vissza (nem indul újra)
		var stream: AudioStreamOggVorbis = load(path)
		stream.loop = true
		nxt.stream = stream
		nxt.volume_db = SILENT
		nxt.play()
	_active = nxt_i
	_fade_to(_active)


## Egyetlen áttűnés: az `on` indexű lejátszó a cél-hangerőre, a többi néma (on = -1: mind néma).
func _fade_to(on: int) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel()
	for i in _players.size():
		var p := _players[i]
		_tween.tween_property(p, "volume_db", _target_db() if i == on else SILENT, FADE)


## Szünetben halkabban szól (a Cigi szünet nyitása és zárása hívja).
func duck(on: bool) -> void:
	if _ducked == on:
		return
	_ducked = on
	if current != "":
		_fade_to(_active)


func stop() -> void:
	current = ""
	_fade_to(-1)
