class_name RpStampArt
extends RefCounted
## A Röszke-körbélyegző és az iktatóbélyegző rajzolata, kódból (betűhív felirat; a ChatGPT elrontaná).
## Körbélyegző: felső ív „MAGYAR NÉPKÖZTÁRSASÁG · BM HATÁRŐRSÉG”, alsó ív „RÖSZKE AUTÓPÁLYA-ÁTKELŐ”,
## középen címer-motívum, balra a nap, jobbra a hónap (római), alatta az év, szalagon a döntés.
## A rajzolat fehér, átlátszó háttéren; a tinta színét a megjelenítő adja (INK). A dátum éjszakánként
## más, ezért a textúra futás közben készül, és (fajta, dátum) szerint gyorsítótárazódik.

const KINDS := ["let_in", "return", "isolate", "iktatva"]
const WORD := {"let_in": "BELÉPTETVE", "return": "VISSZAIRÁNYÍTVA", "isolate": "ELKÜLÖNÍTVE", "iktatva": "IKTATVA"}
const INK := {"let_in": Color("#3B6D11"), "return": Color("#A32D2D"), "isolate": Color("#2C2C2A"),
	"iktatva": Color("#534AB7")}
const TOP := "MAGYAR NÉPKÖZTÁRSASÁG · BM HATÁRŐRSÉG"
const BOTTOM := "RÖSZKE AUTÓPÁLYA-ÁTKELŐ"
const HEADER := "BM HATÁRŐRSÉG · RÖSZKE AUTÓPÁLYA-ÁTKELŐ"
const SIZE := 512
const HU_MONTHS := ["január", "február", "március", "április", "május", "június", "július", "augusztus",
	"szeptember", "október", "november", "december"]
const ROMAN := ["I.", "II.", "III.", "IV.", "V.", "VI.", "VII.", "VIII.", "IX.", "X.", "XI.", "XII."]

static var _cache := {}
static var _font: Font


# --- Adat (tiszta függvények, tesztelhetők) ---------------------------------

## Az éjszaka dátuma számokban, ugyanabból a naptárból, mint a GameState.date_string().
static func date_parts() -> Dictionary:
	var prefix := String(GameState.date_prefix)   # pl. „1986. február”
	var year := int(prefix.substr(0, 4)) if prefix.length() >= 4 and prefix.substr(0, 4).is_valid_int() else 1986
	var month := 1 + HU_MONTHS.find(prefix.get_slice(" ", prefix.get_slice_count(" ") - 1).to_lower())
	return {"day": int(GameState.night_data().get("day", 1)), "month": maxi(month, 1), "year": year}


static func roman(month: int) -> String:
	return ROMAN[clampi(month, 1, 12) - 1]


## A pecsét összes felirata (a rajzoló és a tesztek is ezt használják).
static func labels(kind: String, date: Dictionary) -> Dictionary:
	var d := {"word": String(WORD[kind]), "day": str(int(date.day)), "month": roman(int(date.month)),
		"year": str(int(date.year)), "top": TOP, "bottom": BOTTOM, "header": HEADER}
	d["full_date"] = "%d. %s %d." % [int(date.year), roman(int(date.month)), int(date.day)]
	return d


## Szűk hivatali grotesk: a beépített betű, a rajzolásnál CONDENSE-szel vízszintesen szűkítve (a szűkítést
## a rajzoló végzi, nem a FontVariation, hogy a mérés és a kirajzolás biztosan egyezzen).
const CONDENSE := 0.8


static func font() -> Font:
	if _font == null:
		_font = ThemeDB.fallback_font
	return _font


# --- Textúra ------------------------------------------------------------------

## A bélyegző textúrája (fehér rajzolat, átlátszó háttér). Egy képkockát vár: SubViewportban rajzol.
static func texture(kind: String, date: Dictionary, host: Node) -> Texture2D:
	var key := "%s_%d_%d_%d" % [kind, int(date.year), int(date.month), int(date.day)]
	if _cache.has(key):
		return _cache[key]
	var vp := SubViewport.new()
	vp.size = Vector2i(SIZE, SIZE)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var canvas := Control.new()
	canvas.size = Vector2(SIZE, SIZE)
	var lb := labels(kind, date)
	canvas.draw.connect(func(): draw_stamp(canvas, kind, lb))
	vp.add_child(canvas)
	host.add_child(vp)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	var tex: Texture2D = ImageTexture.create_from_image(img) if img and not img.is_empty() else null
	if tex:
		_cache[key] = tex
	return tex


# --- Rajz ---------------------------------------------------------------------

static func draw_stamp(ci: CanvasItem, kind: String, lb: Dictionary) -> void:
	if kind == "iktatva":
		_draw_iktato(ci, lb)
	else:
		_draw_round(ci, lb)


## A jóváhagyott minta arányai (a minta 100-as egységei × K = pixel a 512-es lapon).
const K := 2.56


static func _draw_round(ci: CanvasItem, lb: Dictionary) -> void:
	var c := Vector2(SIZE, SIZE) * 0.5
	var w := Color.WHITE
	ci.draw_arc(c, 92 * K, 0, TAU, 160, w, 4 * K, true)     # vastag külső gyűrű
	ci.draw_arc(c, 84 * K, 0, TAU, 160, w, 1.5 * K, true)   # vékony gyűrű
	ci.draw_arc(c, 56 * K, 0, TAU, 128, w, 1.5 * K, true)   # a belső kör
	_arc_text(ci, c, 67 * K, lb.top, true, 196 * K)          # felső ív: alapvonal belül, betűtető kifelé
	_arc_text(ci, c, 81 * K, lb.bottom, false, 176 * K)      # alsó ív: betűtető befelé, a belső körig nem ér
	_draw_arms(ci, c + Vector2(0, -1) * K, 0.85 * K)
	var f := font()
	_center_text(ci, f, lb.day, c + Vector2(-38, 6) * K, int(17 * K), 30 * K)
	_center_text(ci, f, lb.month, c + Vector2(38, 6) * K, int(17 * K), 30 * K)
	_center_text(ci, f, lb.year, c + Vector2(0, 19) * K, int(8 * K), 30 * K)
	var band := Rect2(c + Vector2(-54, 22) * K, Vector2(108, 20) * K)  # szalag a döntéssel
	ci.draw_rect(band, w, false, 1.5 * K)
	_center_text(ci, f, lb.word, c + Vector2(0, 37) * K, int(13 * K), 96 * K)


static func _draw_iktato(ci: CanvasItem, lb: Dictionary) -> void:
	var w := Color.WHITE
	var outer := Rect2(16, 136, SIZE - 32, 240)
	var inner := outer.grow(-22)
	ci.draw_rect(outer, w, false, 10.0)
	ci.draw_rect(inner, w, false, 4.0)
	var f := font()
	var cx := SIZE * 0.5
	var room := inner.size.x - 40   # minden sor a belső kereten belül marad, kétoldalt 20 px ráhagyással
	_center_text(ci, f, lb.header, Vector2(cx, 206), 30, room)
	_center_text(ci, f, lb.word, Vector2(cx, 292), 84, room)
	_center_text(ci, f, "SZÁM: ..........   " + lb.full_date, Vector2(cx, 346), 30, room)


## Felirat középre igazítva. Ha nem fér el, vízszintesen összenyomódik (mint a minta lengthAdjust-ja):
## a betűmagasság marad, a szélesség pontosan max_w.
static func _center_text(ci: CanvasItem, f: Font, t: String, pos: Vector2, fs: int, max_w: float) -> void:
	var wdt := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var sx := minf(CONDENSE, max_w / maxf(wdt, 1.0))
	ci.draw_set_transform(pos, 0.0, Vector2(sx, 1.0))
	ci.draw_string(f, Vector2(-wdt * 0.5, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
	ci.draw_set_transform(Vector2.ZERO)


## Ívre írt felirat, mint a minta textLength-je: a szöveg pontosan `arc_len` hosszú ívet tölt ki (ha kell,
## kisebb betűvel, különben ritkítva), így mindig belefér. Az alapvonal az `r` sugáron van.
static func _arc_text(ci: CanvasItem, c: Vector2, r: float, t: String, top: bool, arc_len: float,
		fs: int = int(12.5 * K)) -> void:
	var f := font()
	var raw := _text_w(f, t, fs)
	var sx := minf(CONDENSE, arc_len / raw)                          # túl hosszú: a betűk összenyomódnak
	var gap := maxf(0.0, (arc_len - raw * sx) / maxf(t.length() - 1, 1))  # túl rövid: ritkítás
	var dir := 1.0 if top else -1.0          # felül balról jobbra az óra járásával, alul ellentétesen
	var ang := -PI * 0.5 - (arc_len / r) * 0.5 if top else PI * 0.5 + (arc_len / r) * 0.5
	for i in t.length():
		var ch := t.substr(i, 1)
		var cw := f.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * sx
		var mid := ang + dir * (cw * 0.5 / r)
		ci.draw_set_transform(c + Vector2(cos(mid), sin(mid)) * r, mid + PI * 0.5 * dir, Vector2(sx, 1.0))
		ci.draw_string(f, Vector2(-cw * 0.5 / sx, 0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
		ang += dir * ((cw + gap) / r)
	ci.draw_set_transform(Vector2.ZERO)


static func _text_w(f: Font, t: String, fs: int) -> float:
	return f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x


## Egyszerűsített korabeli címer-motívum a jóváhagyott minta szerint (minta-egységekben, × k):
## pajzs két vízszintes és egy függőleges sávval, felette ötágú csillag, két oldalt szaggatott koszorú-ív.
static func _draw_arms(ci: CanvasItem, c: Vector2, k: float) -> void:
	var w := Color.WHITE
	var shield := PackedVector2Array([c + Vector2(-14, -8) * k, c + Vector2(-14, -30) * k,
		c + Vector2(14, -30) * k, c + Vector2(14, -8) * k])
	for i in 9:  # a pajzs lekerekített alja: (14,-8) → (0,12) → (-14,-8)
		var t := float(i + 1) / 9.0
		shield.append(c + _bez(Vector2(14, -8), Vector2(14, 6), Vector2(0, 12), t) * k)
	for i in 9:
		var t := float(i + 1) / 9.0
		shield.append(c + _bez(Vector2(0, 12), Vector2(-14, 6), Vector2(-14, -8), t) * k)
	ci.draw_polyline(shield, w, 2 * k, true)
	for y in [-22, -15]:
		ci.draw_line(c + Vector2(-14, y) * k, c + Vector2(14, y) * k, w, 1.5 * k, true)
	ci.draw_line(c + Vector2(0, -30) * k, c + Vector2(0, 10) * k, w, 1.5 * k, true)
	var star := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + i * PI / 5.0
		var rr := 7.5 if i % 2 == 0 else 3.0
		star.append(c + (Vector2(0, -36.5) + Vector2(cos(a), sin(a)) * rr) * k)
	ci.draw_colored_polygon(star, w)
	for side in [-1.0, 1.0]:  # szaggatott koszorú-ív: (∓20,-30) → (∓30,-8) → (∓8,16)
		for i in 14:
			if i % 3 == 2:
				continue  # a szaggatás rése
			var a := _bez(Vector2(20 * side, -30), Vector2(30 * side, -8), Vector2(8 * side, 16), i / 14.0)
			var b := _bez(Vector2(20 * side, -30), Vector2(30 * side, -8), Vector2(8 * side, 16), (i + 1) / 14.0)
			ci.draw_line(c + a * k, c + b * k, w, 2.5 * k, true)


static func _bez(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	return p0.lerp(p1, t).lerp(p1.lerp(p2, t), t)
