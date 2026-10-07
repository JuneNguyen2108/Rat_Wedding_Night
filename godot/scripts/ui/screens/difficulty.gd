extends Screen
## New game: choose Easy / Medium / Hard / Hell (requirements §6). Hell unlocks after a chapter finished on Hard.

func build() -> void:
	dim(0.6)
	var v := centered_panel(780)
	title(v, tr("DIFF_TITLE"), 40)
	for level in [Difficulty.EASY, Difficulty.MEDIUM, Difficulty.HARD, Difficulty.HELL]:
		var locked: bool = level == Difficulty.HELL and not SaveGame.meta.hell_unlocked
		var b := button(v, tr(Difficulty.name_key(level)), _choose.bind(level), not locked)
		if level == Difficulty.HELL:
			b.add_theme_color_override("font_color", UITheme.RED.lightened(0.25))
		var key := "DIFF_HELL_LOCKED" if locked else Difficulty.name_key(level) + "_DESC"
		text(v, "      " + tr(key), 18)
	button(v, tr("BACK"), back)

func _choose(level: int) -> void:
	if SaveGame.has_slot(level):
		game.push(load("res://scripts/ui/screens/confirm.gd"), {"message": tr("CONFIRM_OVERWRITE"),
			"on_yes": func(): game.new_game(level)})
	else:
		game.new_game(level)
