class_name ProceduralTextures
extends RefCounted

static var _cache: Dictionary = {}

static func get_material(mat_type: String) -> StandardMaterial3D:
	if _cache.has(mat_type):
		return _cache[mat_type]
	var mat := _build_material(mat_type)
	_cache[mat_type] = mat
	return mat

static func _build_material(mat_type: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.65, 0.65, 0.65)

	var noise := FastNoiseLite.new()
	noise.seed = hash(mat_type) + 42

	var c_low: Color
	var c_high: Color
	var bump_strength: float = 2.2

	match mat_type:
		"stone":
			noise.noise_type = FastNoiseLite.TYPE_CELLULAR
			noise.frequency = 0.085
			noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
			c_low = Color(0.24, 0.25, 0.28)
			c_high = Color(0.52, 0.54, 0.58)
			mat.roughness = 0.84
			bump_strength = 3.2
		"wood":
			noise.noise_type = FastNoiseLite.TYPE_PERLIN
			noise.frequency = 0.045
			noise.fractal_octaves = 4
			c_low = Color(0.24, 0.14, 0.07)
			c_high = Color(0.56, 0.36, 0.18)
			mat.roughness = 0.78
			bump_strength = 2.5
		"grass":
			noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
			noise.frequency = 0.12
			noise.fractal_octaves = 3
			c_low = Color(0.14, 0.32, 0.11)
			c_high = Color(0.29, 0.54, 0.21)
			mat.roughness = 0.90
			bump_strength = 1.8
		"ore":
			noise.noise_type = FastNoiseLite.TYPE_CELLULAR
			noise.frequency = 0.09
			c_low = Color(0.32, 0.30, 0.28)
			c_high = Color(0.98, 0.78, 0.22)
			mat.metallic = 0.72
			mat.roughness = 0.36
			mat.emission_enabled = true
			mat.emission = Color(0.45, 0.32, 0.05)
			mat.emission_energy_multiplier = 0.35
			bump_strength = 3.0
		"leaves":
			noise.noise_type = FastNoiseLite.TYPE_CELLULAR
			noise.frequency = 0.16
			c_low = Color(0.11, 0.28, 0.10)
			c_high = Color(0.24, 0.52, 0.19)
			mat.roughness = 0.82
			bump_strength = 2.0
		_:
			noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
			noise.frequency = 0.09
			noise.fractal_octaves = 4
			c_low = Color(0.22, 0.14, 0.08)
			c_high = Color(0.46, 0.31, 0.18)
			mat.roughness = 0.92
			bump_strength = 2.4

	var size: int = 96
	var albedo_img := Image.create(size, size, false, Image.FORMAT_RGB8)
	var height_img := Image.create(size, size, false, Image.FORMAT_RF)

	for y in range(size):
		for x in range(size):
			var nx: float = float(x) * (0.35 if mat_type == "wood" else 1.0)
			var ny: float = float(y) * (2.4 if mat_type == "wood" else 1.0)
			var n: float = clampf((noise.get_noise_2d(nx, ny) + 1.0) * 0.5, 0.0, 1.0)
			if mat_type == "stone":
				n = smoothstep(0.08, 0.65, n)
			albedo_img.set_pixel(x, y, c_low.lerp(c_high, n))
			height_img.set_pixel(x, y, Color(n, n, n))

	height_img.bump_map_to_normal_map(bump_strength)
	mat.albedo_texture = ImageTexture.create_from_image(albedo_img)
	mat.normal_enabled = true
	mat.normal_texture = ImageTexture.create_from_image(height_img)
	return mat
