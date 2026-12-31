class_name Lane extends Place
## The village lane of the dream. Forty metres of it, three times over; whoever walks 40 m is moved back 40 and cannot tell.
## far() is how much road he has behind him; everything in the dream goes by that, not by the clock.
const LONG := 40.0
const DOORS := [[-1, 4.4], [1, 7.8], [-1, 13.0], [1, 16.2], [-1, 21.5], [1, 26.8], [-1, 32.4], [1, 35.6]]
var loops := 0
var tide := 0.0: set = _set_tide         ## 0 to 1: how far the red has come up behind him
var doors: Array = []                    ## {a, b, z, side, shut}
var band: Array = []
var band_db := -14.0
var red := SpotLight3D.new()
var puppets: Array[Person] = []
var home: Node3D                          ## Mum's kitchen, only at the very end
var dusk := 0.0: set = _set_dusk          ## 1 = an ordinary warm evening, 0 = night
var still := false                        ## he is not moved back any more
var band_side := "ahead"                  ## ahead, behind, round
var march := Node3D.new()                 ## the procession that stands behind him when he looks back
var follow := false
var looks := 0
var _back := false
var lanterns: Array[OmniLight3D] = []
var glass: ShaderMaterial
var drizzle: CPUParticles3D
var _t := 0.0
signal looped(n: int)

func _ready() -> void:
	name = "lane"
	step_kind = "mud"
	start = Transform3D(Basis(), Vector3(0, 0.05, -1.5))
	glass = surface("mud")
	glass.set_shader_parameter("tex", load("res://art/tex/mud.png"))          # the village of chapter one gives it dark water
	glass.set_shader_parameter("wet", 0.9)
	for k in 3:
		load_model("res://art/lane.glb")
		model.position.z = -LONG * (k - 1)
		for i in DOORS.size():
			var d := {"a": find("leaf_%da" % i), "b": find("leaf_%db" % i), "z": -DOORS[i][1] - LONG * (k - 1), "side": DOORS[i][0], "k": k, "shut": false}
			d.a.rotation.y = -d.side * deg_to_rad(74)
			d.b.rotation.y = d.side * deg_to_rad(74)
			doors.append(d)
			var glow := MeshInstance3D.new()          # the dark of the yard behind the gate
			var q := QuadMesh.new()
			q.size = Vector2(1.9, 2.3)
			glow.mesh = q
			glow.material_override = surface("soot")
			glow.position = Vector3(d.side * 2.9, 1.15, d.z)
			glow.rotation.y = -d.side * PI / 2
			add_child(glow)
		for i in 8:
			var l := find("lantern_%d" % i)
			var m: ShaderMaterial = surface("lantern").duplicate()
			m.set_shader_parameter("glow", 1.0)
			m.set_shader_parameter("glow_tint", Color(1.5, 0.75, 0.4))
			for s in l.mesh.get_surface_count(): if l.mesh.surface_get_material(s).resource_name == "lantern": l.set_surface_override_material(s, m)
			l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var o := lamp(l.global_position + Vector3(0, -0.05, 0), Color(1.0, 0.42, 0.2), 1.1, 5.5, i % 2 == 0)
			o.set_meta("seed", randf() * 9.0)
			lanterns.append(o)
		_visions(-LONG * (k - 1))
	air(Color(0.014, 0.012, 0.018), Color(0.30, 0.34, 0.42), 0.34, Color(0.030, 0.022, 0.026), 1.5, 17.0)
	red.light_color = Color(1.0, 0.10, 0.04)
	red.spot_range = 26
	red.spot_angle = 48
	red.spot_attenuation = 0.7
	red.shadow_enabled = true
	red.shadow_bias = 0.03
	red.light_energy = 0
	add_child(red)
	for k in ["vil1", "vil3", "vil0", "vil2"]:
		var p := Person.make(k)
		add_child(p)
		p.shadow_only()
		p.pose = ["play", "drum", "walk", "play"][puppets.size()]
		puppets.append(p)
	drizzle = particles(Color(0.7, 0.75, 0.85, 0.22), 300, 0.55, Vector3.ZERO, Vector3(3.5, 0.2, 5), 0.02)
	(drizzle.mesh as QuadMesh).size = Vector2(0.007, 0.15)
	((drizzle.mesh as QuadMesh).material as StandardMaterial3D).billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	if Place.web: ((drizzle.mesh as QuadMesh).material as StandardMaterial3D).albedo_color.a = 0.5
	drizzle.gravity = Vector3(0.4, -9, 0)
	drizzle.initial_velocity_min = 3
	drizzle.initial_velocity_max = 4
	drizzle.spread = 3
	drizzle.direction = Vector3(0.1, -1, 0)
	for m in ["mud", "village_wall", "laterite", "roof_tile", "thatch", "door_old", "couplet", "red_cloth", "clay", "wood_dark"]: surface(m).set_shader_parameter("alive", 1.0)
	add_child(march)
	march.visible = false
	for i in 7:
		var q := Person.make(["vil3", "vil1", "vil4", "vil0", "vil2", "vil5", "vil1"][i])
		march.add_child(q)
		q.position = Vector3([0.0, -0.55, 0.55, -0.95, 0.9, -0.35, 0.4][i], 0.0, [0.0, 0.5, 0.55, 1.2, 1.25, 1.6, 1.8][i])
		q.rotation.y = PI
		q.stare = true
		q.mask()
		q.pose = ["hold", "play", "hold", "drum", "stand", "stand", "play"][i]
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.12, 0.05)
	o.light_energy = 2.6
	o.omni_range = 5.0
	o.position = Vector3(0, 1.7, -1.1)
	march.add_child(o)

static var _seen := {}
func _sight(tex: String, from: float, shy := false, puddle := false) -> ShaderMaterial:
	var k := "%s %.2f" % [tex, from]
	if not _seen.has(k):
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/vision.gdshader")
		m.set_shader_parameter("tex", load("res://art/tex/%s.png" % tex))
		m.set_shader_parameter("from", from)
		m.set_shader_parameter("shy", 1.0 if shy else 0.0)
		m.set_shader_parameter("puddle", 1.0 if puddle else 0.0)
		_seen[k] = m
	return _seen[k]
func _quad(size: Vector2, at_: Vector3, turned: Vector3, m: Material) -> void:
	var q := MeshInstance3D.new()
	var s := QuadMesh.new()
	s.size = size
	s.subdivide_width = 3
	s.subdivide_depth = 3
	q.mesh = s
	q.material_override = m
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.position = at_
	q.rotation = turned
	add_child(q)
## The same in all three lengths of road, or he would see the joint.
func _visions(z: float) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 11
	for i in 150:
		var d := g.randf_range(0.4, LONG - 0.4)
		var s := -1.0 if i % 2 else 1.0
		var free := true
		for q in DOORS: if q[0] == s and absf(q[1] - d) < 1.35: free = false
		if not free: continue
		var size := g.randf_range(0.22, 0.46)
		_quad(Vector2(size, size), Vector3(s * (1.835 - g.randf() * 0.01), g.randf_range(0.45, 1.28), z - d), Vector3(0, -s * PI / 2, g.randf_range(-0.25, 0.25)), _sight("hy_red", [0.56, 0.62, 0.68, 0.74, 0.80, 0.86][i % 6]))
	for i in 18:
		var d := g.randf_range(0.8, LONG - 0.8)
		var s := 1.0 if i % 2 else -1.0
		var size := g.randf_range(0.75, 1.15)
		_quad(Vector2(size, size * 1.1), Vector3(s * 1.845, g.randf_range(0.75, 1.0), z - d), Vector3(0, -s * PI / 2, g.randf_range(-0.2, 0.2)), _sight("stainface%d" % (i % 4), 0.62 + 0.06 * (i % 3), true))
	for i in 20: _quad(Vector2(0.40, g.randf_range(1.1, 2.0)), Vector3((0.62 if i % 2 else -0.62) + g.randf_range(-0.05, 0.05), 0.016, z - (i + g.randf()) * LONG / 20.0), Vector3(-PI / 2, 0, g.randf_range(-0.05, 0.05)), _sight("p_crowd", 0.60, false, true))

func far() -> float: return loops * LONG - who.global_position.z
func ahead(d: float) -> float: return who.global_position.z - (d - far())       ## where a point of the road lies now

func _set_dusk(v: float) -> void:
	dusk = v
	env.background_color = Color(0.014, 0.012, 0.018).lerp(Color(0.42, 0.22, 0.16), v)
	env.ambient_light_color = Color(0.30, 0.34, 0.42).lerp(Color(0.40, 0.62, 0.66), smoothstep(0.2, 0.7, Mood.trip)).lerp(Color(0.78, 0.60, 0.52), v)
	env.ambient_light_energy = lerpf(0.55 + 1.15 * smoothstep(0.1, 0.7, Mood.trip), 0.95, v)
	env.fog_depth_begin = lerpf(1.5, 4.0, v)
	env.fog_depth_end = lerpf(23.0, 34.0, v)
	_set_tide(tide)

## The neighbour with her broom. She greets him as if it were the first time.
func neighbour(d: float, side: float) -> Person:
	var q := person("nb", Vector3(side * 1.12, 0.02, ahead(d)), -side * 0.9, "sweep")
	q.give("broom_item", Vector3(0.0, -0.33, 0.03), Vector3(0.75, 0, 0.12))
	q.watch = who
	return q
## Somebody of the village at his gate, who has something to say to him.
func greeter(kind: String, d: float, side: float, pose := "stand") -> Person:
	var q := person(kind, Vector3(side * 1.18, 0.02, ahead(d)), -side * 0.7, pose)
	q.watch = who
	return q
func children_play() -> void:
	for i in 2:
		var q := person(["kid", "kidb"][i], Vector3(0.7 - i * 0.9, 0.0, -13.0 - i * 1.1), PI, "run")
		_kid(q, i)
func _kid(q: Person, i: int) -> void:
	await q.go([Vector3(-0.6 + i, 0, -17.0), Vector3(0.5 - i * 0.8, 0, -19.5), Vector3(-1.1, 0, -21.5), Vector3(-2.9, 0, -21.6)], 2.5 + i * 0.2)
	if is_instance_valid(q): q.queue_free()

## Look back and it stands there, quite still. Look again and it is nearer.
func _look_back() -> void:
	var yaw := absf(wrapf(who.rotation.y, -PI, PI))
	if not _back and yaw > 1.75 and looks < 4:
		_back = true
		march.position = Vector3(0, 0, who.global_position.z + [20.0, 12.0, 6.0, 2.3][looks])
		march.visible = true
		looks += 1
		Snd.sfx("near_drum", march.global_position + Vector3.UP, 4.0 + looks * 2.0)
		if looks > 2: (who as Player).shake(0.4)
	elif _back and yaw < 1.2:
		_back = false
		march.visible = false
func clear_road() -> void:
	follow = false
	march.visible = false
	for c in get_children(): if c is Person and not c in puppets: c.queue_free()

## The road ends at a lit door. He must stand less than 40 m from the start for this.
func come_home() -> Person:
	still = true
	drizzle.emitting = false
	clear_road()
	for c in get_children():
		if c is Node3D and c != home and c.position.z < -39.5 and not (c is OmniLight3D): c.visible = false
	home = (load("res://art/kitchen.glb") as PackedScene).instantiate()
	add_child(home)
	dress(home)
	home.position.z = -LONG
	home.find_child("kt_bowl", true, false).visible = false
	var fire := lamp(Vector3(-0.18, 0.95, -LONG - 2.75), Color(1.0, 0.50, 0.18), 1.3, 4.6, true)
	fire.set_meta("home", true)
	var oil := lamp(Vector3(0.62, 0.95, -LONG - 2.6), Color(1.0, 0.72, 0.38), 0.8, 5.0, true)
	oil.set_meta("home", true)
	var out := lamp(Vector3(0.75, 2.35, -LONG + 0.55), Color(1.0, 0.66, 0.34), 1.5, 6.0)
	out.set_meta("home", true)
	var s := steam(Vector3(-0.18, 0.95, -LONG - 3.02), 0.16, 12)
	s.name = "pot_steam"
	var mum := person("mum", Vector3(-0.16, 0.02, -LONG - 2.36), PI, "cook")
	return mum
## The fire goes down to embers; only the oil lamp is left, and not much of that.
func fire_low(seconds: float, v := 0.10) -> void:
	for c in get_children(): if c is OmniLight3D and c.has_meta("home"): create_tween().tween_property(c, "light_energy", c.light_energy * v, seconds)
func open_all() -> void:
	for d in doors:
		d.shut = false
		d.a.rotation.y = -d.side * deg_to_rad(74)
		d.b.rotation.y = d.side * deg_to_rad(74)

func _set_tide(v: float) -> void:
	tide = v
	glass.set_shader_parameter("wet_tint", Color(0.30, 0.14, 0.08).lerp(Color(0.9, 0.06, 0.03), v))
	env.fog_light_color = Color(0.030, 0.036, 0.046).lerp(Color(0.055, 0.085, 0.090), smoothstep(0.3, 0.8, Mood.trip)).lerp(Color(0.34, 0.20, 0.15), dusk).lerp(Color(0.10, 0.012, 0.010), v)

const BAND := ["wedding_drum", "wedding_horn", "wedding_gong", "wedding_horn"]
func strike_up() -> void:                      ## the band starts; the fourth is a second horn that never finds the note
	for n in BAND:
		var a := Snd.src(n, self, Vector3.ZERO, -8, 3.0)
		a.max_distance = 90
		band.append(a)
	for a in band: a.play(0.0)

func hush_band(seconds := 0.05) -> void:
	for a in band: create_tween().tween_property(a, "volume_db", -80.0, seconds)
	band.clear()

## Someone runs out of the dark towards him and past.
func runner(kind: String, side: float, ahead: float, pace: float, scream := true, masked := false) -> void:
	var p := Person.make(kind)
	add_child(p)
	var z := who.global_position.z
	p.position = Vector3(side, 0.02, z - ahead)
	p.rotation.y = 0
	p.pose = "run"
	p.speed = pace
	if masked: p.mask()
	var steps := Snd.src("breath_run", p, Vector3(0, 1.5, 0), -6, 1.2)
	var passed := false
	while is_inside_tree() and is_instance_valid(p) and p.position.z < who.global_position.z + 9.0:
		var dt := get_process_delta_time()
		p.position.z += pace * dt
		var gap := p.position.z - who.global_position.z
		if absf(gap) < 2.2: p.position.x = move_toward(p.position.x, signf(p.position.x - who.global_position.x + 0.001) * 1.1, dt * 1.6)
		if not passed and gap > -1.6:
			passed = true
			Snd.sfx("run_by", p.position + Vector3.UP, 2)
			if scream: Snd.sfx("gasp" if randf() < 0.5 else "scream", p.position + Vector3.UP * 1.5, -6)
			(who as Player).shake(0.25)
		await get_tree().process_frame
	if is_instance_valid(steps): steps.stop()
	if is_instance_valid(p): p.queue_free()

func drop(kind: String, p: Vector3) -> void:   ## a bowl or a sandal left on the road
	if kind == "bowl":
		var b := Items.make("bowl_item")
		add_child(b)
		b.position = p + Vector3.UP * 1.0
		var t := create_tween()
		t.tween_property(b, "position", p + Vector3(0, 0.05, 0.5), 0.42).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await t.finished
		b.queue_free()
		Snd.sfx("bowl_break", p)
		burst(p + Vector3(0, 0.05, 0.5), Color(0.9, 0.88, 0.8), 26, 2.2, 0.035, 0.7)
	else: Snd.sfx("sandal_drop", p)

func slam(d: Dictionary) -> void:
	if d.shut: return
	d.shut = true
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(d.a, "rotation:y", 0.0, 0.16)
	t.tween_property(d.b, "rotation:y", 0.0, 0.13)
	await t.finished
	var at_ := Vector3(d.side * 1.9, 1.2, d.z)
	Snd.sfx("door_slam", at_, 3)
	burst(at_ - Vector3(d.side * 0.2, -0.9, 0), Color(0.45, 0.40, 0.33), 18, 0.9, 0.03, 0.9, -1.5)
	var gap: float = absf(who.global_position.z - d.z)
	(who as Player).shake(clampf(1.2 - gap * 0.2, 0.0, 0.8))

## After the jump the gates ahead look as those ahead looked before it.
func _shift_doors() -> void:
	var was := {}
	for d in doors: was["%d %.1f" % [d.side, d.z]] = d.shut
	for d in doors:
		d.shut = was.get("%d %.1f" % [d.side, d.z - LONG], false)
		d.a.rotation.y = 0.0 if d.shut else -d.side * deg_to_rad(74)
		d.b.rotation.y = 0.0 if d.shut else d.side * deg_to_rad(74)
func close_all() -> void:
	for d in doors:
		d.shut = true
		d.a.rotation.y = 0
		d.b.rotation.y = 0

func _process(dt: float) -> void:
	_t += dt
	if who == null: return
	var p := who.global_position
	if p.z < -LONG and not still:              # the joint he never sees
		(who as Player).carry(Vector3(0, 0, LONG))
		for c in get_children(): if c is Person and not c in puppets or c == march: c.position.z += LONG
		p = who.global_position
		loops += 1
		_shift_doors()
		looped.emit(loops)
	if follow: _look_back()
	for l in lanterns:
		var s: float = l.get_meta("seed")
		l.visible = absf(l.position.z - p.z) < lerpf(17.0, 24.0, dusk) and (home == null or l.position.z > -LONG)
		l.light_energy = (1.1 + 0.25 * sin(_t * 7.0 + s) * sin(_t * 3.1 + s * 2.0)) * (1.0 - 0.55 * tide) * (1.0 + 0.5 * dusk)
	var cam: Camera3D = (who as Player).cam
	var f := -cam.global_basis.z
	f.y = 0
	f = f.normalized() if f.length() > 0.01 else Vector3.FORWARD
	var side := Vector3(-f.z, 0, f.x)
	drizzle.global_position = p + f * 7.4 + Vector3.UP * 3.0
	var pulse := 0.8 + 0.2 * sin(_t * 10.4)
	red.global_position = p - f * 9.0 + Vector3.UP * 1.5
	red.look_at(p + f * 8.0 + Vector3.UP * 0.9)
	red.light_energy = tide * 2.4 * pulse
	red.visible = tide > 0.02
	for i in puppets.size():
		var q := puppets[i]
		q.global_position = p - f * (4.4 + i * 0.7) + side * ([-0.75, 0.7, -0.1, 0.35][i] + sin(_t * 1.7 + i) * 0.12) + Vector3.UP * absf(sin(_t * 5.2 + i * 0.8)) * 0.06
		q.rotation.y = atan2(f.x, f.z)
		q.visible = tide > 0.1
	var gone := Mood.trip
	for i in band.size():
		var a: AudioStreamPlayer3D = band[i]
		var turn_ := f * 9.0
		if band_side == "behind": turn_ = -f * (5.0 - tide * 2.0) + side * (sin(_t * 0.7 + i * 2.1) * 2.2)
		if band_side == "round": turn_ = (f * cos(_t * 0.8 + i * TAU / 4.0) + side * sin(_t * 0.8 + i * TAU / 4.0)) * 3.0
		a.global_position = p + turn_ + Vector3.UP * 1.4
		a.volume_db = Snd._list[BAND[i]].db + band_db + (linear_to_db(clampf((gone - 0.35) * 2.0, 0.0001, 1.0)) if i == 3 else 0.0)
		a.pitch_scale = [1.0 + 0.10 * gone, 1.0 + gone * (0.045 * sin(_t * 0.9) - 0.04), 1.0 - 0.16 * gone, 0.93 + 0.05 * sin(_t * 1.7)][i]
