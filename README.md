# ⚔️ Swordtest — Физическое фехтование в духе Half Sword (Godot 4)

3D Action / Sandbox прототип на **Godot 4** (GL Compatibility) с физическим управлением холодным оружием на базе `RigidBody3D`, расчётом урона от реальной инерции клинка, системой парирования, расчленения и процедурным открытым миром с автономными NPC.

---

## ✨ Боевая система и ключевые механики

- **Физика и вес клинка (`physics_sword.gd`, `hand_lever_physics.gd`)**:
  - Меч реализован как полноценное физическое тело (`RigidBody3D`), управляемое пружинно-демпферной моделью (`stiffness`, `damping`) за курсором мыши в радиусе досягаемости (`max_reach`).
  - **Урон от импульса (Half Sword style)** — повреждения наносятся только при достижении порога скорости взмаха (`min_hit_speed`); сила удара и отбрасывающий импульс рассчитываются из реальной линейной скорости клинка (`impact_speed * damage_multiplier`).
  - **Hitstop** — кратковременное замедление времени (`Engine.time_scale`) при попадании для ощущения тяжести удара.
- **Защита и парирование (`block_parry.gd`, `offhand_shield.gd`)** — активное блокирование щитом и отражение атак противника.
- **Расчленение и процедурные бойцы (`dismember_component.gd`, `fighter_rig.gd`, `human_mesh_builder.gd`, `leg_ik_helper.gd`)** — процедурная генерация персонажей с инверсной кинематикой ног (IK) и отсечением конечностей при сильных ударах.
- **ИИ противников и симуляция NPC (`enemy.gd`, `enemy_ai_states.gd`, `npc_autonomy.gd`, `npc_navigator.gd`)** — конечный автомат боевых состояний врагов и автономное поведение мирных жителей.
- **Арена и открытый мир (`arena_level.gd`, `open_world_level.gd`, `castle_builder.gd`, `choppable_tree.gd`, `diggable_terrain.gd`)** — тренировочная арена со стойками оружия и открытый мир со строительством, рубкой деревьев и копанием террейна.

---

## 🏗 Структура проекта

```text
Swordtest/
├── project.godot             # Конфигурация Godot 4 (GL Compatibility)
├── game_manager.tscn / .gd   # Главная сцена, переключение режимов и менеджер игры
├── main_menu.gd              # Главное меню
├── player.gd                 # Контроллер игрока, движение и взаимодействие с миром
├── player_combat_sync.gd     # Синхронизация стойки игрока с физическим оружием
├── movement_abilities.gd     # Рывки, уклонения и способности передвижения
├── dual_stick_input.gd       # Поддержка управления с геймпада / двух стиков
├── action_hotkeys.gd         # Быстрые клавиши действий и инвентаря
├── physics_sword.gd          # Физический меч (пружинная тяга, урон от скорости, hitstop)
├── hand_lever_physics.gd     # Физика рычага рук и двуручного хвата
├── block_parry.gd            # Логика блоков и парирования
├── offhand_shield.gd         # Щит в левой руке
├── combat_choreography.gd    # Постановка боевых анимаций и выпадов
├── dismember_component.gd    # Система расчленения при критическом уроне
├── health_component.gd       # Компонент здоровья и получения урона
├── enemy.gd / enemy_ai_states.gd # Боевой ИИ врагов и машина состояний
├── fighter_rig.gd / leg_ik_helper.gd # Процедурный скелет и инверсная кинематика ног
├── human_mesh_builder.gd     # Генератор 3D-мешей персонажей
├── arena_level.gd / arena_props.gd / arena_racks.gd # Боевая арена и оружейные стойки
├── open_world_level.gd       # Открытый мир
├── castle_builder.gd / furniture_factory.gd # Генерация замков и интерьера
├── choppable_tree.gd / diggable_terrain.gd / nature_spawner.gd # Интерактивная природа
├── npc_autonomy.gd / npc_navigator.gd / npc_sim_data.gd # Симуляция и навигация NPC
├── follow_camera.gd / camera_view_helper.gd # Следящая камера
└── hud_ui.gd / hud_bottom_bar.gd # Интерфейс игрока, панель быстрого доступа и ресурсы
```

---

## 🚀 Запуск проекта

1. Установите **Godot Engine 4.3+** (используется рендерер `GL Compatibility`).
2. Откройте Godot Project Manager, нажмите **Import** и укажите `project.godot`.
3. Нажмите **F5** для запуска стартовой сцены `res://game_manager.tscn`.

## 📂 Архитектура проекта

```text
Swordtest/
├── __godot_dir.txt
├── __godot_paths.txt
├── __import.txt
├── __import_exit.txt
├── __run.txt
├── __ver.txt
├── action_hotkeys.gd
├── arena_level.gd
├── arena_props.gd
├── arena_racks.gd
├── block_parry.gd
├── build_stamp.gd
├── camera_view_helper.gd
├── castle_builder.gd
├── choppable_tree.gd
├── combat_choreography.gd
├── diggable_terrain.gd
├── dismember_component.gd
├── dual_stick_input.gd
├── enemy.gd
├── enemy_ai_states.gd
├── fighter_rig.gd
├── follow_camera.gd
├── furniture_factory.gd
├── game_cover.html
├── game_manager.gd
├── game_manager.tscn
├── godot_path.cache
├── hand_lever_physics.gd
├── health_component.gd
├── hud_bottom_bar.gd
├── hud_ui.gd
├── human_mesh_builder.gd
├── leg_ik_helper.gd
├── main_menu.gd
├── movement_abilities.gd
├── nature_spawner.gd
├── npc_autonomy.gd
├── npc_navigator.gd
├── npc_sim_data.gd
├── offhand_shield.gd
├── open_world_level.gd
├── physics_sword.gd
├── player.gd
├── player_combat_sync.gd
├── player_inventory.gd
├── player_resources.gd
├── procedural_textures.gd
├── procedural_world.gd
├── project.godot
├── README.md
├── resource_item.gd
├── rig_ik_helper.gd
├── rmb_navigator.gd
├── rust_build_system.gd
├── sims_build_catalog.gd
├── stick_visuals.gd
├── sword.gd
├── sword_combat.gd
├── sword_data.gd
├── sword_grip.gd
├── sword_joint_drive.gd
├── sword_sheathe_helper.gd
├── sword_stance_helper.gd
├── sword_stuck_helper.gd
├── sword_trail.gd
├── sword_vfx.gd
├── sword_visual.gd
├── terrain_block_mesh.gd
├── touch_stick_helper.gd
├── villager_dialogue_ui.gd
├── villager_npc.gd
├── voxel_debris_spawner.gd
├── voxel_weight_helper.gd
├── wc3_command_grid.gd
├── wc3_portrait.gd
├── weapon_presets.gd
├── weapon_stand.gd
├── weapon_switcher.gd
├── wild_animal.gd
├── world_chunk.gd
├── world_noise_helper.gd
└── имя_файла.gd
```
