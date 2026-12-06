class_name ProceduralWorld
extends Node3D

const ChunkScript = preload("res://world_chunk.gd")
const PlayerScript = preload("res://player.gd")
const SwordScript = preload("res://sword.gd")
const FighterRigScript = preload("res://fighter_rig.gd")
const SwordVisualScript = preload("res://sword_visual.gd")
const FollowCameraScript = preload("res://follow_camera.gd")
const RacksScript = preload("res://arena_racks.gd")

var _player: CharacterBody3D
var _chunks: Dictionary = {}
var _last_cell := Vector2i(9999, 9999)

func _ready() -> void:
	_setup_sky()
	_spawn_player()
	RacksScript.spawn_racks(self)
	_update_chunks()

func _setup_sky() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, 32.0, 0.0)
	sun.light_color = Color(1.0, 0.94, 0.82); sun.light_energy = 1.6; sun.shadow_enabled = true
	add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.45, 0.65, 0.88)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.45, 0.52, 0.65)
	env.fog_enabled = true; env.fog_light_color = Color(0.55, 0.72, 0.9); env.fog_density = 0.012
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)

func _spawn_player() -> void:
	_player = CharacterBody3D.new(); _player.name = "Player"; _player.position = Vector3(0.0, 0.5, 0.0)
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.5; s.height = 1.9; c.shape = s; c.position.y = 0.95; _player.add_child(c)
	_player.set_script(PlayerScript); add_child(_player)
	var rig := FighterRigScript.new(); rig.name = "FighterRig"; _player.add_child(rig)
	var sw := RigidBody3D.new(); sw.name = "PlayerSword"; sw.position = Vector3(0.0, 1.1, 1.0)
	sw.gravity_scale = 0.0; sw.continuous_cd = true; sw.contact_monitor = true; sw.max_contacts_reported = 4; sw.axis_lock_linear_y = true
	var sc := CollisionShape3D.new(); var ss := BoxShape3D.new(); ss.size = Vector3(0.3, 0.4, 2.2); sc.shape = ss; sw.add_child(sc)
	var vis := SwordVisualScript.new(); vis.build(Color(0.8, 0.95, 1.0)); sw.add_child(vis); sw.set_script(SwordScript); sw.wielder = _player; add_child(sw)
	rig.setup(_player, sw, Color(0.2, 0.55, 1.0)); _player.sword = sw

	var cam := FollowCameraScript.new(); add_child(cam); cam.setup(_player); _player.view_camera = cam
	var hud := get_tree().root.find_child("HudUI", true, false)
	if hud and hud.has_method("bind_player"): hud.bind_player(_player)
	if hud and hud.has_method("bind_input"): hud.bind_input(_player.input_module)
	if hud and hud.has_method("bind_camera"): hud.bind_camera(cam)

func _process(_delta: float) -> void:
	if is_instance_valid(_player): _update_chunks()

func _update_chunks() -> void:
	var cell := Vector2i(roundi(_player.global_position.x / 32.0), roundi(_player.global_position.z / 32.0))
	if cell == _last_cell: return
	_last_cell = cell
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var key := Vector2i(cell.x + dx, cell.y + dz)
			if not _chunks.has(key):
				var ch := ChunkScript.new(); add_child(ch); ch.generate(key.x, key.y, _player); _chunks[key] = ch
	for key in _chunks.keys():
		if abs(key.x - cell.x) > 2 or abs(key.y - cell.y) > 2:
			if is_instance_valid(_chunks[key]): _chunks[key].queue_free()
			_chunks.erase(key)
