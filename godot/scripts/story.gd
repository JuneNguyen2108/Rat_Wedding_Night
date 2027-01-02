class_name Story extends Node
## The prologue, scene after scene. Each scene is one function that waits for the player; Save keeps the scene he has reached.
signal tick(dt: float)
signal entered(scene: String)
const ORDER := ["dream", "wake", "school", "class", "letter", "night", "pack", "station", "bus", "film", "end"]
var main
var scene := ""
var busy := false                  ## something is being shown; E does nothing else
var speaking := false
var held: Node3D                   ## the thing he turns in his hands
var job := Handwork.new()          ## the small job his hands are doing, drawn over the picture
var hunt := Hunt.new()             ## being noticed (Chapters 1 to 3)
var lids := Lids.new()             ## his eyes, which he can shut
var filming := false               ## a small film is running (chapter1.gd, cut)
var pad: StrokePad                 ## the blackboard while he writes on it
var step := ""                     ## what the story waits for, for the tests
var _on := {}
var _skip := false
var _closed := false
var _turn := Vector2.ZERO
var _near := 0.42
var _line := ""
var _lamp: OmniLight3D
var _carry: Node3D

var p: Player: get = _player
var hud: Hud: get = _hud
var phone: Phone: get = _phone
var room: Place: get = _room
func _player() -> Player: return main.player
func _hud() -> Hud: return main.hud
func _phone() -> Phone: return main.phone
func _room() -> Place: return main.room

func _ready() -> void:
	main.hud.add_child(job)
	hunt.main = main
	hunt.process_mode = Node.PROCESS_MODE_PAUSABLE                       # the page over the picture goes on in a pause; they must not
	job.process_mode = Node.PROCESS_MODE_PAUSABLE
	main.hud.add_child(hunt)
	lids.main = main
	lids.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(lids)
	Lang.changed.connect(func(): if speaking: _show_line())
func _process(dt: float) -> void:
	if held:
		held.rotation = held.rotation.lerp(Vector3(_turn.y, _turn.x, 0), minf(1.0, dt * 12))
		held.position.z = lerpf(held.position.z, -_near, minf(1.0, dt * 9))
	tick.emit(dt)
	_nudge(dt)

# ---------- nobody is left standing about ----------
const LATER := ["notice", "marble", "tea", "candy", "calendar", "charger", "reread", "coach1", "coach2"]      ## extras, never hinted at while there is something to do
const STEPS := {"rise": "down", "home": "help_home", "reach": "help_out", "walk": "help_go", "thread": "help_thread", "down": "help_down", "mirror": "to_mirror", "book": "help_book", "search": "help_search", "write": "write", "work": "work", "hold": "hold", "close": "turn", "rail": "h_rail", "shut": "h_eyes", "open": "h_open"}
var fleeing := false                   ## he runs for his life (for the bots)
var verb := ""                         ## what E does when it works anywhere ("answer"): a UI text
var may := Callable()                  ## is this the moment for it? (for the bots)
var aim_at := Vector3.INF              ## and where he should look (for the bots)
var answer_at := -1                     ## of the answers now shown, the right one (for the bots)
var backward := false                  ## he goes with his face to where he came from (for the bots)
var hint := ""                         ## a UI text that says what to do now, when the things themselves do not
var calm_for := 0.0                    ## seconds without anything new while the story waits for him
var _state := ""
func _nudge(dt: float) -> void:
	if scene == "" or not main.playing: return
	var now := "%s %s %s %d %s" % [scene, step, _on.keys(), hud.open_tasks().size(), busy]
	if now != _state or speaking or hud.choosing or main.phone.mine:
		_state = now
		calm_for = 0.0
	calm_for += dt
	if calm_for < 18.0 or hud.tip.text != "" or hud.prompt.text != "": return
	var t := ""
	if hint != "": t = Lang.ui(hint)
	elif STEPS.has(step) and step != "work": t = Lang.ui(STEPS[step])
	else:
		for pass_ in 2:
			for id in _on:
				if t != "" or (id in LATER or id.begins_with("x_")) != (pass_ == 1) or room.thing(id).is_empty(): continue
				t = "%s: %s, %s" % [Lang.ui("hint"), Lang.ui(room.thing(id).verb).to_lower(), Lang.pick(room.thing(id).name)]
	if t == "": return
	hud.tip.text = t
	hud._tip_t = 9.0
	hud._page_t = 9.0
	calm_for = 6.0

# ---------- tools ----------
func order() -> Array: return ORDER          ## chapter1.gd adds its scenes behind these
func run(from: String) -> void:
	for s in order().slice(maxi(0, order().find(from))):
		scene = s
		_say += 1
		speaking = false
		step = ""
		hint = ""
		filming = false
		fleeing = false
		backward = false
		verb = ""
		may = Callable()
		aim_at = Vector3.INF
		answer_at = -1
		for t in _glides: if t.is_valid(): t.kill()
		_glides.clear()
		job.end()
		main.clean()
		_on.clear()
		busy = false
		hud.task([])
		drop_hand()
		if s != "end": Save.reach(s)
		Snd.level = Snd.LEVEL.get(s, 0.0)
		Snd.teller = self
		Snd.score_of(s)
		entered.emit(s)
		await call("_" + s)

var _glides: Array[Tween] = []
## Move a value over time. A new scene ends it.
func glide(o: Object, k: String, v: Variant, seconds: float) -> Tween:
	var t := create_tween()
	t.tween_property(o, k, v, seconds)
	_glides = _glides.filter(func(q): return q.is_valid())
	_glides.append(t)
	return t
func wait(s: float) -> void:
	while s > 0.0: s -= await tick
func until(f: Callable) -> void:
	while not f.call(): await tick

func on(id: String, f: Callable) -> void: _on[id] = f
func off(id: String) -> void:
	_on.erase(id)
	if room: room.cool(id)
func wants(id: String) -> bool: return _on.has(id)
func used(id: String) -> void:
	if busy or speaking or hunt.dying or not _on.has(id): return
	busy = true
	await _on[id].call()
	busy = false
## The same, but it happens by itself after some seconds.
func _use_or(id: String, seconds: float) -> void:
	var hit := [false]
	var t := 0.0
	step = id
	on(id, func(): hit[0] = true)
	while not hit[0] and t < seconds: t += await tick
	off(id)
	step = ""
## Wait until the player uses one thing.
func use(id: String) -> void:
	var hit := [false]
	step = id
	on(id, func(): hit[0] = true)
	while not hit[0]: await tick
	off(id)
	step = ""

func _show_line() -> void:
	hud.who.text = Lang.speaker(_line)
	hud.caption.text = Lang.line(_line)
func skip() -> void: _skip = true
var _say := 0                          ## the newest line; an older one steps back without a word
func say(id: String, by: Person = null) -> void:
	_say += 1
	var me := _say
	speaking = true
	_skip = false
	_line = id
	_show_line()
	var secs := Snd.voice(ProjectSettings.globalize_path("res://").path_join("../voice/%s/%s.mp3" % [Lang.code, id]).simplify_path())
	if secs <= 0.0: secs = 1.5 + Lang.line(id).length() * 0.055
	if is_instance_valid(by): by.talk(secs)
	Snd.duck(true)
	var t := 0.0
	while t < secs and me == _say and not (_skip and t > 0.12): t += await tick
	if me != _say: return
	Snd.hush()
	Snd.duck(false)
	if is_instance_valid(by): by.hush()
	hud.who.text = ""
	hud.caption.text = ""
	speaking = false
	await wait(0.14)
func lines(ids: Array, by := {}) -> void: for i in ids: await say(i, by.get(Lang.lines[i].who.en))
func choose(ids: Array) -> String:
	p.frozen = true
	var n: int = await hud.choose(ids.map(func(i): return Lang.line(i)))
	Save.story.answers[scene + "_" + ids[0]] = ids[n]
	Save.write()
	return ids[n]

## Talk face to face: he stops, they look at each other.
func face(q: Person) -> void:
	p.frozen = true
	q.watch = p
	p.look_to(q.global_position + Vector3.UP * (1.5 if q.pose in ["stand", "cook", "hold", "point"] else 0.95), 0.6)
	await wait(0.45)
func leave() -> void: p.frozen = false

func _item(n: String) -> MeshInstance3D: return Items.make(n)
## Hold a thing up, turn it with the mouse, hear what he thinks, put it away.
func inspect(n: String, ids: Array = [], flip_at := -1, sound := "pick_up") -> void:
	Snd.sfx(sound)
	var was := p.frozen
	p.frozen = true
	p.still = true
	var pivot := Node3D.new()
	var m := _item(n)
	var b := m.get_aabb()
	var thin := b.size.min_axis_index()
	m.basis = Basis(Vector3.RIGHT, PI / 2) if thin == 1 else (Basis(Vector3.UP, PI / 2) if thin == 0 else Basis())
	m.position = -(m.basis * b.get_center())
	pivot.add_child(m)
	m.layers = 1 << 13
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var size: float = (m.basis * b.size).abs()[(m.basis * b.size).abs().max_axis_index()]
	pivot.scale = Vector3.ONE * (0.30 / size)
	_turn = Vector2(-0.12, 0.06)
	_near = 0.34 if Save.touch else 0.47
	pivot.position = Vector3(0, -0.02, -0.9)
	var small := Node3D.new()                                            # everything smaller and nearer: it looks the same, and no curtain or wall comes between
	small.scale = Vector3.ONE * 0.4
	p.cam.add_child(small)
	small.add_child(pivot)
	_lamp = OmniLight3D.new()
	_lamp.light_cull_mask = 1 << 13
	_lamp.light_energy = lerpf(0.75, 0.55, Mood.night) * 0.4
	_lamp.light_color = Color(1.0, 0.95, 0.84)
	_lamp.omni_range = 0.64
	_lamp.position = Vector3(-0.22, 0.25, 0.02)
	small.add_child(_lamp)
	held = pivot
	_closed = false
	hud.need("turn")
	await wait(0.5)
	for i in ids.size():
		if i == flip_at:
			_turn = Vector2(PI - 0.15, 0.05)
			Snd.sfx("paper_small")
			await wait(0.6)
		await say(ids[i])
	step = "close"
	while not _closed: await tick
	step = ""
	hud.met()
	held = null
	var t := create_tween()
	t.tween_property(pivot, "position:y", -0.6, 0.22)
	Snd.sfx("put_down", Vector3.INF, -5)
	await wait(0.24)
	small.queue_free()
	p.still = false
	p.frozen = was
func turn_item(rel: Vector2) -> void: _turn = Vector2(_turn.x + rel.x * 0.008, clampf(_turn.y + rel.y * 0.008, -1.4, 1.4))
func near_item(d: int) -> void: _near = clampf(_near - d * 0.05, 0.24, 0.62)
func close_item() -> void: _closed = true
## He is asked to shut his eyes, or to open them again. After `patience` seconds they do it by themselves.
func shut_eyes(tip := "h_eyes", patience := INF) -> void: await _eyes(true, tip, patience)
func open_eyes(tip := "h_open", patience := INF) -> void: await _eyes(false, tip, patience)
func _eyes(v: bool, tip: String, patience: float) -> void:
	if lids.shut != v:
		hud.need(tip)
		step = "shut" if v else "open"
		var t := 0.0
		while lids.shut != v:
			t += await tick
			if t > patience: lids.put(v)
		step = ""
		hud.met()
	await wait(0.35)


## Work that takes a moment: keep E (or the left button) down.
func hold(seconds: float, sound: String, every := 0.55) -> void:
	p.frozen = true
	hud.bar.visible = true
	hud.bar.value = 0
	hud.need("hold")
	step = "hold"
	var t := 0.0
	var s := 0.0
	while t < seconds:
		var dt: float = await tick
		if not (Input.is_action_pressed("use") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)): continue
		t += dt
		s -= dt
		if s <= 0.0:
			Snd.sfx(sound)
			p.shake(0.05)
			s = every
		hud.bar.value = t / seconds
	step = ""
	hud.met()
	hud.bar.visible = false
	p.frozen = false

## Work done with the hand (handwork.gd): turn, drag, pull, rub or aim. tip = the UI text that explains it.
## on_slip is called when it goes wrong; it never fails for good, it only costs time.
func work(kind: String, opt: Dictionary, sound: String, tip: String, on_slip := Callable()) -> void:
	p.frozen = true
	p.still = true
	hud.need(tip)
	job.begin(kind, opt)
	step = "work"
	var slip := func():
		Snd.sfx(opt.get("bad", "put_down"), Vector3.INF, -4)
		p.shake(0.12)
		if on_slip.is_valid(): on_slip.call()
	job.slipped.connect(slip)
	var heard := 0.0
	while job.done < 1.0:
		await tick
		if absf(job.done - heard) > opt.get("every", 0.14):
			heard = job.done
			Snd.sfx(sound, Vector3.INF, -3)
	job.slipped.disconnect(slip)
	job.end()
	step = ""
	hud.met()
	p.still = false
	p.frozen = false

func carry(n: String) -> void:
	drop_hand()
	_carry = _item(n)
	var b := (_carry as MeshInstance3D).get_aabb()
	p.hand.add_child(_carry)
	_carry.scale = Vector3.ONE * minf(1.0, 0.20 / b.size[b.size.max_axis_index()])
	(_carry as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func drop_hand() -> void:
	if _carry and is_instance_valid(_carry): _carry.queue_free()
	_carry = null

func hide(n: String) -> void:
	room.find(n).visible = false
	for e in room.things: if e.get("nodes", []) == [n]: e.body.collision_layer = 0
func n(k: String) -> Dictionary: return Lang.UI["n_" + k]
func prop(item: String, at: Vector3, yaw: float, id := "", verb := "take") -> MeshInstance3D:
	var m := _item(item)
	room.add_child(m)
	m.position = at
	m.rotation.y = yaw
	if id != "": room.hot(id, (m.transform * m.get_aabb()).grow(0.03), n(id), verb)
	return m
func caption(k: String) -> void: main.say({"text": Lang.UI[k]})
func reach(at: Vector3, r: float) -> void:
	step = "reach"
	goal = at
	while Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length() > r or absf(p.global_position.y - at.y) > 1.2: await tick
	step = ""
var goal := Vector3.ZERO
func phone_free() -> bool: return scene in ["wake", "school", "letter", "station", "bus"] and not busy and not speaking and held == null and phone.lcd.mode not in ["ring", "alarm", "call"] and has_phone and not hud.choosing and p.seat == Vector3.INF
var has_phone := false

# ---------- 1. the dream ----------
## Everything goes by the road behind him: 0 ordinary (it only gets dark), 66 his hands and the world gives way, 140 worse, 226 a blink and he is sober.
const HOME := 226.0
func _dream() -> void:
	has_phone = false
	_alone = false
	_mind = -1.0
	hud.fade(1, 0)
	var lane: Lane = main.open("lane")
	Mood.night = 0.0
	lane.dusk = 1.0
	lane.drizzle.emitting = false
	p.frozen = true
	await _warning()
	Snd.room(0.16, 0.6)
	Snd.beds({"lane_night": 0.55, "lane_drip": 0.5}, 3.0)
	lane.strike_up()
	lane.band_db = -9.0
	lane.children_play()
	_greet(lane)
	hud.fade(0, 3.0)
	await wait(1.0)
	Snd.sfx("kids", Vector3(0, 1, -14), 2)
	await wait(1.4)
	await say("P1_06")
	p.frozen = false
	hud.help("help_move", 9.0)
	step = "walk"
	_slip(lane)
	Snd.sfx("dog", Vector3(-12, 1, -30), -4)
	await until(func(): return lane.far() > 14.0)
	hud.hear("SFX_01", 3.5)
	await until(func(): return lane.far() > 27.0)
	Snd.sfx("kids", Vector3(0, 1, lane.ahead(40)), 2)
	await until(func(): return lane.far() > 52.0)
	Snd.sfx("kids", Vector3(0, 1, lane.ahead(64)), 2)
	# 3. drunk
	await until(func(): return lane.far() > 66.0)
	lane.band_side = "behind"
	lane.drizzle.emitting = true
	await _too_many()
	hud.help("help_run", 7.0)
	Snd.src("heart", p.cam, Vector3.ZERO, -6)
	Snd.music("riser", 6.0)
	_doors(lane)
	_crowd(lane)
	await lines(["P1_15", "P1_16", "P1_01", "P1_18"])
	for q in [[96.0, "P1_04"], [106.0, "P1_19"], [117.0, "P1_07"], [128.0, "P1_20"]]:
		await until(func(): return lane.far() > q[0])
		await say(q[1])
	# 4. worse
	await until(func(): return lane.far() > 140.0)
	lane.band_side = "round"
	lane.follow = true
	Snd.beds({"lane_night": 0.2, "crowd": 0.5}, 4.0)
	await until(func(): return lane.far() > 156.0)
	_ear("P1_02", -1.0)
	await until(func(): return lane.far() > 176.0)
	_ear("P1_03", 1.0)
	await until(func(): return lane.far() > 196.0)
	_ear("P1_02", -1.0)
	await until(func(): return lane.far() > 210.0)
	_ear("P1_03", 1.0)
	await until(func(): return lane.far() > HOME)
	# 5. his eyes shut, and when they open he is sober
	_say += 1
	speaking = false
	hud.who.text = ""
	hud.caption.text = ""
	p.frozen = true
	p.still = true
	var got := []
	await _snap(func(): got.append(_sober(lane)), 0.45)
	var mum: Person = got[0]
	var pot := Snd.src("boil", lane, Vector3(-0.18, 0.9, -43.0), 4, 1.6)
	_stirring(mum)
	await wait(0.5)
	await _two_again(mum)
	await until(func(): return p.global_position.z < -31.0)
	await say("P1_05", mum)
	await until(func(): return p.global_position.z < -40.4)
	Snd.room(0.05, 0.2)
	step = ""
	lane.hot_person("mum", mum, n("mum"), "call")
	await use("mum")
	# 6. something rolls in behind him
	busy = true
	p.frozen = true
	await say("P1_08")
	mum.pose = "stand"
	pot.stop()
	await wait(1.3)
	var guests := _guests(lane)
	var bowl: MeshInstance3D = lane.home.find_child("kt_bowl", true, false)
	bowl.visible = true
	bowl.position = Vector3(0.1, 0.07, 0.2)
	bowl.rotation = Vector3(0, 0, 1.45)
	Snd.sfx("bowl_roll", Vector3(0.1, 0.1, -40.4), 6)
	hud.hear("SFX_17", 2.5)
	glide(bowl, "position", Vector3(0.52, 0.03, -0.75), 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	glide(bowl, "rotation", Vector3(9.0, 0.0, 0.0), 2.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await _turns(func(): return absf(wrapf(p.rotation.y, -PI, PI)) > 2.3, 3.2, Vector3(0, 1.3, -39.0), 0.7)
	Snd.sfx("boom", Vector3.INF, -8)
	await wait(1.9)
	# 7. he turns back to Mum. She has stopped stirring, and her head comes round. Only her head
	Snd.silence(0.02)
	await _turns(func(): return absf(wrapf(p.rotation.y, -PI, PI)) < 0.8, 2.2, mum.global_position + Vector3.UP * 1.3, 1.1)
	p.still = true
	p.look_to(mum.global_position + Vector3.UP * 1.35, 0.6)
	await wait(0.8)
	hud.hear("SFX_18", 1.6)
	lane.fire_low(3.5, 0.30)
	mum.stare_pace = 0.8
	mum.stare = true
	mum.watch = p
	p.zoom(44, 3.6)
	Snd.sfx("unease", Vector3.INF, -4)
	await wait(1.7)
	var breath := Snd.src("breath_run", p.cam, Vector3.ZERO, 0)
	var heart := Snd.src("heart", p.cam, Vector3.ZERO, -4)
	_gasping()
	await wait(2.7)
	# 8. he shuts his eyes. When he opens them she is gone, and nobody stands at the door
	await _snap(func():
		_gasps = false
		mum.queue_free()
		guests.queue_free()
		if p._lens: p._lens.kill()
		p.cam.fov = 62.0
		Snd.beds({"lane_dead": 0.35}, 0.3), 0.5)
	breath.volume_db -= 7.0
	await wait(0.6)
	p.still = false                                             # only his feet do not obey
	step = "search"
	say("P1_26")
	await _hair(lane, [breath, heart])
	step = ""
	busy = false
var _alone := false

func _warning() -> void:
	hud.small.modulate.a = 1.0
	hud.small.text = Lang.ui("warn")
	hud.tip.text = Lang.ui("warn_go")
	hud._tip_t = INF
	var t := 0.0
	while t < 9.0 and not (t > 0.4 and (Input.is_action_just_pressed("use") or Input.is_action_just_pressed("skip") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))): t += await tick
	hud.met()
	glide(hud.small, "modulate:a", 0.0, 0.6)
	await wait(0.8)
	hud.small.text = ""
	hud.small.modulate.a = 1.0

## Five people on the way home. No two are alike, and the last of them does not move.
const GREETERS := [["nb", 8.0, 1.0, "sweep", "P1_10", "P1_24"], ["pas2", 21.0, -1.0, "wave", "P1_11", "P1_25"], ["hen", 35.0, 1.0, "hold", "P1_12", ""], ["pas6", 47.5, -1.0, "stand", "P1_13", ""], ["pas7", 59.8, 1.0, "stand", "P1_14", ""]]
func _greet(lane: Lane) -> void:
	for g in GREETERS:
		var q: Person = lane.neighbour(g[1], g[2]) if g[0] == "nb" else null
		if q == null:
			await until(func(): return not is_instance_valid(lane) or lane.far() > g[1] - 24.0)
			if not is_instance_valid(lane): return
			q = lane.greeter(g[0], g[1], g[2], g[3])
		var last: bool = g[4] == "P1_14"
		q.stare = last
		await until(func(): return not is_instance_valid(lane) or lane.far() > g[1] - (4.6 if last else 3.8))
		if not is_instance_valid(lane) or not is_instance_valid(q): return
		if q.pose == "sweep": q.pose = "stand"
		say(g[4], q)
		if last:
			Snd.sfx("far_drum", q.global_position + Vector3.UP, -4)
			return
		await wait(0.9)
		p.nod()
		if is_instance_valid(q) and q.pose == "wave": q.pose = "stand"
		await until(func(): return not speaking or not is_instance_valid(lane) or lane.far() > g[1] + 6.0)
		if not is_instance_valid(lane): return
		if g[5] != "": await say(g[5])

## A blink: the eyes shut, something changes in the dark, and they open again, not quite at the first try.
func _snap(change: Callable, dark := 0.35) -> void:
	await _lids(1.0, 0.11)
	hud.fade(1, 0)
	change.call()
	await wait(dark)
	hud.fade(0, 0)
	await _lids(0.45, 0.16)
	await _lids(0.80, 0.12)
	await _lids(0.0, 0.32)
## Everything the nightmare did to him is taken back at once.
func _sober(lane: Lane) -> Person:
	_alone = true
	Mood.trip = 0.0
	Mood.night = 0.0
	main.step_lag = 0.0
	p.roll = 0.0
	p.drift = 0.0
	p.cam.fov = 62.0
	Snd.clear()
	Snd.silence(0.02)
	lane.band.clear()
	lane.tide = 0.0
	lane.dusk = 1.0
	lane.open_all()
	var mum := lane.come_home()
	p.rotation.y = 0.0
	p.cam.rotation.x = -0.05
	Snd.room(0.10, 0.4)
	Snd.beds({"lane_dead": 0.5, "cicadas": 0.10}, 0.6)
	Snd.score("duong_ve", 0.45, 5.0, -3.0)                      # the tune his mother hums, over a village with nobody in it
	return mum
var _gasps := false
## His chest heaves; the picture with it.
func _gasping() -> void:
	_gasps = true
	var t := 0.0
	while _gasps and scene == "dream":
		var dt: float = await tick
		t += dt
		p.cam.rotation.x += cos(t * 6.2) * 0.055 * dt * minf(1.0, t)
		p.roll = sin(t * 3.1) * 0.010 * minf(1.0, t)
	p.roll = 0.0

## He looks at his hands: two, as they should be. Then there are more and more, and the world gives way with them.
func _too_many() -> void:
	var calm: bool = Save.settings.calm
	p.frozen = true
	p.still = true
	_mind = 0.0
	var h := Hands.make(p.cam)
	p.look_to(Vector3(p.global_position.x, p.global_position.y + 0.72, p.global_position.z - 1.0), 0.7)
	glide(h, "up", 1.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await wait(1.5)
	Snd.sfx("unease", Vector3.INF, -3)
	_mind = 0.42
	glide(h, "mad", 0.5 if calm else 1.0, 3.0).set_trans(Tween.TRANS_SINE)
	await wait(0.7)
	await say("P1_17")
	p.look_to(Vector3(0.0, p.global_position.y + 1.5, p.global_position.z - 9.0), 0.9)
	glide(h, "up", 0.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await wait(0.9)
	h.queue_free()
	_mind = -1.0
	p.push = Vector2(0, -1)
	await wait(0.8)
	p.push = Vector2.ZERO
	p.frozen = false
	p.still = false
var _mind := -1.0                      ## while he stands still: how far his head goes; -1 the road decides

## Sober. Two hands, five fingers each. Then he sees the light, and her.
func _two_again(mum: Person) -> void:
	p.frozen = true
	p.still = true
	var h := Hands.make(p.cam)
	p.look_to(Vector3(p.global_position.x, p.global_position.y + 0.72, p.global_position.z - 1.0), 1.0)
	glide(h, "up", 1.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await wait(0.9)
	await lines(["P1_21", "P1_22"])
	glide(h, "up", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	p.zoom(26, 1.3)
	await p.look_to(mum.global_position + Vector3.UP * 1.25, 1.1)
	h.queue_free()
	await wait(0.3)
	await say("P1_23")
	p.zoom(62, 0.8)
	p.push = Vector2(0, -1)                                     # and he runs
	await wait(1.4)
	p.push = Vector2.ZERO
	p.frozen = false
	p.still = false
	hud.help("help_run", 5.0)

## His head goes with the road. Never faster than a person can follow.
func _slip(lane: Lane) -> void:
	var t := 0.0
	const WAY := [[0, 0.0], [66, 0.0], [67, 0.24], [100, 0.50], [140, 0.60], [170, 0.82], [205, 1.0], [400, 1.0]]
	while scene == "dream" and not _alone:
		var dt: float = await tick
		if _alone or not is_instance_valid(lane): return
		t += dt
		var d := lane.far()
		if _mind >= 0.0: Mood.trip = move_toward(Mood.trip, _mind, dt * 0.10)
		else: for i in WAY.size() - 1: if d >= WAY[i][0] and d < WAY[i + 1][0]: Mood.trip = move_toward(Mood.trip, remap(d, WAY[i][0], WAY[i + 1][0], WAY[i][1], WAY[i + 1][1]), dt * 0.12)
		var k := Mood.trip
		var drunk := smoothstep(0.2, 0.5, k)
		var gone := smoothstep(0.5, 0.85, k)
		Mood.night = smoothstep(20.0, 120.0, d) * 0.75
		lane.dusk = 1.0 - smoothstep(24.0, 100.0, d)
		lane.tide = smoothstep(90.0, 200.0, d) * 0.75
		lane.band_db = move_toward(lane.band_db, remap(clampf(d, 20, 200), 20, 200, -9.0, 5.0), dt * 3.0)
		main.step_lag = 0.27 * smoothstep(0.08, 0.3, k)
		p.speed_scale = 1.0 - 0.12 * gone
		if not Save.settings.calm: p.roll = deg_to_rad(6.0) * sin(t * 0.55) * drunk
		p.drift = (sin(t * 0.41) + 0.5 * sin(t * 0.93)) * 0.55 * drunk
		if p.seat == Vector3.INF: p.cam.fov = 62.0 + sin(t * 0.6) * 7.0 * gone * (0.3 if Save.settings.calm else 1.0)
		if k > 0.6 and fmod(t, 1.2) < dt and not Save.settings.calm: main.pulse(0.16 + 0.22 * gone)

## A voice at one ear only.
func _ear(id: String, side: float) -> void:
	Snd.sfx("breath_ear", p.cam.global_position + p.cam.global_basis.x * side * 0.5, -4)
	say(id)

func _stirring(mum: Person) -> void:
	while scene == "dream" and is_instance_valid(mum) and mum.pose == "cook":
		Snd.sfx("crockery", mum.global_position + Vector3(0, 0.9, -0.4), -7)
		await wait(randf_range(1.6, 2.8))

func _doors(lane: Lane) -> void:
	_alone = false
	var first := true
	while scene == "dream" and not _alone:
		for d in lane.doors:
			if d.shut or d.z > p.global_position.z or p.global_position.z - d.z > 3.4: continue
			lane.slam(d)
			if first: hud.hear("SFX_03")
			first = false
		await tick

func _crowd(lane: Lane) -> void:
	var kinds := ["vil0", "vil2", "vil4", "vil5"]
	var k := 0
	while scene == "dream" and not _alone:
		var side := (-1.0 if k % 2 else 1.0) * randf_range(0.35, 1.0)
		lane.runner(kinds[k % 4], side, 15.0, randf_range(3.4, 4.6), true, k == 2 or lane.far() > 138.0)
		if k == 1: hud.hear("SFX_02")
		if k % 3 == 1: lane.drop("bowl" if k % 2 else "sandal", Vector3(side, 0.02, p.global_position.z - 5.0))
		k += 1
		await wait(randf_range(1.5, 2.6))

## Wait until he has turned by himself; after a while his head turns without him.
func _turns(f: Callable, patience: float, to: Vector3, seconds: float) -> void:
	var t := 0.0
	while not f.call() and t < patience: t += await tick
	if not f.call(): await p.look_to(to, seconds)

## All of them at the door, looking in. They do not move.
func _guests(lane: Lane) -> Node3D:
	var g := Node3D.new()
	lane.add_child(g)
	for i in 9:
		var q := Person.make(["vil1", "vil3", "vil0", "vil2", "vil4", "vil5", "vil3", "vil1", "vil0"][i])
		g.add_child(q)
		q.position = Vector3([0.0, -0.42, 0.44, -0.18, 0.24, -0.62, 0.66, 0.02, -0.4][i], 0.0, -40.0 + [1.05, 1.25, 1.3, 1.75, 1.8, 1.85, 1.95, 2.3, 2.4][i])
		q.rotation.y = PI
		q.stare = true
		q.watch = p
		q.mask()
	return g

## An empty kitchen. He looks about by himself, and there is nothing; then, where he had just looked, hair hangs in the air.
## The moment he sees it his eyes go up along it, and the face comes down.
func _hair(lane: Lane, noises: Array) -> void:
	var t := 0.0
	var turned := 0.0
	var last := p.rotation.y
	while (turned < 1.5 or t < 2.0) and t < 6.5:
		var dt: float = await tick
		t += dt
		turned += absf(wrapf(p.rotation.y - last, -PI, PI))
		last = p.rotation.y
		if t > 3.5 and turned < 0.5 and hud.tip.text == "": hud.help("help_search", 6.0)
	# behind his back, where there is air for it
	var eye := p.cam.global_position
	var yaw := p.rotation.y + PI
	var space := p.get_world_3d().direct_space_state
	for k in [0.0, 0.5, -0.5, 0.9, -0.9, 1.3, -1.3]:
		var dir := Vector3(0, 0, -1).rotated(Vector3.UP, p.rotation.y + PI + k)
		var free_ := true
		for q in [0.0, 0.45]: if not space.intersect_ray(PhysicsRayQueryParameters3D.create(eye + Vector3.UP * q, eye + Vector3.UP * q + dir * 1.05, 1, [p.get_rid()])).is_empty(): free_ = false
		if free_:
			yaw = p.rotation.y + PI + k
			break
	var rig := Node3D.new()
	lane.add_child(rig)
	rig.position = eye
	rig.rotation.y = yaw
	var hang := Node3D.new()
	rig.add_child(hang)
	hang.position = Vector3(0.0, 0.60, -0.72)
	hang.rotation = Vector3(-0.25, 0, PI)
	var f := Items.make("scare_item")
	hang.add_child(f)
	f.layers = 1 << 13
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := OmniLight3D.new()
	l.light_cull_mask = 1 << 13
	l.light_color = Color(1.0, 0.86, 0.66)
	l.light_energy = 0.55
	l.omni_range = 1.6
	rig.add_child(l)
	l.position = Vector3(0.14, 0.05, -0.10)
	Snd.sfx("breath_ear", rig.to_global(hang.position), -8)
	t = 0.0
	while absf(wrapf(rig.rotation.y - p.rotation.y, -PI, PI)) > 0.40:
		var dt: float = await tick
		t += dt
		hang.rotation.z = PI + sin(t * 0.9) * 0.05
		if t > 3.5 and hud.tip.text == "": hud.help("help_search", 6.0)
		if t > 8.0:                                             # he will not turn: then it comes to him
			hang.position.y = 1.15
			rig.rotation.y = p.rotation.y
			await glide(hang, "position:y", 0.60, 1.6).set_trans(Tween.TRANS_SINE).finished
			break
	# he sees it
	hud.met()
	_say += 1
	speaking = false
	hud.who.text = ""
	hud.caption.text = ""
	p.still = true
	Snd.sfx("in_breath", Vector3.INF, 2)
	if Snd.has("scare_rise"): Snd.sfx("scare_rise")
	await wait(0.22)
	p.look_to(hang.global_position, 0.42)
	await wait(0.44)
	hang.reparent(p.cam)
	l.reparent(p.cam)
	l.position = Vector3(0.14, -0.26, 0.06)
	var big := Snd.has("scare_big")
	if not big: Snd.bend = 9.0
	Snd.sfx("scare_big" if big else "scare")
	p.shake(0.25)          # the face is pale and near: a hard shake here is 9 flashes a second (tools/flashes.py)
	var there := Quaternion.from_euler(Vector3(-0.10, 0, PI))
	glide(hang, "quaternion", there, 0.13)
	glide(hang, "position", Vector3(0.0, -0.012, -0.235), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var palm: MeshInstance3D
	t = 0.0
	while t < 1.05:
		var dt: float = await tick
		t += dt
		f.position = Vector3(sin(t * 91.0) * 0.0008, 0.0, 0.030 * t)      # it trembles and leans in
		f.rotation = Vector3(0.0, sin(t * 9.0) * 0.10, sin(t * 7.0) * 0.09)
		f.scale = Vector3(1.0, 1.0 + 0.16 * t, 1.0)
		if t > 0.62:
			if palm == null:
				palm = Hands.palm(p.cam, true)
				palm.position = Vector3(0.30, -0.42, -0.24)
				palm.rotation.z = -0.6
			palm.material_override.set_shader_parameter("dim", 0.30 * (1.0 - smoothstep(0.88, 1.05, t)))
			hang.position.z = lerpf(hang.position.z, -0.50, minf(1.0, dt * 16.0))      # it makes room for its own hand
			palm.position = palm.position.lerp(Hands.REST, minf(1.0, dt * 13.0))
			palm.rotation.z = lerpf(palm.rotation.z, 0.0, minf(1.0, dt * 13.0))
			l.light_energy = minf(l.light_energy, lerpf(0.55, 0.12, smoothstep(0.55, 0.68, t)) * (1.0 - smoothstep(0.85, 1.05, t)))      # no brighter than the face, or it is a flash
	# the hand lies over his eyes. When he opens them it is his own
	hud.fade(1, 0)
	for o in [hang, l, rig, palm] + noises: if is_instance_valid(o): o.queue_free()
	Snd.bend = 0.0
	Snd.room(0.4, 0.9, 260.0)
	await wait(0.5)

# ---------- 2. waking, the call, the chores ----------
const BUNK := Vector3(-1.95, 1.53, -2.65)
const FLOOR := Vector3(-0.85, 0.02, -1.9)
func _dorm(night: float, letter := false) -> Dorm:
	var d: Dorm = main.open("dorm")
	Mood.night = night
	d.letter_shown = letter
	Mirror.make(d, p.cam, Vector3(16.265, 1.60, 5.30), -PI / 2, 0.66, 0.46)
	p.put(FLOOR, 0.6)
	d.wall(Place.box(10.37, 0, 3.25, 1.9, 2.6, 0.12)).name = "stairs_shut"
	return d
func _stairs_open() -> void: room.get_node("stairs_shut").queue_free()

func _long(pose := "cook") -> Person:
	var l := room.person("long", Vector3(-1.66, 0, 2.42), -PI / 2, pose)
	return l
func _tuan() -> Person:
	var t := room.person("tuan", Vector3(2.02, 1.60, -2.55), PI, "lie")
	t.asleep = true
	t.visible = false                       # the model of the bunk already shows his hair and foot
	return t

func _wake() -> void:
	hud.fade(1, 0)
	var d := _dorm(0.0)
	var l := _long()
	_tuan()
	d.radio.volume_db = -80
	p.sit(BUNK, deg_to_rad(-65), false, 2.2, -0.5)
	# he lies on his back, his own hand over his eyes. All is dark and far off; then somebody calls him
	p.still = true
	p.cam.position.y = 0.17
	p.cam.rotation.x = 1.12
	var palm := Hands.palm(p.cam, false)
	palm.material_override.set_shader_parameter("glow", 0.10)
	main.screen.set_shader_parameter("lids", 1.0)
	Snd.room(0.35, 0.8, 260.0)
	var clock := [0.0]
	var count := func(dt: float): clock[0] += dt
	tick.connect(count)
	var heart := Snd.src("heart", p.cam, Vector3.ZERO, 0)
	await wait(0.5)
	say("P2_18", l)
	await wait(1.1)
	hud.fade(0, 0.05)
	Snd.room(0.28, 0.7, 700.0)
	await _lids(0.60, 0.5)
	await _lids(0.88, 0.25)
	Snd.room(0.18, 0.6, 2600.0)
	await _lids(0.30, 0.45)
	await wait(0.25)
	# the hand comes off, the air comes in, the room is a room again
	Snd.room(d.room_echo, 0.5)
	if Snd.has("wake_gasp"): Snd.sfx("wake_gasp")
	else: Snd.sfx("in_breath", Vector3.INF, 5)
	_lids(0.0, 0.5)
	glide(palm, "position", Vector3(0.20, -0.42, -0.30), 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	glide(palm, "rotation", Vector3(-0.9, 0.2, -0.7), 0.95).set_trans(Tween.TRANS_SINE)
	glide(heart, "volume_db", -60.0, 3.5).tween_callback(heart.queue_free)
	var breath := Snd.src("breath_low", d, BUNK + Vector3(0, 0.6, 0.1), 3)
	breath.pitch_scale = 1.35
	var ebb := glide(breath, "pitch_scale", 1.0, 5.5)
	ebb.parallel().tween_property(breath, "volume_db", breath.volume_db - 9.0, 6.0)
	ebb.tween_property(breath, "volume_db", -60.0, 1.6)
	ebb.tween_callback(breath.queue_free)
	await wait(0.45)
	Snd.sfx("bed_creak", BUNK, 4)
	p.shake(0.35)
	glide(p.cam, "position:y", 0.62, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	glide(p.cam, "rotation:x", -0.38, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await wait(1.0)
	palm.queue_free()
	p.still = false
	await say("P2_15")
	await say("P2_16")
	await say("P2_17")
	await until(func(): return clock[0] > 12.5)
	tick.disconnect(count)
	# the call
	if is_instance_valid(breath): breath.queue_free()
	hud.place_card("c_wake")
	hud.hear("SFX_04", 3.0)
	phone.lcd.title = "HAI"
	phone.lcd.mode = "ring"
	phone.lcd.t = 0
	phone.lcd.battery = 2
	var ring := Snd.src("phone_ring", d, Vector3(-1.75, 1.56, -3.62), 2)
	hide("phone")
	has_phone = true
	phone.raise(true)
	await _use_or("answer", 10.0)                               # and if he only stares at it, the thumb does it by itself
	ring.queue_free()
	Snd.sfx("phone_key")
	phone.lcd.mode = "call"
	phone.lcd.t = 0
	var hiss := Snd.src("phone_line", d, BUNK + Vector3(0.12, 0.7, 0), -14)
	busy = true
	await lines(["P2_01", "P2_02", "P2_03"])
	await say(await choose(["P2_04", "P2_05"]))
	await lines(["P2_06", "P2_07"])
	hiss.volume_db += 5
	Snd.sfx("phone_static", Vector3.INF, -6)
	await wait(1.0)
	hiss.volume_db -= 5
	await lines(["P2_08", "P2_09", "P2_10", "P2_11", "P2_12", "P2_19", "P2_20"])
	hiss.queue_free()
	Snd.sfx("phone_cut")
	phone.lcd.mode = "idle"
	phone.lcd.battery = 1
	await wait(0.5)
	phone.raise(false)
	busy = false
	d._sound(0.0)
	await say("P3_06", l)
	p.frozen = false
	p.can_rise = true
	step = "rise"
	await until(func(): return p.seat == Vector3.INF)
	step = ""
	p.put(FLOOR, 0.6)
	Snd.sfx("bed_creak", BUNK)
	l.watch = p
	hud.task(["TASK_02", "TASK_03", "TASK_04", "TASK_05", "TASK_06"])
	hud.help("help_notes", 8.0)
	_chores(d, l)
	await lines(["P3_01", "P3_02", "P3_03"], {"Long": l})
	await until(func(): return hud.open_tasks().is_empty() and not busy)
	hud.add_task("TASK_29")
	busy = true
	l.watch = p
	await lines(["P3_24", "P3_25", "P3_26"], {"Long": l})
	busy = false
	_stairs_open()
	await reach(Vector3(9.5, -3.7, 9.4), 1.6)
	hud.done("TASK_29")
	Snd.sfx("bag")
	p.frozen = true
	await hud.fade(1, 1.2)

func _found(id: String) -> void:
	_finds.append(id)
	if _finds.size() == 3: hud.done("TASK_05")
var _finds: Array = []

func _chores(d: Dorm, l: Person) -> void:
	var by := {"Long": l, "Tuấn": d.people.tuan}
	_finds = []
	# --- the socket
	d.hot_node("ext", ["extension_2"], n("ext"), "use", 0.06)
	on("ext", func():
		if l.pose == "cook": l.turn(-PI / 2 + 1.6)
		await say("P3_07")
		await lines(["P3_08", "P3_09"], by)
		Snd.sfx("plug_in", Vector3(0.92, 0.05, -2.28))
		await wait(0.12)
		Snd.sfx("spark", Vector3(0.92, 0.05, -2.28), 3)
		d.burst(Vector3(0.92, 0.06, -2.28), Color(1.0, 0.85, 0.35), 34, 2.4, 0.014, 0.45)
		var flash := d.lamp(Vector3(0.92, 0.3, -2.28), Color(0.7, 0.85, 1.0), 5.0, 3.0)
		p.shake(0.5)
		await wait(0.09)
		flash.queue_free()
		Snd.sfx("power_trip", Vector3(-2.22, 2.0, 3.9))
		d.power = false
		d._sound(0.0)
		for a in d.get_children(): if a is AudioStreamPlayer3D and a.stream == Snd.stream("fan_ceiling"): a.stream_paused = true
		await wait(1.0)
		await say("P3_10", l)
		off("ext")
		d.hot_node("fuse", ["fuse_box"], n("fuse"), "use", 0.05))
	on("fuse", func():
		Snd.sfx("switch", Vector3(-2.22, 2.0, 3.9), 5)
		await wait(0.25)
		d.power = true
		d._sound(0.0)
		for a in d.get_children(): if a is AudioStreamPlayer3D: a.stream_paused = false
		Snd.sfx("fan_start", Vector3(0.1, 2.9, -2.25), -4)
		off("fuse")
		await say("P3_11")
		d.hot_node("plug", ["extension_2"], n("ext"), "use", 0.06))
	on("plug", func():
		off("plug")
		carry("charger_item")
		p.look_to(Vector3(0.92, 0.06, -2.28), 0.5)
		p.zoom(38, 0.6)
		await work("aim", {}, "plug_in", "w_plug")
		p.zoom(62, 0.5)
		drop_hand()
		phone.lcd.battery = 3
		Snd.sfx("phone_key")
		hud.done("TASK_02"))
	# --- the fan
	const fan := "fan_cage"
	var blades := d.find("fan_blades")
	var cage := d.find(fan)
	var straight := blades.transform
	_bend_blades(blades, straight, 1.0)
	d.hot_node("fan", [fan], n("fan"), "use")
	var got := [false]
	var said_note := [false]
	on("fan", func():
		if not got[0]:
			p.look_to(d.at(fan), 0.4)
			Snd.sfx("paper_small", d.at(fan), -4)
			if not said_note[0]: await say("P3_28")
			said_note[0] = true
			Snd.sfx("fan_blade", d.at(fan))
			await say("P3_12")
			caption("need_screw")
			if d.thing("driver").is_empty(): d.hot_node("driver", ["screwdriver"], n("driver"), "take")
			return
		off("fan")
		drop_hand()
		p.look_to(d.at(fan) + Vector3.DOWN * 0.035, 0.5)
		p.zoom(36, 0.7)
		await work("turn", {"way": -1.0, "turns": 2.0}, "screw_turn", "w_open")
		p.frozen = true
		# the cage comes off and leans beside it
		var home := cage.position
		var turned := cage.rotation
		var side := p.cam.global_basis.x
		var out := (p.cam.global_position - cage.global_position).normalized()
		Snd.sfx("fan_blade", d.at(fan))
		glide(cage, "position", home + out * 0.14, 0.45).set_trans(Tween.TRANS_SINE)
		await wait(0.45)
		glide(cage, "position", home + side * 0.42 + out * 0.06 + Vector3.DOWN * 0.155, 0.5).set_trans(Tween.TRANS_SINE)
		glide(cage, "rotation", turned + Vector3(0.0, -0.7, 0.25), 0.5)
		await wait(0.55)
		Snd.sfx("put_down", d.at(fan))
		var straighten := func(_dt: float): if job.on and job.kind == "drag": _bend_blades(blades, straight, 1.0 - job.done)
		tick.connect(straighten)
		await work("drag", {"paths": [Vector2.RIGHT, Vector2.DOWN]}, "wire_bend", "w_bend")
		tick.disconnect(straighten)
		_bend_blades(blades, straight, 0.0)
		p.frozen = true
		await wait(0.3)
		glide(cage, "position", home + out * 0.14, 0.5).set_trans(Tween.TRANS_SINE)
		glide(cage, "rotation", turned, 0.5)
		await wait(0.5)
		glide(cage, "position", home, 0.3).set_trans(Tween.TRANS_SINE)
		await wait(0.3)
		Snd.sfx("fan_blade", d.at("fan_cage"))
		await work("turn", {"way": 1.0, "turns": 2.0}, "screw_turn", "w_shut")
		p.zoom(62, 0.8)
		d.hot_node("fankey", ["fan_base"], n("fankey"), "press"))
	on("fankey", func():                                        # one of the piano keys at its foot
		off("fankey")
		p.frozen = true
		p.look_to(d.at(fan) + Vector3.DOWN * 0.12, 0.4)
		p.zoom(46, 0.6)
		Snd.sfx("switch", d.at("fan_base"), 3)
		await wait(0.35)
		await _cough(d, blades, d.at(fan))
		Snd.src("fan_table", d, d.at(fan), -4, 1.0)
		_spin(d)
		p.zoom(62, 0.8)
		p.frozen = false
		hud.done("TASK_03")
		await say("P3_13", l)
		await say("P3_14"))
	on("driver", func():
		got[0] = true
		off("driver")
		hide("screwdriver")
		Snd.sfx("pick_up")
		carry("screwdriver_item"))
	# --- three things lost in one room
	d.hot_node("tuan", ["tuan_blanket"], n("tuan"), "take", 0.05)
	on("tuan", func():
		off("tuan")
		await lines(["P3_17", "P3_19"], by)
		var slips := [0]
		var under: AABB = d.find("tuan_blanket").global_transform * d.find("tuan_blanket").get_aabb()
		var edge := Vector3(under.position.x + 0.12, under.position.y + 0.035, d.at("tuan_blanket").z)
		var vo := prop("notebook_item", edge, 0.2)                  # it comes out from under him as he pulls
		var slide := func(_dt: float): if job.on: vo.position.x = edge.x - 0.20 * job.done
		tick.connect(slide)
		p.look_to(edge + Vector3(-0.05, 0.05, 0.0), 0.4)
		p.zoom(44, 0.6)
		await work("pull", {"paths": [Vector2.DOWN], "bad": "snort"}, "cloth", "w_pull", func():
			slips[0] += 1
			if slips[0] <= 2: say(["P3_29", "P3_30"][slips[0] - 1], d.people.tuan))
		tick.disconnect(slide)
		vo.queue_free()
		p.zoom(62, 0.5)
		Snd.sfx("snort", Vector3(2.05, 1.7, -3.2), -4)
		await say("P3_18", d.people.tuan)
		await inspect("notebook_item", [], -1, "page")
		_found("notebook")
		await lines(["P3_31", "P3_32", "P3_33"], by))
	var book := prop("textbook_item", Vector3(-2.29, 0.80, 2.54), 0.12)
	book.position.y = 0.81 - book.get_aabb().size.y
	d.hot_node("book", ["noodle_pot"], n("book"), "take", 0.05)
	on("book", func():
		off("book")
		await face(l)
		await say("P3_04")
		await say("P3_05", l)
		Snd.sfx("crockery", Vector3(-2.29, 0.88, 2.54))
		book.queue_free()
		await inspect("textbook_item", [], -1, "page")
		leave()
		_found("textbook"))
	d.hot_node("card", ["noodle_box"], n("card"), "take", 0.03)
	on("card", func():
		off("card")
		Snd.sfx("paper_small", d.at("noodle_box"))
		await inspect("card_item", ["P3_20"], -1, "pick_up")
		await say("P3_21", l)
		_found("card"))
	# --- the wash room
	d.hot("wash", Place.box(15.5, 0.55, 5.72, 1.0, 0.5, 0.6), n("wash"), "use")
	on("wash", func():
		off("wash")
		p.frozen = true
		Snd.sfx("tap_open", Vector3(15.5, 0.9, 5.8))
		p.look_to(Vector3(15.6, 0.8, 5.8), 0.5)
		await wait(0.7)
		hud.hear("SFX_16")
		Snd.sfx("pipes", Vector3(15.5, 1.2, 5.9), 2)
		await say("P3_15")
		await wait(1.2)
		var run := Snd.src("tap_run", d, Vector3(15.5, 0.8, 5.8), 2, 1.4)
		var jet := d.particles(Color(0.80, 0.88, 0.92, 0.75), 46, 0.32, Vector3(15.55, 1.02, 5.86), Vector3(0.012, 0.01, 0.012), 0.022)
		jet.gravity = Vector3(0, -9, 0)
		await wait(0.9)
		_each(3, func(_i: int):
			Snd.sfx("splash")
			d.burst(p.cam.global_position - p.cam.global_basis.z * 0.35 + Vector3.DOWN * 0.15, Color(0.85, 0.92, 0.95, 0.8), 30, 1.3, 0.016, 0.5)
			p.shake(0.12)
			main.wet(1.0))
		await work("drag", {"paths": [Vector2.UP, Vector2.UP, Vector2.UP], "every": 9.0}, "splash", "w_wash")
		p.frozen = true
		await wait(0.7)
		run.queue_free()
		jet.queue_free()
		Snd.sfx("tap_open", Vector3(15.5, 0.9, 5.8), -3)
		await p.look_to(Vector3(16.26, 1.60, 5.30), 1.2)
		p.zoom(40, 1.2)
		await wait(0.8)
		await say("P3_16")
		p.zoom(62, 0.7)
		p.frozen = false
		hud.done("TASK_04"))
	# --- the shirt
	d.hot_node("polo", ["uniform_polo"], n("polo"), "wear")
	on("polo", func():
		off("polo")
		hide("uniform_polo")
		p.frozen = true
		Snd.sfx("cloth")
		await hud.fade(1, 0.35)
		await wait(0.35)
		Snd.sfx("cloth")
		await hud.fade(0, 0.5)
		await say("P3_23")
		p.frozen = false
		hud.done("TASK_06"))
	# --- not on any list
	d.hot_node("marble", ["marble"], n("marble"), "take", 0.05)
	on("marble", func():
		off("marble")
		await inspect("marble_item", ["P3_22"])
		Snd.sfx("mouse", Vector3(-2.3, 0.05, 1.2), -8))
	# leaving too early
	await _too_soon()
## Something at the end of every stroke, fold or handful of the work he is about to do.
func _each(parts: int, f: Callable) -> void:
	await until(func(): return job.on)
	for i in parts:
		await until(func(): return not job.on or job.done >= (i + 1.0) / parts - 0.002)
		f.call(i)
## The blades stand askew by v (1: as he finds them).
func _bend_blades(b: MeshInstance3D, straight: Transform3D, v: float) -> void:
	b.transform = straight * Transform3D(Basis(Dorm.FAN_AXIS.cross(Vector3.UP).normalized(), 0.20 * v), Vector3.ZERO)
## It does not want to, it does not want to, and then it runs.
func _cough(d: Dorm, b: MeshInstance3D, at: Vector3) -> void:
	b.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var s := 0.0
	for q in [[0.55, 9.0], [0.35, 0.0], [0.45, 12.0], [0.30, 2.0]]:
		Snd.sfx("fan_blade" if q[1] < 5.0 else "fan_start", at, -2)
		if q[1] < 5.0: p.shake(0.08)
		var t := 0.0
		while t < q[0]:
			var dt: float = await tick
			if not is_instance_valid(b): return
			t += dt
			s = move_toward(s, q[1], dt * 40.0)
			b.rotate_object_local(Dorm.FAN_AXIS, s * dt)
	Snd.sfx("fan_start", at)
func _too_soon() -> void:
	while scene == "wake" and not hud.open_tasks().is_empty():
		if p.global_position.x > 9.5 and p.global_position.x < 11.2 and p.global_position.z < 3.9 and not speaking and not busy:
			await say("P3_27")
			await until(func(): return p.global_position.z > 4.4)
		await tick

func _spin(d: Dorm) -> void:
	var b := d.find("fan_blades")                  # its origin is the hub
	b.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var s := 0.0
	while is_instance_valid(b) and scene == "wake":
		var dt: float = await tick
		if not is_instance_valid(b): return
		s = minf(24.0, s + dt * 7.0)
		b.rotate_object_local(Dorm.FAN_AXIS, (s if d.power else 0.0) * dt)

# ---------- 3. the yard ----------
func _school() -> void:
	hud.fade(1, 0)
	var d: School = main.open("school")
	has_phone = true
	hud.place_card("c_school")
	hud.fade(0, 1.4)
	p.frozen = false
	hud.task(["TASK_16"])
	var thom: Person = d.people.thom
	var hanh: Person = d.people.hanh
	var talked := [false, false]
	await wait(1.2)
	hanh.pose = "wave"
	hanh.watch = p
	await say("P4_12", hanh)
	hanh.pose = "tea"
	d.hot_person("thom", thom, n("thom"))
	d.hot_person("hanh", hanh, n("hanh"))
	d.hot_node("notice", ["notice_board"], {"vi": "tờ giấy ghim lệch", "en": "crooked notice"}, "read", 0.03)["front"] = (d.find("notice_board").global_basis * Vector3(0, 0, 1)).normalized()
	on("notice", func():
		off("notice")
		Snd.sfx("paper_small", d.at("notice_board"))
		await say("P4_20"))
	on("thom", func():
		off("thom")
		await face(thom)
		await say("P4_01", thom)
		await say("P4_07", thom)
		var a := await choose(["P4_08", "P4_09"])
		await say(a)
		await say("P4_10" if a == "P4_08" else "P4_11", thom)
		Snd.sfx("tea_pour", d.at("tea_glass_hot"))
		await wait(1.0)
		d.hot_node("tea", ["tea_glass_hot"], n("tea"), "take", 0.05)
		leave()
		talked[0] = true)
	on("tea", func():
		off("tea")
		d.find("tea_glass_hot").visible = false
		Snd.sfx("tea_glass")
		p.frozen = true
		p.look_to(thom.global_position + Vector3.UP * 1.0, 0.5)
		await wait(0.5)
		Snd.sfx("sip")
		main.warm()
		await wait(1.6)
		Snd.sfx("tea_glass", d.at("tea_glass_hot"))
		d.find("tea_glass_hot").visible = true
		await lines(["P4_15", "P4_16", "P4_17"], {"Mrs Thơm": thom})
		p.frozen = false)
	on("hanh", func():
		off("hanh")
		await face(hanh)
		await lines(["P4_02", "P4_03", "P4_04"], {"Hạnh": hanh})
		await say(await choose(["P4_05", "P4_06"]))
		await wait(0.7)
		hanh.watch = null
		await say("P4_13", hanh)
		hanh.watch = p
		d.hot_node("candy", ["peanut_candy"], n("candy"), "take", 0.05)
		leave()
		talked[1] = true)
	on("candy", func():
		off("candy")
		hide("peanut_candy")
		Snd.sfx("paper_small")
		await lines(["P4_18", "P4_19"], {"Hạnh": hanh}))
	await until(func(): return talked[0] and talked[1] and not busy)
	hud.done("TASK_16")
	await wait(1.4)
	# the drum
	var drum := d.at("school_drum")
	hud.hear("SFX_12", 3.0)
	Snd.sfx("near_drum", drum, 8)
	p.shake(0.5)
	main.pulse(0.5)
	await wait(1.0)
	Snd.sfx("near_drum", drum, 5)
	await wait(0.9)
	await say("P4_14")
	hud.add_task("TASK_17")
	hanh.pose = "stand"
	_go_in(hanh, d)
	d.hot("class", Place.box(-2.1, 0.2, -21.0, 1.2, 2.2, 0.4), n("class"), "open")
	await use("class")
	d.class_door(95, 1.1, true)
	_step_in()
	await reach(Vector3(-2.1, 0.16, -22.1), 0.55)
	hud.met()
	hud.done("TASK_17")
	p.frozen = true
	await hud.fade(1, 0.9)
## He opened the door and stays outside: after 12 s a line says what to do.
func _step_in() -> void:
	await wait(12.0)
	if scene == "school" and step == "reach": hud.need("help_go")
## Hạnh goes in first and leaves the door ajar, unless he has already opened it wide.
func _go_in(h: Person, d: School) -> void:
	await h.go([Vector3(3.2, 0, -7.4), Vector3(-1.0, 0, -16.6), Vector3(-2.0, 0.15, -19.9)], 1.5)
	if not is_instance_valid(d) or not is_instance_valid(h): return
	if d.shut(): d.class_door(80, 0.7)
	await h.go([Vector3(-2.0, 0.16, -21.4), Vector3(-1.6, 0.16, -23.4)], 1.3)
	if not is_instance_valid(d) or not is_instance_valid(h) or not d.shut(): return
	d.class_door(15, 1.2)
	await wait(1.2)
	if is_instance_valid(h) and is_instance_valid(d) and d.shut(): h.visible = false

# ---------- 4. the class ----------
const SEAT := Vector3(1.05, 0.60, -2.20)
func _class() -> void:
	hud.fade(1, 0)
	var d: Classroom = main.open("classroom")
	var v: Person = d.people.van
	v.watch = p
	hud.place_card("c_class")
	hud.fade(0, 1.2)
	p.frozen = false
	hud.task(["TASK_18"])
	await wait(0.6)
	say("P5_12", v)
	d.hot("seat", Place.box(1.05, 0.35, -2.25, 0.9, 0.6, 0.6), n("seat"), "sit")
	await until(func(): return not speaking)
	await use("seat")
	Snd.sfx("chair")
	hud.done("TASK_18")
	p.sit(SEAT, 0.0, false, 2.1, 0.0)
	d.people.hanh.watch = v
	_shy(d, v)
	_reading(d)
	await wait(0.8)
	await say("P5_28", v)
	for i in 4:
		await _heading(d, v, i)
		if i == 0: hud.help("help_book", 9.0)
		await _open_at(d, i + 1)
		v.pose = "point" if i % 2 == 0 else "stand"
		await say("P5_0%d" % (i + 1), v)
		if i == 2: await say("P5_27", v)
		await wait(1.2)                                          # room for a whisper
		await _quiet()
	busy = true
	v.pose = "stand"
	v.watch = p
	hud.task(["TASK_19"])
	await say("P5_05", v)
	busy = false
	p.stand(Vector3(0.25, 0.02, -2.4))
	p.frozen = false
	d.hot("board", Place.box(1.55, 0.9, -8.8, 2.0, 1.5, 0.35), n("board"), "take")
	await use("board")
	# writing
	busy = true
	p.frozen = true
	p.put(Vector3(1.55, 0.18, -7.42), 0.0, 0.0)
	p.look_to(Vector3(1.55, 1.64, -8.79), 0.5)
	p.zoom(60, 0.6)                                            # the whole paper of the pad must be in a 4:3 picture
	Snd.sfx("chalk", Vector3(1.55, 1.6, -8.7), -6)
	d.pad.stroke.connect(func(): d.burst(_on_board(d.pad.hand), Color(0.95, 0.95, 0.9), 7, 0.25, 0.012, 0.7, -1.2))
	var back := 0                                                # how often she has sent him back: twice, then she gives in
	var tries := [0, 0]
	var worst := 1.0
	for c in 2:
		while true:
			await _copy(d, c)
			var m := d.pad.mark(c)
			var bad := m < StrokePad.BAD
			if not bad or back >= 2:
				worst = minf(worst, m)
				if c == 0 or bad: await _judged("P5_25" if bad and c == 0 else ("P5_26" if bad else ("P5_20" if m < 0.68 else "P5_19")), v, c == 0)
				break
			await _judged([["P5_21", "P5_22"], ["P5_23", "P5_24"]][c][tries[c]], v, true)
			tries[c] += 1
			back += 1
			await _rub_out(d, c)
	pad = null
	p.still = false
	hud.met()
	hud.done("TASK_19")
	p.zoom(62, 0.8)
	await wait(0.6)
	await face(v)
	if worst > StrokePad.NEAT and back == 0:
		await say("P5_16", v)
		await say("P5_17")
	elif worst > 0.68:
		await say("P5_13", v)
		await say("P5_14")
	elif d.pad.mark(1) >= StrokePad.BAD: await say("P5_18", v)
	await hud.fade(1, 0.35)
	p.sit(SEAT, 0.0, false, 2.1, 0.0)
	await wait(0.3)
	await hud.fade(0, 0.4)
	hud.task([])
	# the print: a chart out of its case on the wall
	v.position = Vector3(-1.45, 0.16, -8.25)
	v.pose = "reach"
	v.face_to(d.at("lesson_print"), 0.1)
	d.heading(4)
	p.look_to(Vector3(-2.5, 1.75, -8.8), 0.9)
	Snd.sfx("unfold", Vector3(-2.6, 2.2, -8.8), 3)
	glide(d, "chart", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	await wait(1.2)
	v.pose = "stand"
	v.face_to(p.global_position, 0.6)
	p.zoom(40, 2.5)
	await say("P5_06", v)
	var a := await choose(["P5_07", "P5_08", "P5_09"])
	await say(a)
	p.zoom(62, 1.0)
	await say("P5_10", v)
	await say("P5_11", v)
	# for one second, and nobody says a word about it
	p.look_to(d.at("lesson_print"), 0.8)
	p.still = true
	p.zoom(30, 2.2)
	await wait(1.0)
	Snd.beds({"classroom": 0.02}, 0.15)
	d.fans = 0.1
	d.cat(true)
	await wait(1.15)
	d.cat(false)
	d.fans = 1.0
	Snd.beds({"classroom": 1.0}, 0.3)
	await wait(0.4)
	p.still = false
	p.zoom(62, 0.8)
	await wait(1.0)
	Snd.sfx("near_drum", Vector3(6, 1.5, -20), -6)
	await say("P5_15", v)
	await hud.fade(1, 1.4)

## She turns to the board and writes the next heading.
func _heading(d: Classroom, v: Person, i: int) -> void:
	v.watch = null
	v.pose = "point"
	v.turn(PI - 0.7, 0.4)
	await wait(0.45)
	for k in 3:
		Snd.sfx("chalk", Vector3(-0.6, 1.7, -8.7), -1)
		if k == 1: d.heading(i)
		await wait(0.42)
	v.turn(0.35, 0.5)
	v.pose = "stand"
	v.watch = p
	await wait(0.5)
## He turns the page himself; if he sits and dreams, his hand does it after a while.
func _open_at(d: Classroom, n_: int) -> void:
	d.hot("book", Place.box(Classroom.BOOK.x, Classroom.BOOK.y - 0.03, Classroom.BOOK.z, 0.36, 0.09, 0.25), n("textbook"), "flip")
	var hit := [false]
	on("book", func(): hit[0] = true)
	step = "book"
	var t := 0.0
	while not hit[0] and t < 12.0:
		var dt: float = await tick
		if not speaking and not _aside: t += dt
	off("book")
	step = ""
	hud.met()
	await _quiet()
	await d.turn_page(n_)
## While he sits: his eyes go nearer to the page he looks at.
func _reading(d: Classroom) -> void:
	var near := false
	while scene == "class" and is_instance_valid(d) and not busy and p.seat != Vector3.INF:
		var a := (-p.cam.global_basis.z).angle_to(Classroom.BOOK - p.cam.global_position)
		if near != (a < (0.34 if near else 0.22)):
			near = not near
			p.zoom(27 if near else 62, 0.7)
		await tick

## Hạnh, on the same bench. Look at her long enough and she looks back, goes red, and says so.
const SHY := [["P5_30"], ["P5_31"], ["P5_32", "P5_33", "P5_34"], ["P5_35"], ["P5_36", "P5_37"]]
var _aside := false                    ## a whisper is going on: the lesson waits for it
func _quiet() -> void: while _aside: await tick
func _shy(d: Classroom, v: Person) -> void:
	var h: Person = d.people.hanh
	var by := {"Hạnh": h, Lang.lines["P5_36"].who.en: v}
	var t := 0.0
	var red := 0.0
	var told := 0
	var rest := 0.0
	var turned := false
	while scene == "class" and is_instance_valid(h):
		var dt: float = await tick
		if not is_instance_valid(h): return
		var eyes: Vector3 = h.parts.head.global_position + Vector3.UP * 0.10
		var on_her := p.seat != Vector3.INF and not p.still and (-p.cam.global_basis.z).angle_to(eyes - p.cam.global_position) < 0.42
		t = minf(t + dt, 3.0) if on_her else maxf(0.0, t - dt * 1.6)
		rest -= dt
		if turned != (t > (0.2 if turned else 0.9)):
			turned = not turned
			h.watch = p if turned else v
			glide(h.parts.torso, "rotation:y", 0.55 if turned else 0.0, 0.8).set_trans(Tween.TRANS_SINE)
		red = move_toward(red, 1.0 if turned else 0.0, dt * (0.45 if turned else 0.15))
		h.blush(red)
		if t < 1.9 or rest > 0.0 or busy or speaking or _aside or told >= SHY.size(): continue
		_aside = true
		for i in SHY[told]:
			if i == "P5_36": v.watch = p
			await say(i, by.get(Lang.lines[i].who.en))
			if not is_instance_valid(h): break
		told += 1
		rest = 2.5
		_aside = false

## A place on the board, from the paper of the pad.
func _on_board(q: Vector2) -> Vector3:
	var u := q / Classroom.PAD - Vector2(0.5, 0.5)
	return Vector3(1.55 + u.x * 1.9, 1.64 - u.y * 1.9 * Classroom.PAD.y / Classroom.PAD.x, -8.76)
func _to_board() -> void:
	p.look_to(Vector3(1.55, 1.64, -8.79), 0.45)
	await wait(0.45)
	p.still = true
## He writes one character.
func _copy(d: Classroom, c: int) -> void:
	d.pad.write(c)
	pad = d.pad
	p.still = true
	hud.need("write")
	step = "write"
	var last := pad.way()
	var scratch: Node = null
	while pad.on:
		await tick
		if absf(pad.way() - last) > 0.2 and (scratch == null or not is_instance_valid(scratch) or not scratch.playing): scratch = Snd.sfx("chalk", Vector3(1.55, 1.6, -8.7), -2)
		last = pad.way()
	step = ""
	pad = null
	hud.met()
	await wait(0.35)
## She looks at it and says what she thinks.
func _judged(id: String, v: Person, again: bool) -> void:
	p.still = false
	v.pose = "stand"
	p.look_to(v.global_position + Vector3.UP * 1.5, 0.5)
	await wait(0.45)
	await say(id, v)
	if again: await _to_board()
## He rubs it out himself.
func _rub_out(d: Classroom, c: int) -> void:
	d.pad.wipe(c)
	pad = d.pad
	hud.need("w_wipe")
	step = "wipe"
	var last := pad.way()
	var gone := 0.0
	var cloth: Node = null
	while pad.on:
		await tick
		var by := pad.way() - last
		last = pad.way()
		if by <= 0.05 or not pad.on: continue
		gone += by
		if cloth == null or not is_instance_valid(cloth) or not cloth.playing: cloth = Snd.sfx("cloth", Vector3(1.55, 1.6, -8.7), 1, 1.15)
		if gone > 26.0:
			gone = 0.0
			d.burst(_on_board(pad.hand) + Vector3(0, -0.06, 0.02), Color(0.92, 0.92, 0.87), 9, 0.22, 0.013, 1.1, -0.7)
	step = ""
	pad = null
	hud.met()
	await wait(0.3)

# ---------- 5. the letter ----------
func _letter() -> void:
	hud.fade(1, 0)
	var d := _dorm(0.42, true)
	_stairs_open()
	d.radio.volume_db = -80
	has_phone = true
	phone.lcd.clock = "19:40"
	phone.lcd.battery = 3
	p.put(Vector3(0, 0.02, 3.2), 0.0)
	Snd.music("unease", 6.0)
	hud.place_card("c_letter")
	hud.fade(0, 1.6)
	p.frozen = false
	hud.task(["TASK_20"])
	prop("note_item", Vector3(0.38, 0.785, -3.40), 0.2)
	d.hot("note", Place.box(0.38, 0.74, -3.40, 0.34, 0.10, 0.28), n("note"), "read")
	await use("note")
	busy = true
	await inspect("note_item", ["P6_12"], -1, "paper_small")
	busy = false
	hud.done("TASK_20")
	hud.add_task("TASK_08")
	d.hot_node("letter", ["letter"], n("letter"), "take", 0.08)
	await use("letter")
	busy = true
	d.letter_shown = false
	hud.hear("SFX_05", 5.0)
	await inspect("envelope_item", ["P6_13", "P6_14"], 1, "envelope")
	Snd.sfx("envelope")
	await wait(0.6)
	Snd.music("letter", 2.0)
	await inspect("letter_item", ["P6_02", "P6_03", "P6_04", "P6_05", "P6_06", "P6_07"], -1, "unfold")
	await say("P6_08")
	busy = false
	hud.done("TASK_08")
	hud.add_task("TASK_21")
	hud.add_task("TASK_22")
	Snd.music("unease", 5.0)
	var g := d.person("guard", Vector3(6.80, -3.28, 3.60), 0.0, "sit")
	var desk := OmniLight3D.new()                     # his desk lamp
	desk.light_color = Color(1.0, 0.82, 0.55)
	desk.light_energy = 0.55
	desk.omni_range = 1.6
	desk.position = Vector3(6.55, -2.15, 3.95)
	d.add_child(desk)
	g.watch = p
	d.hot("guard", Place.box(6.92, -2.55, 3.95, 0.9, 1.0, 0.8), n("guard"), "talk")
	d.hot_node("calendar", ["calendar"], n("calendar"), "look", 0.02)
	on("calendar", func():
		off("calendar")
		p.look_to(d.at("calendar"), 0.5)
		Snd.sfx("page", d.at("calendar"))
		await wait(0.4)
		await say("P6_15"))
	on("guard", func():
		off("guard")
		p.frozen = true
		p.look_to(Vector3(6.92, -2.25, 3.6), 0.5)
		await lines(["P6_10", "P6_01", "P6_18", "P6_11"], {"Guard": g})
		hud.done("TASK_21")
		Snd.sfx("mouse", Vector3(9.5, -3.3, 2.0), -4)
		p.frozen = false)
	await until(func(): return "TASK_21" not in hud.open_tasks() and not busy)
	step = "home"
	hud.help("help_home", 9.0)
	await until(func(): return d.place == "room204" and p.is_on_floor() and not busy)
	step = ""
	# nobody picks up
	busy = true
	await say("P6_17")
	phone.lcd.title = "NHA VAN HOA" if Lang.code == "vi" else "COMMUNE"
	phone.lcd.mode = "call"
	phone.lcd.t = 0
	phone.raise(true)
	p.frozen = true
	await wait(0.5)
	Snd.sfx("phone_dial")
	await wait(1.4)
	hud.hear("SFX_13", 6.0)
	Snd.sfx("phone_ring", Vector3.INF, -99)
	for i in 3:
		Snd.sfx("phone_low", Vector3.INF, -2)
		await wait(2.0)
	Snd.sfx("phone_static", Vector3.INF, -6)
	await wait(0.6)
	Snd.sfx("phone_cut")
	phone.lcd.mode = "idle"
	await say("P6_09")
	phone.raise(false)
	hud.done("TASK_22")
	await say("P6_16")
	p.frozen = false
	busy = false
	hud.add_task("TASK_09")
	d.hot("bed", Place.box(-1.9, 1.30, -2.6, 0.9, 0.5, 1.5), n("bed"), "use")
	await use("bed")
	# lying down
	busy = true
	hud.done("TASK_09")
	await hud.fade(1, 0.6)
	Snd.sfx("bed_creak")
	Snd.sfx("cloth")
	p.sit(Vector3(-2.0, 1.22, -3.35), PI + 0.35, false, 1.2, 0.35)
	hud.task([])
	Snd.music("", 3.0)
	await wait(0.6)
	await hud.fade(0, 1.2)
	await wait(3.0)
	for i in 5:
		d.tube_on = not d.tube_on
		Snd.sfx("tube_flicker" if i == 0 else "tube_hum", d.tube.position, -4 if i == 0 else -99)
		await wait([0.12, 0.3, 0.08, 0.5, 0.1][i])
	d.tube_on = false
	Snd.sfx("tube_off", d.tube.position)
	hud.hear("SFX_14", 2.5)
	Mood.move_to(0.72, 2.5)
	await wait(3.4)
	Snd.beds({}, 1.2)
	await wait(1.7)
	hud.hear("SFX_06", 4.0)
	Snd.sfx("far_drum", Vector3.INF, 4)
	await wait(3.0)
	await hud.fade(1, 1.6)
	await wait(0.8)
	busy = false

# ---------- 6. the night before ----------
func _lids(v: float, seconds: float) -> void:                    ## his eyes, which no longer ask him
	var a: float = main.screen.get_shader_parameter("lids") if main.screen.get_shader_parameter("lids") != null else 0.0
	var t := create_tween()
	t.tween_method(func(x: float): main.screen.set_shader_parameter("lids", x), a, v, seconds)
	_glides.append(t)
	await wait(seconds)
var route: Array = []                                             ## where the thread leads, for the tests

func _night() -> void:
	hud.fade(1, 0)
	var d := _dorm(0.62)
	d.dream = true
	d.tube_on = false
	d.radio.volume_db = -80
	d.fan_speed = 5.0
	var l := _long("stand")
	l.position = Vector3(-1.55, 0, 2.9)
	l.visible = false
	var o := Bongde.new(d)
	d.add_child(o)
	d._sound(Mood.night)
	hide("phone")
	o.leaf(false)
	p.sit(Vector3(-1.82, 1.42, -3.38), PI + 0.02, false, 0.75, -0.26)
	busy = true
	hud.place_card("c_night")
	Snd.sfx("tube_off", d.tube.position)
	Snd.sfx("moto_pass", Vector3(0, -3, 14), -8)
	var sleeper := Snd.src("snore", d, Vector3(2.0, 1.6, -2.6), 3, 1.5)
	var fan := Snd.src("fan_ceiling", d, Vector3(0.1, 2.9, -2.25), 0, 1.4)
	hud.fade(0, 1.8)
	await wait(1.6)
	await say("PN_01")
	await wait(0.6)
	await _lids(1.0, 1.4)
	await wait(1.2)
	# three o'clock
	Mood.night = 0.80
	hud.note.text = "3:00"
	hud._note_t = 2.4
	d.lamp(Vector3(-1.15, 2.65, -1.75), Color(0.55, 0.72, 0.82), 1.7, 5.5, true).light_cull_mask = 1 | 1 << 9
	await _lids(0.0, 1.0)
	await wait(1.2)
	glide(fan, "pitch_scale", 0.35, 6.0)
	Snd.src("heart", d, BUNK, -5)
	await say("PN_02")
	sleeper.stop()
	fan.stop()
	await wait(0.8)
	var purr := Snd.src("purr", d, Vector3(-1.95, 1.7, -2.0), -6, 2.0)
	hud.hear("SFX_19", 3.0)
	p.look_to(Vector3(-1.93, 1.50, -2.35), 1.2)
	var steps := [[0, Vector2(-0.08, 0.62)], [1, Vector2(0.09, 0.56)], [2, Vector2(-0.09, 0.74)], [3, Vector2(0.08, 0.70)],
		[0, Vector2(-0.06, 0.30)], [2, Vector2(-0.08, 0.48)], [1, Vector2(0.09, 0.22)], [3, Vector2(0.08, 0.42)],
		[0, Vector2(-0.07, -0.04)], [2, Vector2(-0.09, 0.16)], [1, Vector2(0.08, -0.10)], [3, Vector2(0.09, 0.10)]]
	for k in steps.size():
		o.press(steps[k][0], steps[k][1], 0.34)
		await wait(0.22)
		Snd.sfx("cloth", Vector3(-1.95, 1.6, -2.3 + steps[k][1].y), -9 + k * 0.8)
		purr.volume_db += 0.9
		await wait(0.62 if k % 4 != 3 else 1.0)
	# four times his eyes fall shut
	for k in 4:
		await _lids(1.0, 0.45)
		await wait(0.35)
		match k:
			0:
				o.leaf(true)
				d.lamp(Vector3(0.0, 2.2, 4.6), Color(1.0, 0.70, 0.36), 1.6, 5.0, true).light_cull_mask = 1
				p.look_to(Vector3(0.0, 1.2, 4.0), 0.01)
				Snd.sfx("door_creak", Vector3(0, 1, 4), 2)
			1:
				o.prints.visible = true
				p.look_to(Vector3(-0.8, 0.0, 0.4), 0.01)
				Snd.sfx("splash", Vector3(-0.8, 0.1, 0.6), -14)
				for i in 4: Snd.sfx("step_bare", Vector3(-0.6, 0.1, 2.5 - i), 4 + i)
			2:
				l.visible = true
				l.position = Vector3(0.92, 0, 1.9)
				l.rotation.y = 0.0
				l.stare = false
				p.look_to(Vector3(0.5, 1.35, 1.9), 0.01)
				Snd.sfx("breath_ear", Vector3(0.8, 1.4, 3.0), -4)
			3:
				o.threads.visible = true
				p.look_to(Vector3(-1.25, 1.35, -1.6), 0.01)
				l.position = Vector3(-0.75, 0, -1.0)            # nearer, still with his back to him
				Snd.sfx("scurry", Vector3(-1.95, 1.7, -2.6), 2)
				o.foot = [Vector2(-0.07, -0.52), Vector2(0.08, -0.56), Vector2(-0.08, -0.32), Vector2(0.09, -0.30)]
				o._press()
				purr.volume_db += 4.0
		await _lids(0.0, 0.7)
		if k == 2: await say("PN_03")
		else: await wait([1.7, 1.7, 0.0, 2.2][k])
	await _lids(1.0, 0.3)
	purr.stop()
	Snd.silence(0.05)
	o.lift()
	l.visible = false
	Snd.sfx("in_breath", Vector3.INF, 2)
	await wait(0.7)
	d._sound(Mood.night)
	await _lids(0.0, 0.5)
	# up, after the thread
	busy = false
	p.can_rise = true
	step = "rise"
	await until(func(): return p.seat == Vector3.INF)
	p.put(FLOOR, PI + 0.1)
	p.can_run = false
	p.speed_scale = 0.92
	Snd.sfx("bed_creak", BUNK)
	step = "thread"
	hud.help("help_thread", 9.0)
	route = [Vector3(-0.95, 0, -1.2), Vector3(-0.98, 0, 1.8), Vector3(-0.1, 0, 3.3), Vector3(0.05, 0, 4.7), Vector3(1.2, 0, 5.2), Vector3(5.2, 0, 5.2)]
	await until(func(): return p.global_position.x > 2.0 and p.global_position.z > 4.3)
	o.shut_own()
	Snd.sfx("door_close", Vector3(0, 1, 4.2), 2)
	hud.hear("SFX_20", 3.4)
	await until(func(): return p.global_position.x > 4.4 and p.global_position.z > 4.3)
	await _own_room(d, o)
	# the stairs that end where they begin
	step = "down"
	route = [Vector3(8.6, 0, 5.1), Vector3(10.37, 0, 4.9), Vector3(10.37, 0, 3.4), Vector3(10.37, -1.7, -0.45), Vector3(8.68, -1.7, -0.5), Vector3(8.68, -3.4, 4.6)]
	_stairs_open()
	for y in [-0.2, 3.2]: d.lamp(Vector3(9.5, y, -0.3), Color(0.55, 0.75, 0.62), 0.7, 4.5).light_cull_mask = 0xFFFFF
	hud.help("help_down", 7.0)
	for k in 3:
		await until(func(): return p.global_position.y < -1.45 and p.global_position.z < 0.3)
		p.carry(Vector3(0, 3.4, 0))
		o.come_round()
		Snd.sfx(["far_drum", "pipes", "far_drum"][k], Vector3.INF, [-4, -2, 0][k])
		route = [Vector3(8.68, 0, -0.5), Vector3(8.68, 0, 4.9), Vector3(10.37, 0, 4.9), Vector3(10.37, 0, 3.4), Vector3(10.37, 0, -0.45), Vector3(8.68, -1.7, -0.5), Vector3(8.68, -3.4, 4.6)]
		await until(func(): return p.global_position.y < 0.4)
		if k == 0: hud.help("help_down", 5.0)
		if k == 1:
			phone.lcd.title = "HAI"
			phone.lcd.mode = "ring"
			phone.lcd.t = 0
			phone.lcd.clock = "03:00"
			phone.raise(true)
			hud.hear("SFX_04", 3.0)
			var ring := Snd.src("phone_ring", p.cam, Vector3(0.2, -0.2, -0.3), -2)
			p.frozen = true
			await _use_or("answer", 9.0)
			ring.queue_free()
			phone.lcd.mode = "call"
			phone.lcd.t = 0
			var line := Snd.src("phone_line", p.cam, Vector3(0.15, 0, 0), -10)
			await say("PN_04")
			Snd.silence(0.02)
			await wait(0.5)
			await say("PN_05")
			line.queue_free()
			Snd.sfx("phone_cut")
			phone.lcd.mode = "idle"
			await wait(0.4)
			phone.raise(false)
			p.frozen = false
			d._sound(Mood.night)
			step = "down"
		await until(func(): return p.global_position.z > 3.95 or p.global_position.x > 9.65)      # clear of the door
		o.shut_up()
	await until(func(): return p.global_position.y < -3.0)
	# the book
	step = "thread"
	hud.help("help_thread", 7.0)
	route = [Vector3(8.4, -3.4, 5.1), Vector3(6.95, -3.4, 5.25)]
	var g := d.person("guard", Vector3(6.80, -3.28, 3.40), PI, "sit")
	Snd.src("wedding_horn", d, Vector3(2.0, -2.0, 26.0), -4, 6.0)
	Snd.src("wedding_drum", d, Vector3(2.0, -2.0, 26.0), -6, 6.0)
	d.hot("guestbook", Place.box(6.92, -2.42, 4.24, 0.6, 0.18, 0.36), n("book_guest"), "look")
	await use("guestbook")
	busy = true
	p.frozen = true
	Snd.sfx("page", o.BOOK)
	p.look_to(o.BOOK + Vector3(0.02, 0, 0), 0.7)
	glide(p, "global_position", Vector3(6.98, p.global_position.y, 4.74), 0.7)
	await wait(0.8)
	await say("PN_06", g)
	p.look_to(Vector3(7.03, o.BOOK.y, o.BOOK.z + 0.06), 0.8)
	p.zoom(25, 0.9)
	Snd.sfx("wire_bend", o.BOOK, -8)
	await wait(0.9)
	p.still = true
	pad = o.pad
	pad.begin()
	hud.need("help_name")
	step = "write"
	var last := -1.0
	var idle := 0.0
	var told := false
	var scratch: Node = null
	while pad.on:
		var dt: float = await tick
		idle = 0.0 if pad.way() != last else idle + dt
		last = pad.way()
		if (scratch == null or not is_instance_valid(scratch) or not scratch.playing) and idle < 0.1: scratch = Snd.sfx("brush_write" if Snd.has("brush_write") else "ink", o.BOOK, 4)
		if idle > 5.0 or pad.now >= 4 or told:                    # he would not, or he is nearly done: it writes
			if not told:
				told = true
				hud.met()
				_later("PN_07")
			pad.by_itself(dt * 46.0)
			last = pad.way() - 1.0
	step = ""
	pad = null
	hud.met()
	await until(func(): return not speaking)
	o.pad.last = Color(0.72, 0.03, 0.02)                         # the ink of the last stroke
	Snd.sfx("ink", o.BOOK, 8)
	hud.hear("SFX_18", 2.0)
	for a in d.get_children(): if a is AudioStreamPlayer3D and a.get_meta("name", "") in ["wedding_horn", "wedding_drum", "heart"]: a.stop()
	await wait(1.5)
	# the glass
	p.still = false
	p.zoom(62, 0.7)
	g.queue_free()
	Snd.sfx("near_drum", Vector3(5.7, -2.4, 8.0), -2)
	hud.hear("SFX_21", 3.0)
	Snd.src("wedding_horn", d, Vector3(5.7, -2.0, 11.0), 7, 5.0)
	Snd.src("wedding_drum", d, Vector3(5.7, -2.0, 11.0), 6, 5.0)
	Snd.src("wedding_gong", d, Vector3(5.7, -2.0, 11.0), 4, 5.0)
	main.body.visible = false
	o.groom.visible = true
	tick.connect(o.follow)
	p.look_to(Vector3(6.98 - 6.0, -1.8, 4.74 + 0.6), 0.8)          # he turns to the sound, goes a few steps, and there it hangs
	await glide(p, "global_position", Vector3(o.GLASS.x + 0.1, p.global_position.y, 5.55), 1.8).set_trans(Tween.TRANS_SINE).finished
	await p.look_to(Vector3(o.GLASS.x, -1.95, o.GLASS.z), 0.9)
	p.frozen = false
	p.speed_scale = 0.6
	d.wall(Place.box(o.GLASS.x, -3.4, 4.6, 3.0, 2.4, 0.1))
	var t := 0.0
	while t < 5.0:
		t += await tick
		p.global_position.x = clampf(p.global_position.x, 4.6, 5.8)
		p.global_position.z = clampf(p.global_position.z, 4.9, 5.9)
	# it has had enough of copying
	tick.disconnect(o.follow)
	p.frozen = true
	p.velocity = Vector3.ZERO
	var me := p.global_position
	o.groom.pose = "stand"
	o.groom.watch_at = Vector3.INF
	o.groom.watch = null
	o.groom.watch_at = Vector3(me.x, me.y + 1.6, 2.0 * o.GLASS.z - me.z)      # the place where he stands, seen from inside the glass
	o.groom.rotation.y = PI
	p.look_to(Vector3(o.GLASS.x, me.y + 1.5, o.GLASS.z), 0.5)
	await wait(1.2)
	o.groom.stare = true
	Snd.silence(0.05)
	await wait(1.0)
	await say("PN_08", null)
	glide(o.groom, "global_position", Vector3(o.GLASS.x, me.y, o.GLASS.z + 0.34), 1.1)
	o.groom.pose = "walk"
	await wait(1.0)
	# dark, one second
	hud.shade.color = Color(0, 0, 0, 1)
	Snd.sfx("tube_off", Vector3.INF, 4)
	o.groom.pose = "stand"
	o.groom.layer(1 << 6)
	o.groom.mask()
	for m in o.groom.find_children("*", "MeshInstance3D", true, false): m.layers = 1 << 6
	o.groom.global_position = Vector3(me.x, me.y, me.z - 0.50)
	o.groom.rotation.y = 0.0
	o.groom.watch_at = Vector3.INF
	o.groom.watch = p
	p.cam.rotation.x = -0.02
	p.rotation.y = 0.0
	var red := d.lamp(Vector3(me.x + 0.16, me.y + 1.02, me.z - 0.02), Color(1.0, 0.42, 0.26), 1.0, 2.4)
	red.light_cull_mask = 1 << 6
	await wait(1.0)
	hud.shade.color = Color(0, 0, 0, 0)
	Snd.bend = 7.0
	Snd.sfx("near_drum", Vector3.INF, 6)
	Snd.sfx("scream_own" if Snd.has("scream_own") else "scare", Vector3.INF, -2)
	p.shake(1.5)
	p.still = true
	glide(o.groom, "global_position", Vector3(me.x - 0.19, me.y + 0.02, me.z - 0.33), 0.22)
	glide(o.groom, "rotation:z", -0.13, 0.5)
	await wait(0.85)
	Snd.silence(0.01)
	Snd.bend = 0.0
	hud.shade.color = Color(0, 0, 0, 1)
	await wait(1.6)
	await _walked()
	busy = false

func _later(id: String) -> void: await say(id)

## The door that is his: he sees who sleeps there.
func _own_room(d: Dorm, o: Bongde) -> void:

	d.hot("door204", Place.box(5.2, 0.1, 4.05, 1.1, 2.0, 0.3), n("door204"), "open")
	p.frozen = true
	await p.look_to(Vector3(5.2, 1.25, 4.1), 0.9)
	await _use_or("door204", 7.0)
	busy = true
	Snd.sfx("knock", Vector3(5.2, 1.2, 4.1), 2)
	await _lids(1.0, 0.16)
	var back := p.global_position
	o.own_door(true)
	var me := Person.make("dung")
	d.add_child(me)
	me.pose = "lie"
	me.asleep = true
	me.position = Vector3(-1.99, 1.47, -2.62)
	me.rotation.y = 0.0
	o.leaf(true)
	o.sit_on()
	o.threads.visible = false
	p.put(Vector3(0.0, 0.03, 5.0), 0.0)
	p.set_physics_process(false)                                  # he does not walk any more, he is drawn
	p.look_to(Vector3(-0.5, 1.45, 0.0), 0.01)
	Snd.sfx("door_creak", Vector3(0, 1, 4), 4)
	var far := Snd.src("purr", d, Vector3(-1.95, 1.7, -2.6), 4, 1.6)
	await _lids(0.0, 0.3)
	await wait(1.0)
	glide(p, "global_position", Vector3(-0.35, 0.03, 0.6), 2.6).set_trans(Tween.TRANS_SINE)
	p.look_to(Vector3(-1.95, 1.62, -2.6), 2.4)
	await wait(2.7)
	glide(p, "global_position", Vector3(-1.38, 0.62, -2.55), 2.6).set_trans(Tween.TRANS_SINE)
	p.look_to(Vector3(-2.02, 1.42, -3.12), 2.6)
	await wait(2.65)
	await p.look_to(Vector3(-2.0, 1.60, -3.32), 0.8)
	Snd.silence(0.02)                                             # the breathing stops, and he looks at himself
	far.stop()
	await wait(0.9)
	me.asleep = false
	me.stare = true
	me.watch = p
	Snd.sfx("boom", Vector3.INF, 0)
	await wait(0.8)
	await _lids(1.0, 0.12)
	me.queue_free()
	p.set_physics_process(true)
	o.lift()
	o.own_door(false)
	o.threads.visible = true
	p.put(back, -PI / 2)
	d._sound(Mood.night)
	Snd.sfx("door_slam", Vector3(5.2, 1.0, 4.1), -2)
	await wait(0.5)
	await _lids(0.0, 0.5)
	p.frozen = false
	busy = false

## Grey light. He has been standing here.
func _walked() -> void:
	var d := _dorm(0.16)
	d.radio.volume_db = -80
	var l := _long("stand")
	l.position = Vector3(7.35, 3.40, 4.95)
	l.rotation.y = 1.2
	l.watch = p
	p.put(Vector3(8.55, 3.42, 4.05), 0.0, -0.22)
	p.frozen = true
	p.can_run = true
	p.speed_scale = 1.0
	d.step_kind = "bare"
	Snd.sfx("rooster", Vector3(0, 0, 20), -6)
	main.body.visible = true
	await hud.fade(0, 1.4)
	await wait(0.6)
	p.look_to(l.global_position + Vector3.UP * 1.5, 0.8)
	await say("PN_09", l)
	# his own hand
	var h := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.17, 0.17)
	h.mesh = q
	h.material_override = Place.surface("palm_ink").duplicate()
	h.material_override.set_shader_parameter("cut", 1.0)
	h.layers = 1 << 13
	h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.cam.add_child(h)
	h.position = Vector3(0.06, -0.34, -0.34)
	h.rotation = Vector3(-0.25, 0.1, 0.25)
	p.look_to(Vector3(8.6, 4.3, 2.8), 0.8)
	glide(h, "position", Vector3(0.05, -0.06, -0.34), 0.8).set_trans(Tween.TRANS_SINE)
	await wait(1.1)
	await say("PN_10")
	await wait(0.5)
	await hud.fade(1, 0.9)
	h.queue_free()
	await wait(0.4)

# ---------- 7. packing ----------
func _pack() -> void:
	hud.fade(1, 0)
	var d := _dorm(0.10)
	var l := _long()
	_tuan()
	d.radio.volume_db = -80
	has_phone = false
	Save.story.bag = []
	hud.place_card("c_pack")
	hud.fade(0, 1.4)
	p.frozen = false
	hud.task(["TASK_24", "TASK_23", "TASK_11", "TASK_12", "TASK_13"])
	d.hot_node("broom", ["broom"], n("broom"), "take")
	on("broom", func():
		off("broom")
		hide("broom")
		Snd.sfx("pick_up")
		_hold_broom(d)
		d.hot("floor", Place.box(-1.75, 0.0, -2.35, 0.8, 0.4, 0.9), n("floor"), "use"))
	on("floor", func():
		off("floor")
		p.look_to(Vector3(-1.8, 0.05, -2.35), 0.4)
		_each(8, func(i: int): d.burst(Vector3(-1.65 + 0.25 * (i % 2), 0.05, -2.45 + i * 0.07), Color(0.55, 0.50, 0.42), 14, 0.5, 0.018, 1.0, -0.6))
		await work("rub", {"strokes": 8, "every": 0.12}, "sweep", "w_sweep")
		drop_hand()
		Snd.sfx("coins", Vector3(-1.8, 0.05, -2.3), -8)
		d.find("broom").visible = true
		hud.done("TASK_24"))
	d.hot_node("blanket", ["dung_blanket"], n("blanket"), "fold", 0.04)
	on("blanket", func():
		off("blanket")
		var b := d.find("dung_blanket")
		var c := b.get_aabb().get_center()
		var flat := b.transform
		p.look_to(d.at("dung_blanket"), 0.4)
		_each(3, func(i: int):                                  # half, half again, and the pillow end over it
			var k: Array = [[Vector3(1.0, 1.35, 0.55), Vector3(0.0, 0.02, 0.20)], [Vector3(0.55, 1.8, 0.55), Vector3(0.0, 0.035, 0.20)], [Vector3(0.55, 2.2, 0.34), Vector3(0.0, 0.05, 0.30)]][i]
			b.transform = flat * Transform3D(Basis(), c) * Transform3D(Basis.from_scale(k[0]), k[1]) * Transform3D(Basis(), -c))
		await work("drag", {"paths": [Vector2.UP, Vector2.RIGHT, Vector2.UP], "every": 0.17}, "cloth", "w_fold")
		hud.done("TASK_23"))
	var bowl := prop("bowl_item", Vector3(-0.12, 0.765, -3.22), 0.0, "bowl")
	on("bowl", func():
		off("bowl")
		bowl.queue_free()
		Snd.sfx("crockery")
		carry("bowl_item")
		d.hot_person("long", l, n("long"), "give"))
	on("long", func():
		off("long")
		l.turn(PI / 2 + 0.6)
		l.pose = "hold"
		await face(l)
		drop_hand()
		Snd.sfx("crockery", l.global_position + Vector3.UP)
		await lines(["P7_04", "P7_05", "P7_06", "P7_07", "P7_08"], {"Long": l})
		Snd.sfx("paper_small")
		leave()
		hud.done("TASK_11")
		l.pose = "stand")
	# five things and one more
	var pool := {"clothes": prop("polo_item", Vector3(-1.72, 1.52, -2.32), 0.4, "clothes", "pack"), "notebook": prop("notebook_item", Vector3(0.40, 0.785, -3.36), 0.3, "notebook", "pack"),
		"letter": prop("letter_item", Vector3(-1.86, 1.56, -3.42), 0.5, "letter", "pack"), "phone": null}
	d.hot_node("phone", ["phone"], n("phone"), "pack", 0.05)
	for k in pool: on(k, func():
		off(k)
		if pool[k]: pool[k].queue_free()
		else: hide("phone")
		_bag(k, d))
	d.hot_node("trunk", ["tin_trunk"], n("trunk"), "open")
	on("trunk", func():
		off("trunk")
		Snd.sfx("trunk_open", d.at("tin_trunk"))
		await wait(0.9)
		await inspect("brush_item", ["P7_09", "P7_24"], -1, "cloth")
		Snd.sfx("trunk_close", d.at("tin_trunk"))
		hud.done("TASK_13")
		_bag("brush", d))
	d.hot("charger", Place.box(0.92, 0.0, -2.28, 0.2, 0.12, 0.36), n("charger"), "look")
	on("charger", func():
		off("charger")
		caption("charger")
		await wait(0.2))
	await until(func(): return Save.story.bag.size() >= 5 and not busy)
	await wait(0.5)
	busy = true
	await say("P7_10")
	busy = false
	var free := {"marble": ["marble"], "photo": ["photo_family"], "mybrush": ["calligraphy_brush"]}
	step = "marble"
	var before: int = Save.story.bag.size()
	for k in free:
		d.hot_node(k, free[k], n(k), "pack", 0.05)
		on(k, func():
			for j in free: off(j)
			hide(free[k][0])
			if k == "marble": await inspect("marble_item", [])
			if k == "photo": await inspect("photo_item", [])
			_bag(k, d))
	await until(func(): return Save.story.bag.size() > before and not busy)
	step = ""
	Snd.sfx("zip_bag", d.at("travel_bag"))
	hud.done("TASK_12")
	hide("travel_bag")
	await until(func(): return hud.open_tasks().is_empty() and not busy)
	hud.add_task("TASK_28")
	_stairs_open()
	await reach(Vector3(9.5, -3.7, 9.4), 1.6)
	hud.done("TASK_28")
	p.frozen = true
	await hud.fade(1, 1.2)
	Snd.sfx("moto_pass")
	await wait(1.4)
func _bag(k: String, d: Dorm) -> void:
	Save.story.bag.append(k)
	Save.write()
	Snd.sfx("bag")
	hud.note.text = "%s: %s  (%d/6)" % [Lang.ui("packed"), Lang.pick(n(k)) if k != "brush" else Lang.line("TASK_13"), Save.story.bag.size()]
	hud._note_t = 2.2
func _hold_broom(d: Dorm) -> void:
	drop_hand()
	_carry = d.find("broom").duplicate()
	_carry.visible = true
	p.hand.add_child(_carry)
	_carry.transform = Transform3D(Basis.from_euler(Vector3(-0.5, 0.3, 0.2)), Vector3(0.12, -0.62, -0.10))

# ---------- 8. the station ----------
func _station() -> void:
	hud.fade(1, 0)
	var d: Station = main.open("station")
	has_phone = true
	phone.lcd.clock = "08:50"
	hud.place_card("c_station")
	hud.fade(0, 1.4)
	p.frozen = false
	hud.task(["TASK_25", "TASK_14"])
	var have := {"ticket": false, "money": false, "food": false}
	d.hot("depart", Place.box(d.at("depart_board").x + 0.1, d.at("depart_board").y - 0.7, d.at("depart_board").z, 0.5, 1.4, 1.6), n("depart"), "read")
	on("depart", func():
		off("depart")
		p.frozen = true
		p.look_to(d.at("depart_board"), 0.5)
		p.zoom(38, 0.6)
		caption("board")
		await wait(2.6)
		p.zoom(62, 0.6)
		p.frozen = false
		hud.done("TASK_25"))
	var seller: Person = d.people.seller
	var watch: Person = d.people.watch
	var bread: Person = d.people.bread
	seller.watch = p
	d.hot_node("window", ["ticket_window"], n("window"), "talk", 0.05)["front"] = Vector3.RIGHT
	on("window", func():
		if not have.money:
			await face(seller)
			await lines(["P7_01", "P7_02", "P7_03", "P7_11", "P7_12"], {"Ticket clerk": seller})
			leave()
			hud.add_task("TASK_26")
			d.cool("window")
			d.hot_person("watchman", watch, n("watchman"))
			return
		off("window")
		await face(seller)
		Snd.sfx("coins", d.at("ticket_window"))
		await wait(0.7)
		Snd.sfx("ticket", d.at("ticket_window"))
		await inspect("ticket_item", [], -1, "ticket")
		await say("P7_27", seller)
		leave()
		have.ticket = true
		hud.done("TASK_14")
		hud.add_task("TASK_27")
		hud.add_task("TASK_15"))
	on("watchman", func():
		off("watchman")
		await face(watch)
		await inspect("watch_item", [], -1, "pick_up")
		await say("P7_13", watch)
		var a := await choose(["P7_14", "P7_15"])
		await say(a)
		if a == "P7_14": await say("P7_16", watch)
		Snd.sfx("coins", watch.global_position + Vector3.UP * 0.8)
		await lines(["P7_25", "P7_26", "P7_17"], {"Watch dealer": watch})
		leave()
		have.money = true
		hud.done("TASK_26")
		d.hot_node("window", ["ticket_window"], n("window"), "talk", 0.05)["front"] = Vector3.RIGHT)
	d.hot_person("bread", bread, n("bread"))
	on("bread", func():
		off("bread")
		await face(bread)
		await say("P7_18", bread)
		var a := await choose(["P7_19", "P7_20"])
		await say(a)
		Save.story.answers["food"] = "bread" if a == "P7_19" else "water"
		Snd.sfx("paper_small" if a == "P7_19" else "pick_up", bread.global_position + Vector3.UP)
		carry("bread_item" if a == "P7_19" else "water_item")
		await say("P7_21", bread)
		leave()
		have.food = true
		hud.done("TASK_27")
		await wait(1.2)
		drop_hand()
		Snd.sfx("bag"))
	for i in [1, 2]:
		d.hot_node("coach%d" % i, ["coach_%d" % i], n("bus_wrong"), "look", 0.02)
		on("coach%d" % i, func(): await say("P7_23"))
	var driver: Person = d.people.driver
	driver.watch = p
	d.hot_person("driver", driver, n("bus_right"), "go")
	on("driver", func():
		if not have.ticket:
			caption("need_ticket")
			return
		if not have.food:
			hud._page_t = 4.0
			await say("P3_27")
			return
		off("driver")
		await face(driver)
		await say("P7_22", driver)
		hud.done("TASK_15")
		have["go"] = true)
	await until(func(): return have.has("go"))
	p.frozen = true
	Snd.sfx("bus_door", driver.global_position)
	await hud.fade(1, 1.0)

# ---------- 8. the bus ----------
const LAST := Vector3(-0.45, 0.60, -0.50)
func _bus() -> void:
	hud.fade(1, 0)
	var d: Bus = main.open("bus")
	d.hang_mirror(p.cam)
	Mood.night = 0.12
	has_phone = false
	p.put(Vector3(0, 0.02, -0.98))
	p.sit(LAST, 0.0, false, PI, -0.02)
	p.frozen = true
	Snd.room(0.06, 0.2, 9000)
	Snd.beds({"bus_idle": 1.0}, 0.5)
	hud.place_card("c_bus")
	Snd.sfx("bus_start", Vector3(0, 0.5, -7), 2)
	await wait(1.4)
	await hud.fade(0, 1.4)
	Snd.sfx("bus_door", Vector3(1.0, 1.0, -6.5))
	await wait(0.8)
	Snd.beds({"bus_drive": 1.0}, 3.0)
	glide(d, "pace", 9.0, 5.0)
	Snd.src("chickens", d, d.at("chicken_cage"), -2, 0.9)
	var hen: Person = d.people.hen
	await wait(2.0)
	hen.watch = p
	hen.turn(PI - 0.7)
	await say("P8_06", hen)
	await say("P8_07")
	await say("P8_08", hen)
	hen.watch = null
	hen.turn(PI)
	d.hot("reread", Place.box(-0.45, 0.46, -0.85, 0.4, 0.3, 0.3), n("reread"), "read")
	on("reread", func():
		off("reread")
		await inspect("letter_item", ["P6_03"], -1, "unfold"))
	await wait(4.0)
	await until(func(): return not busy)
	# the hours go by
	for q in [["scene_fields", 14.0, 0.0, 0.14], ["scene_hills", 12.0, 0.22, 0.28], ["scene_forest", 9.0, 0.72, 0.5]]:
		busy = true
		await hud.fade(1, 1.1)
		d.scenery(q[0])
		d.pace = q[1]
		d.gloom(q[2])
		Mood.night = q[3]
		await wait(0.7)
		if q[0] == "scene_hills": Snd.sfx("bus_brake", Vector3(0, 0, -5), -8)
		await hud.fade(0, 1.4)
		busy = false
		await wait(4.5)
		await until(func(): return not busy)
	Snd.beds({"bus_drive": 0.8, "mountain": 0.5}, 2.0)
	off("reread")
	# all at once
	for a in d.get_children(): if a is AudioStreamPlayer3D: a.stop()
	Snd.sfx("chicken_alarm", d.at("chicken_cage"), -6)
	await wait(0.5)
	d.hens_still = true
	Snd.beds({"bus_drive": 0.42}, 1.0)
	hud.hear("SFX_07", 3.5)
	for h in d.hens: h.look_at(Vector3(p.cam.global_position.x, h.global_position.y, p.cam.global_position.z), Vector3.UP, true)
	await wait(3.0)
	hen.asleep = true
	hen.pose = "doze"
	var tune := Snd.src("hum", d, Vector3(-0.3, 1.1, -4.6), 1, 1.8)
	hud.hear("SFX_08", 4.0)
	await wait(2.6)
	await say("P8_09")
	d.guest.visible = true
	d.guest.watch = null
	hud.need("to_mirror")
	step = "mirror"
	var seen := 0.0
	while seen < 0.7:
		var dt: float = await tick
		var to: Vector3 = (d.mirror.global_position - p.cam.global_position).normalized()
		seen = seen + dt if to.dot(-p.cam.global_basis.z) > 0.990 else 0.0
	step = ""
	hud.met()
	busy = true
	p.still = true
	p.look_to(d.mirror.global_position, 0.5)
	p.zoom(6.6, 2.2)
	await wait(2.4)
	tune.stop()
	d.guest.pose = "sit"                                        # the head comes up, and the eyes are already on him
	d.guest.watch = d.mirror
	Snd.sfx("boom", Vector3.INF, -6)
	await wait(1.1)
	await say("P8_10")
	Snd.sfx("breath_ear", Vector3.INF, -10)
	await wait(0.6)
	d.guest.visible = false
	p.zoom(62, 0.5)
	p.still = false
	busy = false
	hud.task(["TASK_30"])
	d.wall(Place.box(0, 0, -6.55, 1.8, 2.2, 0.1))
	p.sit(LAST, 0.0, true, PI, p.cam.rotation.x)
	p.frozen = false
	p.speed_scale = 0.62
	p.can_run = false
	d.hot_node("paper", ["newspaper"], n("paper"), "take", 0.06)
	await use("paper")
	hud.done("TASK_30")
	busy = true
	p.frozen = true
	await say("P8_11")
	d.find("newspaper").visible = false
	await inspect("torn_item", ["P8_01", "P8_02", "P8_03", "P8_04"], -1, "newspaper")
	p.frozen = true
	await say("P8_05")
	hud.task([])
	# they have all been awake
	Snd.beds({"bus_drive": 0.2}, 0.6)
	await wait(0.9)
	for q in d.people.values():
		q.pose = "sit"
		q.asleep = false
		q.stare = true
		q.watch = p
	for h in d.hens: h.look_at(Vector3(p.cam.global_position.x, h.global_position.y, p.cam.global_position.z), Vector3.UP, true)
	p.look_to(Vector3(0, 1.0, -1.2), 1.5)
	await wait(1.4)
	hud.hear("SFX_09", 3.5)
	Snd.sfx("horn_morph", Vector3.INF, 2)
	glide(d, "pace", 26.0, 3.0)
	for i in 11:
		p.shake(0.25 + i * 0.05)
		d.cab.light_color = Color(1.0, 0.15, 0.08)
		d.cab.light_energy = 1.4 if i % 2 else 0.2
		Mood.night = minf(1.0, 0.5 + i * 0.05)
		await wait(0.24)
	hud.fade(1, 0)
	p.speed_scale = 1.0
	busy = false

# ---------- 9. the film and the end ----------
func _film() -> void:
	hud.fade(1, 0)
	p.frozen = true
	phone.raise(false)
	Snd.beds({}, 0.2)
	Snd.room(0.0, 0.5)
	var f: Film = main.open("film")
	f.screen = main.screen
	main.fine(true)
	await f.play(hud)
	p.cam.make_current()
	Save.story.film_seen = true
	Save.write()

func _end() -> void:
	hud.fade(1, 0)
	Mood.night = 0.9
	Snd.sfx("bus_door")
	await wait(1.4)
	Snd.sfx("boom", Vector3.INF, -2)
	hud.big.text = Lang.line("CREDIT_09")
	hud.small.text = Lang.line("CREDIT_10") + "\n\n" + Lang.ui("ends")
	hud.big.modulate.a = 0
	hud.small.modulate.a = 0
	var t := create_tween()
	t.tween_property(hud.big, "modulate:a", 1.0, 0.8)
	t.tween_property(hud.small, "modulate:a", 1.0, 1.4)
	await wait(7.0)
	t = create_tween().set_parallel()
	t.tween_property(hud.big, "modulate:a", 0.0, 1.0)
	t.tween_property(hud.small, "modulate:a", 0.0, 1.0)
	await wait(1.3)
	hud.big.text = ""
	hud.small.text = ""
	p.frozen = false
	Save.reach("")
	main.menu.home()
