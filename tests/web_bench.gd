extends SceneTree
## How fast the browser demo is, place by place and level by level of web_demo.gd. Built and started by tools/web_test.sh; arguments: levels=0,3,5 places=dorm,field
var opt := {"levels": "0,3", "places": "all", "secs": "2.0"}
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	for a in OS.get_cmdline_user_args(): if "=" in a and not a.begins_with("--"): opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var demo: Node = main.find_children("*", "WebDemo", true, false)[0] if not main.find_children("*", "WebDemo", true, false).is_empty() else null
	if demo: demo.set_process(false)
	main.menu.visible = false
	main.hud.fade(0, 0)
	main.player.set_physics_process(false)
	for q in [["dorm", Vector3(0, 0, 2.6), 0.0], ["dorm", Vector3(9.5, -3.7, 14.5), 0.42], ["lane", Vector3(0, 0, -20), 1.0], ["school", Vector3(0, 0, -4), 0.0], ["classroom", Vector3(0, 0, -1), 0.0], ["station", Vector3(0, 0, 0), 0.1], ["bus", Vector3(0, 0, -1), 0.5],
		["junction", Vector3(-1, 0, -5), 0.05], ["field", Vector3(20, 1, 0), 0.5], ["field", Vector3(150, -0.5, -56), 0.1], ["field", Vector3(400, 3, 15), 0.1], ["village", Vector3(0, 0, -20), 0.9], ["house", Vector3(0, 0.15, -2), 0.95], ["house", Vector3(3, 0, 5), 0.95]]:
		if opt.places != "all" and not q[0] in opt.places.split(","): continue
		main.open(q[0])
		if q[0] == "bus": main.room.hang_mirror(main.player.cam)
		if q[0] == "village":
			main.player.torch.visible = true
			main.player.torch.light_energy = 3.0
		main.player.position = q[1]
		root.get_node("Mood").night = q[2]
		var out := "BENCH %s %s" % [q[0], q[1]]
		for l in opt.levels.split(","):
			if demo:
				demo._room = main.room
				demo._near = null
				demo._nearest()
				demo.level(int(l))
			for i in 20: await process_frame
			var t := Time.get_ticks_usec()
			var n := 0
			var worst := 0
			while Time.get_ticks_usec() - t < float(opt.secs) * 1e6:
				main.player.rotation.y = (Time.get_ticks_usec() - t) / 1e6 / float(opt.secs) * TAU
				var a := Time.get_ticks_usec()
				await process_frame
				n += 1
				worst = maxi(worst, Time.get_ticks_usec() - a)
			out += " | L%s %.0f fps, worst %.0f ms, %d draws" % [l, n * 1e6 / (Time.get_ticks_usec() - t), worst / 1000.0, RenderingServer.viewport_get_render_info(main.view.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)]
		print(out)
	print("RESULT bench")
	quit()
