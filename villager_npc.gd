class_name VillagerNpc
extends CharacterBody3D

const SimScript = preload("res://npc_sim_data.gd")
const AutoScript = preload("res://npc_autonomy.gd")
const LegIk = preload("res://leg_ik_helper.gd")
const DialogueUI = preload("res://villager_dialogue_ui.gd")

var sim := SimScript.new()
var autonomy := AutoScript.new()
var rig: Node3D
var _label_3d: Label3D
var _walk_phase: float = 0.0
var _shirt_color := Color(0.28, 0.62, 0.34)
var _player_near: bool = false

func setup(seed_val: int, color: Color) -> void:
	_shirt_color = color
	sim.init_random(seed_val)

func _ready() -> void:
	add_to_group("villagers")
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(56.0)
	floor_snap_length = 0.45
	if sim.home_pos == Vector3.ZERO:
		sim.home_pos = global_position

	var col := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	sh.radius = 0.18; sh.height = 1.50
	col.shape = sh; col.position.y = 0.75
	add_child(col)

	_build_human_rig()
	_build_thought_bubble()

func _build_human_rig() -> void:
	rig = FighterRig.new()
	rig.name = "FighterRig"
	rig.set_process(false)
	add_child(rig)
	HumanMeshBuilder.build(rig, _shirt_color)

func _build_thought_bubble() -> void:
	_label_3d = Label3D.new()
	_label_3d.position = Vector3(0.0, 2.30, 0.0)
	_label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label_3d.font_size = 24
	_label_3d.outline_size = 6
	_label_3d.pixel_size = 0.0044
	add_child(_label_3d)
	_refresh_bubble()

func _input(event: InputEvent) -> void:
	if not _player_near: return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_T:
		var ui := DialogueUI.ensure(get_tree())
		if not ui.is_open():
			ui.open_for(self)
			get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	sim.step_needs(delta)

	var state: Dictionary = {"moving": false, "acting": false, "goal": "talk", "changed": false}
	if not _player_near:
		state = autonomy.step(self, sim, delta)
	else:
		velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)

	move_and_slide()
	if state["changed"]:
		_refresh_bubble()
	_update_player_proximity()
	_animate_body(state, delta)

func _update_player_proximity() -> void:
	var near_now: bool = false
	for p in get_tree().get_nodes_in_group("players"):
		if is_instance_valid(p) and global_position.distance_to(p.global_position) < 2.6:
			near_now = true
			var to_p := Vector3(p.global_position.x - global_position.x, 0.0, p.global_position.z - global_position.z)
			if to_p.length() > 0.1:
				rotation.y = lerp_angle(rotation.y, atan2(to_p.x, to_p.z), 6.0 * get_physics_process_delta_time())
			break
	if near_now != _player_near:
		_player_near = near_now
		_refresh_bubble()

func _animate_body(state: Dictionary, delta: float) -> void:
	if not is_instance_valid(rig): return
	var move_spd: float = Vector3(velocity.x, 0.0, velocity.z).length()
	_walk_phase += maxf(move_spd * 2.4, 2.0) * delta
	LegIk.update_legs(rig, self, move_spd, _walk_phase, delta)

	var bb: Basis = global_transform.basis.orthonormalized()
	var is_sleeping: bool = state["acting"] and state["goal"] == "sleep"
	var is_working: bool = state["acting"] and state["goal"] == "work"

	if is_instance_valid(rig.left_leg) and is_instance_valid(rig.right_leg) and is_instance_valid(rig.upper_body):
		var hip_mid: Vector3 = (rig.left_leg.global_position + rig.right_leg.global_position) * 0.5
		var bob: float = absf(cos(_walk_phase)) * 0.035 if move_spd > 0.3 else sin(_walk_phase) * 0.012
		rig.upper_body.global_position = Vector3(hip_mid.x, hip_mid.y + bob - (0.25 if is_sleeping else 0.0), hip_mid.z)
		rig.upper_body.rotation.x = 0.75 if is_sleeping else (0.18 if is_working else 0.0)

	var swing: float = sin(_walk_phase) * 0.32 if move_spd > 0.3 else (sin(_walk_phase * 2.5) * 0.45 if is_working else sin(_walk_phase) * 0.04)
	if is_instance_valid(rig.right_shoulder_node) and is_instance_valid(rig.r_upper):
		var r_sh: Vector3 = rig.right_shoulder_node.global_position
		var r_hand := RigIkHelper.compute_walk_hand(r_sh, bb, -1.0, swing)
		RigIkHelper.solve_ik(r_sh, r_hand, r_sh - bb.x * 0.16 - bb.z * 0.85 - bb.y * 0.35, rig.r_upper, rig.r_fore, 0.44, 0.46)
	if is_instance_valid(rig.left_shoulder_node) and is_instance_valid(rig.l_upper):
		var l_sh: Vector3 = rig.left_shoulder_node.global_position
		var l_hand := RigIkHelper.compute_walk_hand(l_sh, bb, 1.0, -swing)
		RigIkHelper.solve_ik(l_sh, l_hand, l_sh + bb.x * 0.16 - bb.z * 0.85 - bb.y * 0.35, rig.l_upper, rig.l_fore, 0.44, 0.46)

func _refresh_bubble() -> void:
	if not is_instance_valid(_label_3d): return
	_label_3d.modulate = sim.mood_color
	var tr_str: String = " • ".join(sim.traits)
	var talk_hint: String = "\n[T] Открыть досье и диалог" if _player_near else ""
	_label_3d.text = "%s • %s (%s)\n[%s]\n%s | %s\n🍖%d ⚡%d 💬%d 🎭%d 🧼%d\n«%s»%s" % [
		sim.npc_name, sim.job, sim.zodiac, tr_str,
		sim.mood, sim.moodlet,
		int(sim.hunger), int(sim.energy), int(sim.social), int(sim.fun), int(sim.hygiene),
		sim.current_thought, talk_hint
	]
