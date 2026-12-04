class_name CanonIntro
extends Control
## Az intró: 1978. november 17., Szabó Gergely hadnagy az R2-akta lezáró jelentését írja.
## A játékos itt választja ki, mi történt az R2-ben (a kánon), majd aláírja a lezárást.
## Időnyomás nincs; a választás a fikción belül történik.

signal chosen(canon: String)

const C_PAPER := Color("#D9D2BF")
const C_INK := Color("#2B2A26")
const C_STAMP := Color("#8E2F25")

var _picked := ""
var _sign: Button
var _rows: Array[Button] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#121512")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var paper := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = C_PAPER
	sb.set_content_margin_all(32)
	paper.add_theme_stylebox_override("panel", sb)
	paper.custom_minimum_size = Vector2(900, 0)
	center.add_child(paper)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	paper.add_child(box)
	var font := ReportForm.typewriter_font()
	box.add_child(_label(tr("BM HATÁRŐRSÉG – SZEGEDI KERÜLET\nLEZÁRÓ JELENTÉS – R2-AKTA\n1978. november 17."), font, 22, true))
	box.add_child(_label(tr("A 2-es átkelőn 1978. november 10. és 16. között történtekről megállapítom:"), font, 20))
	for id in Duty.CANONS:
		var e: Dictionary = GameState.endings.get(id, {})
		var b := Button.new()
		b.text = "[  ]  " + String(e.get("title", id))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.flat = true
		b.add_theme_font_override("font", font)
		b.add_theme_font_size_override("font_size", 22)
		b.add_theme_color_override("font_color", C_INK)
		b.add_theme_color_override("font_hover_color", C_STAMP)
		b.custom_minimum_size = Vector2(0, 44)
		b.pressed.connect(_pick.bind(id, b))
		box.add_child(b)
		_rows.append(b)
	var unsure := Button.new()
	unsure.text = "[  ]  " + tr("Nem emlékszem pontosan.")
	unsure.alignment = HORIZONTAL_ALIGNMENT_LEFT
	unsure.flat = true
	unsure.add_theme_font_override("font", font)
	unsure.add_theme_font_size_override("font_size", 22)
	unsure.add_theme_color_override("font_color", C_INK.lightened(0.25))
	unsure.custom_minimum_size = Vector2(0, 44)
	unsure.pressed.connect(func(): _pick(Duty.CANONS[randi() % Duty.CANONS.size()], unsure))
	box.add_child(unsure)
	_rows.append(unsure)
	box.add_child(_label(tr("Az ügy: ELJÁRÁS HIÁNYÁBAN MEGSZÜNTETVE."), font, 22))
	_sign = Button.new()
	_sign.text = tr("Aláírom – Szabó G. hdgy.")
	_sign.disabled = true
	_sign.custom_minimum_size = Vector2(0, 64)
	_sign.add_theme_font_size_override("font_size", 26)
	_sign.pressed.connect(func(): chosen.emit(_picked))
	box.add_child(_sign)


func _pick(id: String, btn: Button) -> void:
	_picked = id
	for b in _rows:
		b.text = b.text.replace("[x]", "[  ]")
	btn.text = btn.text.replace("[  ]", "[x]")
	_sign.disabled = false


func _label(t: String, font: Font, size: int, center := false) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", C_INK)
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
