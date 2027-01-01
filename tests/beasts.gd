extends SceneTree
## Pictures of the rats and the cat on a plain floor.   ... --script tests/beasts.gd -- out=dir
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var out := "user://"
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.trim_prefix("out=")
	root.content_scale_size = Vector2i(480, 360)
	var w := Node3D.new()
	root.add_child(w)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0.10, 0.09, 0.09)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color(0.4, 0.42, 0.5)
	e.environment.ambient_light_energy = 0.8
	w.add_child(e)
	var l := OmniLight3D.new()
	l.position = Vector3(1.2, 2.2, 2.6)
	l.light_color = Color(1, 0.72, 0.42)
	l.light_energy = 5.0
	l.omni_range = 9
	l.shadow_enabled = true
	w.add_child(l)
	var g := MeshInstance3D.new()
	g.mesh = PlaneMesh.new()
	g.mesh.size = Vector2(20, 20)
	g.material_override = load("res://scripts/place.gd").surface("mud")
	w.add_child(g)
	var c := Camera3D.new()
	c.fov = 50
	w.add_child(c)
	c.current = true
	var n := 0
	for s: Array in [["cat", "walk", 1.0, Vector3(1.9, 1.1, 1.9), Vector3(0, .8, 0)], ["cat", "sit", 1.0, Vector3(.5, 1.5, 2.1), Vector3(0, 1.2, .5)], ["cat", "stalk", 1.0, Vector3(.35, .8, 2.0), Vector3(0, .7, .4)], ["cat", "walk", 1.0, Vector3(.25, 1.2, 1.55), Vector3(0, 1.05, .7), 1.0],
			["ratred", "walk", 1.0, Vector3(.9, .9, 1.3), Vector3(0, .5, 0)], ["ratbride", "stand", 1.0, Vector3(.4, .9, 1.4), Vector3(0, .55, 0)], ["ratserv", "eat", 1.0, Vector3(.7, .7, 1.1), Vector3(0, .4, 0)], ["ratblue", "sniff", 1.0, Vector3(.35, 1.0, .9), Vector3(0, .8, .1)],
			["coc", "crawl", 1.0, Vector3(1.1, .5, .9), Vector3(0, .25, .1)], ["ratred", "carry", 1.0, Vector3(-1.2, .8, .3), Vector3(0, .5, 0)], ["ratserv", "run", 1.0, Vector3(1.3, .6, .3), Vector3(0, .45, 0)], ["ratred", "stand", 1.0, Vector3(.10, .92, .62), Vector3(0, .84, .2), 0.6]]:
		var b = load("res://scripts/beast.gd").make(s[0])
		b.pose = s[1]
		if s.size() > 5: b.open = s[5]
		w.add_child(b)
		c.look_at_from_position(s[3], s[4])
		for i in 40: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/beast%02d.png" % [out, n])
		n += 1
		b.queue_free()
		await process_frame
	quit()
