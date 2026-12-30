class_name Wanderer
extends CharacterBody2D

## The Wanderer - protagonist controller powered by a configurable StateMachine.
## Features coyote time, jump buffering, variable jump height, wall slide/jump/climb,
## directional melee attacks, Shadow Dash, Aerial Echo, Abyssal Descent, and Void Pulse.

signal interacted_nearby

const MOVE_SPEED := 148.0
const ACCEL_GROUND := 1400.0
const ACCEL_AIR := 980.0
const GRAVITY := 880.0
const MAX_FALL := 390.0
const JUMP_VEL := -296.0
const WALL_JUMP_VEL := Vector2(185.0, -278.0)
const WALL_SLIDE_MAX := 78.0
const WALL_CLIMB_SPEED := 96.0
const DASH_SPEED := 360.0
const DASH_DURATION := 0.17
const DASH_COOLDOWN := 0.42
const SLAM_SPEED := 460.0
const COYOTE_TIME := 0.12
const JUMP_BUFFER_TIME := 0.13
const ATTACK_DURATION := 0.18
const ATTACK_COOLDOWN := 0.24
const VOID_PULSE_COST := 22.0

var facing := 1
var _coyote_timer := 0.0
var _jump_buffer := 0.0
var _dash_timer := 0.0
var _dash_cooldown := 0.0
var _dash_dir := Vector2.RIGHT
var _attack_timer := 0.0
var _attack_cooldown := 0.0
var _hurt_timer := 0.0
var _double_jump_available := false
var _was_on_floor := false
var _anim_time := 0.0
var _slam_active := false
var _slash_dir := Vector2.RIGHT
var _slash_visual_timer := 0.0

var sprite: Sprite2D
var slash_area: Hitbox
var slash_shape: CollisionShape2D
var hurtbox: Hurtbox
var camera: PlayerCamera
var sm: StateMachine
var nearby_interactable: Node = null

func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12, 22)
	col.shape = rect
	col.position = Vector2(0, 1)
	add_child(col)

	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/wanderer.png")
	sprite.hframes = 12
	sprite.vframes = 1
	sprite.position = Vector2(0, -4)
	add_child(sprite)

	# Melee Hitbox
	slash_area = Hitbox.new()
	slash_area.collision_layer = 8
	slash_area.collision_mask = 4 | 32
	slash_area.monitoring = false
	slash_shape = CollisionShape2D.new()
	var srect := RectangleShape2D.new()
	srect.size = Vector2(26, 18)
	slash_shape.shape = srect
	slash_area.add_child(slash_shape)
	slash_area.area_entered.connect(_on_slash_area_entered)
	slash_area.body_entered.connect(_on_slash_body_entered)
	add_child(slash_area)

	# Player Hurtbox
	hurtbox = Hurtbox.new()
	hurtbox.collision_layer = 2
	hurtbox.collision_mask = 16 | 64
	hurtbox.invuln_time = 0.85
	var hcol := CollisionShape2D.new()
	var hrect := RectangleShape2D.new()
	hrect.size = Vector2(10, 20)
	hcol.shape = hrect
	hurtbox.add_child(hcol)
	hurtbox.damaged.connect(_on_damaged)
	add_child(hurtbox)

	camera = PlayerCamera.new()
	add_child(camera)

	sm = StateMachine.new()
	add_child(sm)
	sm.setup(self, {
		"idle": {"update": _state_normal},
		"run": {"update": _state_normal},
		"air": {"update": _state_normal},
		"wall": {"update": _state_wall},
		"dash": {"enter": _enter_dash, "update": _state_dash, "exit": _exit_dash},
		"slam": {"enter": _enter_slam, "update": _state_slam, "exit": _exit_slam},
		"hurt": {"update": _state_hurt},
		"dead": {"enter": _enter_dead, "update": _state_dead},
	}, "idle")

func _physics_process(delta: float) -> void:
	if GameManager.is_paused or GameManager.is_dialogue_open:
		InputManager.post_physics_clear()
		return

	_anim_time += delta
	_dash_cooldown = maxf(0.0, _dash_cooldown - delta)
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_slash_visual_timer = maxf(0.0, _slash_visual_timer - delta)

	if _attack_timer > 0.0:
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			slash_area.monitoring = false

	# Coyote & Jump buffer
	if is_on_floor():
		_coyote_timer = COYOTE_TIME
		_double_jump_available = true
		if not _was_on_floor and sm.current_state_name != "slam":
			AudioManager.play_sfx("land", 0.08)
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
	_was_on_floor = is_on_floor()

	if InputManager.is_action_just_pressed("jump"):
		_jump_buffer = JUMP_BUFFER_TIME
	else:
		_jump_buffer = maxf(0.0, _jump_buffer - delta)

	# Interact with nearby NPC / Lore / Checkpoint
	if InputManager.is_action_just_pressed("interact") and nearby_interactable and nearby_interactable.has_method("interact"):
		nearby_interactable.interact(self)
		interacted_nearby.emit()

	sm.physics_update(delta)
	_update_visuals()
	queue_redraw()
	InputManager.post_physics_clear()

func _state_normal(_actor: Node, delta: float) -> void:
	var mv := InputManager.get_move_vector()
	var target_vx := mv.x * MOVE_SPEED
	var accel := ACCEL_GROUND if is_on_floor() else ACCEL_AIR
	velocity.x = move_toward(velocity.x, target_vx, accel * delta)
	if absf(mv.x) > 0.15:
		facing = 1 if mv.x > 0 else -1

	# Gravity
	velocity.y = minf(MAX_FALL, velocity.y + GRAVITY * delta)

	# Variable jump height cut
	if InputManager.is_action_just_released("jump") and velocity.y < -100.0:
		velocity.y *= 0.52

	# Jump / Double Jump (Aerial Echo)
	if _jump_buffer > 0.0:
		if _coyote_timer > 0.0:
			velocity.y = JUMP_VEL
			_coyote_timer = 0.0
			_jump_buffer = 0.0
			AudioManager.play_sfx("jump")
			_spawn_burst(global_position + Vector2(0, 10), Color(0.75, 0.95, 0.92), 5)
		elif _double_jump_available and GameManager.has_ability("aerial_echo"):
			_double_jump_available = false
			velocity.y = JUMP_VEL * 0.94
			_jump_buffer = 0.0
			AudioManager.play_sfx("jump", 0.12)
			_spawn_burst(global_position + Vector2(0, 10), Color(0.55, 1.0, 0.85), 10)

	# Wall contact -> Wall slide / Grasp climb
	if not is_on_floor() and is_on_wall() and velocity.y >= -20.0:
		var wn := get_wall_normal()
		if absf(mv.x) > 0.2 and signf(mv.x) == -signf(wn.x):
			sm.transition_to("wall")
			return

	# Shadow Dash
	if InputManager.is_action_just_pressed("dash") and _dash_cooldown <= 0.0 and GameManager.has_ability("shadow_dash"):
		_dash_dir = Vector2(mv.x, 0.0)
		if _dash_dir.length_squared() < 0.04:
			_dash_dir = Vector2(facing, 0.0)
		_dash_dir = _dash_dir.normalized()
		sm.transition_to("dash")
		return

	# Void Pulse (Special)
	if InputManager.is_action_just_pressed("special") and GameManager.has_ability("void_pulse"):
		_try_void_pulse()

	# Attack or Abyssal Descent (Down + Attack in air)
	if InputManager.is_action_just_pressed("attack") and _attack_cooldown <= 0.0:
		if not is_on_floor() and mv.y > 0.55 and GameManager.has_ability("abyssal_descent"):
			sm.transition_to("slam")
			return
		_start_melee_attack(mv)

	move_and_slide()

	if is_on_floor():
		sm.transition_to("run" if absf(velocity.x) > 12.0 else "idle")
	else:
		sm.transition_to("air")

func _state_wall(_actor: Node, delta: float) -> void:
	var mv := InputManager.get_move_vector()
	var wn := get_wall_normal()
	facing = -1 if wn.x > 0 else 1

	# Grasp wall climbing if unlocked
	if GameManager.has_ability("grasp"):
		if mv.y < -0.25:
			velocity.y = -WALL_CLIMB_SPEED
		elif mv.y > 0.25:
			velocity.y = WALL_CLIMB_SPEED * 0.85
		else:
			velocity.y = 0.0
	else:
		velocity.y = minf(WALL_SLIDE_MAX, velocity.y + GRAVITY * 0.45 * delta)

	velocity.x = -wn.x * 24.0

	if _jump_buffer > 0.0:
		_jump_buffer = 0.0
		velocity = Vector2(wn.x * WALL_JUMP_VEL.x, WALL_JUMP_VEL.y)
		facing = 1 if wn.x > 0 else -1
		AudioManager.play_sfx("jump", 0.1)
		_spawn_burst(global_position + Vector2(-wn.x * 6, 0), Color(0.95, 0.82, 0.5), 6)
		sm.transition_to("air")
		return

	if InputManager.is_action_just_pressed("dash") and _dash_cooldown <= 0.0 and GameManager.has_ability("shadow_dash"):
		_dash_dir = Vector2(wn.x, 0.0)
		sm.transition_to("dash")
		return

	move_and_slide()
	if is_on_floor() or not is_on_wall() or (absf(mv.x) > 0.2 and signf(mv.x) == signf(wn.x)):
		sm.transition_to("idle" if is_on_floor() else "air")

func _enter_dash(_actor: Node, _data: Dictionary) -> void:
	_dash_timer = DASH_DURATION
	_dash_cooldown = DASH_COOLDOWN
	velocity = _dash_dir * DASH_SPEED
	hurtbox.trigger_invuln(DASH_DURATION + 0.08)
	AudioManager.play_sfx("dash")
	_spawn_burst(global_position, Color(0.42, 0.92, 0.96), 10)
	camera.add_shake(2.5)

func _state_dash(_actor: Node, delta: float) -> void:
	_dash_timer -= delta
	velocity = _dash_dir * DASH_SPEED
	move_and_slide()
	if _dash_timer <= 0.0:
		sm.transition_to("idle" if is_on_floor() else "air")

func _exit_dash(_actor: Node) -> void:
	velocity.x *= 0.45

func _enter_slam(_actor: Node, _data: Dictionary) -> void:
	_slam_active = true
	velocity = Vector2(0.0, SLAM_SPEED)
	AudioManager.play_sfx("dash", 0.2)

func _state_slam(_actor: Node, _delta: float) -> void:
	velocity = Vector2(0.0, SLAM_SPEED)
	move_and_slide()
	if is_on_floor():
		AudioManager.play_sfx("slam")
		camera.add_shake(7.5)
		_spawn_burst(global_position + Vector2(0, 10), Color(0.84, 0.56, 1.0), 18)
		# Damage nearby enemies & shatter breakable floors
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if enemy.global_position.distance_to(global_position) < 76.0 and enemy.has_method("receive_damage"):
				enemy.receive_damage(GameManager.get_melee_damage() + 18, global_position, Vector2(0, -160))
		for brk in get_tree().get_nodes_in_group("breakable_floor"):
			if brk.global_position.distance_to(global_position) < 64.0 and brk.has_method("shatter"):
				brk.shatter()
		sm.transition_to("idle")

func _exit_slam(_actor: Node) -> void:
	_slam_active = false

func _state_hurt(_actor: Node, delta: float) -> void:
	_hurt_timer -= delta
	velocity.y = minf(MAX_FALL, velocity.y + GRAVITY * delta)
	velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
	move_and_slide()
	if _hurt_timer <= 0.0:
		sm.transition_to("idle" if is_on_floor() else "air")

func _enter_dead(_actor: Node, _data: Dictionary) -> void:
	velocity = Vector2.ZERO
	AudioManager.play_sfx("death")
	camera.add_shake(8.0)
	_spawn_burst(global_position, Color(0.55, 0.92, 0.96), 24)
	GameManager.player_died_sig.emit()

func _state_dead(_actor: Node, _delta: float) -> void:
	pass

func _start_melee_attack(mv: Vector2) -> void:
	_attack_timer = ATTACK_DURATION
	_attack_cooldown = ATTACK_COOLDOWN
	_slash_visual_timer = ATTACK_DURATION
	slash_area.reset_swing()
	slash_area.damage = GameManager.get_melee_damage()
	slash_area.monitoring = true

	if mv.y < -0.55:
		_slash_dir = Vector2.UP
		slash_area.position = Vector2(0, -18)
	elif mv.y > 0.55 and not is_on_floor():
		_slash_dir = Vector2.DOWN
		slash_area.position = Vector2(0, 18)
	else:
		_slash_dir = Vector2(facing, 0)
		slash_area.position = Vector2(facing * 18, 0)
	slash_area.knockback = Vector2(_slash_dir.x * 165.0, -70.0)
	AudioManager.play_sfx("attack")

func _try_void_pulse() -> void:
	if not GameManager.spend_void(VOID_PULSE_COST):
		return
	var proj := Projectile.new()
	proj.is_player = true
	proj.damage = GameManager.get_void_pulse_damage()
	proj.velocity = Vector2(facing * 310.0, 0.0)
	proj.tint = Color(0.82, 0.45, 1.0)
	proj.radius = 6.5
	proj.global_position = global_position + Vector2(facing * 14, -2)
	get_tree().current_scene.add_child(proj)
	AudioManager.play_sfx("void_pulse")
	camera.add_shake(2.2)

func _on_slash_area_entered(area: Area2D) -> void:
	if not slash_area.can_hit(area):
		return
	var owner_node := area.get_parent()
	if owner_node and owner_node.is_in_group("enemies") and area is Hurtbox:
		var hit: bool = (area as Hurtbox).take_hit(slash_area.damage, global_position, slash_area.knockback)
		if hit:
			_on_melee_hit_feedback()

func _on_slash_body_entered(body: Node) -> void:
	if not slash_area.can_hit(body):
		return
	if body.is_in_group("enemies") and body.has_method("receive_damage"):
		body.receive_damage(slash_area.damage, global_position, slash_area.knockback)
		_on_melee_hit_feedback()

func _on_melee_hit_feedback() -> void:
	AudioManager.play_sfx("hit")
	camera.add_shake(2.8)
	GameManager.gain_void(10.0)
	if _slash_dir == Vector2.DOWN:
		velocity.y = JUMP_VEL * 0.78 # Pogo bounce!

func take_player_damage(amount: int, from_pos: Vector2) -> void:
	hurtbox.take_hit(amount, from_pos, Vector2(signf(global_position.x - from_pos.x) * 180.0, -140.0))

func _on_damaged(amount: int, from_pos: Vector2, knockback: Vector2) -> void:
	if sm.current_state_name == "dead":
		return
	GameManager.hp = maxi(0, GameManager.hp - amount)
	GameManager.stats_changed.emit()
	hurtbox.trigger_invuln(GameManager.get_iframe_duration())
	AudioManager.play_sfx("hurt")
	camera.add_shake(5.5)
	_spawn_burst(global_position, Color(1.0, 0.36, 0.45), 10)
	if GameManager.hp <= 0:
		sm.transition_to("dead")
		return
	var dir_x := signf(global_position.x - from_pos.x)
	if dir_x == 0.0:
		dir_x = -facing
	velocity = knockback if knockback != Vector2.ZERO else Vector2(dir_x * 165.0, -130.0)
	_hurt_timer = 0.22
	sm.transition_to("hurt")

func _update_visuals() -> void:
	sprite.flip_h = facing < 0
	var state := sm.current_state_name
	if _attack_timer > 0.0:
		sprite.frame = 8 if _attack_timer > ATTACK_DURATION * 0.55 else 9
	elif state == "dash":
		sprite.frame = 10
	elif state == "wall" or state == "hurt":
		sprite.frame = 11
	elif state == "air" or state == "slam":
		sprite.frame = 6 if velocity.y < 0 else 7
	elif state == "run":
		sprite.frame = 2 + (int(_anim_time * 10.0) % 4)
	else:
		sprite.frame = int(_anim_time * 2.2) % 2

	if hurtbox.is_invulnerable and state != "dead":
		sprite.modulate.a = 0.45 if int(_anim_time * 22.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0 if state != "dead" else 0.0

func _draw() -> void:
	if _slash_visual_timer > 0.0:
		var t := _slash_visual_timer / ATTACK_DURATION
		var col := Color(0.72, 0.96, 1.0, t * 0.85)
		var center := _slash_dir * 16.0
		var ang := _slash_dir.angle()
		draw_arc(center * 0.35, 19.0, ang - 0.95, ang + 0.95, 10, col, 4.0 * t + 1.0)

func _spawn_burst(pos: Vector2, color: Color, count: int) -> void:
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.amount = count
	p.lifetime = 0.38
	p.one_shot = true
	p.explosiveness = 0.92
	p.spread = 180.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 120.0
	p.gravity = Vector2(0, 180)
	p.color = color
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.5
	get_tree().current_scene.add_child(p)
	p.emitting = true
	get_tree().create_timer(0.6).timeout.connect(p.queue_free)
