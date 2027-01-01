extends SceneTree
## Draws the cat of the game (art/beasts.py, moved by beast.gd) as flat shadows, 4 x 4 pictures of 96 x 64: red = the shadow, green = the eyes -> godot/art/tex/p_cats.png
## godot --path godot --script "$PWD/tools/shadow_cats.gd"          0-7 running, 8-9 walking, 10 sits and looks at you, 11 stands and looks, 12 back up, 13 a head only, 14 15 lies in wait
const W := 96
const H := 64
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var v := SubViewport.new()
	v.size = Vector2i(W * 4, H * 4)
	v.own_world_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.BLACK
	v.add_child(env)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	v.add_child(cam)
	var out := Image.create(W * 4, H * 4, false, Image.FORMAT_RGBA8)
	var B: GDScript = load("res://scripts/beast.gd")
	for k in 16:
		var b: Variant = B.make("cat")
		v.add_child(b)
		b.set_process(false)
		var pose: String = "run" if k < 8 else "walk" if k < 10 else ["sit", "stand", "stand", "stand", "stalk", "stalk"][k - 10]
		b.pose = pose
		b.afoot = pose in ["run", "walk", "stalk"]
		b._walk = TAU * k / 8.0 if k < 8 else PI * (k - 8) + 0.6
		b.scared = 1.0 if k == 12 else 0.0
		b.open = 0.5 if k in [12, 13] else 0.0
		b.breath = 0.0
		for i in 30: b._pose(0.2)
		var front := k in [10, 11, 13]
		var at := Vector3(0, 0.66, 0)
		cam.size = 2.0
		if k == 10: at.y = 0.85; cam.size = 2.1
		if k == 13:
			at = b.head_at()
			cam.size = 0.85
		cam.look_at_from_position(at + (Vector3(0.0, 0.0, 5) if front else Vector3(5, 0, 0)), at)
		var pic: Array = []
		for eyes in [false, true]:
			for s: int in b.skin.mesh.get_surface_count():
				var m := StandardMaterial3D.new()
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				m.albedo_color = Color.WHITE if not eyes or b.skin.mesh.surface_get_material(s).resource_name == "back_eye" else Color(0.02, 0, 0)
				b.skin.set_surface_override_material(s, m)
			for i in 4: await process_frame
			pic.append(v.get_texture().get_image())
		for y in H: for x in W:
			var a := 0.0
			var g := 0.0
			for dy in 4: for dx in 4:
				a += pic[0].get_pixel(x * 4 + dx, y * 4 + dy).r
				g += pic[1].get_pixel(x * 4 + dx, y * 4 + dy).g
			var c := Color(1.0 if a > 7.0 else 0.0, 1.0 if g > 1.2 else 0.0, 0, 1)
			out.set_pixel(k % 4 * W + x, k / 4 * H + y, c)
		b.queue_free()
		await process_frame
		_ears(out, k)
	out.save_png(ProjectSettings.globalize_path("res://art/tex/p_cats.png"))
	print("cats drawn")
	quit()
## A shadow must be known at once: ears that stand up, and two eyes in those that look at him.
func _tri(i: Image, k: int, a: Vector2, b: Vector2, c: Vector2, col := Color(1, 0, 0)) -> void:
	for y in H: for x in W: if Geometry2D.is_point_in_polygon(Vector2(x, y), PackedVector2Array([a, b, c])): i.set_pixel(k % 4 * W + x, k / 4 * H + y, col)
func _ears(i: Image, k: int) -> void:
	var e := Vector2.ZERO
	var n := 0
	var top := Vector2(0, 99)
	var lo := 99
	var hi := 0
	for y in H: for x in W:
		var c := i.get_pixel(k % 4 * W + x, k / 4 * H + y)
		if c.g > 0.5:
			e += Vector2(x, y)
			n += 1
			if k in [10, 11, 13]: i.set_pixel(k % 4 * W + x, k / 4 * H + y, Color(1, 0, 0))
		if c.r > 0.5 and y < top.y: top = Vector2(x, y)
	if n: e /= n
	if k not in [10, 11, 13]:
		_tri(i, k, e + Vector2(1, -2), e + Vector2(3.5, -10.5), e + Vector2(6.5, -1))
		_tri(i, k, e + Vector2(4, -2), e + Vector2(8.5, -9.5), e + Vector2(10, 0))
		for d in [Vector2(-1, 0), Vector2(0, 0)]: i.set_pixelv(Vector2i(e + d) + Vector2i(k % 4 * W, k / 4 * H), Color(1, 1, 0))
		return
	for x in W: if i.get_pixel(k % 4 * W + x, k / 4 * H + int(top.y) + (22 if k == 13 else 5)).r > 0.5:
		lo = mini(lo, x)
		hi = maxi(hi, x)
	var mid := (lo + hi) * 0.5 + 0.5
	var w := 17.0 if k == 13 else 6.5
	var y0 := top.y + (7.0 if k == 13 else 2.0)
	for y in H: for x in W:                                     # a round head over the neck
		if Vector2((x + 0.5 - mid) / w, (y + 0.5 - y0 - w * 0.62) / (w * 0.80)).length() < 1.0: i.set_pixel(k % 4 * W + x, k / 4 * H + y, Color(1, 0, 0))
	for q in [-1, 1]:
		_tri(i, k, Vector2(mid + q * w * 0.98, y0 + w * 0.7), Vector2(mid + q * w * 0.92, y0 - w * 0.85), Vector2(mid + q * w * 0.18, y0 + w * 0.1))
		if k == 13: _tri(i, k, Vector2(mid + q * 3.0, y0 + 11.5), Vector2(mid + q * 12.5, y0 + 6.5), Vector2(mid + q * 9.0, y0 + 12.5), Color(1, 1, 0))
		else: for d in 2: i.set_pixel(k % 4 * W + int(mid + q * 3.0 - 0.5) + d * q, k / 4 * H + int(y0 + 4.5), Color(1, 1, 0))
