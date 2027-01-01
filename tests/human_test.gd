extends "res://../tests/walkthrough.gd"
## The same first-time player, but he has nothing except a keyboard and a mouse button: every step, turn of the head, stroke and press is a real input event
## that goes the whole way through the game. He is never lifted, nothing is called for him. The arrow keys are his eyes (Settings).
##   -- from=wake to=wake lang=vi explore=0 --profile=<own> --idle
var down := {}
var clicks := 0
var lifts := 0
func _event(k: Key, on: bool) -> void:
	if down.get(k, false) == on: return
	down[k] = on
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = on
	Input.parse_input_event(e)
func _run() -> void:
	for i in 2: await process_frame
	root.get_node("Save").settings.arrows = true
	_known["phone"] = true                                      # tried on its own, below
	await super()
func step() -> void:
	await super()
	if not _turning: _eyes(Vector2.ZERO)                        # nobody turned his head since the last step
	_turning = false
	if st and st.scene == "school" and scene_t > 5.0 and not _known.has("tried") and st.phone_free() and not _asking:
		_asking = true
		await _phone()
var _asking := false
var _turning := false
func _phone() -> void:
	_known["tried"] = true
	let_go()
	_eyes(Vector2.ZERO)
	for k in [KEY_P, KEY_S, KEY_W]:
		_event(k, true)
		for i in 3: await physics_frame
		_event(k, false)
		for i in 30: await physics_frame
	ok(main.phone.mine, "P takes out the phone")
	await tap()
	for i in 30: await physics_frame
	ok(main.phone._where == "inbox", "and a click opens the messages")
	_event(KEY_ESCAPE, true)
	for i in 3: await physics_frame
	_event(KEY_ESCAPE, false)
	for i in 30: await physics_frame
	ok(not main.phone.mine and not p.frozen and not paused, "Esc puts it away")
	_asking = false

func blink() -> void:                                        ## in turn with Q and with E
	var a: String = ["eyes", "use"][st.lids.count % 2]
	if a == "use" and not p.target.is_empty(): a = "eyes"
	press(a, true)
	for i in 3: await physics_frame
	press(a, false)
func press(a: String, on: bool) -> void: _event(p.KEYS[a][0], on)
## A click of the left button, in the middle of the window.
func tap() -> void:
	clicks += 1
	for on in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = root.get_visible_rect().size * 0.5
		e.global_position = e.position
		e.pressed = on
		Input.parse_input_event(e)
		for i in 2: await physics_frame
## It does not answer from here: a step nearer, a step to the side, still looking at it.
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
func lift(to: Vector3) -> void:
	lifts += 1
	ok(lifts < 6, "%s: at %s he cannot get to %s, he tries again" % [st.scene, p.global_position.snapped(Vector3.ONE * 0.01), to.snapped(Vector3.ONE * 0.01)])
func _eyes(d: Vector2) -> void:
	_turning = true
	_event(KEY_LEFT, d.x < 0)
	_event(KEY_RIGHT, d.x > 0)
	_event(KEY_UP, d.y < 0)
	_event(KEY_DOWN, d.y > 0)
func bend(yaw: float, tilt: float, _quick := 1.0) -> float:
	var e := Vector2(wrapf(yaw - p.rotation.y, -PI, PI), clampf(tilt, -1.35, 1.35) - p.cam.rotation.x)
	_eyes(Vector2(0.0 if absf(e.x) < 0.035 else -signf(e.x), 0.0 if absf(e.y) < 0.035 else -signf(e.y)))
	return e.length()
func hand_job(rel: Vector2, grip: bool) -> void:
	press("use", grip)
	var d := rel
	match st.job.kind:
		"turn": d = Vector2(st.job.way, 0)
		"pull": d = d if int(clock * 60) % 6 < 2 else Vector2.ZERO        # he taps
		"aim": d = Vector2(rel.x if absf(st.job._hand.x) > 0.05 else 0.0, rel.y if absf(st.job._hand.y) > 0.05 else 0.0)
	_eyes(d)
func hand_pad(_pad, rel: Vector2) -> void:
	press("use", true)
	var d := rel.normalized()
	_eyes(Vector2(d.x if absf(d.x) > 0.38 else 0.0, d.y if absf(d.y) > 0.38 else 0.0))
