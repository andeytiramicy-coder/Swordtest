class_name SwordJointDrive
extends RefCounted

static func drive(sword: RigidBody3D, wielder: CharacterBody3D, target_local_pos: Vector3, target_local_basis: Basis, is_striking: bool) -> void:
	if not is_instance_valid(sword) or not is_instance_valid(wielder) or sword.freeze:
		return

	if sword.center_of_mass_mode != RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM:
		sword.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
		sword.center_of_mass = Vector3(0.0, 0.0, 0.22)

	var target_world_pos: Vector3 = wielder.to_global(target_local_pos)
	var pos_err: Vector3 = target_world_pos - sword.global_position
	if pos_err.length() > 1.65:
		sword.global_position = target_world_pos
		sword.linear_velocity = wielder.velocity
	else:
		var pos_gain: float = 24.0 if is_striking else 16.0
		var desired_vel: Vector3 = (pos_err * pos_gain).limit_length(15.0)
		var rel_vel: Vector3 = sword.linear_velocity - wielder.velocity
		var force: Vector3 = (desired_vel - rel_vel) * (32.0 if is_striking else 24.0)
		sword.apply_central_force(force.limit_length(320.0))

	var target_world_basis: Basis = (wielder.global_transform.basis * target_local_basis).orthonormalized()
	var current_basis: Basis = sword.global_transform.basis.orthonormalized()
	var q_target: Quaternion = target_world_basis.get_rotation_quaternion()
	var q_curr: Quaternion = current_basis.get_rotation_quaternion()
	var rot_diff: Quaternion = (q_target * q_curr.inverse()).normalized()
	if rot_diff.w < 0.0:
		rot_diff = -rot_diff

	var angle: float = 2.0 * acos(clampf(rot_diff.w, -1.0, 1.0))
	var rot_err := Vector3.ZERO
	if angle > 0.001:
		var s: float = sqrt(maxf(1.0 - rot_diff.w * rot_diff.w, 0.0001))
		rot_err = Vector3(rot_diff.x / s, rot_diff.y / s, rot_diff.z / s) * angle

	var ang_gain: float = 22.0 if is_striking else 14.0
	var desired_omega: Vector3 = (rot_err * ang_gain).limit_length(16.0)
	var torque: Vector3 = (desired_omega - sword.angular_velocity) * (20.0 if is_striking else 14.0)
	sword.apply_torque(torque.limit_length(220.0))
