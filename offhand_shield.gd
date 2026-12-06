class_name OffhandShield
extends AnimatableBody3D

var wielder: CharacterBody3D
var rig: FighterRig

func setup(owner_body: CharacterBody3D, own_sword: RigidBody3D) -> void:
	wielder = owner_body
	rig = wielder.get_node_or_null("FighterRig")
	collision_layer = 2
	collision_mask = 0
	if is_instance_valid(own_sword):
		own_sword.add_collision_exception_with(self)
	_build_mesh()

func _build_mesh() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.28, 0.17, 0.09)
	var rim := StandardMaterial3D.new()
	rim.albedo_color = Color(0.75, 0.62, 0.25)
	rim.metallic = 0.85

	var body_mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.68, 0.88, 0.08)
	box.material = wood
	body_mi.mesh = box
	add_child(body_mi)

	var boss_mi := MeshInstance3D.new()
	var boss := CylinderMesh.new()
	boss.top_radius = 0.14
	boss.bottom_radius = 0.16
	boss.height = 0.12
	boss.material = rim
	boss_mi.mesh = boss
	boss_mi.rotation_degrees.x = 90.0
	add_child(boss_mi)

	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.72, 0.92, 0.14)
	col.shape = sh
	add_child(col)

func _process(_delta: float) -> void:
	if not visible or not is_instance_valid(wielder):
		return
	var guard_tf: Transform3D = wielder.global_transform * Transform3D(Basis(Vector3.UP, -0.25), Vector3(0.46, 1.05, 0.56))
	global_transform = guard_tf
	if is_instance_valid(rig) and is_instance_valid(rig.left_shoulder_node):
		var sh: Vector3 = rig.left_shoulder_node.global_position
		var pole: Vector3 = sh + wielder.global_transform.basis.x * 0.9 - wielder.global_transform.basis.z * 0.4
		rig._solve_ik(sh, guard_tf.origin - guard_tf.basis.z * 0.08, pole, rig.l_upper, rig.l_fore)
