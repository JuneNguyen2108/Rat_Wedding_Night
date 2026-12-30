class_name Hud extends Control
## Captions, choices, the notebook page with the tasks, prompts, fades and titles. Always sharp, never through the tape effect.
signal picked(n: int)
const CREAM := Color("f2e6c8")
var who := Label.new()
var caption := Label.new()
var note := Label.new()                 ## sound captions, smaller, in brackets
var prompt := Label.new()
var card := Label.new()
var big := Label.new()
var small := Label.new()
var dot := ColorRect.new()
var shade := ColorRect.new()
var page := PanelContainer.new()
var list := VBoxContainer.new()
var box := VBoxContainer.new()
var sparks := Control.new()
var bar := ProgressBar.new()
var skip := Label.new()
var band := Panel.new()                  ## soft dark strip behind the words
var tip := Label.new()
var logo := TextureRect.new()
var choosing := false
var _tip_t := 0.0
var _pick := 0
var _tasks := {}
var _order: Array = []
var _page_t := 0.0
var _note_t := 0.0
var _head := Label.new()

static func font(n: String) -> Font: return load("res://fonts/%s.ttf" % n)

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	shade.color = Color.BLACK
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	add_child(sparks)
	sparks.set_anchors_preset(PRESET_FULL_RECT)
	sparks.mouse_filter = MOUSE_FILTER_IGNORE
	var soft := StyleBoxFlat.new()
	soft.bg_color = Color(0.03, 0.025, 0.02, 0.5)
	soft.shadow_color = Color(0.03, 0.025, 0.02, 0.28)
	soft.shadow_size = 10
	soft.set_corner_radius_all(3)
	band.add_theme_stylebox_override("panel", soft)
	band.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(band)
	_label(caption, 29, Vector2(0.09, 0.78), Vector2(0.91, 0.955))
	_label(who, 20, Vector2(0.09, 0.70), Vector2(0.91, 0.76), "BeVietnamPro-SemiBold")
	who.add_theme_color_override("font_color", Color("e0ac5a"))
	_label(note, 21, Vector2(0.12, 0.665), Vector2(0.88, 0.70))
	note.add_theme_color_override("font_color", Color("b9c0a6"))
	_label(prompt, 22, Vector2(0.15, 0.545), Vector2(0.85, 0.60))
	_label(card, 33, Vector2(0.06, 0.82), Vector2(0.94, 0.94))
	card.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_label(big, 74, Vector2(0.03, 0.34), Vector2(0.97, 0.56), "CormorantGaramond")
	_label(small, 30, Vector2(0.05, 0.57), Vector2(0.95, 0.68), "CormorantGaramond")
	small.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_label(skip, 17, Vector2(0.6, 0.955), Vector2(0.97, 0.99))
	skip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	skip.modulate.a = 0.6
	_label(tip, 22, Vector2(0.2, 0.03), Vector2(0.97, 0.12))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tip.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	logo.texture = load("res://art/muck_logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	logo.mouse_filter = MOUSE_FILTER_IGNORE
	logo.modulate.a = 0
	add_child(logo)
	logo.anchor_left = 0.05
	logo.anchor_right = 0.27
	logo.anchor_top = 0.60
	logo.anchor_bottom = 0.85
	dot.color = Color(1, 0.95, 0.8, 0.7)
	dot.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(dot)
	dot.set_anchors_and_offsets_preset(PRESET_CENTER)
	dot.size = Vector2(4, 4)
	bar.show_percentage = false
	bar.max_value = 1.0
	add_child(bar)
	bar.anchor_left = 0.42
	bar.anchor_right = 0.58
	bar.anchor_top = 0.615
	bar.anchor_bottom = 0.625
	bar.visible = false
	_page()
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	box.anchor_left = 0.2
	box.anchor_right = 0.8
	box.anchor_top = 0.72
	box.anchor_bottom = 0.95
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	Lang.changed.connect(_draw_tasks)

func _label(l: Label, px: int, a: Vector2, b: Vector2, f := "BeVietnamPro-Medium") -> void:
	l.add_theme_font_override("font", font(f))
	l.set_meta("px", px)
	l.add_theme_font_size_override("font_size", int(px * Save.settings.text))
	l.add_theme_color_override("font_color", CREAM)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03, 0.92))
	l.add_theme_constant_override("outline_size", 9)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(l)
	l.anchor_left = a.x
	l.anchor_top = a.y
	l.anchor_right = b.x
	l.anchor_bottom = b.y

## Speaker, line and sound note sit on each other whatever the length and the letter size are.
func _stack() -> void:
	var foot := caption.position.y + caption.size.y
	var top := foot
	var wide := 0.0
	if caption.text != "":
		var f := caption.get_theme_font("font")
		var px := caption.get_theme_font_size("font_size")
		top -= caption.get_line_count() * caption.get_line_height()
		wide = minf(caption.size.x, f.get_multiline_string_size(caption.text, HORIZONTAL_ALIGNMENT_CENTER, caption.size.x, px).x)
		if who.text != "":
			top -= who.get_line_height()
			who.position.y = top + who.get_line_height() - who.size.y
			wide = maxf(wide, who.get_theme_font("font").get_string_size(who.text, HORIZONTAL_ALIGNMENT_LEFT, -1, who.get_theme_font_size("font_size")).x)
	if choosing and box.get_child_count() > 0:              # the answers get the same strip
		for c in box.get_children():
			wide = maxf(wide, minf(box.size.x, c.get_theme_font("font").get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x))
		var a: Control = box.get_child(0)
		var z: Control = box.get_child(-1)
		top = box.position.y + a.position.y
		foot = box.position.y + z.position.y + z.size.y
	band.visible = caption.text != "" or choosing
	band.size = Vector2(wide + 36, foot - top + 10)
	band.position = Vector2((size.x - band.size.x) * 0.5, top - 4)
	note.position.y = minf(top, size.y * 0.80) - 14 - note.size.y

func place_at(top: bool) -> void:                ## place names stand at the top, film credits at the bottom
	card.anchor_top = 0.045 if top else 0.82
	card.anchor_bottom = 0.18 if top else 0.94
	card.vertical_alignment = VERTICAL_ALIGNMENT_TOP if top else VERTICAL_ALIGNMENT_BOTTOM

func sizes() -> void: for l in [who, caption, note, prompt, card, tip]: l.add_theme_font_size_override("font_size", int(l.get_meta("px") * Save.settings.text))

func _page() -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color("e9dfc2")
	s.border_color = Color("b9443a")
	s.border_width_left = 3
	s.set_content_margin_all(16)
	s.content_margin_left = 22
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 7
	page.add_theme_stylebox_override("panel", s)
	page.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(page)
	page.position = Vector2(-460, 40)
	page.custom_minimum_size = Vector2(380, 0)
	page.rotation_degrees = -1.6
	page.add_child(list)
	list.add_theme_constant_override("separation", 4)
	list.mouse_filter = MOUSE_FILTER_IGNORE

func _draw_tasks() -> void:
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	var open := _order.filter(func(k): return not _tasks[k])
	for k in ["-"] + _order:
		var l := Label.new()
		l.add_theme_font_override("font", font("PlaywriteVN"))
		l.add_theme_font_size_override("font_size", 17 if k != "-" else 15)
		l.add_theme_color_override("font_color", Color("28306a") if k == "-" or not _tasks[k] else Color(0.16, 0.19, 0.42, 0.45))
		l.text = Lang.ui("todo") if k == "-" else ("x  " if _tasks[k] else "-  ") + Lang.line(k)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(330, 0)
		list.add_child(l)
	page.visible = not _order.is_empty()
	if open.is_empty() and not _order.is_empty(): _page_t = minf(_page_t, 2.5)
	page.reset_size()

func task(ids: Array) -> void:
	_tasks.clear()
	_order = ids.duplicate()
	for i in ids: _tasks[i] = false
	_page_t = 6.0
	_draw_tasks()
	if not ids.is_empty(): Snd.sfx("notebook")
func add_task(id: String) -> void:
	if not _tasks.has(id):
		_order.append(id)
		_tasks[id] = false
	_page_t = 5.0
	_draw_tasks()
	Snd.sfx("notebook")
func done(id: String) -> void:
	if not _tasks.has(id) or _tasks[id]: return
	_tasks[id] = true
	_page_t = 4.0
	_draw_tasks()
	Snd.sfx("pencil")
func open_tasks() -> Array: return _order.filter(func(k): return not _tasks[k])

func hear(id: String, seconds := 3.0) -> void:
	note.text = Lang.line(id)
	_note_t = seconds

## Nothing on the page: called between two scenes.
func reset() -> void:
	for t in [_fade, _card]: if t: t.kill()
	for l in [who, caption, note, prompt, card, big, small, skip, tip]: l.text = ""
	bar.visible = false
	logo.modulate.a = 0
	choosing = false
	for c in box.get_children(): c.queue_free()
	task([])
var _fade: Tween
var _card: Tween
func fade(a: float, seconds := 1.0, c := Color.BLACK) -> void:
	if _fade: _fade.kill()
	shade.color = Color(c, shade.color.a)
	if seconds <= 0.0: shade.color.a = a
	else:
		_fade = create_tween()
		_fade.tween_property(shade, "color:a", a, seconds)
		await get_tree().create_timer(seconds, false).timeout

func help(k: String, seconds := 7.0) -> void:
	tip.text = Lang.ui(k)
	_tip_t = seconds
## A hint that stays until the thing is done.
func need(k: String) -> void: help(k, INF)
func met() -> void:
	_tip_t = -1.0
	tip.text = ""

func place_card(id: String) -> void:
	place_at(true)
	card.text = Lang.ui(id)
	card.modulate.a = 0
	if _card: _card.kill()
	_card = create_tween()
	var t := _card
	t.tween_property(card, "modulate:a", 1.0, 0.8)
	t.tween_interval(3.6)
	t.tween_property(card, "modulate:a", 0.0, 1.2)

## A row of answers. 1 to 3, arrows and E, wheel and click.
func choose(texts: Array) -> int:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	_pick = 0
	for i in texts.size():
		var l := Label.new()
		l.add_theme_font_override("font", font("BeVietnamPro-Medium"))
		l.add_theme_font_size_override("font_size", int(25 * Save.settings.text))
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03, 0.92))
		l.add_theme_constant_override("outline_size", 9)
		l.text = "%d.  %s" % [i + 1, texts[i]]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)
	choosing = true
	_mark()
	var n: int = await picked
	return n

func _mark() -> void:
	for i in box.get_child_count(): box.get_child(i).add_theme_color_override("font_color", Color("ffd07a") if i == _pick else Color(0.85, 0.80, 0.68, 0.75))
func take(n: int) -> void:
	if not choosing or n >= box.get_child_count(): return
	choosing = false
	for c in box.get_children(): c.queue_free()
	Snd.sfx("ui_ok")
	picked.emit(n)
func move_pick(d: int) -> void:
	_pick = wrapi(_pick + d, 0, maxi(1, box.get_child_count()))
	_mark()
	Snd.sfx("ui_move")

func _process(dt: float) -> void:
	_page_t = maxf(0.0, _page_t - dt)
	var out := (_page_t > 0.0 or Input.is_action_pressed("notes")) and not _order.is_empty() and big.text == ""
	page.position.x = lerpf(page.position.x, 34.0 if out else -460.0, minf(1.0, dt * 7))
	page.position.y = lerpf(page.position.y, 150.0 if card.text != "" and card.modulate.a > 0.02 and card.anchor_top < 0.5 else 40.0, minf(1.0, dt * 5))
	_stack()
	_note_t -= dt
	if _note_t < 0.0: note.text = ""
	_tip_t -= dt
	if _tip_t < 0.0: tip.text = ""
