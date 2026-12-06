class_name PlayerController
extends CharacterBody3D

const NatureHelper = preload("res://nature_spawner.gd")

@export var move_speed: float = 6.2
@export var turn_speed: float = 11.0
@export var camera_rig: FollowCamera

var view_camera: FollowCamera:
	get: return camera_rig
	set(v): camera_rig = v

var _sword: PhysicsSword
var sword: PhysicsSword:
	get: return _sword
	set(v):
		_sword = v
		if is_instance_valid(weapon_switcher) and is_instance_valid(_sword):
			weapon_switcher.setup(self, _sword)

var input_module: DualStickInput
var hotkeys: ActionHotkeys
var health_module: HealthComponent
var resources: PlayerResources
var abilities: MovementAbilities
var block_module: BlockParry
var weapon_switcher: WeaponSwitcher
var rig: FighterRig

var facing_dir: Vector3 = Vector3.FORWARD
var body_ang_vel: float = 0.0
var is_dead: bool = false
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 18.0)

func _ready() -> void:
	add_to_group("players")
	collision_layer = 2; collision_mask = 9
	floor_max_angle = deg_to_rad(56.0)
	floor_snap_length = 0.45
	_shrink_body_capsule()
	call_deferred("_init_world_nature")

	input_module = DualStickInput.new(); input_module.name = "DualStickInput"; add_child(input_module)
	hotkeys = ActionHotkeys.new(); hotkeys.name = "ActionHotkeys"; add_child(hotkeys)
	health_module = HealthComponent.new(); health_module.name = "HealthComponent"; add_child(health_module)
	resources = PlayerResources.new(); resources.name = "PlayerResources"; add_child(resources)
	abilities = MovementAbilities.new(); abilities.name = "MovementAbilities"; add_child(abilities)
	block_module = BlockParry.new(); block_module.name = "BlockParry"; add_child(block_module)
	weapon_switcher = WeaponSwitcher.new(); weapon_switcher.name = "WeaponSwitcher"; add_child(weapon_switcher)

	rig = get_node_or_null("FighterRig")
	if not is_instance_valid(rig):
		rig = FighterRig.new(); rig.name = "FighterRig"; add_child(rig)

	abilities.setup(self); block_module.setup(self)
	if is_instance_valid(_sword): weapon_switcher.setup(self, _sword)

	health_module.died.connect(func() -> void: _die(health_module.knockback_vel))
	input_module.jump_pressed.connect(abilities.try_jump)
	input_module.dash_pressed.connect(func() -> void: abilities.trigger_roll(facing_dir))
	input_module.bash_dash_pressed.connect(func() -> void: abilities.trigger_roll(facing_dir))
	hotkeys.jump_pressed.connect(abilities.try_jump)
	hotkeys.roll_pressed.connect(func() -> void: abilities.trigger_roll(facing_dir))

func _shrink_body_capsule() -> void:
	for child in get_children():
		if child is CollisionShape3D and child.shape is CapsuleShape3D:
			var cap := child.shape as CapsuleShape3D
			cap.radius = 0.28
			cap.height = 1.68
			child.position.y = 0.84

func _init_world_nature() -> void:
	NatureHelper.ensure_world(self)
	_keep_above_ground()

func take_hit(dmg: int, impulse: Vector3, hit_pos := Vector3.ZERO, hit_dir := Vector3.ZERO, attacker_sword: Node = null) -> void:
	take_damage(dmg, impulse, hit_pos, hit_dir, attacker_sword)

func take_damage(amount: int, impulse: Vector3 = Vector3.ZERO, hit_pos: Vector3 = Vector3.ZERO, hit_dir: Vector3 = Vector3.ZERO, attacker_sword: Node = null) -> void:
	if is_dead or abilities.is_invulnerable(): return
	var blk_res: String = block_module.evaluate_incoming_hit(amount, hit_dir, attacker_sword)
	if blk_res == "parry": return
	var final_dmg: int = maxi(1, int(amount * 0.25)) if blk_res == "block" else amount
	health_module.apply_hit(final_dmg, impulse * (0.45 if blk_res == "block" else 1.0))
	if is_instance_valid(rig):
		rig.apply_hit_impact(final_dmg, impulse, hit_pos if hit_pos != Vector3.ZERO else global_position + Vector3.UP, hit_dir, health_module.current_hp <= 0)

func _die(impulse: Vector3) -> void:
	if is_dead: return
	is_dead = true
	if is_instance_valid(_sword): _sword.drop_weapon(impulse * 0.4)
	if is_instance_valid(rig): rig.shatter_body(impulse)
	set_physics_process(false); visible = false

func _physics_process(delta: float) -> void:
	if is_dead: return
	_keep_above_ground()
	if not is_on_floor(): velocity.y -= _gravity * delta
	var move_in: Vector2 = input_module.get_move_vector()
	var engaged: bool = input_module.is_combat_engaged()
	var has_cam: bool = is_instance_valid(camera_rig)
	var is_fp: bool = has_cam and camera_rig.is_first_person
	var cam_fwd: Vector3 = camera_rig.get_view_forward() if has_cam else Vector3.FORWARD
	var cam_right: Vector3 = camera_rig.get_view_right() if has_cam else Vector3.RIGHT
	var wish_dir: Vector3 = (cam_right * move_in.x + cam_fwd * (-move_in.y)).normalized() if move_in.length() > 0.01 else Vector3.ZERO

	if has_cam: facing_dir = cam_fwd
	elif wish_dir.length() > 0.01 and not engaged: facing_dir = wish_dir

	if abilities.is_active():
		var rv: Vector3 = abilities.get_roll_velocity()
		velocity.x = rv.x; velocity.z = rv.z
	else:
		var spd_mult: float = 0.55 if block_module.is_blocking else (1.35 if hotkeys.is_sprint_held() else (0.78 if engaged else 1.0))
		velocity.x = lerpf(velocity.x, wish_dir.x * move_speed * spd_mult, 14.0 * delta) + health_module.knockback_vel.x
		velocity.z = lerpf(velocity.z, wish_dir.z * move_speed * spd_mult, 14.0 * delta) + health_module.knockback_vel.z

	var prev_yaw: float = rotation.y
	rotation.y = atan2(facing_dir.x, facing_dir.z) if is_fp else lerp_angle(rotation.y, atan2(facing_dir.x, facing_dir.z), 18.0 * delta)
	body_ang_vel = wrapf(rotation.y - prev_yaw, -PI, PI) / maxf(delta, 0.005)
	move_and_slide()
	PlayerCombatSync.sync(self, _sword, input_module, camera_rig, engaged, 13.5)

func _keep_above_ground() -> void:
	var space := get_world_3d().direct_space_state
	if not space: return
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 2.5, 0.0), global_position - Vector3(0.0, 0.25, 0.0), 1)
	q.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty():
		var ground_y: float = hit["position"].y
		if global_position.y < ground_y + 0.02:
			global_position.y = ground_y + 0.04
			if velocity.y < 0.0: velocity.y = 0.0
