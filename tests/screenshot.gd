extends Node
## Képernyőkép: godot --path . res://tests/screenshot.tscn -- <out.png> [éjszaka] [látogató-index] [menu|docs|letter]

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://shot.png"
	var night := int(args[1]) if args.size() > 1 else 1
	var vi := int(args[2]) if args.size() > 2 else 0
	var mode := args[3] if args.size() > 3 else ""
	var arg_key := args[4] if args.size() > 4 else "let_in"
	GameState.set_language("en" if "en" in args else "hu")
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if mode == "menu":
		if "full" in args:  # mentéssel és felfedezett befejezéssel: a leghosszabb főmenü
			GameState.save("auto")
			GameState.record_ending("hajnal")
			main._show_menu()
			await get_tree().create_timer(0.3).timeout
		await _shot(out)
		return
	GameState.reset()
	GameState.night = night
	GameState.visitor_index = vi
	GameState.quota_left = GameState.night_data().quota
	if mode == "door":  # az ajtó fénye 0, 2, 4, 6, 9 átadásnál: <out>_<n>.png
		main._start()
		await get_tree().create_timer(0.3).timeout
		var bo: Booth = main.booth
		bo.overlay.skip()
		for n in [0, 2, 4, 6, 9]:
			GameState.isolated = n
			bo.env.update_counters(GameState)
			await get_tree().create_timer(0.6).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out.replace(".png", "_%d.png" % n))
		for i in 80:
			if not bo.ask_btn.disabled:
				break
			await get_tree().create_timer(0.25).timeout
		await get_tree().create_timer(4.0).timeout
		GameState.decisions = {"kardos_ilona": "isolate"}
		bo._behind_door()
		await get_tree().create_timer(1.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.replace(".png", "_peep.png"))
		get_tree().quit()
		return
	if mode == "mornings":  # minden reggel minden eseménye külön képbe: <out>_n<éj>_<i>.png
		var gs = GameState
		gs.roll(11)
		gs.quota_left = 9
		main._start()
		await get_tree().create_timer(0.3).timeout
		var bo: Booth = main.booth
		bo.overlay.skip()
		var cyc := 0
		for nn in range(1, 7):
			gs.night = nn
			gs.visitor_index = 0
			gs.quota_left = 9
			while not gs.current_visitor().is_empty():
				var c: Dictionary = gs.current_visitor()
				var tw: Array = c.get("twins", [])
				if tw.is_empty():
					gs.decide(c, [0, 1, 2, 0][cyc % 4], "E")
				else:
					gs.decide(gs.characters[tw[0]], 0, "E", false)
					gs.decide(gs.characters[tw[1]], 1, "E")
				cyc += 1
			var evs: Array = gs.morning_events(gs.take_news())
			var pages := []
			for ev in evs:
				print("N%d | %s | %s | %s" % [nn, ev.name, ev.place, String(ev.text).replace("\n", " / ")])
				pages.append({"style": Overlay.Style.EVENT, "title": ev.name, "subtitle": ev.place, "text": ev.text, "portrait": ev.portrait})
			bo.overlay.show_pages(pages)
			var i := 1
			while bo.overlay.visible:
				bo.overlay._shown = 9999.0
				await get_tree().create_timer(0.25).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(out.replace(".png", "_n%d_%d.png" % [nn, i]))
				i += 1
				bo.overlay._next()
		get_tree().quit()
		return
	if mode == "night2":  # 2. éjszaka eleje valódi hírekkel: minden oldal, a fülke, a rádió, a menü
		var gs = GameState
		gs.roll(7)
		for id in ["halasz_mihaly", "kardos_ilona", "tucsok", "varga_pal"]:
			var d: int = {"halasz_mihaly": 1, "kardos_ilona": 0, "tucsok": 2, "varga_pal": 0}[id]
			gs.visitor_index = 0
			gs.decide(gs.characters[id], d, "E")
		gs.night = 2
		gs.visitor_index = 0
		gs.letters_log = [{"title": "Levél anyádtól – 1978. november 10.", "text": "Andriskám!\nEgyél rendesen.", "genuine": true}]
		gs.log_radio_chatter(gs.routine_chatter())
	if mode == "reversed":  # fordított éjszaka: az első kérdés a választógombokkal
		gs_rev_setup()
		main._start(false)
		var bo: Booth = main.booth
		for i in 200:
			if bo.overlay.visible:
				bo.overlay.skip()
			bo._read_until = mini(bo._read_until, Time.get_ticks_msec())
			if bo._lamp_panel != null:
				break
			await get_tree().create_timer(0.1).timeout
		await get_tree().create_timer(0.4).timeout
		await _shot(out)
		return
	main._start(mode == "intro")
	var booth: Booth = main.booth
	await get_tree().create_timer(0.3).timeout
	if mode == "night2":
		var n := 1
		while booth.overlay.visible:
			booth.overlay._shown = 9999.0
			await get_tree().create_timer(0.4).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out.replace(".png", "_p%d.png" % n))
			n += 1
			booth.overlay._next()
		for i in 120:
			if not booth.ask_btn.disabled:
				break
			await get_tree().create_timer(0.25).timeout
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.replace(".png", "_booth.png"))
		booth.show_radio_log()
		booth.overlay._history.clear()
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.replace(".png", "_radio.png"))
		booth.overlay.skip()
		booth._open_menu()
		await get_tree().create_timer(2.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.replace(".png", "_menu.png"))
		get_tree().paused = false
		get_tree().quit()
		return
	if mode == "intro":  # a bevezető minden oldala: <out>_1.png …
		var n := 1
		while booth.overlay.visible and booth.overlay._title != "1. ÉJSZAKA":
			booth.overlay._shown = 9999.0
			await get_tree().create_timer(0.3).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out.replace(".png", "_%d.png" % n))
			n += 1
			booth.overlay._next()
		get_tree().quit()
		return
	if mode == "letter":
		await get_tree().create_timer(2.5).timeout
		await _shot(out)
		return
	while booth.overlay.visible:
		booth.overlay._queue.clear()
		booth.overlay._next()
		await get_tree().process_frame
	for i in 80:  # megvárjuk, amíg a látogató megérkezik és lehet vizsgálni
		if not booth.ask_btn.disabled:
			break
		await get_tree().create_timer(0.25).timeout
	await get_tree().create_timer(0.5).timeout
	if mode == "groupleave":  # csoport: az első tag döntése után ő elindul, a többi marad
		var keys := String(arg_key).split(",")
		for k in keys:  # több döntés egymás után (vesszővel): pl. isolate,let_in
			booth._decide(k)
			await get_tree().create_timer(1.6).timeout
	if mode == "rules":  # az átirat második oldala: a szabályzat (teljesen kiírva)
		booth._on_prop("telex")
		booth.overlay._next()
		booth.overlay._shown = 99999.0
		await get_tree().create_timer(0.3).timeout
		booth.overlay._scroll_target = booth.overlay.max_scroll()  # a lap alja: a több okra vonatkozó szabály
		booth.overlay._scroll = booth.overlay._scroll_target
		await get_tree().create_timer(0.3).timeout
	if mode == "cigiconfirm":  # foglalt hely felülírásának megerősítése a bélyegző mellett
		GameState.save("2")
		booth._open_menu()
		await get_tree().create_timer(1.5).timeout
		var nb: VBoxContainer = booth._menu_book.get_children().filter(func(n): return n is VBoxContainer)[0]
		booth._save_slot("2", nb.get_child(3))
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out)
		GameState.delete_all_saves()
		get_tree().paused = false
		get_tree().quit()
		return
	if mode == "cigi":  # rágyújtás képsorozat: <out>_1 … _4 (0,05 / 0,12 / 0,45 / 1,6 mp)
		booth._open_menu()
		var tprev := 0.0
		var k := 1
		for tt in [0.05, 0.12, 0.45, 1.6]:
			await get_tree().create_timer(tt - tprev).timeout
			tprev = tt
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out.replace(".png", "_%d.png" % k))
			k += 1
		get_tree().paused = false
		get_tree().quit()
		return
	if mode == "stamp":  # a pecsét lecsapása: <out>_1 (0,13 mp, tintagyűrű), _2 (0,2 mp)
		booth._decide(arg_key)
		var tprev := 0.0
		var k := 1
		for tt in [0.13, 0.2]:
			await get_tree().create_timer(tt - tprev).timeout
			tprev = tt
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out.replace(".png", "_%d.png" % k))
			k += 1
		get_tree().quit()
		return
	if mode == "docin":  # az irat becsúszás közben (0,06 mp)
		booth._tool_documents()
		await get_tree().create_timer(0.06).timeout
	if mode == "askback":  # az utazó visszakérdez rólad (Ők is kérdeznek)
		booth._read_until = Time.get_ticks_msec()
		booth._ask_back(booth.ch)
		await get_tree().create_timer(0.8).timeout
	if mode == "reason":
		booth._ask_reason()
		await get_tree().create_timer(0.3).timeout
	if mode == "docs":
		booth._tool_documents()
		await get_tree().create_timer(0.3).timeout
	if mode == "kartotek":
		booth._tool_kartotek()
		await get_tree().create_timer(0.3).timeout
	if mode == "alldocs":  # minden karakter minden irata: <out>_<id>_<n>.png
		var dv: DocumentView = booth.doc_view
		for id in GameState.characters:
			var c: Dictionary = GameState.characters[id]
			if c.get("documents", []).is_empty():
				continue
			dv.open(c, GameState.tells(c), true, GameState.date_string(), false)
			for k in c.documents.size():
				await get_tree().create_timer(0.3).timeout
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.get_region(Rect2i(16, 12, 1248, 594)).save_png(out.replace(".png", "_%s_%d.png" % [id, k]))
				dv._page(1)
			dv.close()
		get_tree().quit()
		return
	if mode == "ending":  # befejezés: <out>_1 az első jelenet-oldal, _2 az igazság-oldal
		GameState.decisions = {"halasz_mihaly": "let_in", "kardos_ilona": "return", "tucsok": "isolate", "rozi_neni": "return",
			"barany_geza": "return", "vida_ferenc": "isolate", "postas_kalman": "isolate", "anya": "let_in"}
		GameState.guilt = 2
		GameState.visitor_index = 99
		booth.end_night()
		await get_tree().create_timer(0.3).timeout
		booth.overlay._shown = 9999.0
		await get_tree().create_timer(3.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.replace(".png", "_1.png"))
		for i in 4:
			booth.overlay._next()
		booth.overlay._shown = 9999.0
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.replace(".png", "_2.png"))
		get_tree().quit()
		return
	if mode == "diaryall":  # minden naplóoldal külön képbe: <out>_01.png …
		booth._open_diary()
		var i := 1
		while booth.overlay.visible:
			booth.overlay._shown = 9999.0
			await get_tree().create_timer(0.2).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out.replace(".png", "_%02d.png" % i))
			i += 1
			booth.overlay._next()
		get_tree().quit()
		return
	if mode == "diary":
		booth._open_diary()
		for i in 4:
			booth.overlay._next()
		booth.overlay._shown = 9999.0
		await get_tree().create_timer(0.5).timeout
	if mode == "special":
		booth._tool_special()
		await get_tree().create_timer(4.0).timeout
	await _shot(out)


func _shot(out: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()


func gs_rev_setup() -> void:
	GameState.decisions = {"lukacs_andras": "let_in", "bodo_andras": "return"}
	GameState.flags["leak_heg"] = true
	GameState.night = 7
	GameState.visitor_index = 0
