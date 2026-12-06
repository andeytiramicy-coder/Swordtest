class_name WorldChunk
extends Node3D

const EnemyScript = preload("res://enemy.gd")
const SwordScript = preload("res://sword.gd")
const FighterRigScript = preload("res://fighter_rig.gd")
const SwordVisualScript = preload("res://sword_visual.gd")

const CHUNK_SIZE: float = 32.0

func generate(cx: int, cz: int, player_ref: Node3D) -> void:
	position = Vector3(cx * CHUNK_SIZE, 0.0, cz * CHUNK_SIZE)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(cx, cz))

	var ground := StaticBody3D.new()
	ground.name = "ArenaFloor"
	ground.position.y = -0.5
	var g_mat := StandardMaterial3D.new()
	var shade: float = rng.randf_range(0.88, 1.12)
	g_mat.albedo_color = Color(0.16 * shade, 0.28 * shade, 0.14 * shade)
	g_mat.roughness = 0.92
	ground.add_child(_box_mesh(Vector3(CHUNK_SIZE, 1.0, CHUNK_SIZE), g_mat))
	ground.add_child(_box_col(Vector3(CHUNK_SIZE, 1.0, CHUNK_SIZE)))
	add_child(ground)

	if cx == 0 and cz == 0:
		return

	for i in range(rng.randi_range(4, 8)):
		var pos := Vector3(rng.randf_range(-14.0, 14.0), 0.0, rng.randf_range(-14.0, 14.0))
		if rng.randf() < 0.35:
			_spawn_rock(pos, rng.randf_range(0.7, 1.6))
		else:
			_spawn_tree(pos, rng.randf() < 0.35)

	if rng.randf() < 0.75 and is_instance_valid(player_ref):
		var e_pos := global_position + Vector3(rng.randf_range(-10.0, 10.0), 0.5, rng.randf_range(-10.0, 10.0))
		_spawn_enemy(e_pos, player_ref)

func _spawn_tree(pos: Vector3, thick: bool) -> void:
	var t := StaticBody3D.new(); t.position = pos
	t.set_meta("surface_type", "wood_large" if thick else "wood_small")
	var r: float = 0.65 if thick else 0.22; var h: float = 3.6 if thick else 2.5
	var bark := StandardMaterial3D.new(); bark.albedo_color = Color(0.32, 0.21, 0.12)
	var leaf := StandardMaterial3D.new(); leaf.albedo_color = Color(0.14, 0.38, 0.16)
	var mi := MeshInstance3D.new(); var cyl := CylinderMesh.new(); cyl.top_radius = r * 0.8; cyl.bottom_radius = r; cyl.height = h; cyl.material = bark
	mi.mesh = cyl; mi.position.y = h * 0.5; t.add_child(mi)
	var crown := _box_mesh(Vector3(r * 3.8, r * 2.8, r * 3.8), leaf); crown.position.y = h + r * 0.6; t.add_child(crown)
	var col := CollisionShape3D.new(); var sh := CylinderShape3D.new(); sh.radius = r; sh.height = h; col.shape = sh; col.position.y = h * 0.5; t.add_child(col)
	add_child(t)

func _spawn_rock(pos: Vector3, sz: float) -> void:
	var r := StaticBody3D.new(); r.position = pos; r.set_meta("surface_type", "stone")
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.36, 0.37, 0.4); mat.roughness = 0.85
	var vis := _box_mesh(Vector3(sz, sz * 0.7, sz * 0.9), mat); vis.position.y = sz * 0.35; r.add_child(vis)
	var col := _box_col(Vector3(sz, sz * 0.7, sz * 0.9)); col.position.y = sz * 0.35; r.add_child(col); add_child(r)

func _spawn_enemy(w_pos: Vector3, player_ref: Node3D) -> void:
	var b := CharacterBody3D.new(); b.position = w_pos
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.5; s.height = 1.9; c.shape = s; c.position.y = 0.95; b.add_child(c)
	b.set_script(EnemyScript); get_parent().add_child(b)
	var rig := FighterRigScript.new(); rig.name = "FighterRig"; b.add_child(rig)
	var sw := RigidBody3D.new(); sw.position = w_pos + Vector3(0.0, 1.1, 1.0); sw.gravity_scale = 0.0; sw.continuous_cd = true; sw.contact_monitor = true; sw.max_contacts_reported = 4; sw.axis_lock_linear_y = true
	var sc := CollisionShape3D.new(); var ss := BoxShape3D.new(); ss.size = Vector3(0.3, 0.4, 2.2); sc.shape = ss; sw.add_child(sc)
	var vis := SwordVisualScript.new(); vis.build(Color(1.0, 0.65, 0.2)); sw.add_child(vis); sw.set_script(SwordScript); sw.wielder = b; get_parent().add_child(sw)
	rig.setup(b, sw, Color(0.95, 0.25, 0.25)); b.sword = sw; b.player = player_ref

func _box_mesh(sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = sz; b.material = mat; mi.mesh = b; return mi
func _box_col(sz: Vector3) -> CollisionShape3D:
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = sz; c.shape = s; return c
