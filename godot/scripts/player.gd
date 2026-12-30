class_name Player extends CharacterBody3D
## Dũng, first person. Eye 1.60 m; walks, runs, crouches, sits, looks at things (layer 2), holds things and lights a small phone torch.
signal stepped(hard: float)
const WALK := 1.7
const RUN := 3.4
const CROUCH := 0.9
const REACH := 2.1
const EYE := 1.60
const EYE_LOW := 0.72
const KEYS := {"fwd": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "run": [KEY_SHIFT],
	"crouch": [KEY_CTRL, KEY_C], "use": [KEY_E], "torch": [KEY_F], "phone": [KEY_P], "notes": [KEY_TAB], "skip": [KEY_SPACE, KEY_ENTER]}
var target: Dictionary = {}      ## the entry looked at, empty when nothing
var frozen := false              ## may not walk
var still := false               ## may not look round either
var seat := Vector3.INF          ## set while sitting; where he stands up again
var can_rise := true
var can_run := true
var yaw_mid := 0.0
var yaw_reach := PI              ## how far he can turn while sitting
var speed_scale := 1.0
var _way := 0.0
var _low := false
var _shake := 0.0
var _held := 0.0
var _last := Vector3.INF               ## where he stood half a second ago, and before that
var _ground := Vector3.INF
var _kick := Vector3.ZERO
var _t := 0.0
var _sway := Vector2.ZERO
var _pull: Tween
var _lens: Tween
var roll := 0.0                  ## the horizon leans, in radians
var drift := 0.0                 ## his feet go sideways, metres per second
@onready var cam := Camera3D.new()
@onready var torch := SpotLight3D.new()
@onready var body := CollisionShape3D.new()
@onready var hand := Node3D.new()

static func keys() -> void:
	for a in KEYS:
		if InputMap.has_action(a): continue
		InputMap.add_action(a)
		for k in KEYS[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)

func _ready() -> void:
	keys()
	floor_snap_length = 0.35
	var c := CapsuleShape3D.new()
	c.radius = 0.2
	c.height = 1.68
	body.shape = c
	body.position.y = 0.84
	add_child(body)
	cam.fov = 62
	cam.near = 0.03
	cam.far = 90
	cam.position.y = EYE
	cam.cull_mask = 0xFFFFF & ~(1 << 10) & ~(1 << 11)      # layers 11 and 12 are only for mirrors
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(cam)
	torch.light_color = Color(0.8, 0.9, 1.0)
	torch.light_energy = 1.6
	torch.spot_range = 6
	torch.spot_angle = 24
	torch.shadow_enabled = true
	torch.visible = false
	cam.add_child(torch)
	torch.position = Vector3(0.12, -0.12, 0)
	cam.add_child(hand)
	hand.position = Vector3(0.17, -0.19, -0.42)

func look(rel: Vector2) -> void:
	if still: return
	var k: float = 0.0022 * Save.settings.mouse * (cam.fov / 62.0)
	rotate_y(-rel.x * k)
	if seat != Vector3.INF and yaw_reach < PI: rotation.y = yaw_mid + clampf(wrapf(rotation.y - yaw_mid, -PI, PI), -yaw_reach, yaw_reach)
	cam.rotation.x = clampf(cam.rotation.x - rel.y * k * (-1.0 if Save.settings.invert else 1.0), -1.45, 1.45)
	_sway = (_sway + rel * 0.00025).clamp(Vector2(-0.03, -0.03), Vector2(0.03, 0.03))

## Turn the eyes to a point.
func look_to(p: Vector3, seconds := 0.8) -> void:
	var d := p - cam.global_position
	if _pull: _pull.kill()
	_pull = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_pull.tween_property(self, "rotation:y", rotation.y + wrapf(atan2(-d.x, -d.z) - rotation.y, -PI, PI), seconds)
	_pull.tween_property(cam, "rotation:x", clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.4, 1.4), seconds)
	await get_tree().create_timer(seconds, false).timeout

func zoom(fov: float, seconds := 0.6) -> void:
	if _lens: _lens.kill()
	_lens = create_tween()
	_lens.tween_property(cam, "fov", fov, seconds).set_trans(Tween.TRANS_SINE)

## As he was made: every scene starts from here, whatever the last one did to him.
func reset() -> void:
	for t in [_pull, _lens]: if t: t.kill()
	if seat != Vector3.INF: _free()
	frozen = false
	still = false
	can_rise = true
	can_run = true
	yaw_reach = PI
	speed_scale = 1.0
	roll = 0.0
	drift = 0.0
	_shake = 0.0
	cam.fov = 62
	cam.rotation = Vector3.ZERO
	cam.position = Vector3(0, EYE, 0)
	velocity = Vector3.ZERO
	set_physics_process(true)
	torch.visible = false
	target = {}
func shake(v: float) -> void: _shake = maxf(_shake, v if Save.settings.shake else v * 0.15)

func put(p: Vector3, yaw := 0.0, tilt := 0.0) -> void:
	if seat != Vector3.INF: _free()
	global_position = p
	velocity = Vector3.ZERO
	rotation.y = yaw
	cam.rotation.x = tilt
	if p != _ground: _ground = Vector3.INF; _last = Vector3.INF      # another place
	reset_physics_interpolation()

func sit(p: Vector3, yaw: float, rise := true, turn := PI, tilt := -0.25) -> void:
	seat = global_position if seat == Vector3.INF else seat
	can_rise = rise
	yaw_mid = yaw
	yaw_reach = turn
	global_position = p
	rotation.y = yaw
	cam.position.y = 0.62
	cam.rotation.x = tilt
	velocity = Vector3.ZERO
	body.disabled = true
	reset_physics_interpolation()

func _free() -> void:
	seat = Vector3.INF
	body.disabled = false
	cam.position.y = EYE

func stand(p := Vector3.INF) -> void:
	if seat == Vector3.INF: return
	global_position = seat if p == Vector3.INF else p
	_free()
	reset_physics_interpolation()

func _low_ceiling() -> bool:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.5, global_position + Vector3.UP * 1.72, 1, [get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(q).is_empty()

const STEP := 0.32
## A kerb, a platform, a doorstep: he lifts his foot. The eye follows a moment later.
func _step_up(on: Vector3, dt: float) -> void:
	if not is_on_floor() or _low or on.length() < 0.3 or not test_move(global_transform, on * dt): return
	var up := Vector3.UP * STEP
	if test_move(global_transform, up): return
	var t := global_transform.translated(up)
	var fwd := on.normalized() * 0.09
	if test_move(t, fwd): return
	var hit := KinematicCollision3D.new()
	if not test_move(t.translated(fwd), -up, hit) or hit.get_normal().y < 0.72: return      # the capsule is round: it meets the edge on its side
	var rise := STEP - hit.get_travel().length()
	if rise < 0.03: return
	var top := global_position + on.normalized() * 0.32 + Vector3.UP * (rise + 0.12)          # a floor to stand on, not a rail to climb over
	var q := PhysicsRayQueryParameters3D.create(top, top + Vector3.DOWN * 0.24, 1, [get_rid()])
	var g := get_world_3d().direct_space_state.intersect_ray(q)
	if g.is_empty() or g.normal.y < 0.8: return
	global_position += fwd + Vector3.UP * (rise + 0.004)
	cam.position.y -= rise

func _physics_process(dt: float) -> void:
	var dir := Vector2.ZERO if frozen else Input.get_vector("left", "right", "fwd", "back")
	if seat != Vector3.INF:
		if dir.length() > 0.5 and can_rise: stand()
		_aim()
		return
	var want := Input.is_action_pressed("crouch") and not frozen
	if want != _low and (want or not _low_ceiling()):
		_low = want
		body.shape.height = 0.9 if want else 1.68
		body.position.y = body.shape.height * 0.5
	var running := Input.is_action_pressed("run") and can_run
	var speed := (CROUCH if _low else (RUN if running else WALK)) * speed_scale
	var v := basis * Vector3(dir.x, 0, dir.y) * speed
	if dir.length() > 0.1: v += basis.x * drift
	velocity.x = move_toward(velocity.x, v.x, dt * 14)
	velocity.z = move_toward(velocity.z, v.z, dt * 14)
	velocity.y = 0.0 if is_on_floor() else velocity.y - 9.8 * dt
	_step_up(v, dt)
	move_and_slide()
	if is_on_floor():
		_held += dt
		if _held > 0.5: _ground = _last; _last = global_position; _held = 0.0
	else: _held = minf(_held, 0.2)
	if velocity.y < -13.0 and _ground != Vector3.INF:      # fell out of the world: nobody is ever lost for good
		push_warning("fell at %s" % global_position)
		put(_ground, rotation.y)
	var s := Vector2(get_real_velocity().x, get_real_velocity().z).length() * dt
	var stride := 0.95 if running and s / dt > 2.4 else 0.72
	if int((_way + s) / stride) != int(_way / stride): stepped.emit(0.35 if _low else (1.6 if stride > 0.9 else 1.0))
	_way += s
	cam.position.y = lerpf(cam.position.y, (EYE_LOW if _low else EYE) + sin(_way * TAU / 1.44 * 2.0) * (0.022 if stride > 0.9 else 0.012), minf(1.0, dt * 9))
	_aim()

func _process(dt: float) -> void:
	_t += dt
	_shake = move_toward(_shake, 0.0, dt * maxf(0.4, _shake * 2.2))
	cam.h_offset = sin(_t * 47.0) * _shake * 0.05
	cam.v_offset = sin(_t * 39.0 + 1.0) * _shake * 0.05
	cam.rotation.z = sin(_t * 31.0) * _shake * 0.02 + roll
	_sway = _sway.lerp(Vector2.ZERO, minf(1.0, dt * 7))
	hand.position = Vector3(0.17 - _sway.x, -0.19 + _sway.y + sin(_way * TAU / 1.44) * 0.006 + sin(_t * 1.6) * 0.002, -0.42)

func _aim() -> void:
	target = pick(get_world_3d().direct_space_state, cam.global_position, -cam.global_basis.z)

## The smallest thing on the line of sight, so a cup on a table wins over the table. Of two alike, the one he looks at more straight.
static func pick(space: PhysicsDirectSpaceState3D, from: Vector3, dir: Vector3) -> Dictionary:
	var best := {}
	var size := INF
	var straight := -1.0
	var skip: Array[RID] = []
	for i in 8:
		var q := PhysicsRayQueryParameters3D.create(from, from + dir * REACH, 2, skip)
		q.hit_from_inside = true
		var h := space.intersect_ray(q)
		if h.is_empty(): break
		skip.append(h.rid)
		var m: Dictionary = h.collider.get_meta("entry")
		if m.has("front"):                              # flat things (a mirror, a notice board, a counter) work only from their front
			var to: Vector3 = (from - h.collider.global_position) * Vector3(1, 0, 1)
			if to.normalized().dot(m.front) < 0.7: continue
		var s: float = h.collider.get_meta("size")
		var k: float = (h.collider.global_position - from).normalized().dot(dir)
		if s < size or (s == size and k > straight):
			size = s
			straight = k
			best = m
	return best
