extends SceneTree
## The village lane for somebody who does what the letter forbids: looks back again and again (each time he stands at the village gate, and the houses have changed sides), tries the wrong fourth gate, then walks past his own into the dark. And the field: turns round at the village gate.   -- --profile=<own> --idle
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
## What he would walk against on one side, every metre of the lane.
func walls(side: float) -> Array:
	var out := []
	var space: PhysicsDirectSpaceState3D = main.room.get_world_3d().direct_space_state
	for i in 44:
		var a := Vector3(0, 1.0, -1.0 - i)
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(a, a + Vector3(side * 4.0, 0, 0), 1, [p.get_rid()]))
		out.append(snappedf(absf(h.position.x), 0.05) if h else 9.0)
	return out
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
	var left := walls(-1.0)
	var right := walls(1.0)
	ok(left != right, "the two sides are not alike")
	var snd: Node = root.get_node("Snd")
	# he walks on bravely past everything that wants him to turn round
	await go(-12.5)
	await wait(200)
	await hush()
	ok(snd.log.has("run_up") and v.looks == 0, "bare feet come running up behind him")
	await go(-16.0)
	await wait(200)
	await hush()
	ok(heard.has("CE_14"), "somebody calls his name")
	await turn(PI)
	await wait(30)
	ok(v.looks == 1 and p.global_position.z > -3.0 and v.hand < 0.0, "he looks back: he is at the village gate again (%.1f)" % p.global_position.z)
	ok(absf(wrapf(p.rotation.y, -PI, PI)) < 0.3, "and what he sees is the lane before him, not behind him")
	ok(walls(-1.0) == right and walls(1.0) == left, "the two rows of houses have changed places, walls and all")
	ok(v.thing("gate_home").center.x > 0.0, "his own gate is on the right now")
	p.rotation.y = 0.0
	await wait(90)
	await hush()
	ok(heard.has("CE_10") and v.rule and st.hint == "h_loop", "he says where he is; the hint does not give it away yet")
	# the fourth on the left does not open
	await go(-35.4, "z", 0.05)
	await wait(60)
	await hush()
	for g in v.gates: if g.side == 1 and is_equal_approx(g.z, -35.6): st.used("x_g%d" % v.gates.find(g))
	await wait(30)
	await hush()
	ok(heard.has("CE_12") and st.hint == "h_swap_r", "the fourth gate on the left is not his; now the hint says it plainly")
	var looks_: int = v.looks                                             # his own gate is behind him now: to turn to it is no looking back
	await turn(PI * 0.8)
	await go(-32.4, "z", 0.05)
	await wait(20)
	ok(v.looks == looks_ and v.hand < 0.0, "he may go back to his own gate from there")
	p.rotation.y = 0.0
	await wait(10)
	await go(-22.0, "z", 0.2)
	for k in 3:
		p.rotation.y = 0.0
		await turn(PI)
		ok(v.looks == 2 + k and p.global_position.z > -3.0 and v.hand == (1.0 if k % 2 == 0 else -1.0), "look %d: again" % (2 + k))
		p.rotation.y = 0.0
		await wait(90)
		await hush()
		for z in [-9.5, -16.0, -18.5, -24.0, -30.0]:
			await go(z)
			await wait(150)
			await hush()
	ok(heard.has("CE_11") and heard.has("CE_13") and heard.has("CE_15") and heard.has("CE_16"), "every voice has been heard once")
	ok(walls(-1.0) == (left if v.hand > 0.0 else right), "the houses are where they have to be after four looks")
	p.rotation.y = 0.0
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
