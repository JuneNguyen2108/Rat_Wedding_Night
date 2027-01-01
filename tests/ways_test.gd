extends SceneTree
## Walks every path of the field with real steps, both ways, in the middle and near both edges: is there a place where he cannot get past?
##   godot --headless --path godot --fixed-fps 60 --script <abs>/tests/ways_test.gd -- --profile=w1 --idle
const RUNS := [["b", 80.0, 190.0], ["b", 190.0, 80.0]]
var bad := 0
func wait(n: int) -> void: for i in n: await physics_frame
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(20)
	main.playing = true
	var f: Node = main.open("field")
	var p: Node = main.player
	main.hud.fade(0, 0)
	f.open_ways = ["b", "s"]
	f.from_s = 60.0
	f.to_s = 200.0
	for r in RUNS: for side in [0.0, -0.6, 0.6]:
		var up: float = signf(r[2] - r[1])
		var s: float = r[1]
		p.put(f.spot_at("b", s), 0.0)
		await wait(10)
		var still := 0
		var stuck := ""
		while (r[2] - s) * up > 0.5 and stuck == "":
			var a: Vector2 = f.point("b", s + 0.9 * up)
			var d: Vector2 = (f.point("b", s + 1.4 * up) - f.point("b", s + 0.4 * up)).normalized()
			var to: Vector2 = a + d.orthogonal() * side
			var g: Vector3 = p.global_position
			var was: float = s
			p.rotation.y = atan2(-(to.x - g.x), -(to.y - g.z))
			Input.action_press("fwd")
			await physics_frame
			if (Vector2(g.x, g.z) - a).length() < 1.1: s += 0.05 * up
			still = 0 if s != was else still + 1
			if still > 180: stuck = "stuck at s %.1f, he is at %s, wants %s" % [s, g.snapped(Vector3.ONE * 0.01), to.snapped(Vector2.ONE * 0.01)]
		Input.action_release("fwd")
		if stuck != "": bad += 1
		print("%s way b %s to %s, %.1f m beside: %s" % ["PASS" if stuck == "" else "FAIL", r[1], r[2], side, stuck])
	print("RESULT ways: %d failed" % bad)
	quit(bad)
