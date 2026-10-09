class_name ExactColliders
## Collision that matches what you see (playtest 2026-10-09: the camera could poke through walls). The Blender models
## carry simple box colliders that sit inside the visible surface; a 1.6 cm mouse could press its camera through the
## 1-3 cm in between. So every solid model in an area also gets trimesh colliders made from its visible mesh.
## What each face is made of (climbable or not, footstep sound) comes from the nearest hand-made collider of the model
## (they carry the designer's surface words: "tu_che_side_lacquer"), else from the material name (cc0_plaster).
## Checked by tools/wall_probe.gd (tools/check.sh walls).

const MAX_FACES := 40000                     ## per mesh surface: bigger ones keep only their hand-made colliders
const NEAR := 0.06                           ## metres: a face this close to a hand collider takes its surface
## Decor plants stay walk-through (a bánh chưng wrapped in leaves on a cabinet is still solid: Static ignores this list)
const SOFT_WORDS := ["leaf", "leaves", "grass", "foliage", "fern", "moss_card", "flower", "bush", "shrub"]

static var _cache := {}                      ## model scene path -> {mesh path: [[faces, kind, name], ...]}

## Add exact colliders to every model under `root` (box pieces are already exact and are skipped). With
## `solid_only`, only models that already have colliders (Decor: a jar yes, a fern no).
static func build(root: Node, solid_only := false) -> void:
	for model in root.get_children():
		if model is StaticBody3D:                    # a box piece: BoxMesh + BoxShape of the same size
			continue
		var hand := model.find_children("*", "StaticBody3D", true, false)
		if solid_only and hand.is_empty():
			continue
		var key: String = model.scene_file_path
		var plan: Dictionary = _cache.get(key, {}) if key != "" else {}
		if plan.is_empty():
			plan = _plan(model, hand, solid_only)
			if key != "":
				_cache[key] = plan
		for mpath in plan:
			var mi := model.get_node_or_null(mpath) as MeshInstance3D
			if mi == null:
				continue
			for part in plan[mpath]:
				var shape := ConcavePolygonShape3D.new()
				shape.set_faces(part[0])
				shape.backface_collision = true      # single-sided planes (couplets, fence slats) block from behind too
				var body := StaticBody3D.new()
				body.name = "exact_" + part[2]
				body.set_meta("surface", part[1])
				var cs := CollisionShape3D.new()
				cs.shape = shape
				body.add_child(cs)
				mi.add_child(body)

## Work out, in each mesh's own space, which faces get which surface. Uses the model's local transforms only (the
## model may not be in the tree yet).
static func _plan(model: Node, hand: Array, skip_soft: bool) -> Dictionary:
	var boxes := []                                  # [AABB in model space, kind]
	for sb in hand:
		var kind := Surfaces.of(sb)
		for cs in sb.find_children("*", "CollisionShape3D", true, false):
			if cs.shape == null:
				continue
			var local: AABB = cs.shape.get_debug_mesh().get_aabb()
			boxes.append([_to_model(model, cs) * local, kind])
	var own := Surfaces.of_name(String(model.name))
	var fallback: String = boxes[0][1] if not boxes.is_empty() else (own if own != "" else "stone")
	var plan := {}
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
		if mesh == null:
			continue
		var to_model := _to_model(model, mi)
		var parts := []
		for i in mesh.get_surface_count():
			var mat := (mi as MeshInstance3D).get_surface_override_material(i)
			if mat == null:
				mat = mesh.surface_get_material(i)
			var mname := mat.resource_name if mat else "surface%d" % i
			# real textured materials (cc0_*: thatch, dried-leaf roofs) are always solid; only plant materials are soft
			if skip_soft and not mname.begins_with("cc0_") and SOFT_WORDS.any(func(w): return w in mname.to_lower() or w in String(mi.name).to_lower()):
				continue
			var arrays := mesh.surface_get_arrays(i)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var n := idx.size() if not idx.is_empty() else verts.size()
			if n < 3 or n / 3 > MAX_FACES:
				continue
			var mat_kind := Surfaces.of_name(mname.trim_prefix("cc0_"))
			var groups := {}                         # kind -> PackedVector3Array
			for t in range(0, n, 3):
				var a := verts[idx[t] if not idx.is_empty() else t]
				var b := verts[idx[t + 1] if not idx.is_empty() else t + 1]
				var c := verts[idx[t + 2] if not idx.is_empty() else t + 2]
				var kind := _kind_at(to_model * ((a + b + c) / 3.0), boxes)
				if kind == "":
					kind = mat_kind if mat_kind != "" else fallback
				if not groups.has(kind):
					groups[kind] = PackedVector3Array()
				groups[kind].append_array([a, b, c])
			for kind in groups:
				parts.append([groups[kind], kind, "%s_%s" % [mname, kind]])
		if not parts.is_empty():
			plan[model.get_path_to(mi)] = parts
	return plan

## Transform of `n` relative to `model`, from local transforms (works outside the tree).
static func _to_model(model: Node, n: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	while n != null and n != model:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t

static func _kind_at(p: Vector3, boxes: Array) -> String:
	var best := NEAR
	var kind := ""
	for b in boxes:
		var box: AABB = b[0]
		var d := p.clamp(box.position, box.end).distance_to(p)
		if d < best:
			best = d
			kind = b[1]
	return kind
