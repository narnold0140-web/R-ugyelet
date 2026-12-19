extends Node
## Az I. felvonás gépi végigjátszása a valódi játékon át (nem headless, képernyőképekkel):
## godot --path . --resolution 1280x720 res://tests/rp_playthrough.tscn -- <kimeneti_mappa>
## Kánon: „hajnal”. Az 1. éjjel egy átkelőt elkülönít (jelentés kell), a többit beengedi; a 3–4. éjjel
## felmegy a toronyba és elbírálja a riasztást; a szolgálat végén minden jelentést bead, lezár;
## a 4. reggel kiállja a szemlét. Siker: „AZ I. FELVONÁS VÉGE” (game_over „felvonas_1”).

const STEP_LIMIT := 4000

var out := "user://"
var ended := ""
var shots := {}
var log_lines: PackedStringArray = []
var per_night := {}   ## éj -> hányadik átkelőnél tart (a 2. mindent kipróbál, a 3.-at visszaküldi)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = (args[0] if args.size() > 0 else "user://").trim_suffix("/") + "/"
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _wait(0.6)
	GameState.reset()
	Duty.canon = "hajnal"
	main._start()
	var bo: Booth = main.booth
	var r: LocationRouter = main.router
	bo.game_over.connect(func(id): ended = id)
	bo.env.mouse_filter = Control.MOUSE_FILTER_IGNORE  # a valódi egér ne kattintson bele
	r.instant_transitions = true
	var isolated_once := false
	var tower_done := {}
	var decisions := 0
	var step := 0
	while step < STEP_LIMIT and ended == "":
		step += 1
		var n: int = GameState.night
		var dlg: RpDialogue = _child(bo, RpDialogue)
		if dlg:  # párbeszéd: mindig az első válasz, egyébként lapoz
			if dlg.is_asking():
				await _wait(0.4)  # a portré áttűnése
				await _shot_once("parbeszed_n%d_%s" % [n, dlg.tree_id])
				dlg.choose(0)
			else:
				dlg.tap()
			await _wait(0.05)
			continue
		var arm: RpArmory = _child(bo, RpArmory)
		if arm:
			await _shot_once("fegyverszoba_n%d_%s" % [n, arm.phase])
			if arm.step == "resolve_extra":  # anomália: eggyel több töltény a tárban – bejegyzi (őszinte út)
				await _shot_once("tobblet_n%d" % n)
				_log("%d. éj: többlettöltény a tárban, bejegyezve" % n)
				arm.resolve_extra(true)
			elif arm.step != "done":
				arm.skip()
			else:
				_log("%d. éj: fegyver %s kész (kiadva: %d)" % [n, arm.phase, Duty.ammo_issued])
				arm.close()
			await _wait(0.15)
			continue
		var iv: RpInspectionView = _child(bo, RpInspectionView)
		if iv:
			await _shot_once("szemle_n%d" % n)
			while iv._i < iv._qs.size():
				iv._answer("tagadas", "")
			for b in iv._box.get_children():
				if b is Button and not b.is_queued_for_deletion():
					b.pressed.emit()
			_log("%d. reggel: szemle (%d kérdés)" % [n, iv._qs.size()])
			await _wait(0.3)
			continue
		var dr: DutyRoom = _child(bo, DutyRoom)
		if dr:
			await _shot_once("lezaras_n%d" % n)
			for inc in Duty.pending_reports():
				ReportForm.submit_incident(inc, inc.data.get("known", {}))
			dr.refresh()
			_log("%d. éj: lezárás (beadva, lezárható: %s)" % [n, Duty.can_close_shift()])
			dr.close_shift()
			await _wait(0.4)
			continue
		if bo.overlay.visible:
			await _shot_once("ejszaka_n%d" % n)
			bo.overlay.skip()
			await _wait(0.15)
			continue
		if n >= 3 and not tower_done.has(n) and r.phase == LocationRouter.Phase.FULKE and r.gates.has("torony_hivas") \
				and not bo.busy and r.current_id == "fulke":
			r.go_to("torony")
			await _wait(0.6)
			await _shot_once("torony_n%d" % n)
			(r.view as RpTower).decide_alarm(false)
			r.go_to("fulke")
			tower_done[n] = true
			_log("%d. éj: torony, riasztás elbírálva" % n)
			await _wait(0.3)
			continue
		if not bo.ch.is_empty() and not bo.ask_btn.disabled and not bo.busy:
			await _shot_once("fulke_n%d" % n)
			var who := String(bo.ch.get("name", bo.ch.get("id", "?")))
			var idx: int = per_night.get(n, 0)
			per_night[n] = idx + 1
			if idx == 1:  # a második átkelőnél minden eszköz: iratok, kérdés, különleges próba (tárgyakon át)
				await _try_tools(bo, n, who)
				if bo.ch.is_empty() or bo.busy:
					continue
			var key := "let_in"
			if n == 1 and not isolated_once and not bo.stamp_btns.isolate.disabled:
				key = "isolate"
				isolated_once = true
			elif idx == 2:  # a harmadikat visszaküldi: pecsét → VISSZAIRÁNYÍTOM → az első okkód a listáról
				bo._on_prop("stamp")
				bo.stamp_btns["return"].pressed.emit()
				await _wait(0.2)
				var codes: Array = bo.reason_panel.get_children().filter(func(c): return c is Button)
				_log("%d. éj: %s – visszaküldés (%s)" % [n, who, codes[0].text if not codes.is_empty() else "nincs okkód!"])
				await _shot_once("okkod_n%d" % n)
				codes[0].pressed.emit()
				decisions += 1
				await _wait(0.4)
				continue
			_log("%d. éj: %s – %s" % [n, who, key])
			bo._on_prop("stamp")  # a pecsét-legyezőn át, ahogy a játékos
			bo.stamp_btns[key].pressed.emit()
			decisions += 1
			await _wait(0.4)
			continue
		bo._input(_tap())  # olvasási szünetek, gondolatok átlépése
		await _wait(0.2)
	await _wait(0.5)
	await _shot_once("vege")
	var ok := ended == "felvonas_1"
	_log("VÉGE: %s, éjszaka: %d, döntések: %d, lépések: %d" % [ended if ended != "" else "(nincs)", GameState.night, decisions, step])
	print("\n".join(log_lines))
	print("\n" + ("MINDEN RENDBEN" if ok else "HIBA: a felvonás nem ért véget"))
	get_tree().quit(0 if ok else 1)


## Iratok (fiók), egy kérdés (az átkelőre koppintva) és a különleges próba, ha van; mindegyik után
## kivárja, amíg a fülke újra kezelhető.
func _try_tools(bo: Booth, n: int, who: String) -> void:
	bo._on_prop("documents")
	await _wait(0.6)
	var docs_open: bool = bo.doc_view.visible
	await _shot_once("iratok_n%d" % n)
	bo.doc_view.close()
	await _wait(0.4)
	bo._on_prop("ask")
	await _wait(0.3)
	await _shot_once("kerdeslista_n%d" % n)
	var qs: Array = bo.questions_panel.get_children().filter(func(c): return c is Button and not c.disabled)
	var asked := ""
	if not qs.is_empty():
		asked = qs[0].text
		qs[0].pressed.emit()
		await _wait(0.5)
		await _shot_once("kerdes_n%d" % n)
	await _until_free(bo)
	var special := ""
	if bo.tool_btns.special.visible and not bo.tool_btns.special.disabled:
		special = bo.tool_btns.special.text
		bo.tool_btns.special.pressed.emit()
		await _wait(0.6)
		await _shot_once("proba_n%d" % n)
		await _until_free(bo)
	_log("%d. éj: %s – iratok %s, kérdés: %s, próba: %s" % [n, who, "nyitva" if docs_open else "NEM NYÍLT",
		asked if asked != "" else "NINCS", special if special != "" else "nincs"])


func _until_free(bo: Booth) -> void:
	for i in 60:
		if not bo.busy and not bo._radio_busy:
			return
		bo._input(_tap())
		await _wait(0.2)


func _child(parent: Node, cls: Variant) -> Node:
	for c in parent.get_children():
		if is_instance_of(c, cls) and not c.is_queued_for_deletion() and c.visible:
			return c
	return null


func _log(t: String) -> void:
	log_lines.append("  " + t)


func _shot_once(name: String) -> void:
	if shots.has(name):
		return
	shots[name] = true
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "pt_" + name + ".png")


func _tap() -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = Vector2(640, 360)
	return e


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
