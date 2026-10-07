extends Screen
## First boot: pick the language (UI-1). Shown before anything else; the choice is saved.

func build() -> void:
	dim(0.75)
	var v := centered_panel(560)
	title(v, "Đám cưới Làng Chuột", 46, UITheme.GOLD)
	text(v, "Chọn ngôn ngữ · Choose your language", 20).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for pair in [["Tiếng Việt", "vi"], ["English", "en"]]:
		button(v, pair[0], func():
			Settings.set_value("general/language", pair[1])
			game.after_language())

func back() -> void:
	pass       # a language has to be chosen
