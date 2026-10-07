extends Node3D
## M2 test course: one lane with a station for every player move. F6 in the editor to walk it.
## R = back to the last checkpoint · K = hurt yourself 25 (test health) · Ctrl+1..4 = difficulty

func _ready() -> void:
	CC0Materials.apply(self)
	LightFixtures.fix(self)
	if get_tree().get_first_node_in_group("game") == null:     # run on its own (F6): respawn automatically
		($Player as Player).died.connect(func():
			await get_tree().create_timer(1.5).timeout
			($Player as Player).respawn())

func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	var p := $Player as Player
	if e.keycode == KEY_R:
		p.respawn()
	elif e.keycode == KEY_K:
		p.damage(25.0, "test")
	elif e.ctrl_pressed and e.keycode >= KEY_1 and e.keycode <= KEY_4:
		Difficulty.set_level(e.keycode - KEY_1)
