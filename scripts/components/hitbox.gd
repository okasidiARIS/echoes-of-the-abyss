class_name Hitbox
extends Area2D

## Reusable combat Hitbox Area2D carrying damage and knockback metadata.

@export var damage := 16
@export var knockback := Vector2(180.0, -90.0)
@export var hit_once_per_swing := true

var _already_hit: Array[Node] = []

func reset_swing() -> void:
	_already_hit.clear()

func can_hit(target: Node) -> bool:
	if not hit_once_per_swing:
		return true
	if _already_hit.has(target):
		return false
	_already_hit.append(target)
	return true
