class_name Lids extends Node
## He can shut his eyes (Q, on a telephone its own button). Open: the place, and nobody in it. Shut: thick red light through the lids, the nearest things as darker red, and black in it whoever is really there, also behind a wall.
## What it means is said by each scene (docs/2027-01-02-eyes-design.md); here is only the seeing.
signal turned(shut: bool)
var main
var on := false                       ## may he do it now?
var shut := false
var ghosts: Node3D                    ## what is only there when his eyes are shut
var count := 0                        ## how often he has shut them in this scene
var held := 0.0                       ## how long they have been as they are
var near_things := 2.1                ## so far he still feels the things round him, in metres
var far := 30.0                       ## where the black melts into the red
var glow := RED
var touch := false                    ## things can be used although they are shut
var lock := false                     ## the story holds them as they are
var fear := 0.0: set = _set_fear      ## 0 to 1: the red beats faster and closes in
var _amb := Color(0.7, 0.12, 0.08)
const RED := Color(0.46, 0.055, 0.025)
var _was := {}
var _hide: Array = []                 ## shown only to open eyes (sky, lights that burn through fog)
var _hidden: Array = []
var _lid: Tween
var _room: Place
var _hum: AudioStreamPlayer
var _mats: Array = []

## o: near (metres he still sees of the place), far, hide (nodes that must not shine through the lids), glow
func begin(room: Place, o := {}) -> Node3D:
	stop()
	_room = room
	near_things = o.get("near", 2.1)
	far = o.get("far", 30.0)
	glow = o.get("glow", RED)
	_hide = o.get("hide", [])
	_amb = o.get("amb", Color(0.7, 0.12, 0.08))
	ghosts = Node3D.new()
	ghosts.name = "ghosts"
	ghosts.visible = false
	room.add_child(ghosts)
	on = true
	count = 0
	_hum = AudioStreamPlayer.new()
	_hum.stream = Snd.stream("red_hum" if Snd.has("red_hum") else "hunt_low")
	_hum.stream.loop = true
	_hum.bus = "World"
	_hum.volume_db = -70
	add_child(_hum)
	_hum.play()
	return ghosts
func stop() -> void:
	if shut: _world(false)
	shut = false
	on = false
	lock = false
	touch = false
	fear = 0.0
	held = 0.0
	_mats.clear()
	if _lid: _lid.kill()
	if is_instance_valid(ghosts): ghosts.queue_free()
	ghosts = null
	if is_instance_valid(_hum): _hum.queue_free()
	_hum = null
	main.screen.set_shader_parameter("lids", 0.0)
	main.screen.set_shader_parameter("shut", 0.0)
func can() -> bool: return on and not lock and not main.hud.choosing and main.story.held == null and not main.story.job.on and not main.story.filming and not main.story.hunt.dying and not main.phone.up
func press() -> void: if can(): put(not shut)
func put(v: bool, quick := false) -> void:
	if v == shut or not is_instance_valid(ghosts): return
	shut = v
	held = 0.0
	if v: count += 1
	Snd.sfx("lids_shut" if v else "lids_open", Vector3.INF, 0) if Snd.has("lids_shut") else Snd.sfx("cloth", Vector3.INF, -14, 1.5)
	if _lid: _lid.kill()
	_lid = create_tween()
	_lid.tween_method(_down, 0.0, 1.0, 0.04 if quick else 0.10)
	_lid.tween_callback(_world.bind(v))
	_lid.tween_method(_down, 1.0, 0.0, 0.10 if quick else 0.20)
	turned.emit(v)
func _down(v: float) -> void: main.screen.set_shader_parameter("lids", v)
func _set_fear(v: float) -> void:
	fear = clampf(v, 0.0, 1.0)
	if shut: main.screen.set_shader_parameter("shut", 1.0 + fear)
func _world(v: bool) -> void:
	if not is_instance_valid(_room): return
	ghosts.visible = v
	main.player.hand.visible = not v
	for c in main.hud.get_children(): if c is ColorRect and c.has_meta("drop"): c.visible = not v        # the wedding cloth hangs before open eyes
	if main.body: main.body.visible = not v
	main.screen.set_shader_parameter("shut", 1.0 + fear if v else 0.0)
	var e := _room.env
	if v:
		_hidden.clear()
		for n in _hide: if is_instance_valid(n) and n.visible:
			n.visible = false
			_hidden.append(n)
		_was = {"m": e.background_mode, "bg": e.background_color, "fog": e.fog_light_color, "a": e.fog_depth_begin, "b": e.fog_depth_end, "d": e.fog_density, "c": e.fog_depth_curve, "on": e.fog_enabled, "amb": e.ambient_light_color}
		e.background_mode = Environment.BG_COLOR
		e.background_color = glow
		e.fog_enabled = true
		e.fog_light_color = glow
		e.fog_depth_begin = 0.15
		e.fog_depth_end = near_things
		e.fog_depth_curve = 0.9
		e.fog_density = 1.0
		e.ambient_light_color = _amb
	else:
		for n in _hidden: if is_instance_valid(n): n.visible = true
		_hidden.clear()
		if _was.is_empty(): return
		e.background_mode = _was.m
		e.background_color = _was.bg
		e.fog_enabled = _was.on
		e.fog_light_color = _was.fog
		e.fog_depth_begin = _was.a
		e.fog_depth_end = _was.b
		e.fog_depth_curve = _was.c
		e.fog_density = _was.d
		e.ambient_light_color = _was.amb
		_was = {}
func _process(dt: float) -> void:
	held += dt
	if is_instance_valid(_hum): _hum.volume_db = move_toward(_hum.volume_db, Snd._list[("red_hum" if Snd.has("red_hum") else "hunt_low")].db + 6.0 * fear if shut else -60.0, dt * (240.0 if shut else 160.0))
	if shut and not _was.is_empty() and is_instance_valid(_room) and (_room.env.fog_light_color != glow):        # the place itself moves its air (the field, the sky)
		_room.env.fog_light_color = glow
		_room.env.background_color = glow

# ---------- who is there ----------
const GHOST := preload("res://shaders/ghost.gdshader")
const GHOST_P := preload("res://shaders/ghost_person.gdshader")
func ink(o := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = GHOST
	_tune(m, o)
	return m
func _tune(m: ShaderMaterial, o: Dictionary) -> void:
	m.set_shader_parameter("near_", o.get("near", far * 0.2))
	m.set_shader_parameter("far_", o.get("far", far))
	m.set_shader_parameter("roof", o.get("roof", 99.0))
	for k in ["stripes", "rim"]: if o.has(k): m.set_shader_parameter(k, o[k])
	if o.has("ink"): m.set_shader_parameter("ink", o.ink)
	_mats.append(m)
## Everything of this one turns into a shape; only a beast keeps its eyes.
func black(n: Node3D, o := {}) -> Node3D:
	var m := ink(o)
	if n is Beast:
		var gold := ink(o.merged({"ink": Color(1.0, 0.74, 0.26)}, true))
		gold.render_priority = 2
		n.skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in n.skin.mesh.get_surface_count(): n.skin.set_surface_override_material(s, gold if n.skin.mesh.surface_get_material(s).resource_name == "back_eye" and o.get("eyes", true) else m)
		n.set_meta("ink", [m, gold])
		return n
	if n is Person and n.parts.has("skin"):
		n._face.shader = GHOST_P
		_tune(n._face, o)
		n.parts.skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.set_meta("ink", [n._face])
		return n
	for q in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in q.mesh.get_surface_count(): q.set_surface_override_material(s, m)
	n.set_meta("ink", [m])
	return n
static func tune(n: Node3D, k: String, v: Variant) -> void: for m in n.get_meta("ink", []): m.set_shader_parameter(k, v)
## Somebody, or a beast, who is only there when his eyes are shut.
func ghost(kind: String, at: Vector3, yaw := 0.0, pose := "stand", tall := 1.0, o := {}) -> Node3D:
	var q: Node3D = Beast.make(kind, tall) if kind in BEASTS else Person.make(kind)
	ghosts.add_child(q)
	q.position = at
	q.rotation.y = yaw
	q.set("pose", pose)
	if q is Person: q.scale = Vector3.ONE * tall
	return black(q, o)
const BEASTS := ["ratred", "ratblue", "ratserv", "ratbride", "coc", "cat", "catwhite", "catmuop"]
## Is this place before his shut eyes?
func sees(at: Vector3, wide := 0.72) -> bool: return shut and held > 0.12 and main.story._facing(at) > wide
