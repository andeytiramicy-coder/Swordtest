class_name VoxelWeightHelper
extends RefCounted

const TexGen = preload("res://procedural_textures.gd")
const DropScript = preload("res://resource_item.gd")

const VOXEL_SIZE: float = 0.5
const WEIGHTS: Dictionary = {
	"grass": 0.6,
	"dirt": 0.8,
	"sand": 0.7,
	"wood": 1.2,
	"stone": 2.4,
	"ore": 3.8
}

static var _shared_mesh: BoxMesh
static var _shared_shape: BoxShape3D

static func get_voxel_mesh() -> BoxMesh:
	if not _shared_mesh:
		_shared_mesh = BoxMesh.new()
		_shared_mesh.size = Vector3.ONE * (VOXEL_SIZE - 0.005)
	return _shared_mesh

static func get_voxel_shape() -> BoxShape3D:
	if not _shared_shape:
		_shared_shape = BoxShape3D.new()
		_shared_shape.size = Vector3.ONE * VOXEL_SIZE
	return _shared_shape

static func get_weight(mat_type: String) -> float:
	return float(WEIGHTS.get(mat_type, 1.0))

static func spawn_rock_mountain(parent: Node, center: Vector3, radius_voxels: int, height_voxels: int, voxels_dict: Dictionary) -> void:
	for vx in range(-radius_voxels, radius_voxels + 1):
		for vz in range(-radius_voxels, radius_voxels + 1):
			var dist_r: float = Vector2(vx, vz).length()
			if dist_r > float(radius_voxels):
				continue
			var max_h: int = int(roundf((1.0 - (dist_r / float(radius_voxels + 1))) * float(height_voxels)))
			for vy in range(0, max_h + 1):
				var w_pos: Vector3 = center + Vector3(vx * VOXEL_SIZE, vy * VOXEL_SIZE + VOXEL_SIZE * 0.5, vz * VOXEL_SIZE)
				var key := Vector3i(roundi(w_pos.x / VOXEL_SIZE), roundi(w_pos.y / VOXEL_SIZE), roundi(w_pos.z / VOXEL_SIZE))
				if voxels_dict.has(key):
					continue
				var m_type: String = "ore" if (vy >= 1 and absi(vx * 11 + vz * 17 + vy * 7) % 7 == 0) else "stone"
				create_weighted_voxel(parent, key, m_type, voxels_dict)

static func create_weighted_voxel(parent: Node, key: Vector3i, mat_type: String, voxels_dict: Dictionary) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 7
	sb.add_to_group("weighted_voxels")
	sb.set_meta("voxel_key", key)
	sb.set_meta("block_type", mat_type)
	sb.set_meta("weight", get_weight(mat_type))
	sb.set_meta("hp", 35.0 * get_weight(mat_type))

	var col := CollisionShape3D.new()
	col.shape = get_voxel_shape()
	sb.add_child(col)

	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	mi.mesh = get_voxel_mesh()
	mi.material_override = TexGen.get_material("dirt" if mat_type == "sand" else mat_type)
	sb.add_child(mi)

	parent.add_child(sb)
	sb.global_position = Vector3(float(key.x) * VOXEL_SIZE, float(key.y) * VOXEL_SIZE, float(key.z) * VOXEL_SIZE)
	voxels_dict[key] = sb
	return sb

static func break_cluster_at(parent: Node, hit_pos: Vector3, slash_dir: Vector3, power: float, voxels_dict: Dictionary) -> void:
	var center_key := Vector3i(roundi(hit_pos.x / VOXEL_SIZE), roundi(hit_pos.y / VOXEL_SIZE), roundi(hit_pos.z / VOXEL_SIZE))
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			for dz in range(-1, 2):
				var k := center_key + Vector3i(dx, dy, dz)
				if not voxels_dict.has(k):
					continue
				var v_node: StaticBody3D = voxels_dict[k]
				if not is_instance_valid(v_node):
					voxels_dict.erase(k)
					continue
				var dist: float = Vector3(dx, dy, dz).length()
				if dist > 1.35:
					continue
				var dmg: float = (42.0 * power) / maxf(1.0, dist + 0.5)
				var hp: float = float(v_node.get_meta("hp", 35.0)) - dmg
				v_node.set_meta("hp", hp)
				if hp <= 0.0:
					var b_type: String = str(v_node.get_meta("block_type", "stone"))
					var drop_t: String = "dirt" if (b_type == "grass" or b_type == "sand") else b_type
					var pos: Vector3 = v_node.global_position
					voxels_dict.erase(k)
					v_node.queue_free()
					DropScript.spawn_drop(parent, pos, drop_t, 1, slash_dir + Vector3.UP * 0.75)
