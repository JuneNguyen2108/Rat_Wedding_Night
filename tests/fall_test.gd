extends SceneTree
## Random sprints round the stairs and the yard for 45 s: does he ever fall out of the world?   godot --headless --path godot --fixed-fps 60 --script <abs>/tests/fall_test.gd -- --profile=f1 --idle sd=1
const G := -3.4
var r := RandomNumberGenerator.new()
func wait(n: int) -> void:
	for i in n: await physics_frame
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	var sd := 0
	for a in OS.get_cmdline_user_args(): if a.begins_with("sd="): sd = int(a.substr(3))
	r.seed = sd
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(30)
	main.playing = true
	var room: Node = main.open("dorm")
	var p: Node = main.player
	main.hud.fade(0, 0)
	await wait(20)
	Input.action_press("fwd"); Input.action_press("run")
	var t0 := Time.get_ticks_msec()
	var runs := 0
	var falls := 0
	while Time.get_ticks_msec() - t0 < 45000:
		var starts := [Vector3(9.5, 0.02, 5.3), Vector3(9.5, 1.72, 0), Vector3(8.63, 3.42, 5), Vector3(9.5, G + 0.02, 5.4), Vector3(8.63, G + 0.02, 4.6), Vector3(10.37, 0.02, 4.6)]
		var st: Vector3 = starts[r.randi() % starts.size()]
		p.position = st; p.velocity = Vector3.ZERO
		var tr := []
		runs += 1
		for i in 14:
			p.rotation.y = r.randf() * TAU
			for k in 35:
				await physics_frame
				tr.append([p.position, p.velocity.y])
				if tr.size() > 24: tr.pop_front()
				if p.position.y < G - 0.4: break
			if p.position.y < G - 0.4:
				falls += 1
				print("FALL start ", st, " run ", runs)
				for x in tr: print("   ", x[0], " vy ", snappedf(x[1], 0.01))
				break
		if falls >= 2: break
	print("RESULT sd=", sd, " runs=", runs, " falls=", falls)
	quit()
