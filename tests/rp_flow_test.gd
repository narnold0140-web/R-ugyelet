extends Node
## Rautópálya-mód bekötése: adatok, kánon szerinti hasonmás, elkülönítés → jelentésköteles esemény,
## a szolgálat csak beadott jelentéssel zárható le.

var failed := 0


func _check(ok: bool, what: String) -> void:
	print(("  OK   " if ok else "  HIBA ") + what)
	if not ok:
		failed += 1


func _ready() -> void:
	var gs = GameState
	gs.set_rp_mode(true)
	gs.reset()
	_check(gs.nights.size() == 4, "az I. felvonás 4 éjszakája töltődik be")
	_check(gs.date_prefix.begins_with("1986"), "1986 a dátum")
	_check(gs.night_data().rules.size() <= 5, "a szabálylapon legfeljebb 5 szabály áll")
	_check(not gs.endings.is_empty(), "a kánon-választáshoz megvannak az R2-befejezések")

	var kardos: Dictionary = gs.characters.get("kardos_ilona_86", {})
	_check(not kardos.is_empty(), "Kardos Ilona megvan")
	Duty.canon = "hajnal"
	_check(gs.is_hasonmas(kardos) == true, "„hajnal” kánonban Kardos hasonmás")
	_check(gs.visitor_view(kardos).documents == kardos.documents_if_hasonmas, "hasonmásként a hasonmás-iratait hozza")
	Duty.canon = "kod"
	_check(gs.is_hasonmas(kardos) == false, "„kod” kánonban Kardos ember")

	var first: Dictionary = gs.current_visitor()
	_check(Duty.can_close_shift(), "elkülönítés előtt lezárható a szolgálat")
	gs.decide(first, gs.Decision.ISOLATE)
	var pend: Array = Duty.pending_reports()
	_check(pend.size() == 1 and pend[0].type == "isolate", "az elkülönítésből jelentésköteles esemény lesz")
	_check(not Duty.can_close_shift(), "beadott jelentés nélkül nem zárható le")
	ReportForm.submit_incident(pend[0], {"esemeny": "atkelo_elkulonitve", "intezkedes": "fogdaba",
		"erintett": first.id})
	_check(Duty.pending_reports().is_empty(), "a beadott jelentés lekerül a tálcáról")

	# 2. éj: fegyverkiadás a szolgálat elején, visszavétel nélkül nem zárható
	gs.night = 2
	_check(RpArmory.available(2) and not RpArmory.available(1), "a fegyverszoba a 2. éjtől nyílik")
	var a := RpArmory.new()
	add_child(a)
	a.visible = false
	a.start_issue()
	a.skip()
	_check(RpArmory.return_required(), "kiadás után visszavétel kell")
	a.force_extra_round = 0
	a.start_return()
	a.skip()
	_check(not RpArmory.return_required() and Duty.ammo_accounted(), "visszavétel után a könyv rendben")

	# 3. éj: a torony festett panorámával, a riasztás jelentésköteles
	gs.night = 3
	var locs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LocationRouter.DATA_PATH)).locations
	var t := RpTower.new()
	t.setup("torony", locs.torony, {"night": 3, "kod": 0, "alarm": {"sector": "II", "source": "jelzopult"}, "camera": true})
	add_child(t)
	_check(t._painted, "a torony a festett panorámát tölti be")
	t.decide_alarm(false)
	_check(Duty.pending_reports().any(func(e): return e.type == "alarm"), "az elbírált riasztásról jelentés kell")
	t.queue_free()

	# 4. éj reggel: fix szemle, a felület végigvihető
	gs.night = 4
	_check(RpInspection.should_inspect_now().inspect, "a 4. reggel ellenőrzés jön")
	var iv := RpInspectionView.new()
	add_child(iv)
	var got := []
	iv.done.connect(func(s): got.append(s))
	iv.start()
	for i in iv._qs.size():
		iv._answer("tagadas", "")
	for b in iv._box.get_children():
		if b is Button and not b.is_queued_for_deletion():
			b.pressed.emit()
	_check(got.size() == 1 and RpInspection.last_inspection_night() == 4, "a szemle lezárul és naplózódik")
	iv.queue_free()

	# Tárgyakkal kezelt fülke: nincs gombsor, a tárgyak a rejtett gombok állapotát követik
	var bo := Booth.new()
	add_child(bo)
	_check(not bo.tools_box.visible and not bo._hud.visible and not bo.sub_bg.visible, "rp: nincs gombsor és szövegdoboz")
	_check(bo.env.prop_rects.has("documents") and bo.env.prop_rects.has("stamp"), "a festett tárgyak kattinthatók")
	bo._set_inspect_enabled(false)
	_check(not bo.prop_enabled("stamp") and not bo.prop_enabled("documents"), "átkelő nélkül a pecsét és a fiók nem él")
	bo._set_inspect_enabled(true)
	bo._on_prop("stamp")
	_check(bo.stamps_box.visible, "a pecsétre koppintva nyílik a pecsét-legyező")
	bo._set_inspect_enabled(false)
	_check(not bo.stamps_box.visible, "a legyező bezárul, ha nincs mit dönteni")
	bo.queue_free()

	# Ajtós navigáció: a fülke a router helyisége; 1. éjjel nem hagyható el, 2. éjtől Kovács átveszi
	var r := LocationRouter.new()
	add_child(r)
	r.instant_transitions = true
	var b2 := Booth.new()
	b2.attach_router(r)
	gs.night = 1
	r.start_night(1, "fulke")
	r.set_phase(LocationRouter.Phase.FULKE)
	_check(b2.visible and r.current_id == "fulke", "a szolgálat a fülkében indul")
	_check(not r.go_to("ugyeleti_szoba"), "1. éjjel a fülke nem hagyható el (nincs, aki átvegye)")
	gs.night = 2
	r.start_night(2, "fulke")
	r.set_phase(LocationRouter.Phase.FULKE)
	var took := [false]
	r.kovacs_takeover.connect(func(_to): took[0] = true)
	b2._on_prop("ugyelet")
	_check(r.current_id == "ugyeleti_szoba" and took[0] and not b2.visible, "2. éjjel átmész, Kovács a pultnál")
	var drs: Array = r.view.get_children().filter(func(c): return c is DutyRoom)
	_check(drs.size() == 1 and drs[0].browse and not drs[0]._close_btn.visible, "éjszaka közben jelenteni lehet, lezárni nem")
	r.go_to("fulke")
	_check(r.current_id == "fulke" and b2.visible and not r.kovacs_at_desk, "visszaérve a pult újra a tiéd")
	gs.night = 3
	r.start_night(3, "fulke")
	r.set_gate("torony_hivas", true, {"sector": "II", "source": "jelzopult"})
	r.set_phase(LocationRouter.Phase.FULKE)
	b2._on_prop("tower")
	_check(r.current_id == "torony" and r.view is RpTower, "a 3. éjtől a riasztás a toronyba visz")
	(r.view as RpTower).decide_alarm(true)
	_check(not r.gates.has("torony_hivas"), "az elbírált riasztás után a kapu bezárul")
	r.queue_free()

	# Röszke-bélyegző: a dátum éjszakánként a játék naptárából (bal: nap, jobb: római hónap, alatta év)
	var days := []
	for n in [1, 2, 3, 4]:
		gs.night = n
		var dp := RpStampArt.date_parts()
		var lb := RpStampArt.labels("let_in", dp)
		days.append("%s %s %s" % [lb.day, lb.month, lb.year])
		_check(gs.date_string().ends_with("%s." % lb.day), "%d. éj: a pecsét napja = a naptár napja (%s)" % [n, lb.day])
	_check(days == ["10 II. 1986", "11 II. 1986", "12 II. 1986", "13 II. 1986"], "a pecsét dátuma éjszakánként változik: %s" % [days])
	_check(RpStampArt.roman(3) == "III." and RpStampArt.labels("iktatva", {"day": 1, "month": 3, "year": 1986}).full_date == "1986. III. 1.",
		"márciusban III. hónap, az iktatón a teljes dátum")
	_check(RpStampArt.labels("return", RpStampArt.date_parts()).word == "VISSZAIRÁNYÍTVA", "a döntés szava a szalagon")

	# Szabó keze: pislogás → közelkép → a pecsét az átkelési lapra; a lap a Duty.crossings-ba kerül
	gs.night = 2
	Duty.crossings = []
	var hands := RpHands.new()
	add_child(hands)
	var who: Dictionary = gs.visitor_view(gs.characters.values()[0])
	var t0 := Time.get_ticks_msec()
	var entry: Dictionary = await hands.stamp(who, "return", "B", "23:40")
	_check(Duty.crossings.size() == 1 and Duty.crossings[0] == entry and hands._sheet.stamped, "a pecsét a lapra kerül, a lap a tálcán")
	_check(entry.date.day == 11 and entry.reason == "B" and entry.name == String(who.name), "a lapon a 2. éj dátuma és az átkelő adatai")
	_check(not hands._stage.visible and not hands.busy, "pislogás vissza: újra a fülke látszik")
	var full_ms := Time.get_ticks_msec() - t0
	var skip_t := Time.get_ticks_msec()
	hands.stamp(who, "let_in", "", "23:50")
	await get_tree().process_frame
	var click := InputEventMouseButton.new()
	click.pressed = true
	hands._gui_input(click)
	if hands.busy:
		await hands.finished
	var skip_ms := Time.get_ticks_msec() - skip_t
	_check(skip_ms < full_ms / 2 and Duty.crossings.size() == 2, "koppintásra a cselekvés a végére ugrik (%d ms vs %d ms)" % [skip_ms, full_ms])
	_check(hands._pile.get_child_count() == 1 and hands._sheet.position.distance_to(RpHands._pile_slot(2).pos - RpCrossingSheet.SHEET * 0.5) < 1.0,
		"a lap a kupacra kerül, alatta az éjszaka előző lapja")
	_check(hands._left_nudge == 0.0 and hands._lift == 60.0 and hands._grip_at == RpHands.OFF, "a bal kéz visszaáll, a jobb kéz kiment")
	var saved := Duty.to_dict()
	Duty.crossings = []
	Duty.from_dict(JSON.parse_string(JSON.stringify(saved)))
	_check(Duty.crossings.size() == 2 and int(Duty.crossings[0].date.day) == 11 and Duty.crossings[1].kind == "let_in",
		"a lapok mentés és visszatöltés után megmaradnak")
	gs.night = 4
	var old := RpCrossingSheet.new()
	add_child(old)
	old.setup(Duty.crossings[0])
	_check(RpStampArt.labels(old.entry.kind, old.entry.date).day == "11", "a 2. éji lap a 4. éjjel is a saját dátumát mutatja")
	old.queue_free()
	hands.queue_free()
	gs.night = 2
	var bt := Booth.new()
	add_child(bt)
	bt._on_prop("sheets")
	var trays: Array = bt.get_children().filter(func(c): return c is RpSheetTray)
	_check(trays.size() == 1 and trays[0]._list.size() == 2 and trays[0]._sheet.entry == Duty.crossings[1],
		"a tálcán az éjszaka lapjai, a legutóbbi elöl")
	trays[0]._turn(-1)
	_check(trays[0]._sheet.entry == Duty.crossings[0] and not trays[0]._prev.visible, "a tálcán lapozni lehet")
	gs.night = 3
	var t3 := RpSheetTray.new()
	t3.night = 3
	add_child(t3)
	_check(t3._list.is_empty() and t3._count.text != "", "új éjjel üres a tálca")
	t3.queue_free()
	bt.queue_free()

	gs.set_rp_mode(false)
	_check(gs.nights.size() == 7, "R2-módban újra az R2 hét éjszakája")
	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)
