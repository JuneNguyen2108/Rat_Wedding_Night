class_name Field extends Place
## The way in: landslide, slope, rice, ditch, cotton tree, broken shrine, stone bridge, village gate. x is east, -z is north, the bridge is 0.
## Nothing here is an invisible wall: the ways of data/field.json have a width, the rice beside them is slow, and it leads him back.
var ways := {}                       ## name -> {pts, len, h}
var open_ways := ["a"]               ## where he may walk now
var to_s := INF                       ## no farther than this along the first of them, for now
var from_s := 0.0                    ## and how far back along the first of them
var hour: float = 0.0: set = _set_hour      ## 0 ten past five, 1 six (the tree), 2 half past six (the hedge), 3 seven (the gate)
var in_rice := false
var sky := MeshInstance3D.new()
var moon_up := 0.0
var crows: Array = []
var flora: Array = []                ## [kind, MultiMeshInstance3D]
var _sky: ShaderMaterial
var _cloth: ShaderMaterial
var _water: ShaderMaterial
var _t := 0.0
var _swell := 0.0
var lag := 1.0                       ## how much the mud holds him
signal waded
var life: Wildlife
var creeping := false                ## the scarecrows come nearer, but only those he is not looking at

const HOURS := [
	{"low": Color("d8d8cc"), "high": Color("aeb8ba"), "side": Color("ffe9b0"), "k": 0.10, "amb": Color(0.86, 0.88, 0.86), "e": 0.98, "sun": 0.62, "sc": Color(1.0, 0.95, 0.84), "fog": Color("d2d2c6"), "f0": 40.0, "f1": 980.0, "red": 0.10},
	{"low": Color("c6b98a"), "high": Color("6f7a7e"), "side": Color("ffcf70"), "k": 0.30, "amb": Color(0.72, 0.74, 0.76), "e": 0.72, "sun": 0.34, "sc": Color(1.0, 0.84, 0.58), "fog": Color("8a8468"), "f0": 26.0, "f1": 760.0, "red": 0.30},
	{"low": Color("727466"), "high": Color("39424a"), "side": Color("c89a58"), "k": 0.20, "amb": Color(0.56, 0.62, 0.70), "e": 0.56, "sun": 0.12, "sc": Color(0.7, 0.75, 0.9), "fog": Color("41484c"), "f0": 14.0, "f1": 330.0, "red": 0.34},
	{"low": Color("3a444c"), "high": Color("1a212b"), "side": Color("4a4238"), "k": 0.16, "amb": Color(0.42, 0.50, 0.62), "e": 0.95, "sun": 0.42, "sc": Color(0.55, 0.66, 0.92), "fog": Color("12171d"), "f0": 5.0, "f1": 70.0, "red": 0.22}]

func _ready() -> void:
	name = "field"
	step_kind = "dirt"
	room_echo = 0.03
	load_model("res://art/field.glb")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	for k in d.ways:
		var pts: Array = []
		var L := 0.0
		for q in d.ways[k]:
			if not pts.is_empty(): L += Vector2(q[0], -q[1]).distance_to(pts[-1].p)
			pts.append({"p": Vector2(q[0], -q[1]), "w": q[2], "s": L})
		ways[k] = {"pts": pts, "len": L, "h": d.heights[k]}
	_plant(JSON.parse_string(FileAccess.get_file_as_string("res://data/flora.json")))
	air(HOURS[0].low, HOURS[0].amb, 1.0, HOURS[0].low, 40, 900)
	sunlight(Vector3(-38, 60, 0), Color.WHITE, 0.5, 40)
	sun.shadow_enabled = false
	var s := SphereMesh.new()
	s.radius = 1150
	s.height = 2300
	s.radial_segments = 24
	s.rings = 14
	_sky = ShaderMaterial.new()
	_sky.shader = preload("res://shaders/sky.gdshader")
	_sky.set_shader_parameter("cloud", load("res://art/tex/sky_cloud.png"))
	_sky.render_priority = -100
	sky.mesh = s
	sky.material_override = _sky
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sky)
	_cloth = surface("cloth_dieu")
	_water = surface("stream")
	for i in 6: crows.append([at("cloth_%d" % i), find("cloth_%d" % i)])
	for m: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q in ["strange_grass", "da_tree", "da_leaves", "da_cut", "da_things"]: find(q).visible = false
	life = Wildlife.new()
	life.who = who
	add_child(life)
	for q in d.life.egret: life.bird("egret", Vector3(q[0], q[2], -q[1]), 19.0, Vector3(-0.5, 0, -1.0))
	for q in d.life.wire: life.bird("drongo", Vector3(q[0], q[2], -q[1]), 9.0, Vector3(randf_range(-1, 1), 0, -1.0))
	life.bird("crow", Vector3(d.life.crow[0], d.life.crow[2], -d.life.crow[1]), 6.5, Vector3(-0.7, 0, 0.7))
	for m: float in [40.0, 58.0, 66.0, 84.0, 103.0]: life.dragonfly(spot_at("b", m) + Vector3(0, 1.15, -1.6 if int(m) % 4 == 0 else 1.6))
	for m: float in [141.0, 149.0, 154.5]: life.frog(spot_at("b", m) + Vector3(-0.85, 0.0, 0.0), Vector3(spot_at("b", m).x - 2.1, -2.0, spot_at("b", m).z))
	for q in [Vector3(26, 5.5, -5), Vector3(8, 5.0, 5), Vector3(2, 4.2, -4), Vector3(-8, 5.5, -9)]: life.bat(q)
	hour = 0.0
	start = Transform3D(Basis(Vector3.UP, yaw_at("a", 6.0)), spot_at("a", 6.0))
	(who as Player).cam.far = 1300.0

## What grows on cards: crossed pictures in groups, so that only those before his eyes are drawn. width, height, cards, group (m), seen from (m), sway, two colours it lies between
const KINDS := {
	"rice": ["rice_card", 0.86, 0.94, 3, 24.0, 95.0, 0.05, Color(0.92, 0.86, 0.62), Color(1.0, 0.95, 0.80)],
	"rice_g": ["rice_card", 0.86, 0.90, 3, 24.0, 95.0, 0.05, Color(0.60, 0.80, 0.42), Color(0.74, 0.88, 0.52)],
	"tuft": ["tuft", 0.95, 0.62, 3, 24.0, 62.0, 0.09, Color(0.80, 0.90, 0.72), Color(1.05, 1.05, 0.86)],
	"low": ["grass_low", 0.92, 0.34, 2, 16.0, 38.0, 0.05, Color(0.98, 1.0, 0.78), Color(1.24, 1.16, 0.92)],
	"fern": ["fern", 1.10, 0.80, 3, 24.0, 60.0, 0.05, Color(0.62, 0.66, 0.52), Color(1.0, 0.96, 0.80)],
	"bush": ["bush", 1.9, 1.35, 3, 90.0, 2000.0, 0.0, Color(0.55, 0.62, 0.50), Color(0.95, 0.98, 0.80)],
	"reed": ["reed", 1.05, 2.1, 3, 40.0, 160.0, 0.07, Color(0.70, 0.74, 0.62), Color(1.0, 1.0, 0.90)],
	"corn": ["corn", 1.45, 1.75, 2, 24.0, 90.0, 0.04, Color(0.80, 0.86, 0.66), Color(1.05, 1.02, 0.84)],
	"cassava": ["cassava", 1.6, 1.7, 2, 24.0, 90.0, 0.04, Color(0.80, 0.88, 0.70), Color(1.05, 1.04, 0.86)],
	"greens": ["greens", 0.72, 0.34, 2, 24.0, 45.0, 0.01, Color(0.80, 0.88, 0.70), Color(1.05, 1.05, 0.90)],
	"palm": ["co_palm", 5.0, 7.0, 2, 90.0, 900.0, 0.004, Color(0.78, 0.84, 0.70), Color(1.0, 1.0, 0.86)],
	"areca": ["areca_far", 4.2, 9.0, 2, 90.0, 900.0, 0.004, Color(0.80, 0.86, 0.74), Color(1.0, 1.0, 0.88)],
	"tree": ["tree_far", 5.6, 9.6, 2, 120.0, 3000.0, 0.0, Color(0.55, 0.62, 0.54), Color(1.0, 0.98, 0.80)],
	"bamboo": ["bamboo_far", 8.0, 9.4, 3, 60.0, 900.0, 0.004, Color(0.66, 0.70, 0.56), Color(1.0, 0.98, 0.84)]}
func _plant(all: Dictionary) -> void:
	for kind: String in KINDS:
		var K: Array = KINDS[kind]
		var a: Array = all[kind]
		var meshes: Array = [_card(K, 0), _card(K, 1)] if kind in ["tree", "tuft"] else [_card(K, -1)]
		var cell: float = K[4] * (_wide(K) if web else 1.0)
		var groups := {}
		for i in range(0, a.size(), 6):
			if web and (i / 6) % 2 == 1 and not kind.begins_with("rice"): continue      # the browser gets half of it
			var g := Vector3i(floori(a[i] / cell), floori(a[i + 1] / cell), (i / 6) % meshes.size())
			if not groups.has(g): groups[g] = []
			groups[g].append(i)
		for g: Vector3i in groups:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = meshes[g.z]
			mm.instance_count = groups[g].size()
			var c := Vector3((g.x + 0.5) * cell, 0, (g.y + 0.5) * cell)
			for n in groups[g].size():
				var i: int = groups[g][n]
				mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, a[i + 3]) * Basis(Vector3.RIGHT, a[i + 4]) * Basis.from_scale(Vector3.ONE * a[i + 5]), Vector3(a[i], a[i + 2], a[i + 1]) - c))
				mm.set_instance_color(n, K[7].lerp(K[8], fposmod(a[i + 3] * 7.7 + a[i + 5] * 3.1, 1.0)))
			var m := MultiMeshInstance3D.new()
			m.multimesh = mm
			m.position = c
			m.visibility_range_end = K[5] * (0.6 if web and K[5] < 500.0 else 1.0) + (cell - K[4]) * 0.35
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(m)
			flora.append([kind, m])
## Every bed of plants is one order to the graphics card, and orders are what a telephone is slow at: the browser gets fewer, larger beds.
func _wide(K: Array) -> float: return 2.0 if K[4] < 60.0 else 2.5
## The browser on a weak computer: plants are left out sooner (level 0 to 5 of web_demo.gd).
func thin(level: int) -> void:
	for f in flora:
		var K: Array = KINDS[f[0]]
		var far: float = K[5]
		var m: MultiMeshInstance3D = f[1]
		if far < 500.0: m.visibility_range_end = far * [0.6, 0.6, 0.55, 0.5, 0.42, 0.34, 0.28, 0.24][level] + (_wide(K) - 1.0) * K[4] * 0.35
		elif level >= 4: m.visibility_range_end = [700.0, 420.0, 300.0, 240.0][level - 4]
		m.multimesh.visible_instance_count = -1 if level < 4 else maxi(1, int(m.multimesh.instance_count * [0.75, 0.6, 0.5, 0.4][level - 4]))
func _card(K: Array, half: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u0 := 0.0 if half < 1 else 0.5
	var u1 := 0.5 if half == 0 else 1.0
	for k: int in K[3]:
		var x := Vector3(K[1] * 0.5, 0, 0).rotated(Vector3.UP, PI * k / K[3])
		var up: Vector3 = Vector3.UP * K[2]
		var q := [[-x, Vector2(u0, 1)], [x, Vector2(u1, 1)], [x + up, Vector2(u1, 0)], [-x + up, Vector2(u0, 0)]]
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3.UP)
			st.set_uv(q[i][1])
			st.set_color(Color(0.55, 0.55, 0.55) * (1.5 if K[0] == "grass_low" else 1.0) if q[i][1].y > 0.5 else Color.WHITE)
			st.add_vertex(q[i][0])
	var m := surface(K[0]).duplicate() as ShaderMaterial
	m.set_shader_parameter("sway", K[6])
	st.set_material(m)
	return st.commit()

# ---------- the ways ----------
## The nearest point of a way: {d, s, half, p}
func on_way(k: String, q: Vector2) -> Dictionary:
	var best := {"d": 1e9}
	var P: Array = ways[k].pts
	for i in P.size() - 1:
		var a: Vector2 = P[i].p
		var b: Vector2 = P[i + 1].p
		var t := clampf((q - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
		var c := a.lerp(b, t)
		var d := q.distance_to(c)
		if d < best.d: best = {"d": d, "s": lerpf(P[i].s, P[i + 1].s, t), "half": lerpf(P[i].w, P[i + 1].w, t), "p": c}
	return best
func point(k: String, s: float) -> Vector2:
	var P: Array = ways[k].pts
	for i in P.size() - 1: if s <= P[i + 1].s: return P[i].p.lerp(P[i + 1].p, clampf((s - P[i].s) / (P[i + 1].s - P[i].s), 0.0, 1.0))
	return P[-1].p
func spot_at(k: String, s: float) -> Vector3:
	var q := point(k, s)
	var h: Array = ways[k].h
	var i := clampf(s / 2.0, 0.0, h.size() - 1.001)
	return Vector3(q.x, lerpf(h[int(i)], h[int(i) + 1], i - int(i)) + 0.06, q.y)
func yaw_at(k: String, s: float) -> float:
	var d := point(k, s + 1.5) - point(k, s - 0.5)
	return atan2(-d.x, -d.y)
func along(k: String) -> float:                       ## how far he has come on this way
	var g := who.global_position
	return on_way(k, Vector2(g.x, g.z)).s
func rice_side(k: String, x: float) -> float: return 0.95 if k == "b" and x > 78.5 else 0.0      ## metres of mud he may wade into
func _limit(q: Vector2) -> Dictionary:
	var best := {"over": 1e9}
	for k in open_ways:
		var w := on_way(k, q)
		if k == open_ways[0] and w.s < from_s:
			w.p = point(k, from_s)
			w.d = q.distance_to(w.p)
			w.s = from_s
		if k == open_ways[0] and w.s > to_s:
			w.p = point(k, to_s)
			w.d = q.distance_to(w.p)
			w.s = to_s
		var over: float = w.d - w.half - rice_side(k, q.x)
		if over < best.over:
			best = w
			best["over"] = over
			best["rice"] = rice_side(k, q.x) > 0.0 and w.d > w.half + 0.22
	return best
func allowed(q: Vector3) -> bool:                              ## for the tests: may he stand here?
	if q.z < -7.0 and q.z > -46.0 and absf(q.x - 71.0) < EDGE + 0.02 and absf((Vector2(q.x, q.z) - PLANK).dot(PLANK_WAY.orthogonal())) > 0.26: return false
	return _limit(Vector2(q.x, q.z)).over <= 0.02
func _physics_process(dt: float) -> void:
	var p: Player = who
	if p.seat != Vector3.INF or not p.is_physics_processing(): return
	var q := Vector2(p.global_position.x, p.global_position.z)
	var w := _limit(q)
	if w.over > 0.0 and w.over < 30.0:
		var d: Vector2 = (w.p - q).normalized() * minf(w.over, maxf(w.over * 12.0 * dt, 3.6 * dt))
		p.carry(Vector3(d.x, 0, d.y))
	_keep_dry(p, dt)
	if w.get("rice", false) != in_rice:
		in_rice = not in_rice
		step_kind = "mud" if in_rice else "dirt"
		if in_rice: waded.emit()
	p.speed_scale = move_toward(p.speed_scale, 0.42 if in_rice else lag, dt * 3.0)

## The ditch has steep sides: whoever slid in never got out again. So it has a lid nobody sees (art/field.py), he stops at its edge, and on the plank he keeps his feet on the wood.
const PLANK := Vector2(70.85, -13.75)
const PLANK_WAY := Vector2(0.932, -0.362)
const EDGE := 1.35
var _bank := 0.0             ## which side he is on
var _planked := false
func _keep_dry(p: Player, dt: float) -> void:
	var g := p.global_position
	var dx := g.x - 71.0
	if g.z > -7.0 or g.z < -46.0 or absf(dx) > 6.0: return
	if absf(dx) >= EDGE:
		_bank = signf(dx)
		_planked = false
		return
	if absf(dx) > 0.9 or _bank == 0.0: _bank = signf(dx) if dx != 0.0 else 1.0
	var side := PLANK_WAY.orthogonal()
	var off := (Vector2(g.x, g.z) - PLANK).dot(side)
	var leaving := Vector2(p.velocity.x, p.velocity.z).normalized().dot(side) * signf(off) > 0.6      # he walks away from the plank
	if absf(off) < 0.30: _planked = true
	elif absf(off) > 1.1: _planked = false
	if _planked and absf(dx) < 1.2:                       # on the wood
		var back: Vector2 = -side * signf(off) * minf(maxf(absf(off) - 0.24, 0.0), 3.2 * dt)
		p.carry(Vector3(back.x, 0, back.y))
	elif not _planked:                                    # at the edge; the foot finds the plank by itself
		p.carry(Vector3(clampf(_bank * EDGE - dx, -4.0 * dt, 4.0 * dt), 0, 0))
		if absf(off) < 1.8 and not leaving:
			var to: Vector2 = -side * signf(off) * 1.8 * dt
			p.carry(Vector3(to.x, 0, to.y))

# ---------- light, wind ----------
func _set_hour(v: float) -> void:
	hour = clampf(v, 0.0, 3.0)
	if life: life.hour = hour
	var i := mini(int(hour), 2)
	var a: Dictionary = HOURS[i]
	var b: Dictionary = HOURS[i + 1]
	var t := hour - i
	var low: Color = a.low.lerp(b.low, t)
	if _sky:
		_sky.set_shader_parameter("low", low)
		_sky.set_shader_parameter("high", a.high.lerp(b.high, t))
		_sky.set_shader_parameter("side", a.side.lerp(b.side, t))
		_sky.set_shader_parameter("side_k", lerpf(a.k, b.k, t))
	env.background_color = a.fog.lerp(b.fog, t)
	env.fog_light_color = a.fog.lerp(b.fog, t)
	env.ambient_light_color = a.amb.lerp(b.amb, t)
	env.ambient_light_energy = lerpf(a.e, b.e, t)
	env.fog_depth_begin = lerpf(a.f0, b.f0, t)
	env.fog_depth_end = lerpf(a.f1, b.f1, t)
	sun.light_energy = lerpf(a.sun, b.sun, t)
	sun.light_color = a.sc.lerp(b.sc, t)
	if _cloth: _cloth.set_shader_parameter("glow", lerpf(a.red, b.red, t))
	Mood.night = [0.05, 0.36, 0.52, 0.80][i] + ([0.36, 0.52, 0.80][i] - [0.05, 0.36, 0.52][i]) * t if i < 3 else 0.8
## All six cloths fill at the same moment. The rice does not move.
func gust() -> void:
	var t := create_tween()
	t.tween_property(self, "_swell", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_swell", 0.35, 0.8).set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_swell", 0.0, 1.6).set_trans(Tween.TRANS_SINE)
	for c in crows: if c[0].distance_to(who.global_position) < 60.0: Snd.sfx("cloth_wind", c[0], 4)
## The end of the chapter: no colour, no way, only the six of them, close by.
func blank() -> void:
	life.visible = false
	sky.visible = false
	env.background_color = Color(0.94, 0.94, 0.93)
	env.fog_light_color = Color(0.94, 0.94, 0.93)
	env.fog_depth_begin = 0.5
	env.fog_depth_end = 15.0
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 1.7
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.55
	_cloth.set_shader_parameter("glow", 0.75)
	var here := point("b", 60.0)
	for i in 6:
		var foot := (find("crow_%d" % i).global_transform * find("crow_%d" % i).get_aabb()).position.y
		var to := Vector2(here.x - 6.2 - 0.35 * absf(i - 2.5), here.y + (i - 2.5) * 1.7)
		for n in ["crow_%d" % i, "cloth_%d" % i, "tie_%d" % i]:
			var m := find(n)
			var c: Vector3 = crows[i][0]
			m.position += Vector3(to.x - c.x, spot_at("b", 66.0).y - 0.5 - foot, to.y - c.z)
func _creep(dt: float) -> void:
	var cam: Camera3D = (who as Player).cam
	for i in crows.size():
		var c: Vector3 = crows[i][0]
		var d := c - cam.global_position
		d.y = 0.0
		if i == 1 or d.length() < 9.0 or d.length() > 80.0 or (-cam.global_basis.z).angle_to(d) < 1.0: continue
		var by := -d.normalized() * dt * 0.9
		crows[i][0] = c + by
		for n in ["crow_%d" % i, "cloth_%d" % i, "tie_%d" % i]: find(n).position += by
func _process(dt: float) -> void:
	if creeping: _creep(dt)
	_t += dt
	sky.global_position = who.global_position
	_water.set_shader_parameter("slide", Vector2(0.0, _t * 0.035))
	for c in crows: c[1].scale = Vector3(1.0 + 0.34 * _swell + 0.02 * _swell * sin(_t * 17.0), 1.0, 1.0 + 0.62 * _swell)
func _exit_tree() -> void:
	_cloth.set_shader_parameter("glow", 0.0)
	_water.set_shader_parameter("slide", Vector2.ZERO)
	(who as Player).cam.far = 90.0

# ---------- pictures ----------
func shot(n: float) -> void: hour = n * 3.0
func views() -> Dictionary:
	var v := {}
	for q in [["slide", "a", 5.0, 0, -4], ["slide2", "a", 13.0, 0, 0], ["valley", "a", 62.0, 0, -5], ["valley_l", "a", 62.0, 50, -5], ["valley_r", "a", 62.0, -50, -5], ["slope", "a", 86.0, 0, -4], ["behind", "a", 62.0, 180, 2], ["bank", "b", 18.0, 0, -4], ["bank_l", "b", 30.0, 60, -6], ["work", "b", 46.0, 10, -34], ["crow", "b", 73.0, 78, -4], ["bank2", "b", 100.0, 0, 0], ["ditch", "b", 139.0, 0, -12], ["water", "b", 147.0, 78, -40],
		["tree", "b", 158.0, 0, 12], ["trunk", "b", 168.6, 0, 0], ["edge", "b", 186.0, 0, 0], ["shrine", "s", 19.0, 0, -14], ["hedge", "b", 194.0, 0, 0], ["to_bridge", "b", 212.0, 0, -2], ["bridge", "b", 226.0, 0, -8], ["stream", "b", 230.0, 80, -20], ["gate", "b", 240.0, 0, 2], ["gate2", "b", 247.0, 0, 6], ["inside", "b", 254.0, 0, 0], ["back", "b", 244.0, 180, 4]]:
		var g := spot_at(q[1], q[2])
		v[q[0]] = [g.x, g.y + 1.6, g.z, rad_to_deg(yaw_at(q[1], q[2])) + q[3], q[4]]
	var t := at("nghenh")
	v["paper"] = [t.x, t.y, t.z - 1.0, 180, 0]
	return v

## The banyan of scene 21. In the afternoon it was not there. What is cut into it stands nowhere else: who forgets it walks back.
## Returns the middle of the writing and the way it faces.
func banyan(words: String) -> Dictionary:
	for q in ["da_tree", "da_leaves", "da_cut", "da_things"]: find(q).visible = true
	var c: AABB = find("da_cut").global_transform * find("da_cut").mesh.get_aabb()
	var foot := Vector3(141.0, c.position.y - 1.0, -61.0)
	var out_ := Vector3(cos(deg_to_rad(-68.0)), 0.0, -sin(deg_to_rad(-68.0)))
	wall(Place.box(foot.x, foot.y - 1.0, foot.z, 2.3, 5.0, 2.3))
	var at_ := foot + out_ * 1.215 + Vector3.UP * (c.position.y + c.size.y * 0.52 - foot.y)
	var rows := words.split(" / ")
	var side := Vector3.UP.cross(out_)
	for i in rows.size():
		for deep in 2:                                                       # a cut: dark, with one pale edge where the light catches
			var l := Label3D.new()
			l.text = rows[i]
			l.font = load("res://fonts/BeVietnamPro-SemiBold.ttf") if ResourceLoader.exists("res://fonts/BeVietnamPro-SemiBold.ttf") else null
			l.font_size = 46 if i < 3 else 22
			l.pixel_size = 0.0036
			l.outline_size = 0
			l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			l.modulate = Color(0.10, 0.045, 0.02) if deep else Color(0.96, 0.84, 0.62)
			l.shaded = true
			l.render_priority = deep
			add_child(l)
			l.global_basis = Basis(side, Vector3.UP, out_) * Basis(Vector3.BACK, [0.035, -0.045, 0.02, -0.02, 0.03][i % 5])
			l.global_position = at_ + Vector3.UP * ([0.42, 0.21, 0.0, -0.22, -0.34][i % 5]) + side * [0.03, -0.05, 0.02, 0.0, 0.01][i % 5] + out_ * (0.006 if deep else 0.003) + (side * 0.006 - Vector3.UP * 0.006) * (1 - deep)
	lamp(foot + out_ * 2.0 + Vector3.UP * 1.2, Color(1.0, 0.66, 0.34), 1.15, 4.6, false)
	return {"at": at_, "out": out_}
