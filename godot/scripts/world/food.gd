class_name Food
extends Area3D
## Rice crumbs and other food (requirements HP-1): touching it heals. Collected state is saved per area.

@export var heal := 30.0
@export var id := ""                 ## unique in its area, for the save file ("" = not saved)

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body)

func _on_body(body: Node3D) -> void:
	if body is Player and body.health < body.max_health:
		body.heal(heal)
		var n := get_parent()
		while n and not n is VillageArea:
			n = n.get_parent()
		if n:
			n.food_eaten(id)
		queue_free()
