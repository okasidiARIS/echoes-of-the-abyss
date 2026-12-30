extends Node

## Unified Android-first InputManager.
## Combines multitouch virtual analog joystick & buttons with optional
## Bluetooth controllers and desktop keyboard input.

var touch_move := Vector2.ZERO
var _touch_pressed := {
	"jump": false,
	"attack": false,
	"dash": false,
	"special": false,
	"interact": false,
}
var _touch_just_pressed := {
	"jump": false,
	"attack": false,
	"dash": false,
	"special": false,
	"interact": false,
}
var _touch_just_released := {
	"jump": false,
}

func _process(_delta: float) -> void:
	pass

func post_physics_clear() -> void:
	for k in _touch_just_pressed.keys():
		_touch_just_pressed[k] = false
	for k in _touch_just_released.keys():
		_touch_just_released[k] = false

func set_touch_move(vec: Vector2) -> void:
	touch_move = vec.limit_length(1.0)

func set_touch_button(action: String, is_down: bool) -> void:
	if not _touch_pressed.has(action):
		return
	var prev: bool = _touch_pressed[action]
	_touch_pressed[action] = is_down
	if is_down and not prev:
		_touch_just_pressed[action] = true
	elif not is_down and prev and _touch_just_released.has(action):
		_touch_just_released[action] = true

func get_move_vector() -> Vector2:
	var kb := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if kb.length_squared() > 0.04:
		return kb
	return touch_move

func is_action_held(action: String) -> bool:
	return bool(_touch_pressed.get(action, false)) or Input.is_action_pressed(action)

func is_action_just_pressed(action: String) -> bool:
	return bool(_touch_just_pressed.get(action, false)) or Input.is_action_just_pressed(action)

func is_action_just_released(action: String) -> bool:
	return bool(_touch_just_released.get(action, false)) or Input.is_action_just_released(action)

func is_touch_device() -> bool:
	return OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("mobile")
