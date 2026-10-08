# Sounds (M6): every sound id used by the game has files, weather switches the loops, the chase music follows the cats.
# Run with tools/check.sh sound
extends SceneTree

var passed := 0
var failed := 0

const IDS := ["step_wood", "step_stone", "step_soft", "step_grass", "step_mud", "hit_wood", "hit_wood_heavy", "hit_plate",
	"hit_soft", "hit_punch", "trap_snap", "ui_select", "ui_click", "ui_open", "ui_note", "rain_loop", "storm_loop", "thunder",
	"wind_loop", "cat_meow", "cat_hiss", "growl", "ghost_moan", "gong", "heartbeat", "dizi", "music_menu", "music_night",
	"music_chase"]

func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("  ", "PASS" if ok else "FAIL", "  ", name, "  ", detail)

func fake(src: String) -> GDScript:
	var g := GDScript.new()
	g.source_code = src
	g.reload()
	return g

func secs(t: float) -> void:
	await create_timer(t, true, false, true).timeout

func _initialize() -> void:
	await secs(0.2)
	var sound = root.get_node("Sound")
	var night = root.get_node("Night")
	print("[files]")
	var missing := []
	for id in IDS:
		if sound.streams(id).is_empty():
			missing.append(id)
	check("every sound id has a file", missing.is_empty(), str(missing))
	check("footsteps have 5 variants", sound.streams("step_wood").size() == 5)
	check("3 thunder claps", sound.streams("thunder").size() == 3)

	print("[weather]")
	night.set_weather(night.Weather.RAIN)
	await secs(0.3)
	check("rain: the rain loop plays", sound._weather.playing and sound._weather.stream == sound.streams("rain_loop")[0])
	night.set_weather(night.Weather.STORM)
	await secs(0.3)
	check("storm: the storm loop plays", sound._weather.stream == sound.streams("storm_loop")[0])
	check("loops are set to loop", sound._weather.stream.loop)
	check("wind under every weather", sound._wind.playing)

	print("[one-shots]")
	var p = sound.play("cat_hiss", Vector3(1, 0, 1))
	check("a 3D one-shot plays on the Sfx bus", p != null and p.playing and p.bus == &"Sfx")
	var n := sound.get_child_count()
	sound.ui("ui_click")
	check("a UI sound plays", sound.get_child_count() == n + 1)

	print("[music]")
	sound.music("music_menu")
	await secs(0.2)
	check("menu music", sound._music_id == "music_menu" and sound._music[0].playing)
	var game := Node.new()
	game.set_script(fake("extends Node\nvar in_game := true\n"))
	game.add_to_group("game")
	root.add_child(game)
	var cat := Node.new()
	cat.set_script(fake("extends Node\nvar state_name := \"Patrol\"\n"))
	cat.add_to_group("cats")
	root.add_child(cat)
	await secs(0.7)
	check("in game, calm: night music", sound._music_id == "music_night", sound._music_id)
	cat.state_name = "Chase"
	await secs(0.7)
	check("a cat chases: chase music", sound._music_id == "music_chase", sound._music_id)
	cat.state_name = "Search"
	await secs(0.7)
	check("lost it: back to night music", sound._music_id == "music_night", sound._music_id)

	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
