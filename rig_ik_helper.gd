class_name RigIkHelper
extends RefCounted

static func get_grip_offsets(wielder: Node) -> Vector2:
	var sw = wielder.get("weapon_switcher") if is_instance_valid(wielder) else null
	var w_type: String = str(sw.current_weapon) if is_instance_valid(sw) else "sword"
	match w_type:
		"axe": return Vector2(0.18, 0.14)
		"spear": return Vector2(0.55, 0.50)
		"shield": return Vector2(0.06, -999.0)
		_: return Vector2(0.04, 0.01)

static func clamp_sword_to_anatomy(sword: RigidBody3D, rig: Node3D) -> void:
	if not is_instance_valid(sword) or not is_instance_valid(rig) or sword.is_sheathed or sword.is_dropped: return
	var dism = rig.get("dismember")
	var r_ok: bool = not (is_instance_valid(dism) and dism.right_arm_severed)
	var l_ok: bool = not (is_instance_valid(dism) and dism.left_arm_severed)
	var grip: Vector2 = get_grip_offsets(rig.owner_body)
	var max_reach: float = (rig.UPPER_LEN + rig.FORE_LEN) * 0.96
	var sb: Basis = sword.global_transform.basis
	var pos: Vector3 = sword.global_position
	for _i in range(2):
		if r_ok and is_instance_valid(rig.right_shoulder_node):
			var r_sh: Vector3 = rig.right_shoulder_node.global_position
			var d_r: Vector3 = (pos + sb.z * grip.x) - r_sh
			if d_r.length() > max_reach:
				pos -= d_r - d_r.normalized() * max_reach
		if l_ok and grip.y > -100.0 and is_instance_valid(rig.left_shoulder_node):
			var l_sh: Vector3 = rig.left_shoulder_node.global_position
			var d_l: Vector3 = (pos + sb.z * grip.y) - l_sh
			if d_l.length() > max_reach:
				pos -= d_l - d_l.normalized() * max_reach
	sword.global_position = pos

static func compute_walk_hand(sh: Vector3, bb: Basis, side_sign: float, swing: float) -> Vector3:
	var fwd: float = maxf(swing, 0.0)
	var back: float = maxf(-swing, 0.0)
	var inward: float = side_sign * (0.04 - fwd * 0.46)
	var lift: float = -0.86 + fwd * 0.24 + back * 0.08
	var reach_z: float = 0.05 + swing * 1.15
	return sh + bb.x * inward + bb.y * lift + bb.z * reach_z

static func update_arms(rig: Node3D, sheathe_prog: float, arm_swing: float) -> void:
	var dism = rig.get("dismember")
	var r_sev: bool = is_instance_valid(dism) and dism.right_arm_severed
	var l_sev: bool = is_instance_valid(dism) and dism.left_arm_severed
	var bb: Basis = rig.upper_body.global_transform.basis.orthonormalized()
	var sb: Basis = rig.target_sword.global_transform.basis
	var grip: Vector2 = get_grip_offsets(rig.owner_body)
	var h_loc: Vector3 = rig.target_sword.get_hand_local_offset() if rig.target_sword.has_method("get_hand_local_offset") else Vector3(0.0, 1.12, 0.62)
	var lift_r: float = clampf((h_loc.y - 1.05) / 0.55, 0.0, 1.0)
	var side_r: float = clampf(h_loc.x / 0.55, -1.0, 1.0)

	if not r_sev:
		var r_sh: Vector3 = rig.right_shoulder_node.global_position
		var idle_r: Vector3 = compute_walk_hand(r_sh, bb, -1.0, arm_swing)
		var hold_r: Vector3 = _push_out_of_torso(rig.upper_body, rig.target_sword.global_position + sb.z * grip.x - sb.x * 0.02, -1.0)
		var r_tgt: Vector3 = hold_r.lerp(idle_r, smoothstep(0.75, 0.95, sheathe_prog)) if sheathe_prog < 0.95 else idle_r
		var reach: float = sin(clampf(sheathe_prog, 0.0, 1.0) * PI) if sheathe_prog < 0.95 else 0.0
		var walk_pole_r: Vector3 = r_sh - bb.x * 0.16 - bb.z * 0.85 - bb.y * 0.35
		var combat_pole_r: Vector3 = r_sh - bb.x * (0.95 + maxf(-side_r, 0.0) * 0.3) - bb.z * 0.45 + bb.y * lerpf(-0.55, 0.72, maxf(reach, lift_r * 0.85))
		var r_pole: Vector3 = combat_pole_r.lerp(walk_pole_r, smoothstep(0.65, 0.95, sheathe_prog))
		solve_ik(r_sh, r_tgt, r_pole, rig.r_upper, rig.r_fore, rig.UPPER_LEN, rig.FORE_LEN)

	if not l_sev:
		var l_sh: Vector3 = rig.left_shoulder_node.global_position
		var idle_l: Vector3 = compute_walk_hand(l_sh, bb, 1.0, -arm_swing)
		var l_tgt: Vector3 = idle_l
		var l_blend: float = 1.0
		if grip.y > -100.0:
			var hold_l: Vector3 = _push_out_of_torso(rig.upper_body, rig.target_sword.global_position + sb.z * grip.y + sb.x * 0.02, 1.0)
			l_blend = smoothstep(0.0, 0.35, sheathe_prog)
			l_tgt = hold_l.lerp(idle_l, l_blend)
		var walk_pole_l: Vector3 = l_sh + bb.x * 0.16 - bb.z * 0.85 - bb.y * 0.35
		var combat_pole_l: Vector3 = l_sh + bb.x * (0.95 + maxf(side_r, 0.0) * 0.3) - bb.z * 0.45 + bb.y * lerpf(-0.55, 0.70, lift_r * 0.8)
		var l_pole: Vector3 = combat_pole_l.lerp(walk_pole_l, l_blend)
		solve_ik(l_sh, l_tgt, l_pole, rig.l_upper, rig.l_fore, rig.UPPER_LEN, rig.FORE_LEN)

static func _push_out_of_torso(ub: Node3D, world_hand: Vector3, side_sign: float) -> Vector3:
	var loc: Vector3 = ub.to_local(world_hand)
	if loc.y < 0.62:
		var flat := Vector2(loc.x, loc.z)
		if flat.length() < 0.32:
			flat = (flat.normalized() if flat.length() > 0.001 else Vector2(side_sign * 0.5, 0.86)) * 0.32
			loc.x = flat.x; loc.z = flat.y
	if loc.y >= 0.66 and loc.y <= 1.12 and loc.z < 0.20 and absf(loc.x) < 0.26:
		loc.z = 0.20
	return ub.to_global(loc)

static func solve_ik(sh: Vector3, hand: Vector3, pole: Vector3, u_node: Node3D, f_node: Node3D, u_len: float, f_len: float) -> void:
	var to_h: Vector3 = hand - sh
	var dist: float = clampf(to_h.length(), 0.22, (u_len + f_len) * 0.98)
	var dir: Vector3 = to_h.normalized() if to_h.length() > 0.001 else Vector3.DOWN
	var safe_hand: Vector3 = sh + dir * dist
	var bend: float = acos(clampf((u_len * u_len + dist * dist - f_len * f_len) / (2.0 * u_len * dist), -0.99, 0.99))
	var axis: Vector3 = dir.cross((pole - sh).normalized())
	axis = axis.normalized() if axis.length() >= 0.001 else Vector3.RIGHT
	var elbow: Vector3 = sh + dir.rotated(axis, bend) * u_len
	u_node.global_position = sh
	if sh.distance_to(elbow) > 0.001: u_node.look_at(elbow, Vector3.UP, true)
	f_node.global_position = elbow
	if elbow.distance_to(safe_hand) > 0.001: f_node.look_at(safe_hand, Vector3.UP, true)
