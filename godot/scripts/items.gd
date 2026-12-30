class_name Items
## Small things out of items.glb.
static var _lib: Node3D
static func make(n: String) -> MeshInstance3D:
	if _lib == null: _lib = (load("res://art/items.glb") as PackedScene).instantiate()
	var m: MeshInstance3D = _lib.find_child(n, true, false).duplicate()
	for s in m.mesh.get_surface_count(): m.set_surface_override_material(s, Place.surface(m.mesh.surface_get_material(s).resource_name))
	m.transform = Transform3D()
	return m
