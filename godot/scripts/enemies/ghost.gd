class_name Ghost
extends Node3D
## Hồn làng, a village ghost (requirements ENM-4, §6). Walks its old route slowly, harmless to touch, but passing
## through one chills the mouse (stamina -40) and it WAILS: a 6 m noise that cats come to. Avoids incense.
## Hell: it follows the mouse for a while when it notices it.

signal wailed(position: Vector3)

@export var route_path: NodePath              ## a node whose Marker3D children are the route
@export var speed := 0.3                      ## m/s before the difficulty multiplier
@export var min_level := 0
@export var max_level := 3

const TOUCH := 0.28                           ## metres: passing through
const WAIL_RADIUS := 6.0
const CHILL := 40.0

var _points: Array[Vector3] = []
var _i := 0
var _cooldown := 0.0
var _follow := 0.0
var _mat: ShaderMaterial
var mouse: Node3D

func _ready() -> void:
	if Difficulty.level < min_level or Difficulty.level > max_level:
		set_physics_process(false)
		queue_free()
		return
	add_to_group("ghosts")
	var path := get_node_or_null(route_path)
	if path:
		for c in path.get_children():
			if c is Node3D:
				_points.append(c.global_position)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/ghost.gdshader")
	for mi in find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = _mat
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _physics_process(delta: float) -> void:
	if not is_instance_valid(mouse):
		mouse = get_tree().get_first_node_in_group("player") as Node3D
	_cooldown = maxf(0.0, _cooldown - delta)
	var v := speed * float(Difficulty.value("ghosts"))
	var goal := global_position
	if _follow > 0.0 and is_instance_valid(mouse):
		_follow -= delta
		goal = mouse.global_position
	elif not _points.is_empty():
		goal = _points[_i]
		if _in_safe_zone(goal) or Vector2(goal.x - global_position.x, goal.z - global_position.z).length() < 0.1:
			_i = (_i + 1) % _points.size()
			goal = _points[_i]
	var d := goal - global_position
	d.y = 0.0
	if d.length() > 0.05 and not _in_safe_zone(global_position + d.normalized() * v * delta * 4.0):
		global_position += d.normalized() * minf(v * delta, d.length())
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-2.0 * delta))
	_mat.set_shader_parameter("flicker", 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.003 + get_instance_id()))
	if is_instance_valid(mouse) and not mouse.get("dead"):
		var to := mouse.global_position - global_position
		var flat := Vector2(to.x, to.z).length()
		if flat < TOUCH and _cooldown <= 0.0:
			_touch()
		elif Difficulty.value("ghosts_follow") and flat < 3.0 and _follow <= 0.0 and _cooldown <= 0.0:
			_follow = 4.0

## The mouse passed through: it is chilled, and the ghost wails.
func _touch() -> void:
	_cooldown = 6.0
	_follow = 0.0
	mouse.stamina = maxf(0.0, mouse.stamina - CHILL)
	if mouse.stamina <= 0.0:
		mouse.exhausted = true
	NoiseBus.emit(global_position + Vector3(0, 1.0, 0), WAIL_RADIUS, self)
	Sound.play("ghost_moan", global_position + Vector3(0, 0.8, 0), 2.0, 0.85, 4.0)
	wailed.emit(global_position)

func _in_safe_zone(p: Vector3) -> bool:
	for z in get_tree().get_nodes_in_group("safe_zone"):
		if z.contains(p):
			return true
	return false
