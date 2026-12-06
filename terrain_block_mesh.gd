class_name TerrainBlockMesh
extends RefCounted

static var _cached_box: BoxMesh
static var _cached_small_box: BoxMesh

static func get_box_mesh(small: bool = false) -> BoxMesh:
	if small:
		if not _cached_small_box:
			_cached_small_box = BoxMesh.new()
			_cached_small_box.size = Vector3.ONE * 0.25
		return _cached_small_box
	if not _cached_box:
		_cached_box = BoxMesh.new()
		_cached_box.size = Vector3.ONE * 1.002
	return _cached_box

static func build_surface_mesh(gx: int, gy: int, gz: int, noise: WorldNoiseHelper) -> ArrayMesh:
	var h_c: float = float(gy)
	var h_nx: float = float(noise.get_surface_y(gx - 1, gz))
	var h_px: float = float(noise.get_surface_y(gx + 1, gz))
	var h_nz: float = float(noise.get_surface_y(gx, gz - 1))
	var h_pz: float = float(noise.get_surface_y(gx, gz + 1))

	var c00: float = _shared_corner(h_c, h_nx, h_nz, float(noise.get_surface_y(gx - 1, gz - 1)))
	var c10: float = _shared_corner(h_c, h_px, h_nz, float(noise.get_surface_y(gx + 1, gz - 1)))
	var c01: float = _shared_corner(h_c, h_nx, h_pz, float(noise.get_surface_y(gx - 1, gz + 1)))
	var c11: float = _shared_corner(h_c, h_px, h_pz, float(noise.get_surface_y(gx + 1, gz + 1)))

	var min_n: float = minf(minf(h_nx, h_px), minf(h_nz, h_pz))
	var bot: float = minf(-3.0, (min_n - h_c) - 3.0)

	var t00 := Vector3(-0.5, c00, -0.5)
	var t10 := Vector3(0.5, c10, -0.5)
	var t01 := Vector3(-0.5, c01, 0.5)
	var t11 := Vector3(0.5, c11, 0.5)

	var b00 := Vector3(-0.5, bot, -0.5)
	var b10 := Vector3(0.5, bot, -0.5)
	var b01 := Vector3(-0.5, bot, 0.5)
	var b11 := Vector3(0.5, bot, 0.5)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Лицевой обход по часовой стрелке (нормали строго наружу и вверх)
	_add_quad(st, t00, t10, t11, t01)
	_add_quad(st, t01, t11, b11, b01)
	_add_quad(st, t10, t00, b00, b10)
	_add_quad(st, t00, t01, b01, b00)
	_add_quad(st, t11, t10, b10, b11)

	st.generate_normals()
	return st.commit()

static func _shared_corner(h0: float, h1: float, h2: float, h3: float) -> float:
	var avg: float = (h0 + h1 + h2 + h3) * 0.25
	return avg - h0 + 0.5

static func _add_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	st.add_vertex(a); st.add_vertex(b); st.add_vertex(c)
	st.add_vertex(a); st.add_vertex(c); st.add_vertex(d)
