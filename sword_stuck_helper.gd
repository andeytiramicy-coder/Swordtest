class_name SwordStuckHelper
extends RefCounted

static func step(sword: RigidBody3D, wielder: CharacterBody3D, data: SwordData, hand_pos: Vector3, stuck_yaw: float, stuck_pitch: float, delta: float) -> Vector3:
	var drag: Vector2 = sword.force_drag_delta
	sword.force_drag_delta = Vector2.ZERO
	var move_away: float = 0.0
	if is_instance_valid(sword.stuck_body):
		var to_tree: Vector3 = (sword.stuck_body.global_position - wielder.global_position).normalized()
		move_away = maxf(-wielder.velocity.dot(to_tree), 0.0) * delta * 38.0
	var effort: float = drag.length() + move_away
	if effort > 0.1:
		sword.stuck_pull_progress += effort / maxf(data.stuck_pull_resistance, 10.0)
		sword.stuck_tension = clampf(effort / 18.0, 0.2, 1.0)
	else:
		sword.stuck_tension = move_toward(sword.stuck_tension, 0.0, 4.0 * delta)
		sword.stuck_pull_progress = maxf(sword.stuck_pull_progress - 0.12 * delta, 0.0)
	var shake: float = sin(float(Time.get_ticks_msec()) * 0.055) * 0.04 * sword.stuck_tension
	sword.global_rotation.y = stuck_yaw + shake
	sword.angular_velocity = Vector3.ZERO
	sword.rotation.x = stuck_pitch
	sword.rotation.z = shake * 2.5
	var next_hand: Vector3 = hand_pos.lerp(Vector3(clampf(drag.x * 0.015, -0.25, 0.25), 0.92 - clampf(drag.y * 0.01, -0.15, 0.15), 0.42), 14.0 * delta)
	sword.set_hand_local_offset(next_hand)
	if sword.stuck_pull_progress >= 1.0:
		sword.free_from_stuck(-signf(drag.x) if absf(drag.x) > 1.0 else 1.0)
	return next_hand
