class_name StrokePad extends Control
## Copying 迎婚 in chalk: the next stroke is faint, he follows it with the hand.
signal finished
signal stroke
const S := [
	[[48, 12], [36, 24]], [[36, 24], [36, 64], [48, 54]], [[58, 20], [82, 20], [82, 56], [75, 51]], [[58, 20], [58, 78]], [[14, 14], [23, 25]], [[8, 40], [25, 40], [14, 58], [22, 68], [10, 85]], [[10, 85], [30, 80], [92, 89]],
	[[124, 10], [112, 52], [134, 84]], [[135, 30], [110, 86]], [[103, 39], [143, 37]], [[184, 8], [154, 17]], [[154, 17], [154, 47], [164, 41]], [[154, 31], [193, 29]], [[172, 14], [180, 42], [192, 48], [193, 39]], [[156, 55], [156, 93]], [[156, 55], [187, 55], [187, 93]], [[156, 73], [187, 73]], [[156, 91], [187, 91]]]
## his own name, DŨNG
const NAME := [[[0, 0], [0, 60]], [[0, 0], [22, 3], [34, 18], [34, 42], [22, 57], [0, 60]], [[54, 0], [54, 42], [62, 58], [74, 61], [86, 56], [92, 42], [92, 0]], [[58, -13], [66, -20], [74, -14], [82, -9], [90, -17]],
	[[114, 60], [114, 0], [150, 60], [150, 0]], [[208, 9], [193, 0], [180, 6], [172, 24], [173, 42], [182, 57], [196, 61], [208, 53], [209, 35], [194, 35]]]
var strokes := S
var unit := Vector2(1.18, 1.45)
var off := Vector2(10, 18)
var colour := Color(0.95, 0.95, 0.9)
var last := Color(0, 0, 0, 0)          ## the finished last stroke in another colour
var chalk := true
var thick := 2.7
var now := 0
var on := false
var hand := Vector2(40, 40)
var _way := 0.0
var _t := 0.0
var _dust: Array = []

func _ready() -> void: if chalk: size = Classroom.PAD
func _p(q: Array) -> Vector2: return Vector2(q[0], q[1]) * unit + off
func _len(k: int) -> float:
	var l := 0.0
	for i in strokes[k].size() - 1: l += _p(strokes[k][i]).distance_to(_p(strokes[k][i + 1]))
	return l
func spot(k: int, d: float) -> Vector2:
	for i in strokes[k].size() - 1:
		var a := _p(strokes[k][i])
		var b := _p(strokes[k][i + 1])
		var l := a.distance_to(b)
		if d <= l: return a.lerp(b, d / maxf(l, 0.01))
		d -= l
	return _p(strokes[k][-1])

func way() -> float: return now * 1000.0 + _way
func begin() -> void:
	on = true
	hand = spot(0, 0)

func move(rel: Vector2, down: bool) -> void:
	if not on: return
	hand = (hand + rel * 0.22).clamp(Vector2(4, 4), size - Vector2(4, 4))
	if not down: return
	var goal := spot(now, _way + 7.0)
	if hand.distance_to(spot(now, _way)) > 17.0: return
	var d := (goal - spot(now, _way))
	if d.length() < 0.01 or rel.dot(d) > 0.0:
		_way += minf(rel.length() * 0.22, 5.0)
		_dust.append(spot(now, _way))
		hand = hand.lerp(spot(now, _way), 0.35)
	_next()
## The hand goes on without him.
func by_itself(d: float) -> void:
	if not on: return
	_way += d
	hand = spot(now, _way)
	_next()
func _next() -> void:
	if _way >= _len(now) - 1.5:
		now += 1
		_way = 0.0
		stroke.emit()
		if now >= strokes.size():
			on = false
			finished.emit()

func _process(dt: float) -> void:
	_t += dt
	if on and _way == 0.0: hand = hand.move_toward(spot(now, 0), 160.0 * dt)   # the hand lifts and finds the next stroke by itself
	queue_redraw()

func _line(k: int, upto: float, c: Color, w: float) -> void:
	var d := 0.0
	var total := _len(k)
	while d < minf(upto, total):
		var q := spot(k, d)
		var r := w * (0.75 + 0.25 * sin(d * 0.7 + k * 3.0)) * (1.0 if total - d > 8 else 0.55 + (total - d) / 18.0)
		draw_circle(q + Vector2(sin(d * 5.1 + k), cos(d * 4.3)) * 0.35, r, c)
		d += 1.1
	if chalk and c.a > 0.8:                               # chalk leaves gaps
		d = 0.0
		while d < minf(upto, total):
			if fmod(d * 7.31 + k * 1.7, 5.0) < 1.0: draw_rect(Rect2(spot(k, d) + Vector2(sin(d * 9.0), cos(d * 7.0)) * w * 0.6, Vector2.ONE), Color(0.17, 0.26, 0.22))
			d += 1.3
func _draw() -> void:
	for k in now: _line(k, 999, last if last.a > 0.0 and k == strokes.size() - 1 else colour, thick)
	if not on: return
	_line(now, 999, Color(colour, (0.12 if chalk else 0.22) + 0.05 * sin(_t * 4.0)), thick - 0.1)
	_line(now, _way, colour, thick)
	draw_circle(spot(now, _way), 3.0 + sin(_t * 6.0), Color(1.0, 0.8, 0.4, 0.8) if chalk else Color(0.7, 0.1, 0.05, 0.8))
	draw_circle(hand, 2.2, colour)
	draw_arc(hand, 4.6, 0, TAU, 12, Color(colour, 0.55), 1.0)
