extends Node2D

## Active gameplay world scene orchestrating RoomBuilder, The Wanderer,
## screen transitions, HUD, Android multitouch controls, and all overlays.

var _room_root: Node2D
var _player: Wanderer
var _ui_layer: CanvasLayer
var _hud: GameHUD
var _touch: TouchControls
var _fade: ColorRect
var _overlay: Control = null
var _dialogue_panel: Control = null
var _dialogue_lines: Array = []
var _dialogue_idx := 0
var _dialogue_speaker := ""
var _transitioning := false

func _ready() -> void:
	_room_root = Node2D.new()
	add_child(_room_root)

	_player = Wanderer.new()
	add_child(_player)

	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 10
	add_child(_ui_layer)

	_hud = GameHUD.new()
	_ui_layer.add_child(_hud)

	_touch = TouchControls.new()
	_touch.open_map.connect(_open_map)
	_touch.open_inventory.connect(_open_inventory)
	_touch.open_pause.connect(_toggle_pause)
	_ui_layer.add_child(_touch)

	_fade = ColorRect.new()
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_fade)

	GameManager.dialogue_requested.connect(_open_dialogue)
	GameManager.player_died_sig.connect(_open_death_screen)
	GameManager.victory_reached.connect(_open_victory_screen)

	var pending = GameManager.consume_pending_spawn()
	var start_spawn: Vector2 = pending if pending != null else Vector2(-1, -1)
	_load_room(GameManager.room_id, start_spawn)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if _overlay:
			_close_overlay()
		else:
			_toggle_pause()
	elif event.is_action_pressed("map") and not GameManager.is_dialogue_open:
		if _overlay:
			_close_overlay()
		else:
			_open_map()

func _load_room(rid: String, custom_spawn: Vector2 = Vector2(-1, -1)) -> void:
	_transitioning = true
	var px_size := RoomBuilder.build_room(_room_root, rid, _on_exit_triggered)
	var rooms := WorldGraph.get_rooms()
	var rd: Dictionary = rooms.get(rid, rooms["fe_start"])
	var sp := custom_spawn
	if sp.x < 0:
		sp = rd.get("spawn", Vector2(8, 17)) * 16.0
	_player.global_position = sp
	_player.velocity = Vector2.ZERO
	_player.camera.configure_bounds(px_size)
	_player.camera.reset_smoothing()
	GameManager.register_room_entered(rid, sp)
	_fade.color.a = 0.85
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 0.0, 0.25)
	_transitioning = false

func _on_exit_triggered(target_room: String, target_spawn: Vector2) -> void:
	if _transitioning:
		return
	_transitioning = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.16)
	tw.tween_callback(func(): _load_room(target_room, target_spawn))

func _close_overlay() -> void:
	if _overlay:
		_overlay.queue_free()
		_overlay = null
	GameManager.set_paused(false)

func _toggle_pause() -> void:
	if _overlay:
		_close_overlay()
		return
	GameManager.set_paused(true)
	_overlay = GameOverlays.make_simple_modal(
		"PAUSED",
		"The Abyss holds its breath.",
		[
			{"label": "RESUME", "cb": _close_overlay},
			{"label": "WORLD MAP", "cb": _open_map},
			{"label": "INVENTORY & UPGRADES", "cb": _open_inventory},
			{"label": "SETTINGS", "cb": _open_settings},
			{"label": "SAVE & QUIT TO MENU", "cb": func(): GameManager.return_to_menu()},
		]
	)
	_ui_layer.add_child(_overlay)

func _open_map() -> void:
	if _overlay:
		_overlay.queue_free()
	GameManager.set_paused(true)
	_overlay = GameOverlays.make_world_map_panel(_close_overlay)
	_ui_layer.add_child(_overlay)

func _open_inventory() -> void:
	if _overlay:
		_overlay.queue_free()
	GameManager.set_paused(true)
	_overlay = GameOverlays.make_inventory_panel(_close_overlay, _open_inventory)
	_ui_layer.add_child(_overlay)

func _open_settings() -> void:
	if _overlay:
		_overlay.queue_free()
	GameManager.set_paused(true)
	_overlay = GameOverlays.make_settings_panel(_close_overlay, func(): _touch.refresh_settings())
	_ui_layer.add_child(_overlay)

func _open_dialogue(speaker: String, lines: Array) -> void:
	_dialogue_speaker = speaker
	_dialogue_lines = lines
	_dialogue_idx = 0
	GameManager.is_dialogue_open = true
	_show_dialogue_line()

func _show_dialogue_line() -> void:
	if _dialogue_panel:
		_dialogue_panel.queue_free()
	if _dialogue_idx >= _dialogue_lines.size():
		_dialogue_panel = null
		GameManager.is_dialogue_open = false
		return
	var btn_cb := func():
		_dialogue_idx += 1
		_show_dialogue_line()
	_dialogue_panel = GameOverlays.make_simple_modal(
		_dialogue_speaker,
		str(_dialogue_lines[_dialogue_idx]),
		[{"label": "CONTINUE" if _dialogue_idx + 1 < _dialogue_lines.size() else "CLOSE", "cb": btn_cb}],
		Color(0.95, 0.84, 0.48)
	)
	_ui_layer.add_child(_dialogue_panel)

func _open_death_screen() -> void:
	await get_tree().create_timer(0.8).timeout
	if _overlay:
		_overlay.queue_free()
	_overlay = GameOverlays.make_simple_modal(
		"FALLEN IN THE ABYSS",
		"Your echo fades back to the last kindled altar.",
		[
			{"label": "RESPAWN AT ALTAR", "cb": func(): GameManager.respawn_at_checkpoint()},
			{"label": "RETURN TO MENU", "cb": func(): GameManager.return_to_menu()},
		],
		Color(0.95, 0.34, 0.44)
	)
	_ui_layer.add_child(_overlay)

func _open_victory_screen() -> void:
	await get_tree().create_timer(1.2).timeout
	if _overlay:
		_overlay.queue_free()
	_overlay = GameOverlays.make_simple_modal(
		"SILENCE RESTORED",
		"The Hollow Sovereign rests at last.\n\n" + "\n".join(GameData.CREDITS),
		[
			{"label": "CONTINUE EXPLORING", "cb": _close_overlay},
			{"label": "RETURN TO MENU", "cb": func(): GameManager.return_to_menu()},
		],
		Color(0.98, 0.84, 0.48)
	)
	_ui_layer.add_child(_overlay)
