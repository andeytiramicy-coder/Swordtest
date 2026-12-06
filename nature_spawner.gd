class_name NatureSpawner
extends RefCounted

const TerrainScript = preload("res://diggable_terrain.gd")
const TreeScript = preload("res://choppable_tree.gd")

static func ensure_world(anchor: Node3D) -> void:
	if not is_instance_valid(anchor) or not anchor.is_inside_tree():
		return
	var tree: SceneTree = anchor.get_tree()
	if not tree.get_nodes_in_group("diggable_terrain").is_empty():
		return

	var root: Node = tree.current_scene if tree.current_scene else anchor.get_parent()
	if not is_instance_valid(root):
		return

	var terrain: Node3D = TerrainScript.new()
	terrain.name = "DiggableTerrain"
	root.add_child(terrain)

	var tree_spots: Array[Vector3] = [
		Vector3(-7.5, 0.0, 5.5),
		Vector3(8.2, 0.0, 6.0),
		Vector3(-9.0, 0.0, -6.5),
		Vector3(8.5, 0.0, -7.2),
		Vector3(0.0, 0.0, 11.5),
		Vector3(-12.0, 0.0, 0.5),
		Vector3(12.2, 0.0, -1.0)
	]
	for i in range(tree_spots.size()):
		var ch_tree: StaticBody3D = TreeScript.new()
		ch_tree.name = "ChoppableTree_%d" % i
		ch_tree.trunk_height = 4.0 + float(i % 3) * 0.65
		ch_tree.trunk_radius = 0.28 + float(i % 2) * 0.07
		root.add_child(ch_tree)
		ch_tree.global_position = tree_spots[i]
