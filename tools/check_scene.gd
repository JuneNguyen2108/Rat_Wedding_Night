# Headless sanity check: godot --headless --path godot --script res://../tools/check_scene.gd  (see tools/check.sh)
extends SceneTree

func _count(node: Node, counts: Dictionary) -> void:
	counts[node.get_class()] = counts.get(node.get_class(), 0) + 1
	for c in node.get_children():
		_count(c, counts)

func _init() -> void:
	var packed: PackedScene = load("res://scenes/chapter2_house.tscn")
	var root: Node = packed.instantiate()
	get_root().add_child(root)
	var counts := {}
	_count(root, counts)
	print("--- node classes in chapter2_house ---")
	for k in counts.keys():
		print("  ", k, ": ", counts[k])
	# list static bodies that came from '-colonly' meshes
	var bodies: Array = root.find_children("*", "StaticBody3D", true, false)
	print("--- StaticBody3D (", bodies.size(), ") first 12 ---")
	for i in range(min(12, bodies.size())):
		var b: StaticBody3D = bodies[i]
		var shapes := b.find_children("*", "CollisionShape3D", true, false)
		print("  ", b.get_parent().name, "/", b.name, " shapes=", shapes.size())
	quit()
