class_name UITheme
## Paper-and-ink look for every menu (requirements §9 of the old plan, UI-1..5): ink black, rice paper, wedding red, gold.

const INK := Color("0b0a09")
const PAPER := Color("e9dfc8")
const PAPER_DIM := Color("a89f8a")
const RED := Color("9a0e16")
const GOLD := Color("c9a040")
const LANTERN := Color("ff5a20")

static var _theme: Theme
static var _title_font: Font

## Titles: Cormorant Garamond semibold (the trailer's title face). Body: Be Vietnam Pro. Both OFL (assets/fonts/OFL_*.txt).
static func title_font() -> Font:
	if _title_font == null:
		var v := FontVariation.new()
		v.base_font = load("res://assets/fonts/CormorantGaramond.ttf")
		v.variation_opentype = {"wght": 650}
		_title_font = v
	return _title_font

static func get_theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font = load("res://assets/fonts/BeVietnamPro-Regular.ttf")
	t.default_font_size = 22
	t.set_font("font", "Button", load("res://assets/fonts/BeVietnamPro-Medium.ttf"))
	t.set_color("font_color", "Label", PAPER)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.8))
	t.set_constant("outline_size", "Label", 4)
	# buttons: text only, a red seal bar appears on the left on hover/focus
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0)
	normal.content_margin_left = 22
	normal.content_margin_right = 12
	normal.content_margin_top = 6
	normal.content_margin_bottom = 6
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(RED, 0.18)
	hover.border_width_left = 6
	hover.border_color = RED
	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(RED, 0.35)
	var disabled := normal.duplicate()
	for type in ["Button", "OptionButton", "CheckButton"]:
		t.set_stylebox("normal", type, normal)
		t.set_stylebox("hover", type, hover)
		t.set_stylebox("focus", type, hover)
		t.set_stylebox("pressed", type, pressed)
		t.set_stylebox("hover_pressed", type, pressed)
		t.set_stylebox("disabled", type, disabled)
		t.set_color("font_color", type, PAPER)
		t.set_color("font_hover_color", type, Color.WHITE)
		t.set_color("font_focus_color", type, Color.WHITE)
		t.set_color("font_pressed_color", type, GOLD)
		t.set_color("font_disabled_color", type, Color(PAPER_DIM, 0.45))
	t.set_stylebox("pressed", "CheckButton", normal)         # a switched-on toggle is not a pressed button
	t.set_stylebox("hover_pressed", "CheckButton", hover)
	t.set_font_size("font_size", "Button", 26)
	# panels: dark translucent ink with a thin gold frame
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(INK, 0.86)
	panel.border_color = Color(GOLD, 0.55)
	panel.set_border_width_all(1)
	panel.set_content_margin_all(28)
	t.set_stylebox("panel", "PanelContainer", panel)
	# sliders
	var track := StyleBoxFlat.new()
	track.bg_color = Color(PAPER_DIM, 0.35)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	var fill := StyleBoxFlat.new()
	fill.bg_color = RED
	fill.content_margin_top = 3
	fill.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	# tabs
	t.set_color("font_selected_color", "TabBar", GOLD)
	t.set_color("font_unselected_color", "TabBar", PAPER_DIM)
	t.set_color("font_hovered_color", "TabBar", PAPER)
	var tab_sel := StyleBoxFlat.new()
	tab_sel.bg_color = Color(0, 0, 0, 0)
	tab_sel.border_width_bottom = 3
	tab_sel.border_color = RED
	tab_sel.set_content_margin_all(10)
	var tab_un := tab_sel.duplicate() as StyleBoxFlat
	tab_un.border_color = Color(0, 0, 0, 0)
	t.set_stylebox("tab_selected", "TabBar", tab_sel)
	t.set_stylebox("tab_unselected", "TabBar", tab_un)
	t.set_stylebox("tab_hovered", "TabBar", tab_un)
	t.set_stylebox("panel", "TabContainer", StyleBoxEmpty.new())
	t.set_stylebox("tab_selected", "TabContainer", tab_sel)
	t.set_stylebox("tab_unselected", "TabContainer", tab_un)
	t.set_stylebox("tab_hovered", "TabContainer", tab_un)
	t.set_color("font_selected_color", "TabContainer", GOLD)
	t.set_color("font_unselected_color", "TabContainer", PAPER_DIM)
	_theme = t
	return t
