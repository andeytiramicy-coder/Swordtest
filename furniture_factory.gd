class_name FurnitureFactory
extends RefCounted

const TexGen = preload("res://procedural_textures.gd")

const CATALOG: Array[Dictionary] = [
	{"id": "wood_wall", "name": "Стена (сруб)", "cat": "build", "cost": {"wood": 2}},
	{"id": "stone_wall", "name": "Стена (камень)", "cat": "build", "cost": {"stone": 2}},
	{"id": "door_arch", "name": "Входная арка", "cat": "build", "cost": {"wood": 2}},
	{"id": "gable_roof", "name": "Двускатная крыша", "cat": "build", "cost": {"wood": 3}},
	{"id": "bed", "name": "Кровать", "cat": "furniture", "cost": {"wood": 3}},
	{"id": "table", "name": "Стол и стул", "cat": "furniture", "cost": {"wood": 2}},
	{"id": "hearth", "name": "Каменный очаг", "cat": "furniture", "cost": {"stone": 3}},
	{"id": "workbench", "name": "Верстак кузнеца", "cat": "furniture", "cost": {"wood": 2, "stone": 1}},
	{"id": "torch", "name": "Факел на стойке", "cat": "furniture", "cost": {"wood": 1}}
]

static func build_item(item_id: String, is_ghost: bool = false) -> Node3D:
	var root := StaticBody3D.new() if not is_ghost else Node3D.new()
	if root is StaticBody3D:
		root.collision_layer = 1
		root.collision_mask = 7
		root.set_meta("furniture_id", item_id)
		root.add_to_group("smart_furniture")

	var wood_m: Material = _get_mat("wood", is_ghost)
	var stone_m: Material = _get_mat("stone", is_ghost)
	var cloth_m: Material = _flat_mat(Color(0.75, 0.24, 0.22), is_ghost)
	var fire_m: Material = _flat_mat(Color(1.0, 0.58, 0.12), is_ghost, true)

	match item_id:
		"wood_wall":
			_part(root, Vector3(2.0, 2.6, 0.26), Vector3(0.0, 1.3, 0.0), wood_m, not is_ghost)
			for x in [-0.9, 0.9]:
				_part(root, Vector3(0.24, 2.7, 0.34), Vector3(x, 1.35, 0.0), stone_m, false)
		"stone_wall":
			_part(root, Vector3(2.0, 2.6, 0.34), Vector3(0.0, 1.3, 0.0), stone_m, not is_ghost)
			_part(root, Vector3(2.08, 0.22, 0.42), Vector3(0.0, 2.55, 0.0), wood_m, false)
		"door_arch":
			for x in [-0.82, 0.82]:
				_part(root, Vector3(0.36, 2.6, 0.34), Vector3(x, 1.3, 0.0), stone_m, not is_ghost)
			_part(root, Vector3(2.0, 0.42, 0.36), Vector3(0.0, 2.4, 0.0), wood_m, not is_ghost)
		"gable_roof":
			for s in [-1.0, 1.0]:
				var slope := _part(root, Vector3(2.2, 0.18, 1.45), Vector3(0.0, 0.48, s * 0.56), wood_m, not is_ghost)
				slope.rotation.x = s * 0.58
		"bed":
			if root is StaticBody3D: root.add_to_group("furniture_bed")
			_part(root, Vector3(1.15, 0.38, 2.05), Vector3(0.0, 0.24, 0.0), wood_m, not is_ghost)
			_part(root, Vector3(1.02, 0.18, 1.90), Vector3(0.0, 0.46, 0.04), cloth_m, false)
			_part(root, Vector3(1.18, 0.85, 0.16), Vector3(0.0, 0.45, -0.96), wood_m, false)
		"table":
			if root is StaticBody3D: root.add_to_group("furniture_table")
			_part(root, Vector3(1.35, 0.12, 0.95), Vector3(0.0, 0.78, 0.0), wood_m, not is_ghost)
			for lx in [-0.55, 0.55]:
				for lz in [-0.36, 0.36]:
					_part(root, Vector3(0.12, 0.76, 0.12), Vector3(lx, 0.38, lz), wood_m, false)
			_part(root, Vector3(0.46, 0.45, 0.46), Vector3(0.0, 0.22, 0.68), wood_m, not is_ghost)
		"hearth":
			if root is StaticBody3D: root.add_to_group("furniture_hearth")
			_part(root, Vector3(1.4, 1.15, 0.95), Vector3(0.0, 0.58, 0.0), stone_m, not is_ghost)
			_part(root, Vector3(0.85, 1.65, 0.75), Vector3(0.0, 1.9, -0.05), stone_m, false)
			_part(root, Vector3(0.65, 0.32, 0.42), Vector3(0.0, 0.35, 0.22), fire_m, false)
			if not is_ghost: _add_light(root, Vector3(0.0, 0.65, 0.45), Color(1.0, 0.62, 0.22), 2.2)
		"workbench":
			if root is StaticBody3D: root.add_to_group("furniture_work")
			_part(root, Vector3(1.55, 0.85, 0.78), Vector3(0.0, 0.42, 0.0), wood_m, not is_ghost)
			_part(root, Vector3(0.62, 0.32, 0.28), Vector3(0.32, 0.98, 0.0), stone_m, false)
		"torch":
			_part(root, Vector3(0.14, 1.65, 0.14), Vector3(0.0, 0.82, 0.0), wood_m, not is_ghost)
			_part(root, Vector3(0.22, 0.26, 0.22), Vector3(0.0, 1.72, 0.0), fire_m, false)
			if not is_ghost: _add_light(root, Vector3(0.0, 1.85, 0.0), Color(1.0, 0.68, 0.25), 2.5)
	return root

static func _part(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, with_col: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new(); box.size = sz; box.material = mat
	mi.mesh = box; mi.position = pos
	parent.add_child(mi)
	if with_col:
		var c := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = sz
		c.shape = sh; c.position = pos; parent.add_child(c)
	return mi

static func _add_light(parent: Node3D, pos: Vector3, col: Color, energy: float) -> void:
	var l := OmniLight3D.new()
	l.position = pos; l.light_color = col; l.light_energy = energy; l.omni_range = 7.5
	parent.add_child(l)

static func _get_mat(key: String, ghost: bool) -> Material:
	if ghost: return _flat_mat(Color(0.32, 0.92, 0.48), true)
	return TexGen.get_material(key)

static func _flat_mat(col: Color, ghost: bool, emissive: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ghost:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(0.32, 0.95, 0.48, 0.42)
		m.emission_enabled = true; m.emission = Color(0.25, 0.85, 0.35); m.emission_energy_multiplier = 0.5
	else:
		m.albedo_color = col; m.roughness = 0.72
		if emissive:
			m.emission_enabled = true; m.emission = col; m.emission_energy_multiplier = 2.0
	return m
