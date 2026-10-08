extends Node
## Autoload "Quality": graphics presets Low / Medium / High / Ultra (requirements TEC-1..4).
## Areas register their WorldEnvironment + moon light with `register()`; changing the preset re-applies everything live.

signal changed(preset: int)

enum { LOW, MEDIUM, HIGH, ULTRA }
const NAMES := ["Low", "Medium", "High", "Ultra"]

const PRESETS := [
	{   # LOW: integrated graphics laptops, 30 fps at 720p
		"scale": 0.67, "fsr": true, "aa": Viewport.SCREEN_SPACE_AA_FXAA, "taa": false,
		"ssao": false, "ssr": false, "ssil": false, "sdfgi": false, "volumetric": false, "glow": false,
		"sun_shadow_size": 1024, "sun_shadow_mode": DirectionalLight3D.SHADOW_ORTHOGONAL, "sun_shadow_dist": 14.0,
		"local_shadows": 0, "shadow_atlas": 1024, "soft_shadows": RenderingServer.SHADOW_QUALITY_HARD,
		"lod_threshold": 4.0, "rain_drops": 900, "splashes": false, "grass": 0.35, "film_grain": true,
		"grove_range": 35.0, "grove_shadows": false,
	},
	{   # MEDIUM: GTX 1650 class, 60 fps at 1080p
		"scale": 0.77, "fsr": true, "aa": Viewport.SCREEN_SPACE_AA_FXAA, "taa": false,
		"ssao": true, "ssr": false, "ssil": false, "sdfgi": false, "volumetric": false, "glow": true,
		"sun_shadow_size": 2048, "sun_shadow_mode": DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, "sun_shadow_dist": 20.0,
		"local_shadows": 2, "shadow_atlas": 2048, "soft_shadows": RenderingServer.SHADOW_QUALITY_SOFT_LOW,
		"lod_threshold": 2.0, "rain_drops": 2200, "splashes": true, "grass": 0.65, "film_grain": true,
		"grove_range": 50.0, "grove_shadows": false,
	},
	{   # HIGH
		"scale": 1.0, "fsr": false, "aa": Viewport.SCREEN_SPACE_AA_FXAA, "taa": false,
		"ssao": true, "ssr": true, "ssil": false, "sdfgi": false, "volumetric": true, "glow": true,
		"sun_shadow_size": 4096, "sun_shadow_mode": DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS, "sun_shadow_dist": 30.0,
		"local_shadows": 4, "shadow_atlas": 4096, "soft_shadows": RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM,
		"lod_threshold": 1.0, "rain_drops": 4000, "splashes": true, "grass": 1.0, "film_grain": true,
		"grove_range": 70.0, "grove_shadows": true,
	},
	{   # ULTRA: real-time GI
		"scale": 1.0, "fsr": false, "aa": Viewport.SCREEN_SPACE_AA_DISABLED, "taa": true,
		"ssao": true, "ssr": true, "ssil": true, "sdfgi": true, "volumetric": true, "glow": true,
		"sun_shadow_size": 4096, "sun_shadow_mode": DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS, "sun_shadow_dist": 40.0,
		"local_shadows": 8, "shadow_atlas": 4096, "soft_shadows": RenderingServer.SHADOW_QUALITY_SOFT_HIGH,
		"lod_threshold": 1.0, "rain_drops": 6000, "splashes": true, "grass": 1.0, "film_grain": true,
		"grove_range": 90.0, "grove_shadows": true,
	},
]

var preset := MEDIUM
var _env: Environment
var _sun: DirectionalLight3D

func _ready() -> void:
	for a in OS.get_cmdline_user_args():          # e.g.  -- --preset=low
		if a.begins_with("--preset="):
			preset = maxi(0, NAMES.map(func(n): return n.to_lower()).find(a.get_slice("=", 1).to_lower()))

func value(key: String) -> Variant:
	return PRESETS[preset][key]

func set_preset(p: int) -> void:
	preset = clampi(p, LOW, ULTRA)
	apply()
	changed.emit(preset)

func register(env: Environment, sun: DirectionalLight3D) -> void:
	_env = env
	_sun = sun
	apply()

func apply() -> void:
	var q: Dictionary = PRESETS[preset]
	var vp := get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if q.fsr else Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = q.scale
	vp.screen_space_aa = q.aa
	vp.use_taa = q.taa
	vp.mesh_lod_threshold = q.lod_threshold
	vp.positional_shadow_atlas_size = q.shadow_atlas
	RenderingServer.directional_shadow_atlas_set_size(q.sun_shadow_size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(q.soft_shadows)
	RenderingServer.positional_soft_shadow_filter_set_quality(q.soft_shadows)
	if _env:
		_env.ssao_enabled = q.ssao
		_env.ssr_enabled = q.ssr
		_env.ssil_enabled = q.ssil
		_env.sdfgi_enabled = q.sdfgi
		_env.volumetric_fog_enabled = q.volumetric
		_env.glow_enabled = q.glow
	if _sun:
		_sun.shadow_enabled = true
		_sun.directional_shadow_mode = q.sun_shadow_mode
		_sun.directional_shadow_max_distance = q.sun_shadow_dist
	# local lights: only the N most important (group "shadow_light", sorted by priority meta) cast shadows
	var lights := get_tree().get_nodes_in_group("shadow_light")
	lights.sort_custom(func(a, b): return a.get_meta("priority", 0) > b.get_meta("priority", 0))
	for i in lights.size():
		lights[i].shadow_enabled = i < q.local_shadows
