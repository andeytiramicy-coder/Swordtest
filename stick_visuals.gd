class_name StickVisuals
extends Control

var input_source: DualStickInput

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(input_source):
		return

	if input_source.left_active:
		_draw_stick(input_source.left_origin, input_source.left_pos, Color(0.3, 0.7, 1.0, 0.45))

	if input_source.right_active:
		draw_circle(input_source.right_pos, 18.0, Color(1.0, 0.75, 0.25, 0.55))

	var pts: Array[Vector2] = input_source.swipe_trail
	if pts.size() >= 2:
		for i in range(pts.size() - 1):
			var t: float = 1.0 - float(i) / float(pts.size())
			var col := Color(1.0, 0.8, 0.25, t * 0.85)
			draw_line(pts[i], pts[i + 1], col, t * 8.0 + 2.0, true)

func _draw_stick(center: Vector2, knob: Vector2, col: Color) -> void:
	draw_arc(center, 75.0, 0.0, TAU, 36, col, 3.0)
	draw_circle(center, 75.0, Color(col.r, col.g, col.b, 0.12))
	draw_circle(knob, 28.0, Color(col.r, col.g, col.b, 0.75))
