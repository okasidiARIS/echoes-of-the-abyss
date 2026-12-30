extends Control

## Main Menu for ECHOES OF THE ABYSS:
## New Game, Continue, 3 Save Slots, Settings, Credits, and Quit.

var _overlay: Control = null

func _ready() -> void:
	AudioManager.play_music("menu")
	_build_bg()
	_build_menu()

func _build_bg() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.032, 0.038, 0.068)
	add_child(bg)

	var grad := ColorRect.new()
	grad.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	grad.offset_top = -340
	grad.color = Color(0.08, 0.055, 0.14, 0.65)
	add_child(grad)

	var pt := CPUParticles2D.new()
	pt.position = Vector2(640, 360)
	pt.amount = 36
	pt.lifetime = 5.0
	pt.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pt.emission_rect_extents = Vector2(640, 360)
	pt.direction = Vector2(0, -1)
	pt.gravity = Vector2(0, -8)
	pt.initial_velocity_min = 8.0
	pt.initial_velocity_max = 22.0
	pt.scale_amount_min = 2.0
	pt.scale_amount_max = 4.0
	pt.color = Color(0.52, 0.90, 0.92, 0.42)
	add_child(pt)

func _build_menu() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER)
	vb.offset_left = -260
	vb.offset_right = 260
	vb.offset_top = -230
	vb.offset_bottom = 250
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	add_child(vb)

	var title := Label.new()
	title.text = "ECHOES OF THE ABYSS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.76, 0.96, 0.96))
	vb.add_child(title)

	var sub := Label.new()
	sub.text = "An Original Android-First Dark Fantasy Metroidvania"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", Color(0.66, 0.72, 0.86))
	vb.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	vb.add_child(spacer)

	var has_any := SaveManager.has_save(1) or SaveManager.has_save(2) or SaveManager.has_save(3)
	if has_any:
		vb.add_child(GameOverlays.make_button("CONTINUE", func():
			for s in [1, 2, 3]:
				if SaveManager.has_save(s):
					GameManager.continue_game(s)
					return
		))
	vb.add_child(GameOverlays.make_button("NEW GAME", func(): _open_slots(true)))
	vb.add_child(GameOverlays.make_button("SAVE SLOTS", func(): _open_slots(false)))
	vb.add_child(GameOverlays.make_button("SETTINGS", _open_settings))
	vb.add_child(GameOverlays.make_button("CREDITS", _open_credits))
	vb.add_child(GameOverlays.make_button("QUIT", func(): get_tree().quit()))

	var ver := Label.new()
	ver.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.offset_left = -220
	ver.offset_top = -34
	ver.offset_right = -18
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ver.text = "v1.0.0  •  Godot 4.4.1 Mobile"
	ver.add_theme_font_size_override("font_size", 12)
	ver.add_theme_color_override("font_color", Color(0.55, 0.62, 0.74))
	add_child(ver)

func _close_overlay() -> void:
	if _overlay:
		_overlay.queue_free()
		_overlay = null

func _open_slots(force_new: bool) -> void:
	_close_overlay()
	var buttons := []
	for s in [1, 2, 3]:
		var sum := SaveManager.get_slot_summary(s)
		var slot_idx: int = s
		if sum.get("empty", true):
			buttons.append({
				"label": "Slot %d — EMPTY (Start New)" % slot_idx,
				"cb": func(): GameManager.new_game(slot_idx)
			})
		else:
			var desc := "Slot %d — %s | %d/5 Ab | %d Boss" % [
				slot_idx, sum.get("room_name", "Abyss"), sum.get("abilities", 0), sum.get("bosses", 0)
			]
			buttons.append({
				"label": ("OVERWRITE: " + desc) if force_new else ("LOAD: " + desc),
				"cb": func():
					if force_new:
						GameManager.new_game(slot_idx)
					else:
						GameManager.continue_game(slot_idx)
			})
	buttons.append({"label": "BACK", "cb": _close_overlay})
	_overlay = GameOverlays.make_simple_modal("SELECT SAVE SLOT", "Three persistent slots with backup recovery.", buttons)
	add_child(_overlay)

func _open_settings() -> void:
	_close_overlay()
	_overlay = GameOverlays.make_settings_panel(_close_overlay)
	add_child(_overlay)

func _open_credits() -> void:
	_close_overlay()
	_overlay = GameOverlays.make_simple_modal(
		"CREDITS",
		"\n".join(GameData.CREDITS),
		[{"label": "BACK", "cb": _close_overlay}],
		Color(0.84, 0.62, 1.0)
	)
	add_child(_overlay)
