class_name LegIkHelper
extends RefCounted

const THIGH_LEN: float = 0.38
const SHIN_LEN: float = 0.38

static func update_legs(rig: Node3D, owner_body: CharacterBody3D, foot_act: float, walk_cycle: float, _delta: float) -> float:
	if not is_instance_valid(rig) or not is_instance_valid(owner_body):
		return 0.0
	if not is_instance_valid(rig.left_leg) or not is_instance_valid(rig.right_leg):
		return 0.0

	var bb: Basis = owner_body.global_transform.basis.orthonormalized()
	var base_pos: Vector3 = owner_body.global_position
	var stride_z: float = 0.0
	var lift_l: float = 0.0
	var lift_r: float = 0.0

	if foot_act > 0.45:
		var amp: float = clampf(foot_act / 7.5, 0.25, 1.0)
		stride_z = sin(walk_cycle) * 0.30 * amp
		lift_l = maxf(0.0, cos(walk_cycle)) * 0.14 * amp
		lift_r = maxf(0.0, -cos(walk_cycle)) * 0.14 * amp
	else:
		stride_z = 0.06

	var l_scan: Vector3 = base_pos - bb.x * 0.17 + bb.z * stride_z
	var r_scan: Vector3 = base_pos + bb.x * 0.17 - bb.z * stride_z

	var l_ground_y: float = _ray_floor_y(owner_body, l_scan, base_pos.y)
	var r_ground_y: float = _ray_floor_y(owner_body, r_scan, base_pos.y)

	var min_foot_y: float = minf(l_ground_y, r_ground_y)
	var max_foot_y: float = maxf(l_ground_y, r_ground_y)
	var hip_world_y: float = maxf(min_foot_y + 0.72, max_foot_y + 0.54)

	var l_hip := Vector3(base_pos.x, hip_world_y, base_pos.z) - bb.x * 0.17
	var r_hip := Vector3(base_pos.x, hip_world_y, base_pos.z) + bb.x * 0.17

	var l_foot := Vector3(l_scan.x, clampf(l_ground_y + 0.04 + lift_l, hip_world_y - 0.74, hip_world_y - 0.38), l_scan.z)
	var r_foot := Vector3(r_scan.x, clampf(r_ground_y + 0.04 + lift_r, hip_world_y - 0.74, hip_world_y - 0.38), r_scan.z)

	var knee_pole_l: Vector3 = l_hip + bb.z * 0.90 - bb.x * 0.06 - Vector3.UP * 0.12
	var knee_pole_r: Vector3 = r_hip + bb.z * 0.90 + bb.x * 0.06 - Vector3.UP * 0.12

	_solve_leg_ik(l_hip, l_foot, knee_pole_l, bb.z, rig.left_leg, rig.l_shin)
	_solve_leg_ik(r_hip, r_foot, knee_pole_r, bb.z, rig.right_leg, rig.r_shin)

	return hip_world_y - (base_pos.y + 0.76)

static func _solve_leg_ik(hip: Vector3, foot: Vector3, pole: Vector3, fwd_ref: Vector3, thigh: Node3D, shin: Node3D) -> void:
	var to_f: Vector3 = foot - hip
	var dist: float = clampf(to_f.length(), 0.36, (THIGH_LEN + SHIN_LEN) * 0.98)
	var dir: Vector3 = to_f.normalized() if to_f.length() > 0.001 else Vector3.DOWN
	var safe_foot: Vector3 = hip + dir * dist
	var bend: float = acos(clampf((THIGH_LEN * THIGH_LEN + dist * dist - SHIN_LEN * SHIN_LEN) / (2.0 * THIGH_LEN * dist), -0.99, 0.99))
	var axis: Vector3 = dir.cross((pole - hip).normalized())
	axis = axis.normalized() if axis.length() >= 0.001 else Vector3.RIGHT
	var knee: Vector3 = hip + dir.rotated(axis, bend) * THIGH_LEN
	var safe_up: Vector3 = fwd_ref if absf(dir.dot(fwd_ref)) < 0.98 else Vector3.UP
	thigh.global_position = hip
	if hip.distance_to(knee) > 0.001:
		thigh.look_at(knee, safe_up, true)
	shin.global_position = knee
	if knee.distance_to(safe_foot) > 0.001:
		shin.look_at(safe_foot, safe_up, true)

static func _ray_floor_y(body: CharacterBody3D, xz_pos: Vector3, fallback_y: float) -> float:
	var space := body.get_world_3d().direct_space_state
	if not space:
		return fallback_y
	var from := Vector3(xz_pos.x, fallback_y + 1.2, xz_pos.z)
	var to := Vector3(xz_pos.x, fallback_y - 1.2, xz_pos.z)
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	q.exclude = [body.get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return fallback_y
	return clampf(hit["position"].y, fallback_y - 0.65, fallback_y + 0.85)
