class_name ResourceItem
extends RigidBody3D

const InvScript = preload("res://player_inventory.gd")

var resource_type: String = "dirt"
var amount: int = 1
var _spawn_age: float = 0.0
var _mesh: MeshInstance3D

static func spawn_drop(parent: Node, world_pos: Vector3, res_type: String, count: int, impulse_dir: Vector3) -> void:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var tree: SceneTree = parent.get_tree()
	var existing: Array[Node] = tree.get_nodes_in_group("resource_drops")
	if existing.size() > 90 and is_instance_valid(existing[0]):
		existing[0].queue_free()

	for i in range(count):
		var drop := ResourceItem.new()
		drop.resource_type = res_type
		drop.amount = 1
		parent.add_child(drop)
		var jitter := Vector3(randf_range(-0.24, 0.24), randf_range(0.12, 0.34), randf_range(-0.24, 0.24))
		drop.global_position = world_pos + jitter
		var push: Vector3 = (impulse_dir.normalized() if impulse_dir.length() > 0.05 else Vector3.UP) * randf_range(1.8, 4.2)
		push += Vector3(randf_range(-1.6, 1.6), randf_range(2.2, 4.0), randf_range(-1.6, 1.6))
		drop.apply_central_impulse(push * drop.mass)
		drop.apply_torque_impulse(Vector3(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0), randf_range(-3.0, 3.0)))

func _ready() -> void:
	add_to_group("resource_drops")
	add_to_group("voxel_debris")
	mass = 0.75
	collision_layer = 4
	collision_mask = 5
	linear_damp = 0.5
	angular_damp = 0.6

	var phys := PhysicsMaterial.new()
	phys.friction = 0.85
	phys.bounce = 0.22
	physics_material_override = phys

	var sz := Vector3(0.26, 0.26, 0.26)
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = sz
	col.shape = sh
	add_child(col)

	_mesh = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = sz
	var mat := StandardMaterial3D.new()
	mat.albedo_color = _get_color(resource_type)
	mat.metallic = 0.85 if resource_type == "ore" else 0.05
	mat.roughness = 0.35 if resource_type == "ore" else 0.82
	if resource_type == "ore":
		mat.emission_enabled = true
		mat.emission = Color(0.55, 0.42, 0.08)
		mat.emission_energy_multiplier = 0.45
	box.material = mat
	_mesh.mesh = box
	add_child(_mesh)

func _get_color(r_type: String) -> Color:
	match r_type:
		"wood": return Color(0.58, 0.38, 0.18)
		"stone": return Color(0.45, 0.46, 0.48)
		"ore": return Color(0.95, 0.76, 0.22)
		_: return Color(0.36, 0.24, 0.14)

func _physics_process(delta: float) -> void:
	_spawn_age += delta
	if _spawn_age < 0.55:
		return

	var players: Array[Node] = get_tree().get_nodes_in_group("players")
	if players.is_empty() or not is_instance_valid(players[0]):
		return
	var p: Node3D = players[0]
	var dist: float = global_position.distance_to(p.global_position + Vector3(0.0, 0.7, 0.0))
	var want_pickup: bool = Input.is_physical_key_pressed(KEY_F) or dist < 1.15

	if want_pickup and dist < 2.8:
		var to_p: Vector3 = (p.global_position + Vector3(0.0, 0.8, 0.0) - global_position).normalized()
		apply_central_force(to_p * 32.0)
		if dist < 1.05:
			var inv: PlayerInventory = InvScript.ensure(get_tree())
			inv.add_resource(resource_type, amount)
			queue_free()
