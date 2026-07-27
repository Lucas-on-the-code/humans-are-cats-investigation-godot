extends CharacterBody2D

@export var car_type: String = "taxi"
@export var speed: float = 720.0

@onready var sprite: Sprite2D = $Sprite2D

var car_types: Array[String] = ["taxi", "black", "white", "green", "blue", "red"]
var has_boarded: bool = false

func _ready() -> void:
	if car_type == "random" or car_type == "":
		car_type = car_types[randi() % car_types.size()]
	_update_sprite()

func _physics_process(delta: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	velocity = Vector2(speed, 0)
	move_and_slide()

func _update_sprite() -> void:
	var path = "res://assets/sprites/cars/" + car_type + ".png"
	if ResourceLoader.exists(path):
		sprite.texture = load(path)

func _on_top_area_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not has_boarded:
		has_boarded = true
		if car_type == "taxi":
			GameManager.add_score(500, "TAXI RIDE", true)
			AudioManager.play_sfx("collect")
