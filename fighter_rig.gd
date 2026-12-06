class_name FighterRig
extends Node3D

const LegIk = preload("res://leg_ik_helper.gd")

var owner_body: CharacterBody3D
var target_sword: RigidBody3D
var main_color: Color = Color(0.18, 0.48, 0.92)

var upper_body: Node3D
var head_node: Node3D
var left_leg: Node3D
var right_leg: Node3D
var l_shin: Node3D
var r_shin: Node3D
var left_shoulder_node: Node3D
var right_shoulder_node: Node3D
var back_mount: Node3D

var r_upper: Node3D
var r_fore: Node3D
var l_upper: Node3D
var l_fore: Node3D

var dismember: DismemberComponent
var _walk_cycle: float = 0.0
var _armor_mat: StandardMaterial3D
var _flash_timer: float = 0.0
var _flinch_pitch: float = 0.0
var _flinch_roll: float = 0.0
var _head_flinch: Vector3 = Vector3.ZERO
var _is_built: bool = false

const UPPER_LEN: float = 0.44
const FORE_LEN: float = 0.46

func setup(body: CharacterBody3D, sword: RigidBody3D, color: Variant = null) -> void:
	owner_body = body
	target_sword = sword
	if color is Color:
		main_color = color
	elif is_instance_valid(body) and body.has_meta("color") and body.get_meta("color") is Color:
		main_color = body.get_meta("color")
	if not _is_built:
		_is_built = true
		_armor_mat = HumanMeshBuilder.build(self, main_color)
		dismember = DismemberComponent.new()
		dismember.name = "DismemberComponent"
		add_child(dismember)
		dismember.setup(self)
	elif is_instance_valid(_armor_mat):
		_armor_mat.albedo_color = main_color

func apply_hit_impact(dmg: int, impulse: Vector3, hit_pos: Vector3, hit_dir: Vector3, is_fatal: bool) -> String:
	if not is_instance_valid(dismember) or dismember.is_dead or not is_instance_valid(owner_body):
		return ""
	_flash_timer = 0.14
	if is_instance_valid(_armor_mat):
		_armor_mat.albedo_color = Color(1.0, 0.18, 0.18)
	var dir: Vector3 = hit_dir if hit_dir.length() > 0.1 else impulse.normalized()
	var local_dir: Vector3 = owner_body.global_transform.basis.inverse() * dir
	_flinch_pitch = clampf(-local_dir.z * 0.45 - 0.15, -0.55, 0.55)
	_flinch_roll = clampf(-local_dir.x * 0.55, -0.6, 0.6)
	_head_flinch = Vector3(local_dir.z * 0.6, -local_dir.x * 0.7, -local_dir.x * 0.4)
	return dismember.process_hit(dmg, impulse, hit_pos, hit_dir, is_fatal)

func shatter_body(impulse: Vector3) -> void:
	if is_instance_valid(dismember):
		dismember.shatter_body(impulse)

func get_back_mount_transform() -> Transform3D:
	return back_mount.global_transform if is_instance_valid(back_mount) else global_transform

func _process(delta: float) -> void:
	if (is_instance_valid(dismember) and dismember.is_dead) or not is_instance_valid(owner_body) or not is_instance_valid(target_sword):
		return
	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0 and is_instance_valid(_armor_mat):
			_armor_mat.albedo_color = main_color

	_flinch_pitch = lerpf(_flinch_pitch, 0.0, 12.0 * delta)
	_flinch_roll = lerpf(_flinch_roll, 0.0, 12.0 * delta)
	_head_flinch = _head_flinch.lerp(Vector3.ZERO, 14.0 * delta)
	var sheathe_prog: float = target_sword.sheathe_progress if "sheathe_progress" in target_sword else 0.0
	var turn_spd: float = absf(owner_body.body_ang_vel) if "body_ang_vel" in owner_body else 0.0
	var move_spd: float = Vector3(owner_body.velocity.x, 0.0, owner_body.velocity.z).length()
	var foot_act: float = move_spd + turn_spd * 0.85
	var arm_swing: float = 0.0
	if foot_act > 0.45:
		_walk_cycle += foot_act * 2.1 * delta
		arm_swing = sin(_walk_cycle) * clampf(foot_act / 7.5, 0.25, 1.0) * 0.28

	LegIk.update_legs(self, owner_body, foot_act, _walk_cycle, delta)
	var cw: float = 1.0 - sheathe_prog
	CombatChoreography.apply(self, owner_body, target_sword, move_spd, turn_spd, _walk_cycle, cw, _flinch_pitch, _flinch_roll, _head_flinch, delta)
	if is_instance_valid(left_leg) and is_instance_valid(right_leg) and is_instance_valid(upper_body):
		var hip_mid: Vector3 = (left_leg.global_position + right_leg.global_position) * 0.5
		var walk_bob: float = absf(cos(_walk_cycle)) * 0.04 if foot_act > 0.45 else 0.0
		upper_body.global_position = Vector3(hip_mid.x, hip_mid.y + walk_bob, hip_mid.z)
	RigIkHelper.update_arms(self, sheathe_prog, arm_swing)

func _solve_ik(sh: Vector3, hand: Vector3, pole: Vector3, u_node: Node3D, f_node: Node3D) -> void:
	RigIkHelper.solve_ik(sh, hand, pole, u_node, f_node, UPPER_LEN, FORE_LEN)
