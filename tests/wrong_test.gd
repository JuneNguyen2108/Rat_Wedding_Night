extends "res://../tests/play_test.gd"
## Whoever takes every wrong way still gets through: all blind drains and loops (c3_letter), all wrong tunnels (c3_village), wrong poles and looking back (c2_field). Chapter 4: wrong eyes, misses, wrong gates, edges, wrong beats.   -- from=c3_letter to=c3_letter
var _did := {}
var _back: Array = []               ## the right way, kept while he is on a wrong one
var _deaths := 0
var _last_room := -1
var _far := 0.0
func _frame() -> void:
	if main and st and p and st.scene == opt.from:
		match st.scene:
			"c3_letter": _drains()
			"c3_village": _tunnels()
			"c2_field": _poles()
			"c4_ask":
				_stared_at()
				_press_all(["eye_a", "eye_b", "eye_c"])
			"c4_gates": _press_all(["gate_0", "gate_2", "gate_5", "gate_7"])
			"c4_throat":
				_stays()
				_edges()
			"c4_field": _rash()
			"c4_name":
				_press_all(["old_bowl", "old_rice", "old_fur"])
				_rash()
		if main.hud.small.text != _said:
			_said = main.hud.small.text
			if _said != "": print("  on the screen: ", _said)
	await super()
	if over: _judge()
func _drains() -> void:
	var d = main.room
	if d == null or d.name != "drain" or not st.fleeing:
		_last_room = -1
		return
	if st.hunt.deaths > _deaths:
		_deaths = st.hunt.deaths
		_last_room = -1
	var w: Dictionary = d.where(p.global_position)
	if w.pipe >= 0 and w["in"] > 2.0: _last_room = -1
	if w.pipe >= 0 and d.pipes[w.pipe].kind not in ["in", "on"]: _did[w.pipe] = maxf(_did.get(w.pipe, 0.0), w["in"])
	if w.room < 0 or w.room == _last_room or p.frozen or st.route.is_empty(): return
	_last_room = w.room
	for i in d.pipes.size():
		var q: Dictionary = d.pipes[i]
		if q.kind in ["in", "on"] or q.a != w.room or _did.has(i): continue
		_did[i] = 0.0
		var r: Array = d.data.rooms[q.a]
		var mid := Vector3((r[0] + r[2]) * 0.5, r[4], -(r[1] + r[3]) * 0.5)
		var P: Array = q.p.slice(0, -1)
		var go := [mid] + P
		P = P.duplicate()
		P.reverse()
		if q.kind != "loop": go.append_array(P)
		st.route = go + [mid] + st.route
		print("wrong pipe %d %s from room %d" % [i, q.kind, q.a])
		break
func _tunnels() -> void:
	if not "tubes" in main.room or st.route.is_empty() or _did.has("warren") or p.global_position.distance_to(Vector3(9.5, 0, -13.0)) > 2.0: return
	_did.warren = 1
	var t: Dictionary = main.room.tubes
	var go: Array = []
	for k in ["long", "round", "south"]:
		var P: Array = t[k].duplicate()
		var at_: Vector3 = go[-1] if not go.is_empty() else p.global_position
		if P[0].distance_to(at_) > P[-1].distance_to(at_): P.reverse()
		if P[0].distance_to(at_) < 6.0: go.append_array(P)
	var b := go.duplicate()
	b.reverse()
	st.route = go + b + st.route
var _said := ""
var _next := 0
var _since := 0.0
func _poles() -> void:
	if not st.lids.touch or p.frozen or st.route.is_empty(): return
	_since += 1.0 / 60.0
	if _since < 2.0 or _next > 4: return
	var traps: Array = range(2, 22).map(func(i): return "pole_%d" % i).filter(func(k): return main.room.thing(k).has("trap"))
	for k in traps:
		if not st._on.has(k) or _did.has(k): continue
		_did[k] = 1
		_next += 1
		_since = -8.0
		st._on[k].call()
		print("wrong pole ", k)
		return
func _press_all(names: Array) -> void:
	_since += 1.0 / 60.0
	if _since < 1.5 or p.frozen or st.busy: return
	for k in names:
		if _did.has(k) or not st._on.has(k): continue
		_did[k] = 1
		_since = -5.0
		st._on[k].call()
		print("wrong: ", k)
		return
func _edges() -> void:                                          # every blind way of the throat, from the room it leaves
	if p.frozen or st.busy or st.route.is_empty(): return
	for k in {"x1": 0, "x2a": 1, "x2b": 1, "x3": 2}:
		var r: int = {"x1": 0, "x2a": 1, "x2b": 1, "x3": 2}[k]
		var c = main.room
		if _did.has(k) or p.global_position.distance_to(c.room_at(r)) > 1.6: continue
		_did[k] = 1
		st.route = [c.room_at(r)] + c.tubes[k]
		print("wrong: ", k)
		return
func _stared_at() -> void:                                      # stands in the open until they see him; then he runs like everybody
	if _did.has("seen") or st.step != "thread" or not st.hunt.on or p.frozen: return
	if st.fleeing:
		_did.seen = 1
		print("wrong: seen")
	elif p.global_position.z < -10.5: p.put(Vector3(1.0, 0.05, -11.2), p.rotation.y)
func _stays() -> void:                                          # taps in the second room and stays there, until what crawls has come
	if _did.has("crawl") and main.hud.small.text == root.get_node("Lang").ui("d_crawl"): _did["caught"] = 1
	if p.frozen or st.busy: return
	if _did.has("crawl") or not st._on.has("answer") or not "tubes" in main.room or p.global_position.distance_to(main.room.room_at(1)) > 1.6: return
	_did.crawl = 1
	st.route.clear()
	st._on.answer.call()
	print("wrong: stays where he tapped")
func _rash() -> void:                                           # presses at the wrong moment, again and again
	_since += 1.0 / 60.0
	if st.step != "answer" or p.frozen or st.busy or _since < 0.45 or _did.size() >= 8: return
	if opt.from == "c4_field" and st.may.is_valid() and st.may.call(): return
	_since = 0.0
	_did[_did.size()] = 1
	main.use()
var _judged := false
func _judge() -> void:
	if _judged: return
	_judged = true
	ok(_did.size() >= {"c3_letter": 9, "c3_village": 1, "c2_field": 4, "c4_ask": 4, "c4_gates": 2, "c4_throat": 6, "c4_field": 4, "c4_name": 8}[opt.from], "%s: tried the wrong ways %s, washed away %d times, and came through" % [opt.from, _did, _deaths])
func _entered(s: String) -> void:
	if _prev == opt.from: _judge()
	super(s)
