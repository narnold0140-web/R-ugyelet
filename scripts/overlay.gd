extends Control
class_name Overlay
## Teljes képernyős szöveges oldalak: címkártya, átirat (írógép-effekt),
## anyád levele (kézírás – a hamis levél másképp dől), rádió, emlék, falujelentés, befejezés.
## Koppintásra továbblép; ha a szöveg még gépelődik, először kiírja egészben.
## Ami nem fér ki, az görgethető (húzás, görgő); a „Tovább” előbb lejjebb görget.

signal finished
signal page_shown(page: Dictionary)  ## minden megjelenített oldalnál (lapozáskor is)

enum Style { TITLE, TELEX, LETTER, NEWS, ENDING, MEMORY, REPORT, EVENT }

const DRAG_SLOP := 12.0

var _queue: Array = []
var _style := Style.TITLE
var _title := ""
var _text := ""
var _items: Array = []   ## [[fejléc, szöveg], …] – tagolt oldal (rádió, falujelentés)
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
var _body: Control         ## a görgethető szövegterület (vágással)
var _scroll := 0.0
var _scroll_target := 0.0
var _press_pos = null
var _dragged := false
var _bold: FontVariation
var _italic: FontVariation
var _subtitle := ""
var _hand := "anya"          ## kézírás: anya | hamis | vida
const HANDS := {"anya": "caveat", "hamis": "kalam", "vida": "patrick-hand"}
static var _hand_fonts := {}
var _portrait: Texture2D
var _outside: Texture2D = load("res://art/env/outside.jpg") if ResourceLoader.exists("res://art/env/outside.jpg") else null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	RpThought.push_slot(self, Rect2())  # amíg olvasol, Szabó nem gondolkodik hangosan
	visible = false
	_hint = Label.new()
	_hint.text = tr("koppints a folytatáshoz")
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
	more.text = tr("Tovább »")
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
	_prev_btn.text = tr("« Előző")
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
	_skip_btn.text = tr("Kihagyás »»")
	_skip_btn.add_theme_font_size_override("font_size", 28)
	_skip_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_skip_btn.offset_left = -240
	_skip_btn.offset_top = 20
	_skip_btn.offset_right = -30
	_skip_btn.offset_bottom = 90
	_skip_btn.visible = false
	_skip_btn.pressed.connect(skip)
	add_child(_skip_btn)
	_body = Control.new()
	_body.clip_contents = true
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.draw.connect(_draw_body)
	add_child(_body)
	move_child(_body, 0)
	_bold = FontVariation.new()
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.9
	_italic = FontVariation.new()
	_italic.base_font = ThemeDB.fallback_font
	_italic.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.22, 1), Vector2.ZERO)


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
	Sfx.play("paper_rustle", -8.0)
	_show(_history.pop_back())


func _next() -> void:
	if _queue.is_empty():
		visible = false
		finished.emit()
		return
	if not _cur.is_empty():
		_history.append(_cur)
		Sfx.play("paper_rustle", -8.0)  # lapozás (az első oldal megnyitása csendes)
	_show(_queue.pop_front())


func _show(p: Dictionary) -> void:
	_cur = p
	page_shown.emit(p)
	_prev_btn.visible = not _history.is_empty()
	_style = p.get("style", Style.TITLE)
	_title = p.get("title", "")
	_text = p.get("text", "")
	_items = p.get("items", [])
	_subtitle = p.get("subtitle", "")
	_portrait = Visitor.load_portrait(String(p.portrait)) if p.has("portrait") else null
	if not _items.is_empty() and _text == "":
		var parts := PackedStringArray()
		for it in _items:
			parts.append(String(it[0]) + "\n" + String(it[1]))
		_text = "\n\n".join(parts)
	_genuine = p.get("genuine", true)
	_hand = String(p.get("hand", "anya" if _genuine else "hamis"))
	_image = load(p.image) if p.has("image") and ResourceLoader.exists(p.image) else null
	_t = 0.0
	_shown = 0.0
	_speed = {Style.TELEX: 38.0, Style.LETTER: 60.0, Style.NEWS: 70.0, Style.ENDING: 28.0, Style.MEMORY: 45.0, Style.EVENT: 50.0}.get(_style, 999.0)
	if not _items.is_empty():
		_speed = 999.0  # tagolt oldal egyben jelenik meg
	_scroll = 0.0
	_scroll_target = 0.0
	var area := _area()
	_body.position = area.position
	_body.size = area.size
	_body.visible = _style != Style.TITLE
	queue_redraw()
	_body.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	# Érintésből emulált egéresemény kihagyva, hogy egy koppintás ne számítson kétszer.
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseMotion and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_scroll_by(-70.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 70.0, true)
		accept_event()
		return
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if event.pressed:
			_press_pos = event.position
			_dragged = false
		elif _press_pos != null:
			if not _dragged:
				_advance()
			_press_pos = null
		accept_event()
	elif event is InputEventScreenDrag or (event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		if _press_pos == null:
			return
		if not _dragged and event.position.distance_to(_press_pos) > DRAG_SLOP:
			_dragged = true
		if _dragged:
			_scroll_by(-event.relative.y, true)
		accept_event()


func max_scroll() -> float:
	return maxf(0.0, _content_height() - _body.size.y)


func _scroll_by(d: float, instant := false) -> void:
	_scroll_target = clampf(_scroll_target + d, 0.0, max_scroll())
	if instant:
		_scroll = _scroll_target


## Ha a szöveg még gépelődik, kiírja egészben; ha van még alatta, lejjebb görget; különben a következő oldal.
func _advance() -> void:
	if _shown < _text.length():
		_shown = _text.length()
	elif _scroll_target < max_scroll() - 1.0:
		_scroll_by(_body.size.y * 0.8)
	else:
		_next()


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	_shown = minf(_shown + delta * _speed, _text.length())
	# gépelés közben követi a szöveget
	if _shown < _text.length() and _items.is_empty() and _style != Style.TITLE:
		var typed := _text_height(_text.substr(0, int(_shown)))
		_scroll_target = maxf(_scroll_target, typed - _body.size.y)
	_scroll = lerpf(_scroll, _scroll_target, minf(1.0, delta * 12.0))
	var more := _scroll_target < max_scroll() - 1.0
	_hint.visible = _shown >= _text.length()
	_hint.text = tr("húzd fel, vagy koppints a folytatáshoz") if more else tr("koppints a folytatáshoz")
	queue_redraw()
	_body.queue_redraw()


## A görgethető szövegterület helye stílusonként.
func _area() -> Rect2:
	var vs := get_viewport_rect().size
	match _style:
		Style.TELEX:
			return Rect2(vs.x * 0.5 - 380, 94, 760, vs.y - 150 - 80)
		Style.LETTER:
			return Rect2(vs.x * 0.5 - 370, 74, 740, vs.y - 150 - 60)
		Style.NEWS:
			return Rect2(80, 140, vs.x - 160, vs.y - 140 - 120)
		Style.ENDING:
			return Rect2(vs.x * 0.5 - 520, 185, 1040, vs.y - 185 - 120)
		Style.MEMORY:
			return Rect2(vs.x * 0.5 - 470, 150, 940, vs.y - 150 - 125)
		Style.REPORT:
			return Rect2(vs.x * 0.5 - 420, 84, 840, vs.y - 150 - 70)
		Style.EVENT:
			return Rect2(70, 180, 660, vs.y - 180 - 125)
	return Rect2(0, 0, 0, 0)


func _font_size() -> int:
	match _style:
		Style.TELEX: return 32
		Style.LETTER: return {"anya": 38, "hamis": 31, "vida": 32}.get(_hand, 34)
		Style.NEWS: return 31
		Style.ENDING: return 33
		Style.MEMORY: return 31
		Style.REPORT: return 25
		Style.EVENT: return 29
	return 30


func _text_width() -> float:
	return 640.0 if _style == Style.LETTER else _body.size.x - 16.0


func _font_for_style() -> Font:
	if _style == Style.LETTER:
		return hand_font(_hand)
	return _italic if _style in [Style.MEMORY, Style.EVENT] else ThemeDB.fallback_font


## Kézírás-betűtípus (OFL, fonts/): a latin alap mellé a latin-ext a magyar ékezetekhez (ő, ű).
static func hand_font(hand: String) -> Font:
	if _hand_fonts.has(hand):
		return _hand_fonts[hand]
	var n: String = HANDS.get(hand, "caveat")
	var base_path := "res://fonts/%s-latin-400-normal.woff2" % n
	if not ResourceLoader.exists(base_path):
		return ThemeDB.fallback_font
	var base: FontFile = load(base_path)
	var ext: FontFile = load("res://fonts/%s-latin-ext-400-normal.woff2" % n)
	var f := FontVariation.new()
	f.base_font = base
	f.fallbacks = [ext, ThemeDB.fallback_font]
	_hand_fonts[hand] = f
	return f


func _text_height(t: String) -> float:
	var f: Font = _font_for_style()
	return f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, _text_width(), _font_size()).y + 40.0


func _content_height() -> float:
	if _style == Style.TITLE:
		return 0.0
	if _items.is_empty():
		return _text_height(_text)
	return _draw_items(false) + 20.0


## Tagolt oldal: fejléc (félkövér) + szöveg, közöttük vonal. draw=false: csak magasságot számol.
func _draw_items(draw: bool) -> float:
	var f := ThemeDB.fallback_font
	var fs := _font_size() if _style == Style.REPORT else 28
	var w := _body.size.x - 16.0
	var dark := _style == Style.REPORT
	var head_c := Color(0.3, 0.18, 0.1) if dark else Color(0.85, 0.7, 0.45)
	var text_c := Color(0.15, 0.13, 0.1) if dark else Color(0.82, 0.8, 0.72)
	var line_c := Color(0.4, 0.3, 0.2, 0.45) if dark else Color(0.6, 0.55, 0.4, 0.35)
	var y := 6.0 - _scroll
	for i in _items.size():
		var head := String(_items[i][0])
		var body := String(_items[i][1])
		if head != "":
			if draw:
				_body.draw_string(_bold, Vector2(0, y + fs), head, HORIZONTAL_ALIGNMENT_LEFT, w, fs, head_c)
			y += _bold.get_height(fs) + 4
		if body != "":
			if draw:
				_body.draw_multiline_string(f, Vector2(0, y + fs), body, HORIZONTAL_ALIGNMENT_LEFT, w, fs, -1, text_c)
			y += f.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y
		if i < _items.size() - 1:
			y += 14
			if draw:
				_body.draw_line(Vector2(0, y), Vector2(w, y), line_c, 1.5)
			y += 16
	return y + _scroll


func _draw_body() -> void:
	var f := ThemeDB.fallback_font
	var fs := _font_size()
	var txt := _text.substr(0, int(_shown))
	if not _items.is_empty():
		_draw_items(true)
	else:
		match _style:
			Style.TELEX:
				_body.draw_multiline_string(f, Vector2(0, fs + 4 - _scroll), txt, HORIZONTAL_ALIGNMENT_LEFT, _text_width(), fs, -1,
					Color(0.1, 0.1, 0.12))
			Style.LETTER:
				var hf := _font_for_style()
				var lh := hf.get_height(fs)
				var n := int((_content_height() + _body.size.y) / lh) + 2
				for i in n:
					var ly := 28.0 + lh * (i + 1) - lh * 0.75 - _scroll
					_body.draw_line(Vector2(10, ly), Vector2(730, ly), Color(0.55, 0.65, 0.8, 0.3), 1.0)
				# Kézírás: anyád kerek, kék, enyhén balra hajló; a hamis szögletes, fekete, jobbra; Vida szürke, nyomtatott.
				var skew: float = {"anya": -0.06, "hamis": 0.06, "vida": 0.0}.get(_hand, 0.0)
				var ink: Color = {"anya": Color(0.12, 0.2, 0.55), "hamis": Color(0.06, 0.06, 0.1), "vida": Color(0.25, 0.25, 0.28)}.get(_hand, Color.BLACK)
				_body.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(skew, 1), Vector2(70, 28 - _scroll)))
				_body.draw_multiline_string(hf, Vector2.ZERO, txt, HORIZONTAL_ALIGNMENT_LEFT, 640, fs, -1, ink)
				_body.draw_set_transform_matrix(Transform2D.IDENTITY)
			Style.NEWS:
				_body.draw_multiline_string(f, Vector2(0, fs + 4 - _scroll), txt, HORIZONTAL_ALIGNMENT_LEFT, _text_width(), fs, -1,
					Color(0.82, 0.8, 0.72))
			Style.ENDING:
				_body.draw_multiline_string(f, Vector2(0, fs + 4 - _scroll), txt, HORIZONTAL_ALIGNMENT_LEFT, _text_width(), fs, -1,
					Color(0.75, 0.72, 0.66))
			Style.EVENT:
				_body.draw_multiline_string(_italic, Vector2(0, fs + 4 - _scroll), txt, HORIZONTAL_ALIGNMENT_LEFT, _text_width(), fs, -1,
					Color(0.8, 0.78, 0.72))
			Style.MEMORY:
				_body.draw_multiline_string(_italic, Vector2(0, fs + 4 - _scroll), txt, HORIZONTAL_ALIGNMENT_LEFT, _text_width(), fs, -1,
					Color(0.68, 0.68, 0.64))
	# görgetősáv és alsó áttűnés, ha van még szöveg
	var ms := max_scroll()
	if ms > 0.0:
		var h := _body.size.y
		var bar_h := maxf(40.0, h * h / (h + ms))
		var bar_y := (h - bar_h) * (_scroll / ms)
		_body.draw_rect(Rect2(_body.size.x - 6, 0, 4, h), Color(0.5, 0.5, 0.45, 0.15))
		_body.draw_rect(Rect2(_body.size.x - 6, bar_y, 4, bar_h), Color(0.75, 0.7, 0.6, 0.7))
		if _scroll < ms - 1.0:
			var bg := _bg_color()
			for i in 12:
				var a := float(i) / 12.0
				_body.draw_rect(Rect2(0, h - 48 + i * 4, _body.size.x - 8, 4), Color(bg.r, bg.g, bg.b, a * 0.9))


func _bg_color() -> Color:
	match _style:
		Style.TELEX: return Color(0.86, 0.83, 0.72)
		Style.LETTER: return Color(0.9, 0.88, 0.8)
		Style.REPORT: return Color(0.84, 0.8, 0.66)
		Style.ENDING: return Color(0.0, 0.0, 0.0)
	return Color(0.02, 0.025, 0.025)


func _draw() -> void:
	var f := ThemeDB.fallback_font
	var vs := get_viewport_rect().size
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
		Style.LETTER:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.03, 0.03, 0.96))
			var paper2 := Rect2(vs.x * 0.5 - 390, 24, 780, vs.y - 150)
			draw_rect(paper2, Color(0.9, 0.88, 0.8))
			draw_string(f, paper2.position + Vector2(30, 38), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.4, 0.35, 0.3))
		Style.NEWS:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.025, 0.025, 0.97))
			draw_string(f, Vector2(80, 80), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(0.85, 0.7, 0.45))
			# recsegő rádió-hullám
			for x in range(80, int(vs.x) - 80, 6):
				var h := sin(x * 0.07 + _t * 9.0) * cos(x * 0.013 + _t * 2.0) * 8.0 * (1.0 if _shown < _text.length() else 0.2)
				draw_line(Vector2(x, 110), Vector2(x, 110 + h), Color(0.6, 0.55, 0.4, 0.5), 2.0)
		Style.MEMORY:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.015, 0.018, 0.02, 0.98))
			draw_string(_italic, Vector2(0, 100), _title, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 34, Color(0.55, 0.55, 0.52))
			draw_line(Vector2(vs.x * 0.5 - 60, 122), Vector2(vs.x * 0.5 + 60, 122), Color(0.4, 0.4, 0.38, 0.6), 1.0)
		Style.REPORT:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.03, 0.03, 0.025, 0.96))
			var pr := Rect2(vs.x * 0.5 - 460, 24, 920, vs.y - 150)
			draw_rect(pr, Color(0.84, 0.8, 0.66))
			draw_rect(pr.grow(-10), Color(0.4, 0.3, 0.2, 0.5), false, 1.5)
			draw_string(_bold, pr.position + Vector2(40, 46), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.3, 0.18, 0.1))
			draw_line(pr.position + Vector2(40, 58), pr.position + Vector2(pr.size.x - 40, 58), Color(0.3, 0.18, 0.1, 0.6), 2.0)
		Style.EVENT:  # tegnap éjjel: a köd, jobbra az utazó, balra a szöveg
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.025, 0.025))
			if _outside:
				draw_texture_rect(_outside, Rect2(Vector2.ZERO, vs), false, Color(0.35, 0.4, 0.4))
			if _portrait:
				var ph := vs.y * 0.86
				var pw := ph * _portrait.get_width() / float(_portrait.get_height())
				var drift := sin(_t * 0.6) * 6.0
				draw_texture_rect(_portrait, Rect2(vs.x - pw - 40 + drift, vs.y - ph, pw, ph), false, Color(0.7, 0.72, 0.7, 0.92))
			for i in 24:  # balról sötétedő sáv a szöveg alatt
				draw_rect(Rect2(i * 34.0, 0, 34, vs.y), Color(0, 0, 0, 0.82 * (1.0 - i / 24.0)))
			draw_string(f, Vector2(70, 110), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color(0.88, 0.84, 0.74))
			draw_string(f, Vector2(72, 150), _subtitle, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.8, 0.62, 0.38))
		Style.ENDING:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0, 0, 0))
			if _image:  # festett kép lassú közelítéssel, elsötétítve a szöveg alatt
				var z := 1.0 + minf(_t * 0.006, 0.15)
				var sz := vs * z
				draw_texture_rect(_image, Rect2((vs - sz) / 2.0, sz), false, Color(0.55, 0.55, 0.52))
				draw_rect(Rect2(0, 170, vs.x, vs.y - 170), Color(0, 0, 0, 0.55))
			draw_string(f, Vector2(0, 130), _title, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 70, Color(0.85, 0.8, 0.7))
