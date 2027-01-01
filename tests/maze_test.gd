extends SceneTree
## The maze for somebody who does it wrong: stands still (caught, dragged, from the first stroke), goes astray (the chalk waits), takes a wrong black cloth; then he writes all 18 strokes.
## shots=folder: with pictures.
var bad := 0
var main: Node
var p: Node
var st: Node
var m: Node
var heard := {}
var pics := ""
var n_ := 0
func ok(c: bool, t: String) -> void:
	if not c: bad += 1
	print(("PASS  " if c else "FAIL  ") + t + "   [%.1f s, frame %d]" % [Time.get_ticks_msec() / 1000.0, Engine.get_physics_frames()])
func wait(n: int) -> void: for i in n: await physics_frame
func snap(k: String) -> void:
	if pics == "": return
	await process_frame
	await process_frame
	n_ += 1
	root.get_texture().get_image().save_png("%s/maze_%02d_%s.png" % [pics, n_, k])
func key(a: String, on: bool) -> void:
	if on: Input.action_press(a)
	else: Input.action_release(a)
var easy := false                       ## nobody comes nearer: for what has nothing to do with them
func run_to(q: Vector3, most := 600) -> bool:
	for i in most:
		var d := Vector2(q.x - p.global_position.x, q.z - p.global_position.z)
		if d.length() < 0.35 or not is_instance_valid(m): return true
		if not p.frozen: p.rotation.y = atan2(-d.x, -d.y)
		key("fwd", true)
		key("run", true)
		if easy: m.behind = m.gap
		await physics_frame
		if st.hunt.dying or not m.running and p.frozen: break
	return false
func halt() -> void:
	key("fwd", false)
	key("run", false)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("shots="): pics = a.trim_prefix("shots=")
	root.unfocusable = true                                     # the keys of whoever works at this computer are not for us
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(10)
	st = main.story
	p = main.player
	physics_frame.connect(func(): if st.speaking: heard[st._line] = true)
	# the plan is the writing on the board
	var S: Array = (load("res://scripts/stroke_pad.gd") as Script).get_script_constant_map().S
	main.play("c2_maze")
	await wait(20)
	m = main.room
	var same: bool = m.strokes.size() == S.size()
	for k in S.size(): for i in S[k].size():
		var w := Vector3((S[k][i][0] - 128) * 0.30, 0, (S[k][i][1] - 52) * 0.30)
		if m.strokes[k].pts[i].distance_to(w) > 0.01: same = false
	ok(same, "the right way is the 18 strokes of the blackboard, point for point")
	for i in 1500:
		if m.running: break
		await physics_frame
	await wait(20)
	await snap("start")
	ok(m.running and m.slate.size.y > 100.0 and m.slate.modulate.a > 0.5, "they are after him, and the slate is there")
	# 1. he runs a little, looks back, and stands
	await run_to(m.spot(0, 3.0))
	await run_to(m.spot(1, 3.0))
	await run_to(m.spot(1, 6.0))
	halt()
	p.rotation.y = m.yaw_of(1, 4.0) + PI
	await wait(70)
	await snap("behind")
	for i in 900:
		if st.hunt.dying: break
		await physics_frame
	await snap("near")
	ok(st.hunt.dying, "who stands still is caught")
	for i in 9:
		await wait(24)
		await snap("drag")
	for i in 900:
		if not st.hunt.dying and m.running and not p.frozen: break
		await physics_frame
	await wait(5)
	ok(m.now == 0 and m.far < 1.0 and p.global_position.distance_to(m.spot(0, 0.3)) < 0.6 and p.cam.is_current(), "and begins with the first stroke")
	m.behind = m.gap
	# 2. astray: the chalk waits where he left it
	easy = true
	await run_to(m.spot(0, 3.0))
	m.behind = m.gap
	await run_to(m.spot(1, 2.0))
	var was: float = m.far
	var side: Array = []
	for e in m.data.edges:
		if e[4]: continue
		for q in [[e[0], e[1], e[2], e[3]], [e[2], e[3], e[0], e[1]]]:
			if m.beside(1, Vector3(q[0], 0, q[1])).d < 0.3 and m.beside(1, Vector3(q[2], 0, q[3])).d > 2.0: side = q
	ok(not side.is_empty(), "there is a false way off the second stroke")
	var b: Dictionary = m.beside(1, Vector3(side[0], 0, side[1]))
	m.behind = m.gap
	await run_to(m.spot(1, b.s))
	m.behind = m.gap
	await run_to(Vector3(side[2], 0, side[3]))
	print("    side %s, he is at %s, dying %s, running %s, lost %.1f" % [side, p.global_position, st.hunt.dying, m.running, m.lost])
	await wait(30)
	was = m.far
	await snap("astray")
	for i in 420:
		if st.hunt.dying or m.lost > 2.2: break
		m.behind = m.gap                                        # this is about the chalk, not about who comes
		await physics_frame
	ok(m.lost > 1.0 and absf(m.far - was) < 0.2, "beside the way the chalk does not go on (%.1f s)" % m.lost)
	m.behind = m.gap
	await run_to(Vector3(side[0], 0, side[1]))
	await wait(3)
	ok(m.lost == 0.0 or m.far >= was, "and it goes on where he left it")
	# 3. a wrong black cloth
	halt()
	m.behind = m.gap
	var k := -1
	for i in range(3, 18): if k < 0 and m.strokes[i].dead and not m.joined(i): k = i
	p.put(m.strokes[k].pts[-1] + Vector3(0, 0.05, 0), 0.0)
	await wait(60)
	if m.now != 1: print("    he is at stroke %d, %s, frozen %s, cloth %d at %s, shut %.1f running %s" % [m.now, p.global_position, p.frozen, k, m.strokes[k].pts[-1], m._shut, m.running])
	ok(m.now == 1 and p.global_position.distance_to(m.spot(1, 0.3)) < 1.2, "a wrong black cloth leads back to the beginning of his own stroke")
	# 4. and now all of it
	easy = false
	m.turn_to(0)
	p.put(m.spot(0, 0.3) + Vector3.UP * 0.05, m.yaw_of(0, 0.0))
	m.begin_again()
	var t0 := Engine.get_physics_frames()
	while st.scene == "c2_maze" and not st.filming:
		if Engine.get_physics_frames() - t0 > 60 * 200: break
		if p.frozen or not m.running:
			halt()
			await physics_frame
			continue
		var r: Array = m.rest()
		if r.is_empty(): r = [m.strokes[m.now].pts[-1]]
		var d := Vector2(r[0].x - p.global_position.x, r[0].z - p.global_position.z)
		p.rotation.y = atan2(-d.x, -d.y)
		key("fwd", true)
		key("run", true)
		await physics_frame
		if (Engine.get_physics_frames() - t0) % 240 == 0: await snap("run%d" % m.now)
	halt()
	print("end ", m.now, " ", m.far, " ", p.global_position, st.scene, Engine.get_physics_frames() - t0)
	ok(m._line.visible_instance_count >= m._count[18] - 2, "all 18 strokes are written")
	for i in 6:
		await wait(75)
		await snap("above")
	for i in 900:
		if st.scene != "c2_maze": break
		await physics_frame
	ok(st.scene == "c2_held", "and he wakes")
	ok(heard.has("DM_01") and heard.has("DM_03") and heard.has("DM_04"), "what had to be said was said")
	print("RESULT maze: %d failed" % bad)
	quit(bad)
