extends SceneTree
## Pause in the middle of a hunt, and a hunt that ends or changes while he is being caught: nothing may stay locked.
var bad := 0
var main
func ok(c: bool, m: String) -> void:
	print(("PASS  " if c else "FAIL  ") + m)
	if not c: bad += 1
func frames(n: int) -> void: for i in n: await process_frame
func until(c: Callable, secs: float) -> bool:
	for i in int(secs * 60):
		if c.call(): return true
		await process_frame
	return false
func _initialize() -> void: _run_.call_deferred()
func _run_() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames(5)
	main.menu.show_page("scenes2")
	await frames(5)
	main.play("c2_tent")
	var h = main.story.hunt
	var cat = load("res://scripts/beast.gd").make("cat")
	ok(await until(func(): return main.story.scene == "c2_tent" and not h.held_up(), 60), "the scene begins")
	main.room.add_child(cat)
	h.begin("purr_big", cat, [cat], {"first": 1.0, "eyes": false})
	ok(await until(func(): return h.quiet and not h.held_up(), 30), "it falls silent")
	main.pause(true)
	var was := [h._left, h.danger, h.quiet]
	await frames(200)
	ok(was == [h._left, h.danger, h.quiet], "in the pause nothing goes on")
	main.pause(false)
	await frames(5)
	ok(h.on and h._left < was[0], "and after it the hunt goes on")
	h._die()
	await frames(10)
	main.pause(true)
	await frames(60)
	main.pause(false)
	ok(h.dying, "a pause while he is caught")
	ok(await until(func(): return not h.dying, 12) and h.on, "he wakes, the hunt is on")
	h._die()
	await frames(10)
	h.end()
	ok(await until(func(): return not h.dying, 12), "the danger ends while he is caught: nothing stays locked")
	ok(not main.player.frozen and not main.player.still, "he can walk")
	h.begin("purr_big", cat, [cat])
	h._die()
	await frames(10)
	h.begin("purr_big", cat, [cat])
	ok(await until(func(): return not h.dying, 12) and h.on, "another begins meanwhile: it goes on")
	h.stop()
	h.begin("purr_big", cat, [cat])
	h._die()
	await frames(10)
	main.play("c2_field")
	await frames(30)
	ok(not h.dying and main.story.scene == "c2_field", "another scene while he is caught")
	await frames(400)
	ok(not main.player.cam.get_children().any(func(c): return c is Node3D and c.name.begins_with("rat")), "no rat left before his eyes")
	print("RESULT pause: %d failed" % bad)
	quit(1 if bad else 0)
