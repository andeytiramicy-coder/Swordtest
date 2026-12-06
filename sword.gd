class_name PhysicsSword
extends RigidBody3D

const SheatheHelper = preload("res://sword_sheathe_helper.gd")

@export var wielder: CharacterBody3D
@export var data: SwordData

enum SheatheState { DRAWN, SHEATHING, SHEATHED, DRAWING }
var sheathe_state: SheatheState = SheatheState.DRAWN
var sheathe_progress: float = 0.0
var target_world_pos: Vector3 = Vector3.ZERO
var use_direct_force: bool = false
var is_stick_held: bool = true
var force_holster: bool = false
var is_sheathed: bool = false
var is_dropped: bool = false
var force_drag_delta: Vector2 = Vector2.ZERO
var drag_peak_speed: float = 0.0
var thrust_trigger_id: int = 0
var strike_trigger_id: int = 0
var is_stuck: bool = false
var stuck_body: Node3D = null
var stuck_pull_progress: float = 0.0
var stuck_tension: float = 0.0

var grip_module: SwordGrip
var combat_module: SwordCombat
var vfx_module: SwordVFX
var trail_module: SwordTrail

var _hand_offset := Vector3(-0.18, 1.12, 0.68)
var _sheathe_timer: float = 0.0
var _anim_start_transform: Transform3D
var _prev_tip_pos: Vector3 = Vector3.ZERO
var _blade_tip_speed: float = 0.0

func _ready() -> void:
	if not data: data = SwordData.new()
	add_to_group("swords")
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	freeze = true
	contact_monitor = true
	max_contacts_reported = 4
	collision_layer = 2; collision_mask = 3
	for child in get_children():
		if child is CollisionShape3D: child.position.z = 1.15
	if is_instance_valid(wielder):
		add_collision_exception_with(wielder)
		target_world_pos = wielder.global_position + Vector3(0.0, 1.0, 2.0)
		global_position = wielder.to_global(_hand_offset)
		global_rotation = wielder.global_rotation
		_prev_tip_pos = global_position + global_transform.basis.z * 1.4
	grip_module = SwordGrip.new(); grip_module.name = "GripModule"; add_child(grip_module); grip_module.setup(self, data)
	combat_module = SwordCombat.new(); combat_module.name = "CombatModule"; add_child(combat_module); combat_module.setup(self, data)
	vfx_module = SwordVFX.new(); vfx_module.name = "VFXModule"; add_child(vfx_module); vfx_module.setup(self)
	trail_module = SwordTrail.new(); trail_module.name = "TrailModule"; add_child(trail_module); trail_module.setup(self)

func drop_weapon(impulse: Vector3 = Vector3.ZERO) -> void:
	if is_dropped: return
	is_dropped = true; is_sheathed = true; is_stuck = false
	if is_instance_valid(grip_module): grip_module.set_physics_process(false)
	freeze = false; gravity_scale = 1.0; linear_damp = 0.2; angular_damp = 0.5
	collision_layer = 4; collision_mask = 1
	apply_central_impulse(impulse + Vector3(0.0, 3.0, 0.0))
	apply_torque_impulse(Vector3(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0), randf_range(-4.0, 4.0)))

func set_sword_sensitivity(value: float) -> void:
	if is_instance_valid(data): data.horizontal_sensitivity = value; data.vertical_sensitivity = value

func get_total_blade_speed() -> float:
	if is_stuck or is_sheathed or is_dropped: return 0.0
	var t_spd: float = grip_module.get_thrust_speed() if is_instance_valid(grip_module) else 0.0
	return _blade_tip_speed + t_spd

func apply_deflection(hit_world_pos: Vector3, recoil_speed: float) -> void:
	if not (is_stuck or is_sheathed or is_dropped) and is_instance_valid(grip_module):
		grip_module.apply_recoil(hit_world_pos, recoil_speed)

func stick_into(target_body: Node3D) -> void:
	if is_stuck or is_sheathed or is_dropped: return
	is_stuck = true; stuck_body = target_body; stuck_pull_progress = 0.0; stuck_tension = 0.0
	_blade_tip_speed = 0.0
	if is_instance_valid(grip_module): grip_module.on_stuck_started()

func free_from_stuck(pull_dir_sign: float = 1.0) -> void:
	if not is_stuck: return
	is_stuck = false; stuck_body = null; stuck_pull_progress = 0.0; stuck_tension = 0.0
	if is_instance_valid(grip_module): grip_module.on_stuck_released(pull_dir_sign)

func get_hand_local_offset() -> Vector3: return _hand_offset
func set_hand_local_offset(local_pos: Vector3) -> void: _hand_offset = local_pos

func _physics_process(delta: float) -> void:
	if is_dropped: return
	if not is_instance_valid(wielder): drop_weapon(); return
	if is_stuck and not is_instance_valid(stuck_body): free_from_stuck()
	var tip_now: Vector3 = global_position + global_transform.basis.z * 1.4
	_blade_tip_speed = tip_now.distance_to(_prev_tip_pos) / maxf(delta, 0.005)
	_prev_tip_pos = tip_now
	if is_stuck: return

	var want_drawn: bool = is_stick_held and not force_holster
	if want_drawn:
		_sheathe_timer = data.sheathe_delay
		if sheathe_state == SheatheState.SHEATHED or sheathe_state == SheatheState.SHEATHING: _begin_draw_anim()
	elif sheathe_state == SheatheState.DRAWN:
		if force_holster:
			_begin_sheathe_anim()
		else:
			_sheathe_timer -= delta
			if _sheathe_timer <= 0.0: _begin_sheathe_anim()

	match sheathe_state:
		SheatheState.DRAWN:
			is_sheathed = false; sheathe_progress = 0.0
			freeze = true
		SheatheState.SHEATHING:
			is_sheathed = true; sheathe_progress = move_toward(sheathe_progress, 1.0, delta / maxf(data.sheathe_anim_duration, 0.05))
			global_transform = SheatheHelper.compute_arc_transform(wielder, _anim_start_transform, _hand_offset, sheathe_progress, true)
			if sheathe_progress >= 1.0: sheathe_state = SheatheState.SHEATHED
		SheatheState.SHEATHED:
			is_sheathed = true; sheathe_progress = 1.0
			global_transform = SheatheHelper.get_back_transform(wielder)
		SheatheState.DRAWING:
			is_sheathed = true; sheathe_progress = move_toward(sheathe_progress, 0.0, delta / maxf(data.draw_anim_duration, 0.05))
			global_transform = SheatheHelper.compute_arc_transform(wielder, _anim_start_transform, _hand_offset, sheathe_progress, false)
			if sheathe_progress <= 0.0: _finish_draw()

func _begin_sheathe_anim() -> void:
	sheathe_state = SheatheState.SHEATHING; is_sheathed = true; _anim_start_transform = global_transform
	freeze = true; collision_layer = 0; collision_mask = 0

func _begin_draw_anim() -> void:
	sheathe_state = SheatheState.DRAWING; is_sheathed = true; _anim_start_transform = global_transform
	_hand_offset = Vector3(-0.18, 1.12, 0.68)

func _finish_draw() -> void:
	sheathe_state = SheatheState.DRAWN; is_sheathed = false; sheathe_progress = 0.0
	_hand_offset = Vector3(-0.18, 1.12, 0.68)
	global_position = wielder.to_global(_hand_offset); global_rotation = wielder.global_rotation
	freeze = true; collision_layer = 2; collision_mask = 3
	if is_instance_valid(grip_module): grip_module.reset_balance()
