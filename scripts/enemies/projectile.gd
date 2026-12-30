class_name Projectile
extends Area2D

## Shared projectile for Void Pulse (player), enemy ranged bolts, and boss waves.

var velocity := Vector2(280, 0)
var damage := 16
var is_player := true
var lifetime := 2.4
var tint := Color(0.76, 0.45, 1.0)
var radius := 6.0

func _ready() -> void:
	collision_layer = 8 if is_player else 16
	collision_mask = (1 | 4) if is_player else (1 | 2)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)

	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	queue_redraw()

func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius + 3.0, Color(tint.r, tint.g, tint.b, 0.32))
	draw_circle(Vector2.ZERO, radius, tint)
	draw_circle(Vector2.ZERO, radius * 0.45, Color.WHITE)

func _on_body_entered(body: Node) -> void:
	if body is TileMapLayer or body is StaticBody2D:
		queue_free()
		return
	if is_player and body.has_method("receive_damage"):
		body.receive_damage(damage, global_position, Vector2(signf(velocity.x) * 140.0, -60.0))
		queue_free()
	elif not is_player and body.has_method("take_player_damage"):
		body.take_player_damage(damage, global_position)
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		var owner_node := area.get_parent()
		if is_player and owner_node and owner_node.is_in_group("enemies"):
			area.take_hit(damage, global_position, Vector2(signf(velocity.x) * 140.0, -60.0))
			queue_free()
		elif not is_player and owner_node and owner_node.is_in_group("player"):
			area.take_hit(damage, global_position, Vector2(signf(velocity.x) * 120.0, -80.0))
			queue_free()
