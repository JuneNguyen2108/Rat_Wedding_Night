class_name Dorm extends Place
## Block B4: room 204, its corridor, neighbours, wash room, stairs and yard. Puts the retro surfaces on the model, the lights, the sounds and the things to look at.
var tube_on := true
var tube := OmniLight3D.new()
var bounce := OmniLight3D.new()
var tube2 := OmniLight3D.new()                  ## the television room, 203
var candle := OmniLight3D.new()                 ## 202, only in the worst of the night
var bulbs: Array[OmniLight3D] = []
var door_fill := OmniLight3D.new()
var street := SpotLight3D.new()
var room: Node3D
var power := true                               ## off after the fuse trips
var dream := false                              ## the second nightmare: almost no sound of a house, bare feet
var letter_shown := false: set = _show_letter
var radio: AudioStreamPlayer3D
var fan_speed := 7.0
var _fan: Node3D
var _tube_mat: ShaderMaterial
var _tube2_mat: ShaderMaterial
var _bulb_mat: ShaderMaterial
var _shafts: Array[ShaderMaterial] = []
var _dust := CPUParticles3D.new()
var _t := 0.0
var _letter: StaticBody3D
var _flick := 1.0
var _next := 3.0
## render layer per place, so a lamp never shines through a wall into the next room
const PLACES := {"room204": 1, "room203": 2, "room205": 3, "room202": 4, "gallery1": 5, "wash": 6, "gallery0": 7, "gallery2": 8, "yard": 9}

const FAN_AXIS := Vector3.FORWARD               ## the table fan's blades turn round this, their own axis

func _ready() -> void:
	name = "dorm"
	load_model("res://art/dorm.glb")
	room = model
	start = Transform3D(Basis(), Vector3(0, 0.02, 3.0))
	for m: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		var z := String(m.name).trim_prefix("zone_") if m.name.begins_with("zone_") else place_of((m.global_transform * m.get_aabb()).get_center())
		m.layers = 1 << (int(PLACES.get(z, 9)) - 1)
		if m.name.begins_with("backdrop") or m.name.begins_with("stain"): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glow := find("tube_glow")
	_tube_mat = surface("c_white").duplicate()
	glow.set_surface_override_material(0, _tube_mat)
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	find("tube_light").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tube2_mat = surface("c_white").duplicate()
	find("tube_203").set_surface_override_material(0, _tube2_mat)
	_bulb_mat = surface("c_white").duplicate()
	find("wash_light").set_surface_override_material(0, _bulb_mat)
	var far := find("far_windows")
	far.set_surface_override_material(0, _bulb_mat)
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fan = find("ceiling_fan_blades")
	_fan.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_lights()
	_air()
	_entries()
	radio = Snd.src("radio", self, Vector3(6.2, 1.1, 1.0), 2, 1.1)
	Snd.src("tap_drip", self, Vector3(13.4, 0.5, 5.8), -2, 1.4)
	Snd.src("snore", self, Vector3(2.0, 1.6, -3.6), -3, 1.0)
	Snd.src("fan_ceiling", self, Vector3(0.1, 2.9, -2.25), -4, 1.2)
	Mood.changed.connect(_mood)
	_mood(Mood.night)

## Which part of the building a point is in.
static func place_of(p: Vector3) -> String:
	if p.z > 6.35 or p.z < -4.2: return "yard"
	if p.y < -0.25: return "gallery0"
	if p.y > 3.2: return "gallery2"
	if p.x > 11.25: return "wash"
	if p.z > 3.99 or p.x > 7.75: return "gallery1"
	if p.x < -7.8: return "room202"
	if p.x < -2.6: return "room203"
	return "room204" if p.x < 2.6 else "room205"

static func _mask(names: Array) -> int:
	var b := 0
	for n in names: b |= 1 << (int(PLACES[n]) - 1)
	return b

func _lights() -> void:
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	if web: env.tonemap_exposure = 1.25
	var w := WorldEnvironment.new()
	w.environment = env
	add_child(w)
	sun.rotation_degrees = Vector3(-27, -14, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias = 0.03
	add_child(sun)
	tube.position = find("tube_glow").global_position + Vector3(0, -0.1, 0)
	tube.light_cull_mask = _mask(["room204", "gallery1"])
	tube.omni_range = 7.5
	tube.omni_attenuation = 0.9
	tube.shadow_enabled = true
	tube.shadow_bias = 0.04
	tube.light_size = 0.0
	add_child(tube)
	bounce.position = Vector3(0, 1.5, -2.6)      # sky through the back window
	bounce.omni_range = 7
	bounce.light_cull_mask = _mask(["room204"])
	add_child(bounce)
	door_fill.position = Vector3(0, 1.2, 3.4)      # sun coming back up from the corridor floor
	door_fill.omni_range = 5
	door_fill.light_cull_mask = _mask(["room204"])
	add_child(door_fill)
	street.look_at_from_position(Vector3(1.5, 4.6, -8.0), Vector3(-0.5, 0.6, 1.0))
	street.spot_range = 14
	street.spot_angle = 26
	street.shadow_enabled = true
	add_child(street)
	tube2.position = find("tube_203").global_position + Vector3(0, -0.1, 0)
	tube2.omni_range = 7.5
	tube2.shadow_enabled = true
	tube2.light_cull_mask = _mask(["room203", "gallery1"])
	add_child(tube2)
	candle.position = Vector3(-8.4, 1.15, -0.3)
	candle.omni_range = 5
	candle.light_color = Color(1.0, 0.16, 0.07)
	candle.light_cull_mask = _mask(["room202"])
	add_child(candle)
	for b in [[Vector3(-10.4, 2.75, 5.2), "gallery1"], [Vector3(-5.2, 2.75, 5.2), "gallery1"], [Vector3(0, 2.75, 5.2), "gallery1"], [Vector3(5.2, 2.75, 5.2), "gallery1"], [Vector3(9.5, 2.75, 5.2), "gallery1"],
			[Vector3(13.6, 2.5, 4.4), "wash"], [Vector3(13.8, 2.5, 1.9), "wash"], [Vector3(9.5, -0.6, 4.9), "gallery0"], [Vector3(6.6, -0.9, 3.0), "gallery0"], [Vector3(-5.2, 6.1, 5.2), "gallery2"], [Vector3(9.0, 6.2, 4.6), "gallery2"], [Vector3(4.0, 0.6, 9.0), "yard"]]:
		var o := OmniLight3D.new()
		o.position = b[0]
		o.omni_range = 9.0 if b[1] == "yard" else 5.5
		o.omni_attenuation = 1.2
		o.light_cull_mask = _mask(["yard", "gallery0", "gallery1", "gallery2"] if b[1] == "yard" else [b[1]])
		o.set_meta("place", b[1])
		bulbs.append(o)
		add_child(o)

func _air() -> void:
	for i in 4:                                   # light standing in the dust at the door and the front window
		var q := MeshInstance3D.new()
		var a := ArrayMesh.new()
		var x: float = [-0.42, 0.0, 1.38, 1.8][i]
		var low := 0.05 if i < 2 else 1.02
		var d := sun.basis * Vector3(0, 0, -1) * (2.8 if i < 2 else 3.2)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		var p := Vector3(x, low, 3.98)
		var r := Vector3(x + 0.4, 1.62, 3.98)
		arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([p, r, r + d, p, r + d, p + d])
		arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)])
		a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		q.mesh = a
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/shaft.gdshader")
		q.material_override = m
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_shafts.append(m)
		add_child(q)
	_dust = particles(Color(1, 0.86, 0.6), 90, 9.0, Vector3(0, 1.2, 2.6), Vector3(1.6, 0.9, 1.6), 0.006)
	_dust.gravity = Vector3(0, -0.004, 0)
	steam(find("noodle_pot").global_position + Vector3(0, 0.14, 0)).name = "steam"

func _entries() -> void:
	read_things("dorm_look")
	front("wash_mirror", Vector3.LEFT)
	wall(box(17.0, -4.2, 6.5, 1.5, 3.4, 0.2))      # beside the wash wing the ground of the yard ends
	for e in things:
		if e.nodes == ["letter"]: _letter = e.body
		if e.get("act", "") == "door": hinge(e)

func _show_letter(v: bool) -> void:
	letter_shown = v
	find("letter").visible = v
	_letter.collision_layer = 2 if v else 0

func toggle_tube() -> void:
	tube_on = not tube_on
	_mood(Mood.night)

func _mood(n: float) -> void:
	var day := 1.0 - smoothstep(0.0, 0.35, n)
	var deep := smoothstep(0.5, 1.0, n)
	sun.light_color = Color(1.0, 0.85, 0.64)
	sun.light_energy = 3.7 * day
	sun.visible = day > 0.01
	bounce.light_color = Color(0.86, 0.88, 0.80)
	bounce.light_energy = 0.95 * day
	bounce.visible = day > 0.01
	door_fill.light_color = Color(1.0, 0.86, 0.64).lerp(Color(0.75, 0.5, 0.25), 1.0 - day)
	door_fill.light_energy = lerpf(0.22 * (1.0 - deep), 0.9, day)
	street.light_color = Color(1.0, 0.62, 0.28)
	street.light_energy = 2.2 * (1.0 - day)
	tube.light_color = Color(0.86, 0.97, 0.74).lerp(Color(0.50, 0.85, 0.42), deep)
	env.ambient_light_color = Color(0.80, 0.80, 0.76).lerp(Color(0.34, 0.42, 0.36), 1.0 - day)
	env.ambient_light_energy = lerpf(lerpf(0.36, 0.23, deep), 0.85, day)
	env.background_color = Color(0.80, 0.83, 0.82).lerp(Color(0.06, 0.08, 0.14).lerp(Color(0.012, 0.014, 0.018), deep), 1.0 - day)
	env.fog_light_color = Color(0.76, 0.76, 0.68).lerp(Color(0.05, 0.065, 0.05), 1.0 - day)
	env.fog_depth_begin = lerpf(3.0, 1.0, deep)
	env.fog_depth_end = lerpf(lerpf(26.0, 19.0 if place == "yard" else 10.5, deep), 45.0, day)
	env.fog_density = lerpf(1.0, 0.5, day)
	var dusk := Color(0.20, 0.25, 0.42).lerp(Color(0.05, 0.06, 0.09), deep)       # blue hour, then black
	var out := Color(1.0, 1.0, 0.92).lerp(dusk, 1.0 - day)
	for k in ["back_city", "back_block"]: surface(k).set_shader_parameter("glow_tint", out * (0.8 if k == "back_block" else 1.0))
	for m in _shafts: m.set_shader_parameter("power", 0.17 * day)
	for b in bulbs:
		b.light_color = Color(1.0, 0.72, 0.38).lerp(Color(0.62, 0.80, 0.42), deep)
		b.light_energy = (1.0 - day) * lerpf(1.5, 0.75, deep)
	tube2.light_color = Color(0.88, 0.96, 0.78).lerp(Color(0.45, 0.75, 0.5), deep)
	_dust.visible = day > 0.2
	find("far_windows").visible = day < 0.5
	_sound(n)

## The bed of sound follows the place as well as the hour.
func _sound(n: float) -> void:
	if dream:
		Snd.beds({"lane_dead": 0.55}, 2.0)
		Snd.room(0.30, 0.7)
		step_kind = "bare"
		return
	var day := 1.0 - smoothstep(0.0, 0.35, n)
	var inside := place.begins_with("room")
	Snd.beds({"dorm_morning": day * (1.0 if inside else 0.45), "dorm_night": (1.0 - day) * (1.0 if inside else 0.4), "corridor": 0.15 if inside else (0.4 if place == "yard" else 1.0),
		"schoolyard": day * (0.7 if place == "yard" else (0.3 if place.begins_with("gallery") else 0.0)), "cicadas": (1.0 - day) * (0.6 if place == "yard" else 0.12)})
	Snd.room(0.05 if place == "yard" else (0.16 if inside else (0.34 if place == "wash" else 0.26)), 0.35 if inside else 0.6)
	step_kind = "dirt" if place == "yard" else "slipper"
	radio.volume_db = Snd._list.radio.db + 7 if day > 0.5 and power else -80.0

func _process(dt: float) -> void:
	_t += dt
	var n := Mood.night
	if who:
		var at := place_of(who.global_position + Vector3.UP * 0.4)
		if at != place:
			place = at
			_mood(n)
		for b in bulbs: b.visible = n > 0.02 and b.global_position.distance_to(who.global_position) < 14.0
		tube2.visible = n > 0.2 and n < 0.9 and who.global_position.distance_to(tube2.position) < 13.0
		tube2.light_energy = smoothstep(0.2, 0.3, n) * 1.6
		candle.light_energy = smoothstep(0.55, 0.9, n) * (1.5 + 0.35 * sin(_t * 9.0) * sin(_t * 5.3))
		candle.visible = n > 0.55
	_tube2_mat.set_shader_parameter("glow", 1.0 if tube2.visible else 0.0)
	_tube2_mat.set_shader_parameter("glow_tint", tube2.light_color * 2.4)
	_bulb_mat.set_shader_parameter("glow", smoothstep(0.02, 0.3, n))
	_bulb_mat.set_shader_parameter("glow_tint", bulbs[0].light_color * 2.4)
	fan_speed = move_toward(fan_speed, lerpf(7.0, 1.6, n) if power else 0.0, dt * 2.0)
	_fan.rotate_y(-dt * fan_speed)
	if n > 0.25:                                  # an old tube: steady, then a stutter
		_next -= dt
		if _next < 0.0:
			_next = randf_range(4.0, 11.0) * (1.2 - n) + 0.4
			_flick = 0.0
		_flick = minf(1.0, _flick + dt * 2.4)
	var stutter := 1.0 if _flick >= 1.0 else (0.12 if fmod(_flick * 9.0, 1.0) < 0.45 else 0.9)
	var on := smoothstep(0.2, 0.3, n) if tube_on and power else 0.0
	var e := on * stutter * (0.97 + 0.03 * sin(_t * 61.0))
	tube.light_energy = lerpf(1.75, 0.95, smoothstep(0.5, 1.0, n)) * e
	tube.visible = on > 0.0
	_tube_mat.set_shader_parameter("glow", clampf(e, 0.0, 1.0))
	_tube_mat.set_shader_parameter("glow_tint", tube.light_color * 3.0)
