class_name Chapter1 extends Story
## Chapter 1, "Thư Về / The Letter Home". The tools (say, use, work, inspect ...) are those of story.gd; the scenes follow behind the prologue.
## Ids that begin with "x_" are extras: never hinted at while something else is open.
const CH1 := ["c1_home", "c1_altar", "c1_chores", "c1_rounds", "c1_voice", "c1_end"]
func order() -> Array: return ORDER + CH1
func phone_free() -> bool: return super() or scene in ["c1_junction", "c1_road", "c1_tree", "c1_bridge"] and not busy and not speaking and held == null and phone.lcd.mode not in ["ring", "alarm", "call"] and has_phone and not hud.choosing and p.seat == Vector3.INF

## The prologue no longer ends in the menu: its last card is the first of this chapter.
func _end() -> void:
	hud.fade(1, 0)
	Mood.night = 0.9
	Snd.sfx("bus_door")
	await wait(1.4)
	await card("CREDIT_09", "CREDIT_10", 5.0)
	Save.reach(order()[ORDER.size()])
func card(a: String, b: String, seconds: float) -> void:
	Snd.sfx("boom", Vector3.INF, -2)
	hud.big.text = Lang.line(a)
	hud.small.text = Lang.line(b)
	hud.big.modulate.a = 0
	hud.small.modulate.a = 0
	var t := create_tween()
	t.tween_property(hud.big, "modulate:a", 1.0, 0.8)
	t.tween_property(hud.small, "modulate:a", 1.0, 1.4)
	await wait(seconds + 2.2)
	t = create_tween().set_parallel()
	t.tween_property(hud.big, "modulate:a", 0.0, 1.0)
	t.tween_property(hud.small, "modulate:a", 0.0, 1.0)
	await wait(1.2)
	hud.big.text = ""
	hud.small.text = ""

# ---------- small helpers ----------
## Something he can use: the names of nodes in the model, or a box.
func spot(id: String, where: Variant, verb := "look", near := 0.0) -> Dictionary:
	room.cool(id)
	var e: Dictionary = room.hot_node(id, where, n(id), verb) if where is Array else room.hot(id, where, n(id), verb)
	if near > 0.0: e["near"] = near
	return e
func extra(id: String, where: Variant, ids: Array, near := 0.0) -> void:
	spot(id, where, "look", near)
	on(id, func():
		off(id)
		await lines(ids))
## Things to be done in any order: {task: [id, what happens]}.
func chore(task: String, id: String, f: Callable) -> void:
	on(id, func():
		off(id)
		await f.call()
		if task != "": hud.done(task))
func all_done() -> void: await until(func(): return hud.open_tasks().is_empty() and not busy)
func quick(from: float, to: float, seconds: float, f: Callable) -> void:      ## run f(value) every moment of these seconds
	var t := 0.0
	var me := scene
	while t < seconds:
		f.call(lerpf(from, to, t / seconds))
		t += await tick
		if scene != me: return
	f.call(to)

# ---------- the house ----------
## stage 0 he has just come in by the gate; 1 the lamp is in his hand; 2 the front door is barred; 3 everything is barred and he can lie down.
func _house(stage: int) -> House:
	var fresh := not room is House
	var h: House = main.open("house") if fresh else room
	for e in h.things.duplicate(): if e.has("id"): h.cool(e.id)
	has_phone = false
	if fresh and stage > 0:
		p.put([Vector3.ZERO, Vector3(-0.35, 0.17, -3.2), Vector3(0.0, 0.17, -1.0), Vector3(-0.1, 0.17, -2.4)][stage], 0.0)
		hud.fade(1, 0)
		hud.fade(0, 1.2)
	h.door("gate", false, 0.0)
	h.bar("gate", stage > 0, false)
	h.vis("matches", stage == 0)
	h.vis("bar_side", stage == 0 or stage == 3)
	h.barred.side = stage == 0 or stage == 3
	if stage > 0:
		h.find("food_cover").position = Vector3(1.75, House.FLOOR + 0.02, -1.35)
		h.light("stove", stage == 1, 0.55)
		if fresh or stage == 3: h.door("front", false, 0.0)
	h.bar("front", stage >= 2, false)
	if fresh or stage == 3: h.door("side", stage in [1, 2], 0.0)
	for q in ["win0", "win1"]: h.bar(q, stage == 3, false)
	for l in ["lamp_table", "lamp_altar"]: if stage == 3: h.light(l, true, 0.9)
	if stage in [1, 2]: lamp_up(true)
	h.vis("mat_roll", stage < 3)
	for q in ["mat_down", "blanket_down"]: h.vis(q, stage == 3)
	h.vis("pillow", stage == 3)
	if stage == 3: h.find("knife").transform = Transform3D(Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.UP, 0.2), Vector3(-0.12, House.FLOOR + 0.03, -3.5))
	h.moon = 0.35
	h.muffled = true
	Snd.room(0.10, 0.4)
	Snd.beds({"lane_dead": 0.2}, 2.0)
	if stage > 0: _inside(1.0)
	return h
## The house at night: wood, a gecko, wind in the thatch; the insects are behind the walls.
func _inside(seconds := 2.5) -> void: Snd.air({"night_house": 0.9, "night_insects": 0.3, "night_wind": 0.25}, {"far_dog": 45.0, "bamboo_groan": 30.0}, seconds)
func _outside(seconds := 1.0) -> void: Snd.air({"night_insects": 0.8, "night_wind": 0.5, "night_frogs": 0.35}, {"far_dog": 30.0, "owl": 40.0, "bamboo_groan": 20.0}, seconds)

## The lamp in his hand, or back on the table.
func lamp_up(on_: bool) -> void:
	var h: House = room
	drop_hand()
	h.vis("lamp_table", not on_)
	if not on_: return
	h.light("lamp_table", false)
	_carry = Node3D.new()
	for q in ["lamp_table", "lamp_table_flame"]:
		var m := h.find(q).duplicate() as MeshInstance3D
		m.visible = true
		m.position = Vector3(0, -0.12 if q == "lamp_table" else 0.015, 0)
		m.rotation = Vector3.ZERO
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_carry.add_child(m)
	_carry.scale = Vector3.ONE * 0.62
	_carry.position = Vector3(0.07, -0.05, -0.04)
	p.hand.add_child(_carry)
	h.held = h.hand_light("lamp")
	_carry.add_child(h.held)
## A match: a circle as wide as a hand, ten seconds long; then the next one.
var _striking := false
func _matches(h: House) -> void:
	_striking = true
	var me := scene
	while _striking and scene == me:
		drop_hand()
		_carry = Node3D.new()
		var stick := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.004, 0.06, 0.004)
		stick.mesh = b
		stick.material_override = Place.surface("wood_pale")
		_carry.add_child(stick)
		var f := h.find("lamp_table_flame").duplicate() as MeshInstance3D
		f.visible = true
		f.position = Vector3(0, 0.03, 0)
		f.scale = Vector3.ONE * 0.6
		_carry.add_child(f)
		_carry.position = Vector3(0.02, 0.03, 0.02)
		p.hand.add_child(_carry)
		h.held = h.hand_light("match")
		_carry.add_child(h.held)
		Snd.sfx("match", Vector3.INF, -2)
		var t := 0.0
		while t < 10.0 and _striking and scene == me: t += await tick
		if not _striking or scene != me: return
		drop_hand()
		h.held = null
		await wait(1.0)

func _c1_home() -> void:
	var h := _house(0)
	hud.fade(1, 0)
	Mood.night = 0.95
	h.moon = 0.9
	p.put(Vector3(0, 0.05, 7.3), 0.0)
	Snd.sfx("door_close" if Snd.has("door_close") else "block", h.at("gate_a"), -4, 0.9)
	_outside()
	hud.place_card("c_home")
	hud.fade(0, 1.6)
	hud.task(["CT_13"])
	spot("front", Place.box(0, 0.5, 0.0, 1.1, 1.3, 0.2), "open")
	await use("front")
	room.cool("front")
	busy = true
	await h.door("front", true, 1.5)
	h.breath.emitting = true
	_inside()
	hud.done("CT_13")
	await say("CF_01")
	create_tween().tween_property(h, "moon", 0.22, 2.5)
	busy = false
	# the dark: a niche by the door, a match, a lamp
	hud.task(["CT_14"])
	spot("matches", Place.box(-1.02, 1.28, -0.16, 0.30, 0.30, 0.20), "touch", 1.4)
	await use("matches")
	h.cool("matches")
	h.vis("matches", false)
	await work("drag", {"paths": [Vector2.RIGHT], "every": 2.0}, "match", "w_strike")
	_matches(h)
	await lines(["CF_03", "CF_02"])
	hud.done("CT_14")
	hud.add_task("CT_15")
	hud.add_task("CT_16")
	spot("cover", ["food_cover"], "lift", 1.5)
	chore("CT_15", "cover", func():
		h.cool("cover")
		p.frozen = true
		var c := h.find("food_cover")
		p.look_to(h.at("food_cover"), 0.7)
		Snd.sfx("cloth", h.at("food_cover"), -4)
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(c, "position:y", c.position.y + 0.40, 0.8)
		await wait(1.0)
		p.zoom(44, 1.2)
		await lines(["CF_04", "CF_05"])
		p.zoom(62, 0.5)
		t = create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(c, "position", Vector3(1.75, House.FLOOR + 0.02, -1.35), 0.7)
		p.frozen = false)
	spot("lamp_table", ["lamp_table"], "light", 1.5)
	chore("CT_16", "lamp_table", func():
		_striking = false
		h.cool("lamp_table")
		await wait(0.1)
		Snd.sfx("match", h.at("lamp_table"))
		h.light("lamp_table", true)
		await wait(0.9)
		lamp_up(true)
		await say("CF_06"))
	await all_done()
	# everybody's bed
	hud.task(["CT_17", "CT_18", "CT_19", "CT_20"])
	spot("bed_parents", Place.box(-4.0, 0.5, -4.2, 1.1, 0.45, 1.8), "look", 1.5)
	chore("CT_17", "bed_parents", func(): await say("CF_08"))
	spot("bed_tham", ["nappies"], "look", 1.5)
	chore("CT_18", "bed_tham", func(): await lines(["CF_09", "CF_10"]))
	spot("bed_ti", ["exercise_book"], "look", 1.5)
	chore("CT_19", "bed_ti", func(): await say("CF_11"))
	spot("bed_own", Place.box(4.2, 0.5, -1.2, 0.8, 0.45, 1.7), "look", 1.5)
	chore("CT_20", "bed_own", func(): await say("CF_12"))
	_house_extras(h)
	await all_done()
	# the one warm place
	await say("CF_23")
	hud.task(["CT_21"])
	_outside(4.0)
	h.band_loud = -80.0
	spot("bar_side", ["bar_side"], "unbar", 1.5)
	await use("bar_side")
	h.cool("bar_side")
	h.bar("side", false)
	await h.door("side", true)
	spot("stove", Place.box(10.1, 0.15, -4.35, 0.8, 0.5, 0.6), "light", 1.6)
	await use("stove")
	h.cool("stove")
	h.vis("straw_wisp", true)
	Snd.sfx("sweep", h.at("stove_fire"), -4)
	await wait(0.9)
	Snd.sfx("match", h.at("stove_fire"))
	h.light("stove", true, 1.5)
	var fire := Snd.src("straw_fire", h, h.at("stove_fire"), 0, 1.4)
	await wait(1.0)
	Snd.sfx("bucket_pour", h.at("water_jar"), -4)
	await say("CF_24")
	Snd.sfx("bucket_pour", h.at("cook_pot"), -8, 1.3)
	var steam := h.steam(h.at("cook_pot") + Vector3(0, 0.25, 0), 0.10, 12)
	var bubble := Snd.src("boil", h, h.at("cook_pot"), -4)
	await wait(2.6)
	_at_the_door(h)
	await wait(1.4)
	spot("cook_pot", ["cook_pot"], "eat", 1.6)
	await use("cook_pot")
	h.cool("cook_pot")
	p.frozen = true
	for i in 3:
		Snd.sfx("sip", Vector3.INF, -3)
		main.warm()
		await wait(1.3)
	await say("CF_13")
	p.frozen = false
	bubble.stop()
	steam.emitting = false
	hud.done("CT_21")
	create_tween().tween_property(fire, "volume_db", -40.0, 6.0)
	h.door("front", false, 0.0)                                  # he left it open. Nobody says a word about it
	await wait(1.5)

## While the water boils: one pair, in the doorway of the kitchen, at the height of a knee.
func _at_the_door(h: House) -> void:
	Snd.hold_breath(5.0, 0.4)
	var e := Eyes.open(h, p)
	e.add(Vector3(6.75, 0.50, -3.35), 1.6, 0.8)
	var gone := [false]
	e.went.connect(func(at: Vector3):
		gone[0] = true
		Snd.sfx("rat_run", at, 2))
	await wait(1.6)
	if not gone[0]: Snd.sfx("block", Vector3(6.75, 0.3, -3.35), -14, 1.4)
	await until(func(): return gone[0] or scene != "c1_home")
	if is_instance_valid(e): e.queue_free()
func _house_extras(h: House) -> void:
	extra("x_tin", ["biscuit_tin"], ["CF_07"], 1.7)
	extra("x_photo", ["wedding_photo", "clean_square"], ["CF_20"], 1.5)
	extra("x_calt", ["calendar_tham"], ["CF_19"], 1.5)
	extra("x_cal", ["calendar_day"], ["CF_16"], 1.5)
	extra("x_draw", ["drawing_ti"], ["CF_18"], 1.7)
	extra("x_marble", ["marble_ti"], ["CF_21"], 1.7)
	extra("x_cert", ["certificate"], ["CF_17"], 1.7)
	extra("x_ash", ["ash_nest"], ["CF_15"], 1.7)
	extra("x_bin", Place.box(8.02, 0.8, -4.36, 0.8, 0.4, 0.8), ["CF_14"], 1.5)

func _c1_altar() -> void:
	var h := _house(1)
	Mood.night = 0.95
	_house_extras(h)
	hud.task(["CT_22"])
	spot("altar", ["incense_bowl"], "look", 1.5)
	await use("altar")
	h.cool("altar")
	p.frozen = true
	p.look_to(h.at("incense_bowl"), 0.6)
	p.zoom(40, 1.0)
	await lines(["CG_01", "CG_02"])
	p.zoom(62, 0.6)
	p.frozen = false
	spot("photos", ["photo_0", "photo_1"], "count", 1.5)
	spot("tin", ["tin_incense"], "open", 1.5)
	var seen := [0]
	on("tin", func():
		off("tin")
		p.frozen = true
		p.look_to(h.at("tin_incense") + Vector3.UP * 0.15, 0.5)
		for i in 3:
			Snd.sfx("match", Vector3.INF, -2)
			await wait(0.8)
			main.pulse(0.3)
			await wait(0.5)
		await lines(["CG_07", "CG_03"])
		p.frozen = false
		seen[0] += 1)
	on("photos", func():
		off("photos")
		p.frozen = true
		p.zoom(36, 0.8)
		await p.look_to(h.at("photo_0") + Vector3.UP * 0.14, 0.6)
		await wait(0.6)
		await p.look_to(h.at("photo_1") + Vector3.UP * 0.14, 0.8)
		await say("CG_04")
		await p.look_to(h.at("photo_0") + Vector3.UP * 0.14, 0.7)
		await p.look_to(h.at("photo_1") + Vector3.UP * 0.14, 0.7)
		await lines(["CG_05", "CG_06"])
		p.zoom(62, 0.6)
		p.frozen = false
		seen[0] += 1)
	await until(func(): return seen[0] >= 2 and not busy)
	# light along the wood
	spot("low", Place.box(0.0, 1.26, -5.0, 1.2, 0.08, 0.5), "lower", 1.5)
	await use("low")
	h.cool("low")
	Snd.sfx("cloth", Vector3.INF, -8)
	p.frozen = true
	p.still = true
	h.held.light_energy = 0.0
	h.held.set_meta("e", 0.12)
	h.vis("track", true)
	h.vis("grain", true)
	var flat := h.lamp(Vector3(-0.62, 1.36, -4.95), Color(1.0, 0.70, 0.36), 1.5, 1.9, true)
	p.look_to(h.at("track") if h.at("track").length() > 1.0 else Vector3(0.27, 1.29, -4.95), 0.8)
	p.zoom(34, 1.6)
	await wait(2.6)
	p.look_to(Vector3(0.275, 1.30, -5.145), 1.2)
	p.zoom(14, 2.0)
	await wait(4.0)
	# feet in the yard
	Snd.sfx("feet_yard", Vector3(0, 0.4, 3.2), 4)
	hud.hear("CS_09")
	hud.done("CT_22")
	await wait(1.2)
	p.zoom(62, 0.5)
	p.still = false
	flat.queue_free()
	h.held.set_meta("e", 1.25)
	Snd.sfx("laugh", Vector3(-1.2, 0.8, 3.0), -8, 1.25)
	await wait(1.0)
	Snd.sfx("breath_ear", Vector3(0.8, 0.8, 2.4), -10, 1.2)
	hud.hear("CS_10")
	p.look_to(Vector3(0, 1.2, 0), 0.6)
	await say("CH_01")
	p.frozen = false
	hud.task(["CT_23"])
	spot("front", Place.box(0, 0.5, -0.10, 1.1, 1.3, 0.2), "open")
	await use("front")
	h.cool("front")
	h.moon = 1.0
	await h.door("front", true, 0.6)
	h.muffled = false
	Snd.beds({"lane_dead": 0.4}, 0.4)
	Snd.hold_breath(0.0, 0.1)                                      # not one insect
	await wait(1.6)
	await say("CH_06")
	hud.task(["CT_24"])
	extra("x_bowl", ["cat_bowl"], ["CH_05"], 1.5)
	spot("gate", Place.box(0, 0.6, 8.85, 1.4, 0.8, 0.3), "look", 1.5)
	await use("gate")
	h.cool("gate")
	await say("CH_02")
	await wait(0.4)
	await say("CH_03")
	Snd.room(0.35, 0.9)
	await wait(1.8)
	Snd.room(0.08, 0.4)
	await say("CH_04")
	# he turns round: something has gone in before him
	var in_ := Eyes.open(h, p)
	in_.add(Vector3(-0.30, 0.62, -1.5), 3.4, 0.45)
	in_.went.connect(func(at: Vector3):
		Snd.sfx("rat_run", at, 3)
		p.shake(0.15))
	hud.done("CT_24")
	hud.add_task("CT_25")
	spot("bar_front", Place.box(0, 0.9, -0.12, 1.2, 0.5, 0.14), "bar", 1.3)["front"] = Vector3(0, 0, -1)
	await use("bar_front")
	h.cool("bar_front")
	await _shut_front(h, true)
	hud.done("CT_25")
	# five seconds of his own heart
	p.frozen = true
	p.still = true
	p.look_to(Vector3(0, 1.3, -4), 0.7)
	Snd.beds({}, 0.3)
	Snd.silence()
	await wait(4.6)
	for i in 2:
		Snd.sfx("near_drum", Vector3(0, 1.1, 0.25), 9)
		Snd.sfx("thud", Vector3(0, 1.0, 0.1), 5)
		p.shake(0.65 if i == 0 else 0.45)
		main.pulse(0.9)
		for q in ["front_a", "front_b"]:
			var leaf := h.find(q)
			var t := create_tween()
			t.tween_property(leaf, "rotation:y", leaf.get_meta("yaw") + (-0.05 if q == "front_a" else 0.05), 0.04)
			t.tween_property(leaf, "rotation:y", leaf.get_meta("yaw"), 0.10)
		await wait(0.42)
	hud.hear("CS_11")
	p.still = false
	await p.look_to(Vector3(0, 1.1, 0), 0.35)
	await wait(1.6)
	p.frozen = false

## He shuts the front door behind him and pushes the bar home.
func _shut_front(h: House, by_hand: bool) -> void:
	if p.global_position.z > -0.55:
		p.frozen = true
		p.carry(Vector3(0, 0, -0.55 - p.global_position.z))
	h.moon = 0.35
	h.muffled = true
	await h.door("front", false, 0.5, "door_slam" if not by_hand else "door_creak")
	if by_hand: await work("drag", {"paths": [Vector2.RIGHT], "every": 2.0}, "cloth", "w_bar")
	h.bar("front", true)
	p.frozen = false

func _c1_chores() -> void:
	var h := _house(2)
	Mood.night = 0.9
	_house_extras(h)
	await say("CI_01")
	hud.task(["CT_32", "CT_26", "CT_27", "CT_28", "CT_29", "CT_30"])
	spot("hinge_front", Place.box(-0.62, 1.45, -0.12, 0.16, 0.36, 0.20), "oil", 1.4)
	chore("CT_32", "hinge_front", func():
		Snd.sfx("drip" if Snd.has("drip") else "sip")
		await wait(0.8)
		await say("CI_02"))
	spot("hinge_kitchen", Place.box(7.25, 1.30, -3.30, 0.30, 0.4, 0.24), "oil", 1.5)
	chore("CT_26", "hinge_kitchen", func():
		Snd.sfx("drip" if Snd.has("drip") else "sip")
		await wait(0.8)
		p.frozen = true
		var leaf := h.find("kitchen_leaf")
		var yaw: float = leaf.get_meta("yaw")
		for i in 3:
			Snd.sfx("oc", h.at("kitchen_leaf"), [2, -8, -30][i], 1.0)
			var t := create_tween().set_trans(Tween.TRANS_SINE)
			t.tween_property(leaf, "rotation:y", yaw + 0.55, 0.7)
			t.tween_property(leaf, "rotation:y", yaw, 0.7)
			await wait(1.5)
		p.frozen = false
		spot("bar_side", Place.box(4.60, 0.95, -3.72, 0.24, 0.40, 0.9), "bar", 1.5)["front"] = Vector3(-1, 0, 0)
		chore("CT_27", "bar_side", func():
			h.cool("bar_side")
			p.frozen = true
			if p.global_position.x > 4.1: p.carry(Vector3(4.05 - p.global_position.x, 0, 0))
			await h.door("side", false)
			p.frozen = false
			h.bar("side", true)))
	var wins := [0]
	for w in ["win0", "win1"]:
		spot("bar_" + w, Place.box(-3.4 if w == "win0" else 2.9, 1.0, -0.16, 1.0, 0.5, 0.16), "bar", 1.5)
		on("bar_" + w, func():
			off("bar_" + w)
			h.bar(w, true)
			wins[0] += 1
			if wins[0] == 2: hud.done("CT_28"))
	var lamps := [0]
	spot("lamp_table", Place.box(1.32, 0.82, -2.35, 0.24, 0.34, 0.24), "light", 1.5)
	on("lamp_table", func():
		off("lamp_table")
		h.cool("lamp_table")
		Snd.sfx("put_down", h.at("lamp_table"))
		lamp_up(false)
		h.light("lamp_table", true, 1.2)
		await _two(lamps))
	spot("lamp_altar", ["lamp_altar"], "light", 1.5)
	on("lamp_altar", func():
		off("lamp_altar")
		Snd.sfx("match", h.at("lamp_altar"))
		h.light("lamp_altar", true, 1.0)
		await _two(lamps))
	spot("knife", ["knife"], "take", 1.7)
	chore("CT_30", "knife", func():
		h.cool("knife")
		Snd.sfx("pick_up")
		h.find("knife").transform = Transform3D(Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.UP, 0.2), Vector3(-0.12, House.FLOOR + 0.03, -3.5))
		await say("CI_04"))
	if "marble" in Save.story.bag:
		spot("x_marble", ["marble_ti"], "give", 1.7)
		on("x_marble", func():
			off("x_marble")
			var m := _item("marble_item")
			h.add_child(m)
			m.global_position = h.at("marble_ti") + Vector3(0.05, 0.0, 0.02)
			Snd.sfx("put_down", h.at("marble_ti"), -8)
			await say("CI_06"))
	await all_done()
	hud.task(["CT_31"])
	spot("mat", ["mat_roll"], "take", 1.6)
	await use("mat")
	h.cool("mat")
	Snd.sfx("unfold" if Snd.has("unfold") else "cloth")
	h.vis("mat_roll", false)
	for q in ["mat_down", "blanket_down", "pillow"]: h.vis(q, true)
	spot("mat", ["mat_down", "blanket_down"], "lie", 1.6)
	await use("mat")
	h.cool("mat")
	await lie_down()
	await say("CI_05")
	hud.done("CT_31")
	await hud.fade(1, 1.6)
	await wait(0.6)
func _two(c: Array) -> void:
	c[0] += 1
	if c[0] == 2:
		hud.done("CT_29")
		await say("CI_03")

const MAT := Vector3(-0.72, -0.16, -3.78)              ## his head lies here, and looks at the door
func lie_down(quickly := false) -> void:
	p.frozen = true
	if not quickly: await hud.fade(1, 0.35)
	if p.seat == Vector3.INF: p.put(Vector3(-0.02, 0.17, -2.9), PI)
	p.sit(MAT, PI, false, 1.7, 0.16)
	Snd.sfx("cloth", Vector3.INF, -6)
	if not quickly: await hud.fade(0, 0.5)
	p.frozen = false

## The band walks from one point of its way round the house to another (0 the gate, 0.4 the kitchen side, 0.6 behind, 0.8 the altar side).
var _round := 0
func march(u0: float, u1: float, seconds: float, loud := -3.0, shine := 1.0) -> void:
	_round += 1
	var me := _round
	var h: House = room
	h.strike_up()
	Snd.hold_breath(0.0, 1.2)
	var l0 := h.band_loud if h.band_loud > -60.0 else -34.0
	var g0 := h.glow
	var t := 0.0
	while t < seconds and me == _round and room == h:
		var k := clampf(t / minf(2.5, seconds * 0.5), 0.0, 1.0)
		h.band_place = House.on_round(fposmod(lerpf(u0, u1, t / seconds), 1.0))
		h.band_loud = lerpf(l0, loud, k)
		h.glow = lerpf(g0, shine, k)
		t += await tick
func fade_band(seconds: float) -> void:
	_round += 1
	var me := _round
	var h: House = room
	var a := h.band_loud
	var g := h.glow
	var t := 0.0
	while t < seconds and me == _round and room == h:
		h.band_loud = lerpf(a, -50.0, t / seconds)
		h.glow = lerpf(g, 0.0, t / seconds)
		t += await tick
	if me == _round and room == h:
		h.hush_band()
		Snd.sing(7.0)

func _c1_rounds() -> void:
	var h := _house(3)
	hud.fade(1, 0)
	Mood.night = 0.95
	await lie_down(true)
	hud.place_card("c_night")
	await hud.fade(0, 2.0)
	await _cough_round(h)
	await _gap_round(h)
	await _earth_round(h)
	await _roof_round(h)
	await _last_round(h)

## J2: Dad's cough, and the band inside the house.
func _cough_round(h: House) -> void:
	await wait(2.0)
	march(0.02, 0.92, 15.0, -7.0, 0.6)
	await wait(9.0)
	await march(0.97, 1.0, 3.0, -12.0, 0.5)
	fade_band(1.5)
	Snd.sfx("cough_old", Vector3(0.1, 1.45, 0.9), 6)
	hud.hear("CS_12")
	await wait(1.7)
	Snd.sfx("cough_old", Vector3(0.1, 1.45, 0.7), 6)
	hud.help("h_up", 9.0)
	p.can_rise = true
	spot("bar_front", ["bar_front"], "unbar", 1.4)
	await _use_or("bar_front", 15.0)
	var went: bool = p.seat == Vector3.INF
	if went and h.barred.front: await _use_or("bar_front", 12.0)      # he is up and on his way: give him the time
	h.cool("bar_front")
	hud.met()
	if p.seat == Vector3.INF and p.global_position.z > -1.6:
		await say("CJ_01")
		p.frozen = true
		h.bar("front", false)
		h.moon = 1.0
		await h.door("front", true, 0.8)
		h.muffled = false
		p.look_to(Vector3(0, 0.9, 8.9), 1.0)
		await wait(1.6)
		await say("CJ_06")
		await wait(1.2)
		# JUMP 2, behind him, at the altar
		h.strike_up()
		h.band_place = Vector3(0, 1.3, -4.7)
		h.band_loud = 5.0
		h.glow = 1.6
		Snd.sfx("near_drum", Vector3(0, 1.2, -4.6), 8)
		Snd.sfx("scare", Vector3(0, 1.2, -4.6), -8)
		for q in ["lamp_table", "lamp_altar"]: h.flames[q].set_meta("e", 0.15)
		var row := Eyes.open(h, p)
		row.brave = true
		for q in [-0.95, -0.5, -0.08, 0.42, 0.9]: row.add(Vector3(q, 0.55 + 0.09 * sin(q * 9.0), -4.2))
		p.shake(0.6)
		main.pulse(1.0)
		hud.hear("CS_13")
		await p.look_to(Vector3(0, 1.3, -4.9), 0.55)
		await wait(0.9)
		h.hush_band()
		row.queue_free()
		for q in ["lamp_table", "lamp_altar"]: h.flames[q].set_meta("e", 0.9)
		await wait(1.8)
		march(0.6, 0.75, 5.0, -12.0, 0.3)
		p.frozen = false
		spot("bar_front", Place.box(0, 0.9, -0.12, 1.2, 0.5, 0.14), "bar", 1.5)
		await _use_or("bar_front", 14.0)
		h.cool("bar_front")
		await _shut_front(h, false)
		fade_band(2.0)
	else:
		p.can_rise = false
		if p.seat == Vector3.INF: await lie_down()
		Snd.sfx("cough_old", Vector3(0.1, 1.45, 0.25), 8)
		await wait(2.2)
		h.strike_up()
		h.band_place = Vector3(0, 1.3, -4.7)
		h.band_loud = -14.0
		h.glow = 0.25
		hud.hear("CS_13")
		await wait(4.5)
		await fade_band(2.0)
	await say("CJ_02")

## J3: an eye to the gap in the window board.
func _gap_round(h: House) -> void:
	p.can_rise = true
	await wait(2.0)
	march(0.0, 0.10, 14.0, -5.0, 0.8)
	spot("gap", ["shutter_1", "bar_win1"], "peek", 1.5)
	hud.help("h_up" if p.seat != Vector3.INF else "h_gap", 5.0)
	await _use_or("gap", 13.0)
	var looked := p.seat == Vector3.INF and Vector2(p.global_position.x - 2.9, p.global_position.z + 0.5).length() < 1.6
	h.cool("gap")
	if not looked:
		await march(0.10, 0.42, 9.0, -4.0, 1.0)              # the red slides over the walls instead
		await fade_band(1.5)
		return
	p.frozen = true
	p.still = true
	await hud.fade(1, 0.25)
	var was := [p.global_position, p.rotation.y]
	_round += 1
	h.glow = 0.0
	for q in ["shutter_1", "bar_win1", "slit_win1"]: h.vis(q, false)
	for l in h.flames: h.flames[l].visible = false
	h.moon = 0.8
	h.muffled = false
	p.set_physics_process(false)
	p.global_position = Vector3(2.99, -0.30, -0.045)
	p.rotation.y = PI + 0.12
	p.cam.rotation.x = -0.12
	slit(true)
	var dome := h.find("parasol").duplicate() as MeshInstance3D
	h.add_child(dome)
	dome.visible = true
	await hud.fade(0, 0.3)
	h.strike_up()
	h.band_loud = -5.0
	h.glow = 1.0
	var shirt := h.find("yard_shirt")
	var sy := shirt.position.y
	var dust := h.particles(Color(0.75, 0.45, 0.32, 0.22), 50, 1.4, Vector3.ZERO, Vector3(0.7, 0.05, 0.4), 0.12, true)
	await quick(0.0, 1.0, 9.0, func(k: float):
		var at := Vector3(lerpf(-3.4, 7.2, k), 0.0, lerpf(3.6, 2.2, sin(k * PI)))
		h.band_place = at + Vector3(0, 0.45, 0)
		dome.position = at + Vector3(0, 0.12 + 0.02 * sin(k * 90.0), 0)
		dome.rotation = Vector3(0.06 * sin(k * 60.0), k * 7.0, 0.05 * sin(k * 47.0))
		dust.position = at + Vector3(0, 0.08, 0)
		var lift := clampf(1.0 - absf(at.x + 2.2) / 1.1, 0.0, 1.0)
		shirt.position.y = sy + 0.10 * lift
		shirt.rotation.x = 0.5 * lift)
	shirt.position.y = sy
	shirt.rotation.x = 0.0
	dust.emitting = false
	h.band_loud = -40.0
	h.glow = 0.0
	Snd.silence()
	await wait(2.4)                                                # the yard is empty. Then something looks in
	var in_ := Eyes.open(h, p)
	in_.brave = true
	in_.add(p.cam.global_position - p.cam.global_basis.z * 0.46, 0.0, 9.0, 0.10)
	Snd.sfx("scare", Vector3.INF, -11)
	Snd.sfx("teeth", Vector3.INF, -2)
	p.shake(0.7)
	main.pulse(1.0)
	await wait(0.30)
	await hud.fade(1, 0.04)
	in_.queue_free()
	await wait(0.5)
	dome.queue_free()
	slit(false)
	for q in ["shutter_1", "bar_win1"]: h.vis(q, true)
	for l in h.flames: h.flames[l].visible = true
	h.moon = 0.35
	h.muffled = true
	p.set_physics_process(true)
	p.put(was[0], was[1])
	hud.fade(0, 0.3)
	p.still = false
	p.frozen = false
	march(0.30, 0.42, 4.0, -10.0, 0.5)
	await wait(2.0)
	fade_band(2.0)
	Snd.beds({"lane_dead": 0.2}, 3.0)
	dust.queue_free()
## Two black boards at the edge of the picture: he looks through a crack.
var _boards: Array = []
func slit(on_: bool) -> void:
	for b in _boards: if is_instance_valid(b): b.queue_free()
	_boards.clear()
	if not on_: return
	for s in 2:
		var r := ColorRect.new()
		r.color = Color(0.012, 0.010, 0.008)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.anchor_left = 0.0 if s == 0 else 0.72
		r.anchor_right = 0.30 if s == 0 else 1.0
		hud.add_child(r)
		hud.move_child(r, 0)
		_boards.append(r)

## J4: something small pushes earth in under the side door.
func _earth_round(h: House) -> void:
	await wait(3.0)
	march(0.34, 0.47, 12.0, -6.0, 0.9)
	await wait(2.0)
	hud.hear("CS_14")
	p.can_rise = true
	h.vis("heap", true)
	var heap := h.find("heap")
	heap.scale = Vector3(0.2, 0.2, 0.2)
	var dig := [true]
	var digging := func():
		while dig[0] and is_instance_valid(heap):
			Snd.sfx("earth", heap.global_position, 5)
			heap.scale = heap.scale.lerp(Vector3.ONE, 0.18)
			await wait(randf_range(0.7, 1.2))
	digging.call()
	spot("side", ["side_leaf", "bar_side"], "press", 1.5)
	hud.help("h_up" if p.seat != Vector3.INF else "h_door", 7.0)
	await _use_or("side", 16.0)
	h.cool("side")
	if p.seat == Vector3.INF and Vector2(p.global_position.x - 4.7, p.global_position.z + 3.7).length() < 2.0:
		await work("drag", {"paths": [Vector2.UP, Vector2.UP], "every": 0.4}, "bed_creak", "w_lean")
		dig[0] = false
		await wait(1.1)
		Snd.sfx("thud", Vector3(4.6, 0.4, -3.7), 7)                    # and once, from the other side, with all its weight
		Snd.sfx("door_slam", Vector3(4.6, 0.4, -3.7), -2)
		p.shake(0.6)
		main.pulse(0.9)
		await wait(0.9)
		var glow_ := h.lamp(Vector3(4.2, 0.4, -3.7), Color(1.0, 0.66, 0.32), 1.1, 3.0)        # he sets a light down beside it
		Snd.sfx("put_down", Vector3(4.2, 0.2, -3.7))
		h.flames["floor"] = glow_
	else: await wait(3.0)
	dig[0] = false
	heap.scale = Vector3.ONE
	await fade_band(2.5)

## J5: heavy steps over the tiles, the other way round. And in the kitchen the hinge he oiled.
func _roof_round(h: House) -> void:
	await wait(2.5)
	await march(0.60, 0.72, 5.0, -8.0, 0.6)
	await fade_band(0.4)
	Snd.beds({}, 0.5)
	Snd.hold_breath(0.0, 0.5)
	await wait(1.2)
	hud.hear("CS_15")
	var up := [Vector3(3.6, 3.4, -4.2), Vector3(2.7, 3.7, -3.9), Vector3(1.8, 3.9, -3.5), Vector3(1.0, 4.0, -3.1), Vector3(0.3, 4.1, -2.8)]
	for i in up.size():
		Snd.sfx("tile_step", up[i], 6, 0.92)
		if i == 2: _flutter(h)
		await wait([1.3, 1.5, 1.4, 1.9, 1.2][i])
	await work("drag", {"paths": [Vector2.LEFT], "every": 2.0}, "cloth", "w_shield")
	for l in ["lamp_table", "lamp_altar"]: h.flames[l].set_meta("e", 0.9)
	await say("CJ_03")
	Snd.sfx("tile_step", Vector3(-1.4, 4.0, -2.7), 4, 0.9)
	await wait(2.2)
	Snd.sfx("oc", Vector3(8.6, 0.9, -4.2), 9)
	hud.hear("CS_16")
	await wait(2.6)
	Snd.sfx("oc", Vector3(8.6, 0.9, -4.2), 9)
	await wait(2.0)
	await say("CJ_04")
	Snd.beds({"lane_dead": 0.2}, 2.0)
	Snd.sing(5.0)
func _flutter(h: House) -> void: for l in ["lamp_table", "lamp_altar"]: h.flames[l].set_meta("e", 0.35)

## J6: all round, close, as quick as it can go. He is seven years old.
func _last_round(h: House) -> void:
	p.can_rise = false
	march(0.0, 1.99, 22.0, 0.0, 1.0)
	if p.seat == Vector3.INF:
		spot("mat", ["mat_down", "blanket_down"], "lie", 1.6)
		await _use_or("mat", 12.0)
		h.cool("mat")
		if p.seat == Vector3.INF: await lie_down()
	await work("drag", {"paths": [Vector2.UP], "every": 2.0}, "cloth", "w_blanket")
	p.cam.rotation.x = 0.20
	await say("CJ_05")
	hud.hear("CS_18", 4.0)
	await until(func(): return h.band_loud > -3.0 or not h.band.is_empty())
	await wait(5.0)
	await fade_band(3.0)

# ---------- the voice, the claw ----------
func _c1_voice() -> void:
	var h := _house(3)
	Mood.night = 1.0
	h.vis("heap", true)
	await lie_down(true)
	hud.fade(0, 0.5)
	march(0.90, 1.0, 6.0, -10.0, 0.45)
	await wait(6.0)
	fade_band(1.5)
	await wait(2.0)
	var beat := [true]
	var drum := func():
		while beat[0] and scene == "c1_voice":
			Snd.sfx("far_drum" if Snd.has("far_drum") else "near_drum", Vector3(0, 0.7, 0.8), -6)
			await wait(1.7)
	drum.call()
	_line_from(Vector3(0, 1.4, 0.4))
	await say("CK_01")
	p.can_rise = true
	spot("bar_front", ["bar_front"], "unbar", 1.4)
	var opened := [false]
	on("bar_front", func(): opened[0] = true)
	await wait(3.0)
	if not opened[0]: await say("CK_02")
	var t := 0.0
	while t < 9.0 and not opened[0]: t += await tick
	if not opened[0]: await say("CK_03")
	t = 0.0
	while t < 6.0 and not opened[0]: t += await tick
	off("bar_front")
	h.cool("bar_front")
	beat[0] = false
	Save.story.answers["opened_door"] = "yes" if opened[0] else "no"
	Save.write()
	if opened[0]:
		p.frozen = true
		if not _heard("CK_03"): await say("CK_03")
		h.bar("front", false)
		h.moon = 1.0
		h.vis("mum_slippers", true)
		await h.door("front", true, 1.0)
		h.muffled = false
		await wait(1.0)
		p.look_to(h.at("mum_slippers"), 1.4)
		await wait(2.0)
		await say("CK_04")
		await wait(3.0)
		await _shut_front(h, false)
	p.can_rise = false
	if p.seat == Vector3.INF: await lie_down()
	await _claw(h)
var _voiced := {}
func say(id: String, by: Person = null) -> void:
	_voiced[id] = true
	await super(id, by)
func _heard(id: String) -> bool: return _voiced.has(id)
func _line_from(_p: Vector3) -> void: pass

func _claw(h: House) -> void:
	h.hush_band()
	Snd.silence()
	Snd.beds({}, 0.1)
	Snd.hold_breath(0.0, 0.1)
	hud.hear("CS_08", 3.0)
	await wait(5.0)
	var shut := false
	var closed_for := 0.0
	var scratched := 0
	var t := 0.0
	var next := 1.6
	spot("claw_eyes", Place.box(-0.72, -7.0, -3.5, 6, 10, 6), "shut_", 6.0)
	step = "claw_eyes"
	var press := [false]
	on("claw_eyes", func(): press[0] = true)
	while scratched < 4:
		var dt: float = await tick
		t += dt
		if press[0] or (not shut and closed_for == 0.0 and t > 9.0):
			press[0] = false
			shut = not shut
			_lids(1.0 if shut else 0.0, 0.5)
			room.thing("claw_eyes").verb = "open" if shut else "shut_"
			if not shut:
				h.vis("claws", scratched > 0)
				if scratched > 0: p.look_to(h.at("claws") if h.at("claws").length() > 1.0 else Vector3(-1.36, 0.17, -3.9), 0.6)
			t = 0.0
		if shut:
			closed_for += dt
			next -= dt
			if next <= 0.0:
				Snd.sfx("claw", p.cam.global_position + Vector3(-0.42 if p.rotation.y != 0.0 else 0.42, -0.14, 0.1), 4)
				if scratched == 0: hud.hear("CS_17", 4.0)
				scratched += 1
				next = [1.5, 1.3, 1.8, 1.0][scratched - 1]
		elif closed_for > 0.0 and t > 9.0: press[0] = true
	off("claw_eyes")
	h.cool("claw_eyes")
	step = ""
	hud.met()
	h.vis("claws", true)
	if not shut: await _lids(1.0, 0.4)
	await wait(1.8)
	# his eyes open once more by themselves
	var near_ := Eyes.open(h, p)
	near_.brave = true
	near_.add(p.cam.global_position - p.cam.global_basis.z * 0.50 + Vector3(0, 0.04, 0), 0.0, 9.0, 0.10)
	Snd.sfx("scare_big", Vector3.INF, -14)
	p.shake(0.6)
	await _lids(0.0, 0.10)
	await wait(0.22)
	await _lids(1.0, 0.08)
	near_.queue_free()
	await wait(2.4)
	Save.story.answers["chapter1"] = "done"
	Save.write()
func _c1_end() -> void: pass          ## journey.gd
