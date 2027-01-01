class_name Omen extends Node3D
## The field when it is no longer a field (end of Chapter 1, beginning of Chapter 2): the sky breathes with the drum, the electric poles bow to him, the same pole comes again,
## and over his head, on a road that hangs the other way up, they walk with their lanterns and their box. Way "b" is straight here (x = 206 - s, z = -56).
const GAP := 6.0                        ## from pole to pole: the road may be folded by any multiple of it, and nobody can tell
const SEG := 7
const HIGH := 7.4
const OVER := 9.4                      ## how high the other road hangs
const LINE := -56.0
var f: Field
var who: Player
var first := 0.0                        ## along the way: the first pole
var breathing := 0.0                    ## 0 the sky of the field, 1 it is red and it breathes
var greet := false                      ## the poles bow
var marked := 0.0                       ## this one (metres along the way) wears a red rag
var tied := false                       ## and now all of them do
var folds := 0
var walkers: Array = []
var _bent := PackedFloat32Array()
var _said := PackedByteArray()
var _pole: MultiMesh
var _arm: MultiMesh
var _rag: MultiMesh
var _over := Node3D.new()
var _march: AudioStreamPlayer3D
var _go := 0.0
var _t := 0.0
var _from: Array = []
static func open(to: Field, p: Player, from: float, n := 9, red := 0.0) -> Omen:
	var o := Omen.new()
	o.f = to
	o.who = p
	o.first = from
	o.marked = red
	to.add_child(o)
	o._poles(n * 2)
	o._from = [to._sky.get_shader_parameter("low"), to._sky.get_shader_parameter("high"), to.env.fog_light_color, to.env.ambient_light_color]
	for k in ["pole_b0", "pole_b1", "pole_b2"]: if to.find(k): to.find(k).visible = false       # mine stand in their place, and can bend
	return o
func _many(m: Mesh, n: int, mat: String) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = m
	mm.instance_count = n
	for i in n: mm.set_instance_color(i, Color.WHITE)
	var o := MultiMeshInstance3D.new()
	o.multimesh = mm
	o.material_override = Place.surface(mat)
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.custom_aabb = AABB(Vector3(0, -5, LINE - 12), Vector3(206, 24, 24))
	add_child(o)
	return mm
func _poles(n: int) -> void:
	var b := BoxMesh.new()
	b.size = Vector3(0.24, HIGH / SEG * 1.06, 0.24)
	_pole = _many(b, n * SEG, "concrete")
	var a := BoxMesh.new()
	a.size = Vector3(0.09, 0.09, 1.5)
	_arm = _many(a, n * 2, "rust")
	var r := BoxMesh.new()
	r.size = Vector3(0.29, 0.20, 0.29)
	_rag = _many(r, n, "red_cloth")
	_bent.resize(n)
	_said.resize(n)
	for i in n: _stand(i)
func _foot(i: int) -> Vector3:
	var s := first + (i / 2) * GAP
	return Vector3(206.0 - s, f.spot_at("b", clampf(s, 2.0, 124.0)).y - 0.25, LINE + (3.1 if i % 2 else -3.1))
func _stand(i: int) -> void:
	var at_ := _foot(i)
	var to := -1.0 if i % 2 else 1.0                              # towards the road
	var a := 0.0
	for k in SEG:
		a += _bent[i] * 0.42 * pow((k + 0.5) / SEG, 0.8)
		var b := Basis(Vector3.RIGHT, a * to)
		var up := b * Vector3.UP * (HIGH / SEG)
		_pole.set_instance_transform(i * SEG + k, Transform3D(b.scaled_local(Vector3(1.0 - 0.06 * k, 1, 1.0 - 0.06 * k)), at_ + up * 0.5))
		at_ += up
		if k >= SEG - 2: _arm.set_instance_transform(i * 2 + k - SEG + 2, Transform3D(b, at_ - up * 0.25))
	var ragged := tied or i % 2 == 1 and is_equal_approx(first + (i / 2) * GAP, marked)
	_rag.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, _bent[i] * 0.10 * to), _foot(i) + Vector3.UP * 1.75) if ragged else Transform3D(Basis.from_scale(Vector3.ONE * 0.001), _foot(i)))
## The road that hangs over this one, and who walks there.
func above(n := 8, behind := 9.0) -> void:
	add_child(_over)
	_over.position = Vector3(206.0 - here() - 12.0, OVER + f.spot_at("b", first + 20.0).y, LINE)
	_over.rotation.x = PI                                          # turned over, not mirrored
	var road := MeshInstance3D.new()
	var m := PlaneMesh.new()
	m.size = Vector2(64, 3.0)
	m.subdivide_width = 16
	road.mesh = m
	road.material_override = Place.surface("laterite")
	road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_over.add_child(road)
	var n_ := 0
	for q in f.flora:                                                 # the same rice on both sides of it
		if not String(q[0]).begins_with("rice"): continue
		var g: MultiMeshInstance3D = q[1]
		if g.position.x > _over.position.x - 34.0 and g.position.x < _over.position.x + 34.0 and absf(g.position.z - LINE) < 20.0 and _over.get_child_count() < (5 if Place.web else 9):
			var c := MultiMeshInstance3D.new()
			c.multimesh = g.multimesh
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			c.position = Vector3(g.position.x - _over.position.x, 0.25 - f.spot_at("b", first + 20.0).y, 14.0 if n_ % 2 else -14.0)
			n_ += 1
			_over.add_child(c)
	for i in n:
		var w := Node3D.new()
		_over.add_child(w)
		w.set_meta("back", i * 1.7 if i < 2 else 3.5 + (i - 2) / 2 * 2.7)
		w.set_meta("side", 0.0 if i < 2 else 0.5 if i % 2 else -0.5)
		var b := Beast.make(["ratred", "ratserv"][i % 2], 1.9)
		w.add_child(b)
		b.rotation.y = -PI / 2
		b.afoot = true
		b.pose = "walk"
		b.speed = 0.9
		walkers.append(w)
		if i < 2 or i == n - 1:                                       # those with a light
			var l := Items.make("storm_item")
			w.add_child(l)
			l.position = Vector3(-0.46, 0.80, 0.46)
			l.scale = Vector3.ONE * 1.7
	var box := Items.make("coffin_item")
	_over.add_child(box)
	box.set_meta("back", 4.9)
	box.set_meta("side", 0.0)
	box.set_meta("up", 1.55)
	box.rotation.y = PI / 2
	walkers.append(box)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.30, 0.10)
	glow.light_energy = 7.0
	glow.omni_range = 13.0
	glow.shadow_enabled = false
	_over.add_child(glow)
	glow.set_meta("back", 3.5)
	glow.set_meta("side", 0.0)
	glow.set_meta("up", 3.2)
	walkers.append(glow)
	_go = here() - behind
	_march = Snd.src("sky_march", self, Vector3(206.0 - _go, OVER, LINE), -2.0, 10.0)
func here() -> float: return 206.0 - who.global_position.x
func lead() -> Vector3: return _over.global_transform * Vector3(206.0 - _go + 2.0 - _over.position.x, 1.0, 0.0)
## He walks on, and is `n` poles farther back. Nothing he can see has moved.
func fold(n := 2) -> void:
	folds += 1
	who.carry(Vector3(n * GAP, 0, 0))
	_go -= n * GAP
	for i in _bent.size():
		var j := i + n * 2
		_bent[i] = _bent[j] if j < _bent.size() else 0.0
		_said[i] = _said[j] if j < _said.size() else 0
	if folds > 1: tied = true
	for i in _bent.size(): _stand(i)
func _process(dt: float) -> void:
	_t += dt
	if breathing > 0.0:
		var k := 0.5 + 0.5 * sin(_t * TAU / 2.4)                        # one breath to one bar of the drum (100 beats a minute)
		k = k * k * (3.0 - 2.0 * k)
		f._sky.set_shader_parameter("low", (_from[0] as Color).lerp(Color(0.62, 0.060, 0.030).lerp(Color(0.24, 0.016, 0.014), k), breathing))
		f._sky.set_shader_parameter("high", (_from[1] as Color).lerp(Color(0.020, 0.004, 0.008).lerp(Color(0.20, 0.018, 0.016), k), breathing))
		f._sky.set_shader_parameter("cover", lerpf(0.5, 1.5, breathing))
		f.env.fog_light_color = (_from[2] as Color).lerp(Color(0.24, 0.026, 0.018).lerp(Color(0.10, 0.010, 0.010), k), breathing)
		f.env.background_color = f.env.fog_light_color
		f.env.ambient_light_color = (_from[3] as Color).lerp(Color(0.95, 0.40, 0.32).lerp(Color(0.60, 0.24, 0.22), k), breathing * 0.8)
	var s := here()
	for i in _bent.size():
		var d := first + (i / 2) * GAP - s
		var want := 1.0 if greet and d < 8.5 and d > -9.0 else 0.0
		if want == _bent[i]: continue
		if want > 0.0 and _said[i] == 0:
			_said[i] = 1
			if i % 2 == 0: Snd.sfx("pole_bow", _foot(i) + Vector3.UP * 3.0, 3)
		_bent[i] = move_toward(_bent[i], want, dt * (0.55 if want > 0.0 else 0.35))
		_stand(i)
	if walkers.is_empty(): return
	_go += dt * 1.55
	for w: Node3D in walkers:
		w.position = Vector3(206.0 - (_go - w.get_meta("back")) - _over.position.x, w.get_meta("up", 0.03) + 0.02 * absf(sin(_t * 6.0 + w.get_meta("back"))), w.get_meta("side"))
	if is_instance_valid(_march): _march.global_position = Vector3(206.0 - _go + 2.0, OVER - 1.0, LINE)
