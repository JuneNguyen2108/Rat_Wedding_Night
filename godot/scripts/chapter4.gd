class_name Chapter4 extends Chapter3
## Chapter 4, "Đứa Thứ Một Trăm / The Hundredth" (docs/2027-01-02-chapter4-design.md). Cộc asks (34, 41); the one-eyed cat answers, and we are him (35, 36, 38 to 40), and once his daughter (37).
## People's talk reaches a cat only as a beat: dots. 2 + 3 is the call that took her, and her name. What the eye button means is another thing in every scene.
const CH4 := ["c4_ask", "c4_field", "c4_roof", "c4_warm", "c4_gates", "c4_throat", "c4_count", "c4_name"]
const BEATS := [0.0, 0.40, 1.15, 1.50, 1.85]              ## the same as in tools/sound_ch4.py
const COLD_LID := {"glow": Color(0.012, 0.018, 0.032), "amb": Color(0.34, 0.46, 0.66), "near": 2.2, "far": 30.0}
func order() -> Array: return ORDER + WAY + CH1 + CH2 + CH3 + CH4

# ---------- his body ----------
## eye: how high the eye of the cat is in this place
func _cat(eye: float, coat := "", fast := 1.0) -> CatPaws:
	p.small(eye, eye * 1.15, clampf(eye * 0.30, 0.10, 0.42))
	p.speed_scale = fast
	has_phone = false
	if main.body: main.body.visible = false
	return CatPaws.on(p, coat)
## The snake took his right side: dark until his story is told.
func _blind(v := 1.0, seconds := 0.0) -> void:
	if seconds <= 0.0: main.screen.set_shader_parameter("blind", v)
	else: create_tween().tween_method(func(k: float): main.screen.set_shader_parameter("blind", k), 0.0, v, seconds)
## How far he looks past a place, in radians, heights left out.
func _off(at: Vector3) -> float:
	var a := (at - p.cam.global_position) * Vector3(1, 0, 1)
	return (-p.cam.global_basis.z * Vector3(1, 0, 1)).angle_to(a)
## Five beats, each a dot in the caption: what a cat hears when it is called.
func _calls(sound: String, at: Vector3, id: String, db := 0.0) -> void:
	_say += 1
	var me := _say
	speaking = true
	_skip = false
	_line = id
	Snd.sfx(sound, at, db)
	hud.who.text = Lang.speaker(id)
	var marks: PackedStringArray = Lang.line(id).split("●")
	var t := 0.0
	while t < 3.0 and me == _say:
		var text := ""
		for i in marks.size() - 1: if t >= BEATS[i] - 0.05 or i == 0: text += marks[i] + "●"
		hud.caption.text = text
		t += await tick
	if me != _say: return
	hud.who.text = ""
	hud.caption.text = ""
	speaking = false
## E works anywhere: f is called each time. what: the UI text of the prompt ("-": none).
func _press(what: String, f: Callable) -> void:
	verb = what
	step = "answer"
	on("answer", f)
func _pressed() -> void:
	off("answer")
	step = ""
	verb = ""
	may = Callable()
	aim_at = Vector3.INF
func _three_legs(b: Beast) -> Beast:
	b.sk.set_bone_pose_scale(b._rest["uarmL"][0], Vector3.ONE * 0.02)
	return b

# ---------- he tells while the player walks ----------
## Nobody stands still for a story that is told: the line is shown, E keeps its meaning, his feet are his own. A real say() goes first, and the line comes again after it.
var _tale: Array = []
var _telling := false
var _tale_of := ""
func _tell(ids: Array) -> void:
	if _tale_of != scene:
		_tale_of = scene
		_tale = []
		_telling = false
	_tale.append_array(ids)
	if _telling: return
	_telling = true
	var here := scene
	while scene == here and not _tale.is_empty():
		if speaking or hunt.dying:
			await tick
			continue
		var id: String = _tale[0]
		_line = id
		_show_line()
		var secs := Snd.voice(ProjectSettings.globalize_path("res://").path_join("../voice/%s/%s.mp3" % [Lang.code, id]).simplify_path())
		if secs <= 0.0: secs = 1.5 + Lang.line(id).length() * 0.055
		Snd.duck(true)
		var me := _say
		var t := 0.0
		while t < secs and me == _say and scene == here and not hunt.dying and not _tale.is_empty(): t += await tick
		if scene != here: return
		if not _tale.is_empty() and (t > 0.6 * secs or me == _say and not hunt.dying): _tale.pop_front()
		if me != _say: continue
		Snd.hush()
		Snd.duck(false)
		hud.who.text = ""
		hud.caption.text = ""
		await wait(0.14)
	if scene == here: _telling = false
func _heard_out() -> void: while _telling: await tick
func _untell() -> void: _tale.clear()
## Flat and black: a cat that is only a hole in the dark. eyes: its own stay.
func _shadow(b: Beast, eyes := false) -> Beast:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.004, 0.005, 0.009)
	b.black()
	for s in b.skin.mesh.get_surface_count(): if not eyes or b.skin.mesh.surface_get_material(s).resource_name != "back_eye": b.skin.set_surface_override_material(s, m)
	return b
func _flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()

# ---------- 34. asking the cats ----------
## Two eyes: it sees him. One eye: it looks aside. Three sit on the ground between him and the stone; whoever is seen has to reach a crack in the rock (docs/2027-01-02-chapter4-design.md).
const CRACKS := [[Vector3(4.0, 0, -15.6), Vector3(-1, 0, 0)], [Vector3(-4.4, 0, -17.6), Vector3(1, 0, 0)], [Vector3(2.9, 0, -21.9), Vector3(-1, 0, 0)]]      ## the mouth of each (art/cave.py), and the side it looks to
const GUARDS := [[Vector3(-2.4, 0.03, -13.0), 1.16, -0.84, 0.0], [Vector3(0.9, 0.03, -17.0), 0.26, -1.74, 8.4], [Vector3(-1.6, 0.03, -21.4), 0.90, -1.10, 4.6]]      ## seat, where it watches, where it looks in between, when its round begins
const ROUND := 9.2
func _gaze(i: int, t: float) -> float:
	var u := fposmod(t + GUARDS[i][3], ROUND)
	return lerp_angle(GUARDS[i][1], GUARDS[i][2], smoothstep(3.2, 4.0, u) * (1.0 - smoothstep(ROUND - 0.8, ROUND, u)))
## How badly he would be seen at this place at this moment (danger a second).
func _seen_at(at: Vector3, t: float) -> float:
	var bad := 0.0
	for i in 3:
		var d: Vector3 = at - GUARDS[i][0]
		d.y = 0.0
		if d.length() > 8.0 or absf(wrapf(atan2(d.x, d.z) - _gaze(i, t), -PI, PI)) > 0.60: continue
		var q := PhysicsRayQueryParameters3D.create(GUARDS[i][0] + Vector3(0, 1.5, 0) + d.normalized() * 0.8, at + Vector3.UP * 0.8, 1, [p.get_rid()])
		if p.get_world_3d().direct_space_state.intersect_ray(q).is_empty(): bad = maxf(bad, 1.0 / lerpf(0.5, 1.3, d.length() / 8.0))
	return bad
func _in_crack() -> int:
	for i in 3:
		var d: Vector3 = p.global_position - CRACKS[i][0]
		if -d.dot(CRACKS[i][1]) > 0.20 and -d.dot(CRACKS[i][1]) < 2.2 and absf(d.z) < 0.8: return i
	return -1
## Can a rat run straight from a to b?
func _open_way(a: Vector3, b: Vector3) -> bool:
	var side := (b - a).cross(Vector3.UP).normalized() * 0.36
	for k in [-1.0, 0.0, 1.0]:
		if not p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a * Vector3(1, 0, 1) + side * k + Vector3.UP * 0.5, b * Vector3(1, 0, 1) + side * k + Vector3.UP * 0.5, 1, [p.get_rid()])).is_empty(): return false
	return true
## A black one is after him. True: he got into a crack, and it gave up. False: it has him.
func _into_crack(cat: Beast, from: Vector3, falls: int) -> bool:
	var best := 0
	var least := 1e9
	var round_: Array = []                                       # where he has to go round a rock on the way
	var here := p.global_position
	for i in 3:
		var to: Vector3 = CRACKS[i][0] + CRACKS[i][1] * 1.1
		var far := _flat(here, to)
		var by: Array = []
		if not _open_way(here, to):
			far += 9.0
			for k in [0.9, -0.9, 1.8, -1.8]:
				var m: Vector3 = here.lerp(to, 0.5) + (to - here).cross(Vector3.UP).normalized() * k
				if not _open_way(here, m) or not _open_way(m, to): continue
				far = _flat(here, m) + _flat(m, to)
				by = [m]
				break
		if far < least:
			least = far
			best = i
			round_ = by
	var mouth: Vector3 = CRACKS[best][0]
	var out_: Vector3 = CRACKS[best][1]
	cat.position = from * Vector3(1, 0, 1) + Vector3.UP * 0.03
	cat.visible = true
	cat.pose = "stalk"
	cat.face_to(p.global_position)
	cat.watch = p
	Snd.sfx("cat_trill", from, 5)
	Snd.sfx("cat_spit", from, 0)
	Snd.hold_breath(0.3, 0.1, 1.0)
	hud.need("h_crack")
	_walk_to(round_ + [mouth + out_ * 1.1, mouth + out_ * 0.1, mouth - out_ * 0.95], "h_crack")
	fleeing = true
	flight_music(true)
	var t := 0.0
	var tread := 0.0
	var safe := false
	while true:
		var dt: float = await tick
		t += dt
		var gap := _flat(cat.position, p.global_position)
		flight(smoothstep(7.0, 1.5, gap), dt)
		if _in_crack() >= 0:
			safe = true
			break
		if gap < 1.05: break
		if t < 0.75: continue
		var v := maxf(3.9, 4.7 - 0.3 * falls) + 0.1 * t
		cat.pose = "run"
		cat.speed = v
		cat.face_to(p.global_position)
		cat.position += ((p.global_position - cat.position) * Vector3(1, 0, 1)).normalized() * minf(v * dt, gap)
		tread -= dt
		if tread < 0.0:
			tread = 0.30
			Snd.sfx("cat_tread", cat.position, 2, 1.1)
			p.shake(0.12)
	fleeing = false
	flight_music(false)
	main.screen.set_shader_parameter("flee", 0.0)
	_arrived()
	hud.met()
	if not safe: return false
	# it cannot come in; its paw can
	busy = true
	mouth = CRACKS[_in_crack()][0]
	out_ = CRACKS[_in_crack()][1]
	Snd.tension(0.7)
	p.look_to(mouth + out_ * 2.0 + Vector3.UP * 0.9, 0.45)
	hud.help("h_stay", 5.0)
	cat.pose = "stalk"
	cat.position = mouth + out_ * 1.5 + Vector3.UP * 0.03
	cat.face_to(mouth)
	t = 0.0
	var feel := 0.2
	while t < 4.4:
		var dt: float = await tick
		t += dt
		feel -= dt
		cat.paw = 0.5 + 0.5 * sin(t * 4.2)
		if feel < 0.0:
			feel = 1.35
			Snd.sfx("paw_grope", mouth + Vector3.UP * 0.4, -7)
			p.shake(0.25)
		if _in_crack() < 0:
			busy = false
			cat.paw = 0.0
			return false
	cat.paw = 0.0
	busy = false
	return true
func _c4_ask() -> void:
	hud.fade(1, 0)
	p.frozen = true
	var c: Cave = main.open("cave")
	_rat(1.0)
	Mood.night = 0.85
	p.put(Vector3(0, 0.05, 11.0), 0.0)
	Snd.air({"night_wind": 0.7, "night_insects": 0.6}, {"owl": 24.0}, 1.0)
	var eyes := Stares.begin(c, p, 48)
	var him := Beast.make("cat", 1.9)
	c.add_child(him)
	him.position = Vector3(0, 0.88, -27.1)
	him.pose = "sit"
	him.visible = false
	var seats := c.ledges()
	var liars: Array = []                                       # three that look away: from the side a pair is one
	for k in [1, 6, 11]:
		var at: Vector3 = seats[k] + ((Vector3(0, 0, -19) - seats[k]) * Vector3(1, 0, 1)).normalized() * 0.7 + Vector3.UP * 1.0
		var to_door := atan2(0.0 - at.x, -8.0 - at.z)
		var e := eyes.add(at, to_door + (1.38 if k != 6 else -1.38), 0.26)
		e["seat"] = seats[k]
		liars.append(e)
	for k in seats.size(): if k not in [1, 6, 11]: eyes.add(seats[k] + ((Vector3(0, 0, -19) - seats[k]) * Vector3(1, 0, 1)).normalized() * 0.7 + Vector3.UP * randf_range(0.7, 1.2), 0.0, 0.26, false, true)
	while eyes.pairs.size() < 36:
		var a := randf_range(-PI, PI)
		var at := Vector3(10.9 * sin(a), randf_range(0.5, 4.8), -19.0 - 10.9 * cos(a) * 0.98)
		if at.z > -9.5 and absf(at.x) < 3.0 or absf(at.x) < 3.4 and at.z < -25.0: continue
		if liars.any(func(q): return q.at.distance_to(at) < 2.0): continue
		eyes.add(at, 0.0, randf_range(0.18, 0.28), false, true)
	var guards: Array = []                                      # and three on the ground, in his way
	for g: Array in GUARDS:
		var b := _shadow(Beast.make("cat", 1.35))
		c.add_child(b)
		b.position = g[0]
		b.rotation.y = lerp_angle(g[1], g[2], 0.5)
		b.pose = "sit"
		b.set_meta("eyes", eyes.add(g[0] + Vector3.UP * 1.7, g[1], 0.20))
		b.set_meta("wall", c.wall(Place.box(g[0].x, 0, g[0].z, 0.8, 1.6, 0.8)))
		guards.append(b)
	for e in eyes.pairs:
		e.goal = 0.0
		e.open = 0.0
	for q: Array in CRACKS: c.lamp(q[0] + q[1] * 0.9 + Vector3.UP * 1.9, Color(0.60, 0.72, 1.0), 1.0, 3.4)        # a little moon before each: whoever has to run must have seen them
	var hunter := _shadow(Beast.make("cat", 1.35), true)
	c.add_child(hunter)
	hunter.visible = false
	await wait(0.6)                                              # he has to sit down first, or his eye hangs over his head
	var real := eyes.add(him.eye_at(-1.0) + Vector3(0, 0, 0.1), 0.0, 0.30, true, true)
	real.goal = 0.0
	hud.fade(0, 1.8)
	p.look_to(Vector3(0, 2.4, 0), 0.1)
	p.frozen = false
	hud.task(["MT_01"])
	_tell(["M1_01", "M1_02"])
	_walk_to([Vector3(0, 0, 6.0), Vector3(0, 0, 1.0)] + c.tubes["in"] + [Vector3(0, 0, -9.0)], "")
	await until(func(): return p.global_position.z < -1.5)
	Snd.air({"cave_air": 1.0, "many_breaths": 0.5}, {}, 2.5)
	await until(func(): return p.global_position.z < -8.2)
	_arrived()
	p.frozen = true                                              # the one moment that is not his: all of them open
	p.look_to(Vector3(0, 2.6, -24), 0.7)
	Snd.hold_breath(0.6, 0.3, 1.5)
	await wait(0.7)
	Snd.sfx("s_eyes_open", Vector3.INF, -4)
	for e in eyes.pairs:
		e.goal = 1.0
		e.rate = randf_range(0.8, 2.6)
	Snd.sing(1.5)
	Snd.tension(0.45)
	await wait(1.5)
	p.frozen = false
	_tell(["M1_03", "M1_13"])
	_nose({"near": 3.4, "far": 28.0})
	_wisp([Vector3(0, 0.6, -9.5), Vector3(-0.8, 0.7, -14), Vector3(0.6, 1.0, -19), Vector3(0, 1.8, -23.4), Vector3(0, 3.2, -26)], "blood", 1.4)
	for e in liars: _wisp([e.at, Vector3(e.at.x * 0.6, 0.9, lerpf(e.at.z, -19.0, 0.4)), Vector3(e.at.x * 0.25, 0.6, lerpf(e.at.z, -19.0, 0.75))], "cat", 0.8)
	var asked := [null]
	spot("eye", Place.box(0, 0.0, -25.2, 3.6, 4.4, 3.0), "ask", 3.4)
	on("eye", func(): asked[0] = real)
	var names := ["eye_a", "eye_b", "eye_c"]
	for i in 3:
		var s: Vector3 = liars[i].seat
		Lang.UI["n_" + names[i]] = Lang.UI["n_eye"]
		var e_ := spot(names[i], Place.box(s.x, 0.0, s.z, 2.9, s.y + 2.2, 2.9), "ask", 3.0)
		e_["trap"] = true
		on(names[i], func(): asked[0] = liars[i])
	var clock := [3.4]                                           # when he may move, the three have just looked away
	var ways := [[Vector3(0.9, 0, -11.2), Vector3(2.5, 0, -13.0), Vector3(2.9, 0, -15.4), Vector3(2.35, 0, -17.0), Vector3(2.1, 0, -19.4), Vector3(1.1, 0, -21.6), Vector3(0, 0, -23.5)],
		[Vector3(2.9, 0, -15.6), Vector3(2.35, 0, -17.0), Vector3(2.1, 0, -19.4), Vector3(1.1, 0, -21.6), Vector3(0, 0, -23.5)],
		[Vector3(-3.3, 0, -17.6), Vector3(-0.8, 0, -18.9), Vector3(1.4, 0, -19.8), Vector3(1.1, 0, -21.6), Vector3(0, 0, -23.5)],
		[Vector3(1.9, 0, -21.9), Vector3(0, 0, -23.5)]]
	# for the bots: is it better to go now, or to stay? They see the next seconds as somebody does who has watched a while
	var wise := func() -> bool:
		if fleeing or route.is_empty(): return true
		var go_ := 0.0
		var stay := 0.0
		for k in 11:
			var left := 0.3 * k * 1.9
			var at: Vector3 = p.global_position
			for q: Vector3 in route:
				var d := _flat(at, q)
				if d >= left:
					at = at.lerp(q, left / maxf(d, 0.01))
					break
				left -= d
				at = q
			go_ += 0.3 * _seen_at(at * Vector3(1, 0, 1), clock[0] + 0.3 * k)
			stay += 0.3 * _seen_at(p.global_position, clock[0] + 0.3 * k)
		return go_ < 0.3 or go_ <= stay
	var seen := [false]
	hunt.begin("", func(): return Vector3(0, 1, -19), [], {"manual": true, "sight": 1.0, "full": func(): seen[0] = true, "calm": wise})
	_walk_to(ways[0], "h_sneak")
	hud.help("h_sneak", 10.0)
	var last := -1                                               # the crack that saved him last
	var falls := 0
	var t := 0.0
	var near_ := false
	while not is_same(asked[0], real):
		var dt: float = await tick
		t += dt
		clock[0] += dt
		var bad := 0.0 if hunter.visible or _in_crack() >= 0 else _seen_at(p.global_position, clock[0])
		hunt.extra = bad * (0.7 if falls > 1 else 1.0)
		for i in 3:
			var b: Beast = guards[i]
			var e: Dictionary = b.get_meta("eyes")
			var y := _gaze(i, clock[0])
			b.watch_at = b.position + Vector3(sin(y), 0, cos(y)) * 6.0 + Vector3.UP * 1.2
			e.at = (b.eye_at(-1.0) + b.eye_at(1.0)) * 0.5 + Vector3(sin(y), 0, cos(y)) * 0.16
			e.yaw = y
			if b.visible: e.goal = 1.0
		if t > 3.0: for e in eyes.pairs: if e.follow and not e.one and not e.has("off"):        # those on the ledges have seen a rat before
			e["off"] = true
			e.goal = 0.0
			e.rate = randf_range(0.4, 1.2)
		if hunter.visible and not hunter.moving(): hunter.visible = false
		if not hunter.visible: for b in guards: b.visible = true
		Snd.tension(0.45 + 0.1 * falls + 0.3 * hunt.danger)
		if step == "thread" and (route.is_empty() or p.global_position.z < -23.3): step = ""
		if not near_ and p.global_position.z < -20.6:
			near_ = true
			hint = "h_eye"
			hud.help("h_eye", 9.0)
			_tell(["M1_04"])
			t = 4.0
		if near_ and t > 34.0 and hint == "h_eye":
			hint = "h_eye2"
			hud.help("h_eye2", 9.0)
		if is_same(asked[0], real) or asked[0] == null and not seen[0]: continue
		# seen, or the wrong one was asked: every eye opens, and one of them comes
		var from: Vector3 = GUARDS[0][0]
		if asked[0] != null:
			var e: Dictionary = asked[0]
			asked[0] = null
			off(names[liars.find(e)])
			e.follow = true                                          # now it looks at him: two eyes
			from = e.seat
			p.look_to(e.at, 0.25)
			_tell(["M1_05"])
		else:
			var most := 1e9
			for i in 3: if _flat(GUARDS[i][0], p.global_position) < most and absf(wrapf(atan2(p.global_position.x - GUARDS[i][0].x, p.global_position.z - GUARDS[i][0].z) - _gaze(i, clock[0]), -PI, PI)) < 0.8:
				most = _flat(GUARDS[i][0], p.global_position)
				from = GUARDS[i][0]
			for b in guards: if _flat(b.position, from) < 0.1: b.visible = false
		seen[0] = false
		hunt.extra = 0.0
		hunt.danger = 0.0
		if lids.shut: lids.put(false, true)
		lids.on = false
		for e in eyes.pairs: if not e.one:
			e.goal = 1.0
			e.rate = 5.0
		for b in guards: if not b.visible: b.get_meta("eyes").goal = 0.0
		main.pulse(0.8)
		var saved: bool = await _into_crack(hunter, from, falls)
		if saved:
			last = _in_crack()
			hunter.go([from * Vector3(1, 0, 1) + Vector3.UP * 0.03], 2.4)
			if falls == 0: _tell(["M1_14"])
		else:
			falls += 1
			hunter.visible = false
			await _caught("d_ask")
			hunt.deaths = falls
			if last < 0: p.put(Vector3(0, 0.05, -7.6), 0.0)
			else: p.put(CRACKS[last][0] - CRACKS[last][1] * 0.95 + Vector3.UP * 0.05, atan2(-CRACKS[last][1].x, -CRACKS[last][1].z))
			if falls == 1: _tell(["M1_06"])
			Snd.sing(1.0)
		for e in eyes.pairs: if e.has("off"):
			e.goal = 0.0
			e.rate = 1.0
		clock[0] = 3.4
		lids.on = true
		if p.global_position.z > -23.0 or not near_: _walk_to(ways[last + 1], "h_sneak" if not near_ else "h_eye2")
		if near_: hud.help("h_eye2", 9.0)
	hint = ""
	hunt.end()
	_arrived()
	off("eye")
	for q in names: off(q)
	_untell()
	busy = true
	p.frozen = true
	if lids.shut: lids.put(false)
	lids.on = false
	for e in eyes.pairs: if not is_same(e, real):
		e.goal = 0.0
		e.rate = 1.6
	Snd.hold_breath(1.5, 0.1, 3.0)
	Snd.tension(0.0)
	p.look_to(real.at, 0.8)
	await say("M1_07")
	await wait(0.5)
	p.put(Vector3(0, 0.05, -23.25), p.rotation.y, p.cam.rotation.x)
	him.visible = true
	him.watch = p
	real.goal = 0.0
	var l := c.lamp(Vector3(-1.6, 4.4, -23.6), Color(0.62, 0.74, 1.0), 0.0, 6.5)
	create_tween().tween_property(l, "light_energy", 2.6, 0.9)
	Snd.sfx("purr_big", him.position, -2)
	p.shake(0.35)
	eyes.pairs.erase(real)
	eyes.multimesh.visible_instance_count = eyes.pairs.size() * 2
	p.look_to(him.head_at() + Vector3.DOWN * 0.15, 0.5)
	p.zoom(42, 0.8)
	await wait(0.8)
	hud.done("MT_01")
	await say("M1_08")
	Snd.sing(3.0, 0.6)
	# the rest he may hear walking; sitting down means: tell me
	p.zoom(62, 0.8)
	p.frozen = false
	busy = false
	_tell(["M1_09", "M1_10", "M1_11"])
	await wait(0.6)
	for b in guards: b.watch = p
	eyes.all(1.0, 1.2)
	for b in guards: b.get_meta("eyes").follow = true
	await until(func(): return _tale.size() < 2)
	_press("a_sit", func(): asked[0] = null)
	hint = "a_sit"
	hud.help("a_sit", 7.0)
	while asked[0] != null: await tick
	_pressed()
	hint = ""
	busy = true
	p.frozen = true
	await _heard_out()
	glide(p.cam, "position:y", 0.72, 0.6)
	p.look_to(him.head_at() + Vector3.DOWN * 0.15, 0.6)
	p.zoom(30, 3.0)
	await say("M1_12")
	await hud.fade(1, 0.8)
	Save.story.answers["c4_ask"] = "asked"
	busy = false

# ---------- 35. guarding the field ----------
func _c4_field() -> void:
	hud.fade(1, 0)
	p.frozen = true
	var f: Field = main.open("field")
	f.open_ways = ["b"]
	f.hour = 3.0
	Mood.night = 0.8
	var paws := _cat(0.50)
	var here := f.spot_at("b", 163.6) + Vector3(0, 0.05, 0)
	p.put(here, 0.0)
	p.set_physics_process(false)                                 # his feet stay where they are; he listens
	Snd.air({"night_frogs": 0.8, "night_insects": 0.8, "night_wind": 0.4}, {}, 1.0)
	_sign("t_young", 3.0)
	_tell(["M2_01", "M2_02", "M2_03"])
	await wait(0.8)
	hud.fade(0, 1.6)
	p.look_to(here + Vector3(0, 0.6, -6), 0.1)
	lids.begin(f, COLD_LID.merged({"near": 1.3, "far": 26.0}, true))
	var rings := Rings.begin(lids.ghosts)
	hud.task(["MT_02"])
	hud.help("h_field", 8.0)
	p.frozen = false
	var ditch := Vector3(here.x - 2.0, here.y - 0.9, here.z - 1.0)
	# where it runs: from, to. Right of him behind, then across his back
	var runs := [[Vector3(4.2, 0.2, 1.6), Vector3(4.2, 0.2, 1.6)], [Vector3(4.6, 0.2, -3.0), Vector3(3.2, 0.2, 4.6)]]
	var got := 0
	var miss := 0
	var nights := 0
	var t := 0.0
	var beat := 0.4
	var frog := 1.0
	var idle_ := 0.0
	var struck := [false]
	while got < 2:
		var dt: float = await tick
		t += dt
		idle_ += dt
		var u := 0.5 - 0.5 * cos(t * (0.45 + 0.1 * nights))
		var at: Vector3 = here + runs[got][0].lerp(runs[got][1], u)
		beat -= dt
		frog -= dt
		if beat < 0.0:
			beat = 0.75
			Snd.sfx("rice_rustle", at, 1.0 + 2.5 * nights, randf_range(0.92, 1.08))
			rings.ring(at, 1.9, 1.0, Rings.WARM)
		if frog < 0.0:
			frog = randf_range(0.9, 1.7)
			rings.ring(ditch + Vector3(randf_range(-0.6, 0.3), 0, randf_range(-5, 5)), 0.7, 0.9, Color(0.35, 0.62, 0.42), 0.6)
		if step != "answer" and not speaking:
			_press("a_pounce", func(): struck[0] = true)
			may = func(): return _off(aim_at) < 0.10
		aim_at = at
		if hint == "" and idle_ > 12.0: hint = "h_ears"
		if not struck[0]: continue
		struck[0] = false
		_pressed()
		busy = true
		var right := _off(at) < 0.27
		await _pounce(paws, here, at if right else p.global_position - p.global_basis.z * Vector3(1, 0, 1) * 3.0, right)
		busy = false
		idle_ = 0.0
		if right:
			got += 1
			t = 0.0
			Snd.tension(0.3 * got)
			_untell()
			_tell(["M2_04" if got == 1 else "M2_05"])
			continue
		miss += 1
		hud.help("h_ears", 7.0)
		if miss < 3:
			_tell(["M2_06"])
			continue
		miss = 0
		nights += 1
		got = 0
		await hud.fade(1, 0.5)
		if lids.shut: lids.put(false, true)
		hud.small.text = Lang.ui("d_field")
		await wait(2.0)
		hud.small.text = ""
		hud.fade(0, 0.8)
		_tell(["M2_07"])
	hint = ""
	hud.done("MT_02")
	await _heard_out()
	# the third: everything stops
	if lids.shut: lids.put(false)
	lids.on = false
	Snd.hold_breath(0.0, 0.05)
	Snd.tension(0.55)
	var bank := f.spot_at("b", 168.0)
	var boy := Person.make("kid")
	f.add_child(boy)
	boy.scale = Vector3.ONE * 0.80
	boy.position = bank + Vector3(0.15, 0.0, -0.2)
	boy.rotation.y = -PI / 2 - 0.5
	boy.pose = "crouch"
	var lamp_ := prop("lamp_item" if Items._lib.find_child("lamp_item", true, false) else "tibowl_item", boy.position + Vector3(0.35, 0.02, 0.25), 0.0)
	var glow := f.lamp(boy.position + Vector3(0.35, 0.42, 0.3), Color(1.0, 0.62, 0.28), 1.5, 3.6)
	var snake := prop("cobra_item", boy.position + Vector3(-0.72, 0.0, 0.42), 2.1)
	snake.scale = Vector3.ONE * 1.15
	Snd.sfx("cobra_hiss", snake.position, 3)
	hud.hear("MS_13", 4.0)
	await p.look_to(snake.position + Vector3.UP * 0.4, 0.7)
	p.zoom(46, 1.5)
	_tell(["M2_08", "M2_09"])
	await until(func(): return _tale.size() < 2)                   # until the small Hand has been named he can only look
	struck[0] = false
	_press("-", func(): struck[0] = true)
	aim_at = snake.position
	may = func(): return _off(aim_at) < 0.10
	t = 0.0
	var hiss := 2.0
	while true:
		var dt: float = await tick
		t += dt
		hiss -= dt
		snake.rotation.z = 0.06 * sin(t * 2.3)
		snake.rotation.y = 2.1 + 0.2 * sin(t * 1.1)
		if hiss < 0.0:
			hiss = 3.0
			Snd.sfx("cobra_hiss", snake.position, 2)
		if t > 9.0 and hint == "":                                # nobody tells him to jump; only whoever does not know how is told
			hint = "h_snake"
			verb = "a_jump"
		if struck[0]:
			struck[0] = false
			if _off(snake.position) < 0.32: break
	hint = ""
	_pressed()
	_untell()
	busy = true
	p.frozen = true
	paws.reach = 1.0
	Snd.sfx("rice_crash", here, 0)
	var goal := snake.position + Vector3(0.1, 0.25, 0.25)
	var a_ := p.global_position
	await quick(0.0, 1.0, 0.30, func(k: float): p.global_position = a_.lerp(goal, k) + Vector3.UP * 0.5 * sin(k * PI))
	Snd.sfx("cobra_bite", Vector3.INF, 4)
	Snd.sfx("cat_hiss", Vector3.INF, 0)
	main.pulse(1.0)
	p.shake(1.0)
	hud.fade(1, 0.04)
	_blind()
	snake.queue_free()
	await wait(1.6)
	p.zoom(62, 0.1)
	paws.reach = 0.0
	paws.visible = false
	p.global_position = bank + Vector3(0.1, 0.02, 1.9)
	p.cam.position.y = 0.16
	p.roll = 0.42
	boy.pose = "stand"
	boy.position += Vector3(0.2, 0, -0.6)
	lamp_.visible = false
	boy.face_to(p.global_position, 0.01)
	p.look_to(boy.position + Vector3.UP * 0.7, 0.05)
	Snd.sing(4.0)
	Snd.tension(0.0)
	hud.fade(0, 2.2)
	await wait(0.9)
	await say("M2_10", boy)
	# he gets up and limps after the light: half the world is gone, and the boy does not look round
	boy.go([f.spot_at("b", 171.0), f.spot_at("b", 177.0), f.spot_at("b", 183.0), f.spot_at("b", 190.0), f.spot_at("b", 200.0)], 0.85, "stand")
	var limp := [0.0, 0]
	var on_way := func(dt: float):
		if is_instance_valid(boy): glow.position = boy.position + Vector3(0.2, 0.6, 0)
		limp[0] += Vector2(p.velocity.x, p.velocity.z).length() * dt
		p.roll = lerpf(p.roll, 0.05 + 0.05 * sin(limp[0] * 9.0), minf(1.0, dt * 3.0))
		if int(limp[0] / 0.7) != limp[1]:
			limp[1] = int(limp[0] / 0.7)
			Snd.sfx("cat_tread", p.global_position, -8, 1.2)
	tick.connect(on_way)
	f.from_s = 165.0
	p.put(f.spot_at("b", 166.5) + Vector3(0, 0.05, 0), p.rotation.y, p.cam.rotation.x)
	p.small(0.44, 0.5, 0.14)
	p.cam.position.y = 0.16
	glide(p.cam, "position:y", 0.44, 1.6)
	p.speed_scale = 0.62
	p.set_physics_process(true)
	p.frozen = false
	paws.visible = true
	busy = false
	_tell(["M2_11", "M2_12", "M2_13"])
	_walk_to([f.spot_at("b", 169.0), f.spot_at("b", 173.0), f.spot_at("b", 178.0), f.spot_at("b", 184.0), f.spot_at("b", 190.0)], "h_last_boy")
	await _heard_out()
	_arrived()
	busy = true
	p.frozen = true
	tick.disconnect(on_way)
	await hud.fade(1, 1.0)
	p.roll = 0.0
	Save.story.answers["c4_field"] = "blind"
	busy = false
## Into the rice and back to where he stood.
func _pounce(paws: CatPaws, here: Vector3, at: Vector3, hit: bool) -> void:
	p.frozen = true
	paws.reach = 1.0
	Snd.sfx("rice_crash", at, 1)
	var goal := here.lerp(at, 0.72)
	goal.y = here.y + 0.1
	await quick(0.0, 1.0, 0.34, func(k: float): p.global_position = here.lerp(goal, k) + Vector3.UP * 0.55 * sin(k * PI))
	p.shake(0.5)
	if hit: Snd.sfx("rat_cry", at, -3)
	else: Snd.sfx("rat_run", at, 0)
	await hud.fade(1, 0.16)
	paws.reach = 0.0
	p.global_position = here
	await wait(0.45)
	hud.fade(0, 0.35)
	p.frozen = false

# ---------- 36. five steps ----------
const VOICES := [["cough_two", "MS_01"], ["anvil_hit", "MS_02"], ["laugh_one", "MS_03"], ["pipe_smoke", "MS_04"]]
func _c4_roof() -> void:
	hud.fade(1, 0)
	p.frozen = true
	var g: Forge = main.open("forge")
	Mood.night = 0.95
	_blind()
	var paws := _cat(0.34, "", 0.85)
	p.put(g.start.origin, -PI / 2)
	Snd.beds({"rain_tiles": 1.0}, 1.0)
	Snd.room(0.12, 0.5)
	_sign("t_june", 3.0)
	_tell(["M3_01"])
	await wait(0.7)
	hud.fade(0, 1.2)
	p.look_to(Forge.GAP + Vector3(0, 0.4, 0), 0.1)
	Snd.sfx("thunder", Vector3(20, 10, -30), -6)
	var deep := [0.0]                                            # with shut eyes he hears more
	lids.begin(g, COLD_LID.merged({"near": 0.9, "far": 9.0, "hide": [g.rain, g.find("gap_glow")]}, true))
	var hear_ := func(s: bool): deep[0] = 6.0 if s else 0.0
	lids.turned.connect(hear_)
	var below := Forge.GAP + Vector3(0, -1.6, -0.4)
	var t := [1.5, 0]
	var talk := func(dt: float):
		t[0] -= dt
		if t[0] > 0.0 or g.inside <= 0.0: return
		var v: Array = VOICES[t[1] % 4]
		t[1] += 1
		t[0] = 2.6
		Snd.sfx(v[0], below + Vector3([-1.5, -1.2, 0.8, 0.2][(t[1] - 1) % 4], 0, 0.5), 2.0 + deep[0])
		hud.hear(v[1], 2.2)
	tick.connect(talk)
	p.frozen = false
	hud.task(["MT_03"])
	_walk_to([Vector3(-1.6, 0, -0.4), Vector3(0.75, 0, -0.75)], "")
	await until(func(): return Vector2(p.global_position.x - Forge.GAP.x, p.global_position.z - Forge.GAP.z).length() < 1.15)
	_arrived()
	hud.done("MT_03")
	p.frozen = true
	p.look_to(Forge.GAP, 0.7)
	await wait(0.8)
	p.frozen = false
	_tell(["M3_02", "M3_03"])
	await _heard_out()
	p.frozen = true
	Snd.sfx("mew_small", Vector3(2.6, 1.0, 1.9), 3)
	hud.hear("MS_05", 3.0)
	p.look_to(Vector3(2.6, 1.0, 1.9), 0.5)
	await wait(0.6)
	Snd.tension(0.5)
	# the lid is half off; something white is moving under it
	var lid := g.find("jar_lid")
	var on_ := lid.position
	lid.position = on_ + Vector3(-0.42, 0.02, 0.10)
	lid.rotation.z += 0.12
	g.find("jar_white").visible = true
	var l := g.lamp(Vector3(1.9, 2.1, 2.7), Color(1.0, 0.66, 0.34), 1.6, 3.4)
	p.frozen = false
	hud.add_task("MT_04")
	_walk_to([Vector3(1.75, 0, 0.0), Vector3(1.9, 0, 0.34)], "")
	await until(func(): return p.global_position.z > -0.05 and p.global_position.x > 1.2)
	_arrived()
	hud.done("MT_04")
	p.velocity = Vector3.ZERO
	p.set_physics_process(false)
	p.frozen = true
	p.look_to(Vector3(2.6, 1.0, 1.9), 0.6)
	await wait(0.6)
	p.frozen = false
	_tell(["M3_04"])
	await _heard_out()
	lids.on = true
	var oath := ["M3_05", "M3_06", "M3_07", ""]
	var hit := [false]
	for i in 4:
		_press("a_jump", func(): hit[0] = true)
		hit[0] = false
		var w := 0.0
		while not hit[0] and w < (12.0 if i < 3 else 8.0): w += await tick
		_pressed()
		Snd.tension(0.5 + 0.16 * i)
		paws.dig = 1.0
		p.shake(0.35)
		Snd.sfx("claws_wood", p.global_position, 2, 0.8)
		if hit[0]: p.nod(0.10)                                    # he starts, and his own claws hold him
		create_tween().tween_property(lid, "position", on_.lerp(lid.position, [0.66, 0.5, 0.0, 0.0][i]), 0.5)
		Snd.sfx("jar_lid" if i == 2 else "grit", lid.global_position, 0)
		if i == 2:
			lid.rotation.z -= 0.12
			g.find("jar_white").visible = false
		if oath[i] != "": await say(oath[i])
		else: await wait(1.0)
		paws.dig = 0.35
	lids.on = false
	if lids.shut: lids.put(false)
	tick.disconnect(talk)
	lids.turned.disconnect(hear_)
	var laugh: Node = Snd.sfx("laugh_men", below, 5)
	hud.hear("MS_03", 1.2)
	await wait(1.35)
	if is_instance_valid(laugh): laugh.queue_free()               # all at once
	hud.hear("MS_06", 4.0)
	g.inside = 0.0
	l.light_energy = 0.0
	Snd.tension(0.0)
	await wait(3.0)
	await say("M3_08")
	await hud.fade(1, 0.8)
	busy = true
	_blind(0.0)
	g.dawn()
	p.set_physics_process(true)
	Snd.beds({"lane_drip": 0.5}, 1.0)
	Snd.music("elegy", 1.0)
	lid.position = Vector3(1.75, 0.10, 2.1)
	g.find("jar_white").visible = true
	var him := Beast.make("cat", 0.34)
	g.add_child(him)
	him.position = Vector3(1.9, 0.05, 2.9)
	him.face_to(Vector3(2.6, 0, 1.9))
	him.pose = "sit"
	var white := Beast.make("catwhite", 0.24)
	g.add_child(white)
	white.pose = "lie"
	white.visible = false
	white._jaw = 0.0
	_tell(["M3_09", "M3_10"])
	hud.fade(0, 0.8)
	await cut([{"t": 2.9, "a": Vector3(2.1, 2.5, 3.1), "b": Vector3(2.3, 2.2, 2.8), "at": Vector3(2.6, 0.9, 1.9), "fov": 46, "hear": [[0.5, "tap_drip", Vector3(2.6, 1, 1.9), 2.0], [1.9, "tap_drip", Vector3(2.6, 1, 1.9), 0.0], [2.3, "crows", Vector3(-20, 8, -20), -8.0]]},
		{"t": 3.9, "a": Vector3(-1.5, 0.45, 5.6), "b": Vector3(-1.7, 0.5, 5.9), "at": Vector3(1.4, 0.3, 3.4), "to": Vector3(-0.3, 0.35, 7.6), "fov": 52, "do": func():
			g.find("jar_white").visible = false
			white.visible = true
			him.pose = "walk"
			him.go([Vector3(1.0, 0.05, 4.6), Vector3(-0.4, 0.05, 8.2), Vector3(-0.4, 0.05, 11.0)], 0.75, "walk"),
			"run": func(_k: float, _dt: float):
				white.global_position = him.head_at() + him.global_basis.z.normalized() * 0.10 + Vector3.DOWN * 0.10
				white.rotation = Vector3(0, him.rotation.y + PI / 2, 0.25),
			"hear": [[0.4, "cat_tread", Vector3(1, 0, 4), 2.0], [1.4, "rooster", Vector3(-30, 2, 0), -10.0], [2.6, "cat_tread", Vector3(0, 0, 6), 2.0]]}])
	await hud.fade(1, 1.2)
	await _heard_out()
	Snd.music("", 1.5)
	him.queue_free()
	white.queue_free()
	Save.story.answers["c4_roof"] = "still"
	busy = false

# ---------- 37. the warm place ----------
func _c4_warm() -> void:
	hud.fade(1, 0)
	p.frozen = true
	await say("M4_01")
	var h := _house("night")
	Snd.room(0.06, 0.3)
	var paws := _cat(0.30, "white", 0.9)
	Mood.night = 0.55
	h.moon = 0.9
	h.door("kitchen", true, 0.0, "")
	h.light("stove", true, 1.3)
	h.vis("ash_nest", false)
	var here := Vector3(9.45, 0.08, -4.15)
	var door := Vector3(7.55, 0.08, -2.90)
	p.put(here, 0.0)
	p.look_to(door + Vector3.UP * 0.7, 0.05)
	p.set_physics_process(false)
	Snd.beds({"night_house": 0.5, "night_insects": 0.3}, 1.5)
	var fire := Snd.src("straw_fire", h, Vector3(10.35, 0.35, -4.45), 0.0, 2.0)
	var purr := Snd.src("purr", p.cam, Vector3.ZERO, -24.0, 2.0)
	_sign("t_before", 2.6)
	var boy := Person.make("kid")
	h.add_child(boy)
	boy.position = door + Vector3(-0.9, 0, 0.3)
	boy.visible = false
	var stops := [door, Vector3(7.95, 0.08, -3.10), Vector3(8.25, 0.08, -3.28), Vector3(8.50, 0.08, -3.46), Vector3(8.70, 0.08, -3.60)]
	hud.fade(0, 1.6)
	await say("M4_02")
	boy.visible = true
	Snd.sfx("step_slipper", door, -4)
	boy.go([stops[0]], 0.7, "stand")
	await until(func(): return not boy.pose == "walk")
	boy.face_to(here, 0.4)
	boy.watch = p
	await say("M4_03")
	lids.begin(h, {"near": 1.6, "far": 12.0, "glow": Color(0.17, 0.066, 0.020), "amb": Color(0.90, 0.52, 0.28)})
	hud.task(["MT_05"])
	say("M4_04")
	hud.help("h_blink", 10.0)
	hint = "h_blink"
	p.frozen = false
	var said_ := ["M4_05", "M4_06", "M4_07", ""]
	var at_ := 0
	var told := false
	for visit in 4:
		var staring := 0.0
		var dark := 0.0
		step = "shut"
		while true:                                              # one slow blink
			var dt: float = await tick
			if lids.shut:
				dark += dt
				staring = 0.0
				step = "open" if dark > 0.9 else ""
				if dark > 6.0: hud.help("h_blink", 5.0)
			else:
				if dark > 0.55: break
				dark = 0.0
				step = "shut"
				if not speaking: staring += dt
				if staring > 8.0:                                    # stared at: he backs away, to the door at most
					staring = 0.0
					if at_ > 0:
						at_ -= 1
						Snd.sfx("step_slipper", boy.position, -2)
						_steps_to(boy, stops[at_], here)
					if not told:
						told = true
						say("M4_08")
					hud.help("h_blink", 8.0)
		step = ""
		busy = true
		purr.volume_db = -14.0 + 3.0 * visit
		at_ = visit + 1
		Snd.sfx("step_slipper", boy.position, -4)
		await _steps_to(boy, stops[at_], here)
		boy.pose = "crouch"
		await wait(0.6)
		var crust := prop("crust_item", here.lerp(stops[at_], 0.42) * Vector3(1, 0, 1) + Vector3(0, 0.075, 0), 0.7 * visit)
		Snd.sfx("put_down", crust.position, -6)
		if visit == 3:
			purr.volume_db = -3.0
			await _calls("ti_calls", boy.position + Vector3.UP * 0.6, "M4_09")
			await say("M4_10")
		boy.pose = "stand"
		if visit < 3:
			_steps_to(boy, stops[maxi(0, at_ - 1)], here)
			await say(said_[visit])
		p.look_to(crust.position, 0.5)
		await wait(0.5)
		Snd.sfx("bowl_eat", p.global_position, -6)
		p.nod(0.14)
		await wait(0.7)
		crust.queue_free()
		if visit < 3:
			await hud.fade(1, 0.5)                                   # another night
			boy.position = stops[visit]
			at_ = visit
			h.light("stove", true, 1.3 - 0.12 * visit)
			p.look_to(boy.position + Vector3.UP * 0.7, 0.05)
			await wait(0.4)
			hud.fade(0, 0.7)
		busy = false
	hint = ""
	lids.on = false
	hud.done("MT_05")
	busy = true
	await hud.fade(1, 0.9)
	# the last night: somebody has listened to the boy
	boy.queue_free()
	h.light("stove", true, 0.55)
	h.moon = 0.25
	purr.volume_db = -60.0
	p.look_to(door + Vector3.UP * 0.5, 0.05)
	await wait(0.6)
	hud.fade(0, 1.6)
	await wait(1.4)
	var man := Person.make("dad")
	h.add_child(man)
	man.position = door + Vector3(-0.35, 0, 0.12)
	man.face_to(here, 0.01)
	man.pose = "crouch"
	lids.black(man)
	Lids.tune(man, "ink", Color(0.006, 0.006, 0.008))
	await _calls("man_calls", door + Vector3(-0.8, 0.8, 0.2), "M4_11")
	await say("M4_12")
	p.set_physics_process(true)
	p.frozen = false
	busy = false
	hud.task(["MT_06"])
	_walk_to([Vector3(8.5, 0, -3.4), door + Vector3(-0.3, 0, 0.1)], "")
	await until(func(): return p.global_position.x < 7.75)
	_arrived()
	# and there it ends, in the middle of a note
	hud.fade(1, 0.0)
	fire.queue_free()
	purr.queue_free()
	Snd.silence(0.0)
	p.frozen = true
	paws.visible = false
	hud.task([])
	await wait(2.6)
	Save.story.answers["c4_warm"] = "gone"
func _steps_to(q: Person, to: Vector3, look: Vector3) -> void:
	q.go([to], 0.55, "stand")
	var t := 0.0
	while is_instance_valid(q) and q.global_position.distance_to(to) > 0.06 and t < 3.0: t += await tick
	if is_instance_valid(q): q.face_to(look, 0.3)

# ---------- 38. they want something ----------
## gate in Village.GATES -> [sound, caption, is it one of the four, line]
const HOUSES := [["snore", "MS_07", false, ""], ["anvil_hit", "MS_02", true, "M5_03"], ["radio", "MS_08", false, ""], ["laugh_one", "MS_03", true, "M5_04"], ["pipe_smoke", "MS_04", true, "M5_05"], ["sweep", "MS_10", false, ""], ["cough_two", "MS_01", true, ""], ["boil", "MS_09", false, ""]]
func _lane(at: Vector3) -> Village:
	var v: Village = main.open("village")
	_blind()
	_cat(0.42, "", 1.15)
	v.rule = false
	v.glow.visible = false
	v.glow_far = false
	v.env.fog_depth_end = 30.0
	v.sun.light_energy = 2.0
	Mood.night = 0.85
	p.put(at, 0.0)
	return v
func _wall_top(x: float, z: float) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 6.0, z), Vector3(x, 0.4, z), 1)
	var r := p.get_world_3d().direct_space_state.intersect_ray(q)
	return r.position if not r.is_empty() else Vector3(x, 1.7, z)
func _slit(v: Village, g: int) -> MeshInstance3D:                ## lamplight between the two leaves of a gate
	var m := MeshInstance3D.new()
	m.mesh = QuadMesh.new()
	m.mesh.size = Vector2(0.05, 1.5)
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.albedo_color = Color(1.0, 0.62, 0.26)
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = s
	v.add_child(m)
	m.position = Vector3(Village.GATES[g][0] * 2.02, 0.95, -Village.GATES[g][1])
	m.rotation.y = PI / 2
	return m
func _c4_gates() -> void:
	hud.fade(1, 0)
	p.frozen = true
	var v := _lane(Vector3(0, 0.05, -1.9))
	v.shut_all({})
	var back := v.wall(Place.box(0, 0, -38.6, 4.4, 3.0, 0.3))
	Snd.air({"night_wind": 0.6, "night_insects": 0.5}, {"far_dog": 26.0}, 1.0)
	_sign("t_ask", 2.8)
	var slits: Array = []
	for i in 8: slits.append(_slit(v, i))
	var l := v.lamp(Vector3(0, 0.7, -99), Color(1.0, 0.60, 0.28), 1.1, 2.6)
	var sh := Shades.open(v, 160 if Place.web else 260, AABB(Vector3(-8, -1, -60), Vector3(16, 8, 64)))
	var tops: Array = []                                         # where a cat may sit
	await v.get_tree().physics_frame
	for i in sh.multimesh.instance_count:
		var s := -1.0 if i % 2 == 0 else 1.0
		tops.append(_wall_top(s * randf_range(1.98, 2.18), -2.0 - 38.0 * float(i) / sh.multimesh.instance_count - randf() * 0.2))
	var seat := func(i: int, dark: float):
		var at: Vector3 = tops[i]
		sh.lay(i, at, Vector3(0, 0, 1.0 if randf() > 0.5 else -1.0), Vector3.UP, randf_range(0.42, 0.56))
		sh.be(i, Shades.SIT if randf() > 0.3 else Shades.LOOK, randf() * 9.0, 1.0, dark)
	var few := func(z: float, n: int):                           # those who came with him sit round this gate
		var got := 0
		for i in tops.size():
			if got < n and absf(tops[i].z - z) < 0.3 + 0.16 * n:
				seat.call(i, 1.0)
				got += 1
	hud.fade(0, 1.4)
	few.call(-4.0, 6)
	p.frozen = false
	_tell(["M5_01", "M5_02"])
	hud.task(["MT_07"])
	lids.begin(v, COLD_LID.merged({"near": 2.4, "far": 20.0, "hide": [sh]}, true))
	var recall := [0.0, 4]
	var mem := func(s: bool):
		if s: recall.assign([0.25, 0])
		else: recall[1] = 4
	lids.turned.connect(mem)
	hint = "h_gates"
	hud.help("h_gates", 9.0)
	var ask := [-1]
	var found: Array = []
	var wrong := 0
	var beat := 0.5
	var open_gate := func(i: int):
		var g: Array = Village.GATES[i]
		Lang.UI["n_gate_%d" % i] = Lang.UI["n_gate4"]
		var e := spot("gate_%d" % i, Place.box(g[0] * 1.95, 0.0, -g[1], 1.1, 1.8, 1.5), "sit_here", 1.7)
		if not HOUSES[i][2]: e["trap"] = true
		on("gate_%d" % i, func(): ask[0] = i)
	for i in 8: if i != 6: open_gate.call(i)
	while found.size() < 4:
		var dt: float = await tick
		recall[0] -= dt
		if lids.shut and recall[1] < 4 and recall[0] < 0.0:
			Snd.sfx(VOICES[recall[1]][0], Vector3.INF, 0)
			hud.hear(VOICES[recall[1]][1], 1.9)
			recall[1] += 1
			recall[0] = 2.1
		var z := -p.global_position.z
		var near_ := -1
		var best := 99.0
		for i in 8:
			var d := absf(Village.GATES[i][1] - z)
			if d < best and i not in found and (i != 6 or found.size() == 3):
				best = d
				near_ = i
		beat -= dt
		if near_ >= 0 and best < (11.0 if wrong > 1 and HOUSES[near_][2] else 4.5) and not lids.shut and beat < 0.0 and not busy:
			beat = 3.0
			var g: Array = Village.GATES[near_]
			Snd.sfx(HOUSES[near_][0], Vector3(g[0] * 3.2, 1.0, -g[1]), (5.0 if wrong > 1 and HOUSES[near_][2] else 1.0) - 0.8 * best)
			if best < 2.6 or wrong > 1: hud.hear(HOUSES[near_][1], 2.4)
		if near_ >= 0: l.position = Vector3(Village.GATES[near_][0] * 1.7, 0.6, -Village.GATES[near_][1])
		if ask[0] < 0: continue
		var i: int = ask[0]
		ask[0] = -1
		if lids.shut: lids.put(false)
		off("gate_%d" % i)
		busy = true
		p.frozen = true
		var g: Array = Village.GATES[i]
		var at := Vector3(g[0] * 2.0, 0.9, -g[1])
		p.look_to(at, 0.5)
		if not HOUSES[i][2]:
			wrong += 1
			await wait(0.5)
			Snd.sfx("rock", at, 4)
			Snd.sfx("cat_spit", Vector3.INF, 0)
			p.shake(0.6)
			for k in sh.multimesh.instance_count: sh.hide_(k)
			slits[i].visible = false
			_untell()
			_tell(["M5_07"])
			await wait(0.5)
			hint = "h_gates2"
			hud.help("h_gates2", 8.0)
			p.frozen = false
			busy = false
			continue
		glide(p.cam, "position:y", 0.34, 0.4)
		Snd.sfx("purr", p.global_position, -8)
		few.call(-g[1], 10 + 8 * found.size())
		await wait(0.5)
		Snd.sfx(HOUSES[i][0], at + Vector3(g[0], 0, 0), 3)
		hud.hear(HOUSES[i][1], 2.0)
		_untell()
		p.frozen = false                                          # he sits; what he does with his eye is his own affair
		p.set_physics_process(false)
		await wait(1.6)
		found.append(i)
		Snd.tension(0.24 * found.size())
		if i == 6: break
		Snd.sfx("blow", at, 2)
		slits[i].visible = false
		_tell([HOUSES[i][3]])
		await wait(0.9)
		for k in tops.size(): if absf(tops[k].z + g[1]) < 5.0 and randf() < 0.5: sh.hide_(k)
		glide(p.cam, "position:y", p.eye, 0.4)
		p.set_physics_process(true)
		busy = false
		if found.size() == 3:
			open_gate.call(6)
			hint = ""
			_walk_to([Vector3(0, 0, lerpf(p.global_position.z, -32.4, 0.5)), Vector3(-0.5, 0, -32.2)], "")
			_tell(["M5_06"])
			await until(func(): return p.global_position.z < -30.5 or not _telling)
			step = ""
			hint = "h_gates"
	hint = ""
	lids.turned.disconnect(mem)
	lids.on = false
	hud.done("MT_07")
	# nobody opens; and then the lightning
	Snd.hold_breath(0.0, 0.1)
	await wait(0.6)
	Snd.sfx("blow", Vector3(-2.4, 1, -32.4), 4)
	for s in slits: s.visible = false
	l.light_energy = 0.0
	v.sun.light_energy = 0.5
	await wait(1.1)
	for k in tops.size(): seat.call(k, 1.0)
	p.look_to(Vector3(1.9, 1.5, -24.0), 1.0)
	await wait(0.6)
	var amb: float = v.env.ambient_light_energy
	for q in [[6.5, 0.22], [0.6, 0.45], [5.0, 0.5]]:
		v.sun.light_energy = q[0]
		v.env.ambient_light_energy = amb * (3.4 if q[0] > 1.0 else 1.0)
		v.env.background_color = Color(0.30, 0.34, 0.44) if q[0] > 1.0 else Color(0.016, 0.022, 0.040)
		await wait(q[1])
	Snd.sfx("thunder", Vector3(0, 12, -60), 4)
	glide(v.sun, "light_energy", 0.8, 1.2)
	glide(v.env, "ambient_light_energy", amb, 1.2)
	glide(v.env, "background_color", Color(0.016, 0.022, 0.040), 1.2)
	await wait(0.8)
	_tell(["M5_08", "M5_09"])                                     # they all sit there, and he may look at every one of them
	await _heard_out()
	p.frozen = true
	p.set_physics_process(true)
	_tell(["M5_10", "M5_11"])
	await hud.fade(1, 0.8)
	back.queue_free()
	sh.queue_free()
	await _the_shrine()
	Save.story.answers["c4_gates"] = "asked"
	busy = false
## Film: one noon in June. Nobody is shown from near.
func _the_shrine() -> void:
	_blind(0.0)
	var f: Field = main.open("field")
	f.hour = 0.4
	Mood.night = 0.12
	p.hand.visible = false
	Snd.beds({"cicadas": 0.8}, 0.6)
	var s := Vector3(43, -0.30, -26.4)
	p.put(Vector3(46, 0, -24), 0.0)
	var parts: Array = []
	for q in [[Vector3(-0.62, 0.62, 0), Vector3(0.20, 1.0, 1.0), "laterite"], [Vector3(0.62, 0.62, 0), Vector3(0.20, 1.0, 1.0), "laterite"], [Vector3(0, 0.62, -0.5), Vector3(1.25, 1.0, 0.18), "laterite"], [Vector3(0, 1.22, 0.02), Vector3(1.7, 0.16, 1.5), "ngoi"], [Vector3(0, 1.40, 0), Vector3(1.1, 0.20, 1.0), "ngoi"]]:
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = q[1]
		m.material_override = Place.surface(q[2])
		f.add_child(m)
		m.position = s + q[0]
		parts.append(m)
	var men: Array = []
	for q in [["dad", Vector3(1.5, 0, 0.7), "reach"], ["chien", Vector3(-1.5, 0, 0.9), "reach"], ["pas7", Vector3(2.6, 0, 2.2), "hold"]]:
		var m := Person.make(q[0])
		f.add_child(m)
		m.position = s + q[1]
		m.face_to(s, 0.01)
		m.pose = q[2]
		if q[2] == "reach": m.give("sledge_item", Vector3(0, -0.28, 0.0), Vector3(2.3, 0, 0))
		men.append(m)
	var boards: Array = []
	for i in 4:
		var b := MeshInstance3D.new()
		b.mesh = BoxMesh.new()
		b.mesh.size = Vector3(0.20, 0.50, 0.03)
		b.material_override = Place.surface("wood_dark")
		f.add_child(b)
		b.position = s + Vector3(0.05 + 0.16 * i, 0.10 + 0.05 * i, 3.2)
		b.rotation = Vector3(-0.9 + 0.3 * i, 0.7 * i, 0.3)
		boards.append(b)
	var flame := f.particles(Color(1.0, 0.50, 0.14, 0.9), 44, 0.6, s + Vector3(0.3, 0.2, 3.2), Vector3(0.24, 0.05, 0.14), 0.15, true)
	flame.gravity = Vector3(0, 1.8, 0)
	var smoke := f.particles(Color(0.30, 0.29, 0.28, 0.35), 24, 3.0, s + Vector3(0.3, 0.5, 3.2), Vector3(0.2, 0.1, 0.2), 0.34, true)
	smoke.gravity = Vector3(0.1, 0.7, 0)
	var blow_ := func(i: int, n: int):                              # one stroke after another, and each takes a piece
		if i < parts.size():
			p.shake(0.0)
			parts[i].visible = false
		men[n % 2].pose = "reach"
	hud.fade(0, 0.8)
	var at := s + Vector3(0, 0.7, 0)
	await cut([{"t": 2.6, "a": s + Vector3(5.6, 1.3, 7.2), "b": s + Vector3(4.9, 1.2, 6.5), "at": at, "fov": 46, "run": func(k: float, _dt: float):
				for n in 2: men[n].pose = "wave" if fmod(k * 2.4 + 0.5 * n, 1.0) < 0.5 else "reach"
				if k > 0.35: blow_.call(4, 0)
				if k > 0.8: blow_.call(3, 1),
			"hear": [[0.3, "sledge", at, 4.0], [1.2, "sledge", at, 5.0], [1.3, "rock", at, 4.0], [2.2, "sledge", at, 4.0]]},
		{"t": 2.0, "a": s + Vector3(-0.5, 0.5, 2.9), "b": s + Vector3(-0.4, 0.45, 2.7), "at": s + Vector3(0, 0.5, 0), "fov": 52, "run": func(k: float, _dt: float):
				if k > 0.25: blow_.call(1, 0)
				if k > 0.7: blow_.call(0, 1),
			"hear": [[0.4, "sledge", at, 5.0], [0.5, "rock", at, 4.0], [1.4, "sledge", at, 5.0], [1.5, "rock", at, 4.0]]},
		{"t": 2.2, "a": s + Vector3(0.1, 0.75, 5.5), "b": s + Vector3(0.15, 0.68, 5.3), "at": s + Vector3(0.3, 0.45, 2.6), "fov": 48, "hear": [[0.1, "straw_fire", s + Vector3(0.3, 0, 3.2), 4.0], [1.2, "sledge", at, -2.0]]},
		{"t": 2.2, "a": s + Vector3(9.5, 4.4, 9.5), "b": s + Vector3(10.0, 4.7, 10.0), "at": s, "fov": 42, "do": func(): blow_.call(2, 0), "hear": [[0.3, "sledge", at, 0.0], [1.2, "tu_hu", s + Vector3(20, 3, -10), -4.0]]}])
	await _heard_out()
	await hud.fade(1, 1.0)

# ---------- 39. the throat of rock ----------
## What crawls: no eyes, no name. It goes to the place where a claw was heard last, through every bend, and waits there. He sees it only when a tap runs over it.
class Crawler:
	var on := false
	var at := Vector3.ZERO
	var path: Array = []
	var body: Beast
	var net := AStar3D.new()
	var pace := 1.5
	var _t := 0.0
	var _beat := 0.0
	func build(c: Cave) -> void:
		for i in 4: net.add_point(i, c.room_at(i))
		var n := 4
		for k in ["1", "2", "3", "x1", "x2a", "x2b", "x3"]:
			var last: int = {"1": 0, "2": 1, "3": 2, "x1": 0, "x2a": 1, "x2b": 1, "x3": 2}[k]
			var to := last + 1
			var P: Array = c.tubes[k]
			for i in P.size() - (2 if k.begins_with("x") else 0):
				net.add_point(n, P[i])
				net.connect_points(last, n)
				last = n
				n += 1
			if not k.begins_with("x"): net.connect_points(last, to)
	func hear(to: Vector3) -> void:
		path = Array(net.get_point_path(net.get_closest_point(at), net.get_closest_point(to)))
		if path.size() > 1 and at.distance_to(path[1]) < path[0].distance_to(path[1]): path.pop_front()
		path.append(Vector3(to.x, 0.05, to.z))
	## True at every pull.
	func move(dt: float) -> bool:
		_t += dt
		_beat -= dt
		if not path.is_empty():
			var d: Vector3 = (path[0] - at) * Vector3(1, 0, 1)
			var v := pace * (0.35 + 1.0 * absf(sin(_t * 2.85)))               # it pulls, and lies, and pulls
			if d.length() < 0.06 + v * dt: path.pop_front()
			else:
				at += d.normalized() * v * dt
				body.rotation.y = lerp_angle(body.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 4.0))
			body.speed = v
		at.y = 0.03
		body.position = at
		if _beat > 0.0: return false
		_beat = 1.1 if not path.is_empty() else 2.6
		return true

func _c4_throat() -> void:
	hud.fade(1, 0)
	p.frozen = true
	var c: Cave = main.open("cave")
	c.dark()
	_blind()
	_cat(1.65, "", 1.45)
	Mood.night = 0.9
	p.put(c.room_at(0) + Vector3(0, 0, 0.9), 0.0)
	Snd.room(0.42, 0.9)
	Snd.beds({"cave_air": 0.7}, 1.5)
	var rings := Rings.begin(c)
	rings.stone(c.model)
	hud.fade(0, 1.0)
	_tell(["M6_01"])
	p.frozen = false
	hud.task(["MT_08"])
	# room -> its ways: [name of the passage, how many taps]
	var ways := [[["x1", 4], ["1", 3]], [["x2b", 4], ["2", 3], ["x2a", 4]], [["3", 3], ["x3", 4]]]
	var queue: Array = []                                        # [seconds, what]
	var taps := [0]
	var last := [false]                                          # he has tapped in the last room
	var it := Crawler.new()
	it.build(c)
	it.body = _shadow(Beast.make("cat", 1.5))
	c.add_child(it.body)
	it.body.pose = "stalk"
	it.body.visible = false
	it.body.skin.material_overlay = rings._over
	var rest := [0.0]                                            # one claw, one tap at a time: pressed without a stop it roared
	var tap := func():
		if rest[0] > 0.0: return
		rest[0] = 0.28
		taps[0] += 1
		var at := p.global_position + Vector3(0, 0.1, 0) - p.global_basis.z * 0.5
		Snd.sfx("claw_tap", at, 3)
		rings.run(at, 15.0, 5.5, Rings.COLD, 1.15)
		p.nod(0.03)
		if it.on: it.hear(p.global_position)
		queue.clear()
		var here := -1
		for i in 3: if _flat(p.global_position, c.room_at(i)) < 4.2: here = i
		if here < 0:
			if p.global_position.distance_to(c.room_at(3)) < 7.0: last[0] = true
			return
		var t_ := 1.0
		for w in ways[here]:
			var m: Vector3 = c.tubes[w[0]][0] + Vector3.UP * 0.9
			for k in w[1]: queue.append([t_ + 0.30 * k, m, ("MS_11" if w[1] == 3 else "MS_12") if k == 0 else ""])
			t_ += 0.30 * w[1] + 0.95
	var run_ := func(dt: float):
		for q in queue.duplicate():
			q[0] -= dt
			if q[0] > 0.0: continue
			queue.erase(q)
			Snd.sfx("tap_back", q[1], 5)
			rings.run(q[1], 4.6, 7.0, Rings.WARM, 0.7)
			if q[2] != "": hud.hear(q[2], 1.3)
	tick.connect(run_)
	var rest_ := func(dt: float): rest[0] -= dt
	tick.connect(rest_)
	_press("a_tap", tap)
	_tell(["M6_02"])
	hint = "h_tap"
	while taps[0] == 0: await tick
	_tell(["M6_03"])
	hud.help("h_tap", 9.0)
	var route_: Array = []
	for i in 3: route_.append_array([c.room_at(i)] + c.tubes[str(i + 1)])
	route_.append(c.room_at(3) + Vector3(0.5, 0, -0.6))
	_walk_to(route_, "h_tap")
	var falls := 0
	var got_him := 0
	var been := 0                                                # the farthest of the three rooms he has reached
	var heard := false
	var quiet_ := 0.0
	while not (last[0] and p.global_position.distance_to(c.room_at(3)) < 5.5):
		var dt: float = await tick
		var gap := 99.0
		for i in [1, 2]: if been < i and _flat(p.global_position, c.room_at(i)) < 3.2: been = i
		if been == 1 and not it.on:                                  # from the second room on he is not alone
			it.on = true
			it.body.visible = true
			it.at = c.tubes["x1"][3]
			it.hear(c.room_at(0))
			_untell()
			_tell(["M6_16"])
			hud.help("h_crawl", 10.0)
			hint = "h_crawl"
		if it.on:
			gap = _flat(it.at, p.global_position)
			if it.move(dt) and gap < 26.0:
				Snd.sfx("crawl_rock", it.at + Vector3.UP * 0.2, -6.0 if not it.path.is_empty() else -12.0, randf_range(0.9, 1.08))
				if gap < 15.0 and rings._runs.size() < 5: rings.run(it.at + Vector3.UP * 0.25, 2.3, 2.6, Color(0.80, 0.07, 0.03), 0.9 if not it.path.is_empty() else 0.45)
				if not heard and gap < 14.0:
					heard = true
					hud.hear("MS_17", 3.0)
		Snd.tension(minf(0.95, 0.15 + 0.08 * (falls + got_him) + 0.55 * smoothstep(12.0, 2.5, gap)))
		if p.global_position.distance_to(c.room_at(3)) < 4.5:
			if step == "thread": _arrived()
			quiet_ += dt
			if step == "": step = "answer"
			if quiet_ > 12.0: last[0] = true
		var gone := ""
		for k in ["x1", "x2a", "x2b", "x3"]:
			var e: Vector3 = c.tubes[k][-2]
			if _flat(p.global_position, e) < 1.5: gone = "d_edge"
		if gone == "" and gap < 1.25: gone = "d_crawl"
		if gone == "": continue
		if gone == "d_edge": falls += 1
		else: got_him += 1
		queue.clear()
		p.frozen = true
		busy = true
		if gone == "d_edge": Snd.sfx("s_under" if Snd.has("s_under") else "s_drag", Vector3.INF, 2)
		else:
			Snd.sfx("crawl_rock", Vector3.INF, 1, 1.35)
			Snd.sfx("joints", Vector3.INF, 0)
			main.pulse(1.0)
			p.look_to(it.at + Vector3.UP * 0.4, 0.2)
			rings.run(it.at + Vector3.UP * 0.3, 3.0, 5.0, Color(1.0, 0.10, 0.04), 1.6)
			await wait(0.28)
		Snd.sfx("whisper", Vector3.INF, 0)
		p.shake(1.0)
		glide(p.cam, "position:y", -0.6, 0.5)
		await hud.fade(1, 0.4)
		hud.small.text = Lang.ui(gone)
		await wait(2.1)
		hud.small.text = ""
		var r := been if gone == "d_crawl" else 0 if _flat(p.global_position, c.tubes["x1"][-2]) < 2.5 else 2 if _flat(p.global_position, c.tubes["x3"][-2]) < 2.5 else 1
		p.put(c.room_at(r), 0.0)
		p.cam.position.y = p.eye
		it.path.clear()
		it.pace = maxf(0.85, 1.5 - 0.2 * got_him)
		it.at = c.room_at(r - 1) if r > 0 else c.tubes["2"][2]          # it has to begin again as well
		hud.fade(0, 0.7)
		p.frozen = false
		busy = false
		if falls == 1 and gone == "d_edge": _tell(["M6_04"])
		if gone == "d_crawl": hud.help("h_crawl", 9.0)
		_walk_to(route_.slice(route_.find(c.room_at(r))), "h_tap" if gone == "d_edge" else "h_crawl")
	_arrived()
	_pressed()
	hint = ""
	tick.disconnect(run_)
	it.on = false
	it.body.queue_free()
	hud.done("MT_08")
	busy = true
	p.frozen = true
	_untell()
	# nothing answers; and then it comes from right behind him
	Snd.tension(0.0)
	await wait(1.6)
	var dir := (p.global_basis.z * Vector3(1, 0, 1)).normalized()
	p.put(c.room_at(3), p.rotation.y, p.cam.rotation.x)           # in the dark nobody sees that he stands in the middle now, with room behind him
	var behind := p.global_position + dir * 2.7
	var old := _three_legs(Beast.make("catmuop", 1.75))
	c.add_child(old)
	old.position = behind * Vector3(1, 0, 1) + Vector3(0, 0.05, 0)
	old.face_to(p.global_position)
	old.pose = "sit"
	old.visible = false
	old.skin.material_overlay = rings._over
	for i in 3:
		Snd.sfx("tap_back", behind, 8)
		rings.run(behind + Vector3.UP * 0.2, 9.0, 8.0, Rings.WARM, 0.8)
		if i == 0: hud.hear("MS_11", 1.6)
		await wait(0.42)
	c.fire.position = p.global_position + Vector3(0.9, 2.2, 0) + dir * 1.4
	c.fire.light_color = Color(0.66, 0.74, 0.92)
	old.visible = true
	old.watch = p
	create_tween().tween_property(c.fire, "light_energy", 5.0, 0.9)
	p.zoom(54, 0.6)
	await wait(0.1)
	await p.look_to(old.head_at() + Vector3.DOWN * 0.1 + p.global_basis.x * 0.0, 0.55)
	p.look_to(old.head_at() + Vector3.DOWN * 0.1 + p.global_basis.x * 0.45, 0.3)
	Snd.tension(0.45)
	Snd.sfx("cat_speaks", old.position, 0)
	await say("M6_05")
	# then the light goes, and he talks while he walks round him: who wants to know where he is has to tap
	create_tween().tween_property(c.fire, "light_energy", 0.0, 0.8)
	p.zoom(62, 0.6)
	var gate := c.wall(Place.box(c.tubes["3"][-1].x, 0, c.tubes["3"][-1].z, 2.8, 2.6, 2.8))
	var mid := c.room_at(3)
	var round_ := [mid + Vector3(2.9, 0, 0.2), mid + Vector3(2.0, 0, 2.3), mid + Vector3(-0.6, 0, 3.1), mid + Vector3(-2.9, 0, 1.2), mid + Vector3(-0.6, 0, 3.1), mid + Vector3(2.0, 0, 2.3)]
	old.patrol(round_, 1.0)
	var hop := [0.0, 0]
	var steps_ := func(dt: float):                                # three feet: two quick, one late
		hop[0] -= dt
		if hop[0] > 0.0 or not is_instance_valid(old): return
		hop[1] += 1
		hop[0] = [0.34, 0.34, 0.80][hop[1] % 3]
		Snd.sfx("cat_tread", old.position, 3, 1.15)
		if hop[1] % 3 == 0 and rings._runs.size() < 5: rings.run(old.position + Vector3.UP * 0.15, 1.7, 3.0, Rings.WARM, 0.35)
	tick.connect(steps_)
	p.frozen = false
	busy = false
	_press("a_tap", tap)
	_tell(["M6_06", "M6_07", "M6_08", "M6_09", "M6_10"])
	await _heard_out()
	_pressed()
	tick.disconnect(rest_)
	tick.disconnect(steps_)
	busy = true
	p.frozen = true
	gate.queue_free()
	old.stop()
	old.pose = "sit"
	p.velocity = Vector3.ZERO
	# he sits down right before him
	dir = (-p.global_basis.z * Vector3(1, 0, 1)).normalized()
	if (p.global_position + dir * 2.7).distance_to(mid) > 4.0: p.put(mid, p.rotation.y, p.cam.rotation.x)
	old.position = (p.global_position + dir * 2.7) * Vector3(1, 0, 1) + Vector3(0, 0.05, 0)
	old.face_to(p.global_position)
	c.fire.position = p.global_position + Vector3(0.9, 2.2, 0) + dir * 1.4
	create_tween().tween_property(c.fire, "light_energy", 5.0, 0.7)
	Snd.sfx("tap_back", old.position, 3)
	await wait(0.6)
	p.look_to(old.head_at() + Vector3.DOWN * 0.1 + p.global_basis.x * 0.45, 0.4)
	await say("M6_11")
	var a := await choose(["M6_12", "M6_13"])
	Save.story.answers["c4_throat"] = a
	old.open = 0.7
	Snd.sfx("purr_big", old.position, 0)
	await wait(0.6)
	old.open = 0.0
	if a == "M6_13": await say("M6_14")
	_tell(["M6_15"])
	await hud.fade(1, 0.8)
	old.queue_free()
	await _the_rite(c)
	busy = false
## Film: no wind, no thunder; only bones.
func _the_rite(c: Cave) -> void:
	_blind(0.0)
	c.air(Color(0.020, 0.028, 0.048), Color(0.34, 0.42, 0.60), 0.75, Color(0.010, 0.013, 0.022), 5.0, 30.0)
	c.cold.light_energy = 2.0
	p.put(Vector3(0, 0.05, -12), 0.0)
	var eyes := Stares.begin(c, p, 40)
	for i in 36:
		var a := PI * 2 * i / 36.0
		if absf(wrapf(a, -PI, PI)) > 2.7: continue
		eyes.add(Vector3(9.6 * sin(a), randf_range(0.7, 3.4), -19.0 - 9.6 * cos(a)), 0.0, 0.24, false, true)
	eyes.all(0.0, 9.0)
	var three: Array = []
	for i in 3:
		var b := Beast.make("cat", 1.5)
		c.add_child(b)
		b.position = Vector3([-2.6, 0.4, 3.0][i], 0.03, [-17.0, -19.5, -17.6][i])
		b.rotation.y = [0.5, 0.0, -0.5][i]
		b.pose = "sit"
		three.append(b)
	hud.fade(0, 1.0)
	var grow := func(k: float):
		for i in 3:
			var u := smoothstep(0.15 * i, 0.55 + 0.15 * i, k)
			three[i].scale = Vector3(1, 1, 1) * 1.5 * Vector3(1.0 + 0.22 * u, 1.0 + 0.85 * u, 1.0 + 0.55 * u)
			three[i].scared = u
			if u > 0.25: three[i].pose = "stand"
	await cut([{"t": 1.9, "a": Vector3(0, 1.2, -9.6), "b": Vector3(0, 1.3, -10.2), "at": Vector3(0, 1.4, -19), "fov": 52, "do": func(): eyes.all(1.0, 0.9), "hear": [[0.9, "joints", Vector3(-2, 1, -17), 0.0]]},
		{"t": 3.4, "a": Vector3(-0.6, 0.5, -13.4), "b": Vector3(-0.4, 0.5, -13.9), "at": Vector3(0.4, 1.2, -19), "to": Vector3(0.4, 2.4, -19), "fov": 56, "run": func(k: float, _dt: float): grow.call(k), "hear": [[0.1, "joints", Vector3(0, 1, -19), 4.0], [1.0, "joints", Vector3(-2, 1, -17), 4.0], [1.8, "joints", Vector3(3, 1, -18), 5.0], [2.5, "cat_below" if Snd.has("cat_below") else "cat_growl", Vector3(0, 1, -19), 2.0]]}])
	await hud.fade(1, 0.7)
	await _heard_out()
	eyes.queue_free()

# ---------- 40. the count ----------
const NAMES := ["Tơ", "Dậu", "Thơm", "Sửu", "Nhài", "Cải", "Mận", "Bền", "Lành", "Cửu", "Gái", "Tuất", "Nụ", "Vượng", "Hĩm", "Chắt", "Đượm", "Khoai", "Ngọ", "Thóc", "Nhớn", "Bưởi", "Lạc", "Sen"]
func _c4_count() -> void:
	hud.fade(1, 0)
	p.frozen = true
	var v := _lane(Vector3(0, 0.05, -1.9))
	p.speed_scale = 1.25
	for g in v.gates: v._turn(g, 0.25)
	v.env.fog_depth_end = 38.0
	v.sun.light_energy = 1.1
	Snd.air({"night_wind": 0.5}, {"far_dog": 30.0}, 1.0)
	var stop := v.wall(Place.box(0, 0, -75.0, 4.4, 3.0, 0.3))
	var home := Vector3(-2.03, 0, -72.4)
	# ninety-nine lamps
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
	mm.mesh.size = Vector2(0.62, 0.62)
	mm.instance_count = 99
	var many := MultiMeshInstance3D.new()
	many.multimesh = mm
	many.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.disable_fog = true
	var gr := GradientTexture2D.new()
	gr.fill = GradientTexture2D.FILL_RADIAL
	gr.fill_from = Vector2(0.5, 0.5)
	gr.fill_to = Vector2(1.0, 0.5)
	gr.width = 48
	gr.height = 48
	gr.gradient = Gradient.new()
	gr.gradient.offsets = PackedFloat32Array([0.0, 0.13, 0.20, 1.0])
	gr.gradient.colors = PackedColorArray([Color(1.0, 0.90, 0.62), Color(1.0, 0.74, 0.34), Color(0.62, 0.26, 0.06), Color(0, 0, 0)])
	mat.albedo_texture = gr
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	many.material_override = mat
	many.custom_aabb = AABB(Vector3(-10, -1, -130), Vector3(20, 10, 135))
	v.add_child(many)
	lids.begin(v, COLD_LID.merged({"near": 2.0, "far": 24.0, "hide": [many]}, true))
	lids.on = false
	var lamps: Array = []
	var tags: Array = []
	for i in 99:
		var z := -5.5 - 65.0 * i / 73.0 if i < 73 else (home.z if i == 73 else -76.5 - 25.0 * (i - 74) / 24.0)
		var s := -1.0 if i % 2 == 0 else 1.0
		var at := Vector3(s * (1.62 if i % 3 else 2.3), 1.35 + 0.22 * (i % 4) if i % 3 else 2.2 + 0.3 * (i % 2), z)
		if i == 73: at = home + Vector3(0.42, 2.05, 0)
		lamps.append({"at": at, "on": true, "t": 0.0})
		mm.set_instance_transform(i, Transform3D(Basis(), at))
		if i % 4 == 1 or i == 73:
			var l3 := MeshInstance3D.new()
			var tm := TextMesh.new()
			tm.text = "Tí" if i == 73 else NAMES[tags.size() % NAMES.size()]
			tm.font = hud.font("BeVietnamPro-Medium")
			tm.font_size = 40
			tm.pixel_size = 0.0100
			tm.depth = 0.0
			tm.curve_step = 2.0
			l3.mesh = tm
			var ink_ := StandardMaterial3D.new()
			ink_.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			ink_.disable_fog = true
			ink_.no_depth_test = true
			ink_.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			ink_.albedo_color = Color(1.0, 0.60, 0.22)
			l3.material_override = ink_
			l3.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lids.ghosts.add_child(l3)
			l3.position = Vector3(s * 1.5, 1.5, z) if i != 73 else home + Vector3(0.5, 1.7, 0)
			l3.visibility_range_end = 17.0
			lamps[i]["tag"] = l3
			tags.append(l3)
	var light := v.lamp(Vector3(0, 1.5, -6), Color(1.0, 0.58, 0.26), 1.7, 5.5)
	# the two before him: only their backs
	var big: Array = []
	for i in 2:
		var b := Beast.make("cat", 0.95)
		v.add_child(b)
		b.pose = "walk"
		b.afoot = true
		b.rotation.y = PI
		big.append(b)
	var n_ := [0, 0.0]
	var limit := [73]
	var out := func(i: int):
		lamps[i].on = false
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.ZERO))
		n_[0] += 1
		n_[1] = 0.10
		Snd.sfx("blow", lamps[i].at, -7, randf_range(0.85, 1.2))
		if lamps[i].has("tag"):
			var l3: MeshInstance3D = lamps[i].tag
			if lids.shut: Snd.sfx("st_ten%d" % (1 + i % 4), l3.global_position, -8.0 - Snd.level)
			create_tween().tween_property(l3.material_override, "albedo_color", Color(0.45, 0.03, 0.0, 0.0), 0.9)
	var go_ := [true]
	var watch_ := func(dt: float):
		n_[1] -= dt
		var z := p.global_position.z
		var best := -1
		var first := -1
		for i in limit[0]:
			var q: Dictionary = lamps[i]
			if not q.on: continue
			if first < 0: first = i
			var d: Vector3 = q.at - p.cam.global_position
			if d.length() < 12.0 and (-p.cam.global_basis.z).angle_to(d) < 0.15 and not lids.shut: q.t += dt
			if n_[1] <= 0.0 and (q.at.z > z - (1.6 if not lids.shut else 3.0) or q.t > 0.22): best = i if best < 0 else best
		if best >= 0: out.call(best)
		if first >= 0: light.position = light.position.lerp(lamps[first].at + Vector3(-signf(lamps[first].at.x) * 0.5, 0.1, 0), minf(1.0, dt * 6.0))
		light.light_energy = 1.7 if first >= 0 else 0.0
		hud.note.text = str(n_[0])
		hud._note_t = 1.0
		Snd.tension(minf(0.95, n_[0] / 95.0))
		if go_[0]: for k in 2:
			big[k].position = Vector3(-0.55 + 1.1 * k, 0.0, minf(big[k].position.z if big[k].position.z < -1.0 else -8.0, z - 7.5 - 1.6 * k))
			big[k].afoot = p.velocity.length() > 0.3
	tick.connect(watch_)
	_sign("t_eleven", 3.0)
	_tell(["M7_01"])
	await wait(0.8)
	hud.fade(0, 1.4)
	p.frozen = false
	hud.task(["MT_09"])
	var pts: Array = []
	for i in 18: pts.append(Vector3(0.25 * sin(i * 1.3), 0, -5.0 - 4.0 * i))
	pts.append(Vector3(0.3, 0, -71.2))
	_walk_to(pts, "h_last")
	await until(func(): return n_[0] >= 30)
	_tell(["M7_02"])
	lids.on = true
	hud.help("h_noeyes", 9.0)
	var names_ := func(s: bool): if s: _tell(["M7_03"])
	lids.turned.connect(names_, CONNECT_ONE_SHOT)
	await until(func(): return n_[0] >= 52)
	_tell(["M7_04"])
	# the seventy-fourth: he hears the beat from afar, and in the telling he runs
	await until(func(): return p.global_position.z < -56.5)
	_arrived()
	if lids.turned.is_connected(names_): lids.turned.disconnect(names_)
	if lids.shut: lids.put(false)
	lids.on = false
	go_[0] = false
	var boy := Person.make("kid")
	v.add_child(boy)
	boy.position = home + Vector3(0.10, 0.10, 0)
	boy.rotation.y = PI / 2
	boy.watch = p
	v._turn(v.gate_at(-1, home.z), 1.35)
	var his := v.lamp(home + Vector3(0.9, 1.9, 0.3), Color(1.0, 0.58, 0.26), 2.2, 6.0)
	Snd.hold_breath(0.25, 0.3)
	Snd.sfx("ti_calls", boy.position + Vector3.UP, 6)
	_untell()
	_tell(["M7_05", "M7_06"])
	for k in 2:
		big[k].afoot = false
		big[k].go([home + Vector3(1.9 + 0.7 * k, 0, 3.2 + 0.5 * k)], 2.5, "stalk")
	hud.done("MT_09")
	hud.add_task("MT_11")
	hud.need("h_shield")
	p.can_run = true
	_walk_to([Vector3(0.2, 0, -62.0), Vector3(-0.2, 0, -67.0), home + Vector3(1.3, 0, 0.4)], "h_shield")
	fleeing = true
	flight_music(true)
	var ran := 0.0
	var leapt := [false]
	while ran < 13.0 and not leapt[0]:
		var dt: float = await tick
		ran += dt
		var gap := _flat(p.global_position, boy.position)
		flight(smoothstep(15.0, 2.5, gap), dt)
		if gap < 4.4 and verb == "":
			_press("a_shield", func(): leapt[0] = true)
			aim_at = boy.position
			may = func(): return true
		if gap < 2.3: break
	# one step short, every time
	_pressed()
	fleeing = false
	_untell()
	busy = true
	p.frozen = true
	route.clear()
	p.look_to(boy.position + Vector3.UP * 0.9, 0.2)
	big[0].stop()
	big[0].pose = "pounce"
	var from_: Vector3 = big[0].position
	var mine := p.global_position
	Snd.sfx("cat_roar", big[0].position, -6)
	await quick(0.0, 1.0, 0.34, func(k: float):
		big[0].position = from_.lerp(home + Vector3(0.9, 0, 0.1), k * 0.8) + Vector3.UP * 0.7 * sin(k * PI)
		p.global_position = mine.lerp(mine.lerp(boy.position * Vector3(1, 0, 1) + Vector3(0.6, mine.y, 0.2), 0.5), k))
	flight_music(false)
	main.screen.set_shader_parameter("flee", 0.0)
	hud.met()
	for i in 73: if lamps[i].on: out.call(i)
	limit[0] = 0
	tick.disconnect(watch_)
	out.call(73)
	light.light_energy = 0.0
	his.queue_free()
	v.sun.light_energy = 0.0
	hud.fade(1, 0.0)
	boy.queue_free()
	for b in big: b.queue_free()
	hud.note.text = ""
	Snd.sfx("bowl_roll", home + Vector3(0.7, 0.1, 0), 4)
	Snd.score("", 0.0, 0.2)
	hud.hear("MS_14", 2.0)
	await wait(1.6)
	_tell(["M7_16", "M7_17"])
	await wait(2.2)
	var floor_ := Vector3(-1.05, 0.03, home.z + 0.35)
	prop("tibowl_item", floor_, 0.6)
	prop("crust_item", floor_ + Vector3(0.16, 0.0, 0.10), 0.3)
	prop("crust_item", floor_ + Vector3(0.24, 0.0, -0.05), 1.7)
	v.sun.light_energy = 1.3
	var l_ := v.lamp(floor_ + Vector3(0.3, 0.9, 0.3), Color(0.60, 0.72, 1.0), 0.9, 2.2)
	p.zoom(50, 0.1)
	p.put(Vector3(-0.15, 0.05, home.z + 1.0), 0.0)
	p.look_to(floor_, 0.05)
	hud.fade(0, 1.6)
	Snd.score_of(scene)
	hud.note.text = "74"
	hud._note_t = 4.0
	hud.task(["MT_09"])
	p.frozen = false
	busy = false
	await _heard_out()
	_tell(["M7_08", "M7_07"])
	await until(func(): return _tale.size() < 2 or p.global_position.z < home.z - 2.5)
	# and he goes on
	p.zoom(62, 1.0)
	limit[0] = 99
	stop.queue_free()
	tick.connect(watch_)
	pts.clear()
	for i in 8: pts.append(Vector3(0.2 * sin(i * 1.3), 0, -74.5 - 3.8 * i))
	_walk_to(pts, "h_last")
	await until(func(): return n_[0] >= 99 or p.global_position.z < -102.0)
	_arrived()
	while lamps.any(func(q): return q.on): await tick
	hud.done("MT_09")
	Snd.tension(0.0)
	_untell()
	await _heard_out()
	_tell(["M7_09"])
	await wait(1.2)
	busy = true
	p.frozen = true
	await hud.fade(1, 0.8)
	l_.queue_free()
	tick.disconnect(watch_)
	hud.note.text = ""
	await _the_fifth_bowl()
	Save.story.answers["c4_count"] = "99"
	busy = false
## Five bowls for four people: he goes up to the tray himself and smells whose the fifth is. Then, short, the film of what he did with it.
func _the_fifth_bowl() -> void:
	_blind(0.0)
	var h := _house("night")
	_blind()
	var paws := _cat(0.40)
	Mood.night = 0.85
	h.moon = 1.0
	bowls(4)
	h.light("lamp_table", false)
	Snd.beds({"night_house": 0.6}, 0.8)
	var t_ := h.at("rice_4")
	h.lamp(t_ + Vector3(0.5, 0.9, 0.4), Color(0.66, 0.76, 1.0), 1.3, 3.2)
	var old := _three_legs(Beast.make("catmuop", 0.34))
	var him := Beast.make("cat", 0.34)
	for b in [old, him]: h.add_child(b)
	old.position = Vector3(t_.x - 1.15, 0.16, t_.z + 0.55)
	old.pose = "sit"
	old.watch = p
	him.visible = false
	p.put(Vector3(3.55, 0.20, -3.35), 0.0)
	old.face_to(p.global_position)
	p.look_to(t_, 0.05)
	hud.fade(0, 1.0)
	hud.task(["MT_13"])
	p.frozen = false
	busy = false
	_tell(["M7_10", "M7_11"])
	spot("bowl5", ["rice_4"], "smell_it", 1.7)
	hint = "h_tray"
	await use("bowl5")
	hud.done("MT_13")
	hint = ""
	busy = true
	p.frozen = true
	p.set_physics_process(false)
	_untell()
	# up on his hind legs, his nose over the rim
	paws.reach = 0.6
	glide(p.cam, "position:y", t_.y + 0.26 - p.global_position.y, 0.5)
	await wait(0.5)
	p.look_to(t_, 0.35)
	Snd.sfx("nose", t_, 3)
	p.zoom(38, 1.2)
	await wait(1.1)
	Snd.sfx("cobra_hiss", Vector3.INF, -12)
	main.pulse(0.8)
	_tell(["M7_12"])
	await wait(0.9)
	paws.reach = 0.0
	p.zoom(62, 0.7)
	glide(p.cam, "position:y", p.eye, 0.5)
	p.look_to(old.position + Vector3.UP * 0.3, 0.7)
	p.set_physics_process(true)
	p.frozen = false
	_tell(["M7_13", "M7_14", "M7_15"])
	await until(func(): return _tale.size() < 3 and _line == "M7_14")
	p.frozen = true
	p.hand.visible = false
	_blind(0.0)
	him.visible = true
	him.position = Vector3(t_.x + 0.35, 0.16, t_.z + 1.25)
	him.pose = "stand"
	old.face_to(him.position)
	him.face_to(old.position)
	old.watch = him
	him.watch = old
	await cut([{"t": 3.8, "a": old.position + Vector3(0.55, 0.16, 0.55), "b": old.position + Vector3(0.45, 0.16, 0.45), "at": old.position + Vector3(0, 0.26, 0), "fov": 46, "hear": [[0.5, "tap_back", old.position, 3.0], [2.4, "purr_big", old.position, -6.0]]},
		{"t": 3.8, "a": him.position + Vector3(-1.3, 0.7, 1.4), "b": him.position + Vector3(-1.5, 0.85, 1.7), "at": him.position + Vector3(-0.3, 0.3, -0.2), "fov": 50, "hear": [[0.4, "night_wind", null, -8.0], [1.8, "bamboo_groan", Vector3(-8, 2, 6), -4.0]]}])
	await hud.fade(1, 0.8)
	await _heard_out()

# ---------- 41. her name ----------
func _c4_name() -> void:
	hud.fade(1, 0)
	p.frozen = true
	var c: Cave = main.open("cave")
	_rat(1.0)
	Mood.night = 0.85
	_sign("t_now", 2.6)
	Snd.beds({"cave_air": 0.8, "many_breaths": 0.35}, 1.5)
	var him := Beast.make("cat", 1.9)
	c.add_child(him)
	him.position = Vector3(0, 0.88, -27.1)
	him.pose = "sit"
	him.watch = p
	var l := c.lamp(Vector3(-1.6, 4.4, -23.6), Color(0.62, 0.74, 1.0), 2.4, 6.5)
	var eyes := Stares.begin(c, p, 40)
	for i in 30:
		var a := PI * 2 * i / 30.0 + 0.1
		if absf(wrapf(a, -PI, PI)) < 0.5 or absf(wrapf(a, -PI, PI)) > 2.8: continue
		eyes.add(Vector3(9.2 * sin(a), randf_range(0.5, 3.6), -19.0 - 9.2 * cos(a)), 0.0, 0.24, false, true)
	p.put(Vector3(0, 0.05, -22.9), 0.0)
	await wait(0.6)
	p.look_to(him.head_at() + Vector3.DOWN * 0.15, 0.05)
	p.zoom(50, 0.1)
	hud.fade(0, 1.6)
	p.frozen = false
	_tell(["M8_01", "M8_25", "M8_26"])
	await until(func(): return _tale.size() < 2)
	p.zoom(62, 1.5)
	var shut_ := c.wall(Place.box(0, 0, -5.5, 4.4, 3.2, 0.4))         # nobody leaves before it is found
	c.wall(Place.box(c.tubes["down"][2].x, -0.5, c.tubes["down"][2].z, 3.4, 3.2, 3.4))
	c.set_meta("ways", 1)
	await _her_things(c, him)
	_tell(["M8_30", "M8_02"])
	hint = "h_back_to_him"
	await reach(Vector3(0, 0, -22.6), 1.2)
	hint = ""
	await _heard_out()
	var stone := Vector3(0.7, 0.95, -25.0)
	p.frozen = true
	await _knocks(him, stone, 1.0)
	_tell(["M8_03"])
	hud.task(["MT_10"])
	# the beat, given back
	var got: Array = []
	var clock := [0.0]
	var run_ := func(dt: float): clock[0] += dt
	tick.connect(run_)
	var tries := 0
	var ok_ := false
	p.frozen = false
	p.set_physics_process(false)                                 # he sits before the cat; only his head turns
	while not ok_:
		got.clear()
		hud.need("h_beat")
		_press("-", func():
			got.append(clock[0])
			Snd.sfx("knock", p.global_position, 0, 1.3)
			p.nod(0.02)
			hud.small.text = _dots(got.size()))
		may = func(): return clock[0] - (got[0] if not got.is_empty() else clock[0]) >= BEATS[mini(got.size(), 4)]
		var quiet_ := 0.0
		while got.size() < 5:
			var dt: float = await tick
			if not got.is_empty():
				quiet_ = clock[0] - got[-1]
				if quiet_ > 3.0: got.clear(); hud.small.text = ""
		_pressed()
		hud.met()
		var gaps: Array = []
		for i in 4: gaps.append(got[i + 1] - got[i])
		ok_ = tries >= 2 or gaps[1] > 1.2 * maxf(gaps[0], maxf(gaps[2], gaps[3]))
		await wait(0.5)
		hud.small.text = ""
		if ok_: break
		tries += 1
		Snd.sfx("st_sai", Vector3.INF, -3.0 - Snd.level)
		_tell(["M8_09"])
		await _heard_out()
		await _knocks(him, stone, 1.0 + 0.25 * tries)
	tick.disconnect(run_)
	Snd.sfx("st_xong", Vector3.INF, -2.0 - Snd.level)
	hud.done("MT_10")
	busy = true
	Snd.tension(0.5)
	_untell()
	_tell(["M8_04", "M8_05"])
	await _heard_out()
	p.frozen = true
	p.set_physics_process(true)
	while true:
		answer_at = 1
		var a := await choose(["M8_07", "M8_06", "M8_08"])
		answer_at = -1
		if a == "M8_06": break
		# a paw lies down over him
		Snd.sfx("s_paw" if Snd.has("s_paw") else "thud", Vector3.INF, 0)
		p.shake(0.5)
		hud.fade(1, 0.10)
		await wait(0.9)
		hud.fade(0, 0.5)
		_tell(["M8_09"])
		await _heard_out()
		await _knocks(him, stone, 1.25)
	Snd.music("elegy", 3.0)
	him.scared = 0.0
	p.frozen = false
	p.set_physics_process(false)
	_tell(["M8_10", "M8_11", "M8_12"])
	await _heard_out()
	p.set_physics_process(true)
	p.frozen = true
	p.look_to(him.head_at() + Vector3.DOWN * 0.15, 0.5)
	p.zoom(28, 4.0)
	await wait(0.6)
	await say("M8_13")
	await say("M8_14")
	Snd.hold_breath(0.0, 0.2)
	await wait(1.4)
	him.watch = null
	him.watch_at = Vector3(0, 0.6, -24.0)
	await say("M8_15")
	await say("M8_16")
	# the others shut their eyes, one after another
	for e in eyes.pairs:
		e.goal = 0.0
		e.rate = randf_range(0.5, 1.5)
	await wait(1.6)
	await say("M8_17")
	Snd.sing(3.0)
	shut_.queue_free()
	# the cat gets down and goes to lie across the way to the throat; the rat goes the other way, and hears the rest walking
	p.zoom(62, 1.2)
	him.watch_at = Vector3.INF
	var m: Vector3 = c.tubes["down"][0]
	var in_: Vector3 = (c.tubes["down"][1] - m).normalized()
	him.go([Vector3(-2.9, 0.03, -24.4), Vector3(-5.6, 0.03, -23.4), m - in_ * 0.5 + Vector3(0, 0.03, 0)], 1.5)
	p.frozen = false
	p.can_run = false
	busy = false
	hud.task(["MT_14"])
	_tell(["M8_18", "M8_19", "M8_20", "M8_21", "M8_22", "M8_23"])
	var out_: Array = c.tubes["in"].duplicate()
	out_.reverse()
	_walk_to([Vector3(0, 0, -19.0), Vector3(0, 0, -12.0), Vector3(0, 0, -9.0)] + out_ + [Vector3(0, 0, 3.0), Vector3(0, 0, 6.0)], "h_cave_out")
	await until(func(): return p.global_position.z > 1.0)
	Snd.air({"night_wind": 0.7, "night_insects": 0.6}, {"owl": 24.0}, 2.0)
	await until(func(): return p.global_position.z > 4.5)
	_arrived()
	await _heard_out()
	hud.done("MT_14")
	busy = true
	p.frozen = true
	_tell(["M8_24"])
	await hud.fade(1, 0.7)
	him.stop()
	him.position = m - in_ * 0.5 + Vector3(0, 0.03, 0)
	him.rotation.y = atan2(in_.x, in_.z) + PI / 2
	him.pose = "lie"
	him.watch = null
	him.watch_at = m - in_ * 6.0 + Vector3.UP
	l.position = m - in_ * 2.6 + Vector3(0, 2.8, 0)
	c.fire.position = m + in_ * 1.9 + Vector3.UP * 1.9            # a pale edge round him
	c.fire.light_energy = 4.0
	eyes.queue_free()
	p.put(Vector3(0, 0.05, -14), 0.0)
	hud.fade(0, 0.7)
	await cut([{"t": 2.4, "a": m - in_ * 5.4 + Vector3(0.8, 1.6, 0.6), "b": m - in_ * 5.0 + Vector3(0.7, 1.55, 0.5), "at": m + Vector3.UP * 0.8, "fov": 50, "hear": [[0.2, "cat_tread", m, 2.0], [0.8, "purr_big", m, -6.0]]},
		{"t": 3.0, "a": m + in_ * 4.2 + Vector3(0, 1.2, 0), "b": m + in_ * 4.6 + Vector3(0, 1.2, 0), "at": m + Vector3.UP * 0.9, "fov": 54, "do": func():
				l.light_energy = 6.0
				c.fire.light_energy = 1.2, "hear": [[0.7, "tap_back", m + in_ * 7.0, 2.0], [1.05, "tap_back", m + in_ * 7.0, 2.0], [1.4, "tap_back", m + in_ * 7.0, 2.0], [2.2, "rooster", Vector3(0, 2, 40), -14.0]]}])
	hud.fade(1, 0.05)
	Snd.music("", 1.5)
	Save.story.answers["chapter4"] = "done"
	Save.write()
	await wait(0.8)
	await card("ML_01", "ML_02", 4.6)
	busy = false
	Save.reach("")
	main.menu.home()
## Six things lie in the hall, two of each kind. Hers speak for themselves: a child's bowl, two even pieces, white fur with ash in it. Whoever touches another's is pounced on.
func _her_things(c: Cave, him: Beast) -> void:
	var seat := him.position
	var things := {"her_bowl": Vector3(-7.0, 0.05, -14.4), "old_bowl": Vector3(6.9, 0.05, -18.9), "her_rice": Vector3(7.3, 0.07, -24.0), "old_rice": Vector3(-3.3, 0.07, -11.4), "her_fur": Vector3(-7.5, 0.05, -21.2), "old_fur": Vector3(2.6, 0.05, -10.4)}
	_nose({"near": 3.2, "far": 26.0})
	var made := {}
	for k: String in things:
		var at: Vector3 = things[k]
		var n_ := Node3D.new()
		c.add_child(n_)
		n_.position = at
		if k.ends_with("fur"):
			var f := c.find(k)
			f.get_parent().remove_child(f)
			n_.add_child(f)
			f.position = Vector3.ZERO
			f.scale = Vector3.ONE * 1.7
		elif k.ends_with("bowl"):
			var b := _item("tibowl_item" if k == "her_bowl" else "coldbowl_item")
			n_.add_child(b)
			b.scale = Vector3.ONE * (4.6 if k == "her_bowl" else 7.0)
		else: for i in (2 if k == "her_rice" else 1):
			var b := _item("crust_item")
			n_.add_child(b)
			b.position = Vector3(0.42 * i, 0.02, 0.10 * i)
			b.rotation.y = 0.5 + 1.2 * i
			b.scale = Vector3(5.0, 5.0, 5.0) if k == "her_rice" else Vector3(9.5, 11.0, 7.0)
		made[k] = n_
		if k.begins_with("her"): _wisp([at + Vector3.UP * 0.3, at.lerp(Vector3(0, 0, -19), 0.35) + Vector3.UP * 0.7, at.lerp(Vector3(0, 0, -19), 0.75) + Vector3.UP * 0.9], "ash", 1.3)
		var e := spot(k, Place.box(at.x, 0.0, at.z, 1.1, 0.7, 1.1), "smell_it", 1.9)
		if not k.begins_with("her"): e["trap"] = true
	hud.task(["MT_12"])
	hint = "h_things"
	hud.help("h_things", 12.0)
	var got := 0
	var hit := [""]
	for k: String in things: on(k, func(): hit[0] = k)
	while got < 3:
		await tick
		if hit[0] == "": continue
		var k: String = hit[0]
		hit[0] = ""
		off(k)
		if lids.shut: lids.put(false)
		if k.begins_with("her"):
			got += 1
			Snd.sfx("nose", made[k].position, 3)
			p.nod(0.14)
			Snd.tension(0.18 * got)
			_untell()
			_tell([{"her_bowl": "M8_27", "her_rice": "M8_28", "her_fur": "M8_29"}[k]])
			busy = true
			await wait(1.0)
			busy = false
			Snd.sfx("put_down", p.global_position, -4)
			made[k].position = Vector3(-1.5 + 0.75 * got, 0.93, -24.9)     # he lays them before the cat, one beside the other
			continue
		# another's: he was already off the stone
		busy = true
		p.frozen = true
		lids.on = false
		var dir := ((seat - p.global_position) * Vector3(1, 0, 1)).normalized()
		var there := p.global_position * Vector3(1, 0, 1) + dir * 5.2 + Vector3.UP * 0.05
		him.pose = "pounce"
		him.position = there
		him.face_to(p.global_position)
		him.open = 0.2
		Snd.hold_breath(0.5, 0.03)
		p.look_to(there + Vector3.UP * 1.3, 0.22)
		await wait(0.34)
		Snd.sfx("lord_pounce", there, -4)
		him.open = 1.0
		var to := there - dir * 4.0
		await quick(0.0, 1.0, 0.36, func(u: float): him.position = there.lerp(to, u * u) + Vector3.UP * 0.9 * sin(u * PI))
		await _caught("d_name")
		him.open = 0.0
		him.pose = "sit"
		him.position = seat
		him.rotation.y = 0.0
		p.put(Vector3(0, 0.05, -22.3), PI)
		lids.on = true
		busy = false
		Snd.hold_breath(0.02, 0.02, 1.0)                            # air and music come back at once
		hud.help("h_things", 10.0)
	for k: String in things: off(k)
	hint = ""
	hud.done("MT_12")
	await _heard_out()
	if lids.shut: lids.put(false)
	lids.on = false
func _dots(n: int) -> String:
	var s := ""
	for i in n: s += ("   " if i == 2 else " " if i > 0 else "") + "●"
	return s
## He taps the beat on the flat stone; slow: stretched.
func _knocks(him: Beast, at: Vector3, slow: float) -> void:
	p.look_to(at + Vector3(0, 0.3, 0), 0.5)
	await wait(0.6)
	var t := 0.0
	var i := 0
	while t < BEATS[4] * slow + 0.7:
		if i < 5 and t >= BEATS[i] * slow:
			i += 1
			him.paw = 0.0
			Snd.sfx("claw_tap", at, 5)
			hud.small.text = _dots(i)
			p.shake(0.06)
		him.paw = minf(1.0, him.paw + 0.12)
		t += await tick
	him.paw = 0.0
	hud.small.text = ""
	p.look_to(him.head_at() + Vector3.DOWN * 0.15, 0.5)
	await wait(0.4)
