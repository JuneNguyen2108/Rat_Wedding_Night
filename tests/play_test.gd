extends SceneTree
## A player who never sleeps: goes through the whole prologue, finds a place to stand for every thing, uses it, answers, writes, walks.
## -- from=<scene> to=<scene> lang=vi|en pick=0|1|2 [shots=<folder>] [lazy=1] [gait=walk|run|back] [beat=<frames between pictures>]
## lazy: a player who does nothing until the game tells him what it wants. gait: how he goes down the lane of the dream.
var main
var st
var p
var opt := {"from": "dream", "to": "end", "lang": "vi", "pick": "0", "shots": ""}
var bad := 0
var seen := {}
var flood := {}
var flood_place: Node
var last_use := {}
var clock := 0.0
var scene_t := 0.0
var idle := 0.0
var pics := 0
var order: Array
var hold_line := 0.0
var said := {}
var never := []
var over := false
var _looks := 0
var _pad_t := 0
var _grip := true
var _wiped := 0
var _look_t := 0.0

func ok(c: bool, m: String) -> void:
	if not c: bad += 1
	print(("PASS  " if c else "FAIL  ") + m)
func _initialize() -> void: _run.call_deferred()
## In the browser: what was going on when the picture stood still for more than a quarter of a second.
var _was := 0
func _process(_dt: float) -> bool:
	var now := Time.get_ticks_msec()
	if OS.has_feature("web") and _was > 0 and now - _was > 250 and st: print("LONG %d ms in %s, step '%s', shut %s, line %s, last heard '%s'" % [now - _was, st.scene, st.step, st.hunt.quiet, st._line, main.hud.note.text.left(40)])
	_was = now
	return false
func _run() -> void:
	for a in OS.get_cmdline_user_args(): if "=" in a and not a.begins_with("--"): opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	st = main.story
	p = main.player
	root.get_node("Lang").set_code(opt.lang)
	root.get_node("Save").story.film_seen = opt.shots == "" and opt.get("film", "") == ""
	load("res://scripts/film.gd").follow = false
	order = main.story.order()
	_on_cam = p.cam.get_child_count()
	st.entered.connect(_entered)
	main.play(opt.from)
	while not over: await _frame()
	var lines: Dictionary = root.get_node("Lang").lines
	print("lines heard: %d" % said.size())
	if opt.has("lazy"): ok(true, "longest wait for a hint %.0f s" % _slow)
	print("RESULT play %s %s %s-%s: %d failed" % [opt.lang, opt.pick, opt.from, opt.to, bad])
	quit(bad)

## What the last scene did must be gone before the next one begins.
func _clean(s: String) -> void:
	var left: Array = root.get_node("Snd").going()
	ok(left.is_empty(), "%s: no sound left over from before %s" % [s, left if not left.is_empty() else ""])
	var odd := []
	for k in ["drops", "warmth", "beat", "lids", "ink"]: if absf(float(main.screen.get_shader_parameter(k) if main.screen.get_shader_parameter(k) != null else 0.0)) > 0.001: odd.append(k)
	var mood = root.get_node("Mood")
	if mood.trip != 0.0: odd.append("trip")
	if main.step_lag != 0.0: odd.append("step_lag")
	if p.roll != 0.0 or p.drift != 0.0: odd.append("roll")
	if p.speed_scale != 1.0: odd.append("speed")
	if absf(p.cam.fov - 62.0) > 0.01: odd.append("zoom")
	if p.still or p.seat != Vector3.INF: odd.append("held")
	if main.hud.tip.text != "" or main.hud.caption.text != "" or main.hud.note.text != "": odd.append("words")
	if main.phone.visible: odd.append("phone")
	if p.cam.get_child_count() > _on_cam: odd.append("things on the camera %d > %d" % [p.cam.get_child_count(), _on_cam])
	ok(odd.is_empty(), "%s: starts from nothing %s" % [s, odd if not odd.is_empty() else ""])
var _on_cam := 0
var _sheets := 0                  ## how often he has held up his hands
var _held_up := false
var _wait := 0.0
var _slow := 0.0
var _rang := false
## Lazy player: true while he still waits to be told.
func _lazy(dt: float) -> bool:
	if not opt.has("lazy") or not main.playing or st.speaking or main.hud.choosing or st.scene in ["film", "end", "c1_end"]: return false
	var key := "%s/%s/%s" % [st.scene, st.step, st._on.keys()]
	if key != _key:
		_key = key
		_wait = 0.0
		_told = false
	if _told: return false
	_wait += dt
	idle = 0.0
	if main.hud.tip.text != "" or main.hud.prompt.text != "":
		_told = _wait > 0.5
		if _told and not st.busy: _slow = maxf(_slow, _wait)
		return not _told
	if st.busy or p.frozen: _wait = minf(_wait, 14.0)
	if _wait > 30.0:
		ok(false, "%s: 30 s and nothing tells him what to do, step '%s', wants %s" % [st.scene, st.step, st._on.keys()])
		_told = true
		return false
	return true
var _key := ""
var _told := false
func _entered(s: String) -> void:
	_clean(s)
	if scene_t > 0.0: ok(true, "%s played in %.0f s" % [st.scene if false else _prev, scene_t])
	if _prev == "dream":
		var mute := range(10, 27).map(func(i): return "P1_%d" % i).filter(func(i): return not said.has(i))
		ok(mute.is_empty(), "five villagers, his hands and Mum: every line of the dream is spoken %s" % [mute if not mute.is_empty() else ""])
		ok(not said.has("P1_09"), "nobody greets him twice")
		ok(_sheets == 2, "he looks at his hands twice, no more (%d)" % _sheets)
	if _prev != "" and _prev not in ["end"]: ok(_mutest < 7.0, "%s: longest time without music %.1f s (until second %.0f)" % [_prev, _mutest, _mute_at])
	_mute = 0.0
	_mutest = 0.0
	_prev = s
	if _prev == "letter" and order.find(opt.from) <= order.find("class"): print("      what she thinks of it: %s" % [said.keys().filter(func(k): return k >= "P5_13" and k <= "P5_26")])
	if _prev == "letter" and opt.pick == "2" and order.find(opt.from) <= order.find("class"): ok(_wiped == 1 and said.has("P5_21"), "the scribble was sent back and rubbed out")
	scene_t = 0.0
	idle = 0.0
	last_use.clear()
	if order.find(s) > order.find(opt.to): over = true
var _prev := ""
var _mute := 0.0
var _mutest := 0.0
var _mute_at := 0.0

func _shot(k: String) -> void:
	if opt.shots == "": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/play_%03d_%s_%s.png" % [opt.shots, pics, st.scene, k])
	pics += 1

func press(a: String, on: bool) -> void:
	if on and not Input.is_action_pressed(a): Input.action_press(a)
	elif not on and Input.is_action_pressed(a): Input.action_release(a)

func _frame() -> void:
	await physics_frame
	var dt := 1.0 / 60.0
	clock += dt
	scene_t += dt
	idle += dt
	if opt.has("blink") and int(clock * 60) % 180 == 0 and main.story.lids.on: main.story.lids.put(not main.story.lids.shut)      # only to see what shut eyes see
	if opt.has("beat") and int(clock * 60) % int(opt.beat) == 0: await _shot("beat")      # a picture every so many frames, whatever happens
	# no scene may go without music for longer than a scare needs (June, 2027-01-02)
	_mute = 0.0 if root.get_node("Snd").scoring() else _mute + dt
	if _mute > _mutest:
		_mutest = _mute
		_mute_at = scene_t
	var up: bool = p.cam.get_children().any(func(c): return c is Hands)
	if up and not _held_up: _sheets += 1
	_held_up = up
	if opt.has("trace") and st.pad: print("pad ", st.pad.now, " ", st.pad._way, " ", st.pad.hand, " ", st.pad.spot(st.pad.now, st.pad._way), " len ", st.pad._len(st.pad.now))
	if opt.has("trace") and int(clock * 60) % 120 == 0: print("trace %.0f %s step=%s busy=%s said=%d hot=%s frozen=%s" % [clock, st.scene, st.step, st.busy, said.size(), st._on.keys(), p.frozen])
	if idle > (25.0 if st.step in ["thread", "down"] and not p.frozen and not opt.has("lazy") else 75.0):
		ok(false, "stuck in %s, waiting for '%s', hot: %s, open tasks %s, busy %s, at %s going to %s" % [st.scene, st.step, st._on.keys(), main.hud.open_tasks(), st.busy, p.global_position.snapped(Vector3.ONE * 0.01), st.route.slice(0, 1)])
		over = true
		return
	if st.scene == "wake" and not _rang and main.phone.lcd.mode == "ring":
		_rang = true
		ok(scene_t < 17.0, "the phone rings after %.1f s" % scene_t)
		if opt.has("lazy"): ok(scene_t > 9.0, "and not before he has his breath back")
		ok("breath_low" not in root.get_node("Snd").going(), "his breathing is over when it rings")
	if _lazy(dt):
		press("use", false)
		press("fwd", false)
		return
	press("use", st.step == "hold" or st.job.on and st.job.guide()[1] or st.pad != null and st.pad.strict and _grip)      # he really holds the button, the game looks at it too
	press("fwd", false)
	press("back", false)
	press("run", false)
	if st.filming:
		idle = 0
		if opt.shots != "" and int(scene_t * 60) % 40 == 0: await _shot("film")
		if opt.shots == "" or not st.speaking and int(scene_t * 60) % 150 == 0: st.skip()
		return
	if st.hunt.dying: idle = 0
	if st.hunt.on and st.hunt.deaths > 3 and not last_use.has("dead"):
		last_use["dead"] = 1.0
		ok(false, "%s: he keeps being caught at %s" % [st.scene, p.global_position.snapped(Vector3.ONE * 0.01)])
	if st.lids.on and st.step in ["shut", "open"]: _lid_t = 0.0
	elif st.lids.on:              # a tip asks him to shut his eyes: he does, looks, and opens them again
		_lid_t += dt
		if not st.lids.shut and main.hud.asks("h_eyes") and _lid_t > 1.0 or st.lids.shut and _lid_t > float(opt.get("lids", 5.0)):
			_lid_t = 0.0
			eyes()
	if st.hunt.on and st.step not in ["rail", "thread"] and heed() != "": return
	if main.hud.choosing:
		idle = 0
		hold_line += dt
		if hold_line > (1.2 if opt.shots != "" else 0.1):
			if opt.shots != "": await _shot("choice")
			hold_line = 0
			main.hud.take(st.answer_at if st.answer_at >= 0 else mini(int(opt.pick), main.hud.box.get_child_count() - 1))
		return
	if st.scene == "bus" and st.speaking and st._line == "P8_10" and opt.shots != "" and not last_use.has("guest_seen"):      # the mirror must show the pale face, not the road
		last_use["guest_seen"] = 1.0
		var im: Image = main.room.mirror._view.get_texture().get_image()
		im.resize(46, 12, Image.INTERPOLATE_BILINEAR)
		var c := Color(0, 0, 0)
		for x in range(20, 25): for y in range(6, 11): c += im.get_pixel(x, y) / 25.0
		ok(c.r > c.b * 1.35 and c.r > 0.35, "the guest's face is in the mirror (%.2f %.2f %.2f)" % [c.r, c.g, c.b])
	if st.scene == "bus" and st.speaking and st._line == "P8_10" and opt.shots != "" and int(scene_t * 60) % 20 == 0: await _shot("guest")
	if st.speaking:
		idle = 0
		if not said.has(st._line):
			said[st._line] = true
			hold_line = 0
			if main.hud.caption.text == "": ok(false, "empty caption " + st._line)
		hold_line += dt
		if hold_line > (1.1 if opt.shots != "" else 0.16):
			await _shot(st._line)
			hold_line = 0
			st.skip()
		return
	match st.step:
		"close":
			hold_line += dt
			if hold_line > (1.0 if opt.shots != "" else 0.1):
				await _shot("item")
				hold_line = 0
				st.close_item()
			return
		"hold": return
		"shut", "open":                            # he is asked to shut his eyes, or to open them
			hold_line += dt
			if hold_line > (1.0 if opt.shots != "" else 0.2):
				hold_line = 0
				if opt.shots != "": await _shot("eyes_" + st.step)
				eyes()
			return
		"work":
			var g: Array = st.job.guide()
			st.job.move(g[0], g[1])
			if opt.shots != "" and int(scene_t * 60) % 40 == 0: await _shot("work")
			return
		"answer":                                  # E works anywhere: he turns to what the story means and waits for the moment
			if st.aim_at != Vector3.INF: p.rotation.y = lerp_angle(p.rotation.y, atan2(p.global_position.x - st.aim_at.x, p.global_position.z - st.aim_at.z), 0.12)
			if opt.shots != "" and int(scene_t * 60) % 60 == 0: await _shot("press")
			if st.may.is_valid() and not st.may.call(): return
			return main.use()
		"rail":
			idle = minf(idle, 20.0)
			if opt.shots != "" and int(scene_t * 60) % 90 == 0: await _shot("rail")
			press("fwd", heed() == "")
			return
		"rise": return press("fwd", true)
		"write":
			var pad = st.pad
			if pad and pad.on and pad.strict:                    # the blackboard: with pick=2 he scribbles the first character until she gives in once or twice
				if pad.way() != last_use.get("way", -1.0): idle = 0
				last_use["way"] = pad.way()
				_pad_t += 1
				_grip = true
				if opt.pick == "2" and pad.now < 7 and _wiped < 1:
					_grip = _pad_t % 50 != 0
					pad.move(Vector2(sin(_pad_t * 0.31) * 70.0, cos(_pad_t * 0.23) * 60.0), _grip)
				elif not pad._draw_on and pad.hand.distance_to(pad.spot(pad.now, 0)) > 1.0: _grip = false
				else: pad.move((pad.spot(pad.now, pad._way + 5.0) - pad.hand) / 0.22 * 0.4, true, opt.pick == "1")
				if opt.shots != "" and _pad_t % 150 == 0: await _shot("write")
			elif pad and pad.on:
				if pad.now != int(last_use.get("stroke", -1)): idle = 0
				last_use["stroke"] = pad.now
				var ahead: Vector2 = pad.spot(pad.now, pad._way + 7.0) - pad.spot(pad.now, pad._way)
				var off: Vector2 = pad.spot(pad.now, pad._way) - pad.hand
				pad.move(off / 0.22 if off.length() > 3.0 else ahead.normalized() * 14.0, true)
				if opt.shots != "" and int(scene_t * 60) % 150 == 0: await _shot("write")
			return
		"wipe":
			var rag = st.pad
			if rag and rag.on:
				idle = 0
				_wiped = 1
				_pad_t += 1
				rag.move((rag.dirty() + Vector2(sin(_pad_t * 0.35) * 22.0, 0) - rag.hand).limit_length(20.0), true, false)
				if opt.shots != "" and _pad_t % 25 == 0: await _shot("wipe")
			return
		"mirror":
			if scene_t - last_use.get("m", -9.0) > 1.0:
				last_use["m"] = scene_t
				p.look_to(main.room.mirror.global_position, 0.3)
			return
		"reach":
			hold_line += dt
			if hold_line > 0.4:
				hold_line = 0
				if not OS.has_feature("web") and not _can_walk(st.goal): ok(false, "no way on foot to %s in %s" % [st.goal, st.scene])
				p.put(st.goal + Vector3.UP * 0.05, p.rotation.y)
			return
		"search":                                  # he turns on the spot
			p.rotation.y += 0.03 if not opt.has("lazy") else 0.0
			return
		"thread", "down":
			if opt.shots != "" and int(scene_t * 60) % 100 == 0: await _shot("walk")
			if heed() != "": return
			if p.frozen or st.route.is_empty(): pass
			else:
				var to: Vector3 = st.route[0]
				var way := Vector2(to.x - p.global_position.x, to.z - p.global_position.z)
				if way.length() < 0.35:
					st.route.pop_front()
					idle = 0
					return
				p.rotation.y = atan2(-way.x, -way.y) if not st.backward else atan2(way.x, way.y)
				p.cam.rotation.x = lerpf(p.cam.rotation.x, -0.12, 0.1)
				press("back" if st.backward else "fwd", true)
				press("run", st.fleeing)
				return
		"home":
			p.put(Vector3(0, 0.05, 1.0), 0.0)
			return
	if st.scene == "dream" and st.step == "walk":
		if p.frozen:
			if int(scene_t * 60) % 40 == 0: await _shot("hands")
			return
		press("fwd", true)
		var far: float = main.room.far()
		press("run", opt.get("gait", "run") != "walk" and far > 62.0)
		if int(scene_t * 60) % 150 == 0: await _shot("lane%03d" % far)
		var back := false
		if opt.get("gait", "") == "back" or opt.shots != "": for q in [152.0, 170.0, 188.0, 204.0]: if far > q and _looks < [152.0, 170.0, 188.0, 204.0].find(q) + 1: back = true
		if back:
			press("fwd", false)
			_look_t += dt
			p.rotation.y = lerp_angle(p.rotation.y, PI, 0.15)
			if _look_t > 0.6 and _look_t < 0.62: await _shot("back%d" % _looks)
			if _look_t > 0.9:
				ok(main.room.march.visible, "look %d back: they stand there" % (_looks + 1))
				_look_t = 0.0
				_looks += 1
				p.rotation.y = 0.0
		else: p.rotation.y = lerp_angle(p.rotation.y, 0.0, 0.3)
		p.global_position.x = move_toward(p.global_position.x, 0.0, dt)
		idle = 0
		return
	if st.scene == "night" and opt.shots != "" and st.busy and int(scene_t * 60) % 40 == 0: await _shot("b")
	if st.scene == "dream" and opt.shots != "" and st.busy and int(scene_t * 60) % 12 == 0: await _shot("scare")
	if st.scene == "bus" and opt.shots != "" and (main.room.guest.visible or said.has("P8_05")) and int(scene_t * 60) % 36 == 0: await _shot("scare")
	if st.scene in ["film", "end", "c1_end"]:
		idle = minf(idle, 1)
		if opt.shots != "" and int(scene_t * 60) % 180 == 0: await _shot("t%d" % scene_t)
		press("skip", opt.shots == "" and st.scene == "film" and opt.get("film", "") == "")
		if st.scene in ["end", "c1_end"] and not main.playing: over = true
		return
	if st.scene == "c4_name" and not main.playing:
		# the last scene: no other one follows that would say how it went
		ok(said.has("M8_17") and st._line == "M8_24", "c4_name played to its last line in %.0f s (%s)" % [scene_t, st._line])
		ok(_mutest < 7.0, "c4_name: longest time without music %.1f s (until second %.0f)" % [_mutest, _mute_at])
		over = true
		return
	if main.room == null or st.busy or main.phone.mine or p.frozen and p.seat == Vector3.INF: return
	if int(scene_t * 60) % 20 != 0: return
	# choose the thing used longest ago
	var best := {}
	for e in main.room.things:
		if not e.has("id") or not st._on.has(e.id) or e.has("trap"): continue           # a trap is a wrong answer
		if best.is_empty() or last_use.get(e.id, -1.0) < last_use.get(best.id, -1.0): best = e
	if best.is_empty(): return
	last_use[best.id] = scene_t
	await _use(best)

## What the rule asks of him now.
func heed() -> String: return st.hunt.advice()
var _lid_t := 0.0
func eyes() -> void: st.lids.press()
func _use(e: Dictionary) -> void:
	var c: Vector3 = e.center
	if p.seat != Vector3.INF and p.can_rise and p.cam.global_position.distance_to(c) > 2.0:
		press("fwd", true)
		for i in 6: await physics_frame
		press("fwd", false)
	if p.seat == Vector3.INF:
		var q: Vector3 = _spot(e)
		if q == Vector3.INF:
			if not never.has(e.id):
				never.append(e.id)
				ok(false, "%s: cannot reach '%s' at %s" % [st.scene, e.id, c])
				p.target = e               # go on, so the rest is tested too
				st.used(e.id)
			return
		p.put(q, atan2(q.x - c.x, q.z - c.z))
	await physics_frame
	var eye: Vector3 = p.cam.global_position
	p.rotation.y = atan2(eye.x - c.x, eye.z - c.z)
	p.cam.rotation.x = atan2(c.y - p.cam.global_position.y, Vector2(eye.x - c.x, eye.z - c.z).length())
	for i in (12 if opt.shots == "" else 40): await physics_frame
	if not seen.has(st.scene + e.id):
		seen[st.scene + e.id] = true
		await _shot("use_" + e.id)
	if p.target.get("id", "") == e.id:
		idle = 0
		main.use()
	elif p.seat != Vector3.INF and not never.has(e.id) and st.wants(e.id):      # else the story went on by itself meanwhile
		never.append(e.id)
		ok(false, "%s: from the seat '%s' is not in reach (%.1f m)" % [st.scene, e.id, eye.distance_to(c)])
		st.used(e.id)

func _ground(x: float, y: float, z: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, y + 0.7, z), Vector3(x, y - 0.75, z), 1)
	var h: Dictionary = p.get_world_3d().direct_space_state.intersect_ray(q)
	return h.position.y if not h.is_empty() else -99.0
var cap := CapsuleShape3D.new()
func _free(v: Vector3, tall := 1.6) -> bool:
	cap.radius = 0.19
	cap.height = tall
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.collision_mask = 1
	q.exclude = [p.get_rid()]
	q.transform.origin = v + Vector3.UP * (tall * 0.5 + 0.10)
	return p.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

## Every spot on foot from where he stands now, in 20 cm steps.
func _walkable() -> Dictionary:
	if flood_place == main.room and flood.size() > 40 and flood.get("n") == main.room.get_child_count() / 400 and flood.get("w") == main.room.get_meta("ways", 0): return flood
	flood_place = main.room
	flood = {"n": main.room.get_child_count() / 400, "w": main.room.get_meta("ways", 0)}         # a door that opened or shut is another map
	var s: Vector3 = p.global_position
	var todo: Array = [Vector3(snappedf(s.x, 0.2), s.y, snappedf(s.z, 0.2))]
	while not todo.is_empty() and flood.size() < (60000 if main.room.has_method("allowed") else 26000):
		var v: Vector3 = todo.pop_back()
		var k := Vector3i(roundi(v.x * 5), roundi(v.y / 1.2), roundi(v.z * 5))
		if flood.has(k): continue
		flood[k] = v
		for d in [Vector2(0.2, 0), Vector2(-0.2, 0), Vector2(0, 0.2), Vector2(0, -0.2)]:
			var y: float = _ground(v.x + d.x, v.y, v.z + d.y)
			if y < -50 or absf(y - v.y) > 0.32: continue
			var w := Vector3(v.x + d.x, y, v.z + d.y)
			if main.room.has_method("allowed") and not main.room.allowed(w): continue
			if not flood.has(Vector3i(roundi(w.x * 5), roundi(w.y / 1.2), roundi(w.z * 5))) and _free(w + Vector3.UP * 0.12, 1.5): todo.append(w)
	return flood
func _can_walk(g: Vector3) -> bool:
	flood_place = null
	for v in _walkable().values(): if v is Vector3 and v.distance_to(g) < 0.9: return true
	return false

func _spot(e: Dictionary) -> Vector3:
	if e.has("stand"): return e.stand
	var c: Vector3 = e.center
	var best := Vector3.INF
	var score := 99.0
	var space: PhysicsDirectSpaceState3D = p.get_world_3d().direct_space_state
	for v in _walkable().values():
		if not v is Vector3: continue
		var eye: Vector3 = v + Vector3.UP * 1.6
		var d: float = eye.distance_to(c)
		if d > 2.6 or not _free(v): continue
		var hit: Dictionary = p.pick(space, eye, (c - eye).normalized())
		if hit.is_empty() or hit.get("id", "") != e.id: continue
		var r := PhysicsRayQueryParameters3D.create(eye, eye + (c - eye) * 0.75, 1, [p.get_rid()])
		var w: Dictionary = space.intersect_ray(r)
		var s: float = absf(d - 1.4) + (3.0 if not w.is_empty() else 0.0)
		if s < score:
			score = s
			best = v
	return best + Vector3.UP * 0.02 if best != Vector3.INF else best
