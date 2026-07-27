extends Node2D

@onready var label: Label = $Label

var velocity: Vector2 = Vector2(0, -60.0)
var alpha: float = 1.0
var lifetime: float = 0.8

func setup(text_val: String, color_val: Color = Color.YELLOW, font_size: int = 18) -> void:
	label.text = text_val
	label.add_theme_color_override("font_color", color_val)
	label.add_theme_font_size_override("font_size", font_size)

func _process(delta: float) -> void:
	global_position += velocity * delta
	lifetime -= delta
	alpha = clamp(lifetime / 0.8, 0.0, 1.0)
	modulate.a = alpha
	if lifetime <= 0.0:
		queue_free()
