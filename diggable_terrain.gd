class_name DiggableTerrain
extends Node3D

const DropScript = preload("res://resource_item.gd")
const InvScript = preload("res://player_inventory.gd")
const TexGen = preload("res://procedural_textures.gd")
const NoiseScript = preload("res://world_noise_helper.gd")
const MeshHelper = preload("res://terrain_block_mesh.gd")
const CastleHelper = preload("res://castle_builder.gd")
const VoxelWeight = preload("res://voxel_weight_helper.gd")

const CHUNK_SIZE: int = 8
const VIEW_CHUNKS: int = 2
const BEDROCK_Y: int = -5

var is_open_world: bool = false
var _noise := NoiseScript.new()
var _blocks: Dictionary = {}
var _voxels: Dictionary = {}
var _loaded_chunks: Dictionary = {}
var _chunk_nodes: Dictionary = {}
var _last_player_chunk := Vector2i(99999, 99999)
var _dig_cooldown: float = 0.0
var _box_shape: BoxShape3D

func _ready() -> void:
	add_to_group("diggable_terrain")
	InvScript.ensure(get_tree())
	_noise.setup(randi())
	_box_shape = BoxShape3D.new()
	_box_shape.size = Vector3.ONE
	if not is_open_world:
		_build_flat_arena()
	else:
		_ensure_chunks_around(Vector3.ZERO)
		call_deferred("_init_village_and_rocks")

func _init_village_and_rocks() -> void:
	CastleHelper.build_starter_castle(self, _noise)
	var rock_pos := Vector3(-8.5, get_surface_height(-8.5, 6.5), 6.5)
	VoxelWeight.spawn_rock_mountain(self, rock_pos, 4, 6, _voxels)

func _build_flat_arena() -> void:
	for gx in range(-12, 12):
		for gz in range(-12, 12):
			create_block(Vector3i(gx, 0, gz), "grass", self, false)

func get_surface_height(world_x: float, world_z: float) -> float:
	return float(_noise.get_surface_y(floori(world_x), floori(world_z))) if is_open_world else 0.0

func _process(delta: float) -> void:
	if _dig_cooldown > 0.0: _dig_cooldown -= delta
	if is_open_world:
		var players: Array[Node] = get_tree().get_nodes_in_group("players")
		if not players.is_empty() and is_instance_valid(players[0]):
			_ensure_chunks_around(players[0].global_position)

func _ensure_chunks_around(world_pos: Vector3) -> void:
	var pc := Vector2i(floori(world_pos.x / float(CHUNK_SIZE)), floori(world_pos.z / float(CHUNK_SIZE)))
	if pc == _last_player_chunk: return
	_last_player_chunk = pc
	for cx in range(pc.x - VIEW_CHUNKS, pc.x + VIEW_CHUNKS + 1):
		for cz in range(pc.y - VIEW_CHUNKS, pc.y + VIEW_CHUNKS + 1):
			var key := Vector2i(cx, cz)
			if not _loaded_chunks.has(key):
				_loaded_chunks[key] = true
				_generate_chunk(cx, cz)
	for key in _loaded_chunks.keys():
		if absi(key.x - pc.x) > VIEW_CHUNKS + 1 or absi(key.y - pc.y) > VIEW_CHUNKS + 1:
			_unload_chunk(key)

func _unload_chunk(key: Vector2i) -> void:
	_loaded_chunks.erase(key)
	var holder: Node = _chunk_nodes.get(key)
	if is_instance_valid(holder): holder.queue_free()
	_chunk_nodes.erase(key)
	for lx in range(CHUNK_SIZE):
		for lz in range(CHUNK_SIZE):
			for gy in range(-4, 15):
				_blocks.erase(Vector3i(key.x * CHUNK_SIZE + lx, gy, key.y * CHUNK_SIZE + lz))

func _generate_chunk(cx: int, cz: int) -> void:
	var holder := Node3D.new()
	add_child(holder)
	_chunk_nodes[Vector2i(cx, cz)] = holder
	for lx in range(CHUNK_SIZE):
		for lz in range(CHUNK_SIZE):
			var gx: int = cx * CHUNK_SIZE + lx
			var gz: int = cz * CHUNK_SIZE + lz
			var top_y: int = _noise.get_surface_y(gx, gz)
			create_block(Vector3i(gx, top_y, gz), _noise.get_block_type(gx, top_y, gz, top_y), holder, true)
	CastleHelper.populate_chunk_entities(self, holder, cx, cz, CHUNK_SIZE, _noise)
	if absi(cx * 13 + cz * 29) % 5 == 0 and Vector2(cx * CHUNK_SIZE, cz * CHUNK_SIZE).length() > 14.0:
		var rx: float = float(cx * CHUNK_SIZE + 4)
		var rz: float = float(cz * CHUNK_SIZE + 4)
		VoxelWeight.spawn_rock_mountain(holder, Vector3(rx, get_surface_height(rx, rz), rz), 3, 5, _voxels)

func create_block(cell: Vector3i, block_type: String, parent_node: Node, adaptive: bool) -> void:
	if _blocks.has(cell): return
	var sb := StaticBody3D.new()
	sb.collision_layer = 1; sb.collision_mask = 7
	sb.set_meta("voxel_cell", cell); sb.set_meta("block_type", block_type); sb.set_meta("hp", 100.0)
	var use_slope: bool = adaptive and is_open_world
	var mesh_res: Mesh = MeshHelper.build_surface_mesh(cell.x, cell.y, cell.z, _noise) if use_slope else MeshHelper.get_box_mesh(false)
	var col := CollisionShape3D.new()
	col.shape = mesh_res.create_convex_shape(true, false) if use_slope else _box_shape
	sb.add_child(col)
	var mi := MeshInstance3D.new(); mi.name = "Mesh"
	mi.material_override = TexGen.get_material("dirt" if block_type == "sand" else block_type)
	mi.mesh = mesh_res
	sb.add_child(mi); parent_node.add_child(sb)
	sb.global_position = Vector3(cell.x + 0.5, cell.y - 0.5, cell.z + 0.5)
	_blocks[cell] = sb

func dig_at(world_pos: Vector3, slash_dir: Vector3, power: float = 1.0) -> void:
	if _dig_cooldown > 0.0: return
	_dig_cooldown = 0.12
	VoxelWeight.break_cluster_at(get_parent(), world_pos, slash_dir, power, _voxels)
	var cell := Vector3i(floori(world_pos.x), floori(world_pos.y + 0.98), floori(world_pos.z))
	if not _blocks.has(cell): cell.y -= 1
	if not _blocks.has(cell): return
	var blk: StaticBody3D = _blocks[cell]
	var b_type: String = str(blk.get_meta("block_type", "dirt"))
	var drop_type: String = "dirt" if (b_type == "grass" or b_type == "sand") else b_type
	var hp: float = float(blk.get_meta("hp", 100.0)) - clampf(45.0 * power, 30.0, 70.0)
	blk.set_meta("hp", hp)
	if hp > 0.0:
		DropScript.spawn_drop(get_parent(), blk.global_position + Vector3(0.0, 0.35, 0.0), drop_type, 1, slash_dir + Vector3.UP * 0.6)
		return
	_blocks.erase(cell); blk.queue_free()
	if cell.y - 1 > BEDROCK_Y:
		var under := Vector3i(cell.x, cell.y - 1, cell.z)
		var top_y: int = _noise.get_surface_y(under.x, under.z) if is_open_world else 0
		create_block(under, _noise.get_block_type(under.x, under.y, under.z, top_y), self, false)
	DropScript.spawn_drop(get_parent(), Vector3(cell.x + 0.5, cell.y - 0.15, cell.z + 0.5), drop_type, 2, slash_dir + Vector3.UP * 0.9)

func place_block_at(world_pos: Vector3, block_type: String) -> bool:
	var cell := Vector3i(floori(world_pos.x), floori((world_pos.y + 0.98) / 1.0), floori(world_pos.z))
	if _blocks.has(cell) or cell.y > 24 or cell.y <= BEDROCK_Y: return false
	create_block(cell, block_type, self, false)
	return true
