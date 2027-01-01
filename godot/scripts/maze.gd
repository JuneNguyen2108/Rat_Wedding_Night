class_name Maze extends Place
## Behind the tent: nothing but cloth. The right way is, metre for metre, the 18 strokes of 迎婚 in the order of writing (art/maze_plan.py -> data/maze.json); all the rest is false.
## He "writes" a stroke by walking it from its beginning to its end: then chalk lies behind him. At the end of a stroke hangs a black cloth: there the chalk is lifted, and the next stroke begins behind it.
## The shadows follow him on his own way (`behind` metres back), on both walls, the roof and the ground. The story says what happens when they have him (chapter2.gd).
const H := 2.55
const VIEWS := {"start": [-18.4, 1.6, -9.2, 135, -4], "long": [-16.1, 1.6, -7.0, 180, -6], "cross": [5.0, 1.6, 2.0, 140, -6], "box": [6.5, 1.6, 2.0, -90, -6], "plan": [0, 46, 3, 0, -89]}
signal wrote(n: int)                     ## a stroke is whole (1 to 18)
signal strayed                           ## he has come through a wrong black cloth
var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/maze.json"))
var half: float = data.half
var strokes: Array = []                  ## {pts: [Vector3], at: [metres], len, curtains, dead}
var now := 0                             ## the stroke he is walking
var far := 0.0                           ## how far he has come on it
var lost := 0.0                          ## seconds beside the right way
var running := false                     ## they are after him
var behind := 9.0                        ## how far back the first of them is
var gap := 9.0                           ## and how far at most
var ease_ := 1.0                         ## kinder after every fall
var sure := 0.0                          ## 1: every right curtain is marked plainly (after a fall)
var slate: Slate
var shades: Shades
var mine: OmniLight3D
var bright := 1.0                        ## the cloth in this light
var _lamps: Array = []
var _lan: MultiMesh
var _line: MultiMesh
var _count: Array = []                   ## dashes of chalk up to the beginning of each stroke
var _cur: MultiMesh
var _open: PackedFloat32Array = []
var _hand := MeshInstance3D.new()        ## his own hand, in chalk, on the right curtain
var _black: Array = []                   ## the two halves of the black cloth at the end of this stroke
var _walls: Array = []
var _roof: MeshInstance3D
var _trail: Array = []                   ## [place, metres]
var _t := 0.0
var hang := 5.0                          ## running well he keeps them so far off, and no farther
var _slow := 0.0
var _shut := 0.0                         ## a black cloth has just been gone through

func _ready() -> void:
	name = "maze"
	step_kind = "dirt"
	room_echo = 0.02
	for s in data.strokes:
		var at_: Array = [0.0]
		var pts: Array = s.p.map(func(q): return Vector3(q[0], 0, q[1]))
		for i in pts.size() - 1: at_.append(at_[-1] + pts[i].distance_to(pts[i + 1]))
		strokes.append({"pts": pts, "at": at_, "len": at_[-1], "curtains": s.curtains, "dead": s.dead})
	start = Transform3D(Basis(Vector3.UP, yaw_of(0, 0.0)), spot(0, 0.3) + Vector3.UP * 0.05)
	air(Color(0.030, 0.006, 0.006), Color(0.62, 0.20, 0.15), 0.34, Color(0.034, 0.008, 0.007), 2.0, 15.0)
	_build()
	_curtains()
	_things()
	_chalk()
	mine = lamp(Vector3(0, 2, 0), Color(1.0, 0.50, 0.30), 1.5, 7.0, false)
	for i in (1 if web else 3): _lamps.append(lamp(Vector3(0, -9, 0), Color(1.0, 0.60, 0.26), 1.7, 5.5, false))
	shades = Shades.open(self, 120 if web else 260, _whole())
	var g := RandomNumberGenerator.new()
	g.seed = 7
	for i in shades.multimesh.instance_count:
		var r := g.randf()
		shades.cats.append({"back": 15.0 * r * r + 0.15, "side": [0, 0, 1, 1, 2, 2, 3, 4][i % 8], "h": g.randf(), "size": g.randf_range(0.75, 1.9), "long": g.randf_range(1.0, 1.7), "beat": g.randf(), "sway": g.randf() * TAU, "eye": 1.0 if g.randf() < 0.55 else 0.0})
	slate = Slate.new()
	Mood.night = 0.72
	turn_to(0)
func _exit_tree() -> void: if is_instance_valid(slate) and slate.get_parent(): slate.queue_free()

func _whole() -> AABB: return AABB(Vector3(data.box[0] - 2.0, -1, data.box[1] - 2.0), Vector3(data.box[2] - data.box[0] + 4.0, 6, data.box[3] - data.box[1] + 4.0))

# ---------- the strokes ----------
func spot(k: int, d: float) -> Vector3:
	var s: Dictionary = strokes[k]
	for i in s.pts.size() - 1: if d <= s.at[i + 1]: return s.pts[i].lerp(s.pts[i + 1], clampf((d - s.at[i]) / (s.at[i + 1] - s.at[i]), 0.0, 1.0))
	return s.pts[-1]
func yaw_of(k: int, d: float) -> float:
	var v := spot(k, d + 0.4) - spot(k, maxf(0.0, d - 0.1))
	return atan2(-v.x, -v.z)
## {d: how far beside it he stands, s: where along it}; looked for round `about`, because strokes come near themselves
func beside(k: int, q: Vector3, about := -1.0) -> Dictionary:
	var best := {"d": 1e9, "s": 0.0}
	var s: Dictionary = strokes[k]
	for i in s.pts.size() - 1:
		var a: Vector3 = s.pts[i]
		var b: Vector3 = s.pts[i + 1]
		var t := clampf((q - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
		var at_: float = lerpf(s.at[i], s.at[i + 1], t)
		if about >= 0.0 and (at_ < about - 1.2 or at_ > about + 2.2): continue
		var d := Vector2(q.x - lerpf(a.x, b.x, t), q.z - lerpf(a.z, b.z, t)).length()
		if d < best.d: best = {"d": d, "s": at_}
	return best
## What is left of this stroke, for the hint and for the bots.
func rest() -> Array:
	var out: Array = []
	var s: Dictionary = strokes[now]
	for i in s.pts.size(): if s.at[i] > far + 0.2: out.append(s.pts[i])
	return out
func joined(k: int) -> bool: return k + 1 < strokes.size() and strokes[k].pts[-1].distance_to(strokes[k + 1].pts[0]) < 0.1
## Begin with stroke k (0 to 17).
func turn_to(k: int) -> void:
	now = k
	far = 0.0
	lost = 0.0
	slate.done = k
	slate.part = 0.0
	_lay()
	var s: Dictionary = strokes[k]
	var e: Vector3 = s.pts[-1]
	var y := yaw_of(k, s.len - 0.3)
	for i in 2:
		_black[i].visible = not joined(k)
		_black[i].transform = Transform3D(Basis(Vector3.UP, y) * Basis.from_scale(Vector3(-1.0 if i else 1.0, 1, 1)), e + Basis(Vector3.UP, y) * Vector3(half * (1.0 if i else -1.0), 0, -0.12))
func begin_again() -> void:
	turn_to(0)
	behind = gap
	_trail.clear()
	_slow = -2.5

# ---------- cloth ----------
func _merge() -> Array:
	var outer: Array = []
	var holes: Array = []
	for e in data.edges:
		var b: Array = Geometry2D.offset_polyline(PackedVector2Array([Vector2(e[0], e[1]), Vector2(e[2], e[3])]), half, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
		var p: PackedVector2Array = b[0]
		var h: Array = []
		for q in holes: for r in Geometry2D.clip_polygons(q, p): h.append(r)
		holes = h
		var keep: Array = []
		for o in outer:
			var m := Geometry2D.merge_polygons(o, p)
			var solid := m.filter(func(x): return not Geometry2D.is_polygon_clockwise(x))
			if solid.size() > 1:                     # they do not touch
				keep.append(o)
				continue
			p = solid[0]
			for x in m: if Geometry2D.is_polygon_clockwise(x): holes.append(x)
		keep.append(p)
		outer = keep
	return outer + holes
func _build() -> void:
	var tools_ := {}
	var faces := PackedVector3Array()
	for poly: PackedVector2Array in _merge():
		var cw := Geometry2D.is_polygon_clockwise(poly)
		var run := 0.0
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var l := a.distance_to(b)
			if l < 0.02: continue
			var n := (b - a).orthogonal() / l                                           # towards the inside of the way
			if Geometry2D.is_point_in_polygon((a + b) * 0.5 + n * 0.02, poly) == cw: n = -n
			for t in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var q := a if t[0] == 0 else b
				faces.append(Vector3(q.x, t[1] * 2.6, q.y))
			var c := Vector2i(((a + b) * 0.5 / 14.0).floor())
			if not tools_.has(c):
				tools_[c] = SurfaceTool.new()
				tools_[c].begin(Mesh.PRIMITIVE_TRIANGLES)
			var st: SurfaceTool = tools_[c]
			var parts := maxi(1, ceili(l / (0.42 if web else 0.24)))
			for k in parts:
				for r in 3:
					for t in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
						var u: float = l * (k + t[0]) / parts
						var v: float = (r + t[1]) / 3.0
						var w: float = (run + u) * 5.3
						var deep: float = 0.055 * (1.15 - 0.55 * v)
						var q: Vector2 = a.lerp(b, u / l) + n * (deep * (sin(w) + 0.45 * sin(w * 0.37 + 1.0)) + 0.03)
						var slope: float = deep * 5.3 * cos(w)
						var nn: Vector2 = (n - (b - a) / l * slope * 1.6).normalized()
						st.set_normal(Vector3(nn.x, 0, nn.y))
						st.set_uv(Vector2((run + u) / 0.9, (1.0 - v) * H / 0.9))
						st.set_color(Color.WHITE * (0.58 + 0.34 * (0.5 + 0.5 * sin(w))) * lerpf(0.62, 1.0, smoothstep(0.0, 0.5, v)))
						st.add_vertex(Vector3(q.x, v * (H + 0.16), q.y))
			run += l
	for c in tools_:
		var m := MeshInstance3D.new()
		m.mesh = tools_[c].commit()
		m.material_override = surface("red_cloth")
		m.visibility_range_end = 34.0
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_walls.append(m)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = ConcavePolygonShape3D.new()
	shape.shape.backface_collision = true
	shape.shape.set_faces(faces)
	body.add_child(shape)
	add_child(body)
	var b: Array = data.box
	wall(box((b[0] + b[2]) * 0.5, -0.2, (b[1] + b[3]) * 0.5, b[2] - b[0], 0.2, b[3] - b[1]))
	_sheet("swept_earth", 0.0, 2.4, 0.0)
	_roof = _sheet("red_cloth", H, 0.9, 0.16)
## Ground and roof: one piece each, over everything; the cloth walls show only the ways of it.
func _sheet(mat: String, y: float, size: float, sag: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var b: Array = data.box
	var s := 1.6
	for i in ceili((b[2] - b[0]) / s):
		for j in ceili((b[3] - b[1]) / s):
			for t in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var x: float = b[0] + (i + t[0]) * s
				var z: float = b[1] + (j + t[1]) * s
				st.set_normal(Vector3(0.22 * cos(x * 3.1) if sag > 0.0 else 0.0, -1.0 if sag > 0.0 else 1.0, 0.0).normalized())
				st.set_uv(Vector2(x, z) / size)
				st.set_color(Color.WHITE * (0.72 + 0.22 * sin(x * 1.9 + 2.0 * sin(z * 0.8)) * sin(z * 1.3 + 1.0)))
				st.add_vertex(Vector3(x, y - sag * (0.5 + 0.5 * sin(x * 2.1) * sin(z * 1.7)), z))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = surface(mat)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m
## Half a curtain: it hangs from x 0 to x 1 and is drawn back towards 0.
func _panel(w: float, tall: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		for r in 3:
			for t in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var u: float = (i + t[0]) / 9.0
				var v: float = (r + t[1]) / 3.0
				st.set_normal(Vector3(-0.75 * cos(u * 20.0), 0, 1).normalized())
				st.set_uv(Vector2(u * w / 0.9, (1.0 - v) * tall / 0.9))
				st.set_color(Color.WHITE * (0.60 + 0.34 * sin(u * 20.0)) * lerpf(0.6, 1.0, v))
				st.add_vertex(Vector3(u * w, 0.03 + v * tall, 0.05 * sin(u * 20.0) * (1.2 - 0.6 * v)))
	st.set_material(surface("red_cloth"))
	return st.commit()
func _many(mesh: Mesh, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = n
	var i := MultiMeshInstance3D.new()
	i.multimesh = mm
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	i.custom_aabb = _whole()
	add_child(i)
	return mm
func _curtains() -> void:
	var n: int = data.curtains.size()
	_cur = _many(_panel(half + 0.06, H - 0.02), n * 2)
	_open.resize(n)
	for i in n:
		var c: Array = data.curtains[i]
		_hang(i, 0.0 if c[3] else PARTED)
		for k in 2: _cur.set_instance_color(i * 2 + k, Color(0.26, 0.20, 0.24) if c[3] else Color(1.9, 1.35, 1.1))
		if c[3]:                                       # sewn up: it gives a hand's breadth and no more
			var b := wall(box(0, 0, 0, half * 2, 2.4, 0.16))
			b.transform = Transform3D(Basis(Vector3.UP, c[2]), Vector3(c[0], 1.2, c[1]))
	_signs()
	var q := QuadMesh.new()
	q.size = Vector2(0.34, 0.34)
	_hand.mesh = q
	_hand.material_override = surface("p_chalkhand").duplicate()
	_hand.material_override.set_shader_parameter("glow", 0.55)
	_hand.visible = false
	add_child(_hand)
	for i in 2:
		var m := MeshInstance3D.new()
		m.mesh = _panel(half + 0.06, H - 0.02)
		m.material_override = surface("red_cloth").duplicate()
		m.material_override.set_shader_parameter("black", 0.93)
		add_child(m)
		_black.append(m)
const PARTED := 0.42                     ## so far an open curtain always stands apart: one sees at once that there is a way
## Seen from afar: a white cross of boards says no, a light in the gap says yes.
func _signs() -> void:
	var no: Array = data.curtains.filter(func(c): return c[3] == 1)
	var yes: Array = data.curtains.filter(func(c): return c[3] == 0)
	var plank := BoxMesh.new()
	plank.size = Vector3(half * 2.25, 0.17, 0.05)
	plank.material = surface("c_white").duplicate()
	plank.material.set_shader_parameter("glow", 0.16)
	var boards := _many(plank, no.size() * 4)
	for i in no.size():
		var c: Array = no[i]
		var b := Basis(Vector3.UP, c[2])
		for k in 4: boards.set_instance_transform(i * 4 + k, Transform3D(b * Basis(Vector3.BACK, 0.72 if k % 2 else -0.72), Vector3(c[0], 1.22, c[1]) + b * Vector3(0, 0, 0.13 if k < 2 else -0.13)))
		for k in 4: boards.set_instance_color(i * 4 + k, Color.WHITE)
	var beam := QuadMesh.new()
	beam.size = Vector2(half * 0.72, H - 0.25)
	var light := StandardMaterial3D.new()
	light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	light.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	light.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	light.cull_mode = BaseMaterial3D.CULL_DISABLED
	light.disable_fog = true
	light.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA             # gone before he runs through it, or it fills the picture
	light.distance_fade_min_distance = 1.0
	light.distance_fade_max_distance = 3.2
	light.albedo_color = Color(1.0, 0.55, 0.20, 0.26)
	var t := GradientTexture2D.new()
	t.width = 32
	t.height = 32
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.35)
	t.fill_to = Vector2(0.5, 1.0)
	t.gradient = Gradient.new()
	t.gradient.set_color(0, Color.WHITE)
	t.gradient.set_color(1, Color(1, 1, 1, 0))
	light.albedo_texture = t
	beam.material = light
	var gaps := _many(beam, yes.size())
	for i in yes.size(): gaps.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yes[i][2]), Vector3(yes[i][0], 1.25, yes[i][1])))
	_gaps = gaps
var _gaps: MultiMesh
func _hang(i: int, v: float) -> void:
	_open[i] = v
	var c: Array = data.curtains[i]
	var b := Basis(Vector3.UP, c[2])
	for k in 2: _cur.set_instance_transform(i * 2 + k, Transform3D(b * Basis.from_scale(Vector3((1.0 if k == 0 else -1.0) * (1.0 - 0.84 * smoothstep(0.0, 1.0, v)), 1, 1)), Vector3(c[0], 0, c[1]) + b * Vector3(half * (-1.0 if k == 0 else 1.0), 0, 0)))

# ---------- what stands in it ----------
const MODELS := {"horse": "paperhorse_item", "altar": "altarlow_item", "chairs": "chairpile_item", "wreath": "wreath_item", "coffin": "coffin_item", "servant": "paperman_item"}
func _things() -> void:
	for q in data.things:
		var m := Items.make(MODELS[q[0]])
		add_child(m)
		m.position = Vector3(q[1], 0, q[2])
		m.rotation.y = q[3] + randf_range(-0.2, 0.2)
		m.visibility_range_end = 15.0
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wall(box(q[1], 0, q[2], 0.6, 1.0, 0.6))
	_hangings()
	var l := Items.make("storm_item")
	var mesh := l.mesh.duplicate() as ArrayMesh
	for s in mesh.get_surface_count(): mesh.surface_set_material(s, l.get_surface_override_material(s))
	var doors: Array = data.curtains.filter(func(c): return c[3] == 0)
	_lan = _many(mesh, data.lanterns.size() + doors.size())
	for i in doors.size():
		_lan.set_instance_transform(data.lanterns.size() + i, Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(doors[i][0], 1.98, doors[i][1])))
		_lan.set_instance_color(data.lanterns.size() + i, Color(3.0, 1.9, 0.9))
	for i in data.lanterns.size():
		_lan.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(data.lanterns[i][0], 1.86, data.lanterns[i][1])))
		_lan.set_instance_color(i, Color(2.2, 1.7, 1.0))
	l.free()
## Poles that hold the cloth, white strips as for a burial, paper lanterns, the two characters of joy hung upside down: so that no two corners are quite alike.
func _hangings() -> void:
	var pole := CylinderMesh.new()
	pole.top_radius = 0.030
	pole.bottom_radius = 0.036
	pole.height = H
	pole.radial_segments = 6
	pole.rings = 1
	pole.material = surface("bamboo_stem")
	var strip := _panel(0.13, 1.35)
	strip.surface_set_material(0, surface("c_white").duplicate())
	strip.surface_get_material(0).set_shader_parameter("sway", 0.05)
	var joy := QuadMesh.new()
	joy.size = Vector2(0.44, -0.44)
	joy.material = surface("p_hy")
	var tie := BoxMesh.new()
	tie.size = Vector3(half * 2, 0.045, 0.045)
	tie.material = surface("bamboo_stem")
	var scrawl := QuadMesh.new()
	scrawl.size = Vector2(0.30, 0.30)
	scrawl.material = surface("p_nghenh")
	var at_ := {"scrawl": [], "pole": [], "strip": [], "joy": [], "tie": []}
	var g := RandomNumberGenerator.new()
	g.seed = 9
	for e in data.edges:
		var a := Vector3(e[0], 0, e[1])
		var b := Vector3(e[2], 0, e[3])
		var L := a.distance_to(b)
		if L < 1.3: continue
		var d := (b - a) / L
		var n := d.cross(Vector3.UP)
		var yaw := atan2(d.x, d.z)
		for k_ in int(L / 1.1) * 2:
			var k := k_ / 2
			var side := 1.0 if k_ % 2 else -1.0
			var c := a + d * (0.35 + k * 1.1 + 0.5 * (k_ % 2))            # no wall bare for more than a metre
			if data.curtains.any(func(q): return Vector2(q[0] - c.x, q[1] - c.z).length() < 0.42): continue
			var w := c + n * side * (half - 0.10)
			if not _inside(c - n * side * (half - 0.2)) or _wide(w + n * side * 0.3): continue
			at_.pole.append(Transform3D(Basis(), w + Vector3.UP * H * 0.5))
			var r := g.randf()
			if r < 0.24: at_.tie.append(Transform3D(Basis(Vector3.UP, yaw), c + Vector3.UP * (H - 0.20)))
			if r < 0.20: for q in 3: at_.strip.append(Transform3D(Basis(Vector3.UP, yaw), c + n * (q - 1) * 0.55 + Vector3.UP * (H - 1.55 + 0.25 * g.randf())))
			elif r < 0.42:                                              # somebody has practised here, in chalk, over and over
				for q in 3: at_.scrawl.append(Transform3D(Basis(Vector3.UP, atan2(-n.x * side, -n.z * side)) * Basis(Vector3.BACK, g.randf_range(-0.3, 0.3)) * Basis.from_scale(Vector3.ONE * g.randf_range(0.6, 1.3)), w - n * side * (0.055 + 0.002 * q) + Vector3.UP * (0.75 + 0.42 * q) + d * g.randf_range(0.2, 0.7)))
			elif r > 0.84: at_.joy.append(Transform3D(Basis(Vector3.UP, atan2(-n.x * side, -n.z * side)), w - n * side * 0.07 + Vector3.UP * 1.5 + d * 0.3))
	for q in [["scrawl", scrawl], ["pole", pole], ["strip", strip], ["joy", joy], ["tie", tie]]:
		var mm := _many(q[1], at_[q[0]].size())
		for i in mm.instance_count:
			mm.set_instance_transform(i, at_[q[0]][i])
			mm.set_instance_color(i, Color.WHITE * g.randf_range(0.7, 1.0))
func _inside(q: Vector3) -> bool: return allowed(q)
func _wide(q: Vector3) -> bool: return allowed(q)                       # beyond the wall is another way: then there is no wall here
func _chalk() -> void:
	var n := 0
	var all: Array = []
	for k in strokes.size():
		_count.append(n)
		var d := 0.15
		while d < strokes[k].len:
			all.append([k, d])
			d += 0.36
			n += 1
	_count.append(n)
	var q := QuadMesh.new()
	q.size = Vector2(0.46, 0.15)
	q.orientation = PlaneMesh.FACE_Y
	var m := surface("p_chalkline").duplicate() as ShaderMaterial
	m.set_shader_parameter("glow", 0.62)
	q.material = m
	_line = _many(q, n)
	var g := RandomNumberGenerator.new()
	g.seed = 3
	for i in n:
		_line.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw_of(all[i][0], all[i][1]) + PI / 2 + g.randf_range(-0.07, 0.07)), spot(all[i][0], all[i][1]) + Vector3(g.randf_range(-0.03, 0.03), 0.018, g.randf_range(-0.03, 0.03))))
		_line.set_instance_color(i, Color.WHITE)
	_line.visible_instance_count = 0
func _lay() -> void:
	_line.visible_instance_count = mini(_count[now] + int(maxf(0.0, far) / 0.36), _count[now + 1])

# ---------- every step ----------
func _process(dt: float) -> void:
	_t += dt
	var here: Vector3 = who.global_position
	_part(here, dt)
	mine.position = here + Vector3(-sin(who.rotation.y) * 1.3, 2.0, -cos(who.rotation.y) * 1.3)
	mine.light_energy = bright * (1.35 + 0.18 * sin(_t * 11.0) * sin(_t * 4.3))
	_lights(here)
	if not running: return
	_shut = maxf(0.0, _shut - dt)
	_write(here, dt)
	_follow(here, dt)
	_swarm(here)
## Curtains give way to him, and fall shut again behind him.
func _part(here: Vector3, dt: float) -> void:
	for i in data.curtains.size():
		var c: Array = data.curtains[i]
		var d := absf(c[0] - here.x) + absf(c[1] - here.z)
		var base := 0.0 if c[3] else PARTED
		if d > 4.5 and _open[i] <= base: continue
		var want := (0.10 if c[3] else 1.0) if Vector2(c[0] - here.x, c[1] - here.z).length() < (1.05 if c[3] else 1.15) else base
		if want == _open[i]: continue
		if want > base and _open[i] < base + 0.01: Snd.sfx("cloth" if not c[3] else "block", Vector3(c[0], 1.3, c[1]), -3)
		_hang(i, move_toward(_open[i], want, dt * (5.5 if want > base else 1.6)))
	var s: Dictionary = strokes[now]
	var next := -1
	for q in s.curtains: if next < 0 and q[0] > far + 0.25: next = q[1]
	_hand.visible = next >= 0 and _open[next] < 0.75
	if next >= 0:
		var c: Array = data.curtains[next]
		var side := signf(sin(c[2]) * (here.x - c[0]) + cos(c[2]) * (here.z - c[1]))
		var b := Basis(Vector3.UP, c[2] + (0.0 if side > 0.0 else PI))
		var k := clampf(maxf(slate.help, sure), 0.0, 1.0)                    # a smear of chalk; a whole hand once he has needed it
		_hand.transform = Transform3D(b * Basis.from_scale(Vector3.ONE * lerpf(0.85, 1.7, k)), Vector3(c[0], 1.32, c[1]) + b * Vector3(0.30, 0, 0.10))
		_hand.material_override.set_shader_parameter("glow", lerpf(0.05, 0.32, k))
func _lights(here: Vector3) -> void:
	var ahead: Vector3 = here - who.global_basis.z * 2.5
	var best: Array = []
	for q in data.lanterns:
		var d := Vector2(q[0] - ahead.x, q[1] - ahead.z).length()
		if d < 9.0: best.append([d, q])
	best.sort_custom(func(a, b): return a[0] < b[0])
	for i in _lamps.size():
		var o: OmniLight3D = _lamps[i]
		if i >= best.size():
			o.light_energy = 0.0
			continue
		var at_ := Vector3(best[i][1][0], 1.9, best[i][1][1])
		if o.position.distance_to(at_) > 0.1: o.position = at_
		o.light_energy = bright * 1.5 * clampf((9.0 - best[i][0]) / 3.0, 0.0, 1.0) * (0.9 + 0.1 * sin(_t * 9.0 + i * 2.0))
## The chalk goes on only while he walks this stroke from where it ends now.
func _write(here: Vector3, dt: float) -> void:
	var s: Dictionary = strokes[now]
	var q := beside(now, here, far)
	if q.d < half + 0.12 and q.s > far:
		far = q.s
		lost = 0.0
		_lay()
		slate.part = far / s.len
	elif beside(now, here).d > half + 0.3 or q.s < far - 1.5: lost += dt
	slate.lost = lost > 2.0
	if far > s.len - (0.45 if joined(now) else 0.75):
		far = s.len
		_lay()
		wrote.emit(now + 1)
		return
	if _shut > 0.0: return
	for k in strokes.size():                                   # somebody else's black cloth: it leads back to the beginning of his stroke
		if k == now or not strokes[k].dead or joined(k): continue
		if Vector2(here.x - strokes[k].pts[-1].x, here.z - strokes[k].pts[-1].z).length() < 0.55:
			_shut = 1.5
			strayed.emit()
			return
## They follow where he has gone. Who turns back out of a blind alley finds them still behind the corner.
func _follow(here: Vector3, dt: float) -> void:
	if _trail.is_empty():
		var back := Basis(Vector3.UP, yaw_of(now, 0.0)) * Vector3(0, 0, 1)
		for i in range(24, -1, -1): _trail.append([here + back * i, 24.0 - i])
	if here.distance_to(_trail[-1][0]) > 0.3:
		for i in range(_trail.size() - 1, maxi(0, _trail.size() - 90), -1):
			if _trail[-1][1] - _trail[i][1] > 2.0 and here.distance_to(_trail[i][0]) < 0.75:
				_trail.resize(i + 1)
				break
		_trail.append([here, _trail[-1][1] + here.distance_to(_trail[-1][0])])
		if _trail.size() > 400: _trail = _trail.slice(150)
	var p: Player = who
	var fast := Vector2(p.velocity.x, p.velocity.z).length()
	_slow = _slow + dt if fast < 2.4 else minf(_slow, 0.0)
	if _slow < 0.0: _slow = minf(0.0, _slow + dt)
	var rate := (0.55 if behind < hang else -0.8) if fast > 2.4 and lost < 0.6 else -0.85 * ease_ if fast > 2.4 else 0.0 if _slow < 0.5 else (-1.3 if fast > 0.8 else -2.4) * ease_
	behind = clampf(behind + rate * dt, 0.0, gap)
	slate.help = clampf((lost - 4.0) / 5.0, 0.0, 1.0)
func trail_at(back: float) -> Array:                          ## [place, which way they run]
	if _trail.size() < 2:                                       # caught before he had gone a step
		var q := Basis(Vector3.UP, yaw_of(now, 0.0)) * Vector3(0, 0, 1)
		return [spot(now, 0.3) + q * back, -q]
	var want: float = _trail[-1][1] - back
	for i in range(_trail.size() - 1, 0, -1):
		if _trail[i - 1][1] <= want:
			var a: Vector3 = _trail[i - 1][0]
			var b: Vector3 = _trail[i][0]
			return [a.lerp(b, clampf((want - _trail[i - 1][1]) / maxf(0.01, _trail[i][1] - _trail[i - 1][1]), 0.0, 1.0)), (b - a).normalized()]
	return [_trail[0][0], (_trail[1][0] - _trail[0][0]).normalized()]
func _swarm(here: Vector3) -> void:
	if _trail.size() < 2: return
	var eye: Vector3 = (who as Player).cam.global_position
	# the way behind him once, every 0.3 m; each cat only looks itself up
	var P := PackedVector3Array()
	var D := PackedVector3Array()
	var i_ := _trail.size() - 1
	while i_ > 0 and P.size() < 130:
		var want: float = _trail[-1][1] - P.size() * 0.3
		while i_ > 1 and _trail[i_ - 1][1] > want: i_ -= 1
		var a: Vector3 = _trail[i_ - 1][0]
		var b: Vector3 = _trail[i_][0]
		if want < _trail[0][1]: break
		P.append(a.lerp(b, clampf((want - _trail[i_ - 1][1]) / maxf(0.01, _trail[i_][1] - _trail[i_ - 1][1]), 0.0, 1.0)))
		D.append((b - a).normalized())
	if P.size() < 2: return
	for i in shades.cats.size():
		var c: Dictionary = shades.cats[i]
		var f := minf(maxf(0.0, behind + c.back + 0.5 * sin(_t * 1.7 + c.sway)) / 0.3, P.size() - 1.001)
		var n := int(f)
		var at_ := P[n].lerp(P[n + 1], f - n)
		var go := D[n]
		var side := go.cross(Vector3.UP)
		var w := half - 0.13
		var sz: float = c.size * 0.8
		match int(c.side):
			0: shades.lay(i, at_ + side * w + Vector3.UP * (0.05 + c.h * 1.5), go, Vector3.UP, sz, c.long)
			1: shades.lay(i, at_ - side * w + Vector3.UP * (0.05 + c.h * 1.5), go, Vector3.UP, sz, c.long)
			2: shades.lay(i, at_ + side * (c.h - 0.5) * 1.5 + Vector3.UP * 0.03, go, side * (1.0 if i % 2 else -1.0), sz, c.long)
			3: shades.lay(i, at_ + side * (c.h - 0.5) * 1.5 + Vector3.UP * (H - 0.22), go, side * (1.0 if i % 2 else -1.0), sz, c.long)
			_:                                                # a few stand up in the middle of the way and look
				var to := (eye - at_) * Vector3(1, 0, 1)
				shades.lay(i, at_ + side * (c.h - 0.5) * 1.3, to.normalized().cross(Vector3.UP), Vector3.UP, sz * 1.1)
		shades.be(i, Shades.RUN if c.side < 4 else Shades.LOOK if i % 3 else Shades.BACK, c.beat, c.eye if c.side < 4 else 1.0, 0.93)

# ---------- seen from above ----------
func from_above(on := true) -> void:
	_roof.visible = not on
	for m in _walls: m.visibility_range_end = 0.0 if on else 34.0
	env.fog_enabled = not on
	if on: _gaps.visible_instance_count = 0
	mine.visible = not on
	for o in _lamps: o.visible = not on
	for i in _line.instance_count:                                          # over the walls, or they hide half of it
		var t := _line.get_instance_transform(i)
		t.origin.y = H + 0.1 if on else 0.018
		_line.set_instance_transform(i, t)
	var q := _line.mesh as QuadMesh
	q.size = Vector2(0.72, 1.05) if on else Vector2(0.46, 0.15)             # broad enough to be read from the sky
	(q.material as ShaderMaterial).set_shader_parameter("glow", 1.0 if on else 0.62)
	env.ambient_light_energy = 0.55 if on else 0.34
func shot(n: float) -> void:
	_line.visible_instance_count = int(_count[18] * n)
	running = false
## For the tests: is this inside one of the ways?
func allowed(q: Vector3) -> bool:
	for e in data.edges:
		var c := Geometry2D.get_closest_point_to_segment(Vector2(q.x, q.z), Vector2(e[0], e[1]), Vector2(e[2], e[3]))
		if c.distance_to(Vector2(q.x, q.z)) < half + 0.02: return true
	return false
