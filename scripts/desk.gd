extends Control
class_name Desk
## A fülke asztala mint kezelőfelület: gombok helyett tárgyak (dosszié, UV-lámpa, zseblámpa,
## kartoték, tárca, notesz, jegyzettömb, bélyegzők), a párkányon a lehelet-tábla és a próba-cetli.
## Koppintásra `item_tapped(name)`; a bélyegzőre húzás/dupla koppintás `stamp_picked(key)`.

signal item_tapped(name: String)
signal stamp_picked(key: String)

const Y := 604.0                    ## az asztallap teteje
const TYPE_FONT := "res://fonts/special-elite-latin-400-normal.woff2"

## név -> {rect, tex, label, kind}; a kind: "desk" (asztalon) | "sill" (párkányon) | "stamp"
var items := {}
var enabled := {}                   ## név -> használható-e most (halvány, ha nem)
var visible_items := {}             ## név -> ott van-e egyáltalán (pl. zseblámpa a 3. éjtől)
var badges := {}                    ## név -> új-jelzés (piros ceruzás karika)
var notes := {}                     ## név -> Vida cédulája (első éjszaka)
var special_label := ""
var _hover := ""
var _press := ""
var _press_t := 0.0
var _t := 0.0
var _wood: Texture2D
var type_font: Font
static var _type_font_cache: Font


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
	mouse_filter = Control.MOUSE_FILTER_STOP  # csak a tárgyak fölött fog el eseményt (_has_point)
	type_font = typewriter()
	_wood = _tex("desk_wood")
	_add("documents", Rect2(18, Y + 6, 104, 82), "dosszie", "IRATOK")
	_add("uv", Rect2(130, Y + 14, 84, 70), "uv_lampa", "UV")
	_add("flashlight", Rect2(222, Y + 20, 92, 62), "zseblampa", "LÁMPA")
	_add("kartotek", Rect2(322, Y + 8, 92, 78), "kartotek", "KARTOTÉK")
	_add("wallet", Rect2(422, Y + 18, 84, 64), "tarca", "IGAZOLVÁNYOM")
	_add("diary", Rect2(514, Y + 14, 80, 72), "notesz", "VIDA NAPLÓJA")
	_add("questions", Rect2(604, Y + 4, 120, 86), "jegyzettomb", "KÉRDÉSEK")
	_add("stamp_let_in", Rect2(760, Y + 2, 96, 92), "belyegzo", "BELÉPTETEM", "stamp")
	_add("stamp_return", Rect2(870, Y + 2, 96, 92), "belyegzo", "VISSZA", "stamp")
	_add("stamp_isolate", Rect2(980, Y + 2, 96, 92), "belyegzo", "ELKÜLÖNÍTÉS", "stamp")
	_add("inkpad", Rect2(1090, Y + 34, 90, 54), "tintaparna", "", "deco")
	_add("breath", Rect2(300, 428, 190, 46), "", "", "sill")
	_add("special", Rect2(500, 424, 210, 54), "", "", "sill")
	_add("menu", Rect2(14, 6, 104, 56), "sapka", "MENÜ", "top")
	_add("telex", Rect2(1150, 0, 110, 120), "", "ÁTIRAT", "top")
	for n in items:
		enabled[n] = true
		visible_items[n] = true


func _tex(n: String) -> Texture2D:
	var p := "res://art/props/%s.png" % n
	if not ResourceLoader.exists(p):
		p = "res://art/props/%s.jpg" % n
	return load(p) if ResourceLoader.exists(p) else null


func _add(n: String, r: Rect2, tex: String, label: String, kind := "desk") -> void:
	items[n] = {"rect": r, "tex": _tex(tex) if tex != "" else null, "label": label, "kind": kind}


func _process(delta: float) -> void:
	_t += delta
	_press_t = maxf(_press_t - delta * 4.0, 0.0)
	queue_redraw()


## A koppintható tárgy egy pont alatt (a láthatók és engedélyezettek közül).
func item_at(p: Vector2) -> String:
	for n in items:
		if items[n].kind == "deco" or not visible_items.get(n, true):
			continue
		if items[n].rect.grow(6).has_point(p):
			return n
	return ""


## Csak a tárgyak és az asztallap fölött fogja el az érintést; máshol (ablak, ajtó) átengedi.
func _has_point(point: Vector2) -> bool:
	return point.y >= Y - 8 or item_at(point) != ""


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	var pressed: bool = (event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)) and event.pressed
	if not pressed:
		return
	var n := item_at(event.position)
	if n == "":
		return
	accept_event()
	press(n)
	if not enabled.get(n, true):
		return
	notes.erase(n)  # az útmutató cédula az első használat után eltűnik
	if items[n].kind == "stamp":
		stamp_picked.emit(n.substr(6))
	else:
		item_tapped.emit(n)


func press(n: String) -> void:
	_press = n
	_press_t = 1.0


func _draw() -> void:
	var vs := get_viewport_rect().size
	# az asztallap
	if _wood:
		draw_texture_rect(_wood, Rect2(0, Y - 6, vs.x, vs.y - Y + 6), false, Color(0.75, 0.68, 0.6))
	else:
		draw_rect(Rect2(0, Y - 6, vs.x, vs.y - Y + 6), Color(0.2, 0.14, 0.09))
	draw_rect(Rect2(0, Y - 8, vs.x, 4), Color(0.09, 0.06, 0.04, 0.9))
	for n in items:
		if not visible_items.get(n, true):
			continue
		var it: Dictionary = items[n]
		var r: Rect2 = it.rect
		var lift := (4.0 * _press_t) if _press == n else 0.0
		var a := 1.0 if enabled.get(n, true) else 0.45
		match String(it.kind):
			"sill":
				_draw_sill(n, r, a)
			_:
				if n == "telex":
					_draw_telex(r)
				elif n == "questions":
					_draw_pad(r, a, lift)
				elif it.tex:
					var rr := r.grow(-2)
					rr.position.y -= lift
					draw_texture_rect(it.tex, _fit(it.tex, rr), false, _tint(n, a))
				else:
					draw_rect(r, Color(0.4, 0.33, 0.25, a))
		if String(it.label) != "":
			var lab_y := r.end.y + 13.0 if it.kind != "top" else r.end.y + 12.0
			if it.kind in ["desk", "stamp"]:
				lab_y = vs.y - 6
			draw_string(type_font, Vector2(r.position.x - 10, lab_y), String(it.label), HORIZONTAL_ALIGNMENT_CENTER,
				r.size.x + 20, 15, Color(0.95, 0.9, 0.78, 0.85 * a))
		if badges.get(n, false) and n == "telex":  # új átirat: piros pötty a csík tetején
			draw_circle(r.position + Vector2(92, 14), 7, Color(0.8, 0.12, 0.1, 0.6 + 0.4 * absf(sin(_t * 2.0))))
		elif badges.get(n, false):  # piros ceruzás karika: új oldal / új hír
			var c := r.get_center()
			draw_arc(c, maxf(r.size.x, r.size.y) * 0.58, 0.3, TAU - 0.2, 40, Color(0.8, 0.12, 0.1, 0.85), 3.0)
		if notes.has(n):  # Vida cédulája (első éjszaka); a szomszédosak lépcsőzetesen
			_draw_note(r, String(notes[n]), NOTE_RAISE.get(n, 0.0))


func _tint(n: String, a: float) -> Color:
	match n:
		"stamp_let_in": return Color(0.55, 0.85, 0.55, a)
		"stamp_return": return Color(0.95, 0.5, 0.45, a)
		"stamp_isolate": return Color(0.55, 0.55, 0.55, a)
	return Color(0.9, 0.86, 0.8, a)


func _fit(tex: Texture2D, r: Rect2) -> Rect2:
	var s := minf(r.size.x / tex.get_width(), r.size.y / tex.get_height())
	var sz := Vector2(tex.get_width(), tex.get_height()) * s
	return Rect2(r.position + (r.size - sz) / 2.0, sz)


func _draw_sill(n: String, r: Rect2, a: float) -> void:
	if n == "breath":  # zománctábla
		draw_rect(r, Color(0.88, 0.86, 0.78, a))
		draw_rect(r.grow(-3), Color(0.12, 0.22, 0.42, a), false, 2.0)
		draw_string(type_font, r.position + Vector2(0, 19), "KÉREM, LEHELJEN", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14, Color(0.12, 0.2, 0.4, a))
		draw_string(type_font, r.position + Vector2(0, 37), "AZ ÜVEGRE", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14, Color(0.12, 0.2, 0.4, a))
	elif n == "special" and special_label != "":  # papírcetli a próba nevével
		draw_set_transform(r.get_center(), -0.03)
		var rr := Rect2(-r.size / 2.0, r.size)
		draw_rect(rr, Color(0.92, 0.9, 0.82, a))
		draw_rect(Rect2(rr.position.x + rr.size.x / 2 - 6, rr.position.y - 4, 12, 8), Color(0.7, 0.6, 0.3, a))  # rajzszeg
		draw_multiline_string(Overlay.hand_font("vida"), rr.position + Vector2(8, 22), special_label, HORIZONTAL_ALIGNMENT_CENTER,
			rr.size.x - 16, 18, 2, Color(0.15, 0.15, 0.2, a))
		draw_set_transform(Vector2.ZERO)


## A jegyzettömb: vonalas lap, felül spirál, rajta ceruza.
func _draw_pad(r: Rect2, a: float, lift: float) -> void:
	var pr := Rect2(r.position + Vector2(12, 6 - lift), Vector2(r.size.x - 24, r.size.y - 12))
	draw_rect(Rect2(pr.position + Vector2(3, 4), pr.size), Color(0, 0, 0, 0.35 * a))
	draw_rect(pr, Color(0.88, 0.85, 0.74, a))
	for i in range(1, int(pr.size.y / 11)):
		draw_line(pr.position + Vector2(6, 8 + i * 11), pr.position + Vector2(pr.size.x - 6, 8 + i * 11), Color(0.35, 0.45, 0.6, 0.45 * a), 1.0)
	for i in range(6, int(pr.size.x) - 4, 10):
		draw_circle(pr.position + Vector2(i, 2), 2.5, Color(0.3, 0.3, 0.3, a))
	draw_line(pr.position + Vector2(18, pr.size.y - 6), pr.position + Vector2(pr.size.x + 8, 18), Color(0.75, 0.55, 0.15, a), 6.0)
	draw_line(pr.position + Vector2(18, pr.size.y - 6), pr.position + Vector2(24, pr.size.y - 12), Color(0.2, 0.2, 0.2, a), 3.0)


func _draw_telex(r: Rect2) -> void:
	# a távközlő eszköz papírcsíkja: új átiratnál kilóg és enyhén leng
	var long := 1.0 if badges.get("telex", false) else 0.55
	var sway := sin(_t * 1.3) * 2.0
	var h := r.size.y * long
	var pts := PackedVector2Array([r.position + Vector2(30, 0), r.position + Vector2(80, 0),
		r.position + Vector2(80 + sway, h), r.position + Vector2(30 + sway, h - 6)])
	draw_colored_polygon(pts, Color(0.9, 0.87, 0.76))
	for i in int(h / 9):
		draw_line(r.position + Vector2(36 + sway * i / 12.0, 10 + i * 9), r.position + Vector2(70 + sway * i / 12.0, 10 + i * 9),
			Color(0.2, 0.2, 0.2, 0.35), 1.0)


const NOTE_RAISE := {"questions": 64.0, "diary": 0.0}


func _draw_note(r: Rect2, text: String, raise := 0.0) -> void:
	var p := Vector2(r.get_center().x - 80, r.position.y - 58 - raise)
	if p.y < 0:
		p.y = r.end.y + 4
	p.x = clampf(p.x, 4, 1280 - 164)
	var nr := Rect2(p, Vector2(160, 52))
	draw_set_transform(nr.get_center(), 0.04)
	var rr := Rect2(-nr.size / 2.0, nr.size)
	draw_rect(rr, Color(0.96, 0.93, 0.72, 0.95))
	draw_multiline_string(Overlay.hand_font("vida"), rr.position + Vector2(6, 18), text, HORIZONTAL_ALIGNMENT_LEFT,
		rr.size.x - 12, 15, 3, Color(0.2, 0.2, 0.25))
	draw_set_transform(Vector2.ZERO)
