class_name DualStickInput
extends Node

const TouchHelper = preload("res://touch_stick_helper.gd")

signal jump_pressed
signal dash_pressed
signal bash_dash_pressed

var move_dir: Vector2 = Vector2.ZERO
var aim_dir: Vector2 = Vector2(0.0, 1.0)
var left_active: bool = false
var left_origin: Vector2 = Vector2.ZERO
var left_pos: Vector2 = Vector2.ZERO
var right_active: bool = false
var right_origin: Vector2 = Vector2.ZERO
var right_pos: Vector2 = Vector2.ZERO

var right_drag_delta: Vector2 = Vector2.ZERO
var peak_drag_speed: float = 0.0
var thrust_trigger_id: int = 0
var strike_trigger_id: int = 0
var lmb_held: bool = false
var keep_sword_ready_timer: float = 0.0
var swipe_trail: Array[Vector2] = []

var _left_id: int = -1
var _right_id: int = -1
var _mouse_aim_active: bool = false
var _right_press_time: float = 0.0
var _right_total_drag: float = 0.0
var _last_shift_time: float = -10.0

const MAX_RADIUS: float = 75.0
const MAX_TRAIL_POINTS: int = 12
const TAP_MAX_TIME: float = 0.24
const TAP_MAX_DRAG: float = 22.0
const DOUBLE_SHIFT_WINDOW: float = 0.28

func _process(delta: float) -> void:
	if lmb_held:
		keep_sword_ready_timer = 1.25
	elif keep_sword_ready_timer > 0.0:
		keep_sword_ready_timer -= delta
	peak_drag_speed = move_toward(peak_drag_speed, 0.0, 1800.0 * delta)
	if not right_active and swipe_trail.size() > 0:
		swipe_trail.pop_back()

func _input(event: InputEvent) -> void:
	var half_x: float = get_viewport().get_visible_rect().size.x * 0.5
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_SPACE:
			jump_pressed.emit()
		elif event.physical_keycode == KEY_SHIFT:
			var now: float = Time.get_ticks_msec() * 0.001
			if now - _last_shift_time <= DOUBLE_SHIFT_WINDOW:
				_last_shift_time = -10.0
				bash_dash_pressed.emit()
			else:
				_last_shift_time = now
				dash_pressed.emit()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			_mouse_aim_active = true
			_start_sword_gesture(event.position)
		elif _mouse_aim_active:
			_mouse_aim_active = false
			_end_sword_gesture()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			lmb_held = true
			strike_trigger_id += 1
			keep_sword_ready_timer = 1.25
		else:
			lmb_held = false
	elif event is InputEventMouseMotion:
		if _mouse_aim_active:
			_update_sword_gesture(event.position, event.relative)
		elif lmb_held:
			_steer_active_strike(event.position, event.relative)
	elif event is InputEventScreenTouch:
		TouchHelper.handle_touch(self, event, half_x)
	elif event is InputEventScreenDrag:
		TouchHelper.handle_drag(self, event, MAX_RADIUS)

func _start_sword_gesture(pos: Vector2) -> void:
	right_active = true
	right_origin = pos
	right_pos = pos
	right_drag_delta = Vector2.ZERO
	peak_drag_speed = 0.0
	keep_sword_ready_timer = 1.25
	_right_press_time = Time.get_ticks_msec() * 0.001
	_right_total_drag = 0.0
	swipe_trail.clear()
	swipe_trail.append(pos)

func _update_sword_gesture(pos: Vector2, rel: Vector2) -> void:
	right_pos = pos
	keep_sword_ready_timer = 1.25
	swipe_trail.push_front(pos)
	if swipe_trail.size() > MAX_TRAIL_POINTS:
		swipe_trail.pop_back()
	var step_len: float = rel.length()
	_right_total_drag += step_len
	right_drag_delta += rel
	peak_drag_speed = maxf(peak_drag_speed, step_len / maxf(get_process_delta_time(), 0.008))

func _steer_active_strike(pos: Vector2, rel: Vector2) -> void:
	keep_sword_ready_timer = 1.25
	swipe_trail.push_front(pos)
	if swipe_trail.size() > MAX_TRAIL_POINTS:
		swipe_trail.pop_back()
	right_drag_delta += rel
	peak_drag_speed = maxf(peak_drag_speed, rel.length() / maxf(get_process_delta_time(), 0.008))

func _end_sword_gesture() -> void:
	var held_time: float = (Time.get_ticks_msec() * 0.001) - _right_press_time
	if held_time <= TAP_MAX_TIME and _right_total_drag <= TAP_MAX_DRAG:
		thrust_trigger_id += 1
	keep_sword_ready_timer = 1.25
	right_active = false
	right_drag_delta = Vector2.ZERO

func consume_right_drag() -> Vector2:
	var d: Vector2 = right_drag_delta
	right_drag_delta = Vector2.ZERO
	return d

func is_combat_engaged() -> bool:
	return right_active or lmb_held or keep_sword_ready_timer > 0.0

func get_move_vector() -> Vector2:
	if move_dir != Vector2.ZERO:
		return move_dir
	var kb := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	return (kb + Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")).limit_length(1.0)
