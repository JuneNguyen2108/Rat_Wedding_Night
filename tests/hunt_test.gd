extends "res://../tests/play_test.gd"
## Whoever does not keep the rule is caught, wakes close by, and can still finish the scene.   -- odd=rush|bare|slow from=.. to=..
## rush: walks on in the silence. bare: never covers his lamp. slow: does not run from it. Each twice, then he has learnt.
var _died: Array = []
var _was_dying := false
var _where := Vector3.ZERO
func _frame() -> void:
	var o: String = opt.get("odd", "")
	if main and st:
		if o == "slow" and st.fleeing and _died.is_empty(): _stood += 1.0 / 60.0
		if st.hunt.dying and not _was_dying: _where = p.global_position
		if _was_dying and not st.hunt.dying and st.hunt.on: _died.append(_where.distance_to(p.global_position))
		_was_dying = st.hunt.dying
		if o == "slow" and st.fleeing and _stood > 3.0 and _stood < 14.0 and not p.frozen:
			_stood += 1.0 / 60.0
			idle = 0.0
			press("fwd", false)
			await physics_frame
			return
	await super()
	if over: _judge()
var _stood := 0.0
func heed() -> String:
	var o: String = opt.get("odd", "")
	if _died.size() < 2 and o == "rush": return ""
	if _died.size() < 2 and o == "bare" and st.hunt.advice() in ["cover", "uncover"]: return "stand"
	return super()
var _judged := false
func _judge() -> void:
	if _judged: return
	_judged = true
	var o: String = opt.get("odd", "")
	if o in ["rush", "bare"]:
		ok(_died.size() >= 1, "%s in %s: caught %d times and still came through" % [o, opt.from, _died.size()])
		ok(_died.all(func(d): return d < 16.0), "and never thrown back far %s" % str(_died.map(func(d): return roundi(d))))
	else: ok(_stood >= 3.0, "he stood still while it came, and still came through")
func _entered(s: String) -> void:
	if _prev == opt.from: _judge()
	super(s)
