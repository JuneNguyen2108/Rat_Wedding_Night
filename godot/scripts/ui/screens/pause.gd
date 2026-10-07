extends Screen
## Pause (UI-3): Resume · Map · Notes · Settings · Restart from checkpoint · Main menu.

func build() -> void:
	dim(0.55)
	var v := centered_panel(520)
	title(v, tr("PAUSE_TITLE"), 44)
	button(v, tr("RESUME"), game.resume)
	button(v, tr("MAP"), func(): game.push(load("res://scripts/ui/screens/map.gd")))
	button(v, tr("NOTES"), func(): game.push(load("res://scripts/ui/screens/journal.gd")))
	button(v, tr("MENU_SETTINGS"), func(): game.push(load("res://scripts/ui/screens/settings_menu.gd"), {"in_game": true}))
	button(v, tr("RESTART_CP"), game.retry)
	button(v, tr("MAIN_MENU"), game.go_menu)

func back() -> void:
	game.resume()
