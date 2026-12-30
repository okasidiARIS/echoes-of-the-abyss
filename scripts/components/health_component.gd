class_name HealthComponent
extends Node

## Reusable health tracking component for enemies, bosses, and breakables.

signal health_changed(current: int, maximum: int)
signal died

@export var max_hp := 30
var hp := 30
var is_dead := false

func _ready() -> void:
	hp = max_hp

func set_max(val: int, refill: bool = true) -> void:
	max_hp = maxi(1, val)
	if refill:
		hp = max_hp
	else:
		hp = mini(hp, max_hp)
	health_changed.emit(hp, max_hp)

func apply_damage(amount: int) -> int:
	if is_dead or amount <= 0:
		return 0
	var actual := mini(hp, amount)
	hp -= actual
	health_changed.emit(hp, max_hp)
	if hp <= 0:
		is_dead = true
		died.emit()
	return actual

func heal(amount: int) -> void:
	if is_dead:
		return
	hp = mini(max_hp, hp + maxi(0, amount))
	health_changed.emit(hp, max_hp)
