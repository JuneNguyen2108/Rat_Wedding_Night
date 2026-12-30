class_name Bus extends Place
## Inside the last bus on the line. The world runs past the windows; the seats do not empty as they should.
const ROW := [1.62, 2.40, 3.18, 3.96, 4.74, 5.52, 6.30]
var pace := 0.0                              ## speed of the scenery
var guest: Person                            ## only the mirror has seen this one
var mirror: Mirror
var hens: Array = []
var hens_still := false
var cab := OmniLight3D.new()
var _t := 0.0
var _far := 0.0
var _strips := {}
var _dim := 1.0
func _ready() -> void:
	name = "bus"
	load_model("res://art/bus.glb")
	step_kind = "bus"
	start = Transform3D(Basis(), Vector3(-0.45, 0.42, -0.50))
	air(Color(0.80, 0.82, 0.80), Color(0.76, 0.78, 0.76), 0.62, Color(0.76, 0.78, 0.76), 6.0, 70.0, 0.4)
	sunlight(Vector3(-34, 62, 0), Color(1.0, 0.93, 0.80), 1.5, 20)
	read_things("bus_look")
	for s in ["scenery_l", "scenery_r", "scenery_front"]:
		var m := find(s)
		m.set_surface_override_material(0, surface("scene_city" if s != "scenery_front" else "scene_hills").duplicate())
		_strips[s] = m.get_surface_override_material(0)
	for s in find("road").mesh.get_surface_count():
		var q: ShaderMaterial = find("road").get_surface_override_material(s).duplicate()
		find("road").set_surface_override_material(s, q)
		_strips["road%d" % s] = q
	cab.position = Vector3(0, 1.9, -4.0)
	cab.light_color = Color(0.9, 0.92, 0.88)
	cab.light_energy = 0.55
	cab.omni_range = 7
	add_child(cab)
	person("driver", Vector3(-0.62, 0, -7.02), PI, "sit").seat = 0.47
	people.driver.parts.armL.set_meta("x", 0)
	person("hen", Vector3(0.36, 0, -0.52), PI, "sit").seat = 0.44
	var k := 0
	for q in [["pas0", -0.90, 1], ["pas1", 0.45, 1], ["pas2", 0.90, 2], ["pas3", -0.45, 3], ["pas4", 0.45, 4], ["pas5", -0.90, 5], ["pas6", 0.90, 5], ["pas7", -0.90, 0], ["stu3", 0.45, 5]]:
		var p := person(q[0], Vector3(q[1], 0, -ROW[q[2]] + 0.02), PI, "doze" if k % 3 != 1 else "sit")
		p.seat = 0.43
		k += 1
	guest = Person.make("vil3")
	add_child(guest)
	guest.position = Vector3(-0.45, 0, -ROW[4] + 0.02)
	guest.rotation.y = PI
	guest.pose = "doze"
	guest.seat = 0.43
	guest.layer(1 << 11)
	guest.visible = false
	var pale := OmniLight3D.new()                # a little light of its own, only for this one
	pale.light_cull_mask = 1 << 11
	pale.light_color = Color(0.95, 0.90, 0.75)
	pale.light_energy = 0.7
	pale.omni_range = 1.6
	pale.position = Vector3(-0.15, 1.55, -ROW[4] - 0.75)
	add_child(pale)
	for i in 4: hens.append(find("hen_%d" % i))

func hang_mirror(cam: Camera3D) -> void:
	mirror = Mirror.make(self, cam, Vector3(-0.0013, 1.828, -7.568), -0.11, 0.82, 0.22, 460, 0.150)

func scenery(n: String) -> void:
	for s in ["scenery_l", "scenery_r"]: _strips[s].set_shader_parameter("tex", load("res://art/tex/%s.png" % n))
	find("scenery_near").visible = n != "scene_city"

func gloom(v: float) -> void:                 ## the forest closes over the road
	_dim = 1.0 - v
	sun.light_energy = 1.5 * (1.0 - v)
	env.ambient_light_energy = lerpf(0.62, 0.30, v)
	env.ambient_light_color = Color(0.76, 0.78, 0.76).lerp(Color(0.40, 0.52, 0.44), v)
	cab.light_energy = lerpf(0.55, 0.16, v)
	env.fog_depth_end = lerpf(70, 22, v)
	env.fog_light_color = Color(0.76, 0.78, 0.76).lerp(Color(0.10, 0.13, 0.11), v)
	for s in _strips.values(): s.set_shader_parameter("glow_tint", Color(1, 1, 1) * lerpf(1.0, 0.30, v))

func _process(dt: float) -> void:
	_t += dt
	_far += pace * dt
	_strips.scenery_l.set_shader_parameter("slide", Vector2(-_far * 0.004, 0))
	_strips.scenery_r.set_shader_parameter("slide", Vector2(_far * 0.004, 0))
	for s in _strips: if s.begins_with("road"): _strips[s].set_shader_parameter("slide", Vector2(0, _far * 0.26))
	find("scenery_near").position.z = fmod(_far, 2.9 * 3.0)
	var j := pace * 0.0011
	model.position = Vector3(sin(_t * 1.3) * j * 0.5, absf(sin(_t * 7.7) * sin(_t * 2.9)) * j, 0)
	find("steering").rotation.z = sin(_t * 0.8) * 0.12 * signf(pace)
	for i in hens.size():
		if hens_still: continue
		hens[i].rotation.y += sin(_t * (3.0 + i) + i * 2.0) * dt * 1.4
		hens[i].position.y = maxf(0.0, sin(_t * (5.0 + i * 0.7) + i)) * 0.008 + 0.47
