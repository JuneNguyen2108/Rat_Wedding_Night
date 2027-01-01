class_name Tent extends Place
## The wedding tent (art/tent.py): the yard z 9 to 0, the tent z 0 to -21.2, behind it a way of nothing but cloth to z -47.
const VIEWS := {"yard": [0, 1.6, 8.6, 0, 2], "gate": [0, 1.6, 3.6, 0, 4], "door": [0, 1.6, -0.6, 0, -4], "mid": [0, 1.6, -7.5, 0, -6], "table": [0.7, 1.6, -5.2, 75, -30], "left": [0, 1.6, -9, 90, -8], "right": [0, 1.6, -9, -90, 4], "family": [-0.6, 1.6, -16.4, 60, -22], "gifts": [0.8, 1.6, -16.2, -60, -16], "long": [0, 1.6, -17.4, 0, -10], "back": [0, 1.6, -18.4, 180, -4], "roof": [0, 1.6, -10, 0, 35], "maze": [3.15, 1.6, -22, 0, 0], "maze2": [0.6, 1.6, -28.5, 0, 0], "end": [0, 1.6, -43, 0, 0]}
var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/tent.json"))
var lamps: Array = []
var smoke: Array = []
var heads: MultiMesh
var bodies: MultiMesh
var ears: MultiMesh
var seats: Array = []                 ## {at, yaw}
var mood := "eat"                     ## eat, still, look
var crowd: Node3D
var shine: MultiMesh
var empty := -1                       ## whose chair is empty
var power := 1.0: set = _set_power    ## how strongly the lamps burn
var inside := 0.0
var _parts := {}                      ## curtain -> how far open
var _t := 0.0
var _turn: Array = []

func _ready() -> void:
	name = "tent"
	load_model("res://art/tent.glb")
	step_kind = "dirt"
	room_echo = 0.04
	start = Transform3D(Basis(), Vector3(0, 0.05, 8.7))
	air(Color(0.030, 0.012, 0.014), Color(0.60, 0.22, 0.16), 0.55, Color(0.030, 0.010, 0.010), 6.0, 34.0)
	for i in data.lamps.size():
		var o := lamp(Vector3(data.lamps[i][0] * 0.55, 2.0, -data.lamps[i][1]), Color(1.0, 0.44, 0.22), 2.4, 8.5, false)
		lamps.append(o)
	lamps.append(lamp(Vector3(0, 1.9, 0.9), Color(1.0, 0.20, 0.10), 2.6, 7.5))
	for k in 13:
		var at_ := Vector3([-2.30, 2.30][k % 2] + 0.02, 0.84, -(data.rows[k / 2]) + 0.13) if k < 12 else Vector3(-2.23, 0.84, -17.47)
		smoke.append(steam(at_, 0.07, 4 if web else 6))
	for k in 6: _parts["curtain_%d" % k] = 0.0
	_parts["entry"] = 0.0
	for q in data.guests: seats.append({"at": Vector3(q[0], 0, -q[1]), "yaw": atan2(-cos(q[2]), sin(q[2]))})
	for x in [-1, 1]: wall(box(x * 1.5, 0, 8.95, 3, 3, 0.2))
	wall(box(0, 0, 9.6, 4, 3, 0.2))
	Mood.night = 0.75
func _set_power(v: float) -> void:
	power = v
	for i in lamps.size(): lamps[i].light_energy = 2.4 * v
	env.ambient_light_energy = lerpf(0.06, 0.55, v)
func shot(n: float) -> void: power = 1.0 - 0.8 * n

## Ninety-five who sit and eat. They live in the room of his shut eyes.
func seat_guests(to: Node3D, empty_ := -1) -> void:
	crowd = Node3D.new()
	to.add_child(crowd)
	empty = empty_
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.albedo_color = Color.BLACK
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	var all: Array = []
	for n in ["guestbody_item", "guesthead_item", "guestear_item"]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Items.make(n).mesh
		mm.instance_count = seats.size()
		var i := MultiMeshInstance3D.new()
		i.multimesh = mm
		i.material_override = ink
		i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		i.custom_aabb = AABB(Vector3(-6, -1, -22), Vector3(12, 5, 24))
		crowd.add_child(i)
		all.append(mm)
	bodies = all[0]
	heads = all[1]
	ears = all[2]
	# two dots of light in every head, for as long as they look at him
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hb: AABB = heads.mesh.get_aabb()
	for x in [-0.042, 0.042]:
		for c in [[-1, -0.7], [1, -0.7], [1, 0.7], [-1, -0.7], [1, 0.7], [-1, 0.7]]: st.add_vertex(Vector3(x + 0.013 * c[0], hb.position.y + hb.size.y * 0.56 + 0.013 * c[1], hb.end.z + 0.012))
	shine = MultiMesh.new()
	shine.transform_format = MultiMesh.TRANSFORM_3D
	shine.mesh = st.commit()
	shine.instance_count = seats.size()
	var gold := ink.duplicate() as StandardMaterial3D
	gold.albedo_color = Color(1.0, 0.80, 0.34)
	gold.disable_fog = true
	var e_ := MultiMeshInstance3D.new()
	e_.multimesh = shine
	e_.material_override = gold
	e_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	e_.custom_aabb = AABB(Vector3(-6, -1, -22), Vector3(12, 5, 24))
	crowd.add_child(e_)
	_turn.clear()
	for k in seats.size():
		_turn.append(0.0)
		var s := 0.92 + 0.13 * fmod(k * 0.37, 1.0)
		bodies.set_instance_transform(k, Transform3D(Basis(Vector3.UP, seats[k].yaw) * (0.0001 if k == empty else s), seats[k].at))
	_heads(0.0)
func empty_seat(k: int) -> void:
	empty = k
	for i in seats.size(): bodies.set_instance_transform(i, Transform3D(Basis(Vector3.UP, seats[i].yaw) * (0.0001 if i == empty else 0.92 + 0.13 * fmod(i * 0.37, 1.0)), seats[i].at))
func vis_(n: String, on: bool) -> void: if find(n): find(n).visible = on
func add_item(n: String, at_: Vector3, turned: Vector3) -> MeshInstance3D:
	var m := Items.make(n)
	add_child(m)
	m.position = at_
	m.rotation = turned
	return m
func _heads(dt: float) -> void:
	var eye: Vector3 = (who as Player).cam.global_position
	for k in seats.size():
		var q: Dictionary = seats[k]
		var s := 0.92 + 0.13 * fmod(k * 0.37, 1.0)
		var at_: Vector3 = q.at + Vector3(0, 1.02 * s, 0) + Basis(Vector3.UP, q.yaw) * Vector3(0, 0, 0.03)
		var want := 0.0
		var nod := 0.0
		if mood == "eat":
			nod = 0.22 + 0.24 * maxf(0.0, sin(_t * 2.6 + k * 1.7))
			want = 0.5 * sin(_t * 0.7 + k * 2.3)
		elif mood == "look": want = wrapf(atan2(eye.x - at_.x, eye.z - at_.z) - q.yaw, -PI, PI)
		_turn[k] = lerpf(_turn[k], want, minf(1.0, dt * (9.0 if mood == "look" else 4.0)))
		var b := Basis(Vector3.UP, q.yaw + _turn[k]) * Basis(Vector3.RIGHT, nod) * (0.0001 if k == empty else s)
		heads.set_instance_transform(k, Transform3D(b, at_))
		shine.set_instance_transform(k, Transform3D(b if mood == "look" and absf(want - _turn[k]) < 0.5 else b * 0.0001, at_))
		ears.set_instance_transform(k, Transform3D(b if k % 7 == 3 or mood == "look" else b * 0.0001, at_))
func _process(dt: float) -> void:
	_t += dt
	for i in lamps.size(): lamps[i].light_energy = 2.4 * power * (0.93 + 0.07 * sin(_t * (7.0 + i) + i * 2.0) * sin(_t * 3.1 + i))
	if crowd and is_instance_valid(crowd) and crowd.is_visible_in_tree(): _heads(dt)
	var at_: Vector3 = who.global_position
	for n: String in _parts:
		var a := find(n + ("a" if n != "entry" else "_a"))
		var b := find(n + ("b" if n != "entry" else "_b"))
		var d := Vector2(a.global_position.x - at_.x, a.global_position.z - at_.z).length()
		var want := 1.0 if d < 1.15 else 0.0
		if want > 0.0 and _parts[n] < 0.02: Snd.sfx("cloth", a.global_position + Vector3.UP, 0)
		_parts[n] = move_toward(_parts[n], want, dt * (5.0 if want > 0.0 else 1.4))
		for m in [a, b]: m.scale.x = 1.0 - 0.80 * smoothstep(0.0, 1.0, _parts[n])
	var c := clampf((1.0 - at_.z) / 2.0, 0.0, 1.0)
	if absf(c - inside) > 0.001:
		inside = c
		find("feast_front").visible = c < 0.95
## The clean way behind the tent: a point `s` metres along it.
func way(s: float) -> Vector3:
	var d := s
	for i in data.way.size() - 1:
		var a := Vector3(data.way[i][0], 0, -data.way[i][1])
		var b := Vector3(data.way[i + 1][0], 0, -data.way[i + 1][1])
		if d <= a.distance_to(b): return a.lerp(b, d / a.distance_to(b))
		d -= a.distance_to(b)
	return Vector3(data.way[-1][0], 0, -data.way[-1][1])
func along(at_: Vector3) -> float:
	var best := INF
	var out := 0.0
	var s := 0.0
	for i in data.way.size() - 1:
		var a := Vector3(data.way[i][0], 0, -data.way[i][1])
		var b := Vector3(data.way[i + 1][0], 0, -data.way[i + 1][1])
		var q := Geometry3D.get_closest_point_to_segment(Vector3(at_.x, 0, at_.z), a, b)
		var d := q.distance_to(Vector3(at_.x, 0, at_.z))
		if d < best:
			best = d
			out = s + a.distance_to(q)
		s += a.distance_to(b)
	return out
