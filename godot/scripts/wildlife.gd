class_name Wildlife extends Node3D
## The few animals of the valley, as they are in the first days of September with nobody left in the fields: egrets in the cut plots, drongos on the poles, one crow on the torn scarecrow,
## dragonflies low over the bank, frogs that jump into the ditch, bats at the stream when the light goes. The nearer the village the fewer; behind the hedge there is nothing but bats, in the lane nothing at all.
## Nothing here needs people: no kites, no buffalo with a boy on it, no hens on the road.
var who: Player
var hour := 0.0
var birds: Array = []
var flies: Array = []
var bats: Array = []
var frogs: Array = []
var _t := 0.0
var _drops: Array = []

static func _paint(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return m
static func _mesh(tris: Array, m: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in tris: st.add_vertex(v)
	st.generate_normals()
	var i := MeshInstance3D.new()
	i.mesh = st.commit()
	i.material_override = m
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return i
static func _spindle(a: Vector3, b: Vector3, r: float, at := 0.45) -> Array:      # a body: thin at both ends
	var c := a.lerp(b, at)
	var q := [Vector3(r, 0, 0), Vector3(0, r, 0), Vector3(-r, 0, 0), Vector3(0, -r, 0)]
	var out := []
	for i in 4: out.append_array([a, c + q[i], c + q[(i + 1) % 4], b, c + q[(i + 1) % 4], c + q[i]])
	return out
## kind: egret, drongo, crow. -z is forward.
func bird(kind: String, at: Vector3, shy: float, away: Vector3) -> Dictionary:
	var n := Node3D.new()
	add_child(n)
	n.position = at
	n.rotation.y = randf() * TAU
	var S: Array = {"egret": [Color(0.90, 0.90, 0.86), 0.24, 0.50, 0.30], "drongo": [Color(0.05, 0.05, 0.07), 0.12, 0.17, 0.0], "crow": [Color(0.045, 0.045, 0.055), 0.21, 0.36, 0.0]}[kind]
	var m := _paint(S[0])
	var l: float = S[1]
	var body := _spindle(Vector3(0, S[3], l), Vector3(0, S[3] + l * 0.35, -l), l * 0.34)
	if kind == "egret":                                              # neck in an S, yellow bill, black legs
		body += _spindle(Vector3(0, S[3] + 0.06, -0.18), Vector3(0, S[3] + 0.34, -0.22), 0.025) + _spindle(Vector3(0, S[3] + 0.33, -0.16), Vector3(0, S[3] + 0.31, -0.36), 0.030, 0.3)
		var legs := _mesh(_spindle(Vector3(0.03, 0, 0), Vector3(0.03, S[3], 0.02), 0.009) + _spindle(Vector3(-0.03, 0, 0.02), Vector3(-0.03, S[3], 0.02), 0.009), _paint(Color(0.10, 0.10, 0.08)))
		n.add_child(legs)
	else:
		body += _spindle(Vector3(0, l * 0.35, -l * 0.7), Vector3(0, l * 0.42, -l * 1.55), l * 0.22, 0.35)
		if kind == "drongo": body += [Vector3(0, 0, l * 0.7), Vector3(0.07, -0.02, l * 2.6), Vector3(0.02, 0, l * 1.6), Vector3(0, 0, l * 0.7), Vector3(-0.07, -0.02, l * 2.6), Vector3(-0.02, 0, l * 1.6)]     # the forked tail
		else: body += [Vector3(0, 0, l * 0.6), Vector3(0.08, 0, l * 1.7), Vector3(-0.08, 0, l * 1.7)]
	n.add_child(_mesh(body, m))
	var w := []
	for s in [-1, 1]:
		var q := _mesh([Vector3(0, 0, -l * 0.4), Vector3(s * S[2] * 0.55, 0.02, -l * 0.55), Vector3(0, 0, l * 0.45), Vector3(s * S[2] * 0.55, 0.02, -l * 0.55), Vector3(s * S[2], 0, l * 0.25), Vector3(0, 0, l * 0.45)], m)
		q.position = Vector3(s * l * 0.12, S[3] + l * 0.2, 0)
		q.visible = false
		n.add_child(q)
		w.append(q)
	var b := {"n": n, "kind": kind, "shy": shy, "away": away, "wings": w, "fly": -1.0, "v": Vector3.ZERO, "peck": randf() * 5.0, "late": 0.0}
	birds.append(b)
	return b
func dragonfly(at: Vector3) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = at
	n.add_child(_mesh(_spindle(Vector3(0, 0, 0.075), Vector3(0, 0, -0.03), 0.010, 0.8), _paint(Color(0.62, 0.20, 0.08))))
	n.add_child(_mesh([Vector3(0, 0.005, -0.015), Vector3(0.08, 0.012, -0.035), Vector3(0.075, 0.012, 0.005), Vector3(0, 0.005, -0.015), Vector3(-0.08, 0.012, -0.035), Vector3(-0.075, 0.012, 0.005)], _paint(Color(0.80, 0.80, 0.72))))
	flies.append({"n": n, "home": at, "to": at, "wait": randf() * 2.0})
func bat(at: Vector3) -> void:
	var n := Node3D.new()
	add_child(n)
	var m := _paint(Color(0.02, 0.02, 0.025))
	var w := []
	for s in [-1, 1]:
		var q := _mesh([Vector3(0, 0, -0.03), Vector3(s * 0.10, 0.02, -0.06), Vector3(0, 0, 0.05), Vector3(s * 0.10, 0.02, -0.06), Vector3(s * 0.19, 0, 0.03), Vector3(0, 0, 0.05)], m)
		n.add_child(q)
		w.append(q)
	n.visible = false
	bats.append({"n": n, "home": at, "wings": w, "k": randf() * 100.0})
## A frog sits at `at` and jumps to `water` when a foot comes near.
func frog(at: Vector3, water: Vector3) -> void:
	var n := _mesh(_spindle(Vector3(0, 0.02, 0.05), Vector3(0, 0.035, -0.05), 0.030), _paint(Color(0.20, 0.22, 0.10)))
	add_child(n)
	n.position = at
	frogs.append({"n": n, "from": at, "to": water, "t": -1.0})

func _process(dt: float) -> void:
	if not is_instance_valid(who) or not visible: return
	_t += dt
	var g := who.global_position
	for b in birds.duplicate():
		var n: Node3D = b.n
		var d := g.distance_to(n.global_position)
		if b.fly < 0.0:
			if d > 90.0: continue
			b.peck -= dt                                                # looks about, pecks
			if b.peck < 0.0:
				b.peck = randf_range(1.5, 6.0)
				var t := create_tween()
				if b.kind == "egret" and randf() < 0.6:
					t.tween_property(n, "rotation:x", -0.45, 0.25)
					t.tween_property(n, "rotation:x", 0.0, 0.4)
				else: t.tween_property(n, "rotation:y", n.rotation.y + randf_range(-0.8, 0.8), 0.3)
			if d < b.shy:
				b.late += dt
				if b.late > b.get("wait", 0.0): _up(b)
			continue
		b.fly += dt
		var v: Vector3 = b.v
		b.v = v.lerp(b.away.normalized() * (7.5 if b.kind == "egret" else 9.5) + Vector3.UP * (1.9 if b.fly < 3.5 else 0.25), minf(1.0, dt * 1.3))
		n.position += b.v * dt
		n.rotation = Vector3(0, lerp_angle(n.rotation.y, atan2(-b.v.x, -b.v.z), minf(1.0, dt * 5.0)), 0)
		var beat: float = {"egret": 9.0, "drongo": 22.0, "crow": 13.0}[b.kind]
		var a := sin(b.fly * beat) * (0.75 if b.fly < 2.5 or fmod(b.fly, 3.4) < 2.4 else 0.12)
		for i in 2: b.wings[i].rotation.z = (a if i == 1 else -a) + (0.12 if i == 1 else -0.12)
		if b.fly > 22.0:
			birds.erase(b)
			n.queue_free()
	for f in flies:
		var n: Node3D = f.n
		n.visible = hour < 0.9 and g.distance_to(f.home) < 30.0
		if not n.visible: continue
		f.wait -= dt
		if f.wait < 0.0:                                                 # stands in the air, then is somewhere else
			f.wait = randf_range(0.5, 2.6)
			f.to = f.home + Vector3(randf_range(-1.8, 1.8), randf_range(-0.25, 0.5), randf_range(-1.6, 1.6))
		var way: Vector3 = f.to - n.position
		if way.length() > 0.05: n.rotation.y = lerp_angle(n.rotation.y, atan2(-way.x, -way.z), minf(1.0, dt * 9.0))
		n.position += way * minf(1.0, dt * 4.5) + Vector3(0, sin(_t * 9.0 + f.home.x) * 0.004, 0)
	for b in bats:
		var n: Node3D = b.n
		n.visible = hour > 1.15 and hour < 2.75 and g.distance_to(b.home) < 60.0
		if not n.visible: continue
		var k: float = b.k + _t
		var to: Vector3 = b.home + Vector3(sin(k * 1.1) * 6.0 + sin(k * 2.7) * 2.0, sin(k * 1.9) * 0.9 + sin(k * 6.0) * 0.25, cos(k * 0.9) * 5.0 + cos(k * 3.1) * 1.6)
		var way := to - n.position
		n.position = to
		if way.length() > 0.001: n.rotation.y = atan2(-way.x, -way.z)
		for i in 2: b.wings[i].rotation.z = (1 if i == 1 else -1) * sin(k * 27.0) * 0.8
	for f in frogs:
		if f.t < 0.0:
			if Vector2(g.x - f.from.x, g.z - f.from.z).length() < 1.9: f.t = 0.0
			continue
		if f.t >= 1.0: continue
		f.t = minf(1.0, f.t + dt / 0.42)
		f.n.position = f.from.lerp(f.to, f.t) + Vector3.UP * sin(f.t * PI) * 0.38
		if f.t >= 1.0:
			f.n.visible = false
			Snd.sfx("splash", f.to, -7, 1.45)
			_ring(f.to)
func _up(b: Dictionary) -> void:
	b.fly = 0.0
	b.v = b.away.normalized() * 2.0 + Vector3.UP * 3.2
	for w in b.wings: w.visible = true
	var at: Vector3 = b.n.global_position
	Snd.sfx("wings", at, {"egret": -5.0, "drongo": -9.0, "crow": 5.0}[b.kind], {"egret": 0.9, "drongo": 1.3, "crow": 1.0}[b.kind])
	if b.kind == "crow":
		Snd.sfx("crows", at, 4)
		if at.distance_to(who.global_position) < 9.0: who.shake(0.2)
	for o in birds: if o != b and o.fly < 0.0 and o.kind == b.kind and o.n.global_position.distance_to(at) < 9.0 and o.shy < 90.0:       # one goes, all go, each a little later
		o.shy = 99.0
		o["wait"] = randf_range(0.1, 0.9)
func _ring(at: Vector3) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.72, 0.78, 0.74, 0.55)
	var q := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.90
	t.outer_radius = 1.0
	t.rings = 18
	t.ring_segments = 3
	q.mesh = t
	q.material_override = m
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.scale = Vector3(0.05, 0.02, 0.05)
	add_child(q)
	q.position = at + Vector3.UP * 0.02
	var w := create_tween().set_parallel()
	w.tween_property(q, "scale", Vector3(0.75, 0.02, 0.75), 1.5)
	w.tween_property(m, "albedo_color:a", 0.0, 1.5)
	w.chain().tween_callback(q.queue_free)
