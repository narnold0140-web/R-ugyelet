extends Node
## A Rautópálya alapállapotának (Duty) önellenőrzése: mérők, eseménynapló, lőszer-elszámolás,
## szolgálat-lezárás és a mentés v2 → v3 migrációja.

var failed := 0


func _check(ok: bool, what: String) -> void:
	print(("  OK   " if ok else "  HIBA ") + what)
	if not ok:
		failed += 1


func _ready() -> void:
	GameState.reset()
	Duty.add_meter("kod", 99)
	_check(Duty.meter("kod") == Duty.METER_MAX, "a mérő nem lép túl a maximumon")
	Duty.add_meter("osztaly", -5)
	_check(Duty.meter("osztaly") == 0, "a mérő nem megy nulla alá")

	_check(Duty.can_close_shift(), "üres éjszaka lezárható")
	var e := Duty.log_incident("alarm", {"sector": "II"})
	_check(not Duty.can_close_shift(), "be nem adott jelentéssel nem zárható le")
	e.reported = true
	_check(Duty.can_close_shift(), "beadott jelentés után lezárható")

	Duty.issue_weapon()
	_check(Duty.ammo_accounted(), "kiadás után a lőszer el van számolva")
	Duty.log_incident("shot", {}, false)
	_check(not Duty.ammo_accounted(), "lövés után a tár és a könyv eltér, amíg a tár nem csökken")
	Duty.ammo_in_mag -= 1
	_check(Duty.ammo_accounted(), "a lövéssel csökkentett tár egyezik")

	# Mentés v3 körbe: ki és vissza ugyanaz.
	Duty.canon = "hajnal"
	Duty.note("Teszt-jegyzet")
	var snap := JSON.stringify(Duty.to_dict())
	Duty.from_dict(JSON.parse_string(snap))
	_check(JSON.stringify(Duty.to_dict()) == snap, "a Duty-állapot mentés után változatlan")

	# Régi (R2, v2) mentés migrációja.
	var old := {"v": 2, "night": 3}
	var m: Dictionary = GameState._migrate(old)
	_check(int(m.v) == GameState.SAVE_VERSION and m.has("duty"), "v2 mentés v3-ra alakul, kap duty mezőt")

	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)
