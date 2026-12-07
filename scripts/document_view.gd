extends Control
class_name DocumentView
## Iratok az asztalon: lapozható, kinagyított nézet. UV-lámpával a Hasonmás
## pecsétjének tintája „fut”.

signal closed

var docs: Array = []
var index := 0
var uv_on := false
var uv_available := false
var stamp_runs := false
var uv_result := "dry"   ## "runs" | "dry" | "smear" – az UV nem egyértelmű jel
var date_today := ""
var wanted := false

var _t := 0.0
var _paper: Control
var _uv_btn: Button
var _page_lbl: Label
var _photo: Texture2D
var _portrait: Texture2D
var _char: Dictionary


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	RpThought.push_slot(self, Rect2())  # az iratok fölött nincs gondolat
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_paper = Control.new()
	_paper.position = Vector2(16, PAPER_Y)
	_paper.size = Vector2(1248, 594)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.draw.connect(_draw_paper)
	add_child(_paper)

	var bar := HBoxContainer.new()
	bar.position = Vector2(300, 620)
	bar.size = Vector2(700, 76)
	bar.add_theme_constant_override("separation", 12)
	add_child(bar)
	var prev := _btn("«", func(): _page(-1))
	bar.add_child(prev)
	_page_lbl = Label.new()
	_page_lbl.custom_minimum_size.x = 110
	_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar.add_child(_page_lbl)
	bar.add_child(_btn("»", func(): _page(1)))
	_uv_btn = _btn(tr("UV-lámpa"), func():
		uv_on = not uv_on
		_uv_btn.text = tr("UV ki") if uv_on else tr("UV-lámpa"))
	bar.add_child(_uv_btn)
	bar.add_child(_btn(tr("Vissza"), close))


const PAPER_Y := 12.0


func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(130, 76)
	b.pressed.connect(cb)
	return b


func open(ch: Dictionary, tells: Dictionary, has_uv: bool, today: String, is_wanted: bool) -> void:
	_portrait = Visitor.load_portrait(String(ch.id))
	_char = ch
	docs = ch.get("documents", [])
	index = 0
	uv_on = false
	uv_available = has_uv
	uv_result = String(tells.get("uv", "dry"))
	stamp_runs = uv_result == "runs"
	date_today = today
	wanted = is_wanted
	_uv_btn.visible = has_uv
	_uv_btn.text = tr("UV-lámpa")
	visible = true
	_page(0)
	Sfx.play("paper_rustle", -4.0)
	# az irat alulról becsúszik, enyhén elfordulva, és kiegyenesedik (0,15 mp)
	_paper.pivot_offset = _paper.size / 2.0
	_paper.position.y = PAPER_Y + 90.0
	_paper.rotation = deg_to_rad(2.5)
	var tw := _paper.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_paper, "position:y", PAPER_Y, 0.15)
	tw.tween_property(_paper, "rotation", 0.0, 0.15)


func close() -> void:
	visible = false
	closed.emit()


## Igazolványkép: fej és váll a portréból. photo = [arc középpont x, y, fejmagasság]
## a kép arányában (a karakternél, vagy iratonként felülírva); photo_rect = teljes kivágás.
func _update_photo() -> void:
	if _portrait == null:
		return
	var ts := Vector2(_portrait.get_size())
	var doc: Dictionary = docs[index] if index < docs.size() else {}
	var r := Rect2(ts.x * 0.18, ts.y * 0.02, ts.x * 0.64, ts.y * 0.5)
	if _char.has("photo_rect"):
		var pr: Array = _char.photo_rect
		r = Rect2(pr[0] * ts.x, pr[1] * ts.y, pr[2] * ts.x, pr[3] * ts.y)
	elif doc.has("photo") or _char.has("photo"):
		var ph: Array = doc.get("photo", _char.get("photo"))
		var h := minf(ph[2] * 2.6, 1.0) * ts.y
		var w := h * 0.79
		r = Rect2(ph[0] * ts.x - w / 2.0, ph[1] * ts.y - h * 0.38, w, h)
	r = r.intersection(Rect2(Vector2.ZERO, ts))
	var at := AtlasTexture.new()
	at.atlas = _portrait
	at.region = r
	_photo = at


func _page(d: int) -> void:
	if docs.is_empty():
		_page_lbl.text = "–"
	else:
		var was := index
		index = clampi(index + d, 0, docs.size() - 1)
		if index != was:
			Sfx.play("paper_rustle", -6.0)
		_update_photo()
		_page_lbl.text = "%d / %d" % [index + 1, docs.size()]
	_paper.queue_redraw()


func _process(delta: float) -> void:
	if visible:
		_t += delta
		_paper.queue_redraw()


const LABEL_W := 175.0


func _row_height(f: Font, pair: Array, val_w: float, fs: int) -> float:
	var hv := f.get_multiline_string_size(String(pair[1]), HORIZONTAL_ALIGNMENT_LEFT, val_w, fs).y
	var hl := f.get_multiline_string_size(String(pair[0]) + ":", HORIZONTAL_ALIGNMENT_LEFT, LABEL_W, fs - 4).y
	return maxf(hv, hl) + 4.0


func _rows_height(f: Font, rows: Array, val_w: float, fs: int) -> float:
	var h := 0.0
	for pair in rows:
		h += _row_height(f, pair, val_w, fs)
	return h


func _draw_paper() -> void:
	var f := ThemeDB.fallback_font
	var r := Rect2(Vector2.ZERO, _paper.size)
	if docs.is_empty():
		_paper.draw_rect(r, Color(0.12, 0.12, 0.11))
		_paper.draw_string(f, Vector2(40, 200), tr("Nincsenek iratai."), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.8, 0.75, 0.7))
		return
	var d: Dictionary = docs[index]
	_paper.draw_rect(r, Color(0.86, 0.82, 0.7))
	if docs.size() > index and docs[index].get("stained", false):  # vízfolt: az irat vizes lett
		for i in 5:
			_paper.draw_circle(Vector2(r.size.x * 0.72, r.size.y * 0.66), 120.0 - i * 18.0, Color(0.55, 0.45, 0.3, 0.05))
		_paper.draw_arc(Vector2(r.size.x * 0.72, r.size.y * 0.66), 118.0, 0, TAU, 48, Color(0.5, 0.38, 0.25, 0.25), 2.0)
	_paper.draw_rect(r, Color(0.3, 0.25, 0.2), false, 3.0)
	_paper.draw_rect(Rect2(0, 0, r.size.x, 52), Color(0.32, 0.38, 0.3))
	_paper.draw_string(f, Vector2(20, 36), String(d.type).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.92, 0.9, 0.8))
	_paper.draw_string(f, Vector2(r.size.x - 300, 36), tr("MAGYAR NÉPKÖZTÁRSASÁG"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.8, 0.78, 0.68))

	# bal oszlop: igazolványkép (fakó, szépia), alatta pecsét és megjegyzés
	var photo_r := Rect2(20, 68, 194, 244)
	_paper.draw_rect(photo_r.grow(4), Color(0.95, 0.93, 0.86))
	if _photo:
		_paper.draw_texture_rect(_photo, photo_r, false, Color(0.95, 0.85, 0.7))
	_paper.draw_rect(photo_r, Color(0.2, 0.18, 0.15), false, 1.5)
	var sc := Vector2(117, 372)
	var stamp_col := Color(0.55, 0.12, 0.15, 0.85)
	_paper.draw_arc(sc, 46, 0, TAU, 40, stamp_col, 5.0)
	_paper.draw_arc(sc, 35, 0, TAU, 40, stamp_col, 2.0)
	_paper.draw_string(f, sc + Vector2(-32, 6), tr("PECSÉT"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, stamp_col)
	# megjegyzés a pecsét alatt, sortöréssel; ha nem fér ki, kisebb betűvel
	var note := String(d.get("note", ""))
	if note != "":
		var nfs := 19
		while nfs > 12 and f.get_multiline_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, 200, nfs).y > r.size.y - 440:
			nfs -= 1
		_paper.draw_multiline_string(f, Vector2(16, 432 + nfs), note, HORIZONTAL_ALIGNMENT_LEFT, 200, nfs, -1,
			Color(0.35, 0.22, 0.15))

	# jobb oszlop: minden mező, sortöréssel; ha nem fér ki, egységesen kisebb betű
	var rows := [[tr("Név"), d.name], [tr("Született"), d.born]]
	rows.append_array(d.get("fields", []))
	rows.append_array([[tr("Kiállítva"), d.issued], [tr("Érvényes"), d.valid], [tr("Kiállító"), d.stamp]])
	rows = rows.filter(func(p): return String(p[1]) != "")
	# sok mező esetén két oszlop, hogy a betű telefonon is olvasható maradjon
	var cols := 2 if rows.size() > 8 else 1
	var per := ceili(rows.size() / float(cols))
	var col_x0 := 240.0
	var col_w := (r.size.x - col_x0 - 16.0) / cols
	var val_w := col_w - LABEL_W - 14.0
	var fs := 24
	while fs > 15:
		var fits := true
		for c in cols:
			if _rows_height(f, rows.slice(c * per, (c + 1) * per), val_w, fs) > r.size.y - 100.0:
				fits = false
		if fits:
			break
		fs -= 1
	var ink := Color(0.12, 0.12, 0.18)
	for c in cols:
		var x := col_x0 + c * col_w
		var y := 64.0
		for pair in rows.slice(c * per, (c + 1) * per):
			var lh := _row_height(f, pair, val_w, fs)
			_paper.draw_multiline_string(f, Vector2(x, y + fs), String(pair[0]) + ":", HORIZONTAL_ALIGNMENT_LEFT, LABEL_W, fs - 4, -1,
				Color(0.38, 0.34, 0.28))
			_paper.draw_multiline_string(f, Vector2(x + LABEL_W + 6, y + fs), String(pair[1]), HORIZONTAL_ALIGNMENT_LEFT, val_w, fs, -1, ink)
			y += lh
			_paper.draw_line(Vector2(x + LABEL_W + 6, y - 2), Vector2(x + col_w - 12, y - 2), Color(0.5, 0.45, 0.38, 0.35), 1.0)
	_paper.draw_string(f, Vector2(230, r.size.y - 12), tr("Mai dátum: ") + date_today, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.4, 0.35, 0.3))
	if wanted:
		_paper.draw_set_transform(Vector2(760, 330), -0.25)
		_paper.draw_string(f, Vector2(-120, 0), tr("KÖRÖZÖTT"), HORIZONTAL_ALIGNMENT_LEFT, -1, 56, Color(0.75, 0.1, 0.1, 0.75))
		_paper.draw_set_transform(Vector2.ZERO)

	# UV-fény: a Hasonmás pecsétjének tintája fut
	if uv_on:
		_paper.draw_rect(r, Color(0.35, 0.1, 0.6, 0.45))
		var glow := Color(0.75, 0.55, 1.0, 0.9)
		_paper.draw_arc(sc, 46, 0, TAU, 40, glow, 5.0)
		if uv_result == "smear":  # elkenődött: pár rövid, lassú csepp, maszatos szél – ebből nem lehet dönteni
			for i in 3:
				var x := sc.x - 22 + i * 21
				var len := 6.0 + fmod(_t * 4.0 + i * 3.0, 18.0)
				_paper.draw_line(Vector2(x, sc.y + 30), Vector2(x, sc.y + 30 + len), glow, 3.0)
			_paper.draw_arc(sc, 50, 0.4, 2.2, 20, Color(glow.r, glow.g, glow.b, 0.45), 9.0)
		if stamp_runs:
			var rng := RandomNumberGenerator.new()
			rng.seed = 5
			for i in 9:
				var x := sc.x - 40 + i * 10 + rng.randf_range(-3, 3)
				var len := fmod(_t * (20.0 + rng.randf() * 25.0), 120.0)
				_paper.draw_line(Vector2(x, sc.y + 28), Vector2(x + 1, sc.y + 28 + len), glow, 3.0)
