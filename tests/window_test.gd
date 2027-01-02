extends SceneTree
## A setting must leave the window as it is: only "full screen" changes it, and "off" gives back what was there before.
## Needs a real window: no --headless.
var bad := 0
func ok(c: bool, m: String) -> void:
	print(("PASS  " if c else "FAIL  ") + m)
	if not c: bad += 1
func frames(n: int) -> void: for i in n: await process_frame
func state() -> Array: return [DisplayServer.window_get_mode(), DisplayServer.window_get_size(), DisplayServer.window_get_position()]
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	root.unfocusable = true
	var save = root.get_node("Save")
	save.settings.lang = "vi"
	save.settings.full = false
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames(10)
	save.own_window = true
	var m = main.menu
	m.home()
	m.show_page("settings")
	for kind in ["maximised", "a window of his own size"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED if kind == "maximised" else DisplayServer.WINDOW_MODE_WINDOWED)
		await frames(20)
		if kind != "maximised":
			DisplayServer.window_set_size(Vector2i(900, 640))
			DisplayServer.window_set_position(Vector2i(120, 90))
			await frames(20)
		var was := state()
		var odd: Array = []
		for k in m._keys():
			if k == "full": continue
			for by in [1.0, -1.0]:
				m._step(k, by)
				await frames(4)
				if state() != was: odd.append(k)
		ok(odd.is_empty(), "%s: no setting touches the window %s" % [kind, odd])
		m._step("full", 1.0)
		await frames(20)
		ok(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, "%s: full screen goes on" % kind)
		m._step("music", -1.0)
		await frames(6)
		ok(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, "%s: it stays on" % kind)
		m._step("full", 1.0)
		await frames(20)
		ok(state() == was, "%s: off gives back what was there %s %s" % [kind, was, state()])
	print("RESULT window: %d failed" % bad)
	quit(bad)
