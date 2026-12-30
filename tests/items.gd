extends SceneTree
## All small things in one picture, turned to the eye as the game does.   -- out.png
func _initialize() -> void:
	var w := Node3D.new()
	root.add_child(w)
	var I: GDScript = load("res://scripts/items.gd")
	var c := Camera3D.new()
	w.add_child(c)
	c.position = Vector3(0, 0, 3.4)
	c.fov = 40
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0.15, 0.15, 0.17)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color.WHITE
	e.environment.ambient_light_energy = 0.7
	w.add_child(e)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-40, 30, 0)
	w.add_child(l)
	var k := 0
	for n in ["phone", "letter_item", "note_item", "torn_item", "ticket_item", "photo_item", "logbook_item", "notice_item", "envelope_item", "envelope_open", "card_item", "brush_item", "marble_item", "watch_item", "notebook_item", "textbook_item", "charger_item", "polo_item", "bowl_item", "screwdriver_item", "chalk_item", "bread_item", "water_item", "comb_item"]:
		var m: MeshInstance3D = I.make(n)
		var b := m.get_aabb()
		var t := b.size.min_axis_index()
		m.basis = Basis(Vector3.RIGHT, PI / 2) if t == 1 else (Basis(Vector3.UP, PI / 2) if t == 0 else Basis())
		m.position = -(m.basis * b.get_center())
		var p := Node3D.new()
		p.add_child(m)
		p.scale = Vector3.ONE * 0.46 / b.size[b.size.max_axis_index()]
		p.position = Vector3(-1.4 + (k % 6) * 0.56, 0.85 - (k / 6) * 0.56, 0)
		w.add_child(p)
		k += 1
	for i in 8: await process_frame
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()
