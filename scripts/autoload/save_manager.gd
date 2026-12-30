extends Node

## Multi-slot persistent save system with atomic writes, backup files,
## and safe recovery from missing or corrupted save data.

const SAVE_DIR := "user://saves/"
const SETTINGS_PATH := "user://settings.json"
const MAX_SLOTS := 3
const SAVE_VERSION := 1

var settings := {
	"master_volume": 0.9,
	"music_volume": 0.72,
	"sfx_volume": 0.85,
	"ambient_volume": 0.6,
	"ui_volume": 0.8,
	"screen_shake": true,
	"vsync": true,
	"show_fps": false,
	"touch_scale": 1.0,
	"touch_opacity": 0.72,
	"touch_offset_y": 0.0,
	"touch_enabled": true,
}

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
	load_settings()

func _slot_path(slot: int) -> String:
	return "%sslot_%d.json" % [SAVE_DIR, clampi(slot, 1, MAX_SLOTS)]

func _backup_path(slot: int) -> String:
	return "%sslot_%d.bak" % [SAVE_DIR, clampi(slot, 1, MAX_SLOTS)]

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(_slot_path(slot)) or FileAccess.file_exists(_backup_path(slot))

func get_slot_summary(slot: int) -> Dictionary:
	var data := load_slot(slot)
	if data.is_empty():
		return {"empty": true, "slot": slot}
	var room_id: String = data.get("room_id", "fe_start")
	var rooms := WorldGraph.get_rooms()
	var room_name: String = rooms.get(room_id, {}).get("name", "Unknown")
	var region_id: String = rooms.get(room_id, {}).get("region", "forgotten")
	var region_name: String = GameData.REGIONS.get(region_id, {}).get("name", "Abyss")
	return {
		"empty": false,
		"slot": slot,
		"room_name": room_name,
		"region_name": region_name,
		"hp": data.get("max_hp", 5),
		"shards": data.get("shards", 0),
		"abilities": data.get("abilities", []).size(),
		"bosses": data.get("defeated_bosses", []).size(),
		"play_time": data.get("play_time", 0.0),
		"updated_at": data.get("updated_at", ""),
	}

func save_slot(slot: int, payload: Dictionary) -> bool:
	var dir_path := ProjectSettings.globalize_path(SAVE_DIR)
	DirAccess.make_dir_recursive_absolute(dir_path)
	var data := payload.duplicate(true)
	data["version"] = SAVE_VERSION
	data["updated_at"] = Time.get_datetime_string_from_system(false, true)
	var json_str := JSON.stringify(data, "\t")
	var path := _slot_path(slot)
	var tmp_path := path + ".tmp"
	var bak_path := _backup_path(slot)

	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_warning("SaveManager: Could not open temp save file: %s" % tmp_path)
		return false
	f.store_string(json_str)
	f.flush()
	f.close()

	# Keep previous save as backup before replacing
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(bak_path))
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp_path), ProjectSettings.globalize_path(path))
	if err != OK:
		# Fallback direct write if rename across filesystems fails
		var df := FileAccess.open(path, FileAccess.WRITE)
		if df == null:
			return false
		df.store_string(json_str)
		df.close()
	return true

func load_slot(slot: int) -> Dictionary:
	var path := _slot_path(slot)
	var data := _try_read_json(path)
	if not data.is_empty():
		return _sanitize_save(data)
	# Attempt automatic recovery from backup
	var bak := _backup_path(slot)
	data = _try_read_json(bak)
	if not data.is_empty():
		push_warning("SaveManager: Recovered slot %d from backup." % slot)
		return _sanitize_save(data)
	return {}

func delete_slot(slot: int) -> void:
	for p in [_slot_path(slot), _backup_path(slot)]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

func _try_read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	if text.strip_edges().is_empty():
		return {}
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed

func _sanitize_save(d: Dictionary) -> Dictionary:
	return {
		"version": int(d.get("version", SAVE_VERSION)),
		"room_id": str(d.get("room_id", "fe_start")),
		"checkpoint_id": str(d.get("checkpoint_id", "cp_fe_start")),
		"spawn_x": float(d.get("spawn_x", 12 * 16)),
		"spawn_y": float(d.get("spawn_y", 17 * 16)),
		"hp": int(d.get("hp", 5)),
		"max_hp": maxi(3, int(d.get("max_hp", 5))),
		"void_energy": float(d.get("void_energy", 100.0)),
		"max_void": float(d.get("max_void", 100.0)),
		"shards": maxi(0, int(d.get("shards", 0))),
		"abilities": d.get("abilities", []) if typeof(d.get("abilities", [])) == TYPE_ARRAY else [],
		"defeated_bosses": d.get("defeated_bosses", []) if typeof(d.get("defeated_bosses", [])) == TYPE_ARRAY else [],
		"collected_items": d.get("collected_items", []) if typeof(d.get("collected_items", [])) == TYPE_ARRAY else [],
		"relics": d.get("relics", []) if typeof(d.get("relics", [])) == TYPE_ARRAY else [],
		"lore_read": d.get("lore_read", []) if typeof(d.get("lore_read", [])) == TYPE_ARRAY else [],
		"discovered_rooms": d.get("discovered_rooms", ["fe_start"]) if typeof(d.get("discovered_rooms", [])) == TYPE_ARRAY else ["fe_start"],
		"checkpoints": d.get("checkpoints", ["cp_fe_start"]) if typeof(d.get("checkpoints", [])) == TYPE_ARRAY else ["cp_fe_start"],
		"upgrades": d.get("upgrades", {}) if typeof(d.get("upgrades", {})) == TYPE_DICTIONARY else {},
		"play_time": float(d.get("play_time", 0.0)),
		"updated_at": str(d.get("updated_at", "")),
	}

func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings, "\t"))
		f.close()
	apply_settings()

func load_settings() -> void:
	var d := _try_read_json(SETTINGS_PATH)
	for k in d.keys():
		if settings.has(k):
			settings[k] = d[k]
	apply_settings()

func apply_settings() -> void:
	_set_bus_vol("Master", float(settings.get("master_volume", 0.9)))
	_set_bus_vol("Music", float(settings.get("music_volume", 0.72)))
	_set_bus_vol("SFX", float(settings.get("sfx_volume", 0.85)))
	_set_bus_vol("Ambient", float(settings.get("ambient_volume", 0.6)))
	_set_bus_vol("UI", float(settings.get("ui_volume", 0.8)))
	if not DisplayServer.get_name().begins_with("headless"):
		var vsync_mode := DisplayServer.VSYNC_ENABLED if bool(settings.get("vsync", true)) else DisplayServer.VSYNC_DISABLED
		DisplayServer.window_set_vsync_mode(vsync_mode)

func _set_bus_vol(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		var clamped := clampf(linear, 0.0, 1.0)
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.0001)))
		AudioServer.set_bus_mute(idx, clamped <= 0.001)
