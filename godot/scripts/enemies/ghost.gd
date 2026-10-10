class_name Ghost
extends Node3D
## Hồn làng, a village ghost (requirements ENM-4, §6). Walks its old route slowly, harmless to touch, but passing
## through one chills the mouse (stamina -40) and it WAILS: a 6 m noise that cats come to. Avoids incense.
## Hell: it follows the mouse for a while when it notices it.
##
## Playtest 2026-10-10 ("not scary at all"): when it notices the mouse it stops and its head turns to STARE (and keeps
## tracking), the head twitches, it "skips" (blinks out for an instant and is a step further on), it whispers, and
## near it the screen goes cold (HUD). The model: assets/models/ghost.glb (blender/scripts/hazards.py).

signal wailed(position: Vector3)

@export var route_path: NodePath              ## a node whose Marker3D children are the route
@export var speed := 0.3                      ## m/s before the difficulty multiplier
@export var min_level := 0
@export var max_level := 3

const TOUCH := 0.28                           ## metres: passing through
const WAIL_RADIUS := 6.0
const CHILL := 40.0
const NOTICE := 5.0                           ## metres: it turns its head to you
const HEAD_TILT := 0.38                       ## radians: the head hangs to one side
## material name -> shader settings (see shaders/ghost.gdshader)
const LOOKS := {
	"ghost_robe": {"albedo": Color(0.55, 0.55, 0.52), "alpha": 0.42, "rim": 0.7, "hem": 0.55, "sway": 0.02},
	"ghost_skin": {"albedo": Color(0.36, 0.42, 0.48), "alpha": 0.62, "rim": 1.0},
	"ghost_hair": {"albedo": Color(0.0, 0.0, 0.005), "alpha": 0.93, "rim": 0.15, "sway": 0.025},
	"ghost_band": {"albedo": Color(0.6, 0.58, 0.52), "alpha": 0.55, "rim": 0.5, "sway": 0.02},
	"ghost_eye": {"albedo": Color(0.75, 0.92, 1.0), "alpha": 1.0, "rim": 0.0, "glow": 3.0},
	"ghost_mouth": {"albedo": Color(0.0, 0.0, 0.0), "alpha": 0.95, "rim": 0.0},
}

var _points: Array[Vector3] = []
var _i := 0
var _cooldown := 0.0
var _follow := 0.0
var _mats: Array[ShaderMaterial] = []
var _head: Node3D
var _head_rest := Basis.IDENTITY
var _stare := 0.0                             ## seconds it has been staring at the mouse
var _pause := 0.0                             ## it stands still while it first stares
var _skip_in := 4.0
var _blink := 0.0                             ## > 0: blinked out
var _twitch := 0.0
var _twitch_in := 2.0
var _whisper: AudioStreamPlayer3D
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
	var shader: Shader = load("res://shaders/ghost.gdshader")
	for mi in find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(s)
			var look: Dictionary = LOOKS.get(src.resource_name if src else "", LOOKS.ghost_robe)
			var sm := ShaderMaterial.new()
			sm.shader = shader
			for k in look:
				sm.set_shader_parameter(k, look[k])
			m.set_surface_override_material(s, sm)
			_mats.append(sm)
	_head = find_child("ghost_head", true, false) as Node3D
	if _head:
		_head_rest = _head.transform.basis
	_whisper = AudioStreamPlayer3D.new()
	var w: Array = Sound.streams("ghost_whisper")
	if not w.is_empty():
		var st: AudioStream = w[0].duplicate()
		if st is AudioStreamOggVorbis:
			st.loop = true
		_whisper.stream = st
		_whisper.bus = "Sfx"
		_whisper.volume_db = -10.0
		_whisper.unit_size = 1.2
		_whisper.max_distance = 7.0
		_whisper.position = Vector3(0, 1.5, 0)
		add_child(_whisper)
		_whisper.play(randf() * 2.0)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(mouse):
		mouse = get_tree().get_first_node_in_group("player") as Node3D
	_cooldown = maxf(0.0, _cooldown - delta)
	var to_mouse := Vector3.ZERO
	var flat := INF
	if is_instance_valid(mouse) and not mouse.get("dead"):
		to_mouse = mouse.global_position - global_position
		flat = Vector2(to_mouse.x, to_mouse.z).length()
	# noticing: stop and stare for a moment, then carry on with the head still turned to you
	if flat < NOTICE:
		if _stare == 0.0:
			_pause = randf_range(1.5, 3.0)
		_stare += delta
	else:
		_stare = 0.0
	_pause = maxf(0.0, _pause - delta)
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
	if (_pause <= 0.0 or _follow > 0.0) and d.length() > 0.05 and not _in_safe_zone(global_position + d.normalized() * v * delta * 4.0):
		global_position += d.normalized() * minf(v * delta, d.length())
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-2.0 * delta))
	_skip(delta, d, flat)
	_look(delta, to_mouse, flat)
	_present(delta)
	if flat < TOUCH and _cooldown <= 0.0:
		_touch()
	elif Difficulty.value("ghosts_follow") and flat < 3.0 and _follow <= 0.0 and _cooldown <= 0.0:
		_follow = 4.0

## Now and then (more often when it has seen you) it blinks out and is half a metre further on.
func _skip(delta: float, d: Vector3, flat: float) -> void:
	_blink = maxf(0.0, _blink - delta)
	_skip_in -= delta * (2.0 if flat < NOTICE else 1.0)
	if _skip_in > 0.0 or flat > 12.0:
		return
	_skip_in = randf_range(5.0, 10.0)
	_blink = 0.14
	if d.length() > 0.3 and _pause <= 0.0:
		global_position += d.normalized() * minf(0.5, d.length() - 0.1)

## The head hangs to one side; it turns to stare at the mouse (body or not), and jerks now and then.
func _look(delta: float, to_mouse: Vector3, flat: float) -> void:
	if _head == null:
		return
	_twitch_in -= delta
	if _twitch_in <= 0.0:
		_twitch_in = randf_range(1.5, 4.5)
		_twitch = randf_range(-0.5, 0.5)
	_twitch = move_toward(_twitch, 0.0, delta * 3.0)
	var yaw := 0.0
	var pitch := 0.25                                  # looking down
	if flat < NOTICE + 1.0:
		var local := global_basis.inverse() * to_mouse
		yaw = clampf(atan2(local.x, local.z), -1.9, 1.9)  # unnaturally far round
		pitch = clampf(atan2(1.45, flat), 0.1, 1.1)      # down at the mouse on the ground
	var want := Basis(Vector3.UP, yaw + _twitch) * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.FORWARD, HEAD_TILT) * _head_rest
	var speed := 2.5 if flat < NOTICE else 1.0
	_head.transform.basis = _head.transform.basis.slerp(want.orthonormalized(), 1.0 - exp(-speed * delta)).orthonormalized()

## Flicker, the blink, and where its feet are (the hem dissolves above them).
func _present(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001 + get_instance_id() % 97
	var flicker := 0.82 + 0.18 * sin(t * 2.3) * sin(t * 0.7)
	if randf() < 0.01:
		flicker *= 0.4                                 # a stutter
	var f := 0.0 if _blink > 0.0 else flicker
	for m in _mats:
		m.set_shader_parameter("fade", f)
		m.set_shader_parameter("base_y", global_position.y)
	if _whisper:
		_whisper.volume_db = -6.0 if _stare > 0.0 else -12.0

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
