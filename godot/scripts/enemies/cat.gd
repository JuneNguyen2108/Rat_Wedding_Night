class_name Cat
extends CharacterBody3D
## A cat (requirements ENM-1..3, §6 difficulty, §7 weather and moon). State machine (LimboAI LimboHSM):
##
##   Sleep ─noise─▶ Investigate        Guard / Patrol ─sees─▶ Suspicious ─sure─▶ Chase ─close─▶ Attack ─▶ Chase
##   Suspicious ─calm─▶ back           Investigate ─sees─▶ Chase                Chase ─lost─▶ Search ─timeout─▶ Return ─▶ home
##
## Senses: sight (cone, distance, line of sight, the mouse's visibility; lightning and Blood Moon see farther) and hearing
## (NoiseBus: rain halves, thunder hides). Cats walk on a navmesh baked for a cat, so they never fit through mouse gaps.
## A level places cats as Cat scenes (scenes/enemies/cat.tscn) with a patrol path of Marker3D children (meta "sheltered"
## marks dry spots used in rain).

signal state_changed(state: String)
signal attacked(hit: bool)

enum Start { PATROL, GUARD, SLEEP }

@export var start := Start.PATROL
@export var fur := Color(1.0, 0.55, 0.22)            ## ginger; black = Color(0.16, 0.15, 0.17), grey = Color(0.45, 0.47, 0.52)
@export var patrol_path: NodePath                     ## a node whose Marker3D children are the patrol points
@export var min_level := 0                            ## this cat only exists from this difficulty up (Difficulty "extra_cats")
@export var max_level := 3
@export_group("Speeds (m/s)")
@export var walk_speed := 0.45
@export var stalk_speed := 0.25
@export var run_speed := 3.3       ## 1.5x the mouse sprint: it can't outrun a cat in the open, only to cover
@export_group("")

const EYE_HEIGHT := 0.3
const REACH := 0.24                                  ## swipe range (from the cat's centre to the mouse)
const ANIM_LOOPS := ["idle", "walk", "stalk", "run", "sniff", "alert", "sit", "sleep"]
const ANIM_SPEED := {"walk": 0.45, "stalk": 0.25, "run": 2.6}

var awareness := 0.0                                 ## 0..1: how sure the cat is that it saw the mouse
var target_pos := Vector3.ZERO                       ## where it is going to look (noise / last seen)
var home := Transform3D.IDENTITY
var mouse: Node3D
var state_name := ""
var hsm: LimboHSM
var nav: NavigationAgent3D
var anim: AnimationPlayer
var model: Node3D

var _points: Array[Vector3] = []
var _sheltered: Array[bool] = []
var _point_i := 0
var _wait := 0.0
var _timer := 0.0
var _lost_timer := 0.0
var _attack_cd := 0.0
var _search_timer := 0.0
var _hit_done := false
var _guard_yaw := 0.0
var _heading := Vector3.ZERO                         ## smoothed direction of travel (the body faces this, not path corners)
var _stuck := 0.0                                    ## seconds trying to move without getting anywhere
var _look_yaw := 0.0                                 ## while waiting at a patrol point: where it looks
var _own_rids: Array[RID] = []
var _states := {}

# ================================================================== setup
func _ready() -> void:
	var lvl := Difficulty.level
	if lvl < min_level or lvl > max_level:
		queue_free()
		return
	add_to_group("cats")
	add_to_group("noise_listeners")
	home = global_transform
	collision_layer = 1 << 2                         # layer 3: creatures
	collision_mask = 1                               # collide with the world only (mice pass under, cats are solid to the mouse)
	var shape := CapsuleShape3D.new()
	shape.radius = 0.1
	shape.height = 0.28
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position.y = 0.14
	add_child(cs)
	model = get_node_or_null("Model")
	anim = find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim:
		for a in ANIM_LOOPS:
			if anim.has_animation(a):
				anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	_tint()
	nav = NavigationAgent3D.new()
	nav.radius = 0.1
	nav.height = 0.28
	nav.path_desired_distance = 0.08
	nav.target_desired_distance = 0.12
	nav.path_max_distance = 0.6
	add_child(nav)
	var path := get_node_or_null(patrol_path)
	if path:
		for c in path.get_children():
			if c is Node3D:
				_points.append((c as Node3D).global_position)
				_sheltered.append(c.get_meta("sheltered", false))
	_own_rids.append(get_rid())
	_build_hsm()

func _tint() -> void:
	if not model:
		return
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).get_active_material(0)
		if m is StandardMaterial3D:
			var fur_mat := m.duplicate() as StandardMaterial3D
			fur_mat.albedo_color = fur
			(mi as MeshInstance3D).set_surface_override_material(0, fur_mat)

func _build_hsm() -> void:
	hsm = LimboHSM.new()
	hsm.name = "HSM"
	hsm.update_mode = LimboHSM.MANUAL
	add_child(hsm)
	for s in ["Sleep", "Guard", "Patrol", "Suspicious", "Investigate", "Chase", "Attack", "Search", "Return"]:
		var st := LimboState.new().named(s)
		st.call_on_enter(Callable(self, "_enter_" + s.to_lower()))
		st.call_on_update(Callable(self, "_update_" + s.to_lower()))
		hsm.add_child(st)
		_states[s] = st
	var any := hsm.anystate()
	var S := _states
	hsm.add_transition(any, S.Chase, &"spotted")
	hsm.add_transition(any, S.Investigate, &"heard")
	hsm.add_transition(S.Patrol, S.Suspicious, &"glimpse")
	hsm.add_transition(S.Guard, S.Suspicious, &"glimpse")
	hsm.add_transition(S.Search, S.Suspicious, &"glimpse")
	hsm.add_transition(S.Return, S.Suspicious, &"glimpse")
	hsm.add_transition(S.Suspicious, S.Return, &"calm")
	hsm.add_transition(S.Investigate, S.Search, &"arrived")
	hsm.add_transition(S.Chase, S.Attack, &"in_reach")
	hsm.add_transition(S.Attack, S.Chase, &"recovered")
	hsm.add_transition(S.Chase, S.Search, &"lost")
	hsm.add_transition(S.Search, S.Return, &"give_up")
	hsm.add_transition(S.Return, S.Patrol, &"home_patrol")
	hsm.add_transition(S.Return, S.Guard, &"home_guard")
	hsm.add_transition(S.Return, S.Sleep, &"home_sleep")
	hsm.initial_state = [S.Patrol, S.Guard, S.Sleep][start]
	if start == Start.SLEEP and Difficulty.value("sleepers") == "none":
		hsm.initial_state = S.Guard
	hsm.initialize(self)
	hsm.active_state_changed.connect(func(cur, _prev):
		state_name = String(cur.name)
		_voice(state_name)
		state_changed.emit(state_name))
	hsm.set_active(true)

## Move the cat into a state from outside (tests, scripted scenes).
func force_state(s: String) -> void:
	hsm.change_active_state(_states[s])

# ================================================================== main loop
func _physics_process(delta: float) -> void:
	if hsm == null:                                   # removed for this difficulty (queue_free pending)
		return
	if not is_instance_valid(mouse):
		mouse = get_tree().get_first_node_in_group("player") as Node3D
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_sense_sight(delta)
	hsm.update(delta)
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()

func speed_mult() -> float:
	return Difficulty.value("cat_speed") * (1.2 if Night.moon == Night.Moon.BLOOD else 1.0)

func _play(a: String, blend := 0.25) -> void:
	if anim and anim.has_animation(a) and anim.current_animation != a:
		anim.play(a, blend)

## Walk the navmesh towards `to` at `speed`; returns true when arrived.
func _go(to: Vector3, speed: float, delta: float) -> bool:
	nav.target_position = to
	if nav.is_navigation_finished():
		velocity.x = move_toward(velocity.x, 0.0, delta * 6.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 6.0)
		return true
	var next := nav.get_next_path_position()
	var dir := next - global_position
	var rise := dir.y
	dir.y = 0.0
	if dir.length() < 0.001:
		return false
	dir = dir.normalized()
	# look ahead along the path: steer for the corner after next when it is close, so it rounds corners in one curve
	var path := nav.get_current_navigation_path()
	var idx := nav.get_current_navigation_path_index()
	if idx + 1 < path.size() and global_position.distance_to(next) < 0.3:
		var after := path[idx + 1] - global_position
		after.y = 0.0
		if after.length() > 0.01:
			dir = (dir + after.normalized() * 0.6).normalized()
	_heading = _heading.lerp(dir, 1.0 - exp(-(10.0 if speed >= run_speed else 5.0) * delta)) if _heading != Vector3.ZERO else dir
	var v := speed * speed_mult()
	# speed up / slow down like an animal instead of switching speed in one frame (playtest 2026-10-09: "moves badly");
	# a charge accelerates hard, a patrol eases in
	var accel := 9.0 if speed >= run_speed else 2.5
	var turn := absf(angle_difference(rotation.y, atan2(_heading.x, _heading.z)))
	v *= clampf(1.0 - turn / PI, 0.35, 1.0)          # slow down to turn, like an animal (no sliding sideways)
	var want := Vector2(_heading.x, _heading.z) * v
	var now := Vector2(velocity.x, velocity.z).move_toward(want, accel * delta)
	velocity.x = now.x
	velocity.z = now.y
	if is_on_floor() and rise > 0.08:                # hop up a step / onto the veranda
		velocity.y = sqrt(2.0 * 9.8 * (rise + 0.06))
	_face(_heading, delta, 9.0 if speed >= run_speed else 4.0)     # patrols turn slowly, a chase snaps round
	var moving := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	_stuck = _stuck + delta if moving < 0.04 * speed_mult() else maxf(0.0, _stuck - delta * 2.0)
	if anim and ANIM_SPEED.has(anim.current_animation):
		anim.speed_scale = clampf(Vector2(velocity.x, velocity.z).length() / ANIM_SPEED[anim.current_animation], 0.5, 2.0)
	return false

func _face(dir: Vector3, delta: float, rate := 8.0) -> void:
	if dir.length() < 0.001:
		return
	var want := atan2(dir.x, dir.z)                   # the model's front (-Y in Blender) is +Z in Godot
	rotation.y = lerp_angle(rotation.y, want, 1.0 - exp(-rate * delta))

func _stop(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, delta * 8.0)
	velocity.z = move_toward(velocity.z, 0.0, delta * 8.0)
	if anim:
		anim.speed_scale = 1.0

func forward() -> Vector3:
	return global_basis.z                              # model front = +Z

# ================================================================== senses
## Sight: builds awareness while the mouse is visible; reaction time comes from the difficulty.
func _sense_sight(delta: float) -> void:
	if state_name == "Sleep" or not is_instance_valid(mouse) or mouse.get("dead"):
		awareness = maxf(0.0, awareness - delta * 0.5)
		return
	var seen := can_see_mouse()
	if seen:
		var d := global_position.distance_to(mouse.global_position)
		var reaction: float = Difficulty.value("cat_reaction")
		var closeness := 1.0 + clampf(1.0 - d / sight_distance(), 0.0, 1.0)
		awareness = 1.0 if reaction <= 0.0 else minf(1.0, awareness + delta / reaction * closeness)
		target_pos = mouse.global_position
		if awareness >= 1.0 and state_name not in ["Chase", "Attack"]:
			hsm.dispatch(&"spotted")
		elif awareness >= 0.3 and state_name in ["Patrol", "Guard", "Search", "Return"]:
			hsm.dispatch(&"glimpse")
	else:
		awareness = maxf(0.0, awareness - delta * 0.3)

func sight_distance() -> float:
	return Difficulty.value("cat_sight_distance") * Night.sight_factor()

func can_see_mouse() -> bool:
	if not is_instance_valid(mouse):
		return false
	var eye := global_position + Vector3(0, EYE_HEIGHT, 0)
	var target: Vector3 = mouse.global_position + Vector3(0, 0.03, 0)
	var to := target - eye
	var flat := Vector3(to.x, 0, to.z)
	var d := flat.length()
	if mouse.get("hidden") and d > 0.5:
		return false
	var vis: float = clampf(mouse.get("visibility") if mouse.get("visibility") != null else 1.0, 0.4, 2.0)
	if d > sight_distance() * vis:
		return false
	if d > 0.35 and forward().angle_to(flat.normalized()) > deg_to_rad(Difficulty.value("cat_sight_angle")):
		return false
	var q := PhysicsRayQueryParameters3D.create(eye, target, 1 | (1 << 2), _own_rids)
	q.collide_with_areas = false
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty() or hit.collider == mouse

## Hearing (NoiseBus): the radius already includes rain / thunder; the difficulty scales how keen the cat is.
func hear_noise(at: Vector3, radius: float) -> void:
	if not is_inside_tree() or state_name in ["Chase", "Attack"]:
		return
	var reach: float = radius * Difficulty.value("cat_hearing")
	var d := global_position.distance_to(at)
	if state_name == "Sleep":
		var depth := {"deep": 0.4, "normal": 0.7, "light": 1.2}.get(Difficulty.value("sleepers"), 0.7) as float
		reach *= depth
	if d > reach:
		return
	target_pos = at
	if d < reach * 0.35:
		awareness = minf(0.9, awareness + 0.35)
	hsm.dispatch(&"heard")

## Called on other cats (Hell) and by the Blood Moon gaze: go and look there.
## Cats talk when their mood changes: a questioning meow, a hiss when they charge, a yowl when they strike.
func _voice(s: String) -> void:
	match s:
		"Suspicious", "Investigate", "Search":
			Sound.play("cat_meow", global_position + Vector3(0, 0.2, 0), -4.0)
		"Chase":
			Sound.play("cat_hiss", global_position + Vector3(0, 0.2, 0), 0.0)
		"Attack":
			Sound.play("hit_punch", global_position + Vector3(0, 0.1, 0), -2.0, 1.2)

func alert_to(at: Vector3, urgent := false) -> void:
	if state_name in ["Chase", "Attack"]:
		return
	target_pos = at
	if urgent:
		awareness = maxf(awareness, 0.6)
	hsm.dispatch(&"heard")

# ================================================================== states
func _enter_sleep() -> void:
	_play("sleep", 0.6)
	velocity = Vector3.ZERO

func _update_sleep(delta: float) -> void:
	_stop(delta)
	if is_instance_valid(mouse) and global_position.distance_to(mouse.global_position) < 0.22:
		target_pos = mouse.global_position              # bumped into: wakes right away
		awareness = 1.0
		hsm.dispatch(&"spotted")

func _enter_guard() -> void:
	_play("sit", 0.5)
	_guard_yaw = home.basis.get_euler().y
	_timer = 0.0

func _update_guard(delta: float) -> void:
	_stop(delta)
	_timer += delta
	var scan := _guard_yaw + sin(_timer * 0.4) * deg_to_rad(40.0)   # slowly look around
	rotation.y = lerp_angle(rotation.y, scan, 1.0 - exp(-1.5 * delta))

func _enter_patrol() -> void:
	_play("walk")
	_wait = 0.0
	_stuck = 0.0
	var pts := _patrol_points()                       # back on the round: carry on from the nearest point
	var best := INF
	for i in pts.size():
		var d := global_position.distance_to(pts[i])
		if d < best:
			best = d
			_point_i = i
	if best < 0.3 and not pts.is_empty():             # already standing there: head for the next one
		_point_i = (_point_i + 1) % pts.size()

func _update_patrol(delta: float) -> void:
	var pts := _patrol_points()
	if pts.is_empty():
		_play("idle")
		_stop(delta)
		return
	if _wait > 0.0:                                   # at a point: stop, look one way, then the other
		_wait -= delta
		_stop(delta)
		_play("idle")
		rotation.y = lerp_angle(rotation.y, _look_yaw + sin(_wait * 1.3) * 0.7, 1.0 - exp(-1.8 * delta))
		return
	_play("walk")
	_point_i = _point_i % pts.size()
	if _go(pts[_point_i], walk_speed, delta) or _stuck > 1.5:
		_point_i = (_point_i + 1) % pts.size()
		_wait = randf_range(1.5, 3.5) if _stuck <= 1.5 else 0.3
		_look_yaw = rotation.y
		_stuck = 0.0

## In rain the cat keeps to its sheltered points (if it has any).
func _patrol_points() -> Array[Vector3]:
	if Night.is_raining() and true in _sheltered:
		var dry: Array[Vector3] = []
		for i in _points.size():
			if _sheltered[i]:
				dry.append(_points[i])
		return dry
	return _points

func _enter_suspicious() -> void:
	_play("alert", 0.2)
	_timer = 0.0

func _update_suspicious(delta: float) -> void:
	_stop(delta)
	_timer += delta
	_face(target_pos - global_position, delta, 4.0)
	if _timer > 3.0 and awareness < 0.3:
		hsm.dispatch(&"calm")
	elif _timer > 1.2 and awareness < 1.0 and not can_see_mouse():
		hsm.dispatch(&"heard")                          # go and have a look

func _enter_investigate() -> void:
	_play("stalk", 0.3)
	_timer = 0.0
	_stuck = 0.0

func _update_investigate(delta: float) -> void:
	_timer += delta
	_play("stalk")
	if _go(target_pos, stalk_speed * 1.6, delta) or _timer > 12.0 or _stuck > 2.0:
		hsm.dispatch(&"arrived")

func _enter_chase() -> void:
	_play("run", 0.15)
	_lost_timer = 0.0
	if Difficulty.value("cats_call_others"):
		for c in get_tree().get_nodes_in_group("cats"):
			if c != self and c.global_position.distance_to(global_position) < 8.0:
				c.alert_to(target_pos, true)

func _update_chase(delta: float) -> void:
	if not is_instance_valid(mouse) or mouse.get("dead"):
		hsm.dispatch(&"lost")
		return
	if can_see_mouse():
		if target_pos.distance_to(mouse.global_position) > 0.15:   # re-path only when it moved (no re-plan every frame)
			target_pos = mouse.global_position
		_lost_timer = 0.0
	else:
		_lost_timer += delta
		if _lost_timer > 2.5:
			hsm.dispatch(&"lost")
			return
	if _in_safe_zone(target_pos):
		hsm.dispatch(&"lost")
		return
	var flat := mouse.global_position - global_position
	flat.y = 0.0
	if flat.length() < REACH + 0.08 and _attack_cd <= 0.0 and absf(mouse.global_position.y - global_position.y) < 0.25:
		hsm.dispatch(&"in_reach")
		return
	_play("run")
	_go(target_pos, run_speed, delta)

func _enter_attack() -> void:
	_play("swipe", 0.08)
	_timer = 0.0
	_hit_done = false

func _update_attack(delta: float) -> void:
	_timer += delta
	_stop(delta)
	if is_instance_valid(mouse):
		_face(mouse.global_position - global_position, delta, 14.0)
	if not _hit_done and _timer > 0.25:                  # the moment the paw comes down
		_hit_done = true
		var hit: bool = is_instance_valid(mouse) and global_position.distance_to(mouse.global_position) < REACH + 0.1 and not mouse.get("dead")
		if hit:
			mouse.damage(Difficulty.value("swipe_damage"), "hit")
			if mouse is CharacterBody3D:                 # knocked back
				var push := (mouse.global_position - global_position)
				push.y = 0.0
				(mouse as CharacterBody3D).velocity += push.normalized() * 1.2 + Vector3.UP * 0.8
		attacked.emit(hit)
	if _timer > 0.6:
		_attack_cd = 1.0
		hsm.dispatch(&"recovered")

func _enter_search() -> void:
	_play("sniff", 0.3)
	_search_timer = Difficulty.value("cat_search_time")
	_timer = 0.0

func _update_search(delta: float) -> void:
	_search_timer -= delta
	_timer -= delta
	if _search_timer <= 0.0:
		hsm.dispatch(&"give_up")
		return
	if _timer <= 0.0:                                 # sniff around the last known place
		_timer = randf_range(2.0, 3.5)
		var off := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * randf_range(0.3, 1.2)
		nav.target_position = target_pos + off
	if nav.is_navigation_finished():
		_stop(delta)
		_play("sniff")
	else:
		_play("stalk")
		_go(nav.target_position, stalk_speed, delta)

func _enter_return() -> void:
	_play("walk")

func _update_return(delta: float) -> void:
	_play("walk")
	var home_pos := home.origin
	if start == Start.PATROL and not _patrol_points().is_empty():
		hsm.dispatch(&"home_patrol")
		return
	if _go(home_pos, walk_speed, delta):
		rotation.y = home.basis.get_euler().y
		if start == Start.SLEEP and Difficulty.value("sleepers") != "none":
			hsm.dispatch(&"home_sleep")
		else:
			hsm.dispatch(&"home_guard")

func _in_safe_zone(p: Vector3) -> bool:
	for z in get_tree().get_nodes_in_group("safe_zone"):
		if z.has_method("contains") and z.contains(p):
			return true
	return false
