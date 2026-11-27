extends Control
class_name DocumentView
## Iratok az asztalon: lapozható, kinagyított nézet. UV-lámpával a Hasonmás
## pecsétjének tintája „fut”.

signal closed

var docs: Array = []
var index := 0
var uv_on := false
var uv_available := false
var stamp_runs := false
var date_today := ""
var wanted := false

var _t := 0.0
var _paper: Control
var _uv_btn: Button
var _page_lbl: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_paper = Control.new()
	_paper.position = Vector2(340, 70)
	_paper.size = Vector2(600, 400)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.draw.connect(_draw_paper)
	add_child(_paper)

	var bar := HBoxContainer.new()
	bar.position = Vector2(340, 490)
	bar.size = Vector2(600, 60)
	bar.add_theme_constant_override("separation", 12)
	add_child(bar)
	var prev := _btn("◀", func(): _page(-1))
	bar.add_child(prev)
	_page_lbl = Label.new()
	_page_lbl.custom_minimum_size.x = 110
	_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar.add_child(_page_lbl)
	bar.add_child(_btn("▶", func(): _page(1)))
	_uv_btn = _btn("UV-lámpa", func():
		uv_on = not uv_on
		_uv_btn.text = "UV ki" if uv_on else "UV-lámpa")
	bar.add_child(_uv_btn)
	bar.add_child(_btn("Vissza", close))


func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(130, 76)
	b.pressed.connect(cb)
	return b


func open(ch: Dictionary, tells: Dictionary, has_uv: bool, today: String, is_wanted: bool) -> void:
	docs = ch.get("documents", [])
	index = 0
	uv_on = false
	uv_available = has_uv
	stamp_runs = tells.get("uv", "dry") == "runs"
	date_today = today
	wanted = is_wanted
	_uv_btn.visible = has_uv
	_uv_btn.text = "UV-lámpa"
	visible = true
	_page(0)


func close() -> void:
	visible = false
	closed.emit()


func _page(d: int) -> void:
	if docs.is_empty():
		_page_lbl.text = "–"
	else:
		index = clampi(index + d, 0, docs.size() - 1)
		_page_lbl.text = "%d / %d" % [index + 1, docs.size()]
	_paper.queue_redraw()


func _process(delta: float) -> void:
	if visible:
		_t += delta
		_paper.queue_redraw()


func _draw_paper() -> void:
	var f := ThemeDB.fallback_font
	var r := Rect2(Vector2.ZERO, _paper.size)
	if docs.is_empty():
		_paper.draw_rect(r, Color(0.12, 0.12, 0.11))
		_paper.draw_string(f, Vector2(40, 200), "Nincsenek iratai.", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.8, 0.75, 0.7))
		return
	var d: Dictionary = docs[index]
	var paper := Color(0.86, 0.82, 0.7)
	_paper.draw_rect(r, paper)
	_paper.draw_rect(r, Color(0.3, 0.25, 0.2), false, 3.0)
	# fejléc
	_paper.draw_rect(Rect2(0, 0, r.size.x, 56), Color(0.32, 0.38, 0.3))
	_paper.draw_string(f, Vector2(20, 38), String(d.type).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.92, 0.9, 0.8))
	# fénykép helye
	_paper.draw_rect(Rect2(20, 80, 130, 170), Color(0.55, 0.52, 0.45))
	_paper.draw_circle(Vector2(85, 140), 34, Color(0.42, 0.4, 0.36))
	_paper.draw_rect(Rect2(40, 180, 90, 70), Color(0.42, 0.4, 0.36))
	var ink := Color(0.12, 0.12, 0.18)
	var y := 100.0
	for pair in [["Név", d.name], ["Született", d.born], ["Kiállítva", d.issued], ["Érvényes", d.valid], ["Kiállító", d.stamp]]:
		if String(pair[1]) == "":
			continue
		_paper.draw_string(f, Vector2(175, y), pair[0] + ":", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(0.35, 0.32, 0.28))
		_paper.draw_string(f, Vector2(300, y), String(pair[1]), HORIZONTAL_ALIGNMENT_LEFT, 300, 26, ink)
		y += 38.0
	if String(d.get("note", "")) != "":
		_paper.draw_multiline_string(f, Vector2(20, 300), String(d.note), HORIZONTAL_ALIGNMENT_LEFT, 380, 21, -1,
			Color(0.3, 0.2, 0.15))
	_paper.draw_string(f, Vector2(20, r.size.y - 14), "Mai dátum: " + date_today, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.4, 0.35, 0.3))
	if wanted:
		_paper.draw_string(f, Vector2(380, 300), "KÖRÖZÖTT", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.7, 0.1, 0.1))

	# pecsét
	var sc := Vector2(500, 300)
	var stamp_col := Color(0.55, 0.12, 0.15, 0.85)
	_paper.draw_arc(sc, 52, 0, TAU, 40, stamp_col, 5.0)
	_paper.draw_arc(sc, 40, 0, TAU, 40, stamp_col, 2.0)
	_paper.draw_string(f, sc + Vector2(-34, 6), "PECSÉT", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, stamp_col)

	# UV-fény
	if uv_on:
		_paper.draw_rect(r, Color(0.35, 0.1, 0.6, 0.45))
		var glow := Color(0.75, 0.55, 1.0, 0.9)
		_paper.draw_arc(sc, 52, 0, TAU, 40, glow, 5.0)
		if stamp_runs:
			var rng := RandomNumberGenerator.new()
			rng.seed = 5
			for i in 9:
				var x := sc.x - 45 + i * 11 + rng.randf_range(-3, 3)
				var len := fmod(_t * (20.0 + rng.randf() * 25.0), 120.0)
				_paper.draw_line(Vector2(x, sc.y + 30), Vector2(x + 1, sc.y + 30 + len), glow, 3.0)
