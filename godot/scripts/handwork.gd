class_name Handwork extends Control
## Small jobs done with the hand itself, not by holding a key: turn a screw, bend, fold, pull, rub, push a plug in.
## The mouse moves the hand while the left button (or E) is down; the arrow keys do the same for whoever has no mouse.
signal slipped                         ## the wrong way round, too fast, or let go
const CREAM := Color("f2e6c8")
const RED := Color("d8432a")
const GOLD := Color("ffcf72")
var kind := ""                         ## turn, drag, pull, rub, aim
var on := false
var done := 0.0                        ## 0 to 1
var way := 1.0                         ## turn: 1 clockwise, -1 the other way
var turns := 2.0
var paths: Array = []                  ## drag, pull: directions, one after another
var strokes := 6                       ## rub: how many times to and fro
var axis := Vector2.RIGHT
var _hand := Vector2.ZERO              ## in units of the ring, 0,0 is the middle
var _val := 0.0
var _part := 0
var _bad := 0.0                        ## how long the hand is shown red
var _wrong := 0.0
var _haste := 0.0
var _slips := 0
var _side := 1.0
var _t := 0.0
var _down := false
var _moved := 0.0
var _gone := Vector2.ZERO              ## turn: the last bit of the way, and the one before it
var _last := Vector2.ZERO
var _bow := 0.0

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false

func begin(k: String, o := {}) -> void:
	kind = k
	on = true
	visible = true
	done = 0.0
	way = o.get("way", 1.0)
	turns = o.get("turns", 2.0)
	paths = o.get("paths", [Vector2.RIGHT])
	strokes = o.get("strokes", 6)
	axis = o.get("axis", Vector2.RIGHT)
	_val = 0.0
	_part = 0
	_bad = 0.0
	_wrong = 0.0
	_haste = 0.0
	_slips = 0
	_gone = Vector2.ZERO
	_last = Vector2.ZERO
	_bow = 0.0
	_side = 1.0
	_hand = {"turn": Vector2(0, -1), "aim": Vector2(-0.9, 0.7), "rub": -axis}.get(k, Vector2.ZERO)
	if k in ["drag", "pull"]: _hand = -paths[0]
func end() -> void:
	on = false
	visible = false

func _ring() -> float: return size.y * 0.18
func _slip() -> void:
	_slips += 1
	_bad = 0.6
	slipped.emit()

## The hand has moved by so many pixels.
func move(rel: Vector2, down: bool) -> void:
	if not on or done >= 1.0: return
	_down = down
	_push(rel * 0.0075)
## Arrow keys. For a turn, right is clockwise.
func keys(d: Vector2, down: bool, dt: float) -> void:
	if not on or done >= 1.0: return
	_down = down
	if d == Vector2.ZERO: return
	if kind == "turn": _turn(d.x * 4.2 * dt)
	else: _push(d * (1.8 if kind == "pull" else 2.4) * dt)              # held down it is too fast for the sleeper: tap

func _turn(a: float) -> void:
	_hand = _hand.rotated(a)
	if not _down: return
	if a * way >= 0.0:
		_val += minf(absf(a), 0.5)
		_wrong = maxf(0.0, _wrong - absf(a))
	else:                                                        # the wrong way: the screw comes back
		_val = maxf(0.0, _val - absf(a))
		_wrong += absf(a)
		_bad = 0.3
		if _wrong > 1.2:
			_wrong = 0.0
			_slip()
	done = clampf(_val / (turns * TAU), 0.0, 1.0)
func _push(r: Vector2) -> void:
	match kind:
		"turn":
			_gone += r
			if _gone.length() < 0.085: return                    # about 11 pixels: less than that has no direction
			var was := _hand
			var to := _hand + _gone
			var bow := clampf(_last.angle_to(_gone), -0.8, 0.8) if _last != Vector2.ZERO else 0.0
			_last = _gone
			_gone = Vector2.ZERO
			var a := was.angle_to(to) if to.length() > 0.35 else 0.0
			if absf(bow) > absf(a) * 1.8 and bow * _bow > 0.0: a = bow       # small quick circles count like big ones round the ring
			_bow = bow
			_hand = was.normalized() * clampf(to.length(), 0.8, 1.15) if to.length() > 0.35 else was
			_turn(a)
		"drag", "pull":
			var d: Vector2 = paths[_part]
			if not _down: return
			var go := r.dot(d)
			_moved += absf(go)
			_hand += d * go
			var u := clampf((_hand.dot(d) + 1.0) * 0.5, 0.0, 1.0)
			_hand = d * (u * 2.0 - 1.0)
			_set_part(u)
		"rub":
			if not _down: return
			var u := clampf(_hand.dot(axis) + r.dot(axis), -1.0, 1.0)
			_hand = axis * u
			if u * _side > 0.82:
				_side = -_side
				_val += 1.0
				done = clampf(_val / strokes, 0.0, 1.0)
		"aim": _hand = (_hand + r).limit_length(1.5)
func _set_part(u: float) -> void:
	done = (_part + u) / paths.size()
	if u >= 0.985:
		_part += 1
		if _part >= paths.size(): done = 1.0
		else: _hand = -paths[_part]

func _process(dt: float) -> void:
	if not on or done >= 1.0: return
	_t += dt
	_bad = maxf(0.0, _bad - dt)
	match kind:
		"pull":                                                  # slowly, or he wakes up
			_haste = lerpf(_haste, _moved / maxf(dt, 0.001), minf(1.0, dt * 5.0))
			_moved = 0.0
			if _haste > _limit():
				_haste = 0.0
				_hand = _hand.move_toward(-paths[_part], 0.8)
				done = (_part + (_hand.dot(paths[_part]) + 1.0) * 0.5) / paths.size()
				_slip()
		"drag":
			if not _down and _hand.dot(paths[_part]) > -1.0: _hand = _hand.move_toward(-paths[_part], dt * 1.6)
		"aim":                                                   # the hand is not steady after such a night
			_hand += Vector2(sin(_t * 2.3) + 0.6 * sin(_t * 5.1), cos(_t * 1.9) + 0.6 * sin(_t * 4.3)) * 0.22 * dt
			_val = _val + dt if _down and _hand.length() < 0.26 else maxf(0.0, _val - dt * 0.8)
			done = clampf(_val / 0.7, 0.0, 1.0)
	queue_redraw()
func _limit() -> float: return 1.5 + 0.35 * mini(_slips, 6)

## What a careful player would do next: [movement in pixels, button]. For the tests.
func guide() -> Array:
	if done >= 1.0 or (kind in ["pull", "drag"] and _part >= paths.size()): return [Vector2.ZERO, false]
	match kind:
		"turn": return [(_hand.rotated(way * 0.10) - _hand) / 0.0075, true]
		"pull": return [paths[_part] * 0.012 / 0.0075, true]
		"drag": return [paths[_part] * 9.0, true]
		"rub": return [axis * _side * 14.0, true]
		"aim": return [(-_hand).limit_length(0.05) / 0.0075, _hand.length() < 0.2]
	return [Vector2.ZERO, false]

# ---------- the drawing ----------
const INK := Color(0.07, 0.045, 0.03)
func _arrow(p: Vector2, d: Vector2, s: float, c: Color) -> void:      ## a chevron with a dark edge
	var n := d.orthogonal()
	for q in [[1.35, Color(INK, c.a * 0.8)], [1.0, c]]:
		var k: float = s * q[0]
		draw_colored_polygon(PackedVector2Array([p + d * k, p - d * k * 0.35 + n * k * 0.9, p - d * k * 0.8 + n * k * 0.9, p + d * k * 0.35, p - d * k * 0.8 - n * k * 0.9, p - d * k * 0.35 - n * k * 0.9]), q[1])
func _bar(a: Vector2, b: Vector2, w: float, c: Color) -> void:        ## a line with round ends
	draw_line(a, b, c, w)
	draw_circle(a, w * 0.5, c)
	draw_circle(b, w * 0.5, c)
## His hand: open while it only follows, a fist when it has hold of the thing.
func _fist(p: Vector2, r: float) -> void:
	var c := RED if _bad > 0.0 else (GOLD if _down else CREAM)
	if not _down: draw_arc(p, r * (0.33 + 0.03 * sin(_t * 6.0)), 0, TAU, 28, Color(c, 0.7), r * 0.02)
	for q in [[r * 0.035, INK], [0.0, c]]:
		var g: float = q[0]
		for i in 4:
			var f := p + Vector2((i - 1.5) * r * 0.072, -r * 0.06)
			_bar(f, f + Vector2((i - 1.5) * r * (0.0 if _down else 0.022), -r * ((0.035 if _down else 0.155) - 0.012 * absf(i - 1.4))), r * 0.062 + g * 2.0, q[1])
		_bar(p + Vector2(-r * 0.10, r * 0.05), p + (Vector2(r * 0.03, r * 0.015) if _down else Vector2(-r * 0.20, -r * 0.04)), r * 0.065 + g * 2.0, q[1])
		_bar(p + Vector2(-r * 0.045, r * 0.035), p + Vector2(r * 0.045, r * 0.035), r * 0.20 + g * 2.0, q[1])
	if _down: for i in 3: draw_line(p + Vector2((i - 1.0) * r * 0.072, -r * 0.115), p + Vector2((i - 1.0) * r * 0.072, -r * 0.03), INK, r * 0.014)
func _track(m: Vector2, d: Vector2, r: float) -> void:
	_bar(m - d * r * 1.02, m + d * r * 1.02, r * 0.25, Color(INK, 0.78))
	_bar(m - d * r * 1.02, m + d * r * 1.02, r * 0.17, Color(CREAM, 0.20))
func _pips(m: Vector2, n: int, have: float, r: float) -> void:
	for i in n:
		var c := m + Vector2((i - (n - 1) * 0.5) * r * 0.16, 0)
		draw_circle(c, r * 0.062, Color(INK, 0.8))
		draw_circle(c, r * 0.042, GOLD if i < have else Color(CREAM, 0.35))
func _draw() -> void:
	if not on or done >= 1.0: return
	var m := size * Vector2(0.5, 0.46)
	var r := _ring()
	match kind:
		"turn":
			var hot := RED if _bad > 0.0 else GOLD
			draw_arc(m, r, 0, TAU, 64, Color(INK, 0.78), r * 0.24, true)
			draw_arc(m, r, 0, TAU, 64, Color(CREAM, 0.20), r * 0.16)
			if done > 0.0: draw_arc(m, r, -PI / 2, -PI / 2 + way * TAU * done, 64, hot, r * 0.11)
			for i in 3:                                          # three arrows run ahead, the way it has to go
				var a := _hand.angle() + way * (0.52 + i * 0.36 + 0.08 * sin(_t * 5.0))
				_arrow(m + Vector2.from_angle(a) * r, Vector2.from_angle(a + way * PI / 2), r * 0.105, Color(hot, 0.95 - i * 0.22))
			draw_circle(m, r * 0.44, Color(INK, 0.85))           # the head of the screw
			draw_circle(m, r * 0.39, Color(0.46, 0.45, 0.42))
			draw_circle(m - Vector2(r, r) * 0.025, r * 0.35, Color(0.66, 0.65, 0.61))
			draw_arc(m - Vector2(r, r) * 0.02, r * 0.31, PI * 0.9, PI * 1.65, 16, Color(0.88, 0.87, 0.82), r * 0.03)
			var s := _hand.normalized() * r * 0.25
			for k in [s, s.orthogonal()]: draw_line(m - k, m + k, Color(0.13, 0.12, 0.11), r * 0.085)
			_fist(m + _hand.normalized() * r, r)
		"drag", "pull":
			var d: Vector2 = paths[_part]
			_track(m, d, r)
			draw_arc(m + d * r, r * 0.17, 0, TAU, 28, Color(GOLD, 0.55 + 0.35 * sin(_t * 5.0)), r * 0.035)      # to here
			for i in 3: _arrow(m + d * r * (-0.75 + fmod(_t * 0.7 + i / 3.0, 1.0) * 1.5), d, r * 0.085, Color(GOLD, 0.8 * sin(PI * fmod(_t * 0.7 + i / 3.0, 1.0))))
			if _hand.dot(d) > -0.97: _bar(m - d * r, m + _hand * r, r * 0.09, RED if _bad > 0.0 else GOLD)
			if kind == "pull":                                   # how loudly he pulls: green, and red is too much
				var h := clampf(_haste / _limit(), 0.0, 1.0)
				var q := Rect2(m + Vector2(r * 0.55, -r * 0.9), Vector2(r * 0.17, r * 1.8))
				draw_rect(q.grow(r * 0.04), Color(INK, 0.82))
				draw_rect(Rect2(q.position, Vector2(q.size.x, q.size.y * 0.25)), Color(RED, 0.45))
				draw_rect(Rect2(q.position + Vector2(0, q.size.y * (1.0 - h)), Vector2(q.size.x, q.size.y * h)), Color("8fae6a").lerp(RED, smoothstep(0.55, 0.85, h)))
			if paths.size() > 1: _pips(m + Vector2(0, -r * 1.42), paths.size(), _part, r)
			_fist(m + _hand * r, r)
		"rub":
			_track(m, axis, r)
			for i in 2: _arrow(m + axis * _side * r * (0.55 + i * 0.22 + 0.05 * sin(_t * 6.0)), axis * _side, r * 0.10, Color(GOLD, 0.95 - i * 0.3))
			_pips(m + axis.orthogonal().abs() * r * 0.42, strokes, _val, r)
			_fist(m + _hand * r, r)
		"aim":
			var near := _hand.length() < 0.26
			var f := Rect2(m - Vector2(r * 0.38, r * 0.27), Vector2(r * 0.76, r * 0.54))          # the socket
			draw_rect(f.grow(r * 0.05), Color(INK, 0.85))
			draw_rect(f, Color("e3dcc4"))
			draw_rect(f.grow(-r * 0.045), GOLD if near else Color("b9b093"), false, r * 0.03)
			for s in [-1, 1]: draw_circle(m + Vector2(s * r * 0.13, 0), r * 0.055, INK)
			if done > 0.0: draw_arc(m, r * 0.56, -PI / 2, -PI / 2 + TAU * done, 40, GOLD, r * 0.09)
			var p := m + _hand * r                               # the plug, seen from behind, with its lead
			var c := Color(RED if _bad > 0.0 else Color("3b3833"), 0.62 if near else 0.9)
			draw_polyline(PackedVector2Array([p + Vector2(0, r * 0.1), p + Vector2(r * 0.05, r * 0.5), p + Vector2(r * 0.25, r * 0.95), p + Vector2(r * 0.2, r * 1.5)]), INK, r * 0.07)
			_bar(p - Vector2(r * 0.12, 0), p + Vector2(r * 0.12, 0), r * 0.30, Color(CREAM, 0.9))
			_bar(p - Vector2(r * 0.12, 0), p + Vector2(r * 0.12, 0), r * 0.24, c)
			for s in [-1, 1]: draw_circle(p + Vector2(s * r * 0.13, 0), r * 0.045, Color("d9b65a"))
