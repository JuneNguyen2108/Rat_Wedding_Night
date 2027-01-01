extends SceneTree
## The village lane for somebody who does what the letter forbids: looks back four times, then walks past his own gate into the dark. And the field: turns round at the village gate.   -- --profile=<own> --idle
var bad := 0
var main: Node
var p: Node
var st: Node
var heard := {}
func ok(c: bool, m: String) -> void:
	if not c: bad += 1
	print(("PASS  " if c else "FAIL  ") + m)
func wait(n: int) -> void: for i in n: await physics_frame
func hush(most := 900) -> void:
	for i in most:
		if not st.speaking and not st.busy: return
		await physics_frame
## Carries him along in steps a walking man could make, so that every line on the way has its moment.
func go(to: float, axis := "z", pace := 0.06) -> void:
	var x: float = p.global_position[axis]
	for i in 6000:
		if absf(x - to) < 0.05 or to > 47.0 and st.busy: return
		if not st.busy and not p.frozen:
			x = move_toward(x, to, pace)
			var v: Vector3 = p.global_position
			v[axis] = x
			if axis == "x": v = main.room.spot_at("b", main.room.on_way("b", Vector2(x, 0)).s) + Vector3.UP * 0.03
			p.carry(v - p.global_position)
		else: x = p.global_position[axis]
		await physics_frame
	ok(false, "could not go on to %s %.1f" % [axis, to])
func turn(yaw: float) -> void:
	p.rotation.y = yaw
	await wait(20)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(10)
	st = main.story
	p = main.player
	physics_frame.connect(func(): if st.speaking: heard[st._line] = true)
	main.play("c1_lane")
	await wait(60)
	var v: Node = main.room
	ok(v.name == "village" and p.torch.visible, "the lane is open and the torch burns")
	await go(-8.0)
	for i in 1200:
		if v.rule: break
		await physics_frame
	ok(v.rule and v.find("gate_bar").visible, "the band is behind him, the bar is down")
	await turn(PI)
	ok(v.looks == 1, "first look")
	await turn(0.0)
	await go(-12.0)
	await turn(PI)
	await hush()
	ok(v.looks == 2 and heard.has("CE_10") and v.gates.all(func(g): return g.open == 0.0), "second look: prints, and every gate is shut")
	await turn(0.0)
	await go(-17.0)
	await turn(PI)
	await wait(60)
	await hush()
	await wait(60)
	ok(v.looks == 3 and heard.has("CE_11") and not p.torch.visible, "third look: lights at the village gate, the torch is dead")
	await turn(0.0)
	await wait(5)
	ok(not v.glow.visible or v.glow_far, "they are gone when he turns away")
	await go(-22.0)
	await turn(PI)
	ok(v.looks == 4 and root.get_node("Snd").log.has("cough_kid"), "fourth look: a cough")
	await turn(0.0)
	await go(-50.0)
	await wait(300)
	await go(-93.0, "z", 0.12)
	await wait(30)
	await hush()
	ok(heard.has("CE_08") and not v.glow.visible, "the red light goes out")
	await go(-98.5)
	await wait(300)
	ok(heard.has("CE_09") and absf(wrapf(p.rotation.y - PI, -PI, PI)) < 0.5, "he turns round by himself")
	await go(-34.0, "z", 0.12)
	await turn(PI / 2)
	ok(not st.busy and not p.frozen and not v.thing("gate_home").is_empty(), "he can go home after all")
	st.used("gate_home")
	for i in 1500:
		if st.scene == "c1_home": break
		await physics_frame
	ok(st.scene == "c1_home", "home")
	# the bridge: "Không về"
	heard.clear()
	main.play("c1_bridge")
	await wait(60)
	for q in [24.0, 13.0, 2.0]:
		await go(q, "x")
		await wait(240)
		await hush()
	await go(-6.0, "x")
	await wait(200)
	await hush()
	for k in 2:
		await go(48.0, "x", 0.14)
		await wait(90)
		await hush(2400)
		ok(absf(p.global_position.x) < 3.0 and heard.has("CD_10") and heard.has("CD_12"), "he left, and he is on the bridge again (%d)" % (k + 1))
	await go(-22.4, "x")
	for i in 1200:
		if st.scene == "c1_lane": break
		await physics_frame
	ok(st.scene == "c1_lane" and int(root.get_node("Save").story.answers.turned_back) == 2, "and then he goes in")
	print("RESULT lane: %d failed" % bad)
	quit(bad)
