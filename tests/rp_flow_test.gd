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

	gs.set_rp_mode(false)
	_check(gs.nights.size() == 7, "R2-módban újra az R2 hét éjszakája")
	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)
