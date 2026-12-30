extends SceneTree
## A row of everybody, to look at.   -- out.png kinds poses
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var a := OS.get_cmdline_user_args()
	var kinds := a[1].split("+")
	var poses := a[2].split("+")
	var v := SubViewport.new()
	v.size = Vector2i(1200, 620)
	v.own_world_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var p: Node3D = load("res://scripts/place.gd").new()
	v.add_child(p)
	p.air(Color(0.5, 0.52, 0.5), Color(0.8, 0.8, 0.76), 0.7, Color.GRAY, 30, 60)
	p.sunlight(Vector3(-35, 30, 0), Color(1, 0.9, 0.75), 1.6)
	var cam := Camera3D.new()
	v.add_child(cam)
	cam.fov = 34
	cam.position = Vector3(0, 1.0, 5.2)
	for i in kinds.size():
		var q = load("res://scripts/person.gd").make(kinds[i])
		p.add_child(q)
		q.position = Vector3((i - (kinds.size() - 1) * 0.5) * 0.82, 0, 0)
		q.rotation.y = 0.35 if i % 2 else -0.2
		q.pose = poses[i % poses.size()]
		if a.size() > 3: q.rotation.y += PI
	for i in 40: await process_frame
	await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_png(a[0])
	quit()
