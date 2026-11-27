extends Node
## Füstteszt: végigjátssza a hét éjszakát szkriptből, és ellenőrzi az adatokat,
## a döntések következményeit, az eszközöket és a befejezéseket.
## Futtatás:  godot --headless --path . res://tests/smoke_test.tscn

var main: Node
var failures := 0


func check(cond: bool, label: String) -> void:
	if cond:
		print("  OK   ", label)
	else:
		failures += 1
		printerr("  FAIL ", label)


func _ready() -> void:
	Engine.time_scale = 12.0
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _skip_overlay(booth: Booth) -> void:
	while is_instance_valid(booth) and booth.overlay.visible:
		booth.overlay._queue.clear()
		booth.overlay._next()
		await _frames(2)


func _wait_inspect(booth: Booth) -> bool:
	for i in 600:
		await _frames(1)
		if not is_instance_valid(booth):
			return false
		if booth.overlay.visible:
			await _skip_overlay(booth)
		if is_instance_valid(booth) and not booth.ask_btn.disabled:
			return true
	return false


func _run() -> void:
	var gs = GameState
	gs.delete_save()

	# --- Adatok ---
	check(gs.characters.size() >= 28, "karakterek betöltve (%d)" % gs.characters.size())
	check(gs.nights.size() == 7, "7 éjszaka")
	if FileAccess.file_exists(gs.ENDINGS_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(gs.ENDINGS_PATH))
	for eid in gs.endings:
		var e: Dictionary = gs.endings[eid]
		check(e.pages.size() >= 3, "befejezés-jelenet: %s (%d oldal)" % [eid, e.pages.size()])
	check(gs.diary.size() >= 12, "Vida naplója betöltve (%d oldal)" % gs.diary.size())
	var ids := {}
	for id in gs.characters:
		var c: Dictionary = gs.characters[id]
		ids[c.name] = true
		check(c.questions.size() == 3 and c.has("greeting") and c.has("outcomes"), "teljes karakter: " + id)
		check(c.has("special") and String(c.special.button) != "", "egyedi próba: " + id)
		for doc in c.get("documents", []):
			check(doc.get("fields", []).size() >= 6, "részletes irat: %s – %s" % [id, doc.type])
	check(ids.size() == gs.characters.size(), "minden karakter neve egyedi")
	var missing := []
	for id in gs.characters:
		if not ResourceLoader.exists("res://art/characters/%s.png" % id):
			missing.append(id)
	check(missing.is_empty(), "minden karakternek van festett portréja %s" % str(missing))
	for p in ["res://art/env/interior.png", "res://art/env/outside.jpg", "res://art/props/cat_sit.png", "res://art/props/radio.png"]:
		check(ResourceLoader.exists(p), "kép: " + p)
	check(gs.documents_valid(gs.characters.kardos_ilona), "Kardos iratai érvényesek")
	check(not gs.documents_valid(gs.characters.rozi_neni) or gs.night > 99, "Rozi néni irata lejárt")
	check(not gs.documents_valid(gs.characters.tucsok), "Tücsöknek nincs irata")

	# --- Feltételes utazók ---
	gs.reset()
	gs.night = 5
	gs.decisions = {"varga_pal": "let_in"}
	check(not gs.visitors_for_night(5).any(func(c): return c.id == "varga_palne"), "Varga Pálné nem jön, ha a férje hazaért")
	gs.decisions = {"varga_pal": "return"}
	check(gs.visitors_for_night(5).any(func(c): return c.id == "varga_palne"), "Varga Pálné jön, ha a férjét visszaküldted")
	gs.decisions = {"halasz_mihaly": "let_in"}
	check(gs.is_hasonmas(gs.characters.juliska) == true, "Juliska Hasonmás, ha a halászt beengedted")
	gs.decisions = {"halasz_mihaly": "return"}
	check(gs.is_hasonmas(gs.characters.juliska) == false, "Juliska ember, ha a halászt visszaküldted")

	# --- Visszairányítás oka ---
	gs.reset()
	gs.decide(gs.characters.tucsok, gs.Decision.RETURN, "A")
	check(gs.violations == 0, "Tücsök, A (nincs irat): helyes indoklás")
	gs.decide(gs.characters.kardos_ilona, gs.Decision.RETURN, "B")
	check(gs.violations == 1, "Kardos, B (lejárt irat): hibás indoklás, szabálysértés")
	check(" ".join(gs.pending_telex).contains("KARDOS ILONA") and " ".join(gs.pending_telex).contains("NEM FELEL MEG"), "a reggeli telex idézi az okot")
	check(" ".join(gs.truth_lines()).contains("nincs úti okmánya"), "az igazság-oldalon az ok is látszik")

	# --- Ismételt kérdés ---
	gs.reset()
	var rep_n := 0
	for c in gs.characters.values():
		rep_n += 1 if c.has("repeat") else 0
	check(rep_n == 10, "10 karakternek saját ismétlési reakciója van (%d)" % rep_n)
	check(Booth.repeat_answer(gs.characters.kardos_ilona, "X", 1) == "X", "első kérdésre a sima válasz")
	check(Booth.repeat_answer(gs.characters.kardos_ilona, "X", 2).begins_with("Másodszor mondom") and Booth.repeat_answer(gs.characters.kardos_ilona, "X", 2).ends_with("X"), "Kardos: saját reakció 2. alkalommal")
	check(not Booth.repeat_answer(gs.characters.kardos_ilona, "X", 3).contains("X"), "Kardos: 3. alkalommal már nem válaszol")
	gs.decisions = {"halasz_mihaly": "return"}
	var r2 := Booth.repeat_answer(gs.characters.juliska, "X", 2)
	check(r2.ends_with(" X") and Booth.REPEAT_2.any(func(t): return r2.begins_with(t)), "ember: 2. alkalommal frusztrált + válasz")
	check(Booth.REPEAT_3.has(Booth.repeat_answer(gs.characters.juliska, "X", 3)), "ember: 3. alkalommal ingerült")
	gs.decisions = {"halasz_mihaly": "let_in"}
	check(Booth.repeat_answer(gs.characters.juliska, "X", 2) == "…\n\nX", "Hasonmás: elhúzza, szóról szóra ugyanaz")
	gs.decisions = {}
	check(gs.intro_pages().size() >= 6, "bevezető oldalai (%d)" % gs.intro_pages().size())
	for ip in gs.intro_pages():
		if ip.has("image"):
			check(ResourceLoader.exists(ip.image), "bevezető kép: " + String(ip.image))

	# --- Befejezés-logika ---
	gs.reset()
	gs.decisions = {"postas_kalman": "isolate", "anya": "let_in"}
	check(gs.compute_ending() == "anya", "titkos befejezés: Anya")
	gs.decisions = {"postas_kalman": "let_in", "anya": "let_in"}
	check(gs.compute_ending() == "kicserelt_falu", "a postást beengedve anya Hasonmás → kicserélt falu")
	gs.decisions = {"halasz_mihaly": "return"}
	gs.night = 2
	check(gs.letter_for_night().text.contains("lámpást"), "2. levél: a visszaküldött halász után Juliska a lámpást teszi ki")
	gs.decisions = {"halasz_mihaly": "let_in"}
	check(gs.letter_for_night().text.contains("kopogott"), "2. levél: a beengedett halász után kopogtak Juliskánál")
	gs.night = 1
	gs.decisions = {"anya": "isolate"}
	check(gs.compute_ending() == "uj_ellenor", "anyát átadva → az új Ellenőr")
	gs.reset()
	gs.guilt = 4
	check(gs.compute_ending() == "kod", "sok visszaküldött ember → A Köd")
	gs.reset()

	# --- Játék indítása ---
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _frames(3)
	main._start(true)
	var booth: Booth = main.booth
	await _frames(2)
	check(booth.overlay.visible and booth.overlay._title == String(gs.intro_pages()[0].title), "új játéknál a bevezető indul")
	check(booth.overlay._skip_btn.visible, "a bevezető kihagyható")
	booth.overlay.skip()
	await _frames(2)
	check(booth.overlay.visible and booth.overlay._title == "1. ÉJSZAKA", "kihagyás után az 1. éjszaka jön")
	check(not booth.overlay._skip_btn.visible, "az éjszakai oldalak nem kihagyhatók")
	await _skip_overlay(booth)

	# 1. éjszaka, kézzel: Halász → vissza (Hasonmás), Kardos → be, Tücsök → elkülönít, Varga → be
	var plan := {"halasz_mihaly": "return", "kardos_ilona": "let_in", "tucsok": "isolate", "varga_pal": "let_in"}
	var seen := 0
	while gs.night == 1:
		if not await _wait_inspect(booth) or gs.night != 1:
			break
		var id: String = booth.ch.id
		if id == "halasz_mihaly":
			check(booth.visitor != null and booth.visitor.late_shadow, "Halász árnyéka késik")
			booth._tool_documents()
			await _frames(2)
			check(booth.doc_view.visible and booth.doc_view.docs.size() == 1, "iratnézet megnyílt")
			check(gs.diary_has_new(), "új naplóoldal jelzése")
			booth._open_diary()
			check(booth.overlay.visible and not gs.diary_has_new(), "napló megnyílt, olvasottnak jelölve")
			booth.overlay._queue.clear()
			booth.overlay._next()
			booth._open_diary()  # újra: már nincs új oldal → a legutolsón nyílik
			var last: String = booth.overlay._title
			check(last.ends_with(String(gs.diary_entries()[-1].date)), "napló: a legutolsó oldalon nyílik")
			booth.overlay._prev()
			check(booth.overlay._title != last, "napló: « Előző lapoz vissza")
			booth.overlay._next()
			check(booth.overlay._title == last, "napló: Tovább ugyanoda vissza")
			booth.overlay._queue.clear()
			booth.overlay._next()
			check(booth.doc_view._photo != null, "igazolványkép a portréból")
			booth.doc_view.close()
			booth._tool_special()
			check(booth._sub_full.contains("1977. 11. 02."), "egyedi próba: a szárítás felfedi a dátumot")
			booth._tool_breath()
			var closed := false
			for i in 120:
				await _frames(1)
				closed = closed or not booth.env.sash_open
			check(closed, "lehelet-próba: az ablak becsukódik")
			check(booth.env.breath_layer.get_child_count() == 0, "Hasonmás: nincs pára az üvegen")
			while booth.breath_testing:
				await _frames(1)
			check(booth.env.sash_open, "lehelet-próba után az ablak újra nyitva")
			booth._on_prop("cat")
			check(gs.comfort == 1, "Dagi megsimogatva")
		if id == "kardos_ilona":
			check(booth._sub_sticky, "a köszönés kint marad")
			var qb: Button = booth.questions_panel.get_child(0)
			qb.pressed.emit()
			qb.pressed.emit()
			check(booth.asked.get(0) == 2 and not qb.disabled, "a kérdés újra feltehető")
			check(booth._sub_full.begins_with("Másodszor mondom"), "ismételt kérdésre Kardos reagál")
			booth._on_prop("radio")
			await _frames(1)
			check(booth.subtitle.modulate.a > 0.9, "a rádió szövege látszik")
			booth._read_until = Time.get_ticks_msec() - 1000
			await _frames(2)
			check(booth.subtitle.modulate.a < 0.01, "olvasási idő után a felirat eltűnik")
			booth._tool_breath()
			var puff_seen := false
			for i in 200:
				await _frames(1)
				puff_seen = puff_seen or booth.env.breath_layer.get_child_count() > 0
			check(puff_seen, "ember: pára az üvegen (a csukott táblán)")
			while booth.breath_testing:
				await _frames(1)
		booth._decide(plan.get(id, "let_in"))
		seen += 1
		await _frames(5)
	check(seen == 4, "1. éjszaka: 4 látogató")
	check(gs.guilt == 0 and gs.replaced == 0 and gs.isolated == 1, "1. éj számlálói (bűntudat 0, kicserélt 0, elkülönített 1)")
	check(gs.violations == 0, "nincs szabálysértés")
	check(gs.pending_news.size() > 0 or gs.night == 2, "hírek a következő reggelre")

	# A többi éjszaka: mindenkit beengedünk → kicserélt falu
	var result := {"ending": ""}
	main.booth.game_over.connect(func(e): result.ending = e)
	var guard := 0
	await _wait_inspect(booth)
	while result.ending == "" and guard < 60:
		guard += 1
		if not await _wait_inspect(booth):
			break
		if booth.ch.id == "menyasszony":
			check(gs.decisions.get("kerekes_jani") == "let_in", "a Menyasszony csak a vőlegény után jön")
		booth._decide("let_in")
		await _frames(5)
	for i in 300:
		if result.ending != "" or not is_instance_valid(booth):
			break
		if booth.overlay.visible:
			await _skip_overlay(booth)
		await _frames(1)
	check(gs.replaced >= 3, "beengedett Hasonmások: %d" % gs.replaced)
	check(result.ending == "kicserelt_falu", "befejezés: %s" % result.ending)
	check(result.ending in gs.endings_found(), "a befejezés felfedezettként mentve")
	var vp: Array = gs.village_pages()
	check(vp.size() >= 4 and String(vp[0]).contains("Halászék") and String(vp[0]).contains("Kicserélt háztartások"), "Röszke állapota a döntésekből (%d oldal)" % vp.size())
	check(gs.truth_lines().size() >= 24, "az igazság-oldal minden döntést felsorol (%d)" % gs.truth_lines().size())
	check(not gs.has_save(), "a mentés törlődött a játék végén")

	print("\n", "MINDEN RENDBEN" if failures == 0 else "%d HIBA" % failures)
	get_tree().quit(1 if failures > 0 else 0)
