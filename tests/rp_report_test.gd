extends Node
## Ügyeleti jelentés és fegyelmi skála: mezőnkénti értékelés (pontos / hiányos / hamis),
## a nem tudott tények soha nem büntetnek, önbevallás felezés, elévülés, ÁTVÉVE csak mintázatra,
## valamint az űrlap és az ügyeleti szoba működése a Duty-val.

var failed := 0


func _check(ok: bool, what: String) -> void:
	print(("  OK   " if ok else "  HIBA ") + what)
	if not ok:
		failed += 1


func _anomaly() -> Dictionary:
	return {"night": 1, "type": "anomaly", "reportable": true, "reported": false, "data": {
		"known": {"idopont": "23:40", "szektor": "holtag", "esemeny": "nyomok_vizbol", "intezkedes": "fenykep"}}}


func _ready() -> void:
	GameState.reset()
	Duty.reset()
	_test_options()
	_test_evaluation()
	_test_procedures()
	_test_submit_and_ui()
	_test_interop()
	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)


func _test_options() -> void:
	var s := ReportForm.schema()
	var inc := _anomaly()
	for f in ReportForm.field_ids(s, "anomaly"):
		var ids: Array = ReportForm.build_options(s, inc, f).map(func(o): return o.id)
		_check(ids.back() == "nem_eszleltem", "%s: a „nem észleltem” mindig ott van" % f)
		for k in ReportForm._known_values(inc, f):
			_check(k in ids, "%s: a tudott érték (%s) választható" % [f, k])
		_check(ids.size() >= 3, "%s: van hihető alternatíva" % f)
	var again: Array = ReportForm.build_options(s, inc, "idopont").map(func(o): return o.id)
	var first: Array = ReportForm.build_options(s, inc, "idopont").map(func(o): return o.id)
	_check(again == first, "az opciók sorrendje determinisztikus")
	var note: Array = ReportForm.build_options(s, inc, "megjegyzes").map(func(o): return o.id)
	_check(not "onbevallas" in note, "önbevallás csak saját mulasztásnál látszik")
	for t in s.types:
		_check(ReportForm.field_ids(s, t).size() >= 4, "a(z) %s típusnak vannak mezői" % t)


func _test_evaluation() -> void:
	var s := ReportForm.schema()
	var inc := _anomaly()
	var truth := {"idopont": "23:40", "szektor": "holtag", "esemeny": "nyomok_vizbol",
		"erintett": "nem_eszleltem", "intezkedes": "fenykep", "megjegyzes": "nincs"}
	var r := ReportForm.evaluate(s, inc, truth)
	_check(r.counts.hamis == 0 and r.counts.hianyos == 0, "őszinte jelentés: nincs hiányos/hamis")
	_check(r.fields.esemeny == "pontos" and r.outcome == "truth", "az anomália őszinte leírása mindig pontos")
	_check(r.fields.erintett == "pontos", "nem tudott tényre „nem észleltem”: pontos")
	_check(r.deltas.get("osztaly", 0) == 1 and not r.deltas.has("kod"), "igaz anomália-jelentés: Osztály-figyelem nő")

	var hidden := truth.duplicate()
	hidden.esemeny = "nem_eszleltem"
	r = ReportForm.evaluate(s, inc, hidden)
	_check(r.fields.esemeny == "hianyos" and r.lies == 0, "tudott tény kihagyása: hiányos, nem hazugság")
	_check(r.outcome == "conceal" and r.deltas.get("kod", 0) == 1, "elhallgatott anomália: a Köd nő")

	var lie := truth.duplicate()
	lie.esemeny = "fenyjelenseg"
	lie.szektor = "II"
	r = ReportForm.evaluate(s, inc, lie)
	_check(r.fields.esemeny == "hamis" and r.fields.szektor == "hamis" and r.lies == 2, "mást írni, mint amit tudott: hamis")

	var guess := truth.duplicate()
	guess.erintett = "fokos_2511"
	r = ReportForm.evaluate(s, inc, guess)
	_check(r.fields.erintett == "nem_ertekelt" and r.lies == 0, "amit nem tudhatott, azt nem kérik számon")
	r = ReportForm.evaluate(s, inc, {})
	_check(r.lies == 0, "üres jelentés sem hazugság")

	var claim := truth.duplicate()
	claim.megjegyzes = "parancs_utkozes"
	r = ReportForm.evaluate(s, inc, claim)
	_check(r.fields.megjegyzes == "hamis", "nem létező parancsütközésre hivatkozni: hamis")
	inc.data.conflicting_order = true
	r = ReportForm.evaluate(s, inc, claim)
	_check(r.fields.megjegyzes != "hamis" and "conflicting_order" in r.mitigations, "valós parancsütközés: enyhítő körülmény")

	var multi := {"night": 1, "type": "patrol", "data": {"known": {"erintett": ["fokos_2511", "ismeretlen_szemely"]}}}
	r = ReportForm.evaluate(s, multi, {"erintett": "ismeretlen_szemely"})
	_check(r.fields.erintett == "pontos", "több tudott érték közül bármelyik pontos")

	var sab := {"night": 1, "type": "sabotage", "data": {"known": {"esemeny": "telexvonal", "erintett": "sajat"}}}
	r = ReportForm.evaluate(s, sab, {"esemeny": "telexvonal", "erintett": "ismeretlen_tettes"})
	_check(r.outcome == "lie" and not r.self_reported and r.hidden_fault.id == "szabotazs", "eltagadott szabotázs: rejtett mulasztás")
	r = ReportForm.evaluate(s, sab, {"esemeny": "telexvonal", "erintett": "sajat"})
	_check(r.self_reported and r.hidden_fault.is_empty(), "bevallott szabotázs: önbevallás")


func _test_procedures() -> void:
	var p := Procedures.rules()
	_check(Procedures.weigh(p, "kozepes") == 2.0, "közepes súly: 2")
	_check(Procedures.weigh(p, "kozepes", {"self_reported": true}) == 1.0, "önbevallás felezi a súlyt")
	_check(Procedures.weigh(p, "kis", {"self_reported": true}) == 0.0, "kis hiba önbevallva megszűnik")
	_check(Procedures.weigh(p, "sulyos", {"mitigations": ["conflicting_order"]}) == 0.0, "indokolt parancsütközés nem hiba")
	_check(Procedures.weigh(p, "sulyos", {"caught": true}) > Procedures.weigh(p, "kozepes"), "lebukott hazugság többet nyom, mint a hiba")

	var st := Procedures.new_state()
	Procedures.apply_violation(st, p, "el_nem_szamolt_tolteny")
	Procedures.apply_violation(st, p, "rossz_pecset")
	var ev := Procedures.evaluate_night(st, p, 0)
	_check(ev.level == "irasbeli" and not ev.game_over, "3 pont: írásbeli megrovás")
	var keys: Array = ev.entries.map(func(e): return e.key)
	_check("eval.violation" in keys and "eval.level" in keys, "a reggeli értékelés megnevezi a vétséget és a fokozatot")
	_check(Procedures.render(ev.entries).size() == ev.entries.size(), "minden kulcs szöveggé alakul")
	ev = Procedures.evaluate_night(st, p, 0)
	_check(ev.level == "irasbeli", "1 hibátlan éjszaka még nem évül el")
	ev = Procedures.evaluate_night(st, p, 0)
	_check(ev.level == "szobeli" and float(st.points) == 1.0, "2 hibátlan éjszaka után egy fokozat visszalépés")
	_check("eval.decay" in ev.entries.map(func(e): return e.key), "az elévülést az értékelés jelzi")

	# ÁTVÉVE csak ismétlődő, lebukott hamis jelentésekre, és sosem egy hibáért.
	var g := Procedures.new_state()
	Procedures.apply_violation(g, p, "hamis_jelentes", "", {"caught": true})
	ev = Procedures.evaluate_night(g, p, 1)
	_check(not ev.game_over, "egy lebukott hazugság nem game over")
	for i in 3:
		Procedures.apply_violation(g, p, "szabotazs")
	ev = Procedures.evaluate_night(g, p, 1)
	_check(ev.level == "felfuggesztes" and not ev.game_over, "sok vétség sem ÁTVÉVE hazugság-mintázat nélkül")
	Procedures.apply_violation(g, p, "hamis_jelentes", "", {"caught": true})
	ev = Procedures.evaluate_night(g, p, 3)
	_check(ev.game_over and ev.level == "atveve", "ismétlődő lebukott hamis jelentés: ÁTVÉVE")


func _test_interop() -> void:
	Duty.reset()
	Duty.remove_meta("discipline")
	var s := ReportForm.schema()
	var extra := Duty.log_incident("anomaly", {"kind": "extra_round",
		"known": {"esemeny": "tobblet_tolteny", "loszer": "+1"}})
	_check("loszer" in ReportForm.incident_fields(s, extra), "lőszer-többlet: van lőszer mező")
	var ids: Array = ReportForm.build_options(s, extra, "esemeny").map(func(o): return o.id)
	_check("tobblet_tolteny" in ids and "eltero_gyartasi_jel" in ids, "lőszer-többlet: saját opciók")
	var r := ReportForm.submit_incident(extra, {"esemeny": "tobblet_tolteny", "loszer": "+1",
		"idopont": "nem_eszleltem", "intezkedes": "nem_eszleltem", "megjegyzes": "nincs"})
	_check(extra.data.report_grade == "pontos" and r.own_fault.is_empty() and Duty.meter("fegyelmi") == 0,
		"az őszintén jelentett lőszer-többlet pontos, és nem fegyelmi")
	var short := {"night": 1, "type": "ammo_shortfall", "data": {"known": {"esemeny": "tolteny_hianyzik", "loszer": "1"}}}
	r = ReportForm.evaluate(s, short, {"esemeny": "tolteny_hianyzik", "loszer": "1", "megjegyzes": "onbevallas"})
	_check(r.grade == "pontos" and r.self_reported and r.own_fault.id == "el_nem_szamolt_tolteny", "lőszerhiány: önbevallható")
	var hook: Callable = Procedures.hook()
	hook.call(2, ["el_nem_szamolt_tolteny"])
	_check(Duty.meter("fegyelmi") == 2, "discipline_hook(weight, reasons) a skálára ír")
	hook.call(4, ["hamis_jelentes"])
	_check(float(Procedures.duty_state().points) == 10.0, "a hookon át lebukott hazugság kétszeres súlyú")
	Duty.lies_caught = 1
	var ev := Procedures.close_night()
	_check(not ev.game_over and ev.level == "felfuggesztes", "egy lebukott hazugság a hookon át sem ÁTVÉVE")
	Duty.remove_meta("discipline")


func _test_submit_and_ui() -> void:
	Duty.reset()
	var inc := Duty.log_incident("alarm", {"known": {"idopont": "23:40", "szektor": "II", "esemeny": "jelzo_riasztas",
		"intezkedes": "fokos_kikuldve"}, "own_fault": {"id": "rossz_pecset", "weight": "kozepes"}})
	var room := DutyRoom.new()
	add_child(room)
	_check(room._close_btn.disabled, "lezárás tiltva, amíg van beadandó")
	_check(DutyRoom.missing_items().size() == 1, "a hiánylista megnevezi a be nem adott jelentést")
	room.open_report(inc)
	var form := room.form
	_check(form.visible, "az űrlap megnyílik")
	form.sign()
	_check(not form.signed, "hiányos űrlap nem írható alá")
	for f in form._pickers:
		form.select(f, "nem_eszleltem")
	form.select("idopont", "23:40")
	form.select("szektor", "II")
	form.select("esemeny", "jelzo_riasztas")
	form.select("intezkedes", "nyugtazva")
	form.select("megjegyzes", "onbevallas")
	_check(form.is_complete(), "minden mező kitöltve")
	form.sign()
	_check(form.signed and not form.select("szektor", "I"), "aláírás után nem módosítható")
	form.stamp()
	_check(inc.reported and inc.has("report"), "iktatás után az esemény beadott")
	_check(inc.data.get("report_grade") == "hamis", "a legrosszabb mező minősítése az incident.data.report_grade-be kerül")
	_check(Duty.lies == 1, "a hamis intézkedés-mező növeli a rejtett hazugság-számlálót")
	_check(form.result.self_reported and float(form.result.violation.points) == 1.0, "önbevallott közepes mulasztás: fél súly")
	_check(Duty.meter("fegyelmi") == 1, "a fegyelmi mérő követi a pontokat")
	_check(Duty.can_close_shift() and not room._close_btn.disabled, "minden beadva: lezárható")
	var got := []
	room.shift_closed.connect(func(e): got.append(e))
	room.close_shift()
	_check(got.size() == 1 and not got[0].game_over, "lezárás: reggeli értékelés jön")
	room.free()
