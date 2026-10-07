extends Screen
## Paper map (WLD-7). Placeholder until the connected village exists (milestone M4).

func build() -> void:
	dim(0.6)
	var v := centered_panel(640)
	title(v, tr("MAP"), 44)
	text(v, tr("MAP_SOON"), 20)
	button(v, tr("BACK"), back)
