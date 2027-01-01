class_name Shades extends MultiMeshInstance3D
## Hundreds of shadows of cats on cloth, roof and ground, in one order to the graphics card. Nobody throws them.
## The picture is drawn from the real cat by tools/shadow_cats.gd.
enum {RUN, WALK, SIT, LOOK, BACK, FACE, WAIT}
const SHADER := preload("res://shaders/shades.gdshader")
var cats: Array = []                    ## what the owner wants to remember about each

static func open(to: Node3D, n: int, box_: AABB) -> Shades:
	var s := Shades.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(1.5, 1.0)
	q.center_offset = Vector3(0, 0.42, 0)            # it stands on its feet
	mm.mesh = q
	mm.instance_count = n
	s.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("tex", load("res://art/tex/p_cats.png"))
	s.material_override = m
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.custom_aabb = box_
	to.add_child(s)
	for i in n: s.hide_(i)
	return s
func hide_(i: int) -> void: multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.ZERO))
## Cat i: its feet at `at`, its head towards `ahead`, its back towards `up`; the two lie in the cloth.
func lay(i: int, at: Vector3, ahead: Vector3, up: Vector3, size := 1.0, long := 1.0) -> void:
	multimesh.set_instance_transform(i, Transform3D(Basis(-ahead * size * long, up * size, ahead.cross(up)), at))
func be(i: int, kind: int, beat: float, eye: float, dark: float) -> void: multimesh.set_instance_custom_data(i, Color(kind, beat, eye, dark))
func eyes(v: float) -> void: (material_override as ShaderMaterial).set_shader_parameter("eyes", v)
