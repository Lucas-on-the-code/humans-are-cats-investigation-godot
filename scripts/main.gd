extends Node2D

@onready var player = $Player
@onready var camera = $Camera2D
@onready var hud = $HUD
@onready var intro_lyrics = $IntroLyrics
@onready var main_menu = $MainMenu
@onready var miku_chat = $MikuChat
@onready var game_over_dialog = $GameOverDialog
@onready var tree_prompt = $TreePromptLabel

var floating_text_scene = preload("res://scenes/ui/floating_text.tscn")

func _ready() -> void:
	hud.set_player(player)
	AudioManager.play_bgm()
	
	intro_lyrics.intro_completed.connect(_on_intro_completed)
	main_menu.start_investigation_pressed.connect(_on_start_investigation)
	GameManager.floating_text_requested.connect(_on_floating_text_requested)
	
	# Start with intro lyrics
	intro_lyrics.show()
	main_menu.hide()
	tree_prompt.hide()
	GameManager.change_state(GameManager.GameState.MENU)

func _on_floating_text_requested(text_str: String, pos: Vector2, color_val: Color) -> void:
	var ft = floating_text_scene.instantiate()
	var spawn_pos = pos if pos != Vector2.ZERO else (player.global_position + Vector2(0, -50))
	ft.global_position = spawn_pos
	add_child(ft)
	ft.setup(text_str, color_val)

func _process(_delta: float) -> void:
	if is_instance_valid(player):
		if player.is_initial_hiding:
			tree_prompt.show()
			tree_prompt.global_position = Vector2(60, 90)
			camera.global_position.x = 400.0
		else:
			tree_prompt.hide()
			camera.global_position.x = max(640.0, player.global_position.x + 100.0)

func _on_intro_completed() -> void:
	main_menu.show()

func _on_start_investigation() -> void:
	player.reset_to_tree_canopy()
	GameManager.reset_run()
