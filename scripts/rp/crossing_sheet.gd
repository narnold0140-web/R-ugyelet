class_name RpCrossingSheet
extends Control
## Átkelési lap: az átkelő adatai írógéppel, a döntés és rajta a Röszke-bélyegző lenyomata
## (RpStampArt, a döntés színével, az éjszaka dátumával). A lapok a Duty.crossings-ban gyűlnek.

const PAPER := Color("#DDD6C2")
const INK := Color("#2B2A26")
const PAPER_ART := "res://art/rp/ui/atkelesi_lap.png"  ## üres nyomtatott űrlap (1024×1536), a szöveget a kód írja rá
const SHEET := Vector2(420, 630)
const PX := 420.0 / 1024.0          ## a festett lap pixelei → a lap egységei
const RULE_Y := 148.0               ## a kettős vonal (a festett lapon)
const LINE0_Y := 293.0              ## az első nyomtatott sor és a sortávolság (11 sor)
const LINE_STEP := 77.6
const SIGN_Y := 1396.0              ## az aláírásvonal
const STAMP_SCALE := 0.38          ## a 512-es bélyegző a lapon ~195 px
const STAMP_AT := Vector2(300, 505) ## a lenyomat közepe a lapon (a jobb alsó üres részen)
const DECISION_TEXT := {"let_in": "Beléptetve", "return": "Visszairányítva", "isolate": "Elkülönített ellenőrzésre átadva"}

var entry: Dictionary = {}
var stamped := false
var _mark: Control
var _art: Texture2D


## Egy átkelés adatai (menthető). A pecsét adata determinisztikus: ugyanaz a mentés ugyanúgy néz ki.
static func make_entry(ch: Dictionary, kind: String, reason: String, time_text: String) -> Dictionary:
	var doc: Dictionary = (ch.get("documents", []) as Array).front() if not (ch.get("documents", []) as Array).is_empty() else {}
	var fields: Array = []
	for f in doc.get("fields", []):
		if fields.size() < 3:
			fields.append([String(f[0]), String(f[1])])
	var n := Duty.crossings.filter(func(e): return int(e.night) == GameState.night).size() + 1
	var st := Motion.make_stamp(STAMP_AT / SHEET, hash([GameState.seed_value, GameState.night, String(ch.get("id", "")), n]))
	return {"night": GameState.night, "no": n, "id": String(ch.get("id", "")), "name": String(ch.get("name", "")),
		"title": String(ch.get("title", "")), "doc_type": String(doc.get("type", "")),
		"born": String(doc.get("born", "")), "valid": String(doc.get("valid", "")), "fields": fields,
		"kind": kind, "reason": reason if kind == "return" else "", "time": time_text,
		"date": RpStampArt.date_parts(), "stamp": {"angle": float(st.angle), "pressure": float(st.pressure)}}


func setup(e: Dictionary, show_stamp := true) -> void:
	entry = e
	stamped = show_stamp
	if _mark:
		_mark.visible = stamped
		_apply_stamp_look()
	queue_redraw()


func _ready() -> void:
	size = SHEET
	custom_minimum_size = SHEET
	pivot_offset = SHEET * 0.5
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mark = Control.new()
	_mark.size = Vector2(RpStampArt.SIZE, RpStampArt.SIZE)
	_mark.scale = Vector2.ONE * STAMP_SCALE
	_mark.pivot_offset = _mark.size * 0.5
	_mark.position = STAMP_AT - _mark.size * 0.5
	_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/rp_stamp_grain.gdshader")
	_mark.material = mat
	_mark.draw.connect(_draw_mark)
	_mark.visible = stamped
	add_child(_mark)
	_apply_stamp_look()


func show_stamp(on: bool) -> void:
	stamped = on
	_apply_stamp_look()
	_mark.visible = on


func _apply_stamp_look() -> void:
	if _mark == null or entry.is_empty():
		return
	_mark.modulate = RpStampArt.INK.get(String(entry.kind), Color.BLACK)
	_mark.rotation = float(entry.get("stamp", {}).get("angle", 0.0))
	var mat := _mark.material as ShaderMaterial
	mat.set_shader_parameter("pressure", float(entry.get("stamp", {}).get("pressure", 0.8)))
	mat.set_shader_parameter("seed", Vector2(int(entry.get("no", 1)) * 37.0, int(entry.get("night", 1)) * 91.0))
	_mark.queue_redraw()


func _draw_mark() -> void:
	if not entry.is_empty():
		RpStampArt.draw_stamp(_mark, String(entry.kind), RpStampArt.labels(String(entry.kind), entry.date))


func _draw() -> void:
	draw_rect(Rect2(Vector2(5, 7), SHEET), Color(0, 0, 0, 0.35))  # árnyék a pulton
	if _art == null and ResourceLoader.exists(PAPER_ART):
		_art = load(PAPER_ART)  # mezőben: a rajzparancs csak hivatkozást kap, különben a textúra felszabadul (fehér lap)
	if _art:
		draw_texture_rect(_art, Rect2(Vector2.ZERO, SHEET), false)
	else:
		draw_rect(Rect2(Vector2.ZERO, SHEET), PAPER)
	if entry.is_empty():
		return
	var f := ReportForm.typewriter_font()
	var x := 22.0
	_line(f, "ÁTKELÉSI LAP", 24, x, 34)  # a fejléc a kettős vonal fölött
	_line(f, "BM Határőrség · Röszke autópálya-átkelő", 13, x, RULE_Y * PX - 8)
	var d: Dictionary = entry.date
	_line(f, "Sorszám: %d/%s/%d-%02d   Idő: %s" % [int(d.year), RpStampArt.roman(int(d.month)), int(d.day),
		int(entry.no), String(entry.time)], 14, x, RULE_Y * PX + 24)
	var rows: Array = []
	for row in [["Név", entry.name], ["Megjegyzés", entry.title], ["Okmány", entry.doc_type],
			["Született", entry.born], ["Érvényes", entry.valid]] + entry.fields:
		if String(row[1]) != "":
			rows.append("%s: %s" % [row[0], row[1]])
	rows.append("Döntés: " + String(DECISION_TEXT.get(String(entry.kind), "")))
	if String(entry.reason) != "":
		rows.append("Indok: %s – %s" % [entry.reason, tr(String(GameState.REASONS.get(String(entry.reason), "")))])
	for i in mini(rows.size(), 11):  # minden bejegyzés a saját nyomtatott sorára, kicsit fölé gépelve
		_line(f, rows[i], 14, x + 2, (LINE0_Y + LINE_STEP * i) * PX - 5, SHEET.x - x - 10)
	_line(f, "Ügyeletes: Szabó G. százados", 13, x, SIGN_Y * PX - 6)


func _line(f: Font, t: String, fs: int, x: float, y: float, max_w := 0.0) -> void:
	draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_LEFT, max_w if max_w > 0.0 else -1, fs, INK)
