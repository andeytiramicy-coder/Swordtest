class_name HandLeverPhysics
extends RefCounted

const GUARD_TARGET := Vector3(0.04, 1.18, 0.78)
const BLOCK_TARGET := Vector3(0.06, 1.14, 0.56)

static func compute_target_from_uv(uv: Vector2, thrust_p: float) -> Vector3:
	var sx: float = clampf(uv.x, -1.1, 1.1)
	var sy: float = clampf(uv.y, -1.35, 1.05)
	var up_r: float = clampf(-sy / 1.35, 0.0, 1.0)
	var down_r: float = clampf(sy / 1.05, 0.0, 1.0)
	var side_r: float = absf(sx)
	var arc_z: float = cos(side_r * 0.72) * cos((up_r - down_r) * 0.65)
	var base_x: float = sx * 0.62 * (1.0 - up_r * 0.45)
	var base_y: float = 1.16 + up_r * 0.64 - down_r * 0.46
	var base_z: float = 0.34 + arc_z * 0.48 + thrust_p - up_r * 0.14 - side_r * 0.14
	var pos := Vector3(clampf(base_x, -0.64, 0.64), clampf(base_y, 0.62, 1.82), clampf(base_z, 0.24, 0.96))
	var sh_pivot := Vector3(0.0, 1.28, 0.04)
	var d: Vector3 = pos - sh_pivot
	return sh_pivot + d.normalized() * 0.90 if d.length() > 0.90 else pos

static func compute_pommel_goal(lead_pos: Vector3, lead_vel: Vector3, blocking: bool) -> Vector3:
	if blocking:
		return lead_pos + Vector3(-0.24, -0.22, -0.14)
	var whip_pull: float = clampf(lead_vel.length() / 4.5, 0.0, 1.0)
	var side_shift: float = clampf(-lead_pos.x * 0.48, -0.28, 0.28)
	var vert_shift: float = clampf((1.18 - lead_pos.y) * 0.42, -0.26, 0.24)
	var z_pull: float = lerpf(0.28, 0.36, whip_pull)
	var pommel := Vector3(lead_pos.x * 0.45 + side_shift, lead_pos.y - 0.14 + vert_shift, maxf(lead_pos.z - z_pull, 0.14))
	var to_lead: Vector3 = lead_pos - pommel
	if to_lead.length() < 0.22:
		pommel = lead_pos - (to_lead.normalized() if to_lead.length() > 0.001 else Vector3.FORWARD) * 0.26
	elif to_lead.length() > 0.36:
		pommel = lead_pos - to_lead.normalized() * 0.36
	return pommel

static func apply_lever_to_sword(sword: RigidBody3D, wielder: CharacterBody3D, data: SwordData, lead_loc: Vector3, pommel_loc: Vector3, lead_vel: Vector3, cur_roll: float, blocking: bool, delta: float) -> float:
	var lever_loc: Vector3 = lead_loc - pommel_loc
	var blade_dir_loc: Vector3 = lever_loc.normalized() if lever_loc.length() > 0.001 else Vector3.FORWARD
	var wb: Basis = wielder.global_transform.basis
	var blade_dir_w: Vector3 = (wb * blade_dir_loc).normalized()
	var target_yaw: float = atan2(blade_dir_w.x, blade_dir_w.z)
	var yaw_diff: float = wrapf(target_yaw - sword.global_rotation.y, -PI, PI)
	var torque_y: float = (yaw_diff * data.torque_power * 1.25) - (sword.angular_velocity.y * data.angular_damping * 1.1)
	sword.apply_torque(Vector3(0.0, clampf(torque_y, -data.max_torque * 1.4, data.max_torque * 1.4), 0.0))

	var target_pitch: float = clampf(-asin(clampf(blade_dir_loc.y, -0.96, 0.96)), deg_to_rad(-82.0), deg_to_rad(64.0))
	sword.rotation.x = lerp_angle(sword.rotation.x, target_pitch, 18.0 * delta)

	var target_roll: float = deg_to_rad(66.0) if blocking else cur_roll
	if not blocking and lead_vel.length() > 0.45:
		var raw_ang: float = atan2(lead_vel.y, -lead_vel.x)
		var aligned: float = wrapf(raw_ang + PI * 0.5, 0.0, PI) - PI * 0.5
		if absf(aligned - cur_roll) > PI * 0.5:
			aligned = clampf(aligned + (PI if cur_roll > aligned else -PI), -PI * 0.5, PI * 0.5)
		target_roll = lerp_angle(cur_roll, aligned, clampf((lead_vel.length() - 0.45) / 2.2, 0.0, 1.0))
	sword.rotation.z = lerp_angle(cur_roll, target_roll, 16.0 * delta)
	return sword.rotation.z
