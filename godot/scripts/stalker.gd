class_name Stalker extends Node
## Somebody who is only there when his eyes are shut, and who comes after him. Looked at with shut eyes it stands still; looked away from, or with open eyes, it comes nearer.
## It walks where he walked. Near enough, it has him (hunt._die).
var main
var b: Beast
var going := false
var pace := 0.5                     ## metres a second
var reach := 0.72                   ## so near is the end
var far := 4.5                      ## farther off it hurries
var rest := 1.3                     ## after he has looked away it needs so long to begin again
var gap := 99.0
var sound := "claws_wood"
var loud := -4.0
var held_back := 0.0
var seen := 0.0                     ## how long he has been looking at it
var _trail: Array = []
var _wait := 0.0
var _way := 0.0
var _beat := 0.0
static func make(st: Node, who: Beast, o := {}) -> Stalker:
	var s := Stalker.new()
	s.main = st.main
	s.b = who
	for k in o: s.set(k, o[k])
	st.room.add_child(s)
	return s
func come() -> void:
	going = true
	_wait = 0.9
	seen = 0.0
	# the part of his way that is nearest to it is where it begins
	var k := 0
	for i in _trail.size(): if (_trail[i] - b.position).length() < (_trail[k] - b.position).length(): k = i
	_trail = _trail.slice(k)
func rest_at(at: Vector3, yaw: float, pose := "sit") -> void:
	going = false
	gap = 99.0
	_trail.clear()
	b.position = at
	b.rotation.y = yaw
	b.pose = pose
	b.watch = null
func watched() -> bool: return main.story.lids.sees(b.global_position + Vector3.UP * 0.5, 0.60)
func _physics_process(dt: float) -> void:
	var p: Player = main.player
	if not is_instance_valid(b): return
	var here := p.global_position
	if _trail.is_empty() or (here - _trail[-1]).length() > 0.3: _trail.append(here)
	if _trail.size() > 200 and not going: _trail = _trail.slice(100)
	if not going: return
	var h: Hunt = main.story.hunt
	gap = Vector2(here.x - b.global_position.x, here.z - b.global_position.z).length()
	if h.held_up():
		b.pose = "stand"
		return
	var look := watched()
	seen = seen + dt if look else 0.0
	if look: _wait = rest
	else: _wait -= dt
	var v := 0.0
	if _wait <= 0.0: v = pace * (1.8 if gap > far else 1.0) * (1.0 - 0.12 * mini(h.deaths, 3))
	b.pose = "walk" if v > 0.0 else "stand"
	b.speed = maxf(v, 0.4)
	b.watch = p if gap < 2.4 else null
	while v > 0.0:
		var to: Vector3 = _trail[0] if _trail.size() > 1 and gap > 1.0 else here
		var d := (to - b.position) * Vector3(1, 0, 1)
		if d.length() < 0.16 and _trail.size() > 1 and gap > 1.0:
			_trail.pop_front()
			continue
		if d.length() > 0.01:
			b.position += d.normalized() * minf(v * dt, d.length())
			b.position.y = move_toward(b.position.y, here.y, dt)
			b.rotation.y = lerp_angle(b.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 7.0))
		break
	if v > 0.0:
		_way += v * dt
		if _way > 0.34:
			_way = 0.0
			Snd.sfx(sound, b.global_position + Vector3.UP * 0.1, loud + 4.0 * smoothstep(3.0, 1.0, gap), 0.9)
	var close := smoothstep(3.0, reach, gap)
	main.story.lids.fear = close
	_beat -= dt
	if close > 0.08 and _beat <= 0.0:
		_beat = lerpf(1.0, 0.40, close)
		main.pulse(0.2 + 0.5 * close)
		Snd.sfx("near_drum", Vector3.INF, lerpf(-20.0, -8.0, close), 0.62)
	if gap < reach and not look:
		going = false
		main.story.lids.fear = 0.0
		main.story.lids.put(false, true)
		h._die()
