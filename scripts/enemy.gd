extends CharacterBody3D
class_name Enemy
## Ködcsempész / Batyus. Járőrözés → észlelés → üldözés → felhúzás (jelzés) →
## csapás → kifújás. Van tartás-mérce (poise): ha eltörik, megtántorodik.

enum State { IDLE, CHASE, WINDUP, STRIKE, RECOVER, STAGGER, RETURN, DEAD }

@export var kind := "csempesz"
@export var max_health := 70.0
@export var max_poise := 35.0
@export var speed := 3.3
@export var damage := 18.0
@export var windup := 0.65
@export var reach := 2.3
@export var seals_reward := 45
@export var body_color := Color(0.35, 0.37, 0.42)
@export var body_scale := 1.0

const GRAVITY := 22.0
const SIGHT := 13.0
const LEASH := 26.0

var health := 70.0
var poise := 35.0
var state := State.IDLE
var state_time := 0.0
var dead := false
var home := Vector3.ZERO
var home_yaw := 0.0
var player: Player
var _poise_regen_wait := 0.0
var _hit_done := false

var visual: Node3D
var mat: StandardMaterial3D
var arm: Node3D
var hp_bar: MeshInstance3D
var hp_bar_mat: StandardMaterial3D
var shape: CollisionShape3D


func _ready() -> void:
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	home = global_position
	home_yaw = rotation.y
	_build()
	reset()


func _build() -> void:
	shape = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42 * body_scale
	cap.height = 1.8 * body_scale
	shape.shape = cap
	shape.position.y = 0.9 * body_scale
	add_child(shape)

	visual = Node3D.new()
	add_child(visual)
	mat = StandardMaterial3D.new()
	mat.albedo_color = body_color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.92
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.4 * body_scale
	cm.height = 1.75 * body_scale
	body.mesh = cm
	body.material_override = mat
	body.position.y = 0.9 * body_scale
	visual.add_child(body)

	# Batyu a hátán
	var pack := MeshInstance3D.new()
	var pb := BoxMesh.new()
	pb.size = Vector3(0.6, 0.6, 0.4) * body_scale
	pack.mesh = pb
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.4, 0.3, 0.2)
	pack.material_override = pm
	pack.position = Vector3(0, 1.15, 0.38) * body_scale
	visual.add_child(pack)

	# Szemek – a ködlény jele
	for x in [-0.12, 0.12]:
		var eye := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.05 * body_scale
		sm.height = 0.1 * body_scale
		eye.mesh = sm
		var em := StandardMaterial3D.new()
		em.emission_enabled = true
		em.emission = Color(0.6, 0.85, 1.0)
		em.emission_energy_multiplier = 3.0
		em.albedo_color = Color(0.6, 0.85, 1.0)
		eye.material_override = em
		eye.position = Vector3(x * body_scale, 1.55 * body_scale, -0.36 * body_scale)
		visual.add_child(eye)

	# Fegyver (husáng)
	arm = Node3D.new()
	arm.position = Vector3(0.45, 1.2, 0) * body_scale
	visual.add_child(arm)
	var club := MeshInstance3D.new()
	var clb := BoxMesh.new()
	clb.size = Vector3(0.12, 0.12, 1.1) * body_scale
	club.mesh = clb
	var clm := StandardMaterial3D.new()
	clm.albedo_color = Color(0.25, 0.2, 0.15)
	club.material_override = clm
	club.position.z = -0.5 * body_scale
	arm.add_child(club)

	# Életerő-csík a feje fölött
	hp_bar = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 0.08)
	hp_bar.mesh = q
	hp_bar_mat = StandardMaterial3D.new()
	hp_bar_mat.albedo_color = Color(0.85, 0.15, 0.1)
	hp_bar_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hp_bar_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	hp_bar_mat.no_depth_test = true
	hp_bar.material_override = hp_bar_mat
	hp_bar.position.y = 2.2 * body_scale
	add_child(hp_bar)


func reset() -> void:
	global_position = home
	rotation.y = 0.0
	visual.rotation = Vector3(0, home_yaw, 0)
	visual.scale = Vector3.ONE
	health = max_health
	poise = max_poise
	dead = false
	visible = true
	shape.disabled = false
	add_to_group("enemy")
	mat.emission_enabled = false
	arm.rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	_set_state(State.IDLE)
	_update_bar()


func forward() -> Vector3:
	return -visual.global_basis.z


func _set_state(s: State) -> void:
	state = s
	state_time = 0.0


func _physics_process(delta: float) -> void:
	if dead:
		return
	if player == null:
		player = get_tree().get_first_node_in_group("player")
	state_time += delta
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5

	if _poise_regen_wait > 0.0:
		_poise_regen_wait -= delta
	else:
		poise = minf(poise + 12.0 * delta, max_poise)

	var to_player := Vector3.ZERO
	var dist := INF
	var player_ok := player != null and player.state != Player.State.DEAD
	if player_ok:
		to_player = player.global_position - global_position
		to_player.y = 0
		dist = to_player.length()

	match state:
		State.IDLE:
			_stop(delta)
			if player_ok and dist < SIGHT:
				_set_state(State.CHASE)
		State.CHASE:
			if not player_ok or global_position.distance_to(home) > LEASH:
				_set_state(State.RETURN)
			elif dist <= reach * 0.85:
				_stop(delta)
				_set_state(State.WINDUP)
				_hit_done = false
			else:
				var d := to_player.normalized()
				velocity.x = d.x * speed
				velocity.z = d.z * speed
				_face(d, delta * 8.0)
		State.WINDUP:
			_stop(delta)
			if player_ok and state_time < windup * 0.7:
				_face(to_player, delta * 6.0)
			# Jelzés: felizzik és felhúzza a husángot
			var t := clampf(state_time / windup, 0.0, 1.0)
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.45, 0.1) * t
			arm.rotation.x = lerpf(0.0, 1.6, t)
			if state_time >= windup:
				_set_state(State.STRIKE)
		State.STRIKE:
			var f := forward()
			velocity.x = f.x * 3.5
			velocity.z = f.z * 3.5
			arm.rotation.x = lerpf(1.6, -0.9, clampf(state_time / 0.12, 0.0, 1.0))
			if not _hit_done and state_time >= 0.08:
				_hit_done = true
				_try_hit_player()
			if state_time >= 0.2:
				mat.emission_enabled = false
				_set_state(State.RECOVER)
		State.RECOVER:
			_stop(delta)
			arm.rotation.x = lerpf(arm.rotation.x, 0.0, delta * 5.0)
			if state_time >= 0.75:
				_set_state(State.CHASE)
		State.STAGGER:
			_stop(delta)
			visual.rotation.z = sin(state_time * 12.0) * 0.15
			if state_time >= 1.4:
				visual.rotation.z = 0.0
				poise = max_poise
				_set_state(State.CHASE)
		State.RETURN:
			var back := home - global_position
			back.y = 0
			if back.length() < 0.6:
				_set_state(State.IDLE)
			else:
				var d := back.normalized()
				velocity.x = d.x * speed
				velocity.z = d.z * speed
				_face(d, delta * 8.0)
			health = minf(health + 20.0 * delta, max_health)
			_update_bar()
			if player_ok and dist < SIGHT * 0.5:
				_set_state(State.CHASE)

	move_and_slide()


func _try_hit_player() -> void:
	if player == null:
		return
	var to := player.global_position - global_position
	to.y = 0
	if to.length() > reach + 0.3:
		return
	if to.length() > 0.3 and rad_to_deg(forward().angle_to(to.normalized())) > 50.0:
		return
	player.take_damage(damage, global_position)


func take_damage(amount: float, poise_damage: float, from_pos: Vector3) -> void:
	if dead:
		return
	health -= amount
	poise -= poise_damage
	_poise_regen_wait = 2.0
	_update_bar()
	Input.vibrate_handheld(30)
	var push := global_position - from_pos
	push.y = 0
	push = push.normalized() * 2.5
	velocity.x = push.x
	velocity.z = push.z
	var tw := create_tween()
	tw.tween_property(visual, "scale", Vector3(1.12, 0.9, 1.12), 0.05)
	tw.tween_property(visual, "scale", Vector3.ONE, 0.1)
	if health <= 0.0:
		_die()
		return
	if poise <= 0.0:
		mat.emission_enabled = false
		arm.rotation.x = 0.0
		_set_state(State.STAGGER)
	elif state == State.IDLE or state == State.RETURN:
		_set_state(State.CHASE)


func _die() -> void:
	dead = true
	_set_state(State.DEAD)
	remove_from_group("enemy")
	shape.set_deferred("disabled", true)
	GameState.add_seals(seals_reward)
	var tw := create_tween()
	tw.tween_property(visual, "scale", Vector3(1.4, 0.05, 1.4), 0.6)
	tw.tween_callback(func(): visible = false)


func _stop(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, 20 * delta)
	velocity.z = move_toward(velocity.z, 0, 20 * delta)


func _face(dir: Vector3, weight: float) -> void:
	dir.y = 0
	if dir.length() < 0.01:
		return
	visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), clampf(weight, 0.0, 1.0))


func _update_bar() -> void:
	var r := clampf(health / max_health, 0.0, 1.0)
	hp_bar.scale.x = maxf(r, 0.001)
	hp_bar.visible = r < 0.999 and not dead
