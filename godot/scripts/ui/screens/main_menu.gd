extends Screen
## Main menu over the live 3D night scene (UI-2).

func build() -> void:
	var shade := GradientTexture2D.new()          # dark on the left, fading out, so the text reads over the scene
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color(0, 0, 0, 0.75), Color(0, 0, 0, 0.0)])
	shade.fill_to = Vector2(1, 0)
	var g := TextureRect.new()
	g.texture = shade
	g.stretch_mode = TextureRect.STRETCH_SCALE
	g.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	g.custom_minimum_size.x = 900
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(g)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	margin.add_theme_constant_override("margin_left", 80)
	margin.add_theme_constant_override("margin_top", 110)
	add_child(margin)
	var v := column(margin, 6)
	var t := title(v, tr("GAME_TITLE"), 60, UITheme.GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var sub := text(v, tr("GAME_SUBTITLE"), 24, UITheme.PAPER_DIM)
	sub.custom_minimum_size.y = 70
	button(v, tr("MENU_CONTINUE"), game.continue_game, SaveGame.can_continue())
	button(v, tr("MENU_NEW_GAME"), func(): game.push(load("res://scripts/ui/screens/difficulty.gd")))
	button(v, tr("MENU_CHAPTERS"), func(): game.push(load("res://scripts/ui/screens/chapter_select.gd")), SaveGame.can_continue())
	button(v, tr("MENU_SETTINGS"), func(): game.push(load("res://scripts/ui/screens/settings_menu.gd")))
	button(v, tr("MENU_CREDITS"), func(): game.push(load("res://scripts/ui/screens/credits.gd")))
	button(v, tr("MENU_QUIT"), game.quit_game)

func back() -> void:
	pass       # the main menu is the bottom of the stack
