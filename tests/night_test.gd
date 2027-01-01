extends "res://../tests/play_test.gd"
## The night in the house played the other way: he turns his head at the gate, does not call his father, moves under the bed, turns round at the door.
## odd=turn | silent | moves | ear  (see tools/check.sh)
var _turns := 0
var _told_it := false
func _frame() -> void:
	var save_ := root.get_node("Save")
	var odd: String = opt.get("odd", "")
	if main and st and is_instance_valid(main.room) and main.room.name != "" and st.scene.begins_with("c1_"):
		var p = main.player
		match odd:
			"turn":
				if st.scene == "c1_rounds" and st.step == "thread" and st._trailing > 0 and p.global_position.z > 2.5 and _turns < 40 and not p.frozen:
					_turns += 1
					p.rotation.y = 0.0
					await process_frame
					return
				if _turns > 0 and _turns < 40 and p.frozen: _turns = 0 if int(save_.story.answers.get("turned", 0)) < 2 else 99
			"silent", "moves":
				if st.step == "dad":
					await process_frame
					return
				if odd == "moves" and st.scene == "c1_chores" and p.seat != Vector3.INF and st.step == "" and not p.still: p.rotation.y = PI / 2 + 0.4 * sin(Time.get_ticks_msec() * 0.004)
			"ear":
				if st.scene == "c1_voice" and st.step == "bar_front":
					if st.hint == "h_voice": p.rotation.y = lerp_angle(p.rotation.y, -0.4, 0.1)
					await process_frame
					return
	await super()
	_look(odd)
func _look(odd: String) -> void:
	if _told_it: return
	var a: Dictionary = root.get_node("Save").story.answers
	var got := ""
	match odd:
		"turn": got = str(int(a.turned)) if st.scene == "c1_rounds" and int(a.get("turned", 0)) == 2 else ""
		"silent", "moves": got = a.get("called_dad", "")
		"ear": got = a.get("opened_door", "")
	if got == "": return
	_told_it = true
	ok(got == ("2" if odd == "turn" else "no"), "%s: the game has noticed (%s)" % [odd, got])
