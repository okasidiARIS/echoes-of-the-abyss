class_name WorldObjects
extends RefCounted

## Factory for reusable interactive world nodes:
## Checkpoints, Ability Shrines, Lore Tablets, Collectibles, NPCs,
## Portal Doors (with Ability Gates), Spikes, and Breakable Floors.

static func make_checkpoint(cp_id: String, pos: Vector2) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = 32
	a.collision_mask = 2
	a.position = pos
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/objects.png")
	spr.hframes = 8
	spr.frame = 1 if GameManager.checkpoints.has(cp_id) else 0
	spr.position = Vector2(0, -10)
	a.add_child(spr)
	var col := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(28, 32)
	col.shape = r
	col.position = Vector2(0, -10)
	a.add_child(col)
	var s := _attach_interact_script(a, "checkpoint", {"id": cp_id, "sprite": spr})
	return s

static func make_ability_shrine(ability_id: String, pos: Vector2) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = 32
	a.collision_mask = 2
	a.position = pos
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/objects.png")
	spr.hframes = 8
	spr.frame = 2
	spr.position = Vector2(0, -10)
	a.add_child(spr)
	var col := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(28, 32)
	col.shape = r
	col.position = Vector2(0, -10)
	a.add_child(col)
	return _attach_interact_script(a, "shrine", {"id": ability_id, "sprite": spr})

static func make_lore_tablet(lore_id: String, pos: Vector2) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = 32
	a.collision_mask = 2
	a.position = pos
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/objects.png")
	spr.hframes = 8
	spr.frame = 3
	spr.position = Vector2(0, -10)
	a.add_child(spr)
	var col := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(26, 28)
	col.shape = r
	col.position = Vector2(0, -10)
	a.add_child(col)
	return _attach_interact_script(a, "lore", {"id": lore_id})

static func make_npc(npc_id: String, pos: Vector2) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = 32
	a.collision_mask = 2
	a.position = pos
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/objects.png")
	spr.hframes = 8
	spr.frame = 6
	spr.position = Vector2(0, -10)
	a.add_child(spr)
	var col := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(32, 32)
	col.shape = r
	col.position = Vector2(0, -10)
	a.add_child(col)
	return _attach_interact_script(a, "npc", {"id": npc_id})

static func make_collectible(item_id: String, kind: String, pos: Vector2, extra: String = "") -> Area2D:
	var a := Area2D.new()
	a.collision_layer = 32
	a.collision_mask = 2
	a.position = pos
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/objects.png")
	spr.hframes = 8
	spr.frame = 4 if kind == "relic" else (5 if kind == "health_shard" else 7)
	spr.position = Vector2(0, -8)
	a.add_child(spr)
	var col := CollisionShape2D.new()
	var r := CircleShape2D.new()
	r.radius = 12.0
	col.shape = r
	col.position = Vector2(0, -8)
	a.add_child(col)
	a.body_entered.connect(func(body: Node):
		if body.is_in_group("player"):
			GameManager.collect_item(item_id, kind, extra)
			a.queue_free()
	)
	return a

static func make_hazard_rect(rect: Rect2i) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = 64
	a.collision_mask = 2
	var px_size := Vector2(rect.size.x * 16, rect.size.y * 12)
	a.position = Vector2(rect.position.x * 16, rect.position.y * 16) + Vector2(rect.size.x * 8, rect.size.y * 10)
	var col := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = px_size
	col.shape = r
	a.add_child(col)
	a.body_entered.connect(func(body: Node):
		if body.is_in_group("player") and body.has_method("take_player_damage"):
			body.take_player_damage(1, a.global_position)
	)
	return a

static func make_breakable_floor(rect: Rect2i) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.add_to_group("breakable_floor")
	b.collision_layer = 1
	b.collision_mask = 2
	var px_pos := Vector2(rect.position.x * 16 + rect.size.x * 8, rect.position.y * 16 + rect.size.y * 8)
	b.position = px_pos
	var col := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(rect.size.x * 16, rect.size.y * 16)
	col.shape = r
	b.add_child(col)
	var vis := ColorRect.new()
	vis.size = Vector2(rect.size.x * 16, rect.size.y * 16)
	vis.position = -vis.size * 0.5
	vis.color = Color(0.28, 0.22, 0.34, 0.92)
	b.add_child(vis)
	var s := GDScript.new()
	s.source_code = """extends StaticBody2D
func shatter():
\tAudioManager.play_sfx("slam", 0.1)
\tGameManager.toast_requested.emit("SEAL SHATTERED", "A hidden passage opens beneath you!", Color(0.84, 0.56, 1.0))
\tqueue_free()
"""
	s.reload()
	b.set_script(s)
	return b

static func _attach_interact_script(node: Area2D, kind: String, meta: Dictionary) -> Area2D:
	var s := GDScript.new()
	s.source_code = """extends Area2D
var kind := ""
var obj_id := ""
var obj_sprite: Sprite2D = null
func _ready():
\tbody_entered.connect(_on_enter)
\tbody_exited.connect(_on_exit)
func _on_enter(body):
\tif body.is_in_group("player"):
\t\tbody.nearby_interactable = self
\t\tif kind == "checkpoint" or kind == "shrine":
\t\t\tinteract(body)
func _on_exit(body):
\tif body.is_in_group("player") and body.nearby_interactable == self:
\t\tbody.nearby_interactable = null
func interact(_player):
\tif kind == "checkpoint":
\t\tGameManager.activate_checkpoint(obj_id, global_position + Vector2(0, -12))
\t\tif obj_sprite:
\t\t\tobj_sprite.frame = 1
\telif kind == "shrine":
\t\tif not GameManager.has_ability(obj_id):
\t\t\tGameManager.unlock_ability(obj_id)
\t\t\tqueue_free()
\telif kind == "lore":
\t\tGameManager.record_lore(obj_id)
\telif kind == "npc":
\t\tvar n = GameData.NPCS.get(obj_id, {})
\t\tGameManager.dialogue_requested.emit(n.get("name", "Wanderer"), n.get("lines", ["..."]))
"""
	s.reload()
	node.set_script(s)
	node.kind = kind
	node.obj_id = str(meta.get("id", ""))
	if meta.has("sprite"):
		node.obj_sprite = meta["sprite"]
	return node
