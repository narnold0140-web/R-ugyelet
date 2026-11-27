extends Node
## Globális állapot: adatok (karakterek, éjszakák), rejtett számlálók,
## döntések naplója, mentés/betöltés, befejezés kiszámítása.

signal changed

const SAVE_PATH := "user://save.json"

enum Decision { LET_IN, RETURN, ISOLATE }
const DECISION_KEYS := {Decision.LET_IN: "let_in", Decision.RETURN: "return", Decision.ISOLATE: "isolate"}

var characters := {}        ## id -> Dictionary
var nights: Array = []
var endings := {}
var date_prefix := ""
var diary: Array = []
var village := {}            ## Röszke állapota (data/village.json)        ## Vida naplója (data/vida_naplo.json)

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
	"C": "hamis vagy hamisított okmány", "D": "az utazás célja nem igazolt", "E": "Hasonmás-gyanú"}

var decisions := {}
var reasons := {}            ## char_id -> visszairányítás oka (A–E)
var pending_telex: Array = []  ## reggel az Ügyelet telexén         ## char_id -> "let_in" | "return" | "isolate"
var pending_news: Array = []  ## a következő éjszaka elején felolvasandó hírek
var tutorial_seen := {}

var touch_enabled := false


func _ready() -> void:
	touch_enabled = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	_load_data()


func _load_data() -> void:
	var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
	for ch in c.characters:
		characters[ch.id] = ch
	var n: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/nights.json"))
	nights = n.nights
	endings = n.endings
	date_prefix = n.date_prefix
	diary = JSON.parse_string(FileAccess.get_file_as_string("res://data/vida_naplo.json")).entries
	village = JSON.parse_string(FileAccess.get_file_as_string("res://data/village.json")).places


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
	quota_left = night_data().quota
	changed.emit()


# --- Lekérdezések ------------------------------------------------------

func night_data() -> Dictionary:
	return nights[clampi(night - 1, 0, nights.size() - 1)]


func has_tool(tool: String) -> bool:
	return tool in night_data().tools


func date_string() -> String:
	return "%s %d." % [date_prefix, int(night_data().day)]


## Az adott éjszaka látogatói, sorrendben. A feltételes karakterek
## (pl. a Menyasszony csak akkor jön, ha a vőlegényt beengedted) kimaradhatnak.
func visitors_for_night(n: int) -> Array:
	var out := []
	for id in characters:
		var ch: Dictionary = characters[id]
		if int(ch.night) != n:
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
		return v[visitor_index]
	return {}


## Igaz, ha a karakter Hasonmás. null = kétértelmű (Vida).
func intro_pages() -> Array:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/intro.json"))
	return d.pages if d is Dictionary else []


func is_hasonmas(ch: Dictionary):
	var h = ch.get("human")
	if h is String and h.begins_with("depends:"):
		var dep: String = h.substr(8)
		return decisions.get(dep, "") == "let_in"
	if h == null:
		if ch.has("twin_hasonmas"):
			return true  # az ikrek egyike Hasonmás
		return null
	return not bool(h)


func tells(ch: Dictionary) -> Dictionary:
	if ch.has("tells"):
		return ch.tells
	var h = is_hasonmas(ch)
	return ch.tells_if_hasonmas if h else ch.tells_if_human


func is_wanted(ch: Dictionary) -> bool:
	if ch.get("wanted", false):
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
	if ch.id == "novak_ikrek":
		return 2
	if ch.id == "korus":
		return 3
	return 1


# --- Döntés ----------------------------------------------------------------

## Rögzíti a döntést, frissíti a számlálókat, és visszaadja a következmény-szöveget.
func decide(ch: Dictionary, d: Decision, reason := "E") -> String:
	var key: String = DECISION_KEYS[d]
	decisions[ch.id] = key
	var h = is_hasonmas(ch)
	match d:
		Decision.LET_IN:
			if h == true:
				replaced += 1
			if not documents_valid(ch) or is_wanted(ch):
				violations += 1
		Decision.RETURN:
			if h == false:
				guilt += 1
			elif ch.id == "novak_ikrek":
				guilt += 1  # Edit ember volt
			if is_wanted(ch):
				violations += 1
			# Az Ügyelet csak az iratokon alapuló okot tudja ellenőrizni (A, B).
			var no_docs: bool = ch.get("documents", []).is_empty()
			var wrong := (reason == "A" and not no_docs) or (reason == "B" and (no_docs or documents_valid(ch)))
			if wrong:
				violations += 1
			reasons[ch.id] = reason
			pending_telex.append("VISSZAIRÁNYÍTVA %s – %s%s" % [String(ch.name).to_upper(), String(REASONS[reason]).to_upper(),
				"\nAZ INDOKLÁS NEM FELEL MEG A TÉNYEKNEK" if wrong else ""])
		Decision.ISOLATE:
			isolated += isolate_cost(ch)
			quota_left -= isolate_cost(ch)
	var text: String = ch.outcomes.get(key, "")
	if text != "" and text != "ENDING":
		pending_news.append({"name": ch.name, "text": text})
	visitor_index += 1
	changed.emit()
	return text


func pet_cat() -> void:
	if comfort < night:  # éjszakánként legfeljebb egy pont
		comfort += 1
		changed.emit()


## A bűntudat, Dagi vigasztalásával csökkentve.
func effective_guilt() -> int:
	return maxi(guilt - comfort / 3, 0)


func next_night() -> void:
	night += 1
	visitor_index = 0
	cat_fed = false
	quota_left = night_data().quota
	changed.emit()
	save()


func take_news() -> Array:
	var n := pending_news.duplicate()
	pending_news.clear()
	return n


## Anyád levele erre az éjszakára (vagy üres).
func letter_for_night() -> Dictionary:
	var l = night_data().get("letter")
	if l == null:
		return {}
	var genuine = l.genuine
	if genuine is String and genuine.begins_with("depends:"):
		var replaced_mother: bool = decisions.get(genuine.substr(8), "") == "let_in"
		if replaced_mother:
			return {"genuine": false, "text": l.text_if_replaced}
		return {"genuine": true, "text": l.text}
	if l.has("if") and decisions.get(l["if"].char, "") == l["if"].decision:
		return {"genuine": bool(genuine), "text": l["if"].text}
	return {"genuine": bool(genuine), "text": l.text}


## Vida naplójának eddig olvasható oldalai.
func diary_entries() -> Array:
	return diary.filter(func(e): return int(e.night) <= night)


func diary_has_new() -> bool:
	return diary_entries().size() > int(tutorial_seen.get("diary", 0))


func mark_diary_read() -> void:
	tutorial_seen["diary"] = diary_entries().size()
	changed.emit()


## A befejezésnél: ki volt ki valójában (éjszakák szerint).
func truth_lines() -> PackedStringArray:
	var out := PackedStringArray()
	var verbs := {"let_in": "beengedted", "return": "visszaküldted", "isolate": "elkülönítetted"}
	for id in characters:
		if not decisions.has(id):
			continue
		var c: Dictionary = characters[id]
		var h = is_hasonmas(c)
		var what := "Senki sem tudja, mi volt." if h == null else ("Hasonmás volt." if h else "Ember volt.")
		if id == "novak_ikrek":
			what = "Edit ember volt. Erzsi Hasonmás."
		var verb: String = verbs[decisions[id]]
		if reasons.has(id):
			verb += " (%s)" % REASONS[reasons[id]]
		out.append("%d. éj · %s: %s. %s" % [int(c.night), c.name, verb, what])
	return out


## Röszke állapota: oldalanként összegzés + 4 háztartás (hogy kiférjen a képernyőre).
func village_pages() -> Array:
	var lines := PackedStringArray()
	for id in decisions:
		if village.has(id):
			lines.append("%s\n   %s" % [village[id].place, village[id][decisions[id]]])
	var head := "Kicserélt háztartások: %d   ·   Gyászoló családok: %d   ·   A hátsó ajtó mögött: %d" % [
		replaced, guilt, isolated]
	var out := []
	for k in range(0, lines.size(), 4):
		out.append(head + "\n\n" + "\n\n".join(lines.slice(k, k + 4)))
	return out


## Akiket emberként küldtél vissza a ködbe.
func returned_humans() -> PackedStringArray:
	var out := PackedStringArray()
	for id in decisions:
		if decisions[id] == "return" and is_hasonmas(characters[id]) == false:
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


func compute_ending() -> String:
	var mom_choice: String = decisions.get("anya", "")
	var mom_hasonmas: bool = is_hasonmas(characters.get("anya", {})) == true
	if isolated >= 8 or mom_choice == "isolate":
		return "uj_ellenor"
	if replaced >= 3 or (mom_choice == "let_in" and mom_hasonmas):
		return "kicserelt_falu"
	if effective_guilt() >= 3 or (mom_choice == "return" and not mom_hasonmas):
		return "kod"
	if mom_choice == "let_in" and not mom_hasonmas:
		return "anya"
	return "hajnal"


# --- Mentés ----------------------------------------------------------------

func save() -> void:
	var data := {
		"night": night, "replaced": replaced, "guilt": guilt, "isolated": isolated,
		"violations": violations, "comfort": comfort, "decisions": decisions,
		"pending_news": pending_news, "tutorial_seen": tutorial_seen,
		"reasons": reasons, "pending_telex": pending_telex,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func load_save() -> bool:
	if not has_save():
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(d) != TYPE_DICTIONARY:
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
	pending_telex = d.get("pending_telex", [])
	visitor_index = 0
	cat_fed = false
	quota_left = night_data().quota
	changed.emit()
	return true


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
