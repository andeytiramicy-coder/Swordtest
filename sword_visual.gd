class_name SwordVisual
extends Node3D

var _blade_color: Color = Color.WHITE

func build(blade_color: Color, weapon_type: String = "sword") -> void:
	_blade_color = blade_color
	set_weapon_type(weapon_type)

func set_weapon_type(weapon_type: String) -> void:
	for child in get_children():
		child.queue_free()

	var blade_mat := StandardMaterial3D.new()
	blade_mat.albedo_color = _blade_color
	blade_mat.metallic = 0.9
	blade_mat.roughness = 0.15

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.85, 0.65, 0.15)
	gold_mat.metallic = 0.8

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.26, 0.16, 0.09)

	match weapon_type:
		"axe":
			add_child(_part(Vector3(0.08, 0.08, 2.1), Vector3(0.0, 0.0, 0.75), wood_mat))
			add_child(_part(Vector3(0.14, 0.14, 0.14), Vector3(0.0, 0.0, -0.32), gold_mat))
			add_child(_part(Vector3(0.68, 0.06, 0.52), Vector3(0.22, 0.0, 1.55), blade_mat))
			add_child(_part(Vector3(0.28, 0.06, 0.34), Vector3(-0.14, 0.0, 1.55), blade_mat))
		"spear":
			add_child(_part(Vector3(0.07, 0.07, 2.85), Vector3(0.0, 0.0, 1.05), wood_mat))
			add_child(_part(Vector3(0.14, 0.14, 0.12), Vector3(0.0, 0.0, 2.48), gold_mat))
			add_child(_part(Vector3(0.14, 0.05, 0.65), Vector3(0.0, 0.0, 2.82), blade_mat))
		"shield":
			add_child(_part(Vector3(0.08, 0.08, 0.52), Vector3(0.0, 0.0, -0.05), wood_mat))
			add_child(_part(Vector3(0.46, 0.12, 0.10), Vector3(0.0, 0.0, 0.22), gold_mat))
			add_child(_part(Vector3(0.16, 0.05, 1.75), Vector3(0.0, 0.0, 1.12), blade_mat))
		_:
			add_child(_part(Vector3(0.09, 0.09, 0.65), Vector3(0.0, 0.0, -0.05), wood_mat))
			add_child(_part(Vector3(0.16, 0.16, 0.14), Vector3(0.0, 0.0, -0.4), gold_mat))
			add_child(_part(Vector3(0.62, 0.14, 0.12), Vector3(0.0, 0.0, 0.3), gold_mat))
			add_child(_part(Vector3(0.2, 0.06, 2.15), Vector3(0.0, 0.0, 1.42), blade_mat))

func _part(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = mat
	mi.mesh = box
	mi.position = pos
	return mi
