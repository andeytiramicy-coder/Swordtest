# ⚔️ Swordtest — 3D физический экшен и песочница (Sandbox)

[![Godot Engine](https://shields.io)](https://godotengine.org)
[![GDScript](https://shields.io)](https://godotengine.org)
[![Physics](https://shields.io)](https://github.com)
[![License](https://shields.io)](LICENSE)

[🇬🇧 English version (README.md)](README.md)

**Swordtest** — это экспериментальный 3D Action и Sandbox прототип на **Godot 4**, написанный на строго типизированном **GDScript**. В основе проекта лежит **физическая боевая система на базе RigidBody3D**, активное парирование, расчленение конечностей, процедурная генерация персонажей с инверсной кинематикой (IK) и интерактивное разрушаемое окружение.

---

## 🎮 Ключевые особенности

### ⚔️ Физическая боевая система на RigidBody3D
- **Физика клинка (`physics_sword.gd`, `hand_lever_physics.gd`):** управление мечом на основе инерции, импульсов и рычажного крутящего момента вместо статичных хитбоксов.
- **Блок, парирование и щиты (`block_parry.gd`, `offhand_shield.gd`):** направленные столкновения клинков, окна активного парирования и отражение ударов щитом в левой руке.
- **Боевая хореография (`combat_choreography.gd`, `player_combat_sync.gd`):** плавная синхронизация ввода игрока, физических траекторий замаха и смены стоек.
- **Расчленение и урон (`dismember_component.gd`, `health_component.gd`):** расчёт урона от силы физического удара с возможностью отсечения конечностей.

### 🧍 Процедурный риг персонажа и ИИ
- **Процедурная модель и IK (`fighter_rig.gd`, `human_mesh_builder.gd`, `leg_ik_helper.gd`):** программная сборка меша гуманоида и инверсная кинематика ног для точной постановки стоп на рельефе.
- **Боевой ИИ и автономные NPC (`enemy.gd`, `enemy_ai_states.gd`, `npc_autonomy.gd`, `npc_navigator.gd`):** противники на базе конечных автоматов и автономные жители открытого мира с навигацией (`npc_sim_data.gd`).

### 🌍 Интерактивная песочница и строительство
- **Арена и открытый мир (`arena_level.gd`, `open_world_level.gd`):** переключение между тренировочной ареной (`arena_props.gd`, `arena_racks.gd`) и открытым миром.
- **Разрушаемое и изменяемое окружение (`choppable_tree.gd`, `diggable_terrain.gd`, `nature_spawner.gd`):** рубка деревьев для добычи древесины, копание и деформация ландшафта, процедурная природа.
- **Строительство замков и мебели (`castle_builder.gd`, `build_stamp.gd`, `furniture_factory.gd`):** модульная застройка штампами и процедурная генерация мебели для интерьеров.
- **Инвентарь и управление (`player_inventory.gd`, `player_resources.gd`, `hud_ui.gd`, `hud_bottom_bar.gd`):** сбор ресурсов, панель быстрого доступа (`action_hotkeys.gd`) и поддержка управления двумя стиками (`dual_stick_input.gd`).

---

## 🕹️ Управление

| Действие | Ввод |
| :--- | :--- |
| **Передвижение / Способности** | `W A S D` / `Два стика` (`movement_abilities.gd`) |
| **Замах и удар мечом** | `Движение мыши + ЛКМ` / Правый стик |
| **Блок / Парирование / Щит** | `ПКМ` |
| **Быстрые слоты и строительство** | `1–9` (`action_hotkeys.gd`) |
| **Камера и обзор** | `Мышь` (`follow_camera.gd`, `camera_view_helper.gd`) |

---

## 📂 Структура проекта

```text
├── physics_sword.gd, hand_lever_physics.gd   # Физика меча на RigidBody3D и рычажный момент
├── block_parry.gd, offhand_shield.gd         # Столкновения оружия, парирование и логика щита
├── fighter_rig.gd, leg_ik_helper.gd          # Процедурный риг персонажа и IK ног
├── enemy.gd, enemy_ai_states.gd              # Конечные автоматы боевого ИИ
├── npc_autonomy.gd, npc_navigator.gd         # Автономное поведение NPC и поиск пути
├── choppable_tree.gd, diggable_terrain.gd    # Рубка деревьев и деформация ландшафта
├── castle_builder.gd, build_stamp.gd         # Модульное строительство и архитектура
└── game_manager.gd, main_menu.gd, hud_ui.gd  # Игровой цикл, меню и интерфейс
```

---

## 🚀 Запуск проекта

1. Скачайте и установите **Godot Engine 4.x** (стандартная версия с поддержкой GDScript).
2. Клонируйте репозиторий:
   git clone https://github.com
3. Откройте **Godot Project Manager**, нажмите **Import** и выберите файл `project.godot`.
4. Нажмите `F5` для запуска проекта.

---

## 📄 Лицензия

Распространяется под лицензией **MIT License**. Подробнее см. в файле [LICENSE](LICENSE).
