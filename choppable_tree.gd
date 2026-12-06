class_name ChoppableTree
extends StaticBody3D

const Debris = preload("res://voxel_debris_spawner.gd")
const DropScript = preload("res://resource_item.gd")
const TexGen = preload("res://procedural_textures.gd")

@export var trunk_height: float = 4.6
@export var trunk_radius: float = 0.34
@export var max_hp: float = 100.0

var hp: float = 100.0
var is_felled: bool = false
var _hit_cooldown: float = 0.0
var _trunk_mesh: MeshInstance3D
var _crown_node: Node3D
var _shake_time: float = 0.0
var _shake_dir := Vector3.ZERO

func _ready() -> void:
	hp = max_hp
	add_to_group("choppable_trees")
	add_to_group("wood_objects")
	collision_layer = 1
	collision_mask = 7
	_build_tree_visuals()

func _build_tree_visuals() -> void:
	var bark_mat: StandardMaterial3D = TexGen.get_material("wood")
	var leaf_mat: StandardMaterial3D = TexGen.get_material("leaves")

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = trunk_radius
	cap.height = trunk_height
	col.shape = cap
	col.position = Vector3(0.0, trunk_height * 0.5, 0.0)
	add_child(col)

	_trunk_mesh = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = trunk_radius * 0.72
	cyl.bottom_radius = trunk_radius * 1.15
	cyl.height = trunk_height
	cyl.radial_segments = 12
	cyl.material = bark_mat
	_trunk_mesh.mesh = cyl
	_trunk_mesh.position = Vector3(0.0, trunk_height * 0.5, 0.0)
	add_child(_trunk_mesh)

	_crown_node = Node3D.new()
	_crown_node.position = Vector3(0.0, trunk_height * 0.85, 0.0)
	add_child(_crown_node)

	var offsets: Array[Vector3] = [Vector3.ZERO, Vector3(0.7, 0.3, 0.4), Vector3(-0.75, 0.2, 0.35), Vector3(0.2, 0.4, -0.75), Vector3(0.0, 0.95, 0.0)]
	var radii: Array[float] = [1.45, 1.05, 1.0, 1.05, 1.15]
	for i in range(offsets.size()):
		var bush := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = radii[i]
		sph.height = radii[i] * 1.7
		sph.radial_segments = 10
		sph.rings = 7
		sph.material = leaf_mat
		bush.mesh = sph
		bush.position = offsets[i]
		_crown_node.add_child(bush)

func _process(delta: float) -> void:
	if _hit_cooldown > 0.0:
		_hit_cooldown -= delta
	if _shake_time > 0.0 and is_instance_valid(_trunk_mesh):
		_shake_time -= delta
		var wave: float = sin(_shake_time * 55.0) * _shake_time * 0.14
		_trunk_mesh.rotation = Vector3(_shake_dir.z * wave, 0.0, -_shake_dir.x * wave)
		if is_instance_valid(_crown_node):
			_crown_node.rotation = _trunk_mesh.rotation * 1.6

func take_chop_hit(hit_pos: Vector3, slash_dir: Vector3, damage: float) -> void:
	if is_felled or _hit_cooldown > 0.0:
		return
	_hit_cooldown = 0.16
	hp -= damage
	_shake_time = 0.28
	_shake_dir = Vector3(slash_dir.x, 0.0, slash_dir.z).normalized()
	if _shake_dir.length() < 0.05:
		_shake_dir = Vector3.RIGHT

	var local_hit: Vector3 = to_local(hit_pos)
	var cut_y: float = clampf(local_hit.y, 0.4, trunk_height * 0.7)
	_spawn_notch(cut_y, _shake_dir)
	DropScript.spawn_drop(get_parent(), hit_pos, "wood", 1, slash_dir + Vector3.UP * 0.5)

	if hp <= 0.0:
		_fell_tree(_shake_dir, cut_y)

func _spawn_notch(cut_y: float, dir: Vector3) -> void:
	var notch := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(trunk_radius * 1.5, 0.11, trunk_radius * 1.5)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.76, 0.58, 0.34)
	box.material = mat
	notch.mesh = box
	notch.position = Vector3(dir.x * trunk_radius * 0.42, cut_y, dir.z * trunk_radius * 0.42)
	notch.rotation.y = atan2(dir.x, dir.z)
	add_child(notch)

func _fell_tree(fall_dir: Vector3, cut_y: float) -> void:
	is_felled = true
	var parent: Node = get_parent()
	DropScript.spawn_drop(parent, global_position + Vector3(0.0, cut_y + 0.3, 0.0), "wood", 4, fall_dir + Vector3.UP * 0.7)
	Debris.spawn_blocks(parent, global_position + Vector3(0.0, trunk_height * 0.85, 0.0), 6, 0.32, Color(0.18, 0.45, 0.16), fall_dir)

	var log_rb := RigidBody3D.new()
	log_rb.add_to_group("voxel_debris")
	log_rb.mass = 18.0
	log_rb.collision_layer = 4
	log_rb.collision_mask = 5
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = trunk_radius * 0.9
	cap.height = trunk_height - cut_y
	col.shape = cap
	log_rb.add_child(col)
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = trunk_radius * 0.72
	cyl.bottom_radius = trunk_radius * 0.95
	cyl.height = trunk_height - cut_y
	cyl.material = TexGen.get_material("wood")
	mi.mesh = cyl
	log_rb.add_child(mi)
	parent.add_child(log_rb)
	log_rb.global_position = global_position + Vector3(0.0, cut_y + (trunk_height - cut_y) * 0.5, 0.0)
	log_rb.apply_central_impulse(fall_dir * 48.0)
	log_rb.apply_torque_impulse(Vector3(fall_dir.z, 0.0, -fall_dir.x) * 38.0)
	queue_free()
