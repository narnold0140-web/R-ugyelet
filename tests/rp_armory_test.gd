extends Node
## Fegyverszoba, lőfegyver és Osztály-ellenőrzés: lőszer-elszámolás, a többlet-töltény anomália
## (őszinte jelentésnél nem büntet), a hazugság hihetőségének determinizmusa, fix ellenőrzési éjek.

var failed := 0
var _loaded_signals := 0
var _shortfall := -1


func _check(ok: bool, what: String) -> void:
	print(("  OK   " if ok else "  HIBA ") + what)
	if not ok:
		failed += 1


func _fresh(night: int, seed := 1234) -> void:
	GameState.reset()
	Duty.reset()
	GameState.night = night
	GameState.seed_value = seed


func _issue() -> RpArmory:
	var a := RpArmory.new()
	add_child(a)  # a csomóponttal együtt szabadul fel kilépéskor
	a.visible = false
	a.round_loaded.connect(func(_n): _loaded_signals += 1)
	a.shortfall_flagged.connect(func(m): _shortfall = m)
	a.start_issue()
	return a


func _ready() -> void:
	_test_accounting()
	_test_shortfall()
	_test_extra_round_reported()
	_test_extra_round_concealed_admitted()
	_test_triggers()
	_test_lie_determinism()
	_test_withheld_and_hook()
	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)


func _test_accounting() -> void:
	print("Lőszer-elszámolás")
	_fresh(2)
	_check(not RpArmory.available(1) and RpArmory.available(2), "a fegyverszoba a 2. éjtől nyitva")
	_loaded_signals = 0
	var a := _issue()
	for i in 4:  # nyit, szám, 2 töltény kézzel
		a.tap()
	_check(a.step == "load" and a.loaded == 2, "töltényenként tölt, egy érintés egy töltény")
	a.skip()
	_check(a.step == "done" and _loaded_signals == 7, "átugrással is 7 töltény-jel szól")
	_check(Duty.ammo_issued == 7 and Duty.ammo_in_mag == 7, "Duty.issue_weapon lefutott")
	_check(Duty.incident_log.any(func(e): return e.type == "armory_issue" and not e.reportable), "a kiadás a fegyverkönyvbe (naplóba) került")

	var w := RpWeapon.new()
	_check(not w.can_fire("fulke", "nincs_ok"), "jogszerű helyzet nélkül nem lőhet")
	_check(not w.can_fire("fegyverszoba", "armed_threat"), "a fegyverszobában nem lőhet")
	_check(not w.can_fire("torony", "armed_threat", "amd65"), "az AMD-65 az I. felvonásban nincs kiadva")
	var out := w.fire({"id": "x", "kind": "double"}, "kint", "armed_threat")
	_check(out.outcome == "fog" and not out.body, "hasonmás: köddé foszlik, nincs holttest")
	_check(Duty.ammo_in_mag == 6 and Duty.ammo_accounted(), "a lövés után a tár és a könyv egyezik")
	var h := RpWeapon.resolve_outcome({"id": "y", "kind": "human"}, "armed_threat")
	_check(h.body and h.investigation, "ember: holttest és vizsgálat")
	_check(not Duty.can_close_shift(), "a lövés jelentésköteles")
	for e in Duty.pending_reports():
		e.reported = true

	_shortfall = -1
	a.force_extra_round = 0
	a.start_return()
	_check(a.expected == 6, "visszavételkor 6 töltény várható")
	a.skip()
	_check(a.step == "done" and _shortfall == -1, "nincs hiány, nincs jelzés")
	_check(not RpArmory.return_required() and Duty.can_close_shift(), "visszavétel után lezárható a szolgálat")
	var ret: Array = Duty.incident_log.filter(func(e): return e.type == "armory_return")
	_check(ret.size() == 1 and int(ret[0].data.returned) == 6, "a visszavett mennyiség a könyvben")


func _test_shortfall() -> void:
	print("Hiány lövésjelentés nélkül")
	_fresh(2)
	var a := _issue()
	a.skip()
	Duty.ammo_in_mag -= 1  # eltűnt egy töltény, lövés nélkül
	_shortfall = -1
	a.force_extra_round = 0
	a.start_return()
	a.skip()
	_check(_shortfall == 1, "a hiányzó töltény jelzést ad")
	var sf: Array = Duty.incident_log.filter(func(e): return e.type == "ammo_shortfall")
	_check(sf.size() == 1 and sf[0].reportable, "a hiány jelentésköteles esemény a Duty-ban")


func _test_extra_round_reported() -> void:
	print("Eggyel több töltény, őszintén jelentve")
	_fresh(3)
	var a := _issue()
	a.skip()
	a.start_return()
	_check(a.extra_round, "a 3. éjen adatból jön a többlet-töltény")
	a.skip()
	_check(a.step == "resolve_extra", "az átugrás a döntésnél megáll")
	a.resolve_extra(true)
	a.skip()
	_check(a.step == "done" and Duty.can_close_shift() == false, "a bejegyzett anomália jelentést kér")
	for e in Duty.pending_reports():
		e.reported = true
		e.data["report_grade"] = "pontos"
	_check(Duty.can_close_shift(), "jelentés után lezárható")
	var insp := RpInspection.new()
	var qs := insp.begin(4, 0)
	_check(not qs.any(func(q): return q.kind == "extra_round"), "az ellenőr nem kérdez a jelentett anomáliára")
	for q in qs:
		insp.answer(q.index, "tagadas" if q.never_happened else "beismeres")
	var s := insp.finish()
	_check(Duty.meter("fegyelmi") == 0 and s.fegyelmi == 0, "őszintén jelentett anomália: nincs fegyelmi")
	_check(Duty.lies == 0, "a „nem történt meg” nem hazugság")


func _test_extra_round_concealed_admitted() -> void:
	print("Elhallgatott többlet, beismerve")
	var found := false
	for seed in range(1, 60):
		_fresh(3, seed)
		var a := _issue()
		a.skip()
		a.start_return()
		a.skip()
		a.resolve_extra(false)
		a.skip()
		var insp := RpInspection.new()
		var qs := insp.begin(4, 0)
		var idx := -1
		for q in qs:
			if q.kind == "extra_round":
				idx = q.index
		if idx < 0:
			continue
		found = true
		for q in qs:
			insp.answer(q.index, "tagadas" if q.never_happened else "beismeres")
		insp.finish()
		_check(Duty.meter("fegyelmi") == 0, "beismert anomália sem büntet")
		break
	_check(found, "az elhallgatott többletet egy seed mellett megtalálja")


func _test_triggers() -> void:
	print("Ellenőrzés időzítése")
	var fixed_ok := true
	var early_none := true
	var night5 := 0
	for seed in range(1, 200):
		for n in [4, 9, 13]:
			fixed_ok = fixed_ok and RpInspection.decide(n, seed, 0, 0, 0).inspect
		for n in [1, 2, 3]:
			early_none = early_none and not RpInspection.decide(n, seed, 10, 10, 10).inspect
		if RpInspection.decide(5, seed, 0, 0, 0).inspect:
			night5 += 1
	_check(fixed_ok, "a 4., 9., 13. reggel mindig jön")
	_check(early_none, "az 1–3. reggel soha")
	_check(night5 > 0 and night5 < 60, "más éjjel csak ritkán, seedből (%d/199)" % night5)
	var lo := 0
	var hi := 0
	for seed in range(1, 200):
		lo += int(RpInspection.decide(6, seed, 0, 0, 0).inspect)
		hi += int(RpInspection.decide(6, seed, 6, 5, 8).inspect)
	_check(hi > lo, "fegyelmi, figyelem és feszültség növeli az esélyt")
	var d := RpInspection.decide(9, 7, 0, 0, 0)
	_check(d.telex_omen and d == RpInspection.decide(9, 7, 0, 0, 0), "előjel és determinizmus")


func _lie_run(seed: int) -> Dictionary:
	_fresh(4, seed)
	var e := Duty.log_incident("alarm", {"sector": "II", "report_grade": "hamis"})
	e.reported = true
	var insp := RpInspection.new()
	var qs := insp.begin(4, 3)
	var r := {}
	for q in qs:
		if q.kind == "report_mismatch":
			r = insp.answer(q.index, "tagadas")
	return r


func _test_lie_determinism() -> void:
	print("Hazugság hihetősége")
	var r1 := _lie_run(42)
	var r2 := _lie_run(42)
	_check(not r1.is_empty() and r1.lie, "a tagadás hazugságként számít")
	_check(r1.believed == r2.believed and is_equal_approx(r1.p, r2.p), "ugyanaz a seed ugyanazt adja")
	var q := {"kind": "report_mismatch", "consistency": 1, "contradicting": 0}
	var base := RpInspection.believability(q, 0, 0, 0)
	_check(RpInspection.believability(q, 8, 0, 0) < base, "a feszültség rontja")
	_check(RpInspection.believability(q, 0, 2, 0) < base, "a korábbi lebukás rontja")
	_check(RpInspection.believability({"kind": "x", "consistency": 1, "contradicting": 1}, 0, 0, 0) < base, "ellentmondó bizonyíték rontja")
	_check(RpInspection.believability({"kind": "x", "consistency": -1}, 0, 0, 0) < RpInspection.believability({"kind": "x"}, 0, 0, 0), "a saját jelentésnek ellentmondó tagadás kevésbé hihető")
	var caught_seen := false
	var believed_seen := false
	for seed in range(1, 80):
		var r := _lie_run(seed)
		if r.caught:
			caught_seen = true
			_check(is_equal_approx(r.weight, 6.0), "lebukott hazugság: dupla súly (3 → 6)")
			_check(Duty.lies_caught == 1, "lebukás számlálva")
			break
	for seed in range(1, 80):
		var r := _lie_run(seed)
		if r.believed:
			believed_seen = true
			_check(r.weight == 0.0 and Duty.incident_log.any(func(e): return e.type == "lie_believed"), "elhitt hazugság: nincs súly, de tovább él")
			break
	_check(caught_seen and believed_seen, "mindkét kimenet előfordul")


func _test_withheld_and_hook() -> void:
	print("Következmények, fegyelmi horog")
	for seed in range(1, 80):
		_fresh(4, seed)
		var a := _issue()
		a.skip()
		Duty.ammo_in_mag -= 1
		a.force_extra_round = 0
		a.start_return()
		a.skip()
		var insp := RpInspection.new()
		var got := [0]
		insp.discipline_hook = func(w: int, _reasons: Array): got[0] = w
		var qs := insp.begin(4, 0)
		var caught := false
		for q in qs:
			var r := insp.answer(q.index, "tagadas")
			caught = caught or (q.kind == "ammo_shortfall" and r.caught)
		if not caught:
			continue
		var s := insp.finish()
		_check(s.weapon_withheld and RpInspection.weapon_withheld(5), "lebukott lőszer-hazugság: fegyverelvonás egy éjre")
		_check(got[0] == s.fegyelmi and got[0] > 0 and Duty.meter("fegyelmi") == 0, "a súly a fegyelmi horogra megy, nem közvetlenül")
		GameState.night = 5
		var b := _issue()
		_check(b.step == "done" and Duty.ammo_issued == 0, "elvonás alatt nincs kiadás")
		GameState.night = 6
		_check(not RpInspection.weapon_withheld(6), "csak egy éjszakára")
		return
	_check(false, "nem volt lebukott lőszer-hazugság")
