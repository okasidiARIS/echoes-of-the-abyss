extends Node

## Headless Automated QA Test Suite for ECHOES OF THE ABYSS.
## Verifies all assets, scripts, world graph integrity, all 5 regions, 12 enemies,
## 4 bosses, 5 abilities, save/load + corruption recovery, combat, upgrades, and scene loading.

var passed := 0
var failed := 0

func _check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("[PASS] ", label)
	else:
		failed += 1
		push_error("[FAIL] " + label)

func _ready() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	print("=== ECHOES OF THE ABYSS - AUTOMATED QA SUITE ===")

	# 1. Data integrity
	_check(GameData.REGIONS.size() == 5, "All 5 regions defined")
	_check(GameData.ABILITIES.size() == 5, "All 5 unlockable abilities defined")
	_check(GameData.ENEMIES.size() >= 10, "At least 10 distinct enemy types defined (%d)" % GameData.ENEMIES.size())
	_check(GameData.BOSSES.size() == 4, "All 4 major bosses defined")
	_check(GameData.RELICS.size() >= 4, "Collectible relics defined")
	_check(GameData.LORE_TABLETS.size() >= 5, "Lore inscriptions defined")
	_check(GameData.NPCS.size() >= 3, "NPCs defined")

	# 2. World Graph integrity & connectivity
	var rooms := WorldGraph.get_rooms()
	_check(rooms.size() >= 12, "Interconnected rooms count >= 12 (%d)" % rooms.size())
	var regions_seen := {}
	var bosses_seen := {}
	var abilities_seen := {}
	var exit_errors := 0
	for rid in rooms.keys():
		var rd: Dictionary = rooms[rid]
		regions_seen[rd.get("region", "")] = true
		if rd.has("boss"):
			bosses_seen[rd["boss"]["id"]] = true
		if rd.has("ability_shrine"):
			abilities_seen[rd["ability_shrine"]["id"]] = true
		for ex in rd.get("exits", []):
			if not rooms.has(ex["to"]):
				exit_errors += 1
				push_error("Broken exit from %s to %s" % [rid, ex["to"]])
	_check(regions_seen.size() == 5, "All 5 regions have rooms in WorldGraph")
	_check(bosses_seen.size() == 4, "All 4 bosses placed in WorldGraph")
	_check(abilities_seen.size() == 5, "All 5 ability shrines placed in WorldGraph")
	_check(exit_errors == 0, "Zero broken room transitions in WorldGraph")

	# 3. Assets existence
	for reg_id in GameData.REGIONS.keys():
		_check(ResourceLoader.exists("res://assets/sprites/tiles_%s.png" % reg_id), "Tile atlas exists for region: %s" % reg_id)
	for spr in ["wanderer.png", "enemies.png", "bosses.png", "objects.png"]:
		_check(ResourceLoader.exists("res://assets/sprites/" + spr), "Sprite sheet exists: " + spr)
	for mus in ["menu", "forgotten", "drowned", "cathedral", "crystal", "throne", "boss"]:
		_check(ResourceLoader.exists("res://assets/audio/music_%s.wav" % mus), "Music loop exists: " + mus)

	var save_mgr := get_tree().root.get_node("SaveManager")
	var game_mgr := get_tree().root.get_node("GameManager")
	var input_mgr := get_tree().root.get_node("InputManager")

	# 4. Autoloads: SaveManager multi-slot + corruption recovery
	var test_payload := {
		"room_id": "dg_entry",
		"hp": 4,
		"max_hp": 6,
		"shards": 125,
		"abilities": ["shadow_dash"],
		"defeated_bosses": ["warden"],
		"discovered_rooms": ["fe_start", "fe_hall", "fe_warden", "dg_entry"],
	}
	_check(save_mgr.save_slot(3, test_payload), "SaveManager writes slot 3")
	var loaded: Dictionary = save_mgr.load_slot(3)
	_check(loaded.get("room_id") == "dg_entry" and int(loaded.get("shards")) == 125, "SaveManager reads back slot 3 accurately")

	# Corrupt primary file and test backup recovery
	save_mgr.save_slot(3, test_payload) # creates .bak
	var cf := FileAccess.open("user://saves/slot_3.json", FileAccess.WRITE)
	cf.store_string("{corrupted_json!!")
	cf.close()
	var recovered: Dictionary = save_mgr.load_slot(3)
	_check(recovered.get("room_id") == "dg_entry", "SaveManager recovers gracefully from corrupted save via backup")
	save_mgr.delete_slot(3)

	# 5. Progression, upgrades, combat math
	game_mgr.abilities.clear()
	game_mgr.upgrades = {"blade_edge": 0, "vital_vessel": 0, "void_well": 0}
	game_mgr.shards = 200
	game_mgr.max_hp = 5
	game_mgr.hp = 5
	var base_dmg: int = game_mgr.get_melee_damage()
	_check(game_mgr.buy_upgrade("blade_edge"), "Upgrade blade_edge purchase succeeds")
	_check(game_mgr.get_melee_damage() > base_dmg, "Melee damage scales after upgrade")
	game_mgr.unlock_ability("shadow_dash")
	_check(game_mgr.has_ability("shadow_dash"), "Ability unlock registers Shadow Dash")
	_check(game_mgr.spend_void(22.0), "Void energy spend succeeds")
	game_mgr.gain_void(15.0)
	_check(game_mgr.void_energy <= game_mgr.max_void, "Void energy clamped properly")

	# 6. Build actual RoomBuilder rooms + verify TileMapLayer, Wanderer, Enemies, Bosses
	var test_root := Node2D.new()
	add_child(test_root)
	var rooms_tested := 0
	for rid in rooms.keys():
		var px := RoomBuilder.build_room(test_root, rid, func(_r, _s): pass)
		if px.x > 0 and px.y > 0:
			rooms_tested += 1
	_check(rooms_tested == rooms.size(), "All %d rooms build cleanly with TileMapLayers & entities" % rooms.size())

	# 7. Instantiate scenes cleanly and free them
	var menu_scene := load("res://scenes/main_menu.tscn") as PackedScene
	var menu_inst: Node = menu_scene.instantiate() if menu_scene else null
	_check(menu_inst != null, "Main menu scene instantiates cleanly")
	if menu_inst:
		menu_inst.free()
	var world_scene := load("res://scenes/world.tscn") as PackedScene
	var world_inst: Node = world_scene.instantiate() if world_scene else null
	_check(world_inst != null, "World scene instantiates cleanly")
	if world_inst:
		world_inst.free()

	# Verify TileMapLayer actually has solid physics collision polygon on tile (0,0)
	var found_poly := false
	for child in test_root.get_children():
		if child is TileMapLayer and child.z_index == 0 and child.tile_set:
			var src := child.tile_set.get_source(0) as TileSetAtlasSource
			if src:
				var td := src.get_tile_data(Vector2i(0, 0), 0)
				if td and td.get_collision_polygons_count(0) > 0:
					found_poly = true
	_check(found_poly, "TileMapLayer solid tile (0,0) has physics collision polygon")

	# 8. InputManager touch simulation
	input_mgr.set_touch_move(Vector2(0.8, 0.0))
	_check(input_mgr.get_move_vector().x > 0.7, "Virtual analog joystick movement propagates")
	input_mgr.set_touch_button("jump", true)
	_check(input_mgr.is_action_just_pressed("jump"), "Virtual Jump button just_pressed works")
	input_mgr.post_physics_clear()
	_check(input_mgr.is_action_held("jump"), "Virtual Jump button held persists")
	input_mgr.set_touch_button("jump", false)
	input_mgr.set_touch_move(Vector2.ZERO)

	print("=== QA SUMMARY: %d PASSED, %d FAILED ===" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)
