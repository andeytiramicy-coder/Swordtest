class_name TouchStickHelper
extends RefCounted

static func handle_touch(inp: Node, event: InputEventScreenTouch, half_x: float) -> void:
	if event.pressed:
		if event.position.x < half_x and inp._left_id == -1:
			inp._left_id = event.index
			inp.left_active = true
			inp.left_origin = event.position
			inp.left_pos = event.position
		elif event.position.x >= half_x and inp._right_id == -1:
			inp._right_id = event.index
			inp._start_sword_gesture(event.position)
	else:
		if event.index == inp._left_id:
			inp._left_id = -1
			inp.left_active = false
			inp.move_dir = Vector2.ZERO
		elif event.index == inp._right_id:
			inp._right_id = -1
			inp._end_sword_gesture()

static func handle_drag(inp: Node, event: InputEventScreenDrag, max_rad: float) -> void:
	if event.index == inp._left_id:
		var delta_l: Vector2 = (event.position - inp.left_origin).limit_length(max_rad)
		inp.left_pos = inp.left_origin + delta_l
		inp.move_dir = delta_l / max_rad
	elif event.index == inp._right_id:
		inp._update_sword_gesture(event.position, event.relative)
