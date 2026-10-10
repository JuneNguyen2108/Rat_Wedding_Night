extends Screen
## Settings (SET-1..4): every change applies at once and is saved. In a running game a "Game" tab lets the player
## lower the difficulty (raising only at a chapter start, requirements §6).

var in_game := false
var _tab := 0
var _waiting_action := ""
var _waiting_button: Button

func build() -> void:
	dim(0.65)
	var v := centered_panel(860)
	title(v, tr("MENU_SETTINGS"), 40)
	var tabs := TabContainer.new()
	tabs.custom_minimum_size.y = 380
	v.add_child(tabs)
	_graphics(_tab_page(tabs, tr("SET_GRAPHICS")))
	_controls(_tab_page(tabs, tr("SET_CONTROLS")))
	_audio(_tab_page(tabs, tr("SET_AUDIO")))
	_access(_tab_page(tabs, tr("SET_ACCESS")))
	_language(_tab_page(tabs, tr("SET_LANGUAGE")))
	if in_game:
		_game(_tab_page(tabs, tr("SET_GAME")))
	tabs.current_tab = mini(_tab, tabs.get_tab_count() - 1)
	tabs.tab_changed.connect(func(t): _tab = t)
	button(v, tr("BACK"), back)

func _tab_page(tabs: TabContainer, label: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = label
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	scroll.add_child(v)
	return v

func _graphics(v: VBoxContainer) -> void:
	var names := Quality.NAMES.map(func(n): return tr("PRESET_" + n.to_upper()))
	option_setting(v, tr("SET_PRESET"), "graphics/preset", names, [0, 1, 2, 3])
	slider_setting(v, tr("SET_FOV"), "graphics/fov", 60, 100, 1)
	slider_setting(v, tr("SET_BRIGHTNESS"), "graphics/brightness", 0.5, 1.5, 0.05)
	toggle_setting(v, tr("SET_GRAIN"), "graphics/film_grain")
	toggle_setting(v, tr("SET_VSYNC"), "graphics/vsync")
	toggle_setting(v, tr("SET_FULLSCREEN"), "graphics/fullscreen")
	option_setting(v, tr("SET_MAXFPS"), "graphics/max_fps", [tr("UNLIMITED"), "30", "60", "120", "144"], [0, 30, 60, 120, 144])

func _controls(v: VBoxContainer) -> void:
	slider_setting(v, tr("SET_SENS"), "controls/sensitivity", 0.2, 3.0, 0.05)
	toggle_setting(v, tr("SET_INVERT"), "controls/invert_y")
	toggle_setting(v, tr("SET_CROUCH_TOGGLE"), "controls/crouch_toggle")
	text(v, tr("SET_KEYS"), 22, UITheme.GOLD)
	for action in Controls.REBINDABLE:
		var b := Button.new()
		b.text = Controls.key_name(action)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(func():
			_waiting_action = action
			_waiting_button = b
			b.text = tr("PRESS_KEY"))
		row(v, tr("ACT_" + action), b)
	button(v, tr("RESET"), func():
		Controls.reset()
		rebuild())

func _audio(v: VBoxContainer) -> void:
	for pair in [["SET_MASTER", "audio/master"], ["SET_MUSIC", "audio/music"], ["SET_SFX", "audio/sfx"],
			["SET_AMBIENCE", "audio/ambience"], ["SET_VOICE", "audio/voice"]]:
		slider_setting(v, tr(pair[0]), pair[1], 0.0, 1.0, 0.05)

func _access(v: VBoxContainer) -> void:
	toggle_setting(v, tr("SET_SUBTITLES"), "access/subtitles")
	toggle_setting(v, tr("SET_GUIDE"), "access/guide")
	slider_setting(v, tr("SET_SUB_SIZE"), "access/subtitle_size", 0.75, 1.75, 0.05)
	toggle_setting(v, tr("SET_REDUCE_FLASH"), "access/reduce_flashes")
	toggle_setting(v, tr("SET_COLORBLIND"), "access/colorblind_alerts")
	toggle_setting(v, tr("SET_SHAKE"), "access/camera_shake")
	slider_setting(v, tr("SET_BLOOD"), "access/blood_tint", 0.2, 1.0, 0.05)

func _language(v: VBoxContainer) -> void:
	for pair in [["Tiếng Việt", "vi"], ["English", "en"]]:
		var b := button(v, ("●  " if Settings.get_value("general/language") == pair[1] else "○  ") + pair[0],
			func(): Settings.set_value("general/language", pair[1]))
		b.add_theme_font_size_override("font_size", 24)

func _game(v: VBoxContainer) -> void:
	text(v, tr("DIFF_ONLY_LOWER"), 18)
	for level in [Difficulty.EASY, Difficulty.MEDIUM, Difficulty.HARD, Difficulty.HELL]:
		var mark := "●  " if level == Difficulty.level else "○  "
		var b := button(v, mark + tr(Difficulty.name_key(level)), _set_difficulty.bind(level))
		b.disabled = not Difficulty.can_change_to(level, false)

func _set_difficulty(level: int) -> void:
	Difficulty.set_level(level)
	if not SaveGame.data.is_empty():
		SaveGame.data.difficulty = level
	rebuild()

func _input(e: InputEvent) -> void:
	if _waiting_action != "" and e is InputEventKey and e.pressed:
		get_viewport().set_input_as_handled()
		if e.physical_keycode != KEY_ESCAPE:
			Controls.rebind(_waiting_action, e.physical_keycode)
		_waiting_button.text = Controls.key_name(_waiting_action)
		_waiting_action = ""
