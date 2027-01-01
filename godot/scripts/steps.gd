class_name Steps extends MultiMeshInstance3D
## Feet that are heard and leave wet prints, and nobody in them. Each print dries away.
const MOST := 48
var life := 3.4
var _left: Array = []
var _shoe: Array = []
var _next := 0
static func on(room: Node3D, seconds := 3.4) -> Steps:
	var s := Steps.new()
	s.life = seconds
	s.multimesh = MultiMesh.new()
	s.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	s.multimesh.use_colors = true
	var q := QuadMesh.new()
	q.size = Vector2(0.17, 0.24)
	q.orientation = PlaneMesh.FACE_Y
	s.multimesh.mesh = q
	s.multimesh.instance_count = MOST
	s.custom_aabb = AABB(Vector3(-60, -2, -140), Vector3(120, 8, 260))
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.material_override = ShaderMaterial.new()
	s.material_override.shader = preload("res://shaders/step.gdshader")
	for i in MOST:
		s._left.append(0.0)
		s._shoe.append(0.0)
		s.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), Vector3.ZERO))
	room.add_child(s)
	return s
## One foot: side -1 left, 1 right. yaw as of a Beast (it looks along +z).
func foot(at: Vector3, yaw: float, side: float, shoe := false, size := 1.0) -> void:
	var b := Basis(Vector3.UP, yaw + PI)
	multimesh.set_instance_transform(_next, Transform3D(b.scaled(Vector3.ONE * size), at + b.x * side * 0.07 * size))
	_left[_next] = 1.0
	_shoe[_next] = float(shoe)
	_next = (_next + 1) % MOST
func clear() -> void: for i in MOST: _left[i] = minf(_left[i], 0.02)
func _process(dt: float) -> void:
	for i in MOST:
		if _left[i] <= 0.0: continue
		_left[i] = maxf(0.0, _left[i] - dt / life)
		multimesh.set_instance_color(i, Color(_shoe[i], 0, 0, smoothstep(0.0, 0.7, _left[i]) * 0.85))
## Everything this beast steps on shows it, and sounds.
func under(b: Beast, sound := "claws_wood", db := -6.0, shoe := false, stride := 0.30) -> void:
	b.set_meta("at", b.global_position)
	b.set_meta("foot", 1.0)
	_who.append([b, sound, db, shoe, stride])
var _who: Array = []
func _physics_process(_dt: float) -> void:
	for q in _who:
		if not is_instance_valid(q[0]): continue
		var b: Beast = q[0]
		var was: Vector3 = b.get_meta("at")
		if (b.global_position - was).length() < q[4]: continue
		b.set_meta("at", b.global_position)
		b.set_meta("foot", -b.get_meta("foot"))
		foot(b.global_position, b.global_rotation.y, b.get_meta("foot"), q[3], b.scale.x)
		if q[1] != "": Snd.sfx(q[1], b.global_position + Vector3.UP * 0.1, q[2])
