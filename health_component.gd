class_name HealthComponent
extends Node

signal died
signal damaged(amount: int, current_hp: int)
signal health_changed(current_hp: int, max_hp: int)
signal stamina_changed(current_stamina: float, max_stamina: float, is_exhausted: bool)

@export var max_hp: int = 100
@export var max_stamina: float = 100.0
@export var stamina_regen_rate: float = 24.0
@export var stamina_regen_delay: float = 0.75

var current_hp: int = 100
var current_stamina: float = 100.0
var is_exhausted: bool = false
var knockback_vel: Vector3 = Vector3.ZERO

var _regen_delay_timer: float = 0.0
var _invuln_timer: float = 0.0

func _ready() -> void:
	current_hp = max_hp
	current_stamina = max_stamina
	health_changed.emit(current_hp, max_hp)
	stamina_changed.emit(current_stamina, max_stamina, is_exhausted)

func _physics_process(delta: float) -> void:
	knockback_vel = knockback_vel.move_toward(Vector3.ZERO, 30.0 * delta)

	if _invuln_timer > 0.0:
		_invuln_timer -= delta

	if _regen_delay_timer > 0.0:
		_regen_delay_timer -= delta
	elif current_stamina < max_stamina:
		current_stamina = minf(current_stamina + stamina_regen_rate * delta, max_stamina)
		if is_exhausted and current_stamina >= max_stamina * 0.30:
			is_exhausted = false
		stamina_changed.emit(current_stamina, max_stamina, is_exhausted)

func grant_invulnerability(duration: float) -> void:
	_invuln_timer = maxf(_invuln_timer, duration)

func apply_hit(dmg: int, impulse: Vector3) -> void:
	if _invuln_timer > 0.0 or current_hp <= 0:
		return

	current_hp = maxi(current_hp - dmg, 0)
	knockback_vel = impulse
	damaged.emit(dmg, current_hp)
	health_changed.emit(current_hp, max_hp)
	if current_hp <= 0:
		died.emit()

func consume_stamina(amount: float) -> bool:
	if amount <= 0.0:
		return not is_exhausted
	if is_exhausted or current_stamina <= 0.1:
		return false

	current_stamina = maxf(current_stamina - amount, 0.0)
	_regen_delay_timer = stamina_regen_delay
	if current_stamina <= 0.01:
		is_exhausted = true
	stamina_changed.emit(current_stamina, max_stamina, is_exhausted)
	return true
