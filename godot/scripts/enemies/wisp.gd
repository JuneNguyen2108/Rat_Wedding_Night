class_name Wisp
extends Node3D
## Ma trơi, a will-o'-the-wisp (requirements ENM-5, OBS-6): a drifting green light. Its glow is a real light, so the
## mouse standing in it counts as lit (Player._light_level) and cats see it from far away.

@export var wander_radius := 1.2               ## drifts around its start point
@export var height := 0.35
@export var speed := 0.25
@export var min_level := 0

var _home := Vector3.ZERO
var _goal := Vector3.ZERO
var _t := 0.0
var light: OmniLight3D

func _ready() -> void:
	if Difficulty.level < min_level:
		queue_free()
		return
	add_to_group("wisps")
	_home = global_position
	_goal = _home
	light = OmniLight3D.new()
	light.light_color = Color(0.45, 1.0, 0.55)
	light.light_energy = 1.4
	light.omni_range = 1.8
	light.omni_attenuation = 1.6
	add_child(light)
	var core := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.025
	sphere.height = 0.05
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.7, 1.0, 0.75)
	m.emission_enabled = true
	m.emission = Color(0.4, 1.0, 0.5)
	m.emission_energy_multiplier = 4.0
	sphere.material = m
	core.mesh = sphere
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(core)
	global_position.y = _home.y + height

func _process(delta: float) -> void:
	_t += delta
	var flat := Vector3(_goal.x - global_position.x, 0, _goal.z - global_position.z)
	if flat.length() < 0.05:
		var a := randf() * TAU
		_goal = _home + Vector3(cos(a), 0, sin(a)) * randf() * wander_radius
	else:
		global_position += flat.normalized() * minf(speed * float(Difficulty.value("ghosts")) * delta, flat.length())
	global_position.y = _home.y + height + sin(_t * 1.7) * 0.06
	light.light_energy = 1.2 + 0.35 * sin(_t * 5.3) * sin(_t * 2.1)
