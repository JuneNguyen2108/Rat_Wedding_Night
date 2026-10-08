class_name SkyRig
extends Node3D
## Night sky, moonlight, fog, colour grade, rain, lightning and the finishing pass for one area.
## Drop one SkyRig into an area scene; it builds its children in code and follows the autoloads Night + Quality.

const HDRI := "res://assets/cc0/hdri/qwantani_night_puresky.hdr"
const MOON_DIR := Vector3(-34.0, -18.0, 0.0)          # pitch, yaw (degrees) of the moonlight

@export var exposure := 1.0
@export var sky_energy := 0.35
@export var fog_density := 0.02

var env: Environment
var moon_light: DirectionalLight3D
var _moon_disc: MeshInstance3D
var _post: ShaderMaterial
var _rain: GPUParticles3D
var _splash: GPUParticles3D
var _rain_mat: StandardMaterial3D
var _base_moon_energy := 1.0
var _flash_tween: Tween
var _next_lightning := 8.0
var _ground_y := 0.0
var _ray_timer := 0.0
var _applied_wet := -1.0
var red_pulse := 0.0                                 ## driven by the Blood Moon gaze (gameplay, M3)

func _ready() -> void:
	_build_environment()
	_build_moon()
	_build_rain()
	_build_post()
	Quality.register(env, moon_light)
	# named methods (not lambdas): Godot disconnects them by itself when this area's sky is freed
	Quality.changed.connect(_on_quality)
	Night.weather_changed.connect(_on_night)
	Night.moon_changed.connect(_on_night)
	Settings.changed.connect(_on_setting)
	_apply_look()
	_apply_rain_amount()

func _on_quality(_p: int) -> void:
	_apply_rain_amount()

func _on_night(_v: int) -> void:
	_apply_look()

func _on_setting(k: String, _v: Variant) -> void:
	if k.begins_with("graphics/") or k.begins_with("access/"):
		_apply_look()

# ---------------------------------------------------------------- build
func _build_environment() -> void:
	var sky_mat := PanoramaSkyMaterial.new()
	sky_mat.panorama = load(HDRI)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = exposure
	env.fog_enabled = true
	env.fog_sky_affect = 0.6
	env.fog_height = 0.6
	env.fog_height_density = 0.25
	env.volumetric_fog_length = 24.0
	env.volumetric_fog_detail_spread = 1.5
	env.volumetric_fog_ambient_inject = 0.4
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.ssao_radius = 0.35
	env.ssao_intensity = 1.6
	env.ssr_max_steps = 48
	env.adjustment_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _build_moon() -> void:
	moon_light = DirectionalLight3D.new()
	moon_light.rotation_degrees = MOON_DIR
	moon_light.shadow_enabled = true
	moon_light.shadow_blur = 1.5
	moon_light.light_angular_distance = 0.6
	moon_light.add_to_group("moon_light")
	add_child(moon_light)
	var mesh := SphereMesh.new()
	mesh.radius = 6.0
	mesh.height = 12.0
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.disable_fog = true
	mesh.material = mm
	_moon_disc = MeshInstance3D.new()
	_moon_disc.mesh = mesh
	_moon_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_moon_disc)
	_moon_disc.position = moon_light.basis.z * 260.0

func _build_rain() -> void:
	_rain_mat = StandardMaterial3D.new()
	_rain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_rain_mat.albedo_color = Color(0.72, 0.78, 0.9, 0.22)
	_rain_mat.vertex_color_use_as_albedo = true
	var quad := QuadMesh.new()
	quad.size = Vector2(0.0035, 0.22)
	quad.material = _rain_mat
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(3.5, 0.1, 3.5)
	pm.direction = Vector3(0.08, -1, 0)
	pm.spread = 2.0
	pm.initial_velocity_min = 8.5
	pm.initial_velocity_max = 10.0
	pm.gravity = Vector3.ZERO
	_rain = GPUParticles3D.new()
	_rain.process_material = pm
	_rain.draw_pass_1 = quad
	_rain.lifetime = 0.55
	_rain.local_coords = false
	_rain.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	_rain.visibility_aabb = AABB(Vector3(-5, -8, -5), Vector3(10, 10, 10))
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_rain)
	# splashes: tiny white crowns popping on the ground around the camera
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	smat.albedo_color = Color(0.8, 0.85, 0.95, 0.3)
	var dot := GradientTexture2D.new()                 # soft round droplet
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.gradient = Gradient.new()
	dot.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	smat.albedo_texture = dot
	var squad := QuadMesh.new()
	squad.size = Vector2(0.008, 0.006)
	squad.material = smat
	var sp := ParticleProcessMaterial.new()
	sp.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	sp.emission_box_extents = Vector3(2.0, 0.0, 2.0)
	sp.direction = Vector3(0, 1, 0)
	sp.spread = 35.0
	sp.initial_velocity_min = 0.25
	sp.initial_velocity_max = 0.5
	sp.gravity = Vector3(0, -6, 0)
	sp.scale_min = 0.6
	sp.scale_max = 1.4
	_splash = GPUParticles3D.new()
	_splash.process_material = sp
	_splash.draw_pass_1 = squad
	_splash.lifetime = 0.22
	_splash.local_coords = false
	_splash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_splash)

func _build_post() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 50
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_post = ShaderMaterial.new()
	_post.shader = load("res://shaders/post_fx.gdshader")
	rect.material = _post
	layer.add_child(rect)
	add_child(layer)

# ---------------------------------------------------------------- look per weather / moon
func _apply_look() -> void:
	var blood := Night.moon == Night.Moon.BLOOD
	var w := Night.weather
	var stormy := w == Night.Weather.STORM
	var rainy := Night.is_raining()
	# moonlight: dimmer when overcast
	var energy := 0.85 if blood else 0.75
	if rainy:
		energy *= 0.55 if stormy else 0.7
	_base_moon_energy = energy
	moon_light.light_energy = energy
	moon_light.light_color = Color(1.0, 0.32, 0.24) if blood else Color(0.62, 0.72, 1.0)
	var disc := _moon_disc.mesh.material as StandardMaterial3D
	disc.albedo_color = Color(2.2, 0.25, 0.12) if blood else Color(1.6, 1.65, 1.8)
	_moon_disc.visible = not rainy                       # clouds hide the moon in rain and storms
	# sky + fog
	env.background_energy_multiplier = sky_energy * (0.45 if rainy else 1.0)
	env.ambient_light_energy = 0.55 if rainy else 0.75
	var fog_col := Color(0.16, 0.025, 0.02) if blood else Color(0.05, 0.07, 0.11)
	env.fog_light_color = fog_col
	env.fog_density = fog_density * (2.5 if w == Night.Weather.FOG else (1.6 if rainy else 1.0))
	env.volumetric_fog_density = 0.03 * (3.0 if w == Night.Weather.FOG else (1.8 if rainy else 1.0))
	env.volumetric_fog_albedo = Color(0.9, 0.35, 0.3) if blood else Color(0.75, 0.8, 0.95)
	# colour grade (luminance -> colour lookup): cold blue night, or blood red
	var g := Gradient.new()
	if blood:
		g.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
		g.colors = PackedColorArray([Color(0.01, 0, 0), Color(0.26, 0.07, 0.06), Color(0.78, 0.42, 0.34), Color(1, 0.9, 0.82)])
	else:
		g.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
		g.colors = PackedColorArray([Color(0, 0, 0.01), Color(0.22, 0.27, 0.36), Color(0.72, 0.72, 0.72), Color(1, 0.97, 0.9)])
	var lut := GradientTexture1D.new()
	lut.gradient = g
	env.adjustment_color_correction = lut
	if blood:                                            # accessibility: how strong the red tint is
		var tint: float = Settings.get_value("access/blood_tint")
		for i in g.get_point_count():
			var c := g.get_color(i)
			var grey := Color(c.v, c.v, c.v)
			g.set_color(i, grey.lerp(c, tint))
	env.tonemap_exposure = exposure * float(Settings.get_value("graphics/brightness"))
	env.adjustment_saturation = 0.85 if blood else 0.8
	env.adjustment_contrast = 1.08
	_post.set_shader_parameter("vignette", 0.55 if blood else 0.42)
	_post.set_shader_parameter("grain", 0.05 if (Quality.value("film_grain") and Settings.get_value("graphics/film_grain")) else 0.0)
	_rain.emitting = rainy
	_splash.emitting = rainy and Quality.value("splashes")
	(_rain.process_material as ParticleProcessMaterial).direction = Vector3(0.45 if stormy else 0.08, -1, 0.1 if stormy else 0.0)
	_next_lightning = randf_range(4.0, 8.0)

func _apply_rain_amount() -> void:
	_rain.amount = Quality.value("rain_drops")
	_splash.amount = maxi(8, Quality.value("rain_drops") / 6)
	_splash.emitting = Night.is_raining() and Quality.value("splashes")

# ---------------------------------------------------------------- per frame
func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam:
		var p := cam.global_position
		_rain.global_position = p + Vector3(0, 3.0, 0)
		_ray_timer -= delta
		if _ray_timer <= 0.0:
			_ray_timer = 0.25
			var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + Vector3(0, -3, 0)))
			_ground_y = hit.position.y if hit else p.y - 0.07
		_splash.global_position = Vector3(p.x, _ground_y + 0.002, p.z)
	_apply_wetness()
	_post.set_shader_parameter("red_pulse", maxf(red_pulse, Night.gaze_charge * float(Settings.get_value("access/blood_tint"))))
	if Night.weather == Night.Weather.STORM:
		_next_lightning -= delta
		if _next_lightning <= 2.0 and _next_lightning + delta > 2.0:
			Night.lightning_warning.emit(2.0)
		if _next_lightning <= 0.0:
			_next_lightning = randf_range(7.0, 16.0)
			strike()

## Wet look: shared CC0 materials get darker and glossier as Night.wetness rises.
func _apply_wetness() -> void:
	var w := Night.wetness
	if absf(w - _applied_wet) < 0.01:
		return
	_applied_wet = w
	for m in CC0Materials.all_loaded():
		var bm := m as BaseMaterial3D
		bm.roughness = lerpf(1.0, 0.32, w)
		var d := lerpf(1.0, 0.62, w)
		bm.albedo_color = Color(d, d, d)

## One lightning strike: double flash, then thunder after a delay that depends on distance.
func strike() -> void:
	if _flash_tween:
		_flash_tween.kill()
	Night.flash = true
	Night.lightning.emit(true)
	_flash_tween = create_tween()
	var base := _base_moon_energy
	var sky := env.background_energy_multiplier
	_flash_tween.tween_method(_set_flash.bind(base, sky), 0.0, 1.0, 0.04)
	_flash_tween.tween_method(_set_flash.bind(base, sky), 1.0, 0.2, 0.08)
	_flash_tween.tween_method(_set_flash.bind(base, sky), 0.2, 0.85, 0.05)
	_flash_tween.tween_method(_set_flash.bind(base, sky), 0.85, 0.0, 0.33)
	_flash_tween.tween_callback(func():
		Night.flash = false
		Night.lightning.emit(false))
	var delay := randf_range(0.3, 1.6)
	get_tree().create_timer(delay).timeout.connect(func():
		Night.thunder_left = 3.0
		Night.thunder.emit(3.0))

func _set_flash(f: float, base: float, sky: float) -> void:
	if Settings.get_value("access/reduce_flashes"):
		f *= 0.25
	moon_light.light_energy = base + f * 5.0
	env.background_energy_multiplier = sky + f * 1.5
	_post.set_shader_parameter("flash", f * 0.35)
	_rain_mat.albedo_color.a = 0.22 + f * 0.4
