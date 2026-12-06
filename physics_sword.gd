extends RigidBody3D

@export_group("Физика и вес меча")
@export var stiffness: float = 180.0      # Сила пружины (насколько резко меч летит за мышкой)
@export var damping: float = 18.0         # Гашение колебаний (чтобы не болтался как сопля)
@export var rotation_speed: float = 25.0  # Скорость разворота острия от игрока
@export var max_reach: float = 2.8        # Максимальная длина руки/меча от игрока

@export_group("Урон от инерции (как в Half Sword)")
@export var min_hit_speed: float = 6.0    # Минимальная скорость взмаха для нанесения урона
@export var damage_multiplier: float = 2.5

@export var player: Node3D # Перетащи сюда ноду Игрока в инспекторе!

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if not player:
		return

	# 1. Получаем позицию мышки в 3D-мире на высоте игрока
	var mouse_3d := _get_mouse_world_pos()
	if mouse_3d == Vector3.ZERO:
		return

	# 2. Ограничиваем дистанцию меча вокруг игрока (радиус руки)
	var to_mouse := mouse_3d - player.global_position
	to_mouse.y = 0
	if to_mouse.length() > max_reach:
		to_mouse = to_mouse.normalized() * max_reach

	var target_pos := player.global_position + to_mouse + Vector3(0, 1.0, 0) # +1.0 по Y — высота рук

	# 3. ФИЗИКА ПРУЖИНЫ: толкаем меч к целевой точке силой, а не телепортом!
	var displacement := target_pos - global_position
	var spring_force := (displacement * stiffness) - (linear_velocity * damping)
	apply_central_force(spring_force)

	# 4. Разворачиваем острие меча строго ОТ игрока в сторону курсора
	var look_dir := (global_position - player.global_position)
	look_dir.y = 0
	if look_dir.length() > 0.1:
		var target_angle := atan2(look_dir.x, look_dir.z)
		var current_angle := global_rotation.y
		var angle_diff := wrapf(target_angle - current_angle, -PI, PI)
		angular_velocity.y = angle_diff * rotation_speed

func _get_mouse_world_pos() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return Vector3.ZERO
	
	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_pos)
	var ray_dir := camera.project_ray_normal(mouse_pos)
	
	# Пересекаем луч камеры с горизонтальной плоскостью на уровне игрока
	var plane := Plane(Vector3.UP, player.global_position.y)
	var intersection = plane.intersects_ray(ray_origin, ray_dir)
	return intersection if intersection != null else Vector3.ZERO

func _on_body_entered(body: Node) -> void:
	if body == player:
		return

	# Считаем реальную физическую скорость клинка в момент удара!
	var impact_speed := linear_velocity.length()

	# Если ты просто медленно ткнул врага — урона нет (чистый Half Sword!)
	if impact_speed < min_hit_speed:
		return

	var damage := int(impact_speed * damage_multiplier)
	var hit_impulse := linear_velocity.normalized() * impact_speed * 1.5

	if body.has_method("take_hit"):
		body.take_hit(damage, hit_impulse)
		_trigger_hitstop(0.05)

func _trigger_hitstop(duration: float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration * 0.05).timeout
	Engine.time_scale = 1.0
