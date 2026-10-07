# Prints the material/texture of every mesh in a glb:  godot --headless --path godot --script res://../tools/check_material.gd -- tile_ramp
extends SceneTree
func _initialize() -> void:
	var name := OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "tile_ramp"
	var inst: Node = load("res://assets/models/%s.glb" % name).instantiate()
	root.add_child(inst)
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as BaseMaterial3D
			var tex := ""
			if m and m.albedo_texture:
				tex = "%s %dx%d" % [m.albedo_texture.resource_path.get_file(), m.albedo_texture.get_width(), m.albedo_texture.get_height()]
			print(name, " surf ", i, " mat=", m.resource_name if m else "none", " albedo=", m.albedo_color if m else "-", " tex=", tex)
		var arr := mi.mesh.surface_get_arrays(0)
		var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
		if uvs.size() > 0:
			var lo := uvs[0]; var hi := uvs[0]
			for u in uvs:
				lo = Vector2(minf(lo.x, u.x), minf(lo.y, u.y)); hi = Vector2(maxf(hi.x, u.x), maxf(hi.y, u.y))
			print("   uv range ", lo, " .. ", hi)
	quit()
