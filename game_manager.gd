class_name GameManager
extends Node3D

static var instance: GameManager
static var sword_sensitivity: float = 0.014

const ArenaScript = preload("res://arena_level.gd")
const WorldScript = preload("res://open_world_level.gd")
const HudScript = preload("res://hud_ui.gd")
const MainMenuScript = preload("res://main_menu.gd")

var world_container: Node3D
var current_level: Node3D
var hud: HudUI
var main_menu: MainMenu
var _is_open_world: bool = false

func _enter_tree() -> void: instance = self

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world_container = Node3D.new(); world_container.name = "WorldContainer"; add_child(world_container)
	hud = HudScript.new(); hud.name = "HudUI"; add_child(hud)

	main_menu = MainMenuScript.new(); main_menu.name = "MainMenu"
	main_menu.sword_sensitivity = sword_sensitivity
	main_menu.play_requested.connect(_on_play_pressed)
	main_menu.restart_requested.connect(_on_restart_pressed)
	main_menu.world_requested.connect(_on_world_pressed)
	main_menu.load_requested.connect(_on_play_pressed)
	main_menu.settings_changed.connect(_on_settings_changed)
	add_child(main_menu)
	load_arena()
	_open_menu()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if is_instance_valid(main_menu) and main_menu.is_open():
			_on_play_pressed()
		else:
			_open_menu()

func load_arena() -> void: _is_open_world = false; _spawn_level(ArenaScript)
func load_open_world() -> void: _is_open_world = true; _spawn_level(WorldScript)

func _spawn_level(script_res: Script) -> void:
	if is_instance_valid(current_level):
		current_level.queue_free()
	Engine.time_scale = 1.0
	current_level = script_res.new()
	world_container.add_child(current_level)
	_on_settings_changed(sword_sensitivity)

func _open_menu() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(main_menu):
		main_menu.open(_is_open_world)

func _on_play_pressed() -> void:
	if is_instance_valid(main_menu):
		main_menu.close()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_restart_pressed() -> void:
	if _is_open_world: load_open_world()
	else: load_arena()
	_on_play_pressed()

func _on_world_pressed() -> void:
	if _is_open_world: load_arena()
	else: load_open_world()
	_on_play_pressed()

func _on_settings_changed(value: float) -> void:
	sword_sensitivity = value
	for node in get_tree().get_nodes_in_group("swords"):
		if node.has_method("set_sword_sensitivity"):
			node.set_sword_sensitivity(value)
