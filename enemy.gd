extends CharacterBody3D

const AiStatesScript = preload("res://enemy_ai_states.gd")

@export var speed: float = 5.5
@export var hp: int = 100
@export var player: CharacterBody3D
@export var sword: RigidBody3D

var current_state: int = 0
var state_timer: float = 0.0
var slash_side: float = 1.0
var knockback_vel: Vector3 = Vector3.ZERO
var facing_dir: Vector3 = Vector3.FORWARD
var body_ang_vel: float = 0.0
var _is_dead: bool = false

func _ready() -> void:
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	if _is_dead or not is_instance_valid(player): return
	if not is_on_floor(): velocity.y -= 25.0 * delta

	var to_player: Vector3 = player.global_position - global_position
	to_player.y = 0.0
	var dist: float = to_player.length()
	var dir: Vector3 = to_player.normalized() if dist > 0.01 else Vector3.FORWARD
	var right: Vector3 = dir.cross(Vector3.UP).normalized()
	facing_dir = dir

	var prev_yaw: float = rotation.y
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), 10.0 * delta)
	body_ang_vel = wrapf(rotation.y - prev_yaw, -PI, PI) / maxf(delta, 0.001)
	state_timer -= delta

	var has_sword: bool = is_instance_valid(sword) and not ("is_dropped" in sword and sword.is_dropped)
	if not has_sword:
		velocity.x = -dir.x * (speed * 0.75); velocity.z = -dir.z * (speed * 0.75)
	else:
		AiStatesScript.step(self, dir, right, dist, delta)

	velocity.x += knockback_vel.x; velocity.z += knockback_vel.z
	knockback_vel = knockback_vel.move_toward(Vector3.ZERO, 30.0 * delta)
	velocity.y = clampf(velocity.y, -30.0, 2.0)
	move_and_slide()

func take_hit(dmg: int, impulse: Vector3, hit_pos := Vector3.ZERO, hit_dir := Vector3.ZERO, _attacker_sword: Node = null) -> void:
	if _is_dead: return
	hp -= dmg; knockback_vel = impulse
	var is_fatal: bool = hp <= 0
	var rig := get_node_or_null("FighterRig")
	if rig and rig.has_method("apply_hit_impact") and rig.apply_hit_impact(dmg, impulse, hit_pos, hit_dir, is_fatal) == "head":
		hp = 0; is_fatal = true
	if is_fatal and not _is_dead:
		_is_dead = true; collision_layer = 0; collision_mask = 0
		if rig and rig.has_method("shatter_body"): rig.shatter_body(impulse)
		get_tree().create_timer(4.6).timeout.connect(func() -> void: if is_instance_valid(self): queue_free())
