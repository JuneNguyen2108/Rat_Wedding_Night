class_name PathLock
extends StaticBody3D
## Something that blocks a join until its chapter (requirements WLD-4): a wired-shut gate, rubble, deep water.
## Before `unlock_chapter` it is solid; from that chapter on it is removed (or, with `open_node`, that node is shown
## instead — e.g. a gate standing open).

@export var unlock_chapter := 2
@export var open_node: NodePath

func _ready() -> void:
	var chapter := int(SaveGame.data.get("chapter", 1)) if not SaveGame.data.is_empty() else 1
	var open := chapter >= unlock_chapter
	if open:
		var alt := get_node_or_null(open_node)
		if alt:
			alt.reparent(get_parent())
			(alt as Node3D).visible = true
		queue_free()
	elif get_node_or_null(open_node):
		(get_node(open_node) as Node3D).visible = false
