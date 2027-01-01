extends SceneTree
## Headless checks of block B4.   tools/check.sh   (parts "look" and "walk" run side by side)
var bad := 0
var count := 0
var main: Node
var p: Node
var room: Node
const G := -3.4
func ok(c: bool, m: String) -> void:
	count += 1
	if not c: bad += 1
	print(("PASS  " if c else "FAIL  ") + m)
func wait(n: int) -> void:
	for i in n: await physics_frame
func press(a: String, on := true) -> void:
	if on: Input.action_press(a)
	else: Input.action_release(a)
func at(v: Vector3) -> void:
	p.position = v
	p.velocity = Vector3.ZERO
	await wait(4)
## Walk with the keys through points on the floor; true when all were reached.
func go(points: Array, seconds := 9.0) -> bool:
	for q in points:
		var n := int(seconds * 60)
		press("fwd")
		while n > 0 and Vector2(q.x - p.position.x, q.y - p.position.z).length() > 0.22:
			p.rotation.y = atan2(p.position.x - q.x, p.position.z - q.y)
			await physics_frame
			n -= 1
		if n <= 0:
			press("fwd", false)
			print("      stuck at %s on the way to %s" % [p.position, q])
			return false
	press("fwd", false)
	await wait(8)
	return true
func thing(node: String) -> Dictionary:
	for e in room.things:
		if node in e.nodes: return e
	return {}

func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(20)
	p = main.player
	room = main.open("dorm")
	main.hud.fade(0, 0)
	main.playing = true
	await wait(6)
	var part := "all"
	for a in OS.get_cmdline_user_args(): if not a.begins_with("--"): part = a
	if part in ["all", "look"]: await _look()
	if part in ["all", "walk"]: await _walk()
	print("RESULT %s: %d of %d passed" % [part, count - bad, count])
	quit(bad)

func _look() -> void:
	var mood: Node = root.get_node("Mood")
	var lang: Node = root.get_node("Lang")
	var made: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dorm_objects.json"))
	ok(made.total >= 1500 and made.places.room204 >= 600, "%d objects, %d of them in room 204" % [made.total, made.places.room204])
	var tris := 0
	for m in room.room.find_children("*", "MeshInstance3D", true, false): tris += m.mesh.get_faces().size() / 3
	ok(tris < 180000, "%d triangles (under 180,000)" % tris)
	var big := []
	for f in DirAccess.get_files_at("res://art/tex"):
		if f.ends_with(".png"):
			var t: Texture2D = load("res://art/tex/" + f)
			var wall: bool = f.begins_with("wall_") or f.begins_with("scene_") or f.begins_with("bus_side") or f.begins_with("back_") or f.begins_with("p_l") or f.begins_with("p_back_") or f.get_basename() in ["p_cats", "facade", "gallery", "wash_wall", "class_wall", "school_wall", "school_board", "banner", "depart_board", "p_letter", "p_torn", "print", "print_stare", "print_empty", "face_scare", "guest_l", "guest_r", "p_crowd", "b_gate", "karst"]
			if maxi(t.get_width(), t.get_height()) > (960 if f.begins_with("plate_") else 512 if wall else 256): big.append(f)
	ok(big.is_empty(), "textures 256 px or smaller, walls, scenery and things seen close 512, the plates of the film 960 %s" % [big])
	var empty := []
	for e in room.things:
		for k in ["name", "text"]:
			for l in ["vi", "en"]:
				if String(e[k].get(l, "")).strip_edges() == "": empty.append(e.nodes)
	for k in lang.UI:
		for l in ["vi", "en"]:
			if lang.UI[k][l] == "": empty.append(k)
	ok(empty.is_empty(), "Vietnamese and English complete %s" % [empty])
	var lost := []
	for e in room.things:
		for n in e.nodes:
			if room.find(n) == null: lost.append(n)
		if e.has("sound") and not root.get_node("Snd").has(e.sound): lost.append(e.sound)
	ok(lost.is_empty(), "every object and sound named in the list exists %s" % [lost])
	room.letter_shown = false
	ok(not room.find("letter").visible, "no letter in the morning")
	mood.night = 0.42
	room.letter_shown = true
	await wait(3)
	ok(room.find("letter").visible, "the letter is there in the evening")

	# every thing can be aimed at from a place he can stand, crouch or sit
	var space: PhysicsDirectSpaceState3D = p.get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.2
	cap.height = 1.6
	var hidden := []
	for e in room.things:
		var c: Vector3 = e.center
		var seen: bool = c.distance_to(Vector3(-1.95, 2.15, -2.65)) < 2.3 and p.pick(space, Vector3(-1.95, 2.15, -2.65), (c - Vector3(-1.95, 2.15, -2.65)).normalized()) == e
		var base := 0.0
		if c.y > 3.4: base = 3.4
		elif c.y < 0.0: base = G - 0.3 if c.z > 6.4 else G
		for ix in range(-10, 11):
			if seen: break
			for iz in range(-10, 11):
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = cap
				q.transform.origin = Vector3(c.x + ix * 0.2, base + 0.9, c.z + iz * 0.2)
				q.collision_mask = 1
				if not space.intersect_shape(q, 1).is_empty(): continue
				for h in [1.6, 0.72]:
					var eye := Vector3(q.transform.origin.x, base + h, q.transform.origin.z)
					if not seen and eye.distance_to(c) < 2.3 and p.pick(space, eye, (c - eye).normalized()) == e:
						var wall := PhysicsRayQueryParameters3D.create(eye, eye + (c - eye) * 0.93, 1)
						var hit := space.intersect_ray(wall)
						seen = hit.is_empty() or not String(hit.collider.get_parent().name if hit.collider.get_parent() else "").begins_with("w_box")
				if seen: break
		if not seen: hidden.append(e.name.en)
	ok(hidden.is_empty(), "all %d things can be reached by the eye %s" % [room.things.size(), hidden])

	p.target = {}
	main.use()
	ok(main.hud.caption.text == "", "E on nothing does nothing")
	main.say(room.things[1])
	var vi: String = main.hud.caption.text
	lang.swap()
	ok(main.hud.caption.text != vi and main.hud.caption.text == room.things[1].text.en, "a caption changes language while it is up")
	lang.swap()

	mood.night = 0.0
	await wait(3)
	var a := [room.sun.light_energy, room.env.fog_depth_end, 0.0, room.tube.visible, room.bulbs[0].visible]
	mood.night = 1.0
	await wait(3)
	var b := [room.sun.light_energy, room.env.fog_depth_end, 0.0, room.tube.visible, room.bulbs[2].visible]
	ok(a[0] > 1.0 and b[0] == 0.0 and a[1] > b[1] * 2 and not a[3] and b[3] and not a[4] and b[4], "morning to night changes sun, fog, tube and corridor bulbs")
	room.toggle_tube()
	await wait(3)
	ok(room.tube.light_energy == 0.0, "the switch turns the tube off")

func _walk() -> void:
	ok(await go([Vector2(0, 3.9), Vector2(0, 5.3)]), "out of room 204 into the corridor")
	ok(room.place == "gallery1", "the game knows he is in the corridor (%s)" % room.place)
	# doors: shut they stop him, open they let him in
	var d := thing("door_203")
	await at(Vector3(-5.2, 0.02, 5.0))
	ok(not await go([Vector2(-5.2, 2.6)], 2.0), "the shut door of 203 stops him")
	await room.swing(d)
	ok(await go([Vector2(-5.2, 5.0), Vector2(-5.2, 3.0), Vector2(-4.6, 0.4)]), "opened, he walks into 203")
	ok(room.place == "room203", "place is 203 (%s)" % room.place)
	ok(await go([Vector2(-5.1, 3.0), Vector2(-5.2, 5.1)]), "and out again")
	for x in [-10.4, 5.2]:
		await at(Vector3(x, 0.02, 5.0))
		ok(not await go([Vector2(x, 2.6)], 2.0), "room %s stays shut" % ("202" if x < 0 else "205"))
	# a door closed on the player waits for him
	var own := thing("door_204")
	await at(Vector3(0, 0.02, 4.15))
	room.swing(own)
	await wait(90)
	ok(own.body.collision_layer == 2, "a door shut on him does not trap him")
	ok(await go([Vector2(0, 5.2)]), "he can step out of it")
	await wait(20)
	ok(own.body.collision_layer == 3 and not await go([Vector2(0, 3.0)], 2.0), "then it is solid")
	# wash room, one cubicle, back
	ok(await go([Vector2(1, 5.3), Vector2(10.6, 5.2), Vector2(12.2, 5.05), Vector2(13.3, 3.2), Vector2(14.2, 2.0)], 14.0), "along the corridor into the wash room")
	ok(room.place == "wash", "place is the wash room (%s)" % room.place)
	await room.swing(thing("wc_door_1"))
	ok(await go([Vector2(12.6, 1.9), Vector2(12.5, 0.3)]), "into a cubicle")
	ok(await go([Vector2(12.5, 1.9), Vector2(13.2, 3.4), Vector2(12.2, 5.1), Vector2(10.4, 5.2)]), "and back to the stairs")
	# down to the yard, up to the third floor
	var down := [Vector2(10.37, 3.9), Vector2(10.37, 0.1), Vector2(8.63, 0.1), Vector2(8.63, 4.4)]
	ok(await go(down) and absf(p.position.y - G) < 0.06, "down the stairs to the ground floor (y %.2f)" % p.position.y)
	ok(await go([Vector2(9.5, 5.4), Vector2(9.5, 8.6)]) and p.position.y < G - 0.2, "out into the yard (y %.2f)" % p.position.y)
	ok(room.place == "yard", "place is the yard (%s)" % room.place)
	ok(await go([Vector2(9.5, 5.4), Vector2(8.63, 4.4), Vector2(8.63, 0.1), Vector2(10.37, 0.1), Vector2(10.37, 4.6)]) and absf(p.position.y) < 0.06, "back up the step and the stairs (y %.2f)" % p.position.y)
	ok(await go([Vector2(8.63, 4.4), Vector2(8.63, 0.1), Vector2(10.37, 0.1), Vector2(10.37, 4.6), Vector2(2, 5.2)], 12.0) and absf(p.position.y - 3.4) < 0.06, "up to the third floor (y %.2f)" % p.position.y)
	await at(Vector3(8.63, 3.42, 4.6))
	ok(not await go([Vector2(8.63, 1.5)], 2.0), "the gate to the fourth floor is locked")
	# running at everything, everywhere: he must stay inside the block and the yard
	seed(5)
	press("fwd"); press("run")
	var out := []
	for start in [Vector3(0, 0.02, 1.8), Vector3(-5.2, 0.02, 2.6), Vector3(-1, 0.02, 5.2), Vector3(9.5, 0.02, 5.3), Vector3(13.4, 0.02, 3), Vector3(9.5, 1.72, 0), Vector3(-2, 3.42, 5.2), Vector3(2, G, 5.5), Vector3(0, G - 0.28, 10), Vector3(14, G - 0.28, 9)]:
		p.position = start
		for i in 14:
			p.rotation.y = randf() * TAU
			await wait(35)
			var q: Vector3 = p.position
			if q.x < -13.5 or q.x > 17.1 or q.z > 11.6 or q.z < -4.1 or q.y < G - 0.4 or q.y > 5.5 or (q.z > 6.4 and q.y > G + 0.1):
				out.append(q)
				break
	press("fwd", false); press("run", false)
	ok(out.is_empty(), "running at every wall never leaves the building %s" % [out])
	# crouch, bunk
	await at(Vector3(0.9, 0.02, 2.4))
	press("crouch")
	await wait(40)
	ok(p.cam.position.y < 0.85, "crouching lowers the eye (%.2f m)" % p.cam.position.y)
	press("crouch", false)
	await wait(60)
	ok(p.cam.position.y > 1.5, "stands up again (%.2f m)" % p.cam.position.y)
	await at(Vector3(-1.0, 0.02, -2.2))
	p.sit(Vector3(-1.95, 1.53, -2.65), 0.0)
	await wait(5)
	press("fwd"); await wait(3); press("fwd", false)
	ok(p.position.y < 0.1 and p.seat == Vector3.INF, "climbs up to the bunk and down again")
	# a low platform is a step, not a wall
	room = main.open("classroom")
	await at(Vector3(0.6, 0.02, -6.4))
	p.rotation.y = 0.0
	press("fwd"); await wait(100); press("fwd", false)
	ok(p.position.y > 0.1, "steps up to the blackboard (%.2f m)" % p.position.y)
