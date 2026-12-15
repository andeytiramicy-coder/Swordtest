

https://github.com/user-attachments/assets/cd1cdcdb-9c99-4953-a431-7562afa51b83

<div align="center">

# ⚔️ SWORD TEST

### *Physics-Driven 3D Sword Combat • Procedural World • Autonomous AI • Modular Building*

[![Godot Engine](https://shields.io)](https://godotengine.org)
[![Language](https://shields.io)](https://godotengine.org)
[![Genre](https://shields.io)](#)
[![Status](https://shields.io)](#)

<p align="center">
  <a href="#-about-the-project">About</a> •
  <a href="#-core-systems--features">Core Systems</a> •
  <a href="#-technical-architecture">Architecture</a> •
  <a href="#-game-modes">Game Modes</a> •
  <a href="#-getting-started">Installation</a> •
  <a href="#-roadmap">Roadmap</a>
</p>

<!-- 📸 TIP: Replace the line below with a real gameplay GIF or screenshot! -->
<!-- ![Gameplay Preview](media/gameplay_demo.gif) -->

</div>

---

## 🎮 About the Project

**Sword Test** is an ambitious, systems-heavy 3D action sandbox built entirely in **Godot Engine**. Rather than relying on rigid, pre-baked animations, the project combines **active physics-driven swordplay**, **inverse kinematics (IK)**, **procedural world generation**, and **Sims-style autonomous AI** into a single cohesive sandbox.

Whether you want to test your reflexes in brutal arena duels, chop down forests and terraform the earth, construct fortified castles, or observe simulated NPCs living out their daily routines—**Sword Test** is designed as a playground where complex systems interact dynamically.

---

## ✨ Core Systems & Features

### ⚔️ 1. Active Physics Swordplay & Combat
A tactile, skill-based melee system where blade momentum, angle, and timing determine the outcome of every clash:
* **Joint-Driven Blade Physics:** Powered by `physics_sword.gd` and `sword_joint_drive.gd`, giving weapons real weight, inertia, and physical collision responses.
* **Stances, Grips & Sheathing:** Dynamic switching between combat stances (`sword_stance.gd`), grip styles (`sword_grip.gd`), and functional scabbard sheathing (`sword_sheathe_helper.gd`).
* **Parrying, Blocking & Choreography:** Directional defense mechanics (`block_parry.gd`) and synchronized combat exchanges (`combat_choreography.gd`).
* **Dual-Stick Control & Off-Hand Gear:** Precision swing direction via `dual_stick_input.gd` alongside functional off-hand shields (`offhand_shield.gd`).
* **Dynamic Dismemberment:** Locational damage and limb separation handled by `dismember_component.gd`.

### 🦴 2. Procedural Rigging & Inverse Kinematics
Characters are generated and animated dynamically rather than relying solely on static assets:
* **Procedural Human Meshes:** On-the-fly character mesh construction (`human_mesh_builder.gd`) paired with procedural textures (`procedural_textures.gd`).
* **Full-Body & Leg IK:** Real-time foot placement on uneven terrain (`leg_ik_helper.gd`) and upper-body target tracking (`rig_ik_helper.gd`, `fighter_rig.gd`).

### 🧠 3. Dual-Layer AI: Tactical Combatants & Living NPCs
Two distinct AI architectures bring both the battlefield and the settlements to life:
* **Tactical Combat AI (`enemy_ai_states.gd`):** Finite State Machine (FSM) governing enemy spacing, feints, defensive blocks, and aggressive counter-attacks.
* **Autonomous Life Simulation (`npc_autonomy.gd`, `npc_sim_data.gd`):** Inspired by *The Sims*, civilian NPCs track internal needs, follow daily schedules, interact with furniture, and navigate the world independently (`npc_navigator.gd`, `rmb_navigator.gd`).

### 🏗️ 4. Hybrid Building & Interactive Environment
Shape the world around you with two complementary construction systems and deformable terrain:
* **Structural Base Building (`rust_build_system.gd`, `castle_builder.gd`):** Snap-based architectural building inspired by *Rust* for walls, foundations, and fortifications.
* **Interior & Prop Placement (`sims_build_catalog.gd`, `furniture_factory.gd`):** Rich catalog of generated furniture and interactive props (including physics-driven levers via `hand_lever_physics.gd`).
* **Resource Gathering & Terraforming:** Physics-reactive tree felling (`choppable_tree.gd`), real-time terrain digging (`diggable_terrain.gd`), and full inventory/resource tracking (`player_inventory.gd`, `player_resources.gd`).

---

## 🕹️ Game Modes

| Mode | Script | Description |
| :--- | :--- | :--- |
| **🏟️ Combat Arena** | `arena_level.gd` | Focused dueling grounds equipped with weapon racks (`arena_racks.gd`) and interactive props (`arena_props.gd`) to test melee mechanics against AI fighters. |
| **🌍 Open World** | `open_world_level.gd` | Expansive procedurally generated landscape (`procedural_world.gd`, `nature_spawner.gd`) featuring free-roam exploration, resource harvesting, building, and autonomous NPCs. |

---

## 🗂️ Technical Architecture

The codebase is modularized into single-responsibility GDScript components for clean maintainability:

```text
Swordtest/
├── Core & Management
│   ├── game_manager.gd          # Global game state, scene loading, and lifecycle
│   ├── main_menu.gd             # Entry UI and mode selection
│   ├── hud_ui.gd                # Main HUD overlay & status indicators
│   └── hud_bottom_bar.gd        # Quick-access hotbar & action slots
│
├── Player & Animation Rig
│   ├── player.gd                # Core player movement and state controller
│   ├── movement_abilities.gd    # Dashes, dodges, and traversal mechanics
│   ├── fighter_rig.gd           # Physical skeleton & combat posture driver
│   ├── leg_ik_helper.gd         # Procedural foot-to-ground IK solver
│   ├── rig_ik_helper.gd         # Upper-body & weapon target IK solver
│   └── human_mesh_builder.gd    # Procedural character geometry generator
│
├── Combat & Weapons
│   ├── sword.gd / sword_data.gd # Weapon stats, hitboxes, and definitions
│   ├── physics_sword.gd         # Physical blade simulation & torque control
│   ├── sword_combat.gd          # Attack chains, hit registration, and damage
│   ├── block_parry.gd           # Directional guard and timed parry windows
│   ├── dismember_component.gd   # Limb severing and ragdoll physics triggers
│   └── offhand_shield.gd        # Shield blocking and deflection mechanics
│
├── AI & NPC Simulation
│   ├── enemy.gd                 # Enemy entity controller & health integration
│   ├── enemy_ai_states.gd       # Combat FSM (patrol, engage, parry, attack)
│   ├── npc_autonomy.gd          # Utility/needs-based decision making for NPCs
│   ├── npc_sim_data.gd          # Needs, traits, and simulation state storage
│   └── npc_navigator.gd         # Pathfinding and obstacle avoidance
│
└── World, Building & Crafting
    ├── procedural_world.gd      # Biome, terrain, and world layout generation
    ├── rust_build_system.gd     # Modular structural snapping & building
    ├── castle_builder.gd        # Automated fortress & wall generation
    ├── sims_build_catalog.gd    # Interior furniture & object placement
    ├── diggable_terrain.gd      # Real-time terrain deformation
    └── choppable_tree.gd        # Dynamic tree cutting & log spawning
```

---

## 🚀 Getting Started

### Prerequisites
* **Godot Engine 4.x** (Standard GDScript version — no C# / Mono build required)
* **Git** (optional, for cloning via terminal)

### Installation & Launch
1. **Clone the repository:**
   ```bash
   git clone https://github.com
   cd Swordtest
   ```
2. **Import into Godot:**
   * Launch **Godot Engine**.
   * Click **Import** in the Project Manager.
   * Browse to the cloned folder and select `project.godot`.
3. **Run the Project:**
   * Press **`F5`** (or click the **Play** button in the top-right corner) to launch the game.

---

## 🗺️ Roadmap

- [x] Physics-based sword joint drive, stances, and parrying
- [x] Procedural human mesh generation & leg/body IK
- [x] Enemy combat state machine & dismemberment
- [x] Hybrid Rust/Sims building system & deformable terrain
- [ ] Expanded weapon variety (greatswords, spears, axes)
- [ ] Sound design, dynamic blade clash audio & hit-stop polish
- [ ] Save/Load serialization for custom-built castles and open-world states
- [ ] Multiplayer / local split-screen arena duels

---

<div align="center">

**Built with ❤️ and GDScript in Godot Engine**

</div>
