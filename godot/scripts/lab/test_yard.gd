extends Node3D
## M3 test yard: cats (patrol, sleeping, guard on Hard+), hiding, cover, incense, and later ghosts, wisps and traps.
## F6 in the editor. R = respawn · Ctrl+1..4 = difficulty (reload the scene for extra cats) · F1 rain · F2 storm · F3 Blood Moon

func _ready() -> void:
	CC0Materials.apply(self)
	LightFixtures.fix(self)
	if "--cam=overview" in OS.get_cmdline_user_args():
		($Overview as Camera3D).current = true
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
