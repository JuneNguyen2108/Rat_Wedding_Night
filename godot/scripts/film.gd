class_name Film extends Place
## The opening film, "Fourteen lines": 120 seconds. Seven couplets of luc bat; every line has its own picture, printed in its own inks.
## The red silk thread runs through all of it. Set 7 of the model is also the wall behind the main menu.
signal over
const END := 120.0
## [from, set, ink, palette]: the pictures. Cut to the music, tools/score.py film().
const CUTS := [[0.0, "paper", 5, "son"], [4.5, "wrist", 4, "hoe"], [10.0, "thread", 4, "cham"], [16.0, "coach", 4, "la"], [21.5, "road", 3, "son"], [25.0, "photo", 4, "son"], [34.0, "gifts_a", 4, "son"], [39.0, "gifts_b", 4, "son"],
	[44.0, "feast", 2, "son"], [49.0, "bowl", 4, "xam"], [53.0, "rice", 3, "hoe"], [59.0, "eyes", 4, "dem"], [65.0, "shadows", 2, "son"], [70.5, "truth", 2, "tim"],
	[76.0, "needle", 4, "cham"], [77.2, "umbrella", 4, "hoe"], [78.4, "writing", 4, "son"], [79.6, "bar", 4, "la"], [80.2, "mask", 4, "dem"], [80.8, "ember", 4, "son"], [81.4, "ladle", 4, "cham"], [82.0, "eyehole", 4, "son"], [82.6, "bus", 4, "hoe"], [83.2, "chair", 4, "tim"], [83.8, "groom", 4, "dem"], [84.4, "palm", 4, "son"],
	[85.0, "doors", 3, "son"], [90.0, "whole", 4, "son"], [95.5, "corner", 4, "son"], [101.0, "title", 5, "son"]]
## inks of each palette: paper, red, yellow, green, the black block
const INKS := {"son": [Color(0.90, 0.82, 0.64), Color(0.66, 0.11, 0.07), Color(0.89, 0.62, 0.16), Color(0.20, 0.36, 0.20), Color(0.13, 0.08, 0.07)],
	"hoe": [Color(0.93, 0.74, 0.34), Color(0.70, 0.13, 0.06), Color(0.96, 0.86, 0.60), Color(0.45, 0.22, 0.08), Color(0.17, 0.08, 0.05)],
	"la": [Color(0.86, 0.84, 0.66), Color(0.72, 0.16, 0.08), Color(0.62, 0.70, 0.42), Color(0.14, 0.34, 0.26), Color(0.05, 0.13, 0.12)],
	"cham": [Color(0.74, 0.80, 0.78), Color(0.72, 0.12, 0.08), Color(0.46, 0.60, 0.66), Color(0.14, 0.26, 0.46), Color(0.05, 0.08, 0.20)],
	"xam": [Color(0.80, 0.80, 0.74), Color(0.62, 0.12, 0.09), Color(0.62, 0.66, 0.64), Color(0.32, 0.38, 0.42), Color(0.10, 0.11, 0.14)],
	"tim": [Color(0.88, 0.72, 0.62), Color(0.42, 0.10, 0.24), Color(0.82, 0.48, 0.34), Color(0.30, 0.16, 0.34), Color(0.12, 0.05, 0.13)],
	"dem": [Color(0.62, 0.72, 0.74), Color(0.70, 0.12, 0.09), Color(0.92, 0.72, 0.22), Color(0.10, 0.20, 0.36), Color(0.03, 0.05, 0.12)]}
## [plate, blow, gone, own words for each language]
const PLATES := [["by", 21.8, 25.0, true], ["direct", 86.9, 90.0, true], ["title", 102.0, 121.0, false]]
## the line, from, to
const VERSE := [[5.3, 10.0], [10.7, 16.0], [16.6, 21.5], [25.6, 31.2], [34.4, 39.0], [39.4, 44.0], [44.6, 49.0], [49.5, 53.0], [53.8, 59.0], [59.8, 65.0], [65.6, 70.5], [71.2, 76.0], [90.8, 95.5], [96.4, 101.0]]
const HOME := {"needle": "thread", "umbrella": "things", "bar": "doors", "mask": "things", "eyehole": "things", "ember": "incense", "chair": "things", "groom": "things", "palm": "things", "truth": "shadows", "bowl": "feast", "gifts_a": "gifts", "gifts_b": "gifts", "title": "beyond"}
const SETS := ["wrist", "thread", "photo", "gifts", "incense", "feast", "eyes", "shadows", "doors", "rice", "things", "beyond"]
var _line := -1
var _shown := 0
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
	for n in SETS: _build(n)        # all of it before the first picture, so no cut stumbles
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
const AT := {"wrist": Vector3(1000, 0, 0), "photo": Vector3(1800, 0, 0), "gifts": Vector3(1900, 0, 0), "eyes": Vector3(2000, 0, 0), "beyond": Vector3(2100, 0, 0), "thread": Vector3(1100, 0, 0), "incense": Vector3(1200, 0, 0), "feast": Vector3(1300, 0, 0), "shadows": Vector3(1400, 0, 0), "doors": Vector3(1500, 0, 0), "rice": Vector3(1600, 0, 0), "things": Vector3(1700, 0, 0)}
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
## A body along a path: [[middle, half width, half height], ...]
func _body(to: Node3D, ring: Array, c: Color, sides := 10, glow := false) -> MeshInstance3D:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := []
	for i in ring.size():
		var d: Vector3 = (ring[mini(i + 1, ring.size() - 1)][0] - ring[maxi(i - 1, 0)][0]).normalized()
		var side := Vector3(0, 0, 1).cross(d).normalized() if absf(d.z) < 0.9 else Vector3.RIGHT
		var up := d.cross(side).normalized()
		var p := []
		for k in sides: p.append(ring[i][0] + up * cos(k * TAU / sides) * ring[i][1] + side * sin(k * TAU / sides) * ring[i][2])
		pts.append(p)
	for i in ring.size() - 1: for k in sides:
		var q := (k + 1) % sides
		for v in [pts[i][k], pts[i][q], pts[i + 1][q], pts[i][k], pts[i + 1][q], pts[i + 1][k]]: s.add_vertex(v)
	for e in [0, ring.size() - 1]: for k in sides - 2: for v in [pts[e][0], pts[e][k + 1], pts[e][k + 2]]: s.add_vertex(v)
	s.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = s.commit()
	m.material_override = _plain(c, glow)
	to.add_child(m)
	return m
func _ball(to: Node3D, at: Vector3, size: Vector3, c: Color, glow := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := SphereMesh.new()
	b.radial_segments = 14
	b.rings = 8
	m.mesh = b
	m.scale = size
	m.material_override = _plain(c, glow)
	to.add_child(m)
	m.position = at
	return m
func _block(to: Node3D, at: Vector3, size: Vector3, c: Color, turned := Vector3.ZERO) -> MeshInstance3D:
	var m := _box(to, at, size, "c_black", turned)
	m.material_override = _plain(c)
	return m
func _fin(to: Node3D, p: Array, c: Color) -> MeshInstance3D:              ## a flat shape, a fan from its first point
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, p.size() - 1): for v in [p[0], p[i], p[i + 1]]: s.add_vertex(v)
	s.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = s.commit()
	m.material_override = _plain(c)
	to.add_child(m)
	return m
const SILK := Color(0.85, 0.02, 0.02)
static func gone_at(i: int) -> float: return 1.3 + 5.4 * pow(i / 98.0, 0.45)      ## tools/score.py uses the same times
func _thread(to: Node3D, p: Array, w := 0.006) -> MeshInstance3D:
	var c := _curve(p)
	var l := c.get_baked_length()
	var ring := []
	for i in 61: ring.append([c.sample_baked(l * i / 60.0), w, w])
	var m := _body(to, ring, SILK, 5, true)
	(m.material_override as StandardMaterial3D).disable_fog = true
	return m
func _carp() -> Node3D:
	var g := Node3D.new()
	var ring := []
	for q in [[-0.46, 0.015, 0.01], [-0.42, 0.06, 0.045], [-0.34, 0.105, 0.07], [-0.20, 0.145, 0.09], [0.0, 0.15, 0.09], [0.18, 0.11, 0.065], [0.32, 0.060, 0.035], [0.42, 0.040, 0.02]]: ring.append([Vector3(q[0], 0.06 * sin(q[0] * 3.4), 0), q[1], q[2]])
	_body(g, ring, Color(0.62, 0.10, 0.05), 12)
	var gold := Color(0.70, 0.44, 0.10)
	var web := Color(0.42, 0.10, 0.04)
	for i in 7: for k in 4:                                               # scales
		var x := -0.24 + i * 0.082 + (0.04 if k % 2 else 0.0)
		var y := -0.075 + k * 0.052
		if absf(y) > 0.12 - maxf(0.0, x) * 0.24: continue
		_ball(g, Vector3(x, y + 0.06 * sin(x * 3.4), (0.092 - maxf(0.0, x) * 0.13) * sqrt(maxf(0.0, 1.0 - pow(y / 0.15, 2.0))) + 0.004), Vector3(0.066, 0.052, 0.016), gold)
	_fin(g, [Vector3(0.40, 0.06, 0), Vector3(0.66, 0.26, 0.01), Vector3(0.58, 0.07, 0), Vector3(0.68, -0.10, 0.01)], web)
	_fin(g, [Vector3(-0.10, 0.12, 0), Vector3(0.02, 0.30, 0), Vector3(0.20, 0.22, 0), Vector3(0.24, 0.12, 0)], web)
	_fin(g, [Vector3(-0.22, -0.14, 0.05), Vector3(-0.06, -0.30, 0.09), Vector3(0.0, -0.13, 0.05)], web)
	_ball(g, Vector3(-0.37, 0.0, 0.060), Vector3(0.055, 0.055, 0.03), Color(0.95, 0.92, 0.8))
	_ball(g, Vector3(-0.375, 0.0, 0.075), Vector3(0.026, 0.026, 0.02), Color(0.02, 0.02, 0.02))
	for y in [-0.10, -0.13]: _body(g, [[Vector3(-0.45, -0.07, 0.02), 0.006, 0.006], [Vector3(-0.51, y - 0.02, 0.03), 0.005, 0.005], [Vector3(-0.54, y - 0.08, 0.03), 0.002, 0.002]], web, 5)
	return g
func _cock() -> Node3D:
	var g := Node3D.new()
	var rust := Color(0.50, 0.17, 0.05)
	_body(g, [[Vector3(0.30, 0.52, 0), 0.02, 0.02], [Vector3(0.20, 0.47, 0), 0.12, 0.08], [Vector3(0.02, 0.42, 0), 0.17, 0.13], [Vector3(-0.14, 0.46, 0), 0.15, 0.11], [Vector3(-0.22, 0.60, 0), 0.085, 0.07], [Vector3(-0.23, 0.76, 0), 0.055, 0.045], [Vector3(-0.27, 0.84, 0), 0.05, 0.045], [Vector3(-0.33, 0.85, 0), 0.02, 0.02]], rust, 10)
	for i in 9:                                                          # the collar
		var a := i * 0.36 - 1.4
		_fin(g, [Vector3(-0.23, 0.74, 0.04), Vector3(-0.20 + 0.13 * sin(a), 0.50 - 0.03 * cos(a), 0.12), Vector3(-0.165 + 0.13 * sin(a), 0.53, 0.12)], Color(0.80, 0.52, 0.12))
	for i in 7:                                                          # the tail, one long feather after another
		var h := 0.16 + i * 0.075
		var l := 0.42 - absf(i - 3.0) * 0.035
		var p := [Vector3(0.22, 0.50, 0.01 * i)]
		for k in 7: p.append(Vector3(0.22 + l * sin(k / 6.0 * 1.9), 0.50 + h * sin(k / 6.0 * 2.3) + 0.018 * k, 0.01 * i))
		for k in 7: p.append(Vector3(0.22 + l * 0.86 * sin((6 - k) / 6.0 * 1.9), 0.47 + h * 0.80 * sin((6 - k) / 6.0 * 2.3) + 0.010 * (6 - k), 0.01 * i))
		_ribbon(g, p, Color(0.05, 0.16, 0.12) if i % 2 else Color(0.10, 0.28, 0.16))
	_fin(g, [Vector3(-0.10, 0.52, 0.135), Vector3(0.24, 0.50, 0.10), Vector3(0.18, 0.36, 0.13), Vector3(0.0, 0.34, 0.15), Vector3(-0.10, 0.40, 0.14)], Color(0.10, 0.22, 0.14))
	for i in 4: _fin(g, [Vector3(-0.32 + i * 0.034, 0.87, 0), Vector3(-0.305 + i * 0.034, 0.96 - 0.012 * absf(i - 1.0), 0), Vector3(-0.27 + i * 0.034, 0.87, 0)], Color(0.80, 0.03, 0.03))
	_fin(g, [Vector3(-0.31, 0.82, 0.02), Vector3(-0.335, 0.73, 0.02), Vector3(-0.28, 0.75, 0.02)], Color(0.80, 0.03, 0.03))
	_fin(g, [Vector3(-0.32, 0.87, 0), Vector3(-0.41, 0.835, 0), Vector3(-0.32, 0.825, 0)], Color(0.80, 0.55, 0.16))
	_ball(g, Vector3(-0.29, 0.855, 0.04), Vector3(0.028, 0.028, 0.02), Color(0.95, 0.9, 0.7))
	for x in [-0.05, 0.08]:
		_block(g, Vector3(x, 0.16, 0.02), Vector3(0.026, 0.30, 0.026), Color(0.40, 0.20, 0.05))
		for k in 3: _block(g, Vector3(x - 0.05, 0.012, 0.02 + (k - 1) * 0.03), Vector3(0.10, 0.020, 0.020), Color(0.40, 0.20, 0.05), Vector3(0, (k - 1) * 0.4, 0))
	_thread(g, [Vector3(-0.05, 0.10, 0.04), Vector3(0.02, 0.13, 0.05), Vector3(0.08, 0.10, 0.04), Vector3(0.20, 0.02, 0.06), Vector3(0.55, 0.01, 0.10)], 0.008)      # tied by the feet
	return g
func _ribbon(to: Node3D, p: Array, c: Color) -> void:                  ## outline out and back, as strips
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := p.size()
	for i in n / 2 - 1: for v in [p[i], p[i + 1], p[n - 1 - i], p[i + 1], p[n - 2 - i], p[n - 1 - i]]: s.add_vertex(v)
	s.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = s.commit()
	m.material_override = _plain(c)
	to.add_child(m)
func _cat(paw := false) -> Node3D:                                     ## sits; the head is a node of its own
	var g := Node3D.new()
	var k := Color(0.025, 0.022, 0.03)
	_body(g, [[Vector3(0, 0.0, 0), 0.15, 0.16], [Vector3(0, 0.12, 0), 0.16, 0.17], [Vector3(0, 0.28, 0), 0.115, 0.12], [Vector3(0, 0.42, 0.02), 0.08, 0.085], [Vector3(0, 0.48, 0.03), 0.05, 0.05]], k, 10)
	for x in [-0.06, 0.06]:
		if paw and x > 0: _body(g, [[Vector3(x, 0.30, 0.10), 0.035, 0.035], [Vector3(x + 0.03, 0.34, 0.22), 0.03, 0.03], [Vector3(x + 0.04, 0.44, 0.27), 0.036, 0.036], [Vector3(x + 0.04, 0.49, 0.27), 0.02, 0.02]], k, 8)
		else: _body(g, [[Vector3(x, 0.30, 0.10), 0.035, 0.035], [Vector3(x, 0.02, 0.15), 0.032, 0.032], [Vector3(x, 0.0, 0.20), 0.03, 0.03]], k, 8)
	_body(g, [[Vector3(0.12, 0.03, -0.08), 0.03, 0.03], [Vector3(0.28, 0.02, 0.0), 0.028, 0.028], [Vector3(0.30, 0.02, 0.16), 0.024, 0.024], [Vector3(0.18, 0.02, 0.24), 0.016, 0.016]], k, 7)
	var h := Node3D.new()
	h.name = "head"
	g.add_child(h)
	h.position = Vector3(0, 0.54, 0.05)
	_ball(h, Vector3.ZERO, Vector3(0.21, 0.18, 0.18), k)
	for x in [-1.0, 1.0]:
		_body(h, [[Vector3(x * 0.062, 0.05, 0), 0.040, 0.02], [Vector3(x * 0.082, 0.15, 0), 0.004, 0.004]], k, 6)
		_ball(h, Vector3(x * 0.045, 0.012, 0.083), Vector3(0.042, 0.032, 0.02), Color(0.95, 0.78, 0.20), true).name = "eye%d" % (x + 1)
		_block(h, Vector3(x * 0.045, 0.012, 0.094), Vector3(0.007, 0.030, 0.004), Color(0, 0, 0))
	return g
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
		"wrist":
			_block(g, Vector3(0, -0.12, 0), Vector3(6, 0.02, 6), Color(0.95, 0.88, 0.70))
			var h: Node3D = find("pull_hand").duplicate()
			g.add_child(h)
			h.name = "hand"
			h.transform = Transform3D(Basis(Vector3.UP, 0.5), Vector3(0, 0.02, 0))
			for i in 7:
				var t_ := TorusMesh.new()
				t_.inner_radius = 0.033
				t_.outer_radius = 0.049
				t_.rings = 20
				t_.ring_segments = 5
				var m := MeshInstance3D.new()
				m.mesh = t_
				m.material_override = _plain(SILK, true)
				m.name = "loop%d" % i
				h.add_child(m)
				m.position = Vector3(0.004 + i * 0.0008, -0.012 - i * 0.0045, 0.030 + i * 0.011)
				m.rotation = Vector3(PI / 2 + 0.36, 0.05 * sin(i * 2.0), 0.05 * cos(i * 1.7))
			for i in 9:                                                   # it is wound by nobody: the free end goes round by itself
				var a := i * TAU / 9.0
				_thread(g, [Vector3(0.0, 0.03, 0.05), Vector3(0.10 * cos(a), 0.05 + 0.05 * absf(sin(a)), 0.05 + 0.06 * sin(a)), Vector3(0.35, 0.10 + 0.04 * sin(a), -0.10), Vector3(0.75, 0.06, -0.42), Vector3(1.6, 0.02, -0.9)], 0.0085).name = "end%d" % i
		"photo":
			_block(g, Vector3(0, -0.03, 0), Vector3(3, 0.06, 1.4), Color(0.30, 0.13, 0.06))
			_box(g, Vector3(0, 1.0, -0.62), Vector3(4, 2.4, 0.04), "village_wall")
			_block(g, Vector3(0, 0.60, -0.34), Vector3(1.74, 1.18, 0.03), Color(0.34, 0.06, 0.03))
			_block(g, Vector3(0, 0.60, -0.32), Vector3(1.62, 1.06, 0.01), Color(0.92, 0.85, 0.68))
			_block(g, Vector3(0, 1.00, -0.313), Vector3(1.50, 0.10, 0.002), Color(0.40, 0.16, 0.08))                      # the communal house behind them
			_fin(g, [Vector3(-0.78, 1.04, -0.312), Vector3(-0.62, 1.11, -0.312), Vector3(0.62, 1.11, -0.312), Vector3(0.78, 1.04, -0.312)], Color(0.16, 0.10, 0.08))
			var order := []
			for i in 100:                                                 # a hundred people live in the village
				var row := i / 20
				var me := i == 90
				var p := Node3D.new()
				p.name = "kin%d" % i
				var tr := Node3D.new()
				tr.name = "trace%d" % i
				for q in [tr, p]:
					g.add_child(q)
					q.position = Vector3((i % 20 - 9.5) * 0.077 + (0.038 if row % 2 else -0.0) + r.randf_range(-0.006, 0.006) if q == tr else tr.position.x, 0.70 - row * 0.135 + (r.randf_range(-0.012, 0.012) if q == tr else 0.0), -0.310 + row * 0.006)
					if q == p: q.position.y = tr.position.y
					q.scale = Vector3.ONE * (0.62 if not me else 0.70)
				var cloth: Color = [Color(0.12, 0.10, 0.10), Color(0.14, 0.24, 0.16), Color(0.50, 0.16, 0.08), Color(0.30, 0.22, 0.08), Color(0.10, 0.20, 0.32), Color(0.36, 0.20, 0.10)][r.randi() % 6]
				if me: cloth = Color(0.09, 0.15, 0.27)
				var body := []
				for q in [[-0.085, 0.0], [-0.095, 0.20], [-0.05, 0.285], [0.05, 0.285], [0.095, 0.20], [0.085, 0.0]]: body.append(Vector3(q[0], q[1], 0))
				var pale := Color(0.60, 0.46, 0.26)
				_fin(tr, body, pale)
				_ball(tr, Vector3(0, 0.37, 0), Vector3(0.112, 0.145, 0.002), pale)
				_fin(p, body, cloth).position.z = 0.002
				var h := Node3D.new()
				h.name = "face"
				p.add_child(h)
				_ball(h, Vector3(0, 0.365, 0.003), Vector3(0.105, 0.13, 0.004), Color(0.80, 0.55, 0.36))
				_ball(h, Vector3(0, 0.408, 0.004), Vector3(0.112, 0.066, 0.004), Color(0.05, 0.04, 0.04) if me or r.randf() > 0.22 else Color(0.60, 0.58, 0.52))
				for x in [-0.022, 0.022]: _ball(h, Vector3(x, 0.360, 0.007), Vector3(0.015, 0.012, 0.002), Color(0.03, 0.02, 0.02))
				_block(h, Vector3(0, 0.328, 0.007), Vector3(0.028, 0.006, 0.001), Color(0.45, 0.08, 0.06))
				if me:                                                    # his other form
					var w := Node3D.new()
					w.name = "other"
					p.add_child(w)
					for x in [-1.0, 1.0]:
						_ball(w, Vector3(x * 0.062, 0.445, 0.004), Vector3(0.082, 0.082, 0.004), Color(0.02, 0.02, 0.025))
						_ball(w, Vector3(x * 0.062, 0.445, 0.006), Vector3(0.050, 0.050, 0.004), Color(0.72, 0.16, 0.10))
					_fin(w, [Vector3(0, 0.262, 0.008), Vector3(0.030, 0.30, 0.008), Vector3(0.066, 0.375, 0.008), Vector3(0.045, 0.43, 0.008), Vector3(-0.045, 0.43, 0.008), Vector3(-0.066, 0.375, 0.008), Vector3(-0.030, 0.30, 0.008)], Color(0.02, 0.02, 0.025))
					for x in [-1.0, 1.0]:
						_ball(w, Vector3(x * 0.030, 0.375, 0.012), Vector3(0.024, 0.024, 0.003), Color(0.92, 0.70, 0.18), true)
						_ball(w, Vector3(x * 0.030, 0.375, 0.014), Vector3(0.009, 0.018, 0.002), Color(0, 0, 0), true)
						for k in 3: _block(w, Vector3(x * 0.055, 0.287 + k * 0.010, 0.012), Vector3(0.075, 0.0022, 0.001), Color(0.05, 0.04, 0.04), Vector3(0, 0, x * (k - 1) * 0.22))
					_ball(w, Vector3(0, 0.268, 0.012), Vector3(0.020, 0.016, 0.004), Color(0.72, 0.16, 0.10))
				else: order.append(i)
			for i in order.size():
				var k := r.randi_range(i, order.size() - 1)
				var x: int = order[i]
				order[i] = order[k]
				order[k] = x
			g.set_meta("order", order)
			_body(g, [[Vector3(0.70, 0.0, 0.10), 0.10, 0.10], [Vector3(0.70, 0.03, 0.10), 0.09, 0.09], [Vector3(0.70, 0.07, 0.10), 0.03, 0.03], [Vector3(0.70, 0.12, 0.10), 0.075, 0.075], [Vector3(0.70, 0.17, 0.10), 0.07, 0.07], [Vector3(0.70, 0.19, 0.10), 0.035, 0.035]], Color(0.12, 0.30, 0.24), 12)
			var gl := _body(g, [[Vector3(0.70, 0.19, 0.10), 0.030, 0.030], [Vector3(0.70, 0.26, 0.10), 0.058, 0.058], [Vector3(0.70, 0.34, 0.10), 0.034, 0.034], [Vector3(0.70, 0.44, 0.10), 0.026, 0.026]], Color(0.98, 0.88, 0.60), 12, true)
			gl.name = "glow"
			var fl := _body(g, [[Vector3(0.70, 0.20, 0.162), 0.012, 0.004], [Vector3(0.70, 0.235, 0.162), 0.020, 0.004], [Vector3(0.70, 0.30, 0.162), 0.002, 0.002]], Color(0.90, 0.12, 0.02), 7, true)
			fl.name = "flame"
			for i in 5: _ball(g, Vector3(-0.62 + i * 0.012, 0.02, 0.10 + i * 0.03), Vector3(0.02, 0.012, 0.04), Color(0.10, 0.07, 0.06), true)           # droppings: something else lives here now
			_thread(g, [Vector3(-1.4, 0.01, 0.30), Vector3(-0.7, 0.01, 0.22), Vector3(-0.2, 0.01, 0.34), Vector3(0.3, 0.01, 0.20), Vector3(0.70, 0.02, 0.17), Vector3(0.75, 0.05, 0.04), Vector3(1.5, 0.01, -0.1)], 0.006)
		"gifts":
			for k in 2:                                                   # two sheets of three
				var x := k * 6.0
				_block(g, Vector3(x, 0.7, -1.2), Vector3(5.6, 4.0, 0.04), Color(1, 1, 1))
			var c1 := _carp()
			var c2 := _carp()
			for q in [[c1, "carp1", 0.98, 0.35], [c2, "carp2", 0.38, PI + 0.35]]:
				g.add_child(q[0])
				q[0].name = q[1]
				q[0].position = Vector3(-0.90, q[2], 0)
				q[0].rotation.z = q[3]
				q[0].scale = Vector3.ONE * 0.66
			for i in 5: _body(g, [[Vector3(-1.28, 0.14 + i * 0.022, -0.1), 0.004, 0.004], [Vector3(-1.03, 0.16 + i * 0.022, -0.1), 0.008, 0.008], [Vector3(-0.78, 0.13 + i * 0.022, -0.1), 0.008, 0.008], [Vector3(-0.52, 0.16 + i * 0.022, -0.1), 0.004, 0.004]], Color(0.14, 0.28, 0.36), 5)
			var ck := _cock()
			g.add_child(ck)
			ck.name = "cock"
			ck.position = Vector3(-0.02, 0.24, 0)
			ck.scale = Vector3.ONE * 0.76
			for i in 2:
				_block(g, Vector3(0.90 + i * 0.16, 0.72, 0), Vector3(0.022, 0.95, 0.022), Color(0.62, 0.10, 0.05), Vector3(0, 0, 0.05 - i * 0.10))
				_ball(g, Vector3(0.876 + i * 0.208, 1.20, 0), Vector3(0.05, 0.07, 0.05), Color(1.0, 0.75, 0.3), true).name = "tip%d" % i
				var ring := []
				for q in 22: ring.append([Vector3(0.876 + i * 0.208 + sin(q * 0.55 + i * 2.0) * 0.008 * q, 1.24 + q * 0.022, -0.05), 0.010 + 0.0006 * q, 0.004])
				_body(g, ring, Color(0.30, 0.36, 0.40), 5)
			_body(g, [[Vector3(0.98, 0.02, 0), 0.12, 0.12], [Vector3(0.98, 0.08, 0), 0.10, 0.10], [Vector3(0.98, 0.16, 0), 0.24, 0.20], [Vector3(0.98, 0.32, 0), 0.26, 0.22], [Vector3(0.98, 0.36, 0), 0.22, 0.18]], Color(0.18, 0.34, 0.42), 14)
			var um := _umbrella()
			g.add_child(um)
			um.name = "parasol"
			um.position = Vector3(5.10, 0.16, 0)
			um.scale = Vector3(0.54, 1.10, 0.54)
			for i in 12: _block(g, Vector3(5.10 + 0.33 * sin(i * TAU / 12), 0.90, 0.33 * cos(i * TAU / 12)), Vector3(0.016, 0.14, 0.016), Color(0.40, 0.20, 0.05))
			for i in 5: _ball(g, Vector3(4.92 + i * 0.09, 0.72 - (i * 37 % 5) * 0.10, 0.25), Vector3(0.026, 0.055, 0.02), Color(0.80, 0.03, 0.03)).name = "drop%d" % i                 # the ink is mixed with something
			var kn := Node3D.new()
			g.add_child(kn)
			kn.name = "ken"
			kn.position = Vector3(6.0, 0.92, 0.1)
			kn.rotation.z = -0.75
			_body(kn, [[Vector3(-0.42, 0, 0), 0.008, 0.008], [Vector3(-0.34, 0, 0), 0.03, 0.03], [Vector3(-0.32, 0, 0), 0.018, 0.018], [Vector3(0.12, 0, 0), 0.032, 0.032]], Color(0.30, 0.12, 0.05), 10)
			_body(kn, [[Vector3(0.12, 0, 0), 0.034, 0.034], [Vector3(0.24, 0, 0), 0.06, 0.06], [Vector3(0.34, 0, 0), 0.13, 0.13], [Vector3(0.36, 0, 0), 0.14, 0.14]], Color(0.64, 0.42, 0.10), 14)
			for i in 6: _ball(kn, Vector3(-0.24 + i * 0.055, 0, 0.026), Vector3(0.018, 0.018, 0.01), Color(0.03, 0.02, 0.02))
			_body(g, [[Vector3(5.98, 0.08, 0), 0.20, 0.20], [Vector3(5.98, 0.16, 0), 0.25, 0.25], [Vector3(5.98, 0.34, 0), 0.25, 0.25], [Vector3(5.98, 0.42, 0), 0.20, 0.20]], Color(0.60, 0.09, 0.05), 16)
			_body(g, [[Vector3(5.98, 0.42, 0), 0.20, 0.20], [Vector3(5.98, 0.43, 0), 0.19, 0.19]], Color(0.92, 0.84, 0.64), 16)
			for i in 9: _ball(g, Vector3(5.98 + 0.235 * sin(i * 0.36 - 1.44), 0.385, 0.235 * cos(i * 0.36 - 1.44)), Vector3(0.022, 0.022, 0.022), Color(0.64, 0.42, 0.10))
			for x in [-1.0, 1.0]:                                         # a pair, seen from behind; the thread ties them, and neither has feet
				var p := Node3D.new()
				g.add_child(p)
				p.name = "soul%d" % (x + 1)
				p.position = Vector3(6.98 + x * 0.15, 0.24, 0)
				_body(p, [[Vector3(0.02 * x, 0.0, 0), 0.02, 0.02], [Vector3(0, 0.10, 0), 0.10, 0.07], [Vector3(0, 0.34, 0), 0.115, 0.08], [Vector3(0, 0.56, 0), 0.10, 0.07], [Vector3(0, 0.62, 0), 0.035, 0.035]], Color(0.14, 0.24, 0.40) if x < 0 else Color(0.62, 0.09, 0.05), 10)
				_ball(p, Vector3(0, 0.70, 0), Vector3(0.14, 0.17, 0.14), Color(0.05, 0.04, 0.04))
				if x < 0: _body(p, [[Vector3(0, 0.74, 0), 0.085, 0.085], [Vector3(0, 0.79, 0), 0.085, 0.085]], Color(0.10, 0.10, 0.22), 10)
				else: _body(p, [[Vector3(0, 0.71, 0), 0.10, 0.10], [Vector3(0, 0.75, 0), 0.10, 0.10]], Color(0.80, 0.55, 0.16), 12)
			_thread(g, [Vector3(6.86, 0.52, 0.10), Vector3(6.93, 0.44, 0.12), Vector3(7.02, 0.46, 0.12), Vector3(7.10, 0.52, 0.10)], 0.008)
			_thread(g, [Vector3(6.98, 0.44, 0.12), Vector3(6.94, 0.30, 0.12), Vector3(7.02, 0.18, 0.12), Vector3(7.0, 0.02, 0.12)], 0.008)
		"eyes":
			_block(g, Vector3(0, 0, -6), Vector3(40, 30, 0.1), Color(0.004, 0.005, 0.008))
			for i in 4:                                                  # four corners of the village: a stake, a mound, and what looks out of it
				var o := Vector3(-1.0 if i % 2 == 0 else 1.0, 0.75 if i < 2 else -0.75, 0)
				_body(g, [[o + Vector3(-0.95, -0.72, -0.5), 0.02, 0.02], [o + Vector3(-0.5, -0.66, -0.5), 0.16, 0.16], [o + Vector3(0, -0.62, -0.5), 0.24 + 0.03 * i, 0.2], [o + Vector3(0.5, -0.66, -0.5), 0.15, 0.16], [o + Vector3(0.95, -0.72, -0.5), 0.02, 0.02]], Color(0.34, 0.42, 0.52), 9)
				for k in 5: _block(g, o + Vector3(-0.66 + k * 0.33 + 0.05 * sin(k * 5.0 + i), -0.42 + 0.06 * sin(k * 3.0 + i), -0.7), Vector3(0.022, 0.5 + 0.12 * sin(k * 7.0 + i), 0.02), Color(0.30, 0.38, 0.46), Vector3(0, 0, 0.12 * sin(k * 2.0 + i)))
				_block(g, o + Vector3(0.74, -0.22, -0.3), Vector3(0.05, 0.75, 0.03), Color(0.45, 0.52, 0.58), Vector3(0, 0, -0.08))
				_block(g, o + Vector3(0.75, 0.02, -0.28), Vector3(0.16, 0.24, 0.01), Color(0.72, 0.03, 0.03), Vector3(0, 0, -0.08))          # a red charm nailed on it
				var h := Node3D.new()
				g.add_child(h)
				h.name = "cat%d" % i
				h.position = o + Vector3(-0.16, -0.10, 0.0)
				h.scale = Vector3(1.75, 1.75, 1.0)
				_ball(h, Vector3(0, 0, -0.10), Vector3(0.62, 0.52, 0.2), Color(0.24, 0.30, 0.40))
				for x in [-1.0, 1.0]:
					_fin(h, [Vector3(x * 0.28, 0.12, -0.06), Vector3(x * 0.27, 0.42, -0.06), Vector3(x * 0.07, 0.22, -0.06)], Color(0.24, 0.30, 0.40))
					var e := Node3D.new()
					h.add_child(e)
					e.name = "e%d" % (x + 1)
					e.position = Vector3(x * 0.13, 0.02, 0.05)
					_ball(e, Vector3.ZERO, Vector3(0.155, 0.115, 0.02), Color(0.62, 0.38, 0.05), true)
					_ball(e, Vector3(0, 0, 0.02), Vector3(0.030, 0.108, 0.01), Color(0, 0, 0), true).name = "slit"
			var drops := []
			for i in 260: drops.append(Transform3D(Basis(Vector3.BACK, 0.10), Vector3(r.randf_range(-2.4, 2.4), r.randf_range(-1.9, 1.9), 0.4)))
			_many(g, _joined([[Vector3.ZERO, Vector3(0.0045, 0.17, 0.002)]]), drops, _plain(Color(0.20, 0.27, 0.36), true)).name = "rain"
			g.set_meta("drops", drops)
		"beyond":                                                        # the only picture that was never printed
			_block(g, Vector3(0, -0.05, -40), Vector3(160, 0.1, 160), Color(0.20, 0.22, 0.12))
			for i in 26:
				var z := -26.0 - r.randf() * 60.0
				var x := (1.0 if i % 2 else -1.0) * r.randf_range(9.0, 46.0)
				var h := r.randf_range(9.0, 26.0)
				var w := h * r.randf_range(0.26, 0.42)
				_body(g, [[Vector3(x, -1, z), w * 1.25, w * 1.25], [Vector3(x + 0.3, h * 0.35, z), w * 1.05, w], [Vector3(x - 0.4, h * 0.7, z), w * 0.72, w * 0.7], [Vector3(x, h * 0.92, z), w * 0.36, w * 0.35], [Vector3(x, h, z), 0.1, 0.1]], Color(0.13, 0.19, 0.17), 9)
			for i in 30:                                                 # the way in, over the banks of the fields
				_block(g, Vector3(sin(i * 0.22) * 0.5, 0.0, 3.0 - i * 0.8), Vector3(1.5, 0.06, 0.74), Color(0.36, 0.27, 0.18), Vector3(0, 0.05 * sin(i * 3.0), 0))
			var blade := _joined([[Vector3(0, 0.40, 0), Vector3(0.018, 0.80, 0.006)], [Vector3(0.05, 0.74, 0), Vector3(0.10, 0.03, 0.02)]])
			var at := []
			for i in 5200:
				var z := 3.5 - r.randf() * 24.0
				at.append(Transform3D(Basis(Vector3.UP, r.randf() * 6.3).rotated(Vector3.BACK, r.randf_range(-0.2, 0.2)), Vector3((1.0 if i % 2 else -1.0) * r.randf_range(1.2, 13.0), 0, z)))
			_many(g, blade, at, _plain(Color(0.52, 0.42, 0.14)))
			for x in [-1.0, 1.0]:
				_box(g, Vector3(x * 1.55, 1.5, -12.5), Vector3(0.7, 3.2, 0.7), "village_wall")
				_box(g, Vector3(x * 1.55, 3.15, -12.5), Vector3(0.95, 0.18, 0.95), "c_brown")
				_box(g, Vector3(x * 4.4, 0.7, -12.5), Vector3(5.0, 1.5, 0.4), "village_wall")
				_box(g, Vector3(x * 1.55, 1.75, -12.13), Vector3(0.36, 1.9, 0.02), "c_red")
				_ball(g, Vector3(x * 1.05, 2.45, -12.3), Vector3(0.42, 0.50, 0.42), Color(0.95, 0.16, 0.05), true)
				_block(g, Vector3(x * 1.05, 2.82, -12.3), Vector3(0.01, 0.4, 0.01), Color(0.05, 0.04, 0.04))
			_box(g, Vector3(0, 3.05, -12.5), Vector3(4.6, 0.32, 0.6), "wood_dark")
			_box(g, Vector3(0, 3.62, -12.5), Vector3(5.2, 0.14, 1.5), "thatch", Vector3(0.0, 0, 0))
			_box(g, Vector3(0, 3.40, -12.05), Vector3(0.56, 0.56, 0.02), "p_hy")
			var cat := _cat(true)
			g.add_child(cat)
			cat.name = "cat"
			cat.position = Vector3(0.55, 0.05, -7.6)
			cat.scale = Vector3.ONE * 1.15
			_thread(g, [Vector3(0.1, 0.55, 3.2), Vector3(0.05, 0.25, 0.0), Vector3(0.2, 0.06, -3.0), Vector3(0.45, 0.06, -6.0), Vector3(0.62, 0.12, -7.2), Vector3(0.3, 0.06, -8.6), Vector3(0.0, 0.06, -14.0), Vector3(0.0, 0.3, -30.0)], 0.010)
			for i in 7:
				var q := Person.make(["vil0", "vil1", "vil2", "vil3", "vil4", "vil5", "groom"][i])            # they have come out to meet him
				g.add_child(q)
				q.position = Vector3(-1.8 + i * 0.6, 0, -16.5 - (i * 31 % 5) * 0.35)
				q.stare = true
		"thread":
			_way = _curve([Vector3(0, 1.0, 3), Vector3(0, 1.0, 0), Vector3(0.1, 1.05, -4), Vector3(0.5, 1.2, -8), Vector3(0.0, 1.25, -12), Vector3(-1.6, 1.3, -18), Vector3(-1.0, 1.2, -24), Vector3(1.6, 1.0, -31), Vector3(2.6, 0.8, -38), Vector3(2.0, 0.7, -50)])
			var s := SurfaceTool.new()
			s.begin(Mesh.PRIMITIVE_TRIANGLES)
			var l := _way.get_baked_length()
			for i in 300:
				var a := _way.sample_baked(l * i / 300.0)
				var b := _way.sample_baked(l * (i + 1) / 300.0)
				for w in [Vector3(0.022, 0, 0), Vector3(0, 0.022, 0)]: for v in [a - w, b - w, b + w, a - w, b + w, a + w]: s.add_vertex(v)
			var th := MeshInstance3D.new()
			th.mesh = s.commit()
			th.material_override = _plain(SILK, true)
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
				for x in [-1.0, 1.0]: _block(g, Vector3(q[1] + x * q[2] * 0.62, 1.2, q[0]), Vector3(0.22, 3.0, 0.3), Color(0.16, 0.20, 0.26))
				_block(g, Vector3(q[1], 2.75, q[0]), Vector3(q[2] * 1.7, 0.30, 0.4), Color(0.16, 0.20, 0.26))
				for x in [-1.0, 1.0]: _box(g, Vector3(q[1] + x * q[2] * 0.62, 1.4, q[0] + 0.17), Vector3(0.18, 1.3, 0.02), "c_red")
			for x in [-1.0, 1.0]:
				var leaf := _block(g, Vector3(0.5 + x * 0.98, 1.2, -8.45), Vector3(0.80, 2.7, 0.06), Color(0.30, 0.36, 0.42), Vector3(0, x * 1.25, 0))
				leaf.name = "leaf"
			_block(g, Vector3(-1.6, 3.3, -18), Vector3(3.9, 0.16, 1.2), Color(0.05, 0.06, 0.09), Vector3(0, 0, 0.05))
			for i in 90:
				var z := -21.0 - i * 0.32
				var c := _way.sample_baked(_way.get_closest_offset(Vector3(0, 1, z)))
				for x in [-1.0, 1.0]: _block(g, Vector3(c.x + x * r.randf_range(1.2, 3.8), r.randf_range(0.2, 0.7), z), Vector3(0.03, r.randf_range(1.4, 3.0), 0.03), Color(0.05, 0.06, 0.09), Vector3(0, 0, r.randf_range(-0.2, 0.2)))
				if i % 11 == 1: _box(g, Vector3(c.x + (1.7 if i % 2 else -1.7), 2.0, z), Vector3(0.7, 0.45, 0.02), "c_red", Vector3(0, 0, r.randf_range(-0.2, 0.2)))
			_block(g, Vector3(0, -0.75, -36), Vector3(70, 0.1, 44), Color(0.52, 0.58, 0.60))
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
			var rice := []
			var sticks := []
			var plates := []
			for i in 30: for x in [-0.50, 0.50]:
				var z := 3.2 - i * 0.58
				bowls.append(Transform3D(Basis(Vector3.UP, r.randf() * 6.0).scaled(Vector3.ONE * 1.25), Vector3(x, 0.79, z)))
				rice.append(Transform3D(Basis().scaled(Vector3(0.155, 0.10, 0.155)), Vector3(x, 0.865, z)))
				for q in [-1.0, 1.0]: sticks.append(Transform3D(Basis.from_euler(Vector3(PI / 2 + r.randf_range(-0.05, 0.05), 0, 0)).rotated(Vector3.BACK, q * 0.06), Vector3(x + q * 0.014, 0.985, z)))       # stood upright in the rice: it is done only for the dead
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
			_many(g, _joined([[Vector3.ZERO, Vector3(0.010, 0.010, 0.24)]]), sticks, _plain(Color(0.42, 0.04, 0.03)))
			var sm := SphereMesh.new()
			sm.radial_segments = 12
			sm.rings = 6
			_many(g, sm, rice, _plain(Color(0.98, 0.96, 0.90)))
			_thread(g, [Vector3(-0.50, 1.02, 3.2), Vector3(-0.49, 0.98, 2.62), Vector3(-0.51, 1.04, 2.04), Vector3(-0.49, 0.99, 1.46), Vector3(-0.51, 1.03, 0.88), Vector3(-0.49, 0.99, 0.30), Vector3(-0.5, 1.02, -2.0), Vector3(-0.5, 1.0, -12.0)], 0.005)       # and all of them on one thread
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
	var home: String = HOME.get(n, n)
	for k in _sets: _sets[k].visible = k == home
	var o: Vector3 = AT.get(home, Vector3.ZERO)
	match n:
		"wrist":
			_air(true, 0.42)
			sun.visible = false
			_light(o + Vector3(-0.5, 0.6, 0.2), Color(1, 0.86, 0.7), 1.1, 2.5, true)
		"photo":
			_air(false, 0.55)
			_light(o + Vector3(0.62, 0.55, 0.45), Color(1.0, 0.80, 0.5), 0.5, 2.6)
			_light(o + Vector3(-0.3, 0.9, 0.9), Color(1.0, 0.86, 0.66), 0.7, 2.6)
		"gifts_a", "gifts_b":
			_air(true, 0.85)
			_light(o + Vector3(0.0 if n == "gifts_a" else 6.0, 1.6, 2.0), Color(1, 1, 1), 1.0, 5)
		"eyes": _air(false, 1.0)
		"bowl":
			_air(false, 0.5)
			_light(o + Vector3(-0.1, 1.5, 3.6), Color(0.9, 0.95, 1.0), 1.7, 3.0)
		"beyond", "title":
			_air(true, 0.55, Color(0.60, 0.67, 0.70))
			env.fog_depth_begin = 5.0
			env.fog_depth_end = 58.0
			sun.visible = false
			_light(o + Vector3(0, 2.4, -11.2), Color(1.0, 0.35, 0.14), 2.6, 7.0)
			_light(o + Vector3(1.4, 1.6, -5.6), Color(0.85, 0.95, 1.0), 0.9, 4.0)
		"coach":
			_air(true, 0.45)
			env.fog_depth_begin = 26.0
		"bus", "road": _air(true, 0.6)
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
		"whole", "corner":
			_air(true, 0.9)
			_print.set_shader_parameter("tex", load("res://art/tex/print_empty.png"))
			_light(Vector3(700, 1.4, 1.6), Color(1, 0.96, 0.88), 1.3, 5)
		"paper": _air(true, 0.6)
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
		var c: Array = INKS[CUTS[k][3]]
		for i in 5: _ink(["c_paper", "c_red", "c_yellow", "c_green", "c_dark"][i], Vector3(c[i].r, c[i].g, c[i].b))
		_ink("silk", 1.0 if CUTS[k][1] in ["wrist", "thread", "photo", "gifts_a", "gifts_b", "feast", "bowl", "eyes", "needle"] else 0.0)
		_ink("panels", 3 if CUTS[k][1].begins_with("gifts") else 4 if CUTS[k][1] == "eyes" else 0)
		_ink("shown", 9.0)
		if k > 0 and CUTS[k][1] != "title": Snd.sfx("block", Vector3.INF, -3 if CUTS[k][0] < 75.9 or CUTS[k][0] > 84.9 else -12)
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
	var v := -1
	for i in VERSE.size(): if t >= VERSE[i][0] and t < VERSE[i][1]: v = i
	if v != _line:
		_line = v
		if v >= 0:
			_ink("verse", load("res://art/tex/plate_verse%02d_%s.png" % [v + 1, Lang.code]))
			Snd.sfx("block", Vector3.INF, -9)
	_ink("verse_on", clampf((t - VERSE[v][0]) / 0.9, 0.0, 1.0) if v >= 0 else -1.0)
	var claw := clampf((t - 107.0) / 1.25, 0.0, 1.0)
	_ink("tear", claw)
	if t > 108.5 and t - 108.5 < 0.1: Snd.beds({"mountain": 0.9}, 4.0)
	_ink("through", clampf((t - 110.0) / 4.4, 0.0, 1.0))
	if t > 117.9 and _tears == 4:
		_tears = 5
		Snd.sfx("near_drum", Vector3.INF, 0)
	hud.shade.color = Color(0, 0, 0, clampf((t - 118.35) / 0.05, 0.0, 1.0))
	while _tears < 4 and claw * 4.6 > _tears * 0.92 + 0.02:       # one sound for every claw
		_tears += 1
		Snd.sfx("paper_tear", Vector3.INF, 4 if _tears < 4 else -3)

func _play(n: String, s: float, u: float, dt: float) -> void:
	var o: Vector3 = AT.get(HOME.get(n, n), Vector3.ZERO)
	_ink("sweep", lerpf(-0.45, 1.45, smoothstep(0.7, 4.4, s)) if n == "paper" and s < 4.3 else -1.0)
	match n:
		"wrist":
			for i in 7: _sets.wrist.get_node("hand/loop%d" % i).visible = s > 0.5 + i * 0.55
			var on := int(t * 9.0) % 9 if s < 4.2 else 2
			for i in 9: _sets.wrist.get_node("end%d" % i).visible = i == on
			_sets.wrist.get_node("hand").rotation.x = 0.03 * sin(s * 2.0) - 0.05 * exp(-absf(s - 4.4) * 7.0)        # and it is pulled
			_cam(o + Vector3(0.10, 0.92, 0.42), o + Vector3(0.06, 0.62, 0.30), o + Vector3(0.10, 0, 0.02), o + Vector3(0.05, 0, 0.02), smoothstep(0.0, 1.0, u), 42, 0.12)
		"photo":
			var order: Array = _sets.photo.get_meta("order")                      # slowly, then all at once; the one who is left is you
			for i in order.size(): _sets.photo.get_node("kin%d" % order[i]).visible = s < gone_at(i)
			var other := s > 7.9
			_sets.photo.get_node("kin90/other").visible = other
			_sets.photo.get_node("kin90/face").visible = not other
			var fk := 1.0 + 0.10 * sin(t * 13.0) * sin(t * 7.0)
			_sets.photo.get_node("flame").scale.y = fk
			_lamps[0].light_energy = 0.5 * fk
			var z := smoothstep(1.0, 8.2, s)
			_cam(o + Vector3(0.05, 0.62, 1.42), o + Vector3(0.05, 0.42, 0.42), o + Vector3(0.03, 0.55, -0.3), o + Vector3(0.05, 0.37, -0.3), z, 46, 0.02)
		"gifts_a", "gifts_b":
			var x := 0.0 if n == "gifts_a" else 6.0
			var k := 1 + int(s > 1.1) + int(s > 2.2)
			_ink("shown", float(k))
			if k != _shown and s > 0.5: Snd.sfx("block", Vector3.INF, -4)
			_shown = k
			if n == "gifts_a":
				for i in 2:
					var c: Node3D = _sets.gifts.get_node("carp%d" % (i + 1))
					var a := s * 0.55 + i * PI
					c.position = Vector3(-0.90 + 0.03 * cos(a), 0.70 + 0.27 * (1 if i == 0 else -1) + 0.03 * sin(s * 2.0), 0)
					c.rotation.z = (0.30 if i == 0 else PI + 0.30) + 0.10 * sin(s * 2.4 + i)
				_sets.gifts.get_node("cock").rotation.z = 0.04 * sin(s * 3.0) + 0.16 * smoothstep(3.6, 3.9, s) * smoothstep(5.2, 4.8, s)
			else:
				_sets.gifts.get_node("parasol").rotation.y = s * 1.3
				for i in 5: _sets.gifts.get_node("drop%d" % i).position.y = 0.92 - fmod(s * 0.35 + i * 0.21, 0.80)
				_sets.gifts.get_node("ken").rotation.z = -0.75 + 0.05 * sin(s * 9.0)
				for i in [0, 2]: _sets.gifts.get_node("soul%d" % i).position.y = 0.24 + 0.03 * sin(s * 1.6 + i)
			_cam(o + Vector3(x, 0.70, 2.62), o + Vector3(x, 0.70, 2.50), o + Vector3(x, 0.58, 0), o + Vector3(x, 0.58, 0), u, 44)
		"bowl": _cam(o + Vector3(-0.10, 1.12, 3.72), o + Vector3(-0.30, 1.02, 3.52), o + Vector3(-0.50, 0.93, 2.62), o + Vector3(-0.50, 0.93, 2.62), u, 38)
		"eyes":
			for i in 4:
				var born := 0.7 + i * 0.75
				var open := smoothstep(born, born + 0.22, s) * (1.0 - 0.95 * exp(-pow((s - born - 1.5 - i * 0.3) * 14.0, 2.0)))
				var c: Node3D = _sets.eyes.get_node("cat%d" % i)
				c.position.y = (0.66 if i < 2 else -0.52) + 0.015 * sin(s * 1.4 + i)
				for q in [0, 2]:
					c.get_node("e%d" % q).scale.y = maxf(0.02, open)
					var wide := lerpf(1.0, 3.0, smoothstep(4.3, 5.3, s))                 # the slits open: it is you they see
					c.get_node("e%d/slit" % q).scale.x = 0.030 * wide
			var drops: Array = _sets.eyes.get_meta("drops")
			var rm: MultiMesh = _sets.eyes.get_node("rain").multimesh
			for i in drops.size(): rm.set_instance_transform(i, drops[i].translated(Vector3(-0.35 * fmod(s * 1.0 + i * 0.13, 1.0), -fmod(s * 5.0 + i * 0.37, 3.8) + 1.9 - drops[i].origin.y, 0)))
			_cam(o + Vector3(0, 0, 3.62), o + Vector3(0, 0, 3.50), o, o, u, 45)
		"title":
			var q := clampf((s - 6.0) / 11.4, 0.0, 1.0)
			_sets.beyond.get_node("cat/head").rotation.y = lerpf(PI * 0.86, -0.06, smoothstep(12.6, 13.5, s))        # it was looking home; now it looks at you
			_cam(o + Vector3(0.10, 1.05, 2.6), o + Vector3(0.30, 0.86, -3.9), o + Vector3(0.10, 1.25, -8.0), o + Vector3(0.42, 0.98, -8.0), smoothstep(0.0, 1.0, q), 50)
		"corner": _cam(Vector3(700.0, 1.20, 1.17), Vector3(700.395, 1.335, 0.32), Vector3(700.0, 1.20, 0), Vector3(700.395, 1.335, 0), smoothstep(0.0, 1.0, u), 42)
		"coach", "bus", "road":
			var x := lerpf(-14.0, 4.0, u) if n == "coach" else lerpf(5.0, 13.0, u) if n == "road" else lerpf(-6.0, 3.0, u)
			var a := (x + 26.0) / 52.0 * 5.2
			var c := find("film_coach")
			c.position = Vector3(x, 0.02 + (absf(sin(t * 9.0)) * 0.04 if n != "bus" else 0.0), -(9.0 * sin(a) + 2.0))
			c.rotation.y = -PI / 2 + atan(9.0 * cos(a) * 5.2 / 52.0)
			var d := c.global_basis.z
			if n == "coach": _cam(c.position + Vector3(13, 6.5, 14), c.position + Vector3(9, 3.6, 9.5), c.position + Vector3(-1.2, -1.6, 0), c.position + Vector3(-0.6, -0.4, 0), u, 50, -0.03)
			elif n == "road": _cam(c.position + Vector3(-8, 2.2, 11), c.position + Vector3(-5, 1.4, 8.5), c.position + Vector3(1.5, -0.2, 0), c.position + Vector3(2.0, 0.4, 0), u, 48, 0.04)
			else: _cam(c.position + d * 13.0 + Vector3(0, 1.2, 0), c.position + d * 9.0 + Vector3(0.4, 1.0, 0), c.position + Vector3(0, 1.8, 0), c.position + Vector3(0, 1.7, 0), u, 42, 0.08)
			if not _sets.has("crows"): _crows()
			_sets.crows.visible = n != "bus"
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
