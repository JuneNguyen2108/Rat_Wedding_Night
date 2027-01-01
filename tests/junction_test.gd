extends SceneTree
## The junction for somebody in a hurry, on his own feet with real walking: no bag, wrong road both ways, no tea.   -- --profile=<own> --idle
## Run it at 60 AND at several hundred pictures a second (FPS=500 tools/test1.sh junction_test): June's laptop draws that many.
var bad := 0
var p: Node
var st: Node
var heard := {}
var leap := 0.0
var low := 9.0
var last := Vector3.INF
func ok(c: bool, m: String) -> void:
	if not c: bad += 1
	print(("PASS  " if c else "FAIL  ") + m)
func wait(n: int) -> void: for i in n: await physics_frame
## Walks towards that point as a player does (keys only) until he is there or something stops him.
func walk(x: float, z: float) -> bool:
	var still := 0
	var before: Vector3 = p.global_position
	for i in 2400:
		var d := Vector2(x - p.global_position.x, z - p.global_position.z)
		if d.length() < 0.35: break
		if not p.frozen: p.rotation.y = atan2(-d.x, -d.y)
		Input.action_press("fwd")
		await physics_frame
		still = still + 1 if p.global_position.distance_to(before) < 0.004 and not p.frozen else 0
		before = p.global_position
		if still > 60: break
	Input.action_release("fwd")
	await wait(30)
	return Vector2(x - p.global_position.x, z - p.global_position.z).length() < 0.6
func quiet() -> void:
	for i in 1500:
		if not st.speaking and not st.busy: return
		await physics_frame
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(10)
	st = main.story
	p = main.player
	main.play("c1_junction")
	await wait(30)
	physics_frame.connect(func():
		if st.speaking: heard[st._line] = true
		if st.scene != "c1_junction": last = Vector3.INF; return
		if last != Vector3.INF and p.seat == Vector3.INF: leap = maxf(leap, Vector2(p.global_position.x - last.x, p.global_position.z - last.z).length())
		last = p.global_position
		low = minf(low, p.global_position.y))
	await walk(-5.5, -4.0)
	await walk(-6.5, -10.0)
	ok(heard.has("CA_27") and p.global_position.z > -8.3, "without the bag the way is shut and he says so (z %.1f)" % p.global_position.z)
	await walk(-6.0, -3.0)
	await walk(-20.0, -2.6)
	ok(heard.has("CA_22") and p.global_position.x > -15.4, "wrong road west: he says so and stands (x %.1f)" % p.global_position.x)
	for i in 1500:
		if main.hud.open_tasks().has("CT_33"): break
		await physics_frame
	ok(main.hud.open_tasks().has("CT_33") and st.room.thing("j_driver").is_empty(), "the list says: take your bag; the driver has nothing left to press")
	await quiet()
	st.used("j_bag")
	for i in 1800:
		if st._on.has("j_seat"): break
		await physics_frame
	ok(st._on.has("j_seat"), "the bus is gone, the stool is free")
	heard.erase("CA_22")
	await walk(2.0, -2.6)
	await walk(24.0, -2.6)
	ok(heard.has("CA_22") and p.global_position.x < 19.5 and p.global_position.x > 18.0, "wrong road east (x %.1f)" % p.global_position.x)
	await quiet()
	await walk(-5.8, -4.0)
	await walk(-6.0, -9.0)
	await quiet()
	ok(heard.has("CA_09"), "no tea: she calls after him")
	await walk(-7.0, -12.0)
	await walk(-7.7, -17.5)
	for i in 1500:
		if st.scene == "c1_road": break
		await physics_frame
	ok(st.scene == "c1_road", "and he may go all the same")
	ok(leap < 0.12 and low > -0.3, "nobody ever moved him: longest step %.3f m, lowest %.2f m" % [leap, low])
	print("RESULT junction: %d failed" % bad)
	quit(bad)
