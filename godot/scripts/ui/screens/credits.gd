extends Screen
## Credits (requirements AUD-4, TEC-7): sources of every third-party asset.

func build() -> void:
	dim(0.7)
	var v := centered_panel(760)
	title(v, tr("MENU_CREDITS"), 44)
	text(v, tr("CREDITS_BODY"), 20, UITheme.PAPER)
	button(v, tr("BACK"), back)
