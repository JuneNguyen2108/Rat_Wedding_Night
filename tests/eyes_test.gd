extends "res://../tests/play_test.gd"
## Chapter 2 played by people who do not do what they are told.   -- odd=peek|long|turn|open|walk|stand from=.. to=..
## peek: opens his eyes in the middle of the row. long: never opens them himself. turn: turns round instead of counting. open: opens them while counting. walk: does not run from it. stand: stands still.
var _peeks := 0
var _stood := 0.0
func _frame() -> void:
	var o: String = opt.get("odd", "")
	if st.lids.shut and not st.lids.lock and main.playing:
		if o == "peek" and _peeks < 4 and st.scene == "c2_field" and st.hint == "h_row" and st.blind and main.room.along("b") > 106.3:
			_peeks += 1
			st.lids.press()
		if o == "open" and st.scene == "c2_eyes" and st.speaking and st._line == "DC_08": st.lids.press()
	if o == "long" and st.step == "open":
		idle = 0.0
		await physics_frame
		return
	if o == "turn" and st.scene == "c2_eyes" and st.step == "shut":
		p.rotation.y += 0.05
		await physics_frame
		return
	if o == "stand" and st.fleeing and _stood < 9.0 and p.global_position.z < -25.0:
		_stood += 1.0 / 60.0
		press("fwd", false)
		await physics_frame
		return
	await super()
	if o == "walk" and st.fleeing: press("run", false)
func _entered(s: String) -> void:
	if opt.get("odd", "") == "peek" and _prev == "c2_field": ok(_peeks >= 2, "he looked in the row %d times and still came through" % _peeks)
	if opt.get("odd", "") in ["turn", "open"] and _prev == "c2_eyes": ok(root.get_node("Save").story.answers.get("c2_turned", "") == "yes", "the game knows that he looked")
	super(s)
