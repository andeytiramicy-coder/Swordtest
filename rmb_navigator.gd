class_name RmbNavigator
extends RefCounted

static func get_rmb_move(player: CharacterBody3D, cam: Camera3D) -> Dictionary:
	var res := {"active": false, "dir": Vector3.ZERO, "move": Vector3.ZERO}
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or not is_instance_valid(cam):
		return res

	var vp: Viewport = player.get_viewport()
	var m_pos: Vector2 = vp.get_mouse_position()
	var ray_orig: Vector3 = cam.project_ray_origin(m_pos)
	var ray_dir: Vector3 = cam.project_ray_normal(m_pos)

	var plane := Plane(Vector3.UP, player.global_position.y)
	var hit = plane.intersects_ray(ray_orig, ray_dir)
	if hit == null:
		return res

	var to_target: Vector3 = hit - player.global_position
	to_target.y = 0.0
	var dist: float = to_target.length()
	if dist < 0.05:
		return res

	var dir: Vector3 = to_target / dist
	res["active"] = true
	res["dir"] = dir
	# Если курсор дальше 0.85м от героя — идём к точке, если ближе — просто крутимся на месте
	res["move"] = dir if dist > 0.85 else Vector3.ZERO
	return res
