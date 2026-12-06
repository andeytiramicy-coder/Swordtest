class_name NpcNavigator
extends RefCounted

const NUM_RAYS: int = 16
const LOOK_AHEAD: float = 0.95

var _last_dir := Vector3.FORWARD
var _stuck_time: float = 0.0
var _escape_dir := Vector3.ZERO
var _escape_timer: float = 0.0

func get_move_direction(npc: CharacterBody3D, home_pos: Vector3, final_target: Vector3, delta: float) -> Dictionary:
	var nav_step: Dictionary = _resolve_doorway_waypoint(npc, home_pos, final_target)
	var waypoint: Vector3 = nav_step["point"]
	var in_doorway: bool = nav_step["in_doorway"]

	var to_wp: Vector3 = waypoint - npc.global_position
	to_wp.y = 0.0
	var dist: float = to_wp.length()
	if dist < 0.05:
		return {"dir": Vector3.ZERO, "dist": 0.0, "at_final": nav_step["is_final"], "stuck": false}

	if _escape_timer > 0.0 and not in_doorway:
		_escape_timer -= delta
		return {"dir": _escape_dir, "dist": dist, "at_final": false, "stuck": false}

	var wish_dir: Vector3 = to_wp / dist
	var steer_dir: Vector3 = wish_dir if in_doorway else _compute_context_steer(npc, wish_dir)

	if npc.get_real_velocity().length() < 0.25:
		_stuck_time += delta
		if _stuck_time > 1.1:
			_stuck_time = 0.0
			_escape_timer = 0.85
			var side_sign: float = 1.0 if (randi() % 2 == 0) else -1.0
			_escape_dir = Vector3(-wish_dir.z * side_sign, 0.0, wish_dir.x * side_sign).normalized()
			return {"dir": _escape_dir, "dist": dist, "at_final": false, "stuck": true}
	else:
		_stuck_time = maxf(0.0, _stuck_time - delta * 2.0)

	_last_dir = steer_dir
	return {"dir": steer_dir, "dist": dist, "at_final": nav_step["is_final"], "stuck": false}

func _resolve_doorway_waypoint(npc: Node3D, home_pos: Vector3, final_target: Vector3) -> Dictionary:
	if home_pos == Vector3.ZERO:
		return {"point": final_target, "in_doorway": false, "is_final": true}

	var hx: float = home_pos.x
	var hz: float = home_pos.z
	var door_align := Vector3(hx, home_pos.y, hz - 0.5)
	var door_out := Vector3(hx, home_pos.y, hz - 2.8)

	var npc_inside: bool = absf(npc.global_position.x - hx) < 1.85 and absf(npc.global_position.z - hz) < 1.85
	var tgt_inside: bool = absf(final_target.x - hx) < 1.85 and absf(final_target.z - hz) < 1.85

	if npc_inside and not tgt_inside:
		if absf(npc.global_position.x - hx) > 0.28 and npc.global_position.z > hz - 1.2:
			return {"point": door_align, "in_doorway": true, "is_final": false}
		return {"point": door_out, "in_doorway": true, "is_final": false}

	if not npc_inside and tgt_inside:
		if npc.global_position.z < hz - 2.3 and absf(npc.global_position.x - hx) > 0.35:
			return {"point": door_out, "in_doorway": false, "is_final": false}
		if npc.global_position.z <= hz - 1.1:
			return {"point": door_align, "in_doorway": true, "is_final": false}

	return {"point": final_target, "in_doorway": false, "is_final": true}

func _compute_context_steer(npc: CharacterBody3D, wish_dir: Vector3) -> Vector3:
	var space := npc.get_world_3d().direct_space_state
	if not space:
		return wish_dir

	var best_dir: Vector3 = wish_dir
	var best_score: float = -999.0
	var excl: Array[RID] = [npc.get_rid()]
	var p_low: Vector3 = npc.global_position + Vector3(0.0, 0.45, 0.0)
	var p_high: Vector3 = npc.global_position + Vector3(0.0, 1.15, 0.0)

	for i in range(NUM_RAYS):
		var ang: float = (TAU / float(NUM_RAYS)) * float(i)
		var dir := Vector3(sin(ang), 0.0, cos(ang))
		var interest: float = dir.dot(wish_dir) + dir.dot(_last_dir) * 0.25
		var danger: float = _probe_danger(space, p_low, p_high, dir, excl)
		var score: float = interest - danger
		if score > best_score:
			best_score = score
			best_dir = dir
	return best_dir.normalized()

func _probe_danger(space: PhysicsDirectSpaceState3D, p_low: Vector3, p_high: Vector3, dir: Vector3, excl: Array[RID]) -> float:
	var max_d: float = 0.0
	for orig in [p_low, p_high]:
		var q := PhysicsRayQueryParameters3D.create(orig, orig + dir * LOOK_AHEAD, 1)
		q.exclude = excl
		var hit: Dictionary = space.intersect_ray(q)
		if not hit.is_empty():
			var dist: float = orig.distance_to(hit["position"])
			var pen: float = clampf((LOOK_AHEAD - dist) / LOOK_AHEAD, 0.0, 1.0) * 2.2
			if pen > max_d:
				max_d = pen
	return max_d
