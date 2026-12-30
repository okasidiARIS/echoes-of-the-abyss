extends Node

## Central GameManager autoload: tracks progression, stats, inventory,
## Android lifecycle pause/resume/back navigation, and scene transitions.

signal stats_changed
signal ability_unlocked(ability_id: String)
signal region_changed(region_id: String)
signal room_changed(room_id: String)
signal toast_requested(title: String, body: String, color: Color)
signal dialogue_requested(speaker: String, lines: Array)
signal boss_started(boss_id: String, name: String, title: String, max_hp: int, color: Color)
signal boss_hp_changed(hp: int, max_hp: int)
signal boss_defeated_sig(boss_id: String)
signal player_died_sig
signal victory_reached

var active_slot := 1
var is_in_game := false
var is_paused := false
var is_dialogue_open := false
var is_menu_overlay_open := false

# Player progression state
var room_id := "fe_start"
var checkpoint_id := "cp_fe_start"
var spawn_pos := Vector2(12 * 16, 17 * 16)
var hp := 5
var max_hp := 5
var void_energy := 100.0
var max_void := 100.0
var shards := 0
var play_time := 0.0

var abilities: Array[String] = []
var defeated_bosses: Array[String] = []
var collected_items: Array[String] = []
var relics: Array[String] = []
var lore_read: Array[String] = []
var discovered_rooms: Array[String] = ["fe_start"]
var checkpoints: Array[String] = ["cp_fe_start"]
var upgrades := {"blade_edge": 0, "vital_vessel": 0, "void_well": 0}

var _last_region := ""
var _pending_spawn := Vector2.ZERO
var _use_pending_spawn := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().set_auto_accept_quit(false)

func _process(delta: float) -> void:
	if is_in_game and not is_paused and not is_dialogue_open:
		play_time += delta

func _notification(what: int) -> void:
	# Android-first lifecycle & back button handling
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_in_game:
			save_game()
			if OS.has_feature("android"):
				set_paused(true)
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_android_back()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if is_in_game:
			save_game()
		get_tree().quit()

func _handle_android_back() -> void:
	if is_dialogue_open:
		return
	if is_in_game:
		set_paused(not is_paused)
	else:
		get_tree().quit()

func new_game(slot: int) -> void:
	active_slot = clampi(slot, 1, SaveManager.MAX_SLOTS)
	room_id = "fe_start"
	checkpoint_id = "cp_fe_start"
	spawn_pos = Vector2(8 * 16, 17 * 16)
	max_hp = 5
	hp = max_hp
	max_void = 100.0
	void_energy = max_void
	shards = 0
	play_time = 0.0
	abilities.clear()
	defeated_bosses.clear()
	collected_items.clear()
	relics.clear()
	lore_read.clear()
	discovered_rooms = ["fe_start"]
	checkpoints = ["cp_fe_start"]
	upgrades = {"blade_edge": 0, "vital_vessel": 0, "void_well": 0}
	_last_region = ""
	_use_pending_spawn = false
	save_game()
	enter_world()

func continue_game(slot: int) -> bool:
	var data := SaveManager.load_slot(slot)
	if data.is_empty():
		return false
	active_slot = clampi(slot, 1, SaveManager.MAX_SLOTS)
	room_id = str(data.get("room_id", "fe_start"))
	checkpoint_id = str(data.get("checkpoint_id", "cp_fe_start"))
	spawn_pos = Vector2(float(data.get("spawn_x", 12 * 16)), float(data.get("spawn_y", 17 * 16)))
	max_hp = int(data.get("max_hp", 5))
	hp = clampi(int(data.get("hp", max_hp)), 1, max_hp)
	max_void = float(data.get("max_void", 100.0))
	void_energy = clampf(float(data.get("void_energy", max_void)), 0.0, max_void)
	shards = int(data.get("shards", 0))
	play_time = float(data.get("play_time", 0.0))

	abilities.assign(_to_str_array(data.get("abilities", [])))
	defeated_bosses.assign(_to_str_array(data.get("defeated_bosses", [])))
	collected_items.assign(_to_str_array(data.get("collected_items", [])))
	relics.assign(_to_str_array(data.get("relics", [])))
	lore_read.assign(_to_str_array(data.get("lore_read", [])))
	discovered_rooms.assign(_to_str_array(data.get("discovered_rooms", ["fe_start"])))
	checkpoints.assign(_to_str_array(data.get("checkpoints", ["cp_fe_start"])))
	var up = data.get("upgrades", {})
	upgrades = {
		"blade_edge": int(up.get("blade_edge", 0)),
		"vital_vessel": int(up.get("vital_vessel", 0)),
		"void_well": int(up.get("void_well", 0)),
	}
	_last_region = ""
	_use_pending_spawn = true
	_pending_spawn = spawn_pos
	enter_world()
	return true

func _to_str_array(arr: Array) -> Array[String]:
	var out: Array[String] = []
	for item in arr:
		out.append(str(item))
	return out

func save_game() -> bool:
	var payload := {
		"room_id": room_id,
		"checkpoint_id": checkpoint_id,
		"spawn_x": spawn_pos.x,
		"spawn_y": spawn_pos.y,
		"hp": hp,
		"max_hp": max_hp,
		"void_energy": void_energy,
		"max_void": max_void,
		"shards": shards,
		"abilities": abilities,
		"defeated_bosses": defeated_bosses,
		"collected_items": collected_items,
		"relics": relics,
		"lore_read": lore_read,
		"discovered_rooms": discovered_rooms,
		"checkpoints": checkpoints,
		"upgrades": upgrades,
		"play_time": play_time,
	}
	return SaveManager.save_slot(active_slot, payload)

func enter_world() -> void:
	is_in_game = true
	is_paused = false
	is_dialogue_open = false
	is_menu_overlay_open = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/world.tscn")

func return_to_menu() -> void:
	if is_in_game:
		save_game()
	is_in_game = false
	is_paused = false
	is_dialogue_open = false
	is_menu_overlay_open = false
	get_tree().paused = false
	AudioManager.play_music("menu")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func set_paused(p: bool) -> void:
	is_paused = p
	get_tree().paused = p

func register_room_entered(new_room_id: String, custom_spawn: Vector2 = Vector2(-1, -1)) -> void:
	room_id = new_room_id
	if not discovered_rooms.has(new_room_id):
		discovered_rooms.append(new_room_id)
	if custom_spawn.x >= 0:
		spawn_pos = custom_spawn
	var room_data: Dictionary = WorldGraph.get_rooms().get(new_room_id, {})
	var reg: String = room_data.get("region", "forgotten")
	if reg != _last_region:
		_last_region = reg
		region_changed.emit(reg)
		var track: String = GameData.REGIONS.get(reg, {}).get("music", "forgotten")
		AudioManager.play_music(track)
	room_changed.emit(new_room_id)

func consume_pending_spawn() -> Variant:
	if _use_pending_spawn:
		_use_pending_spawn = false
		return _pending_spawn
	return null

func has_ability(id: String) -> bool:
	return abilities.has(id)

func unlock_ability(id: String) -> void:
	if abilities.has(id):
		return
	abilities.append(id)
	var ab: Dictionary = GameData.ABILITIES.get(id, {})
	AudioManager.play_sfx("ability")
	ability_unlocked.emit(id)
	toast_requested.emit("ABILITY UNLOCKED: " + ab.get("name", id), ab.get("desc", ""), ab.get("color", Color.CYAN))
	save_game()
	stats_changed.emit()

func add_shards(amount: int) -> void:
	shards += amount
	stats_changed.emit()

func get_melee_damage() -> int:
	var dmg := 16 + int(upgrades.get("blade_edge", 0)) * 5
	if relics.has("ashen_signet"):
		dmg += 4
	return dmg

func get_void_pulse_damage() -> int:
	var dmg := 26
	if relics.has("prism_lens"):
		dmg += 8
	return dmg

func get_iframe_duration() -> float:
	return 1.25 if relics.has("iron_rosary") else 0.85

func gain_void(amount: float) -> void:
	var bonus := 1.45 if relics.has("tide_pearl") else 1.0
	void_energy = minf(max_void, void_energy + amount * bonus)
	stats_changed.emit()

func spend_void(amount: float) -> bool:
	if void_energy < amount:
		return false
	void_energy -= amount
	stats_changed.emit()
	return true

func buy_upgrade(upgrade_id: String) -> bool:
	var def: Dictionary = GameData.UPGRADES.get(upgrade_id, {})
	if def.is_empty():
		return false
	var lvl: int = int(upgrades.get(upgrade_id, 0))
	var max_lvl: int = int(def.get("max_level", 1))
	var cost: int = int(def.get("cost", 50)) + lvl * 25
	if lvl >= max_lvl or shards < cost:
		return false
	shards -= cost
	upgrades[upgrade_id] = lvl + 1
	if upgrade_id == "vital_vessel":
		max_hp += 1
		hp = max_hp
	elif upgrade_id == "void_well":
		max_void += 25.0
		void_energy = max_void
	AudioManager.play_sfx("relic", 0.03, true)
	save_game()
	stats_changed.emit()
	return true

func activate_checkpoint(cp_id: String, pos: Vector2) -> void:
	checkpoint_id = cp_id
	spawn_pos = pos
	if not checkpoints.has(cp_id):
		checkpoints.append(cp_id)
	hp = max_hp
	void_energy = max_void
	AudioManager.play_sfx("checkpoint")
	save_game()
	toast_requested.emit("ALTAR KINDLED", "Progress saved. Vessels restored.", Color(0.52, 0.96, 0.88))
	stats_changed.emit()

func collect_item(item_id: String, kind: String, extra: String = "") -> void:
	if collected_items.has(item_id):
		return
	collected_items.append(item_id)
	AudioManager.play_sfx("relic")
	match kind:
		"health_shard":
			max_hp += 1
			hp = max_hp
			toast_requested.emit("VITAL SHARD FOUND", "Maximum Health increased!", Color(0.96, 0.42, 0.52))
		"void_vessel":
			max_void += 25.0
			void_energy = max_void
			toast_requested.emit("VOID VESSEL FOUND", "Maximum Void Energy increased!", Color(0.76, 0.52, 1.0))
		"relic":
			if not extra.is_empty() and not relics.has(extra):
				relics.append(extra)
			var r: Dictionary = GameData.RELICS.get(extra, {})
			toast_requested.emit("RELIC: " + r.get("name", extra), r.get("desc", ""), Color(0.98, 0.82, 0.42))
	save_game()
	stats_changed.emit()

func record_lore(lore_id: String) -> void:
	if not lore_read.has(lore_id):
		lore_read.append(lore_id)
	var l: Dictionary = GameData.LORE_TABLETS.get(lore_id, {})
	dialogue_requested.emit(l.get("title", "Ancient Inscription"), [l.get("text", "")])
	save_game()

func mark_boss_defeated(boss_id: String) -> void:
	if not defeated_bosses.has(boss_id):
		defeated_bosses.append(boss_id)
	var b: Dictionary = GameData.BOSSES.get(boss_id, {})
	add_shards(int(b.get("shards", 150)))
	var reward: String = b.get("reward_ability", "")
	if not reward.is_empty():
		unlock_ability(reward)
	boss_defeated_sig.emit(boss_id)
	var reg: String = WorldGraph.get_rooms().get(room_id, {}).get("region", "forgotten")
	AudioManager.play_music(GameData.REGIONS.get(reg, {}).get("music", "forgotten"))
	save_game()
	if boss_id == "sovereign":
		victory_reached.emit()

func respawn_at_checkpoint() -> void:
	hp = max_hp
	void_energy = max_void
	is_paused = false
	get_tree().paused = false
	# Find room containing checkpoint_id
	var target_room := room_id
	var target_pos := spawn_pos
	for rid in WorldGraph.get_rooms().keys():
		var rd: Dictionary = WorldGraph.get_rooms()[rid]
		for cp in rd.get("checkpoints", []):
			if cp["id"] == checkpoint_id:
				target_room = rid
				target_pos = Vector2(cp["pos"].x * 16, (cp["pos"].y - 1) * 16)
				break
	room_id = target_room
	_use_pending_spawn = true
	_pending_spawn = target_pos
	stats_changed.emit()
	get_tree().change_scene_to_file("res://scenes/world.tscn")
