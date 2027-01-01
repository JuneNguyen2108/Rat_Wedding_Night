class_name Menu extends Control
## Title screen over the old print, and every page of it: language, scenes, settings, credits, pause.
const SCENES := ["dream", "wake", "school", "class", "letter", "night", "pack", "station", "bus", "film"]
const PAGES := ["scenes", "scenes1"]          ## the prologue; chapter one
var main
var page := ""
var list := GridContainer.new()          ## one column; two for the scenes on a telephone
var head := Label.new()
var sub := Label.new()
var veil := ColorRect.new()
var foot := Label.new()
var roll := RichTextLabel.new()
var _from := "home"
# ---------- the pictures behind the main menu ----------
const EVERY := 12.0
const DARK := 0.4                      ## seconds down into the dark; as long again to come up
## name, place, eye from and to (x, y, z), turn from and to, tilt from and to (degrees), lens
const SLIDES := [
	["print", "film"],
	["dusk", "lane", Vector3(0.35, 1.5, -1.6), Vector3(0.1, 1.55, -4.2), 4.0, -5.0, -2.0, -1.0, 58.0],
	["march", "lane", Vector3(0.25, 1.45, -21.5), Vector3(0.05, 1.5, -19.6), 184.0, 180.0, 0.0, 1.0, 50.0],
	["mum", "lane", Vector3(0.22, 1.5, -40.35), Vector3(0.30, 1.48, -41.0), 20.0, 24.0, -7.0, -9.0, 58.0],
	["room", "dorm", Vector3(0.75, 1.55, -2.9), Vector3(0.35, 1.5, -1.9), 172.0, 186.0, -5.0, -6.0, 64.0],
	["corridor", "dorm", Vector3(1.6, 1.5, 5.25), Vector3(-2.2, 1.5, 5.2), 92.0, 88.0, -2.0, -2.0, 60.0],
	["school", "school", Vector3(0.6, 1.5, -1.2), Vector3(1.0, 1.5, -3.2), -20.0, -8.0, 2.0, 1.0, 60.0],
	["class", "classroom", Vector3(0.5, 1.5, -1.2), Vector3(0.1, 1.5, -2.6), 6.0, 12.0, 0.0, 2.0, 56.0],
	["station", "station", Vector3(3.8, 1.65, 1.2), Vector3(1.6, 1.6, 0.2), 24.0, 6.0, -2.0, -1.0, 60.0],
	["bus", "bus", Vector3(0.0, 1.62, -6.5), Vector3(0.0, 1.5, -5.2), 184.0, 180.0, -12.0, -8.0, 62.0]]
var slide := -1                        ## the picture shown now; -1: none, a scene is being played
var slides_t := 0.0
var eye: Camera3D
var _dark := ColorRect.new()
var side: TextureRect
var _dim: Tween
var _shown: Place

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_dark)
	_dark.set_anchors_preset(PRESET_FULL_RECT)
	_dark.mouse_filter = MOUSE_FILTER_IGNORE
	_dark.color = Color(0.012, 0.010, 0.010, 0.0)
	side = TextureRect.new()                # darker on the left, where the words are, also over a bright yard
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([0.0, 0.30, 0.72])
	g.gradient.colors = PackedColorArray([Color(0.03, 0.02, 0.015, 0.80), Color(0.03, 0.02, 0.015, 0.58), Color(0.03, 0.02, 0.015, 0.0)])
	side.texture = g
	side.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	side.set_anchors_preset(PRESET_FULL_RECT)
	side.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(side)
	add_child(veil)
	veil.set_anchors_preset(PRESET_FULL_RECT)
	veil.mouse_filter = MOUSE_FILTER_IGNORE
	for q in [[head, 66, Vector2(0.06, 0.06), "CormorantGaramond"], [sub, 21, Vector2(0.065, 0.165), "BeVietnamPro-Medium"], [foot, 16, Vector2(0.065, 0.945), "BeVietnamPro-Medium"]]:
		var l: Label = q[0]
		l.add_theme_font_override("font", Hud.font(q[3]))
		l.add_theme_font_size_override("font_size", q[1])
		l.add_theme_color_override("font_color", Color("f2e6c8") if l != foot else Color("dcc99e"))
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.85))
		l.add_theme_constant_override("outline_size", 8)
		l.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(l)
		l.anchor_left = q[2].x
		l.anchor_top = q[2].y
		l.anchor_right = 0.96
	foot.anchor_top = 1.0                    # always whole, whatever the window
	foot.anchor_bottom = 1.0
	foot.offset_top = -52
	foot.offset_bottom = -20
	foot.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_fit_window()
	add_child(list)
	list.anchor_left = 0.055
	list.anchor_right = 0.60
	list.anchor_top = 0.27
	list.anchor_bottom = 0.92
	list.add_theme_constant_override("v_separation", 6)
	list.add_theme_constant_override("h_separation", 14)
	add_child(roll)
	roll.anchor_left = 0.065
	roll.anchor_right = 0.94
	roll.anchor_top = 0.25
	roll.anchor_bottom = 0.84
	roll.bbcode_enabled = true
	roll.focus_mode = FOCUS_NONE
	for f in ["normal", "bold"]: roll.add_theme_font_override(f + "_font", Hud.font("BeVietnamPro-Medium" if f == "normal" else "BeVietnamPro-SemiBold"))
	for f in ["normal", "bold"]: roll.add_theme_font_size_override(f + "_font_size", 19)
	roll.add_theme_color_override("default_color", Color("dccfae"))
	visible = false
	Lang.changed.connect(func(): if visible: show_page(page))

func _button(text: String, act: Callable, off := false) -> Button:
	var b := Button.new()
	b.text = text
	b.flat = true
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.disabled = off
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", Hud.font("BeVietnamPro-SemiBold"))
	b.add_theme_font_size_override("font_size", 27)
	b.add_theme_color_override("font_color", Color("d8c8a2"))
	for s in ["font_hover_color", "font_focus_color", "font_hover_pressed_color"]: b.add_theme_color_override(s, Color("ffcf72"))
	b.add_theme_color_override("font_pressed_color", Color("ff7a4a"))
	b.add_theme_color_override("font_disabled_color", Color(0.5, 0.46, 0.38, 0.6))
	b.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.85))
	b.add_theme_constant_override("outline_size", 7)
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color(0.45, 0.10, 0.06, 0.42)
	focus.border_color = Color("c8452e")
	focus.border_width_left = 5
	b.add_theme_stylebox_override("focus", focus)
	for s in ["normal", "hover", "pressed", "disabled"]:
		var e := StyleBoxEmpty.new()
		e.content_margin_left = 16
		var pad := (14 if page != "settings" else 12) if Save.touch else (5 if page == "settings" else 3)       # a finger is thicker than an arrow
		e.content_margin_top = pad
		e.content_margin_bottom = pad
		b.add_theme_stylebox_override(s, e)
	b.pressed.connect(func():
		Snd.sfx("ui_ok")
		act.call())
	b.mouse_entered.connect(func(): if not b.disabled and not b.has_focus(): b.grab_focus())
	b.focus_entered.connect(func(): if list.has_meta("ready"): Snd.sfx("ui_move"))
	list.add_child(b)
	return b

## A window taller than the screen hides the last line of the menu.
func _fit_window() -> void:
	if DisplayServer.get_name() == "headless" or DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED: return
	var free_ := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var border := DisplayServer.window_get_size_with_decorations() - DisplayServer.window_get_size()
	var size_ := DisplayServer.window_get_size()
	var k := minf((free_.size.x - border.x) / float(size_.x), (free_.size.y - border.y) / float(size_.y))
	if k >= 1.0 or k <= 0.1: return
	size_ = Vector2i(Vector2(size_) * k)
	DisplayServer.window_set_size(size_)
	DisplayServer.window_set_position(free_.position + Vector2i((free_.size.x - size_.x) / 2, border.y))

## Hang up picture n. The place itself stands there, but without its sounds and without him in it.
func hang(n: int) -> void:
	slide = n
	slides_t = 0.0
	var q: Array = SLIDES[n]
	var l: Player = main.player
	Snd.quiet = true
	Mood.stop()
	Mood.trip = 0.0
	if eye == null:
		eye = Camera3D.new()
		eye.near = 0.03
		eye.far = 90
		eye.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		main.view.add_child(eye)
	eye.cull_mask = l.cam.cull_mask
	var d: Place = main.open(q[1])
	_shown = d
	l.set_physics_process(false)
	l.frozen = true
	main.body.visible = false
	match q[0]:
		"print": d.menu_view()
		"dusk":
			Mood.night = 0.0
			d.dusk = 1.0
			d.neighbour(9.5, 1.0)
		"march":
			Mood.night = 0.75
			Mood.trip = 0.30
			d.dusk = 0.0
			d.tide = 0.25
			d.march.visible = true
			d.march.position = Vector3(0, 0, -16.4)
		"mum":
			Mood.night = 0.5
			d.dusk = 0.15
			d.come_home()
		"room":
			Mood.night = 0.0
			d.letter_shown = false
			d.person("long", Vector3(-1.66, 0, 2.42), -PI / 2, "cook")
		"corridor":
			Mood.night = 0.85
			d.letter_shown = false
		"school": Mood.night = 0.0
		"class":
			d.chart = 1.0
			d.heading(4)
			d.people.van.pose = "point"
		"station": pass
		"bus":
			d.scenery("scene_forest")
			d.gloom(0.75)
			d.pace = 9.0
			Mood.night = 0.55
			for p: Person in d.people.values():
				if p.kind == "driver": continue
				p.pose = "sit"
				p.stare = true
				p.watch = eye
	if q.size() > 2:
		_aim(0.0)
		eye.fov = q[8]
		eye.make_current()
	Snd.quiet = true
## The eye goes slowly from here to there. The player node goes along, because the places light themselves round him.
func _aim(k: float) -> void:
	var q: Array = SLIDES[slide]
	if q.size() < 3: return
	k = smoothstep(-0.25, 1.25, k)
	var v: Vector3 = q[2].lerp(q[3], k)
	eye.position = v
	eye.rotation_degrees = Vector3(lerpf(q[6], q[7], k), lerpf(q[4], q[5], k), 0)
	var l: Player = main.player
	l.global_position = v - Vector3.UP * Player.EYE
	l.rotation.y = eye.rotation.y
	l.cam.rotation.x = eye.rotation.x
	l.reset_physics_interpolation()
func _turn_slide() -> void:
	if _dim: _dim.kill()
	_dim = create_tween()
	_dim.tween_property(_dark, "color:a", 1.0, DARK)
	_dim.tween_callback(func(): hang((slide + 1) % SLIDES.size()))
	_dim.tween_interval(0.12)                                   # two or three pictures for the shaders and shadows
	_dim.tween_property(_dark, "color:a", 0.0, DARK)
## A scene begins: the show is over at once, and nothing of it stays.
func still() -> void:
	if _dim: _dim.kill()
	_dark.color.a = 0.0
	slide = -1
	Snd.quiet = false
	Mood.stop()
	Mood.trip = 0.0
	if eye:
		main.player.cam.make_current()
		eye.queue_free()
		eye = null
	main.player.set_physics_process(true)
	main.player.frozen = false
	main.body.visible = true

func home() -> void:
	still()
	main.playing = false
	main.hud.visible = false
	Snd.level = 0.0
	hang(0)
	Snd.quiet = false
	main.mouse(false)
	Snd.beds({"lane_night": 0.6}, 2.0)
	Snd.room(0.1, 0.6)
	Snd.music("menu", 2.0)
	main.hud.fade(0, 0)
	Snd.quiet = true
	show_page("lang" if Save.settings.lang == "" else "home")

func paused() -> void: show_page("pause")

func back() -> void:
	match page:
		"pause": main.pause(false)
		"settings", "scenes", "credits": show_page(_from)
		"scenes1": show_page("scenes")
		"scenes2": show_page("scenes1")
		"scenes3": show_page("scenes2")
		_: pass

func _go(p: String) -> void:
	_from = page
	show_page(p)

func _start(scene: String) -> void:
	if scene == "dream": Save.fresh()
	still()
	Snd.music("", 1.2)
	main.play(scene)

## A setting with an arrow at each side of its value; held down, an arrow goes on. Everything a finger, a mouse or the arrow keys need.
const ARROW := 58.0
func _setting(k: String) -> void:
	var b := _button(Lang.ui("language" if k == "lang" else k), _step.bind(k, 1.0))
	b.set_meta("key", k)
	b.gui_input.connect(func(e: InputEvent):
		for d in [["ui_left", -1.0], ["ui_right", 1.0]]:
			if e.is_action_pressed(d[0], true):
				b.accept_event()
				_step(k, d[1])
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT: _step(k, -1.0))
	var v := Label.new()
	v.add_theme_font_override("font", Hud.font("BeVietnamPro-SemiBold"))
	v.add_theme_font_size_override("font_size", 25)
	v.add_theme_color_override("font_color", Color("ffcf72"))
	v.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.85))
	v.add_theme_constant_override("outline_size", 7)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	v.mouse_filter = MOUSE_FILTER_IGNORE
	b.add_child(v)
	v.anchor_left = 0.52
	v.anchor_right = 1.0
	v.anchor_bottom = 1.0
	v.offset_left = ARROW
	v.offset_right = -ARROW
	b.set_meta("value", v)
	for by: float in [-1.0, 1.0]:
		var a := Button.new()
		a.focus_mode = FOCUS_NONE
		a.name = "less" if by < 0.0 else "more"
		for s in ["normal", "hover", "pressed"]:
			var box := StyleBoxFlat.new()
			box.bg_color = {"normal": Color(1.0, 0.89, 0.65, 0.14), "hover": Color(0.45, 0.10, 0.06, 0.75), "pressed": Color(0.77, 0.27, 0.18, 0.95)}[s]
			box.set_corner_radius_all(8)
			a.add_theme_stylebox_override(s, box)
		b.add_child(a)
		a.anchor_left = 0.52 if by < 0.0 else 1.0
		a.anchor_right = a.anchor_left
		a.anchor_bottom = 1.0
		a.offset_left = 0.0 if by < 0.0 else -ARROW
		a.offset_right = ARROW if by < 0.0 else 0.0
		a.offset_top = 3
		a.offset_bottom = -3
		a.draw.connect(func():
			var m := a.size * 0.5
			var t := minf(a.size.y * 0.24, 13.0)
			a.draw_colored_polygon(PackedVector2Array([m + Vector2(by * t, 0), m + Vector2(-by * t * 0.7, -t), m + Vector2(-by * t * 0.7, t)]), Color("ffe3a6")))
		a.button_down.connect(func():
			b.grab_focus()
			Snd.sfx("ui_ok")
			_step(k, by)
			if not is_instance_valid(a) or k == "lang": return
			_hold = [a, k, by, 0.45])
		a.button_up.connect(func(): _hold = [])
	_show_value(b)
var _hold: Array = []                  ## the arrow kept down: button, setting, way, seconds until the next step
func _show_value(b: Button) -> void: (b.get_meta("value") as Label).text = _value(b.get_meta("key"))
func _step(k: String, by: float) -> void:
	var s: Dictionary = Save.settings
	match k:
		"lang": s.lang = "en" if Lang.code == "vi" else "vi"
		"invert", "full", "shake", "calm", "arrows", "fps": s[k] = not s[k]
		"gfx": s.gfx = fposmod(s.gfx + by, 4.0)
		"mouse": s.mouse = clampf(snappedf(s.mouse + by * 0.1, 0.1), 0.3, 3.0)
		"text": s.text = clampf(snappedf(s.text + by * 0.1, 0.1), 0.8, 1.5)
		_: s[k] = clampf(snappedf(s[k] + by * 0.1, 0.1), 0.0, 1.0)
	Save.apply()
	Save.write()
	main.hud.sizes()
	if page != "settings": return
	for b in list.get_children():
		if b.has_meta("key"): _show_value(b)

func _value(k: String) -> String:
	var v: Variant = Save.settings[k]
	if k == "lang": return Lang.ui("language_pick")
	if k == "arrows": return Lang.ui("arrows_on" if v else "arrows_off")
	if k == "gfx": return Lang.ui("gfx%d" % int(v))
	if v is bool: return Lang.ui("on" if v else "off")
	return "%d%%" % roundi(v * 100)

func show_page(p: String) -> void:
	page = p
	_hold = []
	list.columns = 2 if Save.touch and p in PAGES else 1
	list.anchor_right = (0.96 if Save.touch else 0.86) if p == "settings" else (0.97 if list.columns == 2 else 0.60)
	list.add_theme_constant_override("v_separation", (0 if Save.touch else 2) if p == "settings" else 6)
	visible = true
	list.remove_meta("ready")
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	var over: bool = main.playing
	veil.color = Color(0.03, 0.02, 0.015, 0.78 if over else (0.62 if p in ["credits", "settings"] + PAGES else 0.12))
	roll.visible = p == "credits"
	foot.text = "© Muck Studio - 2027" if p in ["home", "lang"] else ("" if Save.touch else "Esc: " + Lang.ui("back"))
	head.text = {"home": Lang.lines.CREDIT_07.vi, "lang": Lang.lines.CREDIT_07.vi, "pause": Lang.ui("paused")}.get(p, Lang.ui(p) if Lang.UI.has(p) else "")
	sub.text = Lang.lines.CREDIT_07.en if p in ["home", "lang"] else ""
	match p:
		"lang":
			for c in ["vi", "en"]: _button("Tiếng Việt" if c == "vi" else "English", func():
				Save.settings.lang = c
				Save.apply()
				Save.write()
				show_page("home"))
		"home":
			if Save.story.scene != "": _button(Lang.ui("continue") + "   " + Lang.ui("s_" + Save.story.scene).get_slice(". ", 1), _start.bind(Save.story.scene))
			_button(Lang.ui("new"), _start.bind("dream"))
			_button(Lang.ui("scenes"), _go.bind("scenes"))
			_button(Lang.ui("settings"), _go.bind("settings"))
			_button(Lang.ui("credits"), _go.bind("credits"))
			if not OS.has_feature("web"): _button(Lang.ui("quit"), get_tree().quit)
		"scenes":
			for s in SCENES: _button(Lang.ui("s_" + s), _start.bind(s))
			_button(Lang.ui("scenes1") + "   ›", show_page.bind("scenes1"))
			_button(Lang.ui("back"), back)
		"scenes1":
			for s in Journey.WAY + Chapter1.CH1: if s != "c1_end": _button(Lang.ui("s_" + s), _start.bind(s))
			_button(Lang.ui("scenes2") + "   ›", show_page.bind("scenes2"))
			_button(Lang.ui("back"), back)
		"scenes2":
			for s in Chapter2.CH2: _button(Lang.ui("s_" + s), _start.bind(s))
			_button(Lang.ui("scenes3") + "   ›", show_page.bind("scenes3"))
			_button(Lang.ui("back"), back)
		"scenes3":
			for s in Chapter3.CH3: _button(Lang.ui("s_" + s), _start.bind(s))
			_button(Lang.ui("back"), back)
		"settings":
			for k: String in _keys(): _setting(k)
			if Save.touch: _button(Lang.ui("more") + "   ›", func():
				_second = not _second
				show_page("settings"))
			_button(Lang.ui("back"), back)
		"credits":
			roll.text = _credits()
			roll.scroll_to_line(0)
			_button(Lang.ui("back"), back)
		"pause":
			_button(Lang.ui("resume"), main.pause.bind(false))
			_button(Lang.ui("settings"), _go.bind("settings"))
			_button(Lang.ui("leave"), func():
				get_tree().paused = false
				get_tree().reload_current_scene())
			if not OS.has_feature("web"): _button(Lang.ui("quit"), get_tree().quit)
	list.anchor_top = 0.86 if p == "credits" else (0.17 if p in ["settings"] + PAGES else 0.27)
	if list.get_child_count() > 0: list.get_child(0).grab_focus()
	list.set_meta("ready", true)

## What can be set here. A telephone has room for half of it at a time.
var _second := false
func _keys() -> Array:
	if Save.touch: return ["mouse", "invert", "shake", "calm", "text", "fps"] if _second else ["lang", "gfx", "master", "music", "world", "voice"]
	var k := ["lang", "master", "music", "world", "voice", "arrows", "mouse", "invert", "text", "shake", "calm", "full", "fps"]
	if OS.has_feature("web"): k.insert(1, "gfx")
	return k

func _credits() -> String:
	var s := ""
	for i in [2, 6]: s += "[b]%s[/b]\n" % Lang.line("CREDIT_0%d" % i)
	s += "\n%s\n\n[b]%s[/b]\n%s" % [Lang.ui("tail"), Lang.ui("about"), FileAccess.get_file_as_string("res://data/credits.txt")]
	return s

func _process(dt: float) -> void:
	if not _hold.is_empty():
		if not is_instance_valid(_hold[0]) or not _hold[0].is_pressed(): _hold = []
		else:
			_hold[3] -= dt
			if _hold[3] <= 0.0:
				_hold[3] = 0.11
				if not Save.settings[_hold[1]] is bool and _hold[1] != "gfx": _step(_hold[1], _hold[2])
	if slide >= 0 and visible and not main.playing:
		slides_t += dt
		_aim(clampf(slides_t / (EVERY + DARK), 0.0, 1.0))
		if slides_t >= EVERY and slides_t - dt < EVERY and not Save.touch: _turn_slide()      # a telephone keeps the print: every new place costs it a second
	if not visible or page != "credits": return
	var v := roll.get_v_scroll_bar()
	var d := Input.get_axis("ui_up", "ui_down")
	v.value += (d * 420.0 if d != 0.0 else 22.0) * dt

func _unhandled_input(e: InputEvent) -> void:
	if visible and not main.playing and e.is_action_pressed("ui_cancel"):
		back()
		get_viewport().set_input_as_handled()
