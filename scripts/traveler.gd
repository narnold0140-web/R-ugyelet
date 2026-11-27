extends Node3D
class_name Traveler
## Utazó a sorompónál. Igazoltatás: elkobzás / átengedés / visszaküldés.

@export var traveler_name := "Ismeretlen utazó"
@export var document_text := ""

var resolved := false
var mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("interactable")
	mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.5, 0.42)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.36
	cm.height = 1.65
	body.mesh = cm
	body.material_override = mat
	body.position.y = 0.83
	add_child(body)
	# Kalap és bőrönd
	var hat := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.3
	cyl.bottom_radius = 0.3
	cyl.height = 0.08
	hat.mesh = cyl
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color(0.12, 0.1, 0.1)
	hat.material_override = hm
	hat.position.y = 1.7
	add_child(hat)
	var case_ := MeshInstance3D.new()
	var bx := BoxMesh.new()
	bx.size = Vector3(0.5, 0.35, 0.15)
	case_.mesh = bx
	case_.material_override = hm
	case_.position = Vector3(0.45, 0.35, 0)
	add_child(case_)


func prompt() -> String:
	return "Igazoltatás"


func interact_point() -> Vector3:
	return global_position


func interact(main: Node) -> void:
	if not resolved:
		main.open_inspection(self)


## Elsétál a megadott irányba és eltűnik.
func walk_away(dir: Vector3) -> void:
	resolved = true
	remove_from_group("interactable")
	look_at(global_position + dir, Vector3.UP)
	var tw := create_tween()
	tw.tween_property(self, "global_position", global_position + dir * 14.0, 5.0)
	tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 5.0)
	tw.tween_callback(queue_free)
