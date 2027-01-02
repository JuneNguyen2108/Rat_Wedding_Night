class_name Forge extends Place
## Scene 36 (art/forge.py): the roof of Dậu the smith in the rain. Only the roof can be walked on; in the morning the yard is shown.
const VIEWS := {"roof": [-3.4, 3.2, -0.6, -70, -10], "gap": [-0.2, 3.4, -0.9, -90, -22], "yard": [0, 1.6, 7.6, 0, 0], "jar": [1.2, 1.5, 3.4, -42, -16], "poster": [-1.9, 1.3, 6.6, 180, -6], "down": [1.3, 3.5, 0.2, 180, -30]}
const GAP := Vector3(1.3, 3.27, -0.9)
var glow: OmniLight3D
var inside := 1.0: set = _set_inside     ## the lamp under the tiles
var rain: CPUParticles3D
var _hole: StandardMaterial3D
var _t := 0.0
func slope(x: float, z: float) -> float: return 2.25 + (-z + 0.7) / 3.0 * 1.85
func _ready() -> void:
	name = "forge"
	load_model("res://art/forge.glb")
	step_kind = "rat"
	room_echo = 0.05
	start = Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(-4.1, slope(0, -0.4) + 0.1, -0.4))
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	var A := Vector3(-5, slope(0, 0.7), 0.7)
	var B := Vector3(5, slope(0, 0.7), 0.7)
	var C := Vector3(5, slope(0, -2.3), -2.3)
	var D := Vector3(-5, slope(0, -2.3), -2.3)
	sh.set_faces(PackedVector3Array([A, B, C, A, C, D]))
	c.shape = sh
	s.add_child(c)
	add_child(s)
	for q in [[0, 0.66, 10, 0.1], [0, -2.15, 10, 0.1], [-4.75, -0.8, 0.1, 4], [4.0, -0.8, 0.1, 4]]: wall(box(q[0], 2.0, q[1], q[2], 4.0, q[3]))
	wall(box(0, -0.2, 3, 40, 0.2, 40))
	air(Color(0.020, 0.026, 0.040), Color(0.34, 0.42, 0.56), 1.0, Color(0.014, 0.018, 0.028), 3.0, 22.0)
	sunlight(Vector3(-48, 150, 0), Color(0.50, 0.60, 0.86), 0.7, 24)
	for m in ["ngoi", "yard_earth"]: surface(m).set_shader_parameter("wet", 0.55)
	for m in ["ngoi", "yard_earth"]: surface(m).set_shader_parameter("wet_tint", Color(0.050, 0.060, 0.078))
	_hole = StandardMaterial3D.new()
	_hole.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hole.disable_fog = true
	_hole.albedo_color = Color(1.0, 0.56, 0.20)
	find("gap_glow").material_override = _hole
	find("gap_glow").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	find("jar_white").visible = false
	glow = lamp(GAP + Vector3(0, 0.45, 0.15), Color(1.0, 0.58, 0.24), 1.5, 3.4)
	lamp(Vector3(-0.2, 1.2, 1.6), Color(1.0, 0.52, 0.20), 1.4, 5.0)
	rain = particles(Color(0.66, 0.76, 0.92, 0.34), 420 if web else 900, 0.55, Vector3(0, 7.0, 1.0), Vector3(8, 0.5, 8), 0.02)
	var q := QuadMesh.new()
	q.size = Vector2(0.010, 0.36)
	rain.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.albedo_color = Color(0.66, 0.76, 0.92, 0.30)
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA      # no drop hangs before the eye like a post
	m.distance_fade_min_distance = 0.9
	m.distance_fade_max_distance = 2.2
	rain.material_override = m
	rain.direction = Vector3(0.08, -1, 0)
	rain.spread = 1.0
	rain.initial_velocity_min = 12.0
	rain.initial_velocity_max = 15.0
	rain.gravity = Vector3.ZERO
	Mood.night = 0.95
func _exit_tree() -> void: for m in ["ngoi", "yard_earth"]: surface(m).set_shader_parameter("wet", 0.0)
func shot(n: float) -> void: if n > 0.5: dawn()
func _set_inside(v: float) -> void:
	inside = v
	if glow: glow.light_energy = 1.5 * v
	if _hole: _hole.albedo_color = Color(0.02, 0.016, 0.012).lerp(Color(1.0, 0.56, 0.20), v)
## The rain has stopped; grey.
func dawn() -> void:
	rain.visible = false
	inside = 0.0
	air(Color(0.50, 0.53, 0.56), Color(0.72, 0.76, 0.82), 0.95, Color(0.44, 0.47, 0.50), 6.0, 46.0)
	sun.light_energy = 0.35
	sun.light_color = Color(0.9, 0.92, 1.0)
	Mood.night = 0.30
func _process(dt: float) -> void:
	_t += dt
	if inside > 0.01 and glow: glow.light_energy = 1.5 * inside * (0.84 + 0.16 * sin(_t * 9.0) * sin(_t * 4.3))
