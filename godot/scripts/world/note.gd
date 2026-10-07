class_name Note
extends StaticBody3D
## A lore page lying in the world (INT-1, requirements §8/§9 notes). E reads it and adds it to the journal.
## Text comes from the strings NOTE_<ID>_TITLE and NOTE_<ID>_BODY (godot/i18n/strings.csv).

@export var id := "course"

func _ready() -> void:
	if get_child_count() == 0:                         # default look: a small torn sheet of paper
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.07, 0.002, 0.05)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.86, 0.8, 0.66)
		m.roughness = 0.9
		mesh.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		add_child(mi)
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.07, 0.01, 0.05)
		var cs := CollisionShape3D.new()
		cs.shape = shape
		add_child(cs)

func get_prompt() -> String:
	return tr("PROMPT_READ")

func interact(_player: Node) -> void:
	if not SaveGame.data.is_empty():
		SaveGame.collect("notes", id)
	get_tree().call_group("game", "read_note", id)
