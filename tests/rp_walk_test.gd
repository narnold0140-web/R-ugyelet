extends Node
## Helyiségek közötti járás a valódi játékban (ablakos, animált átmenettel, valódi egérkattintással):
## godot --path . --resolution 1280x720 res://tests/rp_walk_test.tscn -- [kimeneti_mappa]
## 2. éj: fülke → ügyeleti szoba → fegyverszoba → ügyeleti szoba → fülke; riasztással torony → fülke.
## Minden lépés után: odaért-e, visszaállt-e az átmenet (busy, a kattintást fogó réteg), és a visszaút
## linkje kattintható-e (a pontjában a legfelső kattintható elem maga a link).

var failed := 0
var out := ""
var main: Node
var r: LocationRouter
var bo: Booth


func _check(ok: bool, msg: String) -> void:
	print(("  OK   " if ok else "  HIBA ") + msg)
	if not ok:
		failed += 1


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = (args[0].trim_suffix("/") + "/") if args.size() > 0 else ""
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _wait(0.5)
	GameState.reset()
	Duty.canon = "hajnal"
	GameState.night = int(args[1]) if args.size() > 1 else 2
	main._start()
	bo = main.booth
	r = main.router
	r.instant_transitions = false
	# a szolgálat elejéig: telex, fegyverkiadás, az első átkelőig
	for i in 400:
		var arm: RpArmory = _child(bo, RpArmory)
		if arm:
			if arm.step != "done":
				arm.skip()
			else:
				arm.close()
		elif bo.overlay.visible:
			bo.overlay.skip()
		elif not bo.ch.is_empty() and not bo.ask_btn.disabled and not bo.busy:
			break
		else:
			bo._input(_tap(Vector2(640, 360)))
		await _wait(0.15)
	_check(r.current_id == "fulke" and r.phase == LocationRouter.Phase.FULKE, "a szolgálat a fülkében, átkelő az ablakban")
	await _shot("fulke")

	await _walk("ugyeleti_szoba")
	await _shot("ugyeleti_szoba")
	await _walk("fegyverszoba")
	await _shot("fegyverszoba")
	await _walk("ugyeleti_szoba")
	await _walk("fulke")
	if GameState.night >= 3:
		r.set_gate("torony_hivas", true, {"sector": "II", "source": "jelzopult"})
		await _wait(0.2)
		await _walk("torony")
		await _shot("torony")
		await _walk("fulke")
	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)


## Egy lépés: rákattint a célhoz vezető ajtóra (link vagy festett tárgy), megvárja az átmenetet, ellenőriz.
func _walk(to: String) -> void:
	var from := r.current_id
	var p: Variant = _door_point(to)
	if p == null:
		_check(false, "%s → %s: nincs ajtó" % [from, to])
		return
	var hit := _top_control_at(p)
	_click(p)
	for i in 120:
		if r.current_id == to and not r.is_transitioning():
			break
		await _wait(0.05)
	await _wait(0.6)
	var fx_blocks: bool = is_instance_valid(r._fx) and r._fx.mouse_filter != Control.MOUSE_FILTER_IGNORE
	_check(r.current_id == to and not r.is_transitioning() and not fx_blocks,
		"%s → %s (kattintás itt: %s, a pontban: %s)%s" % [from, to, p, hit, "  — átmenet-réteg fog!" if fx_blocks else ""])
	if r.current_id != to:
		print("       ok: ", r.why_locked(to), " | értesítés: ", r.notice_label.text if r.notice_label.visible else "-")


## A célhoz vezető ajtó kattintási pontja: a router ajtó-linkje, vagy a fülkében a festett tárgy.
func _door_point(to: String) -> Variant:
	for b in r.door_buttons():
		var d: Dictionary = b.get_meta("door", {})
		if String(d.get("to", "")) == to and b.is_visible_in_tree():
			return b.get_global_rect().get_center()
	if r.current_id == "fulke":
		var prop: String = {"ugyeleti_szoba": "ugyelet", "torony": "tower"}.get(to, "")
		if prop != "" and bo.env.prop_rects.has(prop):
			return (bo.env.prop_rects[prop] as Rect2).get_center()
	return null


## A pontban legfelül álló, egeret fogó vezérlő (a kattintást ez kapja).
func _top_control_at(p: Vector2) -> String:
	var best: Array = []  # a lambda nem írhat helyi változót: tömbbe gyűjt, az utolsó (legfelső) számít
	_scan(get_tree().root, p, func(c): best.append(c))
	return "%s(%s)" % [best[-1].get_class(), best[-1].name] if not best.is_empty() else "-"


func _scan(n: Node, p: Vector2, found: Callable) -> void:
	for c in n.get_children():
		if c is CanvasItem and not (c as CanvasItem).is_visible_in_tree():
			continue
		if c is Control and (c as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE and (c as Control).get_global_rect().has_point(p):
			found.call(c)
		_scan(c, p, found)


func _click(p: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = p
		e.global_position = p
		get_viewport().push_input(e)
		await get_tree().process_frame


func _tap(p: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = p
	return e


func _child(parent: Node, cls: Variant) -> Node:
	for c in parent.get_children():
		if is_instance_of(c, cls) and not c.is_queued_for_deletion() and c.visible:
			return c
	return null


func _shot(name: String) -> void:
	if out == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "jaras_%s.png" % name)


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
