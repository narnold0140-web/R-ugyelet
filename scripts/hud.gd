extends CanvasLayer
class_name HUD
## Életerő, stamina, lámpaolaj, pecsétek, üzenetek, interakciós felirat,
## pihenő-menü (rangfokozat) és igazoltatás-párbeszéd.

signal menu_closed

var root: Control
var hp_bar: ProgressBar
var st_bar: ProgressBar
var flask_label: Label
var seal_label: Label
var message_label: Label
var big_label: Label
var prompt_label: Label
var panel: PanelContainer
var panel_box: VBoxContainer
var touch: TouchControls

var _msg_time := 0.0
var _big_time := 0.0


func _ready() -> void:
	layer = 10
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	add_child(root)

	var bars := VBoxContainer.new()
	bars.position = Vector2(40, 28)
	bars.add_theme_constant_override("separation", 6)
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bars)
	hp_bar = _bar(Color(0.7, 0.12, 0.1))
	st_bar = _bar(Color(0.35, 0.6, 0.3))
	bars.add_child(hp_bar)
	bars.add_child(st_bar)
	flask_label = Label.new()
	bars.add_child(flask_label)

	seal_label = Label.new()
	seal_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	seal_label.offset_left = -360
	seal_label.offset_right = -160
	seal_label.offset_top = 28
	seal_label.offset_bottom = 68
	seal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(seal_label)

	message_label = _center_label(30, 0.72)
	big_label = _center_label(84, 0.42)
	big_label.add_theme_color_override("font_color", Color(0.75, 0.1, 0.08))
	prompt_label = _center_label(26, 0.86)
	prompt_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.65))

	touch = TouchControls.new()
	root.add_child(touch)
	touch.visible = GameState.touch_enabled

	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.visible = false
	root.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	panel.add_child(margin)
	panel_box = VBoxContainer.new()
	panel_box.add_theme_constant_override("separation", 14)
	panel_box.custom_minimum_size = Vector2(560, 0)
	margin.add_child(panel_box)

	GameState.seals_changed.connect(_on_seals)
	GameState.message.connect(show_message)
	_on_seals(GameState.seals)


func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 24
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.07, 0.92)
	sb.border_color = Color(0.6, 0.55, 0.4)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	t.set_stylebox("panel", "PanelContainer", sb)
	var bn := StyleBoxFlat.new()
	bn.bg_color = Color(0.18, 0.2, 0.17)
	bn.set_corner_radius_all(4)
	bn.content_margin_top = 14
	bn.content_margin_bottom = 14
	var bh := bn.duplicate()
	bh.bg_color = Color(0.3, 0.32, 0.25)
	var bd := bn.duplicate()
	bd.bg_color = Color(0.12, 0.12, 0.12)
	t.set_stylebox("normal", "Button", bn)
	t.set_stylebox("hover", "Button", bh)
	t.set_stylebox("pressed", "Button", bh)
	t.set_stylebox("focus", "Button", bh)
	t.set_stylebox("disabled", "Button", bd)
	t.set_color("font_color", "Label", Color(0.92, 0.9, 0.84))
	t.set_color("font_outline_color", "Label", Color(0, 0, 0))
	t.set_constant("outline_size", "Label", 6)
	return t


func _bar(c: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(300, 16)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.55)
	var fg := StyleBoxFlat.new()
	fg.bg_color = c
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func _center_label(size: int, y_ratio: float) -> Label:
	var l := Label.new()
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.anchor_top = y_ratio
	l.anchor_bottom = y_ratio
	l.offset_top = -60
	l.offset_bottom = 60
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(l)
	return l


func bind_player(p: Player) -> void:
	p.health_changed.connect(func(c, m):
		hp_bar.custom_minimum_size.x = 3.0 * m
		hp_bar.max_value = m
		hp_bar.value = c)
	p.stamina_changed.connect(func(c, m):
		st_bar.custom_minimum_size.x = 3.0 * m
		st_bar.max_value = m
		st_bar.value = c)
	p.flasks_changed.connect(func(c, m): flask_label.text = "Lámpaolaj: %d / %d" % [c, m])
	p._emit_all()


func _on_seals(v: int) -> void:
	seal_label.text = "Pecsét: %d" % v


func show_message(text: String, duration := 2.5) -> void:
	message_label.text = text
	message_label.modulate.a = 1.0
	_msg_time = duration


func show_big(text: String, duration := 2.5) -> void:
	big_label.text = text
	big_label.modulate.a = 0.0
	_big_time = duration
	var tw := create_tween()
	tw.tween_property(big_label, "modulate:a", 1.0, 0.6)


func set_prompt(text: String) -> void:
	if text == "":
		prompt_label.text = ""
	else:
		prompt_label.text = text if GameState.touch_enabled else "[E]  " + text
	touch.interact_visible = text != ""
	touch.queue_redraw()


func _process(delta: float) -> void:
	if _msg_time > 0.0:
		_msg_time -= delta
		if _msg_time < 0.5:
			message_label.modulate.a = maxf(_msg_time / 0.5, 0.0)
	if _big_time > 0.0:
		_big_time -= delta
		if _big_time < 0.6:
			big_label.modulate.a = maxf(_big_time / 0.6, 0.0)
	if Input.is_action_just_pressed("toggle_touch"):
		GameState.touch_enabled = not GameState.touch_enabled
		touch.visible = GameState.touch_enabled and not panel.visible


# --- Panelek -------------------------------------------------------------

func _open_panel() -> void:
	for c in panel_box.get_children():
		c.queue_free()
	panel.visible = true
	touch.release_all()
	touch.visible = false
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_panel() -> void:
	panel.visible = false
	touch.visible = GameState.touch_enabled
	menu_closed.emit()


func _title(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 34)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.55))
	panel_box.add_child(l)


func _text(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 560
	panel_box.add_child(l)
	return l


func _button(text: String, cb: Callable, enabled := true) -> Button:
	var b := Button.new()
	b.text = text
	b.disabled = not enabled
	b.pressed.connect(cb)
	panel_box.add_child(b)
	return b


## Pihenő-menü az őrbódénál. on_level(stat) visszahívás szintlépéskor.
func open_rest_menu(on_level: Callable) -> void:
	_open_panel()
	_title("Őrbódé – a lámpa ég")
	var cost := GameState.level_cost()
	_text("Rangfokozat: %d     Pecsét: %d\nKövetkező rang ára: %d pecsét" % [
		GameState.level, GameState.seals, cost])
	var can := GameState.seals >= cost
	var s := GameState.stats
	_button("Kitartás (%d)  – több életerő" % s.kitartas, func(): on_level.call("kitartas"), can)
	_button("Fegyelem (%d)  – több stamina" % s.fegyelem, func(): on_level.call("fegyelem"), can)
	_button("Erő (%d)  – nagyobb sebzés" % s.ero, func(): on_level.call("ero"), can)
	var leave := _button("Tovább járőrözöm", close_panel)
	leave.grab_focus()


## Igazoltatás-párbeszéd. choice: "confiscate" | "pass" | "return"
func open_inspection(t: Traveler, on_choice: Callable) -> void:
	_open_panel()
	_title("Igazoltatás")
	_text(t.traveler_name)
	var doc := _text(t.document_text)
	doc.add_theme_color_override("font_color", Color(0.75, 0.78, 0.72))
	_button("Elkobzom az iratot  (+150 pecsét)", func(): on_choice.call("confiscate"))
	_button("Átengedem", func(): on_choice.call("pass"))
	var back := _button("Visszaküldöm  (+30 pecsét)", func(): on_choice.call("return"))
	back.grab_focus()
