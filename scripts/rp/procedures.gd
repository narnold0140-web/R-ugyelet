class_name Procedures
extends RefCounted
## Fegyelmi skála (data/rp/procedures.json): szóbeli → írásbeli → fegyelmi eljárás → felfüggesztés → ÁTVÉVE.
## A számítás tiszta, statikus függvényekben él (state + rules be, eredmény ki), így UI nélkül tesztelhető.
## A Duty-hoz kötött kényelmi függvények (register_violation, close_night) a Duty-ban tárolt állapotot használják.
##
## Állapot (Dictionary): {points: float, level: int, clean_nights: int, tonight: Array, level_at_start: int}
## Duty-mező híján az állapot a Duty meta-adatában él ("discipline"); ha a fő ágens felveszi
## a `Duty.discipline` mezőt (és menti), automatikusan azt használja.

const RULES_PATH := "res://data/rp/procedures.json"
const LIE_VIOLATION := "hamis_jelentes"

static var _rules: Dictionary = {}


static func rules() -> Dictionary:
	if _rules.is_empty():
		var f := FileAccess.open(RULES_PATH, FileAccess.READ)
		assert(f != null, "Hiányzik: " + RULES_PATH)
		_rules = JSON.parse_string(f.get_as_text())
	return _rules


static func new_state() -> Dictionary:
	return {"points": 0.0, "level": 0, "clean_nights": 0, "tonight": [], "level_at_start": 0}


# --- Tiszta számítás ---------------------------------------------------------------------------

## Egy vétség súlya pontban. opts: self_reported (bool), caught (bool), mitigations (Array[String]).
static func weigh(r: Dictionary, weight: String, opts := {}) -> float:
	var w := float(r.weights.get(weight, 0))
	if opts.get("self_reported", false):
		w = 0.0 if weight in r.self_report.cancels else w * float(r.self_report.factor)
	for m in opts.get("mitigations", []):
		if r.mitigations.has(m):
			w *= float(r.mitigations[m].factor)
	if opts.get("caught", false):
		w *= float(r.caught_multiplier)
	return w


## A pontszámhoz tartozó fokozat; az ÁTVÉVE (terminal) pontból soha nem jön.
static func level_for_points(r: Dictionary, points: float) -> int:
	var lvl := 0
	for i in r.levels.size():
		var l: Dictionary = r.levels[i]
		if not l.get("terminal", false) and points >= float(l.min_points):
			lvl = i
	return lvl


static func level_index(r: Dictionary, id: String) -> int:
	for i in r.levels.size():
		if r.levels[i].id == id:
			return i
	return -1


static func level_id(r: Dictionary, idx: int) -> String:
	return String(r.levels[clampi(idx, 0, r.levels.size() - 1)].id)


## Vétség rögzítése az állapotban. A fokozat csak emelkedhet (a csökkenés az elévülés dolga).
## Visszaad: a naplóbejegyzés {id, weight, points, self_reported, caught, mitigations}.
static func apply_violation(state: Dictionary, r: Dictionary, id: String, weight := "", opts := {}) -> Dictionary:
	if weight == "":
		weight = String(r.violations.get(id, {}).get("weight", "kozepes"))
	var pts := weigh(r, weight, opts)
	var entry := {"id": id, "weight": weight, "points": pts,
		"self_reported": bool(opts.get("self_reported", false)), "caught": bool(opts.get("caught", false)),
		"mitigations": Array(opts.get("mitigations", []))}
	state.tonight.append(entry)
	state.points = float(state.points) + pts
	if not is_terminal(state, r):
		state.level = maxi(int(state.level), level_for_points(r, float(state.points)))
	return entry


static func is_terminal(state: Dictionary, r: Dictionary) -> bool:
	return bool(r.levels[int(state.level)].get("terminal", false))


## Reggeli értékelés: az éjszaka vétségei, elévülés, fokozatváltás, ÁTVÉVE.
## Visszaad: {entries: [{key, args}], level: String, points: float, game_over: bool}.
## Az entries kulcsai a procedures.json "texts" részére (vagy az 1. ágens szövegeire) mutatnak.
static func evaluate_night(state: Dictionary, r: Dictionary, lies_caught: int) -> Dictionary:
	var entries: Array = []
	var tonight: Array = state.tonight
	if tonight.is_empty():
		_clean_night(state, r, entries)
	else:
		state.clean_nights = 0
		for v in tonight:
			_violation_entries(v, r, entries)
		_check_atveve(state, r, lies_caught, tonight)
	if int(state.level) != int(state.level_at_start) and not tonight.is_empty():
		entries.append({"key": "eval.level", "args": {"level": _level_label(r, int(state.level))}})
	if is_terminal(state, r):
		entries.append({"key": "eval.atveve", "args": {}})
	var result := {"entries": entries, "level": level_id(r, int(state.level)),
		"points": float(state.points), "game_over": is_terminal(state, r)}
	state.tonight = []
	state.level_at_start = int(state.level)
	return result


static func _clean_night(state: Dictionary, r: Dictionary, entries: Array) -> void:
	state.clean_nights = int(state.clean_nights) + 1
	entries.append({"key": "eval.clean", "args": {}})
	if int(state.clean_nights) >= int(r.decay_clean_nights) and int(state.level) > 0 and not is_terminal(state, r):
		state.level = int(state.level) - 1
		state.points = float(r.levels[int(state.level)].min_points)
		state.clean_nights = 0
		entries.append({"key": "eval.decay", "args": {"level": _level_label(r, int(state.level))}})


static func _violation_entries(v: Dictionary, r: Dictionary, entries: Array) -> void:
	var label := String(r.violations.get(v.id, {}).get("label", v.id))
	entries.append({"key": "eval.violation", "args": {"id": v.id, "label": label}})
	if v.self_reported:
		entries.append({"key": "eval.self_reported_cancelled" if float(v.points) == 0.0 else "eval.self_reported", "args": {"id": v.id}})
	for m in v.mitigations:
		entries.append({"key": "eval.mitigated." + String(m), "args": {"id": v.id}})
	if v.caught:
		entries.append({"key": "eval.caught", "args": {"id": v.id}})


## Game over csak hamis jelentések ismétlődő mintázatára: felfüggesztés fokozatán, legalább
## min_lies_caught lebukott hazugság után, és ma is lebukott egy.
static func _check_atveve(state: Dictionary, r: Dictionary, lies_caught: int, tonight: Array) -> void:
	var a: Dictionary = r.atveve
	var caught_lie_tonight := tonight.any(func(v): return v.id == a.trigger and v.caught)
	if caught_lie_tonight and int(state.level) >= level_index(r, a.requires_level) \
			and lies_caught >= int(a.min_lies_caught):
		state.level = level_index(r, "atveve")


static func _level_label(r: Dictionary, idx: int) -> String:
	return String(r.levels[idx].label)


## A bejegyzések szövegre fordítása (alapértelmezett szövegek a procedures.json-ból).
static func render(entries: Array) -> PackedStringArray:
	var out := PackedStringArray()
	var texts: Dictionary = rules().texts
	for e in entries:
		out.append(String(texts.get(e.key, e.key)).format(e.args))
	return out


# --- Duty-hoz kötött kényelmi felület ----------------------------------------------------------

## A Duty-ban tárolt fegyelmi állapot (Duty.discipline, ha van; különben meta).
static func duty_state() -> Dictionary:
	if "discipline" in Duty:
		var d = Duty.get("discipline")
		if d is Dictionary:
			if d.is_empty():
				d.merge(new_state())
			return d
	if not Duty.has_meta("discipline"):
		Duty.set_meta("discipline", new_state())
	return Duty.get_meta("discipline")


## Vétség regisztrálása (bármely rendszer hívhatja: fegyverszoba, ellenőrzés, fülke, jelentés).
## A magas dread enyhítő körülményként automatikusan beszámít.
static func register_violation(id: String, weight := "", opts := {}) -> Dictionary:
	var r := rules()
	var o := opts.duplicate(true)
	var mits: Array = o.get("mitigations", []).duplicate()
	if Duty.dread >= int(r.mitigations.high_dread.dread_min) and not "high_dread" in mits:
		mits.append("high_dread")
	o["mitigations"] = mits
	var st := duty_state()
	var entry := apply_violation(st, r, id, weight, o)
	_sync_meter(st)
	return entry


## Külső rendszerek (RpInspection.discipline_hook) egységes belépője: func(weight: int, reasons: Array) -> void.
## weight: 1 = kis, 2 = közepes, 3 vagy több = súlyos (a súlyosbítást NEM kell előre beleszámolni).
## reasons (sztringek): az első ismert vétség-id adja a vétséget (különben "ellenorzesi_elteres");
## "caught" vagy "hamis_jelentes" = lebukott hazugság (kétszeres súly, ez vezethet ÁTVÉVE-hez);
## "self_reported", valamint a mitigations kulcsai (high_dread, conflicting_order, command_error) is érvényesek.
## ÁTVÉVE csak ezen a skálán keresztül jön (close_night értékelése).
static func discipline_hook(weight: int, reasons: Array) -> void:
	var r := rules()
	var names := reasons.map(func(x): return String(x))
	var id := "ellenorzesi_elteres"
	for n in names:
		if r.violations.has(n):
			id = n
			break
	var weight_name := "kis" if weight <= 1 else ("kozepes" if weight == 2 else "sulyos")
	var opts := {"caught": "caught" in names or "hamis_jelentes" in names,
		"self_reported": "self_reported" in names,
		"mitigations": names.filter(func(n): return r.mitigations.has(n))}
	register_violation(id, weight_name, opts)


## Az inspection-hook Callable-ként (RpInspection.discipline_hook = Procedures.hook()).
static func hook() -> Callable:
	return Procedures.discipline_hook


## Szolgálat lezárásakor (reggel előtt) hívandó: a reggeli parancsnoki értékelés.
static func close_night() -> Dictionary:
	var st := duty_state()
	var result := evaluate_night(st, rules(), Duty.lies_caught)
	_sync_meter(st)
	return result


## A Duty "fegyelmi" mérője a pontokat követi (0..METER_MAX).
static func _sync_meter(st: Dictionary) -> void:
	var target := clampi(roundi(float(st.points)), 0, Duty.METER_MAX)
	var delta := target - Duty.meter("fegyelmi")
	if delta != 0:
		Duty.add_meter("fegyelmi", delta)
