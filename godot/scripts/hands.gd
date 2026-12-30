class_name Hands extends Node3D
## His own two hands, held up before his eyes. mad: 0 as they are, 1 too many fingers and pictures in the palms.
const SHADER := preload("res://shaders/hands.gdshader")
var mad := 0.0
var up := 0.0                      ## 0 below the picture, 1 before his eyes
var far_ := 0.40
var both: Array[MeshInstance3D] = []
var lamp := OmniLight3D.new()
var _t := 0.0

static func make(cam: Camera3D) -> Hands:
	var h := Hands.new()
	cam.add_child(h)
	return h
func _ready() -> void:
	for s in [1.0, -1.0]: both.append(one(s))
	lamp.light_cull_mask = 1 << 13
	lamp.light_energy = 0.42
	lamp.light_specular = 0.0
	lamp.light_color = Color(1.0, 0.90, 0.76)
	lamp.omni_range = 1.8
	lamp.position = Vector3(-0.15, 0.32, 0.10)
	add_child(lamp)
	_place()
## One hand as a bent sheet: s 1 left, -1 right.
func one(s: float) -> MeshInstance3D:
	var h := sheet(s, 0.56)
	add_child(h)
	return h
## A palm laid over his eyes: the thing's (with its scars) and his own lie in the very same place, so one can become the other.
const REST := Vector3(0.004, 0.022, -0.125)
static func palm(cam: Camera3D, scars: bool) -> MeshInstance3D:
	var h := sheet(1.0, 0.81)
	h.material_override.set_shader_parameter("curl", 0.10)
	if scars: h.material_override.set_shader_parameter("tex", load("res://art/tex/palm.png"))
	h.material_override.set_shader_parameter("scars", 1.0 if scars else 0.0)
	cam.add_child(h)
	h.position = REST
	return h
static func sheet(s: float, size: float) -> MeshInstance3D:
	var h := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.orientation = PlaneMesh.FACE_Z
	q.size = Vector2(size, size)
	q.subdivide_width = 11
	q.subdivide_depth = 11
	h.mesh = q
	var m := ShaderMaterial.new()
	m.shader = SHADER
	for k in [["tex", "palm_ink"], ["fingers", "palm"], ["sight0", "hy_red"], ["sight1", "stainface1"], ["sight2", "rat_mask"], ["sight3", "stainface3"]]: m.set_shader_parameter(k[0], load("res://art/tex/%s.png" % k[1]))
	m.set_shader_parameter("side", s)
	m.set_shader_parameter("late", 0.0 if s > 0.0 else 1.6)
	h.material_override = m
	h.layers = 1 << 13
	h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return h
func _process(dt: float) -> void:
	_t += dt
	_place()
func _place() -> void:
	for i in both.size():
		var s := -1.0 if i == 0 else 1.0
		var h := both[i]
		var w := sin(_t * 1.3 + i * 1.9)
		h.position = Vector3(s * (0.118 + mad * 0.012 * w), -0.075 - 0.36 * (1.0 - up) + 0.004 * sin(_t * 1.5) + mad * 0.014 * sin(_t * 0.9 + i * 2.0), -far_ - mad * 0.03 * w)
		h.rotation = Vector3(-0.38, s * 0.16, s * (0.10 - mad * 0.16 * sin(_t * 0.8 + i)))
		h.material_override.set_shader_parameter("mad", mad)
	lamp.light_energy = lerpf(0.42, 0.20, mad)
