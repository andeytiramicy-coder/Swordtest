class_name HudUI
extends CanvasLayer

const BottomBarScript = preload("res://hud_bottom_bar.gd")

var stick_visuals: StickVisuals
var bottom_bar: Control
var view_camera: FollowCamera

func _ready() -> void:
	stick_visuals = StickVisuals.new()
	add_child(stick_visuals)

	bottom_bar = BottomBarScript.new()
	add_child(bottom_bar)

	var hint := Label.new()
	hint.text = "[Esc] Меню / Мир / Рестарт  |  [V] Вид"
	hint.position = Vector2(18.0, 16.0)
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98, 0.78))
	add_child(hint)

func bind_player(player_node: Node) -> void:
	if is_instance_valid(bottom_bar):
		bottom_bar.player = player_node

func bind_input(input_node: DualStickInput) -> void:
	if is_instance_valid(stick_visuals):
		stick_visuals.input_source = input_node

func bind_camera(camera: FollowCamera) -> void:
	view_camera = camera
