extends Screen
## "Bị bắt / Caught" (HP-2): retry from the last checkpoint or go to the menu.

var kind := "hit"

func build() -> void:
	var red := ColorRect.new()
	red.color = Color(0.25, 0.0, 0.0, 0.55)
	red.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(red)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := column(center, 16)
	title(v, tr("CAUGHT"), 76, UITheme.RED.lightened(0.2))
	var why := {"fall": "DIED_FALL", "drown": "DIED_DROWN", "trap": "DIED_TRAP", "crush": "DIED_CRUSH",
		"ants": "DIED_ANTS"}.get(kind, "DIED_HIT") as String
	text(v, tr(why), 22, UITheme.PAPER).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button(v, tr("RETRY"), game.retry)
	button(v, tr("MAIN_MENU"), game.go_menu)

func back() -> void:
	pass
