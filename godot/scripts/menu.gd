class_name Menu extends Control
## Title screen and every page of it: language, chapters, acts, settings, credits, pause.
## Everything is printed on giấy điệp. A chapter is a woodblock print: only its black lines, until it is chosen; then the colours are printed in.
## An oil lamp (lamp.gdshader) goes to whatever is chosen. The pictures: art/menu_prints.py.
const SCENES := ["dream", "wake", "school", "class", "letter", "night", "pack", "station", "bus", "film"]
const INK := Color("2a1b13")
const RED := Color("9c2418")
const PALE := Color("f8f0dc")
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
var paper := NinePatchRect.new()
var print_ := TextureRect.new()          ## the picture beside the acts and the settings
var seal := TextureRect.new()
var lamp := ColorRect.new()
var _lamp := Vector2(0.25, 0.4)
var _dim: Tween
var _shown: Place

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_dark)
	_dark.set_anchors_preset(PRESET_FULL_RECT)
	_dark.mouse_filter = MOUSE_FILTER_IGNORE
	_dark.color = Color(0.012, 0.010, 0.010, 0.0)
	add_child(veil)
	veil.set_anchors_preset(PRESET_FULL_RECT)
	veil.mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR
	paper.texture = load("res://art/ui/giay.png")
	for m in 4: paper.set_patch_margin(m, 64)
	paper.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE_FIT
	paper.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE_FIT
	seal.texture = load("res://art/ui/trien.png")
	for t: TextureRect in [print_, seal]:
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	for c: Control in [paper, print_, seal]:
		c.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(c)
	for l: Label in [head, sub, foot]:
		_type(l, 30, 850 if l == head else 500, INK)
		l.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(l)
	head.add_theme_constant_override("line_spacing", -8)
	for l: Label in [sub, foot]: _plain(l, 21 if l == sub else 17, INK)
	_fit_window()
	add_child(list)
	add_child(roll)
	roll.bbcode_enabled = true
	roll.focus_mode = FOCUS_NONE
	for f in ["normal", "bold"]: roll.add_theme_font_override(f + "_font", Hud.font("BeVietnamPro-Medium" if f == "normal" else "BeVietnamPro-SemiBold"))
	for f in ["normal", "bold"]: roll.add_theme_font_size_override(f + "_font_size", 19)
	roll.add_theme_color_override("default_color", INK)
	add_child(lamp)
	lamp.set_anchors_preset(PRESET_FULL_RECT)
	lamp.mouse_filter = MOUSE_FILTER_IGNORE
	lamp.material = ShaderMaterial.new()
	lamp.material.shader = load("res://shaders/lamp.gdshader")
	visible = false
	resized.connect(func(): if visible: _lay())
	Lang.changed.connect(func(): if visible: show_page(page))

## Phudu, the letters of hand-painted Vietnamese signs, in any weight.
static var _faces := {}
static func face(w: int) -> Font:
	if not _faces.has(w):
		var v := FontVariation.new()
		v.base_font = Hud.font("Phudu")
		v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w}
		_faces[w] = v
	return _faces[w]
func _type(c: Control, px: int, w: int, col: Color) -> void:
	c.add_theme_font_override("font", face(w))
	c.add_theme_font_size_override("font_size", px)
	c.add_theme_color_override("font_color", col)
func _plain(c: Control, px: int, col: Color) -> void:
	c.add_theme_font_override("font", Hud.font("BeVietnamPro-Medium"))
	c.add_theme_font_size_override("font_size", px)
	c.add_theme_color_override("font_color", col)

func _button(text: String, act: Callable, px := 32) -> Button:
	var b := Button.new()
	b.text = text
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_type(b, px, 620, INK)
	for s in ["font_hover_color", "font_focus_color", "font_hover_pressed_color", "font_pressed_color"]: b.add_theme_color_override(s, PALE)
	var pad := (12 if px > 30 else 10) if Save.touch else (7 if px > 30 else 5)       # a finger is thicker than an arrow
	for s in ["normal", "hover", "pressed", "disabled", "focus"]:
		var e: StyleBox = StyleBoxEmpty.new()
		if s == "focus":                                  # one stroke of a wide red brush
			e = StyleBoxTexture.new()
			e.texture = load("res://art/ui/net_co.png")
			e.texture_margin_left = 60
			e.texture_margin_right = 110
			e.expand_margin_left = 10
			e.expand_margin_right = 14
		e.content_margin_left = 18
		e.content_margin_right = 18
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
## Words on a button that change their colour with it.
func _tag(b: Button, text: String, l: Label, col: Color) -> Label:
	l.text = text
	l.mouse_filter = MOUSE_FILTER_IGNORE
	b.add_child(l)
	b.focus_entered.connect(func(): l.add_theme_color_override("font_color", PALE))
	b.focus_exited.connect(func(): l.add_theme_color_override("font_color", col))
	return l

# ---------- the book: chapters and their acts ----------
## Page, print, scenes. A scene is an act (Hồi) of its chapter.
static func book() -> Array:
	return [["scenes0", 0, SCENES], ["scenes1", 1, (Journey.WAY + Chapter1.CH1).filter(func(s): return s != "c1_end")], ["scenes2", 2, Chapter2.CH2], ["scenes3", 3, Chapter3.CH3]]
static func chapter_of(scene: String) -> int:
	var all := book()
	for i in all.size(): if scene in all[i][2]: return i
	return 1 if scene == "c1_end" else -1
const ROMAN := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"]
static func act_of(scene: String) -> String:
	var i := chapter_of(scene)
	if i < 0 or not scene in book()[i][2]: return Lang.ui("s_" + scene)
	return "%s, %s %s: %s" % [Lang.ui(book()[i][0]).get_slice(":", 0), Lang.ui("act"), ROMAN[book()[i][2].find(scene)], Lang.ui("s_" + scene)]

func _art(n: int, kind: String) -> Texture2D: return load("res://art/ui/tranh%d_%s.png" % [n, kind])
func _card(i: int, w: float) -> void:
	var q: Array = book()[i]
	var name_ := Lang.ui(q[0])
	var b := _button(name_.get_slice(": ", 0), _go_in.bind(q[0]), 34)
	b.size_flags_horizontal = SIZE_FILL
	b.size_flags_vertical = SIZE_SHRINK_BEGIN
	b.custom_minimum_size = Vector2(w, w * 1.5 + 132)
	for s in ["normal", "hover", "pressed", "focus"]:
		var e := StyleBoxEmpty.new()
		e.content_margin_left = 4
		e.content_margin_top = w * 1.5 + 8
		e.content_margin_bottom = 84
		b.add_theme_stylebox_override(s, e)
	for s in ["font_hover_color", "font_focus_color", "font_hover_pressed_color", "font_pressed_color"]: b.add_theme_color_override(s, RED)
	var col: TextureRect
	for k in ["k", "c"]:
		var t := TextureRect.new()
		t.texture = _art(q[1], k)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.mouse_filter = MOUSE_FILTER_IGNORE
		t.size = Vector2(w, w * 1.5)
		b.add_child(t)
		col = t
	col.modulate.a = 0.0
	b.focus_entered.connect(_ink_in.bind(col, 1.0))
	b.focus_exited.connect(_ink_in.bind(col, 0.0))
	var l := Label.new()
	_type(l, 23, 480, INK)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_constant_override("line_spacing", -3)
	l.text = name_.get_slice(": ", 1) if ": " in name_ else Lang.ui("scenes0_b")
	l.mouse_filter = MOUSE_FILTER_IGNORE
	b.add_child(l)
	l.position = Vector2(4, w * 1.5 + 54)
	l.size = Vector2(w - 4, 60)
	if chapter_of(Save.story.scene) == i: _stamp(b, 58.0, Vector2(w - 66, w * 1.5 - 68))
## The colours are laid on the lines, one paper pressed on the block: they slide into place.
func _ink_in(t: TextureRect, to: float) -> void:
	var w := create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	if to > 0.0 and not Save.settings.calm:
		t.position = Vector2(-9, 7)
		w.tween_property(t, "position", Vector2.ZERO, 0.5)
	w.tween_property(t, "modulate:a", to, 0.45 if to > 0.0 else 0.25)
## The red seal: he has come as far as this.
func _stamp(on: Control, px: float, at: Vector2) -> void:
	var t := TextureRect.new()
	t.texture = seal.texture
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = MOUSE_FILTER_IGNORE
	on.add_child(t)
	t.size = Vector2(px, px)
	t.position = at
	t.pivot_offset = t.size / 2
	t.rotation = -0.12
func _acts(i: int) -> void:
	var q: Array = book()[i]
	for k in q[2].size():
		var s: String = q[2][k]
		var b := _button(Lang.ui("s_" + s), _start.bind(s), 28)
		for box in ["normal", "hover", "pressed", "focus"]: b.get_theme_stylebox(box).content_margin_left = 142
		var l := Label.new()
		_type(l, 28, 800, RED)
		_tag(b, "%s %s" % [Lang.ui("act"), ROMAN[k]], l, RED)
		l.anchor_bottom = 1.0
		l.offset_left = 18
		l.offset_top = 0
		l.offset_bottom = 0
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if s == Save.story.scene:
			var h := b.get_combined_minimum_size().y
			_stamp(b, h - 4, Vector2.ZERO)
			var t: Control = b.get_child(-1)
			t.anchor_left = 1.0
			t.anchor_right = 1.0
			t.offset_left = -h - 6
			t.offset_right = -10
			t.offset_top = 2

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
	Snd.music("chu_de", 2.0)
	main.hud.fade(0, 0)
	Snd.quiet = true
	show_page("lang" if Save.settings.lang == "" else "home")

func paused() -> void: show_page("pause")

func back() -> void:
	if page in ["scenes0", "scenes1", "scenes2", "scenes3"]:
		var i := int(page[-1])
		show_page("scenes")
		list.get_child(i).grab_focus()
		return
	match page:
		"pause": main.pause(false)
		"settings", "scenes", "credits": show_page(_from)

func _go_in(p: String) -> void: show_page(p)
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
	var b := _button(Lang.ui("language" if k == "lang" else k), _step.bind(k, 1.0), 26)
	b.set_meta("key", k)
	b.get_theme_stylebox("focus").expand_margin_right = 44
	b.gui_input.connect(func(e: InputEvent):
		for d in [["ui_left", -1.0], ["ui_right", 1.0]]:
			if e.is_action_pressed(d[0], true):
				b.accept_event()
				_step(k, d[1])
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT: _step(k, -1.0))
	var v := Label.new()
	_type(v, 25, 700, RED)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tag(b, "", v, RED)
	if not Save.settings[k] is bool and not k in ["lang", "gfx"]: v.draw.connect(_notches.bind(v, k))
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
			var box := StyleBoxEmpty.new()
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
			a.draw_colored_polygon(PackedVector2Array([m + Vector2(by * t, 0), m + Vector2(-by * t * 0.7, -t), m + Vector2(-by * t * 0.7, t)]), PALE if b.has_focus() else INK))
		b.focus_entered.connect(a.queue_redraw)
		b.focus_exited.connect(a.queue_redraw)
		a.button_down.connect(func():
			b.grab_focus()
			Snd.sfx("ui_ok")
			_step(k, by)
			if not is_instance_valid(a) or k == "lang": return
			_hold = [a, k, by, 0.45])
		a.button_up.connect(func(): _hold = [])
	_show_value(b)
## A number is also ten cuts of a knife, as many filled as it is large.
func _notches(v: Label, k: String) -> void:
	var lim: Array = {"mouse": [0.3, 3.0], "text": [0.8, 1.5]}.get(k, [0.0, 1.0])
	var n := roundi(inverse_lerp(lim[0], lim[1], Save.settings[k]) * 10.0)
	var col := v.get_theme_color("font_color")
	var w := minf(13.0, (v.size.x - 84.0) / 10.0)
	for i in 10:
		var x := 2.0 + i * w
		v.draw_line(Vector2(x + 3, v.size.y * 0.30), Vector2(x, v.size.y * 0.72), col if i < n else Color(col, 0.28), 5.0 if i < n else 2.5, true)
var _hold: Array = []                  ## the arrow kept down: button, setting, way, seconds until the next step
func _show_value(b: Button) -> void:
	var v: Label = b.get_meta("value")
	var k: String = b.get_meta("key")
	v.text = _value(k)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if v.draw.get_connections().size() > 0 else HORIZONTAL_ALIGNMENT_CENTER
	v.queue_redraw()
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

const STRIP := ["home", "lang", "pause"]                ## pages on the hanging strip; the others lie on a whole sheet
func show_page(p: String) -> void:
	page = p
	_hold = []
	visible = true
	list.remove_meta("ready")
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	var acts := p.begins_with("scenes") and p != "scenes"
	list.columns = 4 if p == "scenes" else (2 if Save.touch and acts else 1)
	veil.color = Color(0.03, 0.02, 0.015, (0.62 if p in STRIP else 0.78) if main.playing else (0.0 if p in STRIP else 0.55))
	roll.visible = p == "credits"
	print_.visible = acts or p == "settings"
	if acts: print_.texture = _art(int(p[-1]), "c")
	elif p == "settings": print_.texture = _art(maxi(0, chapter_of(Save.story.scene)), "k")
	foot.text = "© Muck Studio - 2027" if p in ["home", "lang"] else ("" if Save.touch else "Esc: " + Lang.ui("back"))
	var title: String = "%s %s\n%s %s" % Array(Lang.lines.CREDIT_07.vi.split(" "))
	head.text = {"home": title, "lang": title, "pause": Lang.ui("paused")}.get(p, Lang.ui(p) if Lang.UI.has(p) else "")
	sub.text = Lang.lines.CREDIT_07.en if p in ["home", "lang"] else (act_of(Save.story.scene) if p == "pause" and main.story.scene != "" else "")
	_lay()
	match p:
		"lang":
			for c in ["vi", "en"]: _button("Tiếng Việt" if c == "vi" else "English", func():
				Save.settings.lang = c
				Save.apply()
				Save.write()
				show_page("home"))
		"home":
			if Save.story.scene != "": _resume()
			_button(Lang.ui("new"), _start.bind("dream"))
			_button(Lang.ui("scenes"), _go.bind("scenes"))
			_button(Lang.ui("settings"), _go.bind("settings"))
			_button(Lang.ui("credits"), _go.bind("credits"))
			if not OS.has_feature("web"): _button(Lang.ui("quit"), get_tree().quit)
		"scenes":
			var w := _card_width()
			for i in book().size(): _card(i, w)
			var b := _button(Lang.ui("back"), back)
			for k in ["normal", "hover", "pressed", "focus"]: b.get_theme_stylebox(k).content_margin_left = 4
			b.get_theme_stylebox("focus").expand_margin_left = 24
		"scenes0", "scenes1", "scenes2", "scenes3":
			_acts(int(p[-1]))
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
	var first := 0
	if p == "scenes": first = maxi(0, chapter_of(Save.story.scene))
	elif acts: first = maxi(0, book()[int(p[-1])][2].find(Save.story.scene))
	if list.get_child_count() > 0: list.get_child(first).grab_focus()
	list.set_meta("ready", true)
func _resume() -> void:
	var b := _button(Lang.ui("continue"), _start.bind(Save.story.scene), 38)
	for s in ["normal", "hover", "pressed", "focus"]: b.get_theme_stylebox(s).content_margin_bottom += 26
	b.get_theme_stylebox("focus").expand_margin_top = 5
	b.get_theme_stylebox("focus").expand_margin_bottom = 9
	var l := Label.new()
	_plain(l, 17, INK)
	_tag(b, act_of(Save.story.scene), l, INK)
	l.anchor_top = 1.0
	l.anchor_bottom = 1.0
	l.anchor_right = 1.0
	l.offset_left = 20
	l.offset_right = -18
	l.offset_top = -38
	l.offset_bottom = -10
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
func _card_width() -> float: return minf((size.x - 2.0 * _rim() - 3.0 * 26.0) / 4.0, (size.y - (370.0 if size.y < 800.0 else 330.0)) / 1.5)
func _rim() -> float: return maxf(74.0, size.x * 0.065)

## Where everything lies, in points: the sheet is as large as the window, whatever its shape.
func _put(c: Control, x: float, y: float, w: float, h: float) -> void:
	c.set_anchors_preset(PRESET_TOP_LEFT)
	c.position = Vector2(x, y)
	c.size = Vector2(w, h)
func _lay() -> void:
	var z := size
	var small := z.y < 800.0                                # a telephone
	var strip := page in STRIP
	seal.visible = page in ["home", "lang"]
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	list.add_theme_constant_override("v_separation", 2 if page == "settings" else (4 if not small else 2))
	if strip:
		var x := 40.0
		_put(paper, x, -30, 500, z.y + 60)
		_put(head, x + 44, 34 if small else 62, 420, 176)
		head.add_theme_font_size_override("font_size", 74)
		_put(sub, x + 48, (34 if small else 62) + (172 if page != "pause" else 94), 404, 30)
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_put(list, x + 30, (34 if small else 62) + (226 if page != "pause" else 180), 440, 10)
		_put(foot, x + 48, z.y - (44 if small else 62), 300, 24)
		_put(seal, x + 360, z.y - (112 if small else 150), 92, 92)
		return
	var r := _rim()
	_put(paper, r * 0.42, 14 if small else 26, z.x - r * 0.84, z.y - (28 if small else 52))
	var top := 44.0 if small else 72.0
	var px := 58
	while px > 34 and face(850).get_string_size(head.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > z.x - 2.0 * r: px -= 2
	head.add_theme_font_size_override("font_size", px)
	_put(head, r, top, z.x - 2.0 * r, 70)
	_put(sub, r, top + 70, z.x - 2.0 * r, 30)
	_put(foot, z.x - r - 200, z.y - (58 if small else 84), 200, 24)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var y := top + (78.0 if small else 100.0)
	var ph := z.y - y - (56.0 if small else 190.0)
	match page:
		"scenes":
			var w := _card_width()
			list.add_theme_constant_override("h_separation", int((z.x - 2.0 * r - 4.0 * w) / 3.0))
			_put(list, r, y + maxf(0.0, (z.y - y - w * 1.5 - 330.0) * 0.45), z.x - 2.0 * r, 10)
		"settings":
			var pw := minf(ph / 1.5, z.x * 0.25)
			_put(print_, z.x - r - pw, y + 6, pw, pw * 1.5)
			_put(list, r - 14, y - 12, z.x - 2.0 * r - pw - 40, 10)
		"credits":
			_put(roll, r, y, z.x - 2.0 * r, z.y - y - (136.0 if small else 180.0))
			_put(list, r - 14, z.y - (116.0 if small else 150.0), 360, 10)
		_:
			var pw := minf(ph / 1.5, z.x * 0.32)
			_put(print_, r, y + 6, pw, pw * 1.5)
			list.add_theme_constant_override("h_separation", 24)
			_put(list, r + pw + 44, y, z.x - 2.0 * r - pw - 44, 10)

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
	if visible:
		var on := get_viewport().gui_get_focus_owner()
		if on and is_ancestor_of(on):
			var at := on.global_position + Vector2(minf(on.size.x * 0.4, 240.0), on.size.y * (0.35 if page == "scenes" else 0.5))
			_lamp = _lamp.lerp(at / get_viewport_rect().size, 1.0 - exp(-dt * 5.0))
		var t := Time.get_ticks_msec() * 0.001
		lamp.material.set_shader_parameter("lamp", _lamp)
		lamp.material.set_shader_parameter("aspect", get_viewport_rect().size.aspect())
		lamp.material.set_shader_parameter("flame", 1.0 if Save.settings.calm else 1.0 + 0.025 * sin(t * 7.1) + 0.02 * sin(t * 13.7 + sin(t * 3.0)))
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
