extends Node
## Settings and the scene he has reached. Kept in user://.
var file := "user://prologue.json"
var touch := false                      ## played with the fingers (fingers.gd): set at the start, never saved
var settings := {"lang": "", "master": 0.9, "music": 0.8, "world": 1.0, "voice": 1.0, "mouse": 1.0, "invert": false, "arrows": false, "full": true, "shake": true, "calm": false, "text": 1.0, "fps": false, "gfx": 0.0}      # gfx, browser only: 0 by itself, 1 light, 2 medium, 3 best
var story := {"scene": "", "film_seen": false, "bag": [], "answers": {}}

func _enter_tree() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--profile="): file = "user://%s.json" % a.trim_prefix("--profile=")
	if OS.has_feature("web"): settings.full = false          # a browser fills the screen only when he asks for it
	if not FileAccess.file_exists(file): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	if d is Dictionary:
		for k in settings: if d.get("settings", {}).has(k) and typeof(d.settings[k]) == typeof(settings[k]): settings[k] = d.settings[k]
		for k in story: if d.get("story", {}).has(k) and typeof(d.story[k]) == typeof(story[k]): story[k] = d.story[k]

func _ready() -> void: apply.call_deferred()
func apply() -> void:
	Player.arrows(settings.arrows)
	if settings.lang in ["vi", "en"]: Lang.set_code(settings.lang)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(settings.master, 0.0001)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Voice"), linear_to_db(maxf(settings.voice, 0.0001)))
	_window()
## The window is touched only when "full screen" itself has changed: every other setting leaves it as it is, large, small or maximised.
var own_window := OS.get_cmdline_user_args().is_empty()      ## the tests keep their own window
var _full := false
var _before := DisplayServer.WINDOW_MODE_WINDOWED
func _window() -> void:
	if settings.full == _full or not own_window or DisplayServer.get_name() == "headless": return
	_full = settings.full
	var now := DisplayServer.window_get_mode()
	if _full:
		if now == DisplayServer.WINDOW_MODE_MAXIMIZED: _before = now
		else: _before = DisplayServer.WINDOW_MODE_WINDOWED
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else: DisplayServer.window_set_mode(_before)

func write() -> void:
	var f := FileAccess.open(file, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"settings": settings, "story": story}, "\t"))
func reach(scene: String) -> void:
	story.scene = scene
	write()
func fresh() -> void:
	story = {"scene": "", "film_seen": story.film_seen, "bag": [], "answers": {}}
	write()
