class_name WeaponPresets
extends RefCounted

static func apply_preset(weapon_type: String, data: SwordData) -> void:
	match weapon_type:
		"axe":
			data.blade_mass = 5.2
			data.blade_length = 2.0
			data.torque_power = 175.0
			data.max_torque = 280.0
			data.damage_mult = 4.6
			data.max_damage = 95
			data.max_knockback = 25.0
			data.thrust_reach = 0.45
			data.normal_yaw_angle_deg = 80.0
		"spear":
			data.blade_mass = 2.8
			data.blade_length = 3.1
			data.torque_power = 190.0
			data.max_torque = 260.0
			data.damage_mult = 3.1
			data.max_damage = 65
			data.max_knockback = 16.0
			data.thrust_reach = 1.15
			data.thrust_hit_speed = 11.5
			data.normal_yaw_angle_deg = 52.0
		"shield":
			data.blade_mass = 3.1
			data.blade_length = 2.1
			data.torque_power = 215.0
			data.max_torque = 300.0
			data.damage_mult = 3.2
			data.max_damage = 60
			data.max_knockback = 18.0
			data.thrust_reach = 0.65
			data.normal_yaw_angle_deg = 78.0
		_:
			data.blade_mass = 3.6
			data.blade_length = 2.48
			data.torque_power = 205.0
			data.max_torque = 310.0
			data.damage_mult = 3.4
			data.max_damage = 65
			data.max_knockback = 19.0
			data.thrust_reach = 0.70
			data.thrust_hit_speed = 8.8
			data.normal_yaw_angle_deg = 84.0
