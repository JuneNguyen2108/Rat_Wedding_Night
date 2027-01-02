extends SceneTree
## Figures for the prints of the menu, each alone before nothing: art/menu_prints.py cuts them in wood.   godot --path godot --script tools/menu_prints.gd -- out=<folder>
func _initialize() -> void:
	root.unfocusable = true
	go.call_deferred()
var v: SubViewport
var out := "user://"
func go() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4)
	var B = load("res://scripts/beast.gd")
	var P = load("res://scripts/person.gd")
	var I = load("res://scripts/items.gd")
	v = SubViewport.new()
	v.size = Vector2i(1200, 1200)
	v.transparent_bg = true
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0, 0, 0, 0)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.9
	v.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.7, 0)
	sun.light_energy = 1.0
	v.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	v.add_child(cam)
	# [file, what, pose, yaw, height of the picture, middle of it, item]
	for q in [["dung", "P:dung", "stand", 0.35, 2.0, 0.92], ["mum", "P:mum", "stand", -0.5, 2.0, 0.92], ["ratred", "B:ratred", "stand", 1.15, 1.35, 0.55], ["ratblue", "B:ratblue", "walk", 1.25, 1.35, 0.55], ["ratserv", "B:ratserv", "walk", 1.25, 1.35, 0.55],
		["bride", "B:ratbride", "stand", 1.0, 1.35, 0.55], ["coc", "B:coc", "walk", 1.2, 1.35, 0.55], ["cocsit", "B:coc", "sit", 1.1, 1.35, 0.55], ["catsit", "B:cat", "sit", 0.45, 1.75, 0.72], ["catwhite", "B:catwhite", "sit", 0.45, 1.75, 0.72], ["catstalk", "B:cat", "stalk", 1.2, 2.9, 0.6]]:
		var n: Node3D = (B if q[1][0] == "B" else P).make(q[1].substr(2))
		v.add_child(n)
		n.pose = q[2]
		n.rotation.y = q[3]
		if q[2] == "walk": n.afoot = true
		cam.size = q[4]
		cam.position = Vector3(0, q[5], 6)
		for i in 50: await process_frame
		n.process_mode = Node.PROCESS_MODE_DISABLED
		for i in 3: await process_frame
		v.get_texture().get_image().save_png(out + "/fig_" + q[0] + ".png")
		n.queue_free()
		await process_frame
	quit()
