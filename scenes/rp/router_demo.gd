extends Control
## Bemutató a helyszín-routerhez (4. ágens): éjszaka-választás, szakasz-léptetés, riasztás a
## toronyba, és a Kovács-átvétel jelei egy naplósorban. Csak fejlesztői eszköz, a játékba nem kerül.

var router: LocationRouter
var log_label: Label
var night_spin: SpinBox


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	router = LocationRouter.new()
	add_child(router)
	router.kovacs_takeover.connect(func(d): _log("Kovács átveszi a pultot (cél: %s)" % d))
	router.kovacs_handback.connect(func(f): _log("Kovács visszaadja a pultot (innen: %s)" % f))
	router.phase_changed.connect(func(p): _log("Szakasz: " + LocationRouter.phase_name(p)))
	router.location_changed.connect(func(a, b): _log("%s -> %s" % [a, b]))
	router.view_ready.connect(_on_view)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	bar.position = Vector2(170, 10)
	night_spin = SpinBox.new()
	night_spin.min_value = 1
	night_spin.max_value = 14
	night_spin.value = 3
	bar.add_child(night_spin)
	_btn(bar, "Új éjszaka", func():
		GameState.night = int(night_spin.value)
		router.start_night(int(night_spin.value)))
	_btn(bar, "Következő szakasz", router.advance_phase)
	_btn(bar, "Riasztás (II.)", func(): router.set_gate("torony_hivas", true, {"sector": "II", "source": "jelzopult"}))
	_btn(bar, "Köd +2", func(): Duty.add_meter("kod", 2); _log("Köd: %d" % Duty.meter("kod")))
	_btn(bar, "Következő átkelő", func(): router.advance_clock("atkelo"))
	log_label = Label.new()
	log_label.add_theme_font_size_override("font_size", 14)
	add_child(log_label)
	log_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	log_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	log_label.offset_left = 12
	log_label.offset_bottom = -8
	GameState.night = 3
	router.start_night(3)


func _btn(parent: Control, text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	parent.add_child(b)


func _on_view(id: String, view: Control) -> void:
	if view is Scene25D:
		(view as Scene25D).debug_safe_zone = true
		var anchors: Dictionary = (view as Scene25D).loc.get("anchors", {})
		for aid in anchors:
			var fig := ColorRect.new()
			fig.color = Color(0.03, 0.04, 0.04, 0.9)
			fig.mouse_filter = Control.MOUSE_FILTER_IGNORE
			(view as Scene25D).place_character(fig, aid)
	if view is RpTower:
		var t := view as RpTower
		t.alarm_decided.connect(func(v, _e): _log("Riasztás elbírálva: " + v))
		t.waved_back.connect(func(n): _log("Visszaintegettél Bodónénak (%d. éj)" % n))
		t.photo_requested.connect(func(i): _log("Fénykép: %s" % [i.features]))
	_log("Nézet: " + id)


func _log(s: String) -> void:
	var lines := log_label.text.split("\n", false)
	lines.append(s)
	while lines.size() > 6:
		lines.remove_at(0)
	log_label.text = "\n".join(lines)
