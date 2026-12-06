class_name ArenaRacks
extends Node

static func spawn_racks(parent: Node3D) -> void:
	var configs: Array[Array] = [
		["sword", Vector3(-8.5, 0.0, -7.5), Color(0.8, 0.95, 1.0)],
		["axe", Vector3(-8.5, 0.0, -3.5), Color(1.0, 0.45, 0.25)],
		["spear", Vector3(-8.5, 0.0, 3.5), Color(0.35, 1.0, 0.55)],
		["shield", Vector3(-8.5, 0.0, 7.5), Color(1.0, 0.85, 0.3)]
	]
	for cfg in configs:
		var stand := WeaponStand.new()
		stand.position = cfg[1]
		parent.add_child(stand)
		stand.setup(cfg[0], cfg[2])
