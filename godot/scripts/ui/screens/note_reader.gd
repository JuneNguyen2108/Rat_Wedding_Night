extends Screen
## Reading a lore note (INT-1, UI-5): an old paper page.

var title_key := ""
var body_key := ""

func build() -> void:
	dim(0.6)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var paper := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = UITheme.PAPER
	sb.set_content_margin_all(44)
	sb.shadow_size = 18
	sb.shadow_color = Color(0, 0, 0, 0.6)
	paper.add_theme_stylebox_override("panel", sb)
	paper.custom_minimum_size = Vector2(620, 0)
	center.add_child(paper)
	var v := column(paper, 18)
	var t := title(v, tr(title_key), 34, UITheme.RED)
	t.add_theme_constant_override("outline_size", 0)
	var b := text(v, tr(body_key), 22, UITheme.INK)
	b.add_theme_constant_override("outline_size", 0)
	var close := button(v, tr("CLOSE"), back)
	for c in ["font_color", "font_hover_color", "font_focus_color"]:
		close.add_theme_color_override(c, UITheme.INK)
