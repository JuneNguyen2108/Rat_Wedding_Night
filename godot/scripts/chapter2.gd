class_name Chapter2 extends Journey
## Chapter 2, "Rạp Cưới Không Người / The Wedding Tent With No One In It" (docs/2027-01-01-hunt-design.md).
## The rule is the one of hunt.gd. Five small films (cut) tell what the letters only hint at.
const CH2 := ["c2_field", "c2_tent", "c2_eyes", "c2_maze", "c2_held", "c2_letters", "c2_marks", "c2_names"]
func order() -> Array: return ORDER + WAY + CH1 + CH2

# ---------- 21. a dream with open eyes ----------
func _by(f: Field, s: float, side: float) -> Vector3: return f.spot_at("b", s) + Basis(Vector3.UP, f.yaw_at("b", s)) * Vector3(side, 0, 0)
func _c2_field() -> void:
	hud.fade(1, 0)
	p.frozen = true
	await card("CL_01", "CL_02", 3.4)
	await _long_ago()
	hud.fade(1, 0)
	var f := _field(["b"], 57.0, 55.0, 124.0, 1.25)
	has_phone = false
	f.life.visible = false
	f.env.fog_depth_begin = 8.0
	f.env.fog_depth_end = 110.0
	main.screen.set_shader_parameter("faded", 1.0)
	Mood.night = 0.42
	Snd.air({"night_wind": 0.8}, {}, 2.0)
	var red_ := _red_light(f)
	var omen := Omen.open(f, p, 62.0, 11, -1.0)
	glide(omen, "breathing", 1.0, 16.0)
	var band: Array = []
	for n_ in ["wedding_drum", "wedding_horn", "wedding_gong"]: band.append(Snd.src(n_, f, Vector3.ZERO, -12.0, 9.0))
	lids.begin(f, {"near": 2.6, "far": 46.0, "hide": [red_, f.sky]})
	var me := scene
	var keep := func():
		while scene == me and is_instance_valid(red_):
			await tick
			if scene != me or not is_instance_valid(red_): return
			var here := p.global_position
			var to := f.spot_at("b", minf(f.along("b") + 34.0, 124.0)) - here
			to.y = 0
			if to.length() < 0.5: continue
			red_.global_position = here + to.normalized() * 60.0 + Vector3.UP * 3.0
			red_.look_at(Vector3(here.x, red_.global_position.y, here.z), Vector3.UP, true)
			for a in band: if is_instance_valid(a): a.global_position = here + to.normalized() * 15.0 + Vector3.UP
	keep.call()
	# a banyan stands by the road, and it was not there in the afternoon. What is cut into it stands nowhere else: who forgets it walks back
	var bark := f.banyan(Lang.ui("t_count"))
	var read_from: Vector3 = f.spot_at("b", 64.2)
	hud.fade(0, 2.4)
	p.frozen = false
	p.can_run = false
	p.speed_scale = 1.0
	hud.task(["DT_01"])
	say("DN_04")
	_walk_to([f.spot_at("b", 64.6)], "h_far2")
	while f.along("b") < 58.6: await tick
	say("DN_22")
	while f.along("b") < 63.9: await tick
	_arrived()
	p.frozen = true
	await p.look_to(bark.at, 0.9)
	p.zoom(27, 1.0)
	Snd.sfx("st_thay", Vector3.INF, 2.0 - Snd.level)
	Snd.sfx("claws_wood", bark.at, 0)
	await say("DN_23")
	await wait(1.2)
	p.zoom(62, 0.5)
	p.look_to(f.spot_at("b", 80.0) + Vector3.UP * 1.5, 0.6)
	p.frozen = false
	var again := func():
		room.hot("carving", AABB(bark.at - Vector3(0.6, 0.6, 0.6), Vector3.ONE * 1.2), n("carving"), "read")["near"] = 4.2
		on("carving", func():
			if lids.shut: lids.put(false)
			p.frozen = true
			await p.look_to(bark.at, 0.5)
			p.zoom(27, 0.5)
			await wait(3.0)
			p.zoom(62, 0.4)
			p.frozen = false)
	var folk := [["pas2", 1.12], ["kid", 0.95], ["luot", 0.92], ["dad", 1.10], ["thom", 1.0]]       # the tall, the small, the bent
	var who: Array = []
	for i in 5: who.append(lids.ghost(folk[i][0], Vector3.ZERO, 0.0, "stand", folk[i][1], {"near": 14.0, "far": 44.0}))
	var rats: Array = []
	for i in 2: rats.append(lids.ghost(["ratred", "ratserv"][i], Vector3.ZERO, 0.0, "stand", 1.55, {"near": 14.0, "far": 44.0}))
	for q in rats: q.visible = false
	## who stands at which pole. n: number of the pole, r: a rat
	var post := func(plan: Array):
		var k := 0
		var r := 0
		for q in rats: q.visible = false
		for q in who: q.visible = false
		for e in plan:
			var side := 1.0 if e[0] % 2 else -1.0
			var g: Node3D = rats[r] if e[1] else who[k]
			if e[1]: r += 1
			else: k += 1
			g.visible = true
			g.global_position = f.spot_at("b", 62.0 + 6.0 * e[0]) + Vector3(0, 0, side * 1.75)
			g.rotation.y = PI if side > 0.0 else 0.0
			g.set("watch", p)
			g.set("stare", true)
	post.call([[2, 0], [3, 0], [5, 0], [6, 0], [8, 0]])
	await shut_eyes("h_eyes", 15.0)
	Snd.sfx("near_drum", Vector3.INF, 0)
	await wait(0.9)
	await say("DN_24")
	hud.done("DT_01")
	hud.add_task("DT_22")
	hud.need("h_count")
	again.call()
	# the poles can be touched, and only one of them is right
	var hit := [-1]
	var right := [8]
	var touch_ := func(ids: Array):
		for i in 22:
			room.cool("pole_%d" % i)
			if i / 2 not in ids: continue
			var e: Dictionary = room.hot("pole_%d" % i, Place.box(omen._foot(i).x, omen._foot(i).y + 0.2, omen._foot(i).z, 0.5, 2.3, 0.5), n("pole"), "touch_")
			e["near"] = 3.0
			if i / 2 != right[0]: e["trap"] = true
			else: e["stand"] = f.spot_at("b", 62.0 + 6.0 * (i / 2) - 0.6) + Vector3(0, 0, 0.9 if i % 2 else -0.9)
			on("pole_%d" % i, func(): hit[0] = i / 2)
	lids.touch = true
	var lit: Array = []
	var steps_ := [{"from": 63.5, "right": 8, "plan": [[2, 0], [3, 0], [5, 0], [6, 0], [8, 0]]},
		{"from": 110.0, "right": 5, "plan": [[7, 0], [5, 0], [4, 0], [2, 0]]},
		{"from": 92.0, "right": 10, "plan": [[6, 0], [7, 1], [8, 0], [9, 0], [10, 0]]}]
	var missed := 0
	var k := 0
	var fresh := true
	while k < 3:
		var st: Dictionary = steps_[k]
		right[0] = st.right
		hit[0] = -1
		post.call(st.plan)
		if fresh:
			if k == 1:
				hud.need("h_backward")
				say("DN_25")
			elif k == 2:
				omen.greet = true                                       # the poles bow to whoever comes as a guest
				omen.above(4 if Place.web else 8, -10.0)
				say("DN_26")
				for a in band: if is_instance_valid(a): create_tween().tween_property(a, "volume_db", -4.0, 6.0)
		if f.along("b") < st.from - 3.0:                                # he woke under the tree: first to where the lamps already burn
			_walk_to(range(1, 5).map(func(i): return f.spot_at("b", lerpf(64.0, st.from, i / 4.0))), "h_tree")
			while f.along("b") < st.from - 0.9: await tick
			_arrived()
		touch_.call(range(1, 11).filter(func(i): return i not in lit))
		lids.touch = true
		backward = k == 1
		var tip := "h_tree"
		var end_: float = 62.0 + 6.0 * st.right - (1.5 if k == 1 else 1.2)
		_walk_to(range(1, 7).map(func(i): return f.spot_at("b", lerpf(st.from, end_, i / 6.0))), tip)
		var at_ := [st.from + 4.0, 0.0]
		var turned_ := 0.0
		while hit[0] < 0:
			var dt: float = await tick
			if route.is_empty(): step = ""
			if k != 1: continue
			_sees_him_off(f, who[4], at_, dt)                             # the one he has just touched walks after him, and he may not turn his back on it
			turned_ = turned_ + dt if absf(wrapf(p.rotation.y - f.yaw_at("b", f.along("b")), -PI, PI)) > 1.95 else 0.0
			if turned_ > 0.18: hit[0] = 99
		_arrived()
		backward = false
		touch_.call([])
		lids.touch = false
		if hit[0] == st.right:
			hud.met()
			lit.append(st.right)
			Snd.sfx("st_ten%d" % (k + 1), Vector3.INF, 2.0 - Snd.level)
			Snd.sfx("may_go", p.global_position, 2)
			main.warm()
			_light_pole(f, omen, st.right)
			await wait(0.5)
			k += 1
			fresh = true
			continue
		# wrong: they have all come to him
		fresh = false
		missed += 1
		await _all_round(who)
		Snd.sfx("st_sai", Vector3.INF, 1.0 - Snd.level)
		p.put(read_from, f.yaw_at("b", 64.2))
		p.look_to(bark.at, 0.05)
		post.call(st.plan)
		hud.fade(0, 0.8)
		p.frozen = false
		await say("DN_28" if hit[0] == 99 else "DN_27")
		if hit[0] == 99: hud.help("h_backward", 9.0)
	hud.done("DT_22")
	room.cool("carving")
	touch_.call([])
	lids.touch = false
	if lids.shut: await open_eyes("h_open", 8.0)
	# he stands where he could not stand before: the gate is there
	for a in band: if is_instance_valid(a): create_tween().tween_property(a, "volume_db", 2.0, 1.5)
	Snd.sfx("near_drum", Vector3.INF, 2)
	create_tween().tween_property(f.env, "fog_depth_end", 60.0, 1.5)
	p.frozen = true
	p.look_to(f.spot_at("b", 124.0) + Vector3.UP * 2.0, 0.8)
	await say("DN_29")
	p.shake(0.5)
	main.pulse(1.0)
	await wait(0.7)
	lids.stop()
	await hud.fade(1, 0.2)
	main.screen.set_shader_parameter("faded", 0.0)
## He who was passed walks after him, always three steps before his face: open eyes only hear it.
func _sees_him_off(f: Field, g: Node3D, at_: Array, dt: float) -> void:
	g.visible = true
	var want := f.along("b") + 3.2
	if at_[0] > want + 0.05:
		at_[0] = move_toward(at_[0], want, dt * 1.7)
		at_[1] += dt
		if at_[1] > 0.62:
			at_[1] = 0.0
			Snd.sfx("step_dirt", f.spot_at("b", at_[0]), 1, 0.8)
	g.global_position = f.spot_at("b", at_[0])
	g.rotation.y = atan2(p.global_position.x - g.global_position.x, p.global_position.z - g.global_position.z)
## Nobody does anything to him. They only all stand round him, and wait that he opens his eyes.
func _all_round(who: Array) -> void:
	p.frozen = true
	lids.put(true, true)
	lids.lock = true
	for i in who.size():
		var a := p.rotation.y + PI + TAU * i / who.size()
		who[i].visible = true
		who[i].global_position = p.global_position + Vector3(sin(a), 0, cos(a)) * 1.05
		who[i].rotation.y = a + PI
	Snd.hold_breath(0.0, 0.05)
	await wait(0.35)
	Snd.sfx("s_near", Vector3.INF, 3)
	lids.fear = 1.0
	p.shake(0.5)
	main.pulse(1.0)
	await wait(1.5)
	await hud.fade(1, 0.05)
	lids.fear = 0.0
	lids.lock = false
	lids.put(false, true)
	Snd.sing(2.0)
	await wait(0.9)
func _light_pole(f: Field, omen: Omen, k: int) -> void:
	for i in [k * 2, k * 2 + 1]:
		var l := Items.make("storm_item")
		f.add_child(l)
		l.global_position = omen._foot(i) + Vector3(0, 1.7, -0.22 if i % 2 else 0.22)
		if i % 2 == 0 or not Place.web: f.lamp(l.global_position, Color(1.0, 0.55, 0.22), 1.3, 7.0, false)
## Film 1: how it was meant to be.
func _long_ago() -> void:
	var v: Village = _wedding(-CAT_Z + _start - 4.5)
	Mood.night = 0.55
	p.put(Vector3(0, 0.05, CAT_Z + 16.0), 0.0)
	main.screen.set_shader_parameter("ink", 4.0)
	var cat := Beast.make("cat", 1.15)
	v.add_child(cat)
	cat.position = Vector3(0, 0.0, CAT_Z - 0.4)
	cat.pose = "sit"
	var sun_ := v.lamp(Vector3(0.6, 2.9, CAT_Z + 2.0), Color(1.0, 0.86, 0.62), 4.0, 11.0, false)
	v.lamp(Vector3(0.9, 1.5, CAT_Z + 1.5), Color(1.0, 0.86, 0.62), 5.0, 3.6, false).reparent(sun_)
	for i in _row.size():
		_row[i][0].afoot = false
		if _row[i][0].pose in ["walk"]: _row[i][0].pose = "bow" if i > 5 else "stand"
	Snd.beds({"wedding_drum": 0.35, "wedding_horn": 0.35, "wedding_gong": 0.25}, 1.2)
	var paper_ := _paper(CAT_Z - 8.0)
	for i in (8 if OS.has_feature("web") else 1): await tick                 # a browser makes all its pictures ready here, in the dark
	hud.fade(0, 1.4)
	await cut([
		{"t": 5.0, "a": Vector3(1.3, 1.3, CAT_Z + 8.5), "b": Vector3(1.3, 1.5, CAT_Z + 6.2), "at": Vector3(-0.2, 0.7, CAT_Z), "fov": 54, "say": "DN_01", "hear": [[0.1, "wedding_gong_hit", null, 1.0], [1.0, "rat_talk", Vector3(0, 0.7, CAT_Z + 3.0), 0.0], [2.6, "crockery", Vector3(0, 0.6, CAT_Z + 2.0), -3.0]]},
		{"t": 5.4, "a": Vector3(1.15, 1.35, CAT_Z + 2.7), "b": Vector3(0.9, 1.3, CAT_Z + 2.1), "at": Vector3(-0.05, 1.0, CAT_Z), "fov": 58, "say": "DN_02", "hear": [[1.2, "bowl_roll", Vector3(0, 0.4, CAT_Z + 1.0), -2.0], [2.6, "tails", Vector3(0, 0.3, CAT_Z + 2.0), -4.0]], "do": func():
			cat.paw = 1.0
			_row[4][0].pose = "bow"
			_row[5][0].pose = "bow"
			Snd.sfx("purr", cat.head_at(), 2)},
		{"t": 5.0, "a": Vector3(0.35, 1.0, CAT_Z + 1.9), "b": Vector3(0.15, 1.15, CAT_Z + 1.35), "at": Vector3(0, 1.25, CAT_Z - 0.3), "fov": 50, "say": "DN_03", "hear": [[0.4, "purr_big", Vector3(0, 1.0, CAT_Z), 0.0], [3.0, "wedding_gong_hit", null, -3.0]], "do": func():
			cat.paw = 0.0
			cat.watch_at = Vector3(0.15, 1.2, CAT_Z + 2.0)}])
	await hud.fade(1, 0.5)
	main.screen.set_shader_parameter("ink", 0.0)
	paper_.queue_free()
	sun_.queue_free()
	_row.clear()
	Snd.beds({}, 0.2)
## A red glow with the two brick pillars of the gate black in it.
func _red_light(f: Field) -> Node3D:
	var n_ := Node3D.new()
	f.add_child(n_)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.disable_fog = true
	var t := GradientTexture2D.new()
	t.width = 64
	t.height = 64
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.62)
	t.fill_to = Vector2(0.5, 0.02)
	t.gradient = Gradient.new()
	t.gradient.set_color(0, Color(1.0, 0.16, 0.06, 0.95))
	t.gradient.set_color(1, Color(0.7, 0.03, 0.02, 0.0))
	m.albedo_texture = t
	var q := MeshInstance3D.new()
	q.mesh = QuadMesh.new()
	(q.mesh as QuadMesh).size = Vector2(17, 13)
	q.material_override = m
	n_.add_child(q)
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.albedo_color = Color(0.03, 0.01, 0.01)
	ink.disable_fog = true
	for s in [[-1.7, 0, 0.8, 5.6], [1.7, 0, 0.8, 5.6], [0, 2.5, 4.6, 0.5]]:
		var b := MeshInstance3D.new()
		b.mesh = QuadMesh.new()
		(b.mesh as QuadMesh).size = Vector2(s[2], s[3])
		b.material_override = ink
		b.position = Vector3(s[0], s[1] - 1.2, 0.3)
		n_.add_child(b)
	return n_

# ---------- 22. the tent ----------
var _feast: Array = []
func _feast_on(t: Tent) -> void:
	_feast.clear()
	for q in [["crowd", Vector3(-2, 1, -5), 2.0], ["crockery", Vector3(2.3, 1, -8), -3.0], ["wedding_horn", Vector3(0, 1.5, -19), -11.0]]:
		if not Snd.has(q[0]): continue
		var a := Snd.src(q[0], t, q[1], q[2], 3.2)
		a.set_meta("loud", a.volume_db)
		_feast.append(a)
func _feast_to(db: float, seconds := 0.5) -> void:
	for a in _feast: if is_instance_valid(a): create_tween().tween_property(a, "volume_db", a.get_meta("loud") + db, maxf(0.02, seconds))
func _tent(z: float, x := 0.0) -> Tent:
	var fresh := not room is Tent
	var t: Tent = main.open("tent") if fresh else room
	for e in t.things.duplicate(): if e.has("id"): t.cool(e.id)
	if fresh: p.put(Vector3(x, 0.05, z), 0.0)
	has_phone = false
	Mood.night = 0.72
	Snd.room(0.05, 0.5)
	return t
func _c2_tent() -> void:
	hud.fade(1, 0)
	var t := _tent(8.5)
	for q in ["glare_l", "glare_r"]: (t.find(q) as Node3D).visible = false
	_feast_on(t)
	Snd.air({"night_wind": 0.3}, {}, 1.0)
	var cards := Node3D.new()
	t.add_child(cards)
	lids.begin(t, {"near": 2.7, "far": 26.0, "hide": [cards]})
	t.seat_guests(lids.ghosts, -1)
	_feast_ink(t)
	_name_cards(t, cards)
	hud.fade(0, 1.6)
	hud.hear("DS_02", 4.0)
	await wait(1.4)
	await say("DB_01")
	hud.task(["DT_02"])
	_walk_to([Vector3(0, 0, 4), Vector3(0, 0, -0.6), Vector3(0, 0, -2.0)], "h_intent")
	while p.global_position.z > -0.9: await tick
	# one step in, and there is not a sound and not a soul
	_arrived()
	_feast_to(-60.0, 0.03)
	Snd.hold_breath(0.0, 0.05)
	hud.done("DT_02")
	await say("DB_02")
	await wait(0.9)
	await say("DB_03")
	Snd.sfx("chair", Vector3(1.4, 0.4, -5.6), 0)
	p.frozen = true
	var hear_ := func(v: bool): if is_instance_valid(t): _feast_to(-60.0 if not v or t.mood == "look" else 3.0, 0.10)     # he only hears them when he sees them
	lids.turned.connect(hear_)
	await shut_eyes("h_eyes", 15.0)
	await wait(1.6)
	await say("DB_07")
	hud.add_task("DT_25")
	# and then every head, in the same moment
	hunt.begin("", func(): return Vector3(0, 1, p.global_position.z - 3.0), [], {"manual": true, "kind": "feast", "blind": true, "turning": true, "noise": Vector2(4.6, 6.8), "hush": Vector2(2.2, 3.2), "grace": 0.75})
	var look_ := func(q: bool):
		if not is_instance_valid(t): return
		t.mood = "look" if q else "eat"
		if lids.shut:
			_feast_to(-60.0 if q else 3.0, 0.03 if q else 0.4)
			if q: Snd.sfx("s_chairs", Vector3.INF, 0 if t.get_meta("looked", 0) == 0 else -11)
			t.set_meta("looked", 1)
	hunt.turned.connect(look_)
	hunt.flip(true)
	p.shake(0.25)
	hud.need("h_feast")
	await wait(1.3)
	await say("DB_08")
	hunt.flip(false)
	hunt.manual = false
	hunt._left = 5.5
	Snd.beds({"cloth_wind": 0.8, "under_floor": 1.0}, 2.5)                 # the silence has done its work; without this the long walk was as good as mute (-38 LUFS)
	p.frozen = false
	p.can_run = false
	p.speed_scale = 0.85
	var safe := [Vector3(0, 0.05, -1.6)]
	hunt.back = func():
		t.mood = "eat"
		p.put(safe[0], 0.0)
	_walk_to([Vector3(0, 0, -5.0), Vector3(0, 0, -11.0), Vector3(-0.3, 0, -15.9), Vector3(-1.0, 0, -16.5)], "h_feast")
	var called := false
	while p.global_position.distance_to(Vector3(-1.0, p.global_position.y, -17.0)) > 1.6:
		await tick
		if p.global_position.z < -5.5:
			hud.met()
			safe[0] = Vector3(0, 0.05, -5.0 if p.global_position.z > -11.0 else -10.5)
		if not called and p.global_position.z < -6.5 and not hunt.quiet:
			called = true
			say("DB_04")
			get_tree().create_timer(5.0, false).timeout.connect(func(): if scene == "c2_tent" and hunt.on: hud.help("h_card", 7.0))
	_arrived()
	hint = "h_card"
	spot("seat_card", Place.box(-1.50, 0.40, -17.6, 0.5, 0.34, 0.5), "look", 2.2)
	await use("seat_card")
	t.cool("seat_card")
	hint = ""
	hunt.turned.disconnect(look_)
	hunt.end()
	hud.met()
	busy = true
	p.frozen = true
	if lids.shut: lids.put(false)
	t.mood = "eat"
	await inspect("myname_item", ["DB_10"])
	hud.done("DT_25")
	# his own: one chair is free between them
	var kin: Array = []
	for i in 4:
		var q: Array = t.data.family[i]
		var who_: Person = lids.ghost(["dad", "mum", "tham", "ti"][i], Vector3(q[0], 0, -q[1]), atan2(-cos(q[2]), sin(q[2])), "sit", 1.0, {"near": 5.0, "far": 26.0})
		who_.stare = true
		who_.stare_pace = 9.0
		kin.append(who_)
	busy = false
	await p.look_to(Vector3(-2.25, 0.95, -17.6), 0.7)
	await say("DB_13")
	await shut_eyes("h_eyes", 9.0)
	await wait(0.8)
	for q in kin: q.watch = p
	Snd.sfx("bamboo_groan", Vector3(-2, 1, -17), 0)
	await say("DB_15")
	p.look_to(Vector3(0.1, 1.15, -10.0), 1.0)
	await wait(0.8)
	t.mood = "look"
	_feast_to(-60.0, 0.03)
	Snd.sfx("bamboo_groan", Vector3(0, 2, -14), 4)
	p.shake(0.3)
	await wait(1.0)
	await open_eyes("h_open", 6.0)
	await say("DB_16")
	t.power = 0.6
	lids.turned.disconnect(hear_)
	p.frozen = false
	p.speed_scale = 1.0
	# the altar at the end: two photographs among the gifts
	hud.add_task("DT_04")
	_walk_to([Vector3(-0.3, 0, -16.6), Vector3(-0.1, 0, -18.4)], "h_long")
	while p.global_position.z > -17.6 or absf(p.global_position.x) > 1.4: await tick
	_arrived()
	hint = "h_long"
	spot("frames", Place.box(0, 0.85, -19.5, 1.5, 0.5, 0.5), "look", 1.9)
	await use("frames")
	t.cool("frames")
	busy = true
	p.frozen = true
	await p.look_to(Vector3(0, 1.0, -19.5), 0.6)
	p.zoom(38, 1.0)
	await say("DN_08")
	await say("DN_09")
	p.zoom(62, 0.4)
	hud.done("DT_04")
	await say("DB_17")
	hud.add_task("DT_26")
	p.frozen = false
	busy = false
	var fire := func():
		while scene == "c2_tent" and is_instance_valid(t) and t.power > 0.1:
			Snd.sfx("spark", Vector3(0, 1.1, -19.9), -8)
			await wait(0.55)
	fire.call()
	hint = ""
	spot("candles", Place.box(0, 1.0, -19.8, 2.3, 0.5, 0.5), "blow_", 2.1)
	await use("candles")
	t.cool("candles")
	hud.done("DT_26")
	busy = true
	p.frozen = true
	lids.stop()
	Snd.sfx("blow", p.cam.global_position, 4)
	await wait(0.35)
	busy = false
## The guests in the ink of his shut eyes: black, seen over the tables, and their eyes as two dots.
func _feast_ink(t: Tent) -> void:
	var k := 0
	for q in t.crowd.get_children():
		if not q is MultiMeshInstance3D: continue
		if k < 3: q.material_override = lids.ink({"near": 7.0, "far": 24.0})
		else:
			q.material_override.no_depth_test = true
			q.material_override.render_priority = 2
		k += 1
## A name stands on every table; open eyes can read it.
func _name_cards(t: Tent, to: Node3D) -> void:
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.62, 0.07, 0.05)
	paper.roughness = 1.0
	for i in 12:
		var x: float = [-2.30, 2.30][i % 2]
		var at_ := Vector3(x - 0.66 * signf(x), 0.80, -t.data.rows[i / 2] + 0.25)
		var c := MeshInstance3D.new()
		c.mesh = BoxMesh.new()
		c.mesh.size = Vector3(0.46, 0.20, 0.012)
		c.material_override = paper
		to.add_child(c)
		c.position = at_ + Vector3(0, 0.10, 0)
		var l := Label3D.new()
		l.text = Lang.ui("t_card_%d" % i)
		l.font_size = 56
		l.pixel_size = 0.0015
		l.outline_size = 0
		l.modulate = Color(1.0, 0.86, 0.45)
		c.add_child(l)
		l.position.z = 0.009
		c.rotation.y = 0.5 * -signf(x) * -1.0
	var mine := t.add_item("myname_item", Vector3(-1.50, 0.485, -17.6), Vector3(-PI / 2, 0, PI / 2))
	mine.name = "my_card"

# ---------- 23. the lamps go out ----------
func _c2_eyes() -> void:
	var t := _tent(-18.4, 0.3)
	if t.crowd == null:
		t.seat_guests(t, -1)
		_feast_on(t)
		hud.fade(1, 0)
		hud.fade(0, 0.8)
	p.put(Vector3(0.3, 0.05, -18.5), 0.0)
	busy = true
	p.frozen = true
	for q in ["glare_l", "glare_r"]: (t.find(q) as Node3D).visible = false
	if is_instance_valid(t.crowd): t.crowd.visible = false
	t.mood = "still"
	_feast_to(-60.0, 0.03)
	Snd.sfx("s_dark", Vector3.INF, 2)
	t.power = 0.0
	Snd.hold_breath(0.0, 0.05)
	await wait(1.6)
	await say("DC_12")
	Snd.sfx("breath_ear", p.cam.global_position + p.global_basis.x * 0.3, 3)
	await say("DC_02")
	await say("DC_03")
	await say("DC_04")
	# they are behind him: on the back wall before his eyes their shadows wake up, one after the other. He may turn round whenever he dares
	t.haunt([])
	t.mood = "dark"
	t.prowl = 0.0
	t.woken = 0.0
	t.pack.position = Vector3(0.3, 0, -15.0)
	var purr := Snd.src("purr_big", t.pack, Vector3(0, 0.8, 0), 3.0, 3.0)
	busy = false
	var behind_ := func() -> bool: return absf(wrapf(p.rotation.y, -PI, PI)) > 1.7
	var i := 0
	var next := 0.5
	var t_ := 0.0
	step = "search"
	while not behind_.call() and t_ < 11.0:
		var dt: float = await tick
		t_ += dt
		next -= dt
		if next < 0.0 and i < 6:
			next = 0.62
			Snd.sfx("cat_tread", Vector3(-3.0 + 1.2 * i, 0.5, -12.0 - 1.1 * i), 4 + i)
			create_tween().tween_property(t, "woken", (i + 1) / 6.0, 0.4)
			if i == 3: Snd.sfx("s_eyes_open", Vector3.INF, 0)
			i += 1
		if t_ > 4.6 and not hud.asks("h_turn"): hud.need("h_turn")
	step = ""
	hud.met()
	busy = true
	p.look_to(Vector3(0.2, 1.3, -12.0), 0.35)
	t.woken = 1.0
	t.prowl = 0.95
	t.power = 0.8
	await wait(0.25)
	Snd.sfx("s_swarm", Vector3.INF, 2)
	p.shake(0.8)
	main.pulse(1.0)
	await wait(0.9)
	t.mood = "still"
	t.rush = 1.0
	say("DC_11")
	flight_music(true)
	await p.look_to(Vector3(2.6, 1.2, -20.6), 0.35)
	busy = false
	p.frozen = false
	p.can_run = true
	p.speed_scale = 1.0
	p.zoom(76, 0.3)
	hud.need("h_flee")
	Snd.beds({"heart": 0.7, "breath_flee": 0.9}, 0.2)
	fleeing = true
	var mine := t.lamp(Vector3(2.9, 1.5, -21.0), Color(1.0, 0.50, 0.30), 1.6, 5.0, false)
	_walk_to([Vector3(2.15, 0, -18.7), Vector3(2.6, 0, -20.3), Vector3(3.15, 0, -21.4), Vector3(3.15, 0, -23.4)], "h_flee")
	var left := 7.0
	while p.global_position.z > -22.4:
		var dt: float = await tick
		left -= dt
		flight(smoothstep(6.0, 1.5, left), dt)
		mine.light_energy = 1.6 * (0.85 + 0.15 * sin(left * 11.0))
		if left < 0.0:
			flight_music(false)
			main.screen.set_shader_parameter("flee", 0.0)
			await _dragged(func(d: float) -> Array: return [p.global_position + Vector3(0, 0, minf(d, 6.0)), Vector3(0, 0, -1)], t.shades, "d_swarm")
			p.put(Vector3(0.3, 0.05, -18.5), PI)
			hud.fade(0, 0.3)
			flight_music(true)
			left = 9.0
	fleeing = false
	_arrived()
	hud.met()
	if is_instance_valid(purr): purr.queue_free()
	busy = true
	p.frozen = true
	p.zoom(62, 0.05)
	await hud.fade(1, 0.05)
	flight_music(false)
	main.screen.set_shader_parameter("flee", 0.0)
	Snd.silence()
	busy = false

# ---------- 23b. he writes it once more ----------
## The maze (maze.gd): the way through is the two characters of the blackboard, stroke by stroke. Whoever stops or goes astray is caught, dragged away, and begins with the first stroke.
func _c2_maze() -> void:
	hud.fade(1, 0)
	var m: Maze = main.open("maze")
	hud.add_child(m.slate)
	hud.move_child(m.slate, 1)
	m.slate.modulate.a = 0.0
	has_phone = false
	Snd.silence()
	Snd.room(0.03, 0.4)
	hunt.deaths = 0
	p.frozen = true
	m.bright = 0.0
	await wait(0.5)
	hud.fade(0, 0.3)
	Snd.sfx("lamp_hood", Vector3.INF, 0)
	create_tween().tween_property(m, "bright", 1.0, 0.8)
	await say("DM_01")
	create_tween().tween_property(m.slate, "modulate:a", 1.0, 0.5)
	Snd.sfx("chalk", Vector3.INF, 0)
	await say("DM_02")
	hud.need("h_maze")
	var feet := Snd.src("swarm_run", m, Vector3.ZERO, 4.0, 3.0)
	var at_ := [0, false]                                             # a stroke is whole; he went through a wrong black cloth
	m.wrote.connect(func(n_: int): at_[0] = n_)
	m.strayed.connect(func(): at_[1] = true)
	var told := false
	var beat := 0.0
	var run_ := 0.0
	var leap := 5.0
	var out := 9.0                                                     # until the lights fail the next time
	# they are heard before they are seen, and then he runs
	p.look_to(m.spot(0, 0.3) - (m.spot(0, 3.0) - m.spot(0, 0.3)) + Vector3.UP, 0.5)
	Snd.sfx("s_pounce", p.global_position + p.global_basis.z * 5.0, 4)
	p.shake(0.5)
	await wait(0.6)
	p.look_to(m.spot(0, 4.0) + Vector3.UP * 1.3, 0.35)
	await wait(0.35)
	p.frozen = false
	p.can_run = true
	p.speed_scale = 1.0
	p.zoom(76, 0.35)
	Snd.beds({"heart": 0.7, "breath_flee": 0.9}, 0.2)
	flight_music(true)
	fleeing = true
	m.gap = 9.0
	m.hang = 5.0
	m.begin_again()
	m.running = true
	_walk_to(m.rest(), "h_maze")
	while true:
		var dt: float = await tick
		if route.is_empty(): route = m.rest()
		var rise := m.now / 17.0                                     # with every stroke the burial is in more of a hurry
		m.hang = lerpf(5.0, 2.6, rise) + 0.4 * hunt.deaths
		var close := smoothstep(7.5, 1.2, m.behind)
		flight(maxf(close, 0.25 + 0.5 * rise), dt)
		for a in _flight: if is_instance_valid(a): a.pitch_scale = move_toward(a.pitch_scale, 1.0 + 0.10 * rise, dt * 0.05)
		if is_instance_valid(feet) and not m._trail.is_empty(): feet.global_position = m.trail_at(m.behind + 0.5)[0] + Vector3.UP * 0.5
		Mood.trip = move_toward(Mood.trip, 0.20 * close, dt * 0.4)
		var fast := Vector2(p.velocity.x, p.velocity.z).length()
		run_ += dt
		p.roll = 0.022 * sin(run_ * 8.2) * clampf(fast / 3.4, 0.0, 1.0)
		beat -= dt
		if beat < 0.0:
			beat = lerpf(0.72, 0.34, close)
			main.pulse(0.35 + 0.5 * close)
			p.shake(0.06 + 0.16 * close)
		leap -= dt
		if leap < 0.0 and not m._trail.is_empty():                   # one of them jumps, and tears the cloth where he has just been
			leap = randf_range(3.4, 5.6)
			Snd.sfx("s_pounce", m.trail_at(m.behind * 0.6)[0] + Vector3.UP, 1)
			p.shake(0.5)
		out -= dt
		if out < 0.0:                                                 # every lantern ducks, and when they burn again all the shadows are nearer
			out = randf_range(8.0, 12.0)
			m.bright = 0.08
			Snd.sfx("lamp_hood", Vector3.INF, 2)
			create_tween().tween_property(m, "bright", 1.0, 0.5).set_delay(0.28)
		if m.lost > 5.0 and not told:
			told = true
			say("DM_05")
		if m.behind < 0.75:
			flight_music(false)
			main.screen.set_shader_parameter("flee", 0.0)
			p.roll = 0.0
			hunt.deaths += 1
			await _dragged(m.trail_at, m.shades, "d_maze", m)
			m.gap = minf(15.0, 9.0 + 1.5 * hunt.deaths)
			m.ease_ = pow(0.85, hunt.deaths)
			m.sure = minf(1.0, hunt.deaths * 0.5)
			m.begin_again()
			p.put(m.spot(0, 0.3) + Vector3.UP * 0.05, m.yaw_of(0, 0.0))
			at_[0] = 0                                           # not a new list: the signals write into this one
			at_[1] = false
			told = false
			hud.fade(0, 0.4)
			flight_music(true)
			m.running = true
			_walk_to(m.rest(), "h_maze")
			hud.help("h_hand", 8.0)
			continue
		if at_[0] > 0:
			var n_: int = at_[0]
			at_[0] = 0
			calm_for = 0.0
			Snd.sfx("chalk", Vector3.INF, 2)
			if n_ == m.strokes.size(): break
			if n_ == 2: hud.met()
			if m.joined(n_ - 1): m.turn_to(n_)
			else: await _lift(m, n_)
			route = m.rest()
			if n_ == 7: say("DM_03")
			if n_ == 11: say("DC_11")
		elif at_[1]:
			at_[1] = false
			await _lift(m, m.now)
			route = m.rest()
			if not told:
				told = true
				say("DM_06")
	fleeing = false
	_arrived()
	hud.met()
	m.running = false
	Mood.trip = 0.0
	p.roll = 0.0
	p.zoom(62, 0.05)
	main.screen.set_shader_parameter("flee", 0.0)
	Snd.beds({}, 0.1)
	await _written(m, _flight.duplicate(), feet)
	flight_music(false)
## The chalk leaves the board: through the black cloth, and out where stroke n_ begins.
func _lift(m: Maze, n_: int) -> void:
	m.running = false
	p.frozen = true
	Snd.sfx("s_lift", Vector3.INF, 0)
	await hud.fade(1, 0.10)
	m.turn_to(n_)
	m._trail.clear()
	m.behind = maxf(m.behind, 5.5)
	m._slow = -0.8
	p.put(m.spot(n_, 0.3) + Vector3.UP * 0.05, m.yaw_of(n_, 0.0))
	await wait(0.12)
	p.frozen = false
	m.running = true
	hud.fade(0, 0.16)
## They have him: he goes down, lies there for one breath, and something takes his ankles. `path`: metres back -> [place, which way he had come].
func _dragged(path: Callable, ring: Variant, text: String, m: Maze = null) -> void:
	hunt.dying = true
	if m: m.running = false
	p.frozen = true
	p.still = true
	hud.tip.visible = false
	var eye := Camera3D.new()
	eye.cull_mask = p.cam.cull_mask
	eye.near = 0.03
	eye.far = 60
	eye.fov = p.cam.fov
	room.add_child(eye)
	eye.global_transform = p.cam.global_transform
	eye.make_current()
	var from := eye.global_position
	var yaw := p.rotation.y
	var tilt := p.cam.rotation.x
	var fwd := -p.global_basis.z
	var free := room.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + fwd * 1.1, 1, [p.get_rid()])).is_empty()
	var low := Vector3(from.x, p.global_position.y + 0.17, from.z) + fwd * (0.75 if free else 0.0)
	Snd.sfx("s_trip", Vector3.INF, 2)
	await quick(0.0, 1.0, 0.44, func(k: float):
		var e := k * k
		eye.global_position = from.lerp(low, k) * Vector3(1, 0, 1) + Vector3.UP * lerpf(from.y, low.y, e)
		eye.rotation = Vector3(lerpf(tilt, 0.10, e) - 0.55 * sin(k * PI), yaw + 0.22 * e, 0.85 * e))
	Snd.sfx("body_fall", Vector3.INF, 2)
	main.pulse(1.0)
	quick(1.0, 0.0, 0.35, func(k: float): if is_instance_valid(eye): eye.h_offset = 0.03 * k * sin(k * 40.0); eye.v_offset = 0.05 * k * sin(k * 33.0))
	# they stand round him and look
	var n_: int = ring.multimesh.instance_count
	var close := func(c: Vector3, k: float):
		for i in n_:
			var a := i * 2.39996
			var r := lerpf(3.4, 0.55, k) + 2.2 * fmod(i * 0.618, 1.0)
			var at_ := Vector3(c.x + cos(a) * r, 0.0, c.z + sin(a) * r)
			var to := ((c - at_) * Vector3(1, 0, 1)).normalized()
			ring.lay(i, at_, to.cross(Vector3.UP), Vector3.UP, 0.55 + 0.5 * fmod(i * 0.37, 1.0))
			ring.be(i, [Shades.LOOK, Shades.BACK, Shades.SIT, Shades.LOOK][i % 4], fmod(i * 0.21, 1.0), 1.0, 0.95)
	await quick(0.0, 0.55, 0.9, func(k: float): close.call(low, k))
	Snd.sfx("s_drag", Vector3.INF, 2)
	var nails: Array = []
	var t := 0.0
	var gone := 0.0
	while t < 2.5:
		var dt: float = await tick
		t += dt
		gone += dt * (0.6 + 3.4 * smoothstep(0.15, 1.3, t)) * (1.0 - 0.55 * float(t > 0.75 and t < 0.95))          # it pulls, it takes a better grip, it pulls
		var q: Array = path.call(gone)
		var c: Vector3 = q[0]
		eye.global_position = Vector3(c.x, low.y + 0.03 * absf(sin(t * 13.0)), c.z) + Basis(Vector3.UP, yaw) * Vector3(0.05 * sin(t * 7.0), 0, 0)
		eye.rotation = Vector3(0.10 + 0.05 * sin(t * 9.0), lerp_angle(eye.rotation.y, atan2(-q[1].x, -q[1].z), minf(1.0, dt * 4.0)), 0.85 - 0.45 * sin(t * 4.5))
		close.call(c, 0.45 + 0.5 * smoothstep(1.5, 2.5, t))
		if gone > nails.size() * 0.16 and nails.size() < 50:                 # ten nails through the earth
			for x in [-0.30, 0.34]:
				var s := MeshInstance3D.new()
				s.mesh = QuadMesh.new()
				s.mesh.size = Vector2(0.20, 0.24)
				s.mesh.orientation = PlaneMesh.FACE_Y
				s.material_override = Place.surface("p_chalkline")
				s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				room.add_child(s)
				var b := Basis(Vector3.UP, atan2(-q[1].x, -q[1].z))
				s.transform = Transform3D(b * Basis(Vector3.UP, PI / 2), Vector3(c.x, 0.022, c.z) + b * Vector3(x + randf_range(-0.03, 0.03), 0, -0.55))
				nails.append(s)
	hud.fade(1, 0.12)
	await wait(0.16)
	Snd.hold_breath(0.0, 0.05)
	for s in nails: s.queue_free()
	eye.queue_free()
	p.cam.make_current()
	for i in n_: ring.hide_(i)
	await wait(0.8)
	hud.small.modulate.a = 1.0
	hud.small.text = Lang.ui(text)
	var left := 2.3
	_skip = false
	while left > 0.0: left -= await tick
	hud.small.text = ""
	hud.tip.visible = true
	p.still = false
	p.frozen = false
	p.velocity = Vector3.ZERO
	Snd.sing(1.5)
	hunt.dying = false
## Seen from above: what his feet have written.
func _written(m: Maze, band: Array, feet: Node) -> void:
	busy = true
	p.frozen = true
	for a in band: if is_instance_valid(a): create_tween().tween_property(a, "volume_db", -60.0, 0.06)
	if is_instance_valid(feet): feet.queue_free()
	await hud.fade(1, 0.05)
	m.slate.visible = false
	m.from_above()
	m._hand.visible = false
	for b_ in m._black: b_.visible = false
	var ring := m.shades
	var g := RandomNumberGenerator.new()
	g.seed = 5
	for i in ring.multimesh.instance_count:                            # all of them, in the ways he did not take, looking at it
		var e: Array = m.data.edges[g.randi() % m.data.edges.size()]
		while e[4]: e = m.data.edges[g.randi() % m.data.edges.size()]
		var at_ := Vector3(lerpf(e[0], e[2], g.randf()), 0.3, lerpf(e[1], e[3], g.randf()))
		ring.lay(i, at_, Vector3.LEFT, Vector3.FORWARD, g.randf_range(2.4, 4.4))
		ring.be(i, [Shades.LOOK, Shades.SIT, Shades.FACE][i % 3], g.randf(), 1.0, 0.95)
	main.fine(true)
	Snd.sfx("s_written", Vector3.INF, 0)
	hud.fade(0, 0.7)
	var end_ := m.spot(17, 7.0)
	await cut([{"a": end_ + Vector3(0, 3.0, 0.3), "b": Vector3(0.3, 58.0, 0.9), "at": end_, "to": Vector3(0.3, 0.0, 0.0), "t": 6.5, "say": "DM_04"},
		{"a": Vector3(0.3, 58.0, 0.9), "b": Vector3(0.3, 60.0, 0.9), "at": Vector3(0.3, 0, 0), "t": 2.2}])
	Snd.sfx("near_drum", Vector3.INF, 4)
	await hud.fade(1, 0.05)
	main.fine(false)
	Snd.silence()
	busy = false

# ---------- 24. hold the door ----------
const LEAN := {"bar_front": [Vector3(1.02, 0.80, -0.20), Vector3(0.10, 0, 1.50)], "bar_win0": [Vector3(-2.66, 0.74, -0.18), Vector3(0.10, 0, 1.48)], "bar_win1": [Vector3(2.12, 0.74, -0.18), Vector3(0.10, 0, -1.50)], "bar_side": [Vector3(4.56, 0.66, -3.02), Vector3(1.48, 0, 0)]}
func _home2(lit: bool) -> House:
	var h := _house("night")
	h.light("lamp_table", lit, 0.9)
	for q: String in LEAN:
		var b := h.find(q)
		if not b.has_meta("home"): b.set_meta("home", b.transform)
		b.visible = true
		b.position = LEAN[q][0]
		b.rotation = LEAN[q][1]
		h.barred[q.trim_prefix("bar_")] = false
	bowls(4)
	h.moon = 0.12
	for q in ["mat_down", "blanket_down", "pillow"]: h.vis(q, true)
	h.vis("mat_roll", false)
	h.vis("scratches", false)
	h.vis("scratches_door", false)
	for q in _marks: if is_instance_valid(q): q.queue_free()
	_marks.clear()
	for q in [Vector3(0.30, 0.24, -0.075), Vector3(4.60, 0.24, -3.55)]:
		var s := _item("seal_item")
		h.add_child(s)
		s.position = q
		s.rotation = Vector3(0, PI if q.x < 1.0 else -PI / 2, 0.12)
		s.scale = Vector3.ONE * 1.5
		_marks.append(s)
	Mood.night = 0.92
	return h
var _marks: Array = []
## One place after the other bends inwards; he has so many seconds to push its bar home.
func _brace(h: House, where: String, at_: Vector3, secs: float) -> void:
	var node := "bar_" + where
	h.band_place = at_ + (Vector3(0, 0, 1.3) if where != "side" else Vector3(1.3, 0, 0))
	h.glow = 1.3
	Snd.hold_breath(0.0, 0.1)
	_outside_cat(h, at_, where)
	var crumbs := h.particles(Color(0.75, 0.62, 0.45, 0.8), 16, 0.7, at_, Vector3(0.05, 0.25, 0.30) if where == "side" else Vector3(0.30, 0.25, 0.05), 0.014, true)
	var in_ := [false]
	var arm := func():
		var e := spot("brace", AABB(at_ - Vector3(0.45, 0.45, 0.45), Vector3(0.9, 0.9, 0.9)), "bar", 1.5)
		e["name"] = n(node)
		on("brace", func():
			in_[0] = true
			off("brace"))
	arm.call()
	hint = "h_brace"
	hud.need("h_brace")
	step = "brace"
	var left := secs
	var claw := 0.0
	var knock := 3.0
	while not in_[0]:
		var dt: float = await tick
		left -= dt
		claw -= dt
		knock -= dt
		var k := 1.0 - clampf(left / secs, 0.0, 1.0)
		if claw <= 0.0:                                                 # four nails, a pause, four nails: always from there
			claw = lerpf(1.25, 0.62, k)
			Snd.sfx("scratch", at_, 7.0 + 3.0 * k)
			h.glow = 1.7
			glide(h, "glow", 1.0, 0.4)
			if is_instance_valid(_prowler): _prowler.paw = 1.0
			if is_instance_valid(_prowler): create_tween().tween_property(_prowler, "paw", 0.35, 0.3)
		if knock <= 0.0:
			knock = lerpf(2.6, 1.1, k)
			Snd.sfx("door_bends", at_, lerpf(-2.0, 6.0, k))
			p.shake(0.05 + 0.15 * k)
		lids.fear = k * 0.7
		if left <= 0.0:
			off("brace")
			hunt.deaths += 1
			if lids.shut: lids.put(false, true)
			await _death("cat")
			p.put(Vector3(0, 0.17, -2.9), 0.0)
			left = secs + 3.0 * hunt.deaths
			arm.call()
	step = ""
	hint = ""
	hud.met()
	lids.fear = 0.0
	if is_instance_valid(crumbs): crumbs.queue_free()
	var b := h.find(node)
	b.transform = b.get_meta("home")
	h.barred[where] = true
	Snd.sfx("bar_in", at_, 5)
	p.shake(0.2)
	Snd.sfx("giant_voice", at_ + (Vector3(0, 0, 1) if where != "side" else Vector3(1, 0, 0)), -2)
var _prowler: Beast
## It stands outside, where it scratches; only shut eyes see it.
func _outside_cat(_h: House, at_: Vector3, where: String) -> void:
	if not is_instance_valid(_prowler):
		_prowler = lids.ghost("cat", at_, 0.0, "stand", 1.45, {"near": 9.0, "far": 22.0})
		_prowler.open = 0.3
	_prowler.global_position = at_ * Vector3(1, 0, 1) + (Vector3(0, -0.1, 1.35) if where != "side" else Vector3(1.35, -0.1, 0))
	_prowler.rotation.y = PI if where != "side" else -PI / 2
	_prowler.pose = "stand"
	_prowler.watch = p
func _c2_held() -> void:
	hud.fade(1, 0)
	var h := _home2(false)
	p.sit(Vector3(-0.72, 0.42, -3.55), PI, false, 1.2, 0.0)
	h.moon = 0.55
	h.leak = Color(0.95, 0.72, 0.16)
	h.red.light_color = Color(0.95, 0.74, 0.25)
	lids.begin(h, {"near": 2.4, "far": 26.0})
	Snd.sfx("wake_gasp", Vector3.INF, -3)
	hud.hear("DS_06", 2.5)
	await wait(1.1)
	hud.fade(0, 1.2)
	p.shake(0.4)
	await wait(0.8)
	await say("DD_01")
	p.can_rise = true
	step = "rise"
	while p.seat != Vector3.INF: await tick
	step = ""
	# it goes once round the house: its light comes in at every crack, and its feet can be followed by ear
	p.frozen = true
	_outside_cat(h, Vector3(0, 0, 2), "front")
	var tread := [0.0]
	var go_ := func(a: float, b: float, sec: float): await quick(a, b, sec, func(u: float):
		h.band_place = House.on_round(u)
		if is_instance_valid(_prowler):
			_prowler.face_to(h.band_place)
			_prowler.global_position = h.band_place * Vector3(1, 0, 1)
			_prowler.pose = "walk"
			_prowler.afoot = true
		if int(u * 34.0) != int(tread[0]):
			tread[0] = u * 34.0
			Snd.sfx("cat_tread", h.band_place, 7, 0.85))
	h.glow = 1.3
	p.look_to(Vector3(0, 1.2, 0), 0.8)
	go_.call(0.05, 0.62, 6.0)
	await wait(1.2)
	await say("DN_10")
	await shut_eyes("h_eyes", 5.0)
	p.look_to(Vector3(4.6, 1.3, -3.7), 1.2)
	await wait(2.2)
	await open_eyes("h_open", 3.0)
	await say("DN_11")
	h.glow = 0.4
	hud.task(["DT_20"])
	p.frozen = false
	p.can_run = true
	await _brace(h, "win0", Vector3(-3.4, 1.15, -0.25), 14.0)
	await say("DN_30")                                                       # every bar that is in will hold; it looks for the next hole
	await go_.call(0.95, 0.42, 2.6)
	await _brace(h, "side", Vector3(4.45, 1.0, -3.72), 11.0)
	# a paw, where the bar is not quite home
	p.frozen = true
	busy = true
	if lids.shut: lids.put(false, true)
	var paw := Beast.make("cat", 1.5)
	h.add_child(paw)
	paw.position = Vector3(5.75, -0.25, -3.72)
	paw.rotation.y = -PI / 2
	paw.pose = "pounce"
	paw.paw = 1.0
	h.door("side", true, 0.08, "")
	h.leaf.side.body.collision_layer = 1
	Snd.sfx("s_paw", Vector3(4.6, 1.0, -3.7), 4)
	p.shake(0.9)
	p.look_to(Vector3(4.9, 1.15, -3.72), 0.14)
	create_tween().tween_property(p, "global_position", p.global_position + Vector3(-0.55, 0, 0), 0.18)
	create_tween().tween_property(paw, "position:x", 5.25, 0.12)
	paw.watch = p
	paw.open = 0.9
	await wait(1.15)
	create_tween().tween_property(paw, "position:x", 6.3, 0.25)
	await wait(0.16)
	h.door("side", false, 0.12, "")
	Snd.sfx("door_slam", Vector3(4.6, 1, -3.7), 3)
	await wait(0.3)
	paw.queue_free()
	p.frozen = false
	busy = false
	# it tries the first window once more, and that one holds: then it is at the front door
	_outside_cat(h, Vector3(-3.4, 1.15, -0.25), "win0")
	for i in 2:
		Snd.sfx("scratch", Vector3(-3.4, 1.15, -0.25), 7)
		await wait(0.9)
	Snd.sfx("block", Vector3(-3.4, 1.15, -0.25), 3)
	await say("DN_12")
	await _brace(h, "front", Vector3(0, 1.1, -0.22), 10.0)
	hud.done("DT_20")
	if is_instance_valid(_prowler): _prowler.visible = false
	h.glow = 0.0
	await wait(1.6)                                                          # nothing. Then over his head
	Snd.sfx("roof_tread", Vector3(0, 3.0, -1.0), 6)
	p.look_to(Vector3(0.2, 3.4, -2.4), 1.0)
	await wait(0.9)
	Snd.sfx("roof_tread", Vector3(0.4, 3.2, -2.6), 6)
	await say("DN_13")
	await say("DD_12")
	Snd.sing(2.0)

# ---------- 25. fourteen letters ----------
## It walks about over the tiles. While it walks he may walk; when it stands it listens down into the room, and looks for light.
func _roof(h: House) -> void:
	var at_ := Vector3(0.5, 3.3, -2.5)
	var me := scene
	var t := 0.0
	var dust := h.particles(Color(0.7, 0.6, 0.45, 0.5), 14, 1.1, Vector3.ZERO, Vector3(0.25, 0.02, 0.25), 0.012, true)
	var cat := lids.ghost("cat", at_, 0.0, "stalk", 1.25, {"near": 8.0, "far": 20.0}) as Beast
	cat.watch = p
	cat.afoot = true
	while scene == me and roofed and is_instance_valid(h):
		var dt: float = await tick
		if held != null or hud.choosing or filming or busy: continue
		t += dt
		var want := p.global_position + Vector3(1.3 * sin(t * 0.31), 0, 1.0 * cos(t * 0.23))
		at_ = at_.move_toward(Vector3(want.x, 3.3, clampf(want.z, -4.8, -0.6)), dt * 1.0)
		if is_instance_valid(cat):
			cat.face_to(at_ + (at_ - cat.global_position))
			cat.global_position = at_ + Vector3.DOWN * 0.1
		if is_instance_valid(dust): dust.global_position = at_ + Vector3.DOWN * 0.5
		if fmod(t, 0.9) < dt:
			Snd.sfx("roof_tread", at_, 3)
			if int(t / 0.9) % 3 == 0: Snd.sfx("grit", at_ + Vector3.DOWN * 1.6, 2)
	if is_instance_valid(dust): dust.queue_free()
var roofed := false
func _c2_letters() -> void:
	var fresh := not room is House
	if fresh: hud.fade(1, 0)
	var h := _home2(false)
	h.leak = Color(0.95, 0.72, 0.16)
	for q in LEAN: if q != "bar_win1": h.find(q).transform = h.find(q).get_meta("home")
	h.vis("lamp_table", true)
	if fresh:
		p.put(Vector3(1.6, 0.17, -1.2), PI * 0.75)
		hud.fade(0, 1.2)
	hud.task(["DT_07"])
	spot("lamp2", ["lamp_table"], "light_", 1.6)
	await use("lamp2")
	h.cool("lamp2")
	Snd.sfx("match", h.at("lamp_table"), 0)
	await wait(0.5)
	lamp_up(true)
	lids.begin(h, {"near": 2.4, "far": 22.0})
	var coc := lids.ghost("coc", Vector3(-2.15, 0.15, -2.62), 0.4, "sit", 0.62, {"near": 8.0, "far": 20.0}) as Beast        # somebody small keeps watch by the cradle
	coc.watch = p
	roofed = true
	_roof(h)
	p.can_run = false
	# one: the tin under Mum's bed
	spot("biscuit", Place.box(-3.62, 0.12, -3.62, 0.34, 0.24, 0.34), "take", 1.8)
	await use("biscuit")
	h.cool("biscuit")
	busy = true
	await say("DE_02")
	await inspect("l20_item", ["DE_03"])
	await inspect("l05_item", ["DE_09"], -1, "paper_small")
	hud.done("DT_07")
	await _film_chest(h)
	busy = false
	# two: the cradle
	hud.add_task("DT_10")
	hint = "n_x_cradle"
	var nest := h.find("cradle")
	var rock := func():
		var t := 0.0
		while scene == "c2_letters" and is_instance_valid(nest) and t < 90.0:
			t += await tick
			if is_instance_valid(nest): nest.rotation.z = 0.10 * sin(t * 1.9) * (0.0 if lids.shut else 1.0)
	rock.call()
	spot("x_cradle", Place.box(-2.55, 0.80, -2.05, 0.9, 0.5, 0.7), "look", 1.7)
	await use("x_cradle")
	h.cool("x_cradle")
	busy = true
	await inspect("l09_item", ["DE_15", "DE_16"], -1, "paper_small")
	hud.done("DT_10")
	await _film_child(h)
	busy = false
	# three: where she sat and wrote
	hud.add_task("DT_11")
	hint = "h_table"
	var last := prop("l14_item", Vector3(1.28, 0.935, -1.98), 0.4, "letters", "read_")
	last.rotation = Vector3(-PI / 2, 0.4, 0)
	await use("letters")
	h.cool("letters")
	last.queue_free()
	busy = true
	roofed = false
	if lids.shut: lids.put(false)
	await inspect("l12_item", ["DE_19", "DE_20"], -1, "paper_small")
	hud.done("DT_11")
	await _film_writer(h)
	# and the silence above him is not empty
	Snd.hold_breath(0.0, 0.1)
	await wait(1.4)
	Snd.sfx("s_near", p.cam.global_position + p.global_basis.z * 0.4, 5)
	p.shake(0.3)
	_dim(0.25)
	await say("DE_22")
	_dim(1.25)
	Snd.sing(3.0)
	busy = false
## What belongs to a film only, and the house as it was then.
func _then(h: House, lamp_at: Vector3, strong := 1.5) -> Node3D:
	var n_ := Node3D.new()
	h.add_child(n_)
	p.hand.visible = false
	_dim(0.0)
	main.screen.set_shader_parameter("faded", 1.0)
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.84, 0.60)
	o.light_energy = strong
	o.omni_range = 7.0
	o.shadow_enabled = true
	n_.add_child(o)
	o.global_position = lamp_at
	for q in ["mat_down", "blanket_down", "pillow"]: h.vis(q, false)
	return n_
func _now(h: House, n_: Node3D) -> void:
	n_.queue_free()
	main.screen.set_shader_parameter("faded", 0.0)
	_dim(1.25)
	for q in ["mat_down", "blanket_down", "pillow"]: h.vis(q, true)
func _actor(to: Node3D, kind: String, at_: Vector3, yaw: float, pose := "stand") -> Person:
	var q := Person.make(kind)
	to.add_child(q)
	q.global_position = at_
	q.rotation.y = yaw
	q.pose = pose
	return q
## Film 2: the chest.
func _film_chest(h: House) -> void:
	await hud.fade(1, 0.25)
	Snd.music("elegy", 0.5)
	var n_ := _then(h, Vector3(0.1, 1.5, -2.6))
	var chest := _item("chest_item")
	n_.add_child(chest)
	Place.dress(chest)
	chest.global_position = Vector3(-0.55, 0.16, -3.30)
	chest.rotation.y = 0.5
	var lid := _item("chestlid_item")
	chest.add_child(lid)
	lid.position = Vector3(0, 0.34, -0.20)
	lid.rotation.x = -1.2
	var book := _item("ledger_item")
	n_.add_child(book)
	book.global_position = Vector3(-0.15, 0.18, -2.95)
	book.rotation = Vector3(-PI / 2, 0.9, 0)
	var mum := _actor(n_, "mum", Vector3(-0.75, 0.15, -2.55), PI, "crouch")
	var dad := _actor(n_, "dad", Vector3(0.95, 0.15, -3.35), -PI / 2, "stand")
	dad.watch = mum
	hud.fade(0, 0.4)
	await cut([
		{"t": 4.0, "a": Vector3(1.5, 1.7, -0.9), "b": Vector3(1.1, 1.55, -1.1), "at": Vector3(-0.4, 0.6, -3.2), "fov": 52, "say": "DN_14", "hear": [[0.2, "trunk_open", Vector3(-0.5, 0.4, -3.3), 2.0], [1.4, "coins", Vector3(-0.5, 0.4, -3.3), 2.0], [2.6, "breath_low", Vector3(-0.7, 1.0, -2.5), 4.0]]},
		{"t": 3.6, "a": Vector3(-1.2, 0.75, -3.9), "b": Vector3(-1.1, 0.8, -3.8), "at": Vector3(0.9, 1.25, -3.2), "fov": 50, "say": "DE_10", "hear": [[0.9, "step_bare", Vector3(0.9, 0.2, -3.2), 6.0], [1.5, "step_bare", Vector3(0.7, 0.2, -3.2), 6.0], [2.2, "cough_old", Vector3(0.9, 1.3, -3.2), 0.0]], "do": func():
			dad.pose = "reach"
			Snd.sfx("thud", Vector3(0, 1, -3), 3, 1.1)},
		{"t": 4.2, "a": Vector3(0.35, 0.9, -2.0), "b": Vector3(0.0, 0.62, -2.5), "at": Vector3(-0.15, 0.2, -3.0), "fov": 44, "say": "DE_13", "hear": [[1.2, "page", Vector3(0, 0.3, -3), 5.0], [2.3, "page", Vector3(0, 0.3, -3), 3.0], [3.0, "gasp", Vector3(0.4, 1.0, -3), 0.0]], "do": func():
			dad.pose = "crouch"
			dad.watch = null
			Snd.sfx("page", Vector3(0, 0.3, -3), 6)}])
	await hud.fade(1, 0.2)
	Snd.music("", 1.0)
	_now(h, n_)
	hud.fade(0, 0.4)
## Film 3: the one who is not counted.
func _film_child(h: House) -> void:
	await hud.fade(1, 0.25)
	Snd.music("elegy", 0.5, 9.0)
	var n_ := _then(h, Vector3(-2.9, 1.7, -1.3), 1.3)
	_actor(n_, "tham", Vector3(-3.15, 0.15, -1.25), 2.4, "crouch")
	var coc := Beast.make("coc")
	n_.add_child(coc)
	coc.global_position = Vector3(-2.15, 0.15, -2.55)
	coc.rotation.y = -0.5
	coc.pose = "sit"
	coc.scale = Vector3.ONE * 0.62
	h.lamp(Vector3(-2.1, 0.9, -1.7), Color(1.0, 0.82, 0.58), 1.0, 2.2, false).reparent(n_)
	hud.fade(0, 0.4)
	await cut([
		{"t": 4.4, "a": Vector3(-1.95, 1.5, -0.55), "b": Vector3(-2.0, 1.35, -0.75), "at": Vector3(-2.7, 0.7, -2.1), "fov": 56, "say": "DN_15", "hear": [[0.3, "cough_kid", Vector3(-3.1, 0.7, -1.2), 2.0], [1.6, "bed_creak", Vector3(-3.0, 0.6, -1.5), 2.0], [2.6, "sniff", Vector3(-3.1, 0.7, -1.2), 6.0], [3.4, "scurry", Vector3(-2.1, 0.2, -2.5), 0.0]]},
		{"t": 4.6, "a": Vector3(-2.15, 0.62, -1.55), "b": Vector3(-2.15, 0.56, -1.75), "at": Vector3(-2.15, 0.45, -2.6), "fov": 54, "say": "DN_16", "hear": [[1.4, "scurry", Vector3(-2.1, 0.2, -2.5), 1.0, 1.1], [2.4, "laugh", Vector3(-3.1, 0.7, -1.2), -10.0, 1.25], [3.4, "nose", Vector3(-2.1, 0.5, -2.5), 5.0, 1.2]], "do": func():
			coc.watch_at = Vector3(-2.6, 0.7, -1.5)
			Snd.sfx("nose", Vector3(-2.15, 0.5, -2.5), 6, 1.2)}])
	await hud.fade(1, 0.2)
	Snd.music("", 1.0)
	_now(h, n_)
	hud.fade(0, 0.4)
## Film 4: who wrote.
func _film_writer(h: House) -> void:
	await hud.fade(1, 0.25)
	Snd.music("dig", 0.4, 8.0)
	var n_ := _then(h, Vector3(0.35, 1.55, -2.45), 1.2)
	h.vis("lamp_table", true)
	h.vis("lamp_table_flame", true)
	var cat := Beast.make("cat", 0.78)
	n_.add_child(cat)
	cat.global_position = Vector3(0.72, 0.15, -3.05)
	cat.rotation.y = 0.0
	cat.pose = "sit"
	cat.paw = 0.9
	cat.sk.set_bone_pose_scale(cat._rest["uarmL"][0], Vector3.ONE * 0.02)   # three legs
	cat.watch_at = Vector3(0.95, 0.9, -1.7)
	h.lamp(Vector3(0.55, 1.5, -1.75), Color(1.0, 0.80, 0.52), 1.3, 3.2, false).reparent(n_)
	var brush := _item("brush_item")
	cat.give(brush, "R", Vector3(0, -0.02, 0.03), Vector3(0.6, 0, 0))
	brush.scale = Vector3.ONE * 1.3
	var leafs := _item("letter_item")
	n_.add_child(leafs)
	leafs.global_position = Vector3(0.95, 0.935, -1.98)
	leafs.rotation = Vector3(-PI / 2, 0, 0)
	hud.fade(0, 0.4)
	await cut([
		{"t": 4.2, "a": Vector3(-0.35, 1.45, -1.25), "b": Vector3(-0.15, 1.4, -1.45), "at": Vector3(0.75, 1.02, -2.6), "fov": 54, "say": "DN_17", "hear": [[0.1, "match", Vector3(0.5, 1.2, -1.8), 0.0], [1.4, "purr", Vector3(0.7, 0.9, -2.9), 6.0], [3.0, "ink", Vector3(0.9, 1.0, -2.0), 3.0]], "run": func(k: float, dt: float):
			cat.paw = 0.75 + 0.2 * sin(k * 40.0)
			if fmod(k * 4.2, 0.9) < dt: Snd.sfx("pencil", Vector3(0.95, 1.0, -2.0), 3)},
		{"t": 4.2, "a": Vector3(0.95, 1.30, -1.42), "b": Vector3(0.95, 1.22, -1.55), "at": Vector3(0.90, 1.02, -2.1), "fov": 58, "say": "DN_18", "hear": [[0.3, "pencil", Vector3(0.95, 1.0, -2.0), 3.0], [1.2, "page", Vector3(0.95, 1.0, -2.0), 3.0], [2.0, "pencil", Vector3(0.95, 1.0, -2.0), 3.0], [2.8, "name_call", Vector3(0.0, 1.2, 2.0), -4.0]], "run": func(k: float, _dt: float): cat.paw = 0.75 + 0.2 * sin(k * 40.0)},
		{"t": 2.6, "a": Vector3(0.80, 1.28, -1.75), "b": Vector3(0.76, 1.28, -2.05), "at": Vector3(0.72, 1.20, -2.9), "fov": 34, "do": func():
			cat.paw = 0.2
			cat.watch_at = Vector3(0.78, 1.28, -1.6)
			Snd.music("", 0.1)
			Snd.hold_breath(0.0, 0.05)
			Snd.sfx("cat_song", Vector3(0.95, 1.3, -2.2), 0)}])
	await hud.fade(1, 0.1)
	h.vis("lamp_table_flame", false)
	h.vis("lamp_table", false)
	_now(h, n_)
	hud.fade(0, 0.5)

# ---------- 26. the lamp held high ----------
func _c2_marks() -> void:
	var fresh := not room is House
	if fresh: hud.fade(1, 0)
	var h := _home2(false)
	lamp_up(true)
	if fresh:
		p.put(Vector3(-0.35, 0.17, -1.9), -PI / 2)
		hud.fade(0, 1.2)
	hud.task(["DT_12"])
	await say("DF_01")
	await _two_letters()
	hud.done("DT_12")
	await say("DF_04")
	await wait(0.4)
	Snd.hold_breath(0.0, 0.2)
	Snd.sfx("scratch", Vector3(-1.65, 0.9, -2.6), 8)
	p.frozen = true
	await p.look_to(Vector3(-1.65, 1.0, -2.6), 0.9)
	h.vis("scratches", true)
	h.vis("scratches_door", true)
	for q in ["scratches", "scratches_door"]: (h.find(q).get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("cut", 1.0)
	h.held.set_meta("e", 0.45)
	var rest := _carry.position
	var lifting := [true]
	var lift := func():
		while lifting[0] and _carry and is_instance_valid(_carry):
			await tick
			if job.on and _carry and is_instance_valid(_carry):
				_carry.position = rest + Vector3(0, 0.10 * job.done, 0)
				h.held.set_meta("e", lerpf(0.45, 1.75, job.done))
	lift.call()
	await work("drag", {"paths": [Vector2.UP, Vector2.UP], "every": 0.5}, "lamp_flame", "w_high")
	lifting[0] = false
	h.held.set_meta("e", 1.75)
	h.held.omni_range = 6.5
	p.frozen = false
	await say("DF_06")
	hud.add_task("DT_13")
	hud.hear("DS_08", 3.5)
	_scratch_on(h)
	hint = "h_marks"
	await reach(Vector3(0, 0.17, -3.95), 0.9)
	hint = ""
	await say("DF_08")
	hud.done("DT_13")
	busy = true
	p.frozen = true
	await p.look_to(Vector3(0, 1.45, -5.2), 0.7)
	await say("DG_01")
	await wait(0.8)
	var fall := create_tween().set_parallel()
	fall.tween_property(h.find("photo_0"), "rotation:x", 1.50, 0.16).set_ease(Tween.EASE_IN)
	fall.tween_property(h.find("photo_0"), "position:y", 1.31, 0.16)
	fall.tween_property(h.find("photo_0"), "position:z", -5.10, 0.16)
	await wait(0.15)
	Snd.sfx("block", Vector3(0, 1.3, -5.1), 2)
	p.shake(0.15)
	await wait(1.0)
	Snd.music("elegy", 0.6)
	await inspect("backong_item", ["DG_03"])
	await _film_word(h)
	busy = false
	p.frozen = false
func _scratch_on(h: House) -> void:
	var z := -1.0
	while scene == "c2_marks" and z > -4.6 and is_instance_valid(h):        # one dry, near sound that walks before him to the altar
		Snd.sfx("scratch", Vector3(-1.5, 0.9, z), 7)
		var dust := h.particles(Color(0.75, 0.62, 0.45, 0.8), 12, 0.7, Vector3(-1.55, 0.9, z), Vector3(0.05, 0.2, 0.2), 0.014, true)
		get_tree().create_timer(1.4, false).timeout.connect(func(): if is_instance_valid(dust): dust.queue_free())
		z -= 0.9
		await wait(1.5)
	for i in 3:
		if scene != "c2_marks" or not is_instance_valid(h): return
		Snd.sfx("scratch", Vector3(0, 1.1, -5.3), 8)                         # and there it stays
		await wait(1.3)
## Film 5: Grandfather, his brush, and one stroke too many.
func _film_word(h: House) -> void:
	await hud.fade(1, 0.25)
	var n_ := _then(h, Vector3(0.45, 1.6, -2.3), 1.5)
	main.screen.set_shader_parameter("faded", 0.0)
	main.screen.set_shader_parameter("ink", 4.0)
	_actor(n_, "guard", Vector3(0.92, 0.0, -2.95), 0.0, "write").seat = 0.56
	var book := _item("ledger_item")
	n_.add_child(book)
	book.global_position = Vector3(0.92, 0.935, -2.15)
	book.rotation = Vector3(-PI / 2, PI, 0)
	var cats: Array = []
	for i in 4:
		var c := Beast.make("cat", 0.42)
		n_.add_child(c)
		c.global_position = Vector3(-1.1 + 0.62 * i, 0.15, -0.75)
		c.rotation.y = PI + 0.3 * (1.5 - i)
		c.pose = "sit"
		cats.append(c)
	h.vis("lamp_table", true)
	var paper_ := _paper(-3.6)
	Snd.silence(0.3)
	Snd.music("dig", 0.3)
	var every := func(name_: String, at_: Vector3, gap: float, db: float) -> Callable:     # a sound again and again while a picture stands
		var t := [0.05]
		return func(_k: float, dt: float):
			t[0] -= dt
			if t[0] <= 0.0:
				t[0] = gap
				Snd.sfx(name_, at_, db)
	hud.fade(0, 0.4)
	await cut([
		{"t": 5.0, "a": Vector3(-0.9, 1.6, -0.5), "b": Vector3(-0.5, 1.5, -0.8), "at": Vector3(0.9, 1.1, -2.6), "fov": 54, "say": "DN_19", "run": every.call("pencil", Vector3(0.9, 1, -2.2), 1.3, 5.0)},
		{"t": 5.0, "a": Vector3(0.75, 1.45, -1.55), "b": Vector3(0.85, 1.35, -1.75), "at": Vector3(0.92, 0.95, -2.2), "fov": 46, "say": "DN_20", "run": every.call("pencil", Vector3(0.9, 1, -2.2), 0.8, 8.0), "do": func(): Snd.sfx("near_drum", Vector3.INF, 0)},
		{"t": 6.0, "a": Vector3(0.6, 1.1, -2.2), "b": Vector3(0.3, 0.9, -1.9), "at": Vector3(-0.3, 0.45, -0.7), "fov": 56, "say": "DG_05", "do": func():
			paper_.position.z = -0.42
			Snd.sfx("purr", Vector3(-0.3, 0.4, -0.7), 5)
			for c in cats: c.watch_at = Vector3(0.9, 1.3, -2.7)},
		{"t": 6.4, "a": Vector3(0.2, 0.8, -1.9), "b": Vector3(0.0, 0.62, -1.5), "at": Vector3(-0.2, 0.4, -0.7), "fov": 48, "say": "DG_06", "do": func():
			main.screen.set_shader_parameter("ink", 1.0)
			main.pulse(0.8)
			Snd.sfx("cat_below", Vector3(-0.5, 0.2, -0.7), 5)
			for c in cats: c.watch_at = Vector3(0.1, 0.8, -1.8), "run": func(k: float, dt: float):
			# earth on them, one spade after the other; under each spade one is gone, and one got away
			for i in 4: if i > 0 and cats[i].visible and k > 0.16 + 0.22 * (i - 1):
				cats[i].visible = false
				Snd.sfx("earth", Vector3(cats[i].global_position), 8, 0.85)
				Snd.sfx("cat_below", Vector3(cats[i].global_position), 3, 0.9 + 0.1 * i)
			if fmod(k * 6.4, 1.05) < dt: Snd.sfx("earth", Vector3(0, 0.3, -0.8), 4, 1.1)}])
	await hud.fade(1, 0.2)
	Snd.music("", 1.2)
	paper_.queue_free()
	main.screen.set_shader_parameter("ink", 0.0)
	h.vis("lamp_table", false)
	_now(h, n_)
	await wait(0.6)
	Snd.sfx("under_floor" if Snd.has("under_floor") else "scratch", Vector3(0, 0, -2.0), 6)
	hud.fade(0, 0.5)
## The two letters before the lamp: one slides over the other, and every stroke meets its twin.
func _two_letters() -> void:
	p.frozen = true
	p.still = true
	var two := Node3D.new()
	p.cam.add_child(two)
	two.position = Vector3(0, -0.01, -0.42)
	var a := _item("letter_item")
	var b := _item("l14_item")
	for q in [a, b]:
		two.add_child(q)
		q.layers = 1 << 13
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.position = Vector3(0.115, 0, 0)
	b.position = Vector3(-0.115, 0, 0.004)
	var l := OmniLight3D.new()
	l.light_cull_mask = 1 << 13
	l.light_color = Color(1.0, 0.86, 0.62)
	l.light_energy = 0.75
	l.omni_range = 1.8
	l.position = Vector3(-0.2, 0.25, 0.3)
	two.add_child(l)
	Snd.sfx("unfold")
	await wait(0.6)
	var on_ := [true]
	var follow := func():
		while on_[0] and is_instance_valid(b):
			await tick
			if job.on and is_instance_valid(b): b.position.x = lerpf(-0.115, 0.115, clampf(job.done, 0.0, 1.0))
	follow.call()
	await work("drag", {"paths": [Vector2.RIGHT, Vector2.RIGHT], "every": 0.5}, "paper_small", "w_over")
	on_[0] = false
	p.frozen = true
	p.still = true
	b.position.x = 0.115
	var ink := b.get_surface_override_material(0).duplicate() as ShaderMaterial
	b.set_surface_override_material(0, ink)
	var t := create_tween()
	t.tween_property(two, "position", Vector3(-0.115, 0.02, -0.30), 0.8)
	await wait(0.9)
	await say("DF_02")
	# hers away, his stays: down to the last line
	create_tween().tween_property(b, "position:x", -0.10, 0.5)
	create_tween().tween_property(two, "position", Vector3(-0.115, 0.085, -0.19), 1.0)
	await wait(1.0)
	await say("DF_03")
	two.queue_free()
	Snd.sfx("paper_small")
	p.still = false
	p.frozen = false

# ---------- 27. who stands up? ----------
## Four lamps light themselves in the four corners of the house, and on the wall behind each stands the shadow of a cat (Shades). Open eyes see four shadows, all alike; shut eyes see who throws them, and each looks like its name.
## Right name: its lamp burns up warm, and one note of the tune his mother hummed comes back. Meanwhile the fifth comes over the yard: its shadow reaches farther and farther in over the threshold.
## Then it sits in the door, with ninety-nine lamps behind it, and one is missing. He says his own name.
## [name, where it sits, how it looks, what he says about it]
const FOUR := [["DG_V", Vector3(3.15, 0.15, -3.0), {"ink": Color(0.05, 0.012, 0.0), "stripes": 1.0}, "DN_31"], ["DG_M", Vector3(-0.95, 0.15, -0.55), {"ink": Color(0, 0, 0)}, "DN_32"],
	["DG_T", Vector3(-1.25, 0.15, -3.1), {"ink": Color(0.33, 0.20, 0.17)}, "DN_33"], ["DG_N", Vector3(1.55, 0.15, -4.45), {"ink": Color(0.05, 0.0, 0.05), "rim": 1.0}, "DN_34"]]
const COLD := Color(0.62, 0.74, 1.0)
const WARM := Color(1.0, 0.70, 0.34)
var _corners: Array = []                    ## each: {lamp, item, at (on the wall), side (along the wall)}
func _corner_lamps(h: House, sh: Shades) -> void:
	_corners.clear()
	var mid := Vector3(0.5, 1.15, -2.3)
	var space := h.get_world_3d().direct_space_state
	for i in 4:
		var to: Vector3 = ((FOUR[i][1] - mid) * Vector3(1, 0, 1)).normalized()
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(FOUR[i][1] + Vector3.UP * 1.0, FOUR[i][1] + Vector3.UP * 1.0 + to * 4.0, 1, [p.get_rid()]))
		var wall_: Vector3 = hit.position if not hit.is_empty() else FOUR[i][1] + to * 1.2 + Vector3.UP
		var n_: Vector3 = ((hit.normal if not hit.is_empty() else -to) * Vector3(1, 0, 1)).normalized()
		var it := Node3D.new()                                               # the same lamp as the one in his hand, standing on the floor
		h.add_child(it)
		var foot := h.find("lamp_table").mesh.get_aabb().position.y
		for q in ["lamp_table", "lamp_table_flame"]:
			var m := h.find(q).duplicate() as MeshInstance3D
			m.visible = true
			m.position = Vector3(0, -foot + (0.0 if q == "lamp_table" else 0.135), 0)
			m.rotation = Vector3.ZERO
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			it.add_child(m)
		it.position = (wall_ + n_ * 0.34 + n_.cross(Vector3.UP) * 0.42) * Vector3(1, 0, 1) + Vector3.UP * 0.16
		it.visible = false
		_corners.append({"item": it, "lamp": h.lamp(it.position + Vector3(0, 0.42, 0) + n_ * 0.35, COLD, 0.0, 3.8, false), "at": wall_ * Vector3(1, 0, 1) + n_ * 0.05 + Vector3.UP * 0.20, "side": n_.cross(Vector3.UP), "n": n_})
func _on_wall(sh: Shades, i: int, kind: int, big: float, dark: float, eyes := 1.0) -> void:
	var c: Dictionary = _corners[i]
	sh.lay(i, c.at, c.side, Vector3.UP, big)
	sh.be(i, kind, 0.13 * i, eyes, dark)
func _lamp_to(i: int, c: Color, e: float, seconds := 0.4) -> void:
	var l: OmniLight3D = _corners[i].lamp
	l.light_color = c
	create_tween().tween_property(l, "light_energy", e, seconds)
## Ninety-nine small flames in the yard and on the roofs: one order to the graphics card.
func _ninety_nine(h: House) -> MultiMeshInstance3D:
	var s := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var q := QuadMesh.new()
	q.size = Vector2(0.20, 0.34)
	mm.mesh = q
	mm.instance_count = 99
	s.multimesh = mm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.disable_fog = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var soft := GradientTexture2D.new()                                      # a small bright heart and a halo that fades
	soft.width = 32
	soft.height = 32
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.58)
	soft.fill_to = Vector2(0.5, 0.10)
	soft.gradient = Gradient.new()
	soft.gradient.offsets = PackedFloat32Array([0.0, 0.16, 0.30, 1.0])
	soft.gradient.colors = PackedColorArray([Color(1, 1, 0.9), Color(1, 0.9, 0.6), Color(0.42, 0.24, 0.10), Color(0, 0, 0)])
	m.albedo_texture = soft
	s.material_override = m
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h.add_child(s)
	var g := RandomNumberGenerator.new()
	g.seed = 99
	for i in 99:                                                             # rows that bend round the door, as guests sit
		var row_ := i % 9
		var a := lerpf(-1.05, 1.05, (i / 9) / 10.0) + g.randf_range(-0.05, 0.05)
		var r := 2.9 + 0.62 * row_
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(sin(a) * r, 0.16 + 0.16 * row_ + g.randf_range(0, 0.06), cos(a) * r * 0.9)))
		mm.set_instance_color(i, Color(0, 0, 0))
	return s
func _light_up(s: MultiMeshInstance3D, n_: int) -> void:
	for i in 99: s.multimesh.set_instance_color(i, Color(1.0, 0.74, 0.30) if i < n_ else Color(0.02, 0.015, 0.01))

func _c2_names() -> void:
	var fresh := not room is House
	if fresh: hud.fade(1, 0)
	var h := _home2(false)
	lamp_up(true)
	h.held.set_meta("e", 1.5)
	h.vis("scratches", true)
	h.vis("scratches_door", true)
	if fresh:
		p.put(Vector3(0, 0.17, -3.9), 0.0)
		hud.fade(0, 1.2)
	busy = true
	p.frozen = true
	p.look_to(Vector3(0, 1.45, -5.2), 0.5)
	Snd.beds({"night_house": 0.7}, 2.0)
	await inspect("idbo_item", ["DG_08"], -1, "paper_small")
	await inspect("idme_item", ["DG_09", "DG_10"], -1, "paper_small")
	# the bar slides out of the front door by itself
	Snd.hold_breath(0.0, 0.2)
	Snd.sfx("knock3", Vector3(0, 1.2, 0), 4)
	p.look_to(Vector3(0, 1.2, 0), 0.9)
	await wait(1.6)
	h.bar("front", false)
	p.shake(0.15)
	await wait(0.8)
	h.moon = 1.0
	Snd.sfx("door_bends", Vector3(0, 1.2, 0), 2)
	h.vis("scratches_door", false)
	await h.door("front", true, 1.8)
	Snd.sfx("cloth_wind", Vector3(0, 1.0, 1.0), 2)
	_dim(0.35)
	# four lamps light themselves, and behind each a shadow sits up
	var sh := Shades.open(h, 5, AABB(Vector3(-8, -1, -8), Vector3(16, 8, 18)))
	_corner_lamps(h, sh)
	var shots: Array = []
	for i in 4:
		var c: Dictionary = _corners[i]
		var from_: Vector3 = Vector3(0.5, 1.30, -2.3).lerp(c.at + Vector3.UP * 0.9, 0.25)
		shots.append({"t": 1.35, "a": from_, "b": from_.lerp(c.at + Vector3.UP * 0.8, 0.18), "at": c.at + Vector3(0, 0.72, 0), "fov": 58, "hear": [[0.02, "match", c.at, 3.0], [0.32, "st_ten%d" % (i + 1), null, -4.0 - Snd.level], [0.5, "cat_growl", c.at, -6.0, 1.3]], "do": func():
			c.item.visible = true
			_lamp_to(i, COLD, 1.5, 0.25)
			_on_wall(sh, i, Shades.SIT, 2.0, 0.95)})
	await cut(shots)
	lids.begin(h, {"near": 2.6, "far": 26.0, "hide": [sh]})
	var steps := Steps.on(h, 60.0)
	var big := lids.ghost("cat", Vector3(0.1, 0.0, 5.2), PI, "stalk", 1.7, {"near": 9.0, "far": 24.0}) as Beast
	big.sk.set_bone_pose_scale(big._rest["uarmL"][0], Vector3.ONE * 0.02)            # three legs
	big.watch = p
	big.afoot = true
	var four: Array = []
	for q in FOUR:
		var c := lids.ghost("cat", q[1], 0.0, "sit", 0.95, {"near": 12.0, "far": 30.0, "ink": q[2].ink}) as Beast
		for k in ["stripes", "rim"]: if q[2].has(k): Lids.tune(c, k, q[2][k])
		c.face_to(Vector3(0.4, 0.15, -2.2))
		c.watch = p
		four.append(c)
	# how far it still has to come; to open eyes it is a shadow that reaches in over the threshold
	var gap := 8.2
	var beat := 2.0
	var side := 1.0
	var reach_ := [0.0]
	var shade_ := func(v: float):
		reach_[0] = v
		sh.lay(4, Vector3(0.0, 0.175, 0.9), Vector3.RIGHT, Vector3(0, 0, -1), lerpf(1.3, 5.2, v))
		sh.be(4, Shades.FACE, 0.0, smoothstep(0.55, 0.9, v), 0.90)
	shade_.call(0.0)
	var put_ := func(seconds: float):                                       # it stands so far from him, on the line to the door
		var from := Vector3(0.1, 0.0, 6.0)
		var d: Vector3 = (from - p.global_position) * Vector3(1, 0, 1)
		var at_ := p.global_position * Vector3(1, 0, 1) + d.normalized() * minf(gap, d.length() + maxf(0.0, gap - 6.0))
		at_.y = 0.15 if at_.z < 0.0 else 0.0
		big.face_to(p.global_position)
		create_tween().tween_property(big, "global_position", at_, seconds)
		create_tween().tween_method(shade_, reach_[0], clampf(1.0 - (gap - 1.1) / 7.1, 0.0, 1.0), seconds)
		return at_
	p.look_to(Vector3(0, 0.5, 1.2), 0.4)
	Snd.sfx("giant_step", Vector3(0, 0.5, 5.0), 5)
	Snd.sfx("giant_voice", Vector3(0, 1.5, 5.0), 2)
	p.shake(0.3)
	await wait(1.2)
	await say("DN_21")
	await shut_eyes("h_eyes", 20.0)
	hud.task(["DT_21"])
	hud.add_task("DT_27")
	hud.need("h_names")
	lids.touch = true
	p.frozen = false
	p.can_run = true
	busy = false
	var left := [0, 1, 2, 3]
	var asked := [-1]
	var wrong := 0
	var arm := func():
		for i in 4:
			room.cool("corner_%d" % i)
			if i not in left: continue
			var e: Dictionary = room.hot("corner_%d" % i, Place.box(FOUR[i][1].x, 0.15, FOUR[i][1].z, 0.8, 1.3, 0.8), n("corner_%d" % i), "call")
			e["near"] = 1.7
			on("corner_%d" % i, func(): asked[0] = i)
	arm.call()
	hint = "h_names"
	while not left.is_empty():
		var dt: float = await tick
		if scene != "c2_names": return
		lids.fear = smoothstep(5.5, 1.5, gap)
		Snd.tension(lerpf(0.15, 1.0, smoothstep(7.5, 1.6, gap)))
		beat -= dt
		for i in left:                                                      # cold flames that duck at every step it takes
			_corners[i].lamp.light_energy = 1.5 * (0.35 + 0.65 * smoothstep(0.0, 0.5, beat)) * (0.94 + 0.06 * sin(beat * 31.0 + i))
		if beat <= 0.0:                                                     # one step
			beat = lerpf(1.15, 1.9, clampf(gap / 7.0, 0.0, 1.0))
			gap -= 0.30
			side = -side
			var at_: Vector3 = put_.call(0.5)
			Snd.sfx("giant_step", at_, 3.0 + 4.0 * lids.fear)
			steps.foot(at_ + Vector3(0, 0.02, 0), big.rotation.y, side, false, 1.9)
			p.shake(0.04 + 0.18 * lids.fear)
			main.pulse(0.25 + 0.6 * lids.fear)
		if gap < 1.1:
			hunt.deaths += 1
			lids.touch = false
			if lids.shut: lids.put(false, true)
			await _death("cat")
			steps.clear()
			gap = 8.2 + 1.5 * mini(hunt.deaths, 3)
			shade_.call(0.0)
			p.put(Vector3(0, 0.17, -3.6), 0.0)
			lids.touch = true
			hud.help("h_names2", 9.0)
			arm.call()
			continue
		if asked[0] < 0: continue
		var i: int = asked[0]
		asked[0] = -1
		hint = ""
		busy = true
		p.frozen = true
		hud.met()
		var was := lids.shut
		if not was:                                                          # with open eyes there is only a shadow
			lids.put(true)
			await wait(0.3)
		await p.look_to(FOUR[i][1] + Vector3.UP * 0.92, 0.3)
		if wrong > 0: await say(FOUR[i][3])
		var names: Array = ["DG_V", "DG_M", "DG_T", "DG_N"].filter(func(q): return left.any(func(j): return FOUR[j][0] == q))
		if names.size() == 1: names = ["DG_V", "DG_M", "DG_T", "DG_N"].slice(0, 3) if names[0] != "DG_N" else ["DG_V", "DG_T", "DG_N"]
		answer_at = names.find(FOUR[i][0])
		var pick := await choose(names)
		answer_at = -1
		if pick != FOUR[i][0]:
			p.frozen = false
			busy = false
			hint = "h_names"
			wrong += 1
			gap = maxf(1.9, gap - 1.8)
			put_.call(0.16)
			Snd.sfx("st_sai", Vector3.INF, 2.0 - Snd.level)
			Snd.sfx("cat_hiss", FOUR[i][1] + Vector3.UP * 0.5, 4)
			Snd.sfx("giant_voice", big.global_position + Vector3.UP, 6)
			p.shake(0.6)
			main.pulse(1.0)
			arm.call()
			say("DG_20")
			continue
		# it has its name back: it lies down, its lamp burns up warm, and one note of the tune returns
		left.erase(i)
		arm.call()
		four[i].pose = "lie"
		four[i].watch = null
		if lids.shut: lids.put(false)
		p.look_to(_corners[i].at + Vector3.UP * 0.2, 0.35)
		_lamp_to(i, WARM, 2.6, 0.6)
		_on_wall(sh, i, Shades.WAIT, 1.5, 0.6, 0.0)
		Snd.sfx("match", _corners[i].at, 2)
		Snd.sfx("st_ten%d" % (4 - left.size()), Vector3.INF, 3.0 - Snd.level)
		Snd.sfx("purr", FOUR[i][1] + Vector3.UP * 0.4, 7)
		main.warm()
		h.burst(_corners[i].item.global_position + Vector3.UP * 0.5, Color(1.0, 0.72, 0.30), 22, 0.9, 0.022, 1.1, 0.6)
		Lids.tune(four[i], "show", 0.22)
		gap = minf(8.0, gap + 2.2)
		steps.clear()
		put_.call(0.6)
		await wait(0.9)
		p.frozen = false
		busy = false
		hint = "h_names"
	for i in 4: room.cool("corner_%d" % i)
	Save.story.answers["c2_names"] = wrong
	Save.write()
	hud.done("DT_21")
	hud.done("DT_27")
	hint = ""
	busy = true
	p.frozen = true
	lids.touch = false
	if lids.shut: lids.put(false)
	lids.on = false
	Snd.tension(0.0)
	for i in 4: Snd.sfx("purr", FOUR[i][1] + Vector3.UP * 0.4, 4)
	await wait(1.6)
	await _who_stands_up(h, sh)
	lids.stop()
	steps.queue_free()
	await _taken(h)
	for c in _corners: c.item.queue_free()
	_corners.clear()
	sh.queue_free()
	await _its_eye(h)
	Save.story.answers["chapter2"] = "done"
	Save.write()
	busy = false
## The four are free. The fifth has no name on any list; it sits in the door, and behind it burns a lamp for everyone it already has.
func _who_stands_up(h: House, sh: Shades) -> void:
	sh.hide_(4)
	# the four lamps go out, one after the other, towards the door
	for i in [3, 2, 0, 1]:
		_lamp_to(i, WARM, 0.0, 0.08)
		sh.hide_(i)
		_corners[i].item.visible = false
		Snd.sfx("lamp_hood", _corners[i].at, 5)
		await wait(0.42)
	Snd.silence(0.1)
	p.look_to(Vector3(0, 1.3, 1.5), 0.5)
	_dim(0.18)
	await wait(1.3)
	var cat := Beast.make("cat", 1.5)
	h.add_child(cat)
	cat.black(true)
	cat.sk.set_bone_pose_scale(cat._rest["uarmL"][0], Vector3.ONE * 0.02)
	cat.position = Vector3(0.0, 0.0, 1.15)
	cat.rotation.y = PI
	cat.pose = "sit"
	cat.watch = p
	var many := _ninety_nine(h)
	_light_up(many, 0)
	# mist lit from below by all those flames: what sits before it is a shape
	var mist := MeshInstance3D.new()
	var sheet_ := QuadMesh.new()
	sheet_.size = Vector2(15.0, 8.0)
	mist.mesh = sheet_
	var gr := Gradient.new()
	gr.set_color(0, Color(0.86, 0.44, 0.17))
	gr.set_color(1, Color(0.10, 0.03, 0.03, 0.0))
	gr.add_point(0.45, Color(0.42, 0.15, 0.08, 0.9))
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.width = 64
	gt.height = 64
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.62)
	gt.fill_to = Vector2(0.5, 0.02)
	var mm_ := StandardMaterial3D.new()
	mm_.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm_.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm_.disable_fog = true
	mm_.albedo_texture = gt
	mm_.albedo_color = Color(1, 1, 1, 0.35)
	mist.material_override = mm_
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h.add_child(mist)
	mist.position = Vector3(0, 2.0, 7.6)
	mist.rotation.y = PI
	var back_ := h.lamp(Vector3(0.0, 2.2, 5.2), Color(1.0, 0.58, 0.24), 0.0, 9.0, false)
	var me_ := _actor(h, "dung", Vector3(0.0, 0.15, -2.75), 0.0, "stand")
	me_.watch = cat
	h.lamp(Vector3(0.75, 1.5, -1.7), Color(1.0, 0.72, 0.42), 1.3, 2.6, false).reparent(me_)
	Snd.music("nhan_ten", 2.5)
	Snd.beds({"breath_big": 0.7, "night_wind": 0.5}, 1.0)
	var head_ := func() -> Vector3: return cat.head_at()
	var face_ := h.lamp(Vector3(-0.7, 0.9, -0.2), Color(1.0, 0.62, 0.30), 0.0, 2.6, false)
	var lit_ := [0]
	var many_ := func(k: float, _dt: float):
		back_.light_energy = 2.6 * k
		mm_.albedo_color.a = lerpf(0.35, 1.0, k)
		var v := int(99.0 * k)
		if v != lit_[0]:
			if v / 4 != lit_[0] / 4: Snd.sfx("match" if v % 24 < 4 else "stick_tap", Vector3(randf_range(-3, 3), 0.5, 5), -6.0, randf_range(0.9, 1.3))
			lit_[0] = v
			_light_up(many, v)
	await cut([
		{"t": 4.6, "a": Vector3(1.05, 1.15, -4.7), "b": Vector3(0.85, 1.10, -4.3), "at": Vector3(0.02, 1.15, 0.6), "fov": 42, "say": "DN_36", "hear": [[0.1, "giant_step", Vector3(0, 0, 3), 6.0], [0.9, "wedding_gong_hit", null, 2.0], [2.6, "breath_big", Vector3(0, 1.8, 1.5), 4.0]]},
		{"t": 6.2, "a": Vector3(0.0, 1.05, -2.3), "b": Vector3(0.0, 0.80, -1.5), "at": Vector3(0, 1.10, 1.2), "to": Vector3(0, 1.22, 1.2), "fov": 50, "say": "DN_37", "run": many_, "hear": [[0.1, "giant_voice", Vector3(0, 1.8, 2.0), 3.0], [3.2, "crowd", Vector3(0, 1.0, 5.0), -4.0]]},
		{"t": 3.4, "a": Vector3(0.40, 1.60, -1.50), "b": Vector3(0.30, 1.62, -1.75), "at": Vector3(0.0, 1.70, -2.72), "fov": 34, "say": ["DG_21", "DG_22"], "hear": [[0.2, "in_breath", null, 2.0], [1.4, "heart", null, 0.0]], "do": func(): _light_up(many, 99)},
		{"t": 2.6, "a": Vector3(-0.10, 1.30, -1.10), "b": Vector3(-0.04, 1.46, -0.25), "at": Vector3(0, 1.66, 0.9), "to": Vector3(0.02, 1.70, 0.9), "fov": 38, "say": "DN_38", "hear": [[0.1, "wedding_gong_hit", null, 3.0], [0.5, "cat_growl", Vector3(0, 2, 1.6), 3.0]], "do": func():
			me_.visible = false
			cat.black(false)
			cat.watch = null
			cat.watch_at = Vector3(0, 1.45, -2.5)
			cat.open = 0.04
			face_.light_energy = 0.55}])
	cat.black(true)
	face_.light_energy = 0.0
	me_.visible = false
	p.put(Vector3(0, 0.17, -2.75), PI)
	p.look_to(Vector3(0, 1.45, 1.1), 0.02)
	p.zoom(50, 0.4)
	await choose(["DN_39"])
	# said. The hundredth lamp is the one in his own hand
	Snd.sfx("near_drum", Vector3.INF, 4)
	_dim(0.0)
	Snd.sfx("lamp_hood", Vector3.INF, 3)
	lamp_up(false)
	h.vis("lamp_table", false)
	create_tween().tween_property(back_, "light_energy", 5.0, 0.4)
	await wait(0.6)
	await say("DN_40")
	cat.pose = "stalk"
	Snd.sfx("cat_roar", head_.call(), 3)
	create_tween().tween_property(cat, "open", 1.0, 0.35)
	create_tween().tween_property(cat, "position", Vector3(0, 0.0, -0.6), 0.55).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	p.shake(0.8)
	await wait(0.46)
	hud.fade(1, 0.04)
	p.zoom(62, 0.0)
	cat.queue_free()
	me_.queue_free()
	mist.queue_free()
	face_.queue_free()
	back_.queue_free()
	_many = many
var _many: MultiMeshInstance3D
## Outside the gate. Everything is over, and somebody small has seen it all. The camera goes into his eye: in it still burn the ninety-nine, and behind it Chapter 3 begins, seven nights earlier.
func _its_eye(h: House) -> void:
	p.put(Vector3(0, 0.17, -3.4), 0.0)
	var n_ := Node3D.new()
	h.add_child(n_)
	var coc := Beast.make("coc")
	n_.add_child(coc)
	coc.scale = Vector3.ONE * 0.62
	coc.global_position = Vector3(0.0, 0.0, 6.6)
	coc.rotation.y = PI - 0.5
	coc.pose = "stand"
	coc.chin = 0.22
	var bag := _item("letter_item")
	n_.add_child(bag)
	bag.scale = Vector3.ONE * 0.9
	bag.global_position = Vector3(0.20, 0.03, 6.05)
	bag.rotation = Vector3(-PI / 2 + 0.06, 0.3, 0.1)
	Mood.night = 1.0
	h.moon = 0.0
	h.lamp(Vector3(-0.85, 1.1, 7.2), Color(0.62, 0.74, 1.0), 1.5, 3.0, false).reparent(n_)          # from behind: an edge of light, the face stays dark
	h.lamp(Vector3(0.7, 0.35, 5.6), Color(1.0, 0.66, 0.34), 0.30, 1.8, false).reparent(n_)
	Snd.beds({"night_insects": 0.35}, 1.0)
	Snd.air({"night_wind": 0.6}, {}, 1.0)
	Snd.music("elegy", 1.5)
	hud.fade(0, 1.4)
	# the camera goes into his eye, wherever his head is; the ninety-nine burn in it
	var spark := _ninety_nine(h)
	spark.reparent(n_)
	_light_up(spark, 99)
	spark.visible = false
	var into := {"fov": 36, "t": 3.6, "hear": [[0.1, "heart", null, 0.0], [1.3, "heart", null, 2.0], [2.2, "st_thay", null, 2.0], [3.1, "near_drum", null, 4.0]], "a": Vector3.ZERO, "at": Vector3.ONE, "do": func():
		coc.rotation.y = PI + 0.9
		coc.watch_at = Vector3.INF
		coc.chin = 0.0
		spark.visible = true}
	into.run = func(k: float, _dt: float):
		var l := coc.eye_at(-1.0)
		var e := coc.eye_at(1.0)
		var side_ := (e - l).normalized()
		if (e + side_).distance_to(Vector3(0, 0.4, 4.0)) > (l - side_).distance_to(Vector3(0, 0.4, 4.0)):       # the eye on the side of the yard
			e = l
			side_ = -side_
		var out_ := (side_ + coc.global_basis.z.normalized() * 0.45).normalized()
		spark.global_transform = Transform3D(Basis.looking_at(-out_, Vector3.UP).scaled(Vector3(0.0017, 0.0055, 0.0017)), e + out_ * 0.014 - Vector3.UP * 0.006)
		var c := e + out_ * lerpf(0.62, 0.050, smoothstep(0.0, 1.0, k)) + Vector3.UP * 0.05 * (1.0 - k)
		into.a = c
		into.b = c
		into.at = e
		into.to = e
	await cut([
		{"t": 4.8, "a": Vector3(1.25, 0.30, 4.7), "b": Vector3(0.85, 0.34, 5.0), "at": Vector3(0.10, 0.30, 6.5), "fov": 46, "say": "DN_41", "hear": [[0.3, "tail_drag", Vector3(0, 0.1, 6.4), 4.0], [1.5, "sniff", Vector3(0, 0.5, 6.5), 4.0], [3.2, "far_howl", Vector3(-20, 2, 20), 2.0]], "do": func(): coc.watch_at = Vector3(0.1, 0.1, 5.4)},
		{"t": 4.2, "a": Vector3(0.20, 0.55, 5.45), "b": Vector3(0.20, 0.38, 5.60), "at": Vector3(0.18, 0.02, 6.06), "fov": 42, "say": "DN_42", "hear": [[0.4, "paper_small", Vector3(0.2, 0.1, 6.0), 4.0], [2.2, "nose", Vector3(0.1, 0.4, 6.3), 2.0, 1.2]]},
		into])
	await hud.fade(1, 0.06)
	n_.queue_free()
	if is_instance_valid(_many): _many.queue_free()
	Snd.silence(0.4)
## A weight on his chest, the floor stands up; out over the threshold, and something small comes after him.
func _taken(h: House) -> void:
	h.vis("scratches", false)
	h.vis("scratches_door", false)
	Snd.sfx("s_last", Vector3.INF, 2)
	hud.fade(1, 0.04)
	p.shake(1.0)
	await wait(0.5)
	p.set_physics_process(false)
	p.still = true
	p.sit(Vector3(0, -0.28, -3.4), 0.0, false, 0.5, 0.18)
	p.roll = 0.30
	h.door("front", true, 0.0, "")
	h.moon = 1.0
	h.sun.light_energy = 3.0
	hud.fade(0.0, 0.5)
	var small := Beast.make("coc")
	h.add_child(small)
	small.scale = Vector3.ONE * 0.62
	small.position = Vector3(0.3, 0.15, -5.0)
	Snd.beds({"many_feet": 0.5, "swarm_walk": 0.25}, 0.5)
	Snd.film = true
	for q in 6: get_tree().create_timer(0.5 + 1.15 * q).timeout.connect(func(): if scene == "c2_names": Snd.sfx("claws_wood" if q % 2 else "s_drag", p.global_position, 0, 0.9))
	var next := [0.0]
	hud.hear("DS_09", 5.0)
	await quick(0.0, 1.0, 7.5, func(k: float):
		var z := lerpf(-3.4, 4.6, k * k * (3.0 - 2.0 * k))
		p.global_position = Vector3(0.12 * sin(k * 30.0), -0.28 - 0.14 * smoothstep(0.42, 0.52, k), z)
		p.rotation.y = 0.10 * sin(k * 17.0)
		if is_instance_valid(small):
			var gap := lerpf(3.4, 1.0, smoothstep(0.1, 0.9, k))
			small.position = Vector3(0.35 * sin(k * 21.0) * (1.0 - k), 0.15 - 0.10 * smoothstep(0.55, 0.65, k), z - gap)
			small.face_to(p.global_position)
			small.watch = p
			small.pose = "run"
		if k > next[0]:
			next[0] = k + 0.045
			Snd.sfx("scurry", small.position, -7, 1.1)
			Snd.sfx("tail_drag", p.global_position, -13, 0.7))
	hud.fade(1, 0)
	Snd.film = false
	Snd.silence()
	Snd.sfx("s_gates", Vector3.INF, 0)
	Snd.sfx("wedding_gong_hit", Vector3.INF, 2)
	p.set_physics_process(true)
	p.still = false
	p.frozen = false
	await wait(1.6)
