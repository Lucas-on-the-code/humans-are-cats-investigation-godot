extends CharacterBody2D

signal scan_emitted(origin: Vector2, direction: float)
signal interacted()

@export var move_speed: float = 360.0
@export var jump_velocity: float = -810.0
@export var gravity: float = 2160.0
@export var dash_speed: float = 1080.0
@export var dash_duration: float = 0.2
@export var dash_cooldown: float = 0.8

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var scan_area: Area2D = $ScanArea
@onready var leaf_particles: CPUParticles2D = $LeafParticles

var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0

var is_sliding: bool = false
var slide_timer: float = 0.0

var is_initial_hiding: bool = true
var is_intro_dropping: bool = false
var is_hiding: bool = false
var is_riding_car: bool = false
var current_car: Node2D = null

var invulnerable_timer: float = 0.0
var facing_direction: float = 1.0

# Virtual Touch Inputs (from settings UI touch overlay)
var touch_left: bool = false
var touch_right: bool = false
var touch_jump: bool = false
var touch_dash: bool = false
var touch_scan: bool = false
var touch_interact: bool = false

func _ready() -> void:
	reset_to_tree_canopy()

func reset_to_tree_canopy() -> void:
	global_position = Vector2(209, 250)
	velocity = Vector2.ZERO
	is_initial_hiding = true
	is_intro_dropping = false
	is_hiding = true

func start_tree_drop() -> void:
	if not is_initial_hiding:
		return
	is_initial_hiding = false
	is_intro_dropping = true
	is_hiding = false
	velocity = Vector2(0.0, 0.0) # Vertical drop straight down
	leaf_particles.restart()
	GameManager.floating_text_requested.emit("GO!", global_position + Vector2(0, -30), Color(0.5, 1.0, 0.5))
	AudioManager.play_sfx("jump")

func _physics_process(delta: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	
	if is_initial_hiding:
		velocity = Vector2.ZERO
		visible = true
		modulate.a = 1.0 # Hidden physically behind foreground tree leaves (z_index)
		var wants_drop = Input.is_action_just_pressed("jump") or touch_jump
		if wants_drop:
			start_tree_drop()
		return
	else:
		modulate.a = 1.0
	
	_handle_timers(delta)
	
	if is_intro_dropping:
		velocity.x = 0.0 # Straight vertical fall down
		velocity.y += gravity * delta
		move_and_slide()
		if is_on_floor():
			is_intro_dropping = false
		_update_animation()
		return
	
	if is_riding_car and current_car:
		global_position.x = current_car.global_position.x
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	if is_dashing:
		velocity.x = facing_direction * dash_speed
		velocity.y = 0
		move_and_slide()
		return
	
	# Apply Gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Input direction
	var dir: float = 0.0
	if Input.is_action_pressed("move_left") or touch_left:
		dir -= 1.0
	if Input.is_action_pressed("move_right") or touch_right:
		dir += 1.0
	
	if dir != 0.0:
		facing_direction = sign(dir)
		velocity.x = dir * move_speed
		animated_sprite.flip_h = (facing_direction > 0)
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed * 8.0 * delta)
	
	# Jump
	var wants_jump = Input.is_action_just_pressed("jump") or touch_jump
	if wants_jump and is_on_floor():
		velocity.y = jump_velocity
		AudioManager.play_sfx("jump")
	elif wants_jump and is_on_wall():
		velocity.y = jump_velocity * 0.9
		velocity.x = -get_wall_normal().x * move_speed * 1.5
		AudioManager.play_sfx("jump")
	
	# Dash
	var wants_dash = Input.is_action_just_pressed("dash") or touch_dash
	if wants_dash and dash_cooldown_timer <= 0.0:
		start_dash()
	
	# Scan / Attack
	var wants_scan = Input.is_action_just_pressed("scan") or touch_scan
	if wants_scan:
		perform_scan()
	
	# Interact
	var wants_interact = Input.is_action_just_pressed("interact") or touch_interact
	if wants_interact:
		interacted.emit()
	
	move_and_slide()
	
	# Distance tracking
	if global_position.x > GameManager.distance:
		GameManager.distance = global_position.x
	
	_update_animation()

func start_dash() -> void:
	is_dashing = true
	dash_timer = dash_duration
	dash_cooldown_timer = dash_cooldown
	AudioManager.play_sfx("dash")

func perform_scan() -> void:
	AudioManager.play_sfx("attack")
	scan_emitted.emit(global_position, facing_direction)
	var overlapping_areas = scan_area.get_overlapping_areas()
	for area in overlapping_areas:
		if area.owner and area.owner.has_method("on_scanned"):
			area.owner.on_scanned()

func take_damage(amount: float) -> void:
	if invulnerable_timer > 0.0 or is_dashing:
		return
	invulnerable_timer = 0.65
	GameManager.take_damage(amount)
	AudioManager.play_sfx("damage")
	velocity.y = -300
	velocity.x = -facing_direction * 200

func _handle_timers(delta: float) -> void:
	if dash_timer > 0.0:
		dash_timer -= delta
		if dash_timer <= 0.0:
			is_dashing = false
	
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta
		
	if invulnerable_timer > 0.0:
		invulnerable_timer -= delta
		modulate.a = 0.5 if fmod(invulnerable_timer * 10.0, 1.0) > 0.5 else 1.0
	else:
		modulate.a = 1.0

func _update_animation() -> void:
	if is_dashing:
		animated_sprite.play("dash")
	elif not is_on_floor():
		animated_sprite.play("jump")
	elif abs(velocity.x) > 10.0:
		animated_sprite.play("walk")
	else:
		animated_sprite.play("idle")
