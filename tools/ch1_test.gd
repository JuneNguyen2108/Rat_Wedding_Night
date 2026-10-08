# Chapter 1 story flow through the real game (Main): intro cut-scene, elder + lantern, objectives per area, rats,
# hints, Thầy Cúng ends the chapter, outro cut-scene, dawn.  Run with tools/check.sh ch1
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
	return "-" if main.stack.is_empty() else (main.stack.back().get_script() as Script).resource_path.get_file().get_basename()

func goto(p: Vector3, wait := 2.0) -> void:
	main.player.velocity = Vector3.ZERO
	main.player.global_position = p
	await secs(wait)

func _initialize() -> void:
	for f in ["settings.cfg", "controls.cfg", "meta.json", "save_medium.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_" + f))
	var settings = root.get_node("Settings")
	settings._cfg = ConfigFile.new()
	settings.set_value("general/language", "en")
	settings.set_value("general/benchmark_done", true)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await secs(0.5)
	var save = root.get_node("SaveGame")

	print("[intro]")
	main.new_game(1)
	await secs(0.3)
	check("New game starts with the intro cut-scene", top() == "cutscene", top())
	main.stack.back()._finish()
	await secs(0.3)
	check("then the chapter title card", top() == "chapter_intro", top())
	main.enter_chapter(1)
	await secs(2.0)
	check("chapter 1 is the village, story script running", main.level.has_method("ensure_at") and main.level.has_node("ChapterScript"))
	var story = main.level.get_node("ChapterScript")
	check("first objective: talk to the elder", story.stage == "elder", story.stage)
	check("no lantern yet", not main.player.has_lantern)

	print("[the hamlet]")
	var elder = main.level.loaded["hamlet"].get_node("NPCs/Elder")
	check("the elder stands on the ground", absf(elder.global_position.y - main.level.get_node("Terrain").data.get_height(elder.global_position)) < 0.02)
	elder.interact(main.player)
	await secs(0.3)
	check("talking to the elder: lantern given and lit", main.player.has_lantern and main.player.lantern_on)
	check("next objective: the root tunnel", story.stage == "tunnel", story.stage)
	check("his lines show as subtitles", main.hud._sub.text != "", main.hud._sub.text)
	check("tutorial hint shown (lantern)", main.hud._tip.text != "")
	var ut = main.level.loaded["hamlet"].get_node("NPCs/Ut")
	check("cô Út waits on the root bridge", ut.global_position.y > 0.28, "y %.2f" % ut.global_position.y)

	print("[across the village]")
	for step in [["well_square", Vector3(0.0, 0.05, -16.0), "square"], ["bamboo_lane", Vector3(1.0, 0.05, -40.0), "lane"],
			["market", Vector3(2.0, 0.05, -78.0), "market"], ["dinh", Vector3(6.0, 0.05, -102.0), "dinh"]]:
		await goto(step[1])
		check("reaching the %s updates the objective" % step[0], story.stage == step[2], story.stage)
	check("the lantern is remembered in the save", save.data.get("ch1_lantern", false))

	print("[the đình]")
	var thay = main.level.loaded["dinh"].get_node("NPCs/ThayCung")
	thay.interact(main.player)
	await secs(7.0)
	check("talking to Thầy Cúng ends the night: the outro cut-scene", top() == "cutscene", top())
	main.stack.back()._finish()
	await secs(0.3)
	check("then dawn", top() == "chapter_complete", top())
	check("chapter 2 unlocked", 2 in save.data.unlocked)

	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
