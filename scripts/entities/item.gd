extends Area2D

enum ItemType { EVIDENCE, HEALTH }

@export var item_type: ItemType = ItemType.EVIDENCE

@onready var color_rect: ColorRect = $ColorRect

func _ready() -> void:
	if item_type == ItemType.EVIDENCE:
		color_rect.color = Color(1.0, 0.84, 0.0) # Gold
	else:
		color_rect.color = Color(0.0, 1.0, 0.4) # Green

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if item_type == ItemType.EVIDENCE:
			GameManager.collect_evidence()
		else:
			GameManager.heal(40.0)
			AudioManager.play_sfx("collect")
		queue_free()
