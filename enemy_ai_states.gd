class_name EnemyAiStates
extends RefCounted

static func step(enemy: CharacterBody3D, dir: Vector3, right: Vector3, dist: float, delta: float) -> void:
	match enemy.current_state:
		0: # APPROACH
			enemy.velocity.x = dir.x * enemy.speed
			enemy.velocity.z = dir.z * enemy.speed
			enemy.sword.target_world_pos = enemy.global_position + dir * 2.0 + right * 0.5
			if dist < 3.2:
				enemy.current_state = 1
				enemy.state_timer = randf_range(0.5, 1.1)
		1: # GUARD
			var strafe: Vector3 = right * enemy.slash_side * (enemy.speed * 0.6) + dir * (dist - 2.8) * 3.0
			enemy.velocity.x = strafe.x
			enemy.velocity.z = strafe.z
			enemy.sword.target_world_pos = enemy.global_position + dir * 2.2
			if enemy.state_timer <= 0.0:
				enemy.slash_side = -enemy.slash_side
				enemy.current_state = 2
				enemy.state_timer = 0.45
		2: # WINDUP
			enemy.velocity.x = move_toward(enemy.velocity.x, 0.0, enemy.speed * 5.0 * delta)
			enemy.velocity.z = move_toward(enemy.velocity.z, 0.0, enemy.speed * 5.0 * delta)
			enemy.sword.target_world_pos = enemy.global_position + (right * enemy.slash_side * 2.5) - (dir * 0.5)
			if enemy.state_timer <= 0.0:
				enemy.current_state = 3
				enemy.state_timer = 0.35
		3: # SLASH
			enemy.velocity.x = dir.x * (enemy.speed * 1.4)
			enemy.velocity.z = dir.z * (enemy.speed * 1.4)
			enemy.sword.target_world_pos = enemy.global_position + (dir * 2.5) - (right * enemy.slash_side * 2.5)
			if enemy.state_timer <= 0.0:
				enemy.current_state = 0
				enemy.state_timer = 0.4
