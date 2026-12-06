class_name ActionHotkeys
extends Node

signal jump_pressed
signal roll_pressed

var _last_shift_time: float = -10.0

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_SPACE:
			jump_pressed.emit()
		elif event.physical_keycode == KEY_CTRL:
			roll_pressed.emit()
		elif event.physical_keycode == KEY_SHIFT:
			var now: float = Time.get_ticks_msec() * 0.001
			if now - _last_shift_time <= 0.28:
				_last_shift_time = -10.0
				roll_pressed.emit()
			else:
				_last_shift_time = now

func is_sprint_held() -> bool:
	return Input.is_physical_key_pressed(KEY_SHIFT)
