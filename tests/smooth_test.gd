extends SceneTree
## Measures, on the graphics card, what the eye calls lag and flicker. Run with a window and --fixed-fps 165 (tools/smooth.sh).
## walk, turn: how unevenly the 3D picture moves from frame to frame (0 = perfectly even). still, creep: how many pixels of the finished picture change near a wall.
const SPOTS := {"dorm": [Vector3(-0.35, 0.05, 1.5), 90.0], "school": [Vector3(-10.4, 0.21, -19.9), 0.0], "classroom": [Vector3(-2.9, 0.02, -0.4), 60.0], "station": [Vector3(-7.4, 0.02, -4.2), 90.0]}
var main
func _initialize() -> void: _run.call_deferred()
func grab(all: bool) -> PackedByteArray:
	await RenderingServer.frame_post_draw
	var i: Image = (root if all else main.view).get_texture().get_image()
	i.convert(Image.FORMAT_L8)
	return i.get_data()
func diff(a: PackedByteArray, b: PackedByteArray) -> Vector2:            ## mean change, share of pixels that changed visibly
	var s := 0
	var n := 0
	for k in range(0, a.size(), 3):
		var d := absi(a[k] - b[k])
		s += d
		if d > 5: n += 1
	return Vector2(s, n * 100.0) / (a.size() / 3.0)
func uneven(l: Array) -> String:
	var m: float = l.reduce(func(x, y): return x + y, 0.0) / l.size()
	var v: float = l.reduce(func(x, y): return x + (y - m) * (y - m), 0.0) / l.size()
	return "uneven %.2f, frames without movement %d%%" % [sqrt(v) / maxf(m, 0.001), 100 * l.filter(func(x): return x < m * 0.15).size() / l.size()]
func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.menu.visible = false
	main.hud.fade(0, 0)
	main.hud.visible = false
	var p = main.player
	for q in ["walk", "turn"] if "only=move" in OS.get_cmdline_user_args() else []:
		main.open("school")
		p.put(Vector3(0, 0.05, -4), 0.0)
		for i in 60: await process_frame
		if q == "walk": Input.action_press("fwd")
		for i in 90: await process_frame
		var l := []
		var a: PackedByteArray = await grab(false)
		for i in 60:
			if q == "turn": p.look(Vector2(3, 0))
			var b: PackedByteArray = await grab(false)
			l.append(diff(a, b).x)
			a = b
		Input.action_release("fwd")
		print("RESULT ", q, ": ", uneven(l))
	# one jerk of the mouse: how many frames until the picture has turned all the way
	var late := []
	for i in 10 if "only=move" in OS.get_cmdline_user_args() else 0:
		for j in 20 + i: await process_frame
		p.look(Vector2(40, 0))
		var last: PackedByteArray = await grab(false)
		var n := 0
		for j in 12:
			var b: PackedByteArray = await grab(false)
			if diff(last, b).x > 0.8: n = j + 1
			last = b
		late.append(n)
	print("RESULT mouse: frames at 165 fps until the picture has followed %s" % [late])
	if "only=move" in OS.get_cmdline_user_args(): quit(); return
	for night in [0.0, 0.42]: for k in SPOTS:
		if not ("only=" + k) in OS.get_cmdline_user_args(): continue
		main.open(k)
		p.put(SPOTS[k][0], deg_to_rad(SPOTS[k][1]))
		root.get_node("Mood").night = night
		p.set_physics_process(false)
		for i in 40: await process_frame
		var out := []
		for speed in [0.0, 0.0012]:
			var s := 0.0
			var a: PackedByteArray = await grab(true)
			for i in 24:
				p.position += p.basis.x * speed
				var b: PackedByteArray = await grab(true)
				s += diff(a, b).y
				a = b
			out.append(s / 24.0)
		p.set_physics_process(true)
		print("RESULT %s night %.2f: pixels changing per frame, standing still %.1f%%, creeping %.1f%%" % [k, night, out[0], out[1]])
	quit()
