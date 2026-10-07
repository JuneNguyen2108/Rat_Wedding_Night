extends Screen
## Quit: a short "Hẹn gặp lại" card, then the game closes (UI-2).

func build() -> void:
	var bg := ColorRect.new()
	bg.color = UITheme.INK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	title(center, tr("FAREWELL"), 64, UITheme.PAPER)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.7)
	tw.tween_interval(1.6)
	tw.tween_callback(get_tree().quit)

func back() -> void:
	pass
