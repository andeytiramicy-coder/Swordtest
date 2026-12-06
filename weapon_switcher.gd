class_name WeaponSwitcher
extends Node

var owner_body: CharacterBody3D
var sword: RigidBody3D
var shield: OffhandShield
var current_weapon: String = "sword"

func setup(body: CharacterBody3D, target_sword: RigidBody3D) -> void:
	owner_body = body
	sword = target_sword
	shield = OffhandShield.new()
	shield.name = "OffhandShield"
	owner_body.get_parent().add_child(shield)
	shield.setup(owner_body, sword)
	shield.visible = false
	equip("sword")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1: equip("hands" if current_weapon == "sword" else "sword")
			KEY_2: equip("hands" if current_weapon == "axe" else "axe")
			KEY_3: equip("hands" if current_weapon == "spear" else "spear")
			KEY_4: equip("hands" if current_weapon == "shield" else "shield")
			KEY_5: equip("hands")

func equip(weapon_type: String) -> void:
	if not is_instance_valid(sword):
		return
	current_weapon = weapon_type
	var is_hands: bool = weapon_type == "hands"
	if "force_holster" in sword:
		sword.force_holster = is_hands

	if is_instance_valid(shield):
		var use_shield: bool = weapon_type == "shield"
		shield.visible = use_shield
		shield.collision_layer = 2 if use_shield else 0

	if is_hands:
		print("✋ Пустые руки (ПКМ — стройка)")
		return

	WeaponPresets.apply_preset(weapon_type, sword.data)
	sword.mass = sword.data.blade_mass
	if is_instance_valid(sword.grip_module):
		sword.grip_module.reset_balance()

	for child in sword.get_children():
		if child is SwordVisual:
			child.set_weapon_type(weapon_type)
		elif child is CollisionShape3D and child.shape is BoxShape3D:
			var len_z: float = sword.data.blade_length
			child.shape.size = Vector3(0.32, 0.42, len_z)
			child.position.z = len_z * 0.48
	print("⚔️ Оружие: ", weapon_type.to_upper())
