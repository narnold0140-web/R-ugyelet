class_name RpInspectionView
extends Control
## Reggeli Osztály-ellenőrzés felülete az RpInspection logikájához: kérdésenként magyarázat
## (A–F indokkód), beismerés vagy tagadás, végül összesítés. Időnyomás nincs.

signal done(summary: Dictionary)

var insp := RpInspection.new()
var _box: VBoxContainer
var _qs: Array = []
var _i := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.08, 0.07, 0.94)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var paper := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = ReportForm.C_PAPER
	sb.set_content_margin_all(28)
	paper.add_theme_stylebox_override("panel", sb)
	paper.custom_minimum_size = Vector2(980, 0)
	center.add_child(paper)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 8)
	paper.add_child(_box)
	var t := Theme.new()
	t.default_font = ReportForm.typewriter_font()
	t.default_font_size = 19
	theme = t


## Indítás: a kérdések az utolsó ellenőrzés óta történtekből. Kérdés nélkül azonnal zár.
func start() -> void:
	insp.discipline_hook = Procedures.hook()
	_qs = insp.begin()
	_i = 0
	_show()


func _show() -> void:
	for c in _box.get_children():
		c.queue_free()
	_line(tr("ELKÜLÖNÍTETT OSZTÁLY – REGGELI SZEMLE, %d. ÉJ") % insp.night, 24)
	if _i >= _qs.size():
		var s := insp.finish()
		_line(summary_text(s), 20)
		_btn(tr("Aláírom"), func(): done.emit(s))
		return
	var q: Dictionary = _qs[_i]
	_line(tr("A zöld kabátos ellenőr kérdez (%d/%d):") % [_i + 1, _qs.size()], 18)
	var txt := String(q.text)
	var inc: Dictionary = q.get("incident", {})
	if inc.has("type"):  # a belső típusnév helyett a jelentésűrlap magyar címe
		txt = txt.replace("(%s," % inc.type, "(%s," % ReportForm.incident_title(ReportForm.schema(), inc))
	_line(txt, 22)
	var codes: Dictionary = RpInspection.cfg().get("reason_codes", {})
	for code in codes:
		_btn("%s – %s" % [code, tr(String(codes[code]))], _answer.bind("magyarazat", code))
	_btn(tr("Beismerem."), _answer.bind("beismeres", ""))
	_btn(tr("Ilyen nem történt."), _answer.bind("tagadas", ""))


func _answer(kind: String, code: String) -> void:
	insp.answer(_i, kind, code)
	_i += 1
	_show()


static func summary_text(s: Dictionary) -> String:
	if int(s.questions) == 0:
		return TranslationServer.translate("Az ellenőr átlapozta a naplót, és szó nélkül aláírta.")
	var out := PackedStringArray()
	out.append(TranslationServer.translate("Rendben, százados elvtárs. Eltérés nincs.") if s.clean else TranslationServer.translate("Fegyelmi súly: %d.") % int(s.fegyelmi))
	if not s.seized.is_empty():
		out.append(TranslationServer.translate("Lefoglalva: %d lap a falról.") % s.seized.size())
	if s.weapon_withheld:
		out.append(TranslationServer.translate("A következő szolgálatra fegyvert nem vételezhet."))
	return "\n".join(out)


func _line(text: String, size: int) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", ReportForm.C_INK)
	_box.add_child(l)


func _btn(text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 42)
	b.pressed.connect(cb)
	_box.add_child(b)
