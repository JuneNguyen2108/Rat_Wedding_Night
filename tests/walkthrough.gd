extends "res://../tests/play_test.gd"
## Somebody plays the game for the first time: walks, looks round, reads, tries everything there is to look at, then does what he is asked.
## Never teleports and never skips a line.   -- from=wake to=wake lang=vi [explore=0]    (tools/walkthrough.sh records it)
const DT := 1.0 / 60.0
const DOWNSTAIRS := ["guard's telephone", "logbook", "ground floor notices", "gate to the fourth floor", "stone bench"]
const SHUT := ["door", "door of 203", "washroom door", "top bunk"]
var gone := {}                    ## what he has already looked at
var tries := {}
var star := AStar3D.new()
var star_of: Dictionary
var turn := Vector2.ZERO          ## how fast his head is going
var note := []                    ## where something did not go smoothly
var t0 := 0.0
var used_ids := {}
var pick_n := 0

func _run() -> void:
	for a in OS.get_cmdline_user_args(): if "=" in a and not a.begins_with("--"): opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	root.unfocusable = true
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await step()
	st = main.story
	p = main.player
	root.get_node("Lang").set_code(opt.lang)
	root.get_node("Save").settings.lang = opt.lang
	root.get_node("Save").story.film_seen = false
	load("res://scripts/film.gd").follow = false
	order = main.story.order()
	_on_cam = p.cam.get_child_count()
	if opt.from == "dream": await _menu()
	st.entered.connect(func(s):
		if scene_t > 1.0 and _prev != "": print("PASS %s took %.0f s, looked at %d things" % [_prev, scene_t, gone.size()])
		_prev = s
		scene_t = 0.0
		used_ids = {}
		if order.find(s) > order.find(opt.to): over = true)
	main.play(opt.from)
	while not over:
		var c := clock
		await play()
		if clock == c: await step()                             # never a turn without time passing
	for n_ in note: print("trace ", n_)
	print("RESULT walkthrough %s-%s %.0f s, %d things looked at, %d rough spots, %d failed" % [opt.from, opt.to, clock, gone.size(), note.size(), bad])
	quit(bad)

func step() -> void:
	await physics_frame
	clock += DT
	scene_t += DT
	if opt.has("trace") and int(clock * 60) % 300 == 0: print("trace %.0f s (%.0f real) %s step=%s busy=%s speaking=%s hot=%s at %s map=%d tasks=%s" % [clock, Time.get_ticks_msec() / 1000.0, st.scene, st.step, st.busy, st.speaking, st._on.keys(), p.global_position.snapped(Vector3.ONE * 0.1), flood.size(), main.hud.open_tasks()])
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func rest(s: float) -> void:
	var u: float = clock + s
	while clock < u and not over: await step()
func let_go() -> void: for k in ["fwd", "back", "left", "right", "run", "use", "crouch", "notes"]: press(k, false)

func _menu() -> void:
	main.menu.home()
	await rest(5.0)
	for k in [[4, 5.0], [3, 4.0], [2, 4.0]]:                     # credits, settings, scenes
		var l = main.menu.list
		var i: int = l.get_child_count() - 1 - (5 - k[0])
		l.get_child(i).grab_focus()
		await rest(0.7)
		l.get_child(i).pressed.emit()
		await rest(k[1])
		main.menu.back()
		await rest(1.2)
	for b in main.menu.list.get_children(): if b.text == root.get_node("Lang").ui("new"): b.grab_focus()
	await rest(1.0)

# ---------- hands and eyes ----------
## The four things that are not done with keys and buttons here; tests/human_test.gd does them for real.
func tap() -> void:
	if main.hud.choosing: main.hud.take(main.hud._pick)
	elif st.held: st.close_item()
	else: main.use()
func closer(_e: Dictionary) -> void: pass
func lift(to: Vector3) -> void: p.put(to, p.rotation.y, p.cam.rotation.x)
func hand_job(rel: Vector2, grip: bool) -> void: st.job.move(rel, grip)
func hand_pad(pad, rel: Vector2) -> void: pad.move(rel, true, false)
## Turn the head towards a point like a wrist does it: quick when far, slow at the end. Returns what is left in radians.
func gaze(c: Vector3, quick := 1.0) -> float:
	if p.still or (p._pull and p._pull.is_running()):
		turn = Vector2.ZERO
		return 9.0
	var d: Vector3 = c - p.cam.global_position
	return bend(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()), quick)
func bend(yaw: float, tilt: float, quick := 1.0) -> float:
	var e := Vector2(wrapf(yaw - p.rotation.y, -PI, PI), clampf(tilt, -1.35, 1.35) - p.cam.rotation.x)
	var want: Vector2 = (e * 4.2 * quick).limit_length(2.6 * quick)
	turn = turn.lerp(want, 0.13)
	if p.seat != Vector3.INF and p.yaw_reach < PI: p.rotation.y = p.yaw_mid + clampf(wrapf(p.rotation.y + turn.x * DT - p.yaw_mid, -PI, PI), -p.yaw_reach, p.yaw_reach)
	else: p.rotation.y += turn.x * DT
	p.cam.rotation.x += turn.y * DT
	return e.length()

func bend_left(c: Vector3) -> Vector2:
	var d: Vector3 = c - p.cam.global_position
	return Vector2(wrapf(atan2(-d.x, -d.z) - p.rotation.y, -PI, PI), atan2(d.y, Vector2(d.x, d.z).length()) - p.cam.rotation.x)
func interrupted() -> bool: return over or main.hud.choosing or st.step in ["close", "hold", "work", "write", "wipe", "answer"] or p.frozen or tempted()
## Only for the films (falls=1): he looks back twice in the lane, and lets himself be caught once in the maze.
var _caught := false
func tempted() -> bool:
	if not opt.has("falls") or p.frozen: return false
	if st.scene == "c1_lane" and main.room and main.room.get("looks") != null and main.room.rule: return main.room.looks < 2 and p.global_position.z < [-15.2, -14.9][main.room.looks]
	return st.scene == "c2_maze" and main.room and main.room.get("slate") != null and not _caught and (main.room.now == 2 or st.hunt.dying)
func give_in() -> void:
	let_go()
	if st.scene == "c2_maze":
		await step()
		if st.hunt.dying: _caught = true
		return
	await rest(0.5)
	var n: int = main.room.looks
	var to: float = p.rotation.y + PI
	var t := 0.0
	while t < 4.0 and st.scene == "c1_lane" and main.room.looks == n:
		await step()
		t += DT
		bend(to, -0.05, 0.9)
	await rest(1.6)

# ---------- feet ----------
var _sign := ""
var _spots := {}
## The map in his head holds until something opens or shuts.
func ways(again := false) -> void:
	var sg := "%s %s %s" % [main.room.get_instance_id(), main.room.has_node("stairs_shut"), main.room.get_meta("ways", 0)]
	for e in main.room.things: if e.has("open"): sg += str(int(e.open))
	for k in _spots.keys(): if _spots[k] == Vector3.INF: _spots.erase(k)           # what was hidden may not be any more
	if sg == _sign and not again: return
	_sign = sg
	_spots = {}
	flood_place = null
	var f := _walkable()
	star = AStar3D.new()
	star_of = {}
	if f.size() < 60: _sign = ""                               # he has hardly landed: look again
	var i := 0
	for k in f:
		if not k is Vector3i: continue
		var free_ := 0
		for d in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1), Vector3i(1, 0, 1), Vector3i(-1, 0, 1), Vector3i(1, 0, -1), Vector3i(-1, 0, -1)]: if f.has(k + d): free_ += 1
		star.add_point(i, f[k], 1.0 + 0.35 * (8 - free_))
		star_of[k] = i
		i += 1
	for k in star_of: for dx in [-1, 0, 1]: for dz in [-1, 0, 1]: for dy in [-1, 0, 1]:
		var q := Vector3i(k.x + dx, k.y + dy, k.z + dz)
		if q == k or not star_of.has(q) or absf(star.get_point_position(star_of[q]).y - star.get_point_position(star_of[k]).y) > 0.45: continue
		if dx != 0 and dz != 0 and not (star_of.has(Vector3i(k.x + dx, k.y, k.z)) and star_of.has(Vector3i(k.x, k.y, k.z + dz))): continue
		star.connect_points(star_of[k], star_of[q], false)

## The best place to stand for a thing, looked for only round it.
func stand_for(e: Dictionary) -> Vector3:
	var id := "%s %s" % [e.get("id", key(e)), e.center]
	if _spots.has(id): return _spots[id]
	var c: Vector3 = e.center
	var best := Vector3.INF
	var score := 99.0
	var space: PhysicsDirectSpaceState3D = p.get_world_3d().direct_space_state
	var m := Vector3i(roundi(c.x * 5), roundi((c.y - 1.2) / 1.2), roundi(c.z * 5))
	for dx in range(-13, 14): for dz in range(-13, 14): for dy in [-1, 0, 1]:
		var v: Variant = flood.get(m + Vector3i(dx, dy, dz))
		if not v is Vector3: continue
		var eye: Vector3 = v + Vector3.UP * 1.6
		var d: float = eye.distance_to(c)
		if Vector2(eye.x - c.x, eye.z - c.z).length() < (0.55 if c.y < v.y + 0.7 else 0.25): continue      # nobody looks at a thing between his feet
		if d > 2.0 or absf(d - 1.35) >= score or not _free(v): continue
		var hit: Dictionary = p.pick(space, eye, (c - eye).normalized())
		if hit.get("body", null) != e.body: continue
		var w: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + (c - eye) * 0.75, 1, [p.get_rid()]))
		var q: float = absf(d - 1.35) + (3.0 if not w.is_empty() else 0.0)
		for k in [Vector3i(2, 0, 0), Vector3i(-2, 0, 0), Vector3i(0, 0, 2), Vector3i(0, 0, -2)]:      # not on a stool
			var low: Variant = flood.get(m + Vector3i(dx, dy, dz) + k)
			if low is Vector3 and v.y - low.y > 0.1: q += 0.7
		if q < score:
			score = q
			best = v
	_spots[id] = best
	return best

func path(to: Vector3) -> PackedVector3Array:
	if star.get_point_count() == 0: return PackedVector3Array()
	return star.get_point_path(star.get_closest_point(p.global_position), star.get_closest_point(to))
func length(w: PackedVector3Array) -> float:
	var l := 0.0
	for i in w.size() - 1: l += w[i].distance_to(w[i + 1])
	return l

## Walk there. False when something else came up on the way.
func go(to: Vector3, near := 0.16) -> bool:
	var w := path(to)
	if w.is_empty(): return false
	w.append(to)
	var i := 0
	var still_ := 0.0
	var last: Vector3 = p.global_position
	while true:
		await step()
		if interrupted():
			let_go()
			return false
		if heed() != "":                                     # they listen: not a step
			let_go()
			continue
		var here: Vector3 = p.global_position
		while i < w.size() - 1 and Vector2(w[i].x - here.x, w[i].z - here.z).length() < 0.42: i += 1
		var flat := Vector2(w[i].x - here.x, w[i].z - here.z)
		if i == w.size() - 1 and flat.length() < near:
			let_go()
			return true
		var ahead: Vector3 = w[mini(i + 3, w.size() - 1)]
		var left := length(w.slice(i))
		var c := ahead if flat.length() > 0.25 else w[i]
		var yaw := atan2(-flat.x, -flat.y)
		var soft := atan2(-(c.x - here.x), -(c.z - here.z)) if Vector2(c.x - here.x, c.z - here.z).length() > 0.5 else yaw
		var err := absf(bend(lerp_angle(yaw, soft, 0.35), clampf((c.y - here.y) * 0.25, -0.45, 0.2) - 0.10 + 0.02 * sin(clock * 0.9), 1.15))
		var off := absf(wrapf(yaw - p.rotation.y, -PI, PI))
		press("fwd", off < (0.9 if flat.length() > 0.6 else 0.35))
		press("run", left > 7.0 and off < 0.35 and p.can_run)
		still_ = 0.0 if here.distance_to(last) > 0.05 else still_ + DT
		if still_ == 0.0: last = here
		if still_ > 2.2:                                     # caught on a corner: a step to the side, like anybody
			note.append("%s: caught at %s on the way to %s" % [st.scene, here.snapped(Vector3.ONE * 0.01), to.snapped(Vector3.ONE * 0.01)])
			press("fwd", false)
			press("back", true)
			press("left" if note.size() % 2 else "right", true)
			await rest(0.4)
			let_go()
			tries["caught"] = tries.get("caught", 0) + 1
			if tries["caught"] % 3 == 0:
				lift(w[mini(i + 1, w.size() - 1)] + Vector3.UP * 0.03)
				note.append("   lifted over it")
			still_ = 0.0
	return false

# ---------- what next ----------
func key(e: Dictionary) -> String: return e.name.en
func allowed(e: Dictionary) -> bool:
	if e.has("id"): return st._on.has(e.id) and not (e.id in ["coach1", "coach2", "reread", "charger", "calendar", "marble", "tea", "candy"] and used_ids.has(e.id))
	if opt.get("explore", "1") == "0" or gone.has(st.scene + key(e)) or tries.get(key(e), 0) > 1 or key(e) in SHUT: return false
	match st.scene:
		"wake": return key(e) not in DOWNSTAIRS
		"letter": return key(e) in DOWNSTAIRS and used_ids.has("guard")      # first the man, then his desk
		"pack", "night", "dream", "bus": return false
	return true

var _known := {}
func choose() -> Dictionary:
	ways()
	var best := {}
	var cost := INF
	for e in main.room.things.duplicate():
		if not allowed(e) or opt.has("falls") and String(e.get("id", "")).begins_with("x_g"): continue
		var q := stand_for(e)
		if q == Vector3.INF: continue
		var c := length(path(q)) + absf(q.y - p.global_position.y) * 2.0
		if e.has("id"): c += 6.0 + (500.0 + used_ids[e.id] if used_ids.has(e.id) else 0.0)
		if e.has("id") and e.id in ["driver", "class"] and st.scene != "wake": c += 40.0         # the way out comes last
		if c < cost:
			cost = c
			best = {"e": e, "q": q}
	return best

func study(e: Dictionary, q: Vector3) -> void:
	var k: String = st.scene + key(e)
	if p.seat == Vector3.INF and q != Vector3.INF:
		if not await go(q): return
	var c: Vector3 = e.center
	var t := 0.0
	while t < 2.6:                                             # find it with the eyes
		await step()
		t += DT
		if interrupted(): return
		var left := gaze(c)
		if p.target.get("body", null) == e.get("body", 1) and left < 0.06 and t > 0.4: break
	if p.target.get("body", null) != e.get("body", 1): await closer(e)
	if p.target.get("body", null) != e.get("body", 1):
		tries[key(e)] = tries.get(key(e), 0) + 1
		if q != Vector3.INF: lift(q)                           # a hand's width, no more
		for i in 40:
			await step()
			gaze(c, 2.0)
	if p.target.get("body", null) != e.get("body", 1):
		note.append("%s: '%s' is hard to look at from %s" % [st.scene, key(e), q.snapped(Vector3.ONE * 0.01)])
		if opt.has("trace"): print("trace ", note[-1], " he stands at ", p.global_position, " looks at ", p.target.get("name", {}), " off by ", bend_left(c))
		if e.has("id"): used_ids[e.id] = scene_t
		return
	await rest(0.45)
	tap()
	if e.has("id"):
		used_ids[e.id] = scene_t
		await rest(0.5)
		return
	gone[k] = true
	t = 0.0
	while not main.looked.is_empty() and t < 7.0 and not interrupted():
		await step()
		t += DT
		gaze(c + Vector3(sin(clock * 0.8), sin(clock * 1.1), 0) * 0.03, 0.5)

var _page := -1
var _page_t := 0.0
func idle_eyes() -> void:                                      # nothing to do: he looks about a little
	if p.still or p._pull and p._pull.is_running() or st.scene in ["film", "end", "c1_end"]: return
	if st.scene == "class" and p.seat != Vector3.INF and not st.busy:      # a little in the book, and then rather long at the girl beside him
		var r = main.room
		if r.page != _page:
			_page = r.page
			_page_t = clock
		if r.page > 0 and clock - _page_t < 4.0: gaze(r.BOOK, 0.8)
		elif r.page > 0: gaze(r.people.hanh.parts.head.global_position + Vector3.UP * 0.10, 0.8)
		else: gaze(r.people.van.global_position + Vector3.UP * 1.4, 0.7)
		return
	if st.scene == "bus" and p.seat != Vector3.INF and not st.speaking:
		var k := sin(clock * 0.33)
		bend(p.yaw_mid + (1.15 * signf(k) if absf(k) > 0.45 else 0.0), 0.0 + 0.05 * sin(clock * 0.5), 0.45)

# ---------- one thing after another ----------
var _lids_at := 0.0
func play() -> void:
	var s: String = st.step
	if main.hud.choosing:
		let_go()
		await rest(1.6)
		if main.hud.choosing and main.hud.box.get_child_count() > 1:
			for i in main.hud.box.get_child_count():
				main.hud.move_pick(1)
				await rest(0.55)
			pick_n += 1
			var n_: int = main.hud.box.get_child_count()
			for i in posmod(st.answer_at - main.hud._pick, n_) if st.answer_at >= 0 else pick_n % n_: main.hud.move_pick(1)
			await rest(0.6)
		if main.hud.choosing: tap()
		return
	if tempted():
		await give_in()
		return
	if st.filming or st.hunt.dying:
		let_go()
		await step()
		return
	if st.lids.on and s not in ["shut", "open"] and not p.still:      # a tip asks him to shut his eyes: he does, looks about, and opens them again
		if not st.lids.shut and main.hud.asks("h_eyes") and clock - _lids_at > 1.5 or st.lids.shut and clock - _lids_at > 5.0:
			_lids_at = clock
			await eyes()
			return
	match s:
		"close":
			let_go()
			for i in 110:
				await step()
				if st.held: st.turn_item(Vector2(sin(i * 0.057) * 3.2, cos(i * 0.057) * 0.7))
			tap()
			await rest(0.5)
			return
		"hold":
			press("use", true)
			await step()
			return
		"answer":
			if st.aim_at != Vector3.INF or st.may.is_valid():     # he turns to what is meant and waits for the moment
				for i in 240:
					if st.step != "answer" or (st.may.is_valid() and st.may.call()): break
					if st.aim_at != Vector3.INF: p.rotation.y = lerp_angle(p.rotation.y, atan2(p.global_position.x - st.aim_at.x, p.global_position.z - st.aim_at.z), 0.05)
					await step()
			else: await rest(1.3 if st.scene == "c4_throat" else 2.6)
			if st.step == "answer": tap()
			await rest(0.12)
			return
		"shut", "open":                                            # he is asked to shut his eyes, or to open them
			let_go()
			await rest(1.2)
			if st.step == s: await eyes()
			await rest(0.5)
			return
		"rail":
			await step()
			press("fwd", heed() == "")
			return
		"rise":
			await rest(1.3)
			press("fwd", true)
			await rest(0.2)
			let_go()
			return
		"work":
			await step()
			if st.job.on:
				var g: Array = st.job.guide()
				press("use", g[1])
				hand_job(g[0], g[1])
			return
		"write":
			await step()
			var pad = st.pad
			if pad and pad.on and pad.strict:
				_grip = pad._draw_on or pad.hand.distance_to(pad.spot(pad.now, 0)) <= 1.0
				press("use", _grip)
				if _grip: hand_pad(pad, (pad.spot(pad.now, pad._way + 5.0) - pad.hand) / 0.22 * 0.4)
			elif pad and pad.on:
				var ahead: Vector2 = pad.spot(pad.now, pad._way + 5.0) - pad.spot(pad.now, pad._way)
				var off: Vector2 = pad.spot(pad.now, pad._way) - pad.hand
				hand_pad(pad, off * 0.9 if off.length() > 3.0 else ahead.normalized() * 6.0)
			return
		"wipe":
			await step()
			var rag = st.pad
			if rag and rag.on: hand_pad(rag, (rag.dirty() + Vector2(sin(clock * 20.0) * 22.0, 0) - rag.hand).limit_length(20.0))
			return
		"search":                                                  # an empty kitchen: he looks slowly all round
			await step()
			let_go()
			bend(p.rotation.y + 0.9, -0.05 + 0.08 * sin(clock * 0.9), 0.42)
			return
		"mirror":
			await step()
			if scene_t - last_use.get("m", 0.0) > 900.0: pass
			gaze(main.room.mirror.global_position, 0.6)
			return
		"thread", "down":
			await step()
			if p.frozen or st.route.is_empty() or heed() != "":
				let_go()
				return
			if s == "thread" and st._on.has("guestbook") and st.route.size() < 2 : pass
			var to: Vector3 = st.route[0]
			var way := Vector2(to.x - p.global_position.x, to.z - p.global_position.z)
			if way.length() < 0.45:
				st.route.pop_front()
				return
			var yaw := atan2(-way.x, -way.y) if not st.backward else atan2(way.x, way.y)
			bend(yaw, -0.16 + 0.05 * sin(clock * 0.7))
			press("fwd", not st.backward and absf(wrapf(yaw - p.rotation.y, -PI, PI)) < 0.6)
			press("back", st.backward and absf(wrapf(yaw - p.rotation.y, -PI, PI)) < 0.6)
			press("run", st.fleeing)
			return
		"walk": if st.scene == "dream":
			await _lane()
			return
	press("use", false)
	if st.hunt.on and heed() == "stand":
		let_go()
		await step()
		return
	if st.scene == "c4_name" and not main.playing:
		await rest(4.0)
		over = true
		return
	if p.frozen or st.scene in ["film", "end", "c1_end"] or (st.busy and not (st.scene == "night" and not p.still)):
		let_go()
		await step()
		if st.scene in ["end", "c1_end"] and not main.playing:
			await rest(4.0)
			over = true
		return
	if st.scene == "night" and st.busy:                         # the thing in the glass does what he does, a second late
		await step()
		press("left", fmod(clock, 2.4) < 0.8)
		press("right", fmod(clock, 2.4) > 1.2 and fmod(clock, 2.4) < 2.0)
		return
	if st.speaking:                                             # somebody talks: he stands and listens
		let_go()
		await step()
		idle_eyes()
		return
	if st.scene == "wake" and not main.hud.open_tasks().is_empty() and not _known.has("page"):
		_known["page"] = true
		press("notes", true)
		await rest(4.0)
		press("notes", false)
		return
	if st.scene == "school" and not _known.has("phone") and st.phone_free() and scene_t > 5.0:
		_known["phone"] = true
		main.phone.toggle()
		await rest(1.6)
		for k in [[Vector2i.ZERO, true], [Vector2i(0, 1), false], [Vector2i.ZERO, true]]:
			main.phone.key(k[0], k[1])
			await rest(1.9)
		main.phone.put_away()
		await rest(0.7)
		return
	if p.seat != Vector3.INF:
		for e in main.room.things: if e.has("id") and allowed(e):
			if p.can_rise and p.cam.global_position.distance_to(e.center) > 2.0:
				press("fwd", true)
				await rest(0.2)
				let_go()
				return
			if p.cam.global_position.distance_to(e.center) > 2.4: continue          # out of reach from a stool: later
			await study(e, Vector3.INF)
			return
		await step()
		idle_eyes()
		return
	if not p.is_physics_processing():                           # he hangs on something: only his eyes move
		for e in main.room.things: if e.has("id") and st.wants(e.id) and allowed(e):
			idle = 0.0
			await study(e, Vector3.INF)
			return
	var todo := choose()
	if not todo.is_empty():
		idle = 0.0
		await study(todo.e, todo.q)
		return
	if s in ["reach", "home"]:
		await go(st.goal if s == "reach" else Vector3(0, 0.05, 1.0), 0.3)
		if st.step == s: await rest(0.4)
		return
	await rest(0.25)
	idle += 0.25
	if idle > 60.0:
		ok(false, "stuck in %s, step '%s', wants %s" % [st.scene, st.step, st._on.keys()])
		over = true

## The lane of the dream: he walks, looks at people, turns round when he hears too much behind him.
func _lane() -> void:
	await step()
	if p.frozen:
		let_go()
		return
	var far: float = main.room.far()
	var glance := 0.0
	for q in [152.0, 188.0]:
		if far > q and not _known.has(q):
			_known[q] = clock
		if _known.has(q) and clock - _known[q] < 2.6: glance = PI * (1.0 if q < 160.0 else -1.0)
	press("fwd", glance == 0.0 and absf(wrapf(p.rotation.y, -PI, PI)) < 0.7)
	press("run", far > 72.0 and far < 226.0 and glance == 0.0 and fmod(clock, 14.0) < 10.0)
	bend(glance + 0.20 * sin(clock * 0.42) + clampf(p.global_position.x * 0.35, -0.3, 0.3), -0.05 + 0.05 * sin(clock * 0.3), 1.0 if glance == 0.0 else 1.6)
