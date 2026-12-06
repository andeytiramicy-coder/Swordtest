class_name MovementAbilities
extends Node

var body: CharacterBody3D
var rig: Node3D

var _roll_timer: float = 0.0
var _roll_cooldown: float = 0.0
var _roll_dir: Vector3 = Vector3.FORWARD
var _hit_targets: Array[Node3D] = []

func setup(owner_body: CharacterBody3D) -> void:
	body = owner_body
	rig = body.get_node_or_null("FighterRig")

func _physics_process(delta: float) -> void:
	if _roll_cooldown > 0.0:
		_roll_cooldown -= delta
	if _roll_timer > 0.0:
		_roll_timer -= delta
		_apply_roll_impact()
		if _roll_timer <= 0.0 and is_instance_valid(rig):
			rig.rotation.x = 0.0
			rig.rotation.z = 0.0

func try_jump() -> void:
	if is_instance_valid(body) and body.is_on_floor() and _roll_timer <= 0.0:
		body.velocity.y = 8.6

func trigger_roll(dir: Vector3) -> void:
	if _roll_cooldown > 0.0 or not is_instance_valid(body):
		return
	_hit_targets.clear()
	_roll_dir = dir.normalized() if dir.length() > 0.1 else body.global_transform.basis.z
	_roll_timer = 0.30
	_roll_cooldown = 0.65

func is_active() -> bool:
	return _roll_timer > 0.0

func is_invulnerable() -> bool:
	return _roll_timer > 0.0

func get_roll_velocity() -> Vector3:
	if is_instance_valid(rig):
		rig.rotation.x += 21.0 * get_physics_process_delta_time()
	return _roll_dir * 19.5

func _apply_roll_impact() -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		if not (node is Node3D) or node in _hit_targets:
			continue
		var diff: Vector3 = node.global_position - body.global_position
		diff.y = 0.0
		if diff.length() <= 1.65 and node.has_method("take_hit"):
			_hit_targets.append(node)
			node.take_hit(18, (_roll_dir + Vector3.UP * 0.2).normalized() * 16.0, node.global_position + Vector3.UP, _roll_dir)
