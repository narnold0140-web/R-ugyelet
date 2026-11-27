extends Node
## Füstteszt: betölti a pályát és végigpróbálja a fő mechanikákat.
## Futtatás:  godot --headless --path . res://tests/smoke_test.tscn

var main: Node
var failures := 0


func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func check(cond: bool, label: String) -> void:
	if cond:
		print("  OK   ", label)
	else:
		failures += 1
		printerr("  FAIL ", label)


func _run() -> void:
	var gs = GameState
	await _frames(10)
	var player: Player = main.player
	check(player != null, "játékos létrejött")
	check(main.enemies.size() >= 8, "ellenfelek létrejöttek (%d)" % main.enemies.size())

	# --- Gurulás: stamina fogy, i-frame aktív
	var st0 := player.stamina
	gs.buffer_action("roll")
	await _frames(8)
	check(player.state == Player.State.ROLL, "gurulás elindult")
	check(player.invulnerable, "i-frame aktív gurulás közben")
	check(player.stamina < st0, "gurulás staminát fogyaszt")
	await _frames(40)

	# --- Ütés: ellenfél sebződik és meghal, pecsétet ad
	var e: Enemy = main.enemies[0]
	e.set_physics_process(false)
	player.global_position = e.global_position + Vector3(0, 0, 1.6)
	player._face(Vector3(0, 0, -1), 1.0)
	await _frames(2)
	var hp0 := e.health
	gs.buffer_action("attack_light")
	await _frames(20)
	check(e.health < hp0, "könnyű ütés sebez (%.0f → %.0f)" % [hp0, e.health])
	for i in 6:
		player.stamina = player.max_stamina
		gs.buffer_action("attack_heavy")
		await _frames(62)
		if e.dead:
			break
	check(e.dead, "ellenfél legyőzve")
	check(gs.seals > 0, "pecsét jár érte (%d)" % gs.seals)
	e.set_physics_process(true)

	# --- Halál: irattáska a helyszínen, pecsétek elvesznek, újraéledés
	var carried: int = gs.seals
	var death_pos := player.global_position
	player.take_damage(9999.0, player.global_position + Vector3(1, 0, 0))
	await _frames(5)
	check(player.state == Player.State.DEAD, "játékos meghalt")
	check(is_instance_valid(gs.bag) and gs.bag.amount == carried, "irattáska elejtve %d pecséttel" % carried)
	check(gs.seals == 0, "a nálad lévő pecsétek nullázódtak")
	await _frames(60 * 4)
	check(player.state == Player.State.MOVE, "újraéledés")
	check(player.global_position.distance_to(gs.spawn_point) < 1.0, "a checkpointnál éledt újra")
	check(e.dead == false, "ellenfelek újraéledtek")

	# --- Irattáska visszaszerzése
	player.global_position = death_pos
	await _frames(5)
	check(gs.seals == carried and gs.bag == null, "irattáska visszaszerezve")

	# --- Igazoltatás: elkobzás → +150 pecsét, ellenfél lesz belőle, sorompó felnyílik
	player.global_position = Vector3(0, 0.1, 23.0)
	await _frames(5)
	var n_enemies: int = main.enemies.size()
	var s0: int = gs.seals
	gs.buffer_action("interact")
	await _frames(3)
	check(main.hud.panel.visible, "igazoltatás-ablak megnyílt")
	check(player.state == Player.State.BUSY, "a játékos várakozik a döntés alatt")
	var t: Traveler = null
	for n in main.get_children():
		if n is Traveler:
			t = n
	main._resolve_inspection(t, "confiscate")
	await _frames(3)
	check(gs.seals == s0 + 150, "elkobzás: +150 pecsét")
	check(main.enemies.size() == n_enemies + 1, "az utazóból szökevény lett")
	check(main.barrier_shape.disabled, "sorompó felnyílt")
	check(player.state == Player.State.MOVE, "a játékos újra irányítható")

	# --- Pihenés + szintlépés
	player.global_position = Vector3(4.5, 0.1, 38.6)
	player.health = 10.0
	await _frames(3)
	gs.seals = 1000
	gs.buffer_action("interact")
	await _frames(3)
	check(main.current_booth != null and main.current_booth.lit, "őrbódé lámpája meggyulladt")
	check(player.health == player.max_health, "pihenés gyógyít")
	var lvl: int = gs.level
	main._on_level_up("kitartas")
	await _frames(2)
	check(gs.level == lvl + 1 and player.max_health > 100.0, "rangfokozat: több életerő (%.0f)" % player.max_health)
	main.hud.close_panel()
	await _frames(2)

	# --- Érintéses vezérlés: koppintás könnyű, tartás nehéz ütés
	var tc: TouchControls = main.hud.touch
	tc.visible = true
	var ap: Vector2 = tc.buttons.attack.pos
	var ev := InputEventScreenTouch.new()
	ev.index = 0
	ev.position = ap
	ev.pressed = true
	tc._input(ev)
	ev = ev.duplicate()
	ev.pressed = false
	tc._input(ev)
	check(gs.consume_action("attack_light"), "érintés: koppintás = könnyű ütés")
	ev = ev.duplicate()
	ev.pressed = true
	tc._input(ev)
	await get_tree().process_frame
	tc._process(0.5)
	check(gs.consume_action("attack_heavy"), "érintés: nyomva tartás = nehéz ütés")
	ev = ev.duplicate()
	ev.pressed = false
	tc._input(ev)

	print("\n", "MINDEN RENDBEN" if failures == 0 else "%d HIBA" % failures)
	get_tree().quit(1 if failures > 0 else 0)
