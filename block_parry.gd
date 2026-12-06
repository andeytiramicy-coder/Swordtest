class_name BlockParry
extends Node

var body: CharacterBody3D
var is_blocking: bool = false
var _parry_window: float = 0.0

func setup(owner_body: CharacterBody3D) -> void:
	body = owner_body

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.physical_keycode == KEY_Q and not event.echo:
		if event.pressed:
			_parry_window = 0.25
			is_blocking = true
		else:
			is_blocking = false

func _process(delta: float) -> void:
	if _parry_window > 0.0:
		_parry_window -= delta
	is_blocking = Input.is_physical_key_pressed(KEY_Q)

func evaluate_incoming_hit(dmg: int, hit_dir: Vector3, attacker_sword: Node) -> String:
	if not is_blocking or not is_instance_valid(body):
		return "none"

	var fwd: Vector3 = body.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()

	var inc: Vector3 = hit_dir
	inc.y = 0.0
	inc = (-fwd) if inc.length() < 0.05 else inc.normalized()

	if (-inc).dot(fwd) < 0.25:
		return "none"

	# Попал в тайминг нажатия Q (первые 0.25 сек) — идеальное парирование без траты стамины!
	if _parry_window > 0.0:
		_parry_window = 0.0
		if is_instance_valid(attacker_sword) and attacker_sword.has_method("apply_deflection"):
			attacker_sword.apply_deflection(body.global_position + fwd * 0.9 + Vector3.UP, 15.0)
		print("✨ ИДЕАЛЬНОЕ ПАРИРОВАНИЕ (Q)!")
		return "parry"

	# Удержание Q — глухой блок за стамину
	var res = body.get("resources")
	var cost: float = float(dmg) * 0.85
	if is_instance_valid(res) and res.spend_stamina(cost):
		if is_instance_valid(attacker_sword) and attacker_sword.has_method("apply_deflection"):
			attacker_sword.apply_deflection(body.global_position + fwd * 0.8 + Vector3.UP, 8.0)
		print("🛡️ ГЛУХОЙ БЛОК (Q) (-%d стамины)" % int(cost))
		return "block"

	print("💥 ПРОБИТИЕ БЛОКА!")
	return "break"
