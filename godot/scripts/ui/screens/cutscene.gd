extends Screen
## Cut-scene player (ART-4): Đông Hồ panels one after another with the line of text under them.
## E / Space / Enter / click = next panel · Esc = skip. Calls `on_done` at the end.

var id := ""
var on_done: Callable
var start := 0                                              ## first panel (screenshots)
var _panels: Array = []
var _i := 0
var _stage: Control
var _scene: _Painter
var _night: ColorRect
var _top: _Painter
var _line: Label
var _busy := false

class _Painter:
	extends Control
	var fn: Callable
	func _draw() -> void:
		if fn.is_valid():
			fn.call(self)

func build() -> void:
	_panels = Cutscenes.panels(id)
	var bg := ColorRect.new()
	bg.color = UITheme.INK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_stage = Control.new()
	_stage.size = Vector2(DongHo.W, DongHo.H)
	add_child(_stage)
	_scene = _Painter.new()
	_scene.size = _stage.size
	_stage.add_child(_scene)
	_night = ColorRect.new()                                  # indigo wash multiplied over paper and figures
	_night.size = _stage.size
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	_night.material = mat
	_stage.add_child(_night)
	_top = _Painter.new()
	_top.size = _stage.size
	_stage.add_child(_top)
	_line = Label.new()
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.add_theme_font_size_override("font_size", int(26 * float(Settings.get_value("access/subtitle_size"))))
	_line.add_theme_color_override("font_color", UITheme.PAPER)
	add_child(_line)
	var hint := Label.new()
	hint.text = "E · Space  ▸     Esc  ▸▸"
	hint.modulate.a = 0.45
	hint.add_theme_font_size_override("font_size", 16)
	hint.name = "Hint"
	add_child(hint)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_show(start)

func _fit() -> void:
	var vp := get_viewport_rect().size
	var k := minf(vp.x / DongHo.W, (vp.y - 130.0) / DongHo.H) * 0.96
	_stage.scale = Vector2(k, k)
	_stage.position = Vector2((vp.x - DongHo.W * k) / 2.0, 20.0)
	_line.position = Vector2(vp.x * 0.1, 30.0 + DongHo.H * k)
	_line.size = Vector2(vp.x * 0.8, 90)
	var hint := get_node_or_null("Hint") as Label
	if hint:
		hint.position = Vector2(vp.x - 230, vp.y - 34)

func _show(i: int) -> void:
	if i >= _panels.size():
		_finish()
		return
	_i = i
	var p: Dictionary = _panels[i]
	var draw_fn: Callable = p.draw
	_scene.fn = func(c):
		DongHo.paper(c)
		draw_fn.call(c)
	_top.fn = func(c):
		DongHo.frame(c)
		DongHo.inscription(c, p.title, p.get("right", false))
	var a: float = p.get("night", 0.0)
	_night.color = Color(1, 1, 1).lerp(Color8(40, 52, 84), a)
	_scene.queue_redraw()
	_top.queue_redraw()
	_line.text = tr("CS_%s_%d" % [id.to_upper(), i + 1])
	_stage.modulate.a = 0.0
	_line.modulate.a = 0.0
	_busy = true
	var tw := create_tween().set_parallel()
	tw.tween_property(_stage, "modulate:a", 1.0, 0.6)
	tw.tween_property(_line, "modulate:a", 1.0, 0.9)
	tw.chain().tween_callback(func(): _busy = false)

func _finish() -> void:
	if on_done.is_valid():
		on_done.call()

func _unhandled_input(e: InputEvent) -> void:
	var next: bool = (e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_E, KEY_SPACE, KEY_ENTER]) \
		or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if e.is_action_pressed("pause") or e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish()
	elif next and not _busy:
		get_viewport().set_input_as_handled()
		_show(_i + 1)

func back() -> void:
	_finish()
