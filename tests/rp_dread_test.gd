extends Node
## A feszültség-logika (scripts/rp/dread.gd) önellenőrzése: az enyhítők határok között maradnak
## és megfizetik az árukat, a csendes jelek soha nem ismétlődnek egymás után, egyszerre csak egy él,
## a seed determinisztikus, és minden hangjelnek van felirata.

const RpDreadScript := preload("res://scripts/rp/dread.gd")

var failed := 0


func _check(ok: bool, what: String) -> void:
	print(("  OK   " if ok else "  HIBA ") + what)
	if not ok:
		failed += 1


func _ready() -> void:
	_test_relievers()
	_test_sources()
	_test_anomalies()
	_test_determinism()
	_test_subtitles()
	_test_lowpass()
	_test_save()
	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)


func _test_relievers() -> void:
	var d := RpDreadScript.new(1)
	var r: Dictionary = d.apply_reliever("cigi", {"dread": 0, "cigs": 5, "night": 1})
	_check(r.ok and r.dread_after == 0 and r.dread_delta == 0, "nulla feszültség alá nem megy")
	r = d.apply_reliever("cigi", {"dread": 5, "cigs": 5, "night": 1})
	_check(r.dread_after == 3 and r.cigs_delta == -1 and r.kovacs_takes_booth, "cigi: -2, egy szál, Kovács viszi a pultot")
	r = d.apply_reliever("cigi", {"dread": 5, "cigs": 0, "night": 1})
	_check(not r.ok and r.dread_after == 5 and r.reason != "", "üres dobozzal nincs cigi, és nem változik semmi")
	r = d.apply_reliever("cigi", {"dread": 99, "cigs": 1})
	_check(r.dread_before == d.dread_max() and r.dread_after <= d.dread_max(), "a bemenet is a határok közé szorul")

	r = d.apply_reliever("tea", {"dread": 4, "heater_on": false})
	_check(not r.ok, "kialudt hősugárzónál nincs tea")
	r = d.apply_reliever("tea", {"dread": 4, "heater_on": true})
	_check(r.ok and r.dread_after == 3, "égő hősugárzónál a tea -1")

	r = d.apply_reliever("kovacs_beszelgetes", {"dread": 4, "kovacs_at_booth": true, "night": 2})
	_check(not r.ok, "Kováccsal nem lehet beszélgetni, amíg a pultnál van")
	r = d.apply_reliever("kovacs_beszelgetes", {"dread": 4, "kovacs_trust": 8, "night": 2})
	_check(r.ok and r.extra.story_tier == 2, "magas bizalomnál többet mesél")
	r = d.apply_reliever("kovacs_beszelgetes", {"dread": 4, "kovacs_trust": 1, "night": 1})
	_check(not r.ok, "az 1. éjszakán Kovács még nincs feloldva")

	r = d.apply_reliever("radio", {"dread": 4, "night": 5})
	_check(r.ok and r.flags.get("radio_on", false) and "quiet" in r.masks, "a rádió elnyomja a halk hangokat")
	r = d.apply_reliever("radio", {"dread": 4, "night": 5, "flags": {"radio_on": true}})
	_check(not r.ok, "a már szóló rádió nem enyhít újra")

	r = d.apply_reliever("villanylampa", {"dread": 4})
	_check(r.ok and r.flags.get("window_reflects", false), "villanynál tükröződik az ablak")

	r = d.apply_reliever("telefon_haza", {"dread": 6, "night": 8})
	_check(r.ok and r.meters.get("osztaly", 0) == 1 and r.extra.answered_by in ["erika", "kettes"], "telefon: az Osztály lehallgatja")

	r = d.apply_reliever("dundi_dagi", {"dread": 4, "hasonmas_near": true})
	_check(r.ok and r.extra.get("refused", false) and r.dread_after == 5, "a kölyök nem jön oda: hasonmás a közelben")
	r = d.apply_reliever("dundi_dagi", {"dread": 4})
	_check(r.ok and r.dread_after == 3, "a kölyök odajön: -1")

	var lim := RpDreadScript.new(2)
	var last := {}
	for i in 5:
		last = lim.apply_reliever("tea", {"dread": 8, "heater_on": true})
	_check(not last.ok, "a tea éjjelente legfeljebb kétszer")
	lim.start_night()
	_check(lim.apply_reliever("tea", {"dread": 8, "heater_on": true}).ok, "új éjszakán újra van tea")


func _test_sources() -> void:
	var d := RpDreadScript.new(1)
	var r: Dictionary = d.apply_source("loves", 9)
	_check(r.dread_after == d.dread_max() and r.dread_delta == 1, "a forrás sem lép túl a maximumon")
	_check(not d.apply_source("nincs_ilyen", 3).ok, "ismeretlen forrás: hiba, nem összeomlás")


func _test_anomalies() -> void:
	var d := RpDreadScript.new(7)
	_check(d.next_anomaly(0, 10, 14).is_empty(), "alacsony feszültségnél nincs jel")
	var prev := ""
	var seen := {}
	var repeats := 0
	var shown := 0
	for i in 2000:
		var a: Dictionary = d.next_anomaly(10, 10, 14)
		if a.is_empty():
			continue
		shown += 1
		if a.id == prev:
			repeats += 1
		_check_once(d.next_anomaly(10, 10, 14).is_empty(), "egyszerre csak egy jel él", seen)
		_check_once(a.intensity == "csendes", "minden jel csendes", seen)
		prev = a.id
		seen[a.id] = true
		d.clear_anomaly()
	_check(shown > 100, "magas feszültségnél jönnek jelek (%d)" % shown)
	_check(repeats == 0, "ugyanaz a jel soha nem jön kétszer egymás után")
	_check(seen.size() == d.data.anomalies.size(), "minden jel előfordul (%d/%d)" % [seen.size(), d.data.anomalies.size()])
	for a in d.eligible_anomalies(10, 10, 2):
		_check_once(int(a.get("min_night", 1)) <= 2, "a még nem feloldott jel nem jön", seen)


## Ciklusban csak a hibát (vagy egyszer a sikert) írja ki.
func _check_once(ok: bool, what: String, _ctx: Dictionary) -> void:
	if not ok:
		_check(false, what)


func _test_determinism() -> void:
	var a := RpDreadScript.new(12345)
	var b := RpDreadScript.new(12345)
	var c := RpDreadScript.new(54321)
	var sa := _sequence(a)
	_check(sa == _sequence(b), "ugyanaz a seed ugyanazt a sorozatot adja")
	_check(sa != _sequence(c), "más seed más sorozatot ad")


func _sequence(d: RpDread) -> String:
	var out := []
	for i in 200:
		var x: Dictionary = d.next_anomaly(8, 6, 10)
		out.append(x.get("id", "-"))
		d.clear_anomaly()
		if i % 10 == 0:
			out.append(d.apply_reliever("telefon_haza", {"dread": 5, "night": 10}).extra.get("answered_by", ""))
			d.start_night()
	return ",".join(out)


func _test_subtitles() -> void:
	var d := RpDreadScript.new(1)
	for a in d.data.anomalies:
		_check(String(a.get("text", "")) != "" and d.subtitle_for(String(a.cue)) != "", "felirat és szöveg: " + String(a.id))
	var missing := []
	for r in d.data.relievers:
		if d.subtitle_for(String(r.cue)) == "":
			missing.append(r.id)
	for s in d.data.sources:
		if s.has("cue") and d.subtitle_for(String(s.cue)) == "":
			missing.append(s.id)
	for cue in d.cue_ids():
		if d.subtitle_for(cue) == "":
			missing.append(cue)
	_check(missing.is_empty(), "minden hangjelnek van felirata " + str(missing))
	_check(d.cue_masked("rp_anom_lapozas", ["quiet"]) and not d.cue_masked("rp_anom_telefon", ["quiet"]), "a rádió csak a halk hangokat nyomja el")


func _test_lowpass() -> void:
	var d := RpDreadScript.new(1)
	_check(is_equal_approx(d.lowpass_cutoff_hz(0.0), 12000.0), "köd nélkül 12 kHz")
	_check(is_equal_approx(d.lowpass_cutoff_hz(1.0), 3000.0), "sűrű ködben 3 kHz")
	_check(is_equal_approx(d.lowpass_cutoff_hz(5.0), 3000.0) and is_equal_approx(d.lowpass_cutoff_hz(-1.0), 12000.0), "a sűrűség 0..1 közé szorul")
	var mono := true
	for i in 10:
		mono = mono and d.lowpass_cutoff_hz(i / 10.0) > d.lowpass_cutoff_hz((i + 1) / 10.0)
	_check(mono and is_equal_approx(d.lowpass_cutoff_hz(0.5), 6000.0), "monoton, logaritmikus (félúton 6 kHz)")


func _test_save() -> void:
	var a := RpDreadScript.new(99)
	for i in 30:
		a.next_anomaly(9, 9, 14)
		a.clear_anomaly()
	a.apply_reliever("tea", {"heater_on": true, "dread": 5})
	var b := RpDreadScript.new(0)
	b.from_dict(JSON.parse_string(JSON.stringify(a.to_dict())))
	_check(_sequence(a) == _sequence(b), "mentés után ugyanúgy folytatódik a sorozat")
