class_name StrokePad extends Control
## Copying 迎婚 in chalk: the next stroke is faint, he follows it with the hand.
## strict (the blackboard): the chalk goes where the hand really goes, every stroke gets a mark, and a bad character is rubbed out.
## Not strict (the guest book): the stroke completes itself as long as the hand follows.
signal finished
signal stroke
signal wiped                           ## the board is clean again
const CHARS := [[0, 7], [7, 18]]       ## which strokes belong to which character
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
var strict := false
var wiping := false
var marks := {}                        ## stroke -> how good it is, 0 to 1
var parts := {}                        ## stroke -> what the mark is made of (tests, tuning)
var ink := {}                          ## stroke -> chalk as it lies on the board: [place, width, how much is left] ...
var ghosts: Array = []                 ## what a cloth never quite takes off a blackboard
var _to := 0                           ## where this character ends
var _from := 0
var _run := 0.0                        ## how far the chalk has gone in this stroke
var _draw_on := false                  ## the chalk is on the board
var _held := false                     ## the button has been down since the last stroke
var _keyed := false                    ## this stroke is made with the arrow keys
var _pause := 0.0
var _rubbed := 0.0
var _rub_dir := Vector2.RIGHT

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

func way() -> float: return now * 1000.0 + (_run + _rubbed if strict else _way)
## Write one character (0 or 1). What was written of it before is gone.
func write(c: int) -> void:
	strict = true
	wiping = false
	_from = CHARS[c][0]
	_to = CHARS[c][1]
	for k in range(_from, _to): for d in [marks, parts, ink]: d.erase(k)
	now = _from
	_lift()
	_held = true                                          # a button still down from before does not count
	on = true
	hand = spot(now, 0)
## The mark of a character: long strokes count more, but one good line does not save a scribble.
func mark(c: int) -> float:
	var sum := 0.0
	var w := 0.0
	for k in range(CHARS[c][0], CHARS[c][1]):
		var l := sqrt(_len(k))
		sum += marks.get(k, 0.0) * l
		w += l
	return sum / w
func wipe(c: int) -> void:
	_from = CHARS[c][0]
	_to = CHARS[c][1]
	wiping = true
	_rubbed = 0.0
	on = true
func begin() -> void:
	on = true
	hand = spot(0, 0)

## Arrow keys: the button may be let go without any movement.
func lift(down: bool) -> void: if strict and on: _press(down, false)
func move(rel: Vector2, down: bool, keys := false) -> void:
	if not on: return
	if strict:
		if wiping: _rub(rel * (0.55 if keys else 0.30), down)
		else: _chalk(rel * 0.22, down, keys)
		return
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
# ---------- strict ----------
func _lift() -> void:
	_draw_on = false
	_way = 0.0
	_run = 0.0
## The button goes down or up. An arrow-key player may let go for a moment to change keys.
func _press(down: bool, keys: bool) -> void:
	if wiping: return
	if down:
		if _draw_on or _held: return
		_draw_on = true
		_keyed = keys
		hand = spot(now, 0)                                # he has put the chalk where the stroke begins
		ink[now] = [[hand, 1.0, 1.0]]
	else:
		_held = false
		if not _draw_on: return
		if _run < minf(8.0, _len(now) * 0.3):              # a tap, not a stroke
			ink.erase(now)
			_lift()
		elif not _keyed or _way > _len(now) * 0.88: _judge()
func _chalk(d: Vector2, down: bool, keys: bool) -> void:
	_press(down, keys)
	if not _draw_on or not down: return
	_keyed = keys
	if keys:                                               # eight directions are not enough for a brush stroke: the hand knows the way a little
		var along := (spot(now, _way + 5.0) - spot(now, maxf(0.0, _way - 1.0))).normalized()
		var f := d.dot(along)
		if f > 0.0: d = d * 0.45 + along * maxf(f, d.length() * 0.7) * 0.75
		else: d *= 0.35
		d += (spot(now, _way) - hand) * 0.10
	var to := (hand + d).clamp(Vector2(3, 3), size - Vector2(3, 3))
	var was := hand
	_run += was.distance_to(to)
	hand = to
	var last_ink: Vector2 = ink[now][-1][0]
	var l := _len(now)
	var n := int(last_ink.distance_to(hand) / 1.1)
	for i in n:
		var c := last_ink.lerp(hand, (i + 1.0) / n)
		ink[now].append([c, clampf(1.12 - d.length() * 0.035, 0.7, 1.05), 1.0])      # a quick hand leaves a thin line
		var best := c.distance_to(spot(now, _way))
		var a := _way
		for j in range(1, 13):                             # how far along the faint stroke he is
			var e := c.distance_to(spot(now, _way + j))
			if e < best:
				best = e
				a = _way + j
		if best < 16.0: _way = minf(a, l)
	var end := hand.distance_to(spot(now, l))
	if (_way >= l - 3.0 and end < 2.5) or (_way >= l - 1.5 and (end < 3.0 or end > 7.0)) or _run > maxf(l * 2.4, l + 45.0): _judge()
## Distance from the faint line, how much of it is covered, the right way round, and no longer than it should be.
func _judge() -> void:
	var l := _len(now)
	var pts: Array = ink[now].map(func(q): return q[0])
	var off_ := 0.0
	var first := 0.0
	var second := 0.0
	var step_ := maxi(1, pts.size() / 60)
	var seen := 0
	var guide: Array = []
	var g := 0.0
	while g <= l:
		guide.append(spot(now, g))
		g += 2.0
	for i in range(0, pts.size(), step_):
		var best := INF
		var at := 0
		for j in guide.size():
			var e: float = pts[i].distance_squared_to(guide[j])
			if e < best:
				best = e
				at = j
		off_ += sqrt(best)
		if i < pts.size() / 2: first += at / maxf(1.0, pts.size() / 2)
		else: second += at / maxf(1.0, pts.size() - pts.size() / 2)
		seen += 1
	off_ /= maxi(1, seen)
	var hit := 0
	for q: Vector2 in guide:
		for w: Vector2 in pts: if q.distance_squared_to(w) < 49.0:
			hit += 1
			break
	var cover := hit / float(guide.size())
	var right := second > first
	var long := _run / l
	marks[now] = minf(1.0 - smoothstep(2.0, 9.5, off_), minf(smoothstep(0.40, 0.92, cover), 1.0 - smoothstep(1.30, 2.3, long))) * (1.0 if right else 0.3)
	parts[now] = [snappedf(off_, 0.1), snappedf(cover, 0.01), snappedf(long, 0.01), right, snappedf(marks[now], 0.01)]
	_held = true
	_pause = 0.25
	_lift()
	now += 1
	stroke.emit()
	if now >= _to:
		on = false
		finished.emit()
## The cloth: chalk smears along with the hand before it goes.
func _rub(d: Vector2, down: bool) -> void:
	hand = (hand + d).clamp(Vector2(6, 6), size - Vector2(6, 6))
	if not down or d.length() < 0.05: return
	_rubbed += d.length()
	_rub_dir = _rub_dir.lerp(d.normalized(), 0.3)
	var left := 0
	var all := 0
	for k in range(_from, _to):
		for q in ink.get(k, []):
			all += 1
			if q[2] <= 0.0: continue
			var e: float = q[0].distance_to(hand)
			if e < RAG:
				q[2] -= d.length() * 0.055 * (1.2 - e / RAG)
				q[0] += d * 0.22
				q[1] = minf(q[1] + 0.03, 1.8)
				if q[2] <= 0.0: if ghosts.size() < 260 and randf() < 0.3: ghosts.append([q[0], randf_range(2.0, 4.5), randf_range(0.03, 0.07), _rub_dir])
			if q[2] > 0.0: left += 1
	if left <= all * 0.06 or _rubbed > 1500.0:
		for k in range(_from, _to): ink.erase(k)
		wiping = false
		on = false
		wiped.emit()
const RAG := 21.0
const BAD := 0.5                      ## below this she sends him back
const NEAT := 0.84
## Where there is still chalk (tests).
func dirty() -> Vector2:
	var best := Vector2.INF
	for k in range(_from, _to): for q in ink.get(k, []): if q[2] > 0.0 and q[0].distance_to(hand) < best.distance_to(hand): best = q[0]
	return best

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
	if strict:
		if on and not wiping and not _draw_on:
			hand = hand.move_toward(spot(now, 0), 330.0 * dt)
			_pause -= dt
			if _pause <= 0.0 and hand.distance_to(spot(now, 0)) < 1.0: _held = false        # the chalk is off the board and at the next stroke, also when he never let go
	elif on and _way == 0.0: hand = hand.move_toward(spot(now, 0), 160.0 * dt)   # the hand lifts and finds the next stroke by itself
	queue_redraw()

## In the browser every circle is a polygon of its own, and a board full of chalk came down to 15 pictures a second. There the dots are cut from one small picture and go to the card together.
static var _round: ImageTexture
func _dot(q: Vector2, r: float, c: Color) -> void:
	if not Place.web:
		draw_circle(q, r, c)
		return
	if not _round:
		var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32: for x in 32: im.set_pixel(x, y, Color(1, 1, 1, clampf(15.5 - Vector2(x - 15.5, y - 15.5).length(), 0.0, 1.0)))
		_round = ImageTexture.create_from_image(im)
	draw_texture_rect(_round, Rect2(q - Vector2(r, r) * 1.03, Vector2(r, r) * 2.06), false, c)
func _gap(at: Rect2, c: Color) -> void:
	if Place.web and _round: draw_texture_rect_region(_round, at, Rect2(12, 12, 8, 8), c)
	else: draw_rect(at, c)
func _line(k: int, upto: float, c: Color, w: float) -> void:
	var d := 0.0
	var total := _len(k)
	while d < minf(upto, total):
		var q := spot(k, d)
		var r := w * (0.75 + 0.25 * sin(d * 0.7 + k * 3.0)) * (1.0 if total - d > 8 else 0.55 + (total - d) / 18.0)
		_dot(q + Vector2(sin(d * 5.1 + k), cos(d * 4.3)) * 0.35, r, c)
		d += 1.1
	if chalk and c.a > 0.8:                               # chalk leaves gaps
		d = 0.0
		while d < minf(upto, total):
			if fmod(d * 7.31 + k * 1.7, 5.0) < 1.0: _gap(Rect2(spot(k, d) + Vector2(sin(d * 9.0), cos(d * 7.0)) * w * 0.6, Vector2.ONE), Color(0.17, 0.26, 0.22))
			d += 1.3
## Chalk where the hand really went.
func _chalk_line(k: int) -> void:
	var c := Color(0.17, 0.26, 0.22)
	var i := 0
	for q in ink[k]:
		i += 1
		if q[2] <= 0.0: continue
		_dot(q[0] + Vector2(sin(i * 5.6 + k), cos(i * 4.7)) * 0.35, thick * q[1] * (0.86 + 0.14 * sin(i * 0.77 + k * 3.0)), Color(colour, minf(1.0, q[2] * 1.1) * colour.a))
		if q[2] > 0.8 and (i * 37 + k * 11) % 23 < 4: _gap(Rect2(q[0] + Vector2(sin(i * 9.0), cos(i * 7.0)) * thick * 0.6, Vector2.ONE), c)
func _draw_strict() -> void:
	for g in ghosts: draw_line(g[0] - g[3] * g[1] * 2.0, g[0] + g[3] * g[1] * 2.0, Color(colour, g[2]), g[1])
	for k in ink: _chalk_line(k)
	if not on: return
	if wiping:
		var n := _rub_dir.angle()
		draw_set_transform(hand, n)
		draw_rect(Rect2(-11, -16, 22, 32), Color(0.50, 0.33, 0.24))       # a folded rag
		draw_rect(Rect2(-11, -16, 7, 32), Color(0.62, 0.44, 0.33))
		draw_rect(Rect2(-11, -16, 22, 32), Color(0.93, 0.93, 0.88, 0.5), false, 1.0)
		draw_set_transform(Vector2.ZERO)
		return
	_line(now, 999, Color(colour, 0.20 + 0.05 * sin(_t * 4.0)), thick - 0.1)
	var l := _len(now)
	if not _draw_on:                                                      # a spark runs ahead: from here to there
		_dot(spot(now, 0), 3.2 + sin(_t * 6.0) * 0.8, Color(1.0, 0.8, 0.4, 0.85))
		_dot(spot(now, fmod(_t * 45.0, l + 22.0)), 2.0, Color(1.0, 0.8, 0.4, 0.75))
	else: _dot(spot(now, l), 2.4 + sin(_t * 6.0) * 0.6, Color(1.0, 0.8, 0.4, 0.75))
	_dot(hand, 2.2, colour)
	draw_arc(hand, 4.6, 0, TAU, 12, Color(colour, 0.55), 1.0)
func _draw() -> void:
	if strict:
		_draw_strict()
		return
	for k in now: _line(k, 999, last if last.a > 0.0 and k == strokes.size() - 1 else colour, thick)
	if not on: return
	_line(now, 999, Color(colour, (0.12 if chalk else 0.22) + 0.05 * sin(_t * 4.0)), thick - 0.1)
	_line(now, _way, colour, thick)
	_dot(spot(now, _way), 3.0 + sin(_t * 6.0), Color(1.0, 0.8, 0.4, 0.8) if chalk else Color(0.7, 0.1, 0.05, 0.8))
	_dot(hand, 2.2, colour)
	draw_arc(hand, 4.6, 0, TAU, 12, Color(colour, 0.55), 1.0)
