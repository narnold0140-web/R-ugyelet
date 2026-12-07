class_name ReportForm
extends Control
## Ügyeleti jelentés: írógépes űrlap egy Duty-eseményhez (data/rp/report_schema.json).
## Minden mező legördülő; az opciók abból jönnek, amit a játékos tudott (incident.data.known),
## amit az esemény felkínál (incident.data.options), a típus hihető alternatíváiból és a „nem észleltem”-ből.
## Aláírás véglegesít, az „IKTATVA” pecsét lezárja és beadja.
##
## Az értékelés tiszta, statikus (evaluate), UI nélkül tesztelhető. Mezőnként:
##   pontos  – egyezik azzal, amit tudtál;
##   hianyos – kihagytad („nem észleltem” / „nincs”), pedig tudtad;
##   hamis   – mást írtál, mint amit tudtál (vagy nem létező körülményre hivatkoztál);
##   nem_ertekelt – nem tudhattad, ezért nem kérik számon (soha nem büntet).
##
## incident.data mezők (mind opcionális):
##   known: {mező: id | [id, ...]}     – amit a játékos ténylegesen látott/hallott
##   options: {mező: [opció, ...]}     – további, az esemény során felmerült opciók
##   labels: {mező: {id: felirat}}     – feliratok a known id-khez, ha a séma nem ismeri őket
##   own_fault: {id, weight}           – a játékos saját mulasztása (önbevallható)
##   conflicting_order / command_error: bool – enyhítő körülmény valóban fennáll
##   on_truth / on_conceal / on_lie: {mérő: delta} – a séma típus-szintű értékeinek felülírása

signal submitted(result: Dictionary)
signal closed

const SCHEMA_PATH := "res://data/rp/report_schema.json"
const PONTOS := "pontos"
const HIANYOS := "hianyos"
const HAMIS := "hamis"
const NEM_ERTEKELT := "nem_ertekelt"

const C_PAPER := Color("#D9D2BF")
const C_INK := Color("#2B2A26")
const C_FOG := Color("#5E6B5F")
const C_SODIUM := Color("#C9822B")
const C_STAMP := Color("#8E2F25")

const SIGNATURE := "Szabó G. szds."

static var _schema: Dictionary = {}
static var _typewriter: Font

var incident: Dictionary = {}
var result: Dictionary = {}
var signed := false

var _options: Dictionary = {}      ## mező -> [{id, label}] a megjelenített sorrendben
var _pickers: Dictionary = {}      ## mező -> OptionButton
var _paper: PanelContainer
var _title: Label
var _grid: GridContainer
var _sign_btn: Button
var _sign_lbl: Label
var _stamp_btn: Button
var _back_btn: Button
var _stamp: Control
var _stamp_angle := 0.0


# --- Séma és tiszta logika ---------------------------------------------------------------------

static func schema() -> Dictionary:
	if _schema.is_empty():
		var f := FileAccess.open(SCHEMA_PATH, FileAccess.READ)
		assert(f != null, "Hiányzik: " + SCHEMA_PATH)
		_schema = JSON.parse_string(f.get_as_text())
	return _schema


static func type_def(s: Dictionary, type: String) -> Dictionary:
	return s.types.get(type, {"title": type, "fields": s.fields.map(func(f): return f.id), "options": {}})


## Az eseményre érvényes típusleírás: a típus, és ha az esemény adataiban van "kind", és a típus
## "kinds" részében szerepel, annak felülírásai (options mezőnként, a többi kulcs egészben).
static func incident_def(s: Dictionary, incident: Dictionary) -> Dictionary:
	var base := type_def(s, String(incident.type))
	var kind := String(incident.get("data", {}).get("kind", ""))
	var kinds: Dictionary = base.get("kinds", {})
	if kind == "" or not kinds.has(kind):
		return base
	var d := base.duplicate(true)
	d.erase("kinds")
	for k in kinds[kind]:
		if k == "options":
			var opts: Dictionary = d.get("options", {})
			opts.merge(kinds[kind].options, true)
			d.options = opts
		else:
			d[k] = kinds[kind][k]
	return d


static func field_ids(s: Dictionary, type: String) -> Array:
	return type_def(s, type).fields


static func incident_fields(s: Dictionary, incident: Dictionary) -> Array:
	return incident_def(s, incident).fields


static func incident_title(s: Dictionary, incident: Dictionary) -> String:
	return String(incident_def(s, incident).get("title", incident.type))


static func field_label(s: Dictionary, field: String) -> String:
	for f in s.fields:
		if f.id == field:
			return String(f.label)
	return field


static func _norm(opt) -> Dictionary:
	if opt is Dictionary:
		var d: Dictionary = opt.duplicate()
		d.id = String(d.id)
		d.label = String(d.get("label", d.id))
		return d
	return {"id": String(opt), "label": String(opt)}


## Egy mező összes ismert opció-definíciója (típus + közös készlet + esemény), id szerint.
static func _option_defs(s: Dictionary, incident: Dictionary, field: String) -> Dictionary:
	var defs := {}
	var data: Dictionary = incident.get("data", {})
	var sources: Array = [s.pools.get(field, []), incident_def(s, incident).get("options", {}).get(field, []),
		data.get("options", {}).get(field, [])]
	for src in sources:
		for o in src:
			var n := _norm(o)
			defs[n.id] = n
	var none := _norm(s.none_option)
	defs[none.id] = none
	return defs


static func _known_values(incident: Dictionary, field: String) -> Array:
	var known: Dictionary = incident.get("data", {}).get("known", {})
	if not known.has(field):
		return []
	var v = known[field]
	return (v as Array).map(func(x): return String(x)) if v is Array else [String(v)]


static func option_label(s: Dictionary, incident: Dictionary, field: String, id: String) -> String:
	var defs := _option_defs(s, incident, field)
	if defs.has(id):
		return String(defs[id].label)
	return String(incident.get("data", {}).get("labels", {}).get(field, {}).get(id, id))


## A legördülő opciói: tudott értékek + esemény-opciók + típus-alternatívák + (mintavételezett)
## közös készlet + „nem észleltem”. A sorrend nem árulja el az igazat (felirat/időrend szerint).
static func build_options(s: Dictionary, incident: Dictionary, field: String) -> Array:
	var data: Dictionary = incident.get("data", {})
	var ids: Array = []
	for k in _known_values(incident, field):
		_add_unique(ids, k)
	for o in data.get("options", {}).get(field, []):
		_add_unique(ids, _norm(o).id)
	for o in incident_def(s, incident).get("options", {}).get(field, []):
		_add_unique(ids, _norm(o).id)
	var pool: Array = s.pools.get(field, [])
	var maxalt := int(s.max_alternatives)
	if pool.size() <= maxalt + 2:
		for o in pool:
			_add_unique(ids, _norm(o).id)
	else:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([incident.type, incident.get("night", 0), field, _known_values(incident, field)])
		var picks := pool.map(func(o): return _norm(o).id)
		for i in range(picks.size() - 1, 0, -1):  # determinisztikus keverés
			var j := rng.randi_range(0, i)
			var t = picks[i]; picks[i] = picks[j]; picks[j] = t
		var added := 0
		for p in picks:
			if added >= maxalt:
				break
			if not p in ids:
				ids.append(p)
				added += 1
	var defs := _option_defs(s, incident, field)
	var none_id := String(s.none_option.id)
	ids = ids.filter(func(id): return id != none_id and _visible(defs.get(id, {}), data))
	var opts := ids.map(func(id): return {"id": id, "label": option_label(s, incident, field, id)})
	opts.sort_custom(func(a, b): return _sort_key(a) < _sort_key(b))
	opts.append(_norm(s.none_option))
	return opts


static func _add_unique(arr: Array, v: String) -> void:
	if not v in arr:
		arr.append(v)


static func _visible(def: Dictionary, data: Dictionary) -> bool:
	return not def.has("show_if") or _flag(data, def.show_if)


## Igaz, ha az esemény adataiban a kulcs „igaz” értékű (true, nem üres szótár/szöveg).
static func _flag(data: Dictionary, key: String) -> bool:
	return true if data.get(key) else false


## Időpontoknál éjszakai sorrend (19:00 → 05:00), egyébként felirat szerint.
static func _sort_key(o: Dictionary) -> String:
	var id := String(o.id)
	if id.length() == 5 and id[2] == ":" and id.left(2).is_valid_int():
		var h := int(id.left(2))
		return "%02d%s" % [h + 24 if h < 12 else h, id.right(2)]
	return String(o.label).to_lower()


static func field_status(s: Dictionary, incident: Dictionary, field: String, answer: String) -> String:
	var data: Dictionary = incident.get("data", {})
	var def: Dictionary = _option_defs(s, incident, field).get(answer, {})
	if def.has("requires") and not _flag(data, def.requires):
		return HAMIS  # nem létező körülményre hivatkozott
	var omitted: bool = answer in s.omission_options
	var known := _known_values(incident, field)
	if known.is_empty():
		return PONTOS if omitted else NEM_ERTEKELT  # amit nem tudhatott, azt nem kérik számon
	if answer in known:
		return PONTOS
	return HIANYOS if omitted else HAMIS


## Tiszta értékelés: semmit nem módosít. answers: {mező: opció-id}; a hiányzó mező „nem észleltem”.
static func evaluate(s: Dictionary, incident: Dictionary, answers: Dictionary) -> Dictionary:
	var tdef := incident_def(s, incident)
	var data: Dictionary = incident.get("data", {})
	var none_id := String(s.none_option.id)
	var fields := {}
	var quotes := {}
	var counts := {PONTOS: 0, HIANYOS: 0, HAMIS: 0, NEM_ERTEKELT: 0}
	var deltas := {}
	var final_answers := {}
	for f in tdef.fields:
		var ans := String(answers.get(f, none_id))
		var st := field_status(s, incident, f, ans)
		final_answers[f] = ans
		fields[f] = st
		quotes[f] = option_label(s, incident, f, ans)
		counts[st] += 1
		var def: Dictionary = _option_defs(s, incident, f).get(ans, {})
		if st != HAMIS:
			_merge_deltas(deltas, def.get("deltas", {}))
	var outcome := _outcome(fields.get(String(tdef.get("key_field", "esemeny")), NEM_ERTEKELT))
	if outcome != "unknown":
		_merge_deltas(deltas, data.get("on_" + outcome, tdef.get("on_" + outcome, {})))
	var own_fault: Dictionary = data.get("own_fault", tdef.get("default_own_fault", {}))
	var self_reported := not own_fault.is_empty() and _is_self_report(tdef, final_answers)
	return {"type": String(incident.type), "grade": worst_grade(counts), "fields": fields, "answers": final_answers, "quotes": quotes,
		"counts": counts, "outcome": outcome, "deltas": deltas, "lies": int(counts[HAMIS]),
		"own_fault": own_fault, "self_reported": self_reported,
		"hidden_fault": {} if self_reported else own_fault,
		"mitigations": _mitigations(data, final_answers)}


## A jelentés egészének minősítése: a legrosszabb mező (a nem értékelt mező pontosnak számít).
static func worst_grade(counts: Dictionary) -> String:
	if int(counts.get(HAMIS, 0)) > 0:
		return HAMIS
	return HIANYOS if int(counts.get(HIANYOS, 0)) > 0 else PONTOS


static func _outcome(key_status: String) -> String:
	match key_status:
		PONTOS: return "truth"
		HIANYOS: return "conceal"
		HAMIS: return "lie"
	return "unknown"


static func _merge_deltas(into: Dictionary, add: Dictionary) -> void:
	for m in add:
		into[m] = int(into.get(m, 0)) + int(add[m])


static func _is_self_report(tdef: Dictionary, answers: Dictionary) -> bool:
	if answers.get("megjegyzes", "") == "onbevallas":
		return true
	var rule: Dictionary = tdef.get("self_report_if", {})
	return not rule.is_empty() and answers.get(rule.field, "") == rule.value


static func _mitigations(data: Dictionary, answers: Dictionary) -> Array:
	var m: Array = []
	var note := String(answers.get("megjegyzes", ""))
	if note == "parancs_utkozes" and _flag(data, "conflicting_order"):
		m.append("conflicting_order")
	if note == "parancsnoksagi_hiba" and _flag(data, "command_error"):
		m.append("command_error")
	return m


## Beadás: értékel, megjelöli az eseményt beadottként, és alkalmazza a következményeket a Duty-ra:
## hamis mezőnként Duty.lies += 1, a típus/opció mérőváltozásai, önbevallott mulasztás a fegyelmi skálán.
## Az eredmény az incident["report"]-ba is bekerül (a reggeli értékelés és az ellenőrzés innen dolgozik).
static func submit_incident(incident: Dictionary, answers: Dictionary) -> Dictionary:
	var res := evaluate(schema(), incident, answers)
	incident.reported = true
	incident.report = res
	if not incident.has("data") or not incident.data is Dictionary:
		incident.data = {}
	incident.data.report_grade = res.grade  # az ellenőrzés (3. ágens) innen olvassa
	Duty.lies += int(res.lies)
	for m in res.deltas:
		if int(res.deltas[m]) != 0:
			Duty.add_meter(m, int(res.deltas[m]))
	if res.self_reported:
		res["violation"] = Procedures.register_violation(String(res.own_fault.id), String(res.own_fault.get("weight", "")),
			{"self_reported": true, "mitigations": res.mitigations})
	Duty.changed.emit()
	return res


# --- UI ----------------------------------------------------------------------------------------

## Írógépes betű: a projektben még nincs írógép-font, ezért rendszer-monospace a helyőrző.
static func typewriter_font() -> Font:
	if _typewriter == null:
		var sf := SystemFont.new()  # tartalék, ha a beépített betű hiányozna
		sf.font_names = PackedStringArray(["Courier Prime", "Courier New", "Courier", "Nimbus Mono PS",
			"Liberation Mono", "DejaVu Sans Mono", "monospace"])
		sf.fallbacks = [ThemeDB.fallback_font]
		_typewriter = sf
		# Special Elite (Apache 2.0, fonts/SpecialElite-LICENSE.txt): a játékkal együtt szállítva, így weben is
		# írógépes; a magyar ékezetek (ő, ű) benne vannak
		const SE := "res://fonts/SpecialElite-Regular.ttf"
		if ResourceLoader.exists(SE):
			var f: FontFile = load(SE)
			f.fallbacks = [sf]
			_typewriter = f
	return _typewriter


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	RpThought.push_slot(self, Rect2())  # az űrlap fölött nincs gondolat
	visible = false
	theme = _make_theme()
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_build_paper()


func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = typewriter_font()
	t.default_font_size = 20
	t.set_color("font_color", "Label", C_INK)
	t.set_constant("outline_size", "Label", 0)  # papíron nincs körvonal (az ügyeleti szoba feliratai örökítenék)
	t.set_constant("outline_size", "Button", 0)
	var flat := StyleBoxFlat.new()
	flat.bg_color = Color(C_PAPER.darkened(0.06))
	flat.border_color = C_INK
	flat.border_width_bottom = 2
	flat.content_margin_left = 8
	flat.content_margin_right = 8
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		t.set_stylebox(st, "OptionButton", flat)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "OptionButton", C_INK)
	return t


func _build_paper() -> void:
	_paper = PanelContainer.new()
	_paper.anchor_left = 0.17
	_paper.anchor_right = 0.83
	_paper.anchor_top = 0.03
	_paper.anchor_bottom = 0.97
	var sb := StyleBoxFlat.new()
	sb.bg_color = C_PAPER
	sb.border_color = C_INK
	sb.set_border_width_all(2)
	sb.set_content_margin_all(22)
	_paper.add_theme_stylebox_override("panel", sb)
	add_child(_paper)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_paper.add_child(col)
	col.add_child(_header())
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 8)
	_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_grid)
	col.add_child(_signature_row())
	_stamp = Control.new()
	_stamp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.visible = false
	_stamp.draw.connect(_draw_stamp)
	_paper.add_child(_stamp)


func _header() -> Control:
	var band := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = C_FOG
	sb.set_content_margin_all(10)
	band.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	band.add_child(v)
	var h := Label.new()
	h.text = "ÜGYELETI JELENTÉS"
	h.add_theme_font_size_override("font_size", 26)
	h.add_theme_color_override("font_color", C_PAPER)
	v.add_child(h)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 17)
	_title.add_theme_color_override("font_color", C_PAPER.darkened(0.1))
	v.add_child(_title)
	return band


func _signature_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var lbl := Label.new()
	lbl.text = "Az ügyeletes aláírása:"
	row.add_child(lbl)
	_sign_lbl = Label.new()
	_sign_lbl.custom_minimum_size.x = 220
	_sign_lbl.add_theme_font_override("font", Overlay.hand_font("anya"))  # R2 kézírás (Caveat)
	_sign_lbl.add_theme_font_size_override("font_size", 34)
	_sign_lbl.add_theme_color_override("font_color", Color(0.12, 0.14, 0.32))
	_sign_lbl.text = "……………………"
	row.add_child(_sign_lbl)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	_sign_btn = _button("Aláírom", sign)
	row.add_child(_sign_btn)
	_stamp_btn = _button("Iktatás", stamp)
	row.add_child(_stamp_btn)
	_back_btn = _button("Vissza", close)
	row.add_child(_back_btn)
	return row


func _button(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(120, 56)
	b.pressed.connect(cb)
	return b


## Űrlap megnyitása egy Duty-eseményhez (a Duty.incident_log bejegyzése, referencia szerint).
func open(inc: Dictionary) -> void:
	incident = inc
	result = {}
	signed = false
	var s := schema()
	_title.text = "%d. éjszaka · %s" % [int(inc.get("night", 1)), incident_title(s, inc)]
	for c in _grid.get_children():
		c.queue_free()
	_options.clear()
	_pickers.clear()
	for f in incident_fields(s, inc):
		_add_field_row(s, String(f))
	_sign_lbl.text = "……………………"
	_stamp.visible = false
	_refresh_buttons()
	visible = true
	Sfx.play("paper_rustle", -4.0)


func _add_field_row(s: Dictionary, f: String) -> void:
	var l := Label.new()
	l.text = field_label(s, f).to_upper() + ":"
	_grid.add_child(l)
	var ob := OptionButton.new()
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.custom_minimum_size.y = 44
	ob.fit_to_longest_item = false
	ob.add_item("· · · · · · · ·")
	ob.set_item_disabled(0, true)
	var opts := build_options(s, incident, f)
	for o in opts:
		ob.add_item(String(o.label))
	ob.select(0)
	ob.item_selected.connect(func(_i): _refresh_buttons())
	_options[f] = opts
	_pickers[f] = ob
	_grid.add_child(ob)


## Programozott választás (tesztekhez, gyorsbillentyűhöz): igaz, ha az opció létezik.
func select(field: String, option_id: String) -> bool:
	if signed or not _pickers.has(field):
		return false
	var opts: Array = _options[field]
	for i in opts.size():
		if opts[i].id == option_id:
			_pickers[field].select(i + 1)
			_refresh_buttons()
			return true
	return false


func answers() -> Dictionary:
	var a := {}
	for f in _pickers:
		var idx: int = _pickers[f].selected
		if idx > 0:
			a[f] = _options[f][idx - 1].id
	return a


func is_complete() -> bool:
	return answers().size() == _pickers.size()


func _refresh_buttons() -> void:
	_sign_btn.disabled = signed or not is_complete()
	_stamp_btn.disabled = not signed or not result.is_empty()
	_back_btn.text = "Tálcához" if not result.is_empty() else "Vissza"


## Aláírás: véglegesít, a mezők nem változtathatók.
func sign() -> void:
	if signed or not is_complete():
		return
	signed = true
	for f in _pickers:
		_pickers[f].disabled = true
	_sign_lbl.text = SIGNATURE
	_refresh_buttons()


## Iktató pecsét: beadja a jelentést. Az animáció csak látvány, a beadás azonnali.
func stamp() -> void:
	if not signed or not result.is_empty():
		return
	result = submit_incident(incident, answers())
	_stamp_angle = deg_to_rad(randf_range(-9.0, -3.0))
	_stamp.visible = true
	_stamp.modulate.a = 0.0
	_stamp.scale = Vector2(1.08, 1.08)
	_stamp.pivot_offset = _stamp.size / 2.0
	var tw := _stamp.create_tween().set_parallel()
	tw.tween_property(_stamp, "modulate:a", 1.0, 0.12)
	tw.tween_property(_stamp, "scale", Vector2.ONE, 0.12)
	Sfx.play("stamp_thud", 0.0)
	_refresh_buttons()
	submitted.emit(result)


func close() -> void:
	visible = false
	closed.emit()


func _draw_stamp() -> void:
	var f := typewriter_font()
	var c := Vector2(_stamp.size.x * 0.72, _stamp.size.y * 0.78)
	_stamp.draw_set_transform(c, _stamp_angle)
	var r := Rect2(-130, -42, 260, 84)
	var ink := Color(C_STAMP, 0.85)
	_stamp.draw_rect(r, ink, false, 5.0)
	_stamp.draw_rect(r.grow(-8), Color(C_STAMP, 0.6), false, 2.0)
	_stamp.draw_string(f, Vector2(-112, 14), "IKTATVA", HORIZONTAL_ALIGNMENT_CENTER, 224, 40, ink)
	_stamp.draw_string(f, Vector2(-112, 34), "Röszke ügyelet · %d. éj" % int(incident.get("night", 1)),
		HORIZONTAL_ALIGNMENT_CENTER, 224, 13, ink)
	_stamp.draw_set_transform(Vector2.ZERO)
