# Finds places where the mouse's camera can get inside a visible wall (playtest 2026-10-09: "seeing aside of walls").
# For every vertical face of every model that has colliders, a spot just in front of the face is tested: if the mouse's
# body fits there, its camera (near plane ~7.5 mm from the centre) pokes through the face. Also: wall bottoms floating
# above the terrain.   Run: tools/check.sh walls   (prints the worst models per area; RESULT = number of bad models)
extends SceneTree

const RADIUS := 0.016            # Player.RADIUS
const NEAR_REACH := 0.0019       # near plane corner distance from the camera (near = 1 mm, 75° FOV, 16:9)
const MAX_H := 1.6               # only what the mouse can reach (climbing included)
const SAMPLES := 6000            # faces tested per area (random subset)

var bad_models := 0

func secs(t: float) -> void:
	await create_timer(t, true, false, true).timeout

func _initialize() -> void:
	var save = root.get_node("SaveGame")
	save.data = save.new_data(1)
	save.data.chapter = 6                                # every built area open
	var village: Node3D = load("res://scenes/world/village.tscn").instantiate()
	root.add_child(village)
	await secs(1.0)
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--area="):
			only = a.get_slice("=", 1)
	var world_map = load("res://scripts/data/world_map.gd")
	for id in world_map.AREAS:
		if world_map.AREAS[id].scene == "" or (only != "" and id != only):
			continue
		var b: Array = world_map.AREAS[id].bounds
		var centre := Vector3((b[0] + b[2]) / 2.0, 0.1, (b[1] + b[3]) / 2.0)
		village.player.global_position = centre
		village.ensure_at(centre)
		for w in 40:                                     # threaded loading
			if village.loaded.has(id):
				break
			await secs(0.5)
		await secs(0.5)
		if not village.loaded.has(id):
			print("  area %s did not load" % id)
			continue
		_scan(id, village.loaded[id], village)
	print("")
	print("RESULT: %d bad models" % bad_models)
	quit(0)

func _model_of(n: Node, area: Node) -> Node:
	while n.get_parent() and n.get_parent() != area and n.get_parent().name not in ["Static", "Decor", "Props", "Zones"]:
		n = n.get_parent()
	return n

func _scan(id: String, area: Node3D, village: Node3D) -> void:
	var space: PhysicsDirectSpaceState3D = area.get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = RADIUS - 0.001
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sphere
	q.collision_mask = 1
	var faces := []                                      # [point, normal, model]
	for mi in area.find_children("*", "MeshInstance3D", true, false):
		var model := _model_of(mi, area)
		if model.get_parent() == null or model.get_parent().name not in ["Static", "Decor"]:
			continue
		if model.get_parent().name == "Decor" and model.find_children("*", "StaticBody3D", true, false).filter(
				func(b): return not String(b.name).begins_with("exact_")).is_empty():
			continue                                     # plants and grass: no walls, walk-through on purpose
		if model.get_parent().name == "Decor" and ExactColliders.SOFT_WORDS.any(func(w): return w in String(mi.name).to_lower() 				or w in String(model.scene_file_path).to_lower()):
			continue
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var xf: Transform3D = mi.global_transform
		var tri: PackedVector3Array = mi.mesh.get_faces()
		for i in range(0, tri.size(), 3):
			var a := xf * tri[i]
			var c := xf * tri[i + 1]
			var d := xf * tri[i + 2]
			var n := (c - a).cross(d - a)
			if n.length() < 1e-6:
				continue
			var area_sz := n.length() * 0.5
			n = n.normalized()
			if absf(n.y) > 0.5 or area_sz < 0.0004:
				continue
			var p := (a + c + d) / 3.0
			if p.y > MAX_H:
				continue
			faces.append([p, n, model])
	faces.shuffle()
	var per_model := {}
	for f in faces.slice(0, SAMPLES):
		var at: Vector3 = f[0] + f[1] * (NEAR_REACH - 0.001)
		if at.y < 0.02:
			continue
		q.transform = Transform3D(Basis(), at)
		if space.intersect_shape(q, 1).is_empty():
			var key := String(f[2].scene_file_path.get_file() if f[2].scene_file_path != "" else f[2].name)
			if not per_model.has(key):
				per_model[key] = [0, at]
			per_model[key][0] += 1
	# walls whose bottom floats above the ground
	var gaps := []
	var terrain := village.get_node_or_null("Terrain")
	for sb in area.get_node("Static").get_children():
		if not sb is StaticBody3D or "slat" in String(sb.name) or "tunnel" in String(sb.name) or "over_hole" in String(sb.name):
			continue                                     # meant to be open underneath (the fence hole, the root tunnel)
		for cs in sb.get_children():
			if cs is CollisionShape3D and cs.shape is BoxShape3D:
				var size: Vector3 = cs.shape.size
				var bottom: float = cs.global_position.y - size.y / 2.0
				if size.y < 0.3:
					continue
				for k in 5:
					var t := (k + 0.5) / 5.0
					var lp := Vector3(-size.x / 2 + size.x * t, 0, -size.z / 2 + size.z * t) if size.x > size.z else Vector3(0, 0, -size.z / 2 + size.z * t)
					var wp: Vector3 = cs.global_transform * lp
					var h: float = terrain.data.get_height(wp) if terrain else 0.0
					if not is_nan(h) and bottom - h > 0.012:
						gaps.append("%s (%.0f mm at %.1f, %.1f)" % [sb.name, (bottom - h) * 1000.0, wp.x, wp.z])
						break
	print("[%s] %d faces tested" % [id, mini(SAMPLES, faces.size())])
	var keys := per_model.keys()
	keys.sort_custom(func(x, y): return per_model[x][0] > per_model[y][0])
	for k in keys:
		if per_model[k][0] >= 3:
			bad_models += 1
			var at: Vector3 = per_model[k][1]
			print("  SEE-THROUGH  %-34s %4d faces   e.g. at (%.2f, %.2f, %.2f)" % [k, per_model[k][0], at.x, at.y, at.z])
	for g in gaps:
		bad_models += 1
		print("  GAP UNDER    ", g)
