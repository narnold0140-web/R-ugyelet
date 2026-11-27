extends Control
class_name Overlay
## Teljes képernyős szöveges oldalak: címkártya, telex (írógép-effekt),
## anyád levele (kézírás – a hamis levél másképp dől), reggeli rádió, befejezés.
## Koppintásra továbblép; ha a szöveg még gépelődik, először kiírja egészben.

signal finished

enum Style { TITLE, TELEX, LETTER, NEWS, ENDING }

var _queue: Array = []
var _style := Style.TITLE
var _title := ""
var _text := ""
var _shown := 0.0
var _speed := 45.0
var _genuine := true
var _t := 0.0
var _hint: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_hint = Label.new()
	_hint.text = "koppints a folytatáshoz"
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.position = Vector2(-120, -50)
	_hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.55, 0.7))
	_hint.add_theme_font_size_override("font_size", 18)
	add_child(_hint)


## pages: [{style, title, text, genuine}]
func show_pages(pages: Array) -> void:
	_queue = pages.duplicate()
	visible = true
	_next()


func _next() -> void:
	if _queue.is_empty():
		visible = false
		finished.emit()
		return
	var p: Dictionary = _queue.pop_front()
	_style = p.get("style", Style.TITLE)
	_title = p.get("title", "")
	_text = p.get("text", "")
	_genuine = p.get("genuine", true)
	_shown = 0.0
	_speed = {Style.TELEX: 38.0, Style.LETTER: 60.0, Style.NEWS: 70.0, Style.ENDING: 28.0}.get(_style, 999.0)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if _shown < _text.length():
			_shown = _text.length()
		else:
			_next()
		accept_event()


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	_shown = minf(_shown + delta * _speed, _text.length())
	_hint.visible = _shown >= _text.length()
	queue_redraw()


func _draw() -> void:
	var f := ThemeDB.fallback_font
	var vs := get_viewport_rect().size
	var txt := _text.substr(0, int(_shown))
	match _style:
		Style.TITLE:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.025, 0.025))
			draw_string(f, Vector2(0, vs.y * 0.45), _title, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 64, Color(0.85, 0.82, 0.72))
			draw_string(f, Vector2(0, vs.y * 0.45 + 60), _text, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 26, Color(0.6, 0.58, 0.52))
		Style.TELEX:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.035, 0.03, 0.96))
			var paper := Rect2(vs.x * 0.5 - 330, 30, 660, vs.y - 80)
			draw_rect(paper, Color(0.86, 0.83, 0.72))
			for i in 30:  # perforáció
				draw_circle(Vector2(paper.position.x + 14, paper.position.y + 12 + i * 22), 4, Color(0.03, 0.035, 0.03))
				draw_circle(Vector2(paper.end.x - 14, paper.position.y + 12 + i * 22), 4, Color(0.03, 0.035, 0.03))
			draw_string(f, paper.position + Vector2(40, 46), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.45, 0.4, 0.35))
			draw_multiline_string(f, paper.position + Vector2(40, 96), txt, HORIZONTAL_ALIGNMENT_LEFT, 580, 26, -1,
				Color(0.1, 0.1, 0.12))
		Style.LETTER:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.03, 0.03, 0.96))
			var paper2 := Rect2(vs.x * 0.5 - 300, 40, 600, vs.y - 100)
			draw_rect(paper2, Color(0.9, 0.88, 0.8))
			for i in 16:
				draw_line(paper2.position + Vector2(30, 90 + i * 34), paper2.position + Vector2(570, 90 + i * 34),
					Color(0.55, 0.65, 0.8, 0.35), 1.0)
			# Kézírás: anyád írása balra dől és kék; a hamis írás jobbra dől, sötétebb, merevebb.
			var skew := -0.22 if _genuine else 0.2
			var ink := Color(0.12, 0.2, 0.5) if _genuine else Color(0.08, 0.08, 0.15)
			var tr := Transform2D(Vector2(1, 0), Vector2(skew, 1), paper2.position + Vector2(40, 78))
			draw_set_transform_matrix(tr)
			draw_multiline_string(f, Vector2.ZERO, txt, HORIZONTAL_ALIGNMENT_LEFT, 520, 24 if _genuine else 23, -1, ink)
			draw_set_transform_matrix(Transform2D.IDENTITY)
			draw_string(f, paper2.position + Vector2(30, 34), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.4, 0.35, 0.3))
		Style.NEWS:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.025, 0.025, 0.97))
			draw_string(f, Vector2(80, 80), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.85, 0.7, 0.45))
			# recsegő rádió-hullám
			for x in range(80, int(vs.x) - 80, 6):
				var h := sin(x * 0.07 + _t * 9.0) * cos(x * 0.013 + _t * 2.0) * 8.0 * (1.0 if _shown < _text.length() else 0.2)
				draw_line(Vector2(x, 110), Vector2(x, 110 + h), Color(0.6, 0.55, 0.4, 0.5), 2.0)
			draw_multiline_string(f, Vector2(80, 170), txt, HORIZONTAL_ALIGNMENT_LEFT, vs.x - 160, 25, -1,
				Color(0.82, 0.8, 0.72))
		Style.ENDING:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0, 0, 0))
			draw_string(f, Vector2(0, 140), _title, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 56, Color(0.85, 0.8, 0.7))
			draw_multiline_string(f, Vector2(vs.x * 0.5 - 420, 230), txt, HORIZONTAL_ALIGNMENT_LEFT, 840, 27, -1,
				Color(0.75, 0.72, 0.66))
