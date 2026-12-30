class_name Film extends Place
## The opening film, "Bản khắc": 75 seconds. Every drum blow is a wood block that comes down on paper: red, then yellow, green, and the black lines last.
## Set 7 of the model is also the wall behind the main menu.
signal over
const END := 75.0
## [from, set, ink]: the pictures. Cut to the music, tools/score.py film().
const CUTS := [[0.0, "paper", 5], [7.0, "tent", 1], [12.0, "coach", 1], [17.0, "thread", 1], [22.0, "incense", 2], [26.0, "feast", 2], [31.0, "shadows", 2], [35.0, "doors", 3], [39.0, "rice", 3],
	[44.0, "needle", 4], [45.2, "umbrella", 4], [46.4, "writing", 4], [47.6, "bar", 4], [48.2, "mask", 4], [48.8, "ember", 4], [49.4, "ladle", 4], [50.0, "eyehole", 4], [50.6, "bus", 4], [51.2, "chair", 4], [51.8, "groom", 4], [52.4, "palm", 4],
	[53.0, "truth", 2], [57.0, "whole", 4], [61.0, "title", 5]]
## [plate, blow, gone, own words for each language]
const PLATES := [["logo", 4.2, 7.0, true], ["by", 13.0, 17.0, true], ["concept", 27.0, 31.0, true], ["made", 36.6, 39.0, true], ["direct", 53.8, 57.0, true], ["title", 62.0, 76.0, false]]
var cam := Camera3D.new()
var hud: Hud
var screen: ShaderMaterial
static var follow := true          ## tests and the video export run on their own clock
var t := -1.0
var shot := -1
var set_name := ""
var _lamps: Array = []
var _print: ShaderMaterial
var _next_look := 7.0
var _clock := 0.0
var _hold := 0.0
var _strokes: Array = []          ## [node, from, to] along the time of the writing shot
var _sets := {}
var _plate := -1
var _tears := 0

func _ready() -> void:
	name = "film"
	load_model("res://art/film.glb")
	air(Color(0.80, 0.83, 0.85), Color(0.7, 0.75, 0.78), 0.6, Color(0.78, 0.81, 0.82), 20, 95)
	sunlight(Vector3(-52, 30, 0), Color(1, 1, 1), 1.2, 90)
	cam.fov = 45
	cam.near = 0.02
	cam.far = 160
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(cam)
	_print = surface("print").duplicate()
	var p := find("film_print")
	for s in p.mesh.get_surface_count(): if p.mesh.surface_get_material(s).resource_name == "print": p.set_surface_override_material(s, _print)
	for n in ["film_coach", "ladle", "old_hand"]: find(n).set_meta("at", find(n).position)
	var z := 0.0
	for k in 13:
		var box: AABB = find("stroke_%d" % k).get_aabb()
		var l := clampf(box.size.length() * 1.6, 0.12, 0.5)
		_strokes.append([k, z, z + l])
		z += l + 0.10
	for a in _strokes:
		a[1] *= 1.2 / z
		a[2] *= 1.2 / z

func menu_view() -> void:
	shot = 7
	set_name = "menu"
	_air(false, 0.20)
	Mood.night = 0.75
	_light(Vector3(700 - 0.75, 0.75, 0.55), Color(1.0, 0.66, 0.32), 1.8, 3.4, true)
	cam.make_current()

func play(h: Hud) -> void:
	hud = h
	hud.skip.text = Lang.ui("skip") if Save.story.film_seen and not OS.has_feature("movie") else ""
	cam.make_current()
	Mood.night = 0.0
	hud.dot.visible = false
	for n in ["tent", "thread", "incense", "feast", "shadows", "doors", "rice", "things"]: _build(n)        # all of it before the first picture, so no cut stumbles
	await get_tree().process_frame
	t = 0.0
	hud.shade.color = Color(0, 0, 0, 0)
	Snd.beds({}, 0.2)
	Snd.music("intro_film", 0.0)
	await over
	hud.skip.text = ""

func _light(p: Vector3, c: Color, e: float, reach: float, shadow := false) -> OmniLight3D:
	var l := lamp(p, c, e, reach, shadow)
	_lamps.append(l)
	return l
func _air(day: bool, ambient: float, sky := Color(0.92, 0.90, 0.84)) -> void:
	for l in _lamps: l.queue_free()
	_lamps.clear()
	sun.visible = day
	env.background_color = sky if day else Color(0.012, 0.010, 0.012)
	env.ambient_light_color = Color(0.8, 0.8, 0.8) if day else Color(0.40, 0.38, 0.40)
	env.ambient_light_energy = ambient
	env.fog_light_color = sky if day else Color(0.02, 0.016, 0.016)
	env.fog_depth_begin = 6.0 if day else 3.0
	env.fog_depth_end = 60.0 if day else 26.0

# ---------- the sets ----------
const AT := {"tent": Vector3(1000, 0, 0), "thread": Vector3(1100, 0, 0), "incense": Vector3(1200, 0, 0), "feast": Vector3(1300, 0, 0), "shadows": Vector3(1400, 0, 0), "doors": Vector3(1500, 0, 0), "rice": Vector3(1600, 0, 0), "things": Vector3(1700, 0, 0)}
func _box(to: Node3D, at: Vector3, size: Vector3, tex: String, turned := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	if tex == "p_hy":
		var q := QuadMesh.new()
		q.size = Vector2(size.x, size.y)
		m.mesh = q
	m.material_override = surface(tex)
	to.add_child(m)
	m.position = at
	m.rotation = turned
	return m
func _plain(c: Color, glow := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	m.metallic_specular = 0.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m
func _many(to: Node3D, mesh: Mesh, at: Array, mat: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = at.size()
	for i in at.size(): mm.set_instance_transform(i, at[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	to.add_child(n)
	return n
static func _joined(parts: Array) -> ArrayMesh:              ## boxes [centre, size] as one mesh
	var s := SurfaceTool.new()
	for p in parts:
		var b := BoxMesh.new()
		b.size = p[1]
		s.append_from(b, 0, Transform3D(Basis(), p[0]))
	return s.commit()
static func chair() -> ArrayMesh:
	return _joined([[Vector3(-0.19, 0.22, -0.19), Vector3(0.035, 0.44, 0.035)], [Vector3(0.19, 0.22, -0.19), Vector3(0.035, 0.44, 0.035)], [Vector3(-0.19, 0.22, 0.19), Vector3(0.035, 0.44, 0.035)], [Vector3(0.19, 0.22, 0.19), Vector3(0.035, 0.44, 0.035)],
		[Vector3(0, 0.45, 0), Vector3(0.44, 0.03, 0.44)], [Vector3(-0.19, 0.66, 0.20), Vector3(0.035, 0.40, 0.03)], [Vector3(0.19, 0.66, 0.20), Vector3(0.035, 0.40, 0.03)], [Vector3(0, 0.80, 0.20), Vector3(0.40, 0.09, 0.025)], [Vector3(0, 0.66, 0.20), Vector3(0.40, 0.05, 0.02)]])
func _umbrella() -> Node3D:
	var u := Node3D.new()
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.0
	c.bottom_radius = 0.62
	c.height = 0.26
	c.radial_segments = 10
	c.rings = 1
	c.cap_bottom = false
	m.mesh = c
	m.material_override = _plain(Color(0.72, 0.10, 0.06))
	m.name = "roof"
	u.add_child(m)
	m.position.y = 0.85
	for i in 10:
		var r := _box(u, Vector3(sin(i * TAU / 10) * 0.30, 0.86, cos(i * TAU / 10) * 0.30), Vector3(0.012, 0.012, 0.64), "c_black")
		r.rotation = Vector3(0.40, i * TAU / 10, 0)
		r.name = "rib%d" % i
	_box(u, Vector3(0, 0.45, 0), Vector3(0.022, 1.05, 0.022), "c_black")
	return u
func _curve(p: Array) -> Curve3D:
	var c := Curve3D.new()
	for i in p.size():
		var d: Vector3 = (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]) * 0.17
		c.add_point(p[i], -d, d)
	return c
var _way: Curve3D

func _build(n: String) -> void:
	var g := Node3D.new()
	add_child(g)
	g.position = AT[n]
	_sets[n] = g
	var r := RandomNumberGenerator.new()
	r.seed = 5
	match n:
		"tent":
			_box(g, Vector3(0, -0.02, 0), Vector3(60, 0.04, 60), "c_cream")
			var at := []
			for i in 14: for j in 17:
				if i in [6, 7] : continue
				at.append(Transform3D(Basis(Vector3.UP, r.randf_range(-0.16, 0.16)), Vector3((i - 6.5) * 0.72 + r.randf_range(-0.05, 0.05), 0, -j * 0.98 + 4)))
			_many(g, chair(), at, _plain(Color(0.42, 0.05, 0.04)))
			var s := SurfaceTool.new()
			s.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in 40: for j in 30:
				for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
					var x: float = (i + q[0] - 20) * 0.42
					var z: float = (j + q[1]) * -0.9 + 7
					s.set_color(Color(1, 1, 1) if (i / 3) % 2 == 0 else Color(0.55, 0.5, 0.5))
					s.add_vertex(Vector3(x, 3.3 - 0.022 * x * x + 0.28 * absf(sin(z * 0.45)), z))
			s.generate_normals()
			var roof := MeshInstance3D.new()
			roof.mesh = s.commit()
			var m := _plain(Color(0.62, 0.07, 0.05))
			m.vertex_color_use_as_albedo = true
			m.emission_enabled = true
			m.emission = Color(0.16, 0.015, 0.01)
			roof.material_override = m
			roof.name = "roof"
			g.add_child(roof)
			for i in 5: for x in [-7.6, 7.6]: _box(g, Vector3(x, 1.2, 4 - i * 5.0), Vector3(0.07, 2.6, 0.07), "c_black")
			for i in 7: _box(g, Vector3((i - 3) * 1.1, 2.2, -13.5), Vector3(1.1, 1.3, 0.02) if i == 3 else Vector3(0.9, 1.3, 0.02), "p_hy" if i == 3 else "c_red")
		"thread":
			_way = _curve([Vector3(0, 1.0, 3), Vector3(0, 1.0, 0), Vector3(0.1, 1.05, -4), Vector3(0.5, 1.2, -8), Vector3(0.0, 1.25, -12), Vector3(-1.6, 1.3, -18), Vector3(-1.0, 1.2, -24), Vector3(1.6, 1.0, -31), Vector3(2.6, 0.8, -38), Vector3(2.0, 0.7, -50)])
			var s := SurfaceTool.new()
			s.begin(Mesh.PRIMITIVE_TRIANGLES)
			var l := _way.get_baked_length()
			for i in 300:
				var a := _way.sample_baked(l * i / 300.0)
				var b := _way.sample_baked(l * (i + 1) / 300.0)
				for w in [Vector3(0.018, 0, 0), Vector3(0, 0.018, 0)]: for v in [a - w, b - w, b + w, a - w, b + w, a + w]: s.add_vertex(v)
			var th := MeshInstance3D.new()
			th.mesh = s.commit()
			th.material_override = _plain(Color(0.16, 0.01, 0.01), true)
			(th.material_override as StandardMaterial3D).disable_fog = true
			g.add_child(th)
			var ring := MeshInstance3D.new()                    # the eye of a needle as tall as a door
			var tor := TorusMesh.new()
			tor.inner_radius = 0.30
			tor.outer_radius = 0.40
			tor.rings = 24
			tor.ring_segments = 8
			ring.mesh = tor
			ring.material_override = _plain(Color(0.10, 0.08, 0.08))
			ring.rotation.x = PI / 2
			ring.scale = Vector3(0.62, 1.0, 1.75)
			g.add_child(ring)
			ring.position = Vector3(0, 1.0, 0)
			_box(g, Vector3(0, 3.6, 0), Vector3(0.12, 4.0, 0.10), "c_black")
			_box(g, Vector3(0, -0.6, 0), Vector3(0.20, 2.0, 0.10), "c_black")
			for q in [[-8.0, 0.5, 1.3], [-18.0, -1.6, 1.7]]:                # a door, then a village gate
				for x in [-1.0, 1.0]: _box(g, Vector3(q[1] + x * q[2] * 0.62, 1.2, q[0]), Vector3(0.22, 3.0, 0.3), "wood_dark")
				_box(g, Vector3(q[1], 2.75, q[0]), Vector3(q[2] * 1.7, 0.30, 0.4), "wood_dark")
				for x in [-1.0, 1.0]: _box(g, Vector3(q[1] + x * q[2] * 0.62, 1.4, q[0] + 0.17), Vector3(0.18, 1.3, 0.02), "c_red")
			for x in [-1.0, 1.0]:
				var leaf := _box(g, Vector3(0.5 + x * 0.98, 1.2, -8.45), Vector3(0.80, 2.7, 0.06), "door_old", Vector3(0, x * 1.25, 0))
				leaf.name = "leaf"
			_box(g, Vector3(-1.6, 3.3, -18), Vector3(3.9, 0.16, 1.2), "c_black", Vector3(0, 0, 0.05))
			for i in 90:
				var z := -21.0 - i * 0.32
				var c := _way.sample_baked(_way.get_closest_offset(Vector3(0, 1, z)))
				for x in [-1.0, 1.0]: _box(g, Vector3(c.x + x * r.randf_range(1.2, 3.8), r.randf_range(0.2, 0.7), z), Vector3(0.03, r.randf_range(1.4, 3.0), 0.03), "c_black", Vector3(0, 0, r.randf_range(-0.2, 0.2)))
				if i % 11 == 1: _box(g, Vector3(c.x + (1.7 if i % 2 else -1.7), 2.0, z), Vector3(0.7, 0.45, 0.02), "c_red", Vector3(0, 0, r.randf_range(-0.2, 0.2)))
			_box(g, Vector3(0, -0.75, -36), Vector3(70, 0.1, 44), "c_brown")
		"incense":
			var stick := []
			var tip := []
			for i in 130:
				var a := r.randf() * TAU
				var d := sqrt(r.randf()) * 0.95
				var lean := Basis(Vector3(cos(a), 0, -sin(a)), d * 0.24)
				var h := r.randf_range(0.85, 1.15)
				var o := Vector3(sin(a) * d * 0.7, 0, cos(a) * d * 0.7)
				stick.append(Transform3D(lean.scaled(Vector3(1, h, 1)), o))
				tip.append(o + lean * Vector3(0, h * 1.0 + 0.02, 0))
			_many(g, _joined([[Vector3(0, 0.5, 0), Vector3(0.012, 1.0, 0.012)]]), stick, _plain(Color(0.46, 0.09, 0.05)))
			var e := _many(g, _joined([[Vector3.ZERO, Vector3(0.016, 0.05, 0.016)]]), tip.map(func(v): return Transform3D(Basis(), v)), _plain(Color(1.0, 0.85, 0.5), true))
			e.name = "tips"
			tip.sort_custom(func(a, b): return a.x < b.x)
			g.set_meta("tip", tip)
			var bowl := MeshInstance3D.new()
			var c := CylinderMesh.new()
			c.top_radius = 1.0
			c.bottom_radius = 0.6
			c.height = 0.7
			bowl.mesh = c
			bowl.material_override = _plain(Color(0.45, 0.28, 0.12))
			g.add_child(bowl)
			bowl.position.y = -0.33
			for i in 11:                                          # the smoke, cut as lines
				var s := SurfaceTool.new()
				s.begin(Mesh.PRIMITIVE_TRIANGLES)
				var a := r.randf() * 6.0
				for k in 40:
					var p := []
					for q in [k, k + 1]:
						var h: float = q / 40.0
						var x: float = sin(h * 9.0 + a) * 0.16 * h + sin(h * 21.0 + a * 2.0) * 0.03
						p += [Vector3(x - 0.007 * (1.2 - h), h * 1.5, 0), Vector3(x + 0.007 * (1.2 - h), h * 1.5, 0)]
					for v in [0, 1, 3, 0, 3, 2]: s.add_vertex(p[v])
				var m := MeshInstance3D.new()
				m.mesh = s.commit()
				m.material_override = _plain(Color(0.62, 0.42, 0.20), true)
				m.name = "smoke%d" % i
				g.add_child(m)
				m.position = tip[r.randi() % tip.size()]
		"feast":
			_box(g, Vector3(0, 0.72, -5), Vector3(1.5, 0.06, 18), "c_red")
			for x in [-0.76, 0.76]: _box(g, Vector3(x, 0.45, -5), Vector3(0.02, 0.55, 18), "c_red")
			var bowls := []
			var sticks := []
			var plates := []
			for i in 30: for x in [-0.50, 0.50]:
				var z := 3.2 - i * 0.58
				bowls.append(Transform3D(Basis(Vector3.UP, r.randf() * 6.0).scaled(Vector3.ONE * 1.25), Vector3(x, 0.79, z)))
				for q in [-0.012, 0.012]: sticks.append(Transform3D(Basis(Vector3.UP, r.randf_range(-0.05, 0.05)), Vector3(x + q, 0.835, z)))       # stood across the rim, the way it is done for the dead
				if x < 0: plates.append(Transform3D(Basis(), Vector3(r.randf_range(-0.1, 0.1), 0.765, z + 0.2)))
			var bm: ArrayMesh = Items.make("bowl_item").mesh
			var bn := MultiMeshInstance3D.new()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = bm.duplicate()
			for s in mm.mesh.get_surface_count(): mm.mesh.surface_set_material(s, surface(bm.surface_get_material(s).resource_name))
			mm.instance_count = bowls.size()
			for i in bowls.size(): mm.set_instance_transform(i, bowls[i])
			bn.multimesh = mm
			g.add_child(bn)
			_many(g, _joined([[Vector3.ZERO, Vector3(0.009, 0.009, 0.27)]]), sticks, _plain(Color(0.10, 0.05, 0.03)))
			var pl := CylinderMesh.new()
			pl.top_radius = 0.17
			pl.bottom_radius = 0.10
			pl.height = 0.03
			_many(g, pl, plates, _plain(Color(0.85, 0.80, 0.70)))
			for i in 8:
				_box(g, Vector3(0, 0.90, 2.4 - i * 2.0), Vector3(0.05, 0.28, 0.05), "c_red")
				var fl := _box(g, Vector3(0, 1.075, 2.4 - i * 2.0), Vector3(0.022, 0.07, 0.022), "c_white")
				fl.material_override = _plain(Color(1.0, 0.9, 0.6), true)
			var back := []
			for i in 26: for x in [-1.15, 1.15]: back.append(Transform3D(Basis(Vector3.UP, PI / 2 if x > 0 else -PI / 2), Vector3(x, 0, 3.0 - i * 0.66)))
			_many(g, chair(), back, _plain(Color(0.30, 0.05, 0.04)))
		"shadows":
			_box(g, Vector3(0, 1.6, -2.0), Vector3(14, 5.0, 0.1), "c_cream")
			var kinds := ["vil1", "vil3", "groom", "vil0", "vil2", "vil4", "vil5"]
			for i in 7:
				var q := Person.make(kinds[i])
				g.add_child(q)
				q.name = "man%d" % i
				q.pose = "walk"
				q.speed = 0.9
				q.shadow_only()
				if i in [2, 4]:
					var u := _umbrella()
					for m in u.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
					g.add_child(u)
					u.name = "roof%d" % i
			for i in 7:
				var w: MeshInstance3D = find("walk_%d" % i).duplicate()
				g.add_child(w)
				w.name = "rat%d" % i
				w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		"doors":
			_box(g, Vector3(0, -0.02, -10), Vector3(30, 0.04, 60), "c_brown")
			for i in 7: for x in [-1.0, 1.0]:
				var z := 1.2 - i * 2.6
				_box(g, Vector3(x * 1.75, 1.35, z - 1.3), Vector3(0.3, 2.7, 1.45), "c_orange")
				_box(g, Vector3(x * 1.75, 2.50, z), Vector3(0.34, 0.36, 1.2), "wood_dark")
				_box(g, Vector3(x * 1.95, 2.95, z - 0.6), Vector3(1.2, 0.10, 2.7), "c_black", Vector3(0, 0, -x * 0.5))
				var h := Node3D.new()                              # the leaf turns on its near post
				h.name = "leaf_%d_%s" % [i, "l" if x < 0 else "r"]
				g.add_child(h)
				h.position = Vector3(x * 1.70, 0, z + 0.55)
				_box(h, Vector3(0, 1.15, -0.55), Vector3(0.07, 2.3, 1.08), "door_old")
				_box(h, Vector3(-x * 0.045, 1.35, -0.55), Vector3(0.01, 0.42, 0.42), "c_red")
			for x in [-1.0, 1.0]:                               # the last pair, across the lane
				var h := Node3D.new()
				h.name = "last_%s" % ("l" if x < 0 else "r")
				g.add_child(h)
				h.position = Vector3(x * 1.45, 0, 1.4)
				_box(h, Vector3(-x * 0.72, 1.3, 0), Vector3(1.43, 2.8, 0.09), "door_old")
				_box(h, Vector3(-x * 0.72, 1.5, 0.055), Vector3(0.6, 0.6, 0.01), "p_hy")
			_box(g, Vector3(0, 1.05, 1.52), Vector3(2.9, 0.16, 0.09), "wood_dark").name = "beam"
		"rice":
			_box(g, Vector3(0, -0.03, -15), Vector3(60, 0.04, 60), "c_black")
			var blade := SurfaceTool.new()
			blade.begin(Mesh.PRIMITIVE_TRIANGLES)
			for k in 3:
				var a := k * 2.1
				var d := Vector3(cos(a), 0, sin(a))
				var o := d * 0.03
				for v in [o - d * 0.012, o + d * 0.012, o + d * 0.09 + Vector3(0, 0.85, 0)]: blade.add_vertex(v)
				for v in [o + d * 0.08 + Vector3(0, 0.80, 0), o + d * 0.13 + Vector3(0, 1.0, 0), o + d * 0.24 + Vector3(0, 0.84, 0)]: blade.add_vertex(v)
			blade.generate_normals()
			var at := []
			for i in 11000:
				var z := -r.randf() * r.randf() * 26.0 + 1.9
				at.append(Transform3D(Basis(Vector3.UP, r.randf() * 6.3).scaled(Vector3(1.3, r.randf_range(0.8, 1.08), 1.3)), Vector3(r.randf_range(-1, 1) * (3.0 + absf(z) * 0.75), 0, z)))
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://shaders/rice.gdshader")
			_many(g, blade.commit(), at, mat).name = "field"
			g.set_meta("mat", mat)
			var moon := MeshInstance3D.new()
			var sp := SphereMesh.new()
			sp.radius = 5.0
			sp.height = 10.0
			moon.mesh = sp
			moon.material_override = _plain(Color(1.0, 0.95, 0.80), true)
			g.add_child(moon)
			moon.position = Vector3(4.5, 7.5, -45)
			for i in 9: _box(g, Vector3((i - 4) * 7.0 + r.randf_range(-2, 2), 0.6, -34), Vector3(r.randf_range(5, 9), r.randf_range(2, 4.5), 1), "c_black", Vector3(0, 0, r.randf_range(-0.12, 0.12)))
		"things":
			var u := _umbrella()
			u.name = "umbrella"
			g.add_child(u)
			var k := Items.make("mask_item")
			k.name = "mask"
			g.add_child(k)
			k.position = Vector3(10, 1.0, 0)
			var c := MeshInstance3D.new()
			c.mesh = chair()
			c.material_override = _plain(Color(0.65, 0.09, 0.05))
			c.name = "chair"
			g.add_child(c)
			c.position = Vector3(20, 0, 0)
			_box(g, Vector3(20, -0.02, 0), Vector3(9, 0.04, 9), "c_cream")
			var q := Person.make("groom")
			q.name = "groom"
			g.add_child(q)
			q.position = Vector3(30, 0, 0)
			q.stare = true
			var h := MeshInstance3D.new()
			var qm := QuadMesh.new()
			qm.size = Vector2(1.0, 1.0)
			h.mesh = qm
			h.material_override = surface("palm").duplicate()
			h.material_override.set_shader_parameter("cut", 1.0)
			h.name = "palm"
			g.add_child(h)
			h.position = Vector3(40, 1.0, 0)
	g.visible = false

func _thing(n: String) -> Node3D: return _sets.things.get_node(n)

func _scene(n: String) -> void:
	set_name = n
	var home: String = {"needle": "thread", "umbrella": "things", "bar": "doors", "mask": "things", "eyehole": "things", "ember": "incense", "chair": "things", "groom": "things", "palm": "things", "truth": "shadows"}.get(n, n)
	for k in _sets: _sets[k].visible = k == home
	var o: Vector3 = AT.get(home, Vector3.ZERO)
	match n:
		"tent":
			_air(true, 0.55)
			_light(o + Vector3(0, 2.4, -9), Color(1, 0.9, 0.8), 2.5, 14)
		"coach":
			_air(true, 0.22)
			sun.visible = false
			env.fog_depth_begin = 40.0
		"bus": _air(true, 0.6)
		"thread", "needle":
			_air(true, 0.35 if n == "thread" else 0.6)
			env.fog_depth_begin = 30.0
			env.fog_depth_end = 70.0
		"incense", "ember":
			_air(false, 0.12)
			_light(o + Vector3(0, 0.9, 1.1), Color(1.0, 0.6, 0.3), 0.0, 3.5)
			_light(o + Vector3(-1.2, 0.5, 0.9), Color(1.0, 0.5, 0.3), 0.7, 3.0)
		"feast":
			_air(false, 0.35)
			for i in 4: _light(o + Vector3(0, 1.45, 2.0 - i * 3.4), Color(1.0, 0.72, 0.42), 1.6, 4.5)
		"shadows":
			_air(false, 0.25)
			_light(o + Vector3(0, 0.9, 3.4), Color(1.0, 0.85, 0.6), 4.2, 14, true)
			for i in 7: _sets.shadows.get_node("rat%d" % i).visible = false
			for i in 7: _sets.shadows.get_node("man%d" % i).visible = true
			for i in [2, 4]: _sets.shadows.get_node("roof%d" % i).visible = true
		"truth":
			_air(false, 0.25)
			_light(o + Vector3(0, 0.12, 1.3), Color(1.0, 0.85, 0.6), 4.2, 14, true)
			for i in 7: _sets.shadows.get_node("rat%d" % i).visible = true
			for i in 7: _sets.shadows.get_node("man%d" % i).visible = false
			for i in [2, 4]: _sets.shadows.get_node("roof%d" % i).visible = false
		"doors", "bar":
			_air(true, 0.75, Color(0.88, 0.85, 0.72))
			_light(o + Vector3(0, 2.0, 3.6), Color(1, 0.95, 0.85), 1.5, 9)
		"rice":
			_air(true, 0.5, Color(0.42, 0.44, 0.34))
			env.fog_depth_begin = 14.0
		"writing":
			_air(false, 0.9)
			_light(Vector3(300 - 0.55, 0.75, -0.35), Color(1.0, 0.80, 0.55), 1.5, 2.6, true)
		"ladle":
			_air(false, 0.45)
			_light(Vector3(200 - 0.4, 1.4, 0.8), Color(1.0, 0.72, 0.42), 2.0, 3)
			for i in 5: find("rice_%d" % i).visible = true
		"whole":
			_air(true, 0.9)
			_print.set_shader_parameter("tex", load("res://art/tex/print_empty.png"))
			_light(Vector3(700, 1.4, 1.6), Color(1, 0.96, 0.88), 1.3, 5)
		"paper", "title": _air(true, 0.6)
		_:
			_air(n in ["umbrella", "chair"], 0.6 if n in ["umbrella", "chair"] else 0.55)
			var x := {"umbrella": 0.0, "mask": 10.0, "eyehole": 10.0, "chair": 20.0, "groom": 30.0, "palm": 40.0}[n] as float
			_light(o + Vector3(x + 0.8, 2.0, 1.4), Color(1, 0.94, 0.85), 1.4, 5)

func _cam(a: Vector3, b: Vector3, at_a: Vector3, at_b: Vector3, u: float, fov := 45.0, roll := 0.0) -> void:
	cam.fov = fov
	cam.look_at_from_position(a.lerp(b, u), at_a.lerp(at_b, u))
	cam.rotate_object_local(Vector3.BACK, roll)

func _ink(k: String, v: Variant) -> void: if screen: screen.set_shader_parameter(k, v)

func _process(dt: float) -> void:
	_clock += dt
	if t < 0.0:                               # the menu wall: a candle, and now and then the cat looks out
		if set_name == "menu":
			_lamps[0].light_energy = 1.5 + 0.25 * sin(_clock * 7.3) * sin(_clock * 3.1)
			_cam(Vector3(700.36, 1.22, 1.42), Vector3(700.42, 1.20, 1.36), Vector3(699.72, 1.20, 0), Vector3(699.76, 1.19, 0), 0.5 + 0.5 * sin(_clock * 0.12), 42)
			_next_look -= dt
			_print.set_shader_parameter("tex", load("res://art/tex/%s.png" % ("print_stare" if _next_look < 0.0 else "print")))
			if _next_look < -1.1: _next_look = randf_range(9, 22)
		return
	t += dt
	var m := Snd.music_time()                 # the pictures follow the music, never the other way
	if m > 0.0 and absf(m - t) > 0.05 and follow and not OS.has_feature("movie"): t = lerpf(t, m, 0.2)
	if Save.story.film_seen and Input.is_action_pressed("skip") and t > 1.0:
		_hold += dt
		if _hold > 0.7: return _finish()
	else: _hold = 0.0
	if t >= END: return _finish()
	var k := 0
	while k + 1 < CUTS.size() and t >= CUTS[k + 1][0]: k += 1
	if k != shot:
		shot = k
		_scene(CUTS[k][1])
		_ink("ink", CUTS[k][2])
		if k > 0 and CUTS[k][1] != "title": Snd.sfx("block", Vector3.INF, -3 if CUTS[k][0] < 44.0 or CUTS[k][0] > 52.9 else -12)
	hud.dot.visible = false
	var end: float = CUTS[k + 1][0] if k + 1 < CUTS.size() else END
	var s: float = t - CUTS[k][0]
	_ink("stamp", clampf(0.35 + s / 0.30, 0.0, 1.0) if s < 0.3 else 1.0)
	_ink("wood", 1.0 if k > 0 and s < 0.055 and CUTS[k][1] != "title" else 0.0)
	_words()
	_play(CUTS[k][1], s, s / (end - CUTS[k][0]), dt)
	var blow := exp(-s * 9.0) * (0.03 if k > 0 else 0.0)       # the table shakes under the block
	cam.h_offset = sin(t * 71.0) * blow
	cam.v_offset = cos(t * 63.0) * blow

func _finish() -> void:
	t = -1.0
	shot = -1
	set_name = ""
	Snd.music("", 0.4)
	over.emit()

func _words() -> void:
	var k := -1
	for i in PLATES.size(): if t >= PLATES[i][1] and t < PLATES[i][2]: k = i
	if k != _plate:
		_plate = k
		if k >= 0:
			_ink("plate", load("res://art/tex/plate_%s%s.png" % [PLATES[k][0], "_" + Lang.code if PLATES[k][3] else ""]))
			Snd.sfx("block", Vector3.INF, 3 if PLATES[k][0] == "title" else 0)
	var s: float = t - PLATES[k][1] if k >= 0 else 0.0
	_ink("plate_on", clampf(0.45 + s / 0.40, 0.0, 1.0) if k >= 0 else 0.0)
	if k >= 0 and s < 0.055 and PLATES[k][0] != "title": _ink("wood", 0.0)
	var claw := clampf((t - 66.0) / 1.25, 0.0, 1.0)
	_ink("tear", claw)
	if t > 67.5 and t - 67.5 < 0.1: Snd.beds({"mountain": 0.9}, 4.0)
	_ink("through", clampf((t - 69.6) / 4.9, 0.0, 1.0))
	if t > 71.8 and _tears == 4:
		_tears = 5
		Snd.sfx("bus_brake", Vector3.INF, 2)
	while _tears < 4 and claw * 4.6 > _tears * 0.92 + 0.02:       # one sound for every claw
		_tears += 1
		Snd.sfx("paper_tear", Vector3.INF, 4 if _tears < 4 else -3)

func _play(n: String, s: float, u: float, dt: float) -> void:
	var o: Vector3 = AT.get({"needle": "thread", "umbrella": "things", "bar": "doors", "mask": "things", "eyehole": "things", "ember": "incense", "chair": "things", "groom": "things", "palm": "things", "truth": "shadows"}.get(n, n), Vector3.ZERO)
	_ink("sweep", lerpf(-0.45, 1.45, smoothstep(0.7, 4.4, s)) if n == "paper" and s < 4.2 else -1.0)
	match n:
		"tent":
			_cam(o + Vector3(0.0, 0.30, 5.4), o + Vector3(0.05, 0.62, -1.6), o + Vector3(0, 0.62, -6), o + Vector3(0, 1.25, -12), smoothstep(-0.1, 1.1, u), 62, 0.05 * (1.0 - u))
		"coach", "bus":
			var x := lerpf(-14.0, 6.0, u) if n == "coach" else lerpf(-6.0, 3.0, u)
			var a := (x + 26.0) / 52.0 * 5.2
			var c := find("film_coach")
			c.position = Vector3(x, 0.02 + (absf(sin(t * 9.0)) * 0.04 if n == "coach" else 0.0), -(9.0 * sin(a) + 2.0))
			c.rotation.y = -PI / 2 + atan(9.0 * cos(a) * 5.2 / 52.0)
			var d := c.global_basis.z
			if n == "coach": _cam(c.position + Vector3(13, 6.5, 14), c.position + Vector3(9, 3.6, 9.5), c.position + Vector3(-1.2, -1.6, 0), c.position + Vector3(-0.6, -0.4, 0), u, 50, -0.03)
			else: _cam(c.position + d * 13.0 + Vector3(0, 1.2, 0), c.position + d * 9.0 + Vector3(0.4, 1.0, 0), c.position + Vector3(0, 1.8, 0), c.position + Vector3(0, 1.7, 0), u, 42, 0.08)
			if not _sets.has("crows"): _crows()
			_sets.crows.visible = n == "coach"
		"thread":
			var l := _way.get_baked_length()
			var q := lerpf(0.4, l - 9.0, u * u * 0.35 + u * 0.65)
			var a := _way.sample_baked(q) + Vector3(0, 0.10, 0)
			var b := _way.sample_baked(q + 3.2)
			_cam(o + a, o + a, o + b, o + b, 0.0, 66, sin(u * 5.0) * 0.12)
		"needle": _cam(o + Vector3(0.5, 1.15, 2.2), o + Vector3(0.0, 1.05, 0.35), o + Vector3(0, 1.0, 0), o + Vector3(0, 1.0, -4), u * u, 42, 0.3 * (1.0 - u))
		"incense", "ember":
			var tip: Array = _sets.incense.get_meta("tip")
			var lit := int(tip.size() * clampf(u * 1.25, 0.0, 1.0)) if n == "incense" else tip.size()
			_sets.incense.get_node("tips").multimesh.visible_instance_count = lit
			var mm: MultiMesh = _sets.incense.get_node("tips").multimesh
			for i in lit: mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * (1.0 + 0.4 * sin(t * 7.0 + i))), tip[i]))
			_lamps[0].light_energy = 0.4 + 3.0 * lit / tip.size()
			for i in 11:
				var k: Node3D = _sets.incense.get_node("smoke%d" % i)
				k.scale = Vector3(1.0 + 0.5 * sin(t * 0.9 + i), clampf(u * 2.0 - i * 0.08, 0.001, 1.0) if n == "incense" else 0.001, 1.0)
			if n == "incense": _cam(o + Vector3(-0.9, 0.72, 1.35), o + Vector3(0.55, 1.45, 1.75), o + Vector3(-0.1, 0.85, 0), o + Vector3(0, 0.85, 0), smoothstep(0, 1, u), 46)
			else: _cam(o + Vector3(0.1, 1.9, 0.6), o + Vector3(0.0, 1.35, 0.35), o + Vector3(0, 0.8, 0), o + Vector3(0, 0.8, 0), u, 50)
		"feast": _cam(o + Vector3(0.62, 1.32, 4.4), o + Vector3(0.10, 1.02, -1.4), o + Vector3(0.0, 0.80, 0.4), o + Vector3(-0.1, 0.86, -7.5), smoothstep(-0.15, 1.15, u), 52)
		"shadows":
			for i in 7:
				var q: Person = _sets.shadows.get_node("man%d" % i)
				q.position = Vector3(-3.4 + s * 0.42 + i * -0.62 + 2.6, 0, 0.55 + 0.18 * sin(i * 2.2))
				q.rotation.y = PI / 2
				if i in [2, 4]: _sets.shadows.get_node("roof%d" % i).position = q.position + Vector3(0.22, 1.15 + 0.03 * sin(t * 6.0 + i), 0.05)
			_lamps[0].position = o + Vector3(lerpf(-0.5, 0.5, u), 0.85 + 0.03 * sin(t * 8.0), 3.4)
			_lamps[0].light_energy = 4.2 + 0.4 * sin(t * 11.0) * sin(t * 5.0)
			_cam(o + Vector3(-0.9, 1.3, 3.0), o + Vector3(0.5, 1.45, 2.7), o + Vector3(-0.6, 1.7, -2), o + Vector3(0.2, 1.7, -2), u, 58)
		"truth":
			var down := smoothstep(0.05, 0.85, u)                # the lamp goes back, and what walks there is no taller than a hand
			for i in 7:
				var w: Node3D = _sets.shadows.get_node("rat%d" % i)
				w.position = Vector3(1.15 + s * 0.16 - i * 0.40, 0.01 + absf(sin(s * 9.0 + i)) * 0.012, lerpf(0.55, -1.62, down))
				w.rotation = Vector3(0, PI / 2, sin(s * 9.0 + i * 1.3) * 0.05)
			_lamps[0].position = o + Vector3(0, lerpf(0.14, 0.42, down), lerpf(1.35, 1.8, down))
			_cam(o + Vector3(-0.1, 1.45, 2.8), o + Vector3(0.1, 0.62, 0.55), o + Vector3(0, 1.55, -2), o + Vector3(0.05, 0.24, -2), smoothstep(0.0, 0.9, u), 56)
		"doors", "bar":
			for i in 7: for q in ["l", "r"]:
				var h: Node3D = _sets.doors.get_node("leaf_%d_%s" % [i, q])
				var shut := smoothstep(0.0, 0.10, s - 0.25 - (6 - i) * 0.17) if n == "doors" else 1.0
				h.rotation.y = (1.0 - shut) * 1.35 * (1.0 if q == "l" else -1.0)
			var last := smoothstep(0.0, 0.12, s - 1.50) if n == "doors" else 1.0
			for q in ["l", "r"]: _sets.doors.get_node("last_" + q).rotation.y = (1.0 - last) * 1.5 * (-1.0 if q == "l" else 1.0)
			_sets.doors.get_node("beam").visible = n == "bar"
			_sets.doors.get_node("beam").position.y = 1.05 + 1.3 * pow(1.0 - clampf(s / 0.22, 0.0, 1.0), 2.0)
			if n == "doors": _cam(o + Vector3(0.0, 1.45, 3.4), o + Vector3(0.0, 1.45, 4.4), o + Vector3(0, 1.35, -8), o + Vector3(0, 1.35, -8), u, 50)
			else: _cam(o + Vector3(0.7, 1.35, 3.1), o + Vector3(0.45, 1.25, 2.8), o + Vector3(0, 1.1, 1.4), o + Vector3(0, 1.05, 1.4), u, 45, 0.1)
		"rice":
			var z := lerpf(-13.0, 1.3, u * u * 0.6 + u * 0.4)
			var b := Vector3(sin(u * 7.0) * 0.8 * (1.0 - u), 0, z)
			(_sets.rice.get_meta("mat") as ShaderMaterial).set_shader_parameter("beast", o + b)
			_cam(o + Vector3(-0.4, 3.1, 4.6), o + Vector3(0.0, 1.75, 3.6), o + Vector3(0.6, 1.6, -9), o + Vector3(0.0, 0.7, -1.0), smoothstep(0.0, 1.0, u), 50)
		"umbrella":
			var un := _thing("umbrella")
			var w := 0.10 + 0.95 * (1.0 - pow(1.0 - clampf(s / 0.45, 0.0, 1.0), 3.0))
			un.scale = Vector3(w, 1.0 + 0.5 * (1.0 - w), w)
			un.rotation.y = t * 1.6
			_cam(o + Vector3(0.35, 2.7, 1.3), o + Vector3(0.1, 2.3, 0.8), o + Vector3(0, 0.8, 0), o + Vector3(0, 0.8, 0), u, 42)
		"writing":
			var h := find("old_hand")
			for a in _strokes:
				var k := find("stroke_%d" % a[0])
				k.visible = s > a[1] + 0.02
				if s >= a[1] - 0.05 and s <= a[2] + 0.04:
					var b: AABB = k.global_transform * k.get_aabb()
					var f := clampf((s - a[1]) / (a[2] - a[1]), 0.0, 1.0)
					h.position = h.position.lerp(Vector3(lerpf(b.position.x, b.end.x, f), 0.055, lerpf(b.position.z, b.end.z, f)) - Vector3(0.033, -0.032, 0.095), minf(1.0, dt * 26.0))
			_cam(Vector3(300.0, 0.95, 0.30), Vector3(300.0, 0.80, 0.24), Vector3(300.02, 0.05, 0.0), Vector3(300.03, 0.05, 0.02), u, 40)
		"mask":
			_thing("mask").rotation.y = lerpf(PI, 0.0, smoothstep(0.0, 0.5, u))
			_cam(o + Vector3(10, 1.22, 1.1), o + Vector3(10, 1.18, 0.85), o + Vector3(10, 1.17, 0), o + Vector3(10, 1.17, 0), u, 36)
		"eyehole":
			_thing("mask").rotation.y = 0.0
			_cam(o + Vector3(9.98, 1.20, 0.7), o + Vector3(9.96, 1.20, 0.42), o + Vector3(9.94, 1.20, 0), o + Vector3(9.94, 1.20, 0), u * u, 34)
		"ladle":
			find("ladle").position = Vector3(200.0 + 0.13, 0.98 + 0.16 * absf(u - 0.4), 0.25)
			find("ladle").rotation.z = -0.8 * smoothstep(0.1, 0.5, u)
			_cam(Vector3(200.35, 1.15, 0.85), Vector3(200.25, 1.05, 0.72), Vector3(200, 0.86, 0.2), Vector3(200, 0.86, 0.2), u, 40)
		"chair":
			var c := _thing("chair")
			var f := clampf(s / 0.42, 0.0, 1.0)
			c.rotation.x = -PI / 2 * f * f
			c.position.y = 0.21 * f
			_cam(o + Vector3(21.3, 0.75, 1.3), o + Vector3(21.2, 0.6, 1.2), o + Vector3(20, 0.35, 0), o + Vector3(20, 0.3, -0.2), u, 42, -0.12)
		"groom": _cam(o + Vector3(30, 1.52, 1.15), o + Vector3(30, 1.55, 0.70), o + Vector3(30, 1.52, 0), o + Vector3(30, 1.55, 0), u, 34)
		"palm":
			var h := _thing("palm")
			h.position.z = lerpf(-1.4, 0.45, smoothstep(0.0, 0.35, u))
			h.rotation.z = 0.25
			_cam(o + Vector3(40, 1.0, 1.25), o + Vector3(40, 1.0, 1.25), o + Vector3(40, 1.0, 0), o + Vector3(40, 1.0, 0), 0.0, 44)
		"whole": _cam(Vector3(699.62, 1.40, 0.55), Vector3(700.0, 1.20, 1.17), Vector3(699.62, 1.38, 0), Vector3(700.0, 1.20, 0), smoothstep(-0.1, 0.75, u), 42)

func _crows() -> void:                                 ## men of straw in red coats, along the road the bus takes
	var g := Node3D.new()
	add_child(g)
	_sets.crows = g
	for i in 9:
		var x := -12.0 + i * 3.1
		var a := (x + 26.0) / 52.0 * 5.2
		var c := Node3D.new()
		g.add_child(c)
		c.position = Vector3(x + 3.0, 0.4, -(9.0 * sin(a) + 2.0) + (5.2 if i % 2 else 7.4))
		c.rotation.y = i * 0.9
		_box(c, Vector3(0, 1.4, 0), Vector3(0.08, 3.4, 0.08), "c_black")
		_box(c, Vector3(0, 2.3, 0), Vector3(1.9, 0.08, 0.08), "c_black")
		_box(c, Vector3(0, 1.75, 0), Vector3(0.75, 1.2, 0.18), "c_red")
		_box(c, Vector3(-0.62, 2.15, 0), Vector3(0.6, 0.36, 0.14), "c_red")
		_box(c, Vector3(0.62, 2.15, 0), Vector3(0.6, 0.36, 0.14), "c_red")
		_box(c, Vector3(0, 2.75, 0), Vector3(0.34, 0.40, 0.30), "c_cream")
