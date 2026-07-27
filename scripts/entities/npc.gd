extends CharacterBody2D

signal dialog_requested(npc_ref)

@export var npc_type: String = "WORKER"
@export var is_miku: bool = false
@export var patrol_distance: float = 200.0
@export var walk_speed: float = 120.0
@export var vision_length: float = 250.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var vision_area: Area2D = $VisionArea
@onready var vision_polygon: Polygon2D = $VisionArea/VisionPolygon

var start_x: float = 0.0
var patrol_left: float = 0.0
var patrol_right: float = 0.0
var facing_direction: float = 1.0
var is_scanned: bool = false
var is_player_in_vision: bool = false
var player_ref: Node2D = null

func _ready() -> void:
	start_x = global_position.x
	patrol_left = start_x - patrol_distance * 0.5
	patrol_right = start_x + patrol_distance * 0.5
	_setup_vision_cone()
	
	if is_miku:
		animated_sprite.play("miku")

func _physics_process(delta: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	
	if not is_miku:
		velocity.x = facing_direction * walk_speed
		if global_position.x <= patrol_left:
			facing_direction = 1.0
		elif global_position.x >= patrol_right:
			facing_direction = -1.0
		
		animated_sprite.flip_h = (facing_direction > 0)
		_update_vision_cone_direction()
		move_and_slide()
	
	if is_player_in_vision and player_ref:
		if not player_ref.is_hiding and not player_ref.is_dashing:
			GameManager.add_panic(18.0 * delta)

func on_scanned() -> void:
	if is_scanned or is_miku:
		return
	is_scanned = true
	animated_sprite.play("cat_scanned")
	GameManager.scans_count += 1
	GameManager.add_score(150, "SCAN", true)
	AudioManager.play_sfx("trans")

func _setup_vision_cone() -> void:
	var pts = PackedVector2Array([
		Vector2(0, 0),
		Vector2(vision_length, -40),
		Vector2(vision_length, 40)
	])
	vision_polygon.polygon = pts
	var col = $VisionArea/CollisionPolygon2D
	col.polygon = pts

func _update_vision_cone_direction() -> void:
	vision_area.scale.x = facing_direction

func _on_vision_area_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		is_player_in_vision = true
		player_ref = body

func _on_vision_area_body_exited(body: Node2D) -> void:
	if body == player_ref:
		is_player_in_vision = false
		player_ref = null
