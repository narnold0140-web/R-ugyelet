class_name RpSheetTray
extends Control
## A tálca: az éjszaka lepecsételt átkelési lapjai, egyenként lapozva (a legutóbbi elöl).
## Keret nélküli szöveglinkek (RpUi); koppintás a lapon kívül vagy „Vissza” bezárja.

signal closed

var night := 1
var _list: Array = []
var _i := 0
var _sheet: RpCrossingSheet
var _count: Label
var _prev: Button
var _next: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	RpThought.push_slot(self, Rect2(40, 100, 320, 180))  # Szabó gondolata: a lap bal oldalán
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_list = Duty.crossings.filter(func(e): return int(e.get("night", 0)) == night)
	_i = _list.size() - 1
	_sheet = RpCrossingSheet.new()
	_sheet.position = Vector2(640, 360) - RpCrossingSheet.SHEET * 0.5  # a lap a közepe körül nagyít
	_sheet.scale = Vector2.ONE * 1.08
	add_child(_sheet)
	_count = RpUi.label("", 22)
	_count.position = Vector2(40, 340)
	_count.size = Vector2(260, 40)
	_count.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(_count)
	_prev = RpUi.link(tr("‹ előző lap"), func(): _turn(-1), 24)
	_prev.position = Vector2(150, 640)
	add_child(_prev)
	_next = RpUi.link(tr("következő lap ›"), func(): _turn(1), 24)
	_next.position = Vector2(950, 640)
	add_child(_next)
	var back := RpUi.link(tr("Vissza a pulthoz"), close, 24)
	back.position = Vector2(1010, 24)
	add_child(back)
	Sfx.play("paper_rustle", -6.0)
	_show(_i)


func _show(i: int) -> void:
	if _list.is_empty():
		_sheet.visible = false
		_count.text = tr("A tálca még üres.")
		_prev.visible = false
		_next.visible = false
		return
	_i = clampi(i, 0, _list.size() - 1)
	_sheet.setup(_list[_i], true)
	_count.text = tr("%d / %d") % [_i + 1, _list.size()]
	_prev.visible = _i > 0
	_next.visible = _i < _list.size() - 1


func _turn(d: int) -> void:
	Sfx.play("paper_rustle", -8.0)
	_show(_i + d)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var r := Rect2(Vector2(640, 360) - RpCrossingSheet.SHEET * _sheet.scale * 0.5, RpCrossingSheet.SHEET * _sheet.scale)
		if not r.has_point(event.position):
			close()
		accept_event()


func close() -> void:
	closed.emit()
	queue_free()
