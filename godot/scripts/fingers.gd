class_name Fingers extends Control
## Playing with the fingers on a telephone: a stick on the left, looking on the right, and only the buttons that are of use just now.
## They lie in the black beside the 4:3 picture as far as the screen allows. Everything goes through the same actions as keys and mouse.
## Only there when Save.touch is set (web_demo.gd on a telephone, or --touch on a computer).
const CREAM := Color("f2e6c8")
const GOLD := Color("ffcf72")
const INK := Color(0.05, 0.035, 0.025)
const WALKING := ["fwd", "back", "left", "right"]
var main: Control
var mode := ""                         ## walk, talk, choose, phone, item, hand, film, "" (menu)
var stick := Vector2.ZERO              ## 1 is the rim; past the rim he runs
var low := false                       ## crouching stays until the button is pressed again
var _f := {}                           ## finger -> {role, from, at, way, t}
var _scene := ""
var _base := Vector2.ZERO              ## where the stick lies now: under the thumb
var _last_key := Vector2i.ZERO
var _again := 0.0
var _glow := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	process_mode = PROCESS_MODE_ALWAYS

# ---------- where things lie ----------
func _r() -> float: return size.y * 0.145
func _bar() -> float: return maxf(0.0, (size.x - size.y * 4.0 / 3.0) * 0.5)
func home() -> Vector2: return Vector2(maxf(_r() * 1.25, _bar() * 0.5), size.y * 0.70)
## name -> [middle, radius]; only what can be used now
func buttons() -> Dictionary:
	var x := size.x - maxf(size.y * 0.13, _bar() * 0.5)
	var s := size.y * 0.056
	var d := size.y * 0.085
	var out := {}
	if mode != "": out["pause"] = [Vector2(x, size.y * 0.09), s]
	match mode:
		"walk":
			out["use"] = [Vector2(x, size.y * 0.58), size.y * 0.095]
			out["crouch"] = [Vector2(x - d, size.y * 0.79), s]
			if main.story.phone_free(): out["phone"] = [Vector2(x + d, size.y * 0.79), s]
			out["torch"] = [Vector2(x - d, size.y * 0.35), s]
			if not main.hud.open_tasks().is_empty(): out["notes"] = [Vector2(x + d, size.y * 0.35), s]
		"talk", "film": out["next"] = [Vector2(x, size.y * 0.58), size.y * 0.085]
		"phone":
			out["use"] = [Vector2(x, size.y * 0.58), size.y * 0.095]
			out["shut"] = [Vector2(x, size.y * 0.82), s]
		"item":
			out["next"] = [Vector2(x, size.y * 0.58), size.y * 0.085]
			out["nearer"] = [Vector2(x - d, size.y * 0.80), s]
			out["farther"] = [Vector2(x + d, size.y * 0.80), s]
	return out
func _mode() -> String:
	if not main.playing or get_tree().paused: return ""
	var st: Story = main.story
	if main.hud.choosing: return "choose"
	if main.phone.mine: return "phone"
	if st.scene in ["film", "end", "c1_end"]: return "film"
	if st.held: return "item"
	if st.job.on or st.pad: return "hand"
	if st.speaking and not st.wants("answer"): return "talk"
	return "walk"

# ---------- fingers ----------
func _input(e: InputEvent) -> void:
	if mode == "" or not (e is InputEventScreenTouch or e is InputEventScreenDrag): return
	get_viewport().set_input_as_handled()
	if e is InputEventScreenDrag:
		if not _f.has(e.index): return
		var q: Dictionary = _f[e.index]
		var rel: Vector2 = e.position - q.at
		q.at = e.position
		q.way += rel.length()
		if q.role == "stick": _push(q)
		elif q.role == "look": main.hand(rel * _scale())
		return
	if e.pressed and not e.canceled:
		_down(e.index, e.position)
	elif _f.has(e.index):
		var q: Dictionary = _f[e.index]
		_f.erase(e.index)
		_up(q)
## So that things follow the finger as if it touched them; for looking a swipe over half the screen turns him right round to the side.
func _scale() -> float:
	var st: Story = main.story
	if st.held: return 1.0
	if st.job.on: return 741.0 / size.y
	if st.pad: return (700.0 if st.pad.wiping else 970.0) / size.y
	return 1000.0 / size.y
func _down(i: int, at: Vector2) -> void:
	var q := {"role": "", "from": at, "at": at, "way": 0.0, "t": Time.get_ticks_msec()}
	_f[i] = q
	var b := buttons()
	for n in b: if at.distance_to(b[n][0]) < b[n][1] * 1.3:
		q.role = n
		_press(n, true)
		return
	if mode == "choose":
		for k in main.hud.box.get_child_count(): if main.hud.box.get_child(k).get_global_rect().grow(5).has_point(at):
			q.role = "row"
			main.hud.take(k)
			return
		return
	if mode == "hand":
		if _busy("look"): return
		q.role = "look"
		q["grip"] = true
		act("use", true)
	elif at.x < size.x * 0.42 and mode in ["walk", "phone"]:
		if _busy("stick"): return
		q.role = "stick"
		var r := _r()
		_base = at.clamp(Vector2(r, r), size - Vector2(r, r))
		_push(q)
	else: q.role = "look"
func _busy(role: String) -> bool: return _f.values().any(func(q): return q.role == role)
func _up(q: Dictionary) -> void:
	match q.role:
		"stick": _loose()
		"look":
			if q.get("grip", false): act("use", false)
			elif q.way < size.y * 0.02 and Time.get_ticks_msec() - q.t < 350: touch_use()      # a short tap is a press, too
		"", "row": pass
		_: _press(q.role, false)
func _push(q: Dictionary) -> void:
	stick = (q.at - _base) / _r()
	if mode != "walk": return
	var d := stick.limit_length(1.0) if stick.length() > 0.20 else Vector2.ZERO
	for k in [["right", d.x], ["left", -d.x], ["back", d.y], ["fwd", -d.y]]:
		if k[1] > 0.0: Input.action_press(k[0], k[1])
		else: Input.action_release(k[0])
	if stick.length() > 1.12: Input.action_press("run")
	else: Input.action_release("run")
func _loose() -> void:
	stick = Vector2.ZERO
	_last_key = Vector2i.ZERO
	for k in WALKING + ["run"]: Input.action_release(k)

func act(a: String, on: bool) -> void:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = on
	e.strength = 1.0 if on else 0.0
	Input.parse_input_event(e)
func touch_use() -> void:
	act("use", true)
	for i in 3: await get_tree().physics_frame
	if not _busy("use"): act("use", false)
func _press(n: String, on: bool) -> void:
	match n:
		"use", "notes", "torch", "phone": act(n, on)
		"next": act("skip" if mode == "film" or main.story.scene in ["film", "end", "c1_end"] else "use", on)
		"crouch": if on:
			low = not low
			act("crouch", low)
		"pause": if on: main.pause(true)
		"shut": if on: main.phone.put_away()
		"nearer": if on: main.story.near_item(1)
		"farther": if on: main.story.near_item(-1)
## Everything is let go: a menu came, or another scene.
func drop() -> void:
	for q in _f.values(): if q.role in ["use", "notes", "torch", "phone", "next"] or q.get("grip", false):
		for a in ["use", "notes", "torch", "phone", "skip"]: if Input.is_action_pressed(a): act(a, false)
	_f = {}
	_loose()
	if low:
		low = false
		act("crouch", false)

func _process(dt: float) -> void:
	var m := _mode()
	if m != mode:
		if m == "": drop()
		elif mode in ["walk", "phone"] and m not in ["walk", "talk"]: _loose()
		if mode == "hand":
			for q in _f.values(): if q.get("grip", false):       # the job is done, his finger is still down
				q.grip = false
				q.way = 999.0
				act("use", false)
		mode = m
		if m == "walk": for q in _f.values(): if q.role == "stick": _push(q)
	if main.story.scene != _scene:
		_scene = main.story.scene
		drop()
	Input.emulate_mouse_from_touch = mode == ""                  # menus are pressed like with a mouse
	if mode == "phone": _keys(dt)
	_glow = move_toward(_glow, 1.0 if mode == "walk" and main.hud.prompt.text != "" else 0.0, dt * 6.0)
	visible = mode != ""
	queue_redraw()
## The telephone in his hand knows only four directions.
func _keys(dt: float) -> void:
	var d := Vector2i.ZERO
	if stick.length() > 0.45: d = Vector2i(int(signf(stick.x)), 0) if absf(stick.x) > absf(stick.y) else Vector2i(0, int(signf(stick.y)))
	_again -= dt
	if d == Vector2i.ZERO: _last_key = d
	elif d != _last_key or _again <= 0.0:
		_again = 0.45 if d != _last_key else 0.22
		_last_key = d
		main.phone.key(d, false)

# ---------- the drawing: thin and pale, never more than the thumb needs ----------
func _draw() -> void:
	if mode in ["walk", "phone"]:
		var held: bool = _busy("stick")
		var c := _base if held else home()
		var r := _r()
		var a := 0.50 if held else 0.26
		draw_circle(c, r, Color(INK, a * 0.55))
		draw_arc(c, r, 0, TAU, 48, Color(GOLD if held and stick.length() > 1.12 else CREAM, a), r * 0.035, true)
		for i in 4:
			var v := Vector2.RIGHT.rotated(i * PI / 2)
			_chevron(c + v * r * 0.78, v, r * 0.09, Color(CREAM, a))
		draw_circle(c + stick.limit_length(1.0) * r * 0.72, r * 0.40, Color(CREAM, a * 0.85))
	var b := buttons()
	for n in b:
		var c: Vector2 = b[n][0]
		var r: float = b[n][1]
		var held: bool = _busy(n) or (n == "crouch" and low) or (n == "torch" and main.player.torch.visible)
		var a := 0.62 if held else (0.30 + 0.45 * _glow if n == "use" and mode == "walk" else (0.24 if n == "pause" else 0.32))
		var k := GOLD if held or (n == "use" and _glow > 0.5) else CREAM
		draw_circle(c, r, Color(INK, a * 0.7))
		draw_arc(c, r, 0, TAU, 40, Color(k, a), r * 0.05, true)
		_icon(n, c, r * 0.5, Color(k, minf(1.0, a + 0.22)))
func _chevron(p: Vector2, d: Vector2, s: float, c: Color) -> void:
	var n := d.orthogonal() * s
	draw_polyline(PackedVector2Array([p - d * s * 0.5 + n, p + d * s * 0.5, p - d * s * 0.5 - n]), c, maxf(2.0, s * 0.45), true)
func _icon(n: String, p: Vector2, s: float, c: Color) -> void:
	var w := s * 0.17
	match n:
		"use":                                                   # an open hand
			for i in 4: draw_line(p + Vector2((i - 1.3) * s * 0.36, s * 0.1), p + Vector2((i - 1.3) * s * 0.42, -s * (0.92 - 0.14 * absf(i - 1.3))), c, s * 0.25, true)
			draw_line(p + Vector2(-s * 0.35, s * 0.55), p + Vector2(-s * 0.98, s * 0.0), c, s * 0.25, true)
			draw_rect(Rect2(p + Vector2(-s * 0.58, s * 0.0), Vector2(s * 1.32, s * 0.85)), c)
		"next": for x in [-0.35, 0.35]: _chevron(p + Vector2(x * s, 0), Vector2.RIGHT, s * 0.55, c)
		"pause": for x in [-0.32, 0.32]: draw_line(p + Vector2(x * s, -s * 0.6), p + Vector2(x * s, s * 0.6), c, w * 1.7)
		"crouch":
			_chevron(p + Vector2(0, -s * 0.05), Vector2.UP if low else Vector2.DOWN, s * 0.6, c)
			draw_line(p + Vector2(-s * 0.7, s * 0.75), p + Vector2(s * 0.7, s * 0.75), c, w)
		"torch":
			draw_rect(Rect2(p + Vector2(-s * 0.85, -s * 0.2), Vector2(s * 0.75, s * 0.4)), c)
			for y in [-0.6, 0.0, 0.6]: draw_line(p + Vector2(s * 0.12, y * s * 0.4), p + Vector2(s * 0.85, y * s), c, w)
		"phone":
			draw_rect(Rect2(p + Vector2(-s * 0.42, -s * 0.85), Vector2(s * 0.84, s * 1.7)), c, false, w)
			draw_rect(Rect2(p + Vector2(-s * 0.22, -s * 0.6), Vector2(s * 0.44, s * 0.55)), c)
		"notes": for y in [-0.55, 0.0, 0.55]:
			draw_circle(p + Vector2(-s * 0.7, y * s), w * 0.8, c)
			draw_line(p + Vector2(-s * 0.35, y * s), p + Vector2(s * 0.8, y * s), c, w)
		"shut": for k in [1, -1]: draw_line(p + Vector2(-s * 0.55, -s * 0.55 * k), p + Vector2(s * 0.55, s * 0.55 * k), c, w * 1.3, true)
		"nearer", "farther":
			draw_line(p + Vector2(-s * 0.65, 0), p + Vector2(s * 0.65, 0), c, w * 1.3)
			if n == "nearer": draw_line(p + Vector2(0, -s * 0.65), p + Vector2(0, s * 0.65), c, w * 1.3)
