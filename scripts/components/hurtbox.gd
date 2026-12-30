class_name Hurtbox
extends Area2D

## Reusable combat Hurtbox Area2D with invulnerability frames and hit signal.

signal damaged(amount: int, from_pos: Vector2, knockback: Vector2)

@export var invuln_time := 0.25

var _invuln_timer := 0.0
var is_invulnerable := false

func _physics_process(delta: float) -> void:
	if _invuln_timer > 0.0:
		_invuln_timer -= delta
		if _invuln_timer <= 0.0:
			is_invulnerable = false

func trigger_invuln(duration: float) -> void:
	is_invulnerable = true
	_invuln_timer = maxf(_invuln_timer, duration)

func take_hit(amount: int, from_pos: Vector2, knockback: Vector2 = Vector2.ZERO) -> bool:
	if is_invulnerable:
		return false
	if invuln_time > 0.0:
		trigger_invuln(invuln_time)
	damaged.emit(amount, from_pos, knockback)
	return true
