extends Node
## Rautópálya-képernyőképek ellenőrzéshez (nem headless):
## godot --path . res://tests/rp_shots.tscn -- <kimeneti_mappa>
## menu.png, intro.png, fulke.png, ugyelet.png, jelentes.png

var out := "user://"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = (args[0] if args.size() > 0 else "user://").trim_suffix("/") + "/"
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _wait(0.6)
	await _shot("menu")
	var intro := CanonIntro.new()
	main.add_child(intro)
	await _wait(0.4)
	await _shot("intro")
	intro.queue_free()
	GameState.reset()
	Duty.canon = "hajnal"
	main._start()
	var bo: Booth = main.booth
	for i in 60:  # az éjszaka eleji oldalak és gondolatok átlépése, amíg az első átkelő meg nem jön
		if bo.overlay.visible:
			bo.overlay.skip()
		elif not bo.ch.is_empty():
			break
		bo._input(_tap())
		await _wait(0.25)
	await _wait(2.5)
	await _shot("fulke")
	Duty.log_incident("isolate", {"known": {"esemeny": "atkelo_elkulonitve", "intezkedes": "fogdaba"}})
	var room := DutyRoom.new()
	main.add_child(room)
	await _wait(0.4)
	await _shot("ugyelet")
	room.open_report(Duty.pending_reports()[0])
	await _wait(0.6)
	await _shot("jelentes")
	room.queue_free()
	GameState.night = 2
	bo._rp_armory("issue")
	await _wait(0.6)
	await _shot("fegyverszoba")
	for c in bo.get_children():
		if c is RpArmory:
			c.close()
	GameState.night = 3
	bo._open_tower()
	await _wait(1.0)
	await _shot("torony")
	for c in bo.get_children():
		if c is RpTower:
			c.queue_free()
	GameState.night = 4
	var iv := RpInspectionView.new()
	main.add_child(iv)
	iv.start()
	await _wait(0.5)
	await _shot("szemle")
	get_tree().quit()


func _tap() -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = Vector2(640, 360)
	return e


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + name + ".png")
	print("kép: ", out + name + ".png")
