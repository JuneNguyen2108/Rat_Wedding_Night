extends SceneTree
## Every menu page in both languages, every setting, pause and back; the moving pictures behind it, and a scene started from each of them.
## With shots=<folder> it also takes pictures; only=slides takes just those of the moving pictures.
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
func fresh() -> void:
	if main: main.free()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames(5)
## All pictures one after another, on every page; then a scene from each.
func _slides() -> void:
	var snd = root.get_node("Snd")
	var mood = root.get_node("Mood")
	await fresh()
	var m = main.menu
	m.home()
	await frames(10)
	var names: Array = []
	var loud: Array = []
	var moved: Array = []
	var slow := 0
	snd.log.clear()
	for i in m.SLIDES.size() + 1:
		var pages := ["home", "scenes", "scenes0", "scenes1", "scenes2", "scenes3", "scenes4", "settings", "credits"]
		if pics == "": m.show_page(pages[i % 4])
		if i > 0:
			m.slides_t = m.EVERY - 0.001                      # as if the twelve seconds were over
			var from: int = m.slide
			var black := true
			for f in 400:
				var a := Time.get_ticks_usec()
				var was_dark: bool = m._dark.color.a > 0.99
				await process_frame
				if m.slide == from: continue
				slow = maxi(slow, (Time.get_ticks_usec() - a) / 1000)
				black = was_dark or m._dark.color.a > 0.99
				break
			if not black: ok(false, "the change to %s can be seen" % m.SLIDES[m.slide][0])
		await frames(50)
		var q: Array = m.SLIDES[m.slide]
		names.append(q[0])
		var on: Array = snd.going() + snd._flat.filter(func(f): return f.playing and f.bus != "UI").map(func(f): return "flat")
		if not on.is_empty(): loud.append([q[0], on])
		if main.player.is_physics_processing() or not main.player.frozen: moved.append(q[0])
		if pics != "":
			for t in [0.02, 0.75]:
				m.slides_t = (m.EVERY - 2.0) * t
				await shot("slide%02d_%s_%s" % [m.slide, q[0], "a" if t < 0.5 else "b"])
	ok(names.size() == m.SLIDES.size() + 1 and names[0] == "print" and names[-1] == "print", "%d pictures come round: %s" % [m.SLIDES.size(), names])
	ok(loud.is_empty(), "the places behind the menu are silent %s" % [loud if not loud.is_empty() else ""])
	ok(snd._beds.keys() == ["lane_night"] and snd._music_name == "chu_de", "the menu keeps its own sound %s %s" % [snd._beds.keys(), snd._music_name])
	ok(moved.is_empty() and snd.log.filter(func(k): return k.begins_with("step_")).is_empty(), "nobody walks or falls behind the menu %s" % [moved if not moved.is_empty() else ""])
	ok(m.foot.text == "" or m.foot.text.begins_with("Esc") or m.foot.text == "\u00a9 Muck Studio - 2027", "the footer")
	ok(m.foot.get_theme_font("font").has_char(0xA9), "the font has the sign")
	print("      slowest change %d ms, all of it in the dark" % slow)
	if pics != "": return
	for i in m.SLIDES.size():
		await fresh()
		m = main.menu
		m.home()
		m.hang(i)
		await frames(4)
		if i % 2: m._turn_slide()                                # also in the middle of a change
		await frames(12)
		main.play("wake")
		await frames(45)
		var odd: Array = []
		if m.slide != -1 or m.eye != null or m._dark.color.a > 0.0: odd.append("picture")
		if snd.quiet: odd.append("quiet")
		if mood.trip != 0.0 or mood.night > 0.06: odd.append("mood %.2f %.2f" % [mood.night, mood.trip])
		if not main.player.cam.current or not main.player.is_physics_processing(): odd.append("eyes")
		if not main.body.visible or main.room.name != "dorm": odd.append("body")
		if snd.going().is_empty() or not snd._beds.has("dorm_morning"): odd.append("no sound of the scene")
		ok(odd.is_empty(), "a scene starts cleanly from '%s' %s" % [m.SLIDES[i][0], odd if not odd.is_empty() else ""])
	var here = main.room
	main.pause(true)
	m.slides_t = 11.99
	await frames(60)
	ok(m.slide == -1 and main.room == here, "the pause page leaves the scene where it is")
	main.pause(false)
func _run() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("shots="): pics = a.substr(6)
	if "only=slides" in OS.get_cmdline_user_args():
		root.get_node("Save").settings.lang = "vi"
		await _slides()
		quit(bad)
		return
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames(30)
	var lang = root.get_node("Lang")
	var save = root.get_node("Save")
	save.settings.lang = ""
	save.story.scene = "c1_tree"
	var m = main.menu
	m.home()
	await frames(20)
	ok(m.page == "lang" and m.list.get_child_count() == 2, "first start asks for the language")
	await shot("lang")
	for c in ["vi", "en"]:
		save.settings.lang = c
		save.apply()
		for p in ["home", "scenes", "scenes0", "scenes1", "scenes2", "scenes3", "scenes4", "settings", "credits"]:
			m.show_page(p)
			await frames(6)
			var wide := true
			for b in m.list.get_children(): if b.get_global_rect().end.y > root.get_visible_rect().size.y - (0.0 if p == "home" else 30.0) or b.text.strip_edges() == "": wide = false
			if m.foot.get_global_rect().end.y > root.get_visible_rect().size.y - 8: wide = false
			ok(wide and m.list.get_child_count() > 0, "%s page in %s fits" % [p, c])
			await shot(c + "_" + p)
	var was: Dictionary = save.settings.duplicate()
	for k in ["lang", "master", "music", "world", "voice", "arrows", "mouse", "invert", "text", "shake", "calm", "full"]:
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
	if pics == "": await _slides()
	print("RESULT menu: %d failed" % bad)
	quit(bad)
