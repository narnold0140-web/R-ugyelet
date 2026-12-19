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
	_check(r.go_to("ugyeleti_szoba") and r.current_id == "ugyeleti_szoba", "1. éjjel is kimehetsz: Kovács átveszi a pultot")
	r.go_to("fulke")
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
	var th := RpThought.new()
	add_child(th)
	Duty.tower_seen = {}
	b2._on_prop("tower")
	_check(r.current_id == "torony" and r.view is RpTower, "a 3. éjtől a riasztás a toronyba visz")
	_check(th.is_showing() and String(th._pending.get("text", "")) != "" and th._pending.context == "torony",
		"a toronyba lépve Szabó a panorámára gondol: %s" % th._pending.get("text", ""))
	th.queue_free()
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

	# Szabó belső monológja: a sáv a feszültséget követi, nincs ismétlés, Kovács a bizalom szerint,
	# csendben 20 mp után átkelőnként egyszer, belépéskor mindig más, a toronyban a változásra reagál
	var saved_pools := RpMonologue.pools().duplicate(true)
	RpMonologue._pools = {
		"idle.hivatal": [{"t": "nyugodt1", "band": "calm"}, {"t": "nyugodt2", "band": "calm"}, {"t": "fekete1", "band": "black"}],
		"kovacs": [{"t": "gyanakvo", "trust_max": 3}, {"t": "meleg", "trust_min": 7}],
		"enter.ugyeleti_szoba": [{"t": "be1"}, {"t": "be2"}],
		"idle.atkelo": [{"t": "sajat", "for": "x_atkelo"}, {"t": "altalanos"}],
		"tower.state.semleges": [{"t": "allapot"}],
		"tower.changed.bodone_new": [{"t": "bodone_uj"}],
		"tower.zoom.bodone": [{"t": "tavcso_bodone"}]}
	Duty.thoughts_seen = {}
	Duty.dread = 1
	var calm := [RpMonologue.pick("idle.hivatal"), RpMonologue.pick("idle.hivatal")]
	calm.sort()
	_check(calm == ["nyugodt1", "nyugodt2"], "alacsony feszültségnél a nyugodt sáv, ismétlés nélkül")
	_check(RpMonologue.pick("idle.hivatal") == "fekete1", "ha a sáv elfogyott, a szomszédos sávból")
	Duty.thoughts_seen = {}
	Duty.dread = 8
	_check(RpMonologue.pick("idle.hivatal") == "fekete1", "magas feszültségnél fekete humor")
	Duty.meters.kovacs_trust = 2
	_check(RpMonologue.pick("kovacs") == "gyanakvo", "Kovács alacsony bizalomnál: gyanakvó")
	Duty.meters.kovacs_trust = 8
	_check(RpMonologue.pick("kovacs") == "meleg", "Kovács magas bizalomnál: meleg")
	var e1 := RpMonologue.pick("enter.ugyeleti_szoba")
	var e2 := RpMonologue.pick("enter.ugyeleti_szoba")
	_check(e1 != e2 and RpMonologue.pick("enter.ugyeleti_szoba") != "", "belépéskor mindig más, elfogyva elölről")
	_check(RpMonologue.pick("idle.atkelo", {"ch_id": "x_atkelo"}) == "sajat" and RpMonologue.pick("idle.atkelo", {"ch_id": "y"}) == "altalanos",
		"az átkelőhöz kötött sor előbb, más átkelőnél nem jön")
	Duty.tower_seen = {}
	_check(RpMonologue.tower_enter(3, "semleges", []) == "allapot", "első toronyéj: a panoráma állapotára reagál")
	_check(RpMonologue.tower_enter(4, "semleges", ["bodone"]) == "bodone_uj", "a következő éjjel arra, ami változott")
	var said := {}
	_check(RpMonologue.tower_zoom(["bodone"], said) == "tavcso_bodone" and RpMonologue.tower_zoom(["bodone"], said) == "",
		"távcsővel egyszer reagál arra, amit lát")
	var bm := Booth.new()
	add_child(bm)
	bm.ch = {"id": "x_atkelo"}
	bm._last_input_ms = Time.get_ticks_msec() - 30000  # 30 mp óta nem nyúlt semmihez (is_idle valós időt néz)
	bm.subtitle.modulate.a = 0.0  # nincs látható felirat
	Duty.thoughts_seen = {}
	var t_early := bm.idle_thought(bm._last_input_ms + 10000)
	var t_ok := bm.idle_thought(bm._last_input_ms + 25000)
	_check(t_early == "" and t_ok != "" and bm.idle_thought(bm._last_input_ms + 60000) == "", "csendben 20 mp után, átkelőnként egyszer (%s)" % t_ok)
	bm.queue_free()
	var md := Duty.to_dict()
	Duty.from_dict(JSON.parse_string(JSON.stringify(md)))
	_check(Duty.thoughts_seen.size() > 0 and Duty.tower_seen.has("4"), "a monológ emléke mentés után megmarad")
	RpMonologue._pools = saved_pools
	Duty.dread = 0

	# Párbeszédek: feltételek, hangulat, egy fa végigfuttatása az első válaszokkal, egyszeriség
	Duty.meters.kovacs_trust = 2
	_check(not gs._cond_ok({"meter": "kovacs_trust", "min": 5}), "{meter}: alacsony bizalomnál nem teljesül")
	Duty.meters.kovacs_trust = 6
	_check(gs._cond_ok({"meter": "kovacs_trust", "min": 5}) and gs._cond_ok({"meter": "kovacs_trust", "max": 6}), "{meter}: min és max")
	Duty.canon = "hajnal"
	_check(gs._cond_ok({"canon": ["kod", "hajnal"]}) and not gs._cond_ok({"canon": ["anya"]}), "{canon}: a kánon-választás szerint")
	Duty.meters.kovacs_trust = 2
	_check(RpDialogue.mood_for({"who": "kovacs", "mood": "gyaszol"}) == "gyaszol" and RpDialogue.mood_for({"who": "kovacs"}) == "szaraz",
		"Kovács arca: a megadott hangulat, különben a bizalom (2 → száraz)")
	_check(ResourceLoader.exists(RpDialogue.portrait_path({"who": "kovacs", "mood": "nevet"})), "a hangulat szerinti portré létezik")
	_check(RpDialogue.trees_for(1, "shift_start") == ["kovacs_n1_bemutatkozas"], "1. éj elején Kovács bemutatkozik")
	gs.flags.erase("dlg_kovacs_n2_tea")
	var notes_before := Duty.notebook.size()
	var dl := RpDialogue.new()
	add_child(dl)
	var done := [false]
	dl.finished.connect(func(): done[0] = true)
	dl.run("kovacs_n2_tea")
	var asked := 0
	for i in 400:
		if done[0]:
			break
		if is_instance_valid(dl) and dl.is_asking():
			asked += 1
			dl.choose(0)
		elif is_instance_valid(dl):
			dl.tap()
		await get_tree().process_frame
	_check(done[0] and asked > 0 and gs.flags.get("dlg_kovacs_n2_tea", false) == true, "a tea-beszélgetés végigfut (%d választás)" % asked)
	_check(not RpDialogue.trees_for(2, "midnight").has("kovacs_n2_tea"), "egy beszélgetés csak egyszer fut")
	_check(RpDialogue._szabo_line("„Egyszer. Hetvennyolcban.”") == {"who": "szabo", "text": "Egyszer. Hetvennyolcban."}
		and RpDialogue._szabo_line("Kezet nyújtasz.").who == "narr", "Szabó mondata „Szabó” néven, a cselekvés narráció")
	print("       jegyzetek: %d → %d" % [notes_before, Duty.notebook.size()])

	gs.set_rp_mode(false)
	_check(gs.nights.size() == 7, "R2-módban újra az R2 hét éjszakája")
	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)
