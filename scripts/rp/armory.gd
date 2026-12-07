extends Control
class_name RpArmory
## Fegyverszoba: kiadás a szolgálat elején, visszavétel a végén.
## Minden lépés egy érintés (tap), az egész átugorható (skip), időnyomás nincs, bármikor bezárható.
## A fegyverkönyv bejegyzései a Duty.incident_log-ba kerülnek ("armory_issue", "armory_return"),
## így mentődnek, és az Osztály-ellenőrzés ezekből dolgozik.
## Méltányosság: az eggyel több töltény (anomália) soha nem büntet; ha bejegyzed, mindig pontos.

signal step_changed(phase: String, step: String)
signal locker_opened
signal foreign_entry_shown(night: int)          ## Lukács idegen bejegyzése (szöveg: 1. ágens)
signal serial_checked(matches: bool)
signal round_loaded(count: int)                 ## hang-horog: töltény a tárba (kattanás)
signal round_counted(count: int)                ## hang-horog: visszavételkor kiszedett töltény
signal signed(role: String)                     ## "issuer" | "receiver" | "return"
signal weapon_issued
signal extra_round_found
signal extra_round_resolved(reported: bool)
signal shortfall_flagged(missing: int)
signal weapon_returned(entry: Dictionary)
signal withheld
signal closed

const THOUGHT_SLOT := Rect2(20, 8, 620, 80)  ## Szabó gondolata: balra fent, a szekrény fölötti falon (a könyv jobbra, a gombok lent)
const ISSUE_STEPS :=["open_locker", "check_serial", "load", "sign_issuer", "sign_receiver", "done"]
const RETURN_STEPS := ["unload", "count", "resolve_extra", "sign_return", "done"]

var phase := ""            ## "" | "issue" | "return"
var step := ""
var loaded := 0
var counted := 0
var to_count := 0          ## ennyi töltény van ténylegesen a tárban visszavételkor
var expected := 0          ## a könyv szerint ennyinek kell lennie (kiadott − lövések)
var extra_round := false
var extra_reported := false
var force_extra_round := -1   ## tesztekhez: -1 = az adat dönt, 0 = nincs, 1 = van

var _title: Label
var _book: Label
var _status: Label
var _rounds: Control
var _act_btn: Button
var _skip_btn: Button
var _report_btn: Button
var _keep_btn: Button


# --- Tiszta segédfüggvények ---------------------------------------------------

static func available(night: int) -> bool:
	return night >= int(RpWeapon.data().get("unlock_night", 2))


static func rounds_per_mag() -> int:
	return int(RpWeapon.weapon_info("pa63").get("rounds", Duty.PA63_ROUNDS))


## Lesz-e ma eggyel több töltény (adatvezérelt, seedből determinisztikus).
static func extra_round_planned(night: int, seed_value: int) -> bool:
	var cfg: Dictionary = RpWeapon.data().get("anomalies", {}).get("extra_round", {})
	if night in cfg.get("nights", []).map(func(n): return int(n)):
		return true
	var chance := float(cfg.get("chance_other_nights", 0.0))
	if chance <= 0.0:
		return false
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, night, "extra_round"])
	return rng.randf() < chance


static func foreign_entry_planned(night: int) -> bool:
	var cfg: Dictionary = RpWeapon.data().get("anomalies", {}).get("foreign_entry", {})
	return night in cfg.get("nights", []).map(func(n): return int(n))


static func shots_logged(night: int) -> int:
	return Duty.incident_log.filter(func(e): return int(e.night) == night and e.type == "shot").size()


## Kell-e még visszavétel a szolgálat lezárása előtt.
static func return_required() -> bool:
	return Duty.ammo_issued > 0


# --- Kiadás -------------------------------------------------------------------

func start_issue() -> void:
	phase = "issue"
	loaded = 0
	if RpInspection.weapon_withheld(GameState.night):
		_set_step("done")
		withheld.emit()
		_refresh()
		return
	_set_step("open_locker")


# --- Visszavétel --------------------------------------------------------------

func start_return() -> void:
	phase = "return"
	counted = 0
	extra_reported = false
	expected = maxi(Duty.ammo_issued - shots_logged(GameState.night), 0)
	var planned := extra_round_planned(GameState.night, GameState.seed_value)
	if force_extra_round >= 0:
		planned = force_extra_round == 1
	extra_round = planned and Duty.ammo_issued > 0
	to_count = Duty.ammo_in_mag + (1 if extra_round else 0)
	_set_step("unload" if Duty.ammo_issued > 0 else "done")


## Egy érintés: az aktuális lépés egy egysége (egy töltény, egy aláírás).
func tap() -> void:
	match step:
		"open_locker":
			locker_opened.emit()
			if foreign_entry_planned(GameState.night):
				foreign_entry_shown.emit(GameState.night)
			_set_step("check_serial")
		"check_serial":
			serial_checked.emit(true)
			_set_step("load")
		"load":
			loaded += 1
			round_loaded.emit(loaded)
			Sfx.play("round_click", -6.0)
			if loaded >= rounds_per_mag():
				_set_step("sign_issuer")
		"sign_issuer":
			signed.emit("issuer")
			_set_step("sign_receiver")
		"sign_receiver":
			signed.emit("receiver")
			_finish_issue()
		"unload":
			if to_count > 0:
				_set_step("count")
			else:
				_after_count()
		"count":
			counted += 1
			round_counted.emit(counted)
			Sfx.play("round_click", -8.0)
			if counted >= to_count:
				_after_count()
		"sign_return":
			signed.emit("return")
			_finish_return()
	_refresh()


## Átugrás: a lépések magától lefutnak, egészen a következő valódi döntésig (eggyel több töltény).
func skip() -> void:
	var guard := 64
	while step != "" and step != "done" and step != "resolve_extra" and guard > 0:
		tap()
		guard -= 1


## Eggyel több töltény: bejegyzed (anomália-jelentés, soha nem büntet) vagy nem.
func resolve_extra(report: bool) -> void:
	if step != "resolve_extra":
		return
	extra_reported = report
	if report:
		Duty.log_incident("anomaly", {"kind": "extra_round", "source": "armory"}, true)
	else:
		Duty.log_incident("extra_round", {"concealed": true}, false)
	extra_round_resolved.emit(report)
	_set_step("sign_return")
	_refresh()


func _after_count() -> void:
	var real := to_count - (1 if extra_round else 0)
	if real < expected:
		var missing := expected - real
		Duty.log_incident("ammo_shortfall", {"missing": missing, "expected": expected, "counted": real}, true)
		shortfall_flagged.emit(missing)
	if extra_round:
		extra_round_found.emit()
		_set_step("resolve_extra")
	else:
		_set_step("sign_return")


func _finish_issue() -> void:
	Duty.issue_weapon()
	var info := RpWeapon.weapon_info("pa63")
	Duty.log_incident("armory_issue", {"weapon": "pa63", "serial": info.get("serial", ""),
		"serial_checked": true, "issued": Duty.ammo_issued, "issuer_signed": true,
		"receiver_signed": true}, false)
	weapon_issued.emit()
	_set_step("done")


func _finish_return() -> void:
	var real := to_count - (1 if extra_round else 0)
	var note := ""
	if extra_round and extra_reported:
		note = "1 db többlet töltény, borítékolva"
	var entry := {"weapon": "pa63", "serial": RpWeapon.weapon_info("pa63").get("serial", ""),
		"issued": Duty.ammo_issued, "returned": real, "shots_logged": shots_logged(GameState.night),
		"expected": expected, "extra_round": extra_round, "extra_reported": extra_reported, "note": note}
	Duty.log_incident("armory_return", entry, false)
	# A fegyver a szekrényben: a könyv lezárva, a szolgálat lezárását a lőszer már nem tartja vissza.
	Duty.ammo_issued = 0
	Duty.ammo_in_mag = 0
	Duty.changed.emit()
	weapon_returned.emit(entry)
	_set_step("done")


func _set_step(s: String) -> void:
	step = s
	step_changed.emit(phase, s)


# --- Megjelenítés (R2-stílus: sötétítés, papírlap, alsó gombsor, horgonyokhoz kötve) ---

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	RpThought.push_slot(self, THOUGHT_SLOT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.2)  # a festett fegyverszoba (a fegyverállvánnyal) látszódjon
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var paper := PanelContainer.new()
	# a fegyverkönyv lapja a pult jobb oldalán, balra a szoba és a szekrény szabad
	paper.anchor_left = 0.5
	paper.anchor_right = 0.95
	paper.anchor_top = 0.08
	paper.anchor_bottom = 0.52
	paper.rotation = deg_to_rad(-1.2)
	paper.offset_left = 0
	paper.offset_right = 0
	paper.offset_top = 0
	paper.offset_bottom = 0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.86, 0.83, 0.74)
	sb.set_content_margin_all(24)
	paper.add_theme_stylebox_override("panel", sb)
	add_child(paper)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	paper.add_child(col)
	_title = _label(col, 26)
	_book = _label(col, 18)
	_rounds = Control.new()
	_rounds.custom_minimum_size = Vector2(0, 70)
	_rounds.draw.connect(_draw_rounds)
	col.add_child(_rounds)
	_status = _label(col, 18)

	var bar := HBoxContainer.new()
	bar.anchor_left = 0.05
	bar.anchor_right = 0.95
	bar.anchor_top = 0.84
	bar.anchor_bottom = 0.97
	bar.alignment = BoxContainer.ALIGNMENT_END
	bar.add_theme_constant_override("separation", 34)
	add_child(bar)
	var t: Dictionary = RpWeapon.data().get("texts", {})
	_act_btn = _btn(bar, "", tap)
	_report_btn = _btn(bar, String(t.get("extra_report", "Bejegyzem")), func(): resolve_extra(true))
	_keep_btn = _btn(bar, String(t.get("extra_keep", "Nem jegyzem be")), func(): resolve_extra(false))
	_skip_btn = _btn(bar, String(t.get("skip", "Átugrás")), func():
		skip()
		_refresh())
	_btn(bar, String(t.get("close", "Vissza")), close)
	_refresh()


func open_for(p: String) -> void:
	visible = true
	if p == "issue":
		start_issue()
	else:
		start_return()
	Sfx.play("paper_rustle", -4.0)
	_refresh()


func close() -> void:
	visible = false
	closed.emit()


func _label(parent: Control, font_size: int) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color(0.12, 0.11, 0.1))
	parent.add_child(l)
	return l


func _btn(parent: Control, text: String, cb: Callable) -> Button:
	var b := RpUi.link(text, cb, 24)  # keret nélküli szöveglink a festett szobán
	parent.add_child(b)
	return b


const STEP_TEXT_KEYS := {"open_locker": "open_locker", "check_serial": "serial_ok", "load": "load_round",
	"sign_issuer": "sign_issuer", "sign_receiver": "sign_receiver", "unload": "unload",
	"count": "count_round", "sign_return": "sign_return"}


func _refresh() -> void:
	if _act_btn == null:
		return
	var t: Dictionary = RpWeapon.data().get("texts", {})
	var info := RpWeapon.weapon_info("pa63")
	_title.text = "Fegyverkönyv – %d. éj – %s" % [GameState.night, "kiadás" if phase == "issue" else "visszavétel"]
	_book.text = "%s   Gyári szám a könyvben: %s   A fegyveren: %s" % [info.get("name", "PA-63"),
		info.get("serial", ""), info.get("serial", "") if step != "open_locker" else "—"]
	var choosing := step == "resolve_extra"
	_act_btn.visible = STEP_TEXT_KEYS.has(step)
	_act_btn.text = String(t.get(STEP_TEXT_KEYS.get(step, ""), ""))
	_skip_btn.visible = _act_btn.visible
	_report_btn.visible = choosing
	_keep_btn.visible = choosing
	if step == "done" and RpInspection.weapon_withheld(GameState.night) and phase == "issue":
		_status.text = String(t.get("withheld", ""))
	elif choosing:
		_status.text = "A tárban eggyel több töltény van, mint amennyit a könyv szerint kiadtál."
	elif phase == "return" and step != "done":
		_status.text = "Várható: %d db. Megszámolva: %d db." % [expected, counted]
	else:
		_status.text = ""
	_rounds.queue_redraw()


## Töltények sorban: kiadáskor a betöltöttek, visszavételkor a megszámoltak teltek.
func _draw_rounds() -> void:
	var n := rounds_per_mag() if phase == "issue" else maxi(to_count, expected)
	var filled := loaded if phase == "issue" else counted
	for i in n:
		var r := Rect2(Vector2(i * 34.0, 10), Vector2(18, 50))
		var c := Color(0.62, 0.5, 0.25) if i < filled else Color(0.3, 0.28, 0.25, 0.35)
		_rounds.draw_rect(r, c)
