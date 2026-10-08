class_name TutorialHint
extends Area3D
## Shows a short how-to line the first time the mouse walks in (requirements "tutorial shown by doing").
## Remembered per save; not shown on Hell (no HUD help there).

@export var key := ""                        ## strings.csv key, may contain {action} placeholders

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body)

func _on_body(b: Node3D) -> void:
	if not b is Player or Difficulty.value("hud_minimal"):
		return
	var seen: Array = SaveGame.data.get("hints", []) if not SaveGame.data.is_empty() else []
	if key in seen:
		return
	seen.append(key)
	if not SaveGame.data.is_empty():
		SaveGame.data["hints"] = seen
	get_tree().call_group("game", "hint", key)
