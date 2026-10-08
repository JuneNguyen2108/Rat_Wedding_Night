class_name Checkpoint
extends Area3D
## Touching it saves the game and makes this the respawn point (requirements HP-2, SAV-1).
## Some difficulties skip mid-chapter checkpoints (Difficulty "checkpoints").

signal reached(id: String)

@export var id := ""
@export var kind := "area"           ## "area" (one per area), "extra" (only on Easy/Medium), "chapter_start"

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body)

func active() -> bool:
	match Difficulty.value("checkpoints"):
		"chapter_start":
			return kind == "chapter_start"
		"per_area":
			return kind != "extra"
	return true

func _on_body(body: Node3D) -> void:
	if body is Player and active() and body.checkpoint_id != id:
		body.set_checkpoint(id, global_transform)
		if not SaveGame.data.is_empty():
			SaveGame.checkpoint(id, global_transform)
		reached.emit(id)
