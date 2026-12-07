class_name RpThought
extends Control
## Szabó gondolata: dőlt, halvány krémszínű felirat, név nélkül. Soha nem csúszik más szövegre:
## - HELY: a legfelső élő hely téglalapjába íródik (push_slot). Alapból a fülke alja, a beszéd helye; a többi
##   képernyő (fegyverszoba, szemle, torony, tálca) a saját szabad sávját adja. Üres téglalap = itt most
##   nincs gondolat (telex, irat, űrlap, közelkép): vár, és ha elavul, elmarad.
## - ELSŐBBSÉG: a beszéd és a router értesítése elsőbb. Ha megszólalnak (yield_to_speech), a látszó gondolat
##   elhalványul és elmarad; új gondolat addig nem indul, amíg ők látszanak (blocker).
## - FRISSESSÉG: a gondolat egy helyiséghez tartozhat (context); ha közben továbbmentél, vagy 6 mp-nél
##   tovább várt, elmarad. Egyszerre legfeljebb egy vár.
## - IDŐZÍTÉS: gyors gépelés, 2,5–5 mp; bármilyen kattintás vagy billentyű a végére ugratja, majd elhalványítja.

const COLOR := Color(0.85, 0.81, 0.72, 0.8)
const TYPE_CPS := 55.0
const FADE := 0.25
const QUICK_FADE := 0.2
const MAX_WAIT := 6.0
const FONT_SIZE := 22
const MIN_FONT := 15
const DEFAULT_SLOT := Rect2(110, 612, 1060, 92)   ## a fülke alja: a beszéd helye (felváltva)

static var current: RpThought

var blocker: Callable        ## igaz, amíg beszéd-felirat vagy értesítés látszik
var context_fn: Callable     ## a mostani helyiség id-je (a router current_id-je)
var _label: Label
var _box: Control
static var _slots: Array = []  ## [{owner, rect}]: statikus, mert a képernyők előbb is létrejöhetnek, mint a kijelző
var _pending := {}           ## {text, context, age}
var _full := ""
var _context := ""
var _shown := 0.0
var _hold := 0.0
var _fade := -1.0            ## >= 0: halványul (hátralévő idő)
var _fade_len := FADE


## Bárhonnan: a gondolat megjelenik, ha van kijelző (az R2-ben és a tesztekben nincs: csendben elnyeli).
static func say(text: String, context := "") -> void:
	if text != "" and is_instance_valid(current):
		current.show_thought(text, context)


## A beszéd vagy az értesítés megszólal: a látszó gondolat gyorsan elhalványul, a várakozó elmarad.
static func yield_to_speech() -> void:
	if is_instance_valid(current):
		current._yield()


## Egy képernyő szabad helye a gondolatnak (üres téglalap: itt nincs gondolat). Az owner kilépésekor vagy
## elrejtésekor magától kikerül.
static func push_slot(owner: Node, rect: Rect2) -> void:
	_slots = _slots.filter(func(s): return is_instance_valid(s.owner) and s.owner != owner)
	_slots.append({"owner": owner, "rect": rect})
	if not owner.has_meta("_thought_slot"):  # kilépéskor magától kikerül
		owner.set_meta("_thought_slot", true)
		owner.tree_exiting.connect(func(): _slots = _slots.filter(func(s): return is_instance_valid(s.owner) and s.owner != owner))


func _ready() -> void:
	current = self
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 50
	_label = Label.new()
	var fv := FontVariation.new()
	fv.base_font = get_theme_font("font", "Label")
	fv.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.28, 1), Vector2.ZERO)  # dőlt
	_label.add_theme_font_override("font", fv)
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", COLOR)
	_label.add_theme_constant_override("outline_size", 5)
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.modulate.a = 0.0
	_box = Control.new()  # a hely: ami ezen túl lógna, levágódik (biztosíték, ha a betű szélesebb a mértnél)
	_box.clip_contents = true
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	_box.add_child(_label)


func _exit_tree() -> void:
	if current == self:
		current = null


# --- Hely ----------------------------------------------------------------------------

## A legfelső élő, látható hely (null: itt most nincs gondolat).
static func slot() -> Variant:
	for i in range(_slots.size() - 1, -1, -1):
		var s: Dictionary = _slots[i]
		if not is_instance_valid(s.owner):
			continue
		if s.owner is CanvasItem and not (s.owner as CanvasItem).is_visible_in_tree():
			continue
		return null if s.rect.size == Vector2.ZERO else s.rect
	return DEFAULT_SLOT


# --- Megjelenítés ----------------------------------------------------------------------

func show_thought(text: String, context := "") -> void:
	_pending = {"text": text, "context": context, "age": 0.0}  # egyszerre egy vár: az újabb felülírja


## Most látszik-e gondolat (vagy indulásra vár).
func is_showing() -> bool:
	return _full != "" or not _pending.is_empty()


## A látszó gondolat szövege (teszteknek).
func text() -> String:
	return _full


func label_rect() -> Rect2:
	return _box.get_global_rect().intersection(_label.get_global_rect()) if _full != "" else Rect2()


func _yield() -> void:
	_pending = {}
	if _full != "" and _fade < 0.0:
		_fade_len = QUICK_FADE
		_fade = QUICK_FADE


func _blocked() -> bool:
	return blocker.is_valid() and bool(blocker.call())


func _start(p: Dictionary, rect: Rect2) -> void:
	_full = String(p.text)
	_context = String(p.context)
	_shown = 0.0
	_fade = -1.0
	_fade_len = FADE
	_hold = clampf(1.2 + _full.length() * 0.03, 2.5, 5.0)
	_label.add_theme_font_size_override("font_size", fit_size(_full, rect))
	_label.text = ""  # előbb ürítjük: az előző szöveg minimális magassága ne nyújtsa meg az új helyet
	_box.position = rect.position
	_box.size = rect.size
	_label.position = Vector2.ZERO
	_label.size = rect.size
	_label.modulate.a = 1.0


## A legnagyobb betűméret (FONT_SIZE..MIN_FONT), amellyel a gondolat egészben kifér a helyére (szóhatáron törve).
func fit_size(t: String, rect: Rect2) -> int:
	var f: Font = _label.get_theme_font("font")
	for fs in range(FONT_SIZE, MIN_FONT - 1, -1):
		var h := f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 8.0, fs, -1,
			TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE).y
		if h <= rect.size.y:
			return fs
	return MIN_FONT


func _input(event: InputEvent) -> void:
	if _full == "" or not event.is_pressed() or event.is_echo():
		return
	if not (event is InputEventMouseButton or event is InputEventKey or event is InputEventScreenTouch):
		return
	if _shown < _full.length():  # a gépelés a végére ugrik
		_shown = _full.length()
		_label.text = _full
	elif _fade < 0.0:  # kiírva: elhalványul
		_fade = FADE


func _process(delta: float) -> void:
	if _full == "":
		_try_start(delta)
		return
	var r: Variant = slot()
	if r == null or _blocked() or (_context != "" and context_fn.is_valid() and String(context_fn.call()) != _context):
		_yield()  # a hely eltűnt, beszéd jött, vagy továbbmentél: a gondolat elhalványul
	if _fade >= 0.0:
		_fade -= delta
		_label.modulate.a = clampf(_fade / _fade_len, 0.0, 1.0)
		if _fade <= 0.0:
			_full = ""
			_label.modulate.a = 0.0
		return
	if _shown < _full.length():
		_shown = minf(_shown + delta * TYPE_CPS, _full.length())
		_label.text = _full.substr(0, maxi(int(_shown), 1))
		return
	_hold -= delta
	if _hold <= 0.0:
		_fade = FADE


func _try_start(delta: float) -> void:
	if _pending.is_empty():
		return
	_pending.age = float(_pending.age) + delta
	var ctx := String(_pending.context)
	if float(_pending.age) > MAX_WAIT or (ctx != "" and context_fn.is_valid() and String(context_fn.call()) != ctx):
		_pending = {}  # elavult: nem jelenik meg
		return
	var r: Variant = slot()
	if r == null or _blocked():
		return
	var p := _pending
	_pending = {}
	_start(p, r)
