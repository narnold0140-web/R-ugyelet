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
var _image: Texture2D
var _history: Array = []   ## a már látott oldalak (visszalapozáshoz)
var _cur: Dictionary = {}
var _prev_btn: Button
var _skip_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_hint = Label.new()
	_hint.text = "koppints a folytatáshoz"
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -60
	_hint.offset_bottom = -20
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.55, 0.8))
	_hint.add_theme_font_size_override("font_size", 24)
	add_child(_hint)
	# Látható gomb is: iOS-en a Button biztosan megkapja az érintést.
	var more := Button.new()
	more.text = "Tovább »"
	more.custom_minimum_size = Vector2(190, 84)
	more.add_theme_font_size_override("font_size", 30)
	more.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	more.offset_left = -220
	more.offset_top = -110
	more.offset_right = -30
	more.offset_bottom = -26
	more.pressed.connect(_advance)
	add_child(more)
	_prev_btn = Button.new()
	_prev_btn.text = "« Előző"
	_prev_btn.add_theme_font_size_override("font_size", 30)
	_prev_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_prev_btn.offset_left = 30
	_prev_btn.offset_top = -110
	_prev_btn.offset_right = 220
	_prev_btn.offset_bottom = -26
	_prev_btn.visible = false
	_prev_btn.pressed.connect(_prev)
	add_child(_prev_btn)
	_skip_btn = Button.new()
	_skip_btn.text = "Kihagyás »»"
	_skip_btn.add_theme_font_size_override("font_size", 28)
	_skip_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_skip_btn.offset_left = -240
	_skip_btn.offset_top = 20
	_skip_btn.offset_right = -30
	_skip_btn.offset_bottom = 90
	_skip_btn.visible = false
	_skip_btn.pressed.connect(skip)
	add_child(_skip_btn)


## pages: [{style, title, text, genuine}]
## start: melyik oldalon nyíljon; az előtte lévők az „« Előző” gombbal érhetők el.
## skippable: „Kihagyás” gomb a jobb felső sarokban (a bevezetőnél).
func show_pages(pages: Array, start := 0, skippable := false) -> void:
	_skip_btn.visible = skippable
	_history = pages.slice(0, start)
	_queue = pages.slice(start)
	_cur = {}
	visible = true
	_next()


## Az összes hátralévő oldalt átugorja.
func skip() -> void:
	_queue.clear()
	_cur = {}
	_next()


func _prev() -> void:
	if _history.is_empty():
		return
	_queue.push_front(_cur)
	_show(_history.pop_back())


func _next() -> void:
	if _queue.is_empty():
		visible = false
		finished.emit()
		return
	if not _cur.is_empty():
		_history.append(_cur)
	_show(_queue.pop_front())


func _show(p: Dictionary) -> void:
	_cur = p
	_prev_btn.visible = not _history.is_empty()
	_style = p.get("style", Style.TITLE)
	_title = p.get("title", "")
	_text = p.get("text", "")
	_genuine = p.get("genuine", true)
	_image = load(p.image) if p.has("image") and ResourceLoader.exists(p.image) else null
	_t = 0.0
	_shown = 0.0
	_speed = {Style.TELEX: 38.0, Style.LETTER: 60.0, Style.NEWS: 70.0, Style.ENDING: 28.0}.get(_style, 999.0)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	# Érintésből emulált egérkattintás kihagyva, hogy egy koppintás ne lapozzon kettőt.
	var touch := event is InputEventScreenTouch
	var click := event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION
	if (touch or click) and event.pressed:
		_advance()
		accept_event()


## Ha a szöveg még gépelődik, kiírja egészben; különben a következő oldal.
func _advance() -> void:
	if _shown < _text.length():
		_shown = _text.length()
	else:
		_next()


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
			draw_string(f, Vector2(0, vs.y * 0.45), _title, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 84, Color(0.85, 0.82, 0.72))
			draw_string(f, Vector2(0, vs.y * 0.45 + 70), _text, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 34, Color(0.6, 0.58, 0.52))
		Style.TELEX:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.035, 0.03, 0.96))
			var paper := Rect2(vs.x * 0.5 - 420, 24, 840, vs.y - 150)
			draw_rect(paper, Color(0.86, 0.83, 0.72))
			for i in 30:  # perforáció
				draw_circle(Vector2(paper.position.x + 14, paper.position.y + 12 + i * 22), 4, Color(0.03, 0.035, 0.03))
				draw_circle(Vector2(paper.end.x - 14, paper.position.y + 12 + i * 22), 4, Color(0.03, 0.035, 0.03))
			draw_string(f, paper.position + Vector2(40, 50), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.45, 0.4, 0.35))
			draw_multiline_string(f, paper.position + Vector2(40, 104), txt, HORIZONTAL_ALIGNMENT_LEFT, 760, 32, -1,
				Color(0.1, 0.1, 0.12))
		Style.LETTER:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.03, 0.03, 0.96))
			var paper2 := Rect2(vs.x * 0.5 - 390, 24, 780, vs.y - 150)
			draw_rect(paper2, Color(0.9, 0.88, 0.8))
			var lsz := 30 if _genuine else 29
			var lh := f.get_height(lsz)
			for i in 12:
				var ly := 78.0 + lh * (i + 1) - lh * 0.75
				draw_line(paper2.position + Vector2(30, ly), paper2.position + Vector2(750, ly),
					Color(0.55, 0.65, 0.8, 0.35), 1.0)
			# Kézírás: anyád írása balra dől és kék; a hamis írás jobbra dől, sötétebb, merevebb.
			var skew := -0.22 if _genuine else 0.2
			var ink := Color(0.12, 0.2, 0.5) if _genuine else Color(0.08, 0.08, 0.15)
			var tr := Transform2D(Vector2(1, 0), Vector2(skew, 1), paper2.position + Vector2(90, 78))
			draw_set_transform_matrix(tr)
			draw_multiline_string(f, Vector2.ZERO, txt, HORIZONTAL_ALIGNMENT_LEFT, 640, lsz, -1, ink)
			draw_set_transform_matrix(Transform2D.IDENTITY)
			draw_string(f, paper2.position + Vector2(30, 38), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.4, 0.35, 0.3))
		Style.NEWS:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.025, 0.025, 0.97))
			draw_string(f, Vector2(80, 80), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(0.85, 0.7, 0.45))
			# recsegő rádió-hullám
			for x in range(80, int(vs.x) - 80, 6):
				var h := sin(x * 0.07 + _t * 9.0) * cos(x * 0.013 + _t * 2.0) * 8.0 * (1.0 if _shown < _text.length() else 0.2)
				draw_line(Vector2(x, 110), Vector2(x, 110 + h), Color(0.6, 0.55, 0.4, 0.5), 2.0)
			draw_multiline_string(f, Vector2(80, 175), txt, HORIZONTAL_ALIGNMENT_LEFT, vs.x - 160, 31, -1,
				Color(0.82, 0.8, 0.72))
		Style.ENDING:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0, 0, 0))
			if _image:  # festett kép lassú közelítéssel, elsötétítve a szöveg alatt
				var z := 1.0 + minf(_t * 0.006, 0.15)
				var sz := vs * z
				draw_texture_rect(_image, Rect2((vs - sz) / 2.0, sz), false, Color(0.55, 0.55, 0.52))
				draw_rect(Rect2(0, 170, vs.x, vs.y - 170), Color(0, 0, 0, 0.55))
			draw_string(f, Vector2(0, 130), _title, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 70, Color(0.85, 0.8, 0.7))
			draw_multiline_string(f, Vector2(vs.x * 0.5 - 520, 220), txt, HORIZONTAL_ALIGNMENT_LEFT, 1040, 33, -1,
				Color(0.75, 0.72, 0.66))
