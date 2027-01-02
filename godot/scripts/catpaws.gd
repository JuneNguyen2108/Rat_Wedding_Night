class_name CatPaws extends Node3D
## The forepaws of a cat at the lower edge of its own sight (Chapter 4). coat: "" the black one, "white" his daughter.
var who: Player
var reach := 0.0                      ## 1: both stretched out, in the jump
var dig := 0.0                        ## 1: the claws are driven in
var _p: Array = []
var _up := 0.0
static func on(p: Player, coat := "") -> CatPaws:
	for c in p.hand.get_children(): if c is CatPaws or c is Paws: c.free()
	var q := CatPaws.new()
	q.who = p
	p.hand.add_child(q)
	for s in [-1, 1]:
		var m := Items.make("catpaw%s_%s" % [coat, "r" if s > 0 else "l"])
		q.add_child(m)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q._p.append(m)
	return q
func _process(dt: float) -> void:
	var fast := Vector2(who.velocity.x, who.velocity.z).length()
	_up = move_toward(_up, clampf(fast / 1.4, 0.0, 1.0), dt * 4.0)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var k := who._way * TAU / 1.25 + PI * i
		var tremble := dig * 0.0025 * sin(Time.get_ticks_msec() * 0.06 + i)
		_p[i].position = Vector3(-0.17 + s * (0.105 - 0.03 * reach) + tremble, -0.070 - 0.030 * (1.0 - _up) * (1.0 - dig) + 0.038 * _up * maxf(0.0, sin(k)) + 0.075 * reach + 0.012 * dig, 0.06 - 0.085 * _up * cos(k) - 0.13 * reach)
		_p[i].rotation = Vector3(0.22 - 0.40 * _up * sin(k) + 0.45 * reach + 0.18 * dig, PI + s * 0.14, 0)
