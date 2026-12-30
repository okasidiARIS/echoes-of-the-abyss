class_name WorldGraph
extends RefCounted

## Complete interconnected 20-room world across all 5 regions of ECHOES OF THE ABYSS.
## Coordinates use 16px tiles (typical room 48x24 = 768x384 px, rendered crisply on 1280x720 with smooth Camera2D).
## Map coordinates (map_pos) drive the live explored-room world map.

const TILE_SIZE := 16

static func get_rooms() -> Dictionary:
	return {
		# =====================================================================
		# REGION 1: THE FORGOTTEN ENTRANCE (4 rooms + 1 secret)
		# =====================================================================
		"fe_start": {
			"name": "Ashfall Threshold",
			"region": "forgotten",
			"map_pos": Vector2i(0, 1),
			"size": Vector2i(48, 22),
			"spawn": Vector2(8, 17),
			"exits": [
				{"id": "east", "rect": Rect2i(46, 13, 2, 6), "to": "fe_hall", "to_spawn": Vector2(3, 17)},
				{"id": "down", "rect": Rect2i(20, 20, 6, 2), "to": "dg_entry", "to_spawn": Vector2(8, 4), "requires": "abyssal_descent"},
			],
			"checkpoints": [{"id": "cp_fe_start", "pos": Vector2(12, 18)}],
			"lore": [{"id": "lore_01", "pos": Vector2(28, 18)}],
			"npcs": [{"id": "maris", "pos": Vector2(18, 18)}],
			"enemies": [
				{"type": "crawler", "pos": Vector2(34, 18)},
				{"type": "bat", "pos": Vector2(38, 10)},
			],
			"collectibles": [
				{"id": "hp_fe_1", "kind": "health_shard", "pos": Vector2(6, 10)},
			],
			"platforms": [
				Rect2i(4, 13, 8, 1),
				Rect2i(14, 10, 8, 1),
				Rect2i(26, 14, 8, 1),
				Rect2i(36, 12, 6, 1),
			],
			"walls": [],
			"spikes": [Rect2i(22, 19, 4, 1)],
			"breakable_floor": Rect2i(20, 19, 6, 2),
			"deco": [Vector2(10, 18), Vector2(24, 18), Vector2(40, 18)],
		},
		"fe_hall": {
			"name": "Hall of Forgotten Arches",
			"region": "forgotten",
			"map_pos": Vector2i(1, 1),
			"size": Vector2i(52, 22),
			"spawn": Vector2(3, 17),
			"exits": [
				{"id": "west", "rect": Rect2i(0, 13, 2, 6), "to": "fe_start", "to_spawn": Vector2(44, 17)},
				{"id": "east", "rect": Rect2i(50, 13, 2, 6), "to": "fe_warden", "to_spawn": Vector2(3, 17)},
				{"id": "up", "rect": Rect2i(22, 0, 6, 2), "to": "fe_secret", "to_spawn": Vector2(12, 14), "requires": "aerial_echo"},
			],
			"lore": [{"id": "lore_02", "pos": Vector2(14, 18)}],
			"enemies": [
				{"type": "crawler", "pos": Vector2(18, 18)},
				{"type": "stalker", "pos": Vector2(32, 18)},
				{"type": "bat", "pos": Vector2(26, 9)},
				{"type": "crawler", "pos": Vector2(42, 18)},
			],
			"collectibles": [
				{"id": "relic_signet", "kind": "relic", "relic_id": "ashen_signet", "pos": Vector2(44, 9)},
			],
			"platforms": [
				Rect2i(8, 14, 7, 1),
				Rect2i(19, 11, 10, 1),
				Rect2i(22, 6, 6, 1),
				Rect2i(34, 14, 7, 1),
				Rect2i(40, 10, 7, 1),
			],
			"walls": [Rect2i(28, 14, 2, 5)],
			"spikes": [Rect2i(15, 19, 4, 1)],
			"deco": [Vector2(6, 18), Vector2(24, 18), Vector2(46, 18)],
		},
		"fe_secret": {
			"name": "Hidden Reliquary",
			"region": "forgotten",
			"secret": true,
			"map_pos": Vector2i(1, 0),
			"size": Vector2i(30, 18),
			"spawn": Vector2(12, 14),
			"exits": [
				{"id": "down", "rect": Rect2i(10, 16, 6, 2), "to": "fe_hall", "to_spawn": Vector2(25, 5)},
			],
			"collectibles": [
				{"id": "hp_fe_secret", "kind": "health_shard", "pos": Vector2(15, 8)},
				{"id": "void_fe_secret", "kind": "void_vessel", "pos": Vector2(22, 12)},
			],
			"enemies": [{"type": "bat", "pos": Vector2(18, 7)}],
			"platforms": [Rect2i(8, 12, 6, 1), Rect2i(12, 9, 6, 1), Rect2i(19, 13, 6, 1)],
			"walls": [],
			"spikes": [],
			"deco": [Vector2(5, 15), Vector2(25, 15)],
		},
		"fe_warden": {
			"name": "Gate of the Oathkeeper",
			"region": "forgotten",
			"map_pos": Vector2i(2, 1),
			"size": Vector2i(48, 22),
			"spawn": Vector2(3, 17),
			"exits": [
				{"id": "west", "rect": Rect2i(0, 13, 2, 6), "to": "fe_hall", "to_spawn": Vector2(48, 17)},
				{"id": "east", "rect": Rect2i(46, 13, 2, 6), "to": "dg_entry", "to_spawn": Vector2(3, 17)},
			],
			"checkpoints": [{"id": "cp_fe_warden", "pos": Vector2(7, 18)}],
			"boss": {"id": "warden", "pos": Vector2(34, 16)},
			"ability_shrine": {"id": "shadow_dash", "pos": Vector2(40, 18), "requires_boss": "warden"},
			"platforms": [Rect2i(12, 13, 7, 1), Rect2i(24, 12, 7, 1), Rect2i(35, 13, 6, 1)],
			"walls": [],
			"spikes": [],
			"deco": [Vector2(10, 18), Vector2(24, 18), Vector2(38, 18)],
		},

		# =====================================================================
		# REGION 2: THE DROWNED GARDENS (4 rooms)
		# =====================================================================
		"dg_entry": {
			"name": "Flooded Cloister",
			"region": "drowned",
			"map_pos": Vector2i(3, 1),
			"size": Vector2i(50, 22),
			"spawn": Vector2(3, 17),
			"exits": [
				{"id": "west", "rect": Rect2i(0, 13, 2, 6), "to": "fe_warden", "to_spawn": Vector2(44, 17)},
				{"id": "east", "rect": Rect2i(48, 13, 2, 6), "to": "dg_canopy", "to_spawn": Vector2(3, 17)},
				{"id": "down", "rect": Rect2i(24, 20, 6, 2), "to": "ic_nave", "to_spawn": Vector2(6, 4), "requires": "shadow_dash"},
			],
			"checkpoints": [{"id": "cp_dg_entry", "pos": Vector2(8, 18)}],
			"lore": [{"id": "lore_03", "pos": Vector2(18, 18)}],
			"enemies": [
				{"type": "jelly", "pos": Vector2(20, 10)},
				{"type": "vine", "pos": Vector2(30, 18)},
				{"type": "drowned_knight", "pos": Vector2(40, 18)},
			],
			"platforms": [Rect2i(11, 14, 7, 1), Rect2i(22, 11, 8, 1), Rect2i(34, 14, 8, 1)],
			"walls": [],
			"spikes": [Rect2i(20, 19, 3, 1), Rect2i(33, 19, 4, 1)],
			"deco": [Vector2(6, 18), Vector2(26, 18), Vector2(44, 18)],
		},
		"dg_canopy": {
			"name": "Bioluminescent Canopy",
			"region": "drowned",
			"map_pos": Vector2i(4, 1),
			"size": Vector2i(52, 24),
			"spawn": Vector2(3, 19),
			"exits": [
				{"id": "west", "rect": Rect2i(0, 15, 2, 6), "to": "dg_entry", "to_spawn": Vector2(46, 17)},
				{"id": "east", "rect": Rect2i(50, 15, 2, 6), "to": "dg_bloom", "to_spawn": Vector2(3, 17)},
				{"id": "up", "rect": Rect2i(42, 0, 6, 2), "to": "cv_entry", "to_spawn": Vector2(6, 17), "requires": "grasp"},
			],
			"enemies": [
				{"type": "jelly", "pos": Vector2(14, 11)},
				{"type": "jelly", "pos": Vector2(28, 9)},
				{"type": "vine", "pos": Vector2(22, 20)},
				{"type": "drowned_knight", "pos": Vector2(38, 20)},
			],
			"collectibles": [
				{"id": "relic_pearl", "kind": "relic", "relic_id": "tide_pearl", "pos": Vector2(14, 8)},
			],
			"platforms": [
				Rect2i(8, 16, 7, 1),
				Rect2i(10, 10, 8, 1),
				Rect2i(22, 14, 8, 1),
				Rect2i(32, 11, 7, 1),
				Rect2i(40, 7, 8, 1),
			],
			"walls": [Rect2i(47, 5, 2, 10)],
			"spikes": [Rect2i(16, 21, 5, 1)],
			"deco": [Vector2(5, 20), Vector2(30, 20), Vector2(46, 20)],
		},
		"dg_bloom": {
			"name": "Sanctuary of the Bloom",
			"region": "drowned",
			"map_pos": Vector2i(5, 1),
			"size": Vector2i(48, 22),
			"spawn": Vector2(3, 17),
			"exits": [
				{"id": "west", "rect": Rect2i(0, 13, 2, 6), "to": "dg_canopy", "to_spawn": Vector2(48, 19)},
				{"id": "east", "rect": Rect2i(46, 13, 2, 6), "to": "ic_gate", "to_spawn": Vector2(3, 17)},
			],
			"checkpoints": [{"id": "cp_dg_bloom", "pos": Vector2(7, 18)}],
			"boss": {"id": "bloom", "pos": Vector2(33, 15)},
			"ability_shrine": {"id": "aerial_echo", "pos": Vector2(40, 18), "requires_boss": "bloom"},
			"platforms": [Rect2i(11, 13, 8, 1), Rect2i(24, 10, 8, 1), Rect2i(35, 13, 7, 1)],
			"walls": [],
			"spikes": [],
			"deco": [Vector2(10, 18), Vector2(24, 18), Vector2(38, 18)],
		},

		# =====================================================================
		# REGION 3: THE IRON CATHEDRAL (4 rooms)
		# =====================================================================
		"ic_gate": {
			"name": "Iron Choir Gate",
			"region": "cathedral",
			"map_pos": Vector2i(5, 2),
			"size": Vector2i(50, 22),
			"spawn": Vector2(3, 17),
			"exits": [
				{"id": "west", "rect": Rect2i(0, 13, 2, 6), "to": "dg_bloom", "to_spawn": Vector2(44, 17)},
				{"id": "west_low", "rect": Rect2i(0, 4, 2, 6), "to": "ic_nave", "to_spawn": Vector2(44, 17)},
				{"id": "east", "rect": Rect2i(48, 13, 2, 6), "to": "ic_nave", "to_spawn": Vector2(3, 17)},
			],
			"checkpoints": [{"id": "cp_ic_gate", "pos": Vector2(8, 18)}],
			"npcs": [{"id": "orren", "pos": Vector2(14, 18)}],
			"lore": [{"id": "lore_04", "pos": Vector2(24, 18)}],
			"enemies": [
				{"type": "sentinel", "pos": Vector2(30, 18)},
				{"type": "acolyte", "pos": Vector2(40, 12)},
			],
			"platforms": [Rect2i(12, 13, 8, 1), Rect2i(24, 10, 8, 1), Rect2i(36, 13, 8, 1), Rect2i(4, 9, 6, 1)],
			"walls": [],
			"spikes": [Rect2i(18, 19, 4, 1)],
			"deco": [Vector2(6, 18), Vector2(28, 18), Vector2(44, 18)],
		},
		"ic_nave": {
			"name": "The Iron Nave",
			"region": "cathedral",
			"map_pos": Vector2i(4, 2),
			"size": Vector2i(52, 24),
			"spawn": Vector2(3, 19),
			"exits": [
				{"id": "east", "rect": Rect2i(50, 15, 2, 6), "to": "ic_gate", "to_spawn": Vector2(4, 8)},
				{"id": "west", "rect": Rect2i(0, 15, 2, 6), "to": "ic_belltower", "to_spawn": Vector2(44, 17)},
				{"id": "up", "rect": Rect2i(4, 0, 6, 2), "to": "dg_entry", "to_spawn": Vector2(26, 17)},
			],
			"enemies": [
				{"type": "sentinel", "pos": Vector2(20, 20)},
				{"type": "gargoyle", "pos": Vector2(30, 10)},
				{"type": "acolyte", "pos": Vector2(40, 14)},
			],
			"ability_shrine": {"id": "grasp", "pos": Vector2(12, 11)},
			"collectibles": [
				{"id": "relic_rosary", "kind": "relic", "relic_id": "iron_rosary", "pos": Vector2(44, 8)},
			],
			"platforms": [
				Rect2i(8, 12, 8, 1),
				Rect2i(20, 16, 8, 1),
				Rect2i(32, 12, 8, 1),
				Rect2i(38, 15, 8, 1),
				Rect2i(41, 9, 7, 1),
			],
			"walls": [Rect2i(17, 10, 2, 10)],
			"spikes": [Rect2i(26, 21, 5, 1)],
			"deco": [Vector2(8, 20), Vector2(28, 20), Vector2(44, 20)],
		},
		"ic_belltower": {
			"name": "Belltower of Cinders",
			"region": "cathedral",
			"map_pos": Vector2i(3, 2),
			"size": Vector2i(48, 22),
			"spawn": Vector2(44, 17),
			"exits": [
				{"id": "east", "rect": Rect2i(46, 13, 2, 6), "to": "ic_nave", "to_spawn": Vector2(3, 19)},
				{"id": "west", "rect": Rect2i(0, 13, 2, 6), "to": "cv_entry", "to_spawn": Vector2(44, 17)},
			],
			"checkpoints": [{"id": "cp_ic_bell", "pos": Vector2(41, 18)}],
			"boss": {"id": "archon", "pos": Vector2(18, 16)},
			"ability_shrine": {"id": "abyssal_descent", "pos": Vector2(8, 18), "requires_boss": "archon"},
			"platforms": [Rect2i(10, 13, 7, 1), Rect2i(22, 10, 8, 1), Rect2i(34, 13, 7, 1)],
			"walls": [],
			"spikes": [],
			"deco": [Vector2(10, 18), Vector2(24, 18), Vector2(38, 18)],
		},

		# =====================================================================
		# REGION 4: THE CRYSTAL VEINS (3 rooms + 1 secret)
		# =====================================================================
		"cv_entry": {
			"name": "Violet Fracture",
			"region": "crystal",
			"map_pos": Vector2i(3, 0),
			"size": Vector2i(50, 22),
			"spawn": Vector2(44, 17),
			"exits": [
				{"id": "east", "rect": Rect2i(48, 13, 2, 6), "to": "ic_belltower", "to_spawn": Vector2(4, 17)},
				{"id": "west", "rect": Rect2i(0, 13, 2, 6), "to": "cv_prism", "to_spawn": Vector2(44, 17)},
				{"id": "down", "rect": Rect2i(6, 20, 6, 2), "to": "dg_canopy", "to_spawn": Vector2(44, 5)},
			],
			"checkpoints": [{"id": "cp_cv_entry", "pos": Vector2(39, 18)}],
			"lore": [{"id": "lore_05", "pos": Vector2(26, 18)}],
			"enemies": [
				{"type": "mite", "pos": Vector2(30, 18)},
				{"type": "wisp", "pos": Vector2(18, 10)},
				{"type": "mite", "pos": Vector2(12, 18)},
			],
			"collectibles": [
				{"id": "hp_cv_1", "kind": "health_shard", "pos": Vector2(24, 8)},
			],
			"platforms": [Rect2i(10, 14, 7, 1), Rect2i(21, 10, 8, 1), Rect2i(32, 14, 8, 1)],
			"walls": [],
			"spikes": [Rect2i(16, 19, 4, 1), Rect2i(35, 19, 3, 1)],
			"deco": [Vector2(8, 18), Vector2(24, 18), Vector2(42, 18)],
		},
		"cv_prism": {
			"name": "Chamber of Resonance",
			"region": "crystal",
			"map_pos": Vector2i(2, 0),
			"size": Vector2i(50, 22),
			"spawn": Vector2(44, 17),
			"exits": [
				{"id": "east", "rect": Rect2i(48, 13, 2, 6), "to": "cv_entry", "to_spawn": Vector2(4, 17)},
				{"id": "west", "rect": Rect2i(0, 13, 2, 6), "to": "ht_approach", "to_spawn": Vector2(44, 17), "requires": "void_pulse"},
			],
			"ability_shrine": {"id": "void_pulse", "pos": Vector2(24, 10)},
			"collectibles": [
				{"id": "relic_lens", "kind": "relic", "relic_id": "prism_lens", "pos": Vector2(10, 9)},
				{"id": "void_cv_1", "kind": "void_vessel", "pos": Vector2(36, 9)},
			],
			"enemies": [
				{"type": "wisp", "pos": Vector2(16, 12)},
				{"type": "mite", "pos": Vector2(28, 18)},
				{"type": "wisp", "pos": Vector2(38, 12)},
			],
			"platforms": [Rect2i(7, 10, 7, 1), Rect2i(18, 12, 12, 1), Rect2i(33, 10, 7, 1), Rect2i(12, 15, 7, 1), Rect2i(31, 15, 7, 1)],
			"walls": [],
			"spikes": [Rect2i(22, 19, 6, 1)],
			"deco": [Vector2(6, 18), Vector2(24, 18), Vector2(42, 18)],
		},

		# =====================================================================
		# REGION 5: THE HOLLOW THRONE (2 rooms)
		# =====================================================================
		"ht_approach": {
			"name": "Causeway of Silent Kings",
			"region": "throne",
			"map_pos": Vector2i(1, 2),
			"size": Vector2i(50, 22),
			"spawn": Vector2(44, 17),
			"exits": [
				{"id": "east", "rect": Rect2i(48, 13, 2, 6), "to": "cv_prism", "to_spawn": Vector2(4, 17)},
				{"id": "west", "rect": Rect2i(0, 13, 2, 6), "to": "ht_sanctum", "to_spawn": Vector2(44, 17)},
			],
			"checkpoints": [{"id": "cp_ht_approach", "pos": Vector2(38, 18)}],
			"npcs": [{"id": "vela", "pos": Vector2(32, 18)}],
			"lore": [{"id": "lore_06", "pos": Vector2(24, 18)}],
			"enemies": [
				{"type": "shade", "pos": Vector2(18, 18)},
				{"type": "wisp", "pos": Vector2(12, 10)},
			],
			"collectibles": [
				{"id": "hp_ht_1", "kind": "health_shard", "pos": Vector2(24, 10)},
			],
			"platforms": [Rect2i(10, 14, 8, 1), Rect2i(21, 11, 8, 1), Rect2i(32, 14, 8, 1)],
			"walls": [],
			"spikes": [Rect2i(14, 19, 4, 1)],
			"deco": [Vector2(6, 18), Vector2(22, 18), Vector2(42, 18)],
		},
		"ht_sanctum": {
			"name": "The Hollow Throne",
			"region": "throne",
			"map_pos": Vector2i(0, 2),
			"size": Vector2i(50, 24),
			"spawn": Vector2(44, 19),
			"exits": [
				{"id": "east", "rect": Rect2i(48, 15, 2, 6), "to": "ht_approach", "to_spawn": Vector2(4, 17)},
			],
			"checkpoints": [{"id": "cp_ht_sanctum", "pos": Vector2(42, 20)}],
			"boss": {"id": "sovereign", "pos": Vector2(18, 18)},
			"collectibles": [
				{"id": "relic_crown", "kind": "relic", "relic_id": "hollow_crown", "pos": Vector2(10, 18)},
			],
			"platforms": [Rect2i(9, 14, 8, 1), Rect2i(21, 11, 8, 1), Rect2i(33, 14, 8, 1)],
			"walls": [],
			"spikes": [],
			"deco": [Vector2(8, 20), Vector2(24, 20), Vector2(40, 20)],
		},
	}
