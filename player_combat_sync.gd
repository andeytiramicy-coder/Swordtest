class_name PlayerCombatSync
extends RefCounted

static func sync(player: CharacterBody3D, sword: RigidBody3D, input_mod: DualStickInput, cam: FollowCamera, engaged: bool, strike_spd: float) -> void:
	if is_instance_valid(sword) and not ("is_dropped" in sword and sword.is_dropped):
		sword.use_direct_force = true
		sword.is_stick_held = engaged
		sword.force_drag_delta = input_mod.consume_right_drag()
		sword.drag_peak_speed = input_mod.peak_drag_speed
		sword.thrust_trigger_id = input_mod.thrust_trigger_id
		sword.strike_trigger_id = input_mod.strike_trigger_id
		var fwd: Vector3 = player.global_transform.basis.z
		sword.target_world_pos = player.global_position + Vector3(fwd.x * 3.0, 0.88, fwd.z * 3.0)

	if is_instance_valid(cam):
		if not cam.is_first_person:
			cam.sword_focus = 0.0
		elif is_instance_valid(sword) and sword.linear_velocity.length() > strike_spd:
			cam.sword_focus = 1.0
		else:
			cam.sword_focus = 0.6 if engaged else 0.0
