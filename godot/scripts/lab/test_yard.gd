extends Node3D
## M3 test yard: cats (patrol, sleeping, guard on Hard+), hiding, cover, incense, and later ghosts, wisps and traps.
## F6 in the editor. R = respawn · Ctrl+1..4 = difficulty (reload the scene for extra cats) · F1 rain · F2 storm · F3 Blood Moon

func _ready() -> void:
	CC0Materials.apply(self)
	LightFixtures.fix(self)
	if "--cam=overview" in OS.get_cmdline_user_args():
		($Overview as Camera3D).current = true
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--show="):
			_showcase.call_deferred(arg.get_slice("=", 1))
	if get_tree().get_first_node_in_group("game") == null:
		($Player as Player).died.connect(func():
			await get_tree().create_timer(1.5).timeout
			($Player as Player).respawn())

func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	match e.keycode:
		KEY_R:
			($Player as Player).respawn()
		KEY_F1:
			Night.set_weather(Night.Weather.CLEAR if Night.weather == Night.Weather.RAIN else Night.Weather.RAIN)
		KEY_F2:
			Night.set_weather(Night.Weather.CLEAR if Night.weather == Night.Weather.STORM else Night.Weather.STORM)
		KEY_F3:
			Night.set_moon(Night.Moon.NORMAL if Night.moon == Night.Moon.BLOOD else Night.Moon.BLOOD)
		_:
			if e.ctrl_pressed and e.keycode >= KEY_1 and e.keycode <= KEY_4:
				Difficulty.set_level(e.keycode - KEY_1)

## Screenshot setups (tools/shot.sh ... -- --show=ghost|cat|traps).
func _showcase(what: String) -> void:
	var p := $Player as Player
	var cat := get_node_or_null("Cats/PatrolCat") as Cat
	match what:
		"ghost":
			cat.process_mode = Node.PROCESS_MODE_DISABLED
			var g := $Hazards/Ghost as Node3D
			g.process_mode = Node.PROCESS_MODE_DISABLED
			g.global_position = Vector3(0.0, 0.0, 1.75)
			g.rotation.y = 0.0
			p.global_position = Vector3(0.05, 0.03, 2.55)
			p.look(0.0, -0.42)
		"cat":
			p.global_position = Vector3(0.0, 0.03, 2.6)
			p.look(0.0, -0.08)
			cat.global_position = Vector3(-0.2, 0.0, 0.9)
			cat.awareness = 1.0
			cat.target_pos = p.global_position
			cat.force_state("Chase")
		"traps":
			cat.process_mode = Node.PROCESS_MODE_DISABLED
			p.global_position = Vector3(0.6, 0.03, 4.1)
			p.look(-0.75, 0.05)
