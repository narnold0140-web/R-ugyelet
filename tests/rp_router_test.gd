extends Node
## A helyszín-router (4. ágens) önellenőrzése: szakaszok, feloldás, Kovács átvétele,
## eseményvezérelt óra, torony (Köd-állapot, Bodóné, riasztás-döntés), horgonyok 3 képarányon.

var failed := 0
var takeovers: Array = []
var handbacks: Array = []
var refused: Array = []


func _check(ok: bool, what: String) -> void:
	print(("  OK   " if ok else "  HIBA ") + what)
	if not ok:
		failed += 1


func _ready() -> void:
	_run.call_deferred()


func _new_router() -> LocationRouter:
	var r := LocationRouter.new()
	add_child(r)
	r.instant_transitions = true
	r.set_unlock_table(r.data.unlock_fallback)
	r.kovacs_takeover.connect(func(d): takeovers.append(d))
	r.kovacs_handback.connect(func(f): handbacks.append(f))
	r.door_refused.connect(func(id, why): refused.append([id, why]))
	return r


func _run() -> void:
	GameState.reset()
	Duty.reset()
	_test_data()
	_test_night1()
	_test_night2_takeover()
	_test_clock()
	_test_tower()
	_test_anchors()
	await _test_transition()
	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)


func _test_data() -> void:
	var r := LocationRouter.new()
	r.load_data()
	for id in ["fulke", "ugyeleti_szoba", "fegyverszoba", "torony", "r2_ugyelet", "fogda"]:
		_check(r.locations.has(id), "locations.json: van '%s'" % id)
	for id in r.locations:
		var loc: Dictionary = r.locations[id]
		var n: int = loc.get("layers", []).size()
		_check(n >= 2 and n <= 5, "%s: 2–5 réteg (%d)" % [id, n])
		for d in loc.get("doors", []):
			_check(r.locations.has(String(d.to)), "%s: az ajtó (%s) létező helyre vezet" % [id, d.id])
	# a feloldási tábla (nights.json nélkül a fallback): a torony a 3. éjtől
	_check(not r.unlocked_tokens(2).has("torony") and r.unlocked_tokens(3).has("torony"), "a torony a 3. éjjel oldódik fel")
	_check(r.unlocked_tokens(9).has("fogda") and not r.unlocked_tokens(8).has("fogda"), "a fogda a 9. éjjel oldódik fel")
	r.free()


func _test_night1() -> void:
	var r := _new_router()
	takeovers.clear()
	r.start_night(1)
	_check(r.phase == LocationRouter.Phase.SZOLGALATATVETEL, "1. éj: szolgálatátvétellel indul")
	_check(r.current_id == "ugyeleti_szoba", "a szolgálatátvétel az ügyeleti szobában kezdődik")
	_check(r.clock_text() == "19:00", "az óra 19:00")
	_check(not r.go_to("fegyverszoba"), "1. éjjel a fegyverszoba zárva")
	_check(not refused.is_empty() and refused[-1][0] == "fegyverszoba", "a zárt ajtó door_refused jelet ad")
	_check(r.door_buttons().filter(func(b): return b.get_meta("door").to == "r2_ugyelet").is_empty(),
		"a még fel nem oldott R2 ügyelet ajtaja nem látszik")
	_check(r.go_to("fulke"), "a fülkébe át lehet menni")
	_check(takeovers.is_empty(), "szolgálatátvételkor nincs átvétel")
	r.set_phase(LocationRouter.Phase.FULKE)
	_check(r.clock_text() == "19:30", "a fülke-szakasz 19:30-at mutat")
	_check(r.go_to("ugyeleti_szoba") and not takeovers.is_empty(), "1. éjjel is kimehetsz: Kovács átveszi a pultot")
	_check(r.go_to("fulke"), "vissza a fülkébe")
	_check(not r.go_to("torony"), "1. éjjel a torony zárva")
	r.set_phase(LocationRouter.Phase.SZOLGALATATVETEL)
	_check(r.phase == LocationRouter.Phase.FULKE, "a szakasz nem léphet vissza")
	# fülke-szakasz kezdete máshol, Kovács nélkül (ha egy éjszakán nincs): a játékos a fülkébe kerül
	takeovers.clear()
	r.set_unlock_table({1: ["fulke", "ugyeleti_szoba", "jelentes"]})
	_check(not r.go_to("ugyeleti_szoba") or r.current_id != "fulke", "Kovács nélkül a fülke nem hagyható el")
	r.start_night(1)
	r.set_phase(LocationRouter.Phase.FULKE)
	_check(r.current_id == "fulke" and takeovers.is_empty(), "Kovács nélkül a fülke-szakasz a fülkében kezdődik")
	r.queue_free()


func _test_night2_takeover() -> void:
	var r := _new_router()
	takeovers.clear()
	handbacks.clear()
	r.start_night(2)
	r.go_to("fegyverszoba")
	_check(r.current_id == "fegyverszoba", "2. éjjel a fegyverszoba nyitva (szolgálatátvétel)")
	r.go_to("ugyeleti_szoba")
	r.go_to("fulke")
	r.set_phase(LocationRouter.Phase.FULKE)
	r.booth_lock_reason = "Előbb végezz az utassal."
	_check(not r.go_to("ugyeleti_szoba") and takeovers.is_empty(), "a fő ágens zárja: utas közben nem lehet felállni")
	r.booth_lock_reason = ""
	_check(r.go_to("ugyeleti_szoba"), "Kováccsal a fülke elhagyható")
	_check(takeovers == ["ugyeleti_szoba"], "a fülke elhagyásakor kovacs_takeover jel megy (cél: ügyeleti szoba)")
	_check(r.kovacs_at_desk, "Kovács a pultnál")
	_check(r.go_to("fegyverszoba"), "fülke-szakaszban a fegyverszoba is látogatható (nézelődni)")
	r.go_to("ugyeleti_szoba")
	r.set_phase(LocationRouter.Phase.NYOMOZAS)
	_check(r.go_to("fegyverszoba"), "nyomozás közben a fegyverszoba nyitva")
	_check(takeovers.size() == 1, "helyiségről helyiségre nincs újabb átvétel")
	r.go_to("ugyeleti_szoba")
	r.go_to("fulke")
	_check(handbacks == ["ugyeleti_szoba"] and not r.kovacs_at_desk, "visszaérve kovacs_handback jel, Kovács átadja a pultot")
	# a szolgálat lezárása, miközben Kovács a pultnál van
	r.go_to("ugyeleti_szoba")
	r.set_phase(LocationRouter.Phase.LEZARAS)
	_check(handbacks.size() == 2 and not r.kovacs_at_desk, "lezáráskor a pult bezár: Kovács átvétele véget ér")
	_check(r.clock_text() == "05:00", "lezárás: 05:00")
	var n_take := takeovers.size()
	_check(r.go_to("fulke") and r.go_to("ugyeleti_szoba"), "lezáráskor szabad a mozgás")
	_check(takeovers.size() == n_take, "lezáráskor a fülke elhagyása nem átvétel")
	r.set_phase(LocationRouter.Phase.REGGEL)
	_check(r.clock_text() == "06:00", "reggel: 06:00")
	_check(not r.go_to("fulke") and r.door_buttons().is_empty(), "reggel nincs navigáció")
	# fülke-szakasz kezdete a fülkén kívül, Kováccsal: ő ül a pultnál
	takeovers.clear()
	r.start_night(2)
	r.set_phase(LocationRouter.Phase.FULKE)
	_check(takeovers == ["ugyeleti_szoba"] and r.current_id == "ugyeleti_szoba", "a fülke-szakasz kezdetén távol: Kovács veszi át")
	r.queue_free()


func _test_clock() -> void:
	var r := _new_router()
	r.start_night(2)
	r.set_phase(LocationRouter.Phase.FULKE)
	var t0 := r.clock_minutes
	r.advance_clock("atkelo")
	_check(r.clock_minutes == t0 + 20, "ismeretlen esemény: 20 perces lépés")
	r.advance_clock("tea")
	_check(r.clock_text() == "00:00", "a tea éjfélkor van")
	r.advance_clock("szolgalatatvetel")
	_check(r.clock_text() == "00:00", "az óra nem megy vissza")
	for i in 40:
		r.advance_clock("atkelo")
	_check(r.clock_text() == "04:40", "szolgálat közben az óra nem lépi át a 04:40-et")
	_check(r.clock_label.text == "04:40", "a falióra felirata követi")
	_check(LocationRouter.parse_clock("05:00") == 600, "parse_clock: 05:00 = 600 perc")
	r.queue_free()


func _test_tower() -> void:
	var r := _new_router()
	var tw: Dictionary = r.locations.torony.tower
	_check(RpTower.state_for_kod(2, tw.kod_states) == "deeszkalacio", "alacsony Köd: deeszkaláció")
	_check(RpTower.state_for_kod(4, tw.kod_states) == "semleges", "közepes Köd: semleges")
	_check(RpTower.state_for_kod(8, tw.kod_states) == "eszkalacio", "magas Köd: eszkaláció")
	_check(RpTower.panorama_for_night(tw, 9).title == tw.panoramas.default.title, "megíratlan éj: alap panoráma")
	var b3 := RpTower.bodone_for_night(tw, 3)
	var b4 := RpTower.bodone_for_night(tw, 4)
	_check(float(b4.scale) > float(b3.scale), "Bodóné éjről éjre közelebb áll")
	_check(RpTower.bodone_for_night(tw, 6) == b4 and RpTower.bodone_for_night(tw, 2).is_empty(), "Bodóné helye: a legutóbbi éjé")

	GameState.reset()
	GameState.night = 3
	Duty.reset()
	Duty.add_meter("kod", 6)
	r.start_night(3, "fulke")
	r.set_phase(LocationRouter.Phase.FULKE)
	_check(not r.go_to("torony"), "riasztás nélkül a torony zárva")
	r.set_gate("torony_hivas", true, {"sector": "II", "source": "jelzopult"})
	_check(r.go_to("torony"), "riasztásra fel lehet menni a toronyba")
	var t := r.view as RpTower
	_check(t != null, "a torony nézete RpTower")
	_check(t.state_id == "eszkalacio", "Köd 8: eszkalációs panoráma")
	_check(GameState.flags.get("torony_n3", false) == true, "a toronylátogatás jelzője beíródik")
	var x0 := t.center.x
	t.pan_by(Vector2(300, 0))
	_check(t.center.x > x0, "húzással forgatható")
	t.pan_by(Vector2(-99999, 0))
	_check(is_equal_approx(t.view_rect_pano().position.x, 0.0), "a forgatás a panoráma szélén megáll")
	t.set_zoom(true, Vector2(640, 360))
	_check(t.zoomed and t.view_rect_pano().size.x < t.view_size().x, "a távcső ráközelít")
	var photos := []
	t.photo_requested.connect(func(i): photos.append(i))
	t.take_photo()
	_check(photos.size() == 1, "3. éjjel van fényképező: photo_requested jel")
	_check(t.wave_back() and not t.wave_back(), "visszaintegetés éjszakánként egyszer")
	_check(GameState.flags.get("bodone_integetes_n3", false) == true, "a visszaintegetés jelzőt ír")
	_check(RpTower.waved_every_tower_night(), "minden toronyéjszakán visszaintegetett")
	var before := Duty.incident_log.size()
	var entry := t.decide_alarm(false)
	_check(Duty.incident_log.size() == before + 1 and entry.type == "alarm", "a döntés Duty 'alarm' eseményt naplóz")
	_check(entry.data.verdict == RpTower.VERDICT_FALSE and entry.data.sector == "II" and entry.reportable,
		"téves riasztás, II. szektor, jelentésköteles")
	_check(t.decide_alarm(true).is_empty(), "riasztásonként egy döntés")
	_check(not r.gates.has("torony_hivas"), "a döntés után a torony-kapu bezárul")
	_check(r.go_to("fulke") and r.current_id == "fulke", "a toronyból vissza a fülkébe")
	r.queue_free()


func _test_anchors() -> void:
	var r := LocationRouter.new()
	r.load_data()
	var sizes := [Vector2(1280, 720), Vector2(1024, 768), Vector2(1560, 720)]
	var count := 0
	for id in r.locations:
		var loc: Dictionary = r.locations[id]
		var zone := Scene25D.to_rect(loc.get("safe_zone", [0.1, 0.05, 0.8, 0.7]))
		for aid in loc.get("anchors", {}):
			for vs in sizes:
				var f := Scene25D.fit_anchor(loc.anchors[aid], zone, vs)
				var ok: bool = Rect2(f.zone).grow(0.5).encloses(f.upper_rect)
				count += 1
				if vs == sizes[0] and f.shifted:
					_check(false, "%s/%s: 16:9-en a horgony igazítás nélkül jó" % [id, aid])
				if not ok:
					_check(false, "%s/%s a biztonsági zónában (%s)" % [id, aid, vs])
	_check(count >= 21,"minden horgony × 3 képarány a biztonsági zónában (%d eset)" % count)
	# valódi jelenetben is a horgonyra kerül
	var s := Scene25D.new()
	s.setup("fulke", r.locations.fulke)
	add_child(s)
	var fig := ColorRect.new()
	_check(s.place_character(fig, "utas_ablak"), "place_character egy horgonyra")
	var f2 := s.anchor_info("utas_ablak")
	_check(fig.position.distance_to(f2.figure_rect.position) < SWAY_TOL, "az alak a horgony helyén áll")
	_check(fig.get_index() == s._layers[0].get_index() + 1, "z=0: az alak a külvilág-réteg előtt, a belső mögött")
	s.queue_free()
	r.free()

const SWAY_TOL := 20.0


func _test_transition() -> void:
	var r := _new_router()
	r.start_night(2)
	r.instant_transitions = false
	var done := []
	r.transition_finished.connect(func(id): done.append(id))
	_check(r.go_to("fulke"), "ajtós átmenet indul")
	_check(r.is_transitioning() and r.current_id == "ugyeleti_szoba", "az átmenet alatt még a régi helyen")
	_check(not r.go_to("fegyverszoba"), "átmenet közben nincs újabb indulás")
	var start := Time.get_ticks_msec()
	while done.is_empty() and Time.get_ticks_msec() - start < 5000:
		await get_tree().process_frame
	_check(done == ["fulke"] and r.current_id == "fulke", "ajtó, pára, fény, kemény vágás: megérkezett")
	_check(r.view.modulate.a == 1.0, "nincs áttűnés: az új nézet azonnal teljes")
	r.go_to("ugyeleti_szoba")
	r._skip_transition()
	_check(r.current_id == "ugyeleti_szoba" and not r.is_transitioning(), "egy érintés átugorja az átmenetet")
	r.queue_free()
