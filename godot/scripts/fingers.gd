class_name Fingers extends Control
## Playing with the fingers on a telephone: a stick on the left, looking on the right, and only the buttons that are of use just now.
## They lie in the black beside the 4:3 picture as far as the screen allows. Everything goes through the same actions as keys and mouse.
## Only there when Save.touch is set (web_demo.gd on a telephone, or --touch on a computer).
## One sheet of pictures (art/touch_icons.py). Nothing is drawn anew while nothing changes: the first version drew every circle in every picture and took a quarter of a telephone's time.
const SHEET := preload("res://art/ui/touch.svg")
const CELL := {"disc": 0, "lit": 1, "ring": 2, "knob": 3, "use": 4, "crouch": 5, "stand": 6, "torch": 7, "notes": 8, "phone": 9, "next": 10, "pause": 11, "shut": 12, "nearer": 13, "farther": 14, "walk": 15, "run": 16, "eyes": 17, "open": 18}
const DEAD := 0.16                     ## less than this is a resting thumb
const FAR := 0.86                      ## the thumb at the rim ...
const HOLD := 0.30                     ## ... for so many seconds: he runs
const NEARER := 0.68                   ## and walks again when it comes back to here
const WALKING := ["fwd", "back", "left", "right"]
var main: Control
var mode := ""                         ## walk, talk, choose, phone, item, hand, film, "" (menu)
var stick := Vector2.ZERO              ## 1 is the rim
var low := false                       ## crouching stays until the button is pressed again
var _f := {}                           ## finger -> {role, from, at, way, t}
var _scene := ""
var _base := Vector2.ZERO              ## where the stick lies now: under the thumb
var _last_key := Vector2i.ZERO
var _again := 0.0
var _glow := 0.0
var running := false
var _rim := 0.0                        ## how long the thumb has been at the rim
var _pad := Control.new()              ## ring and knob: moved, not drawn again
var _ring: TextureRect
var _knob: TextureRect
var _man: TextureRect
var _shown := ""                       ## what the buttons look like now

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	process_mode = PROCESS_MODE_ALWAYS
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_pad.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_pad)
	_ring = _sprite("ring", _pad)
	_knob = _sprite("knob", _pad)
	_man = _sprite("walk", _knob)
	resized.connect(func(): _shown = "")
func _sprite(n: String, to: Control) -> TextureRect:
	var t := TextureRect.new()
	t.texture = AtlasTexture.new()
	t.texture.atlas = SHEET
	t.texture.region = _cell(n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = MOUSE_FILTER_IGNORE
	to.add_child(t)
	return t
func _cell(n: String) -> Rect2: return Rect2(CELL[n] % 5 * 128, CELL[n] / 5 * 128, 128, 128)

# ---------- where things lie ----------
func _r() -> float: return size.y * 0.165
func _bar() -> float: return maxf(0.0, (size.x - size.y * 4.0 / 3.0) * 0.5)
func home() -> Vector2: return Vector2(maxf(_r() * 1.25, _bar() * 0.5), size.y * 0.70)
## name -> [middle, radius]; only what can be used now
func buttons() -> Dictionary:
	var x := size.x - maxf(size.y * 0.13, _bar() * 0.5)
	var s := size.y * 0.066
	var d := minf(size.y * 0.088, maxf(size.y * 0.074, _bar() * 0.24))
	var out := {}
	if mode != "": out["pause"] = [Vector2(x, size.y * 0.09), s]
	match mode:
		"walk":
			out["use"] = [Vector2(x, size.y * 0.59), size.y * 0.108]
			out["crouch"] = [Vector2(x - d, size.y * 0.83), s]
			if main.story.phone_free(): out["phone"] = [Vector2(x + d, size.y * 0.83), s]
			if main.story.lids.on: out["eyes"] = [Vector2(x - d, size.y * 0.33), size.y * 0.086]
			elif not main.player.beast: out["torch"] = [Vector2(x - d, size.y * 0.35), s]
			if not main.hud.open_tasks().is_empty(): out["notes"] = [Vector2(x + d, size.y * 0.35), s]
		"talk", "film":
			out["next"] = [Vector2(x, size.y * 0.58), size.y * 0.100]
			if mode == "talk" and main.story.lids.on and not main.story.filming: out["eyes"] = [Vector2(x - d, size.y * 0.33), size.y * 0.086]      # also while somebody talks
		"phone":
			out["use"] = [Vector2(x, size.y * 0.58), size.y * 0.108]
			out["shut"] = [Vector2(x, size.y * 0.82), s]
		"item":
			out["next"] = [Vector2(x, size.y * 0.58), size.y * 0.100]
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
	if st.hunt.on and not st.filming and not main.player.frozen: return "walk"      # he may have to stop, or cover the lamp, in the middle of a sentence
	if st.filming or st.speaking and not st.wants("answer"): return "talk"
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
	var far := stick.length()
	var d := stick.normalized() * smoothstep(DEAD - 0.12, 0.42, far) if far > DEAD else Vector2.ZERO      # a little push is enough to walk
	for k in [["right", d.x], ["left", -d.x], ["back", d.y], ["fwd", -d.y]]:
		if k[1] > 0.0: Input.action_press(k[0], k[1])
		else: Input.action_release(k[0])
	if far < NEARER: _run(false)
## Up to the rim and held there he runs; the knob shows which of the two it is.
func _run(on: bool) -> void:
	if not on: _rim = 0.0
	if on == running: return
	running = on
	if on: Input.action_press("run")
	else: Input.action_release("run")
	_man.texture.region = _cell("run" if on else "walk")
func _loose() -> void:
	stick = Vector2.ZERO
	_run(false)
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
		"eyes": if on: main.story.lids.press()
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
	if mode == "walk" and stick.length() > FAR and main.player.can_run:
		_rim += dt
		if _rim > HOLD: _run(true)
	_glow = move_toward(_glow, 1.0 if mode == "walk" and main.hud.prompt.text != "" else 0.0, dt * 6.0)
	visible = mode != ""
	_place_stick()
	var look := "%s %s %d %s %s %s" % [mode, buttons().keys(), roundi(_glow * 4.0), _f.values().map(func(q): return q.role), low, "%s %s %s" % [main.player.torch.visible, main.story.lids.shut, main.story.step in ["shut", "open"]]]
	if look != _shown:
		_shown = look
		queue_redraw()
func _place_stick() -> void:
	_pad.visible = mode in ["walk", "phone"]
	if not _pad.visible: return
	var held: bool = _busy("stick")
	var r := _r()
	_pad.modulate.a = 0.85 if held else 0.42
	_pad.position = _base if held else home()
	if _ring.size.x != r * 2.0:
		for q in [[_ring, r], [_knob, r * 0.44], [_man, r * 0.36]]:
			q[0].size = Vector2.ONE * q[1] * 2.0
			q[0].position = -Vector2.ONE * q[1]
		_man.position = Vector2.ONE * r * 0.08
	_knob.position = stick.limit_length(1.0) * r * 0.70 - Vector2.ONE * r * 0.44
	_knob.modulate = Color("ffc861") if running else Color.WHITE
	_man.visible = mode == "walk"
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

# ---------- the buttons ----------
func _draw() -> void:
	var b := buttons()
	for n in b:
		var c: Vector2 = b[n][0]
		var r: float = b[n][1]
		var held: bool = _busy(n) or (n == "crouch" and low) or (n == "torch" and main.player.torch.visible)
		var ready_: bool = n == "eyes" and main.story.step in ["shut", "open"] or n == "use" and (mode != "walk" or _glow > 0.5)
		var a := 1.0 if held else (0.50 + 0.45 * _glow if n == "use" and mode == "walk" else (0.50 if n == "pause" else 0.62))
		var box := Rect2(c - Vector2.ONE * r, Vector2.ONE * r * 2.0)
		draw_texture_rect_region(SHEET, box, _cell("lit" if held or (ready_ and mode == "walk") else "disc"), Color(1, 1, 1, a))
		draw_texture_rect_region(SHEET, box.grow(r * (0.24 if n == "torch" else 0.18)), _cell("stand" if n == "crouch" and low else ("open" if n == "eyes" and main.story.lids.shut else n)), Color(1, 1, 1, minf(1.0, a + 0.25)))
