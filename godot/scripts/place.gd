class_name Place extends Node3D
## Base of every place: model, retro surfaces, lamps, things to look at or use, doors, particles, people.
const SURFACE := preload("res://shaders/psx.gdshader")
const CUT := ["net", "leaves", "vent", "flame_leaves", "flame_flowers", "pine", "grass", "p_torn", "flame", "claw_wide", "p_nghenh", "rice_card", "karst", "p_step", "p_chalkline", "p_chalkhand", "banana", "road_dirt", "bank", "scratch", "back_cateye"]
const FOLIAGE := ["canopy", "bamboo_leaf", "bamboo_far", "tuft", "fern", "reed", "bush", "tree_far", "rice_card", "grass_low", "corn", "cassava", "greens", "co_palm", "areca_far"]      ## cards that sway and must not thin out far away
static var _mats := {}
var things: Array = []           ## entries that can be looked at or used: {name, text, id, verb, center ...}
var people := {}                 ## who -> Person
var env := Environment.new()
static var web := RenderingServer.get_current_rendering_method() == "gl_compatibility"   ## the demo in the browser: another renderer, see shaders/web.gdshaderinc
var sun := DirectionalLight3D.new()
var who: Node3D                  ## the player
var model: Node3D
var place := ""
var start := Transform3D()       ## where Dũng stands when the place opens
var step_kind := "shoe"          ## sound of his steps here
var room_echo := 0.12            ## how much the place rings
var beds := {}                   ## background sounds and their weight

static func surface(n: String) -> ShaderMaterial:
	if not _mats.has(n) and n.begins_with("lean_"):            # only in the browser: many textures in one stack (tools/web_lean.gd)
		var j := ShaderMaterial.new()
		j.shader = load("res://shaders/lean_%s.gdshader" % n.get_slice("_", 2))
		j.set_shader_parameter("tex", load("res://lean/%s.png" % n.get_slice("_", 1)))
		j.set_shader_parameter("alive", 1.0 if n.ends_with("_alive") else 0.0)
		_mats[n] = j
	if not _mats.has(n):
		var m := ShaderMaterial.new()
		m.shader = SURFACE
		m.set_shader_parameter("tex", load("res://art/tex/%s.png" % n))
		if n in CUT or n.begins_with("stain"): m.set_shader_parameter("cut", 1.0)
		if n in FOLIAGE: m.set_shader_parameter("cut", 2.0)
		if n.begins_with("back_") or n.begins_with("scene_") or n in ["flame", "ember"]: m.set_shader_parameter("glow", 1.0)
		_mats[n] = m
	return _mats[n]

static func dress(root: Node) -> void:
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null: continue
		for s in m.mesh.get_surface_count():
			var q := m.mesh.surface_get_material(s)
			if q: m.set_surface_override_material(s, surface(q.resource_name))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		if web and not String(m.name).split("_")[0] in ["zone", "backdrop", "stain", "scenery", "gate"]:      # a cup in the distance is less than a dot, and costs as much as a house
			var big := m.get_aabb().size.length()
			if big < 4.0: m.visibility_range_end = maxf(8.0, big * 32.0)
			if big < 0.45: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if m.name.begins_with("backdrop") or m.name.begins_with("stain") or m.name.begins_with("scenery"): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## A model; in the browser its lighter twin, when there is one.
static func scene(path: String) -> PackedScene:
	var twin := "res://lean/%s.scn" % path.get_file().get_basename()
	return load(twin if web and ResourceLoader.exists(twin) else path)
func load_model(path: String) -> void:
	model = scene(path).instantiate()
	add_child(model)
	dress(model)

func find(n: String) -> MeshInstance3D: return model.find_child(n, true, false) as MeshInstance3D
func at(n: String) -> Vector3:
	var m := find(n)
	return (m.global_transform * m.get_aabb()).get_center()

func air(sky: Color, ambient: Color, energy: float, fog: Color, begin: float, end: float, density := 1.0) -> void:
	env.background_mode = Environment.BG_COLOR
	env.background_color = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = ambient
	env.ambient_light_energy = energy
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = fog
	env.fog_depth_begin = begin
	env.fog_depth_end = end
	env.fog_density = density
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	var w := WorldEnvironment.new()
	if web: env.tonemap_exposure = 1.25 if name in ["classroom", "lane"] else 1.05
	w.environment = env
	add_child(w)

func sunlight(deg: Vector3, c: Color, e: float, reach := 30.0) -> void:
	sun.rotation_degrees = deg
	sun.light_color = c
	sun.light_energy = e
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = reach
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias = 0.03
	add_child(sun)

func lamp(p: Vector3, c: Color, e: float, reach: float, shadow := false) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = p
	o.light_color = c
	o.light_energy = e
	o.omni_range = reach
	o.omni_attenuation = 1.1
	o.shadow_enabled = shadow
	o.shadow_bias = 0.04
	add_child(o)
	return o

func particles(col: Color, n: int, life: float, p: Vector3, ext: Vector3, size: float, soft := false) -> CPUParticles3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = col
	m.vertex_color_use_as_albedo = true
	if col.a < 1.0: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if soft:
		var g := GradientTexture2D.new()
		g.width = 16
		g.height = 16
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(0.5, 0.0)
		g.gradient = Gradient.new()
		g.gradient.set_color(0, Color.WHITE)
		g.gradient.set_color(1, Color(1, 1, 1, 0))
		m.albedo_texture = g
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.material = m
	var c := CPUParticles3D.new()
	c.mesh = q
	c.amount = n
	c.lifetime = life
	c.preprocess = life
	c.position = p
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	c.emission_box_extents = ext
	c.initial_velocity_min = 0.005
	c.initial_velocity_max = 0.03
	c.spread = 180
	c.gravity = Vector3(0, -0.004, 0)
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(c)
	return c

func steam(p: Vector3, size := 0.09, n := 9) -> CPUParticles3D:
	var s := particles(Color(0.85, 0.82, 0.74, 0.16), n, 1.6, p, Vector3(0.05, 0.01, 0.05), size, true)
	s.gravity = Vector3(0, 0.12, 0)
	s.scale_amount_min = 0.7
	s.scale_amount_max = 1.7
	return s

func burst(p: Vector3, col: Color, n: int, speed: float, size: float, life := 0.5, fall := -6.0) -> void:
	var c := particles(col, n, life, p, Vector3(0.01, 0.01, 0.01), size)
	c.one_shot = true
	c.preprocess = 0
	c.explosiveness = 0.92
	c.initial_velocity_min = speed * 0.4
	c.initial_velocity_max = speed
	c.gravity = Vector3(0, fall, 0)
	c.restart()
	get_tree().create_timer(life + 0.4).timeout.connect(func(): if is_instance_valid(c): c.queue_free())

func person(kind: String, pos: Vector3, yaw := 0.0, pose := "stand") -> Person:
	var p := Person.make(kind)
	add_child(p)
	p.position = pos
	p.rotation.y = yaw
	p.pose = pose
	people[kind] = p
	return p

# ---------- things ----------
func _box_of(nodes: Array) -> AABB:
	var box := AABB()
	var first := true
	for n in nodes:
		var m := find(n)
		if m == null:
			push_error("%s: no object called %s" % [name, n])
			continue
		var b := m.global_transform * m.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box

func add_thing(e: Dictionary, box: AABB, size := -1.0) -> StaticBody3D:
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = box.size
	c.shape = sh
	s.add_child(c)
	s.collision_layer = 2
	s.collision_mask = 0
	s.position = box.get_center()
	s.set_meta("entry", e)
	s.set_meta("size", box.get_volume() if size < 0 else size)
	e["center"] = box.get_center()
	e["body"] = s
	things.append(e)
	add_child(s)
	return s

func read_things(file: String) -> void:
	for e: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % file)):
		var box := AABB(Vector3(e.box[0], e.box[1], e.box[2]), Vector3(e.box[3], e.box[4], e.box[5])) if e.has("box") else _box_of(e.nodes)
		add_thing(e, box.grow(0.012))

## Something the story listens for. It wins over plain things to look at.
func hot(id: String, box: AABB, label: Dictionary, verb := "use") -> Dictionary:
	cool(id)
	var e := {"id": id, "name": label, "verb": verb, "text": {}}
	add_thing(e, box, 0.0)
	return e

func hot_node(id: String, nodes: Array, label: Dictionary, verb := "use", grow := 0.03) -> Dictionary: return hot(id, _box_of(nodes).grow(grow), label, verb)
func hot_person(id: String, p: Person, label: Dictionary, verb := "talk") -> Dictionary:
	return hot(id, AABB(p.global_position + Vector3(-0.3, 0.1, -0.3), Vector3(0.6, 1.6, 0.6)), label, verb)
func front(node: String, dir: Vector3) -> void:      ## a thing that can only be used from this side
	for e in things: if e.get("id", "") == node or node in e.get("nodes", []): e["front"] = dir.normalized()
func thing(id: String) -> Dictionary:
	for e in things: if e.get("id", "") == id: return e
	return {}
func cool(id: String) -> void:
	for e in things.duplicate():
		if e.get("id", "") == id:
			things.erase(e)
			e.body.queue_free()
			e.body.collision_layer = 0

func hinge(e: Dictionary) -> void:                 ## make a looked-at door leaf solid and able to swing
	var leaf := find(e.nodes[0])
	var s: StaticBody3D = e.body
	s.collision_layer = 3
	e["leaf"] = leaf
	e["shut"] = leaf.rotation.y
	e["open"] = false
	var local := leaf.get_aabb()
	(s.get_child(0).shape as BoxShape3D).size = local.size + Vector3(0.0, 0.0, 0.02)
	s.set_meta("size", 1.0)
	s.reparent(leaf)
	s.transform = Transform3D(Basis(), local.get_center())

## Swing a door. It stays soft until the player is out of its way.
func swing(e: Dictionary, seconds := 0.9) -> void:
	if e.has("busy"): return
	e.busy = true
	e.open = not e.open
	e.body.collision_layer = 2
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(e.leaf, "rotation:y", e.shut + (deg_to_rad(e.swing) if e.open else 0.0), seconds)
	await t.finished
	e.center = e.body.global_position
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = (e.body.get_child(0) as CollisionShape3D).shape
	q.exclude = [e.body.get_rid()]
	while is_inside_tree():
		q.transform = e.body.global_transform
		var clear := true
		for h in get_world_3d().direct_space_state.intersect_shape(q, 8):
			if h.collider is CharacterBody3D: clear = false
		if clear: break
		await get_tree().physics_frame
	e.body.collision_layer = 3
	e.erase("busy")

func wall(box: AABB) -> StaticBody3D:              ## an invisible limit
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = box.size
	c.shape = sh
	s.add_child(c)
	s.position = box.get_center()
	add_child(s)
	return s

## The ground and the two sides of a crooked tunnel (art/tubes.py), as one body. pts: its middle on the ground; half: half its width, one number or one for every point.
func gallery(pts: Array, half: Variant, top := 2.5, shut := false) -> StaticBody3D:
	var f := PackedVector3Array()
	var rim: Array = []
	for i in pts.size():
		var d: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]) * Vector3(1, 0, 1)
		var side := d.normalized().cross(Vector3.UP) * (float(half[i]) if half is Array else float(half))
		rim.append([pts[i] - side, pts[i] + side])
	var quad := func(a: Vector3, b: Vector3, c: Vector3, e: Vector3): f.append_array(PackedVector3Array([a, b, c, a, c, e]))
	var up := Vector3.UP * top
	for i in pts.size() - 1:
		quad.call(rim[i][0], rim[i][1], rim[i + 1][1], rim[i + 1][0])
		for k in 2: quad.call(rim[i][k], rim[i + 1][k], rim[i + 1][k] + up, rim[i][k] + up)
	if shut:
		var e: Array = rim[-2]
		quad.call(e[0], e[1], e[1] + up, e[0] + up)
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(f)
	c.shape = sh
	s.add_child(c)
	add_child(s)
	return s
static func box(x: float, y: float, z: float, w: float, h: float, d: float) -> AABB: return AABB(Vector3(x - w / 2, y, z - d / 2), Vector3(w, h, d))
