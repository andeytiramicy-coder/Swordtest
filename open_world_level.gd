class_name OpenWorldLevel
extends Node3D

const PlayerScript = preload("res://player.gd")
const EnemyScript = preload("res://enemy.gd")
const SwordScript = preload("res://sword.gd")
const FighterRigScript = preload("res://fighter_rig.gd")
const SwordVisualScript = preload("res://sword_visual.gd")
const FollowCameraScript = preload("res://follow_camera.gd")
const TerrainScript = preload("res://diggable_terrain.gd")

var _terrain: Node3D

func _ready() -> void:
	_setup_daylight_sky()
	_terrain = TerrainScript.new()
	_terrain.name = "DiggableTerrain"
	_terrain.is_open_world = true
	add_child(_terrain)
	_spawn_bedrock_floor()
	_spawn_player_and_enemies()

func _setup_daylight_sky() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, 35.0, 0.0)
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	add_child(sun)

	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.22, 0.48, 0.82)
	sky_mat.sky_horizon_color = Color(0.68, 0.82, 0.94)
	sky_mat.ground_bottom_color = Color(0.18, 0.24, 0.16)
	sky_mat.ground_horizon_color = Color(0.55, 0.68, 0.62)

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.fog_enabled = true
	env.fog_light_color = Color(0.66, 0.78, 0.88)
	env.fog_density = 0.011

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

func _spawn_bedrock_floor() -> void:
	var bedrock := StaticBody3D.new()
	bedrock.name = "BedrockFloor"
	bedrock.position = Vector3(0.0, -5.5, 0.0)
	bedrock.collision_layer = 1
	bedrock.collision_mask = 7
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(400.0, 1.0, 400.0)
	col.shape = sh
	bedrock.add_child(col)
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(400.0, 1.0, 400.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.10, 0.11, 0.14)
	box.material = mat
	mi.mesh = box
	bedrock.add_child(mi)
	add_child(bedrock)

func _spawn_player_and_enemies() -> void:
	var start_y: float = _terrain.get_surface_height(0.5, 0.5) + 1.2
	var player := _spawn_fighter("Player", Vector3(0.5, start_y, 0.5), Color(0.2, 0.55, 1.0), PlayerScript)
	player.sword = _spawn_sword("PlayerSword", player, Color(0.8, 0.95, 1.0))

	var cam := FollowCameraScript.new()
	add_child(cam)
	cam.setup(player)
	player.view_camera = cam

	var hud := get_tree().root.find_child("HudUI", true, false)
	if hud:
		if hud.has_method("bind_player"): hud.bind_player(player)
		if hud.has_method("bind_input"): hud.bind_input(player.input_module)
		if hud.has_method("bind_camera"): hud.bind_camera(cam)

	var enemy_spots: Array[Vector2] = [Vector2(11.5, -8.5), Vector2(-12.5, 9.5), Vector2(14.5, 12.5)]
	for i in range(enemy_spots.size()):
		var pt: Vector2 = enemy_spots[i]
		var ey: float = _terrain.get_surface_height(pt.x, pt.y) + 1.2
		var enemy := _spawn_fighter("Enemy_%d" % i, Vector3(pt.x, ey, pt.y), Color(1.0, 0.25, 0.25), EnemyScript)
		enemy.sword = _spawn_sword("EnemySword_%d" % i, enemy, Color(1.0, 0.7, 0.25))
		enemy.player = player

func _spawn_fighter(f_name: String, pos: Vector3, color: Color, script_res: Script) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.name = f_name
	body.position = pos
	body.collision_layer = 2
	body.collision_mask = 9
	var col := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	sh.radius = 0.5
	sh.height = 1.9
	col.shape = sh
	col.position.y = 0.95
	body.add_child(col)
	var rig := Node3D.new()
	rig.name = "FighterRig"
	rig.set_script(FighterRigScript)
	body.add_child(rig)
	rig.set_meta("color", color)
	body.set_script(script_res)
	add_child(body)
	return body

func _spawn_sword(s_name: String, owner_node: CharacterBody3D, color: Color) -> RigidBody3D:
	var sword := RigidBody3D.new()
	sword.name = s_name
	sword.position = owner_node.position + Vector3(0.0, 1.1, 1.0)
	sword.gravity_scale = 0.0
	sword.continuous_cd = true
	sword.contact_monitor = true
	sword.max_contacts_reported = 4
	sword.collision_layer = 2
	sword.collision_mask = 3
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.3, 0.4, 2.2)
	col.shape = sh
	sword.add_child(col)
	var vis := SwordVisualScript.new()
	vis.build(color)
	sword.add_child(vis)
	sword.set_script(SwordScript)
	sword.wielder = owner_node
	add_child(sword)
	var rig = owner_node.get_node("FighterRig")
	if rig:
		rig.setup(owner_node, sword, rig.get_meta("color"))
	return sword
