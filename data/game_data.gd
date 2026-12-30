class_name GameData
extends RefCounted

## Static game definitions for ECHOES OF THE ABYSS.
## Centralizes abilities, enemies, bosses, regions, relics, lore, NPCs, and upgrades.

const REGIONS := {
	"forgotten": {
		"name": "The Forgotten Entrance",
		"subtitle": "Where the Ash Still Remembers",
		"music": "forgotten",
		"bg_top": Color(0.055, 0.068, 0.095),
		"bg_bot": Color(0.11, 0.14, 0.16),
		"modulate": Color(0.92, 0.96, 0.94),
		"particle": Color(0.55, 0.92, 0.80, 0.45),
		"map_color": Color(0.32, 0.56, 0.46),
	},
	"drowned": {
		"name": "The Drowned Gardens",
		"subtitle": "Bioluminescent Depths of Sorrow",
		"music": "drowned",
		"bg_top": Color(0.035, 0.085, 0.105),
		"bg_bot": Color(0.07, 0.18, 0.20),
		"modulate": Color(0.84, 0.98, 0.96),
		"particle": Color(0.38, 0.96, 0.88, 0.5),
		"map_color": Color(0.24, 0.62, 0.60),
	},
	"cathedral": {
		"name": "The Iron Cathedral",
		"subtitle": "Choir of Rust and Ember",
		"music": "cathedral",
		"bg_top": Color(0.085, 0.052, 0.058),
		"bg_bot": Color(0.17, 0.10, 0.08),
		"modulate": Color(0.98, 0.90, 0.82),
		"particle": Color(0.98, 0.66, 0.30, 0.5),
		"map_color": Color(0.68, 0.44, 0.28),
	},
	"crystal": {
		"name": "The Crystal Veins",
		"subtitle": "Resonance Carved in Violet Stone",
		"music": "crystal",
		"bg_top": Color(0.068, 0.048, 0.115),
		"bg_bot": Color(0.14, 0.09, 0.24),
		"modulate": Color(0.92, 0.86, 1.0),
		"particle": Color(0.78, 0.52, 1.0, 0.55),
		"map_color": Color(0.54, 0.36, 0.78),
	},
	"throne": {
		"name": "The Hollow Throne",
		"subtitle": "Sanctum of the Silent Crown",
		"music": "throne",
		"bg_top": Color(0.048, 0.032, 0.065),
		"bg_bot": Color(0.12, 0.05, 0.10),
		"modulate": Color(0.95, 0.86, 0.92),
		"particle": Color(0.95, 0.36, 0.54, 0.5),
		"map_color": Color(0.74, 0.28, 0.42),
	},
}

const ABILITIES := {
	"shadow_dash": {
		"name": "Shadow Dash",
		"short": "DASH",
		"desc": "Phase rapidly through danger and cross wide chasms with brief invulnerability.",
		"input_hint": "Dash Button",
		"color": Color(0.45, 0.90, 0.95),
	},
	"aerial_echo": {
		"name": "Aerial Echo",
		"short": "D-JUMP",
		"desc": "Leap a second time in mid-air by manifesting an echo beneath your feet.",
		"input_hint": "Jump in Mid-Air",
		"color": Color(0.58, 0.98, 0.82),
	},
	"grasp": {
		"name": "Grasp",
		"short": "CLIMB",
		"desc": "Cling to vertical stone and iron walls, climb upward, and vault to ledges.",
		"input_hint": "Hold Toward Wall + Up",
		"color": Color(0.96, 0.72, 0.36),
	},
	"abyssal_descent": {
		"name": "Abyssal Descent",
		"short": "SLAM",
		"desc": "Plunge violently downward to shatter cracked floors and crush enemies below.",
		"input_hint": "Down + Attack in Air",
		"color": Color(0.82, 0.54, 1.0),
	},
	"void_pulse": {
		"name": "Void Pulse",
		"short": "PULSE",
		"desc": "Fire a piercing bolt of Abyssal energy that triggers resonant crystal seals.",
		"input_hint": "Special Button",
		"color": Color(0.96, 0.38, 0.62),
	},
}

const ENEMIES := {
	"crawler": {
		"name": "Husk Crawler", "row": 0, "hp": 30, "dmg": 1, "speed": 58.0,
		"ai": "patrol", "shards": 10, "region": "forgotten",
	},
	"bat": {
		"name": "Spore Bat", "row": 1, "hp": 22, "dmg": 1, "speed": 78.0,
		"ai": "fly_swoop", "shards": 12, "region": "forgotten",
	},
	"stalker": {
		"name": "Ash Stalker", "row": 2, "hp": 45, "dmg": 1, "speed": 88.0,
		"ai": "charger", "shards": 16, "region": "forgotten",
	},
	"jelly": {
		"name": "Mire Jelly", "row": 3, "hp": 34, "dmg": 1, "speed": 42.0,
		"ai": "fly_hover", "shards": 14, "region": "drowned",
	},
	"vine": {
		"name": "Vine Whipper", "row": 4, "hp": 48, "dmg": 1, "speed": 0.0,
		"ai": "turret", "shards": 18, "region": "drowned",
	},
	"drowned_knight": {
		"name": "Drowned Knight", "row": 5, "hp": 72, "dmg": 2, "speed": 64.0,
		"ai": "charger", "shards": 26, "region": "drowned",
	},
	"sentinel": {
		"name": "Iron Sentinel", "row": 6, "hp": 84, "dmg": 2, "speed": 52.0,
		"ai": "patrol_shield", "shards": 28, "region": "cathedral",
	},
	"acolyte": {
		"name": "Censer Acolyte", "row": 7, "hp": 52, "dmg": 1, "speed": 46.0,
		"ai": "ranged", "shards": 24, "region": "cathedral",
	},
	"gargoyle": {
		"name": "Bell Gargoyle", "row": 8, "hp": 60, "dmg": 2, "speed": 96.0,
		"ai": "fly_swoop", "shards": 30, "region": "cathedral",
	},
	"mite": {
		"name": "Crystal Mite", "row": 9, "hp": 54, "dmg": 1, "speed": 98.0,
		"ai": "jumper", "shards": 25, "region": "crystal",
	},
	"wisp": {
		"name": "Prism Wisp", "row": 10, "hp": 44, "dmg": 2, "speed": 68.0,
		"ai": "fly_ranged", "shards": 28, "region": "crystal",
	},
	"shade": {
		"name": "Void Shade", "row": 11, "hp": 96, "dmg": 2, "speed": 108.0,
		"ai": "charger", "shards": 42, "region": "throne",
	},
}

const BOSSES := {
	"warden": {
		"name": "Warden of the Gate",
		"title": "Silent Oathkeeper",
		"row": 0, "hp": 260, "dmg": 1, "shards": 150,
		"region": "forgotten",
		"reward_ability": "shadow_dash",
		"color": Color(0.45, 0.92, 0.86),
	},
	"bloom": {
		"name": "Leviathan Bloom",
		"title": "Root of the Drowned Choir",
		"row": 1, "hp": 360, "dmg": 2, "shards": 220,
		"region": "drowned",
		"reward_ability": "aerial_echo",
		"color": Color(0.42, 1.0, 0.78),
	},
	"archon": {
		"name": "Archon of Cinders",
		"title": "Herald of the Iron Nave",
		"row": 2, "hp": 460, "dmg": 2, "shards": 300,
		"region": "cathedral",
		"reward_ability": "abyssal_descent",
		"color": Color(1.0, 0.64, 0.28),
	},
	"sovereign": {
		"name": "The Hollow Sovereign",
		"title": "Monarch of the Silent Abyss",
		"row": 3, "hp": 640, "dmg": 2, "shards": 600,
		"region": "throne",
		"reward_ability": "",
		"color": Color(0.96, 0.34, 0.54),
	},
}

const RELICS := {
	"ashen_signet": {"name": "Ashen Signet", "desc": "A soot-stained ring bearing the old kingdom's crest. Increases blade damage by +4."},
	"tide_pearl": {"name": "Tide Pearl", "desc": "Pulses gently with forgotten seawater. Restores Void Energy faster on hit."},
	"iron_rosary": {"name": "Iron Rosary", "desc": "Forged by cathedral wardens. Extends invulnerability frames after taking damage."},
	"prism_lens": {"name": "Prism Lens", "desc": "Focuses Void Pulse into a swifter, stronger beam (+8 pulse damage)."},
	"hollow_crown": {"name": "Fragment of the Crown", "desc": "A sliver of the Sovereign's vow. Echoes whisper of the final truth."},
}

const LORE_TABLETS := {
	"lore_01": {
		"title": "Inscription I — The Descent",
		"text": "When the sun faltered above, the First King carved downward into the quiet dark. They called it refuge. It became a tomb.",
	},
	"lore_02": {
		"title": "Inscription II — The Warden's Oath",
		"text": "None shall pass the upper arch save the bearer of the Echo. We sealed the gates not to keep strangers out, but to keep the silence in.",
	},
	"lore_03": {
		"title": "Inscription III — Drowned Chorus",
		"text": "The gardens drank from a starless sea. Roots coiled around lanterns, and those who listened too long grew gills of luminous moss.",
	},
	"lore_04": {
		"title": "Inscription IV — Iron Liturgy",
		"text": "In the cathedral they forged bells that made no sound. Each strike severed a memory until only obedience remained.",
	},
	"lore_05": {
		"title": "Inscription V — The Prism Fractures",
		"text": "The Crystal Veins sang back at the miners. A single note split the sky beneath the stone and woke the Sovereign's hunger.",
	},
	"lore_06": {
		"title": "Inscription VI — The Empty Seat",
		"text": "A king without a voice rules only shadows. Wanderer, if you still carry a spark of memory, let the Abyss hear your name.",
	},
}

const NPCS := {
	"maris": {
		"name": "Maris, the Cartographer",
		"lines": [
			"Ah... another cloaked shadow drifts down the ash-shaft. Still breathing?",
			"The lower arches are sealed by old magic. Seek the shrines — they remember how to move beyond mortal weight.",
			"Defeat the Warden ahead, and your steps will turn to smoke. I shall mark your path on the map.",
		],
	},
	"orren": {
		"name": "Orren of the Bell",
		"lines": [
			"Can you hear it? The Iron Cathedral rings even without its clappers.",
			"Below the cracked stones lie older vaults. Only a heavy plunge from above can break the seal.",
			"When the Archon falls, take his ember to the Violet Veins. The throne waits behind the resonant lock.",
		],
	},
	"vela": {
		"name": "Vela, Last Archivist",
		"lines": [
			"You made it through the crystal choir. Very few echoes reach this deep intact.",
			"The Sovereign does not hate you. They merely forgot how to end a reign that outlived its kingdom.",
			"Cross the Sanctum Threshold, Wanderer. Bring silence to a rightful rest.",
		],
	},
}

const UPGRADES := {
	"blade_edge": {"name": "Tempered Echo Blade", "desc": "+5 Melee Attack Damage", "cost": 60, "max_level": 4},
	"vital_vessel": {"name": "Vital Vessel", "desc": "+1 Maximum Health", "cost": 80, "max_level": 5},
	"void_well": {"name": "Void Reservoir", "desc": "+25 Maximum Void Energy", "cost": 70, "max_level": 3},
}

const CREDITS := [
	"ECHOES OF THE ABYSS",
	"An Original Android-First 2D Metroidvania",
	"",
	"Design, Code, Pixel Art & Audio",
	"Autonomous Indie Studio Pipeline",
	"",
	"Engine: Godot 4.4.1 (Mobile Renderer)",
	"Language: GDScript",
	"Target: Android (ARM64 / ARMv7)",
	"",
	"Thank you for wandering the Abyss.",
]
