class_name Drain extends Place
## The drains under the town (art/drain.py): rooms with round mouths, crooked pipes between them, up and down; and the street at their end. The water comes after him.
## Everything has its distance from the beginning (s): by it the water knows where it is, and the story how far he has come.
const VIEWS := {"way": [0, 1.2, 10, 0, 0], "fork": [0, 1.3, -0.6, -40, -2], "loop": [10.5, 0.2, -16.6, 40, 0], "squeeze": [12.6, 0.1, -25, -40, 0], "chain": [22.0, 0.3, -28, -90, 12], "above": [27.5, 3.5, -28, 90, -25], "slide": [22.6, 1.6, -41, 180, -14], "five": [15, 1.3, -64.6, 0, 0], "street": [18.3, 1.2, -80.6, 0, 24], "box": [16, 6, -84.6, -24, 20]}
var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/drain.json"))
var pipes: Array = []                ## {kind, a, b, s, end, p: points}
var road: Array = []                 ## the right way: [s, point]
var water := MeshInstance3D.new()
var tide := -99.0: set = _set_tide       ## how far the water has come
var drops: CPUParticles3D
var holes: Array = []                ## the light through the slabs
var _flash := 0.0
var _storm := 4.0
var storm := false
static func v3(q: Array) -> Vector3: return Vector3(q[0], q[2], -q[1])
func _ready() -> void:
	name = "drain"
	load_model("res://art/drain.glb")
	step_kind = "rat"
	room_echo = 0.34
	start = Transform3D(Basis(), Vector3(0, 0.05, 10.6))
	air(Color(0.012, 0.016, 0.026), Color(0.50, 0.60, 0.64), 1.0, Color(0.012, 0.017, 0.020), 3.0, 26.0)
	for q in data.pipes:
		var P: Array = q.p.map(v3)
		gallery(P, q.half, q.top, q.shut)
		var L := 0.0
		for i in P.size() - 1: L += P[i].distance_to(P[i + 1])
		pipes.append({"kind": q.kind, "a": int(q.a), "b": int(q.b), "s": float(q.s), "end": float(q.s) + L, "p": P})
	for q in pipes:
		if q.kind not in ["in", "on"]: continue
		var s: float = q.s
		if q.kind == "on" and q.a == 2:                    # up the chain
			road.append([s - 3.4, foot()])
			road.append([s - 0.2, top()])
		for i in q.p.size():
			if i > 0: s += q.p[i].distance_to(q.p[i - 1])
			road.append([s, q.p[i]])
		if q.kind == "on": lamp(q.p[q.p.size() / 2] + Vector3.UP * 1.7, Color(0.50, 0.70, 0.64), 1.0, 7.0)
	for i in data.rooms.size():
		var r: Array = data.rooms[i]
		var c := Vector3((r[0] + r[2]) * 0.5, r[4], -(r[1] + r[3]) * 0.5)
		var l := SpotLight3D.new()                         # street light through the joints of the slabs
		l.position = c + Vector3([-1.2, 1.3, 0.2][i % 3], r[5] + 0.6, 0)
		l.rotation.x = -PI / 2
		l.light_color = Color(0.86, 0.80, 0.58)
		l.light_energy = 9.0
		l.spot_range = r[5] + 3.2
		l.spot_angle = 46.0
		add_child(l)
		holes.append(l)
		lamp(c + Vector3.UP * 2.3, Color(0.70, 0.74, 0.62), 0.7, 7.5)
	lamp(top() + Vector3(-0.8, 1.5, 0), Color(0.62, 0.74, 0.70), 0.9, 4.5)
	var e := Vector3(data.mouth[0], 0, -data.mouth[1])
	lamp(e + Vector3(0.5, 8.0, -7.0), Color(1.0, 0.82, 0.50), 5.0, 22.0)
	lamp(e + Vector3(0.0, 1.5, 0.8), Color(0.9, 0.8, 0.55), 1.0, 5.0)
	lamp(e + Vector3(-7.0, 12.0, -21.0), Color(1.0, 0.80, 0.48), 6.0, 22.0)
	lamp(e + Vector3(1.5, 10.0, -7.2), Color(1.0, 0.86, 0.60), 1.6, 7.0)
	_sea()
	drops = particles(Color(0.7, 0.8, 0.85, 0.5), 60, 0.7, Vector3.ZERO, Vector3(1.0, 0.1, 1.0), 0.05)
	drops.gravity = Vector3(0, -5, 0)
	drops.initial_velocity_max = 2.4
	drops.emitting = false
	Mood.night = 0.85
func foot() -> Vector3: return Vector3(data.climb[0], data.climb[2], -data.climb[1])
func top() -> Vector3: return Vector3(data.climb[0], data.climb[3], -data.climb[1])
## The sheet of water for everything, once; the shader shows what the front has passed.
func _sea() -> void:
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	var grid := func(g: Array, deep: Vector2, n0: int):                      # g: rows of [point, s, across]
		for row in g:
			for q in row:
				t.set_uv(Vector2(q[1], q[2]))
				t.set_uv2(deep)
				t.add_vertex(q[0])
		var w: int = g[0].size()
		for j in g.size() - 1:
			for i in w - 1:
				var a := n0 + j * w + i
				for q in [a, a + 1, a + w, a + 1, a + w + 1, a + w]: t.add_index(q)
		return n0 + g.size() * w
	for q in pipes:
		var g: Array = []
		var s: float = q.s
		for i in q.p.size():
			if i > 0: s += q.p[i].distance_to(q.p[i - 1])
			var d: Vector3 = (q.p[mini(i + 1, q.p.size() - 1)] - q.p[maxi(i - 1, 0)]) * Vector3(1, 0, 1)
			var side := d.normalized().cross(Vector3.UP)
			var row: Array = []
			for k in 4: row.append([q.p[i] + side * lerpf(-1.22, 1.22, k / 3.0), s, k * 0.8])
			g.append(row)
		n = grid.call(g, Vector2(1.75, 0.22), n)
	for i in data.rooms.size():
		var r: Array = data.rooms[i]
		var in_ := Vector2(data.into[i][0], data.into[i][1])
		var g: Array = []
		for j in 7:
			var row: Array = []
			for k in 9:
				var at_ := Vector2(lerpf(r[0], r[2], k / 8.0), lerpf(r[1], r[3], j / 6.0))
				row.append([Vector3(at_.x, r[4], -at_.y), data.at[i] + at_.distance_to(in_), at_.x])
			g.append(row)
		n = grid.call(g, Vector2(3.7, 0.40) if i == 2 else Vector2(1.75, 0.22), n)
	water.mesh = t.commit()
	water.mesh.custom_aabb = AABB(Vector3(-20, -4, -90), Vector3(80, 12, 110))
	water.material_override = ShaderMaterial.new()
	water.material_override.shader = preload("res://shaders/flood.gdshader")
	water.material_override.set_shader_parameter("tex", load("res://art/tex/stream.png"))
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.visible = false
	add_child(water)
func _set_tide(v: float) -> void:
	tide = v
	water.visible = v > -50.0
	water.material_override.set_shader_parameter("front", v)
	if drops and v > -50.0:
		drops.emitting = true
		drops.position = spot(v) + Vector3.UP * 0.9
## The point of the right way at this distance.
func spot(s: float) -> Vector3:
	for i in range(1, road.size()):
		if road[i][0] >= s: return road[i - 1][1].lerp(road[i][1], clampf(inverse_lerp(road[i - 1][0], road[i][0], s), 0.0, 1.0))
	return road[-1][1]
## The right way from here to there, a step every two metres.
func way(from: float, to: float) -> Array:
	var out: Array = []
	var s := from
	while s < to:
		out.append(spot(s))
		s += 1.9
	out.append(spot(to))
	return out
## Where is he? {s, pipe (or -1), room (or -1), in: metres into the pipe}
func where(at_: Vector3) -> Dictionary:
	for i in data.rooms.size():
		var r: Array = data.rooms[i]
		if at_.x > r[0] and at_.x < r[2] and -at_.z > r[1] and -at_.z < r[3] and at_.y > r[4] - 1.0 and at_.y < r[4] + r[5]:
			return {"s": data.at[i] + Vector2(at_.x, -at_.z).distance_to(Vector2(data.into[i][0], data.into[i][1])), "pipe": -1, "room": i, "in": 0.0}
	var best := 1e9
	var found := {"s": 0.0, "pipe": 0, "room": -1, "in": 0.0}
	for k in pipes.size():
		var P: Array = pipes[k].p
		var s: float = pipes[k].s
		for i in P.size() - 1:
			var L: float = P[i].distance_to(P[i + 1])
			var q := Geometry3D.get_closest_point_to_segment(at_, P[i], P[i + 1])
			var d := q.distance_squared_to(at_)
			if d < best:
				best = d
				var here: float = s + q.distance_to(P[i])
				found = {"s": here, "pipe": k, "room": -1, "in": here - pipes[k].s}
			s += L
	return found
func mouth_of(i: int) -> Vector3:                          ## where it goes on from room i: a few steps into the right pipe
	for q in pipes: if q.kind == "on" and q.a == i: return q.p[mini(5, q.p.size() - 1)] + Vector3.UP * 0.9
	return Vector3.ZERO
func _process(dt: float) -> void:
	if not storm: return
	_storm -= dt
	if _storm < 0.0:                                         # lightning through the joints of the slabs, and then the thunder
		_storm = randf_range(6.0, 11.0)
		_flash = 1.0
		get_tree().create_timer(randf_range(0.3, 1.1)).timeout.connect(func(): if storm: Snd.sfx("thunder", Vector3.INF, randf_range(-9, -3), randf_range(0.85, 1.1)))
	_flash = maxf(0.0, _flash - dt * 2.6)
	for l in holes:
		l.light_energy = 9.0 + 60.0 * _flash * (0.5 + 0.5 * sin(_flash * 30.0))
		l.light_color = Color(0.86, 0.80, 0.58).lerp(Color(0.74, 0.84, 1.0), minf(1.0, _flash * 1.5))
## He comes out: above him is a street at night, houses, lit windows, a sky.
func outdoors() -> void:
	var e := Vector3(data.mouth[0], 0, -data.mouth[1])
	var pane := StandardMaterial3D.new()
	pane.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pane.disable_fog = true
	pane.albedo_color = Color(0.86, 0.58, 0.24)
	for w in [[-16.0, 12.6], [-12.8, 12.6], [-4.4, 13.4], [5.0, 14.6], [7.6, 14.6], [15.0, 12.0]]:
		for k in 4:                                       # four panes with a cross between
			var q := MeshInstance3D.new()
			q.mesh = QuadMesh.new()
			q.mesh.size = Vector2(0.84, 1.2)
			q.material_override = pane
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(q)
			q.position = e + Vector3(w[0] + (k % 2) * 0.98, w[1] + (k / 2) * 1.36, -26.7)
	lamp(e + Vector3(8.0, 9.0, -20.0), Color(1.0, 0.82, 0.52), 5.0, 20.0)
	lamp(e + Vector3(-9.0, 9.0, -20.0), Color(0.80, 0.86, 1.0), 4.0, 20.0)
	create_tween().tween_property(env, "fog_depth_end", 75.0, 1.5)
	create_tween().tween_property(env, "background_color", Color(0.050, 0.062, 0.100), 1.5)
func shot(n: float) -> void:
	if n > 0.1: tide = n * 140.0
