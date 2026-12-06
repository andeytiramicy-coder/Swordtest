class_name SwordCombat
extends Node

var sword: RigidBody3D
var data: SwordData
var _hit_cooldowns: Dictionary = {}

func setup(target_sword: RigidBody3D, sword_data: SwordData) -> void:
	sword = target_sword
	data = sword_data
	if is_instance_valid(sword):
		sword.contact_monitor = true
		sword.max_contacts_reported = 6
		if not sword.body_entered.is_connected(_on_body_entered):
			sword.body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	for id in _hit_cooldowns.keys():
		_hit_cooldowns[id] -= delta
		if _hit_cooldowns[id] <= 0.0:
			_hit_cooldowns.erase(id)
	if not is_instance_valid(sword) or sword.is_sheathed or sword.is_dropped or sword.is_stuck:
		return
	var speed: float = sword.get_total_blade_speed()
	if speed >= data.min_hit_speed:
		_sweep_blade(speed)

func _sweep_blade(speed: float) -> void:
	var space := sword.get_world_3d().direct_space_state
	if not space:
		return
	var hilt: Vector3 = sword.global_position + sword.global_transform.basis.z * 0.25
	var tip: Vector3 = sword.global_position + sword.global_transform.basis.z * (data.blade_length * 0.95)
	var query := PhysicsRayQueryParameters3D.create(hilt, tip, 3)
	query.exclude = [sword.get_rid()]
	if is_instance_valid(sword.wielder):
		query.exclude.append(sword.wielder.get_rid())
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		return
	var collider: Object = hit.get("collider")
	var hit_pos: Vector3 = hit.get("position", tip)
	if is_instance_valid(collider) and collider is Node:
		_process_hit(collider as Node, hit_pos, speed)

func _on_body_entered(body: Node) -> void:
	if not is_instance_valid(sword) or sword.is_sheathed or sword.is_dropped or sword.is_stuck:
		return
	var speed: float = sword.get_total_blade_speed()
	var tip_pos: Vector3 = sword.global_position + sword.global_transform.basis.z * 1.25
	_process_hit(body, tip_pos, speed)

func _process_hit(body: Node, hit_pos: Vector3, speed: float) -> void:
	if not is_instance_valid(body) or body == sword.wielder:
		return
	var id: int = body.get_instance_id()
	if _hit_cooldowns.has(id):
		return

	var slash_dir: Vector3 = (hit_pos - sword.global_position).normalized()
	if slash_dir.length() < 0.05:
		slash_dir = sword.global_transform.basis.z

	if body.is_in_group("swords") and body != sword:
		_hit_cooldowns[id] = 0.24
		sword.apply_deflection(hit_pos, data.parry_recoil_speed)
		if body.has_method("apply_deflection"):
			body.apply_deflection(hit_pos, data.parry_recoil_speed)
		if is_instance_valid(sword.vfx_module):
			sword.vfx_module.play_hit_effect(hit_pos, true)
		return

	if body is RigidBody3D and body.is_in_group("voxel_debris"):
		body.apply_central_impulse((slash_dir + Vector3.UP * 0.45) * maxf(speed, 4.0) * body.mass)
		return

	if speed < data.min_hit_speed:
		return

	if body.has_method("take_chop_hit"):
		_hit_cooldowns[id] = 0.18
		body.take_chop_hit(hit_pos, slash_dir, clampf(speed * 3.8, 18.0, 55.0))
		if is_instance_valid(sword.vfx_module):
			sword.vfx_module.play_hit_effect(hit_pos, false)
		return

	if body.has_method("take_hit") or body.has_method("take_damage"):
		_hit_cooldowns[id] = 0.24
		var dmg: int = mini(int(speed * data.damage_mult), data.max_damage)
		var kb: Vector3 = (body.global_position - sword.global_position).normalized()
		kb.y = 0.25
		var impulse: Vector3 = kb.normalized() * minf(speed * 1.6, data.max_knockback)
		if body.has_method("take_hit"):
			body.take_hit(dmg, impulse, hit_pos, slash_dir, sword)
		else:
			body.take_damage(dmg, impulse, hit_pos, slash_dir)
		if is_instance_valid(sword.vfx_module):
			sword.vfx_module.play_hit_effect(hit_pos, false)
		return

	if body is StaticBody3D:
		_hit_cooldowns[id] = 0.20
		if body.has_meta("voxel_cell"):
			var terrains: Array[Node] = get_tree().get_nodes_in_group("diggable_terrain")
			if not terrains.is_empty() and terrains[0].has_method("dig_at"):
				var block_center: Vector3 = body.global_position
				terrains[0].dig_at(block_center, slash_dir, clampf(speed / 7.5, 0.6, 1.8))
			if is_instance_valid(sword.vfx_module):
				sword.vfx_module.play_hit_effect(hit_pos, false)
		else:
			sword.apply_deflection(hit_pos, data.stone_recoil_speed)
			if is_instance_valid(sword.vfx_module):
				sword.vfx_module.play_hit_effect(hit_pos, true)
