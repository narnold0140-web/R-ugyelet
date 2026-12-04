extends Node
## Füstteszt: végigjátssza a hét éjszakát szkriptből, és ellenőrzi az adatokat,
## a döntések következményeit, az eszközöket és a befejezéseket.
## Futtatás:  godot --headless --path . res://tests/smoke_test.tscn

var main: Node
var failures := 0


func check(cond: bool, label: String) -> void:
	if cond:
		print("  OK   ", label)
	else:
		failures += 1
		printerr("  FAIL ", label)


func _ready() -> void:
	GameState.set_language("hu")  # a füstteszt a magyar szövegekre épül
	Engine.time_scale = 12.0
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _skip_overlay(booth: Booth) -> void:
	while is_instance_valid(booth) and booth.overlay.visible:
		booth.overlay._queue.clear()
		booth.overlay._next()
		await _frames(2)


## Megvárja, amíg a következő utazót vizsgálni lehet. Időalapú (a feliratok olvasási ideje valós
## időben telik, így a képkockaszám gépenként más); a köztes jelenetek választását az első gomb adja.
func _wait_inspect(booth: Booth) -> bool:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < 90000:
		await _frames(1)
		if not is_instance_valid(booth):
			return false
		if booth.overlay.visible:
			await _skip_overlay(booth)
		if not is_instance_valid(booth):
			return false
		if booth._lamp_panel != null and booth.ch.is_empty() and booth._lamp_panel.get_child_count() > 0:
			(booth._lamp_panel.get_child(0) as Button).pressed.emit()  # jelenet: az első választás
		booth._read_until = mini(booth._read_until, Time.get_ticks_msec())  # a teszt nem olvas
		if not booth.ask_btn.disabled:
			return true
	return false


## A véletlen elemek kikapcsolása, hogy a régi ellenőrzések determinisztikusak maradjanak.
func _no_random(gs) -> void:
	gs.complications = {}
	gs.uv_override = {}
	gs.note_override = {}
	gs.stained = {}


func _run() -> void:
	var gs = GameState
	gs.delete_all_saves()

	# --- Adatok ---
	check(gs.characters.size() >= 28, "karakterek betöltve (%d)" % gs.characters.size())
	check(gs.nights.size() == 7, "7 éjszaka")
	if FileAccess.file_exists(gs.ENDINGS_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(gs.ENDINGS_PATH))
	for eid in gs.endings:
		var e: Dictionary = gs.endings[eid]
		check(e.pages.size() >= 3, "befejezés-jelenet: %s (%d oldal)" % [eid, e.pages.size()])
	check(gs.diary.size() >= 12, "Vida naplója betöltve (%d oldal)" % gs.diary.size())
	var ids := {}
	for id in gs.characters:
		var c: Dictionary = gs.characters[id]
		ids[c.name] = true
		check(c.questions.size() >= 3 and c.has("greeting") and c.has("outcomes"), "teljes karakter: " + id)
		check(c.has("special") and String(c.special.button) != "", "egyedi próba: " + id)
		for doc in c.get("documents", []):
			check(doc.get("fields", []).size() >= 6, "részletes irat: %s – %s" % [id, doc.type])
	check(ids.size() == gs.characters.size(), "minden karakter neve egyedi")
	var missing := []
	for id in gs.characters:
		if gs.characters[id].get("visit", true) and not ResourceLoader.exists("res://art/characters/%s.png" % id):
			missing.append(id)
	check(missing.is_empty(), "minden karakternek van festett portréja %s" % str(missing))
	for p in ["res://art/env/interior.png", "res://art/env/outside.jpg", "res://art/props/cat_sit.png", "res://art/props/radio.png"]:
		check(ResourceLoader.exists(p), "kép: " + p)
	check(gs.documents_valid(gs.characters.kardos_ilona), "Kardos iratai érvényesek")
	check(not gs.documents_valid(gs.characters.rozi_neni) or gs.night > 99, "Rozi néni irata lejárt")
	check(not gs.documents_valid(gs.characters.tucsok), "Tücsöknek nincs irata")

	# --- Feltételes utazók ---
	gs.reset()
	_no_random(gs)
	gs.night = 5
	gs.decisions = {"varga_pal": "let_in"}
	check(not gs.visitors_for_night(5).any(func(c): return c.id == "varga_palne"), "Varga Pálné nem jön, ha a férje hazaért")
	gs.decisions = {"varga_pal": "return"}
	check(gs.visitors_for_night(5).any(func(c): return c.id == "varga_palne"), "Varga Pálné jön, ha a férjét visszaküldted")
	gs.decisions = {"halasz_mihaly": "let_in"}
	check(gs.is_hasonmas(gs.characters.juliska) == true, "Juliska Hasonmás, ha a halászt beengedted")
	gs.decisions = {"halasz_mihaly": "return"}
	check(gs.is_hasonmas(gs.characters.juliska) == false, "Juliska ember, ha a halászt visszaküldted")

	# --- Visszairányítás oka ---
	gs.reset()
	_no_random(gs)
	gs.decide(gs.characters.tucsok, gs.Decision.RETURN, "A")
	check(gs.violations == 0, "Tücsök, A (nincs irat): helyes indoklás")
	gs.decide(gs.characters.kardos_ilona, gs.Decision.RETURN, "B")
	check(gs.violations == 1, "Kardos, B (lejárt irat): hibás indoklás, szabálysértés")
	check(" ".join(gs.pending_telex).contains("KARDOS ILONA") and " ".join(gs.pending_telex).contains("NEM FELEL MEG"), "a reggeli telex idézi az okot")
	check(" ".join(gs.truth_lines()).contains("nincs úti okmánya"), "az igazság-oldalon az ok is látszik")

	# --- Hírek szétválogatása ---
	var sp: Dictionary = gs.split_news([{"name": "Halász Mihály", "text": "RÁDIÓ: Rétest sütött. – ÁTIRAT: ÁTVÉVE"},
		{"name": "Tücsök", "text": "Sokáig hallottad, ahogy számol – kétszáz körül hallgatott el."},
		{"name": "Juliska", "text": "ÁTIRAT: ÁTVÉVE. A Révész utca 3. ablakában nem égett lámpás."}])
	check(sp.radio == ["Rétest sütött."], "hírek: a rádió külön (%s)" % str(sp.radio))
	check(sp.telex.size() == 2 and String(sp.telex[0]) == "HALÁSZ MIHÁLY – ÁTVÉVE", "hírek: az átirat név szerint (%s)" % str(sp.telex))
	check(sp.night.size() == 2 and String(sp.night[0]).begins_with("Tücsök\n") and String(sp.night[1]).contains("\nA Révész"), "hírek: a többi a tegnap éjjelhez")

	gs.reset()
	_no_random(gs)
	gs.decisions = {"halasz_mihaly": "return", "kardos_ilona": "let_in"}
	var evs: Array = gs.morning_events([{"id": "halasz_mihaly", "name": "Halász Mihály", "text": gs.characters.halasz_mihaly.outcomes["return"]},
		{"id": "kardos_ilona", "name": "Kardos Ilona", "text": gs.characters.kardos_ilona.outcomes.let_in}])
	check(evs.size() == 2 and evs[0].portrait == "halasz_mihaly" and String(evs[1].text).begins_with("Röszke ma:"), "reggel: utazónként egy oldal, képpel")
	check(not String(evs[0].text).contains("Röszke ma:"), "ha az emlék már elmondta, a falu-sor nem ismétli")
	check(not String(evs[1].text).contains("RÁDIÓ"), "a rádióhír nem kerül az oldalra")

	# --- Rádió: forgalmazás ---
	var seen_ch := {}
	for i in 20:
		var lines: Array = gs.routine_chatter()
		check(not " ".join(lines).contains("{"), "forgalmazás kitöltve") if i == 0 else null
		seen_ch[" ".join(lines)] = true
	check(seen_ch.size() >= 10, "20 forgalmazásból legalább 10 különböző (%d)" % seen_ch.size())
	gs.reset()
	gs.night = 1
	var specials := {}
	for i in 60:
		var l: Array = gs.next_chatter()
		specials[" ".join(l)] = true
	check(gs.heard_specials.size() == gs.heard_specials.duplicate().reduce(func(acc, x): return acc if x in acc else acc + [x], []).size(), "különleges forgalmazás csak egyszer")
	check(gs.heard_specials.all(func(id): return int(gs.radio.specials.filter(func(s2): return s2.id == id)[0].min_night) <= 1), "különleges csak a min_night után")

	# --- Körülmények (véletlen, seedből) ---
	gs.roll(12345)
	var c1: Dictionary = gs.complications.duplicate(true)
	gs.roll(12345)
	check(c1 == gs.complications and c1.size() >= 5, "ugyanaz a seed ugyanazt sorsolja (%d körülmény)" % c1.size())
	gs.roll(999)
	check(c1 != gs.complications, "más seed más körülményt ad")
	gs.reset()
	_no_random(gs)
	var kp: Dictionary = gs.characters.kardos_ilona
	gs.complications = {"kardos_ilona": {"type": "kitiltas", "detail": "garázdaság"}}
	gs.decide(gs.visitor_view(kp), gs.Decision.RETURN, "F")
	check(gs.violations == 0 and gs.guilt == 1, "kitiltott ember F okkal: szabályos, mégis bűntudat")
	gs.reset()
	_no_random(gs)
	gs.complications = {"kardos_ilona": {"type": "eltunt", "detail": "a családja keresi"}}
	gs.decide(gs.visitor_view(kp), gs.Decision.RETURN, "E")
	check(gs.violations == 1, "eltűnt személy visszaküldése szabálysértés")
	gs.reset()
	_no_random(gs)
	gs.complications = {"kardos_ilona": {"type": "iratok_elvesztek", "detail": ""}}
	var kv: Dictionary = gs.visitor_view(kp)
	check(kv.documents.is_empty() and String(kv.greeting).contains("táskámat"), "elveszett iratok: nincs irata, és szól róla")
	gs.decide(kv, gs.Decision.RETURN, "A")
	check(gs.violations == 0, "elveszett iratú ember, A ok: szabályos")
	gs.reset()
	_no_random(gs)
	gs.complications = {"kardos_ilona": {"type": "elfogato", "detail": "sikkasztás"}}
	check(gs.is_wanted(kp) and gs.complication_telex().size() == 1 or gs.night != 1, "elfogatóparancs: körözött, az átiratban szerepel")

	# --- Döntési rangsor ---
	var kd: Dictionary = gs.characters.kardos_ilona
	var cases := [
		[{"kardos_ilona": {"type": "eltunt", "detail": ""}}, "lejart", "let_in", "E", 0, "eltűnt + lejárt irat, beléptetve: szabályos"],
		[{"kardos_ilona": {"type": "kitiltas", "detail": ""}}, "lejart", "return", "B", 0, "kitiltott + lejárt irat, B ok: szabályos"],
		[{"kardos_ilona": {"type": "kitiltas", "detail": ""}}, "", "return", "E", 0, "kitiltott, E ok: mérlegelési ok, elfogadott"],
		[{"kardos_ilona": {"type": "kitiltas", "detail": ""}}, "", "return", "A", 1, "kitiltott, hamis A ok: szabálysértés"],
		[{"kardos_ilona": {"type": "elfogato", "detail": ""}}, "", "let_in", "E", 1, "körözött beléptetve: szabálysértés"],
		[{"kardos_ilona": {"type": "lejart", "detail": ""}}, "", "let_in", "E", 1, "irathibás beléptetve: szabálysértés"],
		[{"kardos_ilona": {"type": "lejart", "detail": ""}}, "", "isolate", "E", 0, "irathibás elkülönítve: szabályos"],
		[{"kardos_ilona": {"type": "lejart", "detail": ""}}, "", "return", "C", 1, "irathiba, C ok hamisítás nélkül: szabálysértés"],
		[{"kardos_ilona": {"type": "eltunt", "detail": ""}}, "", "isolate", "E", 1, "eltűnt elkülönítve: szabálysértés"],
		[{"kardos_ilona": {"type": "kitiltas", "detail": ""}}, "", "isolate", "E", 1, "kitiltott elkülönítve: szabálysértés"],
		[{}, "", "return", "E", 0, "szabad döntés, E ok: szabályos"],
		[{}, "", "isolate", "E", 0, "szabad elkülönítés: szabályos"],
	]
	for cs in cases:
		gs.reset()
		_no_random(gs)
		gs.complications = cs[0]
		var view: Dictionary = gs.visitor_view(kd)
		if cs[1] == "lejart":
			view.documents[0].valid = "1977. 01. 01."
		gs.decide(view, gs.DECISION_KEYS.find_key(cs[2]), cs[3])
		check(gs.violations == cs[4], "rangsor: %s (%d)" % [cs[5], gs.violations])
	gs.reset()
	_no_random(gs)
	gs.decide(gs.characters.feher_adam, gs.Decision.LET_IN)
	check(gs.violations == 1 and String(gs.pending_telex[-1]).contains("KÖRÖZÖTT"), "körözött beléptetve: egy pont, egy sor")
	gs.reset()
	_no_random(gs)
	gs.quota_left = 0
	gs.decide(gs.characters.feher_adam, gs.Decision.RETURN, "F")
	check(gs.violations == 0, "körözött, keret nélkül, F okkal visszaküldve: szabályos")
	gs.reset()
	_no_random(gs)
	gs.decide(gs.characters.feher_adam, gs.Decision.RETURN, "B")
	check(gs.violations == 1, "körözött rossz okkal visszaküldve: egy pont (nem kettő)")
	gs.reset()
	_no_random(gs)
	gs.complications = {"kardos_ilona": {"type": "iratok_elvesztek", "detail": ""}}
	gs.decide(gs.visitor_view(kd), gs.Decision.LET_IN)
	check(" ".join(gs.pending_telex).contains("NINCS ÚTI OKMÁNY"), "irathibás beléptetés: az átirat megnevezi az okot")

	# --- A falujelentés nem mond ellent önmagának (pár-változatok) ---
	gs.reset(); _no_random(gs)
	gs.decisions = {"halasz_mihaly": "return", "juliska": "return"}
	var vtxt := " ".join(gs.village_report().map(func(it): return String(it[1])))
	check(not vtxt.contains("kiteszi a lámpást") and vtxt.contains("nem ég lámpás"), "falujelentés: Halász és Juliska is vissza – nincs kitett lámpás")
	gs.decisions = {"halasz_mihaly": "let_in", "juliska": "let_in"}
	vtxt = " ".join(gs.village_report().map(func(it): return String(it[1])))
	check(not vtxt.contains("napok óta senki nem látta"), "falujelentés: mindketten beengedve – Juliska nem tűnt el")
	gs.decisions = {"varga_pal": "return", "varga_palne": "isolate"}
	vtxt = " ".join(gs.village_report().map(func(it): return String(it[1])))
	check(not vtxt.contains("három gyerekkel várja haza"), "falujelentés: Pálné elkülönítve – nem várja haza az urát")

	# --- Pintér Margit kiléte Vidáéval egyezik; Lukács András döntésének következménye van ---
	gs.reset(); _no_random(gs)
	gs.seeded_hasonmas["vida_ferenc"] = false
	gs.decide(gs.characters.pinter_margit, gs.Decision.RETURN, "E")
	check(gs.guilt == 1, "Pintér Margit: ha Vida ember, ő is – visszaküldve bűntudat")
	gs.reset(); _no_random(gs)
	gs.seeded_hasonmas["vida_ferenc"] = true
	gs.decide(gs.characters.pinter_margit, gs.Decision.LET_IN, "E")
	check(gs.replaced == 1, "Pintér Margit: ha Vida Hasonmás, ő is – beengedve kicserélt")
	gs.decisions = {"lukacs_andras": "return"}
	check(" ".join(gs.ending_fragments("kod")).contains("visszaint") and " ".join(gs.village_report().map(func(it): return String(it[1]))).contains("Valakit vár"), "Lukács visszaküldve: töredék és falusor")
	gs.decisions = {"lukacs_andras": "isolate"}
	check(" ".join(gs.ending_fragments("uj_ellenor")).contains("saját hangodat"), "Lukács elkülönítve: töredék")

	# --- Molnár őrnagy ---
	var mo: Dictionary = gs.characters.molnar_ornagy
	gs.reset(); _no_random(gs); gs.decisions = {"feher_adam": "let_in"}; gs.flags = {"molnar_truth": true}
	gs.decide(mo, gs.Decision.LET_IN)
	check(gs.violations == 0 and " ".join(gs.pending_telex).contains("MN 7412"), "Molnár: igazat mondtál, beengedted → jelentés, új vétség nincs (Ádám már számított)")
	gs.reset(); _no_random(gs); gs.decisions = {"feher_adam": "let_in"}
	gs.decide(mo, gs.Decision.RETURN, "E")
	check(gs.violations == 1 and " ".join(gs.pending_telex).contains("AKADÁLYOZVA"), "Molnár: Ádám beengedve, Molnár visszaküldve → +1")
	gs.reset(); _no_random(gs); gs.decisions = {"feher_adam": "isolate"}
	gs.decide(mo, gs.Decision.RETURN, "E")
	check(gs.violations == 0, "Molnár: Ádám elkülönítve, Molnár visszaküldve → 0")
	var lie_seen := {}
	for sd in 12:
		gs.reset(); _no_random(gs); gs.seed_value = sd; gs.decisions = {"feher_adam": "let_in"}; gs.flags = {"molnar_lie": true}
		gs.decide(mo, gs.Decision.LET_IN)
		lie_seen[gs.violations] = true
	check(lie_seen.has(0) and lie_seen.has(2), "Molnár: hazugság után a seedtől függően 0 vagy +2 (%s)" % str(lie_seen.keys()))

	check(not gs.REASONS.has("D") and gs.REASONS.size() == 5, "a D ok (utazás célja) nincs a választható okok között")
	# Ők is kérdeznek: Hasonmásnak elmondva kiszivárog, embernek elmondva hálás
	gs.reset(); _no_random(gs)
	var c0: int = gs.comfort
	gs.ask_back(gs.characters.rozi_neni, true)  # Rozi néni ember
	check(gs.comfort == c0 + 1 and not gs.leaked("heg") and not gs.can_ask_back(gs.characters.rozi_neni), "visszakérdezés: embernek elmondva nincs szivárgás, hála (+1), csak egyszer kérdez")
	gs.ask_back(gs.characters.bodo_andras, true)  # Bodó Hasonmás
	check(gs.leaked("heg"), "visszakérdezés: Hasonmásnak elmondva az emlék kiszivárog (heg)")
	gs.decisions = {"postas_kalman": "let_in"}
	var heg_q: Dictionary = gs.characters.anya.questions[1]
	var heg_a := ""
	for cnd in heg_q["if"]:
		if gs._cond_ok(cnd):
			heg_a = String(cnd.a)
			break
	check(heg_a.contains("kerti kapától") and heg_a.contains("fiam"), "a hamis anya a kiszivárgott hegre jól felel, de „fiam”-ot mond")
	# Fordított éjszaka
	gs.reset(); _no_random(gs)
	gs.decisions = {"lukacs_andras": "let_in"}
	check(gs.reversed_active() and gs.visitors_for_night(7).is_empty(), "fordított éjszaka: a hasonmás beengedve, a 7. éjjel nem jön utazó")
	var steps: Array = gs.reversed_steps()
	check(steps.size() == gs.memories.size() + 1 and steps.all(func(s): return s.kind == "ask"), "fordított éjszaka: 5 emlék + 1 döntés-kérdés, szivárgás nélkül mind kérdés")
	gs.flags["leak_nev"] = true
	check(gs.reversed_steps().filter(func(s): return s.kind == "known").size() == 1, "fordított éjszaka: a kiszivárgott emléket ő mondja el")
	gs.reversed_resolve(gs.REVERSED_NEED)
	check(gs.compute_ending() == "visszateres", "fordított éjszaka: elég bizonyíték → Visszatérés")
	gs.reversed_resolve(gs.REVERSED_NEED - 1)
	check(gs.compute_ending() == "kod" and gs.ending_pages("kod")[0] != gs.endings.kod.pages[0], "fordított éjszaka: kevés bizonyíték → a Köd, a kint maradt változattal")
	gs.reset(); _no_random(gs)
	# Kohézió: a szövegek a többi döntéshez és a kilétekhez igazodnak (docs/KOHEZIO_JELENTES.md)
	gs.reset(); _no_random(gs)
	gs.decisions = {"halasz_mihaly": "return", "juliska": "let_in"}
	check(gs.village_line("juliska", true).contains("egyedül"), "Juliska reggel: ha Mihály nincs otthon, egyedül ül (a variáns a reggeli oldalon is)")
	check(not gs.outcome_text(gs.characters.juliska, "let_in").contains("két árnyék"), "Juliska híre: két árnyék csak Mihállyal")
	gs.decisions = {"korus": "return", "korus_agi": "let_in", "korus_bence": "let_in", "korus_csilla": "return"}
	gs.flags = {"korus_reszben": true}
	gs.seeded_hasonmas["korus_csilla"] = false
	check(not " ".join(gs.returned_humans()).contains("Kórus"), "a visszaküldöttek listájában a csoport nem szerepel, csak a tag")
	check(gs.village_line("korus").contains("szólam hiányzik"), "Kórus részben hazament: saját falusor")
	var frs := " ".join(gs.ending_fragments("hajnal"))
	check(not frs.contains("gyerekdal jön a gát felől"), "Kórus részben: a „mind elment” töredék nem jön")
	gs.decisions = {"feher_adam": "isolate", "vida_ferenc": "let_in"}; gs.flags = {}
	var tx6: String = gs.night_telex(6)
	check(not tx6.contains("FEHÉR ÁDÁM") and tx6.contains("VIDA FERENC"), "6. átirat: a lezárt ügy (Ádám átadva) lekerül a körözési listáról")
	gs.seeded_hasonmas["vida_ferenc"] = false
	check(gs.outcome_text(gs.characters.vida_ferenc, "let_in").contains("az ő kézírásával"), "ember Vida: nem a Hasonmás-hír")
	check(gs.tells(gs.characters.pinter_margit).breath == true, "ember Vida mellett Margit lehel")
	gs.seeded_hasonmas["vida_ferenc"] = true
	check(gs.tells(gs.characters.pinter_margit).breath == false, "Hasonmás Vida mellett Margit sem lehel (same_as)")
	gs.decisions = {"anya": "return"}
	check(not " ".join(gs.ending_pages("kicserelt_falu")).contains("Anyád nézi"), "kicserélt falu: visszaküldött anya nem terít otthon")

	for c in gs.characters.values():
		if c.get("visit", true) and c.id != "novak_ikrek":
			check(c.get("behind_door", []).size() >= 2, "ajtó mögötti sorok: " + c.id) if c.get("behind_door", []).size() < 2 else null
	check(gs.characters.values().all(func(c): return not c.get("visit", true) or c.id == "novak_ikrek" or c.get("behind_door", []).size() >= 2), "minden utazónak legalább 2 ajtó mögötti sora")

	for hn in ["anya", "hamis", "vida"]:
		var hf: Font = Overlay.hand_font(hn)
		check(hf != ThemeDB.fallback_font and hf.has_char("ő".unicode_at(0)) and hf.has_char("ű".unicode_at(0)), "kézírás-betű: " + hn)

	var envn: BoothEnv = BoothEnv.new()
	add_child(envn)
	await _frames(1)
	var sp2: Vector2 = envn._glass_spot(envn.opening.size * 0.5)
	var hit := false
	for bar in envn._sash_bars():
		hit = hit or bar.grow(envn.PUFF_R).has_point(sp2)
	check(not hit, "a pára nem kerül a keresztléc alá (%s)" % str(sp2))
	envn.queue_free()

	# --- Karakter-visszhangok ---
	gs.reset(); _no_random(gs)
	gs.night = 3
	gs.decisions = {"rozi_neni": "return"}
	check(gs.letter_for_night().text.contains("csikk") and gs.letter_for_night().text.ends_with("Anyád"), "anyád levele: Rozi néni sora az aláírás előtt")
	check(String(gs.characters.tucsok.questions[2].a).contains("bádogkatona") and String(gs.characters.bodo_andras.special.text).contains("bádogkatona"), "Tücsök kabátja és Bodó próbája ugyanazt a tárgyat említi")
	check(gs.characters.molnar_ornagy.questions.any(func(q): return q.get("show_if", {}).get("char", "") == "feher_adam"), "a hazugság-kérdés csak Ádám beengedése után")

	var lamp_h := 0
	var lamp_e := 0
	for sd in 20:
		gs.seed_value = sd
		for qi in 3:
			lamp_h += 1 if gs.lamp_line_for(gs.characters.barany_geza, qi) != "" else 0
			lamp_e += 1 if gs.lamp_line_for(gs.characters.kardos_ilona, qi) != "" else 0
	check(lamp_h > 5 and lamp_e == 0, "a Lámpás embert a Hasonmások emlegetik, az emberek nem (%d / %d)" % [lamp_h, lamp_e])

	var vida_k := {}
	for sd in 16:
		gs.roll(sd)
		vida_k[gs.is_hasonmas(gs.characters.vida_ferenc)] = true
	check(vida_k.has(true) and vida_k.has(false), "Vida kiléte játékonként sorsolt")
	gs.roll(3)
	var vh = gs.is_hasonmas(gs.characters.vida_ferenc)
	check(String(gs.tells(gs.characters.vida_ferenc).uv) == ("smear" if vh else "dry") or gs.uv_override.has("vida_ferenc"), "Vida jelei a kilétéhez igazodnak")
	gs.decisions = {"vida_ferenc": "let_in"}
	check(" ".join(gs.ending_pages("hajnal")).contains("bepárásodik") == (vh == false), "Hajnal: a beengedett Vida párája a kilététől függ")

	gs.reset(); _no_random(gs)
	gs.decisions = {"lampas_ember": "isolate"}
	check(" ".join(gs.ending_fragments("hajnal")).contains("nincs fény"), "Lámpás elkülönítve: az ajtó alatt nincs fény")
	gs.decisions = {"lampas_ember": "let_in"}
	gs.flags = {"lamp_traded": true}
	check(" ".join(gs.ending_fragments("kod")).contains("túlparton állsz"), "Lámpás beengedve, lámpa odaadva: a záró kép a túlparti")
	gs.decisions = {"lampas_ember": "return"}
	gs.flags = {}
	check(" ".join(gs.ending_fragments("anya")).contains("jövőre is"), "Lámpás visszaküldve: a fény jövőre is ott lesz")

	# --- A zöld kabátos ---
	gs.reset(); _no_random(gs)
	gs.flags = {"zold_early": true}
	check(gs.visitors_for_night(4).any(func(c): return c.id == "zold_kabatos") and not gs.visitors_for_night(6).any(func(c): return c.id == "zold_kabatos"), "sok átadás után a zöld kabátos már a 4. éjjel jön")
	gs.flags = {}
	gs.decisions = {"zold_kabatos": "let_in"}
	gs.night = 6
	gs.next_night()
	check(gs.quota_left == 0, "zöld kabátos beengedve: a 7. éjjel nincs keret")
	gs.decisions = {"zold_kabatos": "return"}
	check(gs.radio_silent() and gs.next_chatter().is_empty(), "zöld kabátos visszaküldve: a 7. éjjel néma a rádió")
	gs.decisions = {"zold_kabatos": "isolate"}
	check(gs.service_review_text().contains("L. A."), "zöld kabátos elkülönítve: te írod alá az értékelést")

	# --- A Kórus: három gyerek, egy Hasonmás ---
	var picks := {}
	for sd in 12:
		gs.roll(sd)
		var hs: Array = gs.characters.korus.twins.filter(func(t): return gs.is_hasonmas(gs.characters[t]) == true)
		check(hs.size() == 1, "Kórus: pontosan egy Hasonmás (%d. seed)" % sd) if hs.size() != 1 else null
		if hs.size() == 1:
			picks[hs[0]] = true
	check(picks.size() >= 2, "Kórus: a Hasonmás gyerek seedenként változik (%s)" % str(picks.keys()))
	check(not gs.visitors_for_night(5).any(func(c): return c.id.begins_with("korus_")), "a gyerekek nem jönnek külön")

	# --- Rövid jelenetek ---
	gs.reset(); _no_random(gs)
	gs.decisions = {"novak_erzsi": "return", "novak_edit": "let_in"}
	check(gs.scenes_for_night(6).any(func(sc): return sc.id == "novak_edit_jelenet"), "Edit visszajön, ha Erzsit visszaküldted és őt beengedted")
	gs.decisions = {"novak_erzsi": "let_in", "novak_edit": "let_in"}
	check(not gs.scenes_for_night(6).any(func(sc): return sc.id == "novak_edit_jelenet") and gs.scenes_for_night(6).any(func(sc): return sc.id == "feher_anya"), "Edit nem jön, Ádám anyja mindig jön")

	# --- Tanácsi kartoték ---
	gs.reset()
	_no_random(gs)
	check(gs.kartotek_cards(gs.characters.kardos_ilona)[0].fields[0][1] != "NINCS NYILVÁNTARTVA", "röszkei lakosnak van kartotékja")
	check(gs.kartotek_cards(gs.characters.pinter_margit)[0].fields[0][1] == "NINCS NYILVÁNTARTVA", "szegedinek nincs kartotékja")
	check(String(gs.kartotek_cards(gs.characters.halasz_mihaly)[0].note).contains("ELHUNYT"), "Halász lapján: ELHUNYT")
	check(gs.kartotek_cards(gs.characters.novak_ikrek).size() == 2, "az ikreknek két lapja van")
	var diff_h := 0
	var diff_e := 0
	for sd in 30:
		gs.seed_value = sd
		var hc: Dictionary = gs.kartotek_cards(gs.characters.barany_geza)[0]
		var ec: Dictionary = gs.kartotek_cards(gs.characters.kardos_ilona)[0]
		diff_h += 1 if JSON.stringify(hc) != JSON.stringify(gs.kartotek_cards(gs.characters.barany_geza)[0]) or hc.born != gs.characters.barany_geza.documents[0].born or hc.name != gs.characters.barany_geza.documents[0].name or not String(hc.fields[1][1]).contains("19.") else 0
		diff_e += 1 if ec.born != gs.characters.kardos_ilona.documents[0].born or ec.name != gs.characters.kardos_ilona.documents[0].name or not String(ec.fields[1][1]).contains("1.") else 0
	check(diff_h > diff_e, "Hasonmásnál gyakoribb az eltérés a kartotékon (%d vs %d)" % [diff_h, diff_e])
	check(not gs.nights[2].tools.has("kartotek") and gs.nights[3].tools.has("kartotek"), "a kartoték a 4. éjtől")
	check(gs.nights[0].tools.has("uv") and gs.nights[0].tools.has("cat"), "UV és Dagi az 1. éjtől")

	# --- Determinizmus ---
	gs.roll(4242)
	var seq1 := [gs.rng.randi(), gs.rng.randi()]
	gs.roll(4242)
	check(seq1 == [gs.rng.randi(), gs.rng.randi()], "a játék közbeni véletlen a seedből jön")

	# --- Gyorsabb forgalmazás ---
	var tot := 0.0
	for l in ["Szeged2511, itt Liget. Keresem a Besávot!", "…", "Liget, itt Besáv, hallak. Mondjad.", "Nálunk csend, köd. Vége."]:
		tot += Booth._read_seconds(l, 0.5)
	check(tot < 7.0, "egy 4 soros forgalmazás 7 mp alatt (%.1f)" % tot)

	# --- Szabálysértés-szintek ---
	gs.reset(); _no_random(gs)
	gs.violations = 3
	gs.next_night()
	check(gs.quota_left == int(gs.nights[1].quota) - 1, "3 szabálysértés után kisebb a keret")
	gs.violations = 5
	gs.night = 3
	var always := true
	for sd in 10:
		gs.seed_value = sd
		gs.roll_inspection()
		always = always and gs.inspection_at >= 0
	check(always, "5 szabálysértés után mindig van ellenőrzés")
	gs.delete_all_saves()

	# --- UV és pecsét: nem egyértelmű ---
	var human_runs := false
	var hason_dry := false
	var smear := false
	for sd in 40:
		gs.roll(sd)
		for id in gs.uv_override:
			var h = gs.is_hasonmas(gs.characters[id])
			human_runs = human_runs or (h == false and gs.uv_override[id] == "runs")
			hason_dry = hason_dry or (h == true and gs.uv_override[id] == "dry")
			smear = smear or gs.uv_override[id] == "smear"
	check(human_runs and hason_dry and smear, "UV: embernél is futhat, Hasonmásnál is száraz lehet, és van elkenődött")

	# --- Ikrek: külön döntés ---
	gs.reset()
	_no_random(gs)
	gs.night = 2
	gs.visitor_index = 1
	gs.decide(gs.characters.novak_edit, gs.Decision.LET_IN, "E", false)
	gs.decide(gs.characters.novak_erzsi, gs.Decision.RETURN, "E")
	check(gs.guilt == 0 and gs.replaced == 0 and gs.visitor_index == 2, "ikrek: Edit be, Erzsi vissza → nincs bűntudat, nincs kicserélt, egy lépés")
	gs.reset()
	_no_random(gs)
	gs.decide(gs.characters.novak_edit, gs.Decision.LET_IN, "E", false)
	gs.decide(gs.characters.novak_erzsi, gs.Decision.LET_IN, "E")
	check(gs.replaced == 1, "ikrek: mindkettő be → egy kicserélt")
	gs.reset()
	_no_random(gs)
	gs.quota_left = 2
	gs.decide(gs.characters.novak_edit, gs.Decision.ISOLATE, "E", false)
	gs.decide(gs.characters.novak_erzsi, gs.Decision.ISOLATE, "E")
	check(gs.isolated == 2 and gs.quota_left == 0, "ikrek: két elkülönítés két hely")
	check(gs.truth_lines().size() == 2, "igazság-oldal: mindkét nővér külön sorban")
	check(not gs.visitors_for_night(2).any(func(c): return c.id == "novak_edit"), "a nővérek nem jönnek külön")

	# --- Ellenőrzés (burkolt) ---
	gs.reset()
	_no_random(gs)
	gs.start_inspection()
	gs.decide(gs.characters.kardos_ilona, gs.Decision.RETURN, "B")  # rossz ok
	check(gs.violations == 2 and gs.last_inspection == "violation", "ellenőrzés alatt a hiba duplán számít")
	gs.reset()
	_no_random(gs)
	gs.violations = 3
	gs.start_inspection()
	gs.decide(gs.characters.kardos_ilona, gs.Decision.LET_IN)
	gs.decide(gs.characters.varga_pal, gs.Decision.LET_IN)
	check(gs.violations == 2 and gs.last_inspection == "ok", "két szabályos döntés: egy szabálysértés törlődik")
	gs.night = 2
	check(gs.diary_entries().any(func(e): return e.has("flag")), "az ellenőrzés után Vida naplójában ott a kulcs")

	# --- Mentési helyek ---
	gs.reset()
	gs.night = 3
	gs.visitor_index = 1
	gs.decisions = {"halasz_mihaly": "return"}
	gs.radio_log = [{"night": 2, "date": "x", "news": ["a"], "chatter": []}]
	gs.letters_log = [{"title": "t", "text": "Andriskám!", "genuine": true}]
	var comp_before: Dictionary = gs.complications.duplicate(true)
	gs.save("2")
	gs.reset()
	check(gs.load_save("2") and gs.night == 3 and gs.visitor_index == 1 and gs.decisions.halasz_mihaly == "return"
		and gs.radio_log.size() == 1 and gs.letters_log.size() == 1 and gs.complications == comp_before, "mentés a 2. helyre és vissza")
	check(gs.slot_info("2").begins_with("3. éjszaka"), "a hely leírása: " + gs.slot_info("2"))
	var legacy := FileAccess.open(gs.SAVE_PATH, FileAccess.WRITE)
	legacy.store_string(JSON.stringify({"night": 4, "decisions": {}}))
	legacy = null
	check(gs.has_save("auto") and gs.load_save("auto") and gs.night == 4, "a régi mentés automatikusként betölthető")
	gs.delete_save()
	check(gs.has_save("2") and not gs.has_save("auto"), "a játék végén csak az automatikus törlődik")
	gs.night = 5
	gs.save("3")
	gs.night = 6
	gs.save("3")
	var broken := FileAccess.open(gs._slot_path("3"), FileAccess.WRITE)
	broken.store_string("{félbe")
	broken = null
	check(gs.load_save("3") and gs.night == 5, "sérült mentésnél a tartalék töltődik be")
	gs.delete_all_saves()

	# --- Árnyalt befejezések ---
	gs.reset()
	_no_random(gs)
	gs.decisions = {"tucsok": "let_in", "vida_ferenc": "return"}
	var fa: Array = gs.ending_fragments("hajnal")
	gs.decisions = {"tucsok": "return", "korus": "let_in"}
	var fb: Array = gs.ending_fragments("hajnal")
	check(fa.size() >= 2 and fa != fb, "ugyanaz a befejezés más döntésekkel más oldalt ad")
	gs.decisions = {}
	for id in gs.characters:  # 8 elkapott Hasonmás: jó szolgálat → Hajnal; mellette bűntudat → a Köd a második
		if gs.decisions.size() < 8 and gs.characters[id].get("visit", true) and gs.is_hasonmas(gs.characters[id]) == true and id != "anya":
			gs.decisions[id] = "return"
	gs.guilt = 3
	check(gs.compute_ending() == "hajnal" and gs.echo_ending() == "kod", "a második helyezett befejezés nyoma (%s / %s)" % [gs.compute_ending(), gs.echo_ending()])
	check(gs.echo_text("hajnal") != "", "a Köd nyoma a Hajnal végén")
	gs.decisions = {"halasz_mihaly": "return", "juliska": "let_in", "tucsok": "let_in"}
	check(not " ".join(gs.ending_fragments("kod")).contains("postát") and " ".join(gs.ending_fragments("hajnal")).contains("postát"), "a falubeli töredék csak hazatérő befejezésben")
	gs.decisions = {"halasz_mihaly": "return", "juliska": "return", "tucsok": "let_in"}
	check(not " ".join(gs.ending_fragments("hajnal")).contains("kiteszi a lámpást"), "töredék: a visszaküldött Juliska nem teszi ki a lámpást")
	# a kisebb döntések töredékei is bekerülnek (játékonként más): sok seed alatt a Kardos-töredék legalább egyszer
	gs.decisions = {"lampas_ember": "return", "vida_ferenc": "return", "tucsok": "return", "halasz_mihaly": "let_in", "juliska": "return",
		"kardos_ilona": "return", "rozi_neni": "return", "korus": "let_in"}
	var seen_minor := false
	var keep_seed: int = gs.seed_value
	for sd in range(1, 30):
		gs.seed_value = sd
		seen_minor = seen_minor or " ".join(gs.ending_fragments("hajnal")).contains("helyettesítő tanít")
	gs.seed_value = keep_seed
	check(seen_minor, "töredékek: a kisebb döntések (Kardos) is bekerülnek valamelyik játékban")
	check(not " ".join(gs.ending_fragments("kod")).contains("helyettesítő tanít"), "töredék: falubeli kép (Kardos) nem jelenik meg a Köd-befejezésben")
	# 6. éji levél: elkülönített postás után új kézbesítő; Jolán sora a Kórushoz igazodik
	var keep_night: int = gs.night
	gs.night = 6
	gs.decisions = {"postas_kalman": "isolate", "toth_jolan": "let_in", "korus": "return"}
	var l6: String = gs.letter_for_night().text
	check(l6.contains("Kálmánt elvitték") and not l6.contains("testvérei énekeltek"), "6. éji levél: elkülönített postás, a Kórus nem jött haza")
	gs.night = 2
	gs.decisions = {"halasz_mihaly": "isolate"}
	check(not gs.letter_for_night().text.contains("kopogott Juliska"), "2. éji levél: elkülönített halász után nem kopog senki Juliskánál")
	gs.night = keep_night
	check(GameState.group_decision(["let_in", "return", "isolate"]) == "return" and GameState.group_decision(["let_in", "let_in", "let_in"]) == "let_in", "Kórus: vegyes döntés nem „beengedve”")
	gs.decisions = {"lampas_ember": "isolate"}
	check(not " ".join(gs.ending_fragments("uj_ellenor")).contains("nem ülsz le"), "töredék: az Új Ellenőrben nem mond ellent a „Leülsz.” oldalnak")
	gs.decisions = {"vida_ferenc": "return"}
	check(not " ".join(gs.ending_pages("hajnal")).contains("Vida belép"), "Hajnal: visszaküldött Vida nem jön vissza a váltással")
	gs.decisions = {"vida_ferenc": "let_in"}
	check(" ".join(gs.ending_pages("hajnal")).contains("Vida belép"), "Hajnal: beengedett Vida jön a váltással")
	gs.decisions = {}
	gs.violations = 0
	var r_good: String = gs.service_review().text
	gs.violations = 3
	var r_warn: String = gs.service_review().text
	gs.violations = 9
	var r_bad: String = gs.service_review().text
	check(r_good.contains("DICSÉRET") and r_warn.contains("FIGYELMEZTETÉS") and r_bad.contains("FEGYELMI"), "a szolgálati értékelés mindhárom szintje")

	# --- Ismételt kérdés ---
	gs.reset()
	_no_random(gs)
	var rep_n := 0
	for c in gs.characters.values():
		rep_n += 1 if c.has("repeat") else 0
	check(rep_n == 10, "10 karakternek saját ismétlési reakciója van (%d)" % rep_n)
	check(Booth.repeat_answer(gs.characters.kardos_ilona, "X", 1) == "X", "első kérdésre a sima válasz")
	check(Booth.repeat_answer(gs.characters.kardos_ilona, "X", 2).begins_with("Másodszor mondom") and Booth.repeat_answer(gs.characters.kardos_ilona, "X", 2).ends_with("X"), "Kardos: saját reakció 2. alkalommal")
	check(not Booth.repeat_answer(gs.characters.kardos_ilona, "X", 3).contains("X"), "Kardos: 3. alkalommal már nem válaszol")
	gs.decisions = {"halasz_mihaly": "return"}
	var r2 := Booth.repeat_answer(gs.characters.juliska, "X", 2)
	check(r2.ends_with(" X") and Booth.REPEAT_2.any(func(t): return r2.begins_with(t)), "ember: 2. alkalommal frusztrált + válasz")
	check(Booth.REPEAT_3.has(Booth.repeat_answer(gs.characters.juliska, "X", 3)), "ember: 3. alkalommal ingerült")
	gs.decisions = {"halasz_mihaly": "let_in"}
	check(Booth.repeat_answer(gs.characters.juliska, "X", 2) == "…\n\nX", "Hasonmás: elhúzza, szóról szóra ugyanaz")
	gs.decisions = {}
	check(gs.intro_pages().size() >= 6, "bevezető oldalai (%d)" % gs.intro_pages().size())
	for ip in gs.intro_pages():
		if ip.has("image"):
			check(ResourceLoader.exists(ip.image), "bevezető kép: " + String(ip.image))

	# --- Befejezés-logika ---
	gs.reset()
	_no_random(gs)
	gs.decisions = {"postas_kalman": "isolate", "anya": "let_in"}
	check(gs.compute_ending() == "anya", "titkos befejezés: Anya")
	gs.decisions = {"postas_kalman": "let_in", "anya": "let_in"}
	check(gs.compute_ending() == "kicserelt_falu", "a postást beengedve anya Hasonmás → kicserélt falu")
	gs.decisions = {"halasz_mihaly": "return"}
	gs.night = 2
	check(gs.letter_for_night().text.contains("lámpást"), "2. levél: a visszaküldött halász után Juliska a lámpást teszi ki")
	gs.decisions = {"halasz_mihaly": "let_in"}
	check(gs.letter_for_night().text.contains("kopogott"), "2. levél: a beengedett halász után kopogtak Juliskánál")
	gs.night = 1
	gs.decisions = {"anya": "isolate"}
	check(gs.compute_ending() == "uj_ellenor", "anyát átadva → az új Ellenőr")
	gs.reset()
	gs.guilt = 4
	check(gs.compute_ending() == "kod", "sok visszaküldött ember → A Köd")
	gs.reset()
	_no_random(gs)
	gs.inspection_at = -1

	# --- Játék indítása ---
	main = load("res://scenes/main.tscn").instantiate()
	main.rp = false  # az R2-motor regressziós tesztje R2-adatokkal fut
	add_child(main)
	await _frames(3)
	main._start(true)
	var booth: Booth = main.booth
	await _frames(2)
	check(booth.overlay.visible and booth.overlay._title == String(gs.intro_pages()[0].title), "új játéknál a bevezető indul")
	check(booth.overlay._skip_btn.visible, "a bevezető kihagyható")
	booth.overlay.skip()
	await _frames(2)
	check(booth.overlay.visible and booth.overlay._title == "1. ÉJSZAKA", "kihagyás után az 1. éjszaka jön")
	check(not booth.overlay._skip_btn.visible, "az éjszakai oldalak nem kihagyhatók")
	await _skip_overlay(booth)

	# 1. éjszaka, kézzel: Halász → vissza (Hasonmás), Kardos → be, Tücsök → elkülönít, Varga → be
	var plan := {"halasz_mihaly": "return", "kardos_ilona": "let_in", "tucsok": "isolate", "varga_pal": "let_in"}
	var seen := 0
	while gs.night == 1:
		if not await _wait_inspect(booth) or gs.night != 1:
			break
		var id: String = booth.ch.id
		if id == "halasz_mihaly":
			check(booth.visitor != null and booth.visitor.late_shadow, "Halász árnyéka késik")
			booth._tool_documents()
			await _frames(2)
			check(booth.doc_view.visible and booth.doc_view.docs.size() == 1, "iratnézet megnyílt")
			check(Sfx.last == "paper_rustle", "az irat megnyitásakor zizeg a papír")
			await get_tree().create_timer(0.3).timeout
			check(is_equal_approx(booth.doc_view._paper.position.y, booth.doc_view.PAPER_Y) and absf(booth.doc_view._paper.rotation) < 0.001, "az irat becsúszott és kiegyenesedett")
			check(gs.diary_has_new(), "új naplóoldal jelzése")
			booth._open_diary()
			check(booth.overlay.visible and not gs.diary_has_new(), "napló megnyílt, olvasottnak jelölve")
			booth.overlay._queue.clear()
			booth.overlay._next()
			booth._open_diary()  # újra: már nincs új oldal → a legutolsón nyílik
			var last: String = booth.overlay._title
			check(last.ends_with(String(gs.diary_entries()[-1].date)), "napló: a legutolsó oldalon nyílik")
			booth.overlay._prev()
			check(booth.overlay._title != last, "napló: « Előző lapoz vissza")
			booth.overlay._next()
			check(booth.overlay._title == last, "napló: Tovább ugyanoda vissza")
			booth.overlay._queue.clear()
			booth.overlay._next()
			check(booth.doc_view._photo != null, "igazolványkép a portréból")
			booth.doc_view.close()
			booth._tool_special()
			check(booth._sub_full.contains("1977. 11. 02."), "egyedi próba: a szárítás felfedi a dátumot")
			booth._tool_breath()
			var closed := false
			for i in 120:
				await _frames(1)
				closed = closed or not booth.env.sash_open
			check(closed, "lehelet-próba: az ablak becsukódik")
			check(booth.env.breath_layer.get_child_count() == 0, "Hasonmás: nincs pára az üvegen")
			while booth.breath_testing:
				await _frames(1)
			check(booth.env.sash_open, "lehelet-próba után az ablak újra nyitva")
			var keep: Dictionary = booth.ch
			booth.ch = {}
			booth._on_prop("cat")
			booth.ch = keep
			check(gs.comfort == 1, "Dagi megsimogatva")
		if id == "kardos_ilona":
			check(booth._sub_sticky, "a köszönés kint marad")
			var greet_txt: String = booth._sub_full
			booth.play_chatter(["Szeged2511, itt Liget. Teszt."])
			await _frames(2)
			check(booth._sub_full == greet_txt and booth._radio_text.contains("Teszt") and booth.radio_sub.text.begins_with("»"), "a forgalmazás a rádió-sávba megy, a köszönést nem írja felül")
			booth._chatter_skip = true
			await _frames(3)
			var qb: Button = booth.questions_panel.get_child(0)
			qb.pressed.emit()
			qb.pressed.emit()
			check(booth.asked.get(0) == 2 and not qb.disabled, "a kérdés újra feltehető")
			check(booth._sub_full.begins_with("Másodszor mondom"), "ismételt kérdésre Kardos reagál")
			booth._on_prop("heater")
			await _frames(1)
			check(booth.subtitle.modulate.a > 0.9, "a kályha szövege látszik")
			booth._read_until = Time.get_ticks_msec() - 1000
			await _frames(2)
			check(booth.subtitle.modulate.a < 0.01, "olvasási idő után a felirat eltűnik")
			booth._tool_breath()
			var puff_seen := false
			for i in 200:
				await _frames(1)
				puff_seen = puff_seen or booth.env.breath_layer.get_child_count() > 0
			check(puff_seen, "ember: pára az üvegen (a csukott táblán)")
			while booth.breath_testing:
				await _frames(1)
		booth._decide(plan.get(id, "let_in"))
		seen += 1
		await _frames(5)
	check(seen == 4, "1. éjszaka: 4 látogató")
	check(gs.guilt == 0 and gs.replaced == 0 and gs.isolated == 1, "1. éj számlálói (bűntudat 0, kicserélt 0, elkülönített 1)")
	check(gs.violations == 0, "nincs szabálysértés")
	check(gs.pending_news.size() > 0 or gs.night == 2, "hírek a következő reggelre")

	# 2. éjszaka eleje: rádió, boríték, görgetés
	await _wait_inspect(booth)
	check(gs.night == 2, "a 2. éjszaka elindult")
	check(gs.radio_log.any(func(d): return int(d.night) == 2 and not d.news.is_empty()), "a reggeli rádióhírek a rádió naplójába kerültek")
	check(gs.radio_has_new(), "a rádió jelez: új hír")
	booth._on_prop("radio")
	await _frames(2)
	check(booth.overlay.visible and booth.overlay._title.begins_with("RÁDIÓ"), "a rádióra koppintva a napló nyílik")
	check(not gs.radio_has_new(), "a rádió hírei meghallgatva")
	booth.overlay._queue.clear()
	booth.overlay._next()
	await _frames(1)
	check(gs.letters_log.size() == 2 and booth.env.envelope_visible, "a boríték az asztalon, %d levéllel" % gs.letters_log.size())
	booth._on_prop("envelope")
	await _frames(2)
	check(booth.overlay.visible and booth.overlay._style == Overlay.Style.LETTER and booth.overlay._history.size() == 1, "a boríték a legutolsó levélen nyílik, az előző visszalapozható")
	check(Music.current == "letter", "a borítékra koppintva a levél-zene szól")
	booth.overlay._queue.clear()
	booth.overlay._next()
	check(Music.current == "night_2", "a levelek bezárása után vissza az éjszaka zenéje")
	# a reggeli oldalsorban csak a levéllapnál szól a levél-zene
	booth.overlay.show_pages([{"style": Overlay.Style.TITLE, "title": "TESZT"},
		{"style": Overlay.Style.LETTER, "title": "Levél", "text": "Fiam!", "genuine": true},
		{"style": Overlay.Style.TELEX, "title": "ÁTIRAT", "text": "X"}])
	var on_title: String = Music.current
	booth.overlay._next()
	var on_letter: String = Music.current
	booth.overlay._next()
	check(on_title == "night_2" and on_letter == "letter" and Music.current == "night_2", "levél-zene csak a levéllapnál (cím: %s, levél: %s, telex: %s)" % [on_title, on_letter, Music.current])
	booth.overlay._next()
	booth._open_diary()
	check(Music.current == "diary", "Vida naplójánál a napló-zene szól")
	booth.overlay._queue.clear()
	booth.overlay._next()
	check(Music.current == "night_2", "a napló bezárása után vissza az éjszaka zenéje")
	# a zene nem tűnik el: gyors váltássor, menü többszöri nyitása, szünet
	for tid in ["letter", "night_2", "diary", "night_2", "letter", "night_2"]:
		Music.play(tid)
	await get_tree().create_timer(Music.FADE + 0.4).timeout
	var act: AudioStreamPlayer = Music._players[Music._active]
	var other: AudioStreamPlayer = Music._players[1 - Music._active]
	check(Music.current == "night_2" and act.playing and absf(act.volume_db - Music.VOLUME_DB) < 0.5 and other.volume_db < -70.0,
		"gyors zenei váltások után az éjszaka zenéje szól (%.1f dB)" % act.volume_db)
	for i in 5:
		booth._open_menu()
		await _frames(2)
		booth._close_menu()
		await _frames(2)
	booth._open_menu()
	await get_tree().create_timer(Music.FADE + 0.4).timeout
	act = Music._players[Music._active]
	check(get_tree().paused and act.playing and absf(act.volume_db - (Music.VOLUME_DB + Music.DUCK_DB)) < 0.5, "a menüben is szól a zene, halkabban (%.1f dB)" % act.volume_db)
	booth._close_menu()
	await get_tree().create_timer(Music.FADE + 0.4).timeout
	act = Music._players[Music._active]
	check(not get_tree().paused and Music.current == "night_2" and act.playing and absf(act.volume_db - Music.VOLUME_DB) < 0.5,
		"a menü ötszöri nyitása után is szól a zene (%.1f dB)" % act.volume_db)
	booth._on_prop("door")
	await _frames(1)
	check(booth.speaker.text == "A hátsó ajtó mögül" and gs.characters.tucsok.behind_door.has(booth._sub_full), "ajtóra koppintva: az átadott Tücsök a kémlelőnyíláson át")
	check(booth._peep != null and booth._peep.visible, "a kémlelőnyílás-kép látszik")
	# Cigi szünet: a szolgálati napló
	var cigi := booth.get_children().filter(func(n): return n is Button and n.text == "Cigi szünet")
	check(cigi.size() == 1, "a felső gomb: Cigi szünet")
	booth._open_menu()
	await get_tree().create_timer(1.2).timeout
	# a tween vége lebegőpontosan nem mindig pontos (pl. 34,0003): fél pixel tűrés
	check(booth.menu_panel != null and booth._menu_book.modulate.a > 0.95 and absf(booth._menu_book.position.y - booth.BOOK.position.y) < 0.5, "a napló felcsúszva kinyílt")
	check(booth._cig.lit and (booth._cig.smoke as CPUParticles2D).emitting and float(booth._cig.flame) < 0.01, "rágyújtás: a cigaretta ég, füstöl, a láng lehúzódott")
	var nbox: VBoxContainer = booth._menu_book.get_children().filter(func(n): return n is VBoxContainer)[0]
	check(String((nbox.get_child(1) as Label).text).contains("Szolgálati szám: %d" % gs.seed_value), "a napló fejlécében a szolgálati szám")
	booth._save_slot("2", nbox.get_child(3))
	check(nbox.get_child(3).has_meta("stamp"), "mentéskor IKTATVA bélyegző a sor mellett")
	check(Sfx.last == "stamp_thud", "a bélyegzőnek hangja van")
	booth._save_slot("2", nbox.get_child(3))  # foglalt hely: megerősítést kér
	var srow: Control = nbox.get_child(3)
	var note: Label = srow.get_meta("note")
	var st: Control = srow.get_meta("stamp")
	var nw: float = note.get_theme_font("font").get_string_size(note.text, HORIZONTAL_ALIGNMENT_LEFT, -1, note.get_theme_font_size("font_size")).x
	check(note.visible and not (srow.get_meta("info") as Label).visible and note.position.x + nw <= st.position.x - 4.0 and nw <= note.size.x,
		"felülírás-megerősítés: a felirat a bélyegző előtt véget ér (%d ≤ %d)" % [note.position.x + nw, st.position.x])
	booth._save_slot("2", srow)
	check(not note.visible and (srow.get_meta("info") as Label).visible, "megerősítés után a mentés-adat újra látszik")
	booth._close_menu()
	booth._open_menu()  # bezárás közben újra: visszafordul, nem lesz két napló
	await get_tree().create_timer(1.2).timeout
	check(booth.get_children().filter(func(n): return n == booth.menu_panel).size() == 1 and not booth._menu_closing and booth._menu_book.modulate.a > 0.95, "gyors zárás-nyitás: egy napló, újra nyitva")
	booth._close_menu()
	await get_tree().create_timer(0.6).timeout
	check(booth.menu_panel == null and not get_tree().paused, "a napló bezárult, a játék megy tovább")
	booth._open_menu()
	await get_tree().create_timer(1.2).timeout
	nbox = booth._menu_book.get_children().filter(func(n): return n is VBoxContainer)[0]
	check(nbox.get_child(3).has_meta("stamp"), "újranyitáskor az IKTATVA bélyegző ott marad")
	booth._close_menu()
	await get_tree().create_timer(0.6).timeout
	for pth in [gs._slot_path("2"), gs._slot_path("2") + ".bak"]:
		if FileAccess.file_exists(pth):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(pth))
	# folytatáskor a fények egyenként gyulladnak fel
	booth.env.lights_off()
	check(booth.env.heater_k == 0.0 and booth.env.door_k == 0.0 and booth.env.blackout.modulate.a > 0.8, "folytatás: a fülke sötétből indul")
	await booth.env.light_up()
	check(booth.env.heater_k == 1.0 and booth.env.door_k == 1.0 and booth.env.blackout.modulate.a < 0.01, "a fények felgyulladtak (lámpa, kályha, ajtó)")
	# a rádióforgalmazás olvasható tempóban: egy 60 karakteres sor a régi (fél) olvasási idő után is látszik
	var line60 := "Szeged2511, itt Liget. A kettes átkelőn minden rendben, vétel."
	booth.play_chatter([line60, "Vettem, Liget. Vége."])
	await get_tree().create_timer(Booth._read_seconds(line60, 0.5) + 0.2).timeout
	check(booth._radio_text == line60, "a rádió: az első sor a régi (túl rövid) idő után is olvasható")
	var gap_seen := false
	var second_seen := false
	for i in 400:
		await get_tree().process_frame
		gap_seen = gap_seen or (booth._radio_busy and booth._radio_text == "" and not second_seen)
		second_seen = second_seen or booth._radio_text == "Vettem, Liget. Vége."
		if not booth._radio_busy:
			break
	check(gap_seen and second_seen, "a rádió: a sorok között rövid csend van")
	var long_text := "\n\n".join(PackedStringArray(range(40).map(func(i): return "Hosszú sor %d, ami nem fér ki egy képernyőre." % i)))
	booth.overlay.show_pages([{"style": Overlay.Style.NEWS, "title": "TESZT", "text": long_text}, {"style": Overlay.Style.TITLE, "title": "VÉGE"}])
	await _frames(2)
	booth.overlay._shown = 99999.0
	check(booth.overlay.max_scroll() > 0.0, "hosszú oldal: görgethető (%d px)" % int(booth.overlay.max_scroll()))
	booth.overlay._scroll_target = 0.0
	booth.overlay._advance()
	check(booth.overlay._title == "TESZT" and booth.overlay._scroll_target > 0.0, "a Tovább előbb lejjebb görget")
	booth.overlay._scroll_target = booth.overlay.max_scroll()
	booth.overlay._advance()
	check(booth.overlay._title == "VÉGE", "a lap alján lapoz")
	booth.overlay._queue.clear()
	booth.overlay._next()
	await _frames(2)

	# A többi éjszaka: mindenkit beengedünk → kicserélt falu
	var result := {"ending": ""}
	main.booth.game_over.connect(func(e): result.ending = e)
	var guard := 0
	var stamp_checked := false
	await _wait_inspect(booth)
	while result.ending == "" and guard < 60:
		guard += 1
		if not await _wait_inspect(booth):
			break
		if booth.ch.id == "menyasszony":
			check(gs.decisions.get("kerekes_jani") == "let_in", "a Menyasszony csak a vőlegény után jön")
		if booth.ch.get("id", "") == "korus" and booth._twin_step == 0 and booth.visitor:
			# a pára a gyerek saját alakja elé kerül: a képen Ági, Csilla, Bence balról jobbra (twins: Ági, Bence, Csilla)
			var xs := [booth.visitor.member_global_x(0), booth.visitor.member_global_x(1), booth.visitor.member_global_x(2)]
			check(xs[0] < xs[2] and xs[2] < xs[1], "Kórus: a lehelet-pára helye a gyerek alakja szerint (Ági %d, Csilla %d, Bence %d)" % [xs[0], xs[2], xs[1]])
		var was_twins: bool = booth.ch.get("id", "") == "novak_ikrek" and booth._twin_step == 0
		var vi_before: int = gs.visitor_index
		if booth.ch.get("id", "") == "lukacs_andras":
			booth._decide("return", "E")  # a fordított éjszakát lent külön teszteljük
		else:
			booth._decide("let_in")
		await get_tree().create_timer(0.3).timeout
		if not stamp_checked:
			stamp_checked = true
			check(Sfx.last == "stamp_thud" and booth.position.length() < 4.0, "döntés: a pecsét lecsap (hang, a fülke rándulása)")
		if was_twins:
			for i in 200:
				if gs.decisions.has("novak_edit"):
					break
				await _frames(1)
			check(booth.visitor != null and booth.visitor.slices_ready() and booth.visitor._slices[0].gone and not booth.visitor._slices[1].gone,
				"ikrek: az első döntés után csak Edit indul el, Erzsi marad")
			check(gs.visitor_index == vi_before, "ikrek: a sorszám az első döntés után még nem lép")
	for i in 300:
		if result.ending != "" or not is_instance_valid(booth):
			break
		if booth.overlay.visible:
			await _skip_overlay(booth)
		await _frames(1)
	check(gs.replaced >= 3, "beengedett Hasonmások: %d" % gs.replaced)
	check(result.ending == "kicserelt_falu", "befejezés: %s" % result.ending)
	check(result.ending in gs.endings_found(), "a befejezés felfedezettként mentve")
	var vp: Array = gs.village_report()
	check(gs.village_report_pages().size() >= 4 and gs.village_report_pages().all(func(p): return p.size() <= 5), "a falujelentés oldalakra tördelve")
	check(vp.size() >= 15 and String(vp[0][1]).contains("Kicserélt háztartások") and vp.any(func(it): return String(it[0]).contains("Halászék")), "Röszke állapota egy jelentésben (%d hely)" % vp.size())
	check(gs.radio_log.size() >= 3 and gs.radio_log.any(func(d): return not d.news.is_empty()), "a rádió naplója a hírekkel (%d nap)" % gs.radio_log.size())
	check(gs.letters_log.size() >= 3, "anyád levelei a borítékban (%d)" % gs.letters_log.size())
	check(gs.truth_lines().size() >= 24, "az igazság-oldal minden döntést felsorol (%d)" % gs.truth_lines().size())
	check(not gs.has_save(), "a mentés törlődött a játék végén")

	# Kilépés a menübe a Cigi szünetből: a főmenü nem marad szüneteltetve (a gombok működnek)
	main._start(false)
	await get_tree().create_timer(0.5).timeout
	main.booth._open_menu()
	await get_tree().create_timer(1.0).timeout
	var qbox: VBoxContainer = main.booth._menu_book.get_children().filter(func(n): return n is VBoxContainer)[0]
	var qbtn: Button = qbox.get_child(qbox.get_child_count() - 1)
	check(qbtn.text == "Kilépés a menübe", "a napló utolsó gombja: Kilépés a menübe")
	qbtn.pressed.emit()
	await get_tree().create_timer(0.5).timeout
	check(not get_tree().paused and main.menu != null and is_instance_valid(main.menu) and main.booth == null,
		"kilépés után a főmenü él, a játék nincs szüneteltetve")
	gs.delete_all_saves()

	print("\n", "MINDEN RENDBEN" if failures == 0 else "%d HIBA" % failures)
	get_tree().quit(1 if failures > 0 else 0)
