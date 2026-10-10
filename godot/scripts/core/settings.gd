extends Node
## Autoload "Settings": every player option, saved to user://settings.cfg (requirements SET-1..4, UI-1).
## Read with Settings.get_value("section/key"); change with Settings.set_value(...) which saves and emits `changed`.

signal changed(key: String, value: Variant)

var PATH: String = "user://" + ("test_" if "--profile=test" in OS.get_cmdline_user_args() else "") + "settings.cfg"   ## --profile=test uses separate files
const DEFAULTS := {
	"general/language": "",              # "" = not chosen yet (first boot shows the language picker)
	"general/benchmark_done": false,
	"graphics/preset": 1,                # Quality.MEDIUM
	"graphics/fov": 75.0,
	"graphics/brightness": 1.0,          # tonemap exposure multiplier
	"graphics/film_grain": true,
	"graphics/vsync": true,
	"graphics/max_fps": 0,               # 0 = unlimited
	"graphics/fullscreen": true,
	"controls/sensitivity": 1.0,
	"controls/invert_y": false,
	"controls/crouch_toggle": false,
	"audio/master": 0.8,
	"audio/music": 0.7,
	"audio/sfx": 0.8,
	"audio/ambience": 0.8,
	"audio/voice": 1.0,
	"access/subtitles": true,
	"access/guide": true,                      ## show the way: HUD arrow + marker to the next place (playtest 2026-10-10)
	"access/subtitle_size": 1.0,
	"access/reduce_flashes": false,
	"access/colorblind_alerts": false,
	"access/camera_shake": true,
	"access/blood_tint": 1.0,
}

var _cfg := ConfigFile.new()

func _ready() -> void:
	_cfg.load(PATH)          # missing file = defaults
	_apply_all()

func get_value(key: String) -> Variant:
	var parts := key.split("/")
	return _cfg.get_value(parts[0], parts[1], DEFAULTS[key])

func set_value(key: String, value: Variant) -> void:
	var parts := key.split("/")
	_cfg.set_value(parts[0], parts[1], value)
	_cfg.save(PATH)
	_apply(key, value)
	changed.emit(key, value)

func reset_section(section: String) -> void:
	for key in DEFAULTS:
		if key.begins_with(section + "/"):
			set_value(key, DEFAULTS[key])

func _apply_all() -> void:
	for key in DEFAULTS:
		_apply(key, get_value(key))

func _apply(key: String, value: Variant) -> void:
	match key:
		"general/language":
			if value != "":
				TranslationServer.set_locale(value)
		"graphics/preset":
			if not _has_cmdline("--preset="):
				Quality.set_preset(value)
		"graphics/vsync":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if value else DisplayServer.VSYNC_DISABLED)
		"graphics/max_fps":
			Engine.max_fps = value
		"graphics/fullscreen":
			if not DisplayServer.get_name() == "headless" and not OS.has_feature("movie") and not OS.has_feature("editor"):
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if value else DisplayServer.WINDOW_MODE_WINDOWED)
		"audio/master", "audio/music", "audio/sfx", "audio/ambience", "audio/voice":
			var bus := AudioServer.get_bus_index(key.get_slice("/", 1).capitalize())
			if bus >= 0:
				AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value, 0.0001)))

func _has_cmdline(prefix: String) -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(prefix):
			return true
	return false
