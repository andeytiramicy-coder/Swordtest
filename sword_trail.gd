class_name SwordTrail
extends Node3D

var sword: RigidBody3D
var _mesh_instance: MeshInstance3D
var _mesh: ImmediateMesh
var _points: Array[Dictionary] = []

@export var max_points: int = 16
@export var point_lifetime: float = 0.16
@export var min_swing_speed: float = 3.8

func setup(target_sword: RigidBody3D, trail_color: Color = Color(0.85, 0.95, 1.0, 0.6)) -> void:
	sword = target_sword

	_mesh = ImmediateMesh.new()
	_mesh_instance = MeshInstance3D.new()
	_mesh_instance.mesh = _mesh
	_mesh_instance.top_level = true
	_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = trail_color
	_mesh_instance.material_override = mat

	add_child(_mesh_instance)

func _process(delta: float) -> void:
	if not is_instance_valid(sword):
		return

	for i in range(_points.size() - 1, -1, -1):
		_points[i]["age"] += delta
		if _points[i]["age"] >= point_lifetime:
			_points.remove_at(i)

	var is_sheathed: bool = "is_sheathed" in sword and sword.is_sheathed
	if not is_sheathed:
		var speed: float = 0.0
		if sword.has_method("get_total_blade_speed"):
			speed = sword.get_total_blade_speed()
		else:
			speed = sword.linear_velocity.length() + absf(sword.angular_velocity.y) * 1.6

		if speed >= min_swing_speed:
			var basis_z: Vector3 = sword.global_transform.basis.z
			var base_pos: Vector3 = sword.global_position + basis_z * 0.45
			var tip_pos: Vector3 = sword.global_position + basis_z * 2.45

			_points.push_front({
				"base": base_pos,
				"tip": tip_pos,
				"age": 0.0
			})

			if _points.size() > max_points:
				_points.pop_back()

	_rebuild_mesh()

func _rebuild_mesh() -> void:
	_mesh.clear_surfaces()
	if _points.size() < 2:
		return

	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(_points.size()):
		var p: Dictionary = _points[i]
		var alpha: float = clampf(1.0 - (p["age"] / point_lifetime), 0.0, 1.0)
		var col := Color(1.0, 1.0, 1.0, alpha * 0.75)

		_mesh.surface_set_color(col)
		_mesh.surface_add_vertex(p["tip"])

		_mesh.surface_set_color(Color(1.0, 1.0, 1.0, alpha * 0.25))
		_mesh.surface_add_vertex(p["base"])
	_mesh.surface_end()
