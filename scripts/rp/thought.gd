class_name RpThought
extends Control
## Szabó gondolata: dőlt, halvány filmfelirat alul, név nélkül, minden helyiségben ugyanott.
## Gépelve jelenik meg, olvasási idő után elhalványul. Ha éppen beszéd-felirat látszik (blocker), kivár
## (legfeljebb WAIT_MAX mp-ig). Egyszerre egy gondolat; a közben érkezők sorba állnak (legfeljebb 2).

const COLOR := Color(0.93, 0.88, 0.78, 0.86)
const TYPE_CPS := 38.0
const WAIT_MAX := 6.0

static var current: RpThought

var blocker: Callable   ## igaz, amíg más felirat látszik (a fülke beszéd-felirata)
var _label: Label
var _queue: PackedStringArray = []
var _full := ""
var _shown := 0.0
var _hold := 0.0
var _wait := 0.0


## Bárhonnan: a gondolat megjelenik, ha van kijelző (az R2-ben és a tesztekben nincs: csendben elnyeli).
static func say(text: String) -> void:
	if text != "" and is_instance_valid(current):
		current.show_thought(text)


func _ready() -> void:
	current = self
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 50
	_label = Label.new()
	var fv := FontVariation.new()
	fv.base_font = get_theme_font("font", "Label")
	fv.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.22, 1), Vector2.ZERO)  # dőlt
	_label.add_theme_font_override("font", fv)
	_label.add_theme_font_size_override("font_size", 25)
	_label.add_theme_color_override("font_color", COLOR)
	_label.add_theme_constant_override("outline_size", 7)
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.position = Vector2(110, 616)
	_label.size = Vector2(1060, 96)
	_label.modulate.a = 0.0
	add_child(_label)


func _exit_tree() -> void:
	if current == self:
		current = null


func show_thought(text: String) -> void:
	if _full == "":
		_start(text)
	elif _queue.size() < 2 and text != _full and not text in _queue:
		_queue.append(text)


## Most látszik-e gondolat (teszteknek és a fülke csendes ágának).
func is_showing() -> bool:
	return _full != ""


func _start(text: String) -> void:
	_full = text
	_shown = 0.0
	_wait = 0.0
	_hold = 1.6 + text.length() * 0.055
	_label.text = ""


func _process(delta: float) -> void:
	if _full == "":
		return
	if _shown == 0.0 and _wait < WAIT_MAX and blocker.is_valid() and blocker.call():
		_wait += delta
		return
	if _shown < _full.length():
		_shown = minf(_shown + delta * TYPE_CPS, _full.length())
		_label.text = _full.substr(0, maxi(int(_shown), 1))
		_label.modulate.a = 1.0
		return
	_hold -= delta
	_label.modulate.a = clampf(1.0 + _hold / 0.6, 0.0, 1.0) if _hold < 0.0 else 1.0
	if _hold <= -0.6:
		_full = ""
		_label.modulate.a = 0.0
		if not _queue.is_empty():
			_start(_queue[0])
			_queue.remove_at(0)
