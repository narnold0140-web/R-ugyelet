extends Node2D
class_name Cat
## Dagi, a szolgálati macska. Kövér, cirmos. Kódból rajzolt, festett hatású
## figura (később cserélhető AI-sprite-ra). Állapotok: alszik, ül, dorombol,
## fúj (és elbújik az asztal alá), ásít (nem érdekli).

signal reaction_done(kind: String)

enum Mood { SLEEP, SIT, PURR, HISS, HIDDEN, YAWN }

var mood := Mood.SLEEP
var _t := 0.0
var _mood_t := 0.0
var _hide := 0.0

const FUR := Color(0.55, 0.45, 0.33)
const STRIPE := Color(0.3, 0.23, 0.16)
const BELLY := Color(0.78, 0.7, 0.58)
const OUTLINE := Color(0.08, 0.06, 0.05)

var tex_sleep: Texture2D
var tex_sit: Texture2D


func _ready() -> void:
	if ResourceLoader.exists("res://art/props/cat_sleep.png"):
		tex_sleep = load("res://art/props/cat_sleep.png")
		tex_sit = load("res://art/props/cat_sit.png")


func _process(delta: float) -> void:
	_t += delta
	_mood_t += delta
	var target_hide := 1.0 if mood == Mood.HIDDEN or (mood == Mood.HISS and _mood_t > 1.4) else 0.0
	_hide = move_toward(_hide, target_hide, delta * 2.0)
	if mood == Mood.HISS and _mood_t > 1.6:
		_set_mood(Mood.HIDDEN)
	elif (mood == Mood.PURR and _mood_t > 3.0) or (mood == Mood.YAWN and _mood_t > 2.0):
		_set_mood(Mood.SLEEP)
	elif mood == Mood.HIDDEN and _mood_t > 6.0:
		_set_mood(Mood.SLEEP)
	queue_redraw()


func _set_mood(m: Mood) -> void:
	mood = m
	_mood_t = 0.0


func wake() -> void:
	if mood == Mood.SLEEP:
		_set_mood(Mood.SIT)


## Reakció a látogatóra: "purr" | "hiss" | "ignore"
func react(kind: String) -> void:
	match kind:
		"purr": _set_mood(Mood.PURR)
		"hiss": _set_mood(Mood.HISS)
		_: _set_mood(Mood.YAWN)
	reaction_done.emit(kind)


func pet() -> void:
	_set_mood(Mood.PURR)


func _draw() -> void:
	if tex_sleep:
		_draw_sprite()
		return
	var y_off := _hide * 120.0
	var breathe := sin(_t * (1.2 if mood == Mood.SLEEP else 2.4)) * 2.0
	var shake := Vector2(randf_range(-1, 1), 0) if mood == Mood.PURR else Vector2.ZERO
	var puff := 1.18 if mood == Mood.HISS else 1.0
	draw_set_transform(Vector2(0, y_off) + shake, 0.0, Vector2(puff, puff))

	if mood == Mood.SLEEP or (mood == Mood.HIDDEN):
		# összegömbölyödve
		_ellipse(Vector2(0, 0), Vector2(58, 30 + breathe), FUR)
		for i in 4:
			draw_arc(Vector2(-30 + i * 18, -4), 18, PI * 1.1, PI * 1.9, 8, STRIPE, 4.0)
		_ellipse(Vector2(-44, 4), Vector2(22, 18), FUR)      # fej
		_ears(Vector2(-44, -10), 0.8)
		draw_line(Vector2(-54, 4), Vector2(-46, 6), OUTLINE, 2.0)  # csukott szem
		draw_line(Vector2(-40, 6), Vector2(-32, 4), OUTLINE, 2.0)
		draw_arc(Vector2(10, 14), 46, 0.2, 1.6, 12, FUR, 10.0)   # farok körbe
		if mood == Mood.SLEEP:
			var z := fmod(_t, 3.0)
			draw_string(ThemeDB.fallback_font, Vector2(-60, -30 - z * 10), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
				Color(0.9, 0.9, 0.85, 1.0 - z / 3.0))
	else:
		# ülő macska
		var arch := -10.0 if mood == Mood.HISS else 0.0
		_ellipse(Vector2(0, -10 + arch), Vector2(44, 46 + breathe), FUR)
		_ellipse(Vector2(0, 2), Vector2(26, 30), BELLY)
		for i in 3:
			draw_arc(Vector2(0, -30 + i * 14 + arch), 40, PI * 1.15, PI * 1.85, 10, STRIPE, 4.0)
		var head := Vector2(0, -66 + arch)
		_ellipse(head, Vector2(30, 26), FUR)
		_ears(head + Vector2(0, -18), 1.0 if mood != Mood.HISS else 0.6)
		# szemek
		if mood == Mood.YAWN:
			draw_line(head + Vector2(-16, -4), head + Vector2(-6, -2), OUTLINE, 2.0)
			draw_line(head + Vector2(6, -2), head + Vector2(16, -4), OUTLINE, 2.0)
			_ellipse(head + Vector2(0, 10), Vector2(7, 9 * minf(_mood_t * 2.0, 1.0)), Color(0.5, 0.15, 0.15))
		elif mood == Mood.PURR:
			draw_arc(head + Vector2(-11, -2), 5, PI, TAU, 6, OUTLINE, 2.0)
			draw_arc(head + Vector2(11, -2), 5, PI, TAU, 6, OUTLINE, 2.0)
			draw_string(ThemeDB.fallback_font, head + Vector2(30, -20), "rrrr", HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
				Color(0.95, 0.9, 0.75, 0.8))
		else:
			var pupil := 1.5 if mood == Mood.SIT else 5.0
			for sx in [-11.0, 11.0]:
				_ellipse(head + Vector2(sx, -2), Vector2(6, 5), Color(0.75, 0.7, 0.25))
				_ellipse(head + Vector2(sx, -2), Vector2(pupil, 4.5), OUTLINE)
		if mood == Mood.HISS:
			_ellipse(head + Vector2(0, 10), Vector2(8, 6), Color(0.45, 0.1, 0.1))
			draw_line(head + Vector2(-3, 6), head + Vector2(-2, 12), Color.WHITE, 2.0)
			draw_line(head + Vector2(3, 6), head + Vector2(2, 12), Color.WHITE, 2.0)
		# bajusz
		for s in [-1.0, 1.0]:
			for k in 2:
				draw_line(head + Vector2(8 * s, 6 + k * 3), head + Vector2(34 * s, 2 + k * 7), Color(0.9, 0.88, 0.8, 0.7), 1.0)
		# farok: csapkod, ha ideges; égnek áll, ha fúj
		var tail_a := sin(_t * (6.0 if mood == Mood.HISS else 1.5)) * 0.4
		var base := Vector2(36, 20)
		var tip := base + Vector2(40, -50).rotated(tail_a - (0.8 if mood == Mood.HISS else 0.0))
		draw_line(base, (base + tip) / 2 + Vector2(14, 0), FUR, 10.0)
		draw_line((base + tip) / 2 + Vector2(14, 0), tip, FUR, 9.0)
	draw_set_transform(Vector2.ZERO)


func _ellipse(c: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_colored_polygon(pts, col)
	pts.append(pts[0])
	draw_polyline(pts, OUTLINE, 2.0)


func _ears(c: Vector2, up: float) -> void:
	for s in [-1.0, 1.0]:
		var p := PackedVector2Array([c + Vector2(8 * s, 4), c + Vector2(24 * s, -14 * up), c + Vector2(26 * s, 8)])
		draw_colored_polygon(p, FUR)
		p.append(p[0])
		draw_polyline(p, OUTLINE, 2.0)


func _draw_sprite() -> void:
	## Festett Dagi: alvó / ülő kép, hangulat szerinti mozgással.
	var font := ThemeDB.fallback_font
	var sleeping := mood == Mood.SLEEP or mood == Mood.HIDDEN
	var tex := tex_sleep if sleeping else tex_sit
	var h := 92.0 if sleeping else 128.0
	var sz := Vector2(h * tex.get_width() / float(tex.get_height()), h)
	var breathe := 1.0 + sin(_t * (1.2 if sleeping else 2.2)) * 0.015
	var off := Vector2(0, _hide * 150.0)
	var sc := Vector2(1.0, breathe)
	var col := Color(0.82, 0.8, 0.74)
	if mood == Mood.HISS:
		sc *= 1.12
		off += Vector2(randf_range(-2, 2), randf_range(-1, 1))
		col = Color(1.0, 0.75, 0.7)
	elif mood == Mood.PURR:
		off += Vector2(randf_range(-0.8, 0.8), 0)
	draw_set_transform(off, 0.0, sc)
	draw_texture_rect(tex, Rect2(Vector2(-sz.x / 2, -sz.y + 30), sz), false, col)
	draw_set_transform(Vector2.ZERO)
	match mood:
		Mood.SLEEP:
			var z := fmod(_t, 3.0)
			draw_string(font, Vector2(-sz.x / 2 + 8, -sz.y + 20 - z * 10), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 18,
				Color(0.95, 0.92, 0.85, 1.0 - z / 3.0))
		Mood.PURR:
			draw_string(font, Vector2(sz.x / 2 - 20, -sz.y + 20), "rrrr", HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
				Color(0.95, 0.9, 0.75, 0.85))
		Mood.HISS:
			draw_string(font, Vector2(sz.x / 2 - 30, -sz.y + 10), "SSSZ!", HORIZONTAL_ALIGNMENT_LEFT, -1, 20,
				Color(1.0, 0.45, 0.35, 0.95))
		Mood.YAWN:
			draw_string(font, Vector2(sz.x / 2 - 20, -sz.y + 20), "...", HORIZONTAL_ALIGNMENT_LEFT, -1, 18,
				Color(0.9, 0.9, 0.85, 0.8))
