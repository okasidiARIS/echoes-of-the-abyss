class_name RoomBuilder
extends RefCounted

## Builds complete Godot 4 TileMapLayer rooms from WorldGraph definitions.
## Generates crisp regional TileSetAtlasSource with physics collisions,
## atmospheric gradient backdrop, ambient particles, props, enemies, bosses, and exits.

const TILES := 16

static func build_room(root: Node2D, room_id: String, on_exit: Callable) -> Vector2:
	for c in root.get_children():
		c.queue_free()

	var rooms := WorldGraph.get_rooms()
	var data: Dictionary = rooms.get(room_id, rooms["fe_start"])
	var region_id: String = data.get("region", "forgotten")
	var reg: Dictionary = GameData.REGIONS.get(region_id, GameData.REGIONS["forgotten"])
	var sz: Vector2i = data.get("size", Vector2i(48, 22))
	var px_size := Vector2(sz.x * TILES, sz.y * TILES)

	# Atmospheric background gradient rect
	var bg := ColorRect.new()
	bg.size = px_size
	bg.color = reg.get("bg_top", Color(0.05, 0.06, 0.09))
	bg.z_index = -20
	root.add_child(bg)

	var bg_low := ColorRect.new()
	bg_low.position = Vector2(0, px_size.y * 0.45)
	bg_low.size = Vector2(px_size.x, px_size.y * 0.55)
	bg_low.color = reg.get("bg_bot", Color(0.10, 0.12, 0.16))
	bg_low.z_index = -19
	root.add_child(bg_low)

	# Build regional TileSet using generated PNG atlas
	var atlas_path := "res://assets/sprites/tiles_%s.png" % region_id
	var ts := _create_tileset(atlas_path)

	var bg_layer := TileMapLayer.new()
	bg_layer.tile_set = ts
	bg_layer.modulate = Color(0.68, 0.68, 0.78, 0.55)
	bg_layer.z_index = -10
	root.add_child(bg_layer)

	var solid_layer := TileMapLayer.new()
	solid_layer.tile_set = ts
	solid_layer.z_index = 0
	root.add_child(solid_layer)

	var deco_layer := TileMapLayer.new()
	deco_layer.tile_set = ts
	deco_layer.z_index = -2
	root.add_child(deco_layer)

	# Background masonry fill
	for y in range(2, sz.y - 2):
		for x in range(2, sz.x - 2):
			if (x + y) % 5 == 0 or y > sz.y - 6:
				bg_layer.set_cell(Vector2i(x, y), 0, Vector2i(7, 0))

	# Outer solid border (with openings carved for exits)
	var exits: Array = data.get("exits", [])
	for x in range(sz.x):
		for y in range(sz.y):
			var is_border := (x <= 1 or x >= sz.x - 2 or y <= 1 or y >= sz.y - 2)
			if not is_border:
				continue
			if _point_in_exit(Vector2i(x, y), exits):
				continue
			var tile_coord := Vector2i(0, 0) if y == sz.y - 2 else Vector2i(1, 0)
			if y <= 1:
				tile_coord = Vector2i(2, 0)
			solid_layer.set_cell(Vector2i(x, y), 0, tile_coord)

	# Platforms
	for p in data.get("platforms", []):
		var pr: Rect2i = p
		for x in range(pr.position.x, pr.position.x + pr.size.x):
			solid_layer.set_cell(Vector2i(x, pr.position.y), 0, Vector2i(0, 0))

	# Interior climbable walls
	for w in data.get("walls", []):
		var wr: Rect2i = w
		for x in range(wr.position.x, wr.position.x + wr.size.x):
			for y in range(wr.position.y, wr.position.y + wr.size.y):
				solid_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 0))

	# Spikes
	for sp in data.get("spikes", []):
		var sr: Rect2i = sp
		for x in range(sr.position.x, sr.position.x + sr.size.x):
			deco_layer.set_cell(Vector2i(x, sr.position.y), 0, Vector2i(5, 0))
		root.add_child(WorldObjects.make_hazard_rect(sr))

	# Breakable floor
	if data.has("breakable_floor"):
		root.add_child(WorldObjects.make_breakable_floor(data["breakable_floor"]))

	# Decorative lanterns/crystals
	for dp in data.get("deco", []):
		var cell := Vector2i(int(dp.x), int(dp.y))
		deco_layer.set_cell(cell, 0, Vector2i(2, 1))
		# Soft fake-light glow halo (Android GPU-friendly!)
		var halo := ColorRect.new()
		halo.size = Vector2(56, 56)
		halo.position = Vector2(cell.x * TILES - 20, cell.y * TILES - 20)
		var pc: Color = reg.get("particle", Color.CYAN)
		halo.color = Color(pc.r, pc.g, pc.b, 0.08)
		halo.z_index = -5
		root.add_child(halo)

	# Ambient floating particles (optimized for mid-range Android)
	var amb := CPUParticles2D.new()
	amb.position = px_size * 0.5
	amb.amount = 22
	amb.lifetime = 4.2
	amb.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	amb.emission_rect_extents = px_size * 0.48
	amb.direction = Vector2(0.2, -1.0)
	amb.gravity = Vector2(0, -4)
	amb.initial_velocity_min = 6.0
	amb.initial_velocity_max = 18.0
	amb.scale_amount_min = 1.5
	amb.scale_amount_max = 3.0
	amb.color = reg.get("particle", Color(0.7, 0.9, 1.0, 0.4))
	amb.z_index = 4
	root.add_child(amb)

	# Checkpoints
	for cp in data.get("checkpoints", []):
		root.add_child(WorldObjects.make_checkpoint(cp["id"], cp["pos"] * TILES))

	# Lore tablets
	for lr in data.get("lore", []):
		root.add_child(WorldObjects.make_lore_tablet(lr["id"], lr["pos"] * TILES))

	# NPCs
	for n in data.get("npcs", []):
		root.add_child(WorldObjects.make_npc(n["id"], n["pos"] * TILES))

	# Collectibles
	for c in data.get("collectibles", []):
		if not GameManager.collected_items.has(c["id"]):
			root.add_child(WorldObjects.make_collectible(c["id"], c["kind"], c["pos"] * TILES, c.get("relic_id", "")))

	# Ability Shrine
	if data.has("ability_shrine"):
		var sh: Dictionary = data["ability_shrine"]
		var req_boss: String = sh.get("requires_boss", "")
		var can_show := (req_boss.is_empty() or GameManager.defeated_bosses.has(req_boss)) and not GameManager.has_ability(sh["id"])
		if can_show:
			root.add_child(WorldObjects.make_ability_shrine(sh["id"], sh["pos"] * TILES))

	# Enemies
	for e in data.get("enemies", []):
		var en := EnemyBase.new()
		en.setup(e["type"], e["pos"] * TILES)
		root.add_child(en)

	# Boss
	if data.has("boss"):
		var b: Dictionary = data["boss"]
		if not GameManager.defeated_bosses.has(b["id"]):
			var boss := BossBase.new()
			boss.setup(b["id"], b["pos"] * TILES)
			root.add_child(boss)

	# Exits & Ability Gates
	for ex in exits:
		var er: Rect2i = ex["rect"]
		var req: String = ex.get("requires", "")
		var locked := (not req.is_empty()) and (not GameManager.has_ability(req))
		var portal := Area2D.new()
		portal.collision_layer = 32
		portal.collision_mask = 2
		portal.position = Vector2(er.position.x * TILES + er.size.x * 8, er.position.y * TILES + er.size.y * 8)
		var pcol := CollisionShape2D.new()
		var pr := RectangleShape2D.new()
		pr.size = Vector2(er.size.x * TILES, er.size.y * TILES)
		pcol.shape = pr
		portal.add_child(pcol)

		var indicator := ColorRect.new()
		indicator.size = pr.size
		indicator.position = -pr.size * 0.5
		if locked:
			indicator.color = Color(0.86, 0.24, 0.36, 0.42)
		else:
			var pc2: Color = reg.get("particle", Color.CYAN)
			indicator.color = Color(pc2.r, pc2.g, pc2.b, 0.16)
		portal.add_child(indicator)

		var target_room: String = ex["to"]
		var target_spawn: Vector2 = ex["to_spawn"] * TILES
		portal.body_entered.connect(func(body: Node):
			if not body.is_in_group("player"):
				return
			if not req.is_empty() and not GameManager.has_ability(req):
				var ab_name: String = GameData.ABILITIES.get(req, {}).get("name", req)
				GameManager.toast_requested.emit("SEALED PASSAGE", "Requires ability: " + ab_name, Color(1.0, 0.42, 0.52))
				return
			on_exit.call(target_room, target_spawn)
		)
		root.add_child(portal)

	return px_size

static func _point_in_exit(p: Vector2i, exits: Array) -> bool:
	for ex in exits:
		var r: Rect2i = ex["rect"]
		if r.has_point(p):
			return true
	return false

static func _create_tileset(atlas_path: String) -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILES, TILES)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	var tex: Texture2D = load(atlas_path)
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(TILES, TILES)

	var full_poly := PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
	])

	for row in range(2):
		for col in range(8):
			src.create_tile(Vector2i(col, row))

	ts.add_source(src, 0)

	for row in range(2):
		for col in range(8):
			var coord := Vector2i(col, row)
			# Solid collision tiles
			if (row == 0 and col in [0, 1, 2, 3, 6]) or (row == 1 and col in [0, 1, 6, 7]):
				var td := src.get_tile_data(coord, 0)
				td.add_collision_polygon(0)
				td.set_collision_polygon_points(0, 0, full_poly)
			elif row == 0 and col == 4:
				var td2 := src.get_tile_data(coord, 0)
				td2.add_collision_polygon(0)
				td2.set_collision_polygon_points(0, 0, PackedVector2Array([
					Vector2(-8, -8), Vector2(8, -8), Vector2(8, -2), Vector2(-8, -2)
				]))
				td2.set_collision_polygon_one_way(0, 0, true)

	return ts
