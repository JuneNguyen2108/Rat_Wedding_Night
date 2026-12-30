extends SceneTree
## The blackboard: people of every sort write on it, thirty times each. Careful ones must pass at once, careless ones must not.
## -- shots=<folder>: also pictures of how it looks (needs a window)
var bad := 0
var pics := ""
var rng := RandomNumberGenerator.new()
func ok(c: bool, m: String) -> void:
	print(("PASS  " if c else "FAIL  ") + m)
	if not c: bad += 1
func _initialize() -> void: _run.call_deferred()

## wobble: how far the hand strays (in chalk widths of the board, 256 across); cut: how lazily corners are taken; short: how much of a stroke is left out
func person(pad, c: int, wobble: float, cut: float, short := 0.0, late := 0.0) -> void:
	pad.write(c)
	var guard := 0
	while pad.on and guard < 40000:
		var k: int = pad.now
		for i in 25: pad._process(1.0 / 60.0)
		pad.lift(false)
		var l: float = pad._len(k)
		var o := Vector2.ZERO
		var d := late
		var at: Vector2 = pad.spot(k, 0)
		while pad.on and pad.now == k and d < l * (1.0 - short) and guard < 40000:
			guard += 1
			d += rng.randf_range(1.0, 2.4)
			o = o * 0.9 + Vector2(rng.randfn(), rng.randfn()) * wobble * 0.44
			var to: Vector2 = pad.spot(k, d).lerp(pad.spot(k, d + 9.0), cut) + o
			at = pad.hand
			pad.move((to - at) / 0.22, true)
		pad.lift(false)
func scribble(pad, c: int) -> void:
	pad.write(c)
	var guard := 0
	while pad.on and guard < 40000:
		guard += 1
		pad._process(1.0 / 60.0)
		pad.move(Vector2(rng.randf_range(-60, 60), rng.randf_range(-60, 60)), guard % 45 != 0)
## One arrow or two at once, a fifth of a second late, E held all the time.
func keyboard(pad, c: int, delay: int, only4 := false) -> void:
	pad.write(c)
	var guard := 0
	var queue: Array = []
	while pad.on and guard < 40000:
		guard += 1
		pad._process(1.0 / 60.0)
		var want: Vector2 = pad.spot(pad.now, pad._way + 7.0) - pad.hand
		var a := Vector2.ZERO
		if only4: a = Vector2(signf(want.x), 0) if absf(want.x) > absf(want.y) else Vector2(0, signf(want.y))
		else: a = Vector2.from_angle(snappedf(want.angle(), PI / 4))
		queue.append(a)
		if queue.size() > delay: pad.move(queue.pop_front() * 170.0 / 60.0, true, true)
		else: pad.lift(true)
func rub(pad, c: int, keys := false) -> float:
	pad.wipe(c)
	var t := 0.0
	while pad.on and t < 60.0:
		t += 1.0 / 60.0
		var to: Vector2 = pad.dirty() + Vector2(sin(t * 14.0) * 22.0, 0) - pad.hand
		pad.move(to.limit_length(170.0 / 60.0 if keys else 22.0), true, keys)
	return t

func many(what: String, f: Callable, n := 30) -> Array:
	var pad = load("res://scripts/stroke_pad.gd").new()
	pad.size = Vector2(256, 176)
	var m: Array = []
	for i in n: for c in 2:
		f.call(pad, c)
		if pad.on: ok(false, what + " hangs")
		m.append(pad.mark(c))
	m.sort()
	print("      %-34s worst %.2f  tenth %.2f  middle %.2f  best %.2f    a stroke: %s" % [what, m[0], m[m.size() / 10], m[m.size() / 2], m[-1], pad.parts[9]])
	pad.free()
	return m

func _run() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("shots="): pics = a.substr(6)
	rng.seed = 7
	var P = load("res://scripts/stroke_pad.gd")
	var a := many("very careful, wobble 1", func(p, c): person(p, c, 1.0, 0.1))
	ok(a[0] > P.NEAT, "a very careful hand is always neat")
	a = many("normal careful, wobble 2.2", func(p, c): person(p, c, 2.2, 0.3))
	ok(a[0] > P.BAD, "a normal careful person passes at the first try")
	a = many("hurried, wobble 3.2, cuts corners", func(p, c): person(p, c, 3.2, 0.6))
	ok(a[a.size() / 10] > P.BAD, "a hurried one nearly always passes")
	a = many("sloppy, wobble 7", func(p, c): person(p, c, 7.0, 0.8))
	ok(a[a.size() / 2] < P.BAD, "a sloppy one is mostly sent back")
	a = many("half strokes", func(p, c): person(p, c, 1.5, 0.2, 0.55))
	ok(a[-1] < P.BAD, "half strokes are not enough")
	a = many("scribble", scribble)
	ok(a[-1] < P.BAD, "a scribble always fails and never hangs")
	a = many("arrow keys, 0.2 s late", func(p, c): keyboard(p, c, 12))
	ok(a[0] > P.BAD, "arrow keys pass at the first try")
	a = many("arrow keys, one at a time, 0.3 s", func(p, c): keyboard(p, c, 18, true))
	ok(a[0] > P.BAD, "even one key at a time and slow")
	var pad = P.new()
	pad.size = Vector2(256, 176)
	for keys in [false, true]:
		person(pad, 0, 2.0, 0.2)
		scribble(pad, 1)
		var t := rub(pad, 1, keys)
		ok(not pad.on and pad.ink.keys().max() == 6 and t < 25.0, "rubbed clean with %s in %.1f s, the other character stays" % ["arrow keys" if keys else "the mouse", t])
	pad.write(1)
	for i in 600: pad.lift(i % 3 == 0)
	ok(pad.on and pad.now == 7, "tapping writes nothing")
	pad.free()
	if pics != "": await _pictures(P)
	print("RESULT pad: %d failed" % bad)
	quit(bad)

func _pictures(P) -> void:
	for q in [["neat", 1.0, 0.1], ["ordinary", 2.6, 0.4], ["sloppy", 6.0, 0.8], ["scribble", 0, 0], ["keys", 0, 0], ["rubbing", 0, 0], ["rubbed", 0, 0]]:
		var bg := ColorRect.new()
		bg.color = Color(0.17, 0.26, 0.22)
		bg.size = Vector2(1024, 704)
		root.add_child(bg)
		var pad = P.new()
		root.add_child(pad)
		pad.size = Vector2(256, 176)
		pad.scale = Vector2(4, 4)
		for c in 2: match q[0]:
			"scribble", "rubbing", "rubbed": scribble(pad, c)
			"keys": keyboard(pad, c, 14)
			_: person(pad, c, q[1], q[2])
		if q[0] == "rubbing":
			pad.wipe(1)
			for i in 34: pad.move((pad.dirty() + Vector2(sin(i * 0.4) * 22, 0) - pad.hand).limit_length(20), true)
		if q[0] == "rubbed":
			rub(pad, 1)
			pad.write(1)
			for i in 3: person_stroke(pad)
			for i in 12: pad.move((pad.spot(pad.now, pad._way + 8) - pad.hand) / 0.22 * 0.4, true)
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().get_region(Rect2i(0, 0, 1024, 704)).save_png("%s/pad_%s.png" % [pics, q[0]])
		pad.free()
		bg.free()
func person_stroke(pad) -> void:
	var k: int = pad.now
	pad.lift(false)
	while pad.now == k: pad.move((pad.spot(k, pad._way + 5.0) - pad.hand) / 0.22 * 0.5, true)
	for i in 40: pad._process(1.0 / 60.0)
