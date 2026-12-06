class_name FollowCamera
extends Camera3D

@export var target: Node3D
@export var tp_distance: float = 3.8
@export var tp_height: float = 1.65
@export var fp_height: float = 1.72
@export var fp_forward: float = 0.34
@export var mouse_sens: float = 0.0024

var is_first_person: bool = false
var sword_focus: float = 0.0
var _yaw: float = 0.0
var _pitch: float = -0.14

func setup(player_node: Node3D) -> void:
	target = player_node
	current = true
	near = 0.08
	if is_instance_valid(target):
		_yaw = target.rotation.y
		_pitch = -0.14
		var fwd := Vector3(sin(_yaw), 0.0, cos(_yaw))
		global_position = target.global_position + Vector3(0.0, tp_height, 0.0) - fwd * tp_distance
		look_at(target.global_position + Vector3(0.0, 1.3, 0.0) + fwd * 4.0, Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V:
		toggle_view()
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if not get_tree().paused:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var is_aiming_sword: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not _is_empty_hands()
		var sens_mult: float = 0.25 if is_aiming_sword else 1.0
		_yaw -= event.relative.x * mouse_sens * sens_mult
		_pitch = clampf(_pitch - event.relative.y * mouse_sens * sens_mult, -1.15, 0.95)

func _is_empty_hands() -> bool:
	if not is_instance_valid(target): return true
	var sw = target.get("weapon_switcher")
	return is_instance_valid(sw) and sw.current_weapon == "hands"

func toggle_view() -> void:
	is_first_person = not is_first_person
	CameraViewHelper.sync_head_visibility(target, is_first_person)
	_pitch = -0.05 if is_first_person else -0.14
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	if not get_tree().paused and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	CameraViewHelper.sync_head_visibility(target, is_first_person)
	if is_first_person:
		CameraViewHelper.apply_first_person(self, target, _yaw, _pitch, fp_height, fp_forward, sword_focus, delta)
	else:
		CameraViewHelper.apply_third_person(self, target, _yaw, _pitch, tp_distance, tp_height, sword_focus, delta)

func get_view_forward() -> Vector3:
	return Vector3(sin(_yaw), 0.0, cos(_yaw)).normalized()

func get_view_right() -> Vector3:
	var f: Vector3 = get_view_forward()
	return Vector3(-f.z, 0.0, f.x).normalized()

func get_aim_ray() -> Dictionary:
	var vp: Viewport = get_viewport()
	var screen_pt: Vector2 = vp.get_visible_rect().size * 0.5
	return {"origin": project_ray_origin(screen_pt), "dir": project_ray_normal(screen_pt)}
