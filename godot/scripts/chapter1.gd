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

# ---------- the house: the night of the rats (docs/2027-01-01-hunt-design.md) ----------
const TRAY := Vector3(0.92, 0.95, -2.15)
const COVER := Vector3(1.95, 0.17, -3.15)               ## the food cover stands on the floor: somebody has eaten
const UNDER := Vector3(4.24, -0.33, -1.15)              ## he lies here; his eyes are 0.62 m higher
## how: "gate" he has just come in; "lamp" he stands at the side door with the lamp; "under" below his bed, doors open; "night" barred all round (Chapter 2).
func _house(how: String) -> House:
	var fresh := not room is House
	var h: House = main.open("house") if fresh else room
	for e in h.things.duplicate(): if e.has("id"): h.cool(e.id)
	_unveil()
	has_phone = false
	h.band.clear()                                       # Snd.clear() has stopped them
	h.hush_band()
	if fresh and how != "gate":
		p.put({"lamp": Vector3(4.15, 0.17, -3.70), "under": Vector3(3.35, 0.17, -1.2), "night": Vector3(0, 0.17, -0.7)}[how], -PI / 2 if how == "lamp" else 0.0)
		hud.fade(1, 0)
	h.find("food_cover").position = COVER
	h.door("gate", false, 0.0)
	h.door("front", how == "under", 0.0)
	h.bar("front", how in ["lamp", "night"], false)
	h.door("side", how == "under", 0.0)
	h.bar("side", how in ["gate", "night"], false)
	h.bar("gate", false, false)
	for q in ["win0", "win1"]: h.bar(q, true, false)
	h.light("lamp_table", how == "gate", 0.75)
	h.light("lamp_altar", false)
	h.vis("lamp_table", true)
	if how == "lamp": lamp_up(true)
	bowls(4)
	h.moon = 0.5
	h.muffled = true
	Snd.room(0.10, 0.4)
	Snd.beds({"lane_dead": 0.2}, 2.0)
	if how != "gate": _inside(1.0)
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
	hunt.lamp = on_
	hunt.covered = false
	if not on_: return
	h.light("lamp_table", false)
	_carry = Node3D.new()
	for q in ["lamp_table", "lamp_table_flame"]:
		var m := h.find(q).duplicate() as MeshInstance3D
		m.visible = true
		m.set_meta("flame", q == "lamp_table_flame")
		m.position = Vector3(0, -0.12 if q == "lamp_table" else 0.015, 0)
		m.rotation = Vector3.ZERO
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_carry.add_child(m)
	_carry.scale = Vector3.ONE * 0.62
	_carry.position = Vector3(0.07, -0.05, -0.04)
	p.hand.add_child(_carry)
	h.held = h.hand_light("lamp")
	_carry.add_child(h.held)
## How straight he looks at a place: 1 right at it, -1 it is behind him.
func _facing(at: Vector3) -> float: return ((at - p.cam.global_position) * Vector3(1, 0, 1)).normalized().dot((-p.cam.global_basis.z * Vector3(1, 0, 1)).normalized())
func _dim(v: float) -> void: if room.held and is_instance_valid(room.held): room.held.set_meta("e", v)

# ---------- a small film inside the game ----------
## Each shot: t seconds, the camera from a to b, looking from at to to; "say" one line or several, "do" something at its beginning. Space or a tap goes on.
func cut(shots: Array) -> void:
	filming = true
	main.screen.set_shader_parameter("calm", 1.0)
	var was := [p.frozen, p.still, p.hand.visible, busy]
	busy = true
	p.frozen = true
	p.still = true
	p.hand.visible = false
	hud.page.visible = false
	var cloth_: bool = _cloth != null and is_instance_valid(_cloth) and _cloth.visible
	if cloth_: _cloth.visible = false
	var eye := Camera3D.new()
	eye.cull_mask = p.cam.cull_mask
	eye.near = 0.03
	eye.far = 90
	room.add_child(eye)
	var bars: Array = []
	for top in [true, false]:
		var r := ColorRect.new()
		r.color = Color.BLACK
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		if top: r.anchor_bottom = 0.085
		else: r.anchor_top = 0.915
		hud.add_child(r)
		hud.move_child(r, 1)
		main.cover(r)
		bars.append(r)
	for s: Dictionary in shots:
		if s.has("do"): s.do.call()
		var d: float = s.get("t", 3.0)
		var b: Vector3 = s.get("b", s.a)
		var to: Vector3 = s.get("to", s.at)
		eye.fov = s.get("fov", 55.0)
		eye.look_at_from_position(s.a, s.at)
		eye.make_current()
		if s.has("say"): lines(s.say if s.say is Array else [s.say])
		var t := 0.0
		_skip = false
		while t < d or speaking:
			var dt: float = await tick
			t += dt
			var k := smoothstep(0.0, 1.0, clampf(t / d, 0.0, 1.0))
			if s.has("run"): s.run.call(k, dt)
			eye.look_at_from_position(s.a.lerp(b, k), s.at.lerp(to, k))
			if _skip and not speaking and t > 0.25:
				if s.has("run"): s.run.call(1.0, 0.0)
				break
	for r in bars: r.queue_free()
	p.cam.make_current()
	eye.queue_free()
	p.frozen = was[0]
	p.still = was[1]
	p.hand.visible = was[2]
	hud.page.visible = not hud._order.is_empty()
	if cloth_ and is_instance_valid(_cloth): _cloth.visible = true
	busy = was[3]
	main.screen.set_shader_parameter("calm", 0.0)
	filming = false

# ---------- caught ----------
## Short, close, and each in its own way; then hunt.gd puts him back.
func _death(kind: String) -> void:
	if kind == "swarm":
		var back_ := p.global_basis.z
		var here := p.global_position
		await call("_dragged", func(d: float) -> Array: return [here + back_ * minf(d, 1.6) * 0.6, -back_], room.shades, "d_swarm")
		hud.fade(0, 0.5)
		return
	var was := [p.frozen, p.still]
	p.frozen = true
	p.still = true
	Snd.hold_breath(0.0, 0.03)
	hud.fade(1, 0.05)
	await wait(0.42)                                                    # black, and not a sound: that is the fright
	var cat := kind == "cat"
	var b := Beast.make("cat" if cat else "ratserv", 1.0 if cat else 1.0)
	p.cam.add_child(b)
	b.process_mode = Node.PROCESS_MODE_PAUSABLE
	b.position = Vector3(0, -1.12, -1.95) if cat else Vector3(0.02, -0.95, -0.95)
	b.pose = "stand"
	b.open = 0.15
	b.breath = 2.5
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.45, 0.25) if cat else Color(1.0, 0.62, 0.36)
	o.light_energy = 1.5
	o.omni_range = 2.6
	o.position = Vector3(0.35, -0.45, -0.25)
	p.cam.add_child(o)
	Snd.sfx("die_cat" if cat else "die_rats", Vector3.INF, 1)
	hud.fade(0, 0.04)
	p.shake(0.9)
	main.pulse(1.0)
	var near := Vector3(0, -1.06, -1.28) if cat else Vector3(0.0, -0.90, -0.46)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	t.tween_property(b, "position", near, 0.60)
	t.tween_property(b, "open", 1.0, 0.42)
	t.tween_property(b, "rotation:z", 0.30 if cat else -0.45, 0.60)
	await wait(0.66)
	if cat: main.screen.set_shader_parameter("tear", 1.0)
	await wait(0.10)
	hud.fade(1, 0.04)
	await wait(0.12)
	main.screen.set_shader_parameter("tear", 0.0)
	b.queue_free()
	o.queue_free()
	await wait(0.9)
	hud.small.modulate.a = 1.0
	hud.small.text = Lang.ui("d_" + kind)
	var s := 0.0
	_skip = false
	while s < 2.3: s += await tick
	hud.small.text = ""
	p.frozen = was[0]
	p.still = was[1]
	p.velocity = Vector3.ZERO
	p.zoom(62, 0.05)
	Snd.sing(1.5)
	get_tree().create_timer(0.12, false).timeout.connect(func(): hud.fade(0, 0.5))

# ---------- ways ----------
func _walk_to(points: Array, tip := "") -> void:          ## for the hint and for the bots: where it goes on
	route = points.duplicate()
	hint = tip
	step = "thread"
func _arrived() -> void:
	step = ""
	hint = ""
	route.clear()
## He goes along a line that is laid for him (crawling, or in a row); he may look about and stop, and back a little.
var along := 0.0
func rail(points: Array, pace: float, tip: String, most := Callable(), sound := "cloth", stride := 0.55) -> void:
	step = "rail"
	hint = tip
	p.set_physics_process(false)
	var L := 0.0
	for i in points.size() - 1: L += points[i].distance_to(points[i + 1])
	var v := 0.0
	var heard := along
	while along < L:
		var dt: float = await tick
		if hunt.dying or held or busy:
			p.velocity = Vector3.ZERO
			v = 0.0
			continue
		var go := Input.get_action_strength("fwd") - 0.5 * Input.get_action_strength("back")
		v = move_toward(v, go * pace, dt * 7.0)
		var top: float = most.call() if most.is_valid() else L
		along = clampf(along + v * dt, 0.0, maxf(along, minf(L, top)))
		if along >= top - 0.001: v = minf(v, 0.0)
		p.velocity = Vector3(0, 0, go * pace if hunt.quiet and go > 0.3 else v)      # whoever pushes on into the back before him moves too
		#                              # hunt.gd reads how fast he goes
		if absf(along - heard) > stride:
			heard = along
			Snd.sfx(sound, Vector3.INF, -12)
		var d := along
		for i in points.size() - 1:
			var q: float = points[i].distance_to(points[i + 1])
			if d <= q or i == points.size() - 2:
				p.global_position = points[i].lerp(points[i + 1], d / q) + Vector3.UP * 0.018 * absf(sin(along * 5.0))
				break
			d -= q
		p._aim()
	p.velocity = Vector3.ZERO
	p.set_physics_process(true)
	step = ""
	hint = ""
## He runs along way_, it runs behind him in his own track. Whoever walks is overtaken. "gap": how far behind it starts.
func chase(way_: Array, cat: Beast, o := {}) -> void:
	p.frozen = false
	p.can_run = true
	p.speed_scale = 1.0
	hud.need("h_flee")
	Snd.beds({"heart": 0.6, "wedding_drum": 0.55}, 0.3)
	_walk_to(way_, "h_flee")
	fleeing = true
	var first: Vector3 = p.global_position
	var yaw: float = p.rotation.y
	var from: Vector3 = cat.global_position
	var track: Array = [from, first]
	var gap: float = o.get("gap", 6.0)
	var behind := gap
	var fell := 0
	var slow := 0.0
	var beat := 0.0
	cat.speed = 6.0
	cat.pose = "run"
	cat.watch = p
	cat.open = 0.6
	var end_: Vector3 = way_[-1]
	while Vector2(p.global_position.x - end_.x, p.global_position.z - end_.z).length() > o.get("near", 1.5):
		var dt: float = await tick
		if scene == "" or not main.playing: return
		var here := p.global_position
		if here.distance_to(track[-1]) > 0.25: track.append(here)
		var fast := Vector2(p.velocity.x, p.velocity.z).length()
		slow = slow + dt if fast < 2.4 else 0.0
		behind = clampf(behind + (0.35 if fast > 2.9 else (0.0 if slow < 0.5 else (-1.1 if fast > 0.8 else -2.6))) * dt, 0.0, gap + 1.5)
		var left := behind
		var at_: Vector3 = here
		for i in range(track.size() - 1, -1, -1):
			var q: float = at_.distance_to(track[i])
			if q >= left:
				at_ = at_.lerp(track[i], left / maxf(q, 0.001))
				break
			left -= q
			at_ = track[i]
		at_.y = o.get("y", here.y)
		cat.face_to(here)
		cat.global_position = cat.global_position.move_toward(at_, dt * 9.0)
		beat += dt
		if fmod(beat, 0.34) < dt: Snd.sfx("cat_tread", cat.global_position, 2, 0.9)
		if fmod(beat, 3.1) < dt: Snd.sfx("cat_growl", cat.global_position + Vector3.UP, 2, 0.6)
		if o.has("run"): o.run.call(dt, behind)
		if behind < 1.1:
			fell += 1
			cat.visible = false
			await _death("cat")
			p.put(first, yaw)
			cat.visible = true
			cat.global_position = from
			track = [from, first]
			behind = gap + 1.5 * fell
			gap = behind
			route = way_.duplicate()
			slow = -1.0
	fleeing = false
	_arrived()
	hud.met()

# ---------- 16. five bowls ----------
## A lantern in a rat's hand: the light goes where it goes.
func _lantern(b: Beast, strong := 1.3, reach_ := 4.2) -> OmniLight3D:
	b.give(_item("lan_item"), "R", Vector3(0, 0.02, 0.04))
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.30, 0.13)
	o.light_energy = strong
	o.omni_range = reach_
	o.position = Vector3(-0.28, 1.0, 0.55)
	b.add_child(o)
	return o
func _c1_home() -> void:
	hud.fade(1, 0)
	var h := _house("gate")
	Mood.night = 0.95
	h.moon = 0.9
	p.put(Vector3(0, 0.05, 7.3), 0.0)
	h.vis("lamp_altar", true)
	h.glow = 0.0
	Snd.sfx("door_close", h.at("gate_a"), -4, 0.9)
	_outside()
	var rat := Beast.make("ratserv")
	h.add_child(rat)
	rat.position = Vector3(0.66, 0.36, -1.50)
	rat.rotation.y = PI
	rat.pose = "eat"
	rat.swing_tail = 0.0
	hud.place_card("c_home")
	hud.fade(0, 1.6)
	hud.task(["CT_13"])
	await wait(1.6)
	say("CN_01")
	spot("front", Place.box(0, 0.5, 0.0, 1.1, 1.3, 0.2), "open")
	await use("front")
	h.cool("front")
	busy = true
	await h.door("front", true, 1.5)
	_inside()
	hud.done("CT_13")
	hud.hear("CS_31", 4.0)
	hunt.begin("rat_gnaw", rat, [rat], {"manual": true, "eyes": false, "kind": "rats"})
	create_tween().tween_property(h, "moon", 0.25, 2.5)
	p.look_to(rat.global_position + Vector3.UP * 0.6, 0.8)
	await wait(1.0)
	busy = false
	await say("CN_02")
	hint = "h_intent"
	await reach(Vector3(0.0, 0.17, -0.95), 0.75)
	hint = ""
	busy = true
	p.frozen = true
	h.door("front", false, 0.22, "")
	await wait(0.16)
	Snd.sfx("door_slam", Vector3(0, 1, 0), 2)
	p.shake(0.3)
	await wait(0.45)
	h.bar("front", true)
	hunt.flip(true)
	rat.pose = "sit"
	hud.hear("CS_33", 3.0)
	await p.look_to(rat.global_position + Vector3.UP * 0.45, 0.7)
	p.zoom(40, 1.2)
	rat.swing_tail = 2.4                                                # it slides out from under the robe
	await wait(1.5)
	await say("CN_04")
	p.zoom(62, 0.6)
	hud.need("h_rule")
	await wait(1.3)
	hunt.flip(false)
	rat.pose = "eat"
	p.speed_scale = 0.62
	p.can_run = false
	p.frozen = false
	busy = false
	hunt.manual = false
	hunt._left = 4.5
	hunt.hush = Vector2(1.8, 2.5)
	hunt.near = 0.62
	hunt.back = func(): p.put(Vector3(0.0, 0.17, -0.95), 0.0)
	hud.task(["CT_51", "CT_50"])
	var heard := [0]
	hunt.turned.connect(func(q: bool):
		heard[0] += int(q)
		if heard[0] == 3: hud.met())
	spot("bed_ti", ["exercise_book"], "read_", 1.6)
	on("bed_ti", func():
		off("bed_ti")
		await inspect("rule_item", ["CN_05", "CN_06"], -1, "page")
		hud.done("CT_51"))
	spot("bar_side", ["bar_side"], "unbar", 1.5)
	await use("bar_side")
	h.cool("bar_side")
	busy = true
	hunt.end()
	for c in hunt.turned.get_connections(): hunt.turned.disconnect(c.callable)
	hud.met()
	p.frozen = true
	h.bar("side", false)
	await wait(0.5)
	Snd.hold_breath(0.0, 0.05)
	rat.pose = "stand"                                                  # it has turned round without a sound, and stands upon the stool
	rat.position = Vector3(3.15, 0.60, -4.62)                             # on Tí's bed: its eyes are as high as his
	rat.watch = p
	rat.open = 0.0
	rat.face_to(p.global_position)
	var o := h.lamp(Vector3(3.75, 1.15, -4.05), Color(1.0, 0.58, 0.30), 1.1, 2.4, false)
	await wait(0.9)
	await p.look_to(rat.global_position + Vector3.UP * 0.86, 0.75)
	p.zoom(36, 0.5)
	await wait(0.9)
	Snd.sfx("s_bowl", rat.global_position + Vector3.UP, 4)
	create_tween().tween_property(rat, "open", 0.9, 0.12)
	p.shake(0.35)
	await wait(0.8)
	await say("CN_07")
	rat.open = 0.0
	h.light("lamp_table", false)
	h.moon = 0.1
	Snd.sfx("rat_cry", rat.global_position, 2)
	await wait(0.12)
	rat.queue_free()
	o.queue_free()
	Snd.sfx("rat_run", Vector3(-1.2, 0.3, -3.6), 4)
	await wait(1.1)
	h.moon = 0.5
	p.zoom(62, 0.4)
	Snd.sfx("match", Vector3.INF, -2)
	lamp_up(true)
	await wait(0.5)
	await say("CN_08")
	hud.task([])
	p.speed_scale = 1.0
	p.can_run = true
	p.frozen = false
	busy = false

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
const YARD_ROUND := [Vector3(5.5, 0, 0.9), Vector3(1.2, 0, 2.9), Vector3(-3.0, 0, 3.4), Vector3(-3.2, 0, 6.0), Vector3(1.6, 0, 6.2), Vector3(5.2, 0, 3.6)]
const ROOM_ROUND := [Vector3(-0.9, 0.15, -0.95), Vector3(-0.9, 0.15, -3.75), Vector3(1.6, 0.15, -3.95), Vector3(3.2, 0.15, -3.5), Vector3(2.5, 0.15, -1.1)]
func _c1_altar() -> void:
	var h := _house("lamp")
	Mood.night = 0.95
	hud.fade(0, 1.0)
	_house_extras(h)
	var nail := prop("mumnote_item", Vector3(-0.28, 1.28, 8.90), PI, "note", "read_")
	nail.rotation = Vector3(PI / 2, 0, 0.10)
	h.bar("gate", true, false)
	h.door("side", true, 0.9)
	hud.task(["CT_52"])
	hint = "h_intent"
	await use("note")
	h.cool("note")
	nail.visible = false
	p.frozen = true
	Snd.sfx("lock_rattle" if Snd.has("lock_rattle") else "bar_in", h.at("gate_a"), 0)
	await say("CN_09")
	await inspect("mumnote_item", ["CN_10"], -1, "paper_small")
	await say("CN_11")
	hud.done("CT_52")
	# two lights come round the corner of the house
	var rats: Array = []
	for i in 2:
		var b := Beast.make(["ratblue", "ratred"][i])
		h.add_child(b)
		_lantern(b)
		b.position = [Vector3(5.7, 0, -2.6), Vector3(5.9, 0, -4.2)][i]
		rats.append(b)
	var near_ := func() -> Vector3:
		var a: Beast = rats[0]
		for b in rats: if b.global_position.distance_to(p.global_position) < a.global_position.distance_to(p.global_position): a = b
		return a.global_position + Vector3.UP * 0.8
	hunt.begin("rat_teeth", near_, rats, {"manual": true, "near": 0.85, "noise": Vector2(4.6, 6.8)})
	hud.hear("CS_32", 3.5)
	p.look_to(Vector3(5.6, 1.0, -0.4), 1.0)
	rats[0].go([Vector3(5.6, 0, -0.4), Vector3(5.3, 0, 0.9)], 0.9)
	await wait(1.2)
	await say("CN_12")
	rats[1].go([Vector3(5.0, 0, 0.6), Vector3(0.9, 0, 1.1), Vector3(0.1, 0, 0.6)], 1.5)
	await wait(1.6)
	hunt.flip(true)
	hud.need("h_hood")
	await until(func(): return hunt.covered)
	hud.need("h_rule2")
	await wait(1.0)
	hunt.flip(false)
	rats[0].patrol(YARD_ROUND, 0.75)
	var goes_in := func():
		await rats[1].go([Vector3(0.1, 0, 0.6)], 1.3)
		if scene != "c1_altar" or not is_instance_valid(h): return
		h.bar("front", false)
		h.door("front", true, 1.2)
		await wait(1.0)
		if scene == "c1_altar" and is_instance_valid(rats[1]): rats[1].patrol(ROOM_ROUND, 0.62)
	goes_in.call()
	p.frozen = false
	p.speed_scale = 0.72
	p.can_run = false
	hunt.manual = false
	hunt._left = 6.0
	hunt.back = func():
		p.put(Vector3(0.3, 0.05, 7.9), 0.0)
		rats[0].position = YARD_ROUND[0]
	get_tree().create_timer(14.0, false).timeout.connect(func(): if scene == "c1_altar": hud.met())
	hud.add_task("CT_53")
	hint = "n_key"
	spot("key", Place.box(-0.27, 1.45, -5.02, 0.40, 0.46, 0.30), "take", 1.6)
	await use("key")
	h.cool("key")
	busy = true
	p.frozen = true
	Snd.sfx("pick_up", h.at("photo_0"))
	var tilt := create_tween()
	tilt.tween_property(h.find("photo_0"), "rotation:z", 0.16, 0.5)
	await wait(0.6)
	Snd.sfx("coins", h.at("photo_0"), -4, 1.3)
	await say("CN_13")
	hud.done("CT_53")
	# the other picture. Nothing moves but the eyes, and everything else is quiet
	Snd.hold_breath(0.0, 0.3)
	p.look_to(h.at("photo_1") + Vector3(0, 0.02, 0), 0.9)
	p.zoom(26, 1.6)
	await wait(1.9)
	h.vis("photo_1", false)
	h.vis("photo_1b", true)
	Snd.sfx("s_eyes", h.at("photo_1"), 2)
	main.pulse(0.7)
	await wait(1.5)
	p.zoom(62, 0.5)
	await say("CN_14")
	Snd.sing(2.0)
	p.frozen = false
	busy = false
	hunt.back = func():
		p.put(Vector3(0.0, 0.17, -4.0), PI)
		rats[1].position = ROOM_ROUND[4]
	hud.add_task("CT_54")
	hint = "n_gate"
	spot("gate", Place.box(0, 0.5, 8.95, 1.3, 1.2, 0.2), "open", 1.5)
	await use("gate")
	h.cool("gate")
	busy = true
	hunt.end()
	p.frozen = true
	Snd.sfx("bar_out", h.at("gate_a"))
	await wait(0.5)
	# it is opened from the other side
	h.strike_up()
	h.muffled = false
	h.band_place = Vector3(0, 1.0, 10.6)
	h.glow = 1.2
	create_tween().tween_property(h, "band_loud", -3.0, 1.6)
	hud.hear("CN_15", 2.5)
	h.find("bar_gate").visible = false
	await wait(0.9)
	h.door("gate", true, 2.2)
	main.pulse(0.8)
	create_tween().tween_property(p, "global_position", p.global_position + Vector3(0, 0, -1.5), 1.2)
	await wait(1.7)
	hunt.cover(true) if not hunt.covered else null
	await say("CM_17")
	await hud.fade(1, 0.5)
	hud.task([])
	busy = false
	p.frozen = false

# ---------- 18. under the bed ----------
func _c1_chores() -> void:
	hud.fade(1, 0)
	var h := _house("under")
	lamp_up(false)
	h.vis("lamp_table", false)
	Mood.night = 1.0
	h.moon = 0.30
	h.muffled = false
	Snd.sfx("cloth", Vector3.INF, -6)
	p.sit(UNDER, PI / 2, false, 1.5, 0.0)
	var lying := UNDER
	var rats: Array = []
	var ways := [[Vector3(0.1, 0.15, -1.0), Vector3(2.3, 0.15, -1.0), Vector3(2.9, 0.15, -2.2)], [Vector3(0.0, 0.15, -1.2), Vector3(-0.6, 0.15, -3.3), Vector3(0.9, 0.15, -3.95)], [Vector3(0.1, 0.15, -0.9), Vector3(1.9, 0.15, -0.9), Vector3(3.1, 0.15, -1.3)],
		[Vector3(0.0, 0.15, -1.1), Vector3(-0.9, 0.15, -2.4), Vector3(-0.8, 0.15, -3.8)], [Vector3(0.1, 0.15, -1.0), Vector3(2.1, 0.15, -1.2), Vector3(2.5, 0.15, -3.4)]]
	var round_ := [[Vector3(2.9, 0.15, -2.6), Vector3(3.2, 0.15, -3.5), Vector3(2.2, 0.15, -3.9), Vector3(2.3, 0.15, -1.4)], [], [Vector3(3.2, 0.15, -0.8), Vector3(2.4, 0.15, -0.9), Vector3(3.2, 0.15, -2.0)], [], [Vector3(1.6, 0.15, -3.9), Vector3(3.3, 0.15, -3.8), Vector3(3.1, 0.15, -2.9)]]
	for i in 5:
		var b := Beast.make(["ratred", "ratserv", "ratblue", "ratserv", "ratserv"][i])
		h.add_child(b)
		b.position = Vector3(0.1, 0, 1.4 + i * 1.25)
		if i in [0, 2, 4]: _lantern(b, 1.1, 3.6)
		rats.append(b)
	h.band_place = Vector3(0, 1.0, 2.4)
	hunt.begin("march", func(): return Vector3(0.4, 1.0, -1.2), rats, {"manual": true, "eyes": false, "db": -3.0, "noise": Vector2(3.6, 5.2), "hush": Vector2(2.2, 3.0)})
	hud.fade(0, 1.4)
	for i in 5:
		rats[i].go(ways[i], 0.95)
		await wait(0.55)
	await wait(1.6)
	await say("CN_16")
	await wait(0.8)
	hunt.flip(true)
	await wait(0.7)
	await say("CN_17")
	await say("CN_18")
	# one comes to the bed. First the shoes, then nothing, then the face from above
	hunt.flip(false)
	p.look_to(Vector3(3.45, 0.30, -1.15), 0.8)
	await rats[2].go([Vector3(3.5, 0.15, -1.1)], 0.7)
	rats[2].rotation.y = PI / 2
	hunt.flip(true)
	rats[2].pose = "stand"
	await wait(2.0)
	var face := Beast.make("ratserv")
	h.add_child(face)
	face.rotation = Vector3(0, PI / 2, 0)
	face.basis = Basis(Vector3.UP, PI / 2) * Basis(Vector3.BACK, PI)        # head down
	face.position = Vector3(3.55, 1.62, -1.10)
	face.watch = p
	face.chin = 0.56
	var o := h.lamp(Vector3(3.75, 0.24, -0.85), Color(1.0, 0.40, 0.20), 0.9, 1.5, false)
	var drop := create_tween()
	drop.tween_property(face, "position:y", 1.16, 0.10)
	await wait(0.10)
	Snd.sfx("s_under", Vector3(3.66, 0.3, -1.1), 4)
	p.zoom(46, 0.15)
	p.shake(0.25)
	await wait(0.5)
	face.open = 0.35
	for i in 4:                                                         # it smells him, and does not find him
		Snd.sfx("nose", Vector3(3.7, 0.3, -1.1), 2)
		face.scared = 0.0
		await wait(0.62)
	drop = create_tween()
	drop.tween_property(face, "position:y", 1.75, 0.35)
	await wait(0.4)
	face.queue_free()
	o.queue_free()
	p.zoom(62, 0.5)
	hunt.flip(false)
	rats[2].go([Vector3(3.3, 0.15, -0.9)], 0.8)
	await wait(0.9)
	for i in [0, 2, 4]: rats[i].patrol(round_[i], 0.7)
	hunt.manual = false
	hunt._left = 5.0
	hunt.back = func():
		along = 1.3 if along > 2.0 else 0.0
		p.global_position = lying
	hud.task(["CT_55"])
	hud.need("h_rail")
	along = 0.0
	p.yaw_reach = PI
	var far := [false]
	var tell := func():
		await until(func(): return scene != "c1_chores" or along > 1.2)
		if scene == "c1_chores": hud.met()
		far[0] = true
	tell.call()
	p.look_to(Vector3(4.2, 0.3, -3.5), 1.2)
	await rail([UNDER, Vector3(4.05, -0.33, -2.05), Vector3(3.85, -0.33, -3.00), Vector3(4.25, -0.33, -3.72), Vector3(5.05, -0.46, -3.72), Vector3(5.55, -0.48, -2.7)], 0.62, "h_rail", Callable(), "cloth", 0.30)
	hunt.end()
	busy = true
	p.still = true
	hud.met()
	hud.done("CT_55")
	await wait(0.5)
	# a small hand over his mouth
	Snd.hold_breath(0.0, 0.05)
	Snd.sfx("gasp", Vector3.INF, -5)
	p.shake(0.3)
	await say("CN_19")
	_veil(1.0, 0.5, 0.85)
	Snd.sfx("cloth", Vector3.INF, 2)
	await say("CN_20")
	await hud.fade(1, 0.8)
	await say("CN_21")
	p.stand(Vector3(5.5, 0.05, -2.0))
	p.still = false
	busy = false

# ---------- 19. the rats' wedding ----------
const GIFTS := [["ratblue", 0.0, -0.30, "play_walk"], ["ratserv", 0.55, 0.42, "drum_walk"], ["ratserv", 1.7, -0.62, "walk"], ["ratserv", 1.7, 0.62, "walk"], ["ratblue", 2.9, 0.0, "carry"], ["ratserv", 4.1, 0.1, "carry"], ["ratblue", 5.3, -0.1, "carry"],
	["ratserv", 6.35, 0.45, "walk"], ["ratbride", 6.7, 0.18, "walk"], ["ratred", 6.75, -0.45, "walk"], ["coc", 10.0, -0.55, "walk"], ["ratserv", 10.7, 0.55, "walk"], ["ratblue", 11.7, -0.1, "drum_walk"]]
const MINE := 8.7                                            ## his own place in the row
const CAT_Z := -99.5
var _row: Array = []
var _head := 0.0                                             ## how far the first of them has come
var _start := -46.0
## Behind a film that is drawn as a print: bare paper, so that whoever stands before it is seen against it.
func _paper(at_z: float, color := Color(1.0, 0.90, 0.66)) -> Node3D:
	var q := MeshInstance3D.new()
	q.mesh = QuadMesh.new()
	q.mesh.size = Vector2(70, 40)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.disable_fog = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = color
	q.material_override = m
	room.add_child(q)
	q.position = Vector3(0, 8, at_z)
	return q
func _wedding(at: float) -> Village:
	var fresh := not room is Village
	var v: Village = main.open("village") if fresh else room
	for e in v.things.duplicate(): if e.has("id"): v.cool(e.id)
	has_phone = false
	Mood.night = 0.95
	v.glow_far = false
	v.glow.visible = false
	v.shut_all({})
	for b in _row: if is_instance_valid(b[0]): b[0].queue_free()
	_row.clear()
	_head = at
	for g in GIFTS:
		var b := Beast.make(g[0])
		v.add_child(b)
		b.afoot = true
		b.pose = g[3]
		b.speed = 0.85
		_row.append([b, g[1], g[2]])
	for i in [2, 3, 11]: _lantern(_row[i][0], 1.7, 5.0)
	_row[0][0].give(_item("horn_item"), "R")
	_row[1][0].give(_item("drumlet_item"), "L")
	_row[12][0].give(_item("drumlet_item"), "L")
	_row[4][0].give(_item("carp_item"), "R", Vector3(0.10, 0.05, 0.05))
	_row[5][0].give(_item("rooster_item"), "R", Vector3(0.10, 0.02, 0.05))
	_row[6][0].give(_item("censer_item"), "R", Vector3(0.10, 0.02, 0.05))
	var umbrella := _item("parasolup_item")                               # held straight up, whatever the arm does
	_row[7][0].add_child(umbrella)
	umbrella.position = Vector3(-0.20, 0.62, 0.16)
	umbrella.rotation = Vector3(-0.10, 0, 0)
	_line_up(0.0)
	return v
func _line_up(_dt: float) -> void:
	for q in _row:
		if not is_instance_valid(q[0]) or q[0].has_meta("free"): continue
		q[0].global_position = Vector3(q[2] + 0.05 * sin(_head * 1.3 + q[1]), 0.02, _start - _head + q[1])
		q[0].rotation.y = PI
func _c1_rounds() -> void:
	hud.fade(1, 0)
	var v := _wedding(0.0)
	Snd.air({"night_wind": 0.5}, {}, 1.0)
	var moving := [true]
	var walk_ := func():
		while moving[0] and scene == "c1_rounds" and is_instance_valid(v):
			var dt: float = await tick
			if not hunt.quiet and not hunt.dying and not hunt.held_up() or filming: _head += 0.85 * dt
			_line_up(dt)
	walk_.call()
	p.put(Vector3(0, 0.05, _start + MINE), 0.0)
	# the picture that hangs in every house, and then it begins to walk
	main.screen.set_shader_parameter("ink", 4.0)
	Snd.beds({"march": 0.8}, 0.6)
	hud.fade(0, 1.0)
	var z := _start
	var paper_ := _paper(z + 17.0)
	await cut([
		{"t": 4.2, "a": Vector3(1.25, 1.35, z - 3.6), "b": Vector3(1.25, 1.25, z - 4.6), "at": Vector3(-0.1, 0.55, z + 1.5), "fov": 60, "say": "CN_25"},
		{"t": 3.6, "a": Vector3(1.35, 0.75, z + 0.6), "b": Vector3(1.35, 0.75, z - 1.0), "at": Vector3(-0.2, 0.62, z - 0.6), "to": Vector3(-0.2, 0.62, z - 2.0), "fov": 62, "say": "CN_23", "do": func():
			paper_.rotation.y = PI / 2
			paper_.position = Vector3(-1.8, 8, z)
			main.screen.set_shader_parameter("ink", 2.0)},
		{"t": 3.6, "a": Vector3(0.95, 0.62, z - 3.4), "b": Vector3(0.80, 0.66, z - 4.3), "at": Vector3(-0.1, 0.85, z + 0.6), "to": Vector3(-0.1, 0.85, z - 0.9), "fov": 52, "say": "CN_24", "do": func():
			paper_.visible = false
			main.screen.set_shader_parameter("ink", 0.0)
			_row[6][0].watch_at = Vector3(0.9, 0.7, z - 3.9)                 # one of them has noticed
			Snd.sfx("rat_talk", Vector3(0, 0.8, z), 2)}])
	paper_.queue_free()
	_row[6][0].watch_at = Vector3.INF
	_veil(1.0, 0.02, 0.85)
	_head = 1.0
	_line_up(0.0)
	p.put(Vector3(0, 0.05, _start + MINE), 0.0)
	Snd.beds({}, 0.3)
	_veil(0.24, 1.4, 0.85)                                              # the cloth hangs over his eyes: he sees the lane from under it
	p.speed_scale = 1.0
	var coc: Beast = _row[10][0]
	var all: Array = _row.map(func(q): return q[0])
	along = 0.0
	hunt.begin("march", func(): return Vector3(0, 0.9, _start - _head + 2.0), all, {"eyes": false, "noise": Vector2(4.6, 7.0), "hush": Vector2(2.0, 3.0), "first": 7.0})
	hunt.back = func():
		_head = maxf(1.0, _head - 2.0)
		along = maxf(0.0, _head - 1.0)
		_line_up(0.0)
	hud.task(["CT_56"])
	hud.need("h_row")
	var story_ := func():
		await wait(6.0)
		if scene == "c1_rounds": await say("CN_22", null)
	story_.call()
	# the gate where somebody calls him by his name
	var g := v.gate_at(-1, -61.5)
	var mum := Person.make("mum")
	v.add_child(mum)
	mum.position = Vector3(-2.55, 0.05, -61.5)
	mum.rotation.y = PI / 2
	mum.pose = "stand"
	mum.stare = true
	mum.visible = false
	var warm := v.lamp(Vector3(-2.3, 1.7, -61.3), Color(1.0, 0.72, 0.38), 0.0, 4.5, false)
	var lure := func():
		await until(func(): return scene != "c1_rounds" or p.global_position.z < -56.5)
		if scene != "c1_rounds": return
		hud.met()
		mum.visible = true
		if not g.is_empty(): v._turn(g, 1.35)
		create_tween().tween_property(warm, "light_energy", 1.8, 0.8)
		Snd.sfx("door_creak", Vector3(-1.9, 1, -61.5), 2)
		spot("mum", Place.box(-1.85, 1.15, -61.5, 0.9, 1.2, 1.3), "answer_", 1.9)
		on("mum", func():
			hunt.kind = "mum"
			hunt._die()
			await until(func(): return not hunt.dying)
			hunt.kind = "rats")
		await say("CN_26")
		await wait(1.2)
		if scene == "c1_rounds": await say("CN_27")
		await until(func(): return scene != "c1_rounds" or p.global_position.z < -62.6)
		if scene != "c1_rounds": return
		off("mum")
		create_tween().tween_property(warm, "light_energy", 0.0, 0.25)
		mum.stare = false
		await say("CN_28")
		mum.visible = false
		if not g.is_empty(): v._turn(g, 0.0)
		Snd.sfx("s_near", Vector3(-1.9, 1, p.global_position.z + 1.0), 0)
	lure.call()
	var room_ := func() -> float: return _head - 1.0 + 0.75
	var behind := func():
		while scene == "c1_rounds" and moving[0]:
			await tick
			hunt.extra = 0.35 if _head - 1.0 - along > 2.4 and not hunt.quiet and not hunt.held_up() else 0.0
			if is_instance_valid(coc) and not hunt.quiet: coc.watch = p if fmod(Time.get_ticks_msec() / 1000.0, 9.0) < 3.0 else null
	behind.call()
	await rail([Vector3(0, 0.05, _start + MINE), Vector3(0, 0.05, CAT_Z + 5.0 + MINE)], 1.15, "h_row", room_, "step_bare", 0.62)
	moving[0] = false
	hunt.extra = 0.0
	hunt.end()
	for q in _row: if is_instance_valid(q[0]): q[0].hold = false

# ---------- 20. the cat takes its gifts ----------
func _c1_voice() -> void:
	var v := _wedding(-CAT_Z + _start - 5.0)
	p.put(Vector3(0, 0.05, CAT_Z + 5.0 + MINE), 0.0)
	_unveil()
	hud.fade(0, 0.8)
	for q in _row:
		q[0].afoot = false
		q[0].pose = "stand" if q[0].pose != "carry" else "carry"
	var cat := Beast.make("cat", 1.75)
	v.add_child(cat)
	cat.position = Vector3(0, 0, CAT_Z - 1.6)
	cat.pose = "sit"
	cat.black(true)
	cat.breath = 0.6
	v.put_glow(CAT_Z - 6.0, 1.3)
	var red := v.lamp(Vector3(0.9, 2.3, CAT_Z + 1.2), Color(1.0, 0.32, 0.14), 1.2, 7.0, true)
	hud.task(["CT_57"])
	var coc: Beast = _row[10][0]
	var paper_ := _paper(CAT_Z - 8.0)
	var low: OmniLight3D = v.lamp(Vector3(0.25, 0.5, CAT_Z + 0.9), Color(1.0, 0.42, 0.16), 0.0, 4.2, false)
	await cut([{"t": 5.0, "a": Vector3(1.3, 1.2, CAT_Z + 9.0), "b": Vector3(1.3, 1.5, CAT_Z + 7.0), "at": Vector3(-0.3, 1.2, CAT_Z), "to": Vector3(-0.2, 1.7, CAT_Z), "fov": 52, "say": "CN_29",
		"do": func():
			main.screen.set_shader_parameter("ink", 4.0)
			cat.paw = 1.0
			for i in [0, 1, 4, 5]: _row[i][0].pose = "bow"},
		{"t": 2.4, "a": Vector3(0.5, 1.2, CAT_Z + 2.6), "b": Vector3(0.35, 1.5, CAT_Z + 1.9), "at": Vector3(0, 2.1, CAT_Z - 1.0), "fov": 48, "do": func():
			main.screen.set_shader_parameter("ink", 0.0)
			paper_.visible = false
			cat.black(false)
			low.light_energy = 2.2
			cat.paw = 0.0
			cat.watch_at = Vector3(0.4, 1.4, CAT_Z + 2.4)
			Snd.sfx("cat_song", cat.head_at(), 2)}])
	paper_.queue_free()
	low.queue_free()
	cat.black(true)
	_veil(0.22, 0.6, 0.85)
	await say("CN_30")
	# the row moves up, one gift at a time
	hunt.begin("march", func(): return Vector3(0, 0.9, CAT_Z + 4.0), [cat] + _row.map(func(q): return q[0]), {"manual": true, "eyes": false, "kind": "cat", "db": -3.0})
	var at_ := [0.0]
	var base := _head
	along = 0.0
	hunt.back = func(): along = at_[0]
	var turn_ := [0]
	var show := func():
		var order_ := [[0, 1], [4], [5], [9, 8, 7, 6]]
		for i in 4:
			hunt.flip(false)
			cat.paw = 0.0
			cat.watch_at = Vector3.INF
			for k in _row: if is_instance_valid(k[0]) and not k[0].has_meta("free"): k[0].afoot = true; k[0].pose = "carry" if k[0].hands.size() > 0 and k[1] in [2.9, 4.1, 5.3] else "walk"
			for k in order_[i]:                                          # those whose turn it was go by, along the wall, into the dark
				var b: Beast = _row[k][0]
				b.set_meta("free", true)
				if i < 3: b.go([Vector3(-1.1, 0.02, CAT_Z + 1.4), Vector3(-1.35, 0.02, CAT_Z - 2.5), Vector3(-1.2, 0.02, CAT_Z - 9.0)], 1.3)
			var t := 0.0
			while t < 3.0:
				var dt: float = await tick
				if hunt.dying: continue
				t += dt
				_head = base + (i + t / 3.0) * 1.35
				at_[0] = (i + t / 3.0) * 1.35 - 0.2
				_line_up(dt)
			while along < (i + 1) * 1.35 - 0.55: await tick                 # it waits for him, too
			for k in _row: if is_instance_valid(k[0]): k[0].afoot = false
			at_[0] = along
			hunt.flip(true)
			create_tween().tween_property(cat, "paw", 1.0, 0.8)
			cat.watch = null
			cat.watch_at = [Vector3(0, 0.8, CAT_Z + 2), Vector3(0, 0.8, CAT_Z + 3), p.cam.global_position, Vector3(0, 0.5, CAT_Z + 2)][i]
			if i < 2: say(["CN_31", "CN_32"][i])
			Snd.sfx("nose", cat.head_at(), 4, 0.55)
			await wait(2.6)
			while hunt.dying: await tick
		turn_[0] = 1
	show.call()
	hud.need("h_row")
	await rail([p.global_position, p.global_position + Vector3(0, 0, -5.0)], 1.15, "h_row", func(): return at_[0] + 0.15, "step_bare", 0.62)
	await until(func(): return turn_[0] == 1)
	hud.met()
	hunt.end()
	busy = true
	p.frozen = true
	p.set_physics_process(false)
	# the one before him
	var groom: Beast = _row[9][0]
	groom.position = Vector3(-0.1, 0.02, p.global_position.z - 1.5)
	groom.rotation.y = PI
	groom.pose = "bow"
	for i in [6, 7, 8]: if is_instance_valid(_row[i][0]): _row[i][0].visible = false
	cat.watch_at = groom.global_position + Vector3.UP * 0.6
	p.look_to(groom.global_position + Vector3.UP * 0.7, 0.6)
	await say("CN_33")
	groom.scared = 1.0
	await wait(1.1)
	hud.fade(1, 0.02)
	Snd.sfx("s_take", groom.global_position + Vector3.UP, 4)
	groom.queue_free()
	await wait(0.22)
	hud.fade(0, 0.02)
	p.shake(0.5)
	var hat := _item("cloth_item")
	v.add_child(hat)
	hat.position = Vector3(-0.1, 0.9, p.global_position.z - 1.5)
	create_tween().tween_property(hat, "position:y", 0.03, 1.5).set_trans(Tween.TRANS_SINE)
	await wait(2.2)
	# his turn
	cat.black(false)
	cat.paw = 0.0
	cat.pose = "stalk"
	var near_ := Vector3(0, 0, p.global_position.z - 3.05)
	cat.watch = p
	red.position = Vector3(0.9, 2.1, p.global_position.z - 0.3)
	cat.go([near_], 0.8, "stalk")
	Snd.beds({"purr_big": 0.8, "breath_big": 0.5}, 1.0)
	p.look_to(Vector3(0, 1.9, CAT_Z), 1.0)
	_veil(0.15, 1.2, 0.85)
	await until(func(): return not cat.moving())
	await p.look_to(cat.head_at(), 0.8)
	p.zoom(52, 1.0)
	cat.open = 0.12
	Snd.sfx("cat_speaks", cat.head_at(), 3)
	await say("CN_34")
	var ids := ["CN_36", "CN_38", "CN_37"]
	while true:
		Snd.sfx("cat_speaks", cat.head_at(), 3)
		await say("CN_35")
		var pick := await choose(ids)
		p.frozen = true
		if pick == "CN_37": break
		if pick == "CN_38":
			ids.erase("CN_38")
			cat.go([near_ + Vector3(0, 0, 0.35)], 0.5, "stalk")
			Snd.sfx("nose", cat.head_at(), 6, 0.5)
			await wait(1.6)
			continue
		ids.erase("CN_36")                                              # he has learned that one
		cat.visible = false
		await _death("mum")
		cat.visible = true
		p.frozen = true
		await wait(0.8)
	carry("brush_item")
	Snd.sfx("cloth", Vector3.INF, -2)
	await wait(0.7)
	Snd.hold_breath(0.0, 0.3)
	Snd.beds({"breath_big": 0.8}, 0.3)
	Snd.sfx("nose", cat.head_at(), 6, 0.5)
	await say("CN_39")
	await say("CN_40")
	cat.paw = 1.0
	cat.open = 0.5
	coc.set_meta("free", true)
	coc.position = Vector3(-0.7, 0.02, p.global_position.z + 0.8)
	coc.watch = null
	coc.go([Vector3(-0.35, 0.02, p.global_position.z - 1.7)], 4.2, "stand")
	await wait(0.55)
	Snd.sfx("rat_cry", coc.global_position + Vector3.UP * 0.5, 3)
	await wait(0.16)
	_unveil()
	cat.paw = 0.2
	cat.open = 1.0
	Snd.sfx("s_face", Vector3.INF, 2)
	p.shake(0.9)
	main.pulse(1.0)
	await wait(0.75)
	drop_hand()
	hud.task(["CT_58"])
	p.look_to(Vector3(0, 1.4, p.global_position.z + 9.0), 0.42)
	say("CN_41")
	await wait(0.44)
	for q in _row: if is_instance_valid(q[0]): q[0].queue_free()
	_row.clear()
	p.set_physics_process(true)
	p.zoom(66, 0.3)
	busy = false
	cat.scale = Vector3.ONE * 1.55
	var way_: Array = []
	for z in range(int(p.global_position.z) + 5, -36, 6): way_.append(Vector3(0.3 * sin(z * 0.7), 0.05, z))
	way_.append(Vector3(-1.1, 0.05, Village.HOME.z))
	red.queue_free()
	var mine := v.lamp(p.global_position + Vector3.UP * 2.0, Color(1.0, 0.36, 0.18), 1.5, 7.0, false)
	v.put_glow(-34.0, 0.01)
	await chase(way_, cat, {"gap": 5.5, "near": 1.1, "run": func(_dt: float, _b: float): mine.position = p.global_position.lerp(cat.global_position, 0.35) + Vector3.UP * 2.1})
	busy = true
	p.frozen = true
	Snd.sfx("door_slam", Vector3.INF, 2)
	await hud.fade(1, 0.05)
	Snd.silence()
	await wait(1.2)
	await say("CN_42")
	await wait(0.7)
	Snd.sfx("s_last", Vector3.INF, -8)
	await say("CM_32")
	busy = false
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
		main.cover(_cloth)
		m.set_shader_parameter("size", Vector2(main.res))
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
