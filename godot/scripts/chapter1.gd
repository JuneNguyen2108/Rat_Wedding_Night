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
func quick(from: float, to: float, seconds: float, f: Callable) -> void:      ## run f(value) every moment of these seconds
	var t := 0.0
	var me := scene
	while t < seconds:
		f.call(lerpf(from, to, t / seconds))
		t += await tick
		if scene != me: return
	f.call(to)

# ---------- the house: one night, five bowls (docs/2027-01-01-chapter1-night-design.md) ----------
const TRAY := Vector3(0.92, 0.95, -2.15)
const COVER := Vector3(1.95, 0.17, -3.15)               ## where he puts the cover down
const UNDER := Vector3(4.24, -0.33, -1.15)              ## he lies here; his eyes are 0.62 m higher
var _walls: Array = []
## stage = how many bowls have been eaten. 0 he has just come in by the gate; 1 he is in the kitchen with the lamp; 2 at the altar, the front is barred;
## 3 he lay under his bed, the front door has fallen shut; 4 he is back inside, the lamp burns on the table.
func _house(stage: int) -> House:
	var fresh := not room is House
	var h: House = main.open("house") if fresh else room
	for e in h.things.duplicate(): if e.has("id"): h.cool(e.id)
	for w in _walls: if is_instance_valid(w): w.queue_free()
	_walls.clear()
	_unveil()
	has_phone = false
	h.band.clear()                                       # Snd.clear() has stopped them
	h.hush_band()
	if fresh and stage > 0:
		p.put([Vector3.ZERO, Vector3(8.1, 0.10, -3.55), Vector3(0.1, 0.17, -3.9), Vector3(3.35, 0.17, -1.2), Vector3(0, 0.17, -0.7)][stage], [0.0, PI / 2, PI, PI / 2, 0.0][stage])
		hud.fade(1, 0)
		hud.fade(0, 1.2)
	bowls(stage)
	h.door("gate", false, 0.0)
	h.bar("gate", stage in [1, 2], false)
	h.vis("matches", stage == 0)
	if stage > 0:
		h.find("food_cover").position = COVER
		h.door("front", false, 0.0)
	h.bar("front", stage in [1, 2, 4], false)
	h.door("side", stage in [1, 2], 0.0)
	h.bar("side", stage == 0 or stage > 2, false)
	for q in ["win0", "win1"]: h.bar(q, true, false)
	h.light("lamp_table", stage == 4, 0.9)
	h.light("lamp_altar", false)
	h.vis("lamp_table", true)
	if stage in [1, 2]: lamp_up(true)
	h.moon = 0.35
	h.muffled = true
	Snd.room(0.10, 0.4)
	Snd.beds({"lane_dead": 0.2}, 2.0)
	if stage > 0: _inside(1.0)
	return h
## Rice in the bowls: the first `eaten` are scraped clean, the fifth always steams.
func bowls(eaten: int) -> void:
	var h: House = room
	for k in 4: h.vis("rice_%d" % k, k >= eaten)
	if not h.has_meta("hot"): h.set_meta("hot", h.steam(h.at("rice_4") + Vector3(0, 0.05, 0), 0.032, 8))
	for q in ["sticks_up", "stool_5", "photo_1b", "photo_2b", "yard_sheet"]: h.vis(q, false)
	for q in ["photo_1", "photo_2", "sticks_flat", "rice_4"]: h.vis(q, true)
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

## Three knocks again and again from `at`, until he has come near `to`.
func _after(at: Vector3, to: Vector3, r: float, tip := "h_knock", sound := "knock3", every := 5.5) -> void:
	var on_way := [true]
	var me := scene
	var rap := func():
		while on_way[0] and scene == me:
			Snd.sfx(sound, at, 5)
			await wait(every)
	rap.call()
	hint = tip
	await reach(to, r)
	hint = ""
	on_way[0] = false
## How straight he looks at a place: 1 right at it, -1 it is behind him.
func _facing(at: Vector3) -> float: return ((at - p.cam.global_position) * Vector3(1, 0, 1)).normalized().dot((-p.cam.global_basis.z * Vector3(1, 0, 1)).normalized())
func _dim(v: float) -> void: if room.held and is_instance_valid(room.held): room.held.set_meta("e", v)

# ---------- 16. five bowls ----------
func _c1_home() -> void:
	var h := _house(0)
	hud.fade(1, 0)
	Mood.night = 0.95
	h.moon = 0.9
	h.find("bin_lid").set_meta("was", h.find("bin_lid").transform)
	h.find("bin_lid").transform = Transform3D(Basis(), Vector3(8.02, 1.225, -4.36))
	p.put(Vector3(0, 0.05, 7.3), 0.0)
	Snd.sfx("door_close", h.at("gate_a"), -4, 0.9)
	_outside()
	hud.place_card("c_home")
	hud.fade(0, 1.6)
	hud.task(["CT_13"])
	spot("front", Place.box(0, 0.5, 0.0, 1.1, 1.3, 0.2), "open")
	await use("front")
	room.cool("front")
	busy = true
	await h.door("front", true, 1.5)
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
	h.breath.emitting = true
	await say("CF_02")
	h.breath.emitting = false
	hud.done("CT_14")
	hud.add_task("CT_16")
	spot("lamp_table", ["lamp_table"], "light", 1.5)
	await use("lamp_table")
	_striking = false
	h.cool("lamp_table")
	await wait(0.1)
	Snd.sfx("match", h.at("lamp_table"))
	h.light("lamp_table", true)
	await wait(0.9)
	lamp_up(true)
	hud.done("CT_16")
	_house_extras(h)
	# the supper
	hud.add_task("CT_15")
	spot("cover", ["food_cover"], "lift", 1.5)
	await use("cover")
	h.cool("cover")
	p.frozen = true
	p.look_to(h.at("food_cover"), 0.6)
	await say("CM_01")
	await work("drag", {"paths": [Vector2.UP], "every": 0.5}, "cloth", "w_lift")
	p.frozen = true
	var c := h.find("food_cover")
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(c, "position:y", c.position.y + 0.40, 0.7)
	p.look_to(TRAY, 0.8)
	await wait(0.9)
	c.position = COVER
	p.zoom(44, 1.2)
	await say("CM_02")
	p.look_to(h.at("rice_4"), 1.2)
	p.zoom(30, 1.6)
	await wait(1.0)
	await lines(["CM_03", "CM_04"])
	p.zoom(62, 0.5)
	hud.done("CT_15")
	# hide and seek
	Snd.hold_breath(3.0, 0.4)
	await wait(1.2)
	Snd.sfx("knock3", Vector3(-3.2, 0.6, -2.0), 7)
	hud.hear("CS_21")
	await wait(1.0)
	await p.look_to(Vector3(-3.0, 1.2, -1.6), 0.8)
	p.frozen = false
	await lines(["CM_05", "CM_06"])
	hud.task(["CT_41"])
	_rocking(h)
	await _after(Vector3(-2.9, 0.6, -2.3), Vector3(-2.5, 0.17, -1.35), 0.8)
	await wait(0.3)                                                # the cradle stands still, as if a hand had taken hold of it
	Snd.hold_breath(2.5, 0.05)
	await wait(1.4)
	await lines(["CF_09", "CF_10"])
	await _after(Vector3(3.0, 0.4, -4.9), Vector3(2.7, 0.17, -3.9), 0.9)
	await wait(0.5)
	spot("bed_ti", ["exercise_book"], "read_", 1.6)
	await use("bed_ti")
	h.cool("bed_ti")
	await inspect("chep_item", ["CM_07", "CM_08"], -1, "page")
	await wait(0.5)
	# the kitchen
	Snd.sfx("knock3", Vector3(7.6, 0.8, -4.3), 9)
	hud.hear("CS_21")
	hud.done("CT_41")
	hud.add_task("CT_34")
	var asks := [true]
	var rap := func():
		while asks[0] and scene == "c1_home":
			await wait(6.0)
			if asks[0] and scene == "c1_home": Snd.sfx("knock3", Vector3(8.02, 0.8, -4.36), 5, 0.92)
	rap.call()
	spot("bar_side", ["bar_side"], "unbar", 1.5)
	await use("bar_side")
	h.cool("bar_side")
	h.bar("side", false)
	await h.door("side", true)
	spot("bin", Place.box(8.02, 1.0, -4.36, 0.96, 0.34, 0.96), "open", 1.6)
	await use("bin")
	asks[0] = false
	h.cool("bin")
	await say("CM_09")
	Snd.hold_breath(0.0, 0.3)
	await work("drag", {"paths": [Vector2.UP], "every": 0.4}, "bed_creak", "w_lift")
	p.frozen = true
	var lid := h.find("bin_lid")
	lid.transform = lid.get_meta("was")
	Snd.sfx("put_down", h.at("bin_lid"))
	var back := p.global_position
	var over_rim := (back - Vector3(8.02, back.y, -4.36)).normalized() * 0.72 + Vector3(8.02, back.y + 0.34, -4.36)
	p.set_physics_process(false)
	quick(0.0, 1.0, 0.8, func(k: float): p.global_position = back.lerp(over_rim, smoothstep(0.0, 1.0, k)))      # on his toes, over the edge
	p.look_to(Vector3(8.05, 0.45, -4.38) - (over_rim - back), 0.9)
	p.zoom(50, 1.0)
	await wait(1.6)
	await say("CM_10")
	await wait(1.7)
	p.global_position = back
	p.set_physics_process(true)
	# JUMP 1
	Snd.sfx("knock3", p.cam.global_position + p.cam.global_basis.z * 0.30, 9)
	hud.hear("CS_22")
	p.shake(0.5)
	main.pulse(0.9)
	_dim(0.30)
	p.zoom(62, 0.2)
	await wait(0.35)
	var e := Eyes.open(h, p)
	e.brave = true
	e.add(Vector3(6.75, 0.50, -3.35))
	await p.look_to(Vector3(6.75, 0.72, -3.35), 0.45)
	await wait(1.1)
	e.queue_free()
	Snd.sfx("rat_run", Vector3(6.2, 0.4, -3.5), 4)
	p.frozen = false
	await wait(1.2)
	_dim(1.25)
	hud.done("CT_34")
	Snd.sing(9.0)
	await wait(0.8)

## The cradle swings by itself until he stands before it.
func _rocking(h: House) -> void:
	var c := h.find("cradle")
	var base := c.position
	var t := 0.0
	var side := 1.0
	while scene == "c1_home" and is_instance_valid(c):
		t += await tick
		if not is_instance_valid(c): return
		var a := 0.15 * sin(t * 3.0)
		if signf(a) != side:
			side = signf(a)
			Snd.sfx("rock", c.global_position + Vector3.UP, -4)
		if p.global_position.x < -1.75 and Vector2(p.global_position.x + 2.5, p.global_position.z + 1.35).length() < 0.95: break
		c.position = base + Vector3(sin(a) * 1.52, (1.0 - cos(a)) * 1.52, 0)
		c.rotation.z = a
	if is_instance_valid(c): c.transform = Transform3D(Basis(), base)

func _house_extras(h: House) -> void:
	extra("x_tin", ["biscuit_tin"], ["CF_07"], 1.7)
	extra("x_photo", ["wedding_photo", "clean_square"], ["CF_20"], 1.5)
	extra("x_calt", ["calendar_tham"], ["CF_19"], 1.5)
	extra("x_cal", ["calendar_day"], ["CF_16"], 1.5)
	extra("x_draw", ["drawing_ti"], ["CF_18"], 1.7)
	extra("x_cert", ["certificate"], ["CF_17"], 1.7)
	extra("x_ash", ["ash_nest"], ["CF_15"], 1.7)
	extra("x_marble", ["marble_ti"], ["CF_21"], 1.7)
	if not "marble" in Save.story.bag: return
	on("x_marble", func():
		off("x_marble")
		var m := _item("marble_item")
		h.add_child(m)
		m.global_position = h.at("marble_ti") + Vector3(0.05, 0.0, 0.02)
		Snd.sfx("put_down", h.at("marble_ti"), -8)
		await say("CI_06"))

# ---------- 17. two photographs ----------
func _c1_altar() -> void:
	var h := _house(1)
	Mood.night = 0.95
	_house_extras(h)
	# somebody has lit three sticks
	var sticks := h.find("incense3")
	var sticks_at := sticks.transform
	sticks.position = Vector3(0, 1.385, -5.02)
	var ends := _embers(h, Vector3(0, 1.645, -5.02))
	hud.hear("CS_23", 4.0)
	hud.task(["CT_35"])
	await _after(TRAY, Vector3(TRAY.x, 0.17, TRAY.z), 2.5, "h_eat", "bowl_eat", 2.7)
	for a in Snd._flat: if a.playing and a.stream == null: a.stop()
	Snd.hold_breath(4.0, 0.05)
	Snd.sfx("bowl_roll", TRAY, 2)
	bowls(1)
	await wait(0.5)
	Snd.sfx("rat_run", Vector3(0.2, 0.3, -3.4), 4)
	spot("tray", Place.box(TRAY.x, 0.84, TRAY.z, 0.64, 0.24, 0.64), "look", 1.5)
	await use("tray")
	h.cool("tray")
	p.frozen = true
	p.look_to(h.at("rice_0") + Vector3.DOWN * 0.03, 0.6)
	p.zoom(34, 1.0)
	await wait(0.8)
	await say("CM_11")
	p.zoom(62, 0.6)
	await p.look_to(Vector3(0, 1.5, -5.0), 1.0)
	await say("CM_12")
	p.frozen = false
	hud.done("CT_35")
	hud.add_task("CT_22")
	spot("altar", ["incense_bowl", "incense3"], "look", 1.5)
	await use("altar")
	h.cool("altar")
	p.frozen = true
	p.zoom(34, 0.8)
	await p.look_to(h.at("photo_0"), 0.6)
	await wait(0.7)
	await p.look_to(h.at("photo_1"), 0.8)
	await say("CG_04")
	p.zoom(24, 0.8)
	await p.look_to(h.at("photo_2"), 0.9)
	h.vis("photo_1", false)                                        # behind his back she moves her eyes
	h.vis("photo_1b", true)
	await lines(["CM_13", "CM_14"])
	Snd.hold_breath(0.0, 1.0)
	p.zoom(17, 1.4)
	await p.look_to(h.at("photo_1b") + Vector3.UP * 0.02, 1.1)
	await wait(1.6)
	await say("CM_15")
	p.zoom(62, 0.7)
	await wait(0.5)
	# what she looks at
	var eater := h.person("vil3", Vector3(1.35, 0.15, -1.50), PI, "sit")
	eater.scale = Vector3.ONE * 0.66
	eater.seat = 0.58
	eater.mask()
	eater.watch = p
	var e := Eyes.open(h, p)
	e.brave = true
	var pair := e.add(Vector3(1.35, 1.02, -1.62), 0.9, 0.55, 0.085)
	var at_it := 0.0
	var gone := [0]
	e.went.connect(func(at: Vector3):
		gone[0] += 1
		Snd.sfx("scare", TRAY, -19)
		p.shake(0.3)
		_dim(0.0)                                                  # the lamp almost dies; when it comes back the stool is empty
		await wait(0.55)
		if is_instance_valid(eater): eater.queue_free()
		Snd.sfx("bowl_roll", TRAY, 4)
		Snd.sfx("rat_run", at, 4)
		bowls(2)
		h.vis("photo_1", false)
		h.vis("photo_1b", true)
		await wait(0.5)
		_dim(1.25))
	Snd.sfx("bowl_eat", TRAY, 3)
	hud.hear("CS_24", 4.0)
	p.frozen = false
	hint = "h_behind"
	var t := 0.0
	var next := 2.6
	while gone[0] == 0 and t < 11.0:
		var dt: float = await tick
		t += dt
		next -= dt
		if next < 0.0:
			next = 2.6
			Snd.sfx("bowl_eat", TRAY, 3)
		at_it = at_it + dt if _facing(eater.global_position) > 0.90 else 0.0
		if at_it > 0.6: e.shut(pair)
	hint = ""
	if gone[0] == 0:
		p.frozen = true
		await p.look_to(Vector3(1.35, 0.95, -1.6), 0.9)
		await wait(0.8)
		e.shut(pair)
		p.frozen = false
	await wait(2.2)
	await say("CM_16")
	hud.done("CT_22")
	Snd.sfx("wedding_horn", Vector3(0, 1.0, 16), -8)
	await wait(1.0)
	hud.hear("CS_25", 4.0)
	await say("CM_17")
	sticks.transform = sticks_at
	if is_instance_valid(ends): ends.queue_free()

## Three red points and their smoke.
func _embers(h: House, at: Vector3) -> Node3D:
	var o := Node3D.new()
	h.add_child(o)
	o.position = at
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color(1.0, 0.36, 0.10)
	for x in [-0.018, 0.0, 0.018]:
		var q := MeshInstance3D.new()
		var b := QuadMesh.new()
		b.size = Vector2(0.011, 0.011)
		q.mesh = b
		q.material_override = m
		q.position.x = x
		o.add_child(q)
	var glow_ := h.lamp(at + Vector3(0, 0.05, 0.12), Color(1.0, 0.42, 0.16), 0.55, 1.5)
	o.tree_exiting.connect(func(): if is_instance_valid(glow_): glow_.queue_free())
	var s := h.steam(at, 0.05, 7)
	o.tree_exiting.connect(func(): if is_instance_valid(s): s.queue_free())
	return o

# ---------- 18. under the bed ----------
var _feet: Array = []
## Someone who comes in from the yard: small, in wedding clothes that sweep the floor, a tail behind.
func _guest(h: House, kind: String, from: Vector3, tall := 0.60) -> Person:
	var q := Person.make(kind)
	h.add_child(q)
	q.scale = Vector3.ONE * tall
	q.position = from
	if tall < 0.9:
		var tail := _item("tail_item")
		q.add_child(tail)
		tail.scale = Vector3.ONE * 1.35
		tail.position = Vector3(0, 0.01, 0.07)
	_feet.append(q)
	return q
func _tread(q: Person, points: Array, pace: float, sound := "step_bare", db := -2.0) -> void:
	var going := [true]
	var steps := func():
		var n := 0
		while going[0] and is_instance_valid(q):
			Snd.sfx(sound, q.global_position, db, 1.35 if q.scale.x < 0.9 else 0.9)
			n += 1
			if n % 4 == 0 and q.scale.x < 0.9: Snd.sfx("tail_drag", q.global_position, 0)
			await wait(0.30 if q.scale.x < 0.9 else 0.62)
	steps.call()
	await q.go(points, pace)
	going[0] = false

func _c1_chores() -> void:
	var h := _house(2)
	Mood.night = 0.9
	_feet.clear()
	h.strike_up()
	h.band_place = Vector3(0, 0.6, 13)
	hud.task(["CT_36", "CT_37"])
	quick(0.0, 1.0, 26.0, func(k: float):
		if h.band.is_empty(): return
		h.band_place = Vector3(0, 0.6, lerpf(13.0, 1.6, minf(1.0, k * 1.25)))
		h.band_loud = lerpf(-22.0, -3.0, minf(1.0, k * 1.4))
		h.glow = lerpf(0.0, 1.0, k))
	Snd.sfx("bar_out", Vector3(0, 1, 9), 4)
	Snd.hold_breath(0.0, 1.5)
	spot("lamp", Place.box(1.32, 0.80, -2.35, 0.40, 0.42, 0.40), "blow_", 1.6)
	await _use_or("lamp", 26.0)
	h.cool("lamp")
	Snd.sfx("blow", Vector3.INF, 2)
	await wait(0.18)
	lamp_up(false)
	h.vis("lamp_table", true)
	hud.done("CT_36")
	h.moon = 0.55
	spot("under", Place.box(4.10, 0.15, -1.2, 0.8, 0.50, 1.8), "crawl_", 1.7)
	await _use_or("under", 26.0)
	h.cool("under")
	hud.done("CT_37")
	# he lies on the earth and sees a hand's breadth of the room
	p.frozen = true
	await hud.fade(1, 0.35)
	Snd.sfx("cloth", Vector3.INF, -3)
	p.put(Vector3(3.35, 0.17, -1.2), PI / 2)
	p.sit(UNDER, PI / 2, false, 0.62, 0.0)
	h.band_loud = -2.0
	h.glow = 1.0
	h.band_place = Vector3(0, 0.6, 1.3)
	var fill := h.lamp(Vector3(2.0, 1.9, -1.4), Color(0.46, 0.55, 0.80), 1.1, 4.6)
	var sill := h.lamp(Vector3(0.1, 0.75, -0.35), Color(1.0, 0.20, 0.07), 0.0, 5.5, true)      # the lanterns at the door: feet stand black before them
	p.zoom(36, 0.1)
	await wait(0.3)
	hud.fade(0, 0.6)
	p.frozen = false
	await wait(2.4)
	h.band_loud = -80.0                                            # in the middle of a bar
	Snd.hold_breath(0.0, 0.05)
	await wait(2.2)
	var bolt := h.find("bar_front")
	var bolt_at := bolt.position
	Snd.sfx("bar_out", bolt_at, 5)
	hud.hear("CS_26")
	create_tween().tween_property(bolt, "position:x", bolt_at.x + 1.15, 2.0).set_trans(Tween.TRANS_SINE)
	await wait(2.3)
	h.bar("front", false, false)
	bolt.position = bolt_at
	h.moon = 1.0
	h.glow = 1.3
	h.band_place = Vector3(0.2, 1.5, 1.9)
	create_tween().tween_property(sill, "light_energy", 2.6, 2.6)
	h.muffled = false
	h.door("front", true, 2.6)
	await wait(2.4)
	# they come in, one by one
	var kinds := ["vil3", "vil1", "groom", "vil1", "vil3", "vil1"]
	var where := [Vector3(1.95, 0.15, -1.35), Vector3(1.75, 0.15, -2.75), Vector3(0.05, 0.15, -1.30), Vector3(0.10, 0.15, -2.45), Vector3(2.35, 0.15, -2.15), Vector3(2.9, 0.15, -3.0)]
	for i in 6:
		var q := _guest(h, kinds[i], Vector3(0.12 * (i % 3 - 1), 0.10, 0.9), 0.56 + 0.03 * (i % 3))
		q.watch_at = TRAY
		_tread(q, [Vector3(0.1 * (i % 3 - 1), 0.15, -0.45), Vector3(lerpf(0.6, 1.4, i / 5.0), 0.15, -0.85), where[i]], 0.80)
		await wait([1.7, 1.2, 1.4, 1.0, 1.1, 1.5][i])
	var dad := _guest(h, "dad", Vector3(0, 0.10, 1.0), 1.0)
	_tread(dad, [Vector3(0, 0.15, -0.5), Vector3(1.3, 0.15, -0.90), Vector3(2.45, 0.15, -1.05)], 0.55, "step_slipper", 3.0)
	await wait(4.0)
	await say("CM_18")
	var eating := [true]
	var eat := func():
		while eating[0] and scene == "c1_chores":
			Snd.sfx("bowl_eat", TRAY, 3)
			await wait(2.5)
	eat.call()
	await wait(3.6)
	bowls(3)
	h.vis("bar_front", false)
	Snd.sfx("cough_old", Vector3(2.45, 1.5, -1.05), 0)
	hud.hear("CS_27")
	eating[0] = false
	await wait(1.0)
	hud.help("h_calldad", 8.0)
	spot("dad", Place.box(3.45, 0.0, -1.15, 0.3, 0.9, 2.4), "call", 1.9)
	var called := [false]
	step = "dad"
	on("dad", func(): called[0] = true)
	var t := 0.0
	while t < 8.0 and not called[0]: t += await tick
	off("dad")
	step = ""
	hud.met()
	Save.story.answers["called_dad"] = "yes" if called[0] else "no"
	Save.write()
	if called[0]:
		await say("CM_19")
		await wait(0.5)
	else: await wait(1.0)
	# every foot in the room turns to the bed
	for q in _feet: q.turn(atan2(UNDER.x - q.position.x, UNDER.z - q.position.z), 0.35)
	Snd.sfx("block", Vector3(1.5, 0.3, -1.6), -4)
	Snd.sfx("tail_drag", Vector3(1.5, 0.3, -1.6), -2)
	await wait(1.7)
	# the last of them goes past the foot of the bed, out of sight. The boards above him give a little
	await _tread(_feet[5], [Vector3(3.3, 0.15, -2.75), Vector3(4.2, 0.15, -2.9)], 1.0)
	_feet[5].visible = false
	Snd.sfx("bed_creak", Vector3(4.2, 0.6, -1.3), 4)
	await wait(1.0)
	await _tread(_feet[0], [Vector3(2.9, 0.15, -1.2), Vector3(3.40, 0.15, -1.15)], 0.8 if called[0] else 0.5)
	await wait(0.9)
	await _bend_down(h, called[0])
	# and out again. He counts
	await wait(0.6)
	h.strike_up()
	h.band_loud = -10.0
	for i in 5:
		_tread(_feet[i], [Vector3(1.3, 0.15, -0.85), Vector3(0, 0.15, -0.5), Vector3(0, 0.10, 1.2)], 1.25)
		await wait(0.75)
	_tread(dad, [Vector3(1.3, 0.15, -0.90), Vector3(0, 0.15, -0.5), Vector3(0, 0.10, 1.2)], 0.75, "step_slipper", 3.0)
	await say("CM_20")
	await wait(2.2)
	create_tween().tween_property(h, "glow", 0.0, 3.0)
	create_tween().tween_property(sill, "light_energy", 0.0, 1.6)
	h.door("front", false, 1.3)
	h.muffled = true
	h.moon = 0.7
	quick(-10.0, -40.0, 5.0, func(v: float): h.band_loud = v)
	await wait(1.6)
	for i in 5: if is_instance_valid(_feet[i]): _feet[i].queue_free()
	dad.queue_free()
	await say("CM_21")
	await wait(2.0)
	# the seventh lay on his bed the whole time
	h.hush_band()
	Snd.sfx("bed_creak", Vector3(4.2, 0.6, -1.2), 6)
	hud.hear("CS_28")
	h.burst(Vector3(4.05, 0.46, -1.15), Color(0.6, 0.54, 0.42, 0.7), 30, 0.10, 0.0035, 1.4, -0.5)
	await wait(1.9)
	var last: Person = _feet[5]
	last.visible = true
	last.pose = "stand"
	last.rotation.y = -PI / 2
	last.position = Vector3(3.60, 0.62, -1.18)
	fill.position = Vector3(2.6, 0.9, -1.2)
	fill.light_energy = 1.3
	Snd.sfx("tail_drag", last.position, 4)
	create_tween().tween_property(last, "position:y", 0.15, 1.5).set_trans(Tween.TRANS_SINE)
	await wait(1.4)
	Snd.sfx("step_bare", last.position, 5, 1.3)
	await wait(2.0)
	Snd.sfx("laugh", last.position + Vector3.UP, -8, 1.25)
	_tread(last, [Vector3(2.7, 0.15, -2.4), Vector3(4.0, 0.15, -3.7), Vector3(4.6, 0.15, -3.7)], 3.0)
	Snd.sfx("rat_run", last.position, 3)
	await wait(1.7)
	last.queue_free()
	h.door("side", false, 0.5, "door_slam")
	await wait(1.6)
	fill.queue_free()
	sill.queue_free()
	p.zoom(62, 0.8)
	await say("CM_22")
	hint = "h_out"
	step = "rise"
	p.can_rise = true
	await until(func(): return p.seat == Vector3.INF)
	step = ""
	hint = ""

## It bends down. He lies as still as he can; if he has called, or if he moves, it finds him.
func _bend_down(h: House, called: bool) -> void:
	var m := _item("mask_item")
	h.add_child(m)
	m.basis = Basis(Vector3.UP, PI / 2) * Basis(Vector3.BACK, PI)
	m.position = Vector3(3.52, 0.80, -1.15)
	var e := Eyes.open(h, p)
	e.brave = true
	var light_ := h.lamp(Vector3(3.95, 0.34, -1.15), Color(1.0, 0.34, 0.18), 0.0, 1.3)
	create_tween().tween_property(light_, "light_energy", 0.24, 1.6)
	p.look_to(Vector3(3.5, 0.29, -1.15), 1.2)
	Snd.sfx("cloth", m.position, 0)
	create_tween().tween_property(m, "position:y", 0.43, 1.8).set_trans(Tween.TRANS_SINE)
	await wait(1.9)
	hud.need("h_still")
	var yaw := p.rotation.y
	var tilt := p.cam.rotation.x
	var moved := false
	var t := 0.0
	var next := 0.2
	while t < (2.6 if called else 6.0) and not moved:
		var dt: float = await tick
		t += dt
		next -= dt
		if next < 0.0:
			next = 1.7
			Snd.sfx("sniff", m.position, 5)
		m.position.x = 3.52 + 0.10 * clampf(t / 5.0, 0.0, 1.0) + 0.008 * sin(t * 21.0) * float(next > 0.7)
		m.rotation.x = 0.05 * sin(t * 1.3)
		if t > 0.8 and absf(wrapf(p.rotation.y - yaw, -PI, PI)) + absf(p.cam.rotation.x - tilt) > 0.30: moved = true
	hud.met()
	if moved or called:
		# JUMP 2
		p.still = true
		var eye := p.cam.global_position
		Snd.sfx("scare", Vector3.INF, -16)
		Snd.sfx("teeth", Vector3.INF, -6)
		p.shake(0.8)
		main.pulse(1.0)
		light_.light_energy = 1.3
		light_.position = eye + Vector3(-0.15, 0.03, 0)
		create_tween().tween_property(m, "position", eye + Vector3(-0.27, 0.13, 0), 0.10)
		await wait(0.42)
		await hud.fade(1, 0.05)
		m.visible = false
		p.still = false
		await wait(1.6)
		hud.fade(0, 0.8)
	else:
		create_tween().tween_property(m, "position:y", 0.95, 0.9).set_trans(Tween.TRANS_SINE)
		await wait(1.0)
	m.queue_free()
	e.queue_free()
	light_.queue_free()

# ---------- 19. do not turn round ----------
func _c1_rounds() -> void:
	var h := _house(3)
	Mood.night = 0.95
	h.door("gate", true, 0.0)
	h.light("lamp_table", false)
	hud.task(["CT_38"])
	spot("front", Place.box(0, 0.5, -0.10, 1.1, 1.3, 0.2), "open")
	await use("front")
	h.cool("front")
	h.moon = 1.0
	h.muffled = false
	_outside()
	await h.door("front", true, 0.7)
	await say("CE_02")
	Save.story.answers["turned"] = 0
	var lap := 0
	var turned := 0
	while lap < 4:
		await _lap(h, lap)
		var back := false
		step = "thread"
		hint = "h_togate"
		route = [Vector3(0, 0.17, -0.35), Vector3(0, 0.05, 1.5), Vector3(0, 0.05, 5.0), Vector3(0, 0.05, 9.7)]
		var over_ := 0.0
		while p.global_position.z < 8.72 or absf(p.global_position.x) > 0.9:
			var dt: float = await tick
			if lap == 0 or turned >= 2 or p.global_position.z < 0.4 or absf(p.global_position.x) > 4.0: continue
			over_ = over_ + dt if (-p.cam.global_basis.z).z < -0.45 else 0.0
			if over_ > 0.22:
				back = true
				break
		step = ""
		hint = ""
		_trailing += 1
		if back:
			turned += 1
			Save.story.answers["turned"] = turned
			await _looked_back(h)
			continue
		if lap == 3: break
		# through his own gate, and out of his own door
		p.frozen = true
		await hud.fade(1, 0.10)
		Snd.sfx("door_creak", Vector3(0, 1, 0), -4)
		p.carry(Vector3(-p.global_position.x * 0.6, 0.17 - p.global_position.y, -0.42 - p.global_position.z))
		p.frozen = false
		hud.fade(0, 0.35)
		lap += 1
	# the fourth time it leads into the house
	_trailing += 1
	p.frozen = true
	await hud.fade(1, 0.10)
	for q in _feet: if is_instance_valid(q): q.queue_free()
	_feet.clear()
	h.vis("yard_sheet", false)
	h.glow = 0.0
	for w in _walls: if is_instance_valid(w): w.queue_free()
	p.put(Vector3(0, 0.17, -0.7), 0.0)
	h.muffled = true
	h.moon = 0.35
	h.light("lamp_table", true, 0.9)
	bowls(4)
	h.vis("stool_5", true)
	Snd.silence()
	h.door("front", false, 0.30, "door_slam")
	h.bar("front", true, false)
	p.shake(0.5)
	hud.fade(0, 0.5)
	p.frozen = false
	await wait(0.5)
	Snd.sfx("bar_in", Vector3(0, 1, -0.1), 4)
	hud.hear("CS_30")
	await wait(1.6)
	await say("CM_26")
	hud.done("CT_38")
	await wait(0.8)

var _trailing := 0                    ## the newest crowd behind him; an older one stops
func _lap(h: House, lap: int) -> void:
	if _walls.is_empty() and lap > 0: _walls.append(h.wall(Place.box(0, 0, -1.0, 3.4, 2.4, 0.1)))      # the room behind is no way back
	match lap:
		1:
			Snd.hold_breath(0.0, 1.0)
			h.vis("yard_sheet", true)
			if _feet.is_empty():
				for i in 4:
					var q := _guest(h, ["vil1", "vil3", "groom", "vil1"][i], Vector3(-1.95 + 0.27 * (i - 1.5) - 0.24, 0.0, 3.75 + 0.27 * (i - 1.5) + 0.24), 0.56)
					q.get_child(-1).scale = Vector3(1.6, 1.2, 2.4)          # the tails lie out on the earth before the sheet
					q.get_child(-1).rotation.y = PI
					q.rotation.y = PI * 0.75
			_watching(h)
			_trail(h, 1)
			await wait(0.7)
			await say("CM_23")
		2:
			for q in _feet: if is_instance_valid(q): q.queue_free()
			_feet.clear()
			h.vis("yard_sheet", false)
			_trail(h, 3)
			_calls(["CK_01", "CM_24"], 1.6)
		3:
			_trail(h, 6)
			_calls(["CM_25"], 1.2)
	if lap > 0: Snd.beds({"lane_dead": 0.35}, 1.0)
## The feet under the washing turn as he goes by.
func _watching(h: House) -> void:
	var me := _trailing
	while me == _trailing and room == h:
		await tick
		for q in _feet:
			if is_instance_valid(q) and p.global_position.z > 0.6: q.rotation.y = lerp_angle(q.rotation.y, atan2(p.global_position.x - q.position.x, p.global_position.z - q.position.z), 0.05)
func _calls(ids: Array, first: float) -> void:
	var me := _trailing
	await wait(first)
	await until(func(): return p.global_position.z > 1.2 or me != _trailing)
	for i in ids:
		if me != _trailing or scene != "c1_rounds": return
		if i != "CM_25": Snd.sfx("breath_ear", p.global_position + Vector3(0.2, 1.4, -0.5), -2)
		await say(i)
## Those who walk behind him: he hears their steps end after his, and the red light throws their shadows past his own.
func _trail(h: House, n: int) -> void:
	var me := _trailing
	var crowd: Array = []
	if n > 1:
		var own := Person.make("dung")
		own.shadow_only()
		h.add_child(own)
		crowd.append([own, Vector3.ZERO])
		for i in n:
			var q := Person.make(["vil3", "groom", "vil1", "vil3", "vil1", "groom"][i])
			q.mask()
			q.shadow_only()
			for m in q.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			h.add_child(q)
			q.scale = Vector3.ONE * (0.62 + 0.05 * (i % 3))
			crowd.append([q, Vector3([-0.70, 0.74, -1.55, 1.60, -1.10, 1.15][i], 0, [0.25, 0.10, 0.2, 0.3, 0.9, 1.0][i])])
	var gap := 0.0
	var way := 0.0
	h.red.omni_range = 13.0
	var was := p.global_position
	while me == _trailing and room == h and scene == "c1_rounds":
		var dt: float = await tick
		if not is_instance_valid(h): return
		var here := p.global_position
		var moved := Vector2(here.x - was.x, here.z - was.z).length()
		was = here
		if moved < 0.6: way += moved
		var walks := moved / maxf(dt, 0.0001) > 0.4
		if walks: gap = 0.30
		elif gap > 0.0:                                              # one step more than his
			gap -= dt
			if gap <= 0.0 and here.z > 0.3:
				Snd.sfx("step_bare", here + Vector3(0.1, 0.1, -1.1), 7, 1.2)
				if n == 1: hud.hear("CS_29")
		if way > 0.62:
			way = 0.0
			if here.z > 0.8: for k in mini(n, 3): Snd.sfx("step_bare", here + Vector3(randf_range(-0.6, 0.6), 0.1, -1.0 - 0.4 * k), 3 + n * 0.5, randf_range(1.15, 1.4))
		if n > 1:
			h.band_place = Vector3(here.x * 0.5, 0.42, maxf(1.6, here.z - 2.3))
			h.glow = move_toward(h.glow, (2.3 + 0.15 * n) if here.z > 2.7 else 0.0, dt * 3.0)
			h.moon = move_toward(h.moon, 0.30, dt * 0.5)
			for q in crowd:
				q[0].position = q[0].position.lerp(Vector3(here.x, maxf(0.0, here.y - 0.05), here.z) + q[1], 1.0 if q[1] == Vector3.ZERO else minf(1.0, dt * 5.0))
				q[0].pose = "walk" if walks else "stand"
	for q in crowd: if is_instance_valid(q[0]): q[0].queue_free()
	if is_instance_valid(h) and _trailing != me and n > 1 and scene == "c1_rounds": h.glow = minf(h.glow, 0.6)
## He has turned his head. The yard is full to the walls.
func _looked_back(h: House) -> void:
	p.frozen = true
	h.vis("yard_sheet", false)
	h.glow = 1.5
	h.band_place = p.global_position + Vector3(0, 2.4, -5.0)
	var e := Eyes.open(h, p)
	e.brave = true
	for i in 46:
		var d := 0.75 + 0.17 * i
		var a := sin(i * 2.4) * 0.62
		e.add(p.global_position + Vector3(sin(a) * d, 0.50 + 0.09 * sin(i * 5.1), -cos(a) * d))
	Snd.hold_breath(0.0, 0.02)
	p.look_to(p.global_position + Vector3(0, 0.7, -1.2), 0.25)
	await wait(0.55)
	Snd.sfx("scare", Vector3.INF, -14)
	Snd.sfx("teeth", Vector3.INF, -6)
	Snd.sfx("near_drum", p.global_position + Vector3(0, 1, -1), 1)
	p.shake(0.7)
	main.pulse(1.0)
	await wait(0.55)
	await hud.fade(1, 0.05)
	e.queue_free()
	h.glow = 0.0
	p.put(Vector3(0, 0.17, -0.42), PI)
	await wait(1.5)
	await say("CE_02")
	hud.fade(0, 0.6)
	p.frozen = false

# ---------- 20. the fifth bowl ----------
const SEATS := {"mum": Vector3(0.50, 0.15, -2.78), "dad": Vector3(1.40, 0.15, -2.75), "tham": Vector3(0.45, 0.15, -1.55), "ti": Vector3(1.35, 0.15, -1.52)}
var _kin := {}
func _c1_voice() -> void:
	var h := _house(4)
	Mood.night = 1.0
	h.vis("stool_5", true)
	h.light("lamp_altar", false)
	_kin.clear()
	await wait(1.0)
	Snd.sfx("knock3", Vector3(0, 1.1, 0.2), 5, 0.80)
	hud.hear("CS_21")
	hud.task(["CT_39"])
	Snd.hold_breath(0.0, 0.5)
	await wait(1.6)
	await say("CK_01")
	await say("CK_02")
	var pressed := [false]
	spot("bar_front", Place.box(0, 0.9, -0.14, 1.2, 0.5, 0.16), "unbar", 1.4)["front"] = Vector3(0, 0, -1)
	step = "bar_front"
	on("bar_front", func(): pressed[0] = true)
	var t := 0.0
	while not pressed[0] and t < 16.0: t += await tick
	off("bar_front")
	step = ""
	# the same voice, at his ear
	if not pressed[0]:
		p.frozen = true
		await p.look_to(Vector3(0, 1.3, 0), 0.8)
		p.frozen = false
	h.flames.lamp_table.set_meta("e", 0.45)
	_sit_down(h)
	Snd.sfx("breath_ear", p.cam.global_position + p.cam.global_basis.z * 0.25, 3)
	await wait(0.5)
	await say("CK_03")
	hint = "h_voice"
	hud.help("h_voice", 9.0)
	pressed[0] = false
	spot("bar_front", Place.box(0, 0.9, -0.14, 1.2, 0.5, 0.16), "unbar", 1.4)["front"] = Vector3(0, 0, -1)
	step = "bar_front"
	on("bar_front", func(): pressed[0] = true)
	t = 0.0
	var seen := 0.0
	var asked := false
	while not pressed[0] and seen < 0.5 and t < 20.0:
		var dt: float = await tick
		t += dt
		seen = seen + dt if _facing(TRAY) > 0.75 else 0.0
		if t > 8.0 and not asked and seen == 0.0:
			asked = true
			Snd.sfx("knock3", Vector3(0, 1.1, 0.2), 7, 0.80)
	off("bar_front")
	step = ""
	hint = ""
	hud.met()
	Save.story.answers["opened_door"] = "yes" if pressed[0] else "no"
	Save.write()
	if pressed[0]:
		p.frozen = true
		h.bar("front", false)
		h.moon = 1.0
		h.vis("mum_slippers", true)
		if p.global_position.z > -0.75: p.carry(Vector3(0, 0, -0.75 - p.global_position.z))
		await h.door("front", true, 1.2)
		h.muffled = false
		await wait(1.0)
		p.look_to(h.at("mum_slippers"), 1.2)
		await wait(1.8)
		await say("CK_04")
		await wait(0.8)
		p.frozen = false
	hud.done("CT_39")
	Snd.sfx("bowl_eat", TRAY, 4)
	hud.hear("CS_24")
	hint = "h_behind"
	t = 0.0
	var next := 2.6
	while _facing(TRAY) < 0.8 and t < 9.0:
		var dt: float = await tick
		t += dt
		next -= dt
		if next < 0.0:
			next = 2.6
			Snd.sfx("bowl_eat", TRAY, 4)
	hint = ""
	p.frozen = true
	await p.look_to(TRAY + Vector3(0, 0.25, 0), 0.8)
	Snd.beds({"unease": 0.3} if Snd.has("unease") else {}, 2.0)
	await wait(1.6)
	await say("CM_27")
	if h.leaf.front.open:
		h.door("front", false, 0.5, "door_close")
		h.bar("front", true, false)
		h.moon = 0.35
		h.muffled = true
	await wait(0.6)
	await say("CM_28")
	p.frozen = false
	# he can only go to the place that is kept for him
	_walls.append(h.wall(Place.box(0, 0, -1.72, 9.6, 2.4, 0.1)))
	_walls.append(h.wall(Place.box(-1.75, 0, -0.9, 0.1, 2.4, 1.8)))
	hud.add_task("CT_40")
	spot("stool", ["stool_5"], "sit_", 1.6)
	await use("stool")
	h.cool("stool")
	hud.done("CT_40")
	p.frozen = true
	await hud.fade(1, 0.30)
	Snd.sfx("chair", h.at("stool_5"), -4)
	h.vis("sticks_flat", false)
	h.vis("sticks_up", true)
	h.vis("photo_2", false)
	h.vis("photo_2b", true)
	p.sit(Vector3(0.92, 0.56, -1.36), 0.0, false, 1.0, -0.30)
	await wait(0.5)
	await hud.fade(0, 0.6)
	p.look_to(h.at("rice_4") + Vector3.UP * 0.08, 0.9)
	p.zoom(42, 1.4)
	await wait(1.6)
	await say("CM_29")
	h.light("lamp_altar", true, 0.8)                                # a flame by itself: look there
	Snd.sfx("match", h.at("lamp_altar"), -2)
	await wait(0.6)
	p.zoom(9, 1.8)
	await p.look_to(h.at("photo_2b"), 1.5)
	await wait(1.2)
	await say("CM_30")
	Snd.beds({}, 0.3)
	await wait(0.7)
	Snd.sfx("blow", Vector3.INF, 4)
	for l in ["lamp_table", "lamp_altar"]: h.light(l, false)
	(h.get_meta("hot") as Node3D).visible = false
	h.moon = 0.0
	h.sun.light_energy = 0.05
	h.env.ambient_light_energy = 0.25
	p.zoom(62, 0.2)
	await wait(1.8)
	# first match: what sits on the stools
	await _match(h)
	for k in _kin: _kin[k].get_node("tail").visible = true
	p.zoom(40, 1.0)
	p.look_to(Vector3(0.45, 0.34, -1.42), 1.0)
	await wait(2.4)
	p.zoom(62, 0.8)
	p.look_to(Vector3(0.50, 1.15, -2.78), 1.0)
	await say("CM_31")
	await wait(0.9)
	_out(h)
	Snd.sfx("tail_drag", Vector3(0.5, 0.3, -2.0), 6)
	await wait(1.2)
	Snd.sfx("rat_run", Vector3(1.2, 0.3, -2.0), 2)
	for k in _kin: _kin[k].visible = false
	await wait(1.2)
	# second: nobody
	await _match(h)
	p.frozen = false
	await wait(3.0)
	_out(h)
	p.frozen = true
	Snd.sfx("sniff", p.cam.global_position + Vector3(0.25, 0, 0.1), 3)
	await wait(1.7)
	# third: her face
	var mum: Person = _kin.mum
	p.look_to(Vector3(0.92, 1.18, -2.2), 0.3)
	mum.visible = true
	mum.pose = "stand"
	mum.asleep = false
	mum.stare = true
	mum.watch = p
	mum.stare_pace = 30.0
	mum.position = Vector3(0.92, -0.25, -1.76)
	mum.rotation.y = 0.0
	mum.get_node("tail").visible = false
	h.vis("lamp_table", false)
	await _match(h)
	h.held.set_meta("e", 0.0)
	var on_her := h.lamp(Vector3(0.90, 1.08, -1.40), Color(1.0, 0.62, 0.30), 0.85, 1.6)      # the flame stands between the two of them
	h.env.ambient_light_energy = 0.10
	Snd.sfx("scare_big", Vector3.INF, -11)
	p.shake(0.6)
	main.pulse(1.0)
	await wait(1.15)
	Snd.sfx("blow", Vector3.INF, 5)
	_out(h)
	on_her.queue_free()
	mum.visible = false
	Snd.silence()
	await wait(2.4)
	await say("CM_32")
	# the red cloth
	Snd.sfx("cloth", Vector3.INF, 2)
	h.strike_up()
	h.muffled = false
	h.band_place = Vector3(0.9, 0.9, -3.4)
	h.band_loud = -6.0
	var crowd := Eyes.open(h, p)
	crowd.brave = true
	for i in 22: crowd.add(Vector3(0.92 + 1.7 * sin(i * 2.4), 0.75 + 0.35 * absf(sin(i * 1.7)), -2.3 - 0.11 * i))
	quick(0.0, 1.0, 1.5, func(v: float): h.glow = 1.4 * v)
	await _veil(1.0, 1.7)
	await wait(2.8)
	h.hush_band()
	Snd.sfx("near_drum", Vector3.INF, 4)
	hud.fade(1, 0)
	crowd.queue_free()
	drop_hand()
	await wait(1.4)

## They are there when he looks: everyone in his own place, every back turned to him.
func _sit_down(h: House) -> void:
	for k in SEATS:
		var q := h.person(k, SEATS[k], PI, "sit")
		q.seat = 0.40
		q.watch_at = Vector3(SEATS[k].x, 1.1, -9.0)
		var tail := _item("tail_hang")
		tail.name = "tail"
		q.add_child(tail)
		tail.position = Vector3(0, 0.42, -0.13)
		tail.visible = false
		_kin[k] = q
func _match(h: House) -> void:
	p.frozen = true
	await work("drag", {"paths": [Vector2.RIGHT], "every": 2.0}, "match", "w_strike")
	p.frozen = true
	drop_hand()
	h.held = h.hand_light("match")
	h.held.omni_range = 3.4
	h.held.set_meta("e", 1.5)
	_carry = Node3D.new()
	var f := h.find("lamp_table_flame").duplicate() as MeshInstance3D
	f.visible = true
	f.scale = Vector3.ONE * 0.6
	_carry.add_child(f)
	_carry.add_child(h.held)
	_carry.position = Vector3(0.05, -0.02, -0.02)
	p.hand.add_child(_carry)
func _out(h: House) -> void:
	drop_hand()
	h.held = null

## The wedding cloth over his eyes (shaders/veil.gdshader).
var _cloth: ColorRect
func _veil(drop: float, seconds: float, near := 1.0) -> void:
	if _cloth == null or not is_instance_valid(_cloth):
		_cloth = ColorRect.new()
		_cloth.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cloth.set_anchors_preset(Control.PRESET_FULL_RECT)
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/veil.gdshader")
		_cloth.material = m
		hud.add_child(_cloth)
		hud.move_child(_cloth, 0)
	var c := _cloth
	var mat := c.material as ShaderMaterial
	var from: float = c.get_meta("drop", 0.0)
	mat.set_shader_parameter("near", near)
	c.set_meta("drop", drop)
	var stir := func():
		var t := 0.0
		while is_instance_valid(c) and c == _cloth:
			t += await tick
			if not main.playing:
				_unveil()
				return
			if is_instance_valid(c): mat.set_shader_parameter("stir", t)
	if from == 0.0: stir.call()
	await quick(from, drop, seconds, func(v: float): mat.set_shader_parameter("drop", v))
func _unveil() -> void:
	if _cloth and is_instance_valid(_cloth): _cloth.queue_free()
	_cloth = null
func _c1_end() -> void: pass          ## journey.gd
