class_name GameOverlays
extends RefCounted

## Cohesive dark-fantasy UI factory for World Map, Inventory/Upgrades/Abilities/Lore,
## Settings (Audio + Display + Touch Controls), Dialogue, Pause, Death, and Victory.

static func _panel_style(border_col: Color = Color(0.42, 0.72, 0.78)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.055, 0.062, 0.11, 0.96)
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.border_color = border_col
	sb.corner_radius_top_left = 10
	sb.corner_radius_top_right = 10
	sb.corner_radius_bottom_left = 10
	sb.corner_radius_bottom_right = 10
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	return sb

static func make_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(200, 44)
	b.add_theme_font_size_override("font_size", 16)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.11, 0.14, 0.22)
	normal.border_width_left = 2
	normal.border_width_right = 2
	normal.border_width_top = 2
	normal.border_width_bottom = 2
	normal.border_color = Color(0.38, 0.62, 0.70)
	normal.corner_radius_top_left = 6
	normal.corner_radius_top_right = 6
	normal.corner_radius_bottom_left = 6
	normal.corner_radius_bottom_right = 6
	var hover := normal.duplicate()
	hover.bg_color = Color(0.18, 0.26, 0.38)
	hover.border_color = Color(0.58, 0.94, 0.92)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.pressed.connect(func():
		AudioManager.play_sfx("ui_click", 0.04, true)
		cb.call()
	)
	return b

static func make_world_map_panel(on_close: Callable) -> Control:
	var root := ColorRect.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.color = Color(0.02, 0.025, 0.05, 0.78)
	root.process_mode = Node.PROCESS_MODE_ALWAYS

	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.custom_minimum_size = Vector2(820, 480)
	p.position = Vector2(230, 120)
	p.add_theme_stylebox_override("panel", _panel_style(Color(0.45, 0.86, 0.82)))
	root.add_child(p)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	p.add_child(vb)

	var title := Label.new()
	title.text = "WORLD MAP — EXPLORED %d / %d ROOMS" % [GameManager.discovered_rooms.size(), WorldGraph.get_rooms().size()]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.72, 0.95, 0.92))
	vb.add_child(title)

	var canvas := Control.new()
	canvas.custom_minimum_size = Vector2(760, 320)
	canvas.draw.connect(func():
		var rooms := WorldGraph.get_rooms()
		var cell_w := 112.0
		var cell_h := 82.0
		var ox := 52.0
		var oy := 36.0
		var font := ThemeDB.fallback_font
		for rid in rooms.keys():
			if not GameManager.discovered_rooms.has(rid):
				continue
			var rd: Dictionary = rooms[rid]
			var mp: Vector2i = rd.get("map_pos", Vector2i.ZERO)
			var reg_id: String = rd.get("region", "forgotten")
			var col: Color = GameData.REGIONS.get(reg_id, {}).get("map_color", Color.GRAY)
			var r := Rect2(ox + mp.x * cell_w, oy + mp.y * cell_h, cell_w - 14.0, cell_h - 14.0)
			canvas.draw_rect(r, Color(col.r, col.g, col.b, 0.78))
			var border := Color.WHITE if rid == GameManager.room_id else Color(0.82, 0.90, 0.95, 0.65)
			canvas.draw_rect(r, border, false, 3.0 if rid == GameManager.room_id else 1.5)
			var nm: String = rd.get("name", rid)
			if nm.length() > 13:
				nm = nm.substr(0, 12) + "…"
			canvas.draw_string(font, r.position + Vector2(6, 20), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
			if rd.has("boss") and not GameManager.defeated_bosses.has(rd["boss"]["id"]):
				canvas.draw_circle(r.position + Vector2(r.size.x - 14, 14), 6.0, Color(0.98, 0.32, 0.42))
			if rd.has("ability_shrine") and not GameManager.has_ability(rd["ability_shrine"]["id"]):
				canvas.draw_circle(r.position + Vector2(r.size.x - 14, r.size.y - 14), 5.5, Color(0.84, 0.56, 1.0))
			if rid == GameManager.room_id:
				canvas.draw_circle(r.get_center() + Vector2(0, 10), 6.0, Color(0.55, 1.0, 0.92))
	)
	vb.add_child(canvas)

	var legend := Label.new()
	legend.text = "Cyan Dot: You   |   Red Dot: Boss   |   Violet Dot: Ability Shrine   |   White Outline: Current Room"
	legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	legend.add_theme_font_size_override("font_size", 12)
	legend.add_theme_color_override("font_color", Color(0.75, 0.82, 0.90))
	vb.add_child(legend)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_child(make_button("CLOSE MAP", on_close))
	vb.add_child(btn_row)
	return root

static func make_inventory_panel(on_close: Callable, on_refresh: Callable) -> Control:
	var root := ColorRect.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.color = Color(0.02, 0.025, 0.05, 0.80)
	root.process_mode = Node.PROCESS_MODE_ALWAYS

	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.custom_minimum_size = Vector2(920, 540)
	p.position = Vector2(180, 90)
	p.add_theme_stylebox_override("panel", _panel_style(Color(0.76, 0.56, 1.0)))
	root.add_child(p)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	p.add_child(vb)

	var header := Label.new()
	header.text = "INVENTORY, ABILITIES & UPGRADES   |   ECHO SHARDS: %d" % GameManager.shards
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 21)
	header.add_theme_color_override("font_color", Color(0.95, 0.84, 0.52))
	vb.add_child(header)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 24)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(cols)

	# Left column: Abilities & Relics
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	cols.add_child(left)

	var ab_hdr := Label.new()
	ab_hdr.text = "ABILITIES (%d/5)" % GameManager.abilities.size()
	ab_hdr.add_theme_font_size_override("font_size", 16)
	ab_hdr.add_theme_color_override("font_color", Color(0.55, 0.94, 0.92))
	left.add_child(ab_hdr)

	for ab_id in GameData.ABILITIES.keys():
		var ab: Dictionary = GameData.ABILITIES[ab_id]
		var unlocked := GameManager.has_ability(ab_id)
		var l := Label.new()
		l.text = ("✓ " if unlocked else "✗ ") + ab["name"] + (" — " + ab["input_hint"] if unlocked else " (Locked)")
		l.add_theme_font_size_override("font_size", 13)
		l.add_theme_color_override("font_color", ab["color"] if unlocked else Color(0.48, 0.50, 0.58))
		left.add_child(l)

	var rel_hdr := Label.new()
	rel_hdr.text = "\nRELICS (%d/%d)" % [GameManager.relics.size(), GameData.RELICS.size()]
	rel_hdr.add_theme_font_size_override("font_size", 16)
	rel_hdr.add_theme_color_override("font_color", Color(0.98, 0.80, 0.42))
	left.add_child(rel_hdr)

	if GameManager.relics.is_empty():
		var none := Label.new()
		none.text = "No relics discovered yet."
		none.add_theme_font_size_override("font_size", 13)
		left.add_child(none)
	else:
		for rid in GameManager.relics:
			var r: Dictionary = GameData.RELICS.get(rid, {})
			var rl := Label.new()
			rl.text = "◆ %s: %s" % [r.get("name", rid), r.get("desc", "")]
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rl.add_theme_font_size_override("font_size", 12)
			left.add_child(rl)

	# Right column: Upgrades & Lore
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	cols.add_child(right)

	var up_hdr := Label.new()
	up_hdr.text = "UPGRADES (Spend Echo Shards)"
	up_hdr.add_theme_font_size_override("font_size", 16)
	up_hdr.add_theme_color_override("font_color", Color(0.84, 0.60, 1.0))
	right.add_child(up_hdr)

	for up_id in GameData.UPGRADES.keys():
		var u: Dictionary = GameData.UPGRADES[up_id]
		var lvl: int = int(GameManager.upgrades.get(up_id, 0))
		var max_lvl: int = int(u.get("max_level", 1))
		var cost: int = int(u.get("cost", 50)) + lvl * 25
		var label_txt := "%s (Lv %d/%d) — %s" % [u["name"], lvl, max_lvl, ("MAX" if lvl >= max_lvl else "%d Shards" % cost)]
		var ub := make_button(label_txt, func():
			if GameManager.buy_upgrade(up_id):
				on_refresh.call()
		)
		ub.disabled = lvl >= max_lvl or GameManager.shards < cost
		right.add_child(ub)

	var lore_hdr := Label.new()
	lore_hdr.text = "\nLORE ARCHIVE (%d/%d)" % [GameManager.lore_read.size(), GameData.LORE_TABLETS.size()]
	lore_hdr.add_theme_font_size_override("font_size", 16)
	lore_hdr.add_theme_color_override("font_color", Color(0.72, 0.90, 0.94))
	right.add_child(lore_hdr)

	var lore_lbl := Label.new()
	lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lore_lbl.add_theme_font_size_override("font_size", 12)
	var lines: Array[String] = []
	for lid in GameManager.lore_read:
		var lt: Dictionary = GameData.LORE_TABLETS.get(lid, {})
		lines.append("• " + lt.get("title", lid))
	lore_lbl.text = "\n".join(lines) if not lines.is_empty() else "Find ancient inscriptions across the Abyss."
	right.add_child(lore_lbl)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_child(make_button("CLOSE", on_close))
	vb.add_child(foot)
	return root

static func make_settings_panel(on_close: Callable, on_touch_changed: Callable = Callable()) -> Control:
	var root := ColorRect.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.color = Color(0.02, 0.025, 0.05, 0.82)
	root.process_mode = Node.PROCESS_MODE_ALWAYS

	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.custom_minimum_size = Vector2(780, 520)
	p.position = Vector2(250, 100)
	p.add_theme_stylebox_override("panel", _panel_style(Color(0.62, 0.82, 0.96)))
	root.add_child(p)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	p.add_child(vb)

	var title := Label.new()
	title.text = "SETTINGS — AUDIO, DISPLAY & TOUCH CONTROLS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.84, 0.94, 1.0))
	vb.add_child(title)

	var add_slider := func(label: String, key: String, min_v: float, max_v: float, is_touch: bool):
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = label
		lbl.custom_minimum_size = Vector2(210, 28)
		row.add_child(lbl)
		var sl := HSlider.new()
		sl.min_value = min_v
		sl.max_value = max_v
		sl.step = 0.05 if max_v <= 2.0 else 4.0
		sl.value = float(SaveManager.settings.get(key, 1.0))
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.value_changed.connect(func(v: float):
			SaveManager.settings[key] = v
			SaveManager.save_settings()
			if is_touch and on_touch_changed.is_valid():
				on_touch_changed.call()
		)
		row.add_child(sl)
		vb.add_child(row)

	add_slider.call("Master Volume", "master_volume", 0.0, 1.0, false)
	add_slider.call("Music Volume", "music_volume", 0.0, 1.0, false)
	add_slider.call("SFX Volume", "sfx_volume", 0.0, 1.0, false)
	add_slider.call("Ambient Volume", "ambient_volume", 0.0, 1.0, false)
	add_slider.call("Touch Button Size", "touch_scale", 0.7, 1.4, true)
	add_slider.call("Touch Opacity", "touch_opacity", 0.3, 1.0, true)
	add_slider.call("Touch Vertical Offset", "touch_offset_y", -80.0, 40.0, true)

	var toggles := HBoxContainer.new()
	toggles.alignment = BoxContainer.ALIGNMENT_CENTER
	toggles.add_theme_constant_override("separation", 20)
	var add_chk := func(lbl_txt: String, key: String, is_touch: bool):
		var c := CheckBox.new()
		c.text = lbl_txt
		c.button_pressed = bool(SaveManager.settings.get(key, true))
		c.toggled.connect(func(on: bool):
			SaveManager.settings[key] = on
			SaveManager.save_settings()
			if is_touch and on_touch_changed.is_valid():
				on_touch_changed.call()
		)
		toggles.add_child(c)
	add_chk.call("Screen Shake", "screen_shake", false)
	add_chk.call("VSync", "vsync", false)
	add_chk.call("Show FPS", "show_fps", false)
	add_chk.call("Touch Controls", "touch_enabled", true)
	vb.add_child(toggles)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_child(make_button("SAVE & CLOSE", func():
		SaveManager.save_settings()
		on_close.call()
	))
	vb.add_child(foot)
	return root

static func make_simple_modal(title_txt: String, body_txt: String, buttons: Array, border: Color = Color(0.55, 0.88, 0.90)) -> Control:
	var root := ColorRect.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.color = Color(0.02, 0.025, 0.05, 0.78)
	root.process_mode = Node.PROCESS_MODE_ALWAYS

	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.custom_minimum_size = Vector2(520, 280)
	p.position = Vector2(380, 210)
	p.add_theme_stylebox_override("panel", _panel_style(border))
	root.add_child(p)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	p.add_child(vb)

	var t := Label.new()
	t.text = title_txt
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 28)
	t.add_theme_color_override("font_color", border)
	vb.add_child(t)

	if not body_txt.is_empty():
		var b := Label.new()
		b.text = body_txt
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 15)
		b.add_theme_color_override("font_color", Color(0.86, 0.90, 0.96))
		vb.add_child(b)

	for spec in buttons:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(make_button(spec["label"], spec["cb"]))
		vb.add_child(row)
	return root
