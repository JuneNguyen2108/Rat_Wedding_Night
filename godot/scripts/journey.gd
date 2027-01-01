class_name Journey extends Chapter1
## Chapter 1 before the house: the landslide and the field, the cotton tree, the bridge and the gate.
const WAY := ["c1_junction", "c1_road", "c1_tree", "c1_bridge", "c1_lane"]
func order() -> Array: return ORDER + WAY + CH1

# ---------- helpers ----------
func _field(k: Array, s: float, from: float, to: float, hour: float) -> Field:
	var f: Field = room if room is Field else main.open("field")
	for e in f.things.duplicate(): if e.has("id"): f.cool(e.id)
	f.open_ways = k
	f.from_s = from
	f.to_s = to
	f.hour = hour
	f.set_meta("ways", f.get_meta("ways", 0) + 1)
	p.put(f.spot_at(k[0], s), f.yaw_at(k[0], s))
	has_phone = true
	Snd.room(0.03, 0.8)
	return f
## Something beside the road: he must stand near this place of the way and look towards it.
func beside(id: String, target: Vector3, k: String, s: float, verb := "look", size := 0.7) -> Dictionary:
	var f: Field = room
	var eye := f.spot_at(k, s) + Vector3.UP * 1.45
	var c := eye + (target - eye).limit_length(1.35)
	return spot(id, AABB(c - Vector3.ONE * size * 0.5, Vector3.ONE * size), verb, 2.05)
## Walk on until he has come so far along the way.
func come(k: String, s: float, tip_ := "h_road") -> void:
	var f: Field = room
	step = "reach"
	hint = tip_
	goal = f.spot_at(k, s)
	while f.along(k) < s - 0.6: await tick
	step = ""
	hint = ""
## Words that come to him while he walks; they wait until nobody speaks.
func passing(k: String, list: Array) -> void:
	var me := scene
	var f: Field = room
	for q in list:
		while scene == me and is_instance_valid(f) and (f.along(k) < q[0] or busy or speaking or held != null): await tick
		if scene != me or not is_instance_valid(f): return
		await q[1].call()
func ring(at: Vector3) -> void: Snd.sfx("wind_bell" if Snd.has("wind_bell") else "tea_glass", at, -9, 0.7)

# ---------- A. the junction ----------
func _c1_junction() -> void:
	hud.fade(1, 0)
	var j: Junction = main.open("junction")
	has_phone = true
	phone.lcd.clock = "15:50"
	phone.lcd.battery = 1
	hud.place_card("c_junction")
	hud.fade(0, 2.2)
	hud.task(["CT_01"])
	extra("x_log", ["window_pane"], ["CA_24"], 1.6)
	extra("x_post", ["post_box"], ["CA_25"], 1.5)
	extra("x_flu", ["p_flu"], ["CA_26"], 1.6)
	for q in ["window_pane", "p_flu"]: j.front(q, Vector3(0, 0, 1))
	spot("x_sign", ["arm_bohong"], "read", 2.4)
	var read := [false]
	on("x_sign", func():
		off("x_sign")
		read[0] = true
		await say("CA_23"))
	_wrong_road(j)
	_stall(j)
	# not without his bag: the way is shut until he has it, and he says why
	var shut := j.wall(AABB(Vector3(-16.0, 0, -8.2), Vector3(13.0, 3.0, 0.4)))
	var rest := 0.0
	while not j.has_meta("bag"):
		rest -= await tick
		if p.global_position.z > -7.2 or p.global_position.x > -3.0 or busy or speaking or rest > 0.0: continue
		rest = 9.0
		await say("CA_27")
	shut.queue_free()
	# whenever he likes he may take the dirt road
	await until(func(): return p.global_position.z < -7.5 and p.global_position.x < -3.8 and not busy)
	if hud.open_tasks().any(func(t): return t in ["CT_02", "CT_01", "CT_03"]) and not j.has_meta("tea"):
		j.set_meta("called", true)
		await say("CA_09", j.people.luot)
		await until(func(): return (p.global_position.z < -11.0 or j.has_meta("tea")) and p.global_position.z < -7.5 and p.global_position.x < -3.8 and not busy)
	j.drumming = false                                              # the boy stops when he is past the sign
	if not read[0]:
		off("x_sign")
		await say("CA_23")
	await until(func(): return p.global_position.z < -11.0 and p.global_position.x < -3.8)
	Snd.sfx("door_metal", Vector3(6, 1.5, -7), 2)                      # she shuts the stall, long before dark
	await until(func(): return p.global_position.z < -16.0)
	step = ""
	hint = ""
	hud.done("CT_04")
	await hud.fade(1, 1.4)

func _stall(j: Junction) -> void:
	var driver: Person = j.people.driver
	var luot: Person = j.people.luot
	var chien: Person = j.people.chien
	for q in [driver, luot, chien]: q.watch = p
	j.hot_person("j_driver", driver, n("j_driver"), "ask")
	var asked := [false]
	on("j_driver", func():
		if asked[0]: return
		asked[0] = true
		p.look_to(driver.global_position + Vector3.UP * 1.5, 0.6)
		await say("CA_01")
		await say("CA_02", driver)
		await say("CA_03")
		driver.watch = null
		await wait(1.3)
		await say("CA_04", driver)
		driver.watch = p)
	spot("j_bag", ["own_bag"], "take", 1.6)
	var took := [false]
	on("j_bag", func(): took[0] = true)
	var t := 0.0
	while not asked[0] and not took[0] and t < 12.0: t += await tick
	if not asked[0]:
		asked[0] = true
		await until(func(): return not speaking)
		await say("CA_04", driver)
	await until(func(): return not speaking and not busy)
	hud.done("CT_01")
	off("j_driver")                                                   # he has said all he has to say
	j.cool("j_driver")
	if not took[0]:
		hud.add_task("CT_33")
		await use("j_bag")
		hud.done("CT_33")
	off("j_bag")
	j.cool("j_bag")
	j.vis("own_bag", false)
	j.set_meta("bag", true)
	Snd.sfx("bag")
	await driver.go([Vector3(-1.25, 0, -2.95)], 1.3)
	driver.visible = false
	Snd.sfx("bus_door", Vector3(-1.1, 1.2, -2.4))
	await wait(0.9)
	Snd.beds({}, 6.0)
	await j.drive_off()
	await wait(3.0)                                                   # nothing at all
	Snd.sfx("tea_glass", j.at("table_glass"), 4)
	hud.hear("CS_02", 3.0)
	await wait(1.2)
	j.drumming = true
	Snd.beds({"junction": 0.7}, 5.0)
	hud.add_task("CT_02")
	spot("j_seat", Place.box(6.0, 0.02, -6.62, 0.42, 0.42, 0.42), "sit", 1.6)
	await use("j_seat")
	j.set_meta("tea", true)
	j.cool("j_seat")
	p.sit(Vector3(6.0, 0.36, -6.60), 0.0, false, PI, -0.18)
	Snd.sfx("chair", Vector3.INF, -8)
	await wait(0.6)
	await say("CA_05", luot)
	await say("CA_06")
	luot.set_pose("tea")
	Snd.sfx("tea_pour", j.at("table_glass"), 2)
	luot.watch = null
	await wait(1.6)
	await say("CA_07", luot)
	Snd.sfx("tea_pour", j.at("table_glass"), 0)
	create_tween().tween_property(j.find("tea_pool"), "scale", Vector3(1, 1, 1), 3.4)
	p.look_to(j.at("table_glass"), 0.8)
	await wait(1.7)
	await say("CA_08")
	luot.set_pose("sit")
	luot.watch = p
	await wait(0.5)
	for i in 2:
		j.vis("table_glass", false)
		Snd.sfx("sip")
		p.nod(-0.08)
		await wait(1.5)
	j.vis("table_glass", true)
	Snd.sfx("put_down", j.at("table_glass"), -6)
	hud.done("CT_02")
	await wait(1.0)
	# one bar of signal, one message
	Snd.sfx("phone_message")
	await wait(0.7)
	phone.lcd.bars = 1
	phone.lcd.mode = "text"
	phone.lcd.page = 0
	phone.lcd.body = "HAI:\n" + Lang.line("CA_10")
	phone.raise(true)
	await say("CA_10")
	await wait(0.8)
	await say("CA_11")
	phone.raise(false)
	phone.lcd.mode = "idle"
	await wait(0.6)
	busy = true
	phone.lcd.title = "NHA VAN HOA" if Lang.code == "vi" else "COMMUNE"
	phone.lcd.mode = "call"
	phone.lcd.t = 0
	phone.raise(true)
	await wait(0.5)
	Snd.sfx("phone_dial")
	await wait(1.4)
	var ringing := [true]
	var bell := func():
		while ringing[0] and scene == "c1_junction" and is_instance_valid(j):
			Snd.sfx("phone_low", Vector3.INF, -6)
			await wait(0.35)
			if ringing[0]: Snd.sfx("hall_phone", j.at("hall_phone"), 3)
			await wait(2.6)
	bell.call()
	await wait(3.4)
	hud.hear("CS_01", 4.0)
	await wait(1.2)
	p.look_to(j.at("hall_phone"), 1.4)
	await wait(1.6)
	await say("CA_12", luot)
	await say("CA_13")
	await say("CA_14", luot)
	Snd.sfx("phone_cut")
	ringing[0] = false                                                # and behind the locked door it stops as well
	phone.lcd.mode = "idle"
	await wait(1.4)
	phone.raise(false)
	await say("CA_15")
	busy = false
	p.look_to(chien.global_position + Vector3.UP * 0.9, 1.0)
	await wait(1.0)
	var a := await choose(["CA_16", "CA_17"])
	await say(a)
	j.drumming = false
	await wait(0.6)
	await say("CA_18" if a == "CA_16" else "CA_19", chien)
	Save.story.answers["chien"] = a
	j.drumming = true
	await lines(["CA_20", "CA_21"], {"Mrs Lượt": luot})
	p.stand(Vector3(5.0, 0.05, -5.5))
	p.frozen = false
	hud.add_task("CT_04")
	hint = "h_bohong"
	step = "reach"
	goal = Vector3(-7.7, 0.05, -16.6)
## The district road is not his. He says so himself; nobody moves him, the road just ends there (walls in junction.gd).
func _wrong_road(j: Junction) -> void:
	var rest := 0.0
	while scene == "c1_junction" and is_instance_valid(j):
		rest -= await tick
		var x := p.global_position.x
		if (x < 18.6 and x > -14.1) or busy or speaking or rest > 0.0: continue
		rest = 9.0
		await say("CA_22")

# ---------- B. the road in ----------
func _c1_road() -> void:
	hud.fade(1, 0)
	var f := _field(["a"], 3.0, 1.0, 21.2, 0.0)
	Mood.night = 0.05
	Snd.beds({"field_far": 0.5}, 1.0)
	Snd.air({"dusk_field": 0.9}, {"crows": 26.0, "tu_hu": 30.0}, 1.0)
	hud.place_card("c_road")
	hud.fade(0, 1.6)
	hud.task(["CT_05"])
	beside("x_board", f.at("b_dich"), "a", 15.6, "read")
	on("x_board", func():
		off("x_board")
		p.zoom(40, 0.6)
		await say("CB_01")
		p.zoom(62, 0.5))
	extra("x_tyre", Place.box(f.at("tyre_end").x, f.at("tyre_end").y - 0.1, f.at("tyre_end").z, 1.4, 0.5, 1.2), ["CB_03"], 1.8)
	passing("a", [[13.0, func(): await say("CB_02")]])
	var mouth := f.spot_at("a", 23.4)
	spot("slide", AABB(mouth + Vector3(-1.0, 0.0, -1.0), Vector3(2.0, 1.7, 2.0)), "push", 2.05)
	await use("slide")
	busy = true
	f.cool("slide")
	p.look_to(mouth + Vector3.UP * 0.35, 0.6)
	Snd.sfx("bag")
	await wait(0.7)
	Snd.sfx("bag", mouth)
	# after it, on hands and knees
	p.frozen = true
	p.still = true
	p.set_physics_process(false)
	var from := p.global_position
	var mid := f.spot_at("a", 26.0)
	var out := f.spot_at("a", 31.5)
	p.look_to(mid + Vector3.UP * 0.6, 0.8)
	quick(0.0, 1.0, 1.1, func(v: float): p.global_position = from.lerp(f.spot_at("a", 22.2) + Vector3.DOWN * 0.95, v))
	await wait(0.6)
	hud.fade(1, 0.6)
	for q in ["earth", "cloth", "earth"]:
		Snd.sfx(q, Vector3.INF, -3)
		p.shake(0.25)
		await wait(0.65)
	for q in ["x_board", "x_tyre"]:
		off(q)
	f.to_s = INF
	f.from_s = 30.6
	f.set_meta("ways", f.get_meta("ways", 0) + 1)
	p.set_physics_process(true)
	p.put(out, f.yaw_at("a", 31.5))
	p.still = false
	p.frozen = false
	hud.done("CT_05")
	hud.fade(0, 1.0)
	busy = false
	hud.add_task("CT_06")
	# the valley
	await come("a", 50.0)
	await say("CB_04")
	await come("a", 61.0)
	busy = true
	f.to_s = 66.0
	p.frozen = true
	p.look_to(f.at("crow_1"), 1.2)
	p.zoom(22, 1.8)
	await say("CB_05")
	f.gust()
	Snd.sfx("cloth_wind", Vector3.INF, -8)
	await wait(0.5)
	await say("CB_06")
	p.zoom(62, 0.8)
	hud.done("CT_06")
	await hud.fade(1, 0.9)
	# down on the bank
	f = _field(["b"], 24.0, 20.0, 157.0, 0.22)
	p.frozen = false
	busy = false
	Snd.beds({"field_far": 0.3}, 1.5)
	Snd.air({"dusk_field": 0.9}, {"crows": 30.0, "tu_hu": 34.0}, 1.5)
	hud.task(["CT_07"])
	hud.fade(0, 1.2)
	spot("x_sickle", ["sickle"], "look", 2.0)
	on("x_sickle", func():
		off("x_sickle")
		await say("CB_07"))
	var down := [false]
	for q in ["sheaf", "non", "flask", "sandal"]:
		spot("x_" + q, [q], "look", 2.0)
		on("x_" + q, func():
			off("x_" + q)
			if down[0]: return
			down[0] = true
			await say("CB_08"))
	beside("x_crow", f.at("cloth_1"), "b", 75.2)
	on("x_crow", func():
		off("x_crow")
		p.zoom(38, 0.6)
		p.look_to(f.at("cloth_1") + Vector3.DOWN * 0.4, 0.5)
		await say("CB_09")
		p.zoom(62, 0.5)
		beside("x_marks", f.at("post_marks") + Vector3(1.2, 0, 0), "b", 76.4, "count")
		on("x_marks", func():
			off("x_marks")
			p.frozen = true
			p.zoom(22, 0.8)
			p.look_to(f.at("post_marks"), 0.6)
			await wait(2.2)
			await say("CB_10")
			p.zoom(62, 0.6)
			p.frozen = false))
	var wet := [false]
	f.waded.connect(func():
		if wet[0] or busy or speaking or scene != "c1_road": return
		wet[0] = true
		say("CB_13"))
	passing("b", [[52.0, func(): await say("CB_15")], [92.0, func():
		f.gust()
		f.creeping = true]])                                     # from here on they are nearer whenever he looks round
	await come("b", 137.0)
	f.creeping = false
	hud.done("CT_07")
	hud.add_task("CT_08")
	Snd.beds({"field_far": 0.22, "stream": 0.25}, 2.0)
	var s := 150.0
	var edge := f.spot_at("b", s)
	var water := Vector3(edge.x - 1.45, -2.0, edge.z)
	spot("ditch", AABB(water + Vector3(-0.5, -0.1, -7.0), Vector3(1.1, 1.0, 12.0)), "wash", 2.05)
	var washed := [false]                                             # he may, he need not
	on("ditch", func(): washed[0] = true)
	step = "ditch"
	while not washed[0] and f.along("b") < 155.8: await tick
	step = ""
	off("ditch")
	if not washed[0]:
		f.cool("ditch")
		await say("CB_12")
		hud.done("CT_08")
		await hud.fade(1, 0.9)
		return
	busy = true
	f.cool("ditch")
	p.frozen = true
	water.z = p.global_position.z
	p.look_to(water, 0.8)
	Snd.sfx("splash", water, -8)
	await wait(0.6)
	p.zoom(46, 0.8)
	var thread := _ink_in(water + Vector3(0.1, 0.03, 0.0))
	for i in 3:
		Snd.sfx("splash", water, -10)
		p.nod(0.05)
		await wait(0.7)
	var it := [thread]                                                # in a list: the thread may be gone before the five seconds are over
	quick(0.0, 1.0, 5.0, func(v: float): if is_instance_valid(it[0]): _swim(it[0], v))
	await wait(1.0)
	await say("CB_11")
	await wait(1.6)
	await say("CB_12")
	p.zoom(62, 0.7)
	thread.queue_free()
	p.frozen = false
	hud.done("CT_08")
	busy = false
	await wait(0.8)
	await hud.fade(1, 0.9)
## The red runs out of his finger in one thin thread and waves like a fin.
func _ink_in(at: Vector3) -> Node3D:
	var n_ := Node3D.new()
	room.add_child(n_)
	n_.position = at
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.72, 0.05, 0.04)
	for i in 22:
		var q := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.012 + 0.010 * sin(i * 0.5), 0.004, 0.034)
		q.mesh = b
		q.material_override = m
		q.visible = false
		n_.add_child(q)
	return n_
func _swim(n_: Node3D, v: float) -> void:
	if not is_instance_valid(n_): return
	for i in n_.get_child_count():
		var q: MeshInstance3D = n_.get_child(i)
		var u := i / 22.0
		q.visible = u < v * 1.6 and u > (v - 0.55) * 2.2
		q.position = Vector3(0.05 * sin(u * 9.0 - v * 22.0) * (0.3 + u) + 0.10 * u, 0.0, -0.75 * u - 0.25 * v)
		q.rotation.y = 0.5 * cos(u * 9.0 - v * 22.0)

# ---------- C. the cotton tree ----------
func _c1_tree() -> void:
	hud.fade(1, 0)
	var f := _field(["b", "s"], 153.0, 146.0, 188.0, 0.80)
	Snd.beds({"field_far": 0.10, "stream": 0.16}, 1.0)
	Snd.air({"dusk_field": 0.6, "night_insects": 0.35}, {"tu_hu": 26.0, "far_dog": 40.0}, 1.0)
	hud.place_card("c_tree")
	hud.fade(0, 1.6)
	hud.task(["CT_09"])
	glide(f, "hour", 1.0, 20.0)
	var tree := f.at("nghenh")
	await come("b", 162.0)
	var trunk := Vector3(66.0, tree.y, -9.0)
	var hawked := [false]
	var hawk := func():
		if hawked[0]: return
		hawked[0] = true
		p.look_to(trunk + Vector3.UP * 5.0, 1.6)
		Snd.sfx("cough", Vector3.INF, -8, 1.05)
		await wait(1.3)
		Snd.sfx("cough", Vector3(-30, 8, 60), 2, 0.86)                 # a beat late, a little lower
		hud.hear("CS_03", 3.5)
		await wait(1.0)
		await say("CC_01")
	spot("nghenh", AABB(tree + Vector3(-0.35, -0.35, -0.55), Vector3(0.7, 0.7, 0.6)), "take", 2.05)
	beside("x_grass", f.at("strange_grass"), "b", 173.0)
	on("x_grass", func():
		off("x_grass")
		await say("CB_14"))
	hud.done("CT_09")
	var got := [false]
	on("nghenh", func():
		off("nghenh")
		got[0] = true)
	var t := 0.0
	while not got[0]:
		t += await tick
		if t > 14.0:
			t = 0.0
			Snd.sfx("paper_small", tree, 2)
		if not hawked[0] and not busy and not speaking and f.along("b") > 166.0:
			busy = true
			await hawk.call()
			busy = false
	busy = true
	p.frozen = true
	p.look_to(tree, 0.5)
	p.zoom(34, 0.9)
	await wait(0.9)
	await say("CC_02")
	Snd.sfx("paper_tear", tree, -14)
	f.find("nghenh").visible = false
	await _memory()
	p.zoom(62, 0.0)
	hud.fade(0, 1.2)
	glide(f, "hour", 1.45, 12.0)
	Snd.beds({"stream": 0.10}, 2.0)
	Snd.air({"night_insects": 0.7, "dusk_field": 0.15, "night_wind": 0.2}, {"far_dog": 26.0, "owl": 40.0}, 3.0)
	Eyes.open(f, p).add(f.at("strange_grass") + Vector3(0.2, 0.42, 0.0), 2.6, 0.5)      # the first of them, and only for as long as he does not look
	await say("CC_07")
	p.frozen = false
	busy = false
	hud.add_task("CT_10")
	f.to_s = INF
	f.set_meta("ways", f.get_meta("ways", 0) + 1)
	await come("b", 193.0, "h_gate")
## Two strokes on bare earth, twelve years ago.
func _memory() -> void:
	await hud.fade(1, 0.7, Color(0.93, 0.80, 0.55))
	var e := EarthPage.new()
	hud.add_child(e)
	hud.move_child(e, 0)
	for q in [e._sheet, e._edge]: main.cover(q)
	p.still = true
	Snd.beds({"cicadas": 0.35}, 0.6)
	hud.hear("CS_04", 4.0)
	hud.fade(0, 1.0, Color(0.93, 0.80, 0.55))
	await wait(1.0)
	await say("CC_03")
	pad = e.pad
	pad.begin()
	hud.need("w_nhan")
	step = "write"
	var last := -1.0
	var idle := 0.0
	var told := false
	var scratch: Node = null
	while pad.on:
		var dt: float = await tick
		idle = 0.0 if pad.way() != last else idle + dt
		last = pad.way()
		if idle < 0.1 and (scratch == null or not is_instance_valid(scratch) or not scratch.playing): scratch = Snd.sfx("earth", Vector3.INF, -12, 1.5)
		if idle > 12.0 or told:                                  # the old hand finishes it for him
			told = true
			hud.met()
			pad.by_itself(dt * 60.0)
			last = pad.way() - 1.0
	step = ""
	pad = null
	hud.met()
	await wait(0.5)
	await lines(["CC_04", "CC_05"])
	await wait(1.1)
	await say("CC_06")
	await hud.fade(1, 0.8)
	e.queue_free()
	p.still = false
func _shrine(f: Field) -> void:
	extra("x_shrine", ["shrine_base"], ["CC_08"], 2.05)
	extra("x_tuc", ["b_tuc"], ["CC_09"], 2.05)
	extra("x_slots", ["burnt_name"], ["CC_10"], 2.05)
	extra("x_saucer", ["saucer"], ["CC_11"], 2.05)
	for q in ["x_slots", "x_saucer"]: f.thing(q).body.position.y += 0.02

# ---------- D. the bridge, the gate ----------
func _c1_bridge() -> void:
	var fresh := not room is Field
	if fresh: hud.fade(1, 0)
	var f: Field
	if fresh: f = _field(["b", "s"], 196.0, 150.0, INF, 1.5)
	else:
		f = room
		for e in f.things.duplicate(): if e.has("id"): f.cool(e.id)
		f.open_ways = ["b", "s"]
		f.from_s = 150.0
		f.to_s = INF
		f.set_meta("ways", f.get_meta("ways", 0) + 1)
	has_phone = true
	_shrine(f)
	hud.place_card("c_bridge")
	if fresh: hud.fade(0, 1.4)
	hud.task(["CT_10"])
	Snd.beds({"stream": 0.45}, 3.0)
	Snd.air({"night_insects": 0.8, "night_frogs": 0.9, "night_wind": 0.3}, {"far_dog": 22.0, "owl": 35.0}, 3.0)
	_hedge_eyes(f)
	var start_hour := maxf(f.hour, 1.45)
	var dusk := func():                                        # it gets dark with every step, and never lighter again
		while scene == "c1_bridge" and is_instance_valid(f):
			f.hour = maxf(f.hour, remap(clampf(p.global_position.x, -4.6, 34.0), 34.0, -4.6, start_hour, 3.0))
			await tick
	dusk.call()
	beside("x_beam", f.at("gate_beam"), "b", 262.0)
	on("x_beam", func():
		off("x_beam")
		p.zoom(40, 0.5)
		await say("CD_06")
		p.zoom(62, 0.5))
	await _to_x(f, 24.0)
	await say("CD_01")
	await _to_x(f, 13.0)
	Snd.sfx("phone_key")
	p.torch.visible = true
	p.torch.spot_range = 13.0
	p.torch.spot_angle = 30.0
	p.torch.light_energy = 3.0
	await _to_x(f, 3.0)
	# far off, ahead. Every frog has stopped
	Snd.hold_breath(0.0, 0.25)
	await wait(1.6)
	var band: Array = []
	var far_ := Vector3(-62, 3, 0)
	for q in [["wedding_horn", 0.0], ["wedding_drum", 1.0], ["wedding_gong", 1.4]]:
		await wait(q[1])
		var a := Snd.src(q[0], f, far_, 4, 9.0)
		a.max_distance = 260
		band.append(a)
		if band.size() == 1:
			hud.hear("CS_05", 4.0)
			await say("CD_02")
	Snd.sing(9.0, 0.5)
	await wait(2.0)
	await say("CD_03")
	Snd.sfx("laugh", Vector3.INF, -12)
	hud.done("CT_10")
	hud.add_task("CT_11")
	# nothing takes him by the hand here
	step = "reach"
	hint = "h_choose"
	goal = f.spot_at("b", f.on_way("b", Vector2(-23.5, 0)).s)
	var t := 0.0
	var warned := false
	var talked := false
	var turned := 0
	while p.global_position.x > -21.9:
		t += await tick
		if not warned and p.global_position.x < -5.5 and not speaking:
			warned = true
			t = 0.0
			await say("CD_04")
		elif warned and not talked and t > 15.0 and not speaking:
			talked = true
			await say("CD_05")
		if p.global_position.x > 47.0:
			await _not_home(f, band, turned)
			turned += 1
			t = 0.0
	step = ""
	hint = ""
	# one step: as if a door had been opened
	Snd.beds({}, 0.0)
	Snd.hold_breath(0.0, 0.05)
	for a in band:
		if not is_instance_valid(a): continue
		a.volume_db += 9.0
		a.attenuation_filter_db = 0.0
	p.shake(0.15)
	Save.story.answers["turned_back"] = turned
	Save.write()
	hud.done("CT_11")
	f.lag = 0.7
	await wait(3.2)
	await hud.fade(1, 1.2)
## Squatting on top of the wall, left and right of the gate. They go out one after another as he comes.
func _hedge_eyes(f: Field) -> void:
	var y := f.spot_at("b", f.on_way("b", Vector2(-20.0, 0)).s).y
	var e := Eyes.open(f, p)
	e.visible = false
	for q in [[-23.2, 3.3, 5.0], [-23.2, -4.1, 7.0], [-23.2, 6.6, 9.0], [-23.2, -7.2, 11.0]]: e.add(Vector3(q[0], y + 1.95, q[1]), q[2], 1.4)
	e.set_process(false)
	await until(func(): return scene != "c1_bridge" or f.hour > 2.35)
	if not is_instance_valid(e): return
	e.visible = true
	e.set_process(true)
	e.went.connect(func(at: Vector3): Snd.sfx("rat_run", at, -10))
func _to_x(f: Field, x: float) -> void:
	step = "reach"
	hint = "h_gate"
	goal = f.spot_at("b", f.on_way("b", Vector2(x - 0.6, 0)).s)
	while p.global_position.x > x: await tick
	step = ""
	hint = ""
## "Không về": he walks away, and wakes on the bridge.
func _not_home(f: Field, band: Array, times: int) -> void:
	busy = true
	p.frozen = true
	await hud.fade(1, 1.6)
	for a in band: if is_instance_valid(a): a.stream_paused = true
	if times == 0:
		Snd.beds({"field": 0.5}, 1.5)
		await wait(1.0)
		await say("CD_10")
		await wait(1.2)
		# a tray with five bowls, nothing else in the world
		p.set_physics_process(false)
		p.torch.visible = false
		var was := p.global_position
		var pit := Vector3(0, -60, 0)
		var set_ := Node3D.new()
		f.add_child(set_)
		set_.position = pit
		f.sky.visible = false
		f.env.background_color = Color.BLACK
		f.env.fog_enabled = false
		f.env.ambient_light_energy = 0.12
		var sun_ := f.sun.light_energy
		f.sun.light_energy = 0.0
		for i in 6:
			var b := Items.make("bowl_item")
			set_.add_child(b)
			var a := i * TAU / 6.0
			b.position = Vector3(sin(a) * 0.30, 0.0, cos(a) * 0.30)
			b.visible = i != 0                                      # room for a sixth, on his side
		var o := OmniLight3D.new()
		o.light_color = Color(1.0, 0.62, 0.30)
		o.light_energy = 1.1
		o.omni_range = 2.4
		o.position = Vector3(0.1, 0.75, -0.1)
		set_.add_child(o)
		p.global_position = pit + Vector3(0, -0.72, 0.62)
		p.rotation.y = 0.0
		p.cam.rotation.x = -0.92
		Snd.beds({}, 0.8)
		await hud.fade(0, 0.8)
		await wait(2.2)
		Snd.sfx("near_drum", Vector3.INF, 0)
		p.shake(0.3)
		await hud.fade(1, 0.05)
		await say("CD_11")
		set_.queue_free()
		f.sky.visible = true
		f.env.fog_enabled = true
		f.sun.light_energy = sun_
		p.global_position = was
		p.set_physics_process(true)
	else: await wait(0.6)
	f.hour = 3.0
	p.put(f.spot_at("b", f.on_way("b", Vector2(0.5, 0)).s), PI / 2)
	p.torch.visible = true
	Snd.beds({"stream": 0.45}, 1.0)
	Snd.sing(3.0, 0.5)
	for a in band: if is_instance_valid(a): a.stream_paused = false
	await hud.fade(0, 1.4)
	await say("CD_12")
	p.frozen = false
	busy = false

# ---------- E. the lane ----------
func _c1_lane() -> void:
	hud.fade(1, 0)
	var v: Village = main.open("village")
	has_phone = true
	Snd.room(0.05, 0.8)
	_torch()
	Snd.air({"night_insects": 0.35, "night_wind": 0.6}, {"bamboo_groan": 14.0, "far_dog": 45.0}, 2.0)
	v.strike_up(-34.0, -9.0)
	_lane_life(v)
	hud.place_card("c_lane")
	hud.fade(0, 1.4)
	hud.task(["CT_11"])
	_gates(v)
	var again := func(_n: int): _again(v)
	v.looked_back.connect(again)
	step = "reach"
	_to_gate(v)
	_wrong_way(v)
	await _down_to(-3.6)
	p.zoom(24, 1.2)
	await say("CE_01")
	p.zoom(62, 0.8)
	await _down_to(-6.4)
	# in one step they are behind him
	v.pause_band(true)
	Snd.beds({}, 0.0)
	Snd.hold_breath(6.0, 0.05, 10.0)
	await wait(0.7)
	v.gap = 15.0
	v.band_z = 1.0
	v.band_db = -5.0
	v.find("gate_bar").visible = true
	v.pause_band(false)
	hud.hear("CS_06", 3.0)
	await wait(0.8)
	await say("CE_02")
	v.rule = true                                                  # from here on: who looks back begins again
	Snd.beds({"lane_dead": 0.5}, 2.0)
	hud.done("CT_11")
	hud.add_task("CT_12")
	# his own gate. It is there all the time, and always the fourth; only the side changes
	var felt := [false]
	var feel := func():
		if felt[0]: return
		felt[0] = true
		off("x_cross")
		v.cool("x_cross")
		Snd.sfx("knock", v.at("cross_mark"), -16)
		p.look_to(v.at("cross_mark"), 0.5)
		p.zoom(44, 0.7)
		await say("CE_07")
		p.zoom(62, 0.5)
	on("x_cross", feel)
	_gates(v)
	var hit := [false]
	on("gate_home", func(): hit[0] = true)
	_on_the_way(v, hit)
	while not hit[0]:
		await tick
		step = "gate_home" if p.global_position.z < -27.0 and not busy and not speaking else "reach"
	off("gate_home")
	step = ""
	hint = ""
	hud.met()
	v.rule = false
	v.looked_back.disconnect(again)
	busy = true
	p.frozen = true
	v.band_db = -3.0
	if not felt[0]: await feel.call()                               # the hand finds it by itself
	hud.done("CT_12")
	Snd.sfx("door_creak", v.home() + Vector3.UP)
	var g_ := v.gate_at(-1, -32.4)
	p.look_to(v.home() + Vector3(0, 1.3, 0), 0.7)
	await quick(0.0, 1.2, 1.1, func(a: float): v._turn(g_, a))
	create_tween().tween_property(v, "band_db", -14.0, 1.2)
	await hud.fade(1, 0.9)
	Mood.trip = 0.0
	Save.story.answers["looked_back"] = v.looks
	Save.write()
	busy = false
## Every gate can be tried; only one is his. Laid again each time the houses have changed places.
func _gates(v: Village) -> void:
	for g in v.gates:
		if g.side == -1 and is_equal_approx(g.z, -32.4) or g.z < -84.0: continue
		var id := "x_g%d" % v.gates.find(g)
		var e := v.hot(id, Place.box(g.side * v.hand * 1.80, 0.5, g.z, 0.24, 1.3, 1.5), n("x_g"), "push")
		e["near"] = 1.5
		on(id, func():
			Snd.sfx("block", Vector3(g.side * v.hand * 1.9, 1.0, g.z), -3)
			if v.hand < 0.0 and is_equal_approx(g.z, -35.6):             # the fourth on the left, now that left is right
				_told = true
				_to_gate(v)
				await say("CE_12")
			else: await say("CE_05" if g.open == 0.0 else "CE_06"))
	if not v.rule and v.looks == 0: return
	if wants("x_cross"): spot("x_cross", Place.box(-1.76 * v.hand, 0.62, -33.30, 0.10, 0.40, 0.32), "touch", 1.6)
	spot("gate_home", Place.box(-1.86 * v.hand, 0.4, -32.4, 0.22, 1.5, 1.16), "push", 1.6)
var _told := false                     ## he has tried the wrong fourth gate: from now on the hint says it plainly
func _to_gate(v: Village) -> void:
	if v.looks == 0: _told = false
	goal = Vector3(-0.7 * v.hand, 0.05, -32.4)
	hint = "h_fourth" if v.looks == 0 else ("h_swap_r" if v.hand < 0.0 else "h_swap_l") if _told or v.looks > 2 else "h_loop"
## He has looked back. What he sees is not the way he came: it is the way he goes, from the village gate.
func _again(v: Village) -> void:
	v.rule = false
	var was := p.global_position
	Snd.sfx("s_loop", Vector3.INF, 3)
	v.mirror()
	p.put(Vector3(clampf(-was.x, -0.9, 0.9), 0.05, -1.7), p.rotation.y + PI, p.cam.rotation.x)     # he goes on turning, and it turns out to be forwards
	v.prints(Vector3(0, 0, maxf(was.z, -24.0)), clampi(int((-was.z - 4.0) / 0.42), 0, 34))             # his own steps go before him, as far as he came
	v.band_z = 1.0
	v.gap = 15.0
	main.pulse(1.0)
	p.shake(0.5)
	hud.met()
	hud.fade(0.55, 0.0)
	hud.fade(0, 0.30)
	quick(0.95, 0.0, 3.2, func(k: float): Mood.trip = k)
	_gates(v)
	_to_gate(v)
	await wait(0.9)
	if scene != "c1_lane" or not is_instance_valid(v): return
	v._back = false
	v.rule = true
	await until(func(): return scene != "c1_lane" or not speaking and not busy)
	if scene != "c1_lane": return
	match v.looks:
		1: await say("CE_10")
		2: await say("CE_11")
	if v.looks >= 2: hud.help(hint, 8.0)
## What happens between the village gate and his own. The things of the story come once; the rest only wants him to turn round, each in its own way.
func _on_the_way(v: Village, hit: Array) -> void:
	var story := [[-10.5, "count"], [-19.8, "smell"], [-26.0, "dark"]]
	var lures := ["run", "call", "two", "sleeve", "home", "drop", "knock"]
	var places := [-8.6, -14.0, -17.4, -23.0, -28.6]
	var round_ := v.looks
	var k := 0
	var seen := false
	while not hit[0]:
		await tick
		if scene != "c1_lane" or not is_instance_valid(v): return
		if v.looks != round_:
			round_ = v.looks
			k = 0
		if busy or speaking or not v.rule: continue
		var z := p.global_position.z
		if not story.is_empty() and z < story[0][0]:
			await _beat(v, story.pop_front()[1])
		elif v.hand < 0.0 and not seen and z < -6.5 and v.looks > 1:
			seen = true
			await say("CE_13")
		elif k < places.size() and z < places[k]:
			k += 1
			if not lures.is_empty() and v.looks < 5: await _lure(v, lures.pop_front())
func _beat(v: Village, what: String) -> void:
	match what:
		"count": await say("CE_03")
		"smell":
			hud.hear("CS_07", 3.5)
			await wait(1.0)
			await until(func(): return not speaking)
			await say("CE_04")
		"dark":
			for i in 3:
				Snd.sfx("phone_low")
				await wait(0.55)
			if p.torch.visible: await _torch_dies()
			v.pause_band(true)                                             # it listens
			Snd.beds({}, 0.0)
			Snd.hold_breath(0.0, 0.05)
			await wait(1.3)
			await until(func(): return not busy)
			if not is_instance_valid(v): return                            # he may have gone in at his gate by now
			v.rule = false
			await _in_the_way(v)
			if not is_instance_valid(v): return
			v.rule = true
			v.gap = 8.0
			v.band_db = -3.0
			v.pause_band(false)
			Snd.beds({"lane_dead": 0.5}, 1.0)
			hud.hear("CS_06", 2.5)
## Each is used once. None of them is there when he turns.
func _lure(v: Village, what: String) -> void:
	var back := p.global_position + Vector3(0, 1.2, 1.6)
	match what:
		"run":                                                      # bare feet, and then nothing, where somebody could touch him
			v.pause_band(true)
			Snd.sfx("run_up", back, 5)
			await wait(2.6)
			if is_instance_valid(v): v.pause_band(false)
		"call":
			v.pause_band(true)
			await wait(0.5)
			Snd.sfx("name_call", back + Vector3(0, 0.2, 5.0), 6)
			await say("CE_14")
			if is_instance_valid(v): v.pause_band(false)
		"two": await _two_shadows(v)
		"sleeve":                                                   # the game itself lies to him
			Snd.sfx("cloth", back, 2)
			p.shake(0.25)
			quick(0.0, 1.0, 0.22, func(_k: float): p.rotation.y += 0.022)
			hud.help("h_lure_sleeve", 6.0)
			await wait(2.0)
		"home":
			Snd.sfx("door_creak", Vector3(1.9 * v.hand, 1.2, p.global_position.z + 4.5), 5)
			await wait(1.1)
			await until(func(): return not speaking)
			await say("CE_15")
		"drop":
			Snd.sfx("paper_small", p.global_position + Vector3(0.1, 0.1, 0.5), 6)
			hud.help("h_lure_drop", 6.0)
			await wait(2.0)
		"knock":
			Snd.sfx("stick_tap", back + Vector3(0.6, -1.0, 1.0), 5)
			await wait(0.9)
			await until(func(): return not speaking)
			await say("CE_16")
## A light comes up behind him and lays his shadow before his feet. Then there is a second one beside it.
func _two_shadows(v: Village) -> void:
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.46, 0.16)
	light.omni_range = 12.0
	light.light_energy = 0.0
	v.add_child(light)
	var two: Array[MeshInstance3D] = []
	for n_ in ["p_shade_man", "p_shade_rat"]:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.albedo_texture = load("res://art/tex/%s.png" % n_)
		m.albedo_color = Color(1, 1, 1, 0)
		var q := MeshInstance3D.new()
		q.mesh = QuadMesh.new()
		q.mesh.size = Vector2(2.3, 8.4)
		q.mesh.orientation = PlaneMesh.FACE_Y
		q.material_override = m
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		v.add_child(q)
		two.append(q)
	v.pause_band(true)
	var t := 0.0
	var me := v.looks
	while t < 6.2 and scene == "c1_lane" and is_instance_valid(v) and v.looks == me:
		t += await tick
		if not is_instance_valid(v): return
		var on_ := smoothstep(0.0, 1.2, t) * (1.0 - smoothstep(5.6, 6.2, t))
		var here := p.global_position
		light.position = here + Vector3(0.2, 0.9, 2.6)
		light.light_energy = on_ * (2.6 + 0.3 * sin(t * 17.0) * sin(t * 5.3))
		var up := smoothstep(2.0, 3.6, t)                            # it rises out of the ground beside his, until it is taller
		two[0].position = Vector3(here.x - 0.1, here.y + 0.062, here.z - 4.6)
		two[1].position = Vector3(here.x + 0.85, here.y + 0.066, here.z - 0.3 - 5.2 * up)
		two[1].scale = Vector3(1.1, 1.0, maxf(0.01, 1.2 * up))
		(two[0].material_override as StandardMaterial3D).albedo_color.a = on_ * 0.8
		(two[1].material_override as StandardMaterial3D).albedo_color.a = on_ * up * 0.85
		if t > 2.0 and not two[1].has_meta("heard"):
			two[1].set_meta("heard", true)
			Snd.sfx("sniff", here + Vector3(0.5, 1.5, 0.5), 4)
	if not is_instance_valid(v): return
	for o in [light, two[0], two[1]]: o.queue_free()
	v.pause_band(false)
## What the lane does while he goes down it: somebody small behind a gate, feet along the top of a wall, a gate that shuts before he is there.
func _lane_life(v: Village) -> void:
	var me := scene
	var on_ := func(z: float): await until(func(): return scene != me or not is_instance_valid(v) or p.global_position.z < z)
	var g: Dictionary = v.gate_at(-1, -13.0)
	v._turn(g, 1.05)
	var e := Eyes.open(v, p)
	var pair := e.add(Vector3(-2.12, 0.50, -13.12), 2.7, 0.6)
	e.went.connect(func(at: Vector3):
		if not is_instance_valid(v): return
		Snd.sfx("rat_run", at + Vector3(-1, 0, 0), -2)
		_swing(v, g, "door_creak"))
	v.looked_back.connect(func(_n: int): if is_instance_valid(e): e.queue_free(), CONNECT_ONE_SHOT)
	await on_.call(-14.6)
	if scene != me or not is_instance_valid(v): return
	if is_instance_valid(e) and not e.is_queued_for_deletion(): e.shut(pair)
	await on_.call(-16.6)
	if scene != me or not is_instance_valid(v): return
	for i in 4:                                                  # along the wall on his right, overtaking him
		Snd.sfx("rat_run", Vector3(1.9 * v.hand, 2.1, p.global_position.z + 1.5 - i * 2.2), 1)
		if i == 2: Snd.sfx("tile_step", Vector3(1.9 * v.hand, 2.1, p.global_position.z - 3.0), -4)
		await wait(0.55)
	await on_.call(-18.4)
	if scene != me or not is_instance_valid(v): return
	_swing(v, v.gate_at(-1, -21.5), "door_slam", 0.12)
func _swing(v: Village, g: Dictionary, sound: String, seconds := 0.9) -> void:
	if g.open <= 0.0: return
	var from: float = g.open
	g.open = 0.0
	Snd.sfx(sound, Vector3(g.side * v.hand * 1.9, 1.0, g.z), 4 if sound == "door_slam" else -2)
	if sound == "door_slam":
		p.shake(0.35)
		main.pulse(0.6)
	quick(from, 0.0, seconds, func(a: float): if is_instance_valid(v): v._turn(g, a))
## The telephone gives light twice more. The first time the lane is full, from wall to wall and no higher than his knees. The second time it is empty.
func _in_the_way(v: Village) -> void:
	busy = true
	var lit: Array = [v.sun.light_energy, v.env.ambient_light_energy]                  # a cloud goes over the moon, and stays there
	v.sun.light_energy *= 0.08
	v.env.ambient_light_energy *= 0.10
	var row := Node3D.new()
	v.add_child(row)
	row.position = Vector3(0, 0, p.global_position.z - 4.4)
	for i in 3:                                                  # a little red at their backs, so that heads and hats stand out; then two rows
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.albedo_texture = load("res://art/tex/p_crowd.png")
		m.albedo_color = Color(0.42, 0.045, 0.025) if i == 0 else Color(0.030, 0.012, 0.012) if i == 1 else Color(0.006, 0.005, 0.006)
		m.uv1_scale = Vector3([0.8, 0.66, 0.5][i], 1, 1)
		m.uv1_offset = Vector3([0.004, 0.3, 0.12][i], 0, 0)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var q := MeshInstance3D.new()
		var s := QuadMesh.new()
		s.size = Vector2(3.5, [1.06, 0.94, 0.70][i])
		q.mesh = s
		q.material_override = m
		q.position = Vector3(0, s.size.y / 2 + 0.02, 0.30 * i)
		row.add_child(q)
	var e := Eyes.open(v, p)
	e.brave = true
	for q in [[-1.25, 0.52], [-0.62, 0.60], [0.05, 0.50], [0.66, 0.63], [1.22, 0.48]]: e.add(row.position + Vector3(q[0], q[1], 0.70))
	row.visible = false
	e.visible = false
	p.look_to(row.position + Vector3.UP * 0.75, 0.25)
	await wait(0.3)
	_torch()
	row.visible = true
	e.visible = true
	Snd.sfx("near_drum", row.position + Vector3.UP * 0.5, 6)
	p.shake(0.4)
	main.pulse(0.9)
	await wait(0.34)
	p.torch.visible = false
	row.visible = false
	await wait(0.75)                                               # only the eyes are left
	e.visible = false
	Snd.sfx("rat_run", row.position, 2)
	await wait(0.9)
	_torch()
	await wait(0.22)
	p.torch.visible = false
	Snd.sfx("phone_key", Vector3.INF, -6)
	row.queue_free()
	e.queue_free()
	var t := create_tween().set_parallel()
	t.tween_property(v.sun, "light_energy", lit[0] * 0.7, 5.0)
	t.tween_property(v.env, "ambient_light_energy", lit[1] * 0.75, 5.0)
	busy = false
func _torch() -> void:
	p.torch.visible = true
	p.torch.spot_range = 13.0
	p.torch.spot_angle = 30.0
	p.torch.light_energy = 3.0
func _torch_dies() -> void:
	for e in [0.6, 2.0, 0.3, 1.2, 0.0]:
		p.torch.light_energy = e
		await wait(0.12)
	p.torch.visible = false
	Snd.sfx("phone_key", Vector3.INF, -6)
func _down_to(z: float) -> void:
	while p.global_position.z > z or busy: await tick
## Past his own gate, on towards the red light: it goes out, and then it is somewhere else.
func _wrong_way(v: Village) -> void:
	await until(func(): return scene != "c1_lane" or p.global_position.z < -44.0)
	if scene != "c1_lane": return
	v.rule = false
	var loud := v.band_db
	while scene == "c1_lane" and p.global_position.z > -92.0:
		v.band_db = lerpf(loud, -40.0, clampf(remap(p.global_position.z, -44.0, -88.0, 0.0, 1.0), 0.0, 1.0))
		await tick
	if scene != "c1_lane": return
	v.glow.visible = false
	v.pause_band(true)
	await say("CE_08")
	await until(func(): return scene != "c1_lane" or p.global_position.z < -98.0 or p.global_position.z > -84.0)
	if scene != "c1_lane": return
	busy = true
	p.frozen = true
	await say("CE_09")
	v.put_glow(-60.0, 0.9, PI)
	p.look_to(Vector3(0, 1.0, -60), 1.8)
	await wait(1.9)
	v.pause_band(false)
	v.gap = 0.0
	v.band_z = -36.0
	v.band_db = -8.0
	p.frozen = false
	busy = false
	await until(func(): return scene != "c1_lane" or p.global_position.z > -74.0)
	if scene != "c1_lane": return
	v.glow.visible = false
	v.gap = 8.0
	v.band_db = -3.0

# ---------- the end of the chapter ----------
## The red cloth over his eyes, the field at night, small feet all round him. Then the card: Chapter Two begins in this dream.
func _c1_end() -> void:
	main.screen.set_shader_parameter("lids", 0.0)
	hud.fade(1, 0)
	Snd.silence()
	var f := _field(["b"], 60.0, 40.0, 120.0, 1.0)
	has_phone = false
	Mood.night = 1.0
	p.frozen = true
	p.still = true
	p.set_physics_process(false)
	# the cloth is still over his eyes. Small hands lead him along the field, towards Chapter Two
	call("_veil", 1.0, 0.05, 0.85)
	var light_ := f.lamp(Vector3.ZERO, Color(1.0, 0.24, 0.10), 2.2, 7.0)
	Snd.beds({"wedding_drum": 0.35, "wedding_horn": 0.22, "many_feet": 0.5}, 3.0)
	Snd.air({"night_wind": 0.6}, {}, 2.0)
	await wait(0.6)
	hud.fade(0, 2.5)
	var omen := Omen.open(f, p, 54.0, 6)
	omen.breathing = 0.85
	omen.greet = true
	omen.above(4 if Place.web else 8, -8.0)
	var stride := [0.0]
	var led := [light_]
	var pages: Array = []
	for i in 2:                                                          # two small backs before him
		var q := Beast.make(["ratred", "ratserv"][i])
		f.add_child(q)
		q.pose = "walk"
		q.afoot = true
		q.speed = 0.7
		pages.append(q)
	quick(0.0, 1.0, 15.0, func(k: float):
		if led.is_empty(): return
		var s := 60.0 + 9.5 * k
		p.global_position = f.spot_at("b", s) + Vector3(0.05 * sin(k * 34.0), 0.022 * absf(sin(k * 42.0)), 0)
		p.rotation.y = f.yaw_at("b", s) + 0.03 * sin(k * 17.0)
		p.cam.rotation.x = -0.10 + 0.02 * sin(k * 42.0) + 0.86 * smoothstep(0.50, 0.68, k)      # and then he looks up
		led[0].global_position = f.spot_at("b", s + 2.2) + Vector3(0, 1.1 + 0.1 * sin(k * 42.0), 0)
		for i in 2:
			pages[i].global_position = f.spot_at("b", s + 2.9 + 0.3 * i) + Basis(Vector3.UP, f.yaw_at("b", s)) * Vector3(-0.42 + 0.84 * i, 0, 0)
			pages[i].rotation.y = f.yaw_at("b", s) + PI
		if s - stride[0] > 0.60:
			stride[0] = s
			Snd.sfx("step_dirt", Vector3.INF, -4))
	await wait(3.4)
	await say("CE_02")
	Snd.sfx("cloth_wind", Vector3.INF, 2)                                 # the wind takes the cloth, just as he lifts his head
	await call("_veil", -0.25, 1.3, 0.85)
	hud.hear("CS_21", 3.0)
	await wait(4.6)
	hud.fade(1, 0)
	Snd.silence()
	Snd.sfx("near_drum", Vector3.INF, 2)
	call("_unveil")
	led.clear()
	light_.queue_free()
	await wait(1.8)
	Save.story.answers["chapter1"] = "done"
	Save.write()
	p.set_physics_process(true)
	p.still = false
	p.frozen = false
	await wait(0.6)                                                       # and on into Chapter 2, whose card comes first
