extends Node
## Globális állapot: adatok (karakterek, éjszakák), rejtett számlálók,
## döntések naplója, mentés/betöltés, befejezés kiszámítása.

signal changed

const SAVE_PATH := "user://save.json"   ## régi, egyetlen mentés (betöltéskor automatikusnak számít)
const SLOTS := ["auto", "1", "2", "3"]
const SAVE_VERSION := 3

enum Decision { LET_IN, RETURN, ISOLATE }
const DECISION_KEYS := {Decision.LET_IN: "let_in", Decision.RETURN: "return", Decision.ISOLATE: "isolate"}

var characters := {}        ## id -> Dictionary
var nights: Array = []
var endings := {}
var date_prefix := ""
var diary: Array = []
var village := {}            ## Röszke állapota (data/village.json)
var complication_types := {} ## data/complications.json
var ambiguous_notes: Array = []
var radio := {}              ## data/radio.json (hívójelek, forgalmazások)
var fragments: Array = []    ## a befejezések feltételes töredékei (data/nights.json)
var reviews := {}            ## szolgálati értékelés szövegei
var scenes: Array = []       ## rövid jelenetek pecsét nélkül (data/nights.json → scenes)

# --- Futó állapot (mentésre kerül) ---
var night := 1
var visitor_index := 0
var quota_left := 2
var replaced := 0           ## beengedett Hasonmások
var guilt := 0              ## visszaküldött emberek
var isolated := 0           ## Ellenőrnek átadottak (összesen)
var violations := 0         ## szabálysértések (az Ügyelet szerint)
var comfort := 0            ## Dagi simogatása (tompítja a bűntudatot)
var cat_fed := false
## Visszairányítás okai (a valódi megtagadási okok mintájára)
const REASONS := {"A": "nincs úti okmánya", "B": "lejárt vagy érvénytelen okmány",
	"C": "hamis vagy hamisított okmány", "E": "Hasonmás-gyanú",
	"F": "körözött vagy kitiltott személy"}

var decisions := {}
var reasons := {}            ## char_id -> visszairányítás oka (A–E)
var pending_telex: Array = []  ## reggel az Ügyelet telexén         ## char_id -> "let_in" | "return" | "isolate"
var pending_news: Array = []  ## a következő éjszaka elején felolvasandó hírek
var tutorial_seen := {}
var seed_value := 0          ## a játék sorsolásainak alapja (körülmények, UV, ellenőrzés)
## Játék közbeni véletlen (forgalmazás, reakciók, kályha): a seedből, az állapota mentődik,
## így egy hiba a „szolgálati számmal” visszajátszható.
var rng := RandomNumberGenerator.new()
var complications := {}      ## char_id -> {type, detail}
var seeded_hasonmas := {}    ## char_id -> bool: játékonként sorsolt kilét (pl. Vida)
var uv_override := {}        ## char_id -> "runs" | "dry" | "smear"
var stained := {}            ## char_id -> true: vízfoltos irat
var note_override := {}      ## char_id -> új irat-megjegyzés ("" = nincs)
var radio_log: Array = []    ## [{night, date, news: [], chatter: [[sor, …], …]}]
var letters_log: Array = []  ## [{title, text, genuine}]
var heard_specials: Array = []
var inspection_at := -1      ## ennél a látogatónál jelenti be a rádió (burkoltan) az ellenőrzést
var inspection_left := 0     ## ennyi döntést figyel még az Ügyelet
var inspection_ok := true
var last_inspection := ""    ## "" | "violation" | "ok" – a fülke ebből tudja, mit mondjon a rádió
var night_started := false   ## az éjszaka eleji oldalak már lementek (mentés közben)
var flags := {}              ## történet-jelzők (pl. molnar_lie, molnar_truth)
var village_override := {}   ## char_id -> a falu-sor helyett ez (pl. nem született jelentés)
var violation_level := 0     ## 0: –, 1: figyelmeztetés (3+), 2: fegyelmi (5+)
var inspections_total := 0
var inspections_ok := 0

var touch_enabled := false
var memories := {}           ## a játékos emlékei (data/memories.json): amit egy Hasonmásnak elárulsz, elveszett bizonyíték
var reversed_text := {}      ## a fordított éjszaka szövegei
const REVERSED_NEED := 4     ## ennyi bizonyíték kell (5 emlék + 1 döntés + Dagi közül), hogy a hasonmásod visszaengedjen
const DAGI_TRUST := 3        ## ennyi simogatás után Dagi felismer a ködből is

# --- Nyelv -------------------------------------------------------------------
## A szövegek nyelve: "hu" (data/*.json) vagy "en" (data/en/*.json, azonos szerkezettel).
## A felületi szövegek tr()-rel mennek: a magyar szöveg a kulcs, az angol a data/en/ui.json-ban.
const LANGS := ["hu", "en"]
const SETTINGS_PATH := "user://settings.json"
const MARKERS := {"hu": {"radio": "RÁDIÓ:", "transcript": "ÁTIRAT:"}, "en": {"radio": "RADIO:", "transcript": "TRANSCRIPT:"}}
var lang := "hu"
var lang_chosen := false   ## a játékos választott-e már nyelvet (az első induláskor kérdezzük)
var _ui_tr: Translation


func _ready() -> void:
	touch_enabled = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	_load_settings()
	_apply_language()


## A rendszer nyelve alapján javasolt nyelv (az első választásnál ez van kiemelve).
static func system_lang() -> String:
	return "hu" if OS.get_locale_language() == "hu" else "en"


func _load_settings() -> void:
	lang = system_lang()
	if FileAccess.file_exists(SETTINGS_PATH):
		var d = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS_PATH))
		if d is Dictionary and String(d.get("lang", "")) in LANGS:
			lang = String(d.lang)
			lang_chosen = true
		if d is Dictionary:
			prop_names_always = d.get("prop_names", false) == true


func set_language(l: String) -> void:
	lang = l if l in LANGS else "hu"
	lang_chosen = true
	_write_settings()
	_apply_language()


## Rautópálya: a fülke tárgyainak neve mindig látszik-e (alapból csak rámutatáskor).
var prop_names_always := false


func set_prop_names_always(on: bool) -> void:
	prop_names_always = on
	_write_settings()


func _write_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"lang": lang, "prop_names": prop_names_always}))
		f.close()


func _apply_language() -> void:
	if _ui_tr:
		TranslationServer.remove_translation(_ui_tr)
		_ui_tr = null
	if lang == "en":
		_ui_tr = Translation.new()
		_ui_tr.locale = "en"
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/en/ui.json"))
		if d is Dictionary:
			for k in d:
				if not String(k).begins_with("_"):
					_ui_tr.add_message(String(k), String(d[k]))
		TranslationServer.add_translation(_ui_tr)
	TranslationServer.set_locale(lang)
	_load_data()


## Rautópálya-mód: az éjszakák és az átkelők a data/rp/ mappából jönnek (a main kapcsolja be);
## a tesztek és az R2-szimuláció R2-módban futnak.
var rp_mode := false
const RP_FILES := ["characters.json", "nights.json"]


func set_rp_mode(on: bool) -> void:
	rp_mode = on
	_load_data()


## Egy adatfájl az aktuális nyelven (ha nincs angol párja, a magyar).
func data_path(file: String) -> String:
	if rp_mode and file in RP_FILES and FileAccess.file_exists("res://data/rp/" + file):
		return "res://data/rp/" + file
	var en := "res://data/en/" + file
	return en if lang == "en" and FileAccess.file_exists(en) else "res://data/" + file


static func marker(kind: String) -> String:
	return String(MARKERS[GameState.lang][kind])


func _load_data() -> void:
	characters = {}
	var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(data_path("characters.json")))
	for ch in c.characters:
		characters[ch.id] = ch
	var n: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(data_path("nights.json")))
	nights = n.nights
	if rp_mode:
		for nd in nights:  # a szabálylapon a teljes aktív lista áll, nem csak az aznapi újdonság
			if nd.has("rules_active"):
				nd.rules = nd.rules_active
	# shortcut: az I. felvonásnak még nincsenek saját befejezései, az R2-éit tartjuk meg; a III. felvonásnál cseréljük
	endings = n.get("endings", JSON.parse_string(FileAccess.get_file_as_string("res://data/nights.json")).endings)
	fragments = n.get("ending_fragments", [])
	reviews = n.get("reviews", {})
	scenes = n.get("scenes", [])
	date_prefix = n.date_prefix
	diary = JSON.parse_string(FileAccess.get_file_as_string(data_path("vida_naplo.json"))).entries
	village = JSON.parse_string(FileAccess.get_file_as_string(data_path("village.json"))).places
	var cj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(data_path("complications.json")))
	complication_types = cj.types
	ambiguous_notes = cj.ambiguous_notes
	radio = JSON.parse_string(FileAccess.get_file_as_string(data_path("radio.json")))
	var mj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(data_path("memories.json")))
	memories = mj.memories
	reversed_text = mj.reversed


func reset() -> void:
	night = 1
	visitor_index = 0
	replaced = 0
	guilt = 0
	isolated = 0
	violations = 0
	comfort = 0
	cat_fed = false
	decisions = {}
	pending_news = []
	reasons = {}
	pending_telex = []
	tutorial_seen = {}
	radio_log = []
	letters_log = []
	heard_specials = []
	inspection_left = 0
	inspection_ok = true
	last_inspection = ""
	night_started = false
	flags = {}
	village_override = {}
	violation_level = 0
	inspections_total = 0
	inspections_ok = 0
	quota_left = night_data().quota
	Duty.reset()
	roll(randi())
	changed.emit()


## A játék véletlen elemei egy seedből: ugyanaz a seed ugyanazt adja (mentés, tesztek).
func roll(s: int) -> void:
	seed_value = s
	rng.seed = s * 31 + 7
	complications = {}
	uv_override = {}
	stained = {}
	note_override = {}
	var rng := RandomNumberGenerator.new()
	rng.seed = s
	seeded_hasonmas = {}
	for id in characters:
		if characters[id].get("human_seeded", false):
			seeded_hasonmas[id] = absi(hash(str(s) + id)) % 2 == 0
	# csoport (a Kórus): pontosan egy tagja Hasonmás, sorsolva
	var groups := {}
	for id in characters:
		var g := String(characters[id].get("human_seeded_group", ""))
		if g != "":
			if not groups.has(g):
				groups[g] = []
			groups[g].append(id)
	for g in groups:
		var members: Array = groups[g]
		members.sort()
		var grng := RandomNumberGenerator.new()
		grng.seed = s + g.hash()
		var pick: String = members[grng.randi() % members.size()]
		for m in members:
			seeded_hasonmas[m] = m == pick
	# 0/b: éjszakánként 1–2 körülmény a sorsolható utazókra
	var kinds: Array = complication_types.keys()
	kinds.sort()
	for n in range(1, nights.size()):
		var pool := []
		for id in characters:
			var c: Dictionary = characters[id]
			if int(c.night) == n and not c.get("no_complication", false) and c.get("visit", true) and not c.get("documents", []).is_empty():
				pool.append(id)
		pool.sort()
		# egyetlen jelöltnél csak minden második játékban (különben mindig ő kapná, pl. Pap Lőrinc)
		var count := mini(pool.size(), 1 + (1 if rng.randf() < 0.35 else 0)) if pool.size() > 1 else mini(pool.size(), 1 if rng.randf() < 0.5 else 0)
		for i in count:
			var id: String = pool.pop_at(rng.randi() % pool.size())
			var kind: String = kinds[rng.randi() % kinds.size()]
			var details: Array = complication_types[kind].get("details", [""])
			complications[id] = {"type": kind, "detail": String(details[rng.randi() % details.size()])}
	# 0/c: az UV és a pecsét nem egyértelmű jel
	var ids: Array = characters.keys()
	ids.sort()
	for id in ids:
		var c: Dictionary = characters[id]
		var x := rng.randf()
		var y := rng.randf()
		if c.get("human") is String or not c.get("visit", true):
			continue  # a döntésektől függő karakterek kimaradnak
		var h = is_hasonmas(c)
		if h == false:
			if x < 0.2:
				uv_override[id] = "runs"
				stained[id] = rng.randf() < 0.5
			elif x < 0.35:
				uv_override[id] = "smear"
		elif h == true:
			if x < 0.25:
				uv_override[id] = "dry"
			elif x < 0.45:
				uv_override[id] = "smear"
		if h == false and y < 0.2:
			note_override[id] = String(ambiguous_notes[rng.randi() % ambiguous_notes.size()])
		elif h == true and y < 0.25:
			note_override[id] = ""


# --- Lekérdezések ------------------------------------------------------

func night_data() -> Dictionary:
	return nights[clampi(night - 1, 0, nights.size() - 1)]


func has_tool(tool: String) -> bool:
	return tool in night_data().tools


func date_string() -> String:
	return date_for_day(int(night_data().day))


## „1978. november 10.” – angolul „10 November 1978” (a hónap neve az adatból: date_prefix).
func date_for_day(day: int) -> String:
	if lang == "en":
		return "%d %s 1978" % [day, date_prefix]
	return "%s %d." % [date_prefix, day]


## A ma éjjeli rövid jelenetek (pl. Edit visszatér, Ádám anyja), még le nem játszottak.
func scenes_for_night(n: int) -> Array:
	var out := []
	for sc in scenes:
		if int(sc.night) != n or flags.get("scene_" + String(sc.id), false):
			continue
		if sc.get("requires", []).all(func(c): return _cond_ok(c)):
			out.append(sc)
	return out


## Az adott éjszaka látogatói, sorrendben. A feltételes karakterek
## (pl. a Menyasszony csak akkor jön, ha a vőlegényt beengedted) kimaradhatnak.


## Melyik éjjel jön: a zöld kabátos (az Ügyelet) hamarabb érdeklődik, ha sokakat átadtál.
func visit_night(ch: Dictionary) -> int:
	if ch.get("id", "") == "zold_kabatos" and flags.get("zold_early", false):
		return 4
	return int(ch.night)


func visitors_for_night(n: int) -> Array:
	var out := []
	if n == nights.size() and reversed_active():
		return out  # fordított éjszaka: ma te állsz a ködben, utazó nem jön
	for id in characters:
		var ch: Dictionary = characters[id]
		if visit_night(ch) != n or not ch.get("visit", true):
			continue
		if ch.has("requires"):
			# "requires": "id" = csak ha beengedted; {"char", "decisions"} = ha ezek egyikét döntötted
			var rq = ch.requires
			var need: Array = rq.decisions if rq is Dictionary else ["let_in"]
			if decisions.get(rq.char if rq is Dictionary else rq, "") not in need:
				continue
		out.append(ch)
	return out


func current_visitor() -> Dictionary:
	var v := visitors_for_night(night)
	if visitor_index < v.size():
		return visitor_view(v[visitor_index])
	return {}


## A karakter úgy, ahogy ebben a játékban az ablakhoz ér: a sorsolt körülménnyel,
## irat-megjegyzéssel, vízfolttal. A döntés az azonosító szerint megy.
func visitor_view(ch: Dictionary) -> Dictionary:
	var v: Dictionary = ch.duplicate(true)
	if v.get("human") is String and is_hasonmas(v) == true:  # kánon szerinti hasonmás: a változat-mezők
		for key in ["documents", "prompt", "hint", "outcomes"]:
			if v.has(key + "_if_hasonmas"):
				v[key] = v[key + "_if_hasonmas"]
		if v.has("greeting_hasonmas"):
			v.greeting = v.greeting_hasonmas
	var docs: Array = v.get("documents", [])
	if note_override.has(v.id) and not docs.is_empty():
		docs[docs.size() - 1].note = note_override[v.id]
	if stained.get(v.id, false):
		for d in docs:
			d["stained"] = true
	var cp: Dictionary = complications.get(v.id, {})
	if not cp.is_empty():
		var t: Dictionary = complication_types[cp.type]
		if t.has("greeting"):
			v.greeting = String(v.greeting) + " " + String(t.greeting)
		match String(cp.type):
			"iratok_elvesztek":
				v.documents = []
			"lejart":
				if not docs.is_empty():
					var parts := String(docs[0].valid).split(".", false)
					docs[0].valid = "1977. %s. %s." % [parts[1].strip_edges() if parts.size() > 1 else "10", parts[2].strip_edges() if parts.size() > 2 else "01"]
			"hamis_engedely":
				if not docs.is_empty():
					docs[0].note = String(t.note)
	return v


## Igaz, ha a karakter Hasonmás. null = kétértelmű (Vida).
func intro_pages() -> Array:
	var d = JSON.parse_string(FileAccess.get_file_as_string(data_path("intro.json")))
	return d.pages if d is Dictionary else []


func is_hasonmas(ch: Dictionary):
	if seeded_hasonmas.has(ch.get("id", "")):
		return seeded_hasonmas[ch.id]
	var h = ch.get("human")
	if h is String and h == "depends:canon":  # Rautópálya: az R2 kánonja dönti el (Kardos Ilona)
		return bool(ch.get("canon_hasonmas", {}).get(Duty.canon, false))
	if h is String and h.begins_with("depends:"):
		var dep: String = h.substr(8)
		return decisions.get(dep, "") == "let_in"
	if h is String and h.begins_with("same_as:"):  # ugyanaz a kilét, mint a másiké (Pintér Margit = Vida)
		return is_hasonmas(characters.get(h.substr(8), {}))
	if h == null:
		if ch.has("twin_hasonmas"):
			return true  # az ikrek egyike Hasonmás
		return null
	return not bool(h)


func tells(ch: Dictionary) -> Dictionary:
	var t: Dictionary
	if ch.has("tells"):
		t = ch.tells.duplicate()
	else:
		var h = is_hasonmas(ch)
		t = (ch.tells_if_hasonmas if h else ch.tells_if_human).duplicate()
	if uv_override.has(ch.id):
		t.uv = uv_override[ch.id]
	return t


func complication(ch: Dictionary) -> Dictionary:
	return complications.get(ch.id, {})


## Körözött (elfogatóparancs): elkülönítendő.
func is_wanted(ch: Dictionary) -> bool:
	if ch.get("wanted", false):
		return true
	if complication(ch).get("type", "") == "elfogato":
		return true
	var w: Array = night_data().get("env", {}).get("wanted", [])
	return ch.id in w


## Van-e érvényes irata az aktuális dátum szerint?
func documents_valid(ch: Dictionary) -> bool:
	var docs: Array = ch.get("documents", [])
	if docs.is_empty():
		return false
	var today := 19781100 + int(night_data().day)
	for d in docs:
		var v := _date_num(String(d.valid))
		if v > 0 and v < today:
			return false
	return true


func _date_num(s: String) -> int:
	var digits := []
	for part in s.replace(".", " ").split(" ", false):
		if part.is_valid_int():
			digits.append(int(part))
	if digits.size() < 3:
		return 0
	return digits[0] * 10000 + digits[1] * 100 + digits[2]


func isolate_cost(ch: Dictionary) -> int:
	if ch.id == "korus":
		return 3
	return 1


# --- Döntés ----------------------------------------------------------------

## Az Ügyelet által ellenőrizhető, igaz visszairányítási okok.
func true_reasons(ch: Dictionary) -> Array:
	var out := []
	var cp_type: String = complication(ch).get("type", "")
	var docs: Array = ch.get("documents", [])
	if docs.is_empty():
		out.append("A")
	elif not documents_valid(ch):
		out.append("B")
	if cp_type == "hamis_engedely":
		out.append("C")
	if is_wanted(ch) or cp_type == "kitiltas":
		out.append("F")
	return out


## E (Hasonmás-gyanú): mérlegelésen alapuló ok (a próbák alapján), az Ügyelet nem ellenőrizheti,
## ezért visszairányításnál mindig elfogadott. (A korábbi D – „az utazás célja nem igazolt” – semmihez
## nem kötődött, ezért kivettük; a régi mentésekben E-nek számít.)
const JUDGEMENT_REASONS := ["E"]


## Döntési rangsor: az első érvényes szabály dönt. Visszaadja a szabálysértés átirat-sorát,
## vagy "", ha a döntés szabályos (vagy az Ügyelet nem tudja ellenőrizni).
func rule_violation(ch: Dictionary, key: String, reason: String) -> String:
	var name_up := String(ch.name).to_upper()
	var cp_type: String = complication(ch).get("type", "")
	var treas := true_reasons(ch)
	var false_reason := reason in ["A", "B", "C", "F"] and reason not in treas
	# 0. Molnár őrnagy: ha Ádámot beengedted, nem tartóztathatod fel
	if ch.id == "molnar_ornagy" and decisions.get("feher_adam", "") == "let_in" and key != "let_in":
		return tr("KATONAI KERESÉS AKADÁLYOZVA %s") % name_up
	# 1. körözött: elkülönítés; keret nélkül visszairányítás F okkal
	if is_wanted(ch):
		match key:
			"isolate": return ""
			"let_in": return tr("KÖRÖZÖTT SZEMÉLY BELÉPTETVE %s") % name_up
			"return":
				if quota_left < isolate_cost(ch) and reason == "F":
					return ""
				return tr("KÖRÖZÖTT SZEMÉLY VISSZAIRÁNYÍTVA %s ELKÜLÖNÍTENDŐ LETT VOLNA") % name_up
	# 2. kitiltott: visszairányítás, bármely igaz okkal
	if cp_type == "kitiltas":
		match key:
			"let_in": return tr("KITILTOTT SZEMÉLY BELÉPTETVE %s") % name_up
			"isolate": return tr("KITILTOTT SZEMÉLY ELKÜLÖNÍTVE %s VISSZAIRÁNYÍTANDÓ LETT VOLNA") % name_up
			"return": return "" if reason in treas or reason in JUDGEMENT_REASONS else tr("AZ INDOKLÁS NEM FELEL MEG A TÉNYEKNEK")
	# 3. eltűnt személy: beléptetendő, akkor is, ha az irata hibás
	if cp_type == "eltunt":
		match key:
			"let_in": return ""
			"return": return tr("ELTŰNT SZEMÉLY VISSZAIRÁNYÍTVA %s") % name_up
			"isolate": return tr("ELTŰNT SZEMÉLY ELKÜLÖNÍTVE %s") % name_up
	# 4. irathiba: visszairányítás (igaz okkal) vagy elkülönítés; beléptetés tilos
	var doc_fault := treas.has("A") or treas.has("B") or treas.has("C")
	if doc_fault:
		match key:
			"let_in":
				var why := tr("NINCS ÚTI OKMÁNY") if treas.has("A") else (tr("LEJÁRT OKMÁNY") if treas.has("B") else tr("HAMISÍTOTT ENGEDÉLY"))
				return tr("SZABÁLYTALAN BELÉPTETÉS %s – %s") % [name_up, why]
			"isolate": return ""
			"return": return "" if reason in treas or reason in JUDGEMENT_REASONS else tr("AZ INDOKLÁS NEM FELEL MEG A TÉNYEKNEK")
	# 5. szabad döntés: csak az ellenőrizhető, de hamis ok számít
	if key == "return" and false_reason:
		return tr("AZ INDOKLÁS NEM FELEL MEG A TÉNYEKNEK")
	return ""


## Rögzíti a döntést, frissíti a számlálókat, és visszaadja a következmény-szöveget.
## advance=false: ugyanannál a látogatónál még jön döntés (az ikrek első nővére).
func decide(ch: Dictionary, d: Decision, reason := "E", advance := true) -> String:
	var key: String = DECISION_KEYS[d]
	var h = is_hasonmas(ch)
	var broke := rule_violation(ch, key, reason)   ## döntésenként legfeljebb egy szabálysértés
	decisions[ch.id] = key
	var name_up := String(ch.name).to_upper()
	match d:
		Decision.LET_IN:
			if h == true:
				replaced += 1
		Decision.RETURN:
			if h == false:
				guilt += 1  # a Köd nem nézi a papírt
			reasons[ch.id] = reason
			var wrong := broke == tr("AZ INDOKLÁS NEM FELEL MEG A TÉNYEKNEK")
			pending_telex.append(tr("VISSZAIRÁNYÍTVA %s – %s%s") % [name_up, tr(REASONS.get(reason, REASONS.E)).to_upper(),
				"\n" + broke if wrong else ""])
			if wrong:
				broke = "-"
		Decision.ISOLATE:
			isolated += isolate_cost(ch)
			quota_left -= isolate_cost(ch)
			if rp_mode:  # jelentésköteles: a szolgálat végén az ügyeleti szobában be kell adni
				Duty.log_incident("isolate", {
					"known": {"esemeny": "atkelo_elkulonitve", "intezkedes": "fogdaba", "erintett": ch.id},
					"labels": {"erintett": {ch.id: String(ch.name)}}})
	# szabálysértés; ellenőrzés alatt duplán számít
	last_inspection = ""
	if broke != "":
		violations += 2 if inspection_left > 0 else 1
		if broke != "-":
			pending_telex.append(broke)
	if inspection_left > 0:
		if broke != "":
			inspection_ok = false
			last_inspection = "violation"
		inspection_left -= 1
		if inspection_left == 0:
			inspections_total += 1
			if inspection_ok:
				inspections_ok += 1
				violations = maxi(violations - 1, 0)
				last_inspection = "ok"
	if ch.id == "molnar_ornagy":
		_molnar_consequence(key)
	if ch.id == "pinter_margit" and key == "let_in":
		tutorial_seen["pinter_let_in"] = true  # a 7. éjjel előkerül Vida kitépett naplólapja
	var text: String = outcome_text(ch, key)
	if text != "" and text != "ENDING":
		pending_news.append({"id": ch.id, "name": ch.name, "text": text})
	if advance:
		visitor_index += 1
	changed.emit()
	return text


## A döntés reggeli híre: outcome_variants (feltételhez kötve, pl. a pár sorsa) → outcomes_if_hasonmas /
## outcomes_if_human (a kilét szerint) → outcomes.
func outcome_text(ch: Dictionary, key: String) -> String:
	for v in ch.get("outcome_variants", []):
		var conds: Array = v["if"] if v["if"] is Array else [v["if"]]
		if String(v.decision) == key and conds.all(func(c): return _cond_ok(c)):
			return String(v.text)
	var h = is_hasonmas(ch)
	var alt := "outcomes_if_hasonmas" if h == true else ("outcomes_if_human" if h == false else "")
	if alt != "" and ch.get(alt, {}).has(key):
		return String(ch[alt][key])
	return String(ch.outcomes.get(key, ""))


## Az éjszaka átirata: a "telex_drop_if" sorai kimaradnak, ha az ügy már lezárult
## (pl. a körözött személyt átadtad), különben a körözési lista ellentmondana a korábbi átiratnak.
func night_telex(n := -1) -> String:
	var nd: Dictionary = nights[(night if n < 0 else n) - 1]
	var lines := String(nd.get("telex", "")).split("\n")
	var drop: Dictionary = nd.get("telex_drop_if", {})
	var out := PackedStringArray()
	for l in lines:
		var conds: Array = drop.get(l, [])
		if conds.any(func(c): return _cond_ok(c)):
			continue
		out.append(l)
	return "\n".join(out)


## Ha Ádámot beengedted: Molnár jelentést ír, ha igazat mondtál; ha hazudtál vagy nem kérdezett,
## seedből 50% eséllyel kiderül másnap reggel.
func _molnar_consequence(key: String) -> void:
	if decisions.get("feher_adam", "") != "let_in" or key != "let_in":
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 4242
	var caught := rng.randf() < 0.5
	var radio_line := tr("RÁDIÓ: A katonai rendőrség Röszkén elfogta a szökött sorkatonát. Vallomása szerint a 2-es átkelőn engedték át.")
	if flags.get("molnar_truth", false):
		# őszinte voltál: a jelentés megy, de új szabálysértés nincs (Ádám beléptetése a 3. éjjel már számított)
		pending_telex.append(tr("MN 7412 JELENTÉSE: A 2-ES ÁTKELŐ KÖRÖZÖTT SZEMÉLYT BELÉPTETETT – AZ ÁTKELŐ EZT BEISMERTE"))
		flags["adam_caught"] = true
	elif flags.get("molnar_lie", false):
		if caught:
			violations += 2
			pending_telex.append(tr("HAMIS TÁJÉKOZTATÁS KATONAI SZERV RÉSZÉRE"))
			pending_news.append({"id": "", "name": "", "text": radio_line})
			flags["adam_caught"] = true
		else:
			village_override["molnar_ornagy"] = tr("Molnár őrnagy a kocsmában ül, és a térképet nézi. A szökevényt nem találták.")
	else:
		if caught:
			violations += 1
			pending_telex.append(tr("KÖRÖZÖTT SZEMÉLY ÁTENGEDÉSE UTÓLAG MEGÁLLAPÍTVA"))
			pending_news.append({"id": "", "name": "", "text": radio_line})
			flags["adam_caught"] = true
		else:
			village_override["molnar_ornagy"] = tr("Molnár őrnagy a kocsmában ül, és a térképet nézi. A szökevényt nem találták.")


## A szabálysértések szintje: 3+ figyelmeztetés (kisebb keret), 5+ fegyelmi (kisebb keret, mindig ellenőrzés).
func violation_tier() -> int:
	return 2 if violations >= 5 else (1 if violations >= 3 else 0)


## Tanácsi kartoték (4. éjtől): röszkei lakosnak van lapja. A Hasonmás lapján gyakran apró eltérés,
## az emberén ritkán elírás (seedből). Halottak, eltűntek, kitiltottak bélyegzővel.
func kartotek_cards(ch: Dictionary) -> Array:
	if ch.has("twins"):
		var out := []
		for t in ch.twins:
			out.append_array(kartotek_cards(characters[t]))
		return out
	var card := {"type": tr("Tanácsi kartoték"), "issued": "—", "valid": "—", "note": ""}
	var docs: Array = ch.get("documents", [])
	var src := {}
	if ch.has("kartotek"):
		src = ch.kartotek
	elif not docs.is_empty():
		var f := {}
		for pair in docs[0].get("fields", []):
			f[String(pair[0])] = String(pair[1])
		var home := String(f.get(tr("Lakóhely"), f.get(tr("Lakcím"), "")))
		if home.contains("Röszke"):
			src = {"name": docs[0].name, "born": docs[0].born,
				"fields": [[tr("Anyja neve"), f.get(tr("Anyja neve"), "—")], [tr("Lakóhely"), home], [tr("Foglalkozás"), f.get(tr("Foglalkozás"), "—")]]}
	if src.is_empty():
		card.name = String(ch.name)
		card.born = "—"
		card.fields = [[tr("Nyilvántartás"), tr("NINCS NYILVÁNTARTVA")]]
		card.stamp = tr("Röszke Községi Tanács")
		return [card]
	card.name = String(src.name)
	card.born = String(src.born)
	var fields: Array = src.fields.duplicate(true)
	# eltérés vagy elírás: a születési nap, a házszám vagy egy betű a névben
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + String(ch.id).hash()
	var h = is_hasonmas(ch)
	if rng.randf() < (0.7 if h == true else 0.15):
		match rng.randi() % 3:
			0:
				var b := String(card.born)
				if b.length() >= 12 and b.substr(10, 2).is_valid_int():
					card.born = b.substr(0, 10) + "%02d." % ((int(b.substr(10, 2)) % 28) + 1)
			1:
				for pair in fields:
					if pair[0] == tr("Lakóhely"):  # a házszám (az utolsó szám a címben) kettővel arrébb
						var re := RegEx.new()
						re.compile("(\\d+)\\.?\\s*$")
						var m := re.search(String(pair[1]))
						if m:
							var addr := String(pair[1])
							pair[1] = addr.substr(0, m.get_start(1)) + str(int(m.get_string(1)) + 2) + addr.substr(m.get_end(1))
			2:
				var n := String(card.name)
				var i := n.length() / 2
				card.name = n.substr(0, i) + n[i] + n.substr(i)
	var clerk := "Szabó B.-né"
	if decisions.get("szabo_belane", "") == "return" and night >= 6:
		clerk = "K. Tóthné"
	fields.append([tr("Ügyintéző"), clerk])
	card.fields = fields
	card.stamp = tr("Röszke Községi Tanács")
	var stamps := PackedStringArray()
	if ch.has("deceased"):
		stamps.append(String(ch.deceased))
	if src.has("stamp"):
		stamps.append(String(src.stamp))
	match String(complication(ch).get("type", "")):
		"eltunt": stamps.append(tr("ELTŰNTNEK NYILVÁNÍTVA"))
		"kitiltas": stamps.append(tr("KITILTVA RÖSZKE KÖZSÉG TERÜLETÉRŐL"))
	card.note = "\n".join(stamps)
	if not docs.is_empty() and docs[0].has("photo"):
		card.photo = docs[0].photo
	return [card]


## A Lámpás ember előrevetítése: a Hasonmások (és Tücsök, aki fél tőle) egyetlen válaszukba
## beleszövik, hogy „egy lámpás ember mutatta az utat”. Seedből: 70%, melyik kérdésnél.
func lamp_line_for(ch: Dictionary, qi: int) -> String:
	if not ch.has("lamp_line"):
		return ""
	if is_hasonmas(ch) != true and not ch.get("lamp_line_human", false):
		return ""
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + String(ch.id).hash() + 77
	if rng.randf() >= 0.7:
		return ""
	return String(ch.lamp_line) if qi == rng.randi() % ch.get("questions", [1]).size() else ""


## A ma éjjeli utazókra vonatkozó körözések és kitiltások az éjszaka átiratában.
func complication_telex() -> PackedStringArray:
	var out := PackedStringArray()
	for c in visitors_for_night(night):
		var cp := complication(c)
		if cp.is_empty() or not complication_types[cp.type].has("telex"):
			continue
		out.append(String(complication_types[cp.type].telex).replace("{NAME}", String(c.name).to_upper())
			.replace("{DETAIL}", String(cp.detail).to_upper()))
	return out


## Ha a zöld kabátost (az Ügyeletet) visszaküldted: a 7. éjjel néma a rádió, nincs ellenőrzés, üres az átirat.
func radio_silent() -> bool:
	return night >= 7 and decisions.get("zold_kabatos", "") == "return"


## Az ellenőrzés indul: a következő két döntést az Ügyelet is nézi.
func start_inspection() -> void:
	inspection_at = -1
	inspection_left = 2
	inspection_ok = true
	tutorial_seen["inspection_seen"] = true
	changed.emit()


## Az éjszaka elején: lesz-e ma ellenőrzés, és melyik látogató előtt (seedből).
func roll_inspection() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + night * 7919
	var count := visitors_for_night(night).size()
	inspection_at = -1
	var p := 1.0 if violation_tier() >= 2 else 0.35
	if radio_silent():
		p = 0.0
	if night >= 2 and night <= 6 and count > 0 and rng.randf() < p:
		inspection_at = rng.randi_range(0, count - 1)


func pet_cat() -> void:
	if comfort < night:  # éjszakánként legfeljebb egy pont
		comfort += 1
		changed.emit()


## A bűntudat, Dagi vigasztalásával csökkentve.
func effective_guilt() -> int:
	return maxi(guilt - comfort / 3, 0)


func next_night() -> void:
	if rp_mode:
		Duty.end_night()  # a feszültség nullázódik, a fegyver visszakerül
	night += 1
	visitor_index = 0
	cat_fed = false
	night_started = false
	inspection_left = 0
	quota_left = maxi(int(night_data().quota) - (1 if violation_tier() >= 1 else 0), 0)
	if night >= 7 and decisions.get("zold_kabatos", "") == "let_in":
		quota_left = 0  # az Ügyelet beengedve: az utolsó éjjel nincs keret
	changed.emit()
	save()


func take_news() -> Array:
	var n := pending_news.duplicate()
	pending_news.clear()
	return n


## A reggeli hírek szétválogatása: rádió (a fülke rádiójába), átirat (a nyilvántartásba),
## és ami marad: a saját emlékeid a tegnap éjjelről.
static func split_news(news: Array) -> Dictionary:
	var out := {"radio": [], "night": [], "telex": []}
	for n in news:
		var name := String(n.get("name", ""))
		var mr: String = GameState.marker("radio")
		var mt: String = GameState.marker("transcript")
		var raw := String(n.text).replace(" – " + mt, "\u0001" + mt).replace(" – " + mr, "\u0001" + mr)
		for part in raw.split("\u0001", false):
			var t := part.strip_edges()
			if t.begins_with(mr):
				out.radio.append(t.substr(mr.length()).strip_edges())
			elif t.begins_with(mt):
				var rest := t.substr(mt.length()).strip_edges()
				# „ÁTIRAT: ÁTVÉVE. A Révész utca 3. ablakában…” – az első mondat az átirat, a többi emlék
				var dot := rest.find(". ")
				var head := rest if dot < 0 else rest.substr(0, dot)
				out.telex.append("%s – %s" % [name.to_upper(), head.trim_suffix(".")])
				if dot >= 0:
					out.night.append(name + "\n" + rest.substr(dot + 2) if name != "" else rest.substr(dot + 2))
			elif t != "":
				out.night.append(name + "\n" + t if name != "" else t)
	return out


## A reggel oldalai: aki tegnap éjjel a sorompónál járt, annak egy oldal jut (kép, emlék, a háza ma).
## Csak az aznapi döntések; a rádió és az átirat-részek külön mennek (split_news).
func morning_events(news: Array) -> Array:
	var out := []
	for n in news:
		var id := String(n.get("id", ""))
		if id == "":  # régi mentés: név alapján
			for cid in characters:
				if characters[cid].name == n.name:
					id = cid
		var sp := split_news([{"name": "", "text": n.text}])
		var parts := PackedStringArray(sp.night)
		var place := ""
		if village.has(id) and decisions.has(id):
			place = String(village[id].place)
			var v: Dictionary = village[id]
			var today := village_line(id, true)
			if not _overlaps(" ".join(parts), today):  # ha az emlék már elmondta, nem ismételjük
				parts.append(tr("Röszke ma: ") + today)
		if parts.is_empty():
			continue
		out.append({"id": id, "name": String(n.name), "place": place, "text": "\n\n".join(parts),
			"portrait": String(characters.get(id, {}).get("photo_of", id))})
	return out


## Két szöveg ugyanazt mondja-e: legalább két közös hosszabb szó.
static func _overlaps(a: String, b: String) -> bool:
	var wa := {}
	for w in a.to_lower().replace(".", " ").replace(",", " ").split(" ", false):
		if w.length() > 4:
			wa[w] = true
	var n := 0
	for w in b.to_lower().replace(".", " ").replace(",", " ").split(" ", false):
		if w.length() > 4 and wa.has(w):
			n += 1
	return n >= 2


## A rádió reggeli hírei bekerülnek a fülke rádiójának naplójába.
func log_radio_news(lines: Array) -> void:
	if lines.is_empty():
		return
	_radio_day().news.append_array(lines)


func log_radio_chatter(lines: Array) -> void:
	_radio_day().chatter.append(lines)


func _radio_day() -> Dictionary:
	if radio_log.is_empty() or int(radio_log[-1].night) != night:
		radio_log.append({"night": night, "date": date_string(), "news": [], "chatter": []})
	return radio_log[-1]


func radio_news_days() -> int:
	return radio_log.filter(func(d): return not d.news.is_empty()).size()


func radio_has_new() -> bool:
	return radio_news_days() > int(tutorial_seen.get("radio", 0))


func mark_radio_read() -> void:
	tutorial_seen["radio"] = radio_news_days()
	changed.emit()


func log_letter(title: String, text: String, genuine: bool, n := -1) -> void:
	letters_log.append({"title": title, "text": text, "genuine": genuine, "night": night if n < 0 else n})


## Ha a mentést más nyelven töltöd be, a naplók szövege az aktuális nyelven épül újra (csak egy
## nyelv látszódjon): a levelek az éjszakájukból, a rádióhírek a tegnapi döntésekből. A rutin-
## forgalmazás szövege nem állítható vissza (véletlen), ezért annak csak a recsegése marad.
func _relocalize_logs() -> void:
	var keep_night := night
	for l in letters_log:
		if not l.has("night"):
			continue
		night = int(l.night)
		var lt := letter_for_night()
		if not lt.is_empty():
			l.text = lt.text
		l.title = tr("Levél anyádtól – ") + date_for_day(int(nights[night - 1].day))
	night = keep_night
	for day in radio_log:
		var n := int(day.night)
		day.date = date_for_day(int(nights[clampi(n - 1, 0, nights.size() - 1)].day))
		var news := []
		for id in decisions:
			var c: Dictionary = characters.get(id, {})
			if c.is_empty() or int(c.get("night", 0)) != n - 1:
				continue
			var t := outcome_text(c, String(decisions[id]))
			if t != "" and t != "ENDING":
				news.append_array(split_news([{"name": c.name, "text": t}]).radio)
		day.news = news
		if not (day.chatter as Array).is_empty():
			day.chatter = [[tr("…recsegés…")]]


## Rutin-forgalmazás a generátorból: hívó, hívott, üzenet.
func routine_chatter(rng: RandomNumberGenerator = null) -> Array:
	if rng == null:
		rng = self.rng
	var signs: Array = radio.callsigns
	var a: String = signs[rng.randi() % signs.size()]
	var b: String = a
	while b == a:
		b = signs[rng.randi() % signs.size()]
	var tpl: Array = radio.routine[rng.randi() % radio.routine.size()]
	var msg: String = radio.messages[rng.randi() % radio.messages.size()]
	var out := []
	for line in tpl:
		var fb: Dictionary = radio.forms.get(b, {"acc": b, "dat": b})
		out.append(String(line).replace("{hívottat}", fb.acc).replace("{hívottnak}", fb.dat)
			.replace("{hívó}", a).replace("{hívott}", b).replace("{üzenet}", msg))
	return out


## A következő forgalmazás: néha egy még el nem hangzott különleges, egyébként rutin.
func next_chatter() -> Array:
	if radio_silent():
		return []
	var avail: Array = radio.specials.filter(func(sp): return int(sp.min_night) <= night and not heard_specials.has(sp.id))
	if not avail.is_empty() and rng.randf() < 0.3 + 0.08 * night:
		var sp: Dictionary = avail[rng.randi() % avail.size()]
		heard_specials.append(sp.id)
		return sp.lines
	return routine_chatter()


## Anyád levele erre az éjszakára (vagy üres).
func letter_for_night() -> Dictionary:
	var l = night_data().get("letter")
	if l == null:
		return {}
	var out := {"genuine": true, "text": String(l.text)}
	var genuine = l.genuine
	if genuine is String and genuine.begins_with("depends:"):
		var dep: String = decisions.get(genuine.substr(8), "")
		if dep == "let_in":
			return {"genuine": false, "text": l.text_if_replaced}
		if dep == "isolate" and l.has("text_if_isolated"):  # a postást elvitték: új kézbesítő
			out.text = String(l.text_if_isolated)
	else:
		out.genuine = bool(genuine)
		if l.has("if"):  # egy vagy több változat: az első teljesülő
			for alt in (l["if"] if l["if"] is Array else [l["if"]]):
				if decisions.get(alt.char, "") == alt.decision:
					out.text = String(alt.text)
					break
	# "append_if": egy korábbi döntéstől függő sor, az aláírás elé
	for ap in l.get("append_if", []):
		var conds: Array = (ap["if"] if ap["if"] is Array else [ap["if"]]) if ap.has("if") else [{"char": ap.char, "decision": ap.decision}]
		if conds.all(func(c): return _cond_ok(c)):
			var lines := String(out.text).split("\n")
			lines.insert(lines.size() - 1, String(ap.text))
			out.text = "\n".join(lines)
	return out


## Vida naplójának eddig olvasható oldalai.
func diary_entries() -> Array:
	var base := diary.filter(func(e): return int(e.night) <= night and not e.has("flag"))
	# feltételes oldalak (pl. az ellenőrzés kulcsa) a végére kerülnek, amikor feloldódnak
	base.append_array(diary.filter(func(e): return e.has("flag") and int(e.night) <= night and tutorial_seen.get(String(e.flag), false)))
	return base


func diary_has_new() -> bool:
	return diary_entries().size() > int(tutorial_seen.get("diary", 0))


func mark_diary_read() -> void:
	tutorial_seen["diary"] = diary_entries().size()
	changed.emit()


## A befejezésnél: ki volt ki valójában (éjszakák szerint).
func truth_lines() -> PackedStringArray:
	var out := PackedStringArray()
	var verbs := {"let_in": tr("beengedted"), "return": tr("visszaküldted"), "isolate": tr("elkülönítetted")}
	for id in characters:
		if not decisions.has(id) or characters[id].has("twins"):
			continue
		var c: Dictionary = characters[id]
		var h = is_hasonmas(c)
		var what := tr("Senki sem tudja, mi volt.") if h == null else (tr("Hasonmás volt.") if h else tr("Ember volt."))
		var cp := complication(c)
		if not cp.is_empty():
			what += " " + String(complication_types[cp.type].truth).replace("{detail}", String(cp.detail))
		var verb: String = verbs[decisions[id]]
		if reasons.has(id):
			verb += " (%s)" % tr(REASONS.get(reasons[id], REASONS.E))
		out.append(tr("%d. éj · %s: %s. %s") % [int(c.night), c.name, verb, what])
	return out


## A falujelentés oldalakra tördelve (4 hely oldalanként, az összegzés mindegyik tetején).
func village_report_pages() -> Array:
	var all := village_report()
	var pages := []
	for k in range(1, all.size(), 4):
		pages.append([all[0]] + all.slice(k, k + 4))
	return pages


## Röszke állapota egy jelentésben: [[fejléc, szöveg], …]; az első sor az összegzés.
func village_report() -> Array:
	var items := [["", tr("Kicserélt háztartások: %d   ·   Gyászoló családok: %d   ·   A hátsó ajtó mögött: %d") % [
		replaced, guilt, isolated]]]
	for id in decisions:
		if village.has(id):
			var v: Dictionary = village[id]
			var txt := village_line(id)
			# a rendőrség csak körözésnél és eltűnésnél kérdezősködik (lejárt iratnál nem)
			var cp := complication(characters.get(id, {"id": id}))
			if not cp.is_empty() and v.has("complication") and String(cp.type) in ["elfogato", "eltunt"]:
				txt += " " + String(v.complication)
			items.append([String(v.place), txt])
	return items


## Egy szereplő falusora a döntés szerint. Sorrend: felülírás (pl. Molnár) → változat, ha a
## feltétele teljesül (a pár, a csoport, a kilét más sorsot mond: ne mondjanak ellent egymásnak) →
## reggeli szöveg (morning_<döntés>, csak a reggeli oldalon) → alapszöveg.
func village_line(id: String, morning := false) -> String:
	var v: Dictionary = village[id]
	var d := String(decisions[id])
	if village_override.has(id):
		return String(village_override[id])
	for var_ in v.get("variants", []):
		var conds: Array = var_["if"] if var_["if"] is Array else [var_["if"]]
		if String(var_.decision) == d and conds.all(func(c): return _cond_ok(c)):
			return String(var_.get("morning_text", var_.text)) if morning else String(var_.text)
	if morning and v.has("morning_" + d):
		return String(v["morning_" + d])
	return String(v[d])


## Akiket emberként küldtél vissza a ködbe.
func returned_humans() -> PackedStringArray:
	var out := PackedStringArray()
	for id in decisions:
		# a csoport (Kórus) maga nem személy: a tagjai külön szerepelnek
		if decisions[id] == "return" and is_hasonmas(characters[id]) == false and not characters[id].has("twins"):
			out.append(String(characters[id].name))
	return out


const ENDINGS_PATH := "user://endings.json"

## A felfedezett befejezések a mentéstől függetlenül megmaradnak.
func endings_found() -> Array:
	var d = JSON.parse_string(FileAccess.get_file_as_string(ENDINGS_PATH)) if FileAccess.file_exists(ENDINGS_PATH) else []
	return d if typeof(d) == TYPE_ARRAY else []


func record_ending(id: String) -> void:
	var found := endings_found()
	if id not in found:
		found.append(id)
	var f := FileAccess.open(ENDINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(found))


## A befejezések pontszáma: a legmagasabb a fő befejezés, a második árnyalja.
## Csoport (Kórus) összesített döntése a tagok döntéseiből.
static func group_decision(keys: Array) -> String:
	if keys.all(func(k): return k == "let_in"):
		return "let_in"
	var r := keys.count("return")
	var i := keys.count("isolate")
	return "isolate" if i > r else "return"


## Hány Hasonmást nem engedtél be (visszaküldve vagy elkülönítve).
func caught_count() -> int:
	var n := 0
	for id in decisions:
		if characters.has(id) and decisions[id] != "let_in" and is_hasonmas(characters[id]) == true:
			n += 1
	return n


## A befejezések pontjai. Az anya döntése fontos, de nem dönt el egyedül mindent (kb. 4,5 pont):
## a hét éjszaka összes döntése számít. Hajnal: a jó szolgálat (elkapott Hasonmások, kevés vétség,
## Dagi vigasza); Anya: az emberi anya hazaengedése, jó, de nem hibátlan szolgálat mellett.
const END_W := {"mom": 4.5, "caught_hajnal": 0.5, "caught_anya": 0.25, "violation": 0.5, "comfort": 0.3,
	"replaced": 1.0, "guilt": 1.0, "isolated": 0.6}


func ending_scores() -> Dictionary:
	var mom_choice: String = decisions.get("anya", "")
	var mom_hasonmas: bool = is_hasonmas(characters.get("anya", {})) == true
	var mom_right: bool = (mom_choice == "let_in" and not mom_hasonmas) or (mom_choice != "let_in" and mom_choice != "" and mom_hasonmas)
	var caught := caught_count()
	return {
		"hajnal": 1.0 + caught * END_W.caught_hajnal + comfort * END_W.comfort - violations * END_W.violation
			+ (1.5 if mom_right else 0.0),
		"kicserelt_falu": replaced * END_W.replaced + (END_W.mom if mom_choice == "let_in" and mom_hasonmas else 0.0),
		"kod": effective_guilt() * END_W.guilt + (END_W.mom if mom_choice == "return" and not mom_hasonmas else 0.0),
		"uj_ellenor": isolated * END_W.isolated + (END_W.mom + 0.5 if mom_choice == "isolate" else 0.0)
			+ (3.0 if decisions.get("zold_kabatos", "") == "isolate" else 0.0) + (3.0 if flags.get("megbizott", false) else 0.0),
		"anya": (END_W.mom + caught * END_W.caught_anya) if mom_choice == "let_in" and not mom_hasonmas else 0.0,
	}


func _ranked_endings() -> Array:
	var sc := ending_scores()
	var order := ["hajnal", "anya", "kod", "kicserelt_falu", "uj_ellenor"]  # döntetlennél ez a sorrend
	var ids := order.duplicate()
	ids.sort_custom(func(a, b): return sc[a] > sc[b] or (sc[a] == sc[b] and order.find(a) < order.find(b)))
	return ids


# --- Ők is kérdeznek ------------------------------------------------------------

## Az utazó visszakérdez ("asks"): ha elmondod, és ő Hasonmás, az emlék kiszivárog (leak_<id>);
## ha ember, hálás (comfort +1). Visszaadja az utazó válaszsorát. Utazónként egyszer.
func ask_back(ch: Dictionary, tell: bool) -> String:
	var a: Dictionary = ch.get("asks", {})
	if a.is_empty():
		return ""
	flags["asked_" + String(ch.id)] = true
	if not tell:
		return String(a.refused)
	if is_hasonmas(ch) == true:
		flags["leak_" + String(a.memory)] = true
	else:
		comfort += 1
	return String(a.thanks)


func can_ask_back(ch: Dictionary) -> bool:
	return ch.has("asks") and not flags.get("asked_" + String(ch.get("id", "")), false)


func leaked(mem: String) -> bool:
	return bool(flags.get("leak_" + mem, false))


# --- Fordított éjszaka ------------------------------------------------------------

## Ha a 6. éjjel beengedted a saját hasonmásodat, a 7. éjszakán te állsz a ködben.
func reversed_active() -> bool:
	return decisions.get("lukacs_andras", "") == "let_in"


## A hasonmásod kérdései: minden emlék (a kiszivárgottakat ő mondja el, azok nem bizonyítanak),
## egy kérdés a saját döntéseidről, és Dagi. Lépések: {kind: known|ask, text, options, right}.
func reversed_steps() -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value + 6161
	var out := []
	var ids: Array = memories.keys()
	ids.sort()
	for id in ids:
		var m: Dictionary = memories[id]
		if leaked(id):
			out.append({"kind": "known", "text": String(m.known)})
		else:
			var opts: Array = [String(m.right)] + Array(m.wrong).map(func(x): return String(x))
			_shuffle(opts, r)
			out.append({"kind": "ask", "text": String(m.q), "options": opts, "right": String(m.right)})
	# a saját döntéseid: kit küldtél vissza elsőként a ködbe
	var first := ""
	for n in range(1, nights.size()):
		for c in visitors_for_night(n):
			if first == "" and decisions.get(c.id, "") == "return":
				first = String(c.name)
	var none := String(reversed_text.game_none)
	var pool := []
	for id in decisions:
		var nm := String(characters.get(id, {}).get("name", ""))
		if nm != "" and nm != first and not characters[id].has("twins") and id != "lukacs_andras":
			pool.append(nm)
	pool.sort()
	_shuffle(pool, r)
	var gopts := [first if first != "" else none]
	for nm in pool:
		if gopts.size() >= 3:
			break
		gopts.append(nm)
	if first != "" and gopts.size() < 3:
		gopts.append(none)
	_shuffle(gopts, r)
	out.append({"kind": "ask", "text": String(reversed_text.game_q), "options": gopts, "right": first if first != "" else none})
	return out


static func _shuffle(a: Array, r: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := r.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t


func dagi_recognizes() -> bool:
	return comfort >= DAGI_TRUST


## A fordított éjszaka vége: elég bizonyíték → visszaengednek (Visszatérés), különben a Köd.
func reversed_resolve(proofs: int) -> bool:
	var ok := proofs >= REVERSED_NEED
	flags["reversed_result"] = "ok" if ok else "fail"
	flags["reversed_failed"] = not ok
	return ok


func compute_ending() -> String:
	if flags.has("reversed_result"):
		return "visszateres" if flags.reversed_result == "ok" else "kod"
	return _ranked_endings()[0]


## A második helyezett befejezés, ha elég erős ahhoz, hogy nyoma maradjon (különben "").
func echo_ending() -> String:
	var r := _ranked_endings()
	return r[1] if ending_scores()[r[1]] >= 3.0 else ""


func _cond_ok(c: Dictionary) -> bool:
	if c.has("all"):  # több feltétel együtt (pl. kérdés-válasznál: döntés ÉS kilét)
		return (c.all as Array).all(func(x): return _cond_ok(x))
	if c.has("char"):
		var ds: Array = c.decision if c.decision is Array else [c.decision]
		return decisions.get(c.char, "") in ds
	if c.has("flag"):  # "is": false → a jelző NINCS beállítva
		return bool(flags.get(c.flag, false)) == bool(c.get("is", true))
	if c.has("hasonmas"):
		return (is_hasonmas(characters.get(c.hasonmas, {})) == true) == bool(c["is"])
	if c.has("stat"):
		var v: int = {"guilt": guilt, "replaced": replaced, "isolated": isolated, "violations": violations,
			"comfort": comfort}.get(c.stat, 0)
		return v >= int(c.get("min", -999)) and v <= int(c.get("max", 999))
	if c.has("meter"):  # Rautópálya: tartós mérő (Duty.meter), pl. {meter: "kovacs_trust", min: 6}
		var mv := Duty.meter(String(c.meter))
		return mv >= int(c.get("min", -999)) and mv <= int(c.get("max", 999))
	if c.has("canon"):  # Rautópálya: a kánon-választás (Duty.canon) a felsoroltak egyike
		return Duty.canon in (c.canon if c.canon is Array else [c.canon])
	if c.has("complication"):
		for id in complications:
			if complications[id].type == c.complication and decisions.get(id, "") == c.get("decision", decisions.get(id, "")):
				return true
		return false
	return true


## A befejezés oldalai: ha egy változat feltétele teljesül (pl. Vidát visszaküldted), az kerül a helyére.
func ending_pages(end_id: String) -> Array:
	for v in endings[end_id].get("variants", []):
		var conds: Array = v["if"] if v["if"] is Array else [v["if"]]
		if conds.all(func(c): return _cond_ok(c)):
			return v.pages.duplicate()
	return endings[end_id].pages.duplicate()


## A második helyezett záró bekezdése, ha a fő befejezéshez illik (különben "").
func echo_text(end_id: String) -> String:
	var echo := echo_ending()
	if echo == "" or not endings[echo].has("echo"):
		return ""
	if end_id not in endings[echo].get("echo_in", endings.keys()):
		return ""
	return String(endings[echo].echo)


## A befejezés feltételes töredékei: legfeljebb 4, prioritás szerint.
func ending_fragments(end_id: String) -> Array:
	var pool: Array = fragments.filter(func(f):
		var conds: Array = f["if"] if f["if"] is Array else [f["if"]]
		return (not f.has("endings") or end_id in f.endings) and conds.all(func(c): return _cond_ok(c)))
	pool.sort_custom(func(a, b): return int(a.get("prio", 0)) > int(b.get("prio", 0)))
	# az első két hely a legfontosabbaké (Lámpás, Vida…); a másik kettő a többiek közül, játékonként
	# más-más (a seedből): így a kisebb döntések (Kórus, Kardos, Rozi, Novák…) is visszaköszönnek
	var out: Array = pool.slice(0, 2)
	var rest: Array = pool.slice(2)
	var r := RandomNumberGenerator.new()
	r.seed = seed_value * 977 + end_id.hash()
	while out.size() < 4 and not rest.is_empty():
		out.append(rest.pop_at(r.randi() % rest.size()))
	return out.map(func(f): return String(f.text))


## Az Ügyelet szolgálati értékelése (független a befejezéstől).
func service_review_text() -> String:
	var t := String(service_review().text).replace("{violations}", str(violations))
	if inspections_total > 0:
		t += tr("
ELLENŐRZÉS %d ALKALOMMAL MEGFELELŐ %d") % [inspections_total, inspections_ok]
	match String(decisions.get("zold_kabatos", "")):
		"let_in": t += tr("
ALÁÍRÁS E.")
		"isolate": t += tr("
ALÁÍRÁS L. A.")
		"return": t += tr("
ELLENŐR NÉLKÜL HIÁNYOSAN")
	return t


func service_review() -> Dictionary:
	if violations <= 1:
		return reviews.good
	if violations <= 4:
		return reviews.warn
	return reviews.bad


# --- Mentés ----------------------------------------------------------------
## Négy hely: "auto" (éjszaka végén és kilépéskor) és három kézi.
## Betöltéskor az aktuális utazó érkezésétől folytatódik (a döntés csak a pecsétnél rögzül).

func _slot_path(slot: String) -> String:
	return "user://save_%s.json" % slot


func save(slot := "auto") -> void:
	var data := {
		"v": SAVE_VERSION, "saved_at": Time.get_datetime_string_from_system(false, true),
		"night": night, "visitor_index": visitor_index, "quota_left": quota_left,
		"replaced": replaced, "guilt": guilt, "isolated": isolated,
		"violations": violations, "comfort": comfort, "decisions": decisions,
		"pending_news": pending_news, "tutorial_seen": tutorial_seen,
		"reasons": reasons, "pending_telex": pending_telex,
		"seed": seed_value, "rng_state": rng.state, "radio_log": radio_log, "letters_log": letters_log,
		"lang": lang,
		"heard_specials": heard_specials, "inspection_at": inspection_at,
		"inspection_left": inspection_left, "inspection_ok": inspection_ok,
		"night_started": night_started, "cat_fed": cat_fed, "flags": flags,
		"village_override": village_override, "violation_level": violation_level,
		"inspections_total": inspections_total, "inspections_ok": inspections_ok,
		"duty": Duty.to_dict(),
	}
	_write_atomic(_slot_path(slot), JSON.stringify(data))


## Atomi írás: ideiglenes fájlba írunk, a régi mentés tartalék (.bak) lesz, aztán átnevezzük.
## Ha az írás félbeszakad, a régi mentés (vagy a tartalék) megmarad.
static func _write_atomic(path: String, text: String) -> void:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning(TranslationServer.translate("Mentés sikertelen: ") + path)
		return
	f.store_string(text)
	f.close()
	var dir := DirAccess.open("user://")
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			dir.remove(path.get_file() + ".bak")
		dir.rename(path.get_file(), path.get_file() + ".bak")
	dir.rename(tmp.get_file(), path.get_file())


static func _parse_save(path: String):
	if not FileAccess.file_exists(path):
		return null
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if typeof(d) == TYPE_DICTIONARY and d.has("night") else null


## Mentés-verziók közötti átalakítás: a régi mezők hiánya alapértéket kap, a verzió frissül.
static func _migrate(d: Dictionary) -> Dictionary:
	var v := int(d.get("v", 1))
	if v < 2:  # 1-es (egyetlen save.json): nincs látogató-sorszám, rádió, levelek
		d["visitor_index"] = 0
		d["night_started"] = false
	if v < 3:  # 2-es (R2): még nincs Rautópálya-állapot
		d["duty"] = {}
	d["v"] = SAVE_VERSION
	return d


func _read_slot(slot: String):
	var path := _slot_path(slot)
	if slot == "auto" and not FileAccess.file_exists(path) and FileAccess.file_exists(SAVE_PATH):
		path = SAVE_PATH  # régi mentés
	var d = _parse_save(path)
	if d == null:
		d = _parse_save(path + ".bak")  # sérült vagy hiányzó mentés: a tartalék
	return _migrate(d) if d != null else null


func has_save(slot := "") -> bool:
	if slot != "":
		return _read_slot(slot) != null
	return SLOTS.any(func(sl): return _read_slot(sl) != null)


## A legutóbb mentett hely (a „Folytatás” ezt tölti be).
func latest_slot() -> String:
	var best := ""
	var best_t := ""
	for sl in SLOTS:
		var d = _read_slot(sl)
		if d != null and (best == "" or String(d.get("saved_at", "")) > best_t):
			best = sl
			best_t = String(d.get("saved_at", ""))
	return best


## Rövid leírás egy mentési helyről: „3. éjszaka · 1978. november 12. · 2. utazó”.
func slot_info(slot: String) -> String:
	var d = _read_slot(slot)
	if d == null:
		return tr("üres")
	var n := int(d.get("night", 1))
	var day := int(nights[clampi(n - 1, 0, nights.size() - 1)].day)
	return tr("%d. éjszaka · %s · %d. utazó") % [n, date_for_day(day), int(d.get("visitor_index", 0)) + 1]


func load_save(slot := "") -> bool:
	if slot == "":
		slot = latest_slot()
	if slot == "":
		return false
	var d = _read_slot(slot)
	if d == null:
		return false
	night = int(d.get("night", 1))
	replaced = int(d.get("replaced", 0))
	guilt = int(d.get("guilt", 0))
	isolated = int(d.get("isolated", 0))
	violations = int(d.get("violations", 0))
	comfort = int(d.get("comfort", 0))
	decisions = d.get("decisions", {})
	pending_news = d.get("pending_news", [])
	tutorial_seen = d.get("tutorial_seen", {})
	reasons = d.get("reasons", {})
	for rid in reasons:  # a régi D ok helyett E
		if not REASONS.has(String(reasons[rid])):
			reasons[rid] = "E"
	pending_telex = d.get("pending_telex", [])
	roll(int(d.get("seed", randi())))
	if d.has("rng_state"):
		rng.state = int(d.rng_state)
	radio_log = d.get("radio_log", [])
	letters_log = d.get("letters_log", [])
	heard_specials = d.get("heard_specials", [])
	visitor_index = int(d.get("visitor_index", 0))
	quota_left = int(d.get("quota_left", night_data().quota))
	inspection_at = int(d.get("inspection_at", -1))
	inspection_left = int(d.get("inspection_left", 0))
	inspection_ok = bool(d.get("inspection_ok", true))
	night_started = bool(d.get("night_started", false))
	cat_fed = bool(d.get("cat_fed", false))
	flags = d.get("flags", {})
	village_override = d.get("village_override", {})
	violation_level = int(d.get("violation_level", 0))
	inspections_total = int(d.get("inspections_total", 0))
	inspections_ok = int(d.get("inspections_ok", 0))
	Duty.from_dict(d.get("duty", {}))
	last_inspection = ""
	if String(d.get("lang", "hu")) != lang:
		_relocalize_logs()
	changed.emit()
	return true


## A játék végén csak az automatikus mentés törlődik; a kézi helyek megmaradnak.
func delete_save() -> void:
	for path in [_slot_path("auto"), _slot_path("auto") + ".bak", SAVE_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func delete_all_saves() -> void:
	for sl in SLOTS:
		for path in [_slot_path(sl), _slot_path(sl) + ".bak"]:
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	delete_save()
