class_name LevelExit
extends Area3D
## Reaching this ends the chapter (dawn). The game (group "game") saves and shows the dawn screen.

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(func(b):
		if b is Player:
			set_deferred("monitoring", false)
			get_tree().call_group("game", "complete_chapter"))
