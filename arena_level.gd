class_name ArenaLevel
extends Node3D

const PlayerScript = preload("res://player.gd")
const EnemyScript = preload("res://enemy.gd")
const SwordScript = preload("res://sword.gd")
const FighterRigScript = preload("res://fighter_rig.gd")
const SwordVisualScript = preload("res://sword_visual.gd")
const FollowCameraScript = preload("res://follow_camera.gd")
const ARENA_SIZE: float = 24.0

func _ready() -> void:
	ArenaProps.build_environment(self, ARENA_SIZE)
	_spawn_duelists()

func _spawn_duelists() -> void:
	var player := _spawn_fighter("Player", Vector3(-4.0, 0.5, 0.0), Color(0.2, 0.55, 1.0), PlayerScript)
	player.sword = _spawn_sword("PlayerSword", player, Color(0.8, 0.95, 1.0))

	var cam := FollowCameraScript.new()
	add_child(cam)
	cam.setup(player)
	player.view_camera = cam

	var hud := get_tree().root.find_child("HudUI", true, false)
	if hud and hud.has_method("bind_player"): hud.bind_player(player)
	if hud and hud.has_method("bind_input"): hud.bind_input(player.input_module)
	if hud and hud.has_method("bind_camera"): hud.bind_camera(cam)

	var enemy := _spawn_fighter("Enemy", Vector3(4.0, 0.5, 0.0), Color(1.0, 0.25, 0.25), EnemyScript)
	enemy.sword = _spawn_sword("EnemySword", enemy, Color(1.0, 0.7, 0.25))
	enemy.player = player

func _spawn_fighter(f_name: String, pos: Vector3, color: Color, script_res: Script) -> CharacterBody3D:
	var b := CharacterBody3D.new(); b.name = f_name; b.position = pos
	b.collision_layer = 2; b.collision_mask = 9
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.5; s.height = 1.9; c.shape = s; c.position.y = 0.95; b.add_child(c)
	var rig := Node3D.new(); rig.name = "FighterRig"; rig.set_script(FighterRigScript); b.add_child(rig); rig.set_meta("color", color)
	b.set_script(script_res); add_child(b)
	return b

func _spawn_sword(s_name: String, owner_node: CharacterBody3D, color: Color) -> RigidBody3D:
	var sw := RigidBody3D.new(); sw.name = s_name; sw.position = owner_node.position + Vector3(0.0, 1.1, 1.0)
	sw.gravity_scale = 0.0; sw.continuous_cd = true; sw.contact_monitor = true; sw.max_contacts_reported = 4; sw.axis_lock_linear_y = true
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(0.3, 0.4, 2.2); c.shape = s; sw.add_child(c)
	var vis := SwordVisualScript.new(); vis.build(color); sw.add_child(vis); sw.set_script(SwordScript); sw.wielder = owner_node; add_child(sw)
	var rig = owner_node.get_node("FighterRig")
	if rig:
		rig.setup(owner_node, sw, rig.get_meta("color"))
	return sw
