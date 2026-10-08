class_name Screen
extends Control
## Base for every menu screen. Screens build themselves in build() from small helpers, and rebuild when the language
## changes. `game` is the Main node (scripts/main.gd) that switches screens.

var game: Node

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UITheme.get_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP
	Settings.changed.connect(_on_setting)
	rebuild()

func _on_setting(key: String, _v) -> void:
	if key == "general/language":
		rebuild()

func rebuild() -> void:
	for c in get_children():
		c.queue_free()
	build()
	await get_tree().process_frame
	var first := _first_focusable(self)
	if first:
		first.grab_focus()

func build() -> void:
	pass

## Esc / back: by default closes this screen.
func back() -> void:
	if game:
		game.back()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause") or e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back()

func _first_focusable(n: Node) -> Control:
	for c in n.get_children():
		if c is BaseButton and not c.disabled and c.visible:
			return c
		var f := _first_focusable(c)
		if f:
			return f
	return null

# ------------------------------------------------------------------ helpers
func dim(alpha := 0.55) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0, 0, 0, alpha)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r

func column(parent: Control = null, sep := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	(parent if parent else self).add_child(v)
	return v

func centered_panel(width := 720.0) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = width
	center.add_child(panel)
	return column(panel, 12)

func title(parent: Control, text: String, size := 54, color := UITheme.PAPER) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", UITheme.title_font())
	l.add_theme_font_size_override("font_size", int(size * 1.15))
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func text(parent: Control, s: String, size := 20, color := UITheme.PAPER_DIM) -> Label:
	var l := Label.new()
	l.text = s
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l

func button(parent: Control, label: String, on_press: Callable, enabled := true) -> Button:
	var b := Button.new()
	b.text = label
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not enabled
	b.pressed.connect(func(): Sound.ui("ui_click", -6.0))
	b.pressed.connect(on_press)
	b.focus_entered.connect(func(): Sound.ui("ui_select", -14.0))
	b.mouse_entered.connect(func(): if not b.disabled: Sound.ui("ui_select", -14.0))
	parent.add_child(b)
	return b

## A labelled row: [label ........ control]
func row(parent: Control, label: String, control: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := Label.new()
	l.text = label
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_size_override("font_size", 20)
	h.add_child(l)
	control.custom_minimum_size.x = maxf(control.custom_minimum_size.x, 260)
	h.add_child(control)
	parent.add_child(h)
	return h

func slider_setting(parent: Control, label: String, key: String, lo: float, hi: float, step: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = Settings.get_value(key)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(func(v): Settings.set_value(key, v))
	row(parent, label, s)
	return s

func toggle_setting(parent: Control, label: String, key: String) -> CheckButton:
	var c := CheckButton.new()
	c.button_pressed = Settings.get_value(key)
	c.toggled.connect(func(on): Settings.set_value(key, on))
	row(parent, label, c)
	return c

func option_setting(parent: Control, label: String, key: String, options: Array, values: Array) -> OptionButton:
	var o := OptionButton.new()
	for i in options.size():
		o.add_item(options[i], i)
	o.select(maxi(0, values.find(Settings.get_value(key))))
	o.item_selected.connect(func(i): Settings.set_value(key, values[i]))
	row(parent, label, o)
	return o
