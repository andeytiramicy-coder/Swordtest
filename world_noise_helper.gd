class_name WorldNoiseHelper
extends RefCounted

var _base_noise := FastNoiseLite.new()
var _hill_noise := FastNoiseLite.new()

func setup(world_seed: int) -> void:
	_base_noise.seed = world_seed
	_base_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_base_noise.frequency = 0.012
	_base_noise.fractal_octaves = 3
	_base_noise.fractal_gain = 0.45

	_hill_noise.seed = world_seed + 1337
	_hill_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	_hill_noise.frequency = 0.008
	_hill_noise.fractal_octaves = 2

func get_surface_y(gx: int, gz: int) -> int:
	var dist_spawn: float = Vector2(gx, gz).length()
	var spawn_flat: float = smoothstep(6.0, 18.0, dist_spawn)
	var base_v: float = _base_noise.get_noise_2d(float(gx), float(gz))
	var hill_v: float = maxf(0.0, _hill_noise.get_noise_2d(float(gx), float(gz)) - 0.35) * 9.0
	# Широкие равнины (0..1) с редкими плавными возвышенностями
	var plain_h: float = base_v * 1.45 + hill_v
	return clampi(roundi(plain_h * spawn_flat), -2, 6)

func get_block_type(gx: int, gy: int, gz: int, top_y: int) -> String:
	if gy == top_y:
		if top_y <= -2:
			return "sand"
		if top_y >= 5:
			return "stone"
		return "grass"
	if gy >= top_y - 2 and top_y > -2 and top_y < 5:
		return "dirt"
	if absi(gx * 17 + gz * 31 + gy * 13) % 9 == 0:
		return "ore"
	return "stone"

func is_plain_flat(gx: int, gz: int) -> bool:
	var h0: int = get_surface_y(gx, gz)
	if h0 < 0 or h0 > 2:
		return false
	for dx in [-3, 3]:
		for dz in [-3, 3]:
			if absi(get_surface_y(gx + dx, gz + dz) - h0) > 1:
				return false
	return true

func has_house_at(gx: int, gz: int) -> bool:
	if Vector2(gx, gz).length() < 8.0:
		return false
	if posmod(gx, 24) != 10 or posmod(gz, 24) != 10:
		return false
	return is_plain_flat(gx, gz)

func has_tree_at(gx: int, gz: int, top_y: int) -> bool:
	if top_y < 0 or top_y > 4 or Vector2(gx, gz).length() < 6.0:
		return false
	# Не ставим деревья прямо на площадках домиков
	if absi(posmod(gx, 24) - 10) <= 5 and absi(posmod(gz, 24) - 10) <= 5:
		return false
	var h: int = absi(gx * 73856093 ^ gz * 19349663) % 100
	return h < 2
