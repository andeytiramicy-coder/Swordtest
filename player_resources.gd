class_name PlayerResources
extends Node

var max_stamina: float = 100.0
var stamina: float = 100.0
var max_mana: float = 100.0
var mana: float = 100.0

var stamina_regen: float = 18.0
var mana_regen: float = 8.0

func _process(delta: float) -> void:
	stamina = minf(stamina + stamina_regen * delta, max_stamina)
	mana = minf(mana + mana_regen * delta, max_mana)

func spend_stamina(amount: float) -> bool:
	if stamina < amount:
		return false
	stamina -= amount
	return true

func drain_stamina(amount: float) -> bool:
	if stamina <= 1.0:
		return false
	stamina = maxf(stamina - amount, 0.0)
	return true

func spend_mana(amount: float) -> bool:
	if mana < amount:
		return false
	mana -= amount
	return true
