class_name WeaponStand
extends Node3D

var weapon_type: String = "sword"
var _visual: SwordVisual
var _cooldown: float = 0.0

func setup(w_type: String, color: Color) -> void:
	weapon_type = w_type

	var ped := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.45
	cyl.bottom_radius = 0.55
	cyl.height = 0.85
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 0.22, 0.2)
	cyl.material = mat
	ped.mesh = cyl
	ped.position.y = 0.425
	add_child(ped)

	_visual = SwordVisual.new()
	_visual.build(color, weapon_type)
	_visual.position = Vector3(0.0, 1.35, 0.0)
	_visual.rotation_degrees = Vector3(35.0, 0.0, 0.0)
	add_child(_visual)

func _process(delta: float) -> void:
	if is_instance_valid(_visual):
		_visual.rotation.y += 1.6 * delta
	if _cooldown > 0.0:
		_cooldown -= delta
		return

	var player := get_tree().root.find_child("Player", true, false)
	if is_instance_valid(player) and global_position.distance_to(player.global_position) <= 1.55:
		var sw = player.get("weapon_switcher")
		if is_instance_valid(sw) and sw.current_weapon != weapon_type:
			sw.equip(weapon_type)
			_cooldown = 1.0
