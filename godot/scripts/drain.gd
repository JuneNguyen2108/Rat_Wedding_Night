class_name Drain extends Place
## The seven drains (art/drain.py) and the street at their end. The water comes after him; at every shaft only one pipe goes on.
const VIEWS := {"way": [0, 1.2, 10, 0, 0], "fork": [0, 1.3, 0.6, 0, -2], "shaft": [3.6, 1.3, -2.4, 60, 0], "street": [3.3, 1.2, -93, 0, 24], "box": [1, 6, -97, -24, 20]}
var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/drain.json"))
var water := MeshInstance3D.new()
var brim := 14.0                     ## z where the water begins
var drops: CPUParticles3D
var _t := 0.0
func _ready() -> void:
	name = "drain"
	load_model("res://art/drain.glb")
	step_kind = "rat"
	room_echo = 0.34
	start = Transform3D(Basis(), Vector3(0, 0.05, 10.6))
	air(Color(0.012, 0.016, 0.026), Color(0.46, 0.56, 0.62), 0.72, Color(0.012, 0.017, 0.020), 3.0, 26.0)
	for i in data.rooms.size():
		var r: Array = data.rooms[i]
		var l := SpotLight3D.new()                         # street light through the joints of the slabs
		l.position = Vector3(r[0] + [-1.5, 1.6, 0.2][i % 3], 3.9, -r[1] - 2.2)
		l.rotation.x = -PI / 2
		l.light_color = Color(0.86, 0.80, 0.58)
		l.light_energy = 9.0
		l.spot_range = 6.5
		l.spot_angle = 46.0
		add_child(l)
		lamp(Vector3(r[0], 2.3, -r[1] - 2.2), Color(0.70, 0.74, 0.62), 0.7, 7.5)
	var e := Vector3(data.mouth[0], 0, -data.mouth[1])
	lamp(e + Vector3(0.5, 8.0, -7.0), Color(1.0, 0.82, 0.50), 5.0, 22.0)
	lamp(e + Vector3(0.0, 1.5, 0.8), Color(0.9, 0.8, 0.55), 1.0, 5.0)
	lamp(e + Vector3(-7.0, 12.0, -21.0), Color(1.0, 0.80, 0.48), 6.0, 22.0)
	lamp(e + Vector3(1.5, 10.0, -7.2), Color(1.0, 0.86, 0.60), 1.6, 7.0)
	var q := BoxMesh.new()
	q.size = Vector3(34, 1.6, 26)
	q.subdivide_width = 24
	q.subdivide_depth = 20
	water.mesh = q
	water.material_override = ShaderMaterial.new()
	water.material_override.shader = preload("res://shaders/flood.gdshader")
	water.material_override.set_shader_parameter("tex", load("res://art/tex/stream.png"))
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.visible = false
	add_child(water)
	drops = particles(Color(0.7, 0.8, 0.85, 0.5), 60, 0.7, Vector3.ZERO, Vector3(1.1, 0.1, 1.0), 0.05)
	drops.gravity = Vector3(0, -5, 0)
	drops.initial_velocity_max = 2.4
	drops.emitting = false
	Mood.night = 0.85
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
	brim = lerpf(20, -6, n)
	water.visible = n > 0.1
func flood(z: float, x: float) -> void:
	brim = z
	water.visible = true
	water.position = Vector3(x, -0.35, z + 13.0)
	drops.emitting = true
	drops.position = Vector3(x, 0.9, z)
