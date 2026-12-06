class_name WildAnimal
extends CharacterBody3D

const DropScript = preload("res://resource_item.gd")

@export var animal_type: String = "deer"
var hp: int = 45
var is_dead: bool = false
var _move_dir := Vector3.FORWARD
var _state_timer: float = 0.0
var _walk_phase: float = 0.0
var _body_pivot: Node3D
var _legs: Array[Node3D] = []

func _ready() -> void:
	add_to_group("wild_animals")
	collision_layer = 2
	collision_mask = 9
	floor_max_angle = deg_to_rad(56.0)
	floor_snap_length = 0.45

	var col := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	sh.radius = 0.35 if animal_type == "deer" else 0.32
	sh.height = 0.95
	col.shape = sh
	col.position.y = 0.55
	add_child(col)

	_build_mesh()
	_pick_new_wander()

func _build_mesh() -> void:
	_body_pivot = Node3D.new()
	add_child(_body_pivot)
	var is_deer: bool = animal_type == "deer"
	var fur := StandardMaterial3D.new()
	fur.albedo_color = Color(0.58, 0.38, 0.20) if is_deer else Color(0.28, 0.22, 0.19)
	fur.roughness = 0.85

	var torso := _box(Vector3(0.42, 0.42, 0.85) if is_deer else Vector3(0.46, 0.44, 0.72), Vector3(0.0, 0.62 if is_deer else 0.44, 0.0), fur)
	_body_pivot.add_child(torso)

	var head_pos := Vector3(0.0, 0.96, 0.46) if is_deer else Vector3(0.0, 0.50, 0.44)
	_body_pivot.add_child(_box(Vector3(0.24, 0.24, 0.32), head_pos, fur))

	if is_deer:
		var horn_mat := StandardMaterial3D.new()
		horn_mat.albedo_color = Color(0.84, 0.78, 0.64)
		for sx in [-0.08, 0.08]:
			_body_pivot.add_child(_box(Vector3(0.04, 0.28, 0.04), head_pos + Vector3(sx, 0.22, -0.04), horn_mat))

	var leg_h: float = 0.48 if is_deer else 0.30
	for lx in [-0.14, 0.14]:
		for lz in [-0.28, 0.26]:
			var leg := Node3D.new()
			leg.position = Vector3(lx, leg_h, lz)
			leg.add_child(_box(Vector3(0.09, leg_h, 0.09), Vector3(0.0, -leg_h * 0.5, 0.0), fur))
			_body_pivot.add_child(leg)
			_legs.append(leg)

func _box(sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new(); b.size = sz; b.material = mat
	mi.mesh = b; mi.position = pos
	return mi

func _pick_new_wander() -> void:
	_state_timer = randf_range(1.6, 4.2)
	if randf() < 0.35:
		_move_dir = Vector3.ZERO
	else:
		var ang: float = randf_range(0.0, TAU)
		_move_dir = Vector3(sin(ang), 0.0, cos(ang))

func _physics_process(delta: float) -> void:
	if is_dead: return
	if not is_on_floor(): velocity.y -= 18.0 * delta

	var flee_dir := Vector3.ZERO
	for p in get_tree().get_nodes_in_group("players"):
		if is_instance_valid(p):
			var d: Vector3 = global_position - p.global_position
			d.y = 0.0
			if d.length() < 4.5 and d.length() > 0.05:
				flee_dir = d.normalized()
				break

	var spd: float = 0.0
	if flee_dir != Vector3.ZERO:
		_move_dir = flee_dir
		spd = 5.4
	else:
		_state_timer -= delta
		if _state_timer <= 0.0: _pick_new_wander()
		spd = 2.1 if _move_dir.length() > 0.1 else 0.0

	velocity.x = lerpf(velocity.x, _move_dir.x * spd, 8.0 * delta)
	velocity.z = lerpf(velocity.z, _move_dir.z * spd, 8.0 * delta)
	if spd > 0.2:
		rotation.y = lerp_angle(rotation.y, atan2(_move_dir.x, _move_dir.z), 8.0 * delta)
		_walk_phase += spd * 3.2 * delta
	for i in range(_legs.size()):
		var side: float = 1.0 if (i == 0 or i == 3) else -1.0
		_legs[i].rotation.x = sin(_walk_phase) * 0.55 * side if spd > 0.2 else 0.0
	move_and_slide()

func take_hit(dmg: int, impulse: Vector3, hit_pos := Vector3.ZERO, hit_dir := Vector3.ZERO, _sw: Node = null) -> void:
	if is_dead: return
	hp -= dmg
	velocity += impulse * 0.6
	if hp <= 0:
		is_dead = true
		DropScript.spawn_drop(get_parent(), global_position + Vector3(0.0, 0.4, 0.0), "wood", 2, hit_dir + Vector3.UP)
		queue_free()
