class_name SwordStanceHelper
extends RefCounted

const GUARD_YAW_DEG: float = -24.0
const GUARD_PITCH_DEG: float = -26.0
const MAX_SIDE_DEG: float = 86.0
const MAX_OVERHEAD_DEG: float = 105.0
const GUARD_HAND_POS := Vector3(-0.42, 1.18, 0.76)

static func is_blocking(wielder: Node) -> bool:
	if not is_instance_valid(wielder): return false
	var bm = wielder.get("block_module")
	return is_instance_valid(bm) and bool(bm.get("is_blocking"))

static func get_block_pose() -> Dictionary:
	return {"yaw": deg_to_rad(28.0), "pitch": deg_to_rad(-48.0), "roll": deg_to_rad(22.0), "hand": Vector3(-0.08, 1.18, 0.64)}

static func compute_max_safe_pitch(sword: RigidBody3D, data: SwordData) -> float:
	var floor_y: float = 0.0
	var space_state := sword.get_world_3d().direct_space_state
	if space_state:
		var query := PhysicsRayQueryParameters3D.create(sword.global_position + Vector3(0.0, 0.4, 0.0), sword.global_position - Vector3(0.0, 3.0, 0.0), 1)
		query.exclude = [sword.get_rid(), sword.wielder.get_rid()]
		var hit: Dictionary = space_state.intersect_ray(query)
		if not hit.is_empty(): floor_y = hit["position"].y
	var clear: float = minf(data.floor_clearance, 0.08)
	return asin(clampf(maxf((sword.global_position.y - floor_y) - clear, 0.04) / maxf(data.blade_length, 0.5), 0.0, 1.0))

static func uv_to_angles(uv: Vector2, max_drop: float) -> Vector2:
	var max_yaw: float = deg_to_rad(MAX_SIDE_DEG)
	var max_up: float = deg_to_rad(MAX_OVERHEAD_DEG)
	var yaw: float = clampf(-uv.x * max_yaw, -max_yaw, max_yaw)
	var pitch: float = clampf(uv.y * max_drop, -max_up, max_drop) if uv.y >= 0.0 else clampf(uv.y * max_up, -max_up, max_drop)
	return Vector2(yaw, pitch)

static func compute_arc_endpoints(cur_angles: Vector2, max_drop: float) -> Vector2:
	var max_yaw: float = deg_to_rad(MAX_SIDE_DEG)
	var max_up: float = deg_to_rad(MAX_OVERHEAD_DEG)
	if cur_angles.length() < 0.22:
		return Vector2(max_yaw * 0.90, deg_to_rad(14.0))
	var dir_from_center: Vector2 = cur_angles.normalized()
	var end_yaw: float = clampf(-dir_from_center.x * max_yaw * 0.94, -max_yaw, max_yaw)
	var raw_pitch: float = -dir_from_center.y * (max_drop if dir_from_center.y < 0.0 else max_up * 0.72)
	return Vector2(end_yaw, clampf(raw_pitch, -max_up, max_drop))

static func compute_arc_hand_pos(angles: Vector2, swing_speed: float, is_slashing: bool, thrust_timer: float, data: SwordData) -> Vector3:
	var yaw: float = angles.x
	var pitch: float = clampf(angles.y, -1.35, 1.05)
	var thrust_p: float = minf(data.thrust_reach, 0.26) * sin((thrust_timer / maxf(data.thrust_duration, 0.05)) * PI) if thrust_timer > 0.0 else 0.0
	var reach: float = clampf((0.84 if is_slashing else 0.75) + thrust_p + clampf(swing_speed / 14.0, 0.0, 0.06), 0.68, 0.90)

	var horiz_r: float = cos(pitch * 0.78)
	var arc_pivot := Vector3(-0.12, 1.22, 0.12)
	var dir := Vector3(sin(yaw) * horiz_r, -sin(pitch * 0.85), cos(yaw) * horiz_r).normalized()
	var pos: Vector3 = arc_pivot + dir * reach
	var flat_from_body := Vector2(pos.x, pos.z)
	if flat_from_body.length() < 0.62:
		flat_from_body = (flat_from_body.normalized() if flat_from_body.length() > 0.001 else Vector2(0.0, 1.0)) * 0.62
		pos.x = flat_from_body.x
		pos.z = flat_from_body.y
	pos.y = clampf(pos.y, 0.56, 1.78)
	return pos

static func compute_trajectory_basis(angles: Vector2, hand_pos: Vector3, hand_vel: Vector3, cur_basis: Basis, is_slashing: bool, is_thrust: bool, blocking: bool, delta: float) -> Basis:
	if blocking:
		var bp: Dictionary = get_block_pose()
		var b_tgt := Basis.from_euler(Vector3(bp["pitch"], bp["yaw"], bp["roll"]), EULER_ORDER_YXZ)
		return cur_basis.slerp(b_tgt, 18.0 * delta).orthonormalized()

	var base_euler := Vector3(angles.y, angles.x, 0.0)
	var radial_dir: Vector3 = Basis.from_euler(base_euler, EULER_ORDER_YXZ).z.normalized()
	var speed: float = hand_vel.length()

	if is_thrust or speed < 0.35:
		var idle_edge := Vector3(-sin(angles.x) * 0.45, 1.0, 0.0).normalized()
		var y_idle: Vector3 = (idle_edge - radial_dir * idle_edge.dot(radial_dir)).normalized()
		var x_idle: Vector3 = y_idle.cross(radial_dir).normalized()
		var idle_basis := Basis(x_idle, y_idle, radial_dir).orthonormalized()
		return cur_basis.slerp(idle_basis, (24.0 if is_thrust else 12.0) * delta).orthonormalized()

	var tangent: Vector3 = hand_vel / speed
	var blend_w: float = clampf((speed - 0.35) / 3.2, 0.0, 1.0)
	var tip_lead: float = (0.58 if is_slashing else -0.24) * blend_w
	var z_axis: Vector3 = (radial_dir + tangent * tip_lead).normalized()

	var edge_proj: Vector3 = tangent - z_axis * tangent.dot(z_axis)
	var y_axis: Vector3 = edge_proj.normalized() if edge_proj.length() > 0.01 else Vector3.UP
	var x_axis: Vector3 = y_axis.cross(z_axis).normalized()
	var target_basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	return cur_basis.slerp(target_basis, (26.0 if is_slashing else 16.0) * delta).orthonormalized()
