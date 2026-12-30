class_name Menu extends Control
## Title screen over the old print, and every page of it: language, scenes, settings, credits, pause.
const SCENES := ["dream", "wake", "school", "class", "letter", "night", "pack", "station", "bus", "film"]
var main
var page := ""
var list := VBoxContainer.new()
var head := Label.new()
var sub := Label.new()
var veil := ColorRect.new()
var foot := Label.new()
var roll := RichTextLabel.new()
var _from := "home"

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(veil)
	veil.set_anchors_preset(PRESET_FULL_RECT)
	veil.mouse_filter = MOUSE_FILTER_IGNORE
	for q in [[head, 66, Vector2(0.06, 0.06), "CormorantGaramond"], [sub, 27, Vector2(0.065, 0.165), "CormorantGaramond"], [foot, 16, Vector2(0.065, 0.945), "BeVietnamPro-Medium"]]:
		var l: Label = q[0]
		l.add_theme_font_override("font", Hud.font(q[3]))
		l.add_theme_font_size_override("font_size", q[1])
		l.add_theme_color_override("font_color", Color("f2e6c8") if l == head else Color("c9b48a"))
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.85))
		l.add_theme_constant_override("outline_size", 8)
		l.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(l)
		l.anchor_left = q[2].x
		l.anchor_top = q[2].y
		l.anchor_right = 0.96
	add_child(list)
	list.anchor_left = 0.055
	list.anchor_right = 0.60
	list.anchor_top = 0.27
	list.anchor_bottom = 0.92
	list.add_theme_constant_override("separation", 6)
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
		e.content_margin_top = 3
		e.content_margin_bottom = 3
		b.add_theme_stylebox_override(s, e)
	b.pressed.connect(func():
		Snd.sfx("ui_ok")
		act.call())
	b.mouse_entered.connect(func(): if not b.disabled and not b.has_focus(): b.grab_focus())
	b.focus_entered.connect(func(): if list.has_meta("ready"): Snd.sfx("ui_move"))
	list.add_child(b)
	return b

func home() -> void:
	main.playing = false
	main.hud.visible = false
	main.open("film").menu_view()
	main.mouse(false)
	Snd.beds({"lane_night": 0.6}, 2.0)
	Snd.room(0.1, 0.6)
	Snd.music("menu", 2.0)
	main.hud.fade(0, 0)
	show_page("lang" if Save.settings.lang == "" else "home")

func paused() -> void: show_page("pause")

func back() -> void:
	match page:
		"pause": main.pause(false)
		"settings", "scenes", "credits": show_page(_from)
		_: pass

func _go(p: String) -> void:
	_from = page
	show_page(p)

func _start(scene: String) -> void:
	if scene == "dream": Save.fresh()
	Snd.music("", 1.2)
	main.play(scene)

func _step(k: String, by: float) -> void:
	var s: Dictionary = Save.settings
	match k:
		"lang": s.lang = "en" if Lang.code == "vi" else "vi"
		"invert", "full", "shake", "calm": s[k] = not s[k]
		"mouse": s.mouse = clampf(snappedf(s.mouse + by * 0.1, 0.1), 0.3, 3.0)
		"text": s.text = clampf(snappedf(s.text + by * 0.1, 0.1), 0.8, 1.5)
		_: s[k] = clampf(snappedf(s[k] + by * 0.1, 0.1), 0.0, 1.0)
	Save.apply()
	Save.write()
	main.hud.sizes()
	var i := get_viewport().gui_get_focus_owner().get_index() if get_viewport().gui_get_focus_owner() else 0
	show_page("settings")
	if i < list.get_child_count(): list.get_child(i).grab_focus()

func _value(k: String) -> String:
	var v: Variant = Save.settings[k]
	if k == "lang": return Lang.ui("language_pick")
	if v is bool: return Lang.ui("on" if v else "off")
	return "%d%%" % roundi(v * 100)

func show_page(p: String) -> void:
	page = p
	visible = true
	list.remove_meta("ready")
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	var over: bool = main.playing
	veil.color = Color(0.03, 0.02, 0.015, 0.78 if over else (0.62 if p in ["credits", "settings", "scenes"] else 0.12))
	roll.visible = p == "credits"
	foot.text = "Muck Studio   2026" if p in ["home", "lang"] else "Esc: " + Lang.ui("back")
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
			_button(Lang.ui("quit"), get_tree().quit)
		"scenes":
			for s in SCENES: _button(Lang.ui("s_" + s), _start.bind(s))
			_button(Lang.ui("back"), back)
		"settings":
			for k in ["lang", "master", "music", "world", "voice", "mouse", "invert", "text", "shake", "calm", "full"]:
				var b := _button("%s:   %s" % [Lang.ui("language" if k == "lang" else k), _value(k)], _step.bind(k, 1.0))
				b.set_meta("key", k)
				b.gui_input.connect(func(e: InputEvent):
					for d in [["ui_left", -1.0], ["ui_right", 1.0]]:
						if e.is_action_pressed(d[0]):
							b.accept_event()
							_step.call_deferred(k, d[1])
					if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT: _step.call_deferred(k, -1.0))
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
			_button(Lang.ui("quit"), get_tree().quit)
	list.anchor_top = 0.86 if p == "credits" else (0.17 if p in ["settings", "scenes"] else 0.27)
	if list.get_child_count() > 0: list.get_child(0).grab_focus()
	list.set_meta("ready", true)

func _credits() -> String:
	var s := ""
	for i in [2, 3, 5, 6]: s += "[b]%s[/b]\n" % Lang.line("CREDIT_0%d" % i)
	s += "\n%s\n\n[b]%s[/b]\n%s" % [Lang.ui("tail"), Lang.ui("about"), FileAccess.get_file_as_string("res://data/credits.txt")]
	return s

func _process(dt: float) -> void:
	if not visible or page != "credits": return
	var v := roll.get_v_scroll_bar()
	var d := Input.get_axis("ui_up", "ui_down")
	v.value += (d * 420.0 if d != 0.0 else 22.0) * dt

func _unhandled_input(e: InputEvent) -> void:
	if visible and not main.playing and e.is_action_pressed("ui_cancel"):
		back()
		get_viewport().set_input_as_handled()
