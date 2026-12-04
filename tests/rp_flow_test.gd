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

	gs.set_rp_mode(false)
	_check(gs.nights.size() == 7, "R2-módban újra az R2 hét éjszakája")
	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)
