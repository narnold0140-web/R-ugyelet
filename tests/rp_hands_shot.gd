extends Node
## Szabó keze a pult közelképén (nem headless), rögzített 1280×720-as SubViewportban:
## godot --path . res://tests/rp_hands_shot.tscn -- <kimeneti_mappa> [karakter_id]
## Képek: kezek_tinta.png (a tintapárnán), kezek_celzas.png (magasan a lap fölött, árnyékkal),
## kezek_pecset.png (az ütés pillanata), kezek_kupac.png (a lenyomat, a kupacon 2 korábbi lap), talca.png.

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
	Duty.crossings = []
	for k in ["let_in", "isolate"]:  # két korábbi lap az éjszakából: a kupac
		Duty.crossings.append(RpCrossingSheet.make_entry(who, k, "", "22:10"))
	var entry := RpCrossingSheet.make_entry(who, "return", "B", "23:40")
	hands._open_stage(who, entry)
	hands._sheet.position = RpHands.SHEET_AT - RpCrossingSheet.SHEET * 0.5
	hands._right.visible = true
	hands._grip_at = RpHands.INKPAD
	hands._lift = 0.0
	hands._tilt = 2.0
	await _shot(vp, out + "kezek_tinta.png")
	hands._tilt = 0.0
	hands._grip_at = hands._stamp_point()
	hands._lift = 130.0
	await _shot(vp, out + "kezek_celzas.png")
	hands._lift = 0.0
	await _shot(vp, out + "kezek_pecset.png")
	hands._sheet.show_stamp(true)
	hands._tilt = -3.0
	hands._lift = 40.0
	await _shot(vp, out + "kezek_felemel.png")
	hands._right.visible = false
	hands._left_nudge = 36.0
	await _shot(vp, out + "kezek_kupac.png")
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
