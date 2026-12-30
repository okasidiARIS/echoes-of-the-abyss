class_name TouchControls
extends Control

## Full Android-first multitouch control overlay.
## Supports simultaneous analog joystick movement + Jump, Attack, Dash, Special, Interact.
## Customizable size, opacity, and vertical offset via SaveManager.settings.

signal open_map
signal open_inventory
signal open_pause

const JOY_RADIUS := 68.0
const BTN_RADIUS := 42.0

var _joy_center := Vector2(140, 560)
var _joy_knob := Vector2.ZERO
var _joy_finger := -1
var _buttons: Array[Dictionary] = []
var _btn_fingers := {} # finger_id -> button index
var _btn_pressed_visual := {}

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rebuild_layout()
	resized.connect(_rebuild_layout)

func _rebuild_layout() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0 or vp.y <= 0:
		vp = Vector2(1280, 720)
	var scale_f := clampf(float(SaveManager.settings.get("touch_scale", 1.0)), 0.7, 1.45)
	var off_y := float(SaveManager.settings.get("touch_offset_y", 0.0))
	var r := BTN_RADIUS * scale_f
	_joy_center = Vector2(128.0 * scale_f, vp.y - 122.0 * scale_f + off_y)
	_buttons = [
		{"action": "jump", "label": "JUMP", "pos": Vector2(vp.x - 108.0 * scale_f, vp.y - 98.0 * scale_f + off_y), "r": r * 1.12, "col": Color(0.38, 0.88, 0.84)},
		{"action": "attack", "label": "ATK", "pos": Vector2(vp.x - 210.0 * scale_f, vp.y - 88.0 * scale_f + off_y), "r": r, "col": Color(0.95, 0.42, 0.48)},
		{"action": "dash", "label": "DASH", "pos": Vector2(vp.x - 122.0 * scale_f, vp.y - 196.0 * scale_f + off_y), "r": r * 0.9, "col": Color(0.42, 0.84, 1.0)},
		{"action": "special", "label": "PULSE", "pos": Vector2(vp.x - 214.0 * scale_f, vp.y - 180.0 * scale_f + off_y), "r": r * 0.88, "col": Color(0.82, 0.48, 1.0)},
		{"action": "interact", "label": "TALK", "pos": Vector2(vp.x - 294.0 * scale_f, vp.y - 126.0 * scale_f + off_y), "r": r * 0.72, "col": Color(0.98, 0.84, 0.44)},
		# Compact top-right system buttons
		{"action": "_map", "label": "MAP", "pos": Vector2(vp.x - 166.0, 42.0), "r": 26.0, "col": Color(0.55, 0.76, 0.88)},
		{"action": "_bag", "label": "BAG", "pos": Vector2(vp.x - 106.0, 42.0), "r": 26.0, "col": Color(0.82, 0.68, 0.92)},
		{"action": "_pause", "label": "II", "pos": Vector2(vp.x - 46.0, 42.0), "r": 26.0, "col": Color(0.92, 0.92, 0.96)},
	]
	queue_redraw()

func refresh_settings() -> void:
	_rebuild_layout()
	visible = bool(SaveManager.settings.get("touch_enabled", true))

func _input(event: InputEvent) -> void:
	if not visible or GameManager.is_paused or GameManager.is_dialogue_open:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_handle_press(event.index, event.position)
		else:
			_handle_release(event.index)
	elif event is InputEventScreenDrag:
		_handle_drag(event.index, event.position)

func _handle_press(finger: int, pos: Vector2) -> void:
	# Check buttons first
	for i in range(_buttons.size()):
		var b: Dictionary = _buttons[i]
		if pos.distance_to(b["pos"]) <= float(b["r"]) * 1.18:
			var act: String = b["action"]
			if act == "_map":
				AudioManager.play_sfx("ui_click", 0.04, true)
				open_map.emit()
				return
			elif act == "_bag":
				AudioManager.play_sfx("ui_click", 0.04, true)
				open_inventory.emit()
				return
			elif act == "_pause":
				AudioManager.play_sfx("ui_click", 0.04, true)
				open_pause.emit()
				return
			_btn_fingers[finger] = i
			_btn_pressed_visual[i] = true
			InputManager.set_touch_button(act, true)
			queue_redraw()
			return
	# Virtual joystick on left 45% of screen
	if pos.x < get_viewport_rect().size.x * 0.45 and _joy_finger == -1:
		_joy_finger = finger
		_update_joy(pos)

func _handle_drag(finger: int, pos: Vector2) -> void:
	if finger == _joy_finger:
		_update_joy(pos)

func _handle_release(finger: int) -> void:
	if finger == _joy_finger:
		_joy_finger = -1
		_joy_knob = Vector2.ZERO
		InputManager.set_touch_move(Vector2.ZERO)
		queue_redraw()
	if _btn_fingers.has(finger):
		var idx: int = _btn_fingers[finger]
		_btn_fingers.erase(finger)
		_btn_pressed_visual.erase(idx)
		InputManager.set_touch_button(_buttons[idx]["action"], false)
		queue_redraw()

func _update_joy(pos: Vector2) -> void:
	var scale_f := clampf(float(SaveManager.settings.get("touch_scale", 1.0)), 0.7, 1.45)
	var max_r := JOY_RADIUS * scale_f
	var delta := pos - _joy_center
	if delta.length() > max_r:
		delta = delta.normalized() * max_r
	_joy_knob = delta
	var norm := delta / max_r
	if norm.length() < 0.16:
		norm = Vector2.ZERO
	InputManager.set_touch_move(norm)
	queue_redraw()

func _draw() -> void:
	if not visible:
		return
	var op := clampf(float(SaveManager.settings.get("touch_opacity", 0.72)), 0.25, 1.0)
	var scale_f := clampf(float(SaveManager.settings.get("touch_scale", 1.0)), 0.7, 1.45)
	var font := ThemeDB.fallback_font

	# Analog joystick base & thumb
	var jr := JOY_RADIUS * scale_f
	draw_circle(_joy_center, jr, Color(0.08, 0.10, 0.16, 0.34 * op))
	draw_arc(_joy_center, jr, 0, TAU, 36, Color(0.65, 0.88, 0.90, 0.52 * op), 2.5)
	draw_circle(_joy_center + _joy_knob, jr * 0.40, Color(0.55, 0.90, 0.92, 0.56 * op))
	draw_arc(_joy_center + _joy_knob, jr * 0.40, 0, TAU, 24, Color(1, 1, 1, 0.68 * op), 2.0)

	# Action & system buttons
	for i in range(_buttons.size()):
		var b: Dictionary = _buttons[i]
		var pressed: bool = _btn_pressed_visual.has(i)
		var col: Color = b["col"]
		var r: float = b["r"]
		var fill_a := (0.62 if pressed else 0.28) * op
		var p: Vector2 = b["pos"]
		draw_circle(p, r, Color(col.r * 0.35, col.g * 0.35, col.b * 0.35, fill_a))
		draw_arc(p, r, 0, TAU, 28, Color(col.r, col.g, col.b, (0.95 if pressed else 0.62) * op), 2.5 if pressed else 2.0)
		var lbl: String = b["label"]
		var fsize := 13 if lbl.length() > 3 else 15
		var ts := font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		draw_string(font, p + Vector2(-ts.x * 0.5, fsize * 0.36), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color(0.95, 0.97, 1.0, 0.9 * op))
