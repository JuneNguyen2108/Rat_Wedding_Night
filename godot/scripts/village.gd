class_name Village extends Place
## The real lane of Bồ Hóng at night: the lane of the nightmare again, but as it really is (lane_v0 and lane_v1.glb, art/lane_v.py) with what is only here (village.glb).
## The band walks behind him and never touches him. Who looks back stands at the village gate again, and the two rows of houses have changed places (mirror()).
const LONG := 40.0
const HOME := Vector3(-2.03, 0, -32.4)
const GATES := [[-1, 4.4], [1, 7.8], [-1, 13.0], [1, 16.2], [-1, 21.5], [1, 26.8], [-1, 32.4], [1, 35.6]]
const VIEWS := {"start": [0, 1.6, -1.6, 0, -3], "back": [0, 1.6, -5.0, 180, -4], "game": [0.2, 1.6, -8.3, -20, -26], "smell": [0.3, 1.6, -19.6, 40, -8], "rice": [0, 1.6, -23.6, 0, -30], "home": [0.6, 1.6, -31.0, 62, -4], "cross": [-1.0, 1.6, -32.9, 70, -42], "right": [-0.6, 1.6, -31.0, -70, -8], "far": [0, 1.6, -52, 0, -3], "steps": [0, 1.6, -14, 180, -48]}
var gates := []                         ## {a, b, z, side, open, was}; side as built: in the world it is side * hand
var hand := 1.0                         ## -1: what was on the left is on the right
var flip := Node3D.new()                ## all that changes sides
var _solid: Array[Node3D] = []          ## what he walks against, as built and mirrored (a body itself cannot be mirrored)
var _steps: Array = []
var band: Array[AudioStreamPlayer3D] = []
var band_db := -80.0
var band_z := -40.0                     ## where they are
var gap := 0.0                          ## more than 0: so many metres behind him, wherever he goes
var rule := false                       ## from now on it matters whether he looks back
var looks := 0
var glow := Node3D.new()
var glow_far := true                    ## at the communal house, never nearer than he can bear
var _shapes := []
var _light: OmniLight3D
var _back := false
var _past := false
var _t := 0.0
signal looked_back(n: int)

func _ready() -> void:
	name = "village"
	step_kind = "dirt"
	room_echo = 0.04
	start = Transform3D(Basis(), Vector3(0, 0.05, -1.7))
	add_child(flip)
	for k in 3:
		load_model("res://art/lane_v%d.glb" % (k % 2))
		model.reparent(flip)
		model.position.z = -LONG * k
		for i in GATES.size():
			var g := {"a": find("leaf_%da" % i), "b": find("leaf_%db" % i), "z": -GATES[i][1] - LONG * k, "side": GATES[i][0], "open": 0.0, "was": 0.0 if (i == 6 and k == 0) or (i + k) % 3 == 0 else 0.30 + 0.12 * (i % 3)}
			gates.append(g)
			_turn(g, g.was)
			var dark := MeshInstance3D.new()
			var q := QuadMesh.new()
			q.size = Vector2(1.9, 2.3)
			dark.mesh = q
			dark.material_override = surface("soot")
			dark.position = Vector3(g.side * 2.9, 1.15, g.z)
			dark.rotation.y = -g.side * PI / 2
			flip.add_child(dark)
		for i in 8: find("lantern_%d" % i).visible = false          # the wedding of the dream was lit; here nobody has lit anything
	surface("mud").set_shader_parameter("wet", 0.6)
	surface("mud").set_shader_parameter("tex", load("res://art/tex/mud_dark.png"))
	surface("mud").set_shader_parameter("wet_tint", Color(0.040, 0.044, 0.046))
	for m in ["mud", "village_wall", "laterite", "roof_tile", "thatch", "door_old", "couplet", "red_cloth", "clay", "wood_dark", "brick_lane", "da_ong", "wall_old"]: surface(m).set_shader_parameter("alive", 0.0)
	load_model("res://art/village.glb")
	model.reparent(flip)
	_solids()
	find("gate_bar").visible = false
	wall(box(0, 0, 0.5, 3.6, 2.4, 0.15))
	air(Color(0.016, 0.022, 0.040), Color(0.30, 0.38, 0.52), 1.5, Color(0.014, 0.019, 0.032), 3.0, 24.0)
	sunlight(Vector3(-58, 200, 0), Color(0.50, 0.62, 0.88), 1.1, 26)
	add_child(glow)
	_silhouettes()
	Snd.beds({"lane_night": 0.6})
	Mood.night = 0.80

func shot(n: float) -> void:
	Mood.night = 0.9
	(who as Player).torch.visible = n > 0.6
	(who as Player).torch.spot_range = 13.0
	(who as Player).torch.spot_angle = 30.0
	(who as Player).torch.light_energy = 3.0
	find("gate_bar").visible = true
	prints(Vector3(0, 0, -14))
## The bodies come out of the models, and get a twin on the other side.
func _solids() -> void:
	for i in 2:
		_solid.append(Node3D.new())
		add_child(_solid[i])
	for b: CollisionObject3D in flip.find_children("*", "CollisionObject3D", true, false):
		var t := StaticBody3D.new()
		for c in b.get_children():
			if not c is CollisionShape3D: continue
			var m := CollisionShape3D.new()
			m.shape = c.shape
			if c.shape is ConvexPolygonShape3D:
				var pts := PackedVector3Array()
				for q in c.shape.points: pts.append(q * Vector3(-1, 1, 1))
				var hull := ConvexPolygonShape3D.new()               # filled first, hung in afterwards: an empty one cannot be built
				hull.points = pts
				m.shape = hull
			m.position = c.position * Vector3(-1, 1, 1)
			m.rotation = c.rotation * Vector3(1, -1, -1)
			t.add_child(m)
		_solid[1].add_child(t)
		t.position = b.global_position * Vector3(-1, 1, 1)
		t.rotation = b.global_rotation * Vector3(1, -1, -1)
		b.reparent(_solid[0])
	_harden()
func _harden() -> void:
	for i in 2: for b: CollisionObject3D in _solid[i].get_children(): b.collision_layer = 1 if (i == 1) == (hand < 0.0) else 0
## The two rows of houses change places; the gates stand as they stood when he came.
func mirror() -> void:
	hand = -hand
	flip.scale.x = hand
	_harden()
	for g in gates: _turn(g, g.was)
func home() -> Vector3: return HOME * Vector3(hand, 1, 1)
func _turn(g: Dictionary, v: float) -> void:
	g.open = v
	g.a.rotation.y = -g.side * v
	g.b.rotation.y = g.side * v
func gate_at(side: int, z: float) -> Dictionary:
	for g in gates: if g.side == side and absf(g.z - z) < 0.5: return g
	return {}

func shut_all(but: Dictionary) -> void:
	for g in gates: if g != but: _turn(g, 0.0)

# ---------- the low red shape ----------
func _silhouettes() -> void:
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.75)
	g.fill_to = Vector2(1.0, 0.75)
	g.width = 64
	g.height = 64
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0.95, 0.13, 0.05, 1.0))
	g.gradient.set_color(1, Color(0.5, 0.02, 0.01, 0.0))
	for i in 4:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.disable_fog = true
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.render_priority = i
		m.albedo_texture = g if i == 0 else load("res://art/tex/p_crowd.png")
		if i > 0:
			m.albedo_color = Color(0.03 * i, 0, 0)
			m.uv1_scale = Vector3([1.0, 0.72, 0.5][i - 1], 1, 1)
			m.uv1_offset = Vector3([0.0, 0.31, 0.12][i - 1], 0, 0)
		var q := MeshInstance3D.new()
		var s := QuadMesh.new()
		s.size = Vector2(3.6, 3.4) if i == 0 else Vector2(3.0, [1.30, 1.05, 0.80][i - 1])
		q.mesh = s
		q.material_override = m
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.position = Vector3(0, 0.75 if i == 0 else s.size.y / 2 + 0.02, 0.06 * i)
		glow.add_child(q)
		_shapes.append(q)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.13, 0.05)
	_light.omni_range = 9.0
	_light.light_energy = 1.6
	_light.position = Vector3(0, 0.8, 0.6)
	glow.add_child(_light)
## Set it down somewhere for good.
func put_glow(z: float, size := 1.0, turned := 0.0) -> void:
	glow_far = false
	glow.visible = true
	glow.position = Vector3(0, 0, z)
	glow.scale = Vector3.ONE * size
	glow.rotation.y = turned

# ---------- his own steps, and theirs in them ----------
func prints(from: Vector3, n := 16) -> void:
	for q in _steps: q.queue_free()
	_steps.clear()
	for i in n:
		var q := MeshInstance3D.new()
		var s := QuadMesh.new()
		s.size = Vector2(0.23, 0.44)
		q.mesh = s
		q.material_override = surface("p_step")
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.rotation = Vector3(-PI / 2, 0, randf_range(-0.12, 0.12))
		q.position = Vector3(from.x + (0.13 if i % 2 else -0.13), 0.055, from.z + 0.9 + i * 0.42)
		add_child(q)
		_steps.append(q)

# ---------- the band ----------
const LAYERS := ["wedding_drum", "wedding_horn", "wedding_gong", "many_feet"]
func strike_up(z: float, db: float) -> void:
	band_z = z
	band_db = db
	if not band.is_empty(): return
	for n in LAYERS:
		if not Snd.has(n): continue
		var a := Snd.src(n, self, Vector3(0, 1, z), -80, 3.0)
		a.max_distance = 90
		a.set_meta("layer", n)
		band.append(a)
func pause_band(on: bool) -> void: for a in band: a.stream_paused = on

func _process(dt: float) -> void:
	_t += dt
	if who == null: return
	var z := who.global_position.z
	if gap > 0.0: band_z = lerpf(band_z, minf(z + gap, 1.0), minf(1.0, dt * 2.0))
	for a in band:
		a.global_position = Vector3(sin(_t * 0.6) * 0.8, 0.9, band_z)
		a.volume_db = Snd._list[a.get_meta("layer")].db + band_db + (4.0 if a.get_meta("layer") == "many_feet" else 0.0)
	if glow_far: glow.position = Vector3(0, 0, maxf(-104.0, z - 30.0))
	if glow.visible: for i in range(1, 4):
		_shapes[i].position.x = sin(_t * (0.35 + 0.1 * i) + i * 2.0) * 0.10
		_shapes[i].position.y = (_shapes[i].mesh as QuadMesh).size.y / 2 + absf(sin(_t * 5.2 + i)) * 0.03
	if not rule: return
	var f := -(who as Player).cam.global_basis.z                       # more than 128 degrees from the way he goes: a gate one step behind him is not yet "back"
	if z < HOME.z - 0.5: _past = true                                  # he has gone past his own gate (the wrong fourth one is behind it): he may turn to it
	elif f.z < 0.0 or z > HOME.z + 2.0: _past = false
	if not _back and not _past and f.z > 0.62:
		_back = true
		looks += 1
		looked_back.emit(looks)
	elif _back and f.z < 0.0: _back = false
