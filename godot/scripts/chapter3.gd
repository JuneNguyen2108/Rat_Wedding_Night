class_name Chapter3 extends Chapter2
## Chapter 3, "Con Chuột Đuôi Cụt / The Rat With Half a Tail" (docs/2027-01-02-chapter3-design.md). Seven nights earlier, and he is the rat who carried the letter.
## What shut eyes are for him: he smells. Every scene has its own task, and none of them is standing still.
const CH3 := ["c3_bowl", "c3_village", "c3_paw", "c3_letter", "c3_roof", "c3_moon"]
const SMELL := {"glow": Color(0.050, 0.034, 0.016), "amb": Color(0.62, 0.44, 0.24), "near": 3.0, "far": 30.0}
const INK := Color(0.92, 0.62, 0.26)
func order() -> Array: return ORDER + WAY + CH1 + CH2 + CH3

# ---------- running, as a rat: the music of the place itself gets its second and third layer ----------
func flight_music(on_: bool) -> void:
	if scene.begins_with("c3"): Snd.tension(0.5 if on_ else 0.0)
	else: super(on_)
func flight(near_: float, dt: float) -> void:
	if not scene.begins_with("c3"):
		super(near_, dt)
		return
	Snd.tension(0.5 + 0.5 * near_)
	main.screen.set_shader_parameter("flee", 0.30 + 0.70 * near_)
# ---------- his body ----------
## size: 1 in the burrow (one metre is 16 cm), 0.26 in the rooms of the people
func _rat(size: float) -> void:
	p.small(1.12 * size, 1.25 * size, 0.30 * size if size > 0.5 else 0.10)
	p.speed_scale = 1.15 if size > 0.5 else 0.82
	has_phone = false
	if main.body: main.body.visible = false
	Paws.on(p)
func _burrow() -> Burrow:
	if room is Burrow:
		for e in room.things.duplicate(): if e.has("id"): room.cool(e.id)
		return room
	return main.open("burrow")
func _nose(o := {}) -> Node3D: return lids.begin(room, SMELL.merged(o, true))
func _wisp(points: Array, kind: String, strong := 1.0, size := 0.34, every := 0.38) -> Scent: return Scent.trail(lids.ghosts, points, kind, strong, size, every)
func _sign(k: String, seconds := 2.4) -> void:
	hud.big.text = ""
	hud.small.text = Lang.ui(k)
	hud.small.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(hud.small, "modulate:a", 1.0, 0.5)
	await wait(seconds)
	hud.small.text = ""
	hud.small.modulate.a = 1.0

# ---------- 28. the bowl of cold rice ----------
func _c3_bowl() -> void:
	hud.fade(1, 0)
	p.frozen = true
	await card("DL_01", "DL_02", 3.6)
	var b := _burrow()
	_rat(1.0)
	Mood.night = 0.7
	p.put(Vector3(60.6, 0.05, -0.7), 2.5)
	Snd.beds({"under_floor": 1.0}, 2.0)
	Snd.music("rat_home", 3.0)
	_sign("t_week", 3.0)
	await say("R1_01")
	hud.fade(0, 2.0)
	p.look_to(Vector3(60, 0.5, 2.2), 0.1)
	await wait(1.0)
	await say("R1_02")
	_nose({"near": 4.0, "far": 24.0})
	p.frozen = false
	for q in [["spring", b.at("trap_spring"), "R1_03"], ["button", b.at("old_button"), "R1_04"]]:
		spot(q[0], Place.box(q[1].x, 0.0, q[1].z, 0.7, 0.7, 0.7), "look", 1.6)
		on(q[0], func():
			off(q[0])
			Snd.sfx("pick_up", q[1], -4)
			await say(q[2]))
	hud.task(["RT_01"])
	_wisp([Vector3(60.4, 0.35, 0.3), Vector3(60.0, 0.4, 1.4), Vector3(60, 0.5, 2.6), Vector3(60, 0.9, 4.0)], "rice", 1.2)
	hint = "h_smell"
	var t := 0.0
	while t < 14.0 and not lids.shut and (wants("spring") or wants("button")): t += await tick
	hint = ""
	await shut_eyes("h_smell", 25.0)
	Snd.sfx("nose", Vector3.INF, 0)
	await say("R1_05")
	hud.help("h_trail", 9.0)
	_walk_to([Vector3(60.1, 0, 0.6), Vector3(60, 0, 1.55)], "h_trail")
	await until(func(): return p.global_position.z > 1.25 and absf(p.global_position.x - 60.0) < 0.8)
	_arrived()
	off("spring")
	off("button")
	p.frozen = true
	await hud.fade(1, 0.5)
	await _three_smells()

func _three_smells() -> void:
	var h := _house("night")
	_rat(0.26)
	h.moon = 1.0
	h.bar("front", false, false)
	h.door("front", true, 0.0, "")
	p.put(Vector3(0.0, 0.17, -4.55), PI)
	Mood.night = 0.75
	Snd.beds({"night_house": 0.6}, 1.0)
	Snd.music("lua", 2.5)
	_nose({"near": 2.4, "far": 14.0})
	var ink := {"near": 5.0, "far": 16.0, "ink": INK}
	# the smell of people who have gone: they are still where they used to be
	var ba := lids.ghost("luot", Vector3(0.0, 0.15, -3.55), PI, "cook", 0.94, ink)
	var table := [["dad", Vector3(0.92, 0.15, -1.42), PI, 1.0], ["mum", Vector3(0.22, 0.15, -2.15), PI / 2, 1.0], ["thom", Vector3(1.62, 0.15, -2.15), -PI / 2, 0.92], ["kid", Vector3(0.92, 0.15, -2.88), 0.0, 1.0]]
	var family: Array = []
	for q in table: family.append(lids.ghost(q[0], q[1], q[2], "sit", q[3], ink))
	var mum := lids.ghost("mum", Vector3(-2.35, 0.15, -3.5), 0.7, "write", 1.0, ink)
	for g in [ba] + family + [mum]: Lids.tune(g, "show", 0.0)
	var stops := [[Vector3(0.15, 0.17, -4.28), [ba], ["R1_07", "R1_08"], [Vector3(0, 0.25, -4.6), Vector3(0.1, 0.25, -4.2)]],
		[Vector3(0.55, 0.17, -2.95), family, ["R1_09", "R1_10"], [Vector3(0.1, 0.25, -4.2), Vector3(0.45, 0.25, -3.5), Vector3(0.6, 0.25, -2.7)]],
		[Vector3(-1.75, 0.17, -3.15), [mum], ["R1_11"], [Vector3(0.5, 0.25, -2.9), Vector3(-0.6, 0.25, -2.6), Vector3(-1.9, 0.3, -3.1)]]]
	hud.task(["RT_02"])
	hud.fade(0, 1.0)
	p.frozen = false
	for i in 3:
		var s: Array = stops[i]
		var w := _wisp(s[3], "rice", 1.3, 0.10, 0.10)
		for g in s[1]: for m in g.get_meta("ink"): create_tween().tween_property(m, "shader_parameter/show", 0.30, 1.5)
		_walk_to([s[0]], "h_trail")
		await until(func(): return Vector2(p.global_position.x - s[0].x, p.global_position.z - s[0].z).length() < 0.55)
		_arrived()
		await shut_eyes("h_smell", 20.0)
		busy = true
		p.frozen = true
		p.look_to(s[1][0].global_position + Vector3.UP * (1.1 if i < 2 else 0.95), 0.9)
		if i == 2: p.zoom(88, 0.9)
		Snd.sfx("nose", Vector3.INF, -2)
		for g in s[1]: for m in g.get_meta("ink"): create_tween().tween_property(m, "shader_parameter/show", 0.72, 1.0)
		main.warm()
		if i == 2: Snd.sfx("pencil", Vector3(-2.2, 0.8, -3.3), -4)
		for l in s[2]: await say(l)
		for g in s[1]: for m in g.get_meta("ink"): create_tween().tween_property(m, "shader_parameter/show", 0.0, 1.6)
		w.queue_free()
		if i == 2: p.zoom(62, 0.8)
		p.frozen = false
		busy = false
	hud.done("RT_02")
	hud.add_task("RT_03")
	_wisp([Vector3(-1.6, 0.25, -3.2), Vector3(-0.2, 0.25, -4.1), Vector3(0.62, 0.3, -4.68), Vector3(0.62, 1.3, -4.70)], "rice", 1.3, 0.10, 0.10)
	if lids.shut: hud.help("h_trail", 6.0)
	_walk_to([Vector3(-0.6, 0.17, -3.9), Vector3(0.55, 0.17, -4.45)], "h_trail")
	await until(func(): return Vector2(p.global_position.x - 0.60, p.global_position.z + 4.50).length() < 0.52)
	_arrived()
	if lids.shut: lids.put(false)
	lids.on = false
	await _climb_altar()
	var bowl := prop("coldbowl_item", Vector3(0.24, 1.30, -4.92), 0.0)
	await p.look_to(bowl.global_position + Vector3.UP * 0.03, 0.7)
	Snd.music("", 2.0)
	await say("R1_12")
	await say("R1_13")
	Snd.sfx("tails", Vector3(0, -1, 2), -6)
	p.shake(0.25)
	await wait(0.9)
	Snd.sfx("tails", Vector3(0, -1, 2), -4)
	p.shake(0.3)
	await say("R1_14")
	await hud.fade(1, 0.8)
	Save.story.answers["c3_bowl"] = "seen"
func _climb_altar() -> void:
	p.frozen = true
	await p.look_to(Vector3(0.66, 0.9, -4.86), 0.4)
	p.frozen = false
	hud.need("h_rail3")
	along = 0.0
	await rail([Vector3(0.66, 0.17, -4.66), Vector3(0.66, 1.16, -4.69), Vector3(0.62, 1.32, -4.80), Vector3(0.42, 1.30, -4.92)], 0.62, "h_rail3", Callable(), "scurry", 0.22)
	hud.met()
	p.frozen = true

## He holds on somewhere high: he can look and reach, and cannot fall.
func _hang(id: String) -> void:
	p.frozen = false
	p.set_physics_process(false)
	var hit := [false]
	step = id
	on(id, func(): hit[0] = true)
	while not hit[0]:
		await tick
		p._aim()
	off(id)
	step = ""
	p.frozen = true
	p.set_physics_process(true)

# ---------- 29. three hundred tails ----------
const SEATS := [[-2.7, -11.6], [-1.5, -12.2], [1.6, -11.8], [2.8, -12.4], [-2.6, -14.0], [-1.3, -14.6], [1.3, -14.2], [2.6, -14.9], [-2.9, -16.7], [-1.5, -17.2], [1.5, -16.8], [2.9, -17.4], [-2.5, -19.4], [-1.2, -20.0], [1.4, -19.6], [2.6, -20.2], [-5.6, -11.0], [5.4, -11.4], [-5.9, -13.6], [5.7, -14.8]]
func _c3_village() -> void:
	hud.fade(1, 0)
	var b := _burrow()
	_rat(1.0)
	p.put(Vector3(-7, 0.05, 16.0), 0.0)
	Mood.night = 0.5
	Snd.beds({"under_floor": 1.0}, 1.5)
	Snd.music("rat_home", 2.5)
	_nose({"near": 5.0, "far": 30.0})
	var crowd: Array = []
	for i in (12 if Place.web else SEATS.size()):
		var r := Beast.make(["ratserv", "ratred", "ratserv", "ratblue", "ratserv"][i % 5], 0.86 + 0.07 * (i % 4))
		b.add_child(r)
		r.position = Vector3(SEATS[i][0], 0.02, SEATS[i][1])
		r.face_to(Vector3(0, 0, -25))
		r.rotation.y += randf_range(-0.2, 0.2)
		r.pose = ["stand", "sniff", "stand", "sit"][i % 4]
		crowd.append(r)
	var tx := Beast.make("ratblue", 1.22)
	b.add_child(tx)
	tx.position = Vector3(0, 1.20, -25.2)
	tx.pose = "stand"
	var lua := Beast.make("ratbride", 0.95)
	b.add_child(lua)
	lua.position = Vector3(1.55, 0.42, -24.2)
	lua.face_to(Vector3(0, 0, -8))
	lua.pose = "stand"
	hud.task(["RT_04"])
	hud.fade(0, 1.2)
	p.frozen = false
	_walk_to(_every(b.tubes["in"], 2).slice(2) + [Vector3(0, 0, -3), Vector3(0, 0, -7.0), Vector3(0, 0, -10.6)], "")
	await until(func(): return p.global_position.z < -1.5)
	for i in crowd.size(): if i % 3 == 0: crowd[i].watch = p
	lines(["R2_01", "R2_02"])
	await until(func(): return p.global_position.z < -10.0 or p.global_position.z < -8.5 and absf(p.global_position.x) > 2.5)
	_arrived()
	while speaking: await tick
	hud.done("RT_04")
	p.frozen = true
	busy = true
	await p.look_to(Vector3(0, 2.0, -25), 1.0)
	for r in crowd: r.watch = null
	tx.watch = p
	await say("R2_03")
	p.look_to(Vector3(1.5, 1.2, -24.2), 1.2)
	await say("R2_04")
	p.look_to(Vector3(0, 1.7, -20), 0.8)
	await _beat_tails(b, crowd)
	# and then one is missing
	Snd.hold_breath(0.0, 0.05)
	Snd.beds({}, 0.1)
	Snd.music("", 0.2)
	await wait(0.7)
	Snd.sfx("stick_tap", p.global_position, -10, 0.7)
	p.nod(0.10)
	await wait(0.9)
	await say("R2_05")
	Snd.sfx("hush", Vector3.INF, -2)
	for r in crowd:
		r.watch = p
		r.face_to(p.global_position, randf_range(0.10, 0.45))
	await wait(1.6)
	await say("R2_06")
	await wait(0.5)
	await say("R2_07")
	hud.fade(1, 0.7)
	await wait(0.8)
	for r in crowd: r.queue_free()
	lua.queue_free()
	tx.position = Vector3(-0.3, 0.02, -22.0)
	tx.face_to(Vector3(0, 0, -19.6))
	p.put(Vector3(0, 0.05, -19.5), 0.0)
	p.look_to(Vector3(-0.3, 1.25, -22.0), 0.05)
	Snd.beds({"under_floor": 1.0}, 1.5)
	hud.fade(0, 0.8)
	await wait(0.6)
	tx.swing_tail = 3.0
	for l in ["R2_08", "R2_09"]: await say(l)
	await choose(["R2_10"])
	await say("R2_11")
	await say("R2_12")
	p.frozen = false
	busy = false
	# the one who remembers
	hud.task(["RT_05"])
	var mot := Beast.make("ratserv", 0.9)
	b.add_child(mot)
	mot.position = Vector3(22.3, 0.24, -13.0)
	mot.pose = "sit"
	mot.face_to(Vector3(18, 0, -13))
	var way_ := [Vector3(1.4, 0.4, -19.0), Vector3(2.2, 0.4, -16.0), Vector3(5.8, 0.4, -13.2), Vector3(9.5, 0.5, -13.0), Vector3(12.4, 0.5, -13.2)]
	for k in ["long", "down"]: way_.append_array(_every(b.tubes[k], 2).map(func(q): return q + Vector3.UP * 0.5))
	way_.append(Vector3(21.3, 0.5, -14.4))
	var w := _wisp(way_, "ash", 1.3)
	say("R2_13")
	hud.help("h_trail", 8.0)
	_walk_to(way_, "h_trail")
	var lost := [false, 0.0]
	await until(func():
		var at_ := p.global_position
		if not lost[0] and not speaking and (Vector2(at_.x - 20.6, at_.z + 5.0).length() < 2.2 or at_.x > 26.5 or at_.z > -8.0 and at_.x > 10.0 and at_.x < 16.0):      # a tunnel too far
			lost[0] = true
			Snd.sfx("st_sai", Vector3.INF, -3.0 - Snd.level)
			say("R2_28")
			hud.help("h_trail", 7.0)
		if Vector2(at_.x - 12.6, at_.z + 13.0).length() < 2.0: lost[0] = false
		return at_.distance_to(mot.global_position) < 2.6)
	_arrived()
	w.queue_free()
	busy = true
	p.frozen = true
	if lids.shut: lids.put(false)
	p.look_to(mot.global_position + Vector3.UP * 0.75, 0.6)
	await say("R2_14")
	tx.queue_free()
	for l in ["R2_15", "R2_16"]: await say(l)
	await choose(["R2_17"])
	await say("R2_18")
	p.look_to(Vector3(15.6, 1.1, -13), 0.8)
	say("R2_29")
	await b.roll_coin()
	busy = false
	p.frozen = false
	hud.done("RT_05")
	hud.add_task("RT_06")
	lua = Beast.make("ratbride", 0.95)
	b.add_child(lua)
	lua.position = Vector3(-11.2, 0.03, -19.0)
	lua.face_to(Vector3(-9, 0, -19))
	lua.pose = "stand"
	way_ = [Vector3(19.0, 0.5, -13.0), Vector3(14.0, 0.5, -13.0), Vector3(9.5, 0.5, -13.0), Vector3(5.0, 0.4, -13.2), Vector3(-0.8, 0.4, -15.5), Vector3(-2.3, 0.4, -20.8), Vector3(-5.0, 0.4, -21.5), Vector3(-7.2, 0.4, -20.5), Vector3(-8.3, 0.4, -19.2), Vector3(-10.0, 0.4, -19.0)]
	w = _wisp(way_, "lua", 1.3)
	say("R2_19")
	_walk_to(way_, "h_trail")
	await until(func(): return p.global_position.distance_to(lua.global_position) < 2.1)
	_arrived()
	w.queue_free()
	hud.done("RT_06")
	busy = true
	p.frozen = true
	if lids.shut: lids.put(false)
	lids.on = false
	lua.watch = p
	Snd.music("lua", 2.0)
	p.look_to(Vector3(-11.6, 0.1, -19), 0.8)
	await say("R2_20")
	await say("R2_21")
	p.look_to(lua.global_position + Vector3(0, 0.75, 0), 0.5)
	await choose(["R2_22", "R2_23", "R2_24"])
	await say("R2_25")
	await say("R2_26")
	lua.pose = "sniff"
	create_tween().tween_property(lua, "global_position", lua.global_position + (p.global_position - lua.global_position) * Vector3(0.45, 0, 0.45), 1.0)
	await wait(1.0)
	await say("R2_27")
	await hud.fade(1, 1.2)
	busy = false
func _every(P: Array, n_: int) -> Array:
	var out: Array = []
	for i in range(0, P.size(), n_): out.append(P[i])
	if out[-1] != P[-1]: out.append(P[-1])
	return out
## The whole floor of the hall is a drum. He may beat with them (E); nobody hears him, and that is the point.
func _beat_tails(b: Burrow, crowd: Array) -> void:
	hud.need("h_tail")
	hud.hear("RS_01", 6.0)
	for i in 5:
		var t := 0.0
		while t < 1.45 - 0.08 * i:
			t += await tick
			for r in crowd: if is_instance_valid(r): r.position.y = 0.02 + 0.10 * smoothstep(0.9, 1.25, t)
			if Input.is_action_just_pressed("use"):
				p.nod(0.12)
				Snd.sfx("stick_tap", p.global_position, -14, 0.7)
		for r in crowd: r.position.y = 0.02
		Snd.sfx("tails", Vector3(0, 0, -15), -2.0 + i)
		p.shake(0.22 + 0.06 * i)
		main.pulse(0.3 + 0.1 * i)
		b.burst(Vector3(randf_range(-3, 3), 4.3, -12 - 2.5 * i), Color(0.60, 0.46, 0.30), 26, 0.6, 0.05, 1.1, -4.0)
	hud.met()

# ---------- 30. two sticks of incense, and a paw ----------
func _c3_paw() -> void:
	hud.fade(1, 0)
	var h := _house("night")
	_rat(0.26)
	h.moon = 1.0
	h.bar("front", false, false)
	h.door("front", false, 0.0, "")
	Mood.night = 0.9
	Snd.air({"night_wind": 0.5}, {}, 1.0)
	var bowl := prop("coldbowl_item", Vector3(0.24, 1.30, -4.90), 0.0)
	_nose({"near": 2.4, "far": 14.0})
	hud.task(["RT_07"])
	var again := false
	while true:
		p.put(Vector3(0.1, 0.17, -4.35), 0.0)
		h.door("front", false, 0.0, "")
		bowl.visible = true
		hud.fade(0, 0.9)
		if not again: await say("R3_01")
		p.frozen = false
		_walk_to([Vector3(0.55, 0.17, -4.45)], "h_rail3")
		await until(func(): return Vector2(p.global_position.x - 0.60, p.global_position.z + 4.50).length() < 0.52)
		_arrived()
		await _climb_altar()
		h.vis("incense3", true)
		p.look_to(h.at("incense3"), 0.6)
		spot("incense3", ["incense3"], "take", 1.5)
		hint = ""
		await _hang("incense3")
		h.vis("incense3", false)
		Snd.sfx("pick_up", Vector3.INF, -3)
		if not again: await say("R3_02")
		# the bowl goes over the edge
		bowl.visible = false
		Snd.sfx("bowl_break", Vector3(0.2, 0.2, -4.6), 5)
		h.burst(Vector3(0.24, 0.2, -4.6), Color(0.9, 0.9, 0.86), 18, 1.4, 0.03)
		p.shake(0.5)
		say("R3_03")
		Snd.hold_breath(0.0, 0.05)
		await wait(1.3)
		p.look_to(Vector3(0, 1.0, 0), 0.5)
		h.door("front", true, 2.2)
		await wait(0.8)
		var cat := Beast.make("cat", 1.25)
		h.add_child(cat)
		cat.position = Vector3(0, 0.05, 2.4)
		cat.rotation.y = PI
		cat.pose = "stalk"
		cat.watch = p
		Snd.sfx("giant_voice", Vector3(0, 1, 2), 3)
		say("R3_04")
		create_tween().tween_property(cat, "position", Vector3(0, 0.15, 0.3), 2.0)
		await wait(2.0)
		hud.task(["RT_08"])
		hud.need("h_drop")
		flight_music(true)
		fleeing = true
		p.put(Vector3(-0.12, 0.17, -2.3), 0.0)          # clear of the stool
		p.shake(0.5)
		p.zoom(74, 0.3)
		Snd.sfx("body_fall", Vector3.INF, -6)
		Snd.sfx("cat_growl", cat.global_position, 2)
		p.frozen = false
		_walk_to([Vector3(0.24, 0.17, -4.0), Vector3(0.24, 0.17, -4.75)], "h_drop")
		cat.pose = "run"
		cat.open = 0.6
		var t := 0.0
		var safe := false
		while t < 3.6 and not safe:
			var dt: float = await tick
			t += dt
			flight(clampf(t / 3.6, 0.3, 1.0), dt)
			cat.position = cat.position.move_toward(Vector3(0.2, 0.15, -2.9), dt * (0.3 if t < 1.0 else 1.5))
			safe = p.global_position.z < -4.34 and absf(p.global_position.x - 0.24) < 0.42
		_arrived()
		fleeing = false
		hud.met()
		flight_music(false)
		main.screen.set_shader_parameter("flee", 0.0)
		if safe: break
		again = true
		hunt.deaths += 1
		cat.queue_free()
		await _caught("d_paw")
		hud.fade(1, 0)
	p.frozen = true
	p.look_to(Vector3(0.22, 0.24, -5.36), 0.12)
	await quick(0.0, 1.0, 0.28, func(k: float): p.global_position = p.global_position.lerp(Vector3(0.23, 0.16, -5.15), k))
	Snd.sfx("s_reach", Vector3.INF, 2)
	await hud.fade(1, 0.08)
	p.zoom(62, 0.0)
	await _the_paw()
const HOLES := [[Vector3(60, 0, 2.2), 0.0, Vector3(60, 0.05, -1.70)], [Vector3(62.6, 0, 0), PI / 2, Vector3(57.9, 0.05, 0.1)], [Vector3(57.4, 0, 0), -PI / 2, Vector3(62.1, 0.05, 0.1)]]
## The hand from above, which every young rat is told of. Light goes out in a hole: there it comes.
func _the_paw() -> void:
	var b := _burrow()
	_rat(1.0)
	Mood.night = 0.9
	var paw := b.find("paw")
	paw.reparent(b)
	paw.visible = false
	p.put(Vector3(60, 0.05, 0), 0.0)
	p.look_to(Vector3(60, 0.7, 2.2), 0.05)
	_nose({"near": 3.0, "far": 20.0})
	hud.task(["RT_09"])
	Snd.beds({"under_floor": 0.5, "heart": 0.8}, 0.5)
	hud.fade(0, 0.4)
	await wait(0.5)
	p.frozen = false
	var full: Array = b.rays.map(func(r): return r.light_energy)
	var plan := [0, 1, 2, 0, 2, 1, 0]
	var i := 0
	while i < plan.size():
		var q: Array = HOLES[plan[i]]
		var dark: bool = i >= 4                                             # later all three go out: only his nose knows
		hud.need("h_paw2" if dark else "h_paw")
		Snd.tension(0.30 + 0.09 * i)
		var w := _wisp([q[0] + Vector3(0, 0.6, 0), q[0].lerp(Vector3(60, 0, 0), 0.35) + Vector3(0, 0.5, 0)], "cat", 1.8, 0.7, 0.12)
		for k in 3: if k == plan[i] or dark: create_tween().tween_property(b.rays[k], "light_energy", 0.0, 0.25)
		Snd.sfx("scratch" if i % 2 == 0 else "claws_wood", q[0] + Vector3(0, 0.6, 0), 4)
		if dark:
			step = "shut"
		_walk_to([q[2]], "h_paw2" if dark else "h_paw")
		await wait((2.5 if i == 0 else 1.9 if i < 4 else 2.9) + 0.35 * mini(hunt.deaths, 3))
		# it comes in up to the shoulder
		var inward: Vector3 = (Vector3(60, 0, 0) - q[0]).normalized()
		paw.visible = true
		paw.rotation = Vector3(0, atan2(inward.x, inward.z), 0)            # the model lies along +z of Godot, the claws in front
		Snd.sfx("s_reach", q[0], 5)
		p.shake(0.6)
		main.pulse(0.7)
		var hit := [false]
		var deep: float = 2.05 if plan[i] == 0 else 2.35
		await quick(0.0, 1.0, 1.25, func(k: float):
			var inn := smoothstep(0.0, 0.16, k) * (1.0 - smoothstep(0.78, 1.0, k))
			paw.rotation.y = atan2(inward.x, inward.z) + 0.42 * sin(k * 13.0) * inn
			paw.global_position = q[0] + Vector3(0, 0.55, 0) + inward * (-2.9 + (deep + 0.8) * inn)
			var tip: Vector3 = p.global_position - q[0]
			if inn > 0.7 and tip.dot(inward) < deep + 0.45 and absf(tip.cross(inward).y) < 1.7: hit[0] = true)
		paw.visible = false
		_arrived()
		w.queue_free()
		for k in 3: create_tween().tween_property(b.rays[k], "light_energy", full[k], 0.3)
		if hit[0]:
			hunt.deaths += 1
			hud.met()
			if lids.shut: lids.put(false, true)
			await _caught("d_paw")
			p.put(Vector3(60, 0.05, 0), PI)
			i = 0 if i < 4 else 4
			continue
		i += 1
		await wait(0.45)
	hud.met()
	hud.done("RT_09")
	if lids.shut: lids.put(false)
	lids.on = false
	busy = true
	p.frozen = true
	Snd.beds({"under_floor": 0.4}, 0.6)
	await say("R3_05")
	await wait(0.7)
	# an eye, as high as he is
	var eye := Beast.make("cat", 4.2)
	b.add_child(eye)
	eye.position = Vector3(60.0, -4.15, 6.2)
	eye.rotation.y = PI
	eye.watch = p
	create_tween().tween_property(b.rays[0], "light_energy", 2.0, 0.5)
	p.look_to(Vector3(60, 0.8, 2.6), 0.6)
	Snd.sfx("breath_big", Vector3(60, 0.8, 3.0), 5)
	create_tween().tween_property(eye, "position:z", 5.6, 1.2)
	await wait(1.2)
	await say("R3_06")
	await say("R3_07")
	await choose(["R3_08"])
	hud.fade(1, 0.05)
	Snd.silence(0.3)
	eye.queue_free()
	await wait(0.8)
	busy = false
## Black, one sentence, and he may try again from the last place that was good.
func _caught(text: String) -> void:
	hunt.dying = true
	p.frozen = true
	p.still = true
	p.shake(1.0)
	main.pulse(1.0)
	Snd.sfx("rat_cry", Vector3.INF, 3)
	Snd.hold_breath(0.0, 0.03)
	await hud.fade(1, 0.12)
	hud.small.text = Lang.ui(text)
	await wait(2.1)
	hud.small.text = ""
	p.still = false
	p.frozen = false
	hunt.dying = false
	hud.fade(0, 0.5)

# ---------- 31. seven drains ----------
func _c3_letter() -> void:
	hud.fade(1, 0)
	p.frozen = true
	_sign("t_ten", 2.6)
	await _the_errand()
	var d: Drain = main.open("drain")
	_rat(1.0)
	p.put(Vector3(0, 0.05, 10.4), 0.0)
	Mood.night = 0.82
	Snd.beds({"lane_drip": 0.9, "night_wind": 0.35}, 1.0)
	hud.fade(0, 1.2)
	p.look_to(Vector3(0, 1.0, 0), 0.1)
	await inspect("letter_item", ["R4_07"], -1, "paper_small")
	var mail := _in_mouth()
	hud.task(["RT_10"])
	_nose({"near": 3.4, "far": 26.0, "hide": [d.water, d.drops], "glow": Color(0.020, 0.036, 0.034), "amb": Color(0.40, 0.56, 0.52)})
	# where the wind blows from, and where it only stinks
	for q in d.pipes:
		if q.kind == "in": continue
		var r: Array = d.data.rooms[q.a]
		var mid := Vector3((r[0] + r[2]) * 0.5, r[4] + 0.8, -(r[1] + r[3]) * 0.5)
		var ends := [q.p] if q.kind != "loop" else [q.p, q.p.duplicate()]
		if q.kind == "loop": ends[1].reverse()
		for P: Array in ends:
			var far_: Vector3 = P[mini(9, P.size() - 1)] + Vector3.UP * 0.9
			var on_: bool = q.kind == "on"
			var line := [far_, P[mini(5, P.size() - 1)] + Vector3.UP * 0.9, P[0] + Vector3.UP * 0.9, (P[0] + Vector3.UP * 0.9).lerp(mid, 0.55)]
			if on_ and q.a == 2: line[3] = P[0] + Vector3(-1.1, 0.3, 0); line.append(d.foot() + Vector3(-0.9, 0.7, 0))
			_wisp(line, "air" if on_ else "rot", 1.5 if on_ else 0.5, 0.55 if on_ else 0.42)
	var at_foot: float = d.data.at[2] + 3.9
	var end_: float = d.data.end
	var go_on := func(from: float): _walk_to(d.way(from, at_foot if from < at_foot else end_ - 0.4), "h_drain")
	p.frozen = false
	go_on.call(2.5)
	await until(func(): return p.global_position.z < 5.0)
	Snd.sfx("thunder", Vector3(0, 1, 20), -4)
	d.storm = true
	await wait(0.3)
	say("R4_04")
	hud.hear("RS_02", 4.0)
	hud.help("h_drain", 9.0)
	flight_music(true)
	p.zoom(74, 0.5)
	fleeing = true
	var roar := Snd.src("flood", d, Vector3.ZERO, 0.0, 5.0)
	var draught := Snd.src("night_wind", d, d.mouth_of(0), 4.0, 3.0)          # the right mouth can also be heard
	var z_: float = d.where(p.global_position).s - 13.0
	var last := 0
	var blocked := 0.0
	var climb := [0]                                                          # 0 before the chain, 1 on it, 2 above
	var ring := -1                                                            # the loop he is in
	while true:
		var dt: float = await tick
		if scene != "c3_letter": return
		var w := d.where(p.global_position)
		if w.pipe >= 0 and d.pipes[w.pipe].kind == "on" and w.s > end_ - 1.2: break
		if w.room > last and (w.room != 3 or climb[0] == 2):
			last = w.room
			draught.global_position = d.mouth_of(last)
			if last in [2, 4]: Snd.sfx("s_drip" if Snd.has("s_drip") else "splash", p.global_position, -8)
		var me: float = w.s
		if w.pipe >= 0 and d.pipes[w.pipe].kind == "loop": me = maxf(d.pipes[w.pipe].s, minf(w.s, d.pipes[w.pipe].s + d.pipes[w.pipe].end - w.s))      # the water comes from both ends
		var gap: float = me - z_
		z_ += dt * ((2.30 - 0.15 * mini(hunt.deaths, 4)) if gap < 13.0 else 5.5)
		if climb[0] == 1: z_ = minf(z_, d.data.at[2] + 2.6)
		d.tide = z_
		roar.global_position = d.spot(z_) + Vector3.UP * 0.8
		var near_ := smoothstep(11.0, 1.5, gap)
		flight(near_, dt)
		p.shake(0.05 + 0.22 * near_)
		blocked -= dt
		if w.pipe >= 0 and blocked < 0.0 and w["in"] > 3.2 and d.pipes[w.pipe].kind in ["shut", "mud"]:
			blocked = 8.0
			Snd.sfx("st_sai", Vector3.INF, -2.0 - Snd.level)
			say("R4_05")
			hud.help("h_drain2", 6.0)
		if w.pipe >= 0 and d.pipes[w.pipe].kind == "loop" and w["in"] > 4.0 and w.s < d.pipes[w.pipe].end - 4.0: ring = w.pipe
		elif w.room >= 0 and ring >= 0:
			ring = -1
			if blocked < 0.0:
				blocked = 8.0
				Snd.sfx("st_sai", Vector3.INF, -2.0 - Snd.level)
				say("R4_10")
				hud.help("h_drain2", 6.0)
		if climb[0] == 0 and w.room == 2 and Vector2(p.global_position.x - d.foot().x, p.global_position.z - d.foot().z).length() < 0.85:
			climb[0] = 1
			_arrived()
			p.look_to(d.top() + Vector3(1.0, 0.9, 0), 0.4)
			hud.help("h_rail3", 5.0)
			var up := func():
				along = 0.0
				await rail([d.foot() + Vector3(0, 0.05, 0), d.top() + Vector3(0, 0.25, 0), d.top() + Vector3(1.5, 0.08, 0)], 2.0, "h_rail3", Callable(), "chain" if Snd.has("chain") else "claws_wood", 0.5)
				if scene != "c3_letter": return
				climb[0] = 2
				go_on.call(d.data.at[2] + 9.5)
			up.call()
		if gap < 0.9 and climb[0] != 1:
			hunt.deaths += 1
			fleeing = false
			if lids.shut: lids.put(false, true)
			Snd.sfx("splash", Vector3.INF, 6)
			await _caught("d_flood")
			fleeing = true
			var s_: float = d.data.at[last] - 1.0
			if last == 2: climb[0] = 0
			p.put(d.spot(s_) + Vector3.UP * 0.05, atan2(d.spot(s_).x - d.spot(s_ + 1.5).x, d.spot(s_).z - d.spot(s_ + 1.5).z))
			z_ = s_ - 12.0
			ring = -1
			hud.help("h_drain2", 7.0)
			go_on.call(s_ + 1.0)
	draught.queue_free()
	d.storm = false
	var out := Vector3(d.data.mouth[0], 0, -d.data.mouth[1])
	fleeing = false
	_arrived()
	flight_music(false)
	main.screen.set_shader_parameter("flee", 0.0)
	if lids.shut: lids.put(false)
	lids.on = false
	p.zoom(62, 0.8)
	glide(roar, "volume_db", -40.0, 2.5)
	d.drops.emitting = false
	create_tween().tween_property(d, "tide", -49.0, 3.0)
	hud.done("RT_10")
	hud.add_task("RT_11")
	# a tower with a mouth
	Snd.beds({"night_insects": 0.5}, 2.0)
	Snd.music("lua", 3.0)
	var pole := Vector3(d.data.pole[0], 0, -d.data.pole[1])
	p.frozen = true
	await p.look_to(pole + Vector3(0, 8.6, 1.5), 1.2)
	room.outdoors()
	await say("R4_06")
	p.frozen = false
	_walk_to([out + Vector3(0.4, 0, -5), pole + Vector3(0, 0, 1.5)], "")
	await until(func(): return Vector2(p.global_position.x - pole.x, p.global_position.z - pole.z).length() < 1.9)
	_arrived()
	p.frozen = true
	await p.look_to(pole + Vector3(0, 5.5, 1.0), 0.6)
	p.frozen = false
	hud.need("h_rail3")
	along = 0.0
	await rail([pole + Vector3(0, 0.05, 1.15), pole + Vector3(0, 5.4, 1.10), pole + Vector3(0, 6.6, 3.6), pole + Vector3(0, 9.75, 4.0)], 2.1, "h_rail3", Callable(), "claws_wood", 0.6)
	hud.met()
	p.set_physics_process(false)
	p.frozen = true
	await p.look_to(pole + Vector3(0, 10.92, 2.4), 0.5)
	spot("slot", AABB(pole + Vector3(-1.3, 10.4, 2.0), Vector3(2.6, 1.0, 0.8)), "post", 2.6)
	await _hang("slot")
	busy = true
	mail.queue_free()
	var l_ := _item("letter_item")
	d.add_child(l_)
	l_.scale = Vector3.ONE * 7.0
	var at_ := pole + Vector3(0, 10.98, 3.6)
	l_.global_position = at_
	l_.rotation.x = -PI / 2
	Snd.sfx("envelope", Vector3.INF, 2)
	await cut([{"t": 2.6, "a": pole + Vector3(1.9, 11.6, 5.6), "b": pole + Vector3(1.5, 11.5, 5.0), "at": pole + Vector3(0, 10.9, 2.6), "fov": 48, "hear": [[0.4, "paper_small", null, 2.0], [1.2, "envelope", null, 2.0], [2.2, "stick_tap", null, 0.0, 0.7]], "run": func(k: float, _dt: float): l_.global_position = at_ + Vector3(0, 0, -2.3 * k)},
		{"t": 2.2, "a": pole + Vector3(-5.0, 3.0, 9.0), "b": pole + Vector3(-5.6, 2.6, 10.0), "at": pole + Vector3(0, 8.5, 2), "fov": 56, "hear": [[0.5, "far_dog", pole + Vector3(-20, 1, -20), 4.0], [1.0, "thud", pole + Vector3(0, 8, 2), 0.0, 0.7], [1.5, "moto_pass", pole + Vector3(20, 1, -10), -4.0]], "do": func():
			l_.visible = false
			Snd.sfx("drawer", pole + Vector3(0, 9, 2), 2, 0.6)}])
	l_.queue_free()
	await say("R4_09")
	Snd.music("", 1.5)
	await wait(0.4)
	await say("R4_08")
	p.set_physics_process(true)
	await hud.fade(1, 0.8)
	Save.story.answers["c3_letter"] = "sent"
	busy = false
## Film: the head man gives him the letter. Nobody down there knows what it is.
func _the_errand() -> void:
	var b := _burrow()
	_rat(1.0)
	p.put(Vector3(0, 0.05, -12.0), 0.0)
	p.hand.visible = false
	Mood.night = 0.6
	Snd.beds({"under_floor": 1.0, "lane_drip": 0.3}, 0.6)
	var n_ := Node3D.new()
	b.add_child(n_)
	var tx := Beast.make("ratblue", 1.22)
	n_.add_child(tx)
	tx.position = Vector3(-0.75, 0.02, -21.9)
	var coc := Beast.make("coc", 0.95)
	n_.add_child(coc)
	coc.position = Vector3(0.75, 0.02, -21.0)
	tx.face_to(coc.position)
	coc.face_to(tx.position)
	tx.pose = "stand"
	coc.pose = "stand"
	tx.watch = coc
	coc.watch = tx
	var l_ := _item("letter_item")
	n_.add_child(l_)
	l_.scale = Vector3.ONE * 2.2
	l_.position = Vector3(-0.12, 0.62, -21.35)
	l_.rotation = Vector3(-0.5, 0.4, 0.15)
	b.lamp(Vector3(0.2, 1.5, -20.2), Color(1.0, 0.68, 0.36), 1.3, 4.5).reparent(n_)
	hud.fade(0, 1.0)
	await cut([
		{"t": 4.6, "a": Vector3(2.6, 1.0, -19.4), "b": Vector3(2.0, 0.95, -19.9), "at": Vector3(-0.1, 0.75, -21.5), "fov": 50, "say": "R4_01", "hear": [[0.3, "rat_talk", Vector3(-0.7, 0.9, -21.9), 0.0], [2.2, "paper_small", Vector3(0, 0.6, -21.3), 4.0]]},
		{"t": 2.6, "a": Vector3(-0.1, 0.95, -20.5), "b": Vector3(-0.1, 0.85, -20.75), "at": Vector3(-0.12, 0.62, -21.35), "fov": 42, "say": "R4_02", "hear": [[0.2, "sniff", Vector3(0.4, 0.8, -21.2), 4.0], [1.1, "envelope", Vector3(0, 0.6, -21.3), 2.0]]},
		{"t": 4.4, "a": Vector3(0.95, 1.15, -20.3), "b": Vector3(0.70, 1.15, -20.7), "at": Vector3(-0.75, 1.05, -21.9), "fov": 44, "say": "R4_03", "hear": [[0.3, "rat_talk", Vector3(-0.7, 0.9, -21.9), 1.0, 0.9], [2.0, "far_dog", Vector3(-20, 4, -40), -2.0], [3.2, "heart", null, -4.0]], "do": func():
			l_.position = Vector3(0.48, 0.66, -21.12)
			tx.watch = null
			tx.watch_at = Vector3(1.0, 1.0, -19.6)}])
	await hud.fade(1, 0.5)
	n_.queue_free()
	p.hand.visible = true
## He carries it between his teeth: the lower edge of everything he sees.
func _in_mouth() -> Node3D:
	var m := _item("letter_item")
	p.hand.add_child(m)
	m.scale = Vector3.ONE * 0.75
	m.position = Vector3(-0.17, -0.055, 0.12)
	m.rotation = Vector3(-1.25, 0.0, 0.05)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in p.hand.get_children(): if c is Paws: m.reparent(c)                # goes when the paws go
	return m

# ---------- 32. one short ----------
func _c3_roof() -> void:
	hud.fade(1, 0)
	var b := _burrow()
	b.under_sky()
	_rat(1.0)
	p.small(0.78, 0.92, 0.28)
	p.put(Vector3(-60, 0.05, 0.4), 0.0)
	Mood.night = 0.62
	Snd.air({"night_wind": 0.9}, {}, 1.0)
	var old := Beast.make("cat", 1.5)
	var three := Beast.make("cat", 1.5)
	for c: Beast in [old, three]:
		b.add_child(c)
		c.watch = null
	three.sk.set_bone_pose_scale(three._rest["uarmL"][0], Vector3.ONE * 0.02)
	old.position = Vector3(-60.75, 1.42, -8.1)
	old.rotation.y = 0.5
	old.pose = "sit"
	three.position = Vector3(-59.1, 1.52, -7.8)
	three.rotation.y = -2.4
	hud.task(["RT_12"])
	hud.fade(0, 1.2)
	p.frozen = true
	await say("R5_01")
	p.frozen = false
	var talk := [["R5_02", "R5_03"], ["R5_04", "R5_05"], ["R5_06", "R5_07"]]
	for i in 3:
		var z: float = -b.data.gaps[i]
		# they go where he goes, over his head
		for q in [[old, Vector3(-60.62, 1.42, z - 2.9), 0.35], [three, Vector3(-59.25, 1.52, z - 2.7), -0.4]]:
			q[0].go([q[1]], 2.0, "stand")
			q[0].watch_at = Vector3(-60, 3.0, z - 2.0)
		var treads := func():
			for k in 5:
				if scene != "c3_roof": return
				Snd.sfx("cat_below", Vector3(-60 + randf_range(-1, 1), 1.6, lerpf(p.global_position.z, z, k / 4.0)), 1)
				b.burst(Vector3(-60 + randf_range(-0.8, 0.8), 1.35, p.global_position.z - 1.0), Color(0.5, 0.42, 0.34), 10, 0.3, 0.025, 0.8, -3.0)
				p.shake(0.10)
				await wait(0.55)
		treads.call()
		spot("gap3", Place.box(-60, 0.75, z, 1.1, 1.0, 1.1), "listen", 1.3)
		hint = "h_gap"
		_walk_to([Vector3(-60, 0, z + 1.0)], "h_gap")
		await until(func(): return p.global_position.z < z + 1.5)
		_arrived()
		hint = "h_gap"
		await use("gap3")
		hint = ""
		busy = true
		p.frozen = true
		await p.look_to(Vector3(-60, 3.0, z - 2.7), 0.7)
		p.zoom(54, 1.0)
		for l in talk[i]: await say(l)
		if i == 2:
			Snd.hold_breath(0.0, 0.1)
			Snd.music("elegy", 2.0)
			await say("R5_08")
			await say("R5_09")
			Snd.music("", 0.4)
			await wait(0.6)
			await say("R5_10")
		p.zoom(62, 0.5)
		busy = false
		p.frozen = false
	# it looks in
	busy = true
	p.frozen = true
	var z3: float = -b.data.gaps[2]
	old.visible = false
	three.stop()
	three.pose = "stand"
	three.scale = Vector3.ONE * 2.9
	three.position = Vector3(-60, -0.75, z3 - 2.3)
	three.rotation.y = 0.0
	three.watch = p
	three.open = 0.3
	p.look_to(Vector3(-60, 1.5, z3), 0.15)
	Snd.sfx("s_tile", Vector3(-60, 1.3, z3), 5)
	main.pulse(1.0)
	p.shake(1.0)
	await wait(0.9)
	hud.task(["RT_13"])
	flight_music(true)
	p.zoom(76, 0.3)
	fleeing = true
	var paw := b.find("paw")
	paw.reparent(b)
	paw.scale = Vector3.ONE * 0.8
	p.put(p.global_position, PI)
	p.frozen = false
	busy = false
	hud.need("h_flee")
	var end_ := 0.3
	var back_ := [Vector3(-60, 0, -12), Vector3(-60, 0, -8), Vector3(-60, 0, -4), Vector3(-60, 0, end_ + 0.4)]
	_walk_to(back_, "h_flee")
	var hunter: float = p.global_position.z - 3.2
	var beat := 0.3
	while p.global_position.z < end_:
		var dt: float = await tick
		if scene != "c3_roof": return
		hunter += dt * (2.55 - 0.15 * mini(hunt.deaths, 3))
		var gap := p.global_position.z - hunter
		hunter = maxf(hunter, p.global_position.z - 3.6)
		flight(smoothstep(4.0, 0.9, gap), dt)
		beat -= dt
		if beat < 0.0:                                                      # a tile breaks just behind him, and the arm is in the hole
			beat = 0.62
			var at_ := Vector3(-60 + randf_range(-0.4, 0.4), 1.0, hunter)
			Snd.sfx("s_tile", at_, 2, randf_range(0.9, 1.1))
			b.burst(at_ + Vector3(0, 0.3, 0), Color(0.36, 0.24, 0.18), 30, 2.2, 0.07, 0.7)
			p.shake(0.55)
			main.pulse(0.6)
			paw.visible = true
			paw.rotation = Vector3(PI / 2 - 0.3, 0, 0)
			var t := create_tween()
			t.tween_property(paw, "global_position", at_ + Vector3(0, 1.6, 0), 0.09).from(at_ + Vector3(0, 3.2, 0))
			t.tween_property(paw, "global_position", at_ + Vector3(0, 3.6, 0), 0.34)
		if gap < 0.7:
			hunt.deaths += 1
			fleeing = false
			await _caught("d_paw")
			fleeing = true
			p.put(Vector3(-60, 0.05, z3 + 1.2), PI)
			hunter = p.global_position.z - 3.4
			_walk_to(back_, "h_flee")
	fleeing = false
	_arrived()
	hud.met()
	flight_music(false)
	Snd.sfx("body_fall", Vector3.INF, 0)
	await hud.fade(1, 0.08)
	paw.visible = false
	await wait(0.8)

# ---------- 33. the fourteenth night ----------
func _c3_moon() -> void:
	hud.fade(1, 0)
	p.frozen = true
	var v: Village = main.open("village")
	_rat(0.26)
	p.small(0.52, 0.66, 0.14)
	p.speed_scale = 1.0
	v.rule = false
	v.env.fog_depth_end = 30.0
	v.sun.light_energy = 2.4
	Mood.night = 0.85
	p.put(Vector3(0.75, 0.05, -30.6), 0.0)
	p.look_to(Vector3(0, 0.6, -36), 0.05)
	Snd.air({"night_wind": 0.5}, {}, 1.0)
	var band: Array = []
	for n_ in ["wedding_drum", "wedding_horn", "wedding_gong"]: band.append(Snd.src(n_, v, Vector3(0, 1, -40), -8.0, 7.0))
	_sign("t_moon", 2.4)
	var line: Array = []
	for i in 7:
		var r := Beast.make(["ratred", "ratblue", "ratred", "ratbride", "ratserv", "ratserv", "ratblue"][i], 0.60)
		v.add_child(r)
		r.position = Vector3(-0.35 if i != 3 else -0.1, 0.03, -36.0 - 1.15 * i)
		r.pose = "walk"
		r.go([Vector3(r.position.x, 0.03, -31.6 + (4.5 - 1.15 * i if i < 3 else -1.1 * (i - 3)))], 0.95, "stand")
		line.append(r)
	var lua: Beast = line[3]
	v.lamp(Vector3(-0.1, 1.5, -32.6), Color(1.0, 0.42, 0.24), 1.8, 5.0)
	hud.fade(0, 1.4)
	await say("R6_01")
	await wait(1.6)
	lua.watch = p
	p.look_to(lua.global_position + Vector3(0, 0.45, 0), 0.8)
	await until(func(): return not lua.moving())
	lua.face_to(p.global_position, 0.4)
	await say("R6_02")
	await choose(["R6_03", "R6_04", "R6_05"])
	await say("R6_06")
	# the last words of Chapter 2, heard from outside
	var g := v.gate_at(-1, -32.4)
	p.look_to(Vector3(-2.2, 0.9, -32.4), 0.7)
	await say("R6_07")
	say("R6_08")
	for a in band: a.stop()
	Snd.sfx("s_gates", Vector3(-2, 1, -32.4), 4)
	p.shake(0.7)
	main.pulse(0.9)
	if not g.is_empty(): create_tween().tween_method(func(k: float): v._turn(g, k), 0.0, 1.5, 0.25)
	for r in line: if r != lua: r.go([Vector3(0.9 if randf() > 0.5 else -0.9, 0.03, r.position.z + 9.0)], 3.0, "stand")
	lua.queue_free()
	var cat := Beast.make("cat", 1.5)
	v.add_child(cat)
	cat.sk.set_bone_pose_scale(cat._rest["uarmL"][0], Vector3.ONE * 0.02)
	cat.position = Vector3(-2.6, 0.0, -32.4)
	cat.face_to(Vector3(0, 0, -33))
	cat.pose = "stalk"
	cat.afoot = true
	cat.open = 0.3
	var him := Person.make("dung")
	v.add_child(him)
	him.pose = "lie"
	him.position = Vector3(-4.2, 0.02, -32.4)
	var cloth := MeshInstance3D.new()
	cloth.mesh = BoxMesh.new()
	cloth.mesh.size = Vector3(0.10, 0.02, 1.0)
	cloth.material_override = Place.surface("red_cloth")
	v.add_child(cloth)
	var at := {"x": -2.6, "z": -32.4}                                        # a lambda would only get copies of plain numbers
	var carry_ := func(dt: float):                                          # the cat, the cloth, and who hangs on it
		cat.position = Vector3(at.x, 0.0, at.z)
		var tie: Vector3 = cat.position + cat.basis.z * 0.2 + Vector3(0, 0.75, 0)
		var goal_: Vector3 = Vector3(at.x * 0.6, 0.02, at.z + 2.0)
		him.position = him.position.lerp(goal_, minf(1.0, dt * 5.0))
		him.rotation.y = lerp_angle(him.rotation.y, PI, minf(1.0, dt * 4.0))
		var a: Vector3 = him.position + Vector3(0, 0.16, -0.25)
		cloth.global_position = (a + tie) * 0.5
		cloth.look_at(tie, Vector3.UP)
		cloth.scale.z = a.distance_to(tie)
	await quick(0.0, 1.0, 1.7, func(k: float):
		at.x = lerpf(-2.6, 0.1, k)
		at.z = lerpf(-32.4, -34.2, k * k)
		cat.face_to(Vector3(0.1, 0, -37))
		carry_.call(get_process_delta_time()))
	hud.task(["RT_14"])
	hud.need("h_catch")
	flight_music(true)
	p.zoom(74, 0.4)
	p.frozen = false
	p.can_run = true
	fleeing = true
	say("R6_09")
	var route_: Array = []
	for k in 30: route_.append(Vector3(0.1, 0, -35.0 - 2.5 * k))
	_walk_to(route_, "h_catch")
	var bites := 0
	var beat := 0.0
	var pr := Steps.on(v, 30.0)
	var side := 1.0
	v.put_glow(-116.0, 1.5)
	while bites < 3:
		var dt: float = await tick
		if scene != "c3_moon": return
		var gap: float = p.global_position.z - (float(at.z) + 2.0)
		var v_: float = 2.35 + 0.14 * bites - 0.1 * mini(hunt.deaths, 4)
		if gap > 8.0: v_ *= 0.72
		at.z -= v_ * dt
		at.x = 0.1 + 0.25 * sin(at.z * 0.35)
		cat.face_to(Vector3(at.x, 0, at.z - 4))
		carry_.call(dt)
		flight(clampf(1.0 - gap / 12.0, 0.25, 0.95), dt)
		beat -= dt
		if beat < 0.0:
			beat = 0.36
			side = -side
			Snd.sfx("giant_step", cat.global_position, 1)
			Snd.sfx("tail_drag", him.position, -3, 0.7)
			pr.foot(cat.position + Vector3(0, 0.03, 0.4), 0.0, side, false, 1.5)
			p.shake(0.10 + 0.14 * clampf(1.0 - gap / 8.0, 0.0, 1.0))
		if gap > 19.0 or at.z < -98.0:
			hunt.deaths += 1
			fleeing = false
			await _caught("d_late")
			fleeing = true
			at.z = maxf(at.z, -70.0)
			p.put(Vector3(0.1, 0.05, at.z + 8.0), 0.0)
			_walk_to(route_.filter(func(q): return q.z < p.global_position.z - 1.0), "h_catch")
			continue
		if gap < 0.85:                                                      # his teeth are in it: it drags him too, and the cloth gives a little
			bites += 1
			busy = true
			p.frozen = true
			Snd.sfx("s_thread", p.global_position, 5)
			Snd.sfx("rat_gnaw", p.global_position, 2)
			p.look_to(him.position + Vector3(0, 0.25, -0.5), 0.15)
			var from := p.global_position
			await quick(0.0, 1.0, 1.1, func(k: float):
				at.z -= 1.5 * get_process_delta_time()
				carry_.call(get_process_delta_time())
				p.global_position = Vector3(at.x + 0.35 * sin(k * 20.0), 0.06, at.z + 2.75)
				p.roll = 0.10 * sin(k * 26.0)
				p.shake(0.4))
			p.roll = 0.0
			if bites == 2: say("R6_10")
			if bites < 3:                                                     # a hind foot sends him flying
				Snd.sfx("cat_hiss", cat.global_position, 4)
				Snd.sfx("rat_cry", Vector3.INF, -2)
				var a_ := p.global_position
				await quick(0.0, 1.0, 0.45, func(k: float):
					p.global_position = a_ + Vector3(0, 0.9 * sin(k * PI), 2.6 * k)
					p.roll = 0.8 * sin(k * PI))
				p.roll = 0.0
				at.z -= 2.0
				p.look_to(Vector3(0, 0.6, at.z), 0.25)
			p.frozen = false
			busy = false
			_walk_to(route_.filter(func(q): return q.z < p.global_position.z - 1.0), "h_catch")
	fleeing = false
	_arrived()
	hud.met()
	hud.done("RT_14")
	flight_music(false)
	main.screen.set_shader_parameter("flee", 0.0)
	busy = true
	p.frozen = true
	cloth.queue_free()
	Snd.sfx("body_fall", him.position, 2)
	Snd.hold_breath(0.0, 0.05)
	p.zoom(62, 1.0)
	# it turns round; and it is not alone
	cat.afoot = false
	cat.pose = "stand"
	cat.watch = p
	cat.position = Vector3(0.15, 0, him.position.z - 2.7)
	cat.face_to(p.global_position, 0.7)
	p.put(Vector3(0.35, 0.05, him.position.z + 1.5), 0.0)
	p.look_to(cat.position + Vector3(0, 1.5, 0), 0.9)
	v.lamp(him.position + Vector3(0.4, 1.3, 0.6), Color(0.72, 0.80, 1.0), 1.3, 4.5)
	await wait(1.3)
	await say("R6_11")
	var eyes := Eyes.open(v, p)
	eyes.brave = true
	for i in 30:
		var s := -1.0 if i % 2 == 0 else 1.0
		eyes.add(Vector3(s * randf_range(1.45, 1.9), randf_range(0.25, 2.2), him.position.z - 5.0 + 0.36 * i), 0.0, 99.0, 0.09)
	Snd.sfx("purr_big", cat.global_position, 2)
	Snd.music("elegy", 2.5)
	await say("R6_12")
	# and then the one on the ground opens his eyes
	him.watch = p
	him.asleep = false
	p.look_to(him.position + Vector3(0, 0.25, 0.3), 0.9)
	await wait(0.8)
	await say("R6_13", him)
	await say("R6_14", him)
	await say("R6_15")
	p.look_to(cat.position + Vector3(0, 1.5, 0), 0.9)
	await wait(0.6)
	var said_ := await choose(["R6_16", "R6_17", "R6_18"])
	Save.story.answers["c3_moon"] = said_
	cat.open = 0.0
	await wait(0.9)
	await say("R6_19")
	await say("R6_20")
	Snd.sfx("rooster", Vector3(0, 2, him.position.z - 50.0), -10)
	eyes.queue_free()
	hud.fade(1, 0.12)
	Snd.sfx("whoosh", Vector3.INF, -2)
	await wait(0.7)
	cat.queue_free()
	him.queue_free()
	hud.fade(0, 1.0)
	p.look_to(Vector3(0.2, 0.1, p.global_position.z - 1.2), 0.4)
	var rag := MeshInstance3D.new()
	rag.mesh = PlaneMesh.new()
	rag.mesh.size = Vector2(0.28, 0.18)
	rag.material_override = Place.surface("red_cloth")
	v.add_child(rag)
	rag.position = Vector3(0.2, 0.06, p.global_position.z - 1.0)
	rag.rotation = Vector3(0.06, 0.5, 0)
	await say("R6_21")
	p.look_to(Vector3(0, 1.1, p.global_position.z - 20.0), 1.4)
	await say("R6_22")
	await hud.fade(1, 1.2)
	Snd.music("", 2.0)
	Save.story.answers["chapter3"] = "done"
	Save.write()
	await card("RL_01", "RL_02", 4.6)
	busy = false                                                       # Chapter 4 follows at once (chapter4.gd)
