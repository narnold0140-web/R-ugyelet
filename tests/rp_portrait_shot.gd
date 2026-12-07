extends Node
## Egy átkelő portréja a fülkeablakban (nem headless):
## godot --path . --resolution 1280x720 res://tests/rp_portrait_shot.tscn -- <kimeneti_mappa> <karakter_id>
## Az átkelő éjszakáján indul, a többieket beengedi, amíg a kért szereplő meg nem jön; kép: portre_<id>.png

var out := "user://"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = (args[0] if args.size() > 0 else "user://").trim_suffix("/") + "/"
	var want := String(args[1]) if args.size() > 1 else ""
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _wait(0.6)
	GameState.reset()
	Duty.canon = "hajnal"
	GameState.night = int(GameState.characters.get(want, {}).get("night", 1))
	main._start()
	var bo: Booth = main.booth
	bo.env.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for step in 600:
		for c in bo.get_children():  # fegyverkiadás az éjszaka elején (2. éjtől)
			if c is RpArmory and c.visible:
				c.skip()
				c.close()
		if bo.overlay.visible:
			bo.overlay.skip()
		elif not bo.ch.is_empty() and not bo.ask_btn.disabled and not bo.busy:
			if String(bo.ch.id) == want:
				break
			bo._decide("let_in")
		else:
			bo._input(_tap())
		await _wait(0.2)
	await _wait(1.5)
	if args.size() > 2:  # harmadik argumentum: egy csendes gondolat csoportja (pl. idle.atkelo) is látsszon
		bo.subtitle.modulate.a = 0.0
		bo._sub_full = ""
		RpThought.say(RpMonologue.pick(String(args[2]), {"ch_id": want}))
		await _wait(4.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "portre_%s.png" % want)
	print("kép: ", out + "portre_%s.png" % want, " (", bo.ch.get("id", "?"), ")")
	get_tree().quit()


func _tap() -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = Vector2(640, 360)
	return e


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
