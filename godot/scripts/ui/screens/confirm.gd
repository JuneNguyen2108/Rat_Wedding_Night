extends Screen
## Yes / No question.

var message := ""
var on_yes: Callable

func build() -> void:
	dim(0.6)
	var v := centered_panel(600)
	text(v, message, 24, UITheme.PAPER).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 40)
	v.add_child(h)
	button(h, tr("YES"), func():
		game.back()
		on_yes.call())
	button(h, tr("NO"), back)
