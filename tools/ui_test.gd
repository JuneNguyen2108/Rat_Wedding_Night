# Headless test of the game flow: first boot (language, benchmark), menu, new game, chapter, pause, death, notes,
# dawn, continue, language switch.  Run with tools/check.sh ui  (always with --profile=test: never touches real saves)
extends SceneTree

var main: Node
var passed := 0
var failed := 0

func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("  ", "PASS" if ok else "FAIL", "  ", name, "  ", detail)

func secs(t: float) -> void:
	await create_timer(t, true, false, true).timeout

func top() -> String:
	if main.stack.is_empty():
		return "-"
	return (main.stack.back().get_script() as Script).resource_path.get_file().get_basename()

func find_button(n: Node, label: String) -> Button:
	for c in n.find_children("*", "Button", true, false):
		if c.text.strip_edges() == label:
			return c
	return null

func _initialize() -> void:
	for f in ["settings.cfg", "controls.cfg", "meta.json", "save_easy.json", "save_medium.json", "save_hard.json", "save_hell.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_" + f))
	var settings = root.get_node("Settings")
	var save = root.get_node("SaveGame")
	settings._cfg = ConfigFile.new()
	save.meta = {"last_slot": "", "hell_unlocked": false}
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await secs(0.5)

	print("[first boot]")
	check("language picker first", top() == "language", top())
	var en := find_button(main.stack.back(), "English")
	en.pressed.emit()
	await secs(0.3)
	check("then the graphics benchmark", top() == "benchmark", top())
	await secs(8.0)
	check("then the main menu", top() == "main_menu", top())
	check("benchmark picked a preset and was saved", settings.get_value("general/benchmark_done"), "preset %d" % settings.get_value("graphics/preset"))
	check("Continue is disabled without a save", find_button(main.stack.back(), "Continue").disabled)

	print("[new game]")
	main.push("difficulty")
	await secs(0.2)
	var hell := find_button(main.stack.back(), "Hell")
	check("Hell is locked at first", hell != null and hell.disabled)
	find_button(main.stack.back(), "Medium").pressed.emit()
	await secs(0.3)
	check("the intro cut-scene plays first", top() == "cutscene", top())
	main.stack.back()._finish()
	await secs(0.3)
	check("chapter intro card", top() == "chapter_intro", top())
	main.enter_chapter(1)
	await secs(1.5)
	check("playing chapter 1 (test course), HUD on", main.in_game and main.player != null and main.hud.visible and main.stack.is_empty())
	check("a save exists for Medium", save.has_slot(1))

	print("[pause / death / notes]")
	main.pause()
	await secs(0.2)
	check("Esc pauses the game", paused and top() == "pause", top())
	main.resume()
	await secs(0.2)
	check("resume", not paused and main.stack.is_empty())
	var start: Vector3 = main.player.global_position
	main.player.global_position += Vector3(0, 0, -1.0)
	main.player.damage(500.0, "fall")
	await secs(1.3)
	check("death screen ('Caught')", top() == "death" and paused, top())
	find_button(main.stack.back(), "Retry").pressed.emit()
	await secs(0.3)
	check("retry respawns with full health", not paused and not main.player.dead and main.player.health == 100.0 and main.player.global_position.distance_to(main.player.spawn_transform.origin) < 0.1 and main.player.global_position.distance_to(start) < 0.6,
		"paused %s dead %s health %.0f dist %.2f" % [paused, main.player.dead, main.player.health, main.player.global_position.distance_to(start)])
	var note = main.level.find_children("Note_*", "StaticBody3D", true, false)[0]
	note.interact(main.player)
	await secs(0.2)
	check("reading a note opens the paper page", top() == "note_reader" and paused, top())
	check("the note is added to the journal", note.id in save.data.notes)
	main.back()
	await secs(0.2)
	check("closing the note resumes", not paused and main.stack.is_empty())

	print("[dawn / continue]")
	main.complete_chapter()
	await secs(0.3)
	check("the outro cut-scene plays", top() == "cutscene", top())
	main.stack.back()._finish()
	await secs(0.3)
	check("dawn screen", top() == "chapter_complete", top())
	check("chapter 1 completed, chapter 2 unlocked", 1 in save.data.completed and 2 in save.data.unlocked)
	main.go_menu()
	await secs(1.5)
	check("back to the menu", top() == "main_menu" and not main.in_game, top())
	check("Continue is enabled", not find_button(main.stack.back(), "Continue").disabled)
	find_button(main.stack.back(), "Continue").pressed.emit()
	await secs(0.3)
	check("Continue goes to chapter 2 (its intro cut-scene)", top() == "cutscene" and main.chapter == 2, "%s, chapter %d" % [top(), main.chapter])
	main.go_menu()
	await secs(1.5)

	print("[language]")
	settings.set_value("general/language", "vi")
	await secs(0.3)
	check("menu switches to Vietnamese", find_button(main.stack.back(), "Trò chơi mới") != null)
	settings.set_value("general/language", "en")
	await secs(0.3)
	main.push("settings_menu")
	await secs(0.3)
	check("settings screen opens", top() == "settings_menu")
	settings.set_value("graphics/fov", 90.0)
	check("a setting is saved", settings.get_value("graphics/fov") == 90.0)

	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
