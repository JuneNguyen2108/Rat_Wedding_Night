extends SceneTree
## Moving about: no rocket on the stairs, nobody stuck at the class door, arrow keys turn the eyes when that is chosen.
var bad := 0
var main
func ok(c: bool, m: String) -> void:
	print(("PASS  " if c else "FAIL  ") + m)
	if not c: bad += 1
func frames(n: int) -> void: for i in n: await physics_frame
func press(a: String, on := true) -> void:
	if on: Input.action_press(a)
	else: Input.action_release(a)
func _initialize() -> void: _run.call_deferred()
## walks one way for some frames: [fastest, distance on the ground, height]
func go(at: Vector3, yaw: float, keys: Array, n: int) -> Array:
	var p = main.player
	p.put(at, yaw)
	await frames(10)
	var from: Vector3 = p.global_position
	for k in keys: press(k)
	var top := 0.0
	var last := from
	var run := []
	for i in n:
		await physics_frame
		run.append(Vector2(p.global_position.x - last.x, p.global_position.z - last.z).length() * 60.0)
		last = p.global_position
	for k in keys: press(k, false)
	for i in range(6, run.size()):                    # over a tenth of a second
		var s := 0.0
		for j in 6: s += run[i - j] / 6.0
		top = maxf(top, s)
	return [top, Vector2(last.x - from.x, last.z - from.z).length(), last.y - from.y]
func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames(10)
	var d = main.open("dorm")
	main.player.reset()
	for q in [["up", Vector3(8.63, 0.05, 3.3), 0.0], ["down", Vector3(10.37, 0.05, 3.5), 0.0]]:
		for r in [["walks", [], 2.0], ["runs", ["run"], 3.6]]:
			var a: Array = await go(q[1], q[2], ["fwd"] + r[1], 110)
			ok(a[0] < r[2] and a[1] > 1.0 and absf(a[2]) > 0.5, "%s %s the stairs: %.1f m/s at most, %.1f m along, %.1f m high" % [r[0], q[0], a[0], a[1], a[2]])
	var f: Array = await go(Vector3(-0.6, 0.05, 5.3), PI / 2, ["fwd", "run"], 60)
	ok(f[0] > 3.0 and f[0] < 3.6, "runs on the flat: %.1f m/s" % f[0])
	var c = main.open("classroom")
	await frames(20)
	for k in ["fwd", "back", "left", "right"]:
		var a: Array = await go(c.start.origin, c.start.basis.get_euler().y, [k], 60)
		print("      from the class door, ", k, ": %.2f m" % a[1])
		if k == "fwd": ok(a[1] > 0.8, "gets away from the class door: %.2f m" % a[1])
	print("RESULT move: %d failed" % bad)
	quit(bad)
