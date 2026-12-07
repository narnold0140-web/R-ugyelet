extends Node
## Szabó gondolata soha nem csúszhat más szövegre. Minden képernyőn (1280×720-as SubViewportban) kivált egy
## hosszú, kétsoros gondolatot, megvárja, amíg kiíródik, és ellenőrzi, hogy a helye egyetlen látható felirattal,
## gombbal vagy szöveggel sem metsz. Ahol nincs gondolat (telex, irat), ott nem jelenhet meg; beszéd és
## értesítés közben elhalványul; az elavult elmarad; kattintásra eltűnik.
## godot --headless --path . res://tests/rp_thought_test.tscn

const LONG := "Ha a köd tényleg aláírásokon él, akkor én nyolc éve egy jó ebédet fizettem neki, és a számlát sem kértem el soha."

var failed := 0
var vp: SubViewport
var th: RpThought


func _check(ok: bool, msg: String) -> void:
	print(("  OK   " if ok else "  HIBA ") + msg)
	if not ok:
		failed += 1


func _ready() -> void:
	GameState.set_rp_mode(true)
	GameState.reset()
	GameState.night = 3
	Duty.reset()
	vp = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	add_child(vp)

	# Fülke: a beszéd elsőbb, a gondolat az alján, de soha nem egyszerre
	var r := LocationRouter.new()
	r.instant_transitions = true
	vp.add_child(r)
	var bo := Booth.new()
	bo.attach_router(r)
	th = RpThought.new()
	th.blocker = func(): return (bo.visible and bo._sub_full != "" and bo.subtitle.modulate.a > 0.05) or r.notice_label.visible
	th.context_fn = func(): return r.current_id
	r.add_child(th)
	r.start_night(3, "fulke")
	r.set_phase(LocationRouter.Phase.FULKE)
	await _frames(3)
	bo._say("Takács Gyula", "Jó estét kívánok. Szegedre megyek, a lányomhoz, holnap van a születésnapja.")
	RpThought.say(LONG)
	await _frames(20)
	_check(th.text() == "", "beszéd közben a gondolat nem indul")
	bo._sub_full = ""
	bo.subtitle.modulate.a = 0.0
	await _typed()
	_check(th.text() != "" and _free("fülke, beszéd után"), "a fülkében a beszéd helyén, a beszéd után")
	await _shot("fulke")
	bo._say("Takács Gyula", "Köszönöm.")
	await _secs(0.35)
	_check(th.text() == "", "ha megszólalnak, a gondolat elhalványul")
	bo._sub_full = ""
	bo.subtitle.modulate.a = 0.0

	# Router értesítése (Kovács átveszi a pultot): a gondolat vár
	r._notice("Kovács: Menjen csak, százados elvtárs. Itt vagyok a pultnál.")
	RpThought.say(LONG)
	await _frames(20)
	_check(th.text() == "", "az értesítés alatt a gondolat nem indul")
	r.notice_label.visible = false

	# Elavult: másik helyiséghez szólt
	RpThought.say("Ügyeleti szoba gondolat.", "ugyeleti_szoba")
	await _frames(5)
	_check(th.text() == "" and not th.is_showing(), "a másik helyiségnek szóló gondolat elmarad")

	# Időzítés és kattintás
	RpThought.say(LONG)
	await _typed()
	_check(th._hold >= 2.5 and th._hold <= 5.0, "kint maradás 2,5–5 mp (%.1f)" % th._hold)
	var click := InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	th._input(click)
	await _secs(0.35)
	_check(th.text() == "", "kattintásra elhalványul")

	# Telex (Overlay): itt nincs gondolat
	bo.overlay.show_pages([{"style": Overlay.Style.TELEX, "title": "ÁTIRAT", "text": "Próba."}])
	RpThought.say(LONG)
	await _frames(20)
	_check(th.text() == "", "a telex fölött nincs gondolat")
	bo.overlay.skip()
	bo.overlay.visible = false
	await _frames(2)
	th._pending = {}

	# Fegyverszoba (kiadás)
	var room := TextureRect.new()  # mint a booth._rp_armory: a festett fegyverszoba a könyv mögött
	room.texture = BoothEnv._crop_16_9(load("res://art/rp/env/fegyver/fegyver_l0_szoba_nyitva.png"))
	room.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	room.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	room.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bo.add_child(room)
	var a := RpArmory.new()
	bo.add_child(a)
	a.open_for("issue")
	await _case("fegyverszoba")
	a.queue_free()
	room.queue_free()
	await _frames(2)

	# Szemle
	var iv := RpInspectionView.new()
	bo.add_child(iv)
	iv.start()
	await _case("szemle")
	iv.queue_free()
	await _frames(2)

	# Tálca
	Duty.crossings = [RpCrossingSheet.make_entry(GameState.visitor_view(GameState.characters.values()[0]), "let_in", "", "22:10")]
	var tray := RpSheetTray.new()
	tray.night = GameState.night
	bo.add_child(tray)
	await _case("tálca")
	tray.queue_free()
	await _frames(2)

	# Ügyeleti szoba (éjszaka közben)
	r.go_to("ugyeleti_szoba")
	await _frames(4)
	r.notice_label.visible = false  # Kovács értesítése lejárt
	th._pending = {}
	th._full = ""
	await _case("ügyeleti szoba")

	# Torony (riasztás): a linksor lent, a gondolat fent
	r.go_to("fulke")
	r.set_gate("torony_hivas", true, {"sector": "II", "source": "jelzopult"})
	r.go_to("torony")
	await _frames(4)
	r.notice_label.visible = false
	th._pending = {}
	th._full = ""
	await _case("torony")
	var tw := r.view as RpTower
	_check(tw.bodone.is_empty() or tw.bodone_seen == tw.view_rect_pano().has_point(tw._pano_pos(tw.bodone.pos)) or tw.bodone_seen,
		"Bodóné látott-e: a látott képrész szerint")
	if not tw.bodone.is_empty():
		tw.bodone_seen = false
		tw.center = Vector2(tw.view_size().x * 0.5, tw.center.y)  # a panoráma bal széle: Bodóné jobbra, nem látszik
		tw._apply_sway()
		var hidden := not tw.bodone_seen
		tw.set_zoom(true, tw._pano_pos(tw.bodone.pos) * tw.current_zoom())
		tw.center = tw._pano_pos(tw.bodone.pos)
		tw._apply_sway()
		_check(hidden and tw.bodone_seen, "a nem-integetés gondolata csak akkor, ha Bodóné látótérben volt")

	# Kovács az éjszaka első visszatérésekor
	GameState.flags.erase("kovacs_gondolat_n%d" % GameState.night)
	var saved := RpMonologue.pools().duplicate(true)
	RpMonologue._pools = {"kovacs": [{"t": "kovacs"}], "enter.fulke": [{"t": "fulke"}]}
	_check(bo.entry_thought("fulke") == "kovacs" and bo.entry_thought("fulke") == "fulke", "visszatéréskor először Kovácsról, utána a fülkéről")
	RpMonologue._pools = saved

	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)


## Egy képernyő: a gondolat kiíródik, és a helye egyetlen látható szöveggel sem metsz.
func _case(name: String) -> void:
	_reset()
	RpThought.say(LONG)
	await _typed()
	_check(th.text() != "" and _free(name), "%s: a gondolat a szabad helyén (%s)" % [name, th.label_rect()])
	var r := RpThought.slot() as Rect2
	if DisplayServer.get_name() != "headless":  # headless módban a betűk szélessége eltér: a kiférést csak valódi betűvel mérjük
		_check(th.label_rect().size.y <= r.size.y + 1.0 and th._label.get_line_count() <= th._label.get_visible_line_count(),
			"%s: a gondolat egészben kifér (%d sor, %d px betű)" % [name, th._label.get_line_count(), th._label.get_theme_font_size("font_size")])
	if name == "fegyverszoba":  # Dundi kölyke a szekrény tetején alszik: hasonmás-jel, nem takarhatja el
		_check(not th.label_rect().intersects(Rect2(270, 88, 140, 52)), "fegyverszoba: a gondolat nem takarja Dundit")
	await _shot(name)
	th._input(_click())
	await _secs(0.35)


## Igaz, ha a gondolat téglalapja semmilyen látható feliratot vagy gombot nem metsz.
func _free(where: String) -> bool:
	var tr := th.label_rect()
	var hits: Array = []
	_collect(vp, tr, hits)
	for h in hits:
		print("       ütközik (%s): %s %s „%s”" % [where, h.get_class(), h.get_global_rect(), _txt(h).left(40)])
	return hits.is_empty()


func _collect(n: Node, tr: Rect2, hits: Array) -> void:
	for c in n.get_children():
		if c == th:
			continue
		if c is CanvasItem and not (c as CanvasItem).is_visible_in_tree():
			continue
		if c is Control and _txt(c).strip_edges() != "" and (c as Control).modulate.a > 0.05 \
				and (c as Control).get_global_rect().intersects(tr):
			hits.append(c)
		_collect(c, tr, hits)


func _txt(c: Node) -> String:
	if c is Label:
		return (c as Label).text
	if c is Button:
		return (c as Button).text
	if c is RichTextLabel:
		return (c as RichTextLabel).get_parsed_text()
	return ""


## Képernyőkép, ha a futtatás kimeneti mappát kapott (nem headless): godot ... -- <mappa>
func _shot(name: String) -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		return
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in 3:
		await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(args[0].trim_suffix("/") + "/gondolat_%s.png" % name.replace(" ", "_"))


## Tiszta lap: se kint lévő, se várakozó gondolat.
func _reset() -> void:
	th._pending = {}
	th._full = ""
	th._label.modulate.a = 0.0


func _click() -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	return e


func _typed() -> void:  # időre vár (headless futásnál a képkockák nagyon gyorsak)
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 6000:
		if th.text() != "" and th._shown >= th.text().length():
			return
		await get_tree().process_frame


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _secs(s: float) -> void:
	await get_tree().create_timer(s).timeout
