class_name VoxelDebrisSpawner
extends RefCounted

const MAX_ACTIVE_DEBRIS: int = 130

static func spawn_blocks(parent: Node, world_pos: Vector3, count: int, block_size: float, base_color: Color, impulse_dir: Vector3, metallic: float = 0.0) -> Array[RigidBody3D]:
	var spawned: Array[RigidBody3D] = []
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return spawned

	var tree: SceneTree = parent.get_tree()
	var existing: Array[Node] = tree.get_nodes_in_group("voxel_debris")
	var overflow: int = (existing.size() + count) - MAX_ACTIVE_DEBRIS
	for i in range(maxi(overflow, 0)):
		if i < existing.size() and is_instance_valid(existing[i]):
			existing[i].queue_free()

	var phys_mat := PhysicsMaterial.new()
	phys_mat.friction = 0.82
	phys_mat.bounce = 0.18

	for i in range(count):
		var rb := RigidBody3D.new()
		rb.add_to_group("voxel_debris")
		rb.mass = clampf(block_size * 4.5, 0.35, 3.2)
		rb.physics_material_override = phys_mat
		rb.collision_layer = 4
		rb.collision_mask = 5
		rb.linear_damp = 0.45
		rb.angular_damp = 0.65

		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		var sz: Vector3 = Vector3.ONE * block_size * randf_range(0.85, 1.15)
		shape.size = sz
		col.shape = shape
		rb.add_child(col)

		var mi := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = sz
		var mat := StandardMaterial3D.new()
		var shade: float = randf_range(0.86, 1.12)
		mat.albedo_color = Color(clampf(base_color.r * shade, 0.0, 1.0), clampf(base_color.g * shade, 0.0, 1.0), clampf(base_color.b * shade, 0.0, 1.0))
		mat.roughness = 0.45 if metallic > 0.2 else 0.85
		mat.metallic = metallic
		mesh.material = mat
		mi.mesh = mesh
		rb.add_child(mi)

		parent.add_child(rb)
		var jitter := Vector3(randf_range(-0.22, 0.22), randf_range(0.05, 0.28), randf_range(-0.22, 0.22))
		rb.global_position = world_pos + jitter
		rb.rotation = Vector3(randf_range(-0.5, 0.5), randf_range(-PI, PI), randf_range(-0.5, 0.5))

		var push: Vector3 = (impulse_dir.normalized() if impulse_dir.length() > 0.05 else Vector3.UP) * randf_range(2.2, 5.4)
		push += Vector3(randf_range(-1.8, 1.8), randf_range(1.6, 3.6), randf_range(-1.8, 1.8))
		rb.apply_central_impulse(push * rb.mass)
		rb.apply_torque_impulse(Vector3(randf_range(-2.5, 2.5), randf_range(-2.5, 2.5), randf_range(-2.5, 2.5)))
		spawned.append(rb)

	return spawned
