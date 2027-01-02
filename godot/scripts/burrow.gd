class_name Burrow extends Place
## Chapter 3 (art/burrow.py): the rat village under the communal house, the hollow under the altar of the Tạ, the loft under the tiles. One metre is 16 cm.
const VIEWS := {"way": [-7, 1.3, 16.0, 0, 2], "den": [10.9, 1.2, -13, -90, 0], "den2": [18.6, 1.2, -24, -90, -4], "store": [18.9, 1.2, -5, -90, -6], "long": [12.7, 1.2, -15.6, 0, 2], "hall": [0, 1.4, 0.5, 0, 6], "left": [1, 1.4, -8, 70, 4], "right": [-1, 1.4, -12, -75, 4], "dais": [0, 1.4, -17, 0, 6], "mot": [18.3, 1.3, -13, -90, 0], "niche": [-8.4, 1.3, -19, 90, -14], "hollow": [60, 1.1, 1.3, 0, 0], "hollow2": [60, 1.1, -1.4, 180, -4], "loft": [-60, 0.95, 0.6, 0, 6], "gap": [-60, 0.95, -4.4, 0, 60]}
var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/burrow.json"))
var flames: Array = []
var moon := 1.0
var rays: Array = []
var _t := 0.0
func _ready() -> void:
	name = "burrow"
	load_model("res://art/burrow.glb")
	step_kind = "rat"
	room_echo = 0.16
	start = Transform3D(Basis(), Vector3(-7, 0.05, 16.3))
	for q in data.tubes:
		var P: Array = q.p.map(func(e): return Vector3(e[0], e[2], -e[1]))
		gallery(P, q.half, q.top)
		tubes[q.key] = P
	_coin = wall(Place.box(15.55, 0, -13, 0.4, 2.4, 2.6))
	air(Color(0.010, 0.008, 0.006), Color(0.62, 0.46, 0.32), 0.75, Color(0.020, 0.013, 0.008), 4.0, 32.0)
	for q in data.lamps: flames.append(lamp(Vector3(q[0], 0.95, -q[1]), Color(1.0, 0.60, 0.26), 3.2, 9.5, false))
	flames.append(lamp(Vector3(20.6, 1.5, -13), Color(1.0, 0.66, 0.34), 1.0, 5.0))
	flames.append(lamp(Vector3(-10.8, 1.3, -19), Color(0.70, 0.80, 1.0), 1.1, 4.0))
	flames.append(lamp(Vector3(0.5, 2.0, 8.6), Color(1.0, 0.60, 0.26), 0.9, 7.0))
	for q in data.dens: lamp(Vector3(q[0], 0.95, -q[1]), Color(1.0, 0.62, 0.28), 1.7, 6.0)
	lamp(Vector3(28.0, 1.8, -14), Color(0.70, 0.62, 0.50), 0.5, 6.0)
	for q in [[60, 1.0, 3.4, 0, 2.2], [63.6, 1.0, 0, PI / 2, 2.0], [56.4, 1.0, 0, -PI / 2, 2.0]]:          # what light comes in at the three holes of the hollow
		var s := SpotLight3D.new()
		s.position = Vector3(q[0], q[1], q[2])
		s.rotation.y = q[3]
		s.light_color = Color(1.0, 0.74, 0.44) if q[3] == 0 else Color(0.66, 0.76, 1.0)
		s.light_energy = q[4] * 3.0
		s.spot_range = 8.0
		s.spot_angle = 40.0
		add_child(s)
		rays.append(s)
	lamp(Vector3(60, 1.7, 0), Color(0.9, 0.62, 0.42), 0.35, 4.0)
	for g in data.gaps:
		var s := SpotLight3D.new()
		s.position = Vector3(-60, 4.2, -g)
		s.rotation.x = -PI / 2
		s.light_color = Color(0.66, 0.78, 1.0)
		s.light_energy = 6.0
		s.spot_range = 6.0
		s.spot_angle = 16.0
		add_child(s)
	find("paw").visible = false
	for n in ["old_button", "trap_spring", "cold_bowl"]: find(n).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var d := particles(Color(0.9, 0.7, 0.45, 0.22), 50, 9.0, Vector3(0, 2.0, -12), Vector3(7, 1.8, 13), 0.03)
	d.gravity = Vector3(0, -0.01, 0)
	Mood.night = 0.8
func shot(_n: float) -> void: pass
var tubes := {}                      ## name of a tunnel -> its points
var _coin: StaticBody3D
## The old rat rolls the coin out of his short way.
func roll_coin() -> void:
	var c := find("coin_door")
	Snd.sfx("bowl_roll", c.global_position, 4, 0.7)
	create_tween().tween_property(c, "position:z", c.position.z + 2.35, 1.5).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(c, "rotation:x", c.rotation.x - 1.9, 1.5).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(1.3).timeout
	if is_instance_valid(_coin): _coin.queue_free()
## The open sky over the loft; down in the village the air stays brown.
func under_sky() -> void:
	var moon_ := MeshInstance3D.new()
	moon_.mesh = SphereMesh.new()
	moon_.mesh.radius = 3.2
	moon_.mesh.height = 6.4
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.disable_fog = true
	m.albedo_color = Color(0.92, 0.94, 0.84)
	moon_.material_override = m
	moon_.position = Vector3(-54, 42, -70)
	add_child(moon_)
	for g in data.gaps: lamp(Vector3(-60, 1.0, -g + 0.6), Color(0.60, 0.72, 1.0), 0.9, 5.0)
	env.background_color = Color(0.085, 0.115, 0.190)
	env.ambient_light_color = Color(0.40, 0.50, 0.72)
	env.ambient_light_energy = 0.9
	env.fog_light_color = Color(0.016, 0.022, 0.038)
	env.fog_depth_end = 30.0
func _process(dt: float) -> void:
	_t += dt
	for i in 6: flames[i].light_energy = 3.2 * (0.88 + 0.12 * sin(_t * (7.0 + i) + i * 2.0) * sin(_t * 3.1 + i))
