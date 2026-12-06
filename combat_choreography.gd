class_name CombatChoreography
extends RefCounted

const R_SH_BASE := Vector3(-0.35, 0.52, 0.02)
const L_SH_BASE := Vector3(0.35, 0.52, 0.02)

static func apply(rig: Node3D, owner_body: CharacterBody3D, sword: RigidBody3D, move_spd: float, turn_spd: float, walk_cycle: float, cw: float, flinch_p: float, flinch_r: float, head_flinch: Vector3, delta: float) -> void:
	var hand_loc: Vector3 = sword.get_hand_local_offset() if sword.has_method("get_hand_local_offset") else Vector3(-0.18, 1.12, 0.68)
	var sword_fwd_loc: Vector3 = owner_body.global_transform.basis.inverse() * sword.global_transform.basis.z
	var blade_yaw: float = atan2(sword_fwd_loc.x, sword_fwd_loc.z)
	var side_norm: float = clampf(hand_loc.x / 0.58, -1.0, 1.0) * cw
	var lift_r: float = clampf((hand_loc.y - 1.12) / 0.55, 0.0, 1.0) * cw
	var drop_r: float = clampf((1.05 - hand_loc.y) / 0.38, 0.0, 1.0) * cw
	var lunge_r: float = clampf((hand_loc.z - 0.64) / 0.28, 0.0, 1.0) * cw

	# Плавная работа плеч на удлинение удара и красивый замах
	var r_fwd: float = clampf(lunge_r * 0.14 + maxf(-side_norm, 0.0) * 0.08 - maxf(side_norm, 0.0) * 0.08, -0.09, 0.16)
	var l_fwd: float = clampf(-side_norm * 0.08, -0.08, 0.08)
	var r_up: float = clampf(lift_r * 0.10 - drop_r * 0.03, -0.04, 0.11)
	var l_up: float = clampf(lift_r * 0.05, 0.0, 0.06)
	rig.right_shoulder_node.position = rig.right_shoulder_node.position.lerp(R_SH_BASE + Vector3(0.0, r_up, r_fwd), 16.0 * delta)
	rig.left_shoulder_node.position = rig.left_shoulder_node.position.lerp(L_SH_BASE + Vector3(0.0, l_up, l_fwd), 16.0 * delta)

	# Зрелищный разворот груди за клинком без «пьяного» крена корпуса
	var torso_yaw: float = clampf(blade_yaw * 0.58 + side_norm * 0.28, -1.05, 1.05) * cw
	var torso_roll: float = clampf(-side_norm * 0.08, -0.10, 0.10) + flinch_r
	var torso_pitch: float = clampf(move_spd * 0.025, 0.0, 0.14) - lift_r * 0.18 + lunge_r * 0.20 + drop_r * 0.12 + flinch_p
	rig.upper_body.rotation.y = lerpf(rig.upper_body.rotation.y, torso_yaw, 14.0 * delta)
	rig.upper_body.rotation.z = lerpf(rig.upper_body.rotation.z, torso_roll, 14.0 * delta)
	rig.upper_body.rotation.x = lerpf(rig.upper_body.rotation.x, torso_pitch, 14.0 * delta)

	# Устойчивый центр тяжести без увода таза вбок
	var walk_bob: float = absf(cos(walk_cycle)) * 0.045 if (move_spd + turn_spd * 0.85) > 0.45 else 0.0
	var attack_dip: float = (lunge_r * 0.04 + drop_r * 0.04) * cw
	rig.upper_body.position.x = lerpf(rig.upper_body.position.x, 0.0, 14.0 * delta)
	rig.upper_body.position.y = lerpf(rig.upper_body.position.y, 0.76 + walk_bob - attack_dip, 14.0 * delta)
	rig.upper_body.position.z = lerpf(rig.upper_body.position.z, lunge_r * 0.07 * cw, 14.0 * delta)

	# Уверенный взгляд на цель с компенсацией разворота плеч
	var dism = rig.get("dismember")
	if not (is_instance_valid(dism) and dism.head_severed) and "facing_dir" in owner_body and owner_body.facing_dir.length() > 0.05:
		var look_yaw: float = atan2(owner_body.facing_dir.x, owner_body.facing_dir.z)
		var world_rel: float = clampf(wrapf(look_yaw - owner_body.rotation.y, -PI, PI), -0.95, 0.95)
		var counter_yaw: float = clampf(world_rel - rig.upper_body.rotation.y * 0.75, -1.0, 1.0)
		rig.head_node.rotation.y = lerp_angle(rig.head_node.rotation.y, counter_yaw + head_flinch.y, 20.0 * delta)
		rig.head_node.rotation.x = lerpf(rig.head_node.rotation.x, -rig.upper_body.rotation.x * 0.4 + head_flinch.x, 18.0 * delta)
		rig.head_node.rotation.z = lerpf(rig.head_node.rotation.z, -rig.upper_body.rotation.z * 0.5 + head_flinch.z, 18.0 * delta)
