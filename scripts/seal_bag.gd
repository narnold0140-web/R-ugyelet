extends Node3D
class_name SealBag
## Elejtett irattáska: halálkor ide kerülnek a nálad lévő pecsétek.
## Ha visszaérsz érte, mind a tiéd. Ha útközben megint meghalsz, elvesznek.

var amount := 0
var _t := 0.0
var _light: OmniLight3D


func _ready() -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.55, 0.38, 0.18)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.35, 0.22, 0.12)
	m.emission_enabled = true
	m.emission = Color(0.3, 0.55, 1.0)
	m.emission_energy_multiplier = 0.8
	mi.material_override = m
	mi.position.y = 0.35
	add_child(mi)
	_light = OmniLight3D.new()
	_light.light_color = Color(0.4, 0.6, 1.0)
	_light.omni_range = 4.0
	_light.light_energy = 1.5
	_light.position.y = 0.8
	add_child(_light)


func _process(delta: float) -> void:
	_t += delta
	rotation.y += delta * 1.2
	_light.light_energy = 1.3 + sin(_t * 3.0) * 0.5
	var p: Node3D = get_tree().get_first_node_in_group("player")
	if p and p.state != Player.State.DEAD and p.global_position.distance_to(global_position) < 1.4:
		GameState.add_seals(amount)
		GameState.say("Visszaszerezted az irattáskát: +%d pecsét" % amount, 2.0)
		GameState.bag = null
		queue_free()
