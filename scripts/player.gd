extends CharacterBody3D
class_name Player
## A határőr. Mozgás, stamina, könnyű/nehéz ütés, gurulás i-frame-mel,
## gyógyítás lámpaolajjal, célpont-rögzítés. A testet kódból építjük (greybox).

signal health_changed(current: float, maximum: float)
signal stamina_changed(current: float, maximum: float)
signal flasks_changed(current: int, maximum: int)
signal died

enum State { MOVE, ATTACK, ROLL, HEAL, HIT, DEAD, BUSY }

const WALK_SPEED := 4.2
const SPRINT_SPEED := 6.8
const ROLL_SPEED := 8.5
const ROLL_TIME := 0.55
const IFRAME_FROM := 0.04
const IFRAME_TO := 0.38
const GRAVITY := 22.0
const SPRINT_HOLD := 0.3
const STAMINA_DELAY := 0.55
const SPRINT_COST := 14.0   # / másodperc
const ROLL_COST := 20.0
const HEAL_TIME := 1.1
const HEAL_AT := 0.65
const HEAL_AMOUNT := 45.0
const LOCK_RANGE := 16.0
const LOOK_SENS_TOUCH := 0.006
const LOOK_SENS_MOUSE := 0.003
const LOOK_SENS_STICK := 2.6

## Ütések: idők másodpercben, sebzés, tartás-sebzés (poise), hatótáv, szög (fok)
const ATTACKS := {
	"light": {"cost": 15.0, "hit": 0.20, "end": 0.48, "chain": 0.30, "damage": 22.0,
		"poise": 12.0, "range": 2.4, "arc": 75.0, "lunge": 3.0},
	"heavy": {"cost": 30.0, "hit": 0.52, "end": 0.95, "chain": 0.80, "damage": 48.0,
		"poise": 40.0, "range": 2.8, "arc": 90.0, "lunge": 4.5},
}

var max_health := 100.0
var health := 100.0
var max_stamina := 100.0
var stamina := 100.0
var stamina_regen := 38.0
var max_flasks := 3
var flasks := 3
var damage_mult := 1.0

var state := State.MOVE
var state_time := 0.0
var current_attack := ""
var attack_hit_done := false
var combo := 0
var invulnerable := false
var roll_dir := Vector3.FORWARD
var sprinting := false
var lock_target: Node3D = null

var cam_yaw := 0.0
var cam_pitch := -0.32

var _stamina_wait := 0.0
var _roll_hold := 0.0
var _roll_down := false
var _heal_done := false

var visual: Node3D
var weapon_pivot: Node3D
var body_mat: StandardMaterial3D
var cam_pivot: Node3D
var spring: SpringArm3D
var camera: Camera3D
var lamp: OmniLight3D


func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1
	_build_body()
	_build_camera()
	_apply_stats()
	_emit_all()


# --- Felépítés -----------------------------------------------------------

func _build_body() -> void:
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	shape.shape = cap
	shape.position.y = 0.9
	add_child(shape)

	visual = Node3D.new()
	add_child(visual)

	body_mat = StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.28, 0.33, 0.24)  # szolgálati zöld
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.38
	cm.height = 1.75
	body.mesh = cm
	body.material_override = body_mat
	body.position.y = 0.9
	visual.add_child(body)

	# Sapka (hogy látsszon, merre néz)
	var cap_mesh := MeshInstance3D.new()
	var cbox := BoxMesh.new()
	cbox.size = Vector3(0.5, 0.12, 0.6)
	cap_mesh.mesh = cbox
	var cap_mat := StandardMaterial3D.new()
	cap_mat.albedo_color = Color(0.15, 0.18, 0.13)
	cap_mesh.material_override = cap_mat
	cap_mesh.position = Vector3(0, 1.78, -0.08)
	visual.add_child(cap_mesh)

	# Sorompórúd: fehér-piros csíkos rúd a jobb kézben
	weapon_pivot = Node3D.new()
	weapon_pivot.position = Vector3(0.42, 1.15, 0)
	visual.add_child(weapon_pivot)
	for i in 4:
		var seg := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(0.08, 0.08, 0.42)
		seg.mesh = sb
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.85, 0.1, 0.1) if i % 2 == 0 else Color(0.95, 0.95, 0.9)
		seg.material_override = m
		seg.position = Vector3(0, 0, -0.25 - i * 0.42)
		weapon_pivot.add_child(seg)
	_weapon_rest()

	# Petróleumlámpa fénye az övön
	lamp = OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.72, 0.4)
	lamp.light_energy = 1.4
	lamp.omni_range = 7.0
	lamp.position = Vector3(-0.35, 1.0, -0.2)
	visual.add_child(lamp)


func _build_camera() -> void:
	cam_pivot = Node3D.new()
	cam_pivot.top_level = true
	add_child(cam_pivot)
	spring = SpringArm3D.new()
	spring.spring_length = 4.6
	spring.collision_mask = 1
	spring.margin = 0.2
	var probe := SphereShape3D.new()
	probe.radius = 0.25
	spring.shape = probe
	spring.add_excluded_object(get_rid())
	cam_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.fov = 68.0
	camera.far = 160.0
	spring.add_child(camera)
	camera.current = true


func _apply_stats() -> void:
	max_health = 100.0 + GameState.stats.kitartas * 12.0
	max_stamina = 100.0 + GameState.stats.fegyelem * 9.0
	damage_mult = 1.0 + GameState.stats.ero * 0.1


func _emit_all() -> void:
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)
	flasks_changed.emit(flasks, max_flasks)


func refresh_stats_and_restore() -> void:
	_apply_stats()
	health = max_health
	stamina = max_stamina
	flasks = max_flasks
	_emit_all()


# --- Bemenet -------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam_yaw -= event.relative.x * LOOK_SENS_MOUSE
		cam_pitch -= event.relative.y * LOOK_SENS_MOUSE
		return
	if event is InputEventMouseButton and event.pressed and not GameState.touch_enabled \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
		return
	for a in ["attack_light", "attack_heavy", "heal", "interact", "lock_on"]:
		if event.is_action_pressed(a):
			GameState.buffer_action(a)


func _process(delta: float) -> void:
	_update_camera(delta)


func _update_camera(delta: float) -> void:
	var stick := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	cam_yaw -= stick.x * LOOK_SENS_STICK * delta
	cam_pitch -= stick.y * LOOK_SENS_STICK * 0.7 * delta
	if GameState.touch_look != Vector2.ZERO:
		cam_yaw -= GameState.touch_look.x * LOOK_SENS_TOUCH
		cam_pitch -= GameState.touch_look.y * LOOK_SENS_TOUCH
		GameState.touch_look = Vector2.ZERO

	if is_instance_valid(lock_target) and lock_target.is_inside_tree():
		var to := lock_target.global_position - global_position
		var want := atan2(-to.x, -to.z)
		cam_yaw = lerp_angle(cam_yaw, want, clampf(delta * 8.0, 0.0, 1.0))
		cam_pitch = lerpf(cam_pitch, -0.28, delta * 4.0)

	cam_pitch = clampf(cam_pitch, -1.1, 0.45)
	cam_pivot.global_position = cam_pivot.global_position.lerp(
		global_position + Vector3(0, 1.6, 0), clampf(delta * 14.0, 0.0, 1.0))
	cam_pivot.rotation = Vector3(cam_pitch, cam_yaw, 0)


func _move_input() -> Vector3:
	var v := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	v += GameState.touch_move
	if v.length() > 1.0:
		v = v.normalized()
	var basis_y := Basis(Vector3.UP, cam_yaw)
	return basis_y * Vector3(v.x, 0, v.y)


func _poll_roll_button(delta: float) -> void:
	var down := Input.is_action_pressed("roll") or GameState.touch_roll_held
	if down:
		if not _roll_down:
			_roll_hold = 0.0
		_roll_hold += delta
	elif _roll_down and _roll_hold < SPRINT_HOLD:
		GameState.buffer_action("roll")
	_roll_down = down
	sprinting = down and _roll_hold >= SPRINT_HOLD


# --- Fizika / állapotgép --------------------------------------------------

func _physics_process(delta: float) -> void:
	state_time += delta
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5

	if state != State.DEAD and state != State.BUSY:
		_poll_roll_button(delta)
		if GameState.consume_action("lock_on"):
			_toggle_lock()
	if is_instance_valid(lock_target):
		if lock_target.get("dead") or global_position.distance_to(lock_target.global_position) > LOCK_RANGE * 1.3:
			lock_target = null
	else:
		lock_target = null

	match state:
		State.MOVE: _state_move(delta)
		State.ATTACK: _state_attack(delta)
		State.ROLL: _state_roll(delta)
		State.HEAL: _state_heal(delta)
		State.HIT: _state_hit(delta)
		State.DEAD, State.BUSY:
			velocity.x = move_toward(velocity.x, 0, 20 * delta)
			velocity.z = move_toward(velocity.z, 0, 20 * delta)

	move_and_slide()
	_regen_stamina(delta)


func _set_state(s: State) -> void:
	state = s
	state_time = 0.0
	invulnerable = false


func _state_move(delta: float) -> void:
	var dir := _move_input()
	var speed := WALK_SPEED
	if sprinting and dir.length() > 0.2 and stamina > 0.0:
		speed = SPRINT_SPEED
		_use_stamina(SPRINT_COST * delta)
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed

	if is_instance_valid(lock_target):
		_face(lock_target.global_position - global_position, delta * 12.0)
	elif dir.length() > 0.1:
		_face(dir, delta * 12.0)

	if GameState.consume_action("roll") and stamina > 0.0:
		_start_roll(dir)
	elif GameState.consume_action("attack_heavy") and stamina > 0.0:
		_start_attack("heavy")
	elif GameState.consume_action("attack_light") and stamina > 0.0:
		combo = 0
		_start_attack("light")
	elif GameState.consume_action("heal"):
		if flasks > 0:
			_set_state(State.HEAL)
			_heal_done = false
		else:
			GameState.say("Kifogyott a lámpaolaj.", 1.5)


func _start_attack(kind: String) -> void:
	var a: Dictionary = ATTACKS[kind]
	_use_stamina(a.cost)
	current_attack = kind
	attack_hit_done = false
	_set_state(State.ATTACK)
	if is_instance_valid(lock_target):
		_face(lock_target.global_position - global_position, 1.0)
	else:
		var d := _move_input()
		if d.length() > 0.2:
			_face(d, 1.0)
	# Lendítés: felhúzás, majd csapás
	var tw := create_tween()
	var side := 1.0 if combo % 2 == 0 else -1.0
	tw.tween_property(weapon_pivot, "rotation",
		Vector3(deg_to_rad(40 if kind == "heavy" else 10), deg_to_rad(70 * side), 0), a.hit * 0.8)
	tw.tween_property(weapon_pivot, "rotation",
		Vector3(deg_to_rad(-25 if kind == "heavy" else 0), deg_to_rad(-80 * side), 0), 0.08)
	tw.tween_interval(maxf(a.end - a.hit - 0.15, 0.05))
	tw.tween_callback(_weapon_rest)


func _weapon_rest() -> void:
	weapon_pivot.rotation = Vector3(deg_to_rad(-55), deg_to_rad(10), 0)


func _state_attack(delta: float) -> void:
	var a: Dictionary = ATTACKS[current_attack]
	var fwd := forward()
	if state_time < a.hit + 0.08 and state_time > a.hit - 0.12:
		velocity.x = fwd.x * a.lunge
		velocity.z = fwd.z * a.lunge
	else:
		velocity.x = move_toward(velocity.x, 0, 30 * delta)
		velocity.z = move_toward(velocity.z, 0, 30 * delta)

	if not attack_hit_done and state_time >= a.hit:
		attack_hit_done = true
		_resolve_hit(a)

	if state_time >= a.chain:
		if GameState.consume_action("roll") and stamina > 0.0:
			_start_roll(_move_input())
			return
		if GameState.consume_action("attack_light") and stamina > 0.0:
			combo = (combo + 1) % 3
			_start_attack("light")
			return
		if GameState.consume_action("attack_heavy") and stamina > 0.0:
			_start_attack("heavy")
			return
	if state_time >= a.end:
		_set_state(State.MOVE)


func _resolve_hit(a: Dictionary) -> void:
	var fwd := forward()
	for e in get_tree().get_nodes_in_group("enemy"):
		if not e.has_method("take_damage") or e.dead:
			continue
		var to: Vector3 = e.global_position - global_position
		to.y = 0
		if to.length() > a.range + 0.4:
			continue
		if to.length() > 0.3 and rad_to_deg(fwd.angle_to(to.normalized())) > a.arc * 0.5:
			continue
		var crit := 1.0
		# Hátulról szúrás: dupla sebzés
		if e.has_method("forward") and e.forward().dot(to.normalized()) > 0.6:
			crit = 2.0
		e.take_damage(a.damage * damage_mult * crit, a.poise, global_position)


func _start_roll(dir: Vector3) -> void:
	if dir.length() < 0.2:
		dir = -forward()  # hátraugrás
	roll_dir = dir.normalized()
	_use_stamina(ROLL_COST)
	_set_state(State.ROLL)
	_face(roll_dir, 1.0)
	var tw := create_tween()
	tw.tween_property(visual, "scale", Vector3(1.0, 0.55, 1.0), 0.1)
	tw.tween_interval(ROLL_TIME - 0.25)
	tw.tween_property(visual, "scale", Vector3.ONE, 0.15)


func _state_roll(_delta: float) -> void:
	invulnerable = state_time >= IFRAME_FROM and state_time <= IFRAME_TO
	var t := state_time / ROLL_TIME
	var spd := ROLL_SPEED * (1.0 - t * 0.6)
	velocity.x = roll_dir.x * spd
	velocity.z = roll_dir.z * spd
	if state_time >= ROLL_TIME:
		_set_state(State.MOVE)


func _state_heal(delta: float) -> void:
	var dir := _move_input()
	velocity.x = dir.x * WALK_SPEED * 0.3
	velocity.z = dir.z * WALK_SPEED * 0.3
	lamp.light_energy = 1.4 + sin(state_time * 20.0) * 0.8
	if not _heal_done and state_time >= HEAL_AT:
		_heal_done = true
		flasks -= 1
		health = minf(health + HEAL_AMOUNT, max_health)
		health_changed.emit(health, max_health)
		flasks_changed.emit(flasks, max_flasks)
	if state_time >= HEAL_TIME:
		lamp.light_energy = 1.4
		_set_state(State.MOVE)


func _state_hit(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, 15 * delta)
	velocity.z = move_toward(velocity.z, 0, 15 * delta)
	if state_time >= 0.4:
		body_mat.emission_enabled = false
		_set_state(State.MOVE)


# --- Sebzés / halál -------------------------------------------------------

func take_damage(amount: float, from_pos: Vector3) -> bool:
	if state == State.DEAD or invulnerable:
		return false
	health -= amount
	health_changed.emit(maxf(health, 0.0), max_health)
	Input.vibrate_handheld(60)
	var push := global_position - from_pos
	push.y = 0
	push = push.normalized() * 4.0
	velocity.x = push.x
	velocity.z = push.z
	body_mat.emission_enabled = true
	body_mat.emission = Color(0.8, 0.1, 0.05)
	if health <= 0.0:
		_die()
	else:
		_set_state(State.HIT)
	return true


func _die() -> void:
	_set_state(State.DEAD)
	lock_target = null
	var tw := create_tween()
	tw.tween_property(visual, "rotation:x", -PI / 2, 0.5)
	died.emit()


func respawn_at(pos: Vector3) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	visual.rotation = Vector3.ZERO
	visual.scale = Vector3.ONE
	body_mat.emission_enabled = false
	_weapon_rest()
	refresh_stats_and_restore()
	_set_state(State.MOVE)
	cam_pivot.global_position = pos + Vector3(0, 1.6, 0)


func set_busy(busy: bool) -> void:
	if state == State.DEAD:
		return
	_set_state(State.BUSY if busy else State.MOVE)
	GameState.clear_buffer()


# --- Segédek ---------------------------------------------------------------

func forward() -> Vector3:
	return -visual.global_basis.z


func _face(dir: Vector3, weight: float) -> void:
	dir.y = 0
	if dir.length() < 0.01:
		return
	var target := atan2(-dir.x, -dir.z)
	visual.rotation.y = lerp_angle(visual.rotation.y, target, clampf(weight, 0.0, 1.0))


func _use_stamina(amount: float) -> void:
	stamina = maxf(stamina - amount, -15.0)  # kis negatív: kimerültség
	_stamina_wait = STAMINA_DELAY
	stamina_changed.emit(maxf(stamina, 0.0), max_stamina)


func _regen_stamina(delta: float) -> void:
	if _stamina_wait > 0.0:
		_stamina_wait -= delta
		return
	if state == State.ATTACK or state == State.ROLL or sprinting and velocity.length() > WALK_SPEED + 0.5:
		return
	if stamina < max_stamina:
		var rate := stamina_regen * (0.5 if state == State.HEAL else 1.0)
		stamina = minf(stamina + rate * delta, max_stamina)
		stamina_changed.emit(maxf(stamina, 0.0), max_stamina)


func _toggle_lock() -> void:
	if is_instance_valid(lock_target):
		lock_target = null
		return
	var best: Node3D = null
	var best_score := INF
	var cam_fwd := -camera.global_basis.z
	cam_fwd.y = 0
	cam_fwd = cam_fwd.normalized()
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.dead:
			continue
		var to: Vector3 = e.global_position - global_position
		var d := to.length()
		if d > LOCK_RANGE:
			continue
		to.y = 0
		var ang := cam_fwd.angle_to(to.normalized())
		var score := d + ang * 8.0
		if score < best_score:
			best_score = score
			best = e
	lock_target = best
