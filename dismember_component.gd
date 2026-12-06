class_name DismemberComponent
extends Node

var rig: FighterRig
var head_severed: bool = false
var right_arm_severed: bool = false
var left_arm_severed: bool = false
var is_dead: bool = false

func setup(target_rig: FighterRig) -> void:
	rig = target_rig

func process_hit(dmg: int, impulse: Vector3, hit_pos: Vector3, hit_dir: Vector3, is_fatal: bool) -> String:
	if is_dead or not is_instance_valid(rig) or not is_instance_valid(rig.owner_body):
		return ""

	var body: CharacterBody3D = rig.owner_body
	var eff_pos: Vector3 = hit_pos if hit_pos != Vector3.ZERO else body.global_position + Vector3(0.0, 1.1, 0.0)
	var local_hit: Vector3 = body.global_transform.basis.inverse() * (eff_pos - body.global_position)
	var launch: Vector3 = hit_dir * 7.5 + impulse * 0.4 + Vector3(0.0, 4.5, 0.0)

	if not head_severed and local_hit.y >= 1.45 and (dmg >= 38 or is_fatal):
		sever_limb("head", launch)
		if is_fatal:
			shatter_body(impulse)
		return "head"

	if not right_arm_severed and local_hit.x <= -0.32 and local_hit.y >= 0.75 and (dmg >= 36 or is_fatal):
		sever_limb("right_arm", launch)
		if is_fatal:
			shatter_body(impulse)
		return "right_arm"

	if not left_arm_severed and local_hit.x >= 0.32 and local_hit.y >= 0.75 and (dmg >= 36 or is_fatal):
		sever_limb("left_arm", launch)
		if is_fatal:
			shatter_body(impulse)
		return "left_arm"

	if is_fatal:
		shatter_body(impulse)
		return "torso"
	return ""

func sever_limb(part: String, impulse: Vector3) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = rig.main_color
	mat.roughness = 0.4

	if part == "head" and not head_severed:
		head_severed = true
		var tf: Transform3D = rig.head_node.global_transform
		rig.head_node.visible = false
		_spawn_chunk(tf, Vector3(0.42, 0.42, 0.42), mat, impulse + Vector3(0.0, 2.5, 0.0))
		_spawn_bleed(tf.origin - Vector3(0.0, 0.15, 0.0))
	elif part == "right_arm" and not right_arm_severed:
		right_arm_severed = true
		var tf: Transform3D = rig.r_fore.global_transform
		rig.r_upper.visible = false
		rig.r_fore.visible = false
		_spawn_chunk(tf, Vector3(0.22, 0.22, 0.65), mat, impulse)
		_spawn_bleed(rig.right_shoulder_node.global_position)
		if is_instance_valid(rig.target_sword) and rig.target_sword.has_method("drop_weapon"):
			rig.target_sword.drop_weapon(impulse * 0.5)
	elif part == "left_arm" and not left_arm_severed:
		left_arm_severed = true
		var tf: Transform3D = rig.l_fore.global_transform
		rig.l_upper.visible = false
		rig.l_fore.visible = false
		_spawn_chunk(tf, Vector3(0.22, 0.22, 0.65), mat, impulse)
		_spawn_bleed(rig.left_shoulder_node.global_position)

func shatter_body(impulse: Vector3) -> void:
	if is_dead:
		return
	is_dead = true
	var mat := StandardMaterial3D.new()
	mat.albedo_color = rig.main_color
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.14, 0.15, 0.18)

	sever_limb("head", impulse * 0.7 + Vector3(randf_range(-3.0, 3.0), 5.0, randf_range(-3.0, 3.0)))
	sever_limb("right_arm", impulse * 0.6 + Vector3(-3.0, 3.5, 0.0))
	sever_limb("left_arm", impulse * 0.6 + Vector3(3.0, 3.5, 0.0))
	if is_instance_valid(rig.target_sword) and rig.target_sword.has_method("drop_weapon"):
		rig.target_sword.drop_weapon(impulse * 0.4)

	var t_tf: Transform3D = rig.upper_body.global_transform
	t_tf.origin += Vector3(0.0, 0.4, 0.0)
	_spawn_chunk(t_tf, Vector3(0.74, 0.82, 0.44), mat, impulse * 0.65 + Vector3(0.0, 3.2, 0.0))
	_spawn_bleed(t_tf.origin)
	_spawn_chunk(rig.left_leg.global_transform, Vector3(0.24, 0.68, 0.26), dark, impulse * 0.4 + Vector3(-2.0, 2.5, 0.0))
	_spawn_chunk(rig.right_leg.global_transform, Vector3(0.24, 0.68, 0.26), dark, impulse * 0.4 + Vector3(2.0, 2.5, 0.0))
	rig.visible = false

func _spawn_chunk(tf: Transform3D, sz: Vector3, mat: Material, imp: Vector3) -> void:
	var root := get_tree().current_scene if get_tree().current_scene else get_tree().root
	var chunk := RigidBody3D.new()
	chunk.mass = 1.8
	chunk.collision_layer = 4
	chunk.collision_mask = 1
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = sz
	box.material = mat
	mi.mesh = box
	chunk.add_child(mi)
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = sz
	col.shape = sh
	chunk.add_child(col)
	root.add_child(chunk)
	chunk.global_transform = tf
	chunk.apply_central_impulse(imp)
	chunk.apply_torque_impulse(Vector3(randf_range(-6.0, 6.0), randf_range(-6.0, 6.0), randf_range(-6.0, 6.0)))
	get_tree().create_timer(4.5).timeout.connect(func() -> void: if is_instance_valid(chunk): chunk.queue_free())

func _spawn_bleed(pos: Vector3) -> void:
	var b := GPUParticles3D.new()
	b.amount = 26
	b.lifetime = 0.5
	b.one_shot = true
	b.explosiveness = 0.85
	b.emitting = true
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 55.0
	pm.initial_velocity_min = 2.5
	pm.initial_velocity_max = 6.0
	pm.gravity = Vector3(0.0, -16.0, 0.0)
	pm.scale_min = 0.07
	pm.scale_max = 0.15
	var m := QuadMesh.new()
	m.size = Vector2(0.14, 0.14)
	var dm := StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	dm.albedo_color = Color(0.82, 0.05, 0.07)
	m.material = dm
	b.process_material = pm
	b.draw_pass_1 = m
	get_tree().root.add_child(b)
	b.global_position = pos
	get_tree().create_timer(0.75).timeout.connect(func() -> void: if is_instance_valid(b): b.queue_free())
