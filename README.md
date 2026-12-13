# ⚔️ Swordtest — 3D Action / Sandbox с физическим боем на Godot 4

![Godot 4](https://shields.io)
![GDScript](https://shields.io)
![3D Physics](https://shields.io)

3D Action / Sandbox прототип на игровом движке **Godot 4** (GL Compatibility) с физическим управлением холодным оружием на базе `RigidBody3D`, расчётом урона от реальной инерции клинка, системой активного парирования, процедурной генерацией гуманоидных персонажей с инверсной кинематикой (IK) и симуляцией жизни NPC.

---

### ✨ Ключевые возможности

* **🗡 Физическое управление клинком (`physics_sword.gd` + `dual_stick_input.gd`):**
  * Прямой контроль траектории и угла удара клинка на `RigidBody3D` без заскриптованных анимаций.
  * Расчёт урона и импульса от реальной линейной и угловой скорости удара в момент столкновения.
* **🛡 Система парирования, щитов и расчленения (`block_parry.gd` + `dismember_component.gd`):**
  * Физические столкновения клинков, отбив ударов щитом (`offhand_shield.gd`) и отсечение конечностей при критическом импульсе.
* **🦴 Процедурный риг и IK (`fighter_rig.gd` + `leg_ik_helper.gd` + `human_mesh_builder.gd`):**
  * Генерация 3D-моделей бойцов и процедурная инверсная кинематика ног при движении по неровному рельефу.
* **🏰 Открытый мир, строительство и ИИ (`open_world_level.gd` + `castle_builder.gd` + `npc_autonomy.gd`):**
  * Деформируемый ландшафт (`diggable_terrain.gd`), рубка деревьев, строительство укреплений и автономный распорядок NPC.

---

### ⚡ Запуск проекта

1. **Клонируйте репозиторий:**
   git clone https://github.com

2. **Откройте в Godot 4:**
   Запустите **Godot 4.2+**, нажмите **Import**, выберите файл `project.godot` из папки `Swordtest` и нажмите **F5**.

---

### 👤 Автор

* **Разработчик:** Иван ([https://github.com](https://github.com))
* **Telegram для связи:** [@aoriastra](https://t.me)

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
