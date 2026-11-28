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
var stamp_btns := {}
var tool_btns := {}
var sub_bg: Panel
var diary_btn: Button
var radio_btn: Button
var reason_panel: VBoxContainer
var _read_until := 0
var breath_testing := false
var stamp_fx: Label
var desk: Desk                   ## az asztal: tárgyak a gombok helyett
var stamp_desk: StampDesk        ## kézi bélyegzés
var legacy: Control              ## a régi gombok: rejtve, de működnek (tesztek)
var _last_stamp_tap := {"key": "", "ms": 0}
const SUB_X := 300.0
const SUB_W := 680.0
const SUB_BOTTOM := 426.0
const TUT_NOTES := {"documents": "Ez az irata. Nézd meg a lejáratot.", "questions": "Ha kétséged van, kérdezz.",
	"stamp_return": "A piros bélyegzőn állítsd be, miért küldöd vissza.", "breath": "Az élő ember lehelete párát hagy.",
	"diary": "A régi füzetem. Olvasd, ha ráérsz."}

var ch: Dictionary = {}
var tells_now: Dictionary = {}
var asked := {}
var busy := false
var flashlight_mode := false
var _sub_full := ""
var _sub_shown := 0.0
var _twin_step := 0          ## ikreknél: hányadik nővérről döntöttél már
var _twin_keys := []
var _member := ""             ## csoportnál a kiválasztott tag ("" = Együtt)
var _member_keys := {}        ## tag-id -> döntés (tetszőleges sorrendben)
var member_tabs: HBoxContainer
var _radio_busy := false
var _chatter_skip := false   ## koppintás a rádióra forgalmazás közben: a hátralévő sorok kimaradnak
var _sub_speed := 55.0
var radio_sub: Label             ## a rádió saját sávja
var _radio_text := ""
var _radio_shown := 0.0
var _last_input_ms := 0
var _last_chatter_ms := 0
var _idle_tick := 0.0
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
	GameState.changed.connect(_refresh_ui)


# --- UI ---------------------------------------------------------------------

func _build_ui() -> void:
	legacy = Control.new()
	legacy.visible = false
	legacy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(legacy)
	desk = Desk.new()
	add_child(desk)
	desk.item_tapped.connect(_on_desk_item)
	desk.stamp_picked.connect(_on_stamp_picked)
	top_label = Label.new()
	top_label.position = Vector2(340, 8)
	top_label.size = Vector2(600, 34)
	top_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_label.add_theme_font_override("font", Desk.typewriter())
	top_label.add_theme_font_size_override("font_size", 21)
	top_label.add_theme_color_override("font_color", Color(0.85, 0.82, 0.72))
	top_label.add_theme_constant_override("outline_size", 6)
	top_label.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(top_label)

	var hud := ColorRect.new()
	hud.position = Vector2(0, 614)
	hud.size = Vector2(1280, 106)
	hud.color = Color(0.03, 0.035, 0.03, 0.9)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legacy.add_child(hud)
	sub_bg = Panel.new()
	sub_bg.position = Vector2(SUB_X, SUB_BOTTOM - 96)
	sub_bg.size = Vector2(SUB_W, 96)
	sub_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.05, 0.045, 0.78)
	sb.set_corner_radius_all(4)
	sub_bg.add_theme_stylebox_override("panel", sb)
	add_child(sub_bg)
	speaker = Label.new()
	speaker.position = Vector2(SUB_X + 14, SUB_BOTTOM - 94)
	speaker.add_theme_font_override("font", Desk.typewriter())
	speaker.add_theme_font_size_override("font_size", 19)
	speaker.add_theme_color_override("font_color", Color(0.85, 0.65, 0.4))
	add_child(speaker)
	subtitle = Label.new()
	subtitle.position = Vector2(SUB_X + 14, SUB_BOTTOM - 68)
	subtitle.size = Vector2(SUB_W - 28, 64)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 24)
	subtitle.add_theme_color_override("font_color", Color(0.9, 0.88, 0.8))
	add_child(subtitle)

	# Alsó sáv: eszközök | kérdezés | pecsétek
	tools_box = HBoxContainer.new()
	tools_box.position = Vector2(16, 626)
	tools_box.add_theme_constant_override("separation", 8)
	legacy.add_child(tools_box)
	tool_btns.documents = _btn(tools_box, "Iratok", _tool_documents)
	tool_btns.breath = _btn(tools_box, "Lehelet", _tool_breath)
	tool_btns.flashlight = _btn(tools_box, "Lámpa", _tool_flashlight, true)
	tool_btns.kartotek = _btn(tools_box, "Kartoték", _tool_kartotek)
	# karakterenként egyedi próba (data/characters.json → special)
	tool_btns.special = Button.new()
	tool_btns.special.position = Vector2(16, 520)
	tool_btns.special.custom_minimum_size = Vector2(226, 88)
	tool_btns.special.add_theme_font_size_override("font_size", 20)
	tool_btns.special.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tool_btns.special.pressed.connect(_tool_special)
	legacy.add_child(tool_btns.special)
	reason_panel = VBoxContainer.new()
	reason_panel.position = Vector2(250, 60)
	reason_panel.size = Vector2(780, 440)
	reason_panel.visible = false
	reason_panel.add_theme_constant_override("separation", 6)
	legacy.add_child(reason_panel)
	var rl := Label.new()
	rl.text = "A visszairányítás oka:"
	rl.add_theme_font_size_override("font_size", 26)
	rl.add_theme_color_override("font_outline_color", Color.BLACK)
	rl.add_theme_constant_override("outline_size", 8)
	reason_panel.add_child(rl)
	for code in GameState.REASONS:
		var rb := Button.new()
		rb.text = "%s – %s" % [code, GameState.REASONS[code]]
		rb.custom_minimum_size = Vector2(780, 56)
		rb.add_theme_font_size_override("font_size", 25)
		rb.pressed.connect(_decide.bind("return", code))
		reason_panel.add_child(rb)
	var cancel := Button.new()
	cancel.text = "Mégse"
	cancel.custom_minimum_size = Vector2(780, 56)
	cancel.pressed.connect(func(): reason_panel.visible = false)
	reason_panel.add_child(cancel)
	diary_btn = Button.new()
	diary_btn.position = Vector2(16, 424)
	diary_btn.custom_minimum_size = Vector2(226, 84)
	diary_btn.add_theme_font_size_override("font_size", 21)
	diary_btn.pressed.connect(_open_diary)
	legacy.add_child(diary_btn)
	radio_btn = Button.new()
	radio_btn.position = Vector2(16, 330)
	radio_btn.custom_minimum_size = Vector2(226, 84)
	radio_btn.add_theme_font_size_override("font_size", 21)
	radio_btn.pressed.connect(show_radio_log)
	legacy.add_child(radio_btn)

	var telex_btn := Button.new()
	telex_btn.text = "Átirat"
	telex_btn.custom_minimum_size = Vector2(130, 56)
	telex_btn.position = Vector2(146, 8)
	telex_btn.add_theme_font_size_override("font_size", 22)
	telex_btn.pressed.connect(func(): _on_prop("telex"))
	legacy.add_child(telex_btn)

	ask_btn = Button.new()
	ask_btn.text = "Kérdezés"
	ask_btn.custom_minimum_size = Vector2(170, 80)
	ask_btn.position = Vector2(566, 626)
	ask_btn.pressed.connect(func(): questions_panel.visible = not questions_panel.visible)
	legacy.add_child(ask_btn)
	questions_panel = VBoxContainer.new()
	questions_panel.position = Vector2(SUB_X, 228)
	questions_panel.size = Vector2(SUB_W, 260)
	questions_panel.visible = false
	questions_panel.add_theme_constant_override("separation", 6)
	add_child(questions_panel)
	member_tabs = HBoxContainer.new()
	member_tabs.position = Vector2(SUB_X, 48)
	member_tabs.add_theme_constant_override("separation", 4)
	member_tabs.visible = false
	add_child(member_tabs)

	stamps_box = HBoxContainer.new()
	stamps_box.position = Vector2(760, 618)
	stamps_box.add_theme_constant_override("separation", 8)
	legacy.add_child(stamps_box)
	stamp_btns.let_in = _stamp(Color(0.25, 0.45, 0.25), "BELÉPTETEM", func(): _decide("let_in"))
	stamp_btns["return"] = _stamp(Color(0.55, 0.18, 0.15), "VISSZA-\nIRÁNYÍTOM", _ask_reason)
	stamp_btns.isolate = _stamp(Color(0.12, 0.12, 0.12), "ELKÜLÖNÍTETT\nELLENŐRZÉS", func(): _decide("isolate"))

	stamp_fx = Label.new()
	stamp_fx.set_anchors_preset(Control.PRESET_CENTER)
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
	menu_btn.text = "Menü"
	menu_btn.position = Vector2(16, 8)
	menu_btn.custom_minimum_size = Vector2(120, 56)
	menu_btn.add_theme_font_size_override("font_size", 22)
	menu_btn.pressed.connect(_open_menu)
	legacy.add_child(menu_btn)
	stamp_desk = StampDesk.new()
	add_child(stamp_desk)
	stamp_desk.stamped.connect(func(k, r): _decide(k, r, true))
	_set_inspect_enabled(false)


# --- Menü: mentés három helyre, kilépés ----------------------------------------

func _open_menu() -> void:
	if menu_panel:
		menu_panel.queue_free()
	get_tree().paused = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	menu_panel = ColorRect.new()
	menu_panel.color = Color(0, 0, 0, 0.86)
	menu_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu_panel)
	var box := VBoxContainer.new()
	box.position = Vector2(340, 70)
	box.custom_minimum_size = Vector2(600, 0)
	box.add_theme_constant_override("separation", 10)
	menu_panel.add_child(box)
	var t := Label.new()
	t.text = "SZÜNET"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 44)
	box.add_child(t)
	var note := Label.new()
	note.text = "A mentés az aktuális utazó érkezésétől folytatódik.\nA már feltett kérdések és próbák nem maradnak meg.\nSzolgálati szám: %d" % GameState.seed_value
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 20)
	note.add_theme_color_override("font_color", Color(0.7, 0.68, 0.6))
	box.add_child(note)
	for sl in ["1", "2", "3"]:
		var b := Button.new()
		b.text = "Mentés – %s. hely  (%s)" % [sl, GameState.slot_info(sl)]
		b.custom_minimum_size = Vector2(600, 76)
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(_save_slot.bind(sl, b))
		box.add_child(b)
	var cont := Button.new()
	cont.text = "Folytatás"
	cont.custom_minimum_size = Vector2(600, 76)
	cont.add_theme_font_size_override("font_size", 26)
	cont.pressed.connect(_close_menu)
	box.add_child(cont)
	var quit := Button.new()
	quit.text = "Kilépés a menübe"
	quit.custom_minimum_size = Vector2(600, 76)
	quit.add_theme_font_size_override("font_size", 26)
	quit.pressed.connect(func():
		GameState.save("auto")
		_close_menu()
		quit_to_menu.emit())
	box.add_child(quit)


func _save_slot(sl: String, b: Button) -> void:
	if GameState.has_save(sl) and not b.has_meta("confirm"):
		b.set_meta("confirm", true)
		b.text = "Felülírod a(z) %s. helyet? Koppints újra." % sl
		return
	GameState.save(sl)
	if b.has_meta("confirm"):
		b.remove_meta("confirm")
	b.text = "Mentve – %s. hely  (%s)" % [sl, GameState.slot_info(sl)]


func _close_menu() -> void:
	get_tree().paused = false
	if menu_panel:
		menu_panel.queue_free()
		menu_panel = null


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
	top_label.text = "%d. éjszaka  ·  %s  ·  Elkülönítés: %d" % [gs.night, gs.date_string(), gs.quota_left]
	if ch.has("twins"):
		top_label.text = ("Kiről döntesz? Válassz fület." if _member == "" else "Döntés: %s" % gs.characters[_member].name)
	env.radio_glow = gs.radio_has_new()
	env.envelope_visible = not gs.letters_log.is_empty()
	tool_btns.breath.visible = gs.has_tool("breath")
	tool_btns.flashlight.visible = gs.has_tool("flashlight")
	tool_btns.kartotek.visible = gs.has_tool("kartotek")
	tool_btns.special.visible = ch.has("special")
	diary_btn.text = "Vida naplója\n(új oldal!)" if gs.diary_has_new() else "Vida naplója"
	radio_btn.text = "Rádiónapló\n(új hír!)" if gs.radio_has_new() else "Rádiónapló"
	if ch.has("special"):
		tool_btns.special.text = "» " + String(ch.special.button)
	desk.visible_items.breath = gs.has_tool("breath")
	desk.visible_items.flashlight = gs.has_tool("flashlight")
	desk.visible_items.kartotek = gs.has_tool("kartotek")
	desk.visible_items.uv = gs.has_tool("uv")
	var cur := _cur()
	desk.visible_items.special = cur.has("special")
	desk.visible_items.wallet = false  # M1/b: a saját igazolvány
	desk.special_label = String(cur.special.button) if cur.has("special") else ""
	desk.badges.diary = gs.diary_has_new()
	var iso_ok: bool = ch.size() > 0 and gs.quota_left >= (1 if ch.has("twins") else gs.isolate_cost(ch))
	desk.enabled.stamp_isolate = desk.enabled.get("stamp_let_in", false) and iso_ok
	if ch.size() > 0:
		stamp_btns.isolate.disabled = gs.quota_left < (1 if ch.has("twins") else gs.isolate_cost(ch)) or busy
	env.update_counters(gs)
	var guilt_v := clampf(gs.effective_guilt() / 4.0, 0.0, 1.0)
	var post: ColorRect = get_parent().get_node_or_null("PostFX/Rect")
	if post:
		post.material.set_shader_parameter("guilt", guilt_v)
		post.material.set_shader_parameter("darkness", clampf(gs.isolated / 10.0, 0.0, 0.8))


func _set_inspect_enabled(on: bool) -> void:
	for b in tool_btns.values():
		b.disabled = not on
	for n in ["documents", "uv", "breath", "flashlight", "kartotek", "questions", "special",
			"stamp_let_in", "stamp_return", "stamp_isolate"]:
		desk.enabled[n] = on
	ask_btn.disabled = not on
	for b in stamp_btns.values():
		b.disabled = not on
	if not on:
		questions_panel.visible = false
		reason_panel.visible = false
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
	ch = {}
	_say("", "")
	desk.badges.telex = true
	_apply_tutorial_notes()
	_refresh_ui()
	if resume and gs.night_started:
		overlay.show_pages([{"style": Overlay.Style.TITLE, "title": "%d. ÉJSZAKA" % gs.night, "text": gs.date_string()}])
		await overlay.finished
		Music.play("night_%d" % gs.night)
		next_visitor()
		return
	if gs.night == 4 and gs.isolated >= 5:  # az Ügyelet érdeklődik: a zöld kabátos már most jön
		gs.flags["zold_early"] = true
	var pages := [{"style": Overlay.Style.TITLE, "title": "%d. ÉJSZAKA" % gs.night, "text": gs.date_string()}]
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
		tx.append(["A 2-ES ÁTKELŐ ÖSSZESEN %d SZABÁLYSÉRTÉST KÖVETETT EL\nA SZABÁLYZAT BETARTÁSA KÖTELEZŐ",
			"A 2-ES ÁTKELŐ ÖSSZESEN %d SZABÁLYSÉRTÉST KÖVETETT EL\nUTOLSÓ FIGYELMEZTETÉS\nAZ ELKÜLÖNÍTETT ELLENŐRZÉS KERETE CSÖKKENTVE",
			"A 2-ES ÁTKELŐ ÖSSZESEN %d SZABÁLYSÉRTÉST KÖVETETT EL\nFEGYELMI ELJÁRÁS MEGINDULT\nA 2-ES ÁTKELŐ FOKOZOTT FELÜGYELET ALATT"][tier] % gs.violations)
	if not tx.is_empty():
		pages.append({"style": Overlay.Style.TELEX, "title": "ÜGYELET – NYILVÁNTARTÁS", "text": "\n\n".join(tx)})
	var letter: Dictionary = gs.letter_for_night()
	Music.play("letter" if not letter.is_empty() else "night_%d" % gs.night)
	if not letter.is_empty():
		var lt := "Levél anyádtól – " + gs.date_string()
		gs.log_letter(lt, letter.text, letter.genuine)
		pages.append({"style": Overlay.Style.LETTER, "title": lt, "text": letter.text, "genuine": letter.genuine})
	var night_tx := String(nd.telex)
	if gs.radio_silent():
		night_tx = ""  # az Ügyelet nincs: üres papír
	elif gs.flags.get("megbizott", false):
		night_tx += "\nCÍMZETT LUKÁCS A. MEGBÍZOTT"
	var extra: PackedStringArray = gs.complication_telex()
	if not extra.is_empty():
		night_tx += "\n\n" + "\n\n".join(extra)
	pages.append({"style": Overlay.Style.TELEX, "title": "ÁTIRAT – " + gs.date_string(), "text": night_tx})
	if gs.night == 1:  # tanuló éjszaka: Vida cetlije az első utazó előtt
		pages.append({"style": Overlay.Style.LETTER, "title": "Cetli a párkányon", "genuine": false, "hand": "vida",
			"text": "Andris!\n\nAz első embert nézd meg alaposan. Nem sietünk.\n\nAz asztalon minden kéznél van: a dossziéban az irata, a jegyzettömbön a kérdések, a bélyegzők a párnán. Ha vissza kell küldeni valakit, a piros bélyegzőn állítsd be, miért.\n\nA szabályzat az átirat alatt van, a falon.\n\nV. F."})
	gs.roll_inspection()
	overlay.show_pages(pages)
	await overlay.finished
	gs.night_started = true
	gs.save("auto")
	_refresh_ui()
	Music.play("night_%d" % gs.night)
	if nd.has("thought"):  # a határőr saját gondolata az éjszaka elején
		_say("", String(nd.thought))
		await _wait_read()
	if gs.diary_has_new():
		_say("", "Vida naplójában új oldalt találtál.")
		await _wait_read()
	if gs.radio_has_new():
		_say("Rádió", "…recsegés… A rádióban a reggeli hírek mennek.")
		await _wait_read()
	if gs.violation_tier() > gs.violation_level:  # az Ügyelet egyszer, szárazon reagál a szintváltásra
		gs.violation_level = gs.violation_tier()
		await play_chatter(gs.radio.inspection.tier)
	_say("", "A Köd megérkezett. Valaki jön a nádas felől.")
	await _wait_read()
	for sc in gs.scenes_for_night(gs.night):
		await play_scene(sc)
	next_visitor()


func next_visitor() -> void:
	var gs = GameState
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
	_member = ""
	_member_keys = {}
	asked = {}
	busy = false
	visitor = Visitor.new()
	visitor.setup(ch, tells_now)
	env.visitor_root.add_child(visitor)
	_build_questions()
	_build_member_tabs()
	env.cat.wake()
	await visitor.arrived
	env.open_sash()
	await get_tree().create_timer(0.6).timeout
	await _wait_read()  # amit a játékos épp olvas (pl. egy tárgy szövege), ne írjuk felül
	var greet := String(ch.greeting)
	if ch.has("greeting_hasonmas") and GameState.is_hasonmas(ch) == true:
		greet = String(ch.greeting_hasonmas)
	_say(String(ch.name) + " – " + String(ch.title), greet, true)
	visitor.speak(2.5)
	_set_inspect_enabled(true)


## Papírlap-stílusú gomb (kérdés-panel, okválasztó): kartonháttér, gépelt betű, aláhúzott sor.
func _paper_button(b: Button, size: int) -> void:
	b.custom_minimum_size = Vector2(SUB_W, 68)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", Desk.typewriter())
	b.add_theme_font_size_override("font_size", size)
	var n := StyleBoxFlat.new()
	n.bg_color = Color(0.9, 0.87, 0.77)
	n.border_color = Color(0.35, 0.45, 0.6, 0.5)
	n.border_width_bottom = 2
	n.content_margin_left = 22
	n.content_margin_right = 16
	n.shadow_color = Color(0, 0, 0, 0.35)
	n.shadow_size = 4
	var h: StyleBoxFlat = n.duplicate()
	h.bg_color = Color(0.97, 0.94, 0.84)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("disabled", n)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, Color(0.12, 0.11, 0.1))


## Az aktív szereplő: csoportnál a kiválasztott tag (sorsolt ember/Hasonmás nézettel), különben a látogató.
func _cur() -> Dictionary:
	if _member != "" and ch.has("twins"):
		return GameState.visitor_view(GameState.characters[_member])
	return ch


## „Ma éjjel eddig”: a mai döntések (név, pecsét, ok) a jegyzettömb hátulján.
func night_so_far_lines() -> PackedStringArray:
	var gs = GameState
	var out := PackedStringArray()
	var word := {"let_in": "BELÉPTETVE", "return": "VISSZAIRÁNYÍTVA", "isolate": "ELKÜLÖNÍTVE"}
	for id in gs.decisions:
		var c: Dictionary = gs.characters.get(id, {})
		if c.is_empty() or int(c.get("night", 0)) != gs.night or c.has("twins"):
			continue
		var line := "%s – %s" % [String(c.name), word.get(gs.decisions[id], "?")]
		if gs.decisions[id] == "return" and gs.reasons.has(id):
			line += " (%s)" % gs.reasons[id]
		out.append(line)
	return out


func show_night_so_far() -> void:
	var lines := night_so_far_lines()
	var txt := "Még senkiről nem döntöttél." if lines.is_empty() else "\n".join(lines)
	overlay.show_pages([{"style": Overlay.Style.NEWS, "title": "MA ÉJJEL EDDIG – " + GameState.date_string(), "text": txt}])


## Az első még eldöntetlen csoporttag ("" ha mind megvan).
func _next_member() -> String:
	for t in ch.get("twins", []):
		if not _member_keys.has(t):
			return t
	return ""


## Csoportnál fülek: tagonként (saját kérdések, próba, döntés) és „Együtt”.
func _build_member_tabs() -> void:
	for c in member_tabs.get_children():
		c.queue_free()
	member_tabs.visible = ch.has("twins") and not ch.is_empty()
	if not member_tabs.visible:
		return
	var ids: Array = ch.twins.duplicate()
	ids.append("")
	for id in ids:
		var b := Button.new()
		var nm: String = "Együtt" if id == "" else String(GameState.characters[id].name).split(" (")[0].split(" ")[-1]
		if id != "" and _member_keys.has(id):
			nm += " · " + {"let_in": "BE", "return": "VISSZA", "isolate": "ELKÜL."}[_member_keys[id]]
			b.modulate = Color(1, 1, 1, 0.55)
		b.text = nm
		b.toggle_mode = true
		b.button_pressed = id == _member
		b.custom_minimum_size = Vector2(0, 44)
		b.add_theme_font_override("font", Desk.typewriter())
		b.add_theme_font_size_override("font_size", 19)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color(0.78, 0.74, 0.62)
		normal.set_corner_radius_all(0)
		normal.corner_radius_top_left = 8
		normal.corner_radius_top_right = 8
		normal.content_margin_left = 14
		normal.content_margin_right = 14
		var on: StyleBoxFlat = normal.duplicate()
		on.bg_color = Color(0.93, 0.9, 0.8)
		b.add_theme_stylebox_override("normal", normal)
		b.add_theme_stylebox_override("hover", on)
		b.add_theme_stylebox_override("pressed", on)
		b.add_theme_color_override("font_color", Color(0.15, 0.13, 0.1))
		b.add_theme_color_override("font_pressed_color", Color(0.05, 0.05, 0.05))
		b.add_theme_color_override("font_hover_color", Color(0.05, 0.05, 0.05))
		b.pressed.connect(select_member.bind(id))
		member_tabs.add_child(b)


func select_member(id: String) -> void:
	_member = id
	_build_questions()
	_build_member_tabs()
	_refresh_ui()


func _build_questions() -> void:
	for c in questions_panel.get_children():
		c.queue_free()
	var shown := 0
	var cur := _cur()
	var pre: String = "" if _member == "" else _member + ":"
	for i in cur.get("questions", []).size():
		var q: Dictionary = cur.questions[i]
		var ak: Variant = i if pre == "" else pre + str(i)
		# "show_if": a kérdés csak egy korábbi döntés után látszik (pl. a hazugság Molnárnak)
		if q.has("show_if") and GameState.decisions.get(q.show_if.char, "") != q.show_if.decision:
			continue
		shown += 1
		var b := Button.new()
		b.text = String(q.q)
		_paper_button(b, 26)
		b.pressed.connect(func():
			questions_panel.visible = false
			asked[ak] = int(asked.get(ak, 0)) + 1
			b.text = String(q.q) + "  (már kérdezted)"
			b.modulate = Color(1, 1, 1, 0.6)
			var ans := String(q.a)
			if q.has("a_hasonmas") and GameState.is_hasonmas(cur) == true:
				ans = String(q.a_hasonmas)
			# a válasz egy korábbi döntésedtől függhet ("if": egy feltétel vagy feltételek listája)
			var conds: Array = q["if"] if q.get("if") is Array else ([q["if"]] if q.has("if") else [])
			for cnd in conds:
				if GameState.decisions.get(cnd.char, "") == cnd.decision:
					ans = String(cnd.a)
					break
			# "if_flag": a válasz egy korábbi kérdésedtől függ; "sets": a kérdés jelzőt állít
			for fl in q.get("if_flag", {}):
				if GameState.flags.get(fl, false):
					ans = String(q.if_flag[fl])
			if q.has("sets"):
				GameState.flags[String(q.sets)] = true
			var lamp: String = GameState.lamp_line_for(ch, i) if pre == "" else ""
			if lamp != "":
				ans += " " + lamp
			_say(String(cur.name), repeat_answer(cur, ans, asked[ak]))
			visitor.speak(3.0))
		questions_panel.add_child(b)
	var so_far := Button.new()
	so_far.text = "Ma éjjel eddig…  (a jegyzettömb hátulja)"
	_paper_button(so_far, 18)
	so_far.custom_minimum_size.y = 46
	so_far.pressed.connect(func():
		questions_panel.visible = false
		show_night_so_far())
	questions_panel.add_child(so_far)
	questions_panel.position = Vector2(SUB_X, SUB_BOTTOM - shown * 74.0 - 50.0)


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
		return String(REPEAT_2[GameState.rng.randi() % REPEAT_2.size()]) + " " + ans
	return String(REPEAT_3[GameState.rng.randi() % REPEAT_3.size()])


## A visszairányítás okát meg kell jelölni (A–E).
func _ask_reason() -> void:
	if busy or ch.is_empty():
		return
	questions_panel.visible = false
	reason_panel.visible = not reason_panel.visible


const TWIN_VERB := {"let_in": "elindul a falu felé", "return": "megfordul, és belesétál a ködbe",
	"isolate": "belép a hátsó ajtón"}


func _decide(key: String, reason := "E", from_desk := false) -> void:
	reason_panel.visible = false
	if busy or ch.is_empty():
		return
	var gs = GameState
	var twins: Array = ch.get("twins", [])
	var cost: int = 1 if not twins.is_empty() else gs.isolate_cost(ch)
	if key == "isolate" and gs.quota_left < cost:
		_say("", "Ma éjjel már nincs több hely az Elkülönített Ellenőrzésnél.")
		return
	busy = true
	_set_inspect_enabled(false)
	flashlight_mode = false
	env.flashlight_pos = null
	var decided := ch
	if not from_desk:
		_stamp_fx(key)
		Input.vibrate_handheld(80)
		await get_tree().create_timer(0.9).timeout
	if not twins.is_empty():
		# csoport (ikrek, Kórus): tagonként, tetszőleges sorrendben; a portré csak az utolsó döntés után megy el
		var cid: String = _member if _member != "" and not _member_keys.has(_member) else _next_member()
		var cur: Dictionary = gs.visitor_view(gs.characters[cid])
		_member_keys[cid] = key
		_twin_step = _member_keys.size()
		var nxt := _next_member()
		if nxt != "":
			gs.decide(cur, GS_DECISION[key], reason, false)
			busy = false
			_member = nxt
			_build_questions()
			_build_member_tabs()
			_set_inspect_enabled(true)
			await _inspection_reaction()
			_say("", "%s döntése megvan. Most %s következik, vagy válassz másik fület." % [cur.name, gs.characters[nxt].name])
			return
		_twin_keys = []
		for t in twins:
			_twin_keys.append(_member_keys[t])
		decided = cur
	var people := [decided]
	var was_human: bool = gs.is_hasonmas(people[0]) == false
	gs.decide(people[0], GS_DECISION[key], reason)
	if not twins.is_empty():
		member_tabs.visible = false
		was_human = false
		var parts := PackedStringArray()
		for i in twins.size():
			if _twin_keys[i] == "return" and gs.is_hasonmas(gs.characters[twins[i]]) == false:
				was_human = true
			parts.append("%s %s." % [String(gs.characters[twins[i]].name).split(" (")[0], TWIN_VERB[_twin_keys[i]]])
		_say("", " ".join(parts))
		if "isolate" in _twin_keys:
			env.door_flash()
		var same: bool = _twin_keys.all(func(k2): return k2 == _twin_keys[0])
		key = _twin_keys[0] if same else ("return" if "return" in _twin_keys else _twin_keys[-1])
		# a csoport összesített döntése (a Kórusra hivatkozó szövegek miatt): a leggyakoribb
		if ch.get("seed_group", false):
			var counts := {}
			for k2 in _twin_keys:
				counts[k2] = int(counts.get(k2, 0)) + 1
			var best: String = _twin_keys[0]
			for k2 in counts:
				if counts[k2] > counts[best]:
					best = k2
			gs.decisions[ch.id] = best
		_twin_step = twins.size()
	else:
		match key:
			"let_in":
				_say("", "Felnyitod a sorompót. %s elindul a falu felé." % decided.name)
			"return":
				_say("", "Visszairányítod (%s). %s megfordul, és belesétál a ködbe." % [gs.REASONS[reason], decided.name])
			"isolate":
				_say("", "Kinyitod a hátsó ajtót. Bentről meleg, sárga fény árad. %s belép. Az ajtó becsukódik." % decided.name)
				env.door_flash()
				if decided.id == "lampas_ember":  # az első Ellenőr hazament: az ajtó alatti fény kialszik
					env.door_dark = true
					_say("", "Bakó Imre belép, és leül. Az ajtó alatti fény egy pillanat alatt kialszik.")
	if visitor:
		visitor.leave(key)
		await visitor.left
		visitor = null
	env.close_sash()
	await _wait_read()
	if key == "return" and was_human:
		_say("", "…a ködből egy hosszú sikoly hallatszik. Aztán csend.")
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
signal scene_choice_made(idx: int)

## Rövid jelenet pecsét nélkül: valaki az ablakhoz jön, mond valamit, és (ha van) választasz.
func play_scene(sc: Dictionary) -> void:
	var gs = GameState
	gs.flags["scene_" + String(sc.id)] = true
	var lines: Array = sc.get("lines", [])
	if sc.has("by"):
		var dec := String(gs.decisions.get(sc.by.char, ""))
		lines = sc.by.lines.get(dec, sc.by.lines.get("", []))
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
		if ch_opt.has("village"):
			gs.village_override[String(sc.get("village_of", "novak_edit"))] = String(ch_opt.village)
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
	for opt in [["Odaadom", true], ["Nem adom", false]]:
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
		_say("Bakó Imre", "Elveszi a lámpádat, és a sajátját a kezedbe adja. A fülke elsötétül. Az ő lámpája nem világít, csak meleg.")
	else:
		_say("Bakó Imre", "„Akkor én sem engedem le az enyémet.” A lámpája tovább ég.")


## Ellenőrzés alatt az Ügyelet szárazon reagál a rádióban.
func _inspection_reaction() -> void:
	var gs = GameState
	if gs.last_inspection == "":
		return
	var lines: Array = gs.radio.inspection[gs.last_inspection]
	gs.last_inspection = ""
	await play_chatter(lines)


## Forgalmazás a rádióban: soronként, olvasásnyi ideig; bekerül a rádió naplójába.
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
		var left := _read_seconds(String(line), 0.5)
		while left > 0.0 and not _chatter_skip:
			await get_tree().process_frame
			left -= get_process_delta_time()
	_radio_busy = false
	_chatter_skip = false
	_radio_text = ""


## A rádió-sáv: kis felirat a rádió fölött, saját gépeléssel és elhalványulással.
func radio_say(text: String) -> void:
	_radio_text = text
	_radio_shown = 0.0


## Üresjárat: a játékos 8 mp óta nem nyúlt semmihez, nincs nyitva semmi, a felirat elhalványult.
func is_idle() -> bool:
	return Time.get_ticks_msec() - _last_input_ms > 8000 and not overlay.visible and not doc_view.visible \
		and not questions_panel.visible and menu_panel == null and subtitle.modulate.a < 0.01 \
		and not breath_testing and not busy and not _radio_busy and _lamp_panel == null


func end_night() -> void:
	var gs = GameState
	_set_inspect_enabled(false)
	if gs.night >= gs.nights.size():
		var end_id: String = gs.compute_ending()
		var e: Dictionary = gs.endings[end_id]
		gs.delete_save()
		gs.record_ending(end_id)
		Music.play("end_" + end_id)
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
				", ".join(returned) if returned.size() > 0 else "Idegen hangok, nevek nélkül")
			pages.append({"style": Overlay.Style.ENDING, "title": e.title if i == 0 else "", "text": txt, "image": e.image})
		pages.append({"style": Overlay.Style.TELEX, "title": "ÜGYELET – SZOLGÁLATI ÉRTÉKELÉS",
			"text": gs.service_review_text()})
		pages.append({"style": Overlay.Style.NEWS, "title": "AZ IGAZSÁG", "text": "\n".join(gs.truth_lines())})
		for vp in gs.village_report_pages():
			pages.append({"style": Overlay.Style.REPORT, "title": "RÖSZKE, A HETEDIK NAP UTÁN", "items": vp})
		var found := gs.endings_found()
		var names := PackedStringArray()
		for id in gs.endings:
			names.append(String(gs.endings[id].title) if id in found else "???")
		pages.append({"style": Overlay.Style.NEWS, "title": "A SZOLGÁLAT VÉGE",
			"text": "Beengedett Hasonmások: %d\nVisszaküldött emberek: %d\nElkülönítettek: %d\nDagi simogatásai: %d\nSzabálysértések az Ügyelet szerint: %d\n\nFelfedezett befejezések: %d / %d\n%s" % [
				gs.replaced, gs.guilt, gs.isolated, gs.comfort, gs.violations, found.size(), gs.endings.size(), "  ·  ".join(names)]})
		overlay.show_pages(pages)
		await overlay.finished
		game_over.emit(end_id)
		return
	_say("", "Hajnalodik. A Köd visszahúzódik a folyóra.")
	await _wait_read()
	overlay.show_pages([{"style": Overlay.Style.TITLE, "title": "HAJNAL", "text": "A szolgálat véget ért."}])
	await overlay.finished
	gs.next_night()
	start_night()


# --- Eszközök ---------------------------------------------------------------

# --- Az asztal tárgyai ------------------------------------------------------------

func _on_desk_item(n: String) -> void:
	GameState.flags["tut_" + n] = true
	match n:
		"documents": _tool_documents()
		"uv":
			_tool_documents()
			if doc_view.visible and doc_view.uv_available:
				doc_view.uv_on = true
		"breath": _tool_breath()
		"flashlight": tool_btns.flashlight.button_pressed = not tool_btns.flashlight.button_pressed
		"kartotek": _tool_kartotek()
		"diary": _open_diary()
		"questions":
			if not ch.is_empty() and not busy:
				questions_panel.visible = not questions_panel.visible
		"special": _tool_special()
		"menu": _open_menu()
		"telex": _on_prop("telex")


## Bélyegző az asztalról: az okmány a lapra kerül, a bélyegző a kézbe. Dupla koppintás: azonnal üt.
func _on_stamp_picked(key: String) -> void:
	GameState.flags["tut_stamp_" + key] = true
	if busy or ch.is_empty():
		return
	var gs = GameState
	if key == "isolate" and gs.quota_left < (1 if ch.has("twins") else gs.isolate_cost(ch)):
		_say("", "Ma éjjel már nincs több hely az Elkülönített Ellenőrzésnél.")
		return
	if ch.has("twins") and (_member == "" or _member_keys.has(_member)):
		_say("", "Válaszd ki a füleken, kiről döntesz." if _member == "" else "Róla már döntöttél. Válassz másik fület.")
		return
	questions_panel.visible = false
	var now := Time.get_ticks_msec()
	var dbl: bool = _last_stamp_tap.key == key and now - int(_last_stamp_tap.ms) < 400
	_last_stamp_tap = {"key": key, "ms": now}
	open_stamp_desk(key)
	if dbl:
		stamp_desk.stamp(key, stamp_desk.reason, stamp_desk.paper.get_center())


func open_stamp_desk(key: String) -> void:
	var who: Dictionary = ch
	if ch.has("twins"):
		who = GameState.characters[_member if _member != "" else _next_member()]
	var docs: Array = who.get("documents", [])
	var title := "Ideiglenes nyilatkozat"
	var lines := PackedStringArray()
	if not docs.is_empty():
		var d: Dictionary = docs[0]
		title = String(d.get("type", "Okmány"))
		for k in [["born", "Született"], ["valid", "Érvényes"], ["stamp", "Kiállította"]]:
			if d.has(k[0]):
				lines.append("%s: %s" % [k[1], d[k[0]]])
	else:
		lines.append("Úti okmány nélkül érkezett.")
		lines.append("Kelt: Röszke, " + GameState.date_string())
	stamp_desk.begin(key, title, String(who.get("name", "")), lines)


func _apply_tutorial_notes() -> void:
	desk.notes.clear()
	if GameState.night != 1:
		return
	for n in TUT_NOTES:
		var flag: String = "tut_stamp_return" if n == "stamp_return" else "tut_" + n
		if not GameState.flags.get(flag, false):
			desk.notes[n] = TUT_NOTES[n]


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
			items.append(["Röszkei rádió – reggeli hírek", String(n)])
		for c in day.chatter:
			items.append(["Forgalmazás", "\n".join(c)])
		if items.is_empty():
			continue
		if not day.news.is_empty():
			news_days += 1
			if news_days == seen + 1 and start < 0:
				start = pages.size()
		pages.append({"style": Overlay.Style.NEWS, "title": "RÁDIÓ – " + String(day.date), "items": items})
	if pages.is_empty():
		_say("Rádió", "…recsegés. Még nincs mit visszahallgatni.")
		return
	if start < 0:
		start = pages.size() - 1
	gs.mark_radio_read()
	overlay.show_pages(pages, start)


## A boríték: anyád eddigi levelei, a legutolsón nyílik.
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
		_say("", ["Bekopogsz. Csend. Aztán valaki visszakopog, pontosan ugyanúgy.", "A kilincs magától lenyomódik, aztán visszaugrik.",
			"Az ajtó mögül a távközlő eszköz halk kattogása hallatszik."][GameState.rng.randi() % 3])
		return
	var id: String = ids[-1] if GameState.rng.randf() < 0.5 else ids[GameState.rng.randi() % ids.size()]
	var lines: Array = gs.characters[id].behind_door
	var line := String(lines[GameState.rng.randi() % lines.size()])
	if line == _last_door_line and lines.size() > 1:
		line = String(lines[(lines.find(line) + 1) % lines.size()])
	_last_door_line = line
	_say("A hátsó ajtó mögül", line)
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
		pages.append({"style": Overlay.Style.LETTER, "title": "Vida naplója – " + String(e.date), "text": e.text, "genuine": false, "hand": "vida"})
	# az első olvasatlan oldalon nyílik; ha nincs új, a legutolsón
	var start := mini(int(gs.tutorial_seen.get("diary", 0)), pages.size() - 1)
	gs.mark_diary_read()
	overlay.show_pages(pages, start)


func _tool_special() -> void:
	var cur := _cur()
	if ch.is_empty() or visitor == null or not cur.has("special"):
		return
	var sp: Dictionary = cur.special
	var gs = GameState
	var text := String(sp.text)
	if sp.has("depends"):
		text = String(sp.texts.get(gs.decisions.get(sp.depends, ""), sp.text))
	var effect := String(sp.effect)
	if sp.has("by_hasonmas") and ch.has("twins"):
		for t in ch.twins:
			if gs.is_hasonmas(gs.characters[t]) == true and sp.by_hasonmas.has(t):
				text = String(sp.by_hasonmas[t])
	if sp.has("text_hasonmas") and gs.is_hasonmas(cur) == true:
		text = String(sp.text_hasonmas)
		effect = String(sp.get("effect_hasonmas", effect))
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
	_say("", "Becsukod az ablakot.")
	await get_tree().create_timer(0.95).timeout
	if ch != who or visitor == null:
		breath_testing = false
		return
	var mouth := visitor.mouth_global_position()
	var b = tells_now.get("breath", true)
	if not env.heater_lit:
		_say("", "Közel hajol, és az üvegre lehel. Az üveg nem párásodik… A kályha kialudt, bent is túl hideg van.")
	else:
		_say(String(ch.name), "(Közel hajol, és az üvegre lehel.)")
		if ch.has("twins"):  # csoport: tagonként külön üvegmezőbe, csak az emberek párája látszik
			var mid := env.window_rect.position + env.sash.position + env.opening.size * 0.5
			var n: int = ch.twins.size()
			for i in n:
				var dx := (i - (n - 1) / 2.0) * (280.0 / maxf(n - 1, 1))
				env.breath_puff(Vector2(mid.x + dx, mid.y + 80), GameState.is_hasonmas(GameState.characters[ch.twins[i]]) != true)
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
		_say("", "Húzd az ujjad az ablakon: a lámpa követi. Figyeld az árnyékot.")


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
				var txt: String = {"purr": "Dagi odasétál az ablakhoz, és dorombolva a lábadhoz dörgölőzik.",
					"hiss": "Dagi szőre felborzolódik. Fúj egyet az ablak felé, aztán bebújik az asztal alá.",
					"ignore": "Dagi felemeli a fejét, ásít egyet, és visszaalszik."}.get(String(tells_now.get("cat", "ignore")), "")
				_say("", txt)
			else:
				env.cat.pet()
				gs.pet_cat()
				_say("", "Megvakarod Dagi füle tövét. Dorombolni kezd, és egy kicsit könnyebb lesz minden.")
		"telex":
			desk.badges.telex = false
			var rules := PackedStringArray()
			for n in gs.night:
				for r in gs.nights[n].rules:
					rules.append("• " + String(r))
			overlay.show_pages([{"style": Overlay.Style.TELEX, "title": "ÁTIRAT – " + gs.date_string(), "text": String(gs.night_data().telex)},
				{"style": Overlay.Style.NEWS, "title": "SZABÁLYZAT – 2-es átkelő", "text": "\n".join(rules)}])
		"radio":
			_open_radio()
		"envelope":
			_open_letters()
		"door":
			_behind_door()
		"heater":
			if not env.heater_lit:
				env.heater_lit = true
				_say("", "Újra begyújtod a kályhát. Lassan melegszik.")
			else:
				_say("", "A kályha ég. Petróleumszag.")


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
	_peep_on = false
	_sub_sticky = sticky
	_sub_speed = 55.0 / pace
	speaker.text = who
	_sub_full = text
	_sub_shown = 0.0
	_read_until = Time.get_ticks_msec() + int(_read_seconds(text, pace) * 1000.0)
	# hosszú szöveg (pl. különleges próba): a feliratsáv felfelé nő, alja helyben marad
	var h := ThemeDB.fallback_font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, SUB_W - 28, 24).y
	var grow := maxf(h - 64.0, 0.0)
	sub_bg.position.y = SUB_BOTTOM - 96.0 - grow
	sub_bg.size.y = 96.0 + grow
	speaker.position.y = SUB_BOTTOM - 94.0 - grow
	subtitle.position.y = SUB_BOTTOM - 68.0 - grow
	subtitle.size.y = 64.0 + grow


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey:
		_last_input_ms = Time.get_ticks_msec()


func _process(delta: float) -> void:
	# rádió-sáv: gépelés, aztán elhalványul
	_radio_shown = minf(_radio_shown + delta * 110.0, _radio_text.length())
	radio_sub.text = ("» " if _radio_text != "" else "") + _radio_text.substr(0, int(_radio_shown))
	radio_sub.modulate.a = 1.0 if _radio_text != "" else maxf(radio_sub.modulate.a - delta * 2.0, 0.0)
	# forgalmazás magától csak üresjáratban: másodpercenként egy dobás, 40 mp szünettel
	_idle_tick += delta
	if _idle_tick >= 1.0:
		_idle_tick = 0.0
		if is_idle() and Time.get_ticks_msec() - _last_chatter_ms > 40000 and GameState.rng.randf() < 0.35:
			play_chatter(GameState.next_chatter())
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
	stamp_fx.text = {"let_in": "BELÉPTETVE", "return": "VISSZAIRÁNYÍTVA", "isolate": "ELKÜLÖNÍTVE"}[key]
	stamp_fx.add_theme_color_override("font_color", {"let_in": Color(0.35, 0.7, 0.35), "return": Color(0.8, 0.2, 0.15),
		"isolate": Color(0.85, 0.85, 0.8)}[key])
	stamp_fx.rotation = randf_range(-0.12, 0.12)
	stamp_fx.pivot_offset = stamp_fx.size / 2
	stamp_fx.scale = Vector2(1.6, 1.6)
	stamp_fx.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(stamp_fx, "modulate:a", 1.0, 0.08)
	tw.parallel().tween_property(stamp_fx, "scale", Vector2.ONE, 0.12)
	tw.tween_interval(0.7)
	tw.tween_property(stamp_fx, "modulate:a", 0.0, 0.4)
