extends SceneTree
## "Bóng đè" from the bunk to the glass, by somebody who has only keys and a mouse button: he walks where the red line lies, takes the wrong stairs too,
## turns round on the landing, and clicks. Nothing is called and nobody is put anywhere.   -- --profile=<own> --idle [shots=<folder>]
var bad := 0
var main: Node
var p: Node
var st: Node
var shots := ""
var pics := 0
var down := {}
func ok(c: bool, m: String) -> void:
	if not c: bad += 1
	print(("PASS  " if c else "FAIL  ") + m)
func key(k: Key, on: bool) -> void:
	if down.get(k, false) == on: return
	down[k] = on
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = on
	Input.parse_input_event(e)
func click() -> void:
	for on in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = root.get_visible_rect().size * 0.5
		e.global_position = e.position
		e.pressed = on
		Input.parse_input_event(e)
		await wait(3)
func wait(n: int) -> void: for i in n: await physics_frame
func let_go() -> void: for k in down.keys(): key(k, false)
func shot(k: String) -> void:
	if shots == "": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/thread_%02d_%s.png" % [shots, pics, k])
	pics += 1

## Turn the head with the arrow keys; what is left, in radians.
func gaze(yaw: float, tilt: float) -> float:
	var y := wrapf(yaw - p.rotation.y, -PI, PI)
	var t: float = tilt - p.cam.rotation.x
	key(KEY_LEFT, y > 0.05)
	key(KEY_RIGHT, y < -0.05)
	key(KEY_UP, t > 0.05)
	key(KEY_DOWN, t < -0.05)
	return maxf(absf(y), absf(t))
func look_at(c: Vector3) -> void:
	for i in 240:
		var d: Vector3 = c - p.cam.global_position
		var left := gaze(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))
		if left < 0.055: break
		await physics_frame
	let_go()
	await wait(4)
## Walk to a point. Gives up after some seconds; true when he got there.
func walk(to: Vector3, near := 0.3, seconds := 9.0) -> bool:
	var t := 0.0
	while t < seconds:
		await physics_frame
		if p.frozen or st.scene != "night":
			let_go()
			t = 0.0
			if st.scene != "night": return false
			if st.wants("answer"): await click()
			continue
		t += 1.0 / 60.0
		var d := Vector2(to.x - p.global_position.x, to.z - p.global_position.z)
		if d.length() < near:
			let_go()
			return true
		gaze(atan2(-d.x, -d.y), -0.45)
		key(KEY_W, absf(wrapf(atan2(-d.x, -d.y) - p.rotation.y, -PI, PI)) < 0.5)
	let_go()
	return false
func until(f: Callable, seconds: float) -> bool:
	for i in int(seconds * 60):
		if f.call(): return true
		await physics_frame
	return f.call()

## The lines he can see now, each as a row of points.
func seen() -> Array:
	var o: Node = main.room.get_node("bongde")
	var all := []
	for m in o.threads.get_children():
		if not m.is_visible_in_tree(): continue
		var v: PackedVector3Array = m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var row := PackedVector3Array([(v[0] + v[5]) / 2.0])
		for i in range(0, v.size(), 18): row.append((v[i + 1] + v[i + 2]) / 2.0)
		all.append(row)
	return all
func floor_under(q: Vector3) -> float:
	var r := PhysicsRayQueryParameters3D.create(q + Vector3.UP * 0.45, q + Vector3.DOWN * 0.6, 1, [p.get_rid()])
	var h: Dictionary = p.get_world_3d().direct_space_state.intersect_ray(r)
	return h.position.y if not h.is_empty() else INF

const HAND := 0.35
## (the feet have a smooth ramp, the eye sees steps of 17 cm on it)
## The line lies on what he walks on, it is one line, and it never goes up the stairs from the floor he stands on.
func judge(when: String) -> void:
	var rows := seen()
	var off := 0.0
	var where := Vector3.ZERO
	var loose := []
	var high := -9.0
	for r in rows:
		for q in r:
			if q.x > 2.0: high = maxf(high, q.y)
			if q.z < 4.0 and q.x < 7.0: continue                       # the room, the bunk, the guard's sill
			if q.x < 7.5 and q.y < -1.0: continue
			if absf(q.x - 8.68) < 0.1 and q.z > 3.9 and q.z < 4.2 and q.y > -1: continue      # under the village door
			var f := floor_under(q)
			var e := absf(q.y - f) if f != INF else 9.0
			if e > off:
				off = e
				where = q
		for q in [r[0], r[r.size() - 1]]:
			var joined := false
			for s in rows: if s != r: for w in [s[0], s[s.size() - 1]]: if w.distance_to(q) < HAND: joined = true
			if not joined: loose.append(q.snapped(Vector3.ONE * 0.01))
	ok(off < 0.2, "%s: the line lies on the floor and the steps (worst %.2f m at %s)" % [when, off, where.snapped(Vector3.ONE * 0.01)])
	ok(loose.size() == 2, "%s: it is one line with two ends %s" % [when, loose])
	ok(high < p.global_position.y + 0.2, "%s: nothing red leads up the stairs (highest %.2f)" % [when, high])

func _init() -> void: _run.call_deferred()
func _run() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("shots="): shots = a.trim_prefix("shots=")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(5)
	var S := root.get_node("Save")
	S.settings.arrows = true
	S.apply()
	p = main.player
	st = main.story
	main.play("night")
	ok(await until(func(): return st.step == "rise", 90), "he can get up")
	key(KEY_W, true)
	await until(func(): return st.step == "thread", 5)
	let_go()
	ok(st.step == "thread", "W takes him down from the bunk")
	for q in [Vector3(-0.95, 0, -1.2), Vector3(-0.98, 0, 1.8), Vector3(-0.2, 0, 3.2), Vector3(0.05, 0, 4.7), Vector3(1.2, 0, 5.2), Vector3(5.6, 0, 5.3)]:
		if not await walk(q): break
	ok(await until(func(): return st.step == "down" and not p.frozen, 40), "the door that is his, and on")
	judge("before the stairs")
	await walk(Vector3(7.6, 0, 5.2))
	await look_at(Vector3(9.5, 0.4, 2.5))
	await shot("both_flights")
	# the wrong stairs first, as anybody would
	await wrong("before the first time down")
	var landings := 0
	for k in 5:
		await walk(Vector3(9.6, 0, 5.1))
		await walk(Vector3(10.37, 0, 4.5))
		await look_at(Vector3(10.37, -1.2, 1.4))
		await shot("down_%d" % k)
		await walk(Vector3(10.37, 0, 1.2))
		if p.global_position.y < -2.5: break
		await walk(Vector3(10.2, 0, -0.2))
		await walk(Vector3(8.7, 0, -0.35))
		if p.global_position.y > 0.5:
			landings += 1
			judge("on the landing, time %d" % (k + 1))
			if k < 2:                                                      # he does not trust it and goes back
				await walk(Vector3(9.8, 0, -0.2))
				await look_at(Vector3(10.37, 2.6, 1.5))
				await shot("landing_back")
				await walk(Vector3(10.37, 0, 2.6), 0.3, 4.0)
				ok(p.global_position.y < 2.2, "time %d: back up from the landing there is no way (y %.2f)" % [k + 1, p.global_position.y])
				await walk(Vector3(9.6, 0, -0.35))
				await walk(Vector3(8.7, 0, -0.35))
		await look_at(Vector3(8.68, p.global_position.y - 1.0, 2.6))
		await shot("landing_%d" % k)
		await walk(Vector3(8.68, 0, 2.2))
		await walk(Vector3(8.68, 0, 5.0))
		await wait(30)
		if p.global_position.y < -3.0: break
		judge("on the floor, time %d" % (k + 1))
		await look_at(Vector3(9.5, 0.2, 3.6))
		await shot("floor_%d" % k)
		if k < 3: await wrong("time %d" % (k + 1))
	ok(landings == 3, "three times the stairs end where they began (%d)" % landings)
	ok(p.global_position.y < -3.0, "and then he is downstairs (y %.2f)" % p.global_position.y)
	# along the line to the book
	await look_at(Vector3(7.0, -2.6, 4.4))
	await shot("ground")
	for q in [Vector3(8.2, 0, 5.2), Vector3(6.98, 0, 4.95)]: await walk(q)
	await look_at(Vector3(6.92, -2.33, 4.24))
	await shot("book")
	ok(p.target.get("id", "") == "guestbook" and main.hud.prompt.text != "", "standing where the line ends, the book can be pressed ('%s')" % main.hud.prompt.text)
	var from := 0
	var all := 0
	var c: Vector3 = main.room.thing("guestbook").center if not main.room.thing("guestbook").is_empty() else Vector3.ZERO
	for x in [6.4, 6.7, 7.0, 7.3, 7.6]: for z in [4.8, 5.0, 5.2]:
		var eye := Vector3(x, -1.8, z)
		all += 1
		if p.pick(p.get_world_3d().direct_space_state, eye, (c - eye).normalized()).get("id", "") == "guestbook": from += 1
	ok(from == all, "and from everywhere in front of the hatch (%d of %d)" % [from, all])
	await click()
	ok(await until(func(): return st.pad != null, 25), "one click, and he writes")
	await wait(60)
	await shot("write")
	ok(await until(func(): return st.pad == null, 60), "the name gets written")
	ok(await until(func(): return st.scene != "night", 90), "the glass, and it is morning (%s)" % st.scene)
	print("RESULT thread: %d failed" % bad)
	quit(bad)

## Up the other flight: he has to be stopped at its foot, and see why.
func wrong(when: String) -> void:
	await walk(Vector3(8.68, 0, 4.9))
	await walk(Vector3(8.68, 0, 1.0), 0.3, 5.0)
	ok(p.global_position.y < 0.4, "%s: the stairs up are shut (y %.2f)" % [when, p.global_position.y])
	await look_at(Vector3(8.68, p.global_position.y + 1.2, p.global_position.z - 1.5))
	await shot("wrong_way")
	if p.global_position.y > 0.4:                                      # he follows it to its end
		await walk(Vector3(8.7, 0, -0.35))
		await walk(Vector3(10.37, 0, -0.35))
		await walk(Vector3(10.37, 0, 4.6))
		await look_at(Vector3(8.0, 3.6, 5.2))
		await shot("dead_end")
		var held: String = "%s %s" % [st.step, st._on.keys()]
		print("      at the end of the line: %s, waiting for %s, can press '%s'" % [p.global_position.snapped(Vector3.ONE * 0.01), held, p.target.get("id", "")])
		for q in [Vector3(10.37, 0, 0.0), Vector3(8.7, 0, -0.35), Vector3(8.68, 0, 5.0)]: await walk(q)
	else: await walk(Vector3(8.9, 0, 5.1))
