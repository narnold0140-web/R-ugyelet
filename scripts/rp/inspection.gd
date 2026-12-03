extends RefCounted
class_name RpInspection
## Osztály-ellenőrzés reggel. Logika: mikor jön (decide), mit vet össze (collect),
## a válaszok értékelése (answer) és a következmények (finish). A párbeszéd-megjelenítés
## a fő ágensé / az R2 kérdés-rendszeré; ez az osztály csak adatot és jeleket ad.
##
## Méltányosság:
##  - anomália (eggyel több töltény) önmagában soha nem büntet;
##  - a meg nem történt eseményre a "tagadas" (nem történt meg) mindig igaz és biztonságos;
##  - nincs azonnali game over: a fegyelmi súly a discipline_hook-on át a fegyelmi skálához megy.

signal answered(result: Dictionary)
signal finished(summary: Dictionary)

const DATA_PATH := "res://data/rp/inspections.json"
const ANSWERS := ["magyarazat", "beismeres", "tagadas"]

static var _cfg: Dictionary = {}

## A fő ágens ide köti a 2. ágens fegyelmi skáláját: func(weight: int, reasons: Array) -> void.
## Ha nincs bekötve, a súly egyszerűen a Duty "fegyelmi" mérőjéhez adódik.
var discipline_hook := Callable()

var night := 0
var seed_value := 0
var dread := 0
var questions: Array = []
var results: Array = []
var _osztaly_delta := 0


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var f := FileAccess.open(DATA_PATH, FileAccess.READ)
		if f:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_cfg = parsed
	return _cfg


static func _rng(parts: Array) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash(parts)
	return r


static func is_fixed(n: int) -> bool:
	return n in cfg().get("fixed_nights", []).map(func(x): return int(x))


# --- Mikor jön ----------------------------------------------------------------

## Az n. éjszaka utáni reggelre: lesz-e ellenőrzés, és milyen előjelekkel.
## Az esti rész (fix éj vagy seed + fegyelmi + Osztály-figyelem) már este eldől, ezért a telex
## előre jelezheti; a reggeli feszültség (dread) csak előjel nélküli, váratlan látogatást adhat.
static func decide(n: int, seed: int, fegyelmi: int, osztaly: int, dread_value: int) -> Dictionary:
	var t: Dictionary = cfg().get("trigger", {})
	var fixed := is_fixed(n)
	var evening := fixed
	var chance := 0.0
	if not fixed and n >= int(t.get("min_night", 4)):
		chance = minf(float(t.get("base", 0.0)) + float(t.get("per_fegyelmi", 0.0)) * fegyelmi
			+ float(t.get("per_osztaly", 0.0)) * osztaly, float(t.get("max_chance", 0.6)))
		evening = _rng([seed, n, "insp_evening"]).randf() < chance
	var surprise := false
	if not evening and n >= int(t.get("min_night", 4)):
		var dc := minf(float(t.get("per_dread_morning", 0.0)) * dread_value, float(t.get("max_chance", 0.6)))
		surprise = _rng([seed, n, "insp_morning"]).randf() < dc
	var inspect := evening or surprise
	var kitten := inspect and _rng([seed, n, "insp_kitten"]).randf() < float(t.get("kitten_absent_chance", 0.75))
	return {"inspect": inspect, "fixed": fixed, "chance": chance, "telex_omen": evening,
		"kitten_absent": kitten, "surprise": surprise}


## Este a telexhez: említ-e "rendkívüli szemlét".
static func telex_omen(n: int, seed: int, fegyelmi: int, osztaly: int) -> bool:
	return decide(n, seed, fegyelmi, osztaly, 0).telex_omen


## Kényelmi változat az aktuális állapotból. FONTOS: a Duty.end_night() előtt hívd (a dread ott nullázódik).
static func should_inspect_now() -> Dictionary:
	return decide(GameState.night, GameState.seed_value, Duty.meter("fegyelmi"), Duty.meter("osztaly"), Duty.dread)


static func weapon_withheld(n: int) -> bool:
	for e in Duty.incident_log:
		if e.type == "weapon_withheld" and int(e.data.get("for_night", -1)) == n:
			return true
	return false


static func last_inspection_night() -> int:
	var last := 0
	for e in Duty.incident_log:
		if e.type == "inspection":
			last = maxi(last, int(e.data.get("night", e.night)))
	return last


# --- Mit vet össze ------------------------------------------------------------

## Eltérésenként egy kérdés. Az utolsó ellenőrzés óta eltelt éjszakákat nézi (az n.-nel bezárólag).
static func collect(n: int, seed: int) -> Array:
	var c := cfg()
	var kinds: Dictionary = c.get("kinds", {})
	var since := last_inspection_night()
	var out: Array = []
	var checked: Array = c.get("report_checked_types", [])
	for e in Duty.incident_log:
		var en := int(e.night)
		if en <= since or en > n:
			continue
		var d: Dictionary = e.data
		match String(e.type):
			"ammo_shortfall":
				var self_rep: bool = e.reported and _grade(e) != "hamis"
				out.append(_q(kinds, "ammo_shortfall", e, {"missing": d.get("missing", 1)},
					{"self_reported": self_rep, "consistency": -1 if self_rep else 0}))
			"extra_round":
				var found_p := float(RpWeapon.data().get("anomalies", {}).get("extra_round", {}).get("found_at_inspection_chance", 0.6))
				if d.get("concealed", false) and _rng([seed, en, "extra_found"]).randf() < found_p:
					out.append(_q(kinds, "extra_round", e, {}, {}))
			"kovacs_decision":
				if not d.get("signed", true):
					var q := _q(kinds, "kovacs_unsigned", e, {}, {})
					if not d.get("while_absent", true):
						q.valid_codes = []
					out.append(q)
			_:
				if String(e.type) in checked and e.get("reportable", true):
					if not e.reported:
						out.append(_q(kinds, "unreported", e, {"type": e.type}, {}))
					else:
						var g := _grade(e)
						if g == "hamis" or g == "hianyos":
							out.append(_q(kinds, "report_mismatch", e, {"type": e.type},
								{"consistency": 1 if g == "hamis" else 0}))
	# Bizonyítékfal: ha van rajta valami, egy kérdés az egészre.
	var wall: Array = []
	for id in Duty.evidence:
		if Duty.evidence[id] == "wall":
			wall.append(id)
	if not wall.is_empty():
		var q := _q(kinds, "evidence_wall", {"night": n, "data": {}}, {}, {})
		q.evidence_ids = wall
		q.contradicting = wall.size()
		out.append(q)
	# Korábban elhitt hazugság: visszakérdezhet rá (legfeljebb egyre).
	for e in Duty.incident_log:
		if e.type == "lie_believed" and int(e.night) <= since and not e.data.get("reasked", false):
			if _rng([seed, n, int(e.night), "reask"]).randf() < float(c.get("reask_chance", 0.5)):
				var q := _q(kinds, "reask", e, {}, {"consistency": 1})
				q.reask_of = e.data.get("kind", "")
				out.append(q)
				break
	# Meg nem történt esemény: a "nem történt meg" mindig igaz.
	var ph: Dictionary = c.get("phantom", {})
	var events: Array = ph.get("events", [])
	var want: bool = (is_fixed(n) and ph.get("fixed_nights_always", true)) \
		or _rng([seed, n, "phantom"]).randf() < float(ph.get("chance", 0.0))
	if want and not events.is_empty():
		var ev: Dictionary = events[_rng([seed, n, "phantom_pick"]).randi() % events.size()]
		out.append(_q(kinds, "phantom", {"night": n, "data": {}}, {"text": ev.get("text", "")}, {"phantom_id": ev.get("id", "")}))
	for i in out.size():
		out[i].index = i
	return out


static func _grade(e: Dictionary) -> String:
	return String(e.data.get("report_grade", e.get("grade", "pontos")))


static func _q(kinds: Dictionary, kind: String, e: Dictionary, fmt: Dictionary, extra: Dictionary) -> Dictionary:
	var k: Dictionary = kinds.get(kind, {})
	var f := fmt.duplicate()
	f["night"] = int(e.get("night", 0))
	var ev_ids: Array = e.get("data", {}).get("evidence_ids", [])
	var contra := 0
	for id in ev_ids:
		if Duty.evidence.get(id, "") in ["wall", "seized"]:
			contra += 1
	var q := {"index": 0, "kind": kind, "night": int(e.get("night", 0)),
		"text": String(k.get("question", "")).format(f),
		"weight": float(k.get("weight", 1)), "weapon": k.get("weapon", false),
		"anomaly": k.get("anomaly", false), "never_happened": k.get("never_happened", false),
		"valid_codes": k.get("valid_codes", []), "explained_factor": float(k.get("explained_factor", 1.0)),
		"seize": k.get("seize", false), "evidence_ids": ev_ids, "contradicting": contra,
		"consistency": 0, "self_reported": false, "incident": e, "answer": ""}
	q.merge(extra, true)
	return q


# --- A hazugság hihetősége ----------------------------------------------------

## Tiszta függvény: mennyire hiszi el a tagadást (vagy a hamis indokkódot).
static func believability(q: Dictionary, dread_value: int, caught_before: int, kovacs_trust: int) -> float:
	var b: Dictionary = cfg().get("believability", {})
	var p := float(b.get("base", 0.5))
	var cons := int(q.get("consistency", 0))
	if cons > 0:
		p += float(b.get("consistent_with_report", 0.0))
	elif cons < 0:
		p += float(b.get("contradicts_own_report", 0.0))
	p += float(b.get("per_contradicting_evidence", 0.0)) * int(q.get("contradicting", 0))
	p += float(b.get("per_dread", 0.0)) * dread_value
	p += float(b.get("per_caught_lie", 0.0)) * caught_before
	if q.get("kind", "") == "kovacs_unsigned" and kovacs_trust >= int(b.get("kovacs_cover_trust", 7)):
		p += float(b.get("kovacs_cover", 0.0))
	return clampf(p, float(b.get("min", 0.05)), float(b.get("max", 0.9)))


# --- A párbeszéd --------------------------------------------------------------

## A dread-et az end_night() előtti értékkel add át, ha a reggel már nullázta.
func begin(n := -1, dread_value := -1) -> Array:
	night = GameState.night if n < 0 else n
	seed_value = GameState.seed_value
	dread = Duty.dread if dread_value < 0 else dread_value
	questions = collect(night, seed_value)
	results = []
	_osztaly_delta = 0
	return questions


## Egy kérdés megválaszolása. answer: "magyarazat" (code: "A".."F"), "beismeres", "tagadas".
func answer(i: int, kind: String, code := "") -> Dictionary:
	assert(kind in ANSWERS, "Ismeretlen válasz: " + kind)
	var q: Dictionary = questions[i]
	var cons: Dictionary = cfg().get("consequences", {})
	var self_f := float(cons.get("self_admission_factor", 0.5))
	var r := {"index": i, "kind": q.kind, "answer": kind, "code": code, "truthful": true, "lie": false,
		"believed": false, "caught": false, "weight": 0.0, "p": 0.0, "seized": [],
		"kovacs_covers": false, "weapon": q.weapon}
	q.answer = kind
	if q.never_happened:
		# "nem történt meg": igaz és biztonságos. A beismerés hamis önvád, de nem fegyelmi.
		if kind != "tagadas":
			r.truthful = false
			_osztaly_delta += int(cons.get("phantom_admission_osztaly", 1))
		return _done(r)
	var base: float = q.weight * (self_f if q.self_reported else 1.0)
	var lying: bool = kind == "tagadas" or (kind == "magyarazat" and not (code in q.valid_codes))
	if not lying:
		r.weight = base * (self_f if kind == "beismeres" else q.explained_factor)
		if q.seize:
			r.seized = q.evidence_ids.duplicate()
		if q.kind == "reask":
			q.incident.data.reasked = true
		return _done(r)
	r.truthful = false
	r.lie = true
	Duty.lies += 1
	r.p = believability(q, dread, Duty.lies_caught, Duty.meter("kovacs_trust"))
	r.kovacs_covers = q.kind == "kovacs_unsigned" and Duty.meter("kovacs_trust") \
		>= int(cfg().get("believability", {}).get("kovacs_cover_trust", 7))
	var roll := _rng([seed_value, night, i, q.kind, "lie"]).randf()
	if q.kind == "reask":
		q.incident.data.reasked = true
	if roll < r.p:
		r.believed = true
		Duty.log_incident("lie_believed", {"kind": q.kind, "q_night": q.night}, false)
	else:
		r.caught = true
		Duty.lies_caught += 1
		r.weight = maxf(base, 1.0) * float(cons.get("caught_lie_factor", 2.0))
		if q.seize:
			r.seized = q.evidence_ids.duplicate()
	return _done(r)


func _done(r: Dictionary) -> Dictionary:
	results.append(r)
	Duty.changed.emit()
	answered.emit(r)
	return r


## Összesítés és következmények. Soha nem ad game overt: a súly a fegyelmi skálához megy.
func finish() -> Dictionary:
	var cons: Dictionary = cfg().get("consequences", {})
	var total := 0.0
	var weapon_w := 0.0
	var seized: Array = []
	var reasons: Array = []
	for r in results:
		total += r.weight
		if r.weapon:
			weapon_w += r.weight
		if r.weight > 0.0:
			reasons.append(r.kind)
		for id in r.seized:
			if not (id in seized):
				seized.append(id)
	var fegyelmi := int(ceil(total - 0.001))
	var withheld := weapon_w >= float(cons.get("weapon_withheld_weight", 2.0))
	if fegyelmi > 0:
		if discipline_hook.is_valid():
			discipline_hook.call(fegyelmi, reasons)
		else:
			Duty.add_meter("fegyelmi", fegyelmi)
	if _osztaly_delta > 0:
		Duty.add_meter("osztaly", _osztaly_delta)
	for id in seized:
		Duty.evidence[id] = "seized"
	if withheld:
		Duty.log_incident("weapon_withheld", {"for_night": night + 1}, false)
	var summary := {"night": night, "questions": questions.size(), "fegyelmi": fegyelmi,
		"osztaly": _osztaly_delta, "seized": seized, "weapon_withheld": withheld,
		"lies": results.filter(func(r): return r.lie).size(),
		"caught": results.filter(func(r): return r.caught).size(), "clean": total <= 0.0}
	Duty.log_incident("inspection", summary.duplicate(), false)
	finished.emit(summary)
	return summary
