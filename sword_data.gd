class_name SwordData
extends Resource

@export_group("Физика, вес и инерция клинка")
@export var blade_mass: float = 3.8
@export var blade_length: float = 2.48
@export var floor_clearance: float = 0.18
@export var inertia_stiffness: float = 21.0
@export var inertia_damping: float = 3.2
@export var max_swing_accel: float = 25.0
@export var torque_power: float = 185.0
@export var max_torque: float = 290.0
@export var angular_damping: float = 2.6
@export var gravity_sag_deg: float = 8.0

@export_group("Комбо, пауза и возврат на исходную")
@export var combo_hold_delay: float = 0.55
@export var guard_return_speed: float = 3.6
@export var recovery_braking: float = 8.5
@export var wide_slash_speed_thresh: float = 1100.0
@export var normal_yaw_angle_deg: float = 84.0
@export var wide_yaw_angle_deg: float = 125.0

@export_group("Тычок (укол по тапу)")
@export var thrust_reach: float = 0.70
@export var thrust_duration: float = 0.24
@export var thrust_hit_speed: float = 8.8

@export_group("Управление вектором силы")
@export var horizontal_sensitivity: float = 0.0055
@export var vertical_sensitivity: float = 0.0055
@export var follow_through_boost: float = 0.20
@export var max_up_angle_deg: float = 65.0
@export var max_down_angle_deg: float = 45.0
@export var hand_arc_width: float = 0.56

@export_group("Урон и отбрасывание")
@export var min_hit_speed: float = 3.6
@export var damage_mult: float = 3.4
@export var max_damage: int = 65
@export var max_knockback: float = 19.0

@export_group("Парирование, отскок и плотность")
@export var parry_recoil_speed: float = 7.5
@export var stone_recoil_speed: float = 6.2
@export var wood_cut_slowdown: float = 0.65
@export var stuck_pull_resistance: float = 140.0

@export_group("Баланс и анимация ножен")
@export var gravity_drop_speed: float = 15.0
@export var max_drop_angle_deg: float = 60.0
@export var sheathe_delay: float = 0.85
@export var sheathe_anim_duration: float = 0.45
@export var draw_anim_duration: float = 0.28
