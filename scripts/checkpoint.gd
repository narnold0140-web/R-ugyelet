extends Node3D
class_name Checkpoint
## Őrbódé petróleumlámpával. Pihenés: gyógyulás, lámpaolaj feltöltése,
## rangfokozat (szintlépés) – de az ellenfelek újraéledhetnek.

var lit := false
var lamp_light: OmniLight3D
var flame: MeshInstance3D
var flame_mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("interactable")
	_build()


func _build() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.32, 0.36, 0.3)
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.2, 0.15, 0.12)

	var body := StaticBody3D.new()
	add_child(body)
	# Bódé: hátfal + két oldalfal + tető, elöl nyitott
	var parts := [
		[Vector3(0, 1.2, 0.9), Vector3(2.0, 2.4, 0.15)],
		[Vector3(-0.95, 1.2, 0), Vector3(0.15, 2.4, 1.9)],
		[Vector3(0.95, 1.2, 0), Vector3(0.15, 2.4, 1.9)],
	]
	for p in parts:
		_box(body, p[0], p[1], wood, true)
	_box(body, Vector3(0, 2.5, 0), Vector3(2.5, 0.15, 2.4), roof_mat, true)
	# Csíkos sorompó-motívum a bódé oldalán
	for i in 4:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.8, 0.1, 0.1) if i % 2 == 0 else Color(0.92, 0.92, 0.88)
		_box(body, Vector3(1.04, 0.4 + i * 0.25, 0), Vector3(0.02, 0.25, 1.9), m, false)

	# Lámpa
	flame = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.12
	s.height = 0.24
	flame.mesh = s
	flame_mat = StandardMaterial3D.new()
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.albedo_color = Color(0.25, 0.22, 0.2)
	flame.material_override = flame_mat
	flame.position = Vector3(0, 1.9, 0.5)
	add_child(flame)

	lamp_light = OmniLight3D.new()
	lamp_light.light_color = Color(1.0, 0.65, 0.3)
	lamp_light.light_energy = 0.0
	lamp_light.omni_range = 9.0
	lamp_light.shadow_enabled = false
	lamp_light.position = Vector3(0, 1.9, 0.3)
	add_child(lamp_light)


func _box(parent: Node, pos: Vector3, size: Vector3, mat: Material, collide: bool) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	if collide:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		cs.position = pos
		parent.add_child(cs)


func light_up() -> void:
	lit = true
	flame_mat.albedo_color = Color(1.0, 0.75, 0.35)
	var tw := create_tween()
	tw.tween_property(lamp_light, "light_energy", 2.2, 0.6)


func _process(_delta: float) -> void:
	if lit:
		lamp_light.light_energy = 2.0 + sin(Time.get_ticks_msec() * 0.013) * 0.25


func prompt() -> String:
	return "Lámpa meggyújtása" if not lit else "Pihenés az őrbódénál"


func interact_point() -> Vector3:
	return global_position + Vector3(0, 0, -1.2)


func interact(main: Node) -> void:
	main.rest_at(self)
