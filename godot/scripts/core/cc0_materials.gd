class_name CC0Materials
## Swaps placeholder materials named `cc0_<id>` (made in Blender by common.cc0_mat) for the real PBR materials in
## res://assets/cc0/materials/<id>.tres. Call CC0Materials.apply(root) once when a scene is ready.
## Also keeps the list of every CC0 material in use so the weather can make them wet.

const DIR := "res://assets/cc0/materials/"

static var _cache := {}

static func get_material(id: String) -> Material:
	if not _cache.has(id):
		var path := DIR + id + ".tres"
		_cache[id] = load(path) if ResourceLoader.exists(path) else null
	return _cache[id]

static func all_loaded() -> Array:
	return _cache.values().filter(func(m): return m != null)

static func apply(root: Node) -> int:
	var swapped := 0
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var m := mi.get_active_material(s)
			if m == null or not m.resource_name.begins_with("cc0_"):
				continue
			var real := get_material(m.resource_name.substr(4))
			if real:
				mi.set_surface_override_material(s, real)
				swapped += 1
	return swapped
