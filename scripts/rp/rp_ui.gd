class_name RpUi
## A Rautópálya közös, takarásmentes kezelőelemei: keret és háttér nélküli, körvonalas szöveglinkek
## és feliratok a festett képen (a fülke filmfeliratának és tárgyneveinek a nyelve).

const TEXT := Color(1.0, 0.9, 0.72)
const HOVER := Color(1.0, 0.66, 0.32)
const DIM := Color(0.62, 0.6, 0.55)


## Szöveglink: rámutatáskor nátriumszínű, letiltva halvány. Nincs doboz, csak körvonalas betű.
static func link(text: String, cb: Callable, font_size := 22) -> Button:
	var b := Button.new()
	b.text = text
	style_link(b, font_size)
	b.pressed.connect(cb)
	return b


## Meglévő gomb átalakítása szöveglinkké (pl. az R2-ből örökölt listák gombjai).
static func style_link(b: Button, font_size := 22) -> void:
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", font_size)
	for c in ["font_color", "font_focus_color"]:
		b.add_theme_color_override(c, TEXT)
	for c in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, HOVER)
	b.add_theme_color_override("font_disabled_color", Color(DIM, 0.6))
	b.add_theme_constant_override("outline_size", 6)
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	for s in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(s, StyleBoxEmpty.new())


## Balról jobbra kifutó finom sötétítés a szöveg mögé (doboz nélkül, a kép jobb oldala érintetlen).
static func side_shade(width_frac := 0.62, alpha := 0.6) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, alpha))
	g.set_color(1, Color(0, 0, 0, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 4
	var tr_ := TextureRect.new()
	tr_.texture = gt
	tr_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr_.stretch_mode = TextureRect.STRETCH_SCALE
	tr_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr_.anchor_bottom = 1.0
	tr_.anchor_right = width_frac
	return tr_


## Körvonalas felirat a festett képen.
static func label(text: String, font_size := 22, col := TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	return l
