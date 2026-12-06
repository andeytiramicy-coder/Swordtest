class_name RustBuildSystem
extends RefCounted

const TexGen = preload("res://procedural_textures.gd")

const CELL: float = 3.0
const WALL_H: float = 2.8

const PIECES: Array[Dictionary] = [
	{"id": "foundation", "name": "Фундамент", "cost": {"wood": 3}},
	{"id": "wall", "name": "Стена", "cost": {"wood": 2}},
	{"id": "doorway", "name": "Дверной проём", "cost": {"wood": 2}},
	{"id": "window", "name": "Окно", "cost": {"wood": 2}},
	{"id": "floor", "name": "Перекрытие / Крыша", "cost": {"wood": 2}},
	{"id": "stairs", "name": "Лестница", "cost": {"wood": 3}}
]

static func snap_transform(piece_id: String, hit_pos: Vector3, yaw_steps: int) -> Transform3D:
	var gx: float = roundf(hit_pos.x / CELL) * CELL
	var gz: float = roundf(hit_pos.z / CELL) * CELL
	var level: float = maxf(0.0, roundf(hit_pos.y / WALL_H)) * WALL_H
	var rot_y: float = float(yaw_steps % 4) * (PI * 0.5)
	var pos := Vector3(gx, level, gz)

	if piece_id in ["wall", "doorway", "window"]:
		var local_x: float = hit_pos.x - gx
		var local_z: float = hit_pos.z - gz
		if absf(local_x) > absf(local_z):
			pos.x = gx + (CELL * 0.5 if local_x >= 0.0 else -CELL * 0.5)
			rot_y = PI * 0.5
		else:
			pos.z = gz + (CELL * 0.5 if local_z >= 0.0 else -CELL * 0.5)
			rot_y = 0.0
	elif piece_id == "floor":
		pos.y = level + WALL_H

	return Transform3D(Basis(Vector3.UP, rot_y), pos)

static func build_piece(piece_id: String, tier: String = "wood", is_ghost: bool = false) -> Node3D:
	var root := StaticBody3D.new() if not is_ghost else Node3D.new()
	if root is StaticBody3D:
		root.collision_layer = 1; root.collision_mask = 7
		root.set_meta("rust_piece", piece_id)
		root.set_meta("tier", tier)
		root.add_to_group("rust_structures")

	var main_m: Material = _get_tier_mat(tier, is_ghost)
	var trim_m: Material = _get_tier_mat("stone" if tier == "wood" else "ore", is_ghost)

	match piece_id:
		"foundation":
			_box(root, Vector3(CELL, 0.55, CELL), Vector3(0.0, 0.25, 0.0), main_m, not is_ghost)
			for cx in [-1.35, 1.35]:
				for cz in [-1.35, 1.35]:
					_box(root, Vector3(0.28, 0.65, 0.28), Vector3(cx, 0.28, cz), trim_m, false)
		"wall":
			_box(root, Vector3(CELL, WALL_H, 0.24), Vector3(0.0, WALL_H * 0.5, 0.0), main_m, not is_ghost)
			for x in [-1.38, 0.0, 1.38]:
				_box(root, Vector3(0.18, WALL_H + 0.05, 0.30), Vector3(x, WALL_H * 0.5, 0.0), trim_m, false)
		"doorway":
			_box(root, Vector3(0.95, WALL_H, 0.24), Vector3(-1.02, WALL_H * 0.5, 0.0), main_m, not is_ghost)
			_box(root, Vector3(0.95, WALL_H, 0.24), Vector3(1.02, WALL_H * 0.5, 0.0), main_m, not is_ghost)
			_box(root, Vector3(1.10, 0.55, 0.26), Vector3(0.0, WALL_H - 0.27, 0.0), trim_m, not is_ghost)
		"window":
			_box(root, Vector3(CELL, 0.95, 0.24), Vector3(0.0, 0.47, 0.0), main_m, not is_ghost)
			_box(root, Vector3(CELL, 0.75, 0.24), Vector3(0.0, WALL_H - 0.37, 0.0), main_m, not is_ghost)
			for x in [-1.15, 1.15]:
				_box(root, Vector3(0.70, 1.10, 0.24), Vector3(x, 1.50, 0.0), trim_m, not is_ghost)
		"floor":
			_box(root, Vector3(CELL + 0.16, 0.22, CELL + 0.16), Vector3(0.0, 0.0, 0.0), main_m, not is_ghost)
		"stairs":
			for s in range(6):
				var sy: float = (float(s) + 0.5) * (WALL_H / 6.0)
				var sz: float = -1.25 + float(s) * 0.5
				_box(root, Vector3(1.6, 0.22, 0.55), Vector3(0.0, sy, sz), main_m, not is_ghost)
	return root

static func upgrade_structure(node: StaticBody3D) -> String:
	if not is_instance_valid(node) or not node.has_meta("rust_piece"):
		return ""
	var cur: String = str(node.get_meta("tier", "wood"))
	var next_tier: String = "stone" if cur == "wood" else ("ore" if cur == "stone" else "")
	if next_tier == "":
		return ""
	var piece_id: String = str(node.get_meta("rust_piece"))
	var xform: Transform3D = node.global_transform
	var parent: Node = node.get_parent()
	node.queue_free()
	var upgraded := build_piece(piece_id, next_tier, false)
	parent.add_child(upgraded)
	upgraded.global_transform = xform
	return next_tier

static func _box(p: Node3D, sz: Vector3, pos: Vector3, mat: Material, with_col: bool) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new(); b.size = sz; b.material = mat
	mi.mesh = b; mi.position = pos; p.add_child(mi)
	if with_col:
		var c := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = sz
		c.shape = sh; c.position = pos; p.add_child(c)

static func _get_tier_mat(tier: String, ghost: bool) -> Material:
	if ghost:
		var gm := StandardMaterial3D.new()
		gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gm.albedo_color = Color(0.25, 0.78, 1.0, 0.42)
		gm.emission_enabled = true; gm.emission = Color(0.2, 0.65, 1.0); gm.emission_energy_multiplier = 0.5
		return gm
	return TexGen.get_material(tier)
