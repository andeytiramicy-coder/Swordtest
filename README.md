# Swordtest — Physics-Driven 3D Melee Combat

![Stack](https://shields.ioGodot-4.3+-478CBF?logo=godotengine&logoColor=white) ![Type](https://shields.ioModules-72_Scripts-238636) ![Build](https://shields.iobuild-passing-brightgreen)

Modular 3D swordplay prototype built in Godot 4 featuring directional strikes, parry windows, and state-driven AI.

## Key Features

- **Continuous Blade Sweeps** — frame-independent raycast hitbox detection.
- **Combat State Machine** — decoupled states for combos, dodges, and parries.
- **Tactical Enemy AI** — spacing, attack telegraphing, and stamina management.

## System Architecture

| Module | Responsibility |
| :--- | :--- |
| `game_manager.tscn` | 3D arena scene and global signal bus |
| `player/` | Third-person controller, stamina, and i-frame rolls |
| `combat/` | Combo graph, parry timing, and hit-stop feedback |
| `ai/` | Modular enemy behavior finite state machines |

## Quick Start

```bash
git clone https://github.comSwordtest.git
cd Swordtest
Open project.godot in Godot 4.3+ and press F5
```
