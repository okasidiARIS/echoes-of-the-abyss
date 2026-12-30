class_name BossBase
extends CharacterBody2D

## Multi-phase boss encounter controller for all 4 original bosses:
## 0: Warden of the Gate   1: Leviathan Bloom
## 2: Archon of Cinders    3: The Hollow Sovereign

const GRAVITY := 780.0

var boss_id := "warden"
var def := {}
var health: HealthComponent
var hurtbox: Hurtbox
var sprite: Sprite2D

var _phase := 1
var _state := "idle"
var _timer := 1.4
var _pattern_idx := 0
var _dir := -1.0
var _flash_timer := 0.0
var _anim_t := 0.0
var _is_flying := false

func setup(id: String, start_pos: Vector2) -> void:
	boss_id = id
	def = GameData.BOSSES.get(id, GameData.BOSSES["warden"])
	global_position = start_pos
	_is_flying = (id == "bloom")

func _ready() -> void:
	add_to_group("enemies")
	add_to_group("bosses")
	collision_layer = 4
	collision_mask = 1

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(30, 40)
	col.shape = rect
	add_child(col)

	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/bosses.png")
	sprite.hframes = 4
	sprite.vframes = 4
	sprite.frame = int(def.get("row", 0)) * 4
	add_child(sprite)

	health = HealthComponent.new()
	health.set_max(int(def.get("hp", 300)), true)
	health.health_changed.connect(_on_hp_changed)
	health.died.connect(_on_died)
	add_child(health)

	hurtbox = Hurtbox.new()
	hurtbox.collision_layer = 4
	hurtbox.collision_mask = 8
	hurtbox.invuln_time = 0.07
	var hcol := CollisionShape2D.new()
	var hrect := RectangleShape2D.new()
	hrect.size = Vector2(34, 44)
	hcol.shape = hrect
	hurtbox.add_child(hcol)
	hurtbox.damaged.connect(_on_hurt)
	add_child(hurtbox)

	var contact := Area2D.new()
	contact.collision_layer = 16
	contact.collision_mask = 2
	var ccol := CollisionShape2D.new()
	var crect := RectangleShape2D.new()
	crect.size = Vector2(28, 36)
	ccol.shape = crect
	contact.add_child(ccol)
	contact.body_entered.connect(_on_contact_body)
	add_child(contact)

	AudioManager.play_music("boss")
	AudioManager.play_sfx("boss_roar")
	GameManager.boss_started.emit(boss_id, def.get("name", boss_id), def.get("title", ""), health.max_hp, def.get("color", Color.CRIMSON))

func _physics_process(delta: float) -> void:
	if GameManager.is_paused or GameManager.is_dialogue_open or health.is_dead:
		return

	_anim_t += delta
	_flash_timer = maxf(0.0, _flash_timer - delta)
	_timer -= delta

	var player := get_tree().get_first_node_in_group("player") as Node2D
	var to_player := Vector2(-1, 0)
	if player:
		to_player = player.global_position - global_position
		if _state == "idle" or _state == "telegraph":
			_dir = signf(to_player.x) if absf(to_player.x) > 4 else _dir

	if not _is_flying:
		velocity.y = minf(380.0, velocity.y + GRAVITY * delta)

	match _state:
		"idle":
			velocity.x = move_toward(velocity.x, 0.0, 320.0 * delta)
			if _is_flying:
				velocity.y = sin(_anim_t * 2.0) * 42.0
			if _timer <= 0.0:
				_state = "telegraph"
				_timer = 0.55 if _phase == 1 else 0.40
		"telegraph":
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
			if _timer <= 0.0:
				_launch_pattern(to_player)
		"dash":
			velocity.x = _dir * (250.0 if _phase == 1 else 310.0)
			if _timer <= 0.0 or is_on_wall():
				_finish_action()
		"leap":
			if _timer <= 0.0 or is_on_floor():
				_fire_wave_pair()
				_finish_action()
		"volley":
			if _timer <= 0.0:
				_finish_action()

	move_and_slide()

	var row: int = int(def.get("row", 0))
	var f := 2 if _state == "telegraph" else (3 if _state == "dash" else (int(_anim_t * 5.0) % 2))
	sprite.frame = row * 4 + f
	sprite.flip_h = _dir < 0
	if _flash_timer > 0.0:
		sprite.modulate = Color(1.0, 0.35, 0.35)
	elif _state == "telegraph":
		sprite.modulate = Color(1.0, 0.85, 0.45) if int(_anim_t * 22.0) % 2 == 0 else Color.WHITE
	else:
		sprite.modulate = Color(1.0, 0.86, 0.92) if _phase == 2 else Color.WHITE

func _launch_pattern(to_player: Vector2) -> void:
	_pattern_idx = (_pattern_idx + 1) % 3
	if _pattern_idx == 0:
		# Fast telegraphed dash
		_state = "dash"
		_timer = 0.52
		AudioManager.play_sfx("dash", 0.1)
	elif _pattern_idx == 1:
		# Projectile fan / radial burst
		_state = "volley"
		_timer = 0.65
		var count := 3 if _phase == 1 else 6
		var base_ang := to_player.angle()
		for i in range(count):
			var spread := (i - (count - 1) * 0.5) * (0.28 if _phase == 1 else 0.42)
			_spawn_bolt(Vector2.from_angle(base_ang + spread) * (175.0 if _phase == 1 else 210.0))
		AudioManager.play_sfx("void_pulse", 0.12)
	else:
		# Leap slam + shockwave pair
		_state = "leap"
		_timer = 0.95
		if _is_flying:
			_fire_wave_pair()
			_timer = 0.5
		else:
			velocity = Vector2(_dir * 160.0, -320.0)
			AudioManager.play_sfx("jump", 0.15)

func _fire_wave_pair() -> void:
	_spawn_bolt(Vector2(-190, 0))
	_spawn_bolt(Vector2(190, 0))
	AudioManager.play_sfx("slam", 0.08)

func _spawn_bolt(vel: Vector2) -> void:
	var proj := Projectile.new()
	proj.is_player = false
	proj.damage = int(def.get("dmg", 1))
	proj.velocity = vel
	proj.tint = def.get("color", Color.CRIMSON)
	proj.radius = 6.0
	proj.global_position = global_position
	get_tree().current_scene.add_child(proj)

func _finish_action() -> void:
	_state = "idle"
	_timer = 1.05 if _phase == 1 else 0.68

func receive_damage(amount: int, from_pos: Vector2, knockback: Vector2) -> void:
	hurtbox.take_hit(amount, from_pos, knockback)

func _on_hurt(amount: int, _from_pos: Vector2, _knockback: Vector2) -> void:
	_flash_timer = 0.12
	health.apply_damage(amount)

func _on_hp_changed(cur: int, maximum: int) -> void:
	GameManager.boss_hp_changed.emit(cur, maximum)
	if _phase == 1 and cur <= maximum * 0.5 and cur > 0:
		_phase = 2
		AudioManager.play_sfx("boss_roar", 0.15)
		GameManager.toast_requested.emit(def.get("name", "Boss") + " ENRAGED", "Phase II — Attacks intensify!", def.get("color", Color.ORANGE))

func _on_contact_body(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_player_damage"):
		body.take_player_damage(int(def.get("dmg", 1)), global_position)

func _on_died() -> void:
	AudioManager.play_sfx("boss_roar", 0.25)
	var p := CPUParticles2D.new()
	p.global_position = global_position
	p.amount = 36
	p.lifetime = 0.8
	p.one_shot = true
	p.explosiveness = 0.92
	p.spread = 180.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 180.0
	p.color = def.get("color", Color.GOLD)
	p.scale_amount_min = 3.0
	p.scale_amount_max = 5.0
	get_tree().current_scene.add_child(p)
	p.emitting = true
	get_tree().create_timer(1.1).timeout.connect(p.queue_free)
	GameManager.mark_boss_defeated(boss_id)
	queue_free()
