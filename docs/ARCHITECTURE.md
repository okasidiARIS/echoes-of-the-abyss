# ECHOES OF THE ABYSS — Technical Architecture

## Engine & Platform Target
- **Engine**: Godot 4.4.1 stable (Mobile Renderer / Vulkan Mobile)
- **Language**: GDScript
- **Primary Platform**: Android (ARM64 `arm64-v8a` + ARMv7 `armeabi-v7a`)
- **Orientation**: Sensor Landscape, 16:9 reference (`1280×720`), `canvas_items` stretch with `expand` aspect
- **Pixel Filtering**: Nearest-neighbor (`default_texture_filter=0`)

## Folder Structure
- `assets/sprites/` — Cohesive dark-fantasy pixel-art spritesheets and 5 regional 16×16 tile atlases (replaceable without code changes).
- `assets/audio/` — Procedurally synthesized mono 16-bit 22050Hz WAV music loops, cave ambience, and SFX.
- `data/`
  - `game_data.gd` — Static data definitions for 5 regions, 5 abilities, 12 enemies, 4 bosses, relics, lore tablets, NPCs, upgrades, and credits.
  - `world_graph.gd` — Interconnected multi-region room graph with exits, ability gates, secret rooms, checkpoints, shrines, NPCs, lore, and boss arenas.
- `scripts/autoload/`
  - `game_manager.gd` — Global progression, stats, upgrades, Android lifecycle (`NOTIFICATION_APPLICATION_PAUSED`, `NOTIFICATION_WM_GO_BACK_REQUEST`), scene transitions.
  - `save_manager.gd` — 3-slot atomic JSON save/load with `.bak` backup recovery and global settings persistence.
  - `audio_manager.gd` — Music loop player, ambient cave layer, 8-player SFX pool routed to `Master`, `Music`, `SFX`, `Ambient`, and `UI` buses.
  - `input_manager.gd` — Unified multitouch joystick/button input merged with Bluetooth controllers and keyboard fallback.
- `scripts/components/` — Reusable `Hitbox`, `Hurtbox`, `HealthComponent`, and configurable `StateMachine`.
- `scripts/player/` — `Wanderer` controller (coyote time, jump buffer, variable jump, wall slide/climb, directional combat, 5 abilities) and room-clamped `PlayerCamera`.
- `scripts/enemies/` — `EnemyBase` (12 archetypes with telegraphs, knockback, health bars, shard drops) and shared `Projectile`.
- `scripts/bosses/` — `BossBase` (4 multi-phase bosses with phase II enrage, telegraphed patterns, radial volleys, leaps, dashes, and rewards).
- `scripts/world/` — `RoomBuilder` (builds Godot 4 `TileMapLayer` rooms with real physics collisions, halos, and particles), `WorldObjects`, and `world_scene.gd`.
- `scripts/ui/` — `TouchControls`, `GameHUD`, `GameOverlays` (Map, Inventory/Upgrades, Settings, Dialogue, Pause, Death, Victory), and `main_menu.gd`.
- `tests/run_qa_tests.gd` — Headless SceneTree automated QA test suite.

## Physics Layers
1. `World` (TileMapLayer solid terrain, one-way platforms, breakable floors)
2. `Player` (The Wanderer)
3. `Enemy` (Enemies & Bosses)
4. `PlayerAttack` (Melee slash hitbox, Void Pulse projectile)
5. `EnemyAttack` (Contact & ranged enemy/boss projectiles)
6. `Interactable` (Checkpoints, Shrines, Lore, NPCs, Collectibles, Portals)
7. `Hazard` (Spikes)

## Asset Replacement Pipeline
Replace any PNG inside `assets/sprites/` keeping identical grid dimensions, or replace WAV files in `assets/audio/` keeping matching filenames. No GDScript changes are required.
