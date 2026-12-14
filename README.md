# ⚔️ Swordtest — 3D Physics Action & Sandbox Prototype

[![Godot Engine](https://shields.io)](https://godotengine.org)
[![GDScript](https://shields.io)](https://godotengine.org)
[![Physics](https://shields.io)]()

[🇷🇺 Русская версия (README.ru.md)](README.ru.md)

**Swordtest** is an experimental 3D Action & Sandbox prototype built on **Godot 4** using strictly typed **GDScript**. The core of the project revolves around **RigidBody3D physics-driven sword combat**, active parrying, limb dismemberment, procedural humanoid rigs with inverse kinematics, and interactive sandbox environments.

---

## 🎮 Key Features

### ⚔️ RigidBody3D Physics Combat System
- **Active Physics Weapon (`physics_sword.gd`, `hand_lever_physics.gd`):** Momentum-based blade handling driven by physical forces and lever torque rather than canned hitboxes.
- **Blocking, Parrying & Shields (`block_parry.gd`, `offhand_shield.gd`):** Directional weapon clashes, active parry windows, and off-hand shield deflection.
- **Choreography & Sync (`combat_choreography.gd`, `player_combat_sync.gd`):** Smooth blending between player input, physical swing trajectories, and stance transitions.
- **Dismemberment & Health (`dismember_component.gd`, `health_component.gd`):** Impact-based damage calculation with dynamic limb severing.

### 🧍 Procedural Character Rig & AI
- **Procedural Humanoid & IK (`fighter_rig.gd`, `human_mesh_builder.gd`, `leg_ik_helper.gd`):** Runtime-constructed character meshes with procedural leg inverse kinematics for grounded foot placement.
- **Enemy AI & NPC Autonomy (`enemy.gd`, `enemy_ai_states.gd`, `npc_autonomy.gd`, `npc_navigator.gd`):** State-machine combat opponents alongside autonomous open-world NPCs with navigation and simulation data (`npc_sim_data.gd`).

### 🌍 Interactive Sandbox & World Building
- **Arena & Open World (`arena_level.gd`, `open_world_level.gd`):** Switchable combat testing arenas (`arena_props.gd`, `arena_racks.gd`) and expansive open-world terrain.
- **Destructible & Modifiable Environment (`choppable_tree.gd`, `diggable_terrain.gd`, `nature_spawner.gd`):** Chop down trees for wood, deform/dig terrain, and explore procedurally populated nature.
- **Base & Castle Construction (`castle_builder.gd`, `build_stamp.gd`, `furniture_factory.gd`):** Modular architectural stamping and procedural interior furniture generation.
- **Inventory & Progression (`player_inventory.gd`, `player_resources.gd`, `hud_ui.gd`, `hud_bottom_bar.gd`):** Resource gathering, hotbar actions (`action_hotkeys.gd`), and dual-stick/PC input support (`dual_stick_input.gd`).

---

## 🕹️ Controls

| Action | Input |
| :--- | :--- |
| **Move / Movement Abilities** | `W A S D` / `Dual Stick` (`movement_abilities.gd`) |
| **Sword Swing / Attack** | `Mouse Movement + Left Click` / Right Stick |
| **Block / Parry / Off-hand Shield** | `Right Click` |
| **Action Hotkeys & Build Stamps** | `1–9` (`action_hotkeys.gd`) |
| **Camera Orbit / View** | `Mouse` (`follow_camera.gd`, `camera_view_helper.gd`) |

---

## 📂 Project Structure

```text
├── physics_sword.gd, hand_lever_physics.gd   # RigidBody3D sword physics & torque mechanics
├── block_parry.gd, offhand_shield.gd         # Defensive clashes, parrying & shield logic
├── fighter_rig.gd, leg_ik_helper.gd          # Procedural character rig & foot IK
├── enemy.gd, enemy_ai_states.gd              # Combat AI state machines
├── npc_autonomy.gd, npc_navigator.gd         # Open-world NPC behavior & pathfinding
├── choppable_tree.gd, diggable_terrain.gd    # Interactive sandbox destruction & terrain
├── castle_builder.gd, build_stamp.gd         # Modular construction & architecture
└── game_manager.gd, main_menu.gd, hud_ui.gd  # Core game loop, UI & menus
```

---

## 🚀 Getting Started

1. Download and install **Godot Engine 4.x** (Standard GDScript version).
2. Clone the repository:
   git clone https://github.com<your-username>/Swordtest.git
3. Open **Godot Project Manager**, click **Import**, and select `project.godot`.
4. Press `F5` to run the project.

---

## 📄 License

Distributed under the **MIT License**.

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
├── README.ru.md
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
