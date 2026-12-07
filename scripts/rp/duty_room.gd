class_name DutyRoom
extends Control
## Ügyeleti szoba: a „jelentendő” tálca (Duty.pending_reports()), az ügyeleti jelentés űrlapja,
## telex (balra, helyőrző), rádió (jobbra, helyőrző) és a „Szolgálat lezárása”.
## A lezárás csak akkor engedélyezett, ha Duty.can_close_shift(); addig felsorolja, mi hiányzik.
## Időnyomás nincs: semmi nem jár le, semmi nem számol vissza.

signal report_submitted(result: Dictionary)
## A szolgálat lezárva; evaluation = Procedures.close_night() (reggeli parancsnoki értékelés).
signal shift_closed(evaluation: Dictionary)

const C_NIGHT := Color("#1C1D1A")
const THOUGHT_SLOT := Rect2(470, 556, 780, 110)  ## Szabó gondolata: lent, az átirat-papír mellett, az állapotsor fölött

var form: ReportForm
var browse := false               ## éjszaka közbeni látogatás: jelenteni lehet, lezárni nem
var telex_label: Label
var radio_box: VBoxContainer       ## a rádió-modul ide tehető (fő ágens / más ágens)

var _tray: VBoxContainer
var _filed: VBoxContainer
var _missing: Label
var _close_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	RpThought.push_slot(self, THOUGHT_SLOT)
	var t := Theme.new()
	t.default_font = ReportForm.typewriter_font()
	t.default_font_size = 20
	t.set_constant("outline_size", "Label", 6)  # a feliratok keret nélkül, a festett szobán
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.9))
	theme = t
	var bg := ColorRect.new()
	bg.color = C_NIGHT
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	const ROOM := "res://art/rp/env/ugyelet/ugyelet_l1_szoba.png"
	const YARD := "res://art/rp/env/ugyelet/ugyelet_l0_kint.png"
	for p in [YARD, ROOM]:  # a festett ügyeleti szoba (az ablakon át az udvar), elsötétítve az űrlap mögött
		if ResourceLoader.exists(p):
			var tr_ := TextureRect.new()
			tr_.texture = BoothEnv._crop_16_9(load(p))
			tr_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr_.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			tr_.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			tr_.modulate = Color(0.62, 0.62, 0.58)
			tr_.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(tr_)
	_build_layout()
	form = ReportForm.new()
	add_child(form)
	form.submitted.connect(_on_submitted)
	form.closed.connect(refresh)
	Duty.changed.connect(refresh)
	refresh()


func _build_layout() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	margin.add_child(col)
	var title := Label.new()
	title.text = "ÜGYELETI SZOBA – RÖSZKE"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", RpUi.TEXT)
	col.add_child(title)
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 16)
	col.add_child(row)
	row.add_child(_telex_panel())
	row.add_child(_tray_panel())
	row.add_child(_radio_panel())
	col.add_child(_close_row())


func _panel(title: String, ratio: float, bg: Color, fg: Color) -> VBoxContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = ratio
	var sb := StyleBoxFlat.new()  # csak az átirat papír; a többi panel átlátszó, a szoba látszik
	sb.bg_color = bg
	sb.set_content_margin_all(14)
	if bg.a > 0.0:
		sb.shadow_color = Color(0, 0, 0, 0.5)
		sb.shadow_size = 3
		sb.shadow_offset = Vector2(3, 4)
	p.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var h := Label.new()
	h.text = title
	h.add_theme_color_override("font_color", fg)
	h.add_theme_font_size_override("font_size", 22)
	v.add_child(h)
	_last_panel = p
	return v


var _last_panel: PanelContainer


func _telex_panel() -> Control:
	var v := _panel("TELEX", 0.8, ReportForm.C_PAPER.darkened(0.08), ReportForm.C_INK)
	v.get_child(0).add_theme_constant_override("outline_size", 0)  # papíron nincs körvonal
	_last_panel.rotation = deg_to_rad(-1.0)
	_last_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN  # a szalag csak akkora, amennyi rajta áll
	_last_panel.custom_minimum_size.y = 180
	telex_label = Label.new()
	telex_label.text = "— a vonal csendes —"
	telex_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	telex_label.add_theme_color_override("font_color", ReportForm.C_INK)
	telex_label.add_theme_constant_override("outline_size", 0)
	v.add_child(telex_label)
	return _last_panel


func _tray_panel() -> Control:
	var v := _panel("JELENTENDŐ", 1.4, Color(0, 0, 0, 0), ReportForm.C_SODIUM)
	_tray = VBoxContainer.new()
	_tray.add_theme_constant_override("separation", 6)
	v.add_child(_tray)
	var h := Label.new()
	h.text = "IKTATVA"
	h.add_theme_color_override("font_color", ReportForm.C_PAPER.darkened(0.35))
	v.add_child(h)
	_filed = VBoxContainer.new()
	v.add_child(_filed)
	return _last_panel


func _radio_panel() -> Control:
	# helyőrző a rádió-modulnak: amíg nincs tartalma, nem foglal helyet és nem takar
	radio_box = _panel("RÁDIÓ", 0.8, Color(0, 0, 0, 0), ReportForm.C_PAPER)
	_last_panel.visible = false
	return _last_panel


func _close_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	_missing = Label.new()
	_missing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_missing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_missing.add_theme_color_override("font_color", RpUi.HOVER)
	row.add_child(_missing)
	_close_btn = RpUi.link("Szolgálat lezárása", close_shift, 26)
	row.add_child(_close_btn)
	return row


## Telex-szöveg (helyőrző; a telex-modul később ezt cseréli).
func set_telex_text(text: String) -> void:
	telex_label.text = text


## A tálca, az iktatott lista és a lezárás állapotának frissítése.
func refresh() -> void:
	if _tray == null:
		return
	for c in _tray.get_children() + _filed.get_children():
		c.queue_free()
	var pending := Duty.pending_reports()
	for inc in pending:
		var b := RpUi.link("» " + incident_caption(inc), open_report.bind(inc))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_tray.add_child(b)
	if pending.is_empty():
		_tray.add_child(_dim_label("— nincs beadandó jelentés —"))
	for inc in Duty.incident_log.filter(func(e): return e.night == GameState.night and e.reportable and e.reported):
		_filed.add_child(_dim_label("• " + incident_caption(inc)))
	var missing := missing_items()
	_close_btn.disabled = not Duty.can_close_shift()
	_close_btn.visible = not browse
	_missing.text = "\n".join(missing) if not missing.is_empty() else "Minden jelentés iktatva. A szolgálat lezárható."


func _dim_label(t: String) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_color_override("font_color", ReportForm.C_PAPER.darkened(0.3))
	return l


## Tálca-felirat: típus és (ha tudott) időpont, szektor.
static func incident_caption(inc: Dictionary) -> String:
	var s := ReportForm.schema()
	var t := ReportForm.incident_title(s, inc)
	var bits: PackedStringArray = [t]
	for f in ["idopont", "szektor"]:
		var k := ReportForm._known_values(inc, f)
		if not k.is_empty():
			bits.append(ReportForm.option_label(s, inc, f, k[0]))
	return " · ".join(bits)


## Ami a lezárás előtt hiányzik (üres, ha lezárható).
static func missing_items() -> PackedStringArray:
	var out := PackedStringArray()
	for inc in Duty.pending_reports():
		out.append("• Be nem adott jelentés: " + incident_caption(inc))
	if not Duty.ammo_accounted():
		var shots := Duty.incident_log.filter(func(e): return e.night == GameState.night and e.type == "shot").size()
		out.append("• A fegyverkönyv és a tár eltér: kiadva %d, lövés %d, a tárban %d töltény." %
			[Duty.ammo_issued, shots, Duty.ammo_in_mag])
	return out


func open_report(inc: Dictionary) -> void:
	form.open(inc)


func _on_submitted(res: Dictionary) -> void:
	report_submitted.emit(res)
	refresh()


## Lezárás: csak ha Duty.can_close_shift(). A reggeli értékelést a Procedures adja.
func close_shift() -> void:
	if not Duty.can_close_shift():
		refresh()
		return
	shift_closed.emit(Procedures.close_night())
