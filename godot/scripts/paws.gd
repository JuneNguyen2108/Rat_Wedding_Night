class_name Paws extends Node3D
## The forepaws of a rat at the lower edge of his own sight. They run when he runs.
var who: Player
var _p: Array = []
var _up := 0.0
static func on(p: Player) -> Paws:
	for c in p.hand.get_children(): if c is Paws: c.free()
	var q := Paws.new()
	q.who = p
	p.hand.add_child(q)
	for s in [-1, 1]:
		var m := Items.make("ratpaw_r" if s > 0 else "ratpaw_l")
		q.add_child(m)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q._p.append(m)
	return q
func _process(dt: float) -> void:
	var fast := Vector2(who.velocity.x, who.velocity.z).length()
	_up = move_toward(_up, clampf(fast / 1.6, 0.0, 1.0), dt * 5.0)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var k := who._way * TAU / 1.1 + PI * i
		_p[i].position = Vector3(-0.17 + s * 0.085, -0.036 - 0.022 * (1.0 - _up) + 0.030 * _up * maxf(0.0, sin(k)), 0.10 - 0.075 * _up * cos(k))
		_p[i].rotation = Vector3(0.20 - 0.35 * _up * sin(k), PI + s * 0.18, 0)
