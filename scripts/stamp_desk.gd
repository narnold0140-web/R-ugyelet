extends Control
class_name StampDesk
## Kézi bélyegzés: az okmány az asztalra kerül, a bélyegzőt a kézbe veszed (követi az ujjad),
## visszairányításnál a betűkeréken beállítod az okot, aztán az okmányra ütsz.
## Az ütés animált (emelés, lecsapás, rázás, rezgés), a lenyomat az okmányon marad.

signal stamped(key: String, reason: String)
signal cancelled

const REASON_KEYS := ["A", "B", "C", "D", "E", "F"]
const COLORS := {"let_in": Color(0.2, 0.55, 0.25), "return": Color(0.75, 0.15, 0.12), "isolate": Color(0.1, 0.1, 0.1)}
const WORDS := {"let_in": "BELÉPTETVE", "return": "VISSZAIRÁNYÍTVA", "isolate": "ELKÜLÖNÍTETT ELLENŐRZÉS"}
const SHAPES := {"let_in": "◯", "return": "✕", "isolate": "▢"}

var key := ""                       ## melyik bélyegző van a kézben ("" = egyik sem)
var reason := "E"
var doc_title := ""
var doc_name := ""
var doc_lines := PackedStringArray()
var paper := Rect2(380, 150, 520, 330)
var _hand := Vector2(640, 560)
var _impressions: Array = []        ## [{pos, rot, key, reason}]
var _anim := 0.0                    ## 0 = nincs ütés; 1 → 0 animáció
var _anim_pos := Vector2.ZERO
var _shake := 0.0
var _busy := false
var _font: Font
var _stamp_tex := {}   ## key -> a festett bélyegző kivágott képe
var _wheel := Rect2()
var _armed := false
var _skip_release := false
var _start := Vector2.ZERO


const TYPE_FONT := "res://fonts/special-elite-latin-400-normal.woff2"
static var _type_font_cache: Font


## Írógépbetű (Special Elite + magyar ékezetek).
static func typewriter() -> Font:
	if _type_font_cache:
		return _type_font_cache
	if not ResourceLoader.exists(TYPE_FONT):
		return ThemeDB.fallback_font
	var f := FontVariation.new()
	f.base_font = load(TYPE_FONT)
	f.fallbacks = [load("res://fonts/special-elite-latin-ext-400-normal.woff2"), ThemeDB.fallback_font]
	_type_font_cache = f
	return f


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 20
	_font = typewriter()
	for k in ["let_in", "return", "isolate"]:
		var p := "res://art/props/desk_stamp_%s.png" % k
		if ResourceLoader.exists(p):
			_stamp_tex[k] = load(p)


## Az okmány az asztalra kerül, a megadott bélyegző a kézbe.
func begin(k: String, title: String, name: String, lines: PackedStringArray) -> void:
	key = k
	doc_title = title
	doc_name = name
	doc_lines = lines
	reason = "E"
	_impressions = []
	_anim = 0.0
	_busy = false
	_armed = false
	_skip_release = false
	visible = true
	_start = get_viewport().get_mouse_position() if is_inside_tree() else Vector2.ZERO
	_hand = _start if _start != Vector2.ZERO else Vector2(paper.end.x + 90, paper.end.y)
	queue_redraw()


func cycle_reason() -> void:
	reason = REASON_KEYS[(REASON_KEYS.find(reason) + 1) % REASON_KEYS.size()]
	queue_redraw()


## Ütés egy pontra. Okmányon kívül: nincs döntés, a bélyegző visszakerül a párnára.
func stamp(k: String, r: String, pos: Vector2) -> void:
	if _busy:
		return
	key = k
	reason = r
	if not paper.has_point(pos):
		visible = false
		key = ""
		cancelled.emit()
		return
	_busy = true
	_anim_pos = pos
	var tw := create_tween()
	tw.tween_method(func(v): _anim = v; queue_redraw(), 0.0, 1.0, 0.18).set_trans(Tween.TRANS_SINE)  # emelés
	tw.tween_method(func(v): _anim = v; queue_redraw(), 1.0, 0.0, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)  # lecsapás
	tw.tween_callback(func():
		_impressions.append({"pos": pos, "rot": randf_range(-0.12, 0.12), "key": k, "reason": r})
		_shake = 1.0
		if GameState.get("vibration_on") != false:
			Input.vibrate_handheld(70))
	tw.tween_interval(0.45)
	tw.tween_callback(func():
		visible = false
		_busy = false
		var done_key := key
		key = ""
		stamped.emit(done_key, r))


func _process(delta: float) -> void:
	if not visible:
		return
	_shake = maxf(_shake - delta * 5.0, 0.0)
	queue_redraw()


## Globális bemenet: a bélyegzőt az asztalról húzva is hozhatod (a lenyomás még az asztalé volt).
## Az első felengedés, ha nem húztad el, csak „kézbe veszi” a bélyegzőt; a következő koppintás üt.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseMotion and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	get_viewport().set_input_as_handled()
	if _busy:
		return
	if event is InputEventScreenDrag or event is InputEventMouseMotion:
		_hand = event.position
		queue_redraw()
		return
	var is_btn: bool = event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)
	if not is_btn:
		return
	if event.pressed:
		if key == "return" and _wheel.has_point(event.position):
			cycle_reason()
			_skip_release = true
			return
		_armed = true
		_hand = event.position
		return
	if _skip_release:
		_skip_release = false
		return
	if not _armed and event.position.distance_to(_start) < 40.0:
		_armed = true  # koppintással vette fel: a bélyegző a kézben marad
		return
	stamp(key, reason, event.position)


func _draw() -> void:
	var vs := get_viewport_rect().size
	var off := Vector2(randf_range(-6, 6), randf_range(-4, 4)) * _shake
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0, 0, 0, 0.55))
	# az okmány (papír, árnyék, gépelt sorok)
	var pr := Rect2(paper.position + off, paper.size)
	draw_rect(Rect2(pr.position + Vector2(8, 10), pr.size), Color(0, 0, 0, 0.35))
	draw_rect(pr, Color(0.9, 0.87, 0.77))
	draw_rect(pr.grow(-8), Color(0.45, 0.38, 0.28, 0.6), false, 1.5)
	draw_string(_font, pr.position + Vector2(24, 40), doc_title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.3, 0.25, 0.2))
	draw_string(_font, pr.position + Vector2(24, 80), doc_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.1, 0.1, 0.12))
	for i in doc_lines.size():
		draw_string(_font, pr.position + Vector2(24, 116 + i * 26), doc_lines[i], HORIZONTAL_ALIGNMENT_LEFT, pr.size.x - 48, 17, Color(0.2, 0.2, 0.22))
	# lenyomatok
	for imp in _impressions:
		_draw_impression(imp.pos + off, imp.rot, imp.key, imp.reason, 1.0)
	# a bélyegző a kézben (ütés közben emelkedik, aztán lecsap)
	if key != "":
		var p := _anim_pos if _busy else _hand
		var lift := 26.0 * _anim if _busy else 18.0
		var col: Color = COLORS[key]
		var sh := 1.0 - lift / 30.0
		draw_set_transform(p + Vector2(0, 6), 0.0, Vector2(1.0, 0.35))
		draw_circle(Vector2.ZERO, 40.0 + lift * 0.6, Color(0, 0, 0, 0.18 + 0.2 * sh))  # árnyék
		draw_set_transform(Vector2.ZERO)
		var body := Rect2(p + Vector2(-36, -124 - lift), Vector2(72, 124))
		if _stamp_tex.has(key):
			draw_texture_rect(_stamp_tex[key], body, false)
		else:
			draw_rect(Rect2(p + Vector2(-44, -34 - lift), Vector2(88, 34)), col.darkened(0.2))
			draw_rect(Rect2(p + Vector2(-14, -90 - lift), Vector2(28, 58)), Color(0.45, 0.3, 0.18))
		if key == "return":  # a betűkerék a bélyegző oldalán
			draw_circle(p + Vector2(0, -22 - lift), 11, Color(0.15, 0.12, 0.1))
			draw_string(_font, p + Vector2(-11, -15 - lift), reason, HORIZONTAL_ALIGNMENT_CENTER, 22, 16, Color(0.95, 0.9, 0.8))
	# betűkerék (csak a piros bélyegzőn): koppintásra fordul, mellette a jelentése
	_wheel = Rect2(paper.end.x + 30, paper.position.y + 20, 80, 80) if key == "return" else Rect2()
	if key == "return" and not _busy:
		draw_circle(_wheel.get_center(), 40, Color(0.25, 0.2, 0.15))
		draw_arc(_wheel.get_center(), 40, 0, TAU, 32, Color(0.85, 0.75, 0.5), 3.0)
		draw_string(_font, _wheel.position + Vector2(0, 54), reason, HORIZONTAL_ALIGNMENT_CENTER, _wheel.size.x, 40, Color(0.95, 0.9, 0.8))
		draw_multiline_string(_font, Vector2(paper.end.x + 20, paper.position.y + 130), "%s – %s\n(koppints a kerékre)" % [reason, GameState.REASONS[reason]],
			HORIZONTAL_ALIGNMENT_LEFT, 240, 17, -1, Color(0.95, 0.9, 0.78))
	draw_string(_font, Vector2(0, vs.y - 24), "Vidd a bélyegzőt az okmányra, és engedd el. Mellé engedve visszateszed.",
		HORIZONTAL_ALIGNMENT_CENTER, vs.x, 18, Color(0.9, 0.86, 0.75, 0.8))


func _draw_impression(pos: Vector2, rot: float, k: String, r: String, a: float) -> void:
	var col: Color = COLORS[k]
	col.a = 0.82 * a
	draw_set_transform(pos, rot)
	var rr := Rect2(-120, -34, 240, 68)
	draw_rect(rr, col, false, 4.0)
	draw_rect(rr.grow(-6), col, false, 1.5)
	var txt: String = WORDS[k] + ("  · " + r if k == "return" else "")
	draw_string(_font, Vector2(-120, 8), txt, HORIZONTAL_ALIGNMENT_CENTER, 240, 18 if k != "isolate" else 13, col)
	if GameState.get("stamp_shapes") == true:
		draw_string(_font, Vector2(-112, -12), SHAPES[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col)
	# kopott tinta: hiányos foltok
	var rng := RandomNumberGenerator.new()
	rng.seed = int(pos.x * 13 + pos.y)
	for i in 26:
		draw_circle(Vector2(rng.randf_range(-118, 118), rng.randf_range(-32, 32)), rng.randf_range(1.5, 4.0), Color(0.9, 0.87, 0.77, 0.7))
	draw_set_transform(Vector2.ZERO)
