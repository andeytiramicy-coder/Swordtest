class_name ArenaProps
extends Node

static func build_environment(parent: Node3D, arena_size: float) -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 38.0, 0.0)
	sun.light_color = Color(1.0, 0.85, 0.68); sun.light_energy = 1.5; sun.shadow_enabled = true
	parent.add_child(sun)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.08, 0.09, 0.13)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.25, 0.3, 0.42)
	env.fog_enabled = true; env.fog_light_color = Color(0.12, 0.14, 0.2); env.fog_density = 0.015
	var we := WorldEnvironment.new(); we.environment = env; parent.add_child(we)

	var bedrock := StandardMaterial3D.new(); bedrock.albedo_color = Color(0.12, 0.13, 0.16); bedrock.roughness = 0.92
	var trim := StandardMaterial3D.new(); trim.albedo_color = Color(0.32, 0.29, 0.26); trim.roughness = 0.7

	# Коренная порода на глубине 4 блоков (y = -4.0), чтобы сверху работали разрушаемые воксели
	var fl := StaticBody3D.new(); fl.name = "ArenaFloor"; fl.position = Vector3(0.0, -4.5, 0.0)
	fl.add_child(_box_mesh(Vector3(arena_size + 4.0, 1.0, arena_size + 4.0), bedrock))
	fl.add_child(_box_col(Vector3(arena_size + 4.0, 1.0, arena_size + 4.0))); parent.add_child(fl)

	var h: float = arena_size * 0.5
	for cfg in [[Vector3(0,0,-h), Vector3(arena_size+1,1,1)], [Vector3(0,0,h), Vector3(arena_size+1,1,1)],
				[Vector3(-h,0,0), Vector3(1,1,arena_size+1)], [Vector3(h,0,0), Vector3(1,1,arena_size+1)]]:
		var w := StaticBody3D.new(); w.set_meta("surface_type", "stone"); w.position = cfg[0]
		var vis := _box_mesh(Vector3(cfg[1].x, 0.9, cfg[1].z), trim); vis.position.y = 0.45; w.add_child(vis)
		var col := _box_col(Vector3(cfg[1].x, 10.0, cfg[1].z)); col.position.y = 1.0; w.add_child(col); parent.add_child(w)

	ArenaRacks.spawn_racks(parent)

static func _box_mesh(sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = sz; b.material = mat; mi.mesh = b; return mi
static func _box_col(sz: Vector3) -> CollisionShape3D:
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = sz; c.shape = s; return c
