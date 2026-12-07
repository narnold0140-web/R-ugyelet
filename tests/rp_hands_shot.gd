extends Node
## Szabó keze a pult közelképén (nem headless), rögzített 1280×720-as SubViewportban:
## godot --path . res://tests/rp_hands_shot.tscn -- <kimeneti_mappa> [karakter_id]
## Két kép: kezek_celzas.png (az árnyék a lap fölött), kezek_pecset.png (ütés után, a lenyomat a lapon).

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := (args[0] if args.size() > 0 else "user://").trim_suffix("/") + "/"
	GameState.set_rp_mode(true)
	GameState.reset()
	GameState.night = 2
	var ids: Array = GameState.characters.keys()
	var id := String(args[1]) if args.size() > 1 else String(ids[0])
	var who: Dictionary = GameState.visitor_view(GameState.characters[id])
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var hands := RpHands.new()
	vp.add_child(hands)
	await get_tree().process_frame
	var entry := RpCrossingSheet.make_entry(who, "return", "B", "23:40")
	hands._open_stage(who, entry)
	hands._sheet.position = RpHands.SHEET_AT - RpCrossingSheet.SHEET * 0.5
	var target: Vector2 = hands._stamp_point()
	hands._hand_base = target - RpHands.HAND_GRIP * RpHands.HAND_SCALE + Vector2(0, 24)
	hands._hand.visible = true
	hands._shadow_state = Motion.stamp_state(0.35)
	hands._shadow.queue_redraw()
	await _shot(vp, out + "kezek_celzas.png")
	hands._shadow_state = {}
	hands._shadow.queue_redraw()
	hands._hand_base = target - RpHands.HAND_GRIP * RpHands.HAND_SCALE + Vector2(0, 520)
	hands._sheet.show_stamp(true)
	await _shot(vp, out + "kezek_pecset.png")
	Duty.crossings = [RpCrossingSheet.make_entry(who, "let_in", "", "22:10")]  # a tálca két lappal
	Duty.crossings.append(entry)
	hands._stage.visible = false
	var tray := RpSheetTray.new()
	tray.night = GameState.night
	vp.add_child(tray)
	await _shot(vp, out + "talca.png")
	print("kész: ", out, " (", id, ")")
	get_tree().quit()


func _shot(vp: SubViewport, path: String) -> void:
	for i in 4:
		await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(path)
