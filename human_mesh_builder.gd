class_name HumanMeshBuilder
extends RefCounted

static func build(rig: Node3D, team_color: Color) -> StandardMaterial3D:
	var tunic := _mat(team_color, 0.45, 0.15)
	var pants := _mat(Color(0.16, 0.17, 0.21), 0.75, 0.0)
	var boots := _mat(Color(0.11, 0.08, 0.06), 0.55, 0.1)
	var skin := _mat(Color(0.84, 0.65, 0.52), 0.62, 0.0)
	var hair := _mat(Color(0.18, 0.13, 0.09), 0.8, 0.0)
	var metal := _mat(Color(0.78, 0.76, 0.72), 0.25, 0.85)
	var gold := _mat(Color(0.88, 0.70, 0.22), 0.28, 0.85)

	var l_leg := _build_leg_chain(rig, Vector3(-0.17, 0.76, 0.0), pants, boots, metal)
	rig.left_leg = l_leg[0]; rig.l_shin = l_leg[1]
	var r_leg := _build_leg_chain(rig, Vector3(0.17, 0.76, 0.0), pants, boots, metal)
	rig.right_leg = r_leg[0]; rig.r_shin = r_leg[1]

	var ub := Node3D.new()
	ub.position = Vector3(0.0, 0.76, 0.0)
	rig.upper_body = ub
	rig.add_child(ub)

	ub.add_child(_cap(0.22, 0.46, Vector3(0.0, 0.04, 0.0), pants, Vector3(1.05, 1.0, 0.82)))
	ub.add_child(_cyl(0.23, 0.22, 0.11, Vector3(0.0, 0.08, 0.0), boots, Vector3(1.06, 1.0, 0.84)))
	ub.add_child(_box(Vector3(0.11, 0.12, 0.05), Vector3(0.0, 0.08, 0.19), gold))
	ub.add_child(_cap(0.25, 0.68, Vector3(0.0, 0.34, 0.01), tunic, Vector3(1.16, 1.0, 0.76)))
	ub.add_child(_cap(0.21, 0.44, Vector3(0.0, 0.44, 0.06), metal, Vector3(1.12, 1.0, 0.68)))
	ub.add_child(_cyl(0.085, 0.10, 0.18, Vector3(0.0, 0.68, 0.01), skin, Vector3.ONE))

	var bm := Node3D.new()
	bm.position = Vector3(0.14, 0.24, -0.22)
	var z_ax := Vector3(-0.36, 0.93, -0.06).normalized()
	var y_ax := Vector3(0.0, 0.0, -1.0)
	bm.transform.basis = Basis(y_ax.cross(z_ax).normalized(), y_ax, z_ax)
	ub.add_child(bm)
	rig.back_mount = bm

	rig.head_node = _build_head(skin, hair)
	ub.add_child(rig.head_node)

	rig.right_shoulder_node = Node3D.new()
	rig.right_shoulder_node.position = Vector3(-0.35, 0.52, 0.02)
	rig.right_shoulder_node.add_child(_sph(0.155, Vector3(0.01, 0.02, -0.01), metal, Vector3(1.08, 0.92, 1.08)))
	ub.add_child(rig.right_shoulder_node)

	rig.left_shoulder_node = Node3D.new()
	rig.left_shoulder_node.position = Vector3(0.35, 0.52, 0.02)
	rig.left_shoulder_node.add_child(_sph(0.155, Vector3(-0.01, 0.02, -0.01), metal, Vector3(1.08, 0.92, 1.08)))
	ub.add_child(rig.left_shoulder_node)

	var r_arm := _build_arm(rig, tunic, skin, boots)
	rig.r_upper = r_arm[0]; rig.r_fore = r_arm[1]
	var l_arm := _build_arm(rig, tunic, skin, boots)
	rig.l_upper = l_arm[0]; rig.l_fore = l_arm[1]
	return tunic

static func _build_leg_chain(rig: Node3D, pos: Vector3, pants: Material, boots: Material, metal: Material) -> Array[Node3D]:
	var thigh := Node3D.new(); thigh.position = pos
	thigh.add_child(_sph(0.11, Vector3.ZERO, pants, Vector3.ONE))
	thigh.add_child(_cap(0.105, 0.38, Vector3(0.0, 0.0, 0.19), pants, Vector3.ONE, Vector3(PI * 0.5, 0.0, 0.0)))
	thigh.add_child(_sph(0.10, Vector3(0.0, 0.0, 0.38), metal, Vector3.ONE))
	rig.add_child(thigh)

	var shin := Node3D.new(); shin.position = pos + Vector3(0.0, -0.38, 0.0)
	shin.add_child(_cap(0.088, 0.36, Vector3(0.0, 0.0, 0.18), boots, Vector3.ONE, Vector3(PI * 0.5, 0.0, 0.0)))
	shin.add_child(_cap(0.082, 0.24, Vector3(0.0, -0.05, 0.35), boots, Vector3(1.05, 1.35, 0.85)))
	rig.add_child(shin)
	return [thigh, shin]

static func _build_head(skin: Material, hair: Material) -> Node3D:
	var head := Node3D.new(); head.position = Vector3(0.0, 0.90, 0.02)
	head.add_child(_sph(0.155, Vector3.ZERO, skin, Vector3(0.92, 1.14, 1.02)))
	head.add_child(_sph(0.162, Vector3(0.0, 0.035, -0.015), hair, Vector3(0.96, 1.08, 1.05)))
	head.add_child(_cap(0.024, 0.07, Vector3(0.0, -0.01, 0.155), skin, Vector3.ONE, Vector3(-0.25, 0.0, 0.0)))
	var eye_w := _mat(Color(0.96, 0.96, 0.96), 0.2, 0.0)
	var pupil := _mat(Color(0.12, 0.16, 0.22), 0.1, 0.0)
	for sx in [-1.0, 1.0]:
		head.add_child(_sph(0.023, Vector3(sx * 0.052, 0.02, 0.138), eye_w, Vector3(1.1, 0.8, 0.7)))
		head.add_child(_sph(0.013, Vector3(sx * 0.052, 0.02, 0.151), pupil, Vector3.ONE))
		head.add_child(_box(Vector3(0.052, 0.014, 0.02), Vector3(sx * 0.052, 0.046, 0.145), hair))
	head.add_child(_cap(0.085, 0.16, Vector3(0.0, -0.09, 0.055), hair, Vector3(1.15, 0.85, 0.95)))
	return head

static func _build_arm(rig: Node3D, sleeve: Material, skin: Material, glove: Material) -> Array[Node3D]:
	var u := Node3D.new()
	u.add_child(_sph(0.095, Vector3.ZERO, sleeve, Vector3.ONE))
	u.add_child(_cap(0.082, rig.UPPER_LEN, Vector3(0.0, 0.0, rig.UPPER_LEN * 0.5), sleeve, Vector3.ONE, Vector3(PI * 0.5, 0.0, 0.0)))
	u.add_child(_sph(0.075, Vector3(0.0, 0.0, rig.UPPER_LEN), skin, Vector3.ONE))
	rig.add_child(u)
	var f := Node3D.new()
	var skin_len: float = rig.FORE_LEN - 0.12
	f.add_child(_cap(0.068, skin_len, Vector3(0.0, 0.0, skin_len * 0.5), skin, Vector3.ONE, Vector3(PI * 0.5, 0.0, 0.0)))
	f.add_child(_sph(0.078, Vector3(0.0, 0.0, rig.FORE_LEN - 0.04), glove, Vector3(0.85, 1.05, 1.25)))
	rig.add_child(f)
	return [u, f]

static func _mat(col: Color, rough: float, met: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = col; m.roughness = rough; m.metallic = met; return m

static func _sph(r: float, pos: Vector3, mat: Material, sc: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; s.radial_segments = 16; s.rings = 10; s.material = mat
	mi.mesh = s; mi.position = pos; mi.scale = sc; return mi

static func _cap(r: float, h: float, pos: Vector3, mat: Material, sc: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var c := CapsuleMesh.new(); c.radius = r; c.height = maxf(h, r * 2.02); c.radial_segments = 14; c.material = mat
	mi.mesh = c; mi.position = pos; mi.scale = sc; mi.rotation = rot; return mi

static func _cyl(rt: float, rb: float, h: float, pos: Vector3, mat: Material, sc: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = rt; c.bottom_radius = rb; c.height = h; c.radial_segments = 16; c.material = mat
	mi.mesh = c; mi.position = pos; mi.scale = sc; return mi

static func _box(sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = sz; b.material = mat; mi.mesh = b; mi.position = pos; return mi
