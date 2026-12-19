class_name RpDialogue
extends Control
## Párbeszéd-futtató (data/rp/dialogues.json). Film-megjelenés: a beszélő festett alakja a jelenetben áll
## (Kovács a hangulata szerinti arccal), a mondatok filmfeliratként alul jelennek meg, koppintásra lapoznak;
## a válaszok keret nélküli szöveglinkek a felirat fölött. Szabó választott mondata „Szabó” néven elhangzik.
## Csomópont: belépéskor sets/meters/note, aztán a sorok, aztán choices | branches | next | end.
## Egy fa csak egyszer fut (GameState.flags „dlg_<id>”). Időkorlát nincs.

signal finished

const DATA := "res://data/rp/dialogues.json"
const NAMES := {"kovacs": "Kovács", "szabo": "Szabó", "ellenor": "Az ellenőr", "fokos_dezso": "Fokos Dezső",
	"fokos_peter": "Fokos Péter", "radio": "Rádió"}
const PORTRAITS := {"kovacs": "kovacs_%s", "ellenor": "ellenor", "fokos_dezso": "fokos_dezso", "fokos_peter": "fokos_peter"}
const ROOM_BG := {"fegyverszoba": "res://art/rp/env/fegyver/fegyver_l0_szoba_nyitva.png",
	"ugyeleti_szoba": "res://art/rp/env/ugyelet/ugyelet_l1_szoba.png"}
const PORTRAIT_RIGHT := {"fulke": true, "fegyverszoba": false, "ugyeleti_szoba": true}
const PORTRAIT_H := 560.0
const TYPE_CPS := 55.0
const C_TEXT := Color(0.92, 0.9, 0.82)
const C_NARR := Color(0.8, 0.78, 0.72)
const C_NAME := Color(0.85, 0.65, 0.4)

static var _data := {}

var tree_id := ""
var tree: Dictionary = {}
var place := "fulke"
var _portrait: TextureRect
var _portrait_who := ""
var _speaker: Label
var _sub: Label
var _choices: VBoxContainer
var _full := ""
var _shown := 0.0
var _typing := false
var _chosen := -1

signal _tapped
signal _picked


static func data() -> Dictionary:
	if _data.is_empty() and FileAccess.file_exists(DATA):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		_data = d if d is Dictionary else {}
	return _data


## Az éjszaka adott pillanatának még le nem futott fái, a fájl sorrendjében.
static func trees_for(night: int, when: String) -> Array:
	var out: Array = []
	var trees: Dictionary = data().get("trees", {})
	for id in trees:
		var t: Dictionary = trees[id]
		if int(t.get("night", 0)) == night and String(t.get("when", "")) == when \
				and GameState.flags.get("dlg_" + String(id), false) != true:
			out.append(String(id))
	return out


## Kovács arca: a sor hangulata, ha meg van adva; különben a bizalom (≤3 száraz, 4–6 fáradt, ≥7 nevet).
static func mood_for(line: Dictionary) -> String:
	if line.has("mood"):
		return String(line.mood)
	var t := Duty.meter("kovacs_trust")
	return "szaraz" if t <= 3 else ("faradt" if t <= 6 else "nevet")


static func portrait_path(line: Dictionary) -> String:
	var who := String(line.get("who", ""))
	if not PORTRAITS.has(who):
		return ""
	var name := String(PORTRAITS[who])
	if who == "kovacs":
		name = name % mood_for(line)
	return "res://art/rp/characters/%s.png" % name


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	RpThought.push_slot(self, Rect2())  # beszélgetés közben Szabó nem gondolkodik hangosan


## Lefuttat egy fát; visszatér, amikor véget ért.
func run(id: String) -> void:
	tree_id = id
	tree = data().get("trees", {}).get(id, {})
	place = String(tree.get("place", "fulke"))
	_build()
	var nid := String(tree.get("start", ""))
	var first := _first_speaker(nid)  # a beszélgetőtárs már az első (narrált) sornál a jelenetben áll
	if not first.is_empty():  # az alaparc (bizalom szerint): a mondat saját hangulata csak akkor, ha elhangzik
		_set_portrait({"who": first.who})
	var guard := 0
	while nid != "" and guard < 200:
		guard += 1
		nid = await _node(nid)
	GameState.flags["dlg_" + id] = true
	if id.begins_with("kovacs"):  # egy beszélgetés Kováccsal oldja a feszültséget
		Duty.add_dread(-2)
	finished.emit()
	queue_free()


func _build() -> void:
	if ROOM_BG.has(place) and ResourceLoader.exists(ROOM_BG[place]):
		var bg := TextureRect.new()
		bg.texture = BoothEnv._crop_16_9(load(ROOM_BG[place]))
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
	_portrait = TextureRect.new()
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.modulate.a = 0.0
	add_child(_portrait)
	_speaker = _label(23, C_NAME)
	_speaker.position = Vector2(90, 604)
	_speaker.size = Vector2(1100, 32)
	_sub = _label(24, C_TEXT)
	_sub.position = Vector2(90, 636)
	_sub.size = Vector2(1100, 76)
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 6)
	var right: bool = PORTRAIT_RIGHT.get(place, true)
	_choices.position = Vector2(80 if right else 520, 380)
	_choices.size = Vector2(700, 210)
	_choices.alignment = BoxContainer.ALIGNMENT_END
	add_child(_choices)


func _label(fs: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


# --- Csomópont ---------------------------------------------------------------------------

## Egy csomópont: belépéskori hatások, a sorok, aztán a folytatás. A következő csomópont id-je, vagy "".
func _node(nid: String) -> String:
	var node: Dictionary = tree.get("nodes", {}).get(nid, {})
	_apply(node)
	for line in node.get("lines", []):
		await _say(line)
	var choices: Array = node.get("choices", []).filter(func(c): return not c.has("if") or GameState._cond_ok(c.if))
	if not choices.is_empty():
		var c: Dictionary = choices[await _ask(choices)]
		await _say(_szabo_line(String(c.text)))
		_apply(c)
		return "" if bool(c.get("end", false)) else String(c.get("next", ""))
	for b in node.get("branches", []):
		if not b.has("if") or GameState._cond_ok(b.if):
			return String(b.get("next", ""))
	if bool(node.get("end", false)):
		return ""
	return String(node.get("next", ""))


## Az első portrés beszélő sora a kezdő csomóponttól (a next/választás láncán előre), hogy már az elején látsszon.
func _first_speaker(start: String) -> Dictionary:
	var seen := {}
	var queue := [start]
	while not queue.is_empty():
		var id := String(queue.pop_front())
		if id == "" or seen.has(id):
			continue
		seen[id] = true
		var node: Dictionary = tree.get("nodes", {}).get(id, {})
		for line in node.get("lines", []):
			if PORTRAITS.has(String(line.get("who", ""))):
				return line
		queue.append(String(node.get("next", "")))
		for c in node.get("choices", []):
			queue.append(String(c.get("next", "")))
		for b in node.get("branches", []):
			queue.append(String(b.get("next", "")))
	return {}


## Szabó válasza: az idézőjeles mondat „Szabó” néven elhangzik, a cselekvés (pl. „Kezet nyújtasz.”) narráció.
static func _szabo_line(text: String) -> Dictionary:
	var t := text.strip_edges()
	if t.begins_with("„") or t.begins_with("\""):
		return {"who": "szabo", "text": t.trim_prefix("„").trim_prefix("\"").trim_suffix("”").trim_suffix("\"")}
	return {"who": "narr", "text": t}


func _apply(d: Dictionary) -> void:
	var sets: Variant = d.get("sets", null)
	if sets != null:
		for f in (sets if sets is Array else [sets]):
			GameState.flags[String(f)] = true
	for m in d.get("meters", {}):
		Duty.add_meter(String(m), int(d.meters[m]))
	if d.has("note"):
		Duty.note(String(d.note))


# --- Megjelenítés --------------------------------------------------------------------------

func _say(line: Dictionary) -> void:
	var who := String(line.get("who", "narr"))
	_set_portrait(line)
	_speaker.text = String(NAMES.get(who, ""))
	_sub.add_theme_color_override("font_color", C_NARR if who == "narr" else C_TEXT)
	_full = TranslationServer.translate(String(line.get("text", "")))
	_shown = 0.0
	_sub.text = ""
	_typing = true
	await _tapped  # első koppintás: a gépelés végére ugrik (vagy magától kiíródik), a második lapoz
	if _typing:
		_typing = false
		_sub.text = _full
		await _tapped


func _process(delta: float) -> void:
	if _typing:
		_shown = minf(_shown + delta * TYPE_CPS, _full.length())
		_sub.text = _full.substr(0, int(_shown))
		if _shown >= _full.length():
			_typing = false


func _set_portrait(line: Dictionary) -> void:
	var who := String(line.get("who", ""))
	if who in ["narr", "szabo", "radio"]:
		return  # a narráció és Szabó alatt a beszélgetőtárs marad a képen
	var path := portrait_path(line)
	if path == "" or not ResourceLoader.exists(path):
		return
	var key := path
	if key == _portrait_who:
		return
	_portrait_who = key
	var tex := Visitor._trimmed(path)
	var h := PORTRAIT_H
	var w := h * tex.get_width() / float(tex.get_height())
	var right: bool = PORTRAIT_RIGHT.get(place, true)
	var tw := create_tween()
	if _portrait.modulate.a > 0.0:
		tw.tween_property(_portrait, "modulate:a", 0.0, 0.12)
	tw.tween_callback(func():
		_portrait.texture = tex
		_portrait.size = Vector2(w, h)
		_portrait.position = Vector2(1280 - w - 40 if right else 40, 720 - h + 20))
	tw.tween_property(_portrait, "modulate:a", 1.0, 0.13)


func _ask(choices: Array) -> int:
	for c in _choices.get_children():
		c.queue_free()
	for i in choices.size():
		var b := RpUi.link("» " + TranslationServer.translate(String(choices[i].text)), func(): _pick(i), 22)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(700, 44)
		_choices.add_child(b)
	_chosen = -1
	await _picked
	for c in _choices.get_children():
		c.queue_free()
	return _chosen


func _pick(i: int) -> void:
	if _chosen >= 0:
		return
	_chosen = i
	_picked.emit()


## Teszteknek és a gépi végigjátszásnak: a következő koppintás, illetve egy válasz kiválasztása.
func tap() -> void:
	_tapped.emit()


func choose(i: int) -> void:
	_pick(i)


func is_asking() -> bool:
	return _choices.get_child_count() > 0 and _chosen < 0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not is_asking():
			_tapped.emit()
		accept_event()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and not is_asking():
		_tapped.emit()
