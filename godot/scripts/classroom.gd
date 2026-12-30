class_name Classroom extends Place
## Life-cycle rites, a make-up class for twelve people.
const PAD := Vector2(256, 176)
const BOOK := Vector3(1.03, 0.752, -2.86)
var fans := 1.0
var pad: StrokePad
var page := 0                          ## 0 the title page, 1 to 4 what she talks about
var chart := 0.0: set = _set_chart     ## 0 rolled up in its case, 1 pulled down
var _chart: MeshInstance3D
var _chart_top := 0.0
var _heading: MeshInstance3D
var _book := Node3D.new()
var _leaf: Array[MeshInstance3D] = []  ## left page, right page, and the two sides of the one that turns
var _hinge := Node3D.new()
func _ready() -> void:
	name = "classroom"
	load_model("res://art/classroom.glb")
	step_kind = "slipper"
	start = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(2.55, 0.02, -6.75))
	air(Color(0.78, 0.82, 0.80), Color(0.78, 0.79, 0.74), 0.52, Color(0.72, 0.70, 0.62), 5.0, 40.0, 0.5)
	sunlight(Vector3(-30, -68, 0), Color(1.0, 0.84, 0.58), 3.2, 24)
	lamp(Vector3(-1.5, 2.0, -3.0), Color(0.9, 0.88, 0.78), 0.55, 7.0)
	lamp(Vector3(0.8, 2.3, -7.4), Color(0.9, 0.88, 0.78), 0.5, 5.0)
	read_things("class_look")
	_chart = find("lesson_print")
	_chart_top = _chart.position.y + _chart.get_aabb().end.y
	chart = 0.0
	_heading = _sheet("", Vector2(2.08, 1.30), self)
	_heading.position = Vector3(-0.52, 1.625, -8.835)
	_heading.visible = false
	_make_book()
	var d := particles(Color(1, 0.9, 0.7), 70, 8.0, Vector3(-1.7, 1.5, -5.0), Vector3(1.6, 0.9, 3.4), 0.006)
	d.gravity = Vector3(0, -0.004, 0)
	person("van", Vector3(-1.90, 0.16, -8.05), 0.35)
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

func _paper(m: MeshInstance3D, tex: String) -> void:
	m.material_override = surface(tex)
func _sheet(tex: String, size: Vector2, to: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	m.mesh = q
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if tex != "": _paper(m, tex)
	to.add_child(m)
	return m

## What stands on the left half of the board: 0 to 3 the four weddings, 4 the print, -1 last week's lesson.
func heading(n: int) -> void:
	_heading.visible = n >= 0
	if n >= 0: _paper(_heading, "lesson%d" % n)

## The school chart comes down out of its case. n 1: the cat looks at him.
func _set_chart(v: float) -> void:
	chart = v
	if _chart == null: return
	_chart.visible = v > 0.01
	_chart.scale.y = maxf(v, 0.01)
	_chart.position.y = _chart_top - _chart.mesh.get_aabb().end.y * _chart.scale.y
func cat(looks: bool) -> void:
	for i in _chart.mesh.get_surface_count():
		if _chart.mesh.surface_get_material(i).resource_name == "print": _chart.set_surface_override_material(i, surface("print_stare" if looks else "print"))

const LEAF := Vector2(0.175, 0.24)
func _make_book() -> void:
	add_child(_book)
	_book.position = BOOK
	_book.rotation.y = 0.05
	var cover := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(LEAF.x * 2.0 + 0.012, 0.012, LEAF.y + 0.012)
	cover.mesh = b
	cover.material_override = surface("c_red")
	cover.position.y = -0.007
	_book.add_child(cover)
	for s in [-1.0, 1.0]:
		var m := _sheet("book0" + ("l" if s < 0 else "r"), LEAF, _book)
		m.position = Vector3(s * LEAF.x * 0.5, 0.004, 0)
		m.rotation = Vector3(-PI / 2, 0, 0)
		_leaf.append(m)
	_book.add_child(_hinge)
	_hinge.position.y = 0.007
	for s in 2:                                         # its face, and its back
		var m := _sheet("book0r", LEAF, _hinge)
		m.position = Vector3(LEAF.x * 0.5, 0.001 if s == 0 else -0.001, 0)
		m.rotation = Vector3(-PI / 2, 0, 0) if s == 0 else Vector3(PI / 2, 0, PI)
		_leaf.append(m)
	_hinge.visible = false
## One page over, to spread n.
func turn_page(n: int) -> void:
	_paper(_leaf[2], "book%dr" % page)
	_paper(_leaf[3], "book%dl" % n)
	_paper(_leaf[1], "book%dr" % n)
	_hinge.rotation.z = 0.0
	_hinge.visible = true
	Snd.sfx("page", BOOK, 2)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(_hinge, "rotation:z", PI, 0.62)
	await t.finished
	_paper(_leaf[0], "book%dl" % n)
	_hinge.visible = false
	page = n

func _process(dt: float) -> void:
	for i in 2: find("class_fan_%d" % i).rotate_y(-dt * (5.0 + i) * fans)
