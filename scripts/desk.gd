extends Control
class_name Desk
## A fülke asztala mint kezelőfelület. A tárgyak a festett kép részei (tools/paint_booth.py);
## itt csak a koppintási területük, a visszajelzés (fény-körvonal, lenyomás, névcetli),
## a feloldható tárgyak (zseblámpa, kartoték) képe, a jelzések és Vida cédulái rajzolódnak.
## Koppintásra `item_tapped(name)`; a bélyegzőre `stamp_picked(key)`.

signal item_tapped(name: String)
signal stamp_picked(key: String)

const TYPE_FONT := "res://fonts/special-elite-latin-400-normal.woff2"
const NAMES := {"documents": "iratok", "uv": "UV-lámpa", "flashlight": "zseblámpa", "kartotek": "kartoték",
	"wallet": "igazolványom", "diary": "Vida naplója", "questions": "kérdések", "stamp_let_in": "beléptetem",
	"stamp_return": "visszairányítom", "stamp_isolate": "elkülönítés", "breath": "lehelet-próba",
	"special": "próba", "menu": "menü", "telex": "átirat"}
const UNLOCK_SPRITES := ["flashlight", "kartotek"]   ## csak akkor látszanak, ha megvannak

## név -> {rect, kind}; kind: "desk" | "stamp" | "sill" | "top"
var items := {}
var enabled := {}                   ## név -> használható-e most
var visible_items := {}             ## név -> ott van-e egyáltalán (pl. zseblámpa a 3. éjtől)
var badges := {}                    ## név -> új-jelzés
var notes := {}                     ## név -> Vida cédulája (első éjszaka)
var special_label := ""
var _hover := ""
var _press := ""
var _press_t := 0.0
var _hold_t := 0.0
var _t := 0.0
var _sprites := {}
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
	var lay: Dictionary = {}
	if FileAccess.file_exists("res://data/booth_layout.json"):
		lay = JSON.parse_string(FileAccess.get_file_as_string("res://data/booth_layout.json"))
	var props: Dictionary = lay.get("props", {})
	for n in ["documents", "uv", "flashlight", "kartotek", "diary", "questions", "stamp_let_in", "stamp_return", "stamp_isolate"]:
		if props.has(n):
			var a: Array = props[n]
			_add(n, Rect2(a[0], a[1], a[2], a[3]), "stamp" if n.begins_with("stamp_") else "desk")
	_add("wallet", Rect2(-200, -200, 1, 1), "desk")   # M1/b: a saját igazolvány (még nincs az asztalon)
	_add("breath", Rect2(300, 429, 176, 17), "sill")
	_add("special", Rect2(204, 302, 88, 100), "sill")
	_add("menu", Rect2(196, 238, 42, 58), "top")
	_add("telex", Rect2(1150, 0, 110, 120), "top")
	for n in items:
		enabled[n] = true
		visible_items[n] = true
	for n in UNLOCK_SPRITES:
		var p := "res://art/props/desk_%s.png" % n
		if ResourceLoader.exists(p):
			_sprites[n] = load(p)


func _add(n: String, r: Rect2, kind: String) -> void:
	items[n] = {"rect": r, "kind": kind}


func _process(delta: float) -> void:
	_t += delta
	_press_t = maxf(_press_t - delta * 3.0, 0.0)
	if _press != "" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_hold_t += delta
	else:
		_hold_t = 0.0
	queue_redraw()


## A koppintható tárgy egy pont alatt (a láthatók közül).
func item_at(p: Vector2) -> String:
	for n in items:
		if not visible_items.get(n, true):
			continue
		if items[n].kind == "sill" and n == "special" and special_label == "":
			continue
		if items[n].rect.grow(6).has_point(p):
			return n
	return ""


## Csak a tárgyak fölött fogja el az érintést; máshol (ablak, ajtó, rádió) átengedi.
func _has_point(point: Vector2) -> bool:
	return item_at(point) != ""


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		_hover = item_at(event.position)
		return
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
	for n in UNLOCK_SPRITES:  # a feloldott tárgyak ugyanabból a festésből kivágva
		if visible_items.get(n, false) and _sprites.has(n) and items.has(n):
			var r: Rect2 = items[n].rect
			var tex: Texture2D = _sprites[n]
			draw_texture_rect(tex, Rect2(r.position - Vector2(12, 12), r.size + Vector2(24, 24)), false)
	_draw_sill_breath()
	_draw_special_note()
	_draw_menu_tag()
	_draw_telex(items.telex.rect)
	for n in items:
		if not visible_items.get(n, true):
			continue
		var r: Rect2 = items[n].rect
		var on: bool = enabled.get(n, true)
		# lenyomás: a tárgy egy pillanatra besötétül, meleg fény-körvonal
		if _press == n and _press_t > 0.0:
			draw_rect(r, Color(0, 0, 0, 0.25 * _press_t))
			draw_rect(r.grow(3), Color(1.0, 0.85, 0.5, 0.7 * _press_t), false, 2.0)
		elif _hover == n and on:
			draw_rect(r.grow(3), Color(1.0, 0.85, 0.5, 0.35), false, 2.0)
		if badges.get(n, false) and n != "telex":  # piros ceruzás karika: új oldal / új hír
			draw_arc(r.get_center(), maxf(r.size.x, r.size.y) * 0.52, 0.3, TAU - 0.2, 40, Color(0.8, 0.12, 0.1, 0.8), 2.5)
		if notes.has(n):  # Vida cédulája (első éjszaka); a szomszédosak lépcsőzetesen
			_draw_note(r, String(notes[n]), NOTE_RAISE.get(n, 0.0))
	# névcetli: egérrel rámutatva, vagy ujjal hosszan nyomva
	var tip := _hover if _hover != "" else (_press if _hold_t > 0.35 else "")
	if tip != "" and NAMES.has(tip) and not notes.has(tip):
		_draw_name_tag(items[tip].rect, String(NAMES[tip]))


func _draw_name_tag(r: Rect2, text: String) -> void:
	var w := type_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 18
	var p := Vector2(clampf(r.get_center().x - w / 2.0, 4, 1276 - w), r.position.y - 30)
	if p.y < 4:
		p.y = r.end.y + 6
	draw_rect(Rect2(p + Vector2(2, 3), Vector2(w, 24)), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(p, Vector2(w, 24)), Color(0.92, 0.89, 0.79))
	draw_string(type_font, p + Vector2(9, 18), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.12, 0.11, 0.1))


## Zománcozott felirat az ablakkeret alsó lécén (a lehelet-próba).
func _draw_sill_breath() -> void:
	if not visible_items.get("breath", true):
		return
	var r: Rect2 = items.breath.rect
	var a := 1.0 if enabled.get("breath", true) else 0.55
	draw_rect(r, Color(0.84, 0.82, 0.74, a))
	draw_rect(r.grow(-2), Color(0.14, 0.22, 0.4, a), false, 1.0)
	draw_string(type_font, r.position + Vector2(0, 13), "KÉREM, LEHELJEN AZ ÜVEGRE", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 11, Color(0.14, 0.2, 0.38, a))


## A próba cetlije: rajzszöggel a falpillérre tűzve, árnyékkal.
func _draw_special_note() -> void:
	if special_label == "" or not visible_items.get("special", true):
		return
	var r: Rect2 = items.special.rect
	var a := 1.0 if enabled.get("special", true) else 0.6
	draw_set_transform(r.get_center(), 0.05)
	var rr := Rect2(-r.size / 2.0, r.size)
	draw_rect(Rect2(rr.position + Vector2(4, 5), rr.size), Color(0, 0, 0, 0.4))
	draw_rect(rr, Color(0.9, 0.88, 0.8, a))
	draw_circle(Vector2(0, rr.position.y + 8), 5, Color(0.75, 0.6, 0.25))
	draw_multiline_string(Overlay.hand_font("vida"), rr.position + Vector2(6, 34), special_label, HORIZONTAL_ALIGNMENT_CENTER,
		rr.size.x - 12, 16, 4, Color(0.15, 0.15, 0.2, a))
	draw_set_transform(Vector2.ZERO)


## A menü: kis papírcédula a fogason az ajtó mellett.
func _draw_menu_tag() -> void:
	var r: Rect2 = items.menu.rect
	var sway := sin(_t * 0.9) * 0.04
	draw_set_transform(Vector2(r.get_center().x, r.position.y), sway)
	draw_line(Vector2(0, -4), Vector2(0, 8), Color(0.3, 0.25, 0.2), 1.5)
	var rr := Rect2(-r.size.x / 2.0, 8, r.size.x, r.size.y - 10)
	draw_rect(Rect2(rr.position + Vector2(3, 3), rr.size), Color(0, 0, 0, 0.35))
	draw_rect(rr, Color(0.86, 0.82, 0.7))
	draw_circle(Vector2(0, 14), 3, Color(0.3, 0.25, 0.2))
	draw_string(type_font, rr.position + Vector2(0, 32), "SZOLG.", HORIZONTAL_ALIGNMENT_CENTER, rr.size.x, 11, Color(0.2, 0.18, 0.15))
	draw_set_transform(Vector2.ZERO)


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
	if badges.get("telex", false):
		draw_circle(r.position + Vector2(92, 14), 7, Color(0.8, 0.12, 0.1, 0.6 + 0.4 * absf(sin(_t * 2.0))))


const NOTE_RAISE := {"questions": 62.0, "diary": 0.0, "stamp_return": 30.0}


func _draw_note(r: Rect2, text: String, raise := 0.0) -> void:
	var p := Vector2(r.get_center().x - 80, r.position.y - 58 - raise)
	if p.y < 0:
		p.y = r.end.y + 4
	p.x = clampf(p.x, 4, 1280 - 164)
	var nr := Rect2(p, Vector2(160, 52))
	draw_set_transform(nr.get_center(), 0.04)
	var rr := Rect2(-nr.size / 2.0, nr.size)
	draw_rect(Rect2(rr.position + Vector2(3, 4), rr.size), Color(0, 0, 0, 0.3))
	draw_rect(rr, Color(0.96, 0.93, 0.72, 0.95))
	draw_multiline_string(Overlay.hand_font("vida"), rr.position + Vector2(6, 18), text, HORIZONTAL_ALIGNMENT_LEFT,
		rr.size.x - 12, 15, 3, Color(0.2, 0.2, 0.25))
	draw_set_transform(Vector2.ZERO)
