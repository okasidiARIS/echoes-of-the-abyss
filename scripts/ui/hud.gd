class_name GameHUD
extends Control

## In-game HUD: health vessels, void energy bar, Echo shards, boss health bar,
## region title banner, ability unlock / toast notifications, and optional FPS readout.

var _hp_box: HBoxContainer
var _void_bar: ProgressBar
var _shards_label: Label
var _fps_label: Label
var _toast_panel: PanelContainer
var _toast_title: Label
var _toast_body: Label
var _toast_timer := 0.0
var _region_label: Label
var _region_timer := 0.0
var _boss_box: VBoxContainer
var _boss_name: Label
var _boss_bar: ProgressBar

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	GameManager.stats_changed.connect(_refresh)
	GameManager.toast_requested.connect(_show_toast)
	GameManager.region_changed.connect(_show_region)
	GameManager.boss_started.connect(_on_boss_started)
	GameManager.boss_hp_changed.connect(_on_boss_hp)
	GameManager.boss_defeated_sig.connect(_on_boss_defeated)
	_refresh()

func _build_ui() -> void:
	var tl := VBoxContainer.new()
	tl.position = Vector2(24, 18)
	tl.add_theme_constant_override("separation", 6)
	add_child(tl)

	_hp_box = HBoxContainer.new()
	_hp_box.add_theme_constant_override("separation", 6)
	tl.add_child(_hp_box)

	_void_bar = ProgressBar.new()
	_void_bar.custom_minimum_size = Vector2(180, 11)
	_void_bar.show_percentage = false
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(0.08, 0.07, 0.14, 0.85)
	sb_bg.corner_radius_top_left = 4
	sb_bg.corner_radius_top_right = 4
	sb_bg.corner_radius_bottom_left = 4
	sb_bg.corner_radius_bottom_right = 4
	var sb_fill := StyleBoxFlat.new()
	sb_fill.bg_color = Color(0.74, 0.44, 1.0)
	sb_fill.corner_radius_top_left = 4
	sb_fill.corner_radius_top_right = 4
	sb_fill.corner_radius_bottom_left = 4
	sb_fill.corner_radius_bottom_right = 4
	_void_bar.add_theme_stylebox_override("background", sb_bg)
	_void_bar.add_theme_stylebox_override("fill", sb_fill)
	tl.add_child(_void_bar)

	_shards_label = Label.new()
	_shards_label.add_theme_font_size_override("font_size", 15)
	_shards_label.add_theme_color_override("font_color", Color(0.98, 0.84, 0.48))
	tl.add_child(_shards_label)

	_fps_label = Label.new()
	_fps_label.add_theme_font_size_override("font_size", 12)
	_fps_label.add_theme_color_override("font_color", Color(0.7, 0.9, 0.8))
	tl.add_child(_fps_label)

	# Region banner
	_region_label = Label.new()
	_region_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_region_label.offset_top = 86
	_region_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_region_label.add_theme_font_size_override("font_size", 28)
	_region_label.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
	_region_label.modulate.a = 0.0
	add_child(_region_label)

	# Toast notification banner
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.offset_left = -220
	_toast_panel.offset_right = 220
	_toast_panel.offset_top = 134
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(0.06, 0.07, 0.13, 0.92)
	tsb.border_width_left = 2
	tsb.border_width_right = 2
	tsb.border_width_top = 2
	tsb.border_width_bottom = 2
	tsb.border_color = Color(0.45, 0.9, 0.92)
	tsb.corner_radius_top_left = 8
	tsb.corner_radius_top_right = 8
	tsb.corner_radius_bottom_left = 8
	tsb.corner_radius_bottom_right = 8
	tsb.content_margin_left = 18
	tsb.content_margin_right = 18
	tsb.content_margin_top = 10
	tsb.content_margin_bottom = 10
	_toast_panel.add_theme_stylebox_override("panel", tsb)
	_toast_panel.visible = false
	add_child(_toast_panel)

	var tvb := VBoxContainer.new()
	_toast_panel.add_child(tvb)
	_toast_title = Label.new()
	_toast_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_title.add_theme_font_size_override("font_size", 18)
	tvb.add_child(_toast_title)
	_toast_body = Label.new()
	_toast_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_body.add_theme_font_size_override("font_size", 13)
	_toast_body.add_theme_color_override("font_color", Color(0.84, 0.88, 0.94))
	tvb.add_child(_toast_body)

	# Boss Health Bar
	_boss_box = VBoxContainer.new()
	_boss_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_boss_box.offset_left = 300
	_boss_box.offset_right = -300
	_boss_box.offset_bottom = -34
	_boss_box.offset_top = -84
	_boss_box.visible = false
	add_child(_boss_box)
	_boss_name = Label.new()
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name.add_theme_font_size_override("font_size", 17)
	_boss_box.add_child(_boss_name)
	_boss_bar = ProgressBar.new()
	_boss_bar.custom_minimum_size = Vector2(0, 14)
	_boss_bar.show_percentage = false
	_boss_box.add_child(_boss_bar)

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
	if _region_timer > 0.0:
		_region_timer -= delta
		_region_label.modulate.a = clampf(_region_timer * 0.9, 0.0, 1.0)
	var show_fps := bool(SaveManager.settings.get("show_fps", false))
	_fps_label.visible = show_fps
	if show_fps:
		_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

func _refresh() -> void:
	for c in _hp_box.get_children():
		c.queue_free()
	for i in range(GameManager.max_hp):
		var v := ColorRect.new()
		v.custom_minimum_size = Vector2(18, 18)
		v.color = Color(0.95, 0.34, 0.44) if i < GameManager.hp else Color(0.18, 0.16, 0.24, 0.85)
		_hp_box.add_child(v)
	_void_bar.max_value = GameManager.max_void
	_void_bar.value = GameManager.void_energy
	_shards_label.text = "ECHO SHARDS: %d   |   ABILITIES: %d/5" % [GameManager.shards, GameManager.abilities.size()]

func _show_toast(title: String, body: String, color: Color) -> void:
	_toast_title.text = title
	_toast_title.add_theme_color_override("font_color", color)
	_toast_body.text = body
	var sb: StyleBoxFlat = _toast_panel.get_theme_stylebox("panel")
	sb.border_color = color
	_toast_panel.visible = true
	_toast_timer = 3.4

func _show_region(region_id: String) -> void:
	var r: Dictionary = GameData.REGIONS.get(region_id, {})
	_region_label.text = r.get("name", region_id).to_upper()
	_region_timer = 3.0

func _on_boss_started(_id: String, bname: String, title: String, max_hp: int, color: Color) -> void:
	_boss_name.text = "%s — %s" % [bname.to_upper(), title]
	_boss_name.add_theme_color_override("font_color", color)
	_boss_bar.max_value = max_hp
	_boss_bar.value = max_hp
	var bf := StyleBoxFlat.new()
	bf.bg_color = color
	_boss_bar.add_theme_stylebox_override("fill", bf)
	_boss_box.visible = true

func _on_boss_hp(cur: int, maximum: int) -> void:
	_boss_bar.max_value = maximum
	_boss_bar.value = cur

func _on_boss_defeated(_id: String) -> void:
	_boss_box.visible = false
