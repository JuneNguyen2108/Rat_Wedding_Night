class_name Hunt extends Control
## Being noticed. Either: while they make their noise he may walk; when it breaks off they listen, and he must stand (and not turn his head, `turning`). Or (`sight`) they look for him.
## What they notice opens the eye at the top of the picture; wide open he is caught. Who they are he only sees with shut eyes (lids.gd, docs/2027-01-02-eyes-design.md).
## The story gives the noise, who listens, and a safe place to begin again (`back`); everything else happens here.
signal turned(quiet: bool)
signal died(kind: String)
var main
var on := false
var quiet := false                     ## they are silent now
var danger := 0.0
var beasts: Array = []                 ## those who listen: Beast, or anything with a place
var noise := Vector2(4.2, 6.5)         ## seconds he may walk
var hush := Vector2(2.0, 3.0)          ## seconds he must stand
var grace := 0.55                      ## he needs a moment to stop
var near := 0.0                        ## nearer than this to one of them is the end
var kind := "rats"                     ## which death
var back := Callable()                 ## puts him and them back to the last safe place
var unseen := Callable()               ## true: nobody can see him now (under a table, under a bed)
var eyes := true                       ## they see light and movement, not only hear it
var deaths := 0
var dying := false
var turning := false                   ## in the silence he may not even turn his head
var full := Callable()                 ## what happens when they have noticed him, instead of his death
var sight := 0.0                       ## more than 0: they make no pauses, they look for him; so far they see somebody who walks
var calm := Callable()                 ## for the bots: is this a good moment to go?
var level := 0.0                       ## dB of the noise
var extra := 0.0                       ## danger that comes from elsewhere, per second
var blind := false                     ## no eye at the top when they fall silent: he must find out for himself
var manual := false                    ## the story itself says when they are silent (flip())
var _loop: AudioStreamPlayer3D
var _from := Callable()
var _left := 5.0
var _since := 0.0
var _slide := 1.0
var _heart := 0.0
var _shown := -1
var _told := 0
var _low: AudioStreamPlayer
var _high: AudioStreamPlayer
var _run := 0                    ## which hunt this is
var _looked := Vector2.ZERO
var _spin := 0.0                 ## how fast he turns his head, radians a second

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false

## loop = the noise they make; from = where it comes from (a Node3D or a function that gives a place).
func begin(loop: String, from: Variant, who: Array, o := {}) -> void:
	_stop_sound()
	_run += 1
	on = true
	quiet = false
	danger = 0.0
	beasts = who
	noise = o.get("noise", Vector2(4.2, 6.5))
	hush = o.get("hush", Vector2(2.0, 3.0))
	grace = o.get("grace", 0.55)
	near = o.get("near", 0.0)
	kind = o.get("kind", "rats")
	eyes = o.get("eyes", true)
	level = o.get("db", 0.0)
	manual = o.get("manual", false)
	blind = o.get("blind", false)
	turning = o.get("turning", false)
	full = o.get("full", Callable())
	sight = o.get("sight", 0.0)
	calm = o.get("calm", func(): return true)
	_looked = Vector2(main.player.rotation.y, main.player.cam.rotation.x)
	unseen = o.get("unseen", Callable())
	deaths = 0
	_left = o.get("first", noise.y)
	_since = 0.0
	_from = from if from is Callable else func(): return (from as Node3D).global_position + Vector3.UP * 0.7
	if loop != "":
		_loop = Snd.src(loop, main.room, _from.call(), level, 2.6)
		_loop.max_distance = 60
	_low = _layer("hunt_low")
	_high = _layer("hunt_high")
	_wake(false)
func _layer(n: String) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	a.stream = Snd.stream(n)
	a.stream.loop = true
	a.bus = "World"
	a.volume_db = -70
	add_child(a)
	a.play()
	return a
func _stop_sound() -> void:
	if is_instance_valid(_loop): _loop.queue_free()
	for a in [_low, _high]: if is_instance_valid(a): a.queue_free()
	_loop = null
	_low = null
	_high = null
## The danger is over. The lamp stays as it is.
func end() -> void:
	_stop_sound()
	if on and quiet: _wake(false)
	on = false
	quiet = false
	danger = 0.0
	beasts = []
	back = Callable()
	extra = 0.0
	visible = false
	_mark()
func stop() -> void:
	end()
	dying = false
	_told = 0
func held_up() -> bool: return dying or main.story.held != null or main.story.job.on or main.hud.choosing or main.story.filming or main.story.busy

# ---------- what the bots and the hints ask ----------
## "" he may walk, "stand".
func advice() -> String:
	if not on or held_up(): return ""
	if sight > 0.0: return "stand" if beasts.any(func(b): return is_instance_valid(b) and sees(b, reach() + 0.8)) or not calm.is_valid() or not calm.call() else ""
	if quiet or not manual and _left < 0.35: return "stand"
	return ""
func press() -> void: pass

# ---------- the rule ----------
func flip(v: bool) -> void:
	if v == quiet: return
	quiet = v
	_since = 0.0
	_slide = 1.0
	if is_instance_valid(_loop):
		_loop.stream_paused = v
		_loop.pitch_scale = 1.0
	if v:
		if not blind:
			Snd.sfx("hush", _from.call(), -3)
			Snd.hold_breath(0.0, 0.08)
	else:
		if not blind: Snd.sfx("may_go", _from.call(), -2)
		Snd.sing(2.5)
	_wake(v)
	turned.emit(v)
func _wake(v: bool) -> void:
	for b in beasts:
		if not is_instance_valid(b) or not b is Beast: continue
		b.hold = v
		b.watch = null
		if v:
			b.set_meta("was", b.pose)
			if b.is_cat(): b.pose = "stand" if b.pose in ["walk", "stalk"] else b.pose
			else: b.pose = "sniff" if b.pose not in ["sit", "bow"] else b.pose
		elif b.has_meta("was"):
			b.pose = b.get_meta("was")
			b.remove_meta("was")
## Who is caught again and again is seen less far (scene 17 caught the filming bot eight times in a row).
func reach() -> float: return sight * clampf(1.15 - 0.15 * deaths, 0.5, 1.0)
## Does this one see him? It looks forward, and things stand between them.
func sees(b: Node3D, far := 7.0) -> bool:
	var p: Player = main.player
	if unseen.is_valid() and unseen.call(): return false
	var eye: Vector3 = b.head_at() if b is Beast else b.global_position + Vector3.UP
	var d: Vector3 = p.cam.global_position - eye
	if d.length() > far: return false
	if b is Beast and d.length() > 0.9 and (d * Vector3(1, 0, 1)).normalized().dot(b.global_basis.z.normalized()) < (0.30 if sight > 0.0 else -0.1): return false
	return main.player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, p.cam.global_position + Vector3.DOWN * 0.12, 1, [p.get_rid()])).is_empty()

func _process(dt: float) -> void:
	if not on or dying: return
	var p: Player = main.player
	if is_instance_valid(_loop): _loop.global_position = _from.call()
	if not held_up():
		_since += dt
		if not manual:
			_left -= dt
			if not quiet and is_instance_valid(_loop): _loop.pitch_scale = lerpf(0.70, 1.0, smoothstep(0.0, 0.8 + 0.3 * mini(deaths, 3), _left))      # it runs down before it stops
			if _left <= 0.0:
				flip(not quiet)
				_left = randf_range(hush.x, hush.y) if quiet else randf_range(noise.x, noise.y)
		var ease_ := 1.0 + 0.35 * maxi(0, deaths - 2)
		var up := 0.0
		var fast := Vector2(p.velocity.x, p.velocity.z).length()
		var now_ := Vector2(p.rotation.y, p.cam.rotation.x)
		_spin = lerpf(_spin, Vector2(wrapf(now_.x - _looked.x, -PI, PI), now_.y - _looked.y).length() / maxf(dt, 0.001), minf(1.0, dt * 14.0))
		_looked = now_
		if quiet and _since > grace * ease_:
			if fast > 0.25 and not (unseen.is_valid() and unseen.call() and p._low): up = (1.0 / 1.0 if fast > 1.3 else (1.0 / 1.35 if not p._low else 1.0 / 2.4))
			if turning and _spin > 0.55: up = maxf(up, 1.0 / 0.8)
		if sight > 0.0: for b in beasts: if is_instance_valid(b):
			var gap: float = b.global_position.distance_to(p.global_position)
			if sees(b, reach() if fast > 0.25 else 1.3 if p._low else 2.3): up = maxf(up, 1.0 / lerpf(0.35, 1.0, clampf((gap - 1.5) / reach(), 0.0, 1.0)))
			elif gap < 2.6 and fast > 2.2: up = maxf(up, 1.0 / 0.9)                        # it hears him run
		if near > 0.0:
			for b in beasts:
				if not is_instance_valid(b) or not (b as Node3D).is_visible_in_tree(): continue
				var d := Vector2(b.global_position.x - p.global_position.x, b.global_position.z - p.global_position.z).length()
				if d < near and not (unseen.is_valid() and unseen.call()): up = maxf(up, 2.6)
		up = maxf(up, extra)
		danger = clampf(danger + (up / ease_ if up > 0.0 else -0.55) * dt, 0.0, 1.0)
		if danger > 0.22: for b in beasts: if is_instance_valid(b) and b is Beast: b.watch = p
	if is_instance_valid(_low): _low.volume_db = move_toward(_low.volume_db, Snd._list.hunt_low.db + (-4.0 if quiet else -11.0) + 5.0 * danger, dt * 40.0)
	if is_instance_valid(_high): _high.volume_db = move_toward(_high.volume_db, -60.0 if danger < 0.05 else lerpf(-20.0, 0.0, danger) + Snd._list.hunt_high.db, dt * 90.0)
	_heart -= dt
	if danger > 0.12 and _heart <= 0.0:
		_heart = lerpf(0.95, 0.42, danger)
		main.pulse(0.25 + 0.55 * danger)
		Snd.sfx("near_drum", Vector3.INF, lerpf(-22.0, -10.0, danger), 0.62)
	_mark()
	if danger >= 1.0: _die()

func _die() -> void:
	if full.is_valid():
		var f := full
		danger = 0.0
		f.call()
		return
	dying = true
	deaths += 1
	danger = 0.0
	_mark()
	if is_instance_valid(_loop): _loop.stream_paused = true
	var me := _run
	await main.story._death(kind)
	dying = false                                                        # also when the danger ended, or another began, while he was being caught
	died.emit(kind)
	if not on or me != _run: return
	quiet = false
	_wake(false)
	if back.is_valid(): back.call()
	_left = noise.y + 1.0
	_since = 0.0
	if is_instance_valid(_loop):
		_loop.stream_paused = false
		_loop.pitch_scale = 1.0

# ---------- the eye at the top of the picture ----------
func _mark() -> void:
	visible = on and not dying and (quiet and not blind or danger > 0.02)
	var k := roundi(danger * 14.0) * 2 + int(quiet)
	if k == _shown: return
	_shown = k
	queue_redraw()
func _draw() -> void:
	var c := Vector2(size.x * 0.5, size.y * 0.085)
	var w := size.y * 0.052
	var open_ := lerpf(0.10, 0.62, danger)
	var col := Color("f2e6c8").lerp(Color("e2331c"), smoothstep(0.1, 0.8, danger))
	var up := PackedVector2Array()
	var down := PackedVector2Array()
	for i in 17:
		var x := i / 8.0 - 1.0
		up.append(c + Vector2(x * w, -(1.0 - x * x) * w * open_))
		down.append(c + Vector2(x * w, (1.0 - x * x) * w * open_))
	var all := up.duplicate()
	for i in range(15, 0, -1): all.append(down[i])
	draw_colored_polygon(all, Color(0.03, 0.02, 0.02, 0.75))
	if danger > 0.04:
		draw_circle(c, w * open_ * 0.86, col)
		draw_rect(Rect2(c - Vector2(w * 0.07, w * open_ * 0.74), Vector2(w * 0.14, w * open_ * 1.48)), Color(0.04, 0.01, 0.01))
	draw_polyline(up, col, 3.0, true)
	draw_polyline(down, col, 3.0, true)
