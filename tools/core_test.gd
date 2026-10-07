# Headless checks for the core systems (controls, difficulty, saves, surfaces, noise).  Run with tools/check.sh core
extends SceneTree

var passed := 0
var failed := 0

func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("  ", "PASS" if ok else "FAIL", "  ", name, "  ", detail)

func _initialize() -> void:
	await process_frame
	var save = root.get_node("SaveGame")
	var diff = root.get_node("Difficulty")
	var night = root.get_node("Night")
	var noise = root.get_node("NoiseBus")
	print("[core]")
	check("input actions exist", InputMap.has_action("jump") and InputMap.has_action("interact") and InputMap.has_action("lantern"))
	diff.set_level(3)
	check("difficulty table: Hell cats are faster", diff.value("cat_speed") == 1.3)
	diff.set_level(1)
	check("lower any time, raise only at chapter start", diff.can_change_to(0, false) and not diff.can_change_to(2, false) and diff.can_change_to(2, true))
	var keep_meta: Dictionary = save.meta.duplicate()
	save.start_new(1)
	save.area_state("test")["door"] = true
	save.complete_chapter(1)
	var d = save.load_slot_data(1)
	check("save round-trip", d != null and d.chapter == 2 and 2 in d.unlocked and d.areas.test.door == true, str(d.chapter if d else "none"))
	check("continue available", save.can_continue())
	var junk := FileAccess.open(save.slot_path(2), FileAccess.WRITE)
	junk.store_string("{broken")
	junk.close()
	check("a broken save file is ignored, not a crash", save.load_slot_data(2) == null)
	for slot in [1, 2]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save.slot_path(slot)))
	save.meta = keep_meta
	for c in [["Floor_tiles", "tile"], ["pillar_2.0", "wood"], ["jar_large", "glazed"], ["rock_embedded_floor", "stone"], ["Fence_-1.1", "brick"]]:
		var n := Node.new()
		n.name = c[0]
		check("surface of '%s' is %s" % c, Surfaces.of(n) == c[1], Surfaces.of(n))
		n.free()
	var gs := GDScript.new()
	gs.source_code = "extends Node\nvar got := []\nfunc hear_noise(_p, r):\n\tgot.append(r)\n"
	gs.reload()
	var listener := Node.new()
	listener.set_script(gs)
	listener.add_to_group("noise_listeners")
	root.add_child(listener)
	noise.emit(Vector3.ZERO, 2.0)
	night.weather = night.Weather.RAIN
	noise.emit(Vector3.ZERO, 2.0)
	night.thunder_left = 1.0
	noise.emit(Vector3.ZERO, 2.0)
	check("noise: 2 m when clear, halved by rain, hidden by thunder", listener.got == [2.0, 1.0], str(listener.got))
	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
