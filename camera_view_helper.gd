class_name CameraViewHelper
extends RefCounted

static func sync_head_visibility(target: Node3D, is_fp: bool) -> void:
	if not is_instance_valid(target):
		return
	var rig := target.get_node_or_null("FighterRig")
	if rig and is_instance_valid(rig.get("head_node")):
		var dism = rig.get("dismember")
		var severed: bool = is_instance_valid(dism) and dism.head_severed
		rig.head_node.visible = (not is_fp) and (not severed)

static func apply_first_person(cam: Camera3D, target: Node3D, yaw: float, pitch: float, height: float, forward: float, sword_focus: float, delta: float) -> void:
	cam.fov = lerpf(cam.fov, lerpf(78.0, 86.0, sword_focus), 10.0 * delta)
	var base_fwd := Vector3(sin(yaw), 0.0, cos(yaw)).normalized()
	var look_dir := (base_fwd * cos(pitch) + Vector3.UP * sin(pitch)).normalized()
	cam.global_position = target.global_position + Vector3(0.0, height, 0.0) + base_fwd * forward
	cam.look_at(cam.global_position + look_dir, Vector3.UP)

static func apply_third_person(cam: Camera3D, target: Node3D, yaw: float, pitch: float, dist: float, height: float, sword_focus: float, delta: float) -> void:
	cam.fov = lerpf(cam.fov, lerpf(70.0, 76.0, sword_focus), 10.0 * delta)
	var base_fwd := Vector3(sin(yaw), 0.0, cos(yaw)).normalized()
	var right := Vector3(-base_fwd.z, 0.0, base_fwd.x).normalized()
	var pivot: Vector3 = target.global_position + Vector3(0.0, height, 0.0) + right * 0.42
	var look_dir := (base_fwd * cos(pitch) + Vector3.UP * sin(pitch)).normalized()
	var desired_pos: Vector3 = pivot - look_dir * dist

	var space := cam.get_world_3d().direct_space_state
	if space:
		var q := PhysicsRayQueryParameters3D.create(pivot, desired_pos, 1)
		if target is CollisionObject3D:
			q.exclude = [target.get_rid()]
		var hit: Dictionary = space.intersect_ray(q)
		if not hit.is_empty():
			desired_pos = hit["position"] + look_dir * 0.28

	cam.global_position = cam.global_position.lerp(desired_pos, 18.0 * delta)
	var aim_target: Vector3 = pivot + look_dir * 12.0
	if cam.global_position.distance_to(aim_target) > 0.05:
		cam.look_at(aim_target, Vector3.UP)
