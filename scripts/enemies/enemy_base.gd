class_name EnemyBase
extends CharacterBody2D

## Reusable enemy controller implementing all 12 distinct enemy AI archetypes
## with attack telegraphs, knockback, hit flash, health bars, and shard rewards.

const GRAVITY := 780.0

var enemy_type := "crawler"
var def := {}
var health: HealthComponent
var hurtbox: Hurtbox
var sprite: Sprite2D

var _dir := -1.0
var _ai_timer := 0.0
var _telegraph_timer := 0.0
var _attack_cooldown := 1.4
var _charge_timer := 0.0
var _flash_timer := 0.0
var _anim_t := 0.0
var _home_pos := Vector2.ZERO
var _is_flying := false

func setup(type_id: String, start_pos: Vector2) -> void:
	enemy_type = type_id
	def = GameData.ENEMIES.get(type_id, GameData.ENEMIES["crawler"])
	global_position = start_pos
	_home_pos = start_pos
	_is_flying = str(def.get("ai", "")).begins_with("fly")

func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4
	collision_mask = 1

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 18)
	col.shape = rect
	add_child(col)

	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/enemies.png")
	sprite.hframes = 4
	sprite.vframes = 12
	sprite.frame = int(def.get("row", 0)) * 4
	add_child(sprite)

	health = HealthComponent.new()
	health.set_max(int(def.get("hp", 30)), true)
	health.died.connect(_on_died)
	add_child(health)

	hurtbox = Hurtbox.new()
	hurtbox.collision_layer = 4
	hurtbox.collision_mask = 8
	hurtbox.invuln_time = 0.08
	var hcol := CollisionShape2D.new()
	var hrect := RectangleShape2D.new()
	hrect.size = Vector2(22, 22)
	hcol.shape = hrect
	hurtbox.add_child(hcol)
	hurtbox.damaged.connect(_on_hurt)
	add_child(hurtbox)

	var contact := Area2D.new()
	contact.collision_layer = 16
	contact.collision_mask = 2
	var ccol := CollisionShape2D.new()
	var crect := RectangleShape2D.new()
	crect.size = Vector2(16, 16)
	ccol.shape = crect
	contact.add_child(ccol)
	contact.body_entered.connect(_on_contact_body)
	add_child(contact)

func _physics_process(delta: float) -> void:
	if GameManager.is_paused or GameManager.is_dialogue_open or health.is_dead:
		return

	_anim_t += delta
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_flash_timer = maxf(0.0, _flash_timer - delta)

	var player := get_tree().get_first_node_in_group("player") as Node2D
	var dist := 9999.0
	var to_player := Vector2.ZERO
	if player:
		to_player = player.global_position - global_position
		dist = to_player.length()

	var ai: String = def.get("ai", "patrol")
	var spd: float = float(def.get("speed", 60.0))

	if _telegraph_timer > 0.0:
		_telegraph_timer -= delta
		sprite.modulate = Color(1.0, 0.55, 0.45) if int(_anim_t * 20) % 2 == 0 else Color.WHITE
		velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
		if not _is_flying:
			velocity.y = minf(320.0, velocity.y + GRAVITY * delta)
		move_and_slide()
		if _telegraph_timer <= 0.0:
			_execute_telegraphed_action(ai, to_player, spd)
		return

	match ai:
		"patrol", "patrol_shield":
			velocity.x = _dir * spd
			velocity.y = minf(320.0, velocity.y + GRAVITY * delta)
			if is_on_wall():
				_dir = -_dir
			if ai == "patrol_shield" and dist < 110.0 and _attack_cooldown <= 0.0:
				_dir = signf(to_player.x)
				_telegraph_timer = 0.42
				_attack_cooldown = 2.1
		"charger":
			velocity.y = minf(320.0, velocity.y + GRAVITY * delta)
			if _charge_timer > 0.0:
				_charge_timer -= delta
				velocity.x = _dir * spd * 1.9
			elif dist < 145.0 and absf(to_player.y) < 42.0 and _attack_cooldown <= 0.0:
				_dir = signf(to_player.x) if absf(to_player.x) > 4 else _dir
				_telegraph_timer = 0.38
				_attack_cooldown = 2.0
			else:
				velocity.x = _dir * spd * 0.65
				if is_on_wall():
					_dir = -_dir
		"jumper":
			velocity.y = minf(320.0, velocity.y + GRAVITY * delta)
			_ai_timer -= delta
			if is_on_floor():
				velocity.x = move_toward(velocity.x, 0.0, 320.0 * delta)
				if _ai_timer <= 0.0 and dist < 180.0:
					_dir = signf(to_player.x) if absf(to_player.x) > 4 else -_dir
					velocity = Vector2(_dir * spd * 1.3, -245.0)
					_ai_timer = 1.25
		"turret":
			velocity = Vector2.ZERO
			if dist < 210.0 and _attack_cooldown <= 0.0:
				_dir = signf(to_player.x)
				_telegraph_timer = 0.45
				_attack_cooldown = 2.3
		"ranged":
			velocity.y = minf(320.0, velocity.y + GRAVITY * delta)
			if dist < 220.0:
				_dir = signf(to_player.x)
				velocity.x = -_dir * spd * 0.55 if dist < 80.0 else 0.0
				if _attack_cooldown <= 0.0:
					_telegraph_timer = 0.45
					_attack_cooldown = 2.2
			else:
				velocity.x = 0.0
		"fly_hover":
			velocity = Vector2(sin(_anim_t * 1.6) * spd, cos(_anim_t * 2.2) * spd * 0.65)
		"fly_swoop":
			if _charge_timer > 0.0:
				_charge_timer -= delta
			elif dist < 175.0 and _attack_cooldown <= 0.0:
				_telegraph_timer = 0.35
				_attack_cooldown = 2.3
			else:
				var target := _home_pos + Vector2(sin(_anim_t * 1.4) * 32.0, cos(_anim_t * 2.0) * 14.0)
				velocity = (target - global_position).limit_length(spd * 0.7)
		"fly_ranged":
			var target2 := _home_pos + Vector2(sin(_anim_t * 1.2) * 26.0, cos(_anim_t * 1.8) * 16.0)
			velocity = (target2 - global_position).limit_length(spd * 0.65)
			if dist < 230.0 and _attack_cooldown <= 0.0:
				_dir = signf(to_player.x)
				_telegraph_timer = 0.4
				_attack_cooldown = 2.4

	move_and_slide()

	var row: int = int(def.get("row", 0))
	sprite.frame = row * 4 + (int(_anim_t * 6.0) % 4)
	sprite.flip_h = _dir < 0
	sprite.modulate = Color(1.0, 0.35, 0.35) if _flash_timer > 0.0 else Color.WHITE
	queue_redraw()

func _execute_telegraphed_action(ai: String, to_player: Vector2, spd: float) -> void:
	sprite.modulate = Color.WHITE
	if ai == "charger" or ai == "patrol_shield":
		_charge_timer = 0.48
		velocity.x = _dir * spd * 2.1
	elif ai == "fly_swoop":
		_charge_timer = 0.55
		velocity = to_player.normalized() * spd * 1.85
	elif ai in ["turret", "ranged", "fly_ranged"]:
		var proj := Projectile.new()
		proj.is_player = false
		proj.damage = int(def.get("dmg", 1))
		var d := to_player.normalized()
		if d == Vector2.ZERO:
			d = Vector2(_dir, 0)
		proj.velocity = d * 175.0
		proj.tint = Color(1.0, 0.58, 0.28) if ai == "ranged" else Color(0.75, 0.42, 1.0)
		proj.radius = 5.0
		proj.global_position = global_position
		get_tree().current_scene.add_child(proj)

func receive_damage(amount: int, from_pos: Vector2, knockback: Vector2) -> void:
	hurtbox.take_hit(amount, from_pos, knockback)

func _on_hurt(amount: int, _from_pos: Vector2, knockback: Vector2) -> void:
	_flash_timer = 0.14
	velocity = knockback * 0.55
	health.apply_damage(amount)
	queue_redraw()

func _on_contact_body(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_player_damage"):
		body.take_player_damage(int(def.get("dmg", 1)), global_position)

func _on_died() -> void:
	GameManager.add_shards(int(def.get("shards", 12)))
	AudioManager.play_sfx("hit", 0.18)
	var p := CPUParticles2D.new()
	p.global_position = global_position
	p.amount = 14
	p.lifetime = 0.45
	p.one_shot = true
	p.explosiveness = 0.9
	p.spread = 180.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 110.0
	p.color = Color(0.65, 0.95, 0.92)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.5
	get_tree().current_scene.add_child(p)
	p.emitting = true
	get_tree().create_timer(0.7).timeout.connect(p.queue_free)
	queue_free()

func _draw() -> void:
	if health and health.hp < health.max_hp and not health.is_dead:
		var pct := float(health.hp) / float(health.max_hp)
		draw_rect(Rect2(-11, -18, 22, 3), Color(0.08, 0.08, 0.12, 0.85))
		draw_rect(Rect2(-11, -18, 22.0 * pct, 3), Color(0.95, 0.34, 0.44))
