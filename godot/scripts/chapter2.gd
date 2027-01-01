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
	var f := _field(["b"], 68.0, 62.0, 124.0, 1.25)
	has_phone = false
	f.life.visible = false
	f.env.fog_depth_begin = 8.0
	f.env.fog_depth_end = 110.0
	main.screen.set_shader_parameter("faded", 1.0)
	Mood.night = 0.42
	Snd.air({"night_wind": 0.8}, {}, 2.0)
	var red_ := _red_light(f)
	var omen := Omen.open(f, p, 62.0, 11, 92.0)
	glide(omen, "breathing", 1.0, 16.0)
	var band: Array = []
	for n_ in ["wedding_drum", "wedding_horn", "wedding_gong"]: band.append(Snd.src(n_, f, Vector3.ZERO, -10.0, 9.0))
	var cat := Beast.make("cat", 1.75)
	f.add_child(cat)
	cat.black(true)
	cat.pose = "stalk"
	cat.speed = 1.7
	cat.afoot = true
	cat.visible = false
	var at_ := [71.0, 1.0, 6.5]                                        # where it goes beside him: how far along, which side, how far off
	var me := scene
	var keep := func():
		var t := 0.0
		while scene == me and is_instance_valid(red_):
			var dt: float = await tick
			if scene != me or not is_instance_valid(red_): return
			t += dt
			var here := p.global_position
			var to := f.spot_at("b", minf(f.along("b") + 34.0, 124.0)) - here
			to.y = 0
			red_.global_position = here + to.normalized() * 60.0 + Vector3.UP * 3.0
			red_.look_at(Vector3(here.x, red_.global_position.y, here.z), Vector3.UP, true)
			for a in band: if is_instance_valid(a): a.global_position = here + to.normalized() * 15.0 + Vector3.UP
			if hunt.dying: continue
			if not hunt.quiet: at_[0] = lerpf(at_[0], f.along("b") + 3.5 + 1.5 * sin(t * 0.4), minf(1.0, dt * 0.8))
			var q := _by(f, at_[0], at_[1] * at_[2]) + Vector3.DOWN * 0.50
			var was := cat.global_position
			cat.global_position = q
			if q.distance_to(was) > 0.004 and q.distance_to(was) < 1.0: cat.rotation.y = lerp_angle(cat.rotation.y, atan2(q.x - was.x, q.z - was.z), minf(1.0, dt * 4.0))
	keep.call()
	hud.fade(0, 2.4)
	p.frozen = false
	p.can_run = false
	p.speed_scale = 0.95
	hud.task(["DT_01"])
	say("DN_04")
	_walk_to(range(72, 120, 4).map(func(s): return f.spot_at("b", float(s))), "h_intent")
	while f.along("b") < 74.0: await tick
	cat.visible = true
	hunt.begin("purr_big", cat, [cat], {"manual": true, "kind": "cat", "db": 2.0, "noise": Vector2(4.4, 6.8), "hush": Vector2(2.2, 3.2)})
	Snd.sfx("branches" if Snd.has("branches") else "cloth_wind", cat.global_position, 2)
	hud.hear("DS_10", 3.5)
	await wait(2.2)
	hunt.flip(true)
	cat.watch = p
	p.look_to(cat.head_at(), 0.9)
	hud.need("h_rule2")
	await wait(1.5)
	await say("DN_05")
	hunt.flip(false)
	hunt.manual = false
	hunt._left = 5.0
	var safe := [74.0]
	hunt.back = func(): p.put(f.spot_at("b", safe[0]), f.yaw_at("b", safe[0]))
	var crossed := false
	var said := [false]
	while f.along("b") < 112.0:
		var dt: float = await tick
		safe[0] = maxf(safe[0], floorf((f.along("b") - 74.0) / 9.0) * 9.0 + 74.0)
		if f.along("b") > 84.0: hud.met()
		if f.along("b") > 77.0: omen.greet = true                   # the poles bow as he comes
		if omen.walkers.is_empty() and f.along("b") > 84.0 and not hunt.quiet:
			omen.above(4 if Place.web else 8, -11.0)
			_look_up(omen, said)
		if omen.folds < 2 and f.along("b") > 95.0 and said[0]:       # the road is folded: the pole with the rag comes again
			omen.fold()
			safe[0] = 83.0
			at_[0] -= 12.0
			quick(0.75, 0.0, 2.4, func(k: float): Mood.trip = k)
			main.pulse(0.5)
			_again_the_pole(omen)
		if not crossed and f.along("b") > 97.0 and omen.folds > 1 and not hunt.quiet and hunt._left > 3.5:
			crossed = true                                               # over the road, a few metres before him, against the red: how big it is
			var t := create_tween().set_trans(Tween.TRANS_SINE)
			t.tween_method(func(v: float): at_[2] = v, 6.5, -6.5, 2.6)
			for i in 4: get_tree().create_timer(0.5 + 0.45 * i, false).timeout.connect(func(): if scene == me and is_instance_valid(cat): Snd.sfx("cat_tread", cat.global_position, 5))
		if f.along("b") > 102.0: at_[2] = move_toward(at_[2], -2.6 if crossed else 2.6, dt * 0.45)
	_arrived()
	Mood.trip = 0.0
	hunt.end()
	hud.met()
	hud.done("DT_01")
	for a in band: if is_instance_valid(a): create_tween().tween_property(a, "volume_db", 0.0, 1.0)
	Snd.sfx("s_near", cat.global_position, 2)
	p.frozen = true
	await wait(0.9)
	await hud.fade(1, 0.15)
	main.screen.set_shader_parameter("faded", 0.0)
func _look_up(omen: Omen, said: Array) -> void:
	await wait(1.6)
	if not is_instance_valid(omen): return
	p.look_to(omen.lead(), 1.1)
	await until(func(): return not speaking)
	if is_instance_valid(omen): await say("DY_01")
	said[0] = true
func _again_the_pole(omen: Omen) -> void:
	await wait(1.2)
	await until(func(): return not speaking)
	if is_instance_valid(omen): await say("DY_02" if omen.folds == 1 else "DY_03")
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
		{"t": 5.0, "a": Vector3(1.3, 1.3, CAT_Z + 8.5), "b": Vector3(1.3, 1.5, CAT_Z + 6.2), "at": Vector3(-0.2, 0.7, CAT_Z), "fov": 54, "say": "DN_01"},
		{"t": 5.4, "a": Vector3(1.15, 1.35, CAT_Z + 2.7), "b": Vector3(0.9, 1.3, CAT_Z + 2.1), "at": Vector3(-0.05, 1.0, CAT_Z), "fov": 58, "say": "DN_02", "do": func():
			cat.paw = 1.0
			_row[4][0].pose = "bow"
			_row[5][0].pose = "bow"
			Snd.sfx("purr", cat.head_at(), 2)},
		{"t": 5.0, "a": Vector3(0.35, 1.0, CAT_Z + 1.9), "b": Vector3(0.15, 1.15, CAT_Z + 1.35), "at": Vector3(0, 1.25, CAT_Z - 0.3), "fov": 50, "say": "DN_03", "do": func():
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
## Crouched close to a table nobody in the tent can see him.
func _tucked(t: Tent) -> bool:
	if not p._low: return false
	var g := p.global_position
	for z: float in t.data.rows: for x in [-2.3, 2.3]: if maxf(absf(g.x - x) - 0.85, 0.0) + maxf(absf(g.z + z) - 0.85, 0.0) < 0.62: return true
	return absf(g.z + 19.9) < 1.3 and absf(g.x) < 2.2
const CAT_ROUND := [Vector3(0.1, 0, -1.3), Vector3(3.55, 0, -1.3), Vector3(3.55, 0, -16.2), Vector3(0.1, 0, -16.3)]
func _c2_tent() -> void:
	hud.fade(1, 0)
	var t := _tent(8.5)
	t.seat_guests(t, -1)
	_feast_on(t)
	Snd.air({"night_wind": 0.3}, {}, 1.0)
	for q in ["glare_l", "glare_r"]: (t.find(q) as Node3D).visible = false
	hud.fade(0, 1.6)
	hud.hear("DS_02", 4.0)
	await wait(1.4)
	await say("DB_01")
	hud.task(["DT_02"])
	_walk_to([Vector3(0, 0, 4), Vector3(0, 0, -0.6), Vector3(0, 0, -3.4)], "h_intent")
	while p.global_position.z > -2.4: await tick
	_arrived()
	hud.done("DT_02")
	await say("DB_02")
	# every chair, every head, in the same moment
	p.frozen = true
	hunt.begin("rat_gnaw", func(): return Vector3(0, 1, p.global_position.z - 3.0), [], {"manual": true, "kind": "rats", "db": -8.0, "noise": Vector2(4.6, 6.6), "hush": Vector2(2.0, 3.0)})
	var still_ := func(q: bool):
		if not is_instance_valid(t): return
		t.mood = "look" if q else "eat"
		_feast_to(-60.0 if q else 0.0, 0.03 if q else 0.5)
	hunt.turned.connect(still_)
	hunt.flip(true)
	Snd.sfx("s_chairs", Vector3.INF, 3)
	p.shake(0.3)
	hud.need("h_rule2")
	await wait(2.3)
	await say("DN_06")
	hunt.flip(false)
	hunt.manual = false
	hunt._left = 5.5
	p.frozen = false
	p.can_run = false
	p.speed_scale = 0.78
	var safe := [Vector3(0, 0.05, -2.6)]
	hunt.back = func(): p.put(safe[0], 0.0)
	hunt.unseen = func(): return _tucked(t)
	hud.task(["DT_04"])
	_walk_to([Vector3(-0.6, 0, -4.0), Vector3(-3.6, 0, -4.0), Vector3(-3.65, 0, -8.9), Vector3(-3.65, 0, -13.6), Vector3(-3.5, 0, -16.1), Vector3(-0.3, 0, -16.1), Vector3(-0.3, 0, -18.5)], "h_far")
	while p.global_position.z > -6.0: await tick
	hud.met()
	# and now what they are all waiting for: hundreds of shadows, and nothing that throws them
	t.haunt([Vector3(0.1, 0, -18.4), Vector3(0.1, 0, -16.3)] + CAT_ROUND)
	create_tween().tween_property(t, "prowl", 0.93, 2.2)
	hunt.beasts = [t.pack]
	hunt.near = 1.55
	hunt.kind = "swarm"
	hunt.eyes = true
	Snd.src("purr_big", t.pack, Vector3(0, 1, 0), 2.0, 2.4)
	Snd.src("swarm_walk", t.pack, Vector3(0, 0.3, 0), 0.0, 2.2)
	hud.hear("DS_05", 3.5)
	say("DN_07")
	hud.need("h_hide")
	while p.global_position.z > -12.5:
		await tick
		if p.global_position.z < -9.5: safe[0] = Vector3(-3.65, 0.05, -8.9)
	hud.met()
	while p.global_position.z > -17.2: await tick
	safe[0] = Vector3(-0.6, 0.05, -18.5)
	_arrived()
	hint = "h_long"
	spot("frames", Place.box(0, 0.85, -19.5, 1.5, 0.5, 0.5), "take", 1.9)
	await use("frames")
	t.cool("frames")
	busy = true
	p.frozen = true
	hunt.end()
	hunt.turned.disconnect(still_)
	for a in t.get_children(): if a is AudioStreamPlayer3D: a.stop()
	_feast_to(-14.0, 0.8)
	create_tween().tween_property(t, "prowl", 0.0, 1.2)
	await p.look_to(Vector3(0, 1.0, -19.5), 0.6)
	p.zoom(38, 1.0)
	await say("DN_08")
	await say("DN_09")
	p.zoom(62, 0.4)
	for q in ["tent_photo_l", "tent_photo_r"]: (t.find(q) as Node3D).visible = false
	Snd.sfx("pick_up")
	hud.done("DT_04")
	p.frozen = false
	busy = false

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
	for q in ["glare_l", "glare_r", "tent_photo_l", "tent_photo_r"]: (t.find(q) as Node3D).visible = false
	t.mood = "still"
	_feast_to(-60.0, 0.03)
	await wait(0.7)
	Snd.sfx("s_dark", Vector3.INF, 2)
	t.power = 0.0
	Snd.hold_breath(0.0, 0.05)
	await wait(2.0)
	Snd.sfx("breath_ear", p.cam.global_position + p.global_basis.x * 0.3, 3)
	await say("DC_02")
	await say("DC_03")
	await say("DC_04")
	# they are behind him. He must not move, and he may not turn
	t.haunt([])
	t.mood = "dark"
	t.prowl = 0.0
	t.woken = 0.0
	t.pack.position = Vector3(0.3, 0, -15.0)
	hunt.begin("purr_big", t.pack, [t.pack], {"manual": true, "kind": "swarm", "eyes": false, "grace": 0.9})
	hunt.back = func(): p.put(Vector3(0.3, 0.05, -18.5), 0.0)
	hunt.flip(true)
	hud.need("h_rule2")
	busy = false
	p.frozen = false
	for i in 6:                                                         # soft steps, and each time as many eyes again, on the cloth, on the roof, nearer
		await wait(0.72)
		while hunt.dying: await tick
		Snd.sfx("cat_tread", Vector3(-3.0 + 1.2 * i, 0.5, -12.0 - 1.1 * i), 4 + i)
		create_tween().tween_property(t, "woken", (i + 1) / 6.0, 0.45)
		if i == 3: Snd.sfx("s_eyes_open", Vector3.INF, 0)
	Snd.sfx("nose", p.cam.global_position + p.global_basis.z * 0.5, 8, 0.5)
	await wait(1.7)
	while hunt.dying: await tick
	hunt.end()
	hud.met()
	busy = true
	p.frozen = true
	p.look_to(Vector3(0.2, 1.3, -12.0), 0.5)                             # he turns round after all
	await wait(0.6)
	t.prowl = 0.95
	t.power = 0.8
	Snd.sfx("s_swarm", Vector3.INF, 2)
	p.shake(0.8)
	main.pulse(1.0)
	await wait(0.8)
	t.mood = "still"
	t.rush = 1.0
	say("DC_11")
	await p.look_to(Vector3(2.6, 1.2, -20.6), 0.35)
	busy = false
	p.frozen = false
	p.can_run = true
	p.speed_scale = 1.0
	hud.need("h_flee")
	fleeing = true
	var mine := t.lamp(Vector3(2.9, 1.5, -21.0), Color(1.0, 0.50, 0.30), 1.6, 5.0, false)
	_walk_to([Vector3(2.15, 0, -18.7), Vector3(2.6, 0, -20.3), Vector3(3.15, 0, -21.4), Vector3(3.15, 0, -23.4)], "h_flee")
	var left := 7.0
	while p.global_position.z > -22.4:
		left -= await tick
		mine.light_energy = 1.6 * (0.85 + 0.15 * sin(left * 11.0))
		if left < 0.0:
			await _dragged(func(d: float) -> Array: return [p.global_position + Vector3(0, 0, minf(d, 6.0)), Vector3(0, 0, -1)], t.shades, "d_swarm")
			p.put(Vector3(0.3, 0.05, -18.5), PI)
			left = 9.0
	fleeing = false
	_arrived()
	hud.met()
	busy = true
	p.frozen = true
	await hud.fade(1, 0.05)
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
	var band: Array = []
	for n_ in ["maze_drum", "maze_horn", "maze_cry"]: band.append(_layer(n_, m))
	var feet := Snd.src("swarm_run", m, Vector3.ZERO, 0.0, 3.0)
	var at_ := [0, false]                                             # a stroke is whole; he went through a wrong black cloth
	m.wrote.connect(func(n_: int): at_[0] = n_)
	m.strayed.connect(func(): at_[1] = true)
	var told := false
	var beat := 0.0
	p.frozen = false
	p.can_run = true
	p.speed_scale = 1.0
	fleeing = true
	m.gap = 11.0
	m.begin_again()
	m.running = true
	_walk_to(m.rest(), "h_maze")
	while true:
		var dt: float = await tick
		if route.is_empty(): route = m.rest()
		var close := 1.0 - clampf((m.behind - 1.0) / (m.gap - 2.0), 0.0, 1.0)
		var rise := m.now / 17.0                                     # with every stroke the burial is in more of a hurry
		for i in 3: if is_instance_valid(band[i]): band[i].volume_db = move_toward(band[i].volume_db, Snd._list[["maze_drum", "maze_horn", "maze_cry"][i]].db + lerpf(-5.0, 2.5, rise) + [0.0, lerpf(-7.0, 0.0, maxf(close, rise * 0.7)), lerpf(-34.0, 1.0, maxf(smoothstep(0.25, 0.9, close), rise * 0.75))][i], dt * 22.0)
		for a in band: if is_instance_valid(a): a.pitch_scale = move_toward(a.pitch_scale, 1.0 + 0.10 * close + 0.07 * rise, dt * 0.05)
		if is_instance_valid(feet) and not m._trail.is_empty(): feet.global_position = m.trail_at(m.behind + 0.5)[0] + Vector3.UP * 0.5
		Mood.trip = move_toward(Mood.trip, 0.22 * close, dt * 0.4)
		beat -= dt
		if close > 0.45 and beat < 0.0:
			beat = lerpf(0.95, 0.42, close)
			main.pulse(0.55 * close)
			if close > 0.7: p.shake(0.10)
		if m.lost > 7.0 and not told:
			told = true
			say("DM_05")
		if m.behind < 0.75:
			for a in band: if is_instance_valid(a): create_tween().tween_property(a, "volume_db", -60.0, 0.10)
			hunt.deaths += 1
			await _dragged(m.trail_at, m.shades, "d_maze", m)
			m.gap = minf(17.0, 11.0 + 1.5 * hunt.deaths)
			m.ease_ = pow(0.85, hunt.deaths)
			m.sure = minf(1.0, hunt.deaths * 0.5)
			m.begin_again()
			p.put(m.spot(0, 0.3) + Vector3.UP * 0.05, m.yaw_of(0, 0.0))
			at_[0] = 0                                           # not a new list: the signals write into this one
			at_[1] = false
			told = false
			hud.fade(0, 0.4)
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
	await _written(m, band, feet)
func _layer(n_: String, to: Node) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	a.stream = Snd.stream(n_)
	a.stream.loop = true
	a.bus = "Music"
	a.volume_db = -50.0
	to.add_child(a)
	a.play()
	return a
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
func _dragged(path: Callable, ring: Shades, text: String, m: Maze = null) -> void:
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
	var n_ := ring.multimesh.instance_count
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
		ring.lay(i, at_, Vector3.LEFT, Vector3.FORWARD, g.randf_range(1.8, 3.4))
		ring.be(i, [Shades.LOOK, Shades.SIT, Shades.FACE][i % 3], g.randf(), 1.0, 0.95)
	main.fine(true)
	Snd.sfx("s_written", Vector3.INF, 0)
	hud.fade(0, 0.7)
	var end_ := m.spot(17, 7.0)
	await cut([{"a": end_ + Vector3(0, 3.0, 0.3), "b": Vector3(0.3, 44.0, 0.9), "at": end_, "to": Vector3(0.3, 0.0, 0.0), "t": 6.5, "say": "DM_04"},
		{"a": Vector3(0.3, 44.0, 0.9), "b": Vector3(0.3, 46.0, 0.9), "at": Vector3(0.3, 0, 0), "t": 2.2}])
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
	Snd.sfx("claws_wood", at_, 5)
	var e := spot("brace", AABB(at_ - Vector3(0.45, 0.45, 0.45), Vector3(0.9, 0.9, 0.9)), "bar", 1.5)
	e["name"] = n(node)
	hint = "h_brace"
	hud.need("h_brace")
	var in_ := [false]
	step = "brace"
	on("brace", func():
		in_[0] = true
		off("brace"))
	var left := secs
	var knock := 1.2
	while not in_[0]:
		var dt: float = await tick
		left -= dt
		knock -= dt
		if knock <= 0.0:
			knock = lerpf(0.8, 2.6, clampf(left / secs, 0.0, 1.0))
			Snd.sfx("door_bends", at_, lerpf(6.0, 1.0, left / secs))
			if left < secs * 0.5: p.shake(0.12)
			h.glow = 1.8
			glide(h, "glow", 1.0, 0.5)
		if left <= 0.0:
			off("brace")
			hunt.deaths += 1
			await _death("cat")
			p.put(Vector3(0, 0.17, -2.9), 0.0)
			left = secs + 3.0 * hunt.deaths
			on("brace", func():
				in_[0] = true
				off("brace"))
			e = spot("brace", AABB(at_ - Vector3(0.45, 0.45, 0.45), Vector3(0.9, 0.9, 0.9)), "bar", 1.5)
			e["name"] = n(node)
	step = ""
	hint = ""
	hud.met()
	var b := h.find(node)
	b.transform = b.get_meta("home")
	h.barred[where] = true
	Snd.sfx("bar_in", at_, 4)
	p.shake(0.2)
func _c2_held() -> void:
	hud.fade(1, 0)
	var h := _home2(false)
	p.sit(Vector3(-0.72, 0.42, -3.55), PI, false, 1.2, 0.0)
	h.moon = 0.55
	h.leak = Color(0.95, 0.72, 0.16)
	h.red.light_color = Color(0.95, 0.74, 0.25)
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
	# it goes once round the house: its light comes in at every crack
	p.frozen = true
	h.glow = 1.3
	var tread := [true]
	var walk_ := func():
		while tread[0] and scene == "c2_held":
			Snd.sfx("cat_tread", h.band_place, 7, 0.85)
			await wait(0.62)
	walk_.call()
	var breath_ := Snd.src("breath_big", h, Vector3(0, 1, 2), 4.0, 2.6)
	var go_ := func(a: float, b: float, sec: float): await quick(a, b, sec, func(u: float):
		h.band_place = House.on_round(u)
		if is_instance_valid(breath_): breath_.global_position = h.band_place + Vector3.UP)
	p.look_to(Vector3(0, 1.2, 0), 0.8)
	go_.call(0.05, 0.62, 5.5)
	await wait(1.4)
	await say("DN_10")
	p.look_to(Vector3(4.6, 1.3, -3.7), 1.2)
	await wait(1.5)
	await say("DN_11")
	tread[0] = false
	hud.task(["DT_20"])
	p.frozen = false
	p.can_run = true
	await _brace(h, "win0", Vector3(-3.4, 1.15, -0.25), 13.0)
	tread[0] = true
	walk_.call()
	await go_.call(0.95, 0.42, 3.2)
	tread[0] = false
	await _brace(h, "side", Vector3(4.45, 1.0, -3.72), 11.0)
	# a paw, where the bar is not quite home
	p.frozen = true
	busy = true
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
	await say("DN_12")
	tread[0] = true
	walk_.call()
	await go_.call(0.42, 0.06, 2.8)
	tread[0] = false
	await _brace(h, "front", Vector3(0, 1.1, -0.22), 9.5)
	# then nothing. It looks in
	hud.done("DT_20")
	hunt.begin("purr_big", func(): return Vector3(0, 1.4, 1.0), [], {"manual": true, "kind": "cat", "eyes": false, "grace": 0.9})
	hunt.back = func(): p.put(Vector3(0, 0.17, -1.4), 0.0)
	hunt.flip(true)
	h.band_place = Vector3(0, 1.5, 0.75)
	hud.need("h_rule2")
	await wait(1.0)
	h.glow = 2.6
	for i in 2:
		Snd.sfx("nose", Vector3(0, 1.3, 0.2), 6, 0.5)
		await wait(1.9)
		while hunt.dying: await tick
	hunt.end()
	hud.met()
	h.glow = 0.0
	await wait(0.6)
	Snd.sfx("roof_tread", Vector3(0, 3.0, -1.0), 6)
	p.look_to(Vector3(0.2, 3.4, -2.4), 1.0)
	await wait(0.9)
	Snd.sfx("roof_tread", Vector3(0.4, 3.2, -2.6), 6)
	await say("DN_13")
	await say("DD_12")
	if is_instance_valid(breath_): breath_.queue_free()

# ---------- 25. fourteen letters ----------
## It walks about over the tiles. While it walks he may walk; when it stands it listens down into the room, and looks for light.
func _roof(h: House) -> void:
	var at_ := [Vector3(0.5, 3.3, -2.5)]
	hunt.begin("purr_big", func(): return at_[0], [], {"kind": "cat", "db": -4.0, "noise": Vector2(3.4, 5.4), "hush": Vector2(2.2, 3.2), "first": 2.6, "above": true})
	hunt.back = func(): pass
	var me := scene
	var t := 0.0
	var dust := h.particles(Color(0.7, 0.6, 0.45, 0.5), 14, 1.1, Vector3.ZERO, Vector3(0.25, 0.02, 0.25), 0.012, true)
	while scene == me and hunt.on and is_instance_valid(h):
		var dt: float = await tick
		if hunt.quiet or hunt.dying or hunt.held_up(): continue
		t += dt
		var want := p.global_position + Vector3(1.3 * sin(t * 0.31), 0, 1.0 * cos(t * 0.23))
		at_[0] = at_[0].move_toward(Vector3(want.x, 3.3, clampf(want.z, -4.8, -0.6)), dt * 1.1)
		if is_instance_valid(dust): dust.global_position = at_[0] + Vector3.DOWN * 0.5
		if fmod(t, 0.74) < dt:
			Snd.sfx("roof_tread", at_[0], 4)
			if int(t / 0.74) % 3 == 0: Snd.sfx("grit", at_[0] + Vector3.DOWN * 1.6, 2)
	if is_instance_valid(dust): dust.queue_free()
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
	_roof(h)
	p.can_run = false
	p.speed_scale = 0.72
	hud.need("h_hood")
	get_tree().create_timer(9.0, false).timeout.connect(func(): if scene == "c2_letters": hud.met())
	hunt.back = func(): p.put(Vector3(-0.9, 0.17, -3.6), PI / 2)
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
	hunt._left = 1.6                                                    # half-way across the room it stands still above him
	# two: the cradle
	hunt.back = func(): p.put(Vector3(-1.0, 0.17, -3.6), PI)
	hud.add_task("DT_10")
	hint = "n_x_cradle"
	var nest := h.find("cradle")
	var rock := func():
		var t := 0.0
		while scene == "c2_letters" and is_instance_valid(nest) and t < 90.0:
			t += await tick
			if is_instance_valid(nest): nest.rotation.z = 0.10 * sin(t * 1.9) * (0.0 if hunt.quiet else 1.0)
	rock.call()
	spot("x_cradle", Place.box(-2.55, 0.80, -2.05, 0.9, 0.5, 0.7), "look", 1.7)
	await use("x_cradle")
	h.cool("x_cradle")
	busy = true
	await inspect("l09_item", ["DE_15", "DE_16"], -1, "paper_small")
	hud.done("DT_10")
	await _film_child(h)
	busy = false
	hunt._left = 1.6                                                    # half-way across the room it stands still above him
	# three: where she sat and wrote
	hunt.back = func(): p.put(Vector3(-0.9, 0.17, -1.5), -PI / 2)
	hud.add_task("DT_11")
	hint = "h_table"
	var last := prop("l14_item", Vector3(1.28, 0.935, -1.98), 0.4, "letters", "read_")
	last.rotation = Vector3(-PI / 2, 0.4, 0)
	await use("letters")
	h.cool("letters")
	last.queue_free()
	busy = true
	hunt.end()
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
		{"t": 4.0, "a": Vector3(1.5, 1.7, -0.9), "b": Vector3(1.1, 1.55, -1.1), "at": Vector3(-0.4, 0.6, -3.2), "fov": 52, "say": "DN_14"},
		{"t": 3.6, "a": Vector3(-1.2, 0.75, -3.9), "b": Vector3(-1.1, 0.8, -3.8), "at": Vector3(0.9, 1.25, -3.2), "fov": 50, "say": "DE_10", "do": func():
			dad.pose = "reach"
			Snd.sfx("thud", Vector3(0, 1, -3), 3, 1.1)},
		{"t": 4.2, "a": Vector3(0.35, 0.9, -2.0), "b": Vector3(0.0, 0.62, -2.5), "at": Vector3(-0.15, 0.2, -3.0), "fov": 44, "say": "DE_13", "do": func():
			dad.pose = "crouch"
			dad.watch = null
			Snd.sfx("page", Vector3(0, 0.3, -3), 2)}])
	await hud.fade(1, 0.2)
	_now(h, n_)
	hud.fade(0, 0.4)
## Film 3: the one who is not counted.
func _film_child(h: House) -> void:
	await hud.fade(1, 0.25)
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
		{"t": 4.4, "a": Vector3(-1.95, 1.5, -0.55), "b": Vector3(-2.0, 1.35, -0.75), "at": Vector3(-2.7, 0.7, -2.1), "fov": 56, "say": "DN_15"},
		{"t": 4.6, "a": Vector3(-2.15, 0.62, -1.55), "b": Vector3(-2.15, 0.56, -1.75), "at": Vector3(-2.15, 0.45, -2.6), "fov": 54, "say": "DN_16", "do": func():
			coc.watch_at = Vector3(-2.6, 0.7, -1.5)
			Snd.sfx("nose", Vector3(-2.15, 0.5, -2.5), 3, 1.2)}])
	await hud.fade(1, 0.2)
	_now(h, n_)
	hud.fade(0, 0.4)
## Film 4: who wrote.
func _film_writer(h: House) -> void:
	await hud.fade(1, 0.25)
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
		{"t": 4.2, "a": Vector3(-0.35, 1.45, -1.25), "b": Vector3(-0.15, 1.4, -1.45), "at": Vector3(0.75, 1.02, -2.6), "fov": 54, "say": "DN_17", "run": func(k: float, dt: float):
			cat.paw = 0.75 + 0.2 * sin(k * 40.0)
			if fmod(k * 4.2, 0.9) < dt: Snd.sfx("pencil", Vector3(0.95, 1.0, -2.0), 3)},
		{"t": 4.2, "a": Vector3(0.95, 1.30, -1.42), "b": Vector3(0.95, 1.22, -1.55), "at": Vector3(0.90, 1.02, -2.1), "fov": 58, "say": "DN_18", "run": func(k: float, _dt: float): cat.paw = 0.75 + 0.2 * sin(k * 40.0)},
		{"t": 2.6, "a": Vector3(0.80, 1.28, -1.75), "b": Vector3(0.76, 1.28, -2.05), "at": Vector3(0.72, 1.20, -2.9), "fov": 34, "do": func():
			cat.paw = 0.2
			cat.watch_at = Vector3(0.78, 1.28, -1.6)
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
	await inspect("backong_item", ["DG_03"])
	await _film_word(h)
	busy = false
	p.frozen = false
func _scratch_on(h: House) -> void:
	var z := -1.0
	while scene == "c2_marks" and z > -4.6 and is_instance_valid(h):
		Snd.sfx("claws_wood", Vector3(-1.5, 0.8, z), -2)
		z -= 0.9
		await wait(1.5)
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
	hud.fade(0, 0.4)
	await cut([
		{"t": 4.6, "a": Vector3(-0.9, 1.6, -0.5), "b": Vector3(-0.5, 1.5, -0.8), "at": Vector3(0.9, 1.1, -2.6), "fov": 54, "say": "DN_19", "do": func(): Snd.sfx("pencil", Vector3(0.9, 1, -2.2), 2)},
		{"t": 4.6, "a": Vector3(0.75, 1.45, -1.55), "b": Vector3(0.85, 1.35, -1.75), "at": Vector3(0.92, 0.95, -2.2), "fov": 46, "say": "DN_20", "do": func(): Snd.sfx("ink" if Snd.has("ink") else "page", Vector3(0.9, 1, -2.2), 2)},
		{"t": 5.6, "a": Vector3(0.6, 1.1, -2.2), "b": Vector3(0.3, 0.9, -1.9), "at": Vector3(-0.3, 0.45, -0.7), "fov": 56, "say": "DG_05", "do": func():
			paper_.position.z = -0.42
			for c in cats: c.watch_at = Vector3(0.9, 1.3, -2.7)},
		{"t": 3.4, "a": Vector3(0.2, 0.8, -1.9), "b": Vector3(0.0, 0.7, -1.6), "at": Vector3(-0.2, 0.4, -0.7), "fov": 48, "say": "DG_06", "do": func():
			main.screen.set_shader_parameter("ink", 1.0)
			for c in cats:
				c.watch_at = Vector3(0.1, 0.8, -1.8)
				c.visible = c == cats[0]                                # one got away
			Snd.sfx("earth", Vector3(0, 0.3, -0.8), 3)}])
	await hud.fade(1, 0.2)
	paper_.queue_free()
	main.screen.set_shader_parameter("ink", 0.0)
	h.vis("lamp_table", false)
	_now(h, n_)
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

# ---------- 27. four names ----------
const CORNERS := [["DG_13", "DG_V", ["DG_T", "DG_V", "DG_M"], Vector3(3.35, 0.17, -2.9)], ["DG_15", "DG_M", ["DG_M", "DG_V", "DG_N"], Vector3(-0.3, 0.17, -0.75)], ["DG_14", "DG_T", ["DG_N", "DG_M", "DG_T"], Vector3(-1.25, 0.17, -2.6)], ["DG_16", "DG_N", ["DG_V", "DG_N", "DG_T"], Vector3(0.0, 0.17, -4.0)]]
## Where the cat walks meanwhile: always on the other side of the table from the corner he has to reach.
const HERS := [[Vector3(-0.55, 0.15, -1.2), Vector3(0.6, 0.15, -0.95)], [Vector3(-0.5, 0.15, -3.5), Vector3(1.5, 0.15, -3.65)], [Vector3(2.45, 0.15, -3.6), Vector3(2.45, 0.15, -1.2)], [Vector3(2.45, 0.15, -1.15), Vector3(0.9, 0.15, -0.95)]]
func _c2_names() -> void:
	var fresh := not room is House
	if fresh: hud.fade(1, 0)
	var h := _home2(false)
	lamp_up(true)
	h.held.set_meta("e", 1.5)
	h.vis("scratches", true)
	if fresh:
		p.put(Vector3(0, 0.17, -3.9), 0.0)
		hud.fade(0, 1.2)
	busy = true
	p.frozen = true
	p.look_to(Vector3(0, 1.45, -5.2), 0.5)
	await inspect("idbo_item", ["DG_08"], -1, "paper_small")
	await inspect("idme_item", ["DG_09", "DG_10"], -1, "paper_small")
	# the bar slides out of the front door by itself
	Snd.hold_breath(0.0, 0.2)
	await wait(0.9)
	h.bar("front", false)
	p.look_to(Vector3(0, 1.2, 0), 1.1)
	await wait(1.2)
	h.moon = 1.0
	await h.door("front", true, 1.8)
	var cat := Beast.make("cat", 1.22)
	h.add_child(cat)
	cat.black(true)
	cat.position = Vector3(0.1, 0, 2.9)
	cat.rotation.y = PI
	cat.watch = p
	cat.stepped.connect(func(_q: float): Snd.sfx("cat_tread", cat.global_position, 2))
	p.zoom(46, 1.4)
	await wait(1.5)
	await cat.go([Vector3(0.05, 0.10, 0.1), Vector3(0.0, 0.15, -1.0)], 1.0, "stalk")
	p.zoom(62, 0.6)
	h.door("front", false, 0.5)
	cat.black(false)
	hunt.begin("purr_big", cat, [cat], {"manual": true, "kind": "cat", "near": 0.95, "db": 2.0, "noise": Vector2(4.6, 7.0), "hush": Vector2(2.0, 2.8)})
	var at_ := [0]
	hunt.back = func():
		p.put(Vector3(0, 0.17, -4.05) if at_[0] == 0 else CORNERS[at_[0] - 1][3], 0.0)
		cat.global_position = HERS[at_[0]][-1]
	hunt.flip(true)
	await say("DN_21")
	hud.task(["DT_21"])
	hud.need("h_names")
	hunt.flip(false)
	cat.patrol(HERS[0], 0.72, "stalk")
	hunt.manual = false
	hunt._left = 6.0
	p.frozen = false
	p.can_run = false
	p.speed_scale = 0.72
	busy = false
	var wrong := 0
	for i in 4:
		var c: Array = CORNERS[i]
		at_[0] = i
		if i > 0:                                                        # the flame ducks, and when it stands again the cat is somewhere else
			_dim(0.0)
			Snd.sfx("blow", p.cam.global_position, -8)
			await wait(0.45)
			cat.stop()
			cat.global_position = HERS[i][0]
			cat.hold = hunt.quiet
			cat.patrol(HERS[i], 0.72, "stalk")
			Snd.sfx("cat_tread", cat.global_position, 5)
			await wait(0.25)
			_dim(1.5)
		var names: Array = c[2].duplicate()
		while true:
			hint = "h_names"
			spot("corner", Place.box(c[3].x, 0.45, c[3].z, 0.7, 0.9, 0.7), "call", 1.35)["name"] = Lang.UI["n_corner_%d" % i]
			var glow_ := h.lamp(Vector3(c[3].x, 0.35, c[3].z), Color(0.55, 0.72, 1.0), 0.55, 1.5, false)
			await use("corner")
			h.cool("corner")
			glow_.queue_free()
			hint = ""
			busy = true
			p.frozen = true
			hud.met()
			await say(c[0])
			var pick := await choose(names)
			p.frozen = false
			busy = false
			if pick == c[1]: break
			wrong += 1
			names.erase(pick)
			await hunt._die()
			hunt.deaths -= 1                                            # that was the name, not his feet
			say("DG_20")
		# its name is said: one shadow less on the wall, and the big one is smaller
		Snd.sfx("purr", c[3] + Vector3.UP * 0.4, 4)
		main.warm()
		create_tween().tween_property(cat, "scale", Vector3.ONE * (1.22 - 0.07 * (i + 1)), 1.2)
	Save.story.answers["c2_names"] = wrong
	Save.write()
	hunt.end()
	busy = true
	p.frozen = true
	p.speed_scale = 1.0
	cat.stop()
	cat.pose = "sit"
	Snd.silence(0.3)
	cat.watch = p
	await p.look_to(cat.head_at(), 0.9)
	await say("DG_21")
	await say("DG_22")
	# it has what it wanted
	cat.pose = "stalk"
	var near_ := p.global_position + (cat.global_position - p.global_position).normalized() * 1.75
	cat.face_to(p.global_position, 0.4)
	cat.go([Vector3(near_.x, 0.15, near_.z)], 0.5, "stalk")
	Snd.sfx("breath_big", cat.head_at(), 4)
	p.look_to(Vector3(near_.x, 1.35, near_.z), 1.0)
	await wait(1.7)
	cat.paw = 1.0
	await wait(0.9)
	_dim(0.0)
	h.moon = 0.0
	Snd.sfx("blow", p.cam.global_position, 2)
	await wait(1.3)
	Snd.sfx("breath_ear", p.cam.global_position + p.cam.global_basis.z * -0.3, 4, 0.7)
	main.warm()
	await wait(1.8)
	cat.queue_free()
	lamp_up(false)
	h.vis("lamp_table", false)
	await _taken(h)
	Save.story.answers["chapter2"] = "done"
	Save.write()
	busy = false
	await card("DL_01", "DL_02", 4.0)
	Save.reach("")
	main.menu.home()
## A weight on his chest, the floor stands up; out over the threshold, and something small comes after him.
func _taken(h: House) -> void:
	h.vis("scratches", false)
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
			small.watch = p
			small.pose = "run"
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
