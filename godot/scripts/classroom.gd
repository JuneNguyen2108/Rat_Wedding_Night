class_name Classroom extends Place
## Life-cycle rites, a make-up class for twelve people.
const PAD := Vector2(256, 176)
var beam := SpotLight3D.new()
var glow := OmniLight3D.new()
var fans := 1.0
var pad: StrokePad
var _screen: ShaderMaterial
func _ready() -> void:
	name = "classroom"
	load_model("res://art/classroom.glb")
	step_kind = "slipper"
	start = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(2.95, 0.02, -7.62))
	air(Color(0.78, 0.82, 0.80), Color(0.78, 0.79, 0.74), 0.52, Color(0.72, 0.70, 0.62), 5.0, 40.0, 0.5)
	sunlight(Vector3(-30, -68, 0), Color(1.0, 0.84, 0.58), 3.2, 24)
	lamp(Vector3(-1.5, 2.0, -3.0), Color(0.9, 0.88, 0.78), 0.55, 7.0)
	lamp(Vector3(0.8, 2.3, -7.4), Color(0.9, 0.88, 0.78), 0.5, 5.0)
	read_things("class_look")
	_screen = surface("slide0").duplicate()
	_screen.set_shader_parameter("glow", 0.0)
	var s := find("slide_screen")
	for i in s.mesh.get_surface_count(): if s.mesh.surface_get_material(i).resource_name == "slide0": s.set_surface_override_material(i, _screen)
	_screen.set_shader_parameter("tex", load("res://art/tex/c_white.png"))
	beam.position = at("projector_lens")
	beam.look_at_from_position(beam.position, at("slide_screen"))
	beam.spot_range = 6
	beam.spot_angle = 19
	beam.light_color = Color(1.0, 0.95, 0.8)
	beam.light_energy = 0
	add_child(beam)
	var d := particles(Color(1, 0.9, 0.7), 70, 8.0, Vector3(-1.7, 1.5, -5.0), Vector3(1.6, 0.9, 3.4), 0.006)
	d.gravity = Vector3(0, -0.004, 0)
	person("van", Vector3(-0.75, 0.16, -8.05), 0.2)
	var k := 0
	for q in [["hanh", 1.60, 2], ["stu0", 2.15, 0], ["stu1", 1.0, 0], ["stu2", 1.6, 3], ["stu3", 2.2, 3], ["stu4", -1.2, 1], ["stu5", -1.75, 1], ["stu1", -2.3, 0], ["stu2", -1.25, 0], ["stu3", -1.8, 2], ["stu4", 1.1, 4]]:
		var y: float = 0.55 + q[2] * (1.2 if q[1] > 0 else 1.15) - 0.62
		var p := Person.make(q[0])
		add_child(p)
		p.position = Vector3(q[1], 0, -y)
		p.rotation.y = PI
		p.pose = "write" if k % 3 else "sit"
		p.seat = 0.455
		if k == 6: p.pose = "doze"
		p.watch = people.van if k % 2 == 0 else null
		if q[0] == "hanh": people["hanh"] = p
		people["c%d" % k] = p
		k += 1
	pad = StrokePad.new()
	var v := SubViewport.new()
	v.size = Vector2i(PAD)
	v.disable_3d = true
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	v.add_child(pad)
	var b := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.9, 1.9 * PAD.y / PAD.x)
	b.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_texture = v.get_texture()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.92, 0.92, 0.86)
	b.material_override = m
	b.position = Vector3(1.55, 1.64, -8.79)
	add_child(b)
	Snd.beds({"classroom": 1.0})
	Snd.room(0.22, 0.5)
	Snd.src("fan_ceiling", self, Vector3(0, 2.8, -3.5), -6, 1.4)
	Mood.night = 0.0

func pad_at() -> Vector3:                      ## the tip of the chalk
	var q := pad.spot(mini(pad.now, StrokePad.S.size() - 1), 0.0) / PAD - Vector2(0.5, 0.5)
	return Vector3(1.55 + q.x * 1.9, 1.64 - q.y * 1.9 * PAD.y / PAD.x, -8.76)

func slide(n: int, bright := 1.0) -> void:
	_screen.set_shader_parameter("tex", load("res://art/tex/slide%d.png" % n) if n >= 0 else load("res://art/tex/c_white.png"))
	light(bright if n >= 0 else 0.0)
func light(v: float) -> void:
	_screen.set_shader_parameter("glow", clampf(v, 0.0, 1.0) * 0.8)
	_screen.set_shader_parameter("glow_tint", Color(1.15, 1.08, 0.92) * v)
	beam.light_energy = v * 1.4

func _process(dt: float) -> void:
	for i in 2: find("class_fan_%d" % i).rotate_y(-dt * (5.0 + i) * fans)
