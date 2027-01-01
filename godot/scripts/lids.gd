class_name Lids extends Node
## Chapter 2: he can shut his eyes. Open, he sees the empty place; shut, red light through the lids, and black against it whoever is really there.
## Shut eyes cost something: `danger` grows, and at 1 they fly open by themselves (signal caught). The scene says what comes nearer (`threat`).
signal turned(shut: bool)
signal caught
var main
var on := false                       ## may he do it now?
var shut := false
var danger := 0.0                     ## 0 to 1
var pace := 7.0                       ## seconds until 1
var threat := Callable()              ## f(danger) every moment while they are shut
var ghosts: Node3D                    ## what is only there when his eyes are shut
var count := 0                        ## how often he has shut them in this scene
var held := 0.0                       ## how long they have been shut now
var glow := Color(0.46, 0.055, 0.025) ## the light through the lids
var far := 26.0                       ## where the black melts into it
var lock := false                     ## the story holds them as they are
var _was := {}
var _hidden: Array = []
var _lid: Tween
var _room: Place
const BLACK := preload("res://shaders/psx.gdshader")

func begin(room: Place) -> Node3D:
	stop()
	_room = room
	ghosts = Node3D.new()
	ghosts.name = "ghosts"
	ghosts.visible = false
	room.add_child(ghosts)
	on = true
	count = 0
	danger = 0.0
	return ghosts
## The end of a scene, or of the need for it.
func stop() -> void:
	if shut: _world(false)
	shut = false
	on = false
	lock = false
	danger = 0.0
	pace = 7.0
	held = 0.0
	threat = Callable()
	far = 26.0
	glow = Color(0.46, 0.055, 0.025)
	if _lid: _lid.kill()
	if is_instance_valid(ghosts): ghosts.queue_free()
	ghosts = null
	main.screen.set_shader_parameter("lids", 0.0)
	main.screen.set_shader_parameter("shut", 0.0)
func can() -> bool: return on and not lock and not main.hud.choosing and main.story.held == null and not main.story.job.on and not main.phone.up
func press() -> void: if can(): put(not shut)
func put(v: bool, quick := false) -> void:
	if v == shut or not is_instance_valid(ghosts): return
	shut = v
	held = 0.0
	if v: count += 1
	Snd.sfx("cloth", Vector3.INF, -16, 1.5)
	if _lid: _lid.kill()
	_lid = create_tween()
	_lid.tween_method(_down, 0.0, 1.0, 0.04 if quick else 0.11)
	_lid.tween_callback(_world.bind(v))
	_lid.tween_method(_down, 1.0, 0.0, 0.10 if quick else 0.24)
	turned.emit(v)
func _down(v: float) -> void: main.screen.set_shader_parameter("lids", v)
func _world(v: bool) -> void:
	if not is_instance_valid(_room): return
	var p: Player = main.player
	ghosts.visible = v
	p.hand.visible = not v
	if main.body: main.body.visible = not v
	main.screen.set_shader_parameter("shut", 1.0 if v else 0.0)
	var e := _room.env
	if v:
		_hidden.clear()
		for n in _room.get_children():
			if n == ghosts or n is Light3D or n is StaticBody3D or not n is Node3D or not n.visible: continue
			n.visible = false
			_hidden.append(n)
		_was = {"bg": e.background_color, "fog": e.fog_light_color, "a": e.fog_depth_begin, "b": e.fog_depth_end, "d": e.fog_density}
		e.background_color = glow
		e.fog_light_color = glow
		e.fog_depth_begin = 2.0
		e.fog_depth_end = far
		e.fog_density = 1.0
	else:
		for n in _hidden: if is_instance_valid(n): n.visible = true
		_hidden.clear()
		if _was.is_empty(): return
		e.background_color = _was.bg
		e.fog_light_color = _was.fog
		e.fog_depth_begin = _was.a
		e.fog_depth_end = _was.b
		e.fog_density = _was.d
		_was = {}
func _process(dt: float) -> void:
	if not on and not shut:
		danger = maxf(0.0, danger - dt / 6.0)
		return
	if shut:
		held += dt
		danger = minf(1.0, danger + dt / pace)
		main.screen.set_shader_parameter("shut", 1.0 + danger)
		if threat.is_valid(): threat.call(danger)
		if danger >= 1.0 and not lock:
			put(false, true)
			danger = 0.45
			caught.emit()
	else: danger = maxf(0.0, danger - dt / 6.0)

## Everything of this one turns black: only its outline is left.
static func black(n: Node) -> Node:
	for m in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in m.mesh.get_surface_count():
			var q: Material = m.get_surface_override_material(s)
			if not q is ShaderMaterial: continue
			if not (n is Person and q == n._face): q = _twin(q)
			q.set_shader_parameter("black", 1.0)
			m.set_surface_override_material(s, q)
	return n
static var _twins := {}
static func _twin(q: Material) -> Material:
	if not _twins.has(q): _twins[q] = q.duplicate()
	return _twins[q]
## Somebody who is only there when his eyes are shut.
func ghost(kind: String, at: Vector3, yaw := 0.0, pose := "stand", tall := 1.0) -> Person:
	var q := Person.make(kind)
	ghosts.add_child(q)
	q.position = at
	q.rotation.y = yaw
	q.pose = pose
	q.scale = Vector3.ONE * tall
	black(q)
	return q
