class_name ChickenExit
extends Area3D
## Chapter 2's way out: the chicken dragged through this hole (garden fence) ends the night. The mouse alone does nothing.

func _ready() -> void:
	collision_layer = 0
	collision_mask = 0xFFFFFFFF
	monitoring = true
	body_entered.connect(_on_body)

func _on_body(b: Node) -> void:
	if b is PropBody and b.name == "Chicken":
		set_deferred("monitoring", false)
		get_tree().call_group("chapter_script", "on_chicken_out")
