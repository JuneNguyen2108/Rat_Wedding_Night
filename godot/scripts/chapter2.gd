class_name Chapter2 extends Journey
## Chapter 2, "Rạp Cưới Không Người / The Wedding Tent With No One In It" (docs/2027-01-01-chapter2-design.md).
## Open eyes see the empty place, shut eyes see who is there (lids.gd). The cat is the only threat, and never seen in full light.
const CH2 := ["c2_field", "c2_tent", "c2_eyes", "c2_held", "c2_letters", "c2_marks", "c2_names"]
func order() -> Array: return ORDER + WAY + CH1 + CH2

# ---------- shutting his eyes ----------
var _taught := 0
## The story waits until his eyes are shut. The first times it says how, later only when he hesitates.
func eyes_shut(tip := "h_eyes") -> void:
	lids.on = true
	lids.lock = false
	step = "shut"
	var t := 0.0
	if _taught < 3: hud.need(tip)
	while not lids.shut:
		t += await tick
		if t > 5.0 and _taught >= 3: hud.need(tip)
	_taught += 1
	step = ""
	hud.met()
## ... and until they are open again: he looks for at least `least` seconds, then may open them; after a while they open by themselves.
func eyes_open(least := 2.0) -> void:
	var t := 0.0
	while lids.shut and t < least: t += await tick
	step = "open"
	if lids.shut and _taught < 4: hud.need("h_open")
	while lids.shut: await tick
	step = ""
	hud.met()
func _walk_to(points: Array, tip := "") -> void:
	route = points.duplicate()
	step = "thread"
	hint = tip
## Eyes shut and he does not walk: tell him to.
func _standing(was: float, dt: float, tip: String) -> float:
	if p.velocity.length() > 0.4:
		if was > 1.6: hud.met()
		return 0.0
	if was <= 1.6 and was + dt > 1.6: hud.need(tip)
	return was + dt
func _arrived() -> void:
	hud.met()
	step = ""
	hint = ""
	route = []

# ---------- 21. the field ----------
func _crow(f: Field, i: int, to: Vector3) -> void:
	var c: Vector3 = f.crows[i][0]
	var foot: float = (f.find("crow_%d" % i).global_transform * f.find("crow_%d" % i).get_aabb()).position.y
	var d := Vector3(to.x - c.x, to.y - foot, to.z - c.z)
	for n_ in ["crow_%d" % i, "cloth_%d" % i, "tie_%d" % i]: f.find(n_).position += d
	f.crows[i][0] = c + d
func _by(f: Field, s: float, side: float) -> Vector3: return f.spot_at("b", s) + Basis(Vector3.UP, f.yaw_at("b", s)) * Vector3(side, 0, 0)
func _c2_field() -> void:
	hud.fade(1, 0)
	_taught = 0
	var f := _field(["b"], 98.0, 88.0, 150.0, 1.25)
	hud.fade(1, 0)
	p.frozen = true
	await card("CL_01", "CL_02", 3.4)
	p.frozen = false
	has_phone = false
	f.life.visible = false
	f.env.fog_depth_begin = 8.0
	f.env.fog_depth_end = 120.0
	main.screen.set_shader_parameter("faded", 1.0)
	Mood.night = 0.42
	var g := lids.begin(f)
	for i in 6: _crow(f, i, _by(f, 108.0 + 4.0 * i, (-1.0 if i % 2 else 1.0) * (7.5 + 1.3 * i)) + Vector3.DOWN * 0.45)
	Snd.air({"night_wind": 0.8}, {}, 2.0)
	# the red light at the end of the road: it keeps its distance
	var red_ := _red_light(f)
	var far_ := [78.0]
	var held_ := scene
	var band: Array = []
	for n_ in ["wedding_drum", "wedding_horn", "wedding_gong"]: band.append(Snd.src(n_, f, Vector3.ZERO, -8.0, 9.0))
	var keep := func():
		var lateral := 0.0
		while scene == held_ and is_instance_valid(red_):
			await tick
			if scene != held_ or not is_instance_valid(red_): return
			var here := p.global_position
			var to := f.spot_at("b", minf(f.along("b") + 34.0, 150.0)) - here
			lateral = lerp_angle(lateral, atan2(-to.x, -to.z), 0.05)
			red_.global_position = here + Basis(Vector3.UP, lateral) * Vector3(0, 3.2, -far_[0])
			red_.rotation.y = lateral
			for a in band: if is_instance_valid(a): a.global_position = here + Basis(Vector3.UP, lateral) * Vector3(0, 1.5, -minf(far_[0] * 0.42, 34.0))
	keep.call()
	hud.fade(0, 3.0)
	await wait(1.6)
	await say("DA_01")
	await say("DA_02")
	await say("DA_03")
	await wait(0.5)
	await say("DA_04")
	hud.hear("DS_01", 4.0)
	hud.task(["DT_01"])
	var s0 := f.along("b")
	_walk_to([f.spot_at("b", s0 + 5.0), f.spot_at("b", s0 + 10.0), f.spot_at("b", s0 + 16.0)], "h_road")
	while f.along("b") < s0 + 9.0: await tick
	_arrived()
	await say("DA_05")
	await say("DA_06")
	# three walks with shut eyes; each time one or two more have left their posts and stand beside the road
	var walkers: Array = []
	for i in 6: walkers.append(lids.ghost("vil3" if i % 2 else "groom", Vector3.ZERO, 0.0, "walk", 0.66))
	var stage := [0]
	lids.threat = func(d: float):
		for i in 6:
			var w: Person = walkers[i]
			var s: float = f.along("b") + [2.6, 1.5, 0.3, -0.9, 3.8, 5.2][i]
			w.global_position = _by(f, s, (-1.0 if i % 2 else 1.0) * (2.6 - 0.45 * stage[0] - 0.9 * d))
			w.rotation.y = f.yaw_at("b", s) + PI
			w.pose = "walk" if p.velocity.length() > 0.5 else "stand"
			w.speed = 1.3
			w.stare = p.velocity.length() < 0.5
			w.watch = p if w.stare else null
	var stepping := func():
		while scene == held_:
			await wait(0.42)
			if scene == held_ and lids.shut and p.velocity.length() > 0.5: Snd.sfx("step_bare", p.global_position + Vector3(randf_range(-1.6, 1.6), 0.1, randf_range(-1.5, 1.5)), -2, 1.3)
	stepping.call()
	for k in 3:
		stage[0] = k
		var gone_ := 0.0
		var last := f.along("b")
		while gone_ < 5.5:
			if not lids.shut:
				await eyes_shut("h_eyes" if k == 0 and gone_ == 0.0 else "h_blind")
				if k == 0 and gone_ == 0.0: hud.help("h_blind", 5.0)
			last = f.along("b")
			blind = true
			_walk_to([f.spot_at("b", last + 4.0), f.spot_at("b", last + 9.0), f.spot_at("b", last + 14.0)], "h_blind")
			var still_ := 0.0
			while lids.shut and gone_ < 5.5:
				still_ = _standing(still_, await tick, "h_blind")
				var now := f.along("b")
				gone_ += clampf(now - last, 0.0, 1.0)
				last = now
			_arrived()
			blind = false
		far_[0] = [52.0, 33.0, 22.0][k]
		var s1 := f.along("b")
		var turn_ := f.yaw_at("b", 101.0) - f.yaw_at("b", s1)              # unseen he is put back to where the road runs straight
		p.put(f.spot_at("b", 101.0), p.rotation.y + turn_, p.cam.rotation.x)
		s1 = 101.0
		var near: Array = [[[0, 1.9, 1.15]], [[0, 2.6, -1.2], [1, 1.5, 1.05]], [[0, 5.8, -2.0], [1, 5.8, -1.2], [2, 5.8, -0.4], [3, 5.8, 0.4], [4, 5.8, 1.2], [5, 5.8, 2.0]]][k]
		for q in near: _crow(f, q[0], _by(f, s1 + q[1] + (0.16 * sin(q[0] * 2.6) if k == 2 else 0.0), q[2] + (0.08 * sin(q[0] * 4.1) if k == 2 else 0.0)) + Vector3.DOWN * (0.12 + 0.11 * sin(q[0] * 1.9)))
		if k == 2: f.to_s = s1 + 5.0
		await eyes_open(0.0)
		Snd.sfx("cloth_wind", p.global_position - p.cam.global_basis.z * 2.0, -2)
		await wait(0.6)
		if k == 0:
			await say("DA_07")
			await p.look_to(f.crows[0][0] + Vector3.UP * 1.0, 0.7)
			await say("DA_08")
		elif k == 1: await say("DA_09")
		else:
			p.look_to(_by(f, s1 + 5.8, 0.0) + Vector3.UP * 1.1, 0.7)
			await say("DA_10")
		if k < 2:
			var s2 := f.along("b")
			_walk_to([f.spot_at("b", s2 + 3.0), f.spot_at("b", s2 + 6.0)], "h_road")
			while f.along("b") < s2 + 2.6 and not lids.shut: await tick
			_arrived()
	# they stand across the road, and only let him through while he does not look
	await say("DA_11")
	var row := f.to_s + 0.8
	lids.threat = func(d: float):
		for i in 6:
			var w: Person = walkers[i]
			w.pose = "stand"
			w.global_position = _by(f, row + 0.15 * sin(i * 2.0), (i - 2.5) * 0.8 + signf(i - 2.5) * 0.75 * clampf(1.6 - absf(f.along("b") - row), 0.0, 1.0))
			w.rotation.y = f.yaw_at("b", row)
			w.watch = p
			w.stare = true
			w.parts.torso.rotation.x = 0.35 * d
	lids.pace = 9.0
	var whispered := false
	var thrown := 0
	while true:
		if not lids.shut:
			f.to_s = row - 0.9
			await eyes_shut("h_row")
			f.to_s = 170.0
		lids.lock = thrown >= 2                                          # by now they stay shut until he is through
		blind = true
		_walk_to([f.spot_at("b", row), f.spot_at("b", row + 3.0), f.spot_at("b", row + 7.0)], "h_row")
		var still_ := 0.0
		while lids.shut and f.along("b") < row + 2.4:
			still_ = _standing(still_, await tick, "h_row")
			if not whispered and f.along("b") > row - 1.4:
				whispered = true
				Snd.sfx("breath_ear", p.cam.global_position + p.cam.global_basis.x * 0.3, 2)
				hud.hear("DA_12", 3.0)
		_arrived()
		blind = false
		if f.along("b") >= row + 2.4: break
		if absf(f.along("b") - row) < 2.2:                               # eyes open between them: a sack with no face, a hand's breadth away
			thrown += 1
			p.frozen = true
			_crow(f, 2, p.global_position - p.global_basis.z * 0.62 + Vector3.DOWN * 0.05)
			Snd.sfx("scare", Vector3.INF, -13)
			p.shake(0.5)
			await wait(0.55)
			await hud.fade(1, 0.05)
			p.put(f.spot_at("b", row - 4.5), f.yaw_at("b", row - 4.5))
			_crow(f, 2, _by(f, row, -0.4) + Vector3.DOWN * 0.10)
			await wait(0.5)
			hud.fade(0, 0.5)
			p.frozen = false
	for i in 6: _crow(f, i, _by(f, 98.0, 60.0 + i))
	hud.done("DT_01")
	for a in band: if is_instance_valid(a): create_tween().tween_property(a, "volume_db", 0.0, 1.4)
	lids.lock = true                                                     # the next thing he sees is the tent
	await wait(1.6)
	await hud.fade(1, 0.15)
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
	for q in [["crowd", Vector3(-2, 1, -5), 2.0], ["crowd", Vector3(2, 1, -13), 1.0], ["crockery", Vector3(2.3, 1, -8), -3.0], ["wedding_horn", Vector3(0, 1.5, -19), -9.0]]:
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
	lids.begin(t)
	t.seat_guests(lids.ghosts, -1)
	t.crowd.visible = true
	_feast_on(t)
	Snd.air({"night_wind": 0.3}, {}, 1.0)
	hud.fade(0, 1.6)
	hud.hear("DS_02", 4.0)
	await wait(1.4)
	await say("DB_01")
	hud.task(["DT_02"])
	_walk_to([Vector3(0, 0, 4), Vector3(0, 0, -0.6), Vector3(0, 0, -2.6)], "h_intent")
	while p.global_position.z > -1.0: await tick
	_arrived()
	hud.done("DT_02")
	await say("DB_02")
	await wait(0.7)
	await say("DB_03")
	Snd.sfx("chair", Vector3(1.4, 0.4, -5.6), 0)
	await say("DB_04")
	await say("DB_05")
	hud.add_task("DT_03")
	# the first look: they are all there
	lids.pace = 9.0
	await eyes_shut()
	_feast_to(5.0, 0.3)
	await wait(1.7)
	await say("DB_06")
	await eyes_open(1.0)
	_feast_to(0.0)
	await wait(0.4)
	await say("DB_07")
	_walk_to([Vector3(0, 0, -5), Vector3(0, 0, -9.6), Vector3(0, 0, -12)], "h_far")
	while p.global_position.z > -9.0: await tick
	_arrived()
	# the second: silence, and one chair is empty
	_feast_to(-60.0, 0.03)
	Snd.hold_breath(0.0, 0.05)
	hud.hear("DS_03", 2.5)
	await wait(1.3)
	await say("DB_08")
	t.mood = "still"
	var free_ := 0
	for k in t.seats.size(): if t.seats[k].at.distance_to(Vector3(0.9, 0, p.global_position.z - 2.6)) < t.seats[free_].at.distance_to(Vector3(0.9, 0, p.global_position.z - 2.6)): free_ = k
	t.empty_seat(free_)
	var tall := lids.ghost("vil2", Vector3.ZERO, 0.0, "stand", 1.16)
	tall.stare = true
	tall.watch = p
	tall.visible = false
	lids.pace = 8.0
	await eyes_shut()
	tall.position = p.global_position + p.global_basis.z * 1.0
	tall.rotation.y = p.rotation.y
	tall.visible = true
	lids.threat = func(d: float):
		tall.global_position = tall.global_position.lerp(p.global_position + (tall.global_position - p.global_position).normalized() * lerpf(1.0, 0.55, d), 1.0 - exp(-12.0 * get_process_delta_time()))
		tall.face_to(p.global_position, 0.1)
	await wait(1.3)
	Snd.sfx("breath_ear", p.cam.global_position + p.global_basis.z * 0.3, 3)
	await eyes_open(1.6)
	lids.threat = Callable()
	tall.queue_free()
	Snd.sfx("chair", p.global_position + p.global_basis.z * 1.4, 1)
	hud.hear("DS_04", 3.0)
	await wait(0.9)
	await p.look_to(t.seats[free_].at + Vector3.UP * 0.5, 0.8)
	await say("DB_09")
	_feast_to(-9.0, 2.0)
	_walk_to([Vector3(0, 0, -12), Vector3(-0.5, 0, -16.4), Vector3(-1.0, 0, -17.2)], "h_far")
	var slip := t.add_item("myname_item", Vector3(-1.50, 0.485, -17.6), Vector3(-PI / 2, 0, PI / 2))
	while p.global_position.distance_to(Vector3(-1.0, p.global_position.y, -17.0)) > 1.5: await tick
	_arrived()
	hint = ""
	spot("myname", Place.box(-1.50, 0.40, -17.6, 0.42, 0.30, 0.42), "look", 1.9)
	await use("myname")
	t.cool("myname")
	await inspect("myname_item", ["DB_10"])
	slip.visible = true
	var a_: Dictionary = Save.story.answers
	await say("DB_12" if a_.get("opened_door", "no") in ["yes", true, "1"] else "DB_11")
	await say("DB_13")
	hud.hear("DB_14" if int(a_.get("turned", 0)) > 0 else "DB_15", 3.5)
	# the third: ninety-nine heads
	var kin: Array = []
	for i in 4:
		var q: Array = t.data.family[[0, 1, 2, 3][i]] if i < 4 else []
		var who_: Person = lids.ghost(["dad", "mum", "tham", "ti"][i], Vector3(q[0], 0, -q[1]), atan2(-cos(q[2]), sin(q[2])), "sit")
		who_.stare = true
		who_.stare_pace = 9.0
		kin.append(who_)
	lids.pace = 9.0
	p.frozen = true
	p.look_to(Vector3(-2.25, 0.95, -17.6), 0.7)
	await wait(0.4)
	await eyes_shut()
	_feast_to(-60.0, 0.03)
	await wait(1.0)
	for q in kin: q.watch = p
	Snd.sfx("bamboo_groan", Vector3(-2, 1, -17), 0)
	await wait(1.3)
	p.look_to(Vector3(0.1, 1.15, -10.0), 1.0)
	await wait(0.75)
	t.mood = "look"
	Snd.sfx("scare", Vector3.INF, -12)
	Snd.sfx("bamboo_groan", Vector3(0, 2, -14), 4)
	await eyes_open(1.7)
	p.frozen = false
	t.power = 0.42
	hud.done("DT_03")
	await wait(0.8)
	await say("DB_16")

# ---------- 23. count to ten ----------
func _c2_eyes() -> void:
	var fresh := not room is Tent
	var t := _tent(-16.6)
	if fresh: hud.fade(1, 0)
	t.power = 0.42
	Snd.silence(0.2)
	Snd.hold_breath(0.0, 0.05)
	lids.begin(t)
	for q in ["glare_l", "glare_r"]: t.vis_(q, true)
	if fresh: hud.fade(0, 1.0)
	hud.task(["DT_04"])
	_walk_to([Vector3(0, 0, -17.6), Vector3(0, 0, -19.0)], "h_long")
	while p.global_position.z > -18.2 or absf(p.global_position.x) > 1.7: await tick
	_arrived()
	var fire := func():
		while scene == "c2_eyes" and is_instance_valid(t):
			Snd.sfx("spark", Vector3(0, 1.1, -19.9), -8)
			await wait(0.55)
	fire.call()
	await say("DC_01")
	if absf(p.global_position.x) < 0.8:
		_walk_to([Vector3(0.95, 0, p.global_position.z), Vector3(1.6, 0, p.global_position.z)], "h_aside")
		hud.need("h_aside")
		while absf(p.global_position.x) < 0.8: await tick
		_arrived()
		hud.met()
	await wait(0.25)
	# behind him: two lamps that were not there
	var cat := Cat.make(false, true)
	t.add_child(cat)
	cat.position = Vector3(0, 0, -9.0)
	cat.scale = Vector3.ONE * 3.4
	cat.low = 1.0
	cat.blinks = false
	cat.watch = p.cam.global_position
	var shine := t.lamp(Vector3(0, 0.45, -9.6), Color(0.86, 0.90, 0.30), 0.0, 14.0, not Place.web)
	create_tween().tween_property(shine, "light_energy", 1.6, 0.8)
	p.look_to(Vector3(0, 1.0, -19.9), 0.9)
	var spark_ := StandardMaterial3D.new()
	spark_.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_.albedo_color = Color(0.95, 0.92, 0.25)
	var points: Array = []
	for x in [-0.455, -0.395, 0.395, 0.455]:                             # what stands behind him shines in the glass of the two photographs
		var m := MeshInstance3D.new()
		m.mesh = SphereMesh.new()
		(m.mesh as SphereMesh).radius = 0.011
		(m.mesh as SphereMesh).height = 0.022
		m.material_override = spark_
		t.add_child(m)
		m.position = Vector3(x, 1.075, -19.90)
		points.append(m)
	Snd.sfx("whisper", p.cam.global_position + p.cam.global_basis.x * 0.3, 0)
	await say("DC_02")
	await say("DC_03")
	await say("DC_04")
	await say("DC_05")
	lids.pace = 600.0
	lids.on = true
	var twin := Cat.make()                                              # the same one, as shut eyes see it
	lids.ghosts.add_child(twin)
	twin.scale = cat.scale
	twin.low = 1.0
	twin.blinks = false
	t.seat_guests(lids.ghosts, -1)
	t.mood = "look"
	var her := lids.ghost("mum", Vector3(0.0, 0, -21.0), 0.0, "stand", 1.06)
	her.visible = false
	var turned := [false]
	step = "shut"
	hud.need("h_count")
	while not lids.shut and not turned[0]:
		await tick
		cat.watch = p.cam.global_position
		if _facing(cat.global_position) > 0.55: turned[0] = true
	step = ""
	hud.met()
	if lids.shut:
		hud.help("h_dont", 6.0)
		var near := [9.0]
		var tread := func():
			while scene == "c2_eyes" and lids.shut and is_instance_valid(cat):
				Snd.sfx("thud", cat.global_position + Vector3.UP * 0.2, -8, 0.7)
				await wait(0.95)
		hud.hear("DS_05", 4.0)
		tread.call()
		for q in [["DC_06", 6.6], ["DC_07", 4.4], ["DC_08", 3.4], ["DC_09", 2.3], ["DC_10", 2.75]]:
			var from: float = near[0]
			near[0] = q[1]
			quick(from, q[1], 2.4, func(v: float):
				if not is_instance_valid(cat): return
				var way_ := (Vector3(0, 0, -9) - p.global_position)
				way_.y = 0
				cat.global_position = Vector3(p.global_position.x, 0, p.global_position.z) + way_.normalized() * v
				cat.pace = 1.0
				cat.face_to(p.global_position)
				cat.low = remap(v, 9.0, 2.75, 1.0, 0.45)
				twin.global_transform = cat.global_transform
				twin.low = cat.low
				twin.watch = p.cam.global_position
				shine.position = cat.global_position + Vector3(0, 1.0, 0))
			if q[0] == "DC_08":                                          # she stands on the other side of the table; then she leans over it
				her.visible = true
				her.pose = "reach"
			elif q[0] == "DC_09":
				glide(her, "position", Vector3(0.0, 0.15, -20.1), 2.0)
				glide(her, "scale", Vector3.ONE * 1.7, 2.0)
			elif q[0] == "DC_10": her.visible = false
			await say(q[0])
			await wait(0.25)
			if not lids.shut: break
		if lids.shut:
			Snd.sfx("sniff", p.cam.global_position + p.global_basis.z * 0.3, 4)
			await wait(1.5)
			await eyes_open(0.0)
		else: turned[0] = true
	Save.story.answers["c2_turned"] = "yes" if turned[0] else "no"
	Save.write()
	# it stands up
	if lids.shut: lids.put(false)
	lids.on = false
	p.frozen = true
	if turned[0] and cat.global_position.distance_to(p.global_position) > 5.0:
		await p.look_to(cat.global_position + Vector3.UP * 0.6, 0.6)
		await wait(0.7)
	Snd.sfx("cat_growl", cat.global_position + Vector3.UP, -2, 0.55)
	var big := cat.scale.x
	for m in points: m.queue_free()
	p.look_to(cat.global_position + Vector3.UP * 2.45, 1.9)
	await quick(0.0, 1.0, 2.1, func(k: float):
		if not is_instance_valid(cat): return
		cat.low = lerpf(cat.low, 0.0, minf(1.0, k * 0.12))
		cat.scale = Vector3.ONE * lerpf(big, 7.4, k * k)
		cat.watch = p.cam.global_position
		shine.position = cat.global_position + Vector3(0, 0.4 + 2.0 * k, 0)
		shine.light_energy = 1.6 + k)
	Snd.sfx("scare_big" if Snd.has("scare_big") else "scare", Vector3.INF, -16)
	p.shake(0.6)
	await say("DC_11")
	await _run_for_it(t, cat, shine)
## Past the long table, through the slit in the back wall, and on: cloth, cloth, cloth, and his own front door.
func _run_for_it(t: Tent, cat: Cat, shine: OmniLight3D) -> void:
	p.frozen = false
	hud.need("h_run2")
	Snd.beds({"heart": 0.6, "wedding_drum": 0.7}, 0.3)
	var way_: Array = [Vector3(2.15, 0, -18.7), Vector3(2.55, 0, -20.4), Vector3(3.15, 0, -21.8)]
	for q in range(1, t.data.way.size() - 1): way_.append(Vector3(t.data.way[q][0], 0, -t.data.way[q][1]))
	way_.append(Vector3(0, 0, -48.5))
	_walk_to(way_, "h_run2")
	fleeing = true
	var mine := t.lamp(p.global_position + Vector3.UP * 1.9, Color(1.0, 0.50, 0.30), 0.0, 7.5, false)      # the lanterns outside shine through the cloth where he runs
	var behind := 5.0
	var still_ := 0.0
	var fell := false
	var beat := 0.0
	var said := false
	while p.global_position.z > -46.2:
		var dt: float = await tick
		var here := p.global_position
		var fast := Vector2(p.velocity.x, p.velocity.z).length()
		still_ = still_ + dt if fast < 0.8 else 0.0
		behind = clampf(behind + (0.5 if fast > 3.0 else (-0.35 if fast > 0.8 else -1.5)) * dt, 2.1, 6.0) if still_ < 2.2 else behind - dt * 2.6
		var s := t.along(here) if here.z < -21.0 else 0.0
		var at_ := t.way(s - behind) if s > behind else Vector3(lerpf(2.6, 0.0, clampf(behind / 6.0, 0, 1)), 0, maxf(-20.2, here.z + behind))
		cat.global_position = cat.global_position.move_toward(at_, dt * maxf(7.0, fast * 1.8))
		cat.pace = 3.0
		cat.scale = Vector3.ONE * (5.6 if here.z < -21.0 else 7.4)
		cat.low = 0.25 + 0.12 * sin(beat * 9.0)
		cat.face_to(here)
		cat.watch = p.cam.global_position
		shine.position = cat.global_position + Vector3(0, 1.3, 0) + (here - cat.global_position).normalized() * 0.9
		mine.position = here + Vector3(-sin(p.rotation.y) * 1.2, 1.9, -cos(p.rotation.y) * 1.2)
		mine.light_energy = (1.5 if here.z < -20.5 else 0.0) * (0.85 + 0.15 * sin(beat * 11.0) * sin(beat * 4.3))
		beat += dt
		if fmod(beat, 0.36) < dt: Snd.sfx("thud", cat.global_position, -3, 0.8)
		if fmod(beat, 2.7) < dt: Snd.sfx("cat_growl", cat.global_position + Vector3.UP, 2, 0.6)
		if not said and s > 9.0:
			said = true
			hud.met()
			hud.hear("DC_12", 3.0)
		if behind < 0.7:
			if fell: break
			fell = true
			Snd.sfx("cat_hiss", Vector3.INF, -2, 0.7)
			p.shake(0.7)
			await hud.fade(1, 0.06)
			await wait(0.7)
			p.put(t.way(1.2) if here.z < -21.0 else Vector3(1.9, 0.05, -18.6), PI * 0.0)
			behind = 6.0
			still_ = 0.0
			route = way_.duplicate() if here.z > -21.0 else way_.slice(3)
			hud.fade(0, 0.3)
	fleeing = false
	_arrived()
	hud.met()
	p.frozen = true
	Snd.sfx("door_slam", Vector3.INF, 0)
	await hud.fade(1, 0.05)
	Snd.silence()

# ---------- 24. the door is held ----------
const LEAN := {"bar_front": [Vector3(1.02, 0.80, -0.20), Vector3(0.10, 0, 1.50)], "bar_win0": [Vector3(-2.66, 0.74, -0.18), Vector3(0.10, 0, 1.48)], "bar_win1": [Vector3(2.12, 0.74, -0.18), Vector3(0.10, 0, -1.50)], "bar_side": [Vector3(4.56, 0.66, -3.02), Vector3(1.48, 0, 0)]}
const HOLE := Vector3(2.96, 1.50, -0.10)
## The house after the dream: every bar is out and leans on the wall; the doors are held from outside.
func _home2(lit: bool) -> House:
	var h := _house(4)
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
func _hole(h: House) -> void:                                           ## the hacked place in the right shutter
	for q in [[0.075, "wood_pale", 0.0], [0.046, "coal", -0.004]]:
		var m := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = q[0]
		c.bottom_radius = q[0] * 0.9
		c.height = 0.004
		c.radial_segments = 7
		m.mesh = c
		m.material_override = Place.surface(q[1])
		h.add_child(m)
		m.position = HOLE + Vector3(0, 0, -0.012 + q[2])
		m.rotation = Vector3(PI / 2, 0, 0)
		_marks.append(m)
func _c2_held() -> void:
	hud.fade(1, 0)
	var h := _home2(false)
	p.sit(Vector3(-0.72, 0.42, -3.55), PI, false, 1.2, 0.0)
	Snd.sfx("wake_gasp", Vector3.INF, -3)
	hud.hear("DS_06", 2.5)
	h.moon = 0.3
	await wait(1.1)
	hud.fade(0, 1.4)
	p.shake(0.4)
	await wait(1.0)
	await say("DD_01")
	await say("DD_02")
	p.can_rise = true
	step = "rise"
	while p.seat != Vector3.INF: await tick
	step = ""
	hud.task(["DT_05"])
	spot("door2", Place.box(0, 0.9, -0.12, 1.2, 0.9, 0.16), "open", 1.5)["front"] = Vector3(0, 0, -1)
	hint = "h_door"
	await use("door2")
	hint = ""
	p.frozen = true
	await p.look_to(h.find("bar_front").global_position, 0.8)
	await say("DD_03")
	await p.look_to(Vector3(0, 1.2, 0), 0.6)
	Snd.sfx("thud", Vector3(0, 1.1, 0), -2)
	p.shake(0.25)
	await wait(0.7)
	await say("DD_04")
	# he pulls; it gives as much as he gives, and pulls back
	var pulling := [true]
	var leaves := func():
		var v := 0.0
		while pulling[0] and is_instance_valid(h):
			var dt: float = await tick
			v = lerpf(v, fposmod(job.done * 3.0, 1.0) * 0.085 if job.on else 0.0, minf(1.0, dt * 9.0))
			for q in [["front_a", 1.0], ["front_b", -1.0]]: h.find(q[0]).rotation.y = h.find(q[0]).get_meta("yaw") + v * q[1]
	leaves.call()
	await work("drag", {"paths": [Vector2.DOWN, Vector2.DOWN, Vector2.DOWN], "every": 0.33}, "door_creak", "w_tug")
	pulling[0] = false
	p.frozen = true
	for q in ["front_a", "front_b"]: h.find(q).rotation.y = h.find(q).get_meta("yaw")
	Snd.sfx("door_slam", Vector3(0, 1.1, 0), -5)
	p.shake(0.6)
	await wait(0.8)
	await say("DD_05")
	await say("DD_06")
	p.frozen = false
	# what fills the door
	lids.begin(h)
	lids.far = 60.0
	var c := Cat.make()
	lids.ghosts.add_child(c)
	c.scale = Vector3.ONE * 8.6
	c.position = Vector3(0.35, 0.0, 2.35)
	c.rotation.y = PI + 0.55
	c.low = 0.30
	c.see(false)
	c.blinks = false
	lids.pace = 8.0
	await eyes_shut()
	p.frozen = true
	p.look_to(Vector3(0.1, 1.7, 1.0), 0.8)
	hud.hear("DS_07", 3.5)
	Snd.sfx("purr", Vector3(0, 1.5, 0.8), 0, 0.5)
	c.watch = p.cam.global_position
	await wait(1.9)
	if lids.shut:
		c.see(true)
		Snd.sfx("scare", Vector3.INF, -19)
		await quick(0.30, 0.72, 1.6, func(v: float): if is_instance_valid(c): c.low = v)
	p.frozen = false
	await eyes_open(0.4)
	Snd.sfx("thud", Vector3(0, 1.0, 0), 2, 0.7)
	await say("DD_07")
	lids.stop()
	hud.done("DT_05")
	h.cool("door2")
	extra("x_seal", Place.box(0.30, 0.18, -0.12, 0.22, 0.20, 0.16), ["DD_11"], 1.7)
	# the window
	await say("DD_08")
	hud.add_task("DT_06")
	spot("knife2", ["knife"], "take", 1.7)
	await use("knife2")
	h.cool("knife2")
	h.vis("knife", false)
	Snd.sfx("pick_up")
	_hold_knife(h)
	spot("win", Place.box(2.9, 0.95, -0.13, 0.9, 0.8, 0.16), "chop", 1.5)["front"] = Vector3(0, 0, -1)
	await use("win")
	h.cool("win")
	p.frozen = true
	await p.look_to(HOLE, 0.5)
	await work("drag", {"paths": [Vector2(0.6, 0.8), Vector2(-0.6, 0.8), Vector2(0.6, 0.8), Vector2(-0.6, 0.8)], "every": 0.24, "bad": "block"}, "block", "w_chop", func(): pass)
	p.frozen = true
	for i in 2:
		Snd.sfx("block", HOLE, -3, 0.8)
		h.burst(HOLE + Vector3(0, 0, -0.03), Color(0.72, 0.58, 0.38), 14, 1.6, 0.018)
		await wait(0.28)
	_hole(h)
	drop_hand()
	h.vis("knife", true)
	await say("DD_09")
	p.frozen = false
	spot("hole", AABB(HOLE - Vector3(0.16, 0.16, 0.10), Vector3(0.32, 0.32, 0.12)), "look", 1.5)
	await use("hole")
	h.cool("hole")
	await _peek(h)
	await say("DD_10")
	await wait(1.1)
	Snd.hold_breath(0.0, 0.05)
	var e := Cat.make(false, true)
	h.add_child(e)
	e.scale = Vector3.ONE * 13.0
	e.low = 0.0
	e.blinks = false
	e.position = Vector3(HOLE.x + 0.37, HOLE.y - 0.335 * 13.0, 3.25)          # one eye fills the hole
	e.rotation.y = PI
	e.see(false)
	await wait(0.6)
	e.see(true)                                                          # they were shut. They were there all the time
	await wait(0.30)
	Snd.sfx("scare", Vector3.INF, -18)
	await wait(1.25)
	p.shake(0.8)
	Snd.sfx("gasp", Vector3.INF, 0)
	e.queue_free()
	await _unpeek(h, Vector3(2.5, 0.17, -1.35))
	p.frozen = false
	hud.done("DT_06")
	await wait(1.0)
	await say("DD_12")
func _hold_knife(h: House) -> void:
	drop_hand()
	_carry = Node3D.new()
	var m := h.find("knife").duplicate() as MeshInstance3D
	m.visible = true
	m.transform = Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0, -0.06, 0))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_carry.add_child(m)
	_carry.scale = Vector3.ONE * 0.62
	p.hand.add_child(_carry)
var _board: MeshInstance3D
## His eye at the hole.
func _peek(h: House) -> void:
	p.frozen = true
	await hud.fade(1, 0.14)
	p.sit(Vector3(HOLE.x, HOLE.y - 0.62, HOLE.z - 0.145), PI, false, 0.35, 0.0)
	h.vis("shutter_1", false)
	for q in _marks: if is_instance_valid(q) and q.position.distance_to(HOLE) < 0.1: q.visible = false
	_board = _item("hole_item")
	h.add_child(_board)
	_board.position = HOLE + Vector3(0, 0, -0.05)
	_board.rotation.y = PI
	h.moon = 0.85
	p.zoom(52, 0.1)
	await hud.fade(0, 0.25)
func _unpeek(h: House, to: Vector3) -> void:
	await hud.fade(1, 0.05)
	if is_instance_valid(_board): _board.queue_free()
	h.vis("shutter_1", true)
	for q in _marks: if is_instance_valid(q): q.visible = true
	h.moon = 0.12
	p.zoom(62, 0.1)
	p.stand(to)
	p.rotation.y = PI
	await wait(0.25)
	hud.fade(0, 0.4)

# ---------- 25. the letters ----------
func _c2_letters() -> void:
	var fresh := not room is House
	if fresh: hud.fade(1, 0)
	var h := _home2(false)
	_hole(h)
	if fresh:
		p.put(Vector3(1.6, 0.17, -1.2), PI * 0.75)
		hud.fade(0, 1.2)
	lids.begin(h)
	lids.on = false
	hud.task(["DT_07"])
	spot("lamp2", ["lamp_table"], "light_", 1.6)
	await use("lamp2")
	h.cool("lamp2")
	Snd.sfx("match", h.at("lamp_table"), 0)
	await wait(0.5)
	lamp_up(true)
	spot("biscuit", Place.box(-3.62, 0.12, -3.62, 0.34, 0.24, 0.34), "take", 1.8)
	await use("biscuit")
	h.cool("biscuit")
	await say("DE_01")
	Snd.sfx("trunk_open", Vector3.INF, -6, 1.4)
	await inspect("l20_item", ["DE_02", "DE_03"])
	await inspect("l23_item", ["DE_04", "DE_05"], -1, "paper_small")
	hud.done("DT_07")
	await say("DE_06")
	# the cats on the wall
	hud.add_task("DT_08")
	spot("hole", AABB(HOLE - Vector3(0.16, 0.16, 0.10), Vector3(0.32, 0.32, 0.12)), "look", 1.5)
	await use("hole")
	h.cool("hole")
	await _peek(h)
	await say("DE_07")
	var cats: Array = []
	for i in 17:
		var c := Cat.make()
		lids.ghosts.add_child(c)
		c.scale = Vector3.ONE * (1.55 + 0.4 * fmod(i * 0.61, 1.0))
		c.position = Vector3(-3.4 + 0.78 * i, 1.25, 8.6 + 0.2 * sin(i * 1.3))
		c.rotation.y = PI + 0.25 * sin(i * 2.1)
		c.low = 0.35 * fmod(i * 0.37, 1.0)
		c.see(false)
		cats.append(c)
	lids.far = 34.0
	lids.pace = 8.0
	var from: Array = cats.map(func(c): return c.position)
	lids.threat = func(d: float):                                       # one after the other opens its eyes, and then they come down
		for i in cats.size():
			var k: int = [8, 3, 12, 6, 10, 1, 15, 5, 13, 9, 0, 7, 16, 2, 11, 4, 14][i]
			var q: Cat = cats[k]
			q.watch = p.cam.global_position
			if d > 0.03 + 0.022 * i and not q.eyes.visible: q.see(true)
			var come_ := clampf((d - 0.48 - 0.035 * i) * 2.6, 0.0, 1.0)
			q.position = from[k].lerp(Vector3(HOLE.x + (k - 8) * 0.42, 0.0, 2.2 + 0.18 * absf(k - 8.0)), come_)
			q.pace = 2.0 if come_ > 0.0 and come_ < 1.0 else 0.0
	await eyes_shut()
	p.zoom(34, 1.2)
	Snd.sfx("bamboo_groan", Vector3(3, 1, 6), -2)
	await eyes_open(3.8)
	p.zoom(52, 0.4)
	Snd.sfx("rat_run", Vector3(3, 0.5, 1.5), 3)
	await wait(0.5)
	await say("DE_08")
	await _unpeek(h, Vector3(2.5, 0.17, -1.35))
	p.frozen = false
	for c in cats: c.queue_free()
	lids.threat = Callable()
	lids.on = false
	hud.done("DT_08")
	# the chest in the loft
	await inspect("l05_item", ["DE_09", "DE_10"], -1, "paper_small")
	await wait(0.3)
	Snd.sfx("bed_creak", Vector3(-3.4, 2.4, -3.6), 5, 0.8)
	await say("DE_11")
	hud.add_task("DT_09")
	await _loft(h)
	hud.done("DT_09")
	# the cradle
	await inspect("l09_item", ["DE_15", "DE_16"], -1, "paper_small")
	await say("DE_17")
	hud.add_task("DT_10")
	await _cradle(h)
	hud.done("DT_10")
	# the last word
	await inspect("l12_item", ["DE_19", "DE_20"], -1, "paper_small")
	await say("DE_21")
	hud.add_task("DT_11")
	await _she_writes(h)
	hud.done("DT_11")
func _loft(h: House) -> void:
	var chest := _item("chest_item")
	h.add_child(chest)
	Place.dress(chest)
	chest.position = Vector3(-3.72, 2.265, -3.62)
	chest.rotation.y = 0.9
	_marks.append(chest)
	var lid := _item("chestlid_item")
	chest.add_child(lid)
	lid.position = Vector3(0, 0.34, -0.20)
	lid.rotation.x = -1.2
	var book := _item("ledger_item")
	h.add_child(book)
	book.position = Vector3(-3.18, 2.275, -3.98)
	book.rotation = Vector3(-PI / 2, 0.9, 0)
	_marks.append(book)
	spot("ladder", Place.box(-2.25, 0.4, -4.9, 0.6, 1.4, 0.5), "climb", 1.7)
	await use("ladder")
	h.cool("ladder")
	p.frozen = true
	for i in 3:
		Snd.sfx("bamboo_groan" if i == 1 else "bed_creak", Vector3(-2.25, 0.6 + 0.6 * i, -4.9), -4)
		await wait(0.3)
	await hud.fade(1, 0.2)
	p.sit(Vector3(-2.35, 2.42, -4.45), 2.0, false, 1.0, -0.25)
	await hud.fade(0, 0.35)
	p.frozen = false
	await wait(0.6)
	# her pulling, him pulling back; and on the beam above them the one it is about
	var mum := lids.ghost("mum", Vector3(-3.15, 2.27, -3.30), -PI / 2 - 0.4, "crouch")
	var dad := lids.ghost("dad", Vector3(-4.20, 2.27, -2.95), PI / 2 + 0.3, "reach")
	for q in [mum, dad]: q.scale = Vector3.ONE * 0.86
	var c := Cat.make()
	lids.ghosts.add_child(c)
	c.scale = Vector3.ONE * 2.0
	c.low = 0.9
	c.position = Vector3(-3.55, 3.42, -2.35)
	c.rotation.y = PI * 0.75
	c.see(false)
	lids.far = 24.0
	lids.pace = 9.0
	var hit := [false]
	lids.threat = func(d: float):
		dad.pose = "wave" if d < 0.24 else ("stand" if d < 0.36 else "crouch")
		if d > 0.24 and not hit[0]:
			hit[0] = true
			glide(dad, "rotation:y", -PI / 2 + 0.2, 0.9)                 # he turns away from her and goes down
			Snd.sfx("thud", Vector3(-3.6, 2.8, -3.2), 0, 1.2)
		mum.pose = "crouch"
		if d > 0.46: c.see(true)
		c.watch = p.cam.global_position if d > 0.62 else dad.global_position + Vector3.UP
		c.position = Vector3(-3.55, 3.42, -2.35).lerp(Vector3(-2.95, 3.05, -3.55), clampf((d - 0.62) * 2.6, 0.0, 1.0))
	await eyes_shut()
	await wait(3.6)
	if lids.shut: hud.hear("DE_12", 3.0)
	await eyes_open(1.6)
	Snd.sfx("tile_step", Vector3(-3.0, 3.6, -2.6), 2)
	lids.threat = Callable()
	for q in [mum, dad, c]: q.queue_free()
	lids.on = false
	spot("ledger", AABB(book.position - Vector3(0.2, 0.05, 0.2), Vector3(0.4, 0.2, 0.4)), "read", 2.4)
	await use("ledger")
	h.cool("ledger")
	await inspect("ledger_item", ["DE_13", "DE_14"], -1, "page")
	p.frozen = true
	await hud.fade(1, 0.2)
	p.stand(Vector3(-2.35, 0.17, -4.0))
	p.rotation.y = 0.0
	await wait(0.2)
	hud.fade(0, 0.4)
	p.frozen = false
func _cradle(h: House) -> void:
	var at_ := Vector3(-2.55, 0.80, -2.05)
	var nest := h.find("cradle")
	var swing_ := func():
		var t := 0.0
		while scene == "c2_letters" and is_instance_valid(nest) and t < 60.0:
			t += await tick
			if is_instance_valid(nest): nest.rotation.z = 0.10 * sin(t * 1.9)
	swing_.call()
	var c := Cat.make(true)
	lids.ghosts.add_child(c)
	c.scale = Vector3.ONE * 1.5
	c.position = Vector3(-3.38, 0.15, -1.95)                              # it stands sideways: that tail must be seen
	c.rotation.y = PI / 2 + 0.25
	var basket := nest.duplicate() as MeshInstance3D
	lids.ghosts.add_child(basket)
	Lids.black(basket)
	basket.transform = nest.transform
	await _after(at_, Vector3(-2.35, 0.17, -1.35), 1.25, "", "rock", 2.6)
	hint = ""
	lids.pace = 20.0                                                     # the only one that does not come nearer
	lids.far = 20.0
	lids.threat = func(_d: float):
		c.watch = p.cam.global_position
		basket.rotation.z = nest.rotation.z
	await eyes_shut()
	p.look_to(Vector3(-3.05, 0.60, -2.0), 0.8)
	Snd.sfx("purr", Vector3(-2.15, 0.3, -2.25), 0)
	await wait(1.6)
	await say("DE_18")
	await eyes_open(0.8)
	for q in [c, basket]: q.queue_free()
	lids.threat = Callable()
	lids.on = false
func _she_writes(h: House) -> void:
	hint = "h_table"
	await reach(Vector3(0.0, 0.17, -1.55), 1.15)
	hint = ""
	var mum := lids.ghost("mum", Vector3(0.92, 0.0, -1.30), PI, "write")
	mum.seat = 0.56
	var c := Cat.make()
	lids.ghosts.add_child(c)
	c.scale = Vector3.ONE * 4.6
	c.blinks = false
	c.see(false)
	lids.far = 18.0
	lids.pace = 8.0
	var said := [false]
	var pen := func():
		while scene == "c2_letters" and not said[0]:
			if lids.shut: Snd.sfx("pencil", Vector3(0.92, 0.9, -1.8), 4)
			await wait(1.1)
	pen.call()
	lids.threat = func(d: float):
		var back := p.global_basis.z
		c.global_position = p.global_position + back * lerpf(3.0, 1.7, d)
		c.face_to(p.global_position)
		c.watch = p.cam.global_position
	await eyes_shut()
	p.look_to(Vector3(0.92, 1.2, -1.5), 0.6)
	await wait(2.6)
	said[0] = true
	mum.pose = "sit"
	mum.stare = true
	mum.stare_pace = 7.0
	mum.watch = p
	await wait(0.9)
	c.see(true)
	await say("DE_22")
	Snd.sfx("sniff", p.cam.global_position + p.global_basis.z * 0.35, 4, 0.7)
	await eyes_open(1.2)
	said[0] = true
	_dim(0.0)
	Snd.sfx("scare", Vector3.INF, -14)
	p.shake(0.4)
	await wait(0.9)
	_dim(1.25)
	for q in [mum, c]: q.queue_free()
	lids.threat = Callable()
	lids.on = false

# ---------- 26. the lamp held high ----------
func _c2_marks() -> void:
	var fresh := not room is House
	if fresh: hud.fade(1, 0)
	var h := _home2(false)
	_hole(h)
	lamp_up(true)
	if fresh:
		p.put(Vector3(-0.35, 0.17, -1.9), -PI / 2)
		hud.fade(0, 1.2)
	lids.begin(h)
	lids.on = false
	hud.task(["DT_12"])
	await say("DF_01")
	await _two_letters()
	hud.done("DT_12")
	await say("DF_04")
	await wait(0.5)
	# up with the lamp
	Snd.sfx("claw", Vector3(-1.65, 0.6, -2.6), 0)
	p.frozen = true
	await p.look_to(Vector3(-1.65, 1.0, -2.6), 0.9)
	h.vis("scratches", true)
	(h.find("scratches").get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("cut", 1.0)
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
	await say("DF_05")
	await say("DF_06")
	hud.add_task("DT_13")
	hud.hear("DS_08", 3.5)
	await _after(Vector3(0, 0.7, -0.15), Vector3(-0.2, 0.17, -1.0), 1.0, "h_marks", "claw", 2.6)
	await say("DF_07")
	# from the door: all of them, and all towards one place
	var cats: Array = []
	for i in 16:
		var c := Cat.make()
		lids.ghosts.add_child(c)
		c.scale = Vector3.ONE * (1.25 + 0.45 * fmod(i * 0.61, 1.0))
		var side := -1.0 if i % 2 else 1.0
		c.position = Vector3(side * (1.35 - 0.11 * (i / 2)), 0.15, -1.9 - 0.40 * (i / 2))
		c.rotation.y = PI + side * 0.22
		c.see(false)
		c.pace = 1.2
		cats.append(c)
	lids.far = 16.0
	lids.pace = 7.5
	var turns := [0]
	lids.threat = func(d: float):
		for i in cats.size():
			var q: Cat = cats[i]
			if d < 0.40 + 0.02 * i:
				q.position.z -= 0.14 * get_process_delta_time()
				continue
			if not q.eyes.visible:
				q.see(true)
				q.pace = 0.0
				turns[0] += 1
				if turns[0] == 1: Snd.sfx("scare", Vector3.INF, -14)
			q.face_to(p.global_position)
			q.watch = p.cam.global_position
			q.position = q.position.move_toward(Vector3(p.global_position.x + (i - 7.5) * 0.16, 0.15, p.global_position.z - 1.0), 0.8 * get_process_delta_time() * clampf((d - 0.7) * 4.0, 0.0, 1.0))
	p.look_to(Vector3(0, 1.0, -5.0), 0.9)
	await eyes_shut()
	Snd.sfx("claw", Vector3(-1.3, 0.8, -2.4), 4)
	Snd.sfx("claw", Vector3(1.3, 0.8, -3.4), 2, 0.9)
	await eyes_open(3.4)
	for c in cats: c.queue_free()
	lids.threat = Callable()
	lids.on = false
	Snd.sfx("rat_run", Vector3(0, 0.4, -4.4), 3)
	await wait(0.4)
	await say("DF_08")
	hint = "h_marks"
	await reach(Vector3(0, 0.17, -3.95), 0.9)
	hint = ""
	hud.done("DT_13")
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

# ---------- 27. four names ----------
const CORNERS := [["DG_13", "DG_V", ["DG_T", "DG_V", "DG_M"]], ["DG_14", "DG_T", ["DG_N", "DG_M", "DG_T"]], ["DG_15", "DG_M", ["DG_M", "DG_V", "DG_N"]], ["DG_16", "DG_N", ["DG_T", "DG_N", "DG_V"]]]
func _c2_names() -> void:
	var fresh := not room is House
	if fresh: hud.fade(1, 0)
	var h := _home2(false)
	_hole(h)
	lamp_up(true)
	h.held.set_meta("e", 1.5)
	h.vis("scratches", true)
	if fresh:
		p.put(Vector3(0, 0.17, -3.9), 0.0)
		hud.fade(0, 1.2)
	hud.task(["DT_14"])
	spot("ask", Place.box(0, 1.25, -5.0, 1.2, 0.5, 0.4), "askthem", 1.6)
	await use("ask")
	h.cool("ask")
	p.frozen = true
	glide(p, "global_position", Vector3(0, p.global_position.y, -4.05), 0.6)
	await wait(0.62)
	await p.look_to(Vector3(0, 1.45, -5.2), 0.7)
	await say("DG_01")
	await say("DG_02")
	await wait(2.2)
	var fall := create_tween().set_parallel()
	for q in ["photo_0", "photo_1"]:
		fall.tween_property(h.find(q), "rotation:x", 1.50, 0.16).set_ease(Tween.EASE_IN)
		fall.tween_property(h.find(q), "position:y", 1.31, 0.16)
		fall.tween_property(h.find(q), "position:z", -5.10, 0.16)
	await wait(0.15)
	Snd.sfx("block", Vector3(0, 1.3, -5.1), 1)
	p.shake(0.15)
	await wait(1.3)
	p.frozen = false
	hud.done("DT_14")
	spot("back_l", Place.box(-0.27, 1.22, -4.98, 0.26, 0.20, 0.34), "turnover", 1.7)
	await use("back_l")
	h.cool("back_l")
	h.vis("photo_0", false)
	await inspect("backong_item", ["DG_03", "DG_04"])
	await say("DG_05")
	await say("DG_06")
	spot("back_r", Place.box(0.27, 1.22, -4.98, 0.26, 0.20, 0.34), "turnover", 1.7)
	await use("back_r")
	h.cool("back_r")
	h.vis("photo_1", false)
	await inspect("backba_item", ["DG_07"])
	await inspect("idbo_item", ["DG_08"], -1, "paper_small")
	await inspect("idme_item", ["DG_09", "DG_10"], -1, "paper_small")
	await say("DG_11")
	# the lamp stands behind him now; both photographs lie before him
	p.frozen = true
	lamp_up(false)
	h.held = null
	h.light("lamp_table", true, 4.2)
	h.flames.lamp_table.omni_range = 9.0
	h.flames.lamp_table.omni_attenuation = 0.7
	h.flames.lamp_table.position = Vector3(0.15, 1.42, -2.15)             # so that no crockery stands in its light
	Snd.sfx("put_down", h.at("lamp_table"), 0)
	for q in [["idbo_item", -0.055], ["idme_item", 0.055]]:
		var m := _item(q[0])
		h.add_child(m)
		m.position = Vector3(q[1], 1.298, -4.90)
		m.rotation = Vector3(-PI / 2 + 0.25, 0, 0)
		m.scale = Vector3.ONE * 1.3
		_marks.append(m)
	p.put(Vector3(0.15, 0.17, -3.45), 0.0)
	var cat := Cat.make()
	h.add_child(cat)
	cat.shadow_only()
	cat.rotation.y = PI * 0.62
	var grown := [0.0]
	var want := [0.22]
	var on_ := [true]
	var grow_ := func():
		while on_[0] and is_instance_valid(cat):
			var dt: float = await tick
			if not is_instance_valid(cat): return
			grown[0] = move_toward(grown[0], want[0], dt * 0.16)
			var k: float = grown[0]
			cat.scale = Vector3.ONE * lerpf(0.42, 1.12, k)
			cat.position = h.flames.lamp_table.global_position.lerp(Vector3(lerpf(-1.15, -0.62, k), lerpf(1.22, 0.98, k), -5.4), 0.30)
			if want[0] > 0.72: cat.watch = p.cam.global_position        # and now it turns its head
			cat.low = 0.6 * (1.0 - k)
			cat.pace = 0.6
	grow_.call()
	await p.look_to(Vector3(-0.35, 1.55, -5.4), 1.0)
	p.zoom(58, 1.0)
	Snd.hold_breath(0.0, 0.3)
	Snd.sfx("purr", Vector3(-1.0, 1.4, -3.4), -2, 0.5)
	await wait(1.4)
	await say("DG_12")
	var wrong := 0
	for i in 4:
		want[0] = 0.34 + 0.13 * i
		var names: Array = CORNERS[i][2].duplicate()
		while true:
			await say(CORNERS[i][0])
			var pick := await choose(names)
			p.frozen = true
			if pick == CORNERS[i][1]:
				Snd.sfx("step_dirt", [Vector3(5.5, 0.3, -4), Vector3(-5.5, 0.3, -4), Vector3(0, 0.3, 2), Vector3(0, 0.3, -7)][i], -2, 0.7)
				break
			wrong += 1
			names.erase(pick)                                            # what he has said wrongly he does not say again
			want[0] = minf(1.0, want[0] + 0.16)
			grown[0] = minf(1.0, grown[0] + 0.10)
			Snd.sfx("cat_growl", Vector3(-0.8, 1.6, -3.6), -4, 0.6)
			h.flames.lamp_table.set_meta("e", 1.6)
			p.shake(0.35)
			await wait(0.8)
			h.flames.lamp_table.set_meta("e", 4.2)
			await say("DG_20")
	Save.story.answers["c2_names"] = wrong
	Save.write()
	await say("DG_21")
	await say("DG_22")
	# the shadow stops. The lamp goes out by itself
	want[0] = grown[0]
	Snd.silence(0.05)
	await wait(1.6)
	on_[0] = false
	cat.queue_free()
	h.light("lamp_table", false)
	h.moon = 0.0
	Snd.sfx("blow", h.at("lamp_table"), 2)
	await wait(1.3)
	Snd.sfx("breath_ear", p.cam.global_position + p.cam.global_basis.z * -0.3, 4, 0.7)
	main.warm()
	await wait(1.9)
	await _taken(h)
	Save.story.answers["chapter2"] = "done"
	Save.write()
	await card("DL_01", "DL_02", 4.0)
	Save.reach("")
	main.menu.home()
## A weight on his chest, the floor stands up; out over the threshold, and something small comes after him.
func _taken(h: House) -> void:
	h.vis("scratches", false)
	Snd.sfx("scare_big" if Snd.has("scare_big") else "scare", Vector3.INF, -18)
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
	var small := Cat.make(true, true)
	h.add_child(small)
	small.scale = Vector3.ONE * 0.85
	small.position = Vector3(0.3, 0.15, -5.0)
	Snd.beds({"many_feet": 0.18}, 1.0)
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
			small.watch = p.cam.global_position
			small.pace = 3.0
		if k > next[0]:
			next[0] = k + 0.045
			Snd.sfx("scurry", small.position, -7, 1.1)
			Snd.sfx("tail_drag", p.global_position, -13, 0.7))
	hud.fade(1, 0)
	Snd.silence()
	Snd.sfx("door_close", Vector3.INF, 0)
	p.set_physics_process(true)
	p.still = false
	p.frozen = false
	await wait(1.6)
