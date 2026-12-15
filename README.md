# ⚔️ Swordtest — Physics-Driven 3D Melee Combat Prototype

![Godot Engine](https://img.shields.io/badge/Godot_Engine-4.3+-478CBF?logo=godotengine&logoColor=white) ![GDScript](https://img.shields.io/badge/Language-GDScript-355570) ![Architecture](https://img.shields.io/badge/Modules-72_Scripts-238636) ![Genre](https://img.shields.io/badge/Genre-3D_Action_Combat-DC2626)

> 🇬🇧 **English** | 🇷🇺 [Русская версия](README.ru.md)

**Swordtest** is a modular 3D melee combat prototype engineered in **Godot 4 (GDScript)** across **72 decoupled scripts**. Rather than relying on static animation triggers, it implements continuous blade-sweep hit detection, directional strike angles, frame-accurate parry windows, tactile hit-stop feedback, and finite state machine (FSM) enemy AI.

---

## 🚀 Key Features

- **Continuous Blade-Sweep Hit Detection (`combat/`)**
  - Frame-independent raycast/shape sweeps along the weapon blade prevent high-speed swing tunneling.
  - Supports directional attack angles, combo chaining, and per-strike stagger/poise values.
- **Precision Parry & Stamina Economy (`player/` & `combat/`)**
  - Active parry frames deflect incoming strikes, drain attacker posture, and open counter-attack windows.
  - Stamina management governs sprinting, heavy combos, blocking, and invulnerability-frame (i-frame) dodges.
- **Tactile Game Feel & Hit-Stop (`combat/`)**
  - Micro time-dilation (hit-stop), directional camera impulse, and spark/impact cues reinforce weapon weight.
- **State-Driven Enemy AI (`ai/`)**
  - Decoupled Finite State Machines control strafing, distance spacing, attack telegraphing, and defensive reactions.

---

## 🏗 System Architecture

| Subsystem | Directory / Files | Responsibility |
| :--- | :--- | :--- |
| **Arena & Signal Bus** | `game_manager.tscn`, `autoload/` | Root 3D combat arena, hit-stop time scaling, and global combat signal routing |
| **Player Locomotion** | `player/` | Third-person camera orbit, root-motion/velocity movement, stamina pool, and i-frame dodges |
| **Weapon & Combat FSM** | `combat/` | Combo state graphs, continuous blade sweeps, parry windows, and damage calculation |
| **Enemy Behavior AI** | `ai/` | Modular enemy FSM states (Idle, Stalk, Telegraph, Attack, Staggered, Recover) |
| **HUD & Debug Telemetry** | `ui/` | Stamina/posture gauges, state debug overlays, and frame-window visualizers |

---

## 🎮 Controls & Combat Mechanics

| Action | Input (Keyboard & Mouse) | Combat Effect |
| :--- | :--- | :--- |
| **Move / Sprint** | `W A S D` + `Shift` | Omni-directional movement; sprinting consumes stamina |
| **Light Slash / Combo** | `Left Mouse Button` | Fast directional sword strikes; chainable up to 4-hit combos |
| **Heavy / Thrust Attack** | `Shift + LMB` / `Hold LMB` | High-poise breaker strike with extended reach |
| **Guard / Timed Parry** | `Right Mouse Button` | Blocks incoming damage; tapping right before impact triggers a Parry |
| **Dodge Roll (i-frames)** | `Space` | Evades sweeps with brief invulnerability frames |
| **Target Lock-On** | `Middle Mouse / Tab` | Locks camera orientation onto the active opponent |

---

## 🛠 Quick Start

1. **Clone the repository:**
```bash
git clone https://github.com/andeytiramicy-coder/Swordtest.git
/andeytiramicy-coder/Swordtest.git
cd Swordtest
```
2. **Open in Godot Engine 4.3+:**
   - Launch **Godot 4.3** (or newer), click **Import**, and select `project.godot`.
   - Press **F5** to launch the 3D combat arena.

---

## 📂 Project Structure

```text
Swordtest/
├── __godot_dir.txt
├── __godot_paths.txt
├── __import.txt
├── __import_exit.txt
├── __run.txt
├── __ver.txt
├── action_hotkeys.gd
├── all_code.txt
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
├── PROJECT_CONTEXT.txt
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
├── tasks.txt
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
