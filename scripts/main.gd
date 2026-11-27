extends Node3D
## „A 7-es átkelő” – az első pálya (greybox). A pályát kódból építjük, hogy
## könnyű legyen iterálni; a végleges modellek később kerülnek a helyükre.

const INTERACT_DIST := 3.0

var player: Player
var hud: HUD
var enemies: Array[Enemy] = []
var barrier_pole: Node3D
var barrier_shape: CollisionShape3D
var current_booth: Checkpoint
var _interact_target: Node3D
var _respawning := false
var _gate_said := false


func _ready() -> void:
	_build_environment()
	_build_level()
	_spawn_enemies()

	player = Player.new()
	add_child(player)
	player.global_position = GameState.spawn_point
	player.died.connect(_on_player_died)

	hud = HUD.new()
	add_child(hud)
	hud.bind_player(player)
	hud.menu_closed.connect(func(): player.set_busy(false))

	GameState.say("A 7-es átkelő. Hajnalodik, és a köd megint átjött.", 4.0)


# --- Környezet -----------------------------------------------------------

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.3, 0.34, 0.37)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.55, 0.6)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.36, 0.4, 0.43)
	env.fog_density = 0.028
	env.fog_height = 1.5
	env.fog_height_density = 0.15
	env.glow_enabled = true
	env.glow_intensity = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -30, 0)
	sun.light_color = Color(0.85, 0.88, 0.95)
	sun.light_energy = 0.7
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m


func _static_box(pos: Vector3, size: Vector3, mat: Material, visible_mesh := true) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	sb.add_child(cs)
	if visible_mesh:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.material_override = mat
		sb.add_child(mi)
	add_child(sb)
	return sb


func _build_level() -> void:
	var ground := _mat(Color(0.26, 0.29, 0.22))
	var road := _mat(Color(0.33, 0.32, 0.3))
	var concrete := _mat(Color(0.5, 0.5, 0.48))
	var wall := _mat(Color(0.55, 0.52, 0.45))
	var fence := _mat(Color(0.3, 0.3, 0.32))
	var dark := _mat(Color(0.2, 0.18, 0.16))

	# Talaj és út
	_static_box(Vector3(0, -0.5, -5), Vector3(90, 1, 120), ground)
	_static_box(Vector3(0, 0.01, -5), Vector3(6, 0.04, 120), road)
	for z in range(-60, 50, 6):
		_static_box(Vector3(0, 0.035, z), Vector3(0.15, 0.02, 2.5), _mat(Color(0.75, 0.72, 0.6)))

	# Láthatatlan pályahatár
	_static_box(Vector3(0, 3, 55), Vector3(90, 8, 1), null, false)
	_static_box(Vector3(0, 3, -65), Vector3(90, 8, 1), null, false)
	_static_box(Vector3(45, 3, -5), Vector3(1, 8, 120), null, false)
	_static_box(Vector3(-45, 3, -5), Vector3(1, 8, 120), null, false)

	# Őrbódé (checkpoint) a kiindulásnál
	var booth := Checkpoint.new()
	booth.position = Vector3(4.5, 0, 40)
	add_child(booth)

	# Sorompó z=22-nél, kerítéssel két oldalt
	var post_l := _static_box(Vector3(-3.6, 0.6, 22), Vector3(0.35, 1.2, 0.35), concrete)
	var post_r := _static_box(Vector3(3.6, 0.6, 22), Vector3(0.35, 1.2, 0.35), concrete)
	post_l.name = "PostL"
	post_r.name = "PostR"
	_static_box(Vector3(-24, 1.0, 22), Vector3(40, 2.0, 0.2), fence)
	_static_box(Vector3(24, 1.0, 22), Vector3(40, 2.0, 0.2), fence)
	for x in range(-42, 43, 4):
		if absf(x) > 4:
			_static_box(Vector3(x, 1.2, 22), Vector3(0.15, 2.4, 0.15), dark)

	var barrier_body := StaticBody3D.new()
	barrier_body.position = Vector3(-3.6, 1.05, 22)
	add_child(barrier_body)
	barrier_pole = Node3D.new()
	barrier_body.add_child(barrier_pole)
	for i in 8:
		var seg := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.9, 0.14, 0.14)
		seg.mesh = bm
		seg.material_override = _mat(Color(0.85, 0.1, 0.1) if i % 2 == 0 else Color(0.95, 0.95, 0.9))
		seg.position = Vector3(0.45 + i * 0.9, 0, 0)
		barrier_pole.add_child(seg)
	barrier_shape = CollisionShape3D.new()
	var bshape := BoxShape3D.new()
	bshape.size = Vector3(7.2, 1.6, 0.3)
	barrier_shape.shape = bshape
	barrier_shape.position = Vector3(3.6, -0.25, 0)
	barrier_body.add_child(barrier_shape)

	# Az utazó a sorompó túloldalán
	var t := Traveler.new()
	t.traveler_name = "Egy asszony, kezében ázott bőrönd"
	t.document_text = "Útlevél. A pecsétje olyan országé, amelyik a térképeken már nem szerepel. " + \
		"A fénykép arca hasonlít rá… majdnem. Az érvényesség dátuma: holnap."
	t.position = Vector3(0, 0, 20.4)
	t.rotation_degrees.y = 180
	add_child(t)

	# Vámház (bejárható, ajtónyílással)
	var vh := Vector3(-9, 0, 6)
	_static_box(vh + Vector3(0, 1.6, -4), Vector3(8, 3.2, 0.3), wall)
	_static_box(vh + Vector3(-4, 1.6, 0), Vector3(0.3, 3.2, 8), wall)
	_static_box(vh + Vector3(0, 1.6, 4), Vector3(8, 3.2, 0.3), wall)
	_static_box(vh + Vector3(4, 1.6, -2.5), Vector3(0.3, 3.2, 3), wall)
	_static_box(vh + Vector3(4, 1.6, 2.5), Vector3(0.3, 3.2, 3), wall)
	_static_box(vh + Vector3(0, 3.3, 0), Vector3(8.6, 0.2, 8.6), dark)
	_static_box(vh + Vector3(-1.5, 0.5, -2.5), Vector3(2.4, 1.0, 0.9), dark)  # pult

	# Elhagyott teherautó és ládák – fedezék
	_static_box(Vector3(5, 1.2, 4), Vector3(2.4, 2.4, 6), _mat(Color(0.3, 0.35, 0.3)))
	for p in [Vector3(-3, 0.5, -6), Vector3(-2, 0.5, -7.2), Vector3(7, 0.5, -14), Vector3(-6, 0.5, -20),
			Vector3(3.5, 0.5, -24), Vector3(-8, 0.5, -30)]:
		_static_box(p, Vector3(1, 1, 1), _mat(Color(0.42, 0.33, 0.22)))

	# Folyópart és nádas
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(14, 120)
	water.mesh = plane
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.15, 0.22, 0.25, 0.85)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.metallic = 0.3
	wm.roughness = 0.1
	water.material_override = wm
	water.position = Vector3(36, 0.03, -5)
	add_child(water)
	_build_reeds()

	# Fák szórtan a bal oldalon
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 26:
		var pos := Vector3(rng.randf_range(-42, -14), 0, rng.randf_range(-60, 50))
		_tree(pos, rng.randf_range(0.8, 1.4))

	# A pálya vége: a Vámos kapuja
	_static_box(Vector3(0, 2.5, -50), Vector3(12, 5, 0.6), _mat(Color(0.25, 0.22, 0.2)))
	_static_box(Vector3(-7, 2.5, -50), Vector3(2, 5, 2), concrete)
	_static_box(Vector3(7, 2.5, -50), Vector3(2, 5, 2), concrete)
	_static_box(Vector3(-24, 1.0, -50), Vector3(32, 2.0, 0.2), fence)
	_static_box(Vector3(24, 1.0, -50), Vector3(32, 2.0, 0.2), fence)


func _tree(pos: Vector3, s: float) -> void:
	var trunk := _static_box(pos + Vector3(0, 1.5 * s, 0), Vector3(0.4, 3 * s, 0.4) * Vector3(s, 1, s),
		_mat(Color(0.22, 0.17, 0.12)))
	var crown := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.6 * s
	sm.height = 2.8 * s
	crown.mesh = sm
	crown.material_override = _mat(Color(0.18, 0.24, 0.17))
	crown.position = Vector3(0, 1.7 * s, 0)
	trunk.add_child(crown)


func _build_reeds() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var reed := BoxMesh.new()
	reed.size = Vector3(0.05, 1.8, 0.05)
	mm.mesh = reed
	mm.instance_count = 1400
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in mm.instance_count:
		var x := rng.randf_range(16, 31)
		var z := rng.randf_range(-62, 52)
		var b := Basis(Vector3.UP, rng.randf() * TAU).rotated(Vector3.RIGHT, rng.randf_range(-0.15, 0.15))
		b = b.scaled(Vector3(1, rng.randf_range(0.6, 1.3), 1))
		mm.set_instance_transform(i, Transform3D(b, Vector3(x, 0.8, z)))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = _mat(Color(0.55, 0.5, 0.32))
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


# --- Ellenfelek ----------------------------------------------------------

func _spawn_enemies() -> void:
	for p in [Vector3(2, 0, 6), Vector3(-9, 0, 5), Vector3(6, 0, -8), Vector3(-2, 0, -16),
			Vector3(20, 0, -10), Vector3(-6, 0, -27), Vector3(7, 0, -30)]:
		_add_enemy(p, {})
	# Batyus: nagy, lassú, sok tartás – nehéz ütéssel kell megtörni
	_add_enemy(Vector3(0, 0, -40), {"kind": "batyus", "max_health": 180.0, "max_poise": 80.0,
		"speed": 2.2, "damage": 34.0, "windup": 1.0, "reach": 2.9, "seals_reward": 160,
		"body_scale": 1.45, "body_color": Color(0.3, 0.28, 0.3)})


func _add_enemy(pos: Vector3, props: Dictionary) -> Enemy:
	var e := Enemy.new()
	for k in props:
		e.set(k, props[k])
	e.position = pos
	add_child(e)
	enemies.append(e)
	return e


func _reset_enemies() -> void:
	for e in enemies:
		if is_instance_valid(e):
			e.reset()


# --- Interakció ----------------------------------------------------------

func _process(_delta: float) -> void:
	if player == null or hud.panel.visible:
		return
	_interact_target = null
	var best := INTERACT_DIST
	if player.state != Player.State.DEAD:
		for n in get_tree().get_nodes_in_group("interactable"):
			var d := player.global_position.distance_to(n.interact_point())
			if d < best:
				best = d
				_interact_target = n
	hud.set_prompt(_interact_target.prompt() if _interact_target else "")
	if GameState.consume_action("interact") and _interact_target:
		_interact_target.interact(self)

	if not _gate_said and player.global_position.z < -44:
		_gate_said = true
		GameState.say("A kapu mögött valaki pecsételni kezd. Lassan, türelmesen.\n(A Vámos a következő verzióban vár.)", 5.0)


func rest_at(booth: Checkpoint) -> void:
	player.set_busy(true)
	if not booth.lit:
		booth.light_up()
		hud.show_big("A LÁMPA MEGGYULLADT", 2.5)
	current_booth = booth
	GameState.spawn_point = booth.interact_point()
	player.refresh_stats_and_restore()
	_reset_enemies()
	GameState.rested.emit()
	hud.open_rest_menu(_on_level_up)


func _on_level_up(stat: String) -> void:
	if GameState.spend_seals(GameState.level_cost()):
		GameState.level += 1
		GameState.stats[stat] += 1
		player.refresh_stats_and_restore()
		hud.show_message("Előléptetés: %d. rang" % GameState.level, 2.0)
	hud.open_rest_menu(_on_level_up)


func open_inspection(t: Traveler) -> void:
	player.set_busy(true)
	hud.open_inspection(t, func(choice: String): _resolve_inspection(t, choice))


func _resolve_inspection(t: Traveler, choice: String) -> void:
	hud.close_panel()
	match choice:
		"confiscate":
			GameState.confiscations += 1
			GameState.add_seals(150)
			GameState.say("Elkoboztad. Az asszony arca szétfolyik a ködben…", 3.0)
			var pos := t.global_position
			t.resolved = true
			t.queue_free()
			var e := _add_enemy(pos, {"kind": "szokeveny", "max_health": 90.0, "speed": 4.2,
				"damage": 20.0, "windup": 0.5, "seals_reward": 60,
				"body_color": Color(0.5, 0.48, 0.45)})
			e.home = pos
		"pass":
			GameState.mercy += 1
			GameState.say("Átengedted. Egy pillanatra mintha megköszönte volna.", 3.0)
			t.walk_away(Vector3(0, 0, 1))
		"return":
			GameState.add_seals(30)
			GameState.say("Visszaküldted a ködbe. Nem nézett vissza.", 3.0)
			t.walk_away(Vector3(0, 0, -1))
	_open_barrier()


func _open_barrier() -> void:
	barrier_shape.set_deferred("disabled", true)
	var tw := create_tween()
	tw.tween_property(barrier_pole, "rotation:z", deg_to_rad(80), 1.5) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# --- Halál ----------------------------------------------------------------

func _on_player_died() -> void:
	if _respawning:
		return
	_respawning = true
	if is_instance_valid(GameState.bag):
		GameState.bag.queue_free()
		GameState.bag = null
	if GameState.seals > 0:
		var bag := SealBag.new()
		bag.amount = GameState.seals
		add_child(bag)
		bag.global_position = player.global_position
		GameState.bag = bag
		GameState.seals = 0
		GameState.seals_changed.emit(0)
	GameState.player_died.emit()
	hud.show_big("ELESTÉL", 3.0)
	await get_tree().create_timer(3.2).timeout
	player.respawn_at(GameState.spawn_point)
	_reset_enemies()
	_respawning = false
