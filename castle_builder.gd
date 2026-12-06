class_name CastleBuilder
extends RefCounted

const TreeScript = preload("res://choppable_tree.gd")
const AnimalScript = preload("res://wild_animal.gd")
const VillagerScript = preload("res://villager_npc.gd")

static func build_starter_castle(terrain: Node, noise: WorldNoiseHelper) -> void:
	build_village_house(terrain, 8, 8, noise)

static func build_village_house(terrain: Node, cx: int, cz: int, noise: WorldNoiseHelper) -> void:
	if terrain.has_meta("house_%d_%d" % [cx, cz]):
		return
	terrain.set_meta("house_%d_%d" % [cx, cz], true)

	var by: int = noise.get_surface_y(cx, cz)
	for x in range(cx - 2, cx + 3):
		for z in range(cz - 2, cz + 3):
			terrain.create_block(Vector3i(x, by, z), "wood", terrain, false)
			var is_edge: bool = (x == cx - 2 or x == cx + 2 or z == cz - 2 or z == cz + 2)
			var is_door: bool = (x == cx and z == cz - 2)
			var is_window: bool = ((x == cx - 2 or x == cx + 2) and z == cz)
			if is_edge:
				for h in range(1, 4):
					if is_door and h <= 2:
						continue
					if is_window and h == 2:
						continue
					var mat: String = "stone" if h == 1 else "wood"
					terrain.create_block(Vector3i(x, by + h, z), mat, terrain, false)
			terrain.create_block(Vector3i(x, by + 4, z), "wood", terrain, false)

	var house_center := Vector3(float(cx) + 0.5, float(by) + 0.1, float(cz) + 0.5)
	var colors: Array[Color] = [Color(0.24, 0.58, 0.32), Color(0.68, 0.42, 0.22), Color(0.32, 0.48, 0.72), Color(0.62, 0.28, 0.45)]
	for i in range(2):
		var npc := VillagerScript.new()
		var seed_v: int = absi(cx * 31 + cz * 17 + i * 97)
		npc.setup(seed_v, colors[seed_v % colors.size()])
		terrain.add_child(npc)
		npc.global_position = Vector3(float(cx - 1 + i * 2) + 0.5, float(by) + 0.1, float(cz + 1) + 0.5)
		npc.sim.home_pos = house_center
		npc.rotation.y = PI if i == 0 else -PI * 0.75

static func populate_chunk_entities(terrain: Node, holder: Node3D, cx: int, cz: int, chunk_size: int, noise: WorldNoiseHelper) -> void:
	var spawned_animal: bool = false
	for lx in range(chunk_size):
		for lz in range(chunk_size):
			var gx: int = cx * chunk_size + lx
			var gz: int = cz * chunk_size + lz
			var top_y: int = noise.get_surface_y(gx, gz)
			if noise.has_house_at(gx, gz):
				build_village_house(terrain, gx, gz, noise)
			elif noise.has_tree_at(gx, gz, top_y) and Vector2(gx - 8, gz - 8).length() > 6.5:
				var tr := TreeScript.new()
				tr.trunk_height = 4.2 + float(absi(gx + gz) % 3) * 0.6
				holder.add_child(tr)
				tr.global_position = Vector3(gx + 0.5, float(top_y), gz + 0.5)
			elif not spawned_animal and top_y >= 0 and top_y <= 3 and absi(gx * 19 + gz * 29) % 47 == 0:
				spawned_animal = true
				var an := AnimalScript.new()
				an.animal_type = "deer" if (absi(gx + gz) % 2 == 0) else "boar"
				holder.add_child(an)
				an.global_position = Vector3(gx + 0.5, float(top_y) + 0.2, gz + 0.5)
