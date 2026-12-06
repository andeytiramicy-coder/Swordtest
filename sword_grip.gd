class_name SwordGrip
extends Node

var sword: RigidBody3D
var data: SwordData
var _windup_uv := Vector2(-0.32, -0.28)
var _cur_angles := Vector2(deg_to_rad(-24.0), deg_to_rad(-26.0))
var _ang_vel := Vector2.ZERO
var _arc_start := Vector2.ZERO
var _arc_end := Vector2.ZERO
var _slash_t: float = 0.0
var _slash_dur: float = 0.28
var _is_slashing: bool = false
var _local_basis: Basis = Basis.IDENTITY
var _hand_pos: Vector3 = SwordStanceHelper.GUARD_HAND_POS
var _hand_vel: Vector3 = Vector3.ZERO
var _recoil_cooldown: float = 0.0
var _last_thrust_id: int = 0
var _thrust_timer: float = 0.0
var _last_strike_id: int = 0
var _stuck_world_yaw: float = 0.0
var _stuck_pitch: float = 0.0

func setup(target_sword: RigidBody3D, sword_data: SwordData) -> void:
	sword = target_sword; data = sword_data; reset_balance()

func reset_balance() -> void:
	_windup_uv = Vector2(-0.32, -0.28)
	_cur_angles = Vector2(deg_to_rad(SwordStanceHelper.GUARD_YAW_DEG), deg_to_rad(SwordStanceHelper.GUARD_PITCH_DEG))
	_ang_vel = Vector2.ZERO; _is_slashing = false; _slash_t = 0.0
	_local_basis = Basis.from_euler(Vector3(_cur_angles.y, _cur_angles.x, 0.0), EULER_ORDER_YXZ)
	_hand_pos = SwordStanceHelper.GUARD_HAND_POS; _hand_vel = Vector3.ZERO
	_recoil_cooldown = 0.0; _thrust_timer = 0.0

func get_vertical_ang_speed() -> float: return absf(_ang_vel.y)
func get_thrust_speed() -> float: return data.thrust_hit_speed if _thrust_timer > 0.0 else 0.0

func apply_recoil(hit_world_pos: Vector3, recoil_speed: float) -> void:
	if _recoil_cooldown > 0.0 or not is_instance_valid(sword) or not is_instance_valid(sword.wielder): return
	_recoil_cooldown = 0.14; _thrust_timer = 0.0; _is_slashing = false
	var local_hit: Vector3 = sword.wielder.global_transform.basis.inverse() * (hit_world_pos - sword.global_position)
	var bounce: float = 1.0 if local_hit.x >= 0.0 else -1.0
	_ang_vel = Vector2(bounce * recoil_speed * 0.85, -2.5)
	_windup_uv.x = clampf(_windup_uv.x + bounce * 0.35, -1.0, 1.0)

func on_stuck_started() -> void:
	_stuck_world_yaw = sword.global_rotation.y; _stuck_pitch = sword.rotation.x
	_ang_vel = Vector2.ZERO; _hand_vel = Vector3.ZERO; _thrust_timer = 0.0; _is_slashing = false

func on_stuck_released(pull_dir_sign: float) -> void:
	_ang_vel = Vector2(-pull_dir_sign * 5.0, -2.0); _is_slashing = false
	_windup_uv.x = clampf(_windup_uv.x - pull_dir_sign * 0.35, -1.0, 1.0)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(sword) or not is_instance_valid(sword.wielder) or sword.is_sheathed: return
	if _recoil_cooldown > 0.0: _recoil_cooldown -= delta
	var wielder: CharacterBody3D = sword.wielder
	if sword.is_stuck:
		_hand_pos = SwordStuckHelper.step(sword, wielder, data, _hand_pos, _stuck_world_yaw, _stuck_pitch, delta)
		return

	var in_balance: bool = sword.is_stick_held
	var blocking: bool = SwordStanceHelper.is_blocking(wielder)
	var max_drop: float = minf(deg_to_rad(maxf(data.max_drop_angle_deg, 58.0)), SwordStanceHelper.compute_max_safe_pitch(sword, data))
	var prev_angles: Vector2 = _cur_angles

	if sword.use_direct_force and (in_balance or blocking):
		var drag: Vector2 = sword.force_drag_delta
		sword.force_drag_delta = Vector2.ZERO
		if blocking:
			_thrust_timer = 0.0; _is_slashing = false
			var bp: Dictionary = SwordStanceHelper.get_block_pose()
			_cur_angles = _cur_angles.lerp(Vector2(bp["yaw"], bp["pitch"]), 16.0 * delta)
		else:
			if sword.strike_trigger_id != _last_strike_id:
				_last_strike_id = sword.strike_trigger_id; _thrust_timer = 0.0
				_is_slashing = true; _slash_t = 0.0
				_arc_start = _cur_angles
				_arc_end = SwordStanceHelper.compute_arc_endpoints(_cur_angles, max_drop)
			elif sword.thrust_trigger_id != _last_thrust_id:
				_last_thrust_id = sword.thrust_trigger_id; _thrust_timer = data.thrust_duration; _is_slashing = false
				_windup_uv = _windup_uv.lerp(Vector2.ZERO, 0.7)
			if _thrust_timer > 0.0: _thrust_timer -= delta

			if _is_slashing:
				_slash_t += delta / _slash_dur
				if drag.length() > 1.0:
					var sens: float = minf(data.horizontal_sensitivity, 0.0068) * 1.1
					_arc_end.x = clampf(_arc_end.x - drag.x * sens * 1.3, -deg_to_rad(SwordStanceHelper.MAX_SIDE_DEG), deg_to_rad(SwordStanceHelper.MAX_SIDE_DEG))
					_arc_end.y = clampf(_arc_end.y + drag.y * sens * 1.3, -deg_to_rad(SwordStanceHelper.MAX_OVERHEAD_DEG), max_drop)
				var t_ease: float = smoothstep(0.0, 1.0, clampf(_slash_t, 0.0, 1.0))
				_cur_angles = _arc_start.lerp(_arc_end, t_ease)
				if _slash_t >= 1.0:
					_is_slashing = false
					_windup_uv = Vector2(-_cur_angles.x / deg_to_rad(SwordStanceHelper.MAX_SIDE_DEG), _cur_angles.y / maxf(max_drop, 0.2))
			else:
				if drag.length() > 1.0:
					_thrust_timer = 0.0
					var sens: float = minf(data.horizontal_sensitivity, 0.0068) * 1.15
					_windup_uv = (_windup_uv + drag * sens).limit_length(1.0)
				elif not in_balance:
					_windup_uv = _windup_uv.lerp(Vector2(-0.32, -0.28), data.guard_return_speed * delta)
				var target_ang: Vector2 = SwordStanceHelper.uv_to_angles(_windup_uv, max_drop)
				_ang_vel += (((target_ang - _cur_angles) * 48.0) - (_ang_vel * 11.0)) * delta
				_cur_angles += _ang_vel * delta
	else:
		_is_slashing = false
		_cur_angles = _cur_angles.lerp(Vector2(deg_to_rad(SwordStanceHelper.GUARD_YAW_DEG), deg_to_rad(SwordStanceHelper.GUARD_PITCH_DEG)), 10.0 * delta)

	_ang_vel = (_cur_angles - prev_angles) / maxf(delta, 0.005)
	var swing_spd: float = _ang_vel.length()
	var desired_hand: Vector3 = Vector3(-0.08, 1.18, 0.64) if blocking else SwordStanceHelper.compute_arc_hand_pos(_cur_angles, swing_spd, _is_slashing, _thrust_timer, data)
	var prev_hand: Vector3 = _hand_pos
	_hand_pos = _hand_pos.lerp(desired_hand, 26.0 * delta)
	_hand_vel = (_hand_pos - prev_hand) / maxf(delta, 0.005)
	sword.set_hand_local_offset(_hand_pos)

	_local_basis = SwordStanceHelper.compute_trajectory_basis(_cur_angles, _hand_pos, _hand_vel, _local_basis, _is_slashing, _thrust_timer > 0.0, blocking, delta)
	var wb: Basis = wielder.global_transform.basis.orthonormalized()
	sword.global_transform = Transform3D((wb * _local_basis).orthonormalized(), wielder.to_global(_hand_pos))

	if is_instance_valid(sword.vfx_module) and sword.vfx_module.has_method("set_magic_flow"):
		sword.vfx_module.set_magic_flow(clampf(_hand_vel.length() / 4.5, 0.0, 1.0), _is_slashing or _thrust_timer > 0.0)
