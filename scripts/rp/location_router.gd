extends Control
class_name LocationRouter
## Helyszín-router (4. ágens): az éjszaka szakaszai (Phase), helyszínváltás ajtókon át,
## éjszakánkénti feloldás, Kovács átvétele és az eseményvezérelt falióra.
##
## - Navigáció csak a fikción belül: érinthető ajtók és lépcsők (data/rp/locations.json "doors").
##   Nincs térkép-menü, nincs időköltség.
## - Átmenet: ajtónyitás, hideg pára a képernyő szélén, a következő helyiség fénye beömlik,
##   majd kemény vágás. Nincs áttűnés. Egy érintés átugorja.
## - A fülke soha nem őrizetlen: ha a játékos szolgálat közben elhagyja, kovacs_takeover jel megy
##   (a fő ágens köti a booth logikájához); ha Kovács még nincs beosztva, a fülke nem hagyható el.
## - Az óra nem valós időben jár: csak eseményre lép (advance_clock), és soha nem hátra.

enum Phase {SZOLGALATATVETEL, FULKE, NYOMOZAS, LEZARAS, REGGEL}

signal phase_changed(phase: int)
signal location_changed(from_id: String, to_id: String)
signal view_ready(id: String, view: Control)        ## új nézet: itt köthetők a torony jelei
signal transition_started(from_id: String, to_id: String)
signal transition_finished(to_id: String)
signal door_refused(target_id: String, reason: String)
signal kovacs_takeover(destination: String)          ## a játékos elhagyta a fülkét: Kovács a pultnál
signal kovacs_handback(from_id: String)              ## a játékos visszaért (vagy a pult bezárt)
signal clock_changed(text: String)

const DATA_PATH := "res://data/rp/locations.json"
const NIGHTS_PATH := "res://data/rp/nights.json"
const CLOCK_ORIGIN := 19 * 60
const SODIUM := Color(1.0, 0.62, 0.28)

var data: Dictionary = {}
var locations: Dictionary = {}
var night := 1
var phase: int = Phase.SZOLGALATATVETEL
var current_id := ""
var kovacs_at_desk := false
var attention_fn: Callable   ## (helyiség id) -> bool: van-e ott most dolgod (jelzőpötty az ajtón)
var doors_blocked_fn: Callable  ## igaz, amíg a helyiség fölött egy képernyő nyitva van (fegyverkönyv, irat, közelkép): az ajtók rejtve
var room_title: Label        ## belépéskor a helyiség neve, írógéppel, aztán elhalványul
var _title_tw: Tween
var booth_lock_reason := ""          ## a fő ágens állítja (pl. utas a pultnál): amíg nem üres, a fülke nem hagyható el
var instant_transitions := false     ## tesztekhez / csökkentett mozgáshoz: azonnali vágás
var clock_minutes := 0               ## 19:00 óta eltelt percek (eseményvezérelt)
var gates: Dictionary = {}           ## nyitott kapuk: gate -> adat (pl. torony_hivas -> {sector, source})
var view: Control

var view_root: Control
var door_root: Control
var fx_root: Control
var clock_label: Label
var notice_label: Label

var _externals: Dictionary = {}      ## id -> Control (pl. az R2 fülke, a Booth)
var _unlock_table: Dictionary = {}   ## éj (int) -> Array[String] token
var _busy := false
var _fx: Control
var _fx_tween: Tween
var _fx_cut: Callable
var _notice_serial := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if data.is_empty():
		load_data()
	_build_ui()
	resized.connect(func(): _build_doors())


func load_data(path := DATA_PATH) -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string(path))
	locations = data.get("locations", {})
	_load_unlocks()


func _build_ui() -> void:
	view_root = _layer("Views", Control.MOUSE_FILTER_IGNORE)
	door_root = _layer("Doors", Control.MOUSE_FILTER_IGNORE)
	fx_root = _layer("Transition", Control.MOUSE_FILTER_IGNORE)
	clock_label = Label.new()
	clock_label.name = "Clock"
	clock_label.add_theme_font_size_override("font_size", 22)
	clock_label.add_theme_color_override("font_color", SODIUM)
	clock_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	add_child(clock_label)
	clock_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	clock_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	clock_label.offset_right = -18
	clock_label.offset_top = 12
	notice_label = Label.new()
	notice_label.name = "Notice"
	notice_label.add_theme_font_size_override("font_size", 18)
	notice_label.add_theme_color_override("font_color", Color(0.86, 0.9, 0.86))
	notice_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(notice_label)
	notice_label.anchor_left = 0.2
	notice_label.anchor_right = 0.8
	notice_label.anchor_top = 0.86
	notice_label.anchor_bottom = 0.86
	notice_label.visible = false
	room_title = Label.new()  # belépéskor a helyiség neve: középen, a fejlécek és a gondolat-sávok között
	room_title.name = "RoomTitle"
	room_title.add_theme_font_override("font", ReportForm.typewriter_font())
	room_title.add_theme_font_size_override("font_size", 34)
	room_title.add_theme_color_override("font_color", Color(0.93, 0.88, 0.76))
	room_title.add_theme_constant_override("outline_size", 8)
	room_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	room_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	room_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(room_title)
	room_title.anchor_left = 0.3
	room_title.anchor_right = 0.7
	room_title.anchor_top = 0.69
	room_title.anchor_bottom = 0.69
	room_title.visible = false
	_update_clock_label()


## Belépéskor a helyiség neve (locations.json „title”), 1,6 mp, aztán 0,6 mp alatt elhalványul.
func _show_title(id: String) -> void:
	var t := String(locations.get(id, {}).get("title", ""))
	if room_title == null or t == "" or not is_inside_tree():
		return
	if _title_tw and _title_tw.is_valid():
		_title_tw.kill()
	room_title.text = t
	room_title.modulate.a = 1.0
	room_title.visible = true
	_title_tw = create_tween()
	_title_tw.tween_interval(1.6)
	_title_tw.tween_property(room_title, "modulate:a", 0.0, 0.6)
	_title_tw.tween_callback(func(): room_title.visible = false)


func _process(_delta: float) -> void:
	if door_root:
		door_root.visible = not (doors_blocked_fn.is_valid() and bool(doors_blocked_fn.call()))


func _input(event: InputEvent) -> void:  # kattintásra a helyiség neve azonnal eltűnik (nem nyeli el)
	if room_title and room_title.visible and event.is_pressed() and (event is InputEventMouseButton or event is InputEventKey):
		if _title_tw and _title_tw.is_valid():
			_title_tw.kill()
		room_title.visible = false


func _layer(n: String, mf: int) -> Control:
	var c := Control.new()
	c.name = n
	c.mouse_filter = mf
	add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


# --- Éjszaka és szakaszok -----------------------------------------------

## Új éjszaka: szolgálatátvétel, 19:00, kapuk zárva, a kezdő helyszínen (alapból ügyeleti szoba).
func start_night(n: int, start_id := "") -> void:
	night = n
	phase = Phase.SZOLGALATATVETEL
	clock_minutes = 0
	gates = {}
	booth_lock_reason = ""
	kovacs_at_desk = false
	_busy = false
	_kill_fx()
	advance_clock(_phase_event(phase))
	var sid := start_id
	if sid == "":
		sid = String(data.get("phase_start", {}).get(phase_name(phase), booth_id()))
	var from := current_id
	current_id = sid
	_show(sid)
	location_changed.emit(from, sid)
	phase_changed.emit(phase)
	_update_clock_label()


## A szakasz csak előre léphet (egy éjszakán belül). A fülke soha nem marad őrizetlen:
## ha a fülke-szakasz kezdetén a játékos máshol van, Kovács veszi át, vagy ha még nincs beosztva,
## a játékos a fülkébe kerül.
func set_phase(p: int) -> void:
	if p == phase:
		return
	if p < phase:
		push_warning("A szakasz nem léphet vissza: %s -> %s" % [phase_name(phase), phase_name(p)])
		return
	phase = p
	advance_clock(_phase_event(p))
	if _is_service_phase(p) and current_id != booth_id():
		if kovacs_available():
			if not kovacs_at_desk:
				kovacs_at_desk = true
				kovacs_takeover.emit(current_id)
		else:
			_arrive(booth_id())
	elif not _is_service_phase(p) and kovacs_at_desk:
		kovacs_at_desk = false
		kovacs_handback.emit(current_id)
	_build_doors()
	phase_changed.emit(p)


func advance_phase() -> void:
	set_phase(mini(phase + 1, Phase.REGGEL))


static func phase_name(p: int) -> String:
	return Phase.keys()[p]


func _phase_event(p: int) -> String:
	return String(data.get("clock", {}).get("phase_events", {}).get(phase_name(p), ""))


func _is_service_phase(p: int) -> bool:
	return phase_name(p) in data.get("takeover", {}).get("phases", ["FULKE", "NYOMOZAS"])


func booth_id() -> String:
	return String(data.get("takeover", {}).get("booth", "fulke"))


# --- Feloldás és belépési szabályok -------------------------------------

## nights.json "unlocks" az irányadó minden tokenre, amit említ; amit nem említ, arra a
## locations.json "unlock_fallback" táblája érvényes (így a két adatfájl nem akad össze).
func _load_unlocks() -> void:
	var from_nights := {}
	if FileAccess.file_exists(NIGHTS_PATH):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(NIGHTS_PATH))
		var entries := []   # [night, unlocks]
		if j is Array:
			for i in j.size():
				if j[i] is Dictionary:
					entries.append([int(j[i].get("night", i + 1)), j[i]])
		elif j is Dictionary:
			if j.get("nights") is Array:
				for i in j.nights.size():
					if j.nights[i] is Dictionary:
						entries.append([int(j.nights[i].get("night", i + 1)), j.nights[i]])
			else:
				for k in j:
					if j[k] is Dictionary and String(k).is_valid_int():
						entries.append([int(k), j[k]])
		for e in entries:
			if e[1].get("unlocks") is Array:
				from_nights[e[0]] = e[1].unlocks
	var mentioned := {}
	for n in from_nights:
		for t in from_nights[n]:
			mentioned[String(t)] = true
	var tbl := {}
	for n in from_nights:
		tbl[int(n)] = Array(from_nights[n]).map(func(t): return String(t))
	var fb: Dictionary = data.get("unlock_fallback", {})
	for k in fb:
		for t in fb[k]:
			if not mentioned.has(String(t)):
				if not tbl.has(int(k)):
					tbl[int(k)] = []
				tbl[int(k)].append(String(t))
	_unlock_table = tbl


## Tesztekhez / a fő ágensnek: a feloldási tábla közvetlen megadása (éj -> tokenek).
func set_unlock_table(tbl: Dictionary) -> void:
	_unlock_table = {}
	for k in tbl:
		_unlock_table[int(k)] = Array(tbl[k]).map(func(t): return String(t))
	_build_doors()


func unlocked_tokens(n := -1) -> Dictionary:
	if n < 0:
		n = night
	var out := {}
	for k in _unlock_table:
		if int(k) <= n:
			for t in _unlock_table[k]:
				out[t] = true
	return out


func has_token(token: String) -> bool:
	return unlocked_tokens().has(token)


func is_unlocked(id: String) -> bool:
	var tokens := unlocked_tokens()
	for t in locations.get(id, {}).get("unlock", [id]):
		if tokens.has(String(t)):
			return true
	return false


func kovacs_available() -> bool:
	return has_token(String(data.get("takeover", {}).get("requires", "kovacs")))


## Miért nem lehet most belépni? Üres szöveg = szabad az út.
func why_locked(id: String) -> String:
	if not locations.has(id):
		return "Ilyen helyiség nincs a 2-es átkelőn."
	if id == current_id:
		return "Már itt vagy."
	if phase == Phase.REGGEL:
		return "Hajnal van. A szolgálat véget ért."
	var loc: Dictionary = locations[id]
	if not is_unlocked(id):
		return String(loc.get("locked_text", "Ez az ajtó zárva. A kulcs nem nálad van."))
	if not phase_name(phase) in loc.get("phases", []):
		return String(loc.get("closed_text", "Szolgálati okból most nem lehet bemenni."))
	var gate := String(loc.get("gate", ""))
	if gate != "" and not gates.has(gate):
		return String(loc.get("gate_text", "Most nincs itt dolgod."))
	if current_id == booth_id() and _is_service_phase(phase) and not kovacs_at_desk:
		if not kovacs_available():
			return "A fülke nem maradhat őrizetlenül, és ma éjjel nincs, aki átvegye a pultot."
		if booth_lock_reason != "":
			return booth_lock_reason
	return ""


func can_enter(id: String) -> bool:
	return why_locked(id) == ""


## Esemény-kapu nyitása/zárása (pl. "torony_hivas" riasztásra, adat: {sector, source}).
func set_gate(gate: String, open: bool, info := {}) -> void:
	if open:
		gates[gate] = info
	else:
		gates.erase(gate)
	_build_doors()


# --- Navigáció ----------------------------------------------------------

## Átmegy egy helyszínre. Ha az aktuális helyszín egyik ajtaja oda vezet, annak a mozdulatával.
## Visszaadja, sikerült-e elindulni; ha nem, door_refused jel és rövid felirat a fikción belül.
func go_to(id: String, door := {}) -> bool:
	if _busy:
		return false
	var reason := why_locked(id)
	if reason != "":
		door_refused.emit(id, reason)
		_notice(reason)
		return false
	if door.is_empty():
		door = _door_to(id)
	var from := current_id
	_busy = true
	notice_label.visible = false
	if from == booth_id() and _is_service_phase(phase) and not kovacs_at_desk:
		kovacs_at_desk = true
		kovacs_takeover.emit(id)
	transition_started.emit(from, id)
	if instant_transitions or door.is_empty() or not is_inside_tree():
		_arrive(id)
	else:
		_play_transition(door, id)
	return true


func _door_to(id: String) -> Dictionary:
	for d in locations.get(current_id, {}).get("doors", []):
		if String(d.to) == id:
			return d
	return {}


func _arrive(id: String) -> void:
	var from := current_id
	current_id = id
	_show(id)
	if id == booth_id() and kovacs_at_desk:
		kovacs_at_desk = false
		kovacs_handback.emit(from)
	_busy = false
	_update_clock_label()
	_show_title(id)
	location_changed.emit(from, id)
	transition_finished.emit(id)


func is_transitioning() -> bool:
	return _busy


## Külső nézet bejegyzése egy helyszínhez (pl. a fülkéhez az R2 Booth). A router a saját
## nézet-rétegébe teszi, és távozáskor csak elrejti, így a fülke logikája tovább fut.
func register_external(id: String, node: Control) -> void:
	_externals[id] = node
	if node.get_parent() != view_root:
		if node.get_parent():
			node.reparent(view_root, false)
		else:
			view_root.add_child(node)
	view_root.move_child(node, 0)
	node.visible = id == current_id
	if id == current_id:
		_show(id)


func _show(id: String) -> void:
	if view and is_instance_valid(view):
		if view in _externals.values():
			view.visible = false
		else:
			view.queue_free()
	view = null
	if _externals.has(id):
		view = _externals[id]
		view.visible = true
	else:
		var loc: Dictionary = locations.get(id, {})
		var v: Scene25D
		if String(loc.get("kind", "scene")) == "tower":
			var t := RpTower.new()
			t.setup(id, loc, _tower_ctx(loc))
			t.alarm_decided.connect(_on_alarm_decided.bind(String(loc.get("gate", ""))))
			v = t
		else:
			v = Scene25D.new()
			v.setup(id, loc, {"night": night})
		v.name = "View_" + id
		view_root.add_child(v)
		view = v
	_build_doors()
	view_ready.emit(id, view)


func _tower_ctx(loc: Dictionary) -> Dictionary:
	return {"night": night, "kod": Duty.meter("kod"), "alarm": gates.get(String(loc.get("gate", "")), {}),
		"camera": has_token("fenykepezo")}


func _on_alarm_decided(_verdict: String, _entry: Dictionary, gate: String) -> void:
	if gate != "":
		set_gate(gate, false)
	advance_clock("riasztas_lezarva")


# --- Ajtók --------------------------------------------------------------

func _build_doors() -> void:
	if door_root == null:
		return
	for c in door_root.get_children():
		c.queue_free()
	if phase == Phase.REGGEL or current_id == "":
		return
	var vs := size if size.x > 1.0 else Scene25D.DESIGN
	for d in locations.get(current_id, {}).get("doors", []):
		var to := String(d.to)
		if bool(d.get("hidden_when_locked", false)) and not is_unlocked(to):
			continue
		# a festett tárgy (pl. a fülke fala) is nyitja, de a link mindig látszik: a link_rect helyén
		var lr: Variant = d.get("link_rect", null) if bool(d.get("prop", false)) else d.rect
		if lr == null:
			continue
		var locked := why_locked(to) != ""
		# keret nélküli szöveglink a helyiség szélén (a festett tér szabad marad); a zárt halvány, kattintásra
		# megmondja, miért zárt (go_to → _notice)
		var b := RpUi.link(String(d.get("label", "")), go_to.bind(to, d), 20)
		b.name = "Door_" + String(d.id)
		var r := Scene25D.design_to_view(Scene25D.to_rect(lr), vs)
		b.position = r.position
		b.size = r.size
		b.custom_minimum_size = Vector2(maxf(r.size.x, 48.0), 48.0)  # telefonon is elsőre eltalálható
		if locked:
			b.add_theme_color_override("font_color", RpUi.DIM)
		b.set_meta("door", d)
		b.set_meta("locked", locked)
		door_root.add_child(b)
		_apply_attention(b)


## Jelzőpötty az ajtón, ha ott dolgod van (az attention_fn mondja meg; a zárt ajtó nem kap).
func _apply_attention(b: Button) -> void:
	var to := String(b.get_meta("door", {}).get("to", ""))
	var want: bool = not bool(b.get_meta("locked", false)) and attention_fn.is_valid() and bool(attention_fn.call(to))
	var dot: Label = b.get_node_or_null("Dot")
	if not want:
		if dot:
			dot.queue_free()
		return
	if dot:
		return
	dot = Label.new()
	dot.name = "Dot"
	dot.text = "●"
	dot.add_theme_color_override("font_color", SODIUM)
	dot.add_theme_font_size_override("font_size", 14)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.position = Vector2(-16, b.size.y * 0.5 - 11)
	b.add_child(dot)
	if not Scene25D._reduced_motion():  # lassan pulzál
		var tw := dot.create_tween().set_loops()
		tw.tween_property(dot, "modulate:a", 0.3, 0.9).set_trans(Tween.TRANS_SINE)
		tw.tween_property(dot, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE)


## A jelzőpöttyök frissítése (pl. új jelentendő esemény, riasztás) az ajtók újraépítése nélkül.
func refresh_attention() -> void:
	if door_root == null:
		return
	for b in door_buttons():
		_apply_attention(b)


func door_buttons() -> Array:
	return door_root.get_children().filter(func(c): return not c.is_queued_for_deletion())


# --- Átmenet: ajtó, pára, fény, kemény vágás ----------------------------

func _play_transition(door: Dictionary, to_id: String) -> void:
	_kill_fx()
	var reduced := Scene25D._reduced_motion()
	var vs := size
	var to_loc: Dictionary = locations.get(to_id, {})
	var light := Scene25D.to_color(to_loc.get("light", [1.0, 0.62, 0.28]))
	var dr := Scene25D.design_to_view(Scene25D.to_rect(door.get("rect", [0.4, 0.2, 0.2, 0.7])), vs)
	var hinge_left := String(door.get("hinge", "left")) == "left"
	_fx = Control.new()
	_fx.name = "DoorFx"
	_fx.mouse_filter = Control.MOUSE_FILTER_STOP
	fx_root.add_child(_fx)
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# a nyílás mögött a következő helyiség fénye
	var gap := ColorRect.new()
	gap.color = light
	gap.position = dr.position
	gap.size = dr.size
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.add_child(gap)
	# a beömlő fény a padlón: trapéz a küszöbtől a szoba felé
	var spill := Polygon2D.new()
	var base_y := dr.end.y
	var cx := dr.get_center().x
	spill.position = Vector2(cx, base_y)
	spill.polygon = PackedVector2Array([Vector2(-dr.size.x * 0.5, 0), Vector2(dr.size.x * 0.5, 0),
		Vector2(dr.size.x * 1.6, vs.y * 0.22), Vector2(-dr.size.x * 1.6, vs.y * 0.22)])
	spill.color = Color(light, 0.38)
	spill.scale = Vector2(0.05, 0.05)
	_fx.add_child(spill)
	# az ajtólap: a zsanér körül fordul (perspektivikusan keskenyedik)
	var leaf := ColorRect.new()
	leaf.color = Color(0.1, 0.085, 0.07)
	leaf.position = dr.position
	leaf.size = dr.size
	leaf.pivot_offset = Vector2(0.0 if hinge_left else dr.size.x, dr.size.y * 0.5)
	leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.add_child(leaf)
	var cold := float(to_loc.get("cold", 0.6))
	var vapour: Array[CPUParticles2D] = []
	if not reduced:
		vapour.append(_vapour(Rect2(dr.position, dr.size), Vector2(1 if hinge_left else -1, 0), int(24 * cold)))
		vapour.append(_vapour(Rect2(0, 0, 18, vs.y), Vector2.RIGHT, int(18 * cold)))
		vapour.append(_vapour(Rect2(vs.x - 18, 0, 18, vs.y), Vector2.LEFT, int(18 * cold)))
	var t_open := 0.15 if reduced else 0.36
	_fx_cut = func():
		if not is_instance_valid(_fx) or _fx.get_meta("cut", false):
			return
		_fx.set_meta("cut", true)
		_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gap.queue_free()
		spill.queue_free()
		leaf.queue_free()
		_arrive(to_id)
	_fx.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			_skip_transition())
	_fx_tween = create_tween()
	_fx_tween.tween_property(leaf, "scale:x", 0.08, t_open).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_fx_tween.parallel().tween_property(spill, "scale", Vector2.ONE, t_open + 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_fx_tween.tween_interval(0.08)
	_fx_tween.tween_callback(_fx_cut)
	# a pára még megül a képernyő szélén az új helyiségben, aztán magától elfogy
	_fx_tween.tween_callback(func():
		for p in vapour:
			if is_instance_valid(p):
				p.emitting = false)
	_fx_tween.tween_interval(0.0 if reduced else 1.3)
	_fx_tween.tween_callback(_kill_fx)


## Egy érintés: az átmenet azonnal a vágásra ugrik.
func _skip_transition() -> void:
	if _fx_tween and _fx_tween.is_valid():
		_fx_tween.kill()
	if _fx_cut.is_valid():
		_fx_cut.call()
	_kill_fx()


func _kill_fx() -> void:
	if _fx_tween and _fx_tween.is_valid():
		_fx_tween.kill()
	_fx_tween = null
	if _fx and is_instance_valid(_fx):
		_fx.queue_free()
	_fx = null


func _vapour(r: Rect2, dir: Vector2, amount: int) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = r.get_center()
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = r.size * 0.5
	p.amount = maxi(amount, 4)
	p.lifetime = 1.4
	p.explosiveness = 0.35
	p.direction = dir
	p.spread = 25.0
	p.gravity = Vector2(0, -12)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 55.0
	p.scale_amount_min = 0.8
	p.scale_amount_max = 2.2
	p.texture = _puff_texture()
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.9, 0.95, 0.95, 0.16))
	ramp.set_color(1, Color(0.9, 0.95, 0.95, 0.0))
	p.color_ramp = ramp
	_fx.add_child(p)
	p.emitting = true
	return p


static var _puff: GradientTexture2D

static func _puff_texture() -> GradientTexture2D:
	if _puff == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		_puff = GradientTexture2D.new()
		_puff.gradient = g
		_puff.fill = GradientTexture2D.FILL_RADIAL
		_puff.fill_from = Vector2(0.5, 0.5)
		_puff.fill_to = Vector2(1.0, 0.5)
		_puff.width = 48
		_puff.height = 48
	return _puff


# --- Falióra (eseményvezérelt) -----------------------------------------

## Az óra egy eseményre lép. Ismert esemény (clock.events) a saját idejére ugrik, ismeretlen
## (pl. "atkelo", "riasztas") step_minutes-zal lép. Soha nem megy vissza, és amíg a szolgálat
## tart, nem lépi át a service_cap-et (a 05:00 a lezárásé).
func advance_clock(event := "") -> String:
	var c: Dictionary = data.get("clock", {})
	var events: Dictionary = c.get("events", {})
	var target := clock_minutes + int(c.get("step_minutes", 20))
	if event != "" and events.has(event):
		target = parse_clock(String(events[event]))
	var cap := 11 * 60
	if phase < Phase.LEZARAS:
		cap = parse_clock(String(c.get("service_cap", "04:40")))
	target = mini(target, cap)
	if target > clock_minutes:
		clock_minutes = target
		_update_clock_label()
		clock_changed.emit(clock_text())
	return clock_text()


func clock_text() -> String:
	var m := (CLOCK_ORIGIN + clock_minutes) % 1440
	return "%02d:%02d" % [m / 60, m % 60]


## "HH:MM" -> 19:00 óta eltelt percek.
static func parse_clock(s: String) -> int:
	var p := s.split(":")
	var m := int(p[0]) * 60 + (int(p[1]) if p.size() > 1 else 0)
	return (m - CLOCK_ORIGIN + 1440) % 1440


func _update_clock_label() -> void:
	if clock_label:
		clock_label.text = clock_text()
		# a fülkében a festett naptár mondja meg az időt (rámutatáskor): az óra ne takarja
		clock_label.visible = current_id != booth_id()


# --- Felirat ------------------------------------------------------------

func _notice(text: String) -> void:
	if notice_label == null:
		return
	RpThought.yield_to_speech()  # az értesítés elsőbb: a gondolat nem csúszik rá
	notice_label.text = text
	notice_label.visible = true
	_notice_serial += 1
	var serial := _notice_serial
	if is_inside_tree():
		get_tree().create_timer(4.0).timeout.connect(func():
			if serial == _notice_serial and is_instance_valid(notice_label):
				notice_label.visible = false)
