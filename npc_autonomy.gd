class_name NpcAutonomy
extends RefCounted

const NavScript = preload("res://npc_navigator.gd")

var target_pos := Vector3.ZERO
var target_node: Node3D = null
var action_timer: float = 0.0
var is_acting: bool = false
var _nav := NavScript.new()
var _rethink_timer: float = 0.25

func step(npc: CharacterBody3D, sim: NpcSimData, delta: float) -> Dictionary:
	var res := {"moving": false, "acting": is_acting, "goal": sim.current_goal, "changed": false}
	if is_acting:
		npc.velocity.x = lerpf(npc.velocity.x, 0.0, 12.0 * delta)
		npc.velocity.z = lerpf(npc.velocity.z, 0.0, 12.0 * delta)
		action_timer -= delta
		if action_timer <= 0.0:
			is_acting = false
			var partner_sim = target_node.sim if (is_instance_valid(target_node) and "sim" in target_node) else null
			if sim.current_goal == "work" and is_instance_valid(target_node) and target_node.has_method("take_chop_hit"):
				target_node.take_chop_hit(target_node.global_position + Vector3.UP, npc.global_transform.basis.z, 35.0)
			sim.complete_action(sim.current_goal, partner_sim)
			_rethink_timer = 0.15
			res["changed"] = true
		return res

	_rethink_timer -= delta
	if _rethink_timer <= 0.0:
		_rethink_timer = randf_range(5.0, 8.5)
		_choose_new_plan(npc, sim)
		res["changed"] = true

	if sim.current_goal == "social" and is_instance_valid(target_node):
		target_pos = target_node.global_position

	var nav_res: Dictionary = _nav.get_move_direction(npc, sim.home_pos, target_pos, delta)
	var stop_dist: float = 1.45 if (nav_res["at_final"] and sim.current_goal in ["work", "social"]) else 0.45

	if nav_res["dist"] > stop_dist:
		var dir: Vector3 = nav_res["dir"]
		var spd: float = 2.65 if sim.current_goal in ["sleep", "eat"] else 2.2
		npc.velocity.x = lerpf(npc.velocity.x, dir.x * spd, 10.0 * delta)
		npc.velocity.z = lerpf(npc.velocity.z, dir.z * spd, 10.0 * delta)
		if dir.length() > 0.05:
			npc.rotation.y = lerp_angle(npc.rotation.y, atan2(dir.x, dir.z), 9.0 * delta)
		res["moving"] = true
	else:
		npc.velocity.x = lerpf(npc.velocity.x, 0.0, 12.0 * delta)
		npc.velocity.z = lerpf(npc.velocity.z, 0.0, 12.0 * delta)
		if nav_res["at_final"] and sim.current_goal in ["sleep", "eat", "work", "social"]:
			is_acting = true
			action_timer = 4.2 if sim.current_goal == "sleep" else 2.4
			res["acting"] = true
		elif nav_res["at_final"]:
			_rethink_timer = 0.4
	return res

func _choose_new_plan(npc: CharacterBody3D, sim: NpcSimData) -> void:
	var partner := _find_nearest_in_group(npc, "villagers", 20.0)
	var tree := _find_nearest_in_group(npc, "choppable_trees", 24.0)
	var goal: String = sim.decide_best_goal(is_instance_valid(partner), is_instance_valid(tree))
	target_node = null

	var house_center: Vector3 = sim.home_pos if sim.home_pos != Vector3.ZERO else npc.global_position

	match goal:
		"sleep":
			target_pos = house_center + Vector3(-0.9, 0.0, 0.8)
		"eat":
			target_pos = house_center + Vector3(0.9, 0.0, 0.8)
		"social":
			if is_instance_valid(partner):
				target_node = partner
				target_pos = partner.global_position
		"work":
			if is_instance_valid(tree):
				target_node = tree
				target_pos = tree.global_position
		_:
			var ang: float = randf_range(0.0, TAU)
			var rad: float = randf_range(6.0, 11.5)
			target_pos = house_center + Vector3(sin(ang) * rad, 0.0, cos(ang) * rad)

func _find_nearest_in_group(npc: Node3D, group_name: String, max_dist: float) -> Node3D:
	var best: Node3D = null
	var best_d: float = max_dist
	for n in npc.get_tree().get_nodes_in_group(group_name):
		if n != npc and is_instance_valid(n) and n is Node3D:
			var d: float = npc.global_position.distance_to(n.global_position)
			if d < best_d:
				best_d = d; best = n
	return best
