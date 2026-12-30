# ECHOES OF THE ABYSS — Development Log

## Stage 1: Foundation
- [x] Environment inspection (OpenJDK 21, Android SDK 34–36, Build-Tools 33–35, Pillow 13)
- [x] Installed Godot 4.4.1-stable + Android export templates
- [x] Android-first `project.godot` (Mobile renderer, 1280×720 sensor landscape, nearest filter, audio buses, physics layers)
- [x] Reusable `StateMachine`, `Hitbox`, `Hurtbox`, `HealthComponent`
- [x] `Wanderer` controller with coyote time, jump buffering, variable jump height, wall slide/climb, directional combat, hurt/knockback/death/respawn
- [x] Smooth room-clamped `PlayerCamera` with lookahead and screen shake

## Stage 2: Playable Vertical Slice
- [x] Procedural pixel-art spritesheets & 5 regional tile atlases (`tools/generate_sprites.py`)
- [x] Procedural atmospheric WAV music loops, ambience & SFX (`tools/generate_audio.py`)
- [x] The Forgotten Entrance (`fe_start`, `fe_hall`, `fe_secret`, `fe_warden`)
- [x] Checkpoint altars, NPC Maris, lore tablets, collectibles, Warden of the Gate boss, Shadow Dash unlock

## Stage 3: Game Systems
- [x] 3-slot atomic JSON `SaveManager` with `.bak` corruption recovery
- [x] Persistent settings (audio buses, VSync, screen shake, FPS toggle, touch controls layout)
- [x] Live explored-room World Map UI
- [x] Inventory, Abilities, Relics, Lore Archive & Echo Shard Upgrade UI
- [x] Pause Menu, Dialogue UI, Death Screen, Victory/Credits Screen
- [x] Full Android multitouch `TouchControls` (virtual analog joystick + Jump/Attack/Dash/Pulse/Talk/Map/Bag/Pause)

## Stage 4: World Expansion
- [x] The Drowned Gardens (`dg_entry`, `dg_canopy`, `dg_bloom`)
- [x] The Iron Cathedral (`ic_gate`, `ic_nave`, `ic_belltower`)
- [x] The Crystal Veins (`cv_entry`, `cv_prism`)
- [x] The Hollow Throne (`ht_approach`, `ht_sanctum`)
- [x] 12 distinct enemy archetypes across all 5 regions
- [x] All 5 unlockable abilities integrated with ability-gated passages & secret rooms

## Stage 5: Boss Encounters
- [x] Warden of the Gate → Shadow Dash
- [x] Leviathan Bloom → Aerial Echo
- [x] Archon of Cinders → Abyssal Descent
- [x] The Hollow Sovereign → Fragment of the Crown & Victory

## Stage 6 & 7: QA & Android Export
- [x] Headless automated QA suite (`tests/run_qa_tests.gd`)
- [x] Debug keystore generated & `export_presets.cfg` configured for APK + AAB
- [x] Verify APK export artifact in `builds/android/echoes_of_the_abyss.apk` (53 MB, aligned, signed with `apksigner`, verified)
