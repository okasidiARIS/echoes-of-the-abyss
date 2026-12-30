class_name PlayerCamera
extends Camera2D

## Smooth room-clamped Camera2D with directional lookahead and screen shake.

var _shake_strength := 0.0
var _shake_decay := 18.0
var _look_x := 0.0

func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = 9.0
	zoom = Vector2(2.15, 2.15)
	enabled = true

func configure_bounds(room_pixel_size: Vector2) -> void:
	limit_left = 0
	limit_top = 0
	limit_right = int(room_pixel_size.x)
	limit_bottom = int(room_pixel_size.y)

func add_shake(amount: float) -> void:
	if not bool(SaveManager.settings.get("screen_shake", true)):
		return
	_shake_strength = maxf(_shake_strength, amount)

func _process(delta: float) -> void:
	var p := get_parent()
	if p and "facing" in p:
		var target_look: float = float(p.facing) * 28.0
		_look_x = lerpf(_look_x, target_look, delta * 4.5)
	var base_off := Vector2(_look_x, -16.0)
	if _shake_strength > 0.1:
		offset = base_off + Vector2(randf_range(-_shake_strength, _shake_strength), randf_range(-_shake_strength, _shake_strength))
		_shake_strength = lerpf(_shake_strength, 0.0, delta * _shake_decay)
	else:
		_shake_strength = 0.0
		offset = base_off
