extends "res://../tests/walkthrough.gd"
## The first-time player again, but he has nothing except two fingers on a telephone: stick, swipes, buttons and taps are real touches that go the whole way through the game.
##   -- from=wake to=wake lang=vi explore=0 --touch --idle --profile=<own>      (tools/touch.sh)
var ui: Control
var lifts := 0
var taps := 0
var want := {}                         ## walking keys he would hold down
var thumb := false                     ## finger 0 on the stick
var eye := Vector2.INF                 ## finger 1 on the glass, where it is now
var used_ := false
var _turning := false
func at_(q: Vector2) -> Vector2: return root.get_screen_transform() * q
func touch(i: int, q: Vector2, on: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = at_(q)
	e.pressed = on
	Input.parse_input_event(e)
func slide(i: int, q: Vector2, was: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = at_(q)
	e.relative = at_(q) - at_(was)
	Input.parse_input_event(e)
func _run() -> void:
	root.size = Vector2i(1688, 780)                            # a telephone lying on its side
	_known["phone"] = true
	await super()
func step() -> void:
	await super()
	ui = main.fingers
	if not _turning and eye != Vector2.INF: off()
	_turning = false
	_walk()
	if DisplayServer.get_name() != "headless": _look()
	if st and st.scene == "school" and scene_t > 5.0 and not _known.has("tried") and st.phone_free() and ui.mode == "walk" and not _asking:
		_asking = true
		await _phone()
## With a window: one picture of every kind of screen he meets, in shots/ph.
var _seen := {}
var _soon := -1
func _look() -> void:
	var k: String = "%s_%s" % [ui.mode, st.job.kind if ui.mode == "hand" and st.job else ""] if st else str(ui.mode)
	if _soon > 0: _soon -= 1
	elif _soon == 0:
		_soon = -1
		root.get_texture().get_image().save_png("res://../shots/ph/%s_%s.png" % [st.scene if st else "menu", k])
	elif not _seen.has(k) and st:
		_seen[k] = true
		_soon = 45
var _asking := false
func frames(n: int) -> void: for i in n: await physics_frame
func button(n: String, long := 3) -> bool:
	var b: Dictionary = ui.buttons()
	if not b.has(n): return false
	touch(2, b[n][0], true)
	await frames(long)
	touch(2, b[n][0], false)
	await frames(2)
	return true
func _phone() -> void:
	_known["tried"] = true
	let_go()
	_walk()
	off()
	ok(await button("phone"), "the telephone button is there")
	await frames(40)
	ok(main.phone.mine, "and takes out the phone")
	var h: Vector2 = ui.home()
	var was: int = main.phone.lcd.pick
	touch(0, h, true)
	await frames(2)
	slide(0, h + Vector2(0, 90), h)
	await frames(6)
	touch(0, h + Vector2(0, 90), false)
	await frames(20)
	ok(main.phone.lcd.pick == was + 1, "the stick goes one line down (%d)" % main.phone.lcd.pick)
	await button("use")
	await frames(30)
	ok(main.phone.lcd.mode == "snake", "the hand starts the snake")
	await button("shut")
	await frames(40)
	ok(not main.phone.mine and not p.frozen, "the cross puts it away")
	await button("pause")
	await frames(10)
	ok(paused and main.menu.visible and ui.mode == "", "the pause button stops the game")
	var r: Rect2 = main.menu.list.get_child(0).get_global_rect()
	touch(3, r.get_center(), true)
	await frames(4)
	touch(3, r.get_center(), false)
	await frames(10)
	ok(not paused and not main.menu.visible, "a touch on Continue goes on")
	ok(not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT), "and no button stays down")
	var low0: bool = p._low
	await button("crouch")
	await frames(20)
	ok(p._low and not low0, "he crouches")
	await button("crouch")
	await frames(20)
	ok(not p._low, "and stands up again")
	# a small push walks, a full push that is held runs, half way back walks again
	h = ui.home()
	touch(0, h, true)
	slide(0, h + Vector2(0, -0.5 * ui._r()), h)
	await frames(40)
	ok(not ui.running and Input.is_action_pressed("fwd"), "a small push of the stick walks")
	slide(0, h + Vector2(0, -1.0 * ui._r()), h + Vector2(0, -0.5 * ui._r()))
	await frames(6)
	ok(not ui.running, "the rim alone does not run yet")
	await frames(30)
	ok(ui.running or not p.can_run, "held at the rim he runs")
	slide(0, h + Vector2(0, -0.5 * ui._r()), h + Vector2(0, -1.0 * ui._r()))
	await frames(4)
	ok(not ui.running and not Input.is_action_pressed("run"), "half way back he walks again")
	touch(0, h + Vector2(0, -0.5 * ui._r()), false)
	await frames(4)
	# an arrow beside a setting
	main.pause(true)
	main.menu.show_page("settings")
	await frames(6)
	for b in main.menu.list.get_children(): if b.has_meta("key") and b.get_meta("key") == "music":
		var v0: float = root.get_node("Save").settings.music
		var q: Vector2 = b.get_node("less").get_global_rect().get_center()
		touch(3, q, true)
		await frames(4)
		touch(3, q, false)
		await frames(6)
		ok(absf(v0 - root.get_node("Save").settings.music - 0.1) < 0.02, "the arrow of a setting takes one step (%.2f)" % root.get_node("Save").settings.music)
	main.pause(false)
	await frames(6)
	_asking = false

func press(a: String, on: bool) -> void:
	if a == "use":
		if on == used_ or ui == null: return
		if on and st.step != "hold": return                    # hands on a job have their own finger
		var b: Dictionary = ui.buttons()
		if on and not b.has("use"): return
		used_ = on
		touch(2, b["use"][0] if b.has("use") else Vector2(1200, 400), on)
	elif a == "notes":
		var b: Dictionary = ui.buttons()
		if b.has("notes"): touch(4, b.notes[0], on)
		else: touch(4, Vector2.ZERO, false)
	else: want[a] = on
var _stick := Vector2.ZERO
func _walk() -> void:
	if ui == null: return
	var v := Vector2(int(want.get("right", false)) - int(want.get("left", false)), int(want.get("back", false)) - int(want.get("fwd", false)))
	var h: Vector2 = ui.home()
	var r: float = ui._r()
	if v == Vector2.ZERO or ui.mode != "walk":
		if thumb: touch(0, h + _stick, false)
		thumb = false
		return
	var to := v.normalized() * r * (1.05 if want.get("run", false) else 0.60)
	if not thumb:
		touch(0, h, true)
		thumb = true
		_stick = Vector2.ZERO
	if to != _stick:
		slide(0, h + to, h + _stick)
		_stick = to
func off() -> void:
	if eye != Vector2.INF: touch(1, eye, false)
	eye = Vector2.INF
## Finger 1 goes so far over the glass; at the edge it is lifted and put down again.
func swipe(d: Vector2) -> void:
	var s: Vector2 = root.get_visible_rect().size
	var box := Rect2(s * Vector2(0.45, 0.12), s * Vector2(0.33, 0.72))
	_turning = true
	if eye == Vector2.INF or not box.has_point(eye + d):
		off()
		eye = box.get_center() - (d.normalized() * box.size * 0.35)
		touch(1, eye, true)
		return
	slide(1, eye + d, eye)
	eye += d
func bend(yaw: float, tilt: float, quick := 1.0) -> float:
	var e := Vector2(wrapf(yaw - p.rotation.y, -PI, PI), clampf(tilt, -1.35, 1.35) - p.cam.rotation.x)
	turn = turn.lerp((e * 4.2 * quick).limit_length(2.6 * quick), 0.25)
	if e.length() > 0.012 and ui and ui.mode == "walk": swipe(-turn * DT / (0.0022 * root.get_node("Save").settings.mouse * p.cam.fov / 62.0) / ui._scale())
	return e.length()
func hood() -> void:
	off()
	if not await button("hood"): ok(false, "%s: no button to cover the lamp" % st.scene)
func tap() -> void:
	taps += 1
	off()
	if main.hud.choosing:
		var q: Vector2 = main.hud.box.get_child(main.hud._pick).get_global_rect().get_center()
		touch(2, q, true)
		await frames(3)
		touch(2, q, false)
	elif not await button("use"):
		if not await button("next"):
			var q: Vector2 = root.get_visible_rect().size * Vector2(0.6, 0.5)
			touch(2, q, true)
			await frames(3)
			touch(2, q, false)
	await frames(3)
func hand_job(rel: Vector2, grip: bool) -> void:
	if ui.mode != "hand": return
	if st.job.kind == "aim" and not grip and rel.length() < 0.5: return
	if rel.length() > 0.0: swipe(rel / ui._scale())
	else: _turning = eye != Vector2.INF
func hand_pad(pad, rel: Vector2) -> void:
	if ui.mode != "hand": return
	if pad.strict and not pad.wiping and pad._held: return off()          # a new stroke: the finger leaves the board
	swipe(rel / ui._scale())
func lift(to: Vector3) -> void:
	lifts += 1
	ok(lifts < 8, "%s: at %s he cannot get to %s, he tries again" % [st.scene, p.global_position.snapped(Vector3.ONE * 0.01), to.snapped(Vector3.ONE * 0.01)])
func closer(e: Dictionary) -> void:
	for k in ["fwd", "left", "right", "right", "fwd", "left", "back"]:
		if p.seat != Vector3.INF: return
		press(k, true)
		for i in 9:
			await step()
			if interrupted(): return let_go()
			gaze(e.center)
		press(k, false)
		for i in 50:
			await step()
			if interrupted(): return
			if gaze(e.center) < 0.06 and p.target.get("body", null) == e.get("body", 1): return
