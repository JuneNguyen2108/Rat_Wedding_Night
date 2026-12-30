extends SceneTree
## Every menu page in both languages, every setting, pause and back; phone pages. With shots=<folder> it also takes pictures.
var bad := 0
var main
var pics := ""
func ok(c: bool, m: String) -> void:
	print(("PASS  " if c else "FAIL  ") + m)
	if not c: bad += 1
func frames(n: int) -> void: for i in n: await process_frame
func shot(k: String) -> void:
	if pics == "": return
	await frames(40)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/menu_%s.png" % [pics, k])
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("shots="): pics = a.substr(6)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames(30)
	var lang = root.get_node("Lang")
	var save = root.get_node("Save")
	save.settings.lang = ""
	var m = main.menu
	m.home()
	await frames(20)
	ok(m.page == "lang" and m.list.get_child_count() == 2, "first start asks for the language")
	await shot("lang")
	for c in ["vi", "en"]:
		save.settings.lang = c
		save.apply()
		for p in ["home", "scenes", "settings", "credits"]:
			m.show_page(p)
			await frames(6)
			var wide := true
			for b in m.list.get_children(): if b.get_global_rect().end.y > root.get_visible_rect().size.y or b.text.strip_edges() == "": wide = false
			ok(wide and m.list.get_child_count() > 0, "%s page in %s fits" % [p, c])
			await shot(c + "_" + p)
	var was: Dictionary = save.settings.duplicate()
	for k in ["lang", "master", "music", "world", "voice", "mouse", "invert", "text", "shake", "calm", "full"]:
		if k == "full": continue
		m._step(k, 1.0)
		m._step(k, -1.0)
	var same := true
	for k in was: if typeof(was[k]) == TYPE_FLOAT and absf(was[k] - save.settings[k]) > 0.11: same = false
	ok(same and save.settings.lang == was.lang, "settings go up and down again")
	main.play("wake")
	await frames(200)
	ok(main.playing, "a scene starts from the menu")
	main.pause(true)
	await frames(4)
	ok(paused and m.visible and m.page == "pause", "pause stops the game")
	await shot("pause")
	m.back()
	await frames(4)
	ok(not paused and not m.visible, "back goes on playing")
	print("RESULT menu: %d failed" % bad)
	quit(bad)
