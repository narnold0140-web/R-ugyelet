class_name RpPropHints
extends Control
## A Rautópálya fülkéjében a festett tárgyak a gombok. Ez a réteg csak jelöl, a kattintást a
## BoothEnv prop_rects / prop_tapped kezeli (ide a HOTSPOTS kerül be).
## Alapból semmi nem látszik: rámutatáskor a tárgyon meleg fény dereng, fölötte halvány név.
## Érintőképernyőn nincs rámutatás, ezért az első éjszaka elején egyszer minden név felvillan
## (flash_all), a szolgálati naplóban pedig bekapcsolható, hogy a nevek mindig látszódjanak.

const SODIUM := Color(1.0, 0.66, 0.32)
const FLASH_SECONDS := 4.0

## A festett fülke (fulke_l1_belso.png, 1280×720) tárgyai. A meglévő RP_PROPS (radio, heater, cat,
## envelope) a BoothEnv-ben vannak; itt csak a nevük kell.
const HOTSPOTS := {
	"documents": Rect2(500, 452, 295, 100),
	"stamp": Rect2(826, 500, 62, 100),
	"sheets": Rect2(892, 456, 186, 130),   # az irattálca: a lepecsételt átkelési lapok
	"kartotek": Rect2(1125, 255, 105, 135),  # a jobb falra tűzött körözési lista
	"book": Rect2(535, 576, 280, 44),
	"lamp": Rect2(240, 268, 130, 140),
	"breath": Rect2(372, 215, 85, 190),
	"ask": Rect2(548, 150, 222, 270),
	"telex": Rect2(115, 60, 110, 270),
	"tower": Rect2(0, 60, 95, 270),
	"ugyelet": Rect2(0, 345, 120, 150),
	"calendar": Rect2(1135, 15, 130, 205),
}
const LABELS := {
	"documents": "Iratok", "stamp": "Pecsét – döntés", "kartotek": "Kartoték", "sheets": "Átkelési lapok","book": "Szolgálati napló",
	"lamp": "Lámpa", "breath": "Lehelet az üvegen", "ask": "Kérdezés", "telex": "Átirat és szabályzat",
	"tower": "", "ugyelet": "",  # az ajtóknak saját, mindig látható linkjük van (router)
"calendar": "", "radio": "Rádiónapló (telefon)", "heater": "Kályha",
	"cat": "A macska", "envelope": "Levél",
}

var booth: Booth
var hovered := ""
var hover_at: Variant = null   ## képernyőképekhez: rögzített „egér” pozíció (null = a valódi egér)
var _flash := 0.0              ## > 0: minden név látszik (elhalványulva)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Minden kezelhető tárgy neve felvillan, majd elhalványul (érintőképernyős felfedezéshez).
func flash_all() -> void:
	_flash = FLASH_SECONDS


func _process(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	var m: Vector2 = hover_at if hover_at != null else get_local_mouse_position()
	var h := ""
	for n in booth.env.prop_rects:
		if booth.prop_enabled(n) and booth.env.prop_rects[n].has_point(m):
			h = n
			break
	hovered = h
	queue_redraw()


func label_for(n: String) -> String:
	if n == "calendar":  # a dátum, az éjszaka és (ha van router) a falióra ideje
		var t := booth.top_label.text
		return t + "  ·  " + booth.router.clock_text() if booth.router else t
	return tr(String(LABELS.get(n, n)))


func _draw() -> void:
	var rects: Dictionary = booth.env.prop_rects
	var all_a := 1.0 if GameState.prop_names_always else clampf(_flash, 0.0, 1.0)
	if all_a > 0.0:
		for n in rects:
			if booth.prop_enabled(n) and n != hovered:
				_name(n, rects[n], 0.75 * all_a)
	if hovered != "":
		var r: Rect2 = rects[hovered]
		draw_rect(r, Color(SODIUM, 0.09))  # meleg fény a tárgyon és körülötte
		for i in 4:
			draw_rect(r.grow(1.0 + i * 4.0), Color(SODIUM, 0.30 - i * 0.07), false, 2.0)
		_name(hovered, r, 1.0)


## A tárgy neve fölötte, körvonalas betűvel (a képszélen belül tartva).
func _name(n: String, r: Rect2, a: float) -> void:
	var txt := label_for(n)
	if txt == "" or not r.intersects(Rect2(Vector2.ZERO, size)):
		return
	var font := ThemeDB.fallback_font
	var fs := 20
	var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := Vector2(clampf(r.get_center().x - w * 0.5, 8, size.x - w - 8), maxf(r.position.y - 10, 24))
	draw_string_outline(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0, 0, 0, 0.85 * a))
	draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.9, 0.72, a))
