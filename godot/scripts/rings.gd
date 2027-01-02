class_name Rings extends Node3D
## Sounds that can be seen: flat rings for the field (scene 35), light that runs over the rock for the throat (scene 39).
const COLD := Color(0.62, 0.80, 1.0)
const WARM := Color(1.0, 0.62, 0.28)
var _over: ShaderMaterial
var _runs: Array = []                 ## {at, r, v, far, c, k}
static func begin(to: Node3D) -> Rings:
	var q := Rings.new()
	to.add_child(q)
	return q
func ring(at: Vector3, size := 3.0, seconds := 1.1, c := COLD, strong := 1.0) -> void:
	var m := MeshInstance3D.new()
	m.mesh = PlaneMesh.new()
	m.mesh.size = Vector2.ONE * size * 2.0
	m.material_override = ShaderMaterial.new()
	m.material_override.shader = preload("res://shaders/ring.gdshader")
	m.material_override.set_shader_parameter("tint", c)
	m.material_override.set_shader_parameter("strong", strong)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	m.global_position = at
	var t := create_tween()
	t.tween_method(func(v: float): m.material_override.set_shader_parameter("age", v), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_callback(m.queue_free)
## The stone of this model answers from now on.
func stone(model: Node) -> void:
	_over = ShaderMaterial.new()
	_over.shader = preload("res://shaders/tap.gdshader")
	for m: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false): m.material_overlay = _over
func run(at: Vector3, far := 13.0, v := 9.0, c := COLD, k := 1.0) -> void:
	if _runs.size() > 5: _runs.pop_front()
	_runs.append({"at": at, "r": 0.0, "v": v, "far": far, "c": c, "k": k})
func _process(dt: float) -> void:
	if _over == null: return
	_runs = _runs.filter(func(q): return q.r < q.far)
	var a: Array = []
	var h: Array = []
	for i in 6:
		if i < _runs.size():
			var q: Dictionary = _runs[i]
			q.r += q.v * dt
			a.append(Vector4(q.at.x, q.at.y, q.at.z, q.r))
			h.append(Vector4(q.c.r, q.c.g, q.c.b, q.k * (1.0 - smoothstep(q.far * 0.45, q.far, q.r))))
		else:
			a.append(Vector4.ZERO)
			h.append(Vector4.ZERO)
	_over.set_shader_parameter("r", a)
	_over.set_shader_parameter("hue", h)
