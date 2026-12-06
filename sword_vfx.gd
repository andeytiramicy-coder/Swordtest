class_name SwordVFX
extends Node

var sword: RigidBody3D
var _blade_mat: StandardMaterial3D
var _magic_mat: StandardMaterial3D
var _magic_aura: MeshInstance3D
var _sparks: GPUParticles3D
var _magic_flow: float = 0.0
var _magic_active: bool = false
var _pulse_time: float = 0.0

func setup(target_sword: RigidBody3D) -> void:
	sword = target_sword
	if not is_instance_valid(sword): return
	for child in sword.get_children():
		if child is MeshInstance3D and child.name == "BladeMesh":
			var orig_mat: Material = child.get_active_material(0)
			if orig_mat is StandardMaterial3D:
				_blade_mat = orig_mat.duplicate()
				_blade_mat.emission_enabled = true
				_blade_mat.emission = Color(0.22, 0.72, 1.0)
				_blade_mat.emission_energy_multiplier = 0.0
				child.set_surface_override_material(0, _blade_mat)
			_create_magic_aura(child)
			break
	_create_spark_particles()

func _create_magic_aura(blade_mesh: MeshInstance3D) -> void:
	_magic_aura = MeshInstance3D.new()
	_magic_aura.name = "MagicTrajectoryAura"
	var prism := PrismMesh.new()
	prism.size = Vector3(0.055, 1.92, 0.14)
	_magic_mat = StandardMaterial3D.new()
	_magic_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_magic_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_magic_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_magic_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_magic_mat.albedo_color = Color(0.28, 0.80, 1.0, 0.0)
	prism.material = _magic_mat
	_magic_aura.mesh = prism
	_magic_aura.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_magic_aura.position = Vector3(0.0, 0.0, 1.18)
	blade_mesh.add_child(_magic_aura)

func set_magic_flow(flow: float, is_active: bool) -> void:
	_magic_flow = clampf(flow, 0.0, 1.0)
	_magic_active = is_active

func _create_spark_particles() -> void:
	_sparks = GPUParticles3D.new()
	_sparks.name = "HitSparks"
	_sparks.emitting = false
	_sparks.one_shot = true
	_sparks.explosiveness = 0.95
	_sparks.amount = 22
	_sparks.lifetime = 0.35
	var p_mat := ParticleProcessMaterial.new()
	p_mat.direction = Vector3(0.0, 1.0, 0.0)
	p_mat.spread = 85.0
	p_mat.initial_velocity_min = 4.5
	p_mat.initial_velocity_max = 11.0
	p_mat.gravity = Vector3(0.0, -18.0, 0.0)
	p_mat.scale_min = 0.04
	p_mat.scale_max = 0.09
	p_mat.color = Color(1.0, 0.82, 0.32)
	_sparks.process_material = p_mat
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.06, 0.06, 0.06)
	var m_mat := StandardMaterial3D.new()
	m_mat.albedo_color = Color(1.0, 0.9, 0.45)
	m_mat.emission_enabled = true
	m_mat.emission = Color(1.0, 0.65, 0.15)
	m_mat.emission_energy_multiplier = 3.5
	mesh.material = m_mat
	_sparks.draw_pass_1 = mesh
	sword.add_child(_sparks)

func _process(delta: float) -> void:
	if not is_instance_valid(sword): return
	_pulse_time += delta * 14.0
	var spd: float = sword.get_total_blade_speed()
	var spd_ratio: float = clampf((spd - 2.0) / 10.0, 0.0, 1.0)
	var boost: float = maxf(spd_ratio, _magic_flow * (1.0 if _magic_active else 0.45))

	if is_instance_valid(_blade_mat):
		var target_em: float = boost * (2.6 if _magic_active else 0.95)
		_blade_mat.emission_energy_multiplier = lerpf(_blade_mat.emission_energy_multiplier, target_em, 16.0 * delta)

	if is_instance_valid(_magic_aura) and is_instance_valid(_magic_mat):
		var pulse: float = 1.0 + sin(_pulse_time) * 0.08
		var target_alpha: float = clampf(boost * (0.48 if _magic_active else 0.18), 0.0, 0.55)
		_magic_mat.albedo_color.a = lerpf(_magic_mat.albedo_color.a, target_alpha, 18.0 * delta)
		var stretch: float = 1.0 + boost * (0.28 if _magic_active else 0.08)
		_magic_aura.scale = Vector3(pulse, stretch, 1.0 + boost * 0.35)

func play_hit_effect(hit_pos: Vector3, is_metal: bool) -> void:
	if is_instance_valid(_sparks):
		_sparks.global_position = hit_pos
		var p_mat := _sparks.process_material as ParticleProcessMaterial
		if p_mat:
			p_mat.color = Color(0.55, 0.90, 1.0) if is_metal else Color(0.88, 0.08, 0.08)
		_sparks.restart()
		_sparks.emitting = true
