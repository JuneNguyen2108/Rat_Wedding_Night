extends Screen
## "Bình minh / Dawn": the chapter is done (autosaved before this screen).

var chapter := 1

func build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.92, 0.82, 0.62, 0.92)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := column(center, 14)
	var t := title(v, tr("DAWN"), 80, UITheme.RED)
	t.add_theme_constant_override("outline_size", 0)
	var c := Chapters.get_chapter(chapter)
	var s := title(v, (tr("CHAPTER_N") % chapter) + " · " + tr(c.title), 28, UITheme.INK)
	s.add_theme_constant_override("outline_size", 0)
	var nxt := Chapters.get_chapter(chapter + 1)
	var b1 := button(v, tr("NEXT_CHAPTER"), func(): game.start_chapter(chapter + 1), not nxt.is_empty() and nxt.scene != "")
	var b2 := button(v, tr("MAIN_MENU"), game.go_menu)
	for b in [b1, b2]:
		for col in ["font_color", "font_hover_color", "font_focus_color"]:
			b.add_theme_color_override(col, UITheme.INK)

func back() -> void:
	game.go_menu()
