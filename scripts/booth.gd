extends Control
class_name Booth
## A játék magja: egy éjszaka menete a fülkében.
## telex/levél/hírek → látogatók (vizsgálat, döntés) → hajnal → következő éjszaka.

signal game_over(ending_id: String)
signal quit_to_menu

const GS_DECISION := {"let_in": 0, "return": 1, "isolate": 2}

var env: BoothEnv
var visitor: Visitor
var overlay: Overlay
var doc_view: DocumentView
var subtitle: Label
var speaker: Label
var top_label: Label
var tools_box: HBoxContainer
var ask_btn: Button
var questions_panel: VBoxContainer
var stamps_box: HBoxContainer
var _hud: ColorRect   ## az alsó sáv (R2); a Rautópályában rejtett, a tárgyak a gombok
var _left_btns: Array = []   ## a bal oldali gombok (Cigi szünet, Átirat, Rádiónapló): rp módban rejtve
var prop_hints: RpPropHints  ## rp: a kezelhető tárgyak jelölése (rámutatáskor fény és név)
var hands: RpHands          ## rp: Szabó keze (pislogás, pult-közelkép, átkelési lap)
var router: LocationRouter   ## rp: ajtós navigáció (null az R2-ben és a teszteknél, ha nincs bekötve)
var _names_flashed := false
var stamp_btns := {}
var tool_btns := {}
var sub_bg: Panel
var diary_btn: Button
var radio_btn: Button
var reason_panel: VBoxContainer
var _read_until := 0
var breath_testing := false
var stamp_fx: Label

var ch: Dictionary = {}
var tells_now: Dictionary = {}
var asked := {}
var busy := false
var flashlight_mode := false
var _sub_full := ""
var _sub_shown := 0.0
var _twin_step := 0          ## ikreknél: hányadik nővérről döntöttél már
var _twin_keys := []
var _radio_busy := false
var _chatter_skip := false   ## koppintás a rádióra forgalmazás közben: a hátralévő sorok kimaradnak
var _sub_speed := 55.0
var radio_sub: Label             ## a rádió saját sávja
var _radio_text := ""
var _radio_shown := 0.0
var _last_input_ms := 0
var _last_chatter_ms := 0
var _idle_tick := 0.0
var _thought_said := false   ## rp: az átkelőnél már elhangzott-e csendes gondolat (átkelőnként legfeljebb egy)
const THOUGHT_IDLE_MS := 20000
const IDLE_TOPICS := ["idle.hivatal", "idle.erika", "idle.1978", "idle.atkelo"]
var _peep: TextureRect       ## kémlelőnyílás: az átadott utazó elmosódott képe
var _peep_on := false
var _last_door_line := ""
var menu_panel: Control
var _sub_sticky := false  ## a köszönés kint marad; minden más olvasásnyi ideig látszik

const REPEAT_2 := ["Már mondtam.", "Megint?", "Nem hallotta?", "Ahogy az előbb is mondtam."]
const REPEAT_3 := ["Ezt már háromszor kérdezte. Vagy engedjen át, vagy küldjön vissza.",
	"Nem mondok mást, akárhányszor kérdezi.", "Fázom. Döntsön már."]


func _ready() -> void:
	_last_input_ms = Time.get_ticks_msec()
	_last_chatter_ms = Time.get_ticks_msec()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	env = BoothEnv.new()
	add_child(env)
	env.prop_tapped.connect(_on_prop)
	env.window_dragged.connect(_on_window_drag)
	env.window_released.connect(func():
		if flashlight_mode and visitor:
			pass)
	_build_ui()
	doc_view = DocumentView.new()
	add_child(doc_view)
	overlay = Overlay.new()
	add_child(overlay)
	overlay.page_shown.connect(_on_page_music)
	overlay.finished.connect(func(): _on_page_music({}))
	GameState.changed.connect(_refresh_ui)


# --- UI ---------------------------------------------------------------------

func _build_ui() -> void:
	top_label = Label.new()
	top_label.position = Vector2(280, 6)
	top_label.size = Vector2(720, 44)
	top_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_label.add_theme_font_size_override("font_size", 26)
	top_label.add_theme_color_override("font_color", Color(0.85, 0.82, 0.72))
	top_label.add_theme_constant_override("outline_size", 6)
	top_label.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(top_label)

	_hud = ColorRect.new()
	_hud.position = Vector2(0, 614)
	_hud.size = Vector2(1280, 106)
	_hud.color = Color(0.03, 0.035, 0.03, 0.9)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud)
	sub_bg = Panel.new()
	sub_bg.position = Vector2(250, 492)
	sub_bg.size = Vector2(780, 118)
	sub_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.04, 0.04, 0.82)
	sb.set_corner_radius_all(4)
	sub_bg.add_theme_stylebox_override("panel", sb)
	add_child(sub_bg)
	speaker = Label.new()
	speaker.position = Vector2(266, 494)
	speaker.add_theme_font_size_override("font_size", 23)
	speaker.add_theme_color_override("font_color", Color(0.85, 0.65, 0.4))
	add_child(speaker)
	subtitle = Label.new()
	subtitle.position = Vector2(266, 522)
	subtitle.size = Vector2(750, 86)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 24)
	subtitle.add_theme_color_override("font_color", Color(0.9, 0.88, 0.8))
	add_child(subtitle)

	# Alsó sáv: eszközök | kérdezés | pecsétek
	tools_box = HBoxContainer.new()
	tools_box.position = Vector2(16, 626)
	tools_box.add_theme_constant_override("separation", 8)
	add_child(tools_box)
	tool_btns.documents = _btn(tools_box, tr("Iratok"), _tool_documents)
	tool_btns.breath = _btn(tools_box, tr("Lehelet"), _tool_breath)
	tool_btns.flashlight = _btn(tools_box, tr("Lámpa"), _tool_flashlight, true)
	tool_btns.kartotek = _btn(tools_box, tr("Kartoték"), _tool_kartotek)
	# karakterenként egyedi próba (data/characters.json → special)
	tool_btns.special = Button.new()
	tool_btns.special.position = Vector2(16, 520)
	tool_btns.special.custom_minimum_size = Vector2(226, 88)
	tool_btns.special.add_theme_font_size_override("font_size", 20)
	tool_btns.special.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tool_btns.special.pressed.connect(_tool_special)
	add_child(tool_btns.special)
	reason_panel = VBoxContainer.new()
	reason_panel.position = Vector2(250, 60)
	reason_panel.size = Vector2(780, 440)
	reason_panel.visible = false
	reason_panel.add_theme_constant_override("separation", 6)
	add_child(reason_panel)
	var rl := Label.new()
	rl.text = tr("A visszairányítás oka:")
	rl.add_theme_font_size_override("font_size", 26)
	rl.add_theme_color_override("font_outline_color", Color.BLACK)
	rl.add_theme_constant_override("outline_size", 8)
	reason_panel.add_child(rl)
	for code in GameState.REASONS:
		var rb := Button.new()
		rb.text = "%s – %s" % [code, tr(GameState.REASONS[code])]
		rb.custom_minimum_size = Vector2(780, 56)
		rb.add_theme_font_size_override("font_size", 25)
		rb.pressed.connect(_decide.bind("return", code))
		reason_panel.add_child(rb)
	var cancel := Button.new()
	cancel.text = tr("Mégse")
	cancel.custom_minimum_size = Vector2(780, 56)
	cancel.pressed.connect(func(): reason_panel.visible = false)
	reason_panel.add_child(cancel)
	diary_btn = Button.new()
	diary_btn.position = Vector2(16, 424)
	diary_btn.custom_minimum_size = Vector2(226, 84)
	diary_btn.add_theme_font_size_override("font_size", 21)
	diary_btn.pressed.connect(_open_diary)
	add_child(diary_btn)
	radio_btn = Button.new()
	radio_btn.position = Vector2(16, 330)
	radio_btn.custom_minimum_size = Vector2(226, 84)
	radio_btn.add_theme_font_size_override("font_size", 21)
	radio_btn.pressed.connect(show_radio_log)
	add_child(radio_btn)

	var telex_btn := Button.new()
	telex_btn.text = tr("Átirat")
	telex_btn.custom_minimum_size = Vector2(130, 56)
	telex_btn.position = Vector2(146, 8)
	telex_btn.add_theme_font_size_override("font_size", 22)
	telex_btn.pressed.connect(func(): _on_prop("telex"))
	add_child(telex_btn)

	ask_btn = Button.new()
	ask_btn.text = tr("Kérdezés")
	ask_btn.custom_minimum_size = Vector2(170, 80)
	ask_btn.position = Vector2(566, 626)
	ask_btn.pressed.connect(func(): questions_panel.visible = not questions_panel.visible)
	add_child(ask_btn)
	questions_panel = VBoxContainer.new()
	questions_panel.position = Vector2(250, 228)
	questions_panel.size = Vector2(780, 260)
	questions_panel.visible = false
	questions_panel.add_theme_constant_override("separation", 6)
	add_child(questions_panel)

	stamps_box = HBoxContainer.new()
	stamps_box.position = Vector2(760, 618)
	stamps_box.add_theme_constant_override("separation", 8)
	add_child(stamps_box)
	stamp_btns.let_in = _stamp(Color(0.25, 0.45, 0.25), tr("BELÉPTETEM"), func(): _decide("let_in"))
	stamp_btns["return"] = _stamp(Color(0.55, 0.18, 0.15), tr("VISSZA-
IRÁNYÍTOM"), _ask_reason)
	stamp_btns.isolate = _stamp(Color(0.12, 0.12, 0.12), tr("ELKÜLÖNÍTETT
ELLENŐRZÉS"), func(): _decide("isolate"))

	stamp_fx = Label.new()  # bal felső horgony: a középre horgonyzott felirat a fülke átméretezésekor kicsúszott
	stamp_fx.position = Vector2(340, 160)
	stamp_fx.size = Vector2(600, 140)
	stamp_fx.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamp_fx.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stamp_fx.add_theme_font_size_override("font_size", 64)
	stamp_fx.modulate.a = 0.0
	stamp_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stamp_fx)
	radio_sub = Label.new()
	radio_sub.position = Vector2(690, 392)
	radio_sub.size = Vector2(440, 54)
	radio_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	radio_sub.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	radio_sub.add_theme_font_size_override("font_size", 19)
	radio_sub.add_theme_color_override("font_color", Color(1.0, 0.82, 0.5))
	radio_sub.add_theme_constant_override("outline_size", 6)
	radio_sub.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.02))
	radio_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(radio_sub)
	var menu_btn := Button.new()
	menu_btn.text = tr("Cigi szünet")
	menu_btn.position = Vector2(16, 8)
	menu_btn.custom_minimum_size = Vector2(120, 56)
	menu_btn.add_theme_font_size_override("font_size", 20)
	menu_btn.pressed.connect(_open_menu)
	add_child(menu_btn)
	# az Átirat gomb a Cigi szünet után: a felirat hossza nyelvenként más (Smoke Break), ne fedjék egymást
	telex_btn.position.x = menu_btn.position.x + menu_btn.get_combined_minimum_size().x + 8.0
	_left_btns = [menu_btn, telex_btn, radio_btn]
	if GameState.rp_mode:
		_rp_layout()
	_set_inspect_enabled(false)


# --- Cigi szünet: a szolgálati napló (mentés három helyre, kilépés) -------------

const BOOK := Rect2(300, 34, 680, 652)   ## a napló a képernyőn
var _menu_tween: Tween
var _menu_closing := false
var _menu_book: Control
var _menu_dim: ColorRect


## Nyitás: a fülke elsötétül (lehajtod a fejed az asztal fölé), a napló lentről felcsúszik,
## a lap sorai lépcsőzve jelennek meg. Bezárás közben újranyitva onnan fordul vissza, ahol tart.
func _open_menu() -> void:
	get_tree().paused = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	Music.duck(true)  # szünetben halkabban szól a zene
	if menu_panel and _menu_closing:
		_menu_closing = false
		_light_cigarette()  # az elnyomott cigarettára újra rágyújtasz
		_menu_animate(true)
		return
	if menu_panel:
		return
	_menu_closing = false
	menu_panel = Control.new()
	menu_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu_panel)
	_menu_dim = ColorRect.new()
	_menu_dim.color = Color(0, 0, 0, 0.55)
	_menu_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_dim.modulate.a = 0.0
	menu_panel.add_child(_menu_dim)
	_menu_book = Control.new()
	_menu_book.position = BOOK.position + Vector2(0, 12)
	_menu_book.size = BOOK.size
	_menu_book.modulate.a = 0.0
	_menu_book.draw.connect(_draw_book)
	menu_panel.add_child(_menu_book)
	_add_cigarette(menu_panel)
	var box := VBoxContainer.new()
	box.position = Vector2(66, 34)
	box.custom_minimum_size = Vector2(BOOK.size.x - 110, 0)
	box.add_theme_constant_override("separation", 8)
	_menu_book.add_child(box)
	var ink := Color(0.14, 0.13, 0.12)
	var t := Label.new()
	t.text = tr("SZOLGÁLATI NAPLÓ – CIGI SZÜNET")
	t.add_theme_font_size_override("font_size", 30)
	t.add_theme_color_override("font_color", ink)
	box.add_child(t)
	var seed_lbl := Label.new()  # gépelve, mozdulatlanul
	seed_lbl.text = tr("Szolgálati szám: %d
A mentés az aktuális utazó érkezésétől folytatódik.") % GameState.seed_value
	seed_lbl.add_theme_font_size_override("font_size", 19)
	seed_lbl.add_theme_color_override("font_color", Color(0.3, 0.28, 0.25))
	box.add_child(seed_lbl)
	for sl in ["1", "2", "3"]:
		box.add_child(_save_row(sl))
	if GameState.rp_mode:  # akadálymentesség / érintőképernyő: a tárgyak neve rámutatás nélkül is látszik
		var names := _book_button("")
		var upd := func(): names.text = tr("Tárgynevek: mindig látszanak") if GameState.prop_names_always \
			else tr("Tárgynevek: csak rámutatáskor")
		upd.call()
		names.pressed.connect(func():
			GameState.set_prop_names_always(not GameState.prop_names_always)
			upd.call())
		box.add_child(names)
	var cont := _book_button(tr("Folytatás – vissza a fülkébe"))
	cont.pressed.connect(_close_menu)
	box.add_child(cont)
	var quit := _book_button(tr("Kilépés a menübe"))
	quit.pressed.connect(func():
		GameState.save("auto")
		# a fülke rögtön törlődik: a bezáró animáció vége (ami a szünetet feloldaná) már nem futna le
		get_tree().paused = false
		Music.duck(false)
		quit_to_menu.emit())
	box.add_child(quit)
	# a lap sorai lépcsőzve, 80 ms-onként
	var i := 0
	for c in box.get_children():
		c.modulate.a = 0.0
		var tw := c.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_interval(0.37 + i * 0.08)  # a napló a láng után jön (+250 ms)
		tw.tween_property(c, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		i += 1
	_light_cigarette()
	var later := menu_panel.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	later.tween_interval(0.25)
	later.tween_callback(func():
		if menu_panel and not _menu_closing:
			Sfx.play("paper_rustle", -4.0)
			_menu_animate(true))


func _menu_animate(open: bool) -> void:
	if _menu_tween and _menu_tween.is_valid():
		_menu_tween.kill()
	_menu_tween = menu_panel.create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var d := 0.3 if open else 0.15
	var ease := Tween.EASE_OUT if open else Tween.EASE_IN
	_menu_tween.tween_property(_menu_dim, "modulate:a", 1.0 if open else 0.0, 0.2 if open else 0.15)
	_menu_tween.tween_property(_menu_book, "modulate:a", 1.0 if open else 0.0, d).set_trans(Tween.TRANS_CUBIC).set_ease(ease)
	_menu_tween.tween_property(_menu_book, "position:y", BOOK.position.y + (0.0 if open else 12.0), d).set_trans(Tween.TRANS_CUBIC).set_ease(ease)
	if not open:
		_menu_tween.chain().tween_callback(func():
			if _menu_closing and menu_panel:
				menu_panel.queue_free()
				menu_panel = null
				_menu_closing = false
				get_tree().paused = false)


func _book_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 62)
	b.add_theme_font_size_override("font_size", 24)
	var n := StyleBoxFlat.new()
	n.bg_color = Color(0, 0, 0, 0)
	n.border_color = Color(0.4, 0.5, 0.65, 0.55)
	n.border_width_bottom = 2
	n.content_margin_left = 8
	var h: StyleBoxFlat = n.duplicate()
	h.bg_color = Color(0.3, 0.25, 0.15, 0.08)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, Color(0.14, 0.13, 0.12))
	return b


## Egy mentési sor: a gomb, mellette az „IKTATVA” bélyegző (ha van mentés), alatta Vida megjegyzése.
func _save_row(sl: String) -> Control:
	var row := Control.new()
	row.custom_minimum_size = Vector2(0, 84)
	var b := _book_button(tr("Mentés – %s. hely") % sl)
	b.size = Vector2(BOOK.size.x - 110, 62)
	row.add_child(b)
	var info := Label.new()
	info.position = Vector2(10, 40)
	info.text = GameState.slot_info(sl)
	info.add_theme_font_size_override("font_size", 16)
	info.add_theme_color_override("font_color", Color(0.35, 0.32, 0.28))
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(info)
	var note := Label.new()  # felülírás előtti megerősítés: Vida kézírása, az info sor helyén (a bélyegző előtt véget ér)
	note.position = Vector2(10, 36)
	note.size = Vector2(290, 28)
	note.clip_text = true
	note.add_theme_font_override("font", Overlay.hand_font("vida"))
	note.add_theme_font_size_override("font_size", 20)
	note.add_theme_color_override("font_color", Color(0.15, 0.2, 0.45))
	note.visible = false
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(note)
	row.set_meta("info", info)
	row.set_meta("note", note)
	b.pressed.connect(_save_slot.bind(sl, row))
	if GameState.has_save(sl):
		_stamp_row(row, sl, false)
	return row


## „IKTATVA” bélyegző a sor jobb szélén. animate: 1,15-ről leül, áttűnve, túllendülés nélkül.
func _stamp_row(row: Control, sl: String, animate: bool) -> void:
	if row.has_meta("stamp"):
		(row.get_meta("stamp") as Node).queue_free()
	var st := Label.new()
	var parts := GameState.slot_info(sl).split(" · ")
	st.text = tr("IKTATVA") + "\n" + (" · ".join(parts.slice(0, 2)) if parts.size() >= 2 else GameState.slot_info(sl))
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st.add_theme_font_size_override("font_size", 15)
	st.add_theme_color_override("font_color", Color(0.7, 0.12, 0.1, 0.85))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = Color(0.7, 0.12, 0.1, 0.8)
	sb.set_border_width_all(3)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	st.add_theme_stylebox_override("normal", sb)
	st.mouse_filter = Control.MOUSE_FILTER_IGNORE
	st.position = Vector2(BOOK.size.x - 360, 6)
	st.size = Vector2(240, 58)
	st.pivot_offset = st.size / 2.0
	st.rotation = deg_to_rad(-6.0 + float(int(sl)) * 2.5)  # helyenként állandó szög
	row.add_child(st)
	row.set_meta("stamp", st)
	if animate:
		st.scale = Vector2(1.15, 1.15)
		st.modulate.a = 0.0
		var tw := st.create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(st, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(st, "modulate:a", 1.0, 0.12)
		Input.vibrate_handheld(40)
		Sfx.play("stamp_thud", 0.0, 0.05)
		if _menu_book:  # a napló megrezzen a csapástól: 2 px le, 80 ms
			var by := _menu_book.position.y
			var sh := _menu_book.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			sh.tween_property(_menu_book, "position:y", by + 2.0, 0.04)
			sh.tween_property(_menu_book, "position:y", by, 0.04)
		# a tinta szétterül: halvány perem a lenyomat körül, 150 ms alatt kitágul és elhalványul
		var ink := Panel.new()
		var isb := StyleBoxFlat.new()
		isb.bg_color = Color(0, 0, 0, 0)
		isb.border_color = Color(0.7, 0.12, 0.1, 0.45)
		isb.set_border_width_all(6)
		ink.add_theme_stylebox_override("panel", isb)
		ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ink.position = st.position
		ink.size = st.size
		ink.pivot_offset = st.size / 2.0
		ink.rotation = st.rotation
		row.add_child(ink)
		var it := ink.create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		it.tween_property(ink, "scale", Vector2(1.12, 1.18), 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		it.tween_property(ink, "modulate:a", 0.0, 0.15)
		it.chain().tween_callback(ink.queue_free)


func _save_slot(sl: String, row: Control) -> void:
	var note: Label = row.get_meta("note")
	if GameState.has_save(sl) and not row.has_meta("confirm"):
		row.set_meta("confirm", true)
		note.text = tr("Felülírod? Koppints újra.")
		note.visible = true
		(row.get_meta("info") as Label).visible = false
		return
	GameState.save(sl)
	if row.has_meta("confirm"):
		row.remove_meta("confirm")
	note.visible = false
	(row.get_meta("info") as Label).visible = true
	(row.get_meta("info") as Label).text = GameState.slot_info(sl)
	_stamp_row(row, sl, true)


## A napló lapja: kemény, sötétzöld fedél, krémszínű vonalas lap, piros margóvonal.
func _draw_book() -> void:
	var r := Rect2(Vector2.ZERO, BOOK.size)
	_menu_book.draw_rect(Rect2(r.position + Vector2(8, 10), r.size), Color(0, 0, 0, 0.45))
	_menu_book.draw_rect(r, Color(0.13, 0.2, 0.15))
	var page := r.grow(-14)
	_menu_book.draw_rect(page, Color(0.9, 0.87, 0.77))
	for y in range(int(page.position.y) + 40, int(page.end.y) - 6, 31):
		_menu_book.draw_line(Vector2(page.position.x + 6, y), Vector2(page.end.x - 6, y), Color(0.45, 0.55, 0.7, 0.35), 1.0)
	_menu_book.draw_line(Vector2(page.position.x + 40, page.position.y), Vector2(page.position.x + 40, page.end.y), Color(0.75, 0.25, 0.2, 0.55), 2.0)


## A hamutartó a cigarettával a napló jobb alsó sarkánál (a lap alatt, az asztalon).
## Állapot: ember (parázs fényereje), flame (láng 0..1), tilt (a „szívás” billenése), lit.
var _cig := {}
var _cig_opens := 0          ## hányszor gyújtottál rá (az 5. után már égő cigarettát veszel fel)


func _add_cigarette(parent: Control) -> void:
	var tray := Node2D.new()
	tray.position = BOOK.position + Vector2(BOOK.size.x - 92, BOOK.size.y - 70)
	tray.process_mode = Node.PROCESS_MODE_ALWAYS
	tray.z_index = 1
	parent.add_child(tray)
	_cig = {"tray": tray, "t": 0.0, "ember": 0.3, "flame": 0.0, "tilt": 0.0, "lit": false}
	var tip := Vector2(28, 4)
	tray.draw.connect(func():
		tray.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
		tray.draw_circle(Vector2(0, 30), 46, Color(0.32, 0.3, 0.28))
		tray.draw_circle(Vector2(0, 30), 36, Color(0.18, 0.17, 0.16))
		tray.draw_set_transform(Vector2(-30, 12), float(_cig.tilt))
		tray.draw_line(Vector2.ZERO, Vector2(56, -8), Color(0.93, 0.9, 0.84), 7.0)  # cigaretta
		tray.draw_line(Vector2.ZERO, Vector2(16, -2), Color(0.8, 0.6, 0.35), 7.0)  # füstszűrő
		tray.draw_set_transform(Vector2.ZERO)
		var t: float = _cig.t
		var flick := 0.75 + 0.25 * sin(t * 2.3) * sin(t * 0.9)
		var e: float = float(_cig.ember) * (flick if _cig.lit else 1.0)
		if e > 0.02:
			tray.draw_circle(tip, 9.0 + 6.0 * e, Color(1.0, 0.5, 0.15, 0.12 * e))  # meleg fény
			tray.draw_circle(tip, 4.5, Color(1.0, 0.3 + 0.3 * e, 0.1, 0.35 + 0.65 * e))
		var f: float = _cig.flame
		if f > 0.01:  # öngyújtó lángja: keskeny és magas (0,7 × 1,4)
			var h := 14.0 * f
			tray.draw_colored_polygon(PackedVector2Array([tip + Vector2(-4.2 * f, 2), tip + Vector2(0, -h * 1.4),
				tip + Vector2(4.2 * f, 2)]), Color(1.0, 0.75, 0.3, 0.85 * f))
			tray.draw_colored_polygon(PackedVector2Array([tip + Vector2(-2.0 * f, 2), tip + Vector2(0, -h * 0.8),
				tip + Vector2(2.0 * f, 2)]), Color(1.0, 0.95, 0.75, 0.9 * f)))
	var puff_tex := GradientTexture2D.new()  # puha, kerek füstfolt (nem négyzet)
	puff_tex.width = 32
	puff_tex.height = 32
	puff_tex.fill = GradientTexture2D.FILL_RADIAL
	puff_tex.fill_from = Vector2(0.5, 0.5)
	puff_tex.fill_to = Vector2(1.0, 0.5)
	var pg := Gradient.new()
	pg.set_color(0, Color(1, 1, 1, 1))
	pg.set_color(1, Color(1, 1, 1, 0))
	puff_tex.gradient = pg
	var grad := Gradient.new()
	grad.set_color(0, Color(0.38, 0.38, 0.36, 0.55))
	grad.set_color(1, Color(0.5, 0.5, 0.48, 0.0))
	var smoke := _smoke_emitter(tip, 26, 4.0, 0.35, 0.8, puff_tex, grad)
	smoke.emitting = false  # csak a rágyújtás után
	tray.add_child(smoke)
	var puff := _smoke_emitter(tip, 4, 2.5, 0.9, 1.4, puff_tex, grad)  # az első, sűrű pamacs
	puff.one_shot = true
	puff.explosiveness = 0.85
	puff.emitting = false
	tray.add_child(puff)
	var sparks := CPUParticles2D.new()  # öngyújtó-szikrák
	sparks.process_mode = Node.PROCESS_MODE_ALWAYS
	sparks.position = tip
	sparks.amount = 6
	sparks.lifetime = 0.25
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.direction = Vector2(0, -1)
	sparks.spread = 50.0
	sparks.initial_velocity_min = 40.0
	sparks.initial_velocity_max = 90.0
	sparks.gravity = Vector2(0, 260)
	sparks.scale_amount_min = 1.5
	sparks.scale_amount_max = 2.5
	var sg := Gradient.new()
	sg.set_color(0, Color(1.0, 0.9, 0.4))
	sg.set_color(1, Color(1.0, 0.4, 0.1, 0.0))
	sparks.color_ramp = sg
	sparks.emitting = false
	tray.add_child(sparks)
	_cig.smoke = smoke
	_cig.puff = puff
	_cig.sparks = sparks
	var ticker := Timer.new()  # a parázs pislákolása (szünetben is)
	ticker.wait_time = 0.033
	ticker.process_mode = Node.PROCESS_MODE_ALWAYS
	ticker.autostart = true
	ticker.timeout.connect(func():
		_cig.t = float(_cig.t) + 0.033
		tray.queue_redraw())
	tray.add_child(ticker)


func _smoke_emitter(at: Vector2, amount: int, life: float, smin: float, smax: float, tex: Texture2D, ramp: Gradient) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.position = at + Vector2(2, -2)
	p.amount = amount
	p.lifetime = life
	p.direction = Vector2(0.15, -1)
	p.spread = 8.0
	p.gravity = Vector2(4, -6)
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 22.0
	p.scale_amount_min = smin
	p.scale_amount_max = smax
	p.texture = tex
	p.color_ramp = ramp
	return p


## Rágyújtás: KATT (szikra, rezdülés) → a láng felcsap → a parázs felizzik, szisszenés → a láng lehúzódik,
## a cigaretta visszabillen (szívás) → az első pamacs, utána a folyamatos füst. Az 5. megnyitástól
## már égő cigarettát veszel fel: csak a kattanás és a felizzás marad.
func _light_cigarette() -> void:
	_cig_opens += 1
	var light := _cig_opens >= 5
	var tray: Node2D = _cig.tray
	var tw := tray.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	Sfx.play("lighter_click", 0.0, 0.08)
	Input.vibrate_handheld(20)
	if not light:
		(_cig.sparks as CPUParticles2D).restart()
		tw.tween_method(func(v): _cig.flame = v, 0.0, 1.0, 0.08).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): Sfx.play("flame_hiss", -2.0, 0.04))
		tw.parallel().tween_method(func(v): _cig.ember = v, 0.3, 1.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.04)
		tw.tween_method(func(v): _cig.flame = v, 1.0, 0.0, 0.1).set_ease(Tween.EASE_IN)
		tw.parallel().tween_method(func(v): _cig.tilt = v, 0.0, -0.06, 0.12).set_trans(Tween.TRANS_SINE)
		tw.tween_method(func(v): _cig.tilt = v, -0.06, 0.0, 0.18).set_trans(Tween.TRANS_SINE)
	else:
		tw.tween_method(func(v): _cig.ember = v, 0.3, 1.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		_cig.lit = true
		(_cig.puff as CPUParticles2D).restart()
		if _cig_opens % 2 == 1:  # a kifújás minden második rágyújtásnál: ne legyen gépies
			Sfx.play("exhale", -3.0, 0.05))
	tw.tween_method(func(v): _cig.ember = v, 1.0, 0.75, 0.4).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_callback(func(): (_cig.smoke as CPUParticles2D).emitting = true).set_delay(0.3)


## Elnyomás bezáráskor: egy pamacs, a parázs kialszik, a füst elfogy.
func _crush_cigarette() -> void:
	if _cig.is_empty() or not is_instance_valid(_cig.tray):
		return
	(_cig.puff as CPUParticles2D).restart()
	(_cig.smoke as CPUParticles2D).emitting = false
	_cig.lit = false
	var tw := (_cig.tray as Node2D).create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_method(func(v): _cig.ember = v, float(_cig.ember), 0.0, 0.15)


func _close_menu() -> void:
	Music.duck(false)
	if not menu_panel:
		get_tree().paused = false
		return
	_menu_closing = true
	_crush_cigarette()
	Sfx.play("paper_rustle", -6.0)
	_menu_animate(false)


func _btn(parent: Control, t: String, cb: Callable, toggle := false) -> Button:
	var b := Button.new()
	b.text = t
	b.toggle_mode = toggle
	b.custom_minimum_size = Vector2(118, 80)
	if toggle:
		b.toggled.connect(func(on): cb.call(on))
	else:
		b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _stamp(col: Color, t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(162, 92)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(6)
	sb.border_color = Color(0.85, 0.8, 0.65, 0.6)
	sb.set_border_width_all(2)
	var hover := sb.duplicate()
	hover.bg_color = col.lightened(0.15)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(cb)
	stamps_box.add_child(b)
	return b


func _refresh_ui() -> void:
	var gs = GameState
	top_label.text = tr("%d. éjszaka  ·  %s  ·  Elkülönítés: %d") % [gs.night, gs.date_string(), gs.quota_left]
	if ch.has("twins"):
		top_label.text = tr("Döntés: %s") % gs.characters[ch.twins[mini(_twin_step, ch.twins.size() - 1)]].name
	env.radio_glow = gs.radio_has_new()
	env.envelope_visible = not gs.letters_log.is_empty()
	tool_btns.breath.visible = gs.has_tool("breath")
	tool_btns.flashlight.visible = gs.has_tool("flashlight")
	tool_btns.kartotek.visible = gs.has_tool("kartotek")
	tool_btns.special.visible = ch.has("special")
	diary_btn.text = tr("Vida naplója
(új oldal!)") if gs.diary_has_new() else tr("Vida naplója")
	diary_btn.visible = not gs.rp_mode  # Vida naplója R2-elem; a Rautópályában Szabó jegyzetfüzete jön a helyére
	radio_btn.text = tr("Rádiónapló
(új hír!)") if gs.radio_has_new() else tr("Rádiónapló")
	if ch.has("special"):
		tool_btns.special.text = "» " + String(ch.special.button)
	if ch.size() > 0:
		stamp_btns.isolate.disabled = gs.quota_left < (1 if ch.has("twins") else gs.isolate_cost(ch)) or busy
	env.update_counters(gs)
	var guilt_v := clampf(gs.effective_guilt() / 4.0, 0.0, 1.0)
	var host := get_parent()  # a főjelenet; Rautópályában a fülke a router nézet-rétegében ül, ezért felfelé keresünk
	while host and not host.has_node("PostFX/Rect"):
		host = host.get_parent()
	var post: ColorRect = host.get_node("PostFX/Rect") if host else null
	if post:
		post.material.set_shader_parameter("guilt", guilt_v)
		post.material.set_shader_parameter("darkness", clampf(gs.isolated / 10.0, 0.0, 0.8))


## Rautópálya: a festett tárgyak a gombok, a szöveg filmfelirat alul. A gombsorok rejtve vannak, de a
## gomb-objektumok maradnak: a logika (és a tesztek) az állapotukra épülnek (prop_enabled).
func _rp_layout() -> void:
	for c in [_hud, sub_bg, top_label, tools_box, ask_btn, diary_btn] + _left_btns:
		c.visible = false
	env.prop_rects.merge(RpPropHints.HOTSPOTS)
	for l in [speaker, subtitle]:
		l.size.x = 1100.0
		l.position.x = 90.0
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_constant_override("outline_size", 7)
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	radio_sub.position = Vector2(290, 10)  # a rádió szövege fent, a mennyezet alatt: ne takarja az ablakot
	radio_sub.size = Vector2(700, 54)
	radio_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	radio_sub.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	stamps_box.position = Vector2(556, 404)  # pecsét-legyező: csak a pecsétre koppintva látszik
	stamps_box.visible = false
	var sp: Button = tool_btns.special  # az átkelőnkénti próba: kis felirat az ablakpárkányon
	sp.position = Vector2(800, 420)
	sp.custom_minimum_size = Vector2(0, 32)
	sp.flat = true
	sp.add_theme_font_size_override("font_size", 18)
	sp.add_theme_color_override("font_color", Color(1.0, 0.85, 0.6))
	sp.add_theme_constant_override("outline_size", 5)
	sp.add_theme_color_override("font_outline_color", Color.BLACK)
	for b in reason_panel.get_children():  # az okkód-lista is szöveglink, nem dobozos gomb
		if b is Button:
			RpUi.style_link(b, 24)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	prop_hints = RpPropHints.new()
	prop_hints.booth = self
	add_child(prop_hints)
	hands = RpHands.new()  # legfelül: a pislogás és a pult közelképe mindent eltakar
	add_child(hands)


## Rautópálya: ajtós navigáció. A fülke a router egyik helyisége, távollétedben Kovács viszi a pultot.
## Az ügyeleti szobában éjszaka közben is be lehet adni a jelentéseket; lezárni csak a szolgálat végén.
func attach_router(r: LocationRouter) -> void:
	router = r
	r.register_external("fulke", self)
	r.kovacs_takeover.connect(func(_to):
		r._notice(tr("Kovács: Menjen csak, százados elvtárs. Itt vagyok a pultnál.")))
	r.kovacs_handback.connect(func(_from): r._notice(kovacs_report()))  # visszaadja a pultot: mi volt közben
	# jelzőpötty az ajtón, ha ott dolgod van: beadandó jelentés, riasztás, fegyver-visszavétel
	r.attention_fn = func(to: String) -> bool:
		match to:
			"ugyeleti_szoba":
				return not Duty.pending_reports().is_empty()
			"torony":
				return r.gates.has("torony_hivas")
			"fegyverszoba":
				return r.phase == LocationRouter.Phase.LEZARAS and RpArmory.return_required()
		return false
	Duty.changed.connect(r.refresh_attention)
	r.doors_blocked_fn = modal_open
	# Szabó gondolata minden belépéskor (mindig más), a helyiséghez kötve: ha közben továbbmész, elmarad.
	# A fülkébe az éjszaka első visszatérésekor Kovácsról gondolkodik (ő adja vissza a pultot), a bizalom szerint;
	# a toronyban a látott képre reagál.
	r.transition_finished.connect(func(to: String):
		RpThought.say(entry_thought(to), to))
	r.transition_started.connect(func(from: String, _to: String):
		if from == "torony" and r.view is RpTower:  # látta Bodónét, és nem integetett vissza
			var tw := r.view as RpTower
			if tw.bodone_seen and GameState.flags.get(RpTower.FLAG_WAVE % tw.night, false) != true:
				RpThought.say(RpMonologue.pick("tower.no_wave")))
	r.view_ready.connect(func(id: String, v: Control):
		if v is RpTower:
			var said := {}
			(v as RpTower).zoom_changed.connect(func(on: bool):
				if on:
					RpThought.say(RpMonologue.tower_zoom((v as RpTower).visible_features(), said)))
			(v as RpTower).waved_back.connect(func(_n): RpThought.say(RpMonologue.pick("tower.wave")))
		if id == "ugyeleti_szoba":
			var dr := DutyRoom.new()
			dr.browse = true
			v.add_child(dr)
			dr.set_telex_text(GameState.night_telex()))


## Nyitva van-e a fülke fölött egy képernyő (fegyverkönyv, szemle, tálca, lezárás, irat, telex, közelkép, menü):
## ilyenkor a router ajtói rejtve, hogy ne lógjanak rá.
func modal_open() -> bool:
	if not visible:
		return false
	if overlay.visible or doc_view.visible or menu_panel != null or (hands and hands.busy):
		return true
	for c in get_children():
		if (c is RpArmory or c is RpInspectionView or c is RpSheetTray or c is DutyRoom or c is RpDialogue) and c.visible \
				and not c.is_queued_for_deletion():
			return true
	return false


## Kovács rövid jelentése, amikor visszaadja a pultot: vár-e átkelő, jött-e rádióforgalom, vagy csend volt.
## A szövegek a monológ-adatban (kovacs_report.*), a bizalom szerint; a {name} helyére az átkelő neve kerül.
func kovacs_report() -> String:
	var pool := "kovacs_report.quiet"
	if not ch.is_empty():
		pool = "kovacs_report.waiting"
	elif GameState.radio_has_new():
		pool = "kovacs_report.radio"
	var t := RpMonologue.pick(pool)
	if t == "":
		t = tr("Kovács: Csend volt, százados elvtárs.")
	return t.replace("{name}", String(ch.get("name", "")).split(" (")[0])


## Belépéskor Szabó gondolata (üres, ha nincs mit mondania).
func entry_thought(to: String) -> String:
	if to == "torony" and router and router.view is RpTower:
		var tw := router.view as RpTower
		var feats: Array = tw.state.get("features", []).map(func(f): return String(f.id))
		if not tw.bodone.is_empty():
			feats.append("bodone")
		return RpMonologue.tower_enter(tw.night, tw.state_id, feats)
	if to == "fulke":
		var key := "kovacs_gondolat_n%d" % GameState.night  # éjszakánként egyszer: Kovács visszaadja a pultot
		if GameState.flags.get(key, false) != true:
			GameState.flags[key] = true
			var k := RpMonologue.pick("kovacs")
			if k != "":
				return k
	return RpMonologue.pick("enter." + to)


## Rautópálya: kezelhető-e most a tárgy. A rejtett gomb állapota dönt, így az R2 szabályai maradnak.
func prop_enabled(n: String) -> bool:
	match n:
		"ugyelet":
			return router != null
		"documents", "breath", "kartotek":
			return tool_btns[n].visible and not tool_btns[n].disabled
		"lamp":
			return tool_btns.flashlight.visible and not tool_btns.flashlight.disabled
		"ask":
			return not ask_btn.disabled and not flashlight_mode
		"stamp":
			return not stamp_btns.let_in.disabled
		"tower":
			return router != null and router.has_token("torony")
		"envelope":
			return env.envelope_visible
		"door":
			return false
	return true


func _set_inspect_enabled(on: bool) -> void:
	for b in tool_btns.values():
		b.disabled = not on
	ask_btn.disabled = not on
	for b in stamp_btns.values():
		b.disabled = not on
	if on and prop_hints and GameState.night == 1 and not _names_flashed:
		_names_flashed = true  # érintőképernyőn nincs rámutatás: egyszer minden tárgy neve felvillan
		prop_hints.flash_all()
	if not on:
		questions_panel.visible = false
		reason_panel.visible = false
		if GameState.rp_mode:
			stamps_box.visible = false
		if tool_btns.flashlight.button_pressed:
			tool_btns.flashlight.button_pressed = false
	_refresh_ui()


# --- Éjszaka menete -------------------------------------------------------------

## Bevezető új játék elején (data/intro.json); a „Kihagyás” gombbal átugorható.
func play_intro() -> void:
	var styles := {"title": Overlay.Style.TITLE, "telex": Overlay.Style.TELEX, "letter": Overlay.Style.LETTER,
		"news": Overlay.Style.NEWS, "ending": Overlay.Style.ENDING, "memory": Overlay.Style.MEMORY}
	var pages := []
	for p in GameState.intro_pages():
		var page: Dictionary = p.duplicate()
		page.style = styles.get(String(p.get("style", "title")), Overlay.Style.TITLE)
		pages.append(page)
	if pages.is_empty():
		return
	overlay.show_pages(pages, 0, true)
	await overlay.finished


## resume: mentésből, éjszaka közben – az éjszaka eleji oldalak már lementek.
func start_night(resume := false) -> void:
	var gs = GameState
	var nd: Dictionary = gs.night_data()
	env.apply_night(nd, gs)
	env.heater_lit = true
	if router:  # szolgálatátvétel a fülkében; a 3. éjtől a jelzőpult riasztása a tornyot nyitja
		router.start_night(gs.night, "fulke")
		if gs.night >= 3:
			router.set_gate("torony_hivas", true, {"sector": "II", "source": "jelzopult"})
	ch = {}
	_say("", "")
	_refresh_ui()
	if gs.night == gs.nights.size() and gs.reversed_active():
		await play_reversed_night()  # a saját hasonmásodat beengedted: ma te állsz a ködben
		return
	if resume and gs.night_started:
		# folytatás: a fülke sötétből indul, a fények egyenként gyulladnak fel
		env.lights_off()
		overlay.show_pages([{"style": Overlay.Style.TITLE, "title": tr("%d. ÉJSZAKA") % gs.night, "text": gs.date_string()}])
		await overlay.finished
		Music.play("night_%d" % gs.night)
		radio_say(tr("…zúgás… recsegés…"))
		await env.light_up()
		if router:
			router.set_phase(LocationRouter.Phase.FULKE)
		next_visitor()
		return
	if gs.night == 4 and gs.isolated >= 5:  # az Ügyelet érdeklődik: a zöld kabátos már most jön
		gs.flags["zold_early"] = true
	var pages := [{"style": Overlay.Style.TITLE, "title": tr("%d. ÉJSZAKA") % gs.night, "text": gs.date_string()}]
	var news: Array = gs.take_news()
	var split: Dictionary = gs.split_news(news)
	gs.log_radio_news(split.radio)
	# tegnap éjjel: minden utazó egy oldal, képpel – csak az aznapi döntések
	for ev in gs.morning_events(news):
		pages.append({"style": Overlay.Style.EVENT, "title": ev.name, "subtitle": ev.place, "text": ev.text,
			"portrait": ev.portrait})
	var tx := PackedStringArray(split.telex)
	tx.append_array(gs.pending_telex)
	gs.pending_telex.clear()
	if gs.violations > 0 and gs.night > 1:
		var tier: int = gs.violation_tier()
		tx.append([tr("A 2-ES ÁTKELŐ ÖSSZESEN %d SZABÁLYSÉRTÉST KÖVETETT EL
A SZABÁLYZAT BETARTÁSA KÖTELEZŐ"),
			tr("A 2-ES ÁTKELŐ ÖSSZESEN %d SZABÁLYSÉRTÉST KÖVETETT EL
UTOLSÓ FIGYELMEZTETÉS
AZ ELKÜLÖNÍTETT ELLENŐRZÉS KERETE CSÖKKENTVE"),
			tr("A 2-ES ÁTKELŐ ÖSSZESEN %d SZABÁLYSÉRTÉST KÖVETETT EL
FEGYELMI ELJÁRÁS MEGINDULT
A 2-ES ÁTKELŐ FOKOZOTT FELÜGYELET ALATT")][tier] % gs.violations)
	if gs.night == 7 and gs.quota_left <= 0:
		tx.append(tr("A 2-ES ÁTKELŐ ELKÜLÖNÍTETT ELLENŐRZÉSI KERETE MA ÉJJEL: 0 FŐ
A HÁTSÓ AJTÓ NEM NYÍLIK"))
	elif gs.night == 7 and gs.quota_left == 1:
		tx.append(tr("A 2-ES ÁTKELŐ ELKÜLÖNÍTETT ELLENŐRZÉSI KERETE MA ÉJJEL: 1 FŐ
GONDOLJA MEG, KIRE HASZNÁLJA"))
	if not tx.is_empty():
		pages.append({"style": Overlay.Style.TELEX, "title": tr("ÜGYELET – NYILVÁNTARTÁS"), "text": "\n\n".join(tx)})
	var letter: Dictionary = gs.letter_for_night()
	Music.play("night_%d" % gs.night)  # a levél-zene a levéllapnál magától bejön (_on_page_music)
	if not letter.is_empty():
		var lt := tr("Levél anyádtól – ") + gs.date_string()
		gs.log_letter(lt, letter.text, letter.genuine, gs.night)
		pages.append({"style": Overlay.Style.LETTER, "title": lt, "text": letter.text, "genuine": letter.genuine})
	var night_tx := gs.night_telex()
	if gs.radio_silent():
		night_tx = ""  # az Ügyelet nincs: üres papír
	elif gs.flags.get("megbizott", false):
		night_tx += tr("
CÍMZETT LUKÁCS A. MEGBÍZOTT")
	var extra: PackedStringArray = gs.complication_telex()
	if not extra.is_empty():
		night_tx += "\n\n" + "\n\n".join(extra)
	pages.append({"style": Overlay.Style.TELEX, "title": tr("ÁTIRAT – ") + gs.date_string(), "text": night_tx})
	gs.roll_inspection()
	overlay.show_pages(pages)
	await overlay.finished
	await run_dialogues("shift_start")  # pl. Kovács bemutatkozása (1. éj), a fegyverkönyv (2. éj)
	if gs.rp_mode and RpArmory.available(gs.night) and Duty.ammo_issued == 0:
		await _rp_armory("issue")  # szolgálatátvétel: a PA-63 kiadása magadnak (bezárható kiadás nélkül is)
	if router:  # innentől a fülke-szolgálat: ha elmész, Kovács viszi a pultot (az 1. éjjel még nincs, aki átvegye)
		router.set_phase(LocationRouter.Phase.FULKE)
	gs.night_started = true
	gs.save("auto")
	_refresh_ui()
	Music.play("night_%d" % gs.night)
	if gs.rp_mode:  # Szabó gondolata az éjszaka elején: dőlt, belső hang (az éjszakáé, vagy a monológból)
		RpThought.say(tr(String(nd.thought)) if nd.has("thought") else RpMonologue.pick("turn.shift_start"))
		await _wait_thought()
	elif nd.has("thought"):  # a határőr saját gondolata az éjszaka elején
		_say("", String(nd.thought))
		await _wait_read()
	if gs.diary_has_new() and not gs.rp_mode:
		_say("", tr("Vida naplójában új oldalt találtál."))
		await _wait_read()
	if gs.radio_has_new():
		_say(tr("Rádió"), tr("…recsegés… A rádióban a reggeli hírek mennek."))
		await _wait_read()
	if gs.violation_tier() > gs.violation_level:  # az Ügyelet egyszer, szárazon reagál a szintváltásra
		gs.violation_level = gs.violation_tier()
		await play_chatter(gs.radio.inspection.tier)
	_say("", tr("A Köd megérkezett. Az autópálya felől egy fényszóró közeledik.") if gs.rp_mode
		else tr("A Köd megérkezett. Valaki jön a nádas felől."))
	await _wait_read()
	for sc in gs.scenes_for_night(gs.night):
		await play_scene(sc)
	next_visitor()


## Megvárja, amíg Szabó gondolata végigfut (ha van kijelző; a tesztekben azonnal visszatér).
func _wait_thought() -> void:
	while is_instance_valid(RpThought.current) and RpThought.current.is_showing():
		await get_tree().process_frame


## Rautópálya: az éjszaka adott pillanatának párbeszédei (shift_start, midnight, shift_close, morning_inspection),
## egymás után; mindegyik csak egyszer fut.
func run_dialogues(when: String, only := "") -> void:
	if not GameState.rp_mode:
		return
	for id in RpDialogue.trees_for(GameState.night, when):
		if only != "" and not String(id).contains(only):
			continue
		var sp: Button = tool_btns.special  # az ablakpárkány próba-linkje ne lógjon a beszélgetésbe
		var sp_vis := sp.visible
		sp.visible = false
		var dl := RpDialogue.new()
		add_child(dl)
		await dl.run(id)
		sp.visible = sp_vis


func next_visitor() -> void:
	var gs = GameState
	_thought_said = false
	# éjfél: az éjszaka átkelőinek fele után, a következő előtt (Kovács teája)
	if gs.rp_mode and gs.visitor_index > 0 and gs.visitor_index * 2 >= gs.visitors_for_night(gs.night).size():
		await run_dialogues("midnight")
	ch = gs.current_visitor()
	if ch.is_empty():
		end_night()
		return
	# a rádió néha magától megszólal: forgalmazás, vagy az Ügyelet burkolt bejelentése
	if gs.inspection_at == gs.visitor_index:
		gs.start_inspection()
		var ann: Array = gs.radio.inspection.announce
		await play_chatter(ann[GameState.rng.randi() % ann.size()])
	tells_now = gs.tells(ch)
	_twin_step = 0
	_twin_keys = []
	asked = {}
	busy = false
	visitor = Visitor.new()
	visitor.setup(ch, tells_now)
	env.visitor_root.add_child(visitor)
	_build_questions()
	env.cat.wake()
	await visitor.arrived
	env.open_sash()
	await get_tree().create_timer(0.6).timeout
	await _wait_read()  # amit a játékos épp olvas (pl. egy tárgy szövege), ne írjuk felül
	var greet := String(ch.greeting)
	if ch.has("greeting_hasonmas") and GameState.is_hasonmas(ch) == true:
		greet = String(ch.greeting_hasonmas)
	for gv in ch.get("greeting_variants", []):  # pl. a hamis anya már tudja, hogy hív az anyád
		var gc: Array = gv["if"] if gv["if"] is Array else [gv["if"]]
		if gc.all(func(c): return GameState._cond_ok(c)):
			greet = String(gv.text)
			break
	_say(String(ch.name) + " – " + String(ch.title), greet, true)
	visitor.speak(2.5)
	_set_inspect_enabled(true)


func _build_questions() -> void:
	for c in questions_panel.get_children():
		c.queue_free()
	var shown := 0
	for i in ch.get("questions", []).size():
		var q: Dictionary = ch.questions[i]
		# "show_if": a kérdés csak egy korábbi döntés után látszik (pl. a hazugság Molnárnak)
		if q.has("show_if") and GameState.decisions.get(q.show_if.char, "") != q.show_if.decision:
			continue
		shown += 1
		var b := Button.new()
		b.text = String(q.q)
		b.custom_minimum_size = Vector2(780, 80)
		b.add_theme_font_size_override("font_size", 27)
		b.pressed.connect(func():
			questions_panel.visible = false
			asked[i] = int(asked.get(i, 0)) + 1
			b.text = String(q.q) + tr("  (már kérdezted)")
			b.modulate = Color(1, 1, 1, 0.6)
			var ans := String(q.a)
			# a válasz egy korábbi döntésedtől függhet ("if": egy feltétel vagy feltételek listája)
			var conds: Array = q["if"] if q.get("if") is Array else ([q["if"]] if q.has("if") else [])
			for cnd in conds:
				if GameState._cond_ok(cnd):  # döntés, jelző, kilét, vagy "all": több együtt
					ans = String(cnd.a)
					break
			# "if_flag": a válasz egy korábbi kérdésedtől függ; "sets": a kérdés jelzőt állít
			for fl in q.get("if_flag", {}):
				if GameState.flags.get(fl, false):
					ans = String(q.if_flag[fl])
			if q.has("sets"):
				GameState.flags[String(q.sets)] = true
			var lamp: String = GameState.lamp_line_for(ch, i)
			if lamp != "":
				ans += " " + lamp
			_say(String(ch.name), repeat_answer(ch, ans, asked[i]))
			visitor.speak(3.0)
			if asked.size() >= 2 and GameState.can_ask_back(ch):
				_ask_back(ch))
		if GameState.rp_mode:  # keret nélküli szöveglink a festett fülkén
			RpUi.style_link(b, 24)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		questions_panel.add_child(b)
	questions_panel.position.y = 228.0 - maxf(shown - 3, 0) * 86.0


## Ismételt kérdés: az ember 2. alkalommal frusztrált, 3.-tól ingerült; a Hasonmás elhúzza,
## és szóról szóra ugyanazt mondja. 10 karakternek saját reakciója van ("repeat").
static func repeat_answer(c: Dictionary, ans: String, n: int) -> String:
	if n <= 1:
		return ans
	var key := "2" if n == 2 else "3"
	if c.has("repeat"):
		return String(c.repeat[key]).replace("{a}", ans)
	var h = GameState.is_hasonmas(c)
	if h == null:  # kétértelmű: hol frusztrált, hol elhúzódó
		h = n % 2 == 1
	if h:
		return "…\n\n" + ans
	if n == 2:
		return TranslationServer.translate(REPEAT_2[GameState.rng.randi() % REPEAT_2.size()]) + " " + ans
	return TranslationServer.translate(REPEAT_3[GameState.rng.randi() % REPEAT_3.size()])


## A visszairányítás okát meg kell jelölni (A–E).
func _ask_reason() -> void:
	if busy or ch.is_empty():
		return
	questions_panel.visible = false
	reason_panel.visible = not reason_panel.visible
	if GameState.rp_mode:  # a pecsét-legyező ne takarja az okkód-listát
		stamps_box.visible = false


const TWIN_VERB := {"let_in": "elindul a falu felé", "return": "megfordul, és belesétál a ködbe",
	"isolate": "belép a hátsó ajtón"}


func _decide(key: String, reason := "E") -> void:
	reason_panel.visible = false
	if GameState.rp_mode:
		stamps_box.visible = false
	if busy or ch.is_empty():
		return
	var gs = GameState
	var twins: Array = ch.get("twins", [])
	var cost: int = 1 if not twins.is_empty() else gs.isolate_cost(ch)
	if key == "isolate" and gs.quota_left < cost:
		_say("", tr("Ma éjjel már nincs több hely az Elkülönített Ellenőrzésnél."))
		return
	busy = true
	_set_inspect_enabled(false)
	flashlight_mode = false
	env.flashlight_pos = null
	var decided := ch
	if hands:  # rp: pislogás → a pecsét az átkelési lapra → a lap a tálcára
		var who: Dictionary = ch if twins.is_empty() else gs.visitor_view(gs.characters[twins[_twin_step]])
		await hands.stamp(who, key, reason, router.clock_text() if router else "")
	else:
		_stamp_fx(key)
		await get_tree().create_timer(0.9).timeout
	if not twins.is_empty() and _twin_step < twins.size() - 1:
		# csoport (ikrek, Kórus): egyenként döntesz; minden tag a róla hozott döntés szerint megy el
		var cur: Dictionary = gs.visitor_view(gs.characters[twins[_twin_step]])
		gs.decide(cur, GS_DECISION[key], reason, false)
		if visitor:
			visitor.leave_member(_twin_step, key)
		if key == "isolate":
			env.door_flash()
		_twin_keys.append(key)
		_twin_step += 1
		# a következő tag nevét most rögzítjük: a reakció alatt már újabb döntés is jöhet
		var next_name := String(gs.characters[twins[_twin_step]].name)
		busy = false
		_set_inspect_enabled(true)
		await _inspection_reaction()
		_say("", tr("%s döntése megvan. Most %s következik.") % [cur.name, next_name])
		return
	var last_key := key  ## a csoport utolsó tagjáról hozott döntés: ő erre megy el
	var people := [decided] if twins.is_empty() else [gs.visitor_view(gs.characters[twins[-1]])]
	var was_human: bool = gs.is_hasonmas(people[0]) == false
	gs.decide(people[0], GS_DECISION[key], reason)
	if not twins.is_empty():
		_twin_keys.append(key)
		was_human = false
		var parts := PackedStringArray()
		for i in twins.size():
			if _twin_keys[i] == "return" and gs.is_hasonmas(gs.characters[twins[i]]) == false:
				was_human = true
			parts.append("%s %s." % [String(gs.characters[twins[i]].name).split(" (")[0], tr(TWIN_VERB[_twin_keys[i]])])
		_say("", " ".join(parts))
		if last_key == "isolate":
			env.door_flash()
		var same: bool = _twin_keys.all(func(k2): return k2 == _twin_keys[0])
		key = _twin_keys[0] if same else ("return" if "return" in _twin_keys else _twin_keys[-1])
		# a csoport összesített döntése (a Kórusra hivatkozó szövegek miatt): a leggyakoribb
		if ch.get("seed_group", false):
			# a csoport összesített döntése: „beengedve” csak ha mindenki hazament; különben a nem
			# beengedettek közül a gyakoribb (döntetlennél vissza). Részleges hazatérés: külön jelző.
			gs.decisions[ch.id] = GameState.group_decision(_twin_keys)
			gs.flags[String(ch.id) + "_reszben"] = "let_in" in _twin_keys and _twin_keys.any(func(k2): return k2 != "let_in")
		_twin_step = twins.size()
	else:
		match key:
			"let_in":
				_say("", tr("Felnyitod a sorompót. %s elindul a falu felé.") % decided.name)
			"return":
				_say("", tr("Visszairányítod (%s). %s megfordul, és belesétál a ködbe.") % [tr(gs.REASONS.get(reason, gs.REASONS.E)), decided.name])
			"isolate":
				_say("", tr("Kinyitod a hátsó ajtót. Bentről meleg, sárga fény árad. %s belép. Az ajtó becsukódik.") % decided.name)
				env.door_flash()
				if decided.id == "lampas_ember":  # az első Ellenőr hazament: az ajtó alatti fény kialszik
					env.door_dark = true
					_say("", tr("Bakó Imre belép, és leül. Az ajtó alatti fény egy pillanat alatt kialszik."))
	if visitor:
		if twins.is_empty():
			visitor.leave(key)
		else:
			visitor.leave_member(twins.size() - 1, last_key)
		await visitor.left
		visitor = null
	env.close_sash()
	await _wait_read()
	if key == "return" and was_human:
		_say("", tr("…a ködből egy hosszú sikoly hallatszik. Aztán csend."))
		await _wait_read()
	await _inspection_reaction()
	# Éjjel a kályha kialudhat (3. éjszakától): a lehelet-próba ekkor nem működik
	if gs.night >= 3 and GameState.rng.randf() < 0.3:
		env.heater_lit = false
	ch = {}
	await get_tree().create_timer(1.0).timeout
	await _wait_read()
	next_visitor()


var _lamp_panel: VBoxContainer
signal choice_made(idx: int)


## Fordított éjszaka: te állsz a ködben, a fülkében a hasonmásod ül, és ő kérdez. Amit egy
## Hasonmásnak elárultál magadról, azt ő is tudja – az nem bizonyít. Elég bizonyíték: visszaenged.
func play_reversed_night() -> void:
	var gs = GameState
	var rt: Dictionary = gs.reversed_text
	_set_inspect_enabled(false)
	var pages := [{"style": Overlay.Style.TITLE, "title": String(rt.title), "text": gs.date_string()}]
	for p in rt.intro:
		pages.append({"style": Overlay.Style.MEMORY, "title": "", "text": String(p)})
	overlay.show_pages(pages)
	await overlay.finished
	gs.night_started = true
	gs.save("auto")
	Music.play("night_%d" % gs.night)
	# a nézet: a köd felől a fülke világító ablaka, benne a hasonmásod
	var view := Control.new()
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(view)
	move_child(view, overlay.get_index())
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://art/env/outside.jpg"):
		bg.texture = load("res://art/env/outside.jpg")
	bg.modulate = Color(0.32, 0.36, 0.36)
	view.add_child(bg)
	var win := Panel.new()  # a fülke ablaka kívülről: meleg fény, keret
	var wsb := StyleBoxFlat.new()
	wsb.bg_color = Color(0.55, 0.45, 0.25, 0.9)
	wsb.border_color = Color(0.12, 0.1, 0.08)
	wsb.set_border_width_all(14)
	win.add_theme_stylebox_override("panel", wsb)
	win.position = Vector2(170, 50)  # balra a fülke ablaka, jobbra a válaszok
	win.size = Vector2(400, 380)
	view.add_child(win)
	var face := TextureRect.new()
	face.texture = Visitor.load_portrait("lukacs_andras")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.position = Vector2(14, 14)
	face.size = win.size - Vector2(28, 28)
	face.modulate = Color(1.0, 0.92, 0.8)
	win.add_child(face)
	var cat := Label.new()  # Dagi a párkányon: csak ha felismer
	cat.position = Vector2(200, 440)
	cat.size = Vector2(340, 40)
	cat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	view.add_child(cat)
	sub_bg.move_to_front()
	speaker.move_to_front()
	subtitle.move_to_front()
	var who := String(rt.speaker)
	var ack: Array = rt.ack
	_say(who, String(rt.open), true)
	await _wait_read()
	var proofs := 0
	var steps: Array = gs.reversed_steps()
	for i in steps.size():
		var st: Dictionary = steps[i]
		if st.kind == "known":  # ezt már elárultad egy Hasonmásnak: ő mondja el, nem te
			_say(who, String(st.text))
			await _wait_read()
			continue
		_say(who, String(st.text), true)
		var idx := await _ask_choice(st.options, Vector2(640, 130), 470.0)
		_say(tr("Te"), "„%s”" % st.options[idx])
		await _wait_read()
		if st.options[idx] == st.right:
			proofs += 1
		_say(who, String(ack[i % ack.size()]))
		await _wait_read()
	if gs.dagi_recognizes():
		proofs += 1
		cat.text = "Dagi"
		_say("", String(rt.dagi_yes))
	else:
		_say("", String(rt.dagi_no))
	await _wait_read()
	var ok: bool = gs.reversed_resolve(proofs)
	for line in (rt.ok if ok else rt.fail):
		_say(who, String(line))
		await _wait_read()
	view.queue_free()
	gs.visitor_index = 99
	end_night()


## Általános választópanel (a lámpás jelenet mintájára): gombok, a választott index jön vissza.
func _ask_choice(labels: Array, pos := Vector2(470, 300), width := 340.0) -> int:
	if _lamp_panel:
		_lamp_panel.queue_free()
	_lamp_panel = VBoxContainer.new()
	_lamp_panel.position = pos
	_lamp_panel.add_theme_constant_override("separation", 8)
	add_child(_lamp_panel)
	for i in labels.size():
		var b := Button.new()
		b.text = String(labels[i])
		b.custom_minimum_size = Vector2(width, 70)
		b.add_theme_font_size_override("font_size", 26)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(func(): choice_made.emit(i))
		_lamp_panel.add_child(b)
	var idx: int = await choice_made
	_lamp_panel.queue_free()
	_lamp_panel = null
	return idx


## Ők is kérdeznek: az utazó a második kérdésed után visszakérdez valamit rólad. Ha elmondod, és ő
## Hasonmás, megtanulja (a 6–7. éjjel visszaköszön); ember hálás érte. Azonnali visszajelzés nincs.
func _ask_back(who: Dictionary) -> void:
	await _wait_read()
	if ch != who or visitor == null or busy:
		return
	var a: Dictionary = who.asks
	questions_panel.visible = false
	_set_inspect_enabled(false)
	_say(String(who.name), String(a.line), true)
	visitor.speak(2.5)
	var idx := await _ask_choice([tr("Elmondom"), tr("Nem tartozik magára")])
	if ch != who:
		return
	var tell := idx == 0
	if tell:
		_say(tr("Te"), String(GameState.memories[String(a.memory)].tell))
		await _wait_read()
	_say(String(who.name), GameState.ask_back(who, tell))
	visitor.speak(2.0)
	_set_inspect_enabled(true)
signal scene_choice_made(idx: int)

## Rövid jelenet pecsét nélkül: valaki az ablakhoz jön, mond valamit, és (ha van) választasz.
func play_scene(sc: Dictionary) -> void:
	var gs = GameState
	gs.flags["scene_" + String(sc.id)] = true
	var lines: Array = sc.get("lines", [])
	if sc.has("by"):
		var dec := String(gs.decisions.get(sc.by.char, ""))
		lines = sc.by.lines.get(dec, sc.by.lines.get("", []))
		for fl in sc.by.get("flag_lines", {}):  # pl. Ádámot elfogták: az anyja már tudja
			if gs.flags.get(fl, false):
				lines = sc.by.flag_lines[fl]
	visitor = Visitor.new()
	visitor.setup({"id": String(sc.portrait), "anim": "still"}, {})
	env.visitor_root.add_child(visitor)
	await visitor.arrived
	env.open_sash()
	await get_tree().create_timer(0.6).timeout
	for l in lines:
		_say(String(sc.name), String(l))
		visitor.speak(2.0)
		await _wait_read()
	if sc.has("choice"):
		_say(String(sc.name), String(lines[-1]), true)
		if _lamp_panel:
			_lamp_panel.queue_free()
		_lamp_panel = VBoxContainer.new()
		_lamp_panel.position = Vector2(470, 320)
		_lamp_panel.add_theme_constant_override("separation", 8)
		add_child(_lamp_panel)
		for i in sc.choice.size():
			var b := Button.new()
			b.text = String(sc.choice[i].label)
			b.custom_minimum_size = Vector2(340, 70)
			b.add_theme_font_size_override("font_size", 26)
			b.pressed.connect(func(): scene_choice_made.emit(i))
			_lamp_panel.add_child(b)
		var idx: int = await scene_choice_made
		_lamp_panel.queue_free()
		_lamp_panel = null
		var ch_opt: Dictionary = sc.choice[idx]
		gs.guilt += int(ch_opt.get("guilt", 0))
		var of := String(sc.get("village_of", "novak_edit"))
		if ch_opt.has("village"):
			gs.village_override[of] = String(ch_opt.village)
		if ch_opt.has("decision"):  # pl. Edit mégis a ködbe ment: a nyilvántartás is így tudja
			gs.decisions[of] = String(ch_opt.decision)
		_say("", String(ch_opt.say))
		await _wait_read()
	visitor.leave("return" if sc.has("choice") else "let_in")
	await visitor.left
	visitor = null
	env.close_sash()
	await get_tree().create_timer(0.8).timeout


func _ask_lamp() -> void:
	if _lamp_panel:
		_lamp_panel.queue_free()
	_lamp_panel = VBoxContainer.new()
	_lamp_panel.position = Vector2(470, 320)
	_lamp_panel.add_theme_constant_override("separation", 8)
	add_child(_lamp_panel)
	for opt in [[tr("Odaadom"), true], [tr("Nem adom"), false]]:
		var b := Button.new()
		b.text = opt[0]
		b.custom_minimum_size = Vector2(340, 70)
		b.add_theme_font_size_override("font_size", 28)
		b.pressed.connect(lamp_choice.bind(opt[1]))
		_lamp_panel.add_child(b)


func lamp_choice(give: bool) -> void:
	if _lamp_panel:
		_lamp_panel.queue_free()
		_lamp_panel = null
	if give:
		GameState.flags["lamp_traded"] = true
		env.dark_overlay.visible = true
		_say("Bakó Imre", tr("Elveszi a lámpádat, és a sajátját a kezedbe adja. A fülke elsötétül. Az ő lámpája nem világít, csak meleg."))
	else:
		_say("Bakó Imre", tr("„Akkor én sem engedem le az enyémet.” A lámpája tovább ég."))


## Ellenőrzés alatt az Ügyelet szárazon reagál a rádióban.
func _inspection_reaction() -> void:
	var gs = GameState
	if gs.last_inspection == "":
		return
	var lines: Array = gs.radio.inspection[gs.last_inspection]
	gs.last_inspection = ""
	await play_chatter(lines)


## Forgalmazás a rádióban: soronként, olvasásnyi ideig; bekerül a rádió naplójába.
## A rádió tempója: a fő felirat olvasási idejének 85%-a, közel azonos gépelés, rövid csend a sorok között.
const RADIO_PACE := 0.85
const RADIO_TYPE := 60.0
const RADIO_GAP := 0.5


func play_chatter(lines: Array) -> void:
	if lines.is_empty():
		return
	_radio_busy = true
	GameState.log_radio_chatter(lines)
	env.radio_pulse()
	_chatter_skip = false
	_last_chatter_ms = Time.get_ticks_msec()
	# a rádió saját sávjába ír: a fő feliratot (köszönés, válasz) soha nem írja felül
	for line in lines:
		if _chatter_skip:
			break
		radio_say(String(line))
		var left := _read_seconds(String(line), RADIO_PACE) + RADIO_GAP
		while left > 0.0 and not _chatter_skip:
			await get_tree().process_frame
			left -= get_process_delta_time()
			if left <= RADIO_GAP and _radio_text != "":
				_radio_text = ""  # a sorok közti csend: a sáv halványan üres
	_radio_busy = false
	_chatter_skip = false
	_radio_text = ""


## A rádió-sáv: kis felirat a rádió fölött, saját gépeléssel és elhalványulással.
func radio_say(text: String) -> void:
	_radio_text = text
	_radio_shown = 0.0


## Szabó csendes gondolata: 20 mp tétlenség után, átkelőnként legfeljebb egyszer. A téma véletlen
## (hivatal, Erika, 1978, az átkelő); ha egy témában nincs sor, a következőt próbálja. Visszaadja a sort.
func idle_thought(now_ms: int) -> String:
	if _thought_said or ch.is_empty() or not is_idle() or now_ms - _last_input_ms < THOUGHT_IDLE_MS:
		return ""
	if is_instance_valid(RpThought.current) and RpThought.current.is_showing():
		return ""
	var topics := IDLE_TOPICS.duplicate()
	var start := GameState.rng.randi() % topics.size()
	for i in topics.size():
		var t := RpMonologue.pick(topics[(start + i) % topics.size()], {"ch_id": String(ch.get("id", ""))})
		if t != "":
			_thought_said = true
			RpThought.say(t)
			return t
	return ""


## Üresjárat: a játékos 8 mp óta nem nyúlt semmihez, nincs nyitva semmi, a felirat elhalványult.
func is_idle() -> bool:
	return Time.get_ticks_msec() - _last_input_ms > 8000 and not overlay.visible and not doc_view.visible \
		and not questions_panel.visible and menu_panel == null and subtitle.modulate.a < 0.01 \
		and not breath_testing and not busy and not _radio_busy and _lamp_panel == null \
		and not stamps_box.visible and not reason_panel.visible and not (hands and hands.busy) \
		and not (GameState.rp_mode and modal_open())


func end_night() -> void:
	var gs = GameState
	_set_inspect_enabled(false)
	if gs.rp_mode:
		if router:
			router.set_phase(LocationRouter.Phase.LEZARAS)
		if not await _rp_close_shift():
			return
	if gs.rp_mode and gs.night >= gs.nights.size():
		# shortcut: az I. felvonás vége; a II–III. felvonás és a saját befejezések később jönnek
		gs.delete_save()
		overlay.show_pages([{"style": Overlay.Style.TITLE, "title": tr("AZ I. FELVONÁS VÉGE"),
			"text": tr("A negyedik ügyelet lezárva. Folytatás hamarosan.")}])
		await overlay.finished
		game_over.emit("felvonas_1")
		return
	if gs.night >= gs.nights.size():
		var end_id: String = gs.compute_ending()
		var e: Dictionary = gs.endings[end_id]
		gs.delete_save()
		gs.record_ending(end_id)
		Music.play("end_" + end_id if ResourceLoader.exists("res://audio/music/end_%s.ogg" % end_id) else "end_hajnal")
		var returned := gs.returned_humans()
		var pages := []
		var body: Array = gs.ending_pages(end_id)
		var frags: Array = gs.ending_fragments(end_id)
		if not frags.is_empty():  # a döntéseidből összerakott oldal az utolsó előtt
			body.insert(body.size() - 1, "\n\n".join(frags))
		var echo: String = gs.echo_text(end_id)
		if echo != "":
			body[-1] = String(body[-1]) + "\n\n" + echo
		for i in body.size():
			var txt := String(body[i]).replace("{visszakuldottek}",
				", ".join(returned) if returned.size() > 0 else tr("Idegen hangok, nevek nélkül"))
			pages.append({"style": Overlay.Style.ENDING, "title": e.title if i == 0 else "", "text": txt, "image": e.image})
		pages.append({"style": Overlay.Style.TELEX, "title": tr("ÜGYELET – SZOLGÁLATI ÉRTÉKELÉS"),
			"text": gs.service_review_text()})
		pages.append({"style": Overlay.Style.NEWS, "title": tr("AZ IGAZSÁG"), "text": "\n".join(gs.truth_lines())})
		for vp in gs.village_report_pages():
			pages.append({"style": Overlay.Style.REPORT, "title": tr("RÖSZKE, A HETEDIK NAP UTÁN"), "items": vp})
		var found := gs.endings_found()
		var names := PackedStringArray()
		for id in gs.endings:
			names.append(String(gs.endings[id].title) if id in found else "???")
		pages.append({"style": Overlay.Style.NEWS, "title": tr("A SZOLGÁLAT VÉGE"),
			"text": tr("Beengedett Hasonmások: %d
Visszaküldött emberek: %d
Elkülönítettek: %d
Dagi simogatásai: %d
Szabálysértések az Ügyelet szerint: %d

Felfedezett befejezések: %d / %d
%s") % [
				gs.replaced, gs.guilt, gs.isolated, gs.comfort, gs.violations, found.size(), gs.endings.size(), "  ·  ".join(names)]})
		overlay.show_pages(pages)
		await overlay.finished
		game_over.emit(end_id)
		return
	_say("", tr("Hajnalodik. A Köd visszahúzódik a folyóra."))
	await _wait_read()
	overlay.show_pages([{"style": Overlay.Style.TITLE, "title": tr("HAJNAL"), "text": tr("A szolgálat véget ért.")}])
	await overlay.finished
	gs.next_night()
	start_night()


## Rautópálya: a szolgálat lezárása az ügyeleti szobában (jelentések, parancsnoki értékelés).
## Hamis ad vissza, ha a fegyelmi skála végén ÁTVÉVE lett (a játék itt véget ér).
func _rp_close_shift() -> bool:
	var gs = GameState
	await run_dialogues("shift_close")  # a fegyver-visszavétel előtt (4. éj: Kovács, aztán Fokos)
	while RpArmory.return_required():  # visszavétel nélkül a fegyverkönyv nyitva marad, a szolgálat nem zárható
		await _rp_armory("return")
	var room := DutyRoom.new()
	add_child(room)
	room.set_telex_text(gs.night_telex())
	var ev: Dictionary = await room.shift_closed
	room.queue_free()
	var lines: PackedStringArray = Procedures.render(ev.get("entries", []))
	if not lines.is_empty():
		gs.pending_telex.append("\n".join(lines))  # reggel, a következő éjszaka telexoldalán
	if ev.get("game_over", false):
		gs.delete_save()
		overlay.show_pages([{"style": Overlay.Style.TELEX, "title": tr("ÜGYELET – SZOLGÁLATI ÉRTÉKELÉS"),
			"text": "\n".join(lines) + "\n\n" + tr("SZABÓ G. SZÁZADOS – ÁTVÉVE")}])
		await overlay.finished
		game_over.emit("atveve")
		return false
	if RpInspection.should_inspect_now().inspect:  # reggeli szemle (fix: 4., 9., 13.); a dread még az éjszakai
		RpThought.say(RpMonologue.pick("turn.before_inspection"))  # a szemle előtt, nem a kérdéseire
		await _wait_thought()
		await run_dialogues("morning_inspection", "nyitas")  # az ellenőr belép
		var iv := RpInspectionView.new()
		add_child(iv)
		iv.start()
		var s: Dictionary = await iv.done
		iv.queue_free()
		await run_dialogues("morning_inspection", "zaras")  # az ellenőr távozik
		gs.pending_telex.append(tr("REGGELI SZEMLE\n") + RpInspectionView.summary_text(s))
	return true


## Fegyverszoba (2. éjtől): "issue" a szolgálat elején, "return" a lezárás előtt.
func _rp_armory(p: String) -> void:
	var bg := TextureRect.new()  # a festett fegyverszoba (nyitott szekrénnyel) a fegyverkönyv mögött
	bg.texture = BoothEnv._crop_16_9(load("res://art/rp/env/fegyver/fegyver_l0_szoba_nyitva.png"))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var a := RpArmory.new()
	add_child(a)
	# a fegyverszobába nem ajtón át lépsz: itt szól. Kiadáskor a belépő, visszavételkor a szolgálat végi gondolat.
	RpThought.say(RpMonologue.pick("enter.fegyverszoba" if p == "issue" else "turn.shift_close"))
	a.open_for(p)
	await a.closed
	a.queue_free()
	bg.queue_free()


# --- Eszközök ---------------------------------------------------------------

func _tool_documents() -> void:
	if ch.is_empty():
		return
	var gs = GameState
	doc_view.open(ch, tells_now, gs.has_tool("uv"), gs.date_string(), gs.is_wanted(ch))


## A rádió: ha van meghallgatatlan hír, a napokra bontott napló nyílik (visszalapozható);
## különben egy forgalmazás szól. A napló a „Rádió” gombbal mindig visszanézhető.
func _open_radio() -> void:
	var gs = GameState
	if _radio_busy:
		_chatter_skip = true
		return
	if gs.radio_has_new():
		show_radio_log()
		return
	if gs.radio_log.is_empty() and gs.night == 1 and GameState.rng.randf() < 0.5:
		var fl: Array = gs.radio.flavor
		radio_say(String(fl[GameState.rng.randi() % fl.size()]))
		return
	play_chatter(gs.next_chatter())


func show_radio_log() -> void:
	var gs = GameState
	var pages := []
	var start := -1
	var seen := int(gs.tutorial_seen.get("radio", 0))
	var news_days := 0
	for day in gs.radio_log:
		var items := []
		for n in day.news:
			items.append([tr("Röszkei rádió – reggeli hírek"), String(n)])
		for c in day.chatter:
			items.append([tr("Forgalmazás"), "\n".join(c)])
		if items.is_empty():
			continue
		if not day.news.is_empty():
			news_days += 1
			if news_days == seen + 1 and start < 0:
				start = pages.size()
		pages.append({"style": Overlay.Style.NEWS, "title": tr("RÁDIÓ – ") + String(day.date), "items": items})
	if pages.is_empty():
		_say(tr("Rádió"), tr("…recsegés. Még nincs mit visszahallgatni."))
		return
	if start < 0:
		start = pages.size() - 1
	gs.mark_radio_read()
	overlay.show_pages(pages, start)


## A boríték: anyád eddigi levelei, a legutolsón nyílik.
## Anyád levelénél (a reggeli oldalsorban és a borítékból újraolvasva) a levél-zene szól,
## Vida naplójának kézírásos oldalainál a napló-zene; utána vissza az éjszakáé. A befejezések zenéje nem vált.
func _on_page_music(page: Dictionary) -> void:
	var night_id := "night_%d" % GameState.night
	if Music.current not in [night_id, "letter", "diary"]:
		return  # befejezés vagy menü: annak a saját zenéje marad
	var track := night_id
	if not page.is_empty() and overlay.visible and int(page.get("style", -1)) == Overlay.Style.LETTER:
		track = "diary" if String(page.get("hand", "")) == "vida" else "letter"
	Music.play(track)


func _open_letters() -> void:
	var gs = GameState
	if gs.letters_log.is_empty():
		return
	var pages := []
	for l in gs.letters_log:
		pages.append({"style": Overlay.Style.LETTER, "title": String(l.title), "text": String(l.text), "genuine": bool(l.genuine)})
	overlay.show_pages(pages, pages.size() - 1)


## Az ajtóra koppintva: ha már adtál át valakit, egyikükről hallasz/látsz valamit (behind_door).
func _behind_door() -> void:
	var gs = GameState
	var ids := []
	for id in gs.decisions:
		if gs.decisions[id] == "isolate" and gs.characters.has(id) and gs.characters[id].has("behind_door"):
			ids.append(id)
	if ids.is_empty():
		_say("", [tr("Bekopogsz. Csend. Aztán valaki visszakopog, pontosan ugyanúgy."), tr("A kilincs magától lenyomódik, aztán visszaugrik."),
			tr("Az ajtó mögül a távközlő eszköz halk kattogása hallatszik.")][GameState.rng.randi() % 3])
		return
	var id: String = ids[-1] if GameState.rng.randf() < 0.5 else ids[GameState.rng.randi() % ids.size()]
	var lines: Array = gs.characters[id].behind_door
	var line := String(lines[GameState.rng.randi() % lines.size()])
	if line == _last_door_line and lines.size() > 1:
		line = String(lines[(lines.find(line) + 1) % lines.size()])
	_last_door_line = line
	_say(tr("A hátsó ajtó mögül"), line)
	_show_peep(String(gs.characters[id].get("photo_of", id)))
	env.door_flash()


func _show_peep(portrait_id: String) -> void:
	if _peep == null:
		_peep = TextureRect.new()
		_peep.position = Vector2(196, 120)
		_peep.size = Vector2(230, 230)
		_peep.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_peep.stretch_mode = TextureRect.STRETCH_SCALE
		_peep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sh := Shader.new()
		# kerek nyílás, halszem-torzítás, meleg sárga fény, sötét szél
		sh.code = """shader_type canvas_item;
uniform vec2 rect_size = vec2(230.0, 230.0);
varying vec2 luv;
void vertex() { luv = VERTEX / rect_size; }
void fragment() {
	vec2 c = luv - 0.5;
	float r = length(c);
	vec4 col = texture(TEXTURE, UV);
	float lum = dot(col.rgb, vec3(0.3, 0.55, 0.15));
	vec3 warm = vec3(1.0, 0.78, 0.45) * lum * 1.1;
	float vign = smoothstep(0.5, 0.2, r);
	vec3 rgb = mix(vec3(0.22, 0.15, 0.06), warm, col.a) * vign;
	if (r > 0.46) { rgb = vec3(0.1, 0.08, 0.06); }
	COLOR = vec4(rgb, step(r, 0.5));
}"""
		var mat := ShaderMaterial.new()
		mat.shader = sh
		_peep.material = mat
		add_child(_peep)
	# az arc környéke négyzetes kivágásban (a portré felső közepe)
	var tex: Texture2D = Visitor.load_portrait(portrait_id)
	var at := AtlasTexture.new()
	at.atlas = tex
	var w := float(tex.get_width())
	var side := minf(w * 0.7, float(tex.get_height()) * 0.55)
	at.region = Rect2(w * 0.5 - side * 0.5, tex.get_height() * 0.04, side, side)
	_peep.texture = at
	_peep_on = true


## A tanácsi kartoték (4. éjtől): az utazó nyilvántartási lapja, az iratnézetben.
func _tool_kartotek() -> void:
	if ch.is_empty() or not GameState.has_tool("kartotek"):
		return
	var fake := ch.duplicate()
	fake.documents = GameState.kartotek_cards(ch)
	doc_view.open(fake, {}, false, GameState.date_string(), false)


func _open_diary() -> void:
	var gs = GameState
	var pages := []
	for e in gs.diary_entries():
		pages.append({"style": Overlay.Style.LETTER, "title": tr("Vida naplója – ") + String(e.date), "text": e.text, "genuine": false, "hand": "vida"})
	# az első olvasatlan oldalon nyílik; ha nincs új, a legutolsón
	var start := mini(int(gs.tutorial_seen.get("diary", 0)), pages.size() - 1)
	gs.mark_diary_read()
	overlay.show_pages(pages, start)


func _tool_special() -> void:
	if ch.is_empty() or visitor == null or not ch.has("special"):
		return
	var sp: Dictionary = ch.special
	var gs = GameState
	var text := String(sp.text)
	if sp.has("depends"):
		text = String(sp.texts.get(gs.decisions.get(sp.depends, ""), sp.text))
		if gs.flags.get(String(sp.depends) + "_reszben", false) and sp.texts.has("reszben"):
			text = String(sp.texts.reszben)  # a csoport egy része hazament, a többi nem
	var effect := String(sp.effect)
	if sp.has("by_hasonmas") and ch.has("twins"):
		for t in ch.twins:
			if gs.is_hasonmas(gs.characters[t]) == true and sp.by_hasonmas.has(t):
				text = String(sp.by_hasonmas[t])
	if sp.has("text_hasonmas") and gs.is_hasonmas(ch) == true:
		text = String(sp.text_hasonmas)
		effect = String(sp.get("effect_hasonmas", effect))
	for sv in sp.get("variants", []):  # pl. a kiszivárgott emlék: a Hasonmás már tudja a választ
		var sc: Array = sv["if"] if sv["if"] is Array else [sv["if"]]
		if sc.all(func(c): return gs._cond_ok(c)):
			text = String(sv.text)
			break
	match effect:
		"glitch":  # a Hasonmás egy pillanatra „elcsúszik”
			visitor.set_glitch(1.0)
			var tw := create_tween()
			tw.tween_interval(0.6)
			tw.tween_method(visitor.set_glitch, 1.0, 0.0, 1.2)
		"steam":
			env.breath_puff(visitor.mouth_global_position() + Vector2(60, 60), true, false)
		"page":
			overlay.show_pages([{"style": Overlay.Style.NEWS, "title": String(sp.get("title", sp.button)), "text": text}])
			return
		"hand_papers":  # a zöld kabátosnak átadod a saját iratodat: tiszta lap, de a neved a Megbízott rovatba kerül
			gs.violations = 0
			gs.flags["megbizott"] = true
		"lamp_trade":  # a Lámpás ember elkéri a fülke lámpáját
			_say(String(ch.name), text, true)
			visitor.speak(2.5)
			_ask_lamp()
			return
	_say(String(ch.name), text)
	visitor.speak(2.5)


func _tool_breath() -> void:
	if ch.is_empty() or visitor == null or breath_testing:
		return
	breath_testing = true
	var who := ch
	# A pára csak az üvegen látszik: előbb becsukjuk az ablakot.
	env.close_sash()
	_say("", tr("Becsukod az ablakot."))
	await get_tree().create_timer(0.95).timeout
	if ch != who or visitor == null:
		breath_testing = false
		return
	var mouth := visitor.mouth_global_position()
	var b = tells_now.get("breath", true)
	Sfx.play("exhale", -9.0, 0.06)  # halkan, az üveg túloldaláról
	if not env.heater_lit:
		_say("", tr("Közel hajol, és az üvegre lehel. Az üveg nem párásodik… A kályha kialudt, bent is túl hideg van."))
	else:
		_say(String(ch.name), tr("(Közel hajol, és az üvegre lehel.)"))
		if ch.has("twins"):  # csoport: tagonként külön üvegmezőbe, csak az emberek párája látszik
			var mid := env.window_rect.position + env.sash.position + env.opening.size * 0.5
			var n: int = ch.twins.size()
			for i in n:  # minden tag párája a saját alakja elé kerül (a képen elfoglalt helye szerint)
				env.breath_puff(Vector2(visitor.member_global_x(i), mid.y + 80), GameState.is_hasonmas(GameState.characters[ch.twins[i]]) != true)
		else:
			env.breath_puff(mouth, bool(b))
	await _wait_read()
	if ch == who and not busy:
		env.open_sash()
	breath_testing = false


func _tool_flashlight(on: bool) -> void:
	flashlight_mode = on
	if not on:
		env.flashlight_pos = null
		if visitor:
			visitor.set_light(null)
	else:
		_say("", tr("Húzd az ujjad az ablakon: a lámpa követi. Figyeld az árnyékot."))


func _on_window_drag(pos: Vector2) -> void:
	if not flashlight_mode or visitor == null:
		return
	env.flashlight_pos = pos
	visitor.set_light(pos)


# --- Tárgyak a fülkében ---------------------------------------------------------

func _on_prop(name: String) -> void:
	var gs = GameState
	match name:
		"cat":
			if not ch.is_empty() and gs.has_tool("cat") and not busy:
				env.cat.react(String(tells_now.get("cat", "ignore")))
				var txt: String = {"purr": tr("Dagi odasétál az ablakhoz, és dorombolva a lábadhoz dörgölőzik."),
					"hiss": tr("Dagi szőre felborzolódik. Fúj egyet az ablak felé, aztán bebújik az asztal alá."),
					"ignore": tr("Dagi felemeli a fejét, ásít egyet, és visszaalszik.")}.get(String(tells_now.get("cat", "ignore")), "")
				_say("", txt)
			else:
				env.cat.pet()
				gs.pet_cat()
				_say("", tr("Megvakarod Dagi füle tövét. Dorombolni kezd, és egy kicsit könnyebb lesz minden."))
		"telex":
			var rules := PackedStringArray()
			for n in gs.night:
				for r in gs.nights[n].rules:
					rules.append("• " + String(r))
			overlay.show_pages([{"style": Overlay.Style.TELEX, "title": tr("ÁTIRAT – ") + gs.date_string(), "text": gs.night_telex()},
				{"style": Overlay.Style.NEWS, "title": tr("SZABÁLYZAT – 2-es átkelő"), "text": "\n".join(rules)}])
		"radio":
			_open_radio()
		"envelope":
			_open_letters()
		"door":
			_behind_door()
		"ugyelet":  # a router mondja meg, szabad-e (1. éjjel nincs, aki átvegye a pultot)
			if router:
				router.go_to("ugyeleti_szoba")
		"documents", "breath", "kartotek", "lamp", "ask", "stamp", "tower":
			if not prop_enabled(name):
				return
			match name:
				"documents": _tool_documents()
				"breath": _tool_breath()
				"kartotek": _tool_kartotek()
				"lamp": tool_btns.flashlight.button_pressed = not tool_btns.flashlight.button_pressed
				"ask": questions_panel.visible = not questions_panel.visible
				"stamp": stamps_box.visible = not stamps_box.visible
				"tower": router.go_to("torony")  # a riasztás kapuja nélkül a router szól, hogy most nincs ott dolgod
		"book":
			_open_menu()
		"sheets":
			if not busy:
				var tray := RpSheetTray.new()
				tray.night = gs.night
				add_child(tray)
		"calendar":
			_say("", prop_hints.label_for("calendar") if prop_hints else top_label.text)
		"heater":
			if not env.heater_lit:
				env.heater_lit = true
				Sfx.play("lighter_click", 0.0, 0.08)
				get_tree().create_timer(0.12).timeout.connect(func(): Sfx.play("flame_hiss", -2.0, 0.04))
				_say("", tr("Újra begyújtod a kályhát. Lassan melegszik."))
			else:
				_say("", tr("A kályha ég. Petróleumszag."))


# --- Felirat és pecsét-effekt ---------------------------------------------------

## Mennyi idő kell elolvasni: a gépelés + kb. 0,3 mp szavanként, legalább 2,5 mp.
## pace < 1: gyorsabb (forgalmazás): a gépelés és az olvasási idő is arányosan rövidebb.
static func _read_seconds(text: String, pace := 1.0) -> float:
	if text == "":
		return 0.0
	if pace < 1.0 and text.strip_edges().replace("…", "").replace(".", "") == "":
		return 0.6
	var t := text.length() / 55.0 + maxf(2.5, text.split(" ", false).size() * 0.3)
	return maxf(t * pace, 1.1) if pace < 1.0 else t


## Megvárja, amíg az épp kiírt szöveget a játékos feltehetően elolvasta.
func _wait_read() -> void:
	var left := (_read_until - Time.get_ticks_msec()) / 1000.0
	if left > 0.0:
		await get_tree().create_timer(left).timeout

func _say(who: String, text: String, sticky := false, pace := 1.0) -> void:
	if text != "":
		RpThought.yield_to_speech()  # a beszéd elsőbb: Szabó gondolata elhalványul, soha nem egyszerre
	_peep_on = false
	_sub_sticky = sticky
	_sub_speed = 55.0 / pace
	speaker.text = who
	_sub_full = text
	_sub_shown = 0.0
	_read_until = Time.get_ticks_msec() + int(_read_seconds(text, pace) * 1000.0)
	if GameState.rp_mode:  # filmfelirat: az alja a kép alján, fölötte a beszélő neve
		var fh := ThemeDB.fallback_font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, 1100, 24).y
		subtitle.size = Vector2(1100, fh)
		subtitle.position.y = 712.0 - fh
		speaker.position.y = subtitle.position.y - 30.0
		return
	# hosszú szöveg (pl. különleges próba): a feliratsáv felfelé nő, alja helyben marad
	var h :=ThemeDB.fallback_font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, 750, 24).y
	var grow := maxf(h - 86.0, 0.0)
	sub_bg.position.y = 492.0 - grow
	sub_bg.size.y = 118.0 + grow
	speaker.position.y = 494.0 - grow
	subtitle.position.y = 522.0 - grow
	subtitle.size.y = 86.0 + grow


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey:
		_last_input_ms = Time.get_ticks_msec()


func _process(delta: float) -> void:
	# rádió-sáv: gépelés, aztán elhalványul
	_radio_shown = minf(_radio_shown + delta * RADIO_TYPE, _radio_text.length())
	radio_sub.text = ("» " if _radio_text != "" else "") + _radio_text.substr(0, int(_radio_shown))
	radio_sub.modulate.a = 1.0 if _radio_text != "" else maxf(radio_sub.modulate.a - delta * 2.0, 0.0)
	# forgalmazás magától csak üresjáratban: másodpercenként egy dobás, 40 mp szünettel
	_idle_tick += delta
	if _idle_tick >= 1.0:
		_idle_tick = 0.0
		if is_idle() and Time.get_ticks_msec() - _last_chatter_ms > 40000 and GameState.rng.randf() < 0.35:
			play_chatter(GameState.next_chatter())
		elif GameState.rp_mode and visible:
			idle_thought(Time.get_ticks_msec())
	_sub_shown = minf(_sub_shown + delta * _sub_speed, _sub_full.length())
	subtitle.text = _sub_full.substr(0, int(_sub_shown))
	# olvasási idő után a felirat 0,6 mp alatt elhalványul (a köszönés kivétel)
	var a := 1.0
	if _sub_full == "":
		a = 0.0
	elif not _sub_sticky:
		a = clampf(1.0 - (Time.get_ticks_msec() - _read_until) / 600.0, 0.0, 1.0)
	sub_bg.modulate.a = a
	speaker.modulate.a = a
	subtitle.modulate.a = a
	if _peep:
		_peep.visible = _peep_on and a > 0.01
		_peep.modulate.a = a
		(_peep.material as ShaderMaterial).set_shader_parameter("t", Time.get_ticks_msec() / 1000.0)
		if a <= 0.01:
			_peep_on = false


func _stamp_fx(key: String) -> void:
	stamp_fx.text = {"let_in": tr("BELÉPTETVE"), "return": tr("VISSZAIRÁNYÍTVA"), "isolate": tr("ELKÜLÖNÍTVE")}[key]
	stamp_fx.add_theme_color_override("font_color", {"let_in": Color(0.35, 0.7, 0.35), "return": Color(0.8, 0.2, 0.15),
		"isolate": Color(0.85, 0.85, 0.8)}[key])
	stamp_fx.rotation = randf_range(-0.12, 0.12)
	stamp_fx.pivot_offset = stamp_fx.size / 2
	stamp_fx.scale = Vector2(1.6, 1.6)
	stamp_fx.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(stamp_fx, "modulate:a", 1.0, 0.08)
	tw.parallel().tween_property(stamp_fx, "scale", Vector2.ONE, 0.12)
	tw.tween_callback(_stamp_impact.bind(key))  # a csapás pillanata: hang, rezgés, rázkódás, tinta
	tw.tween_interval(0.7)
	tw.tween_property(stamp_fx, "modulate:a", 0.0, 0.4)


## A pecsét lecsap: tompa ütés, döntésenként más rezgés, a fülke 3 px-et rándul (0,15 mp),
## a felirat körül a tinta szétterül.
func _stamp_impact(key: String) -> void:
	Sfx.play("stamp_thud", 0.0, 0.05)
	match key:
		"let_in":
			Input.vibrate_handheld(40)
		"return":
			Input.vibrate_handheld(80)
		"isolate":  # három ütés: rövid, rövid, hosszú
			Input.vibrate_handheld(40)
			get_tree().create_timer(0.1).timeout.connect(func(): Input.vibrate_handheld(40))
			get_tree().create_timer(0.2).timeout.connect(func(): Input.vibrate_handheld(120))
	var sh := create_tween()
	for off in [Vector2(3, 2), Vector2(-2, -1), Vector2(1, -2), Vector2.ZERO]:
		sh.tween_property(self, "position", off, 0.0375)
	var col: Color = stamp_fx.get_theme_color("font_color")
	var font := stamp_fx.get_theme_font("font")
	var ts := font.get_multiline_string_size(stamp_fx.text, HORIZONTAL_ALIGNMENT_CENTER, -1, 64) + Vector2(48, 24)
	var ink := Panel.new()
	var isb := StyleBoxFlat.new()
	isb.bg_color = Color(0, 0, 0, 0)
	isb.border_color = Color(col.r, col.g, col.b, 0.5)
	isb.set_border_width_all(6)
	isb.set_corner_radius_all(4)
	ink.add_theme_stylebox_override("panel", isb)
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ink.size = ts
	ink.position = stamp_fx.position + (stamp_fx.size - ts) / 2.0
	ink.pivot_offset = ts / 2.0
	ink.rotation = stamp_fx.rotation
	add_child(ink)
	move_child(ink, stamp_fx.get_index())  # a felirat mögé
	var it := ink.create_tween().set_parallel()
	it.tween_property(ink, "scale", Vector2(1.12, 1.18), 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	it.tween_property(ink, "modulate:a", 0.0, 0.15)
	it.chain().tween_callback(ink.queue_free)
