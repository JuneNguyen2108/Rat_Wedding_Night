class_name Scent extends MultiMeshInstance3D
## A trail of smell. It hangs in the room of his shut eyes (lids.ghosts): who wants to follow it has to stop looking.
const TINT := {"rice": Color(1.0, 0.74, 0.34), "lua": Color(0.72, 0.84, 1.0), "air": Color(0.42, 0.95, 0.72), "blood": Color(1.0, 0.12, 0.08), "cat": Color(0.62, 1.0, 0.10), "ash": Color(0.72, 0.66, 0.60), "rot": Color(0.46, 0.40, 0.14)}
static func trail(to: Node3D, points: Array, kind: String, strong := 1.0, size := 0.34, every := 0.38) -> Scent:
	var s := Scent.new()
	var all: Array = []
	var run := 0.0
	for i in points.size() - 1:
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var n := maxi(1, int(a.distance_to(b) / every))
		for k in n: all.append([a.lerp(b, float(k) / n), run + a.distance_to(b) * k / n])
		run += a.distance_to(b)
	if points.size() == 1: for k in 14: all.append([points[0] + Vector3(randf_range(-0.25, 0.25), randf_range(0, 0.5), randf_range(-0.25, 0.25)), float(k)])
	s.multimesh = MultiMesh.new()
	s.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	s.multimesh.use_custom_data = true
	s.multimesh.mesh = QuadMesh.new()
	s.multimesh.instance_count = all.size()
	for i in all.size():
		s.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size * (0.7 + 0.6 * fmod(i * 0.37, 1.0))), all[i][0]))
		s.multimesh.set_instance_custom_data(i, Color(fmod(i * 0.618, 1.0), all[i][1], 0, 0))
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/scent.gdshader")
	m.set_shader_parameter("tint", TINT[kind])
	m.set_shader_parameter("strong", strong)
	s.material_override = m
	s.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400))
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(s)
	return s
func strength(v: float) -> void: material_override.set_shader_parameter("strong", v)
