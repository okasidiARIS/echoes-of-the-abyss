# ECHOES OF THE ABYSS — QA Report

## Automated Test Suite Results (`tests/qa_runner.tscn`)
Executed with Godot **4.4.1.stable.official** headless:
- **Total Checks**: 43
- **Passed**: 43
- **Failed**: 0

### Verified Systems
1. **Data Layer**: 5 regions, 5 abilities, 12 distinct enemy types (exceeding 10+ requirement), 4 bosses, 5 relics, 6 lore inscriptions, 3 NPCs.
2. **World Graph & Connectivity**: 14 interconnected rooms across all 5 regions, secret room (`fe_secret`), shortcuts, all 4 bosses placed, all 5 ability shrines placed, **0 broken room transitions**.
3. **Asset Pipeline**: All 5 regional tile atlases (`tiles_*.png`), `wanderer.png`, `enemies.png`, `bosses.png`, `objects.png`, and all 7 music loops exist and import cleanly.
4. **Save System**: Multi-slot write/read verified; **corrupted primary JSON automatically recovered from `.bak` backup**.
5. **Progression & Combat**: Blade Edge upgrade purchase, damage scaling, Shadow Dash ability unlock, Void energy spending & clamping.
6. **TileMapLayer & Physics**: All 14 rooms build cleanly; verified `TileMapLayer` solid tile `(0,0)` contains an active physics collision polygon (fixed `ts.add_source(src, 0)` ordering bug discovered during QA!).
7. **Scene Instantiation**: Both `scenes/main_menu.tscn` and `scenes/world.tscn` instantiate cleanly.
8. **Touch Controls**: Virtual analog joystick movement, `just_pressed`, and `held` button states verified through `InputManager`.

## Bugs Discovered & Fixed During QA
1. `wanderer.gd`: Explicit `bool` typing on `Hurtbox.take_hit()` return value for GDScript 4.4 strict inference.
2. `world_scene.gd`: Extracted dialogue button callback lambda outside array literal to satisfy GDScript parser.
3. `room_builder.gd`: Called `ts.add_source(src, 0)` before adding collision polygons to `TileData` so Godot 4 physics layer 0 binds properly to every solid & one-way tile.
4. `project.godot`: Added `textures/vram_compression/import_etc2_astc=true` required for Godot 4.4 Mobile Android APK export.

## Known Limitations
- Audio and pixel-art assets are procedurally generated original assets designed for easy drop-in replacement (`assets/sprites/`, `assets/audio/`).
- No physical Android device or emulator is attached in this remote VM, so on-device touch ergonomics and GPU frame pacing should be verified after installing the APK.
