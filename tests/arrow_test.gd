extends SceneTree
## No mouse at hand: real key presses, through the real settings page.   -- --profile=<own> --idle
var bad := 0
var main: Node
var p: Node
var S: Node
func ok(c: bool, m: String) -> void:
	if not c: bad += 1
	print(("PASS  " if c else "FAIL  ") + m)
func key(k: Key, on: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = on
	Input.parse_input_event(e)
func wait(n: int) -> void: for i in n: await physics_frame
func tap(k: Key) -> void:
	key(k, true)
	await wait(2)
	key(k, false)
	await wait(4)
## [turned right, looked up, metres walked] while a key is down
func held(k: Key, n := 40) -> Array:
	var y: float = p.rotation.y
	var x: float = p.cam.rotation.x
	var at: Vector3 = p.position
	key(k, true)
	await wait(n)
	key(k, false)
	await wait(6)
	return [wrapf(y - p.rotation.y, -PI, PI), p.cam.rotation.x - x, Vector2(p.position.x - at.x, p.position.z - at.z).length()]
func _init() -> void: _run.call_deferred()
func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(5)
	S = root.get_node("Save")
	p = main.player
	S.settings.arrows = false
	S.apply()
	main.play("school")
	for i in 1800:
		await physics_frame
		if i > 60 and not p.frozen and not p.still and not main.story.speaking and not main.hud.choosing: break
	var r := await held(KEY_UP)
	ok(r[2] > 0.5 and absf(r[1]) < 0.05, "as delivered the arrows walk (%.2f m)" % r[2])
	await tap(KEY_ESCAPE)
	ok(paused, "Esc stops the game")
	main.menu._go("settings")
	main.menu._step("arrows", 1)
	await tap(KEY_ESCAPE)
	await tap(KEY_ESCAPE)
	ok(not paused and S.settings.arrows, "two times Esc and he plays on, arrows look round")
	r = await held(KEY_RIGHT)
	ok(r[0] > 0.4 and r[2] < 0.05, "right arrow turns right (%.2f rad), no step" % r[0])
	r = await held(KEY_LEFT)
	ok(r[0] < -0.4, "left arrow turns left (%.2f)" % r[0])
	r = await held(KEY_UP, 25)
	ok(r[1] > 0.2 and r[2] < 0.05, "up arrow looks up (%.2f), no step" % r[1])
	r = await held(KEY_DOWN, 25)
	ok(r[1] < -0.2, "down arrow looks down (%.2f)" % r[1])
	key(KEY_W, true)
	r = await held(KEY_RIGHT)
	key(KEY_W, false)
	ok(r[0] > 0.4 and r[2] > 0.5, "W and right arrow together: walks and turns (%.2f rad, %.2f m)" % [r[0], r[2]])
	await wait(10)
	for q in [["turn", {"way": 1.0, "turns": 1.0}, KEY_RIGHT], ["turn", {"way": -1.0, "turns": 1.0}, KEY_LEFT], ["drag", {"paths": [Vector2.DOWN]}, KEY_DOWN]]:
		main.story.job.begin(q[0], q[1])
		key(KEY_E, true)
		await held(q[2], 160)
		key(KEY_E, false)
		ok(main.story.job.done >= 1.0, "hand work '%s' with E and an arrow (%.0f%%)" % [q[0], main.story.job.done * 100])
		main.story.job.end()
	S.settings.arrows = false
	S.apply()
	r = await held(KEY_RIGHT)
	ok(absf(r[0]) < 0.05 and r[2] > 0.3, "switched back: the arrows walk again")
	print("RESULT arrows: %d failed" % bad)
	quit(bad)
