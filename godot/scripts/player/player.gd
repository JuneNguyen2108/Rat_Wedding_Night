class_name Player
extends CharacterBody3D
## Tý, the servant mouse (requirements MOV, STA, HP, CAR, LIT, HID, NOI, INT). Real scale: eye 7 cm, mass 30 g.
##
## Space tap = jump · hold Space against a rough surface = climb (add C to slide down) · Shift sprint · C crouch · E interact / pick up / drop,
## hold E on a heavy object = drag · F lantern. In water: Space swims up.
## The scene is just a CharacterBody3D with this script: the collision shape, camera, lantern and sensors are built here.

signal health_changed(value: float, max_value: float)
signal stamina_changed(value: float, max_value: float, exhausted: bool)
signal damaged(amount: float, kind: String)
signal died
signal hidden_changed(hidden: bool)
signal noise_made(radius: float)
signal prompt_changed(text: String)
signal lantern_changed(on: bool)
signal carrying_changed(item: Node3D)
signal checkpoint_set(id: String)
signal marked                                    ## caught in the open by Ông Mèo's gaze (Blood Moon)

const MASS := 0.03
const RADIUS := 0.016
const HEIGHT_STAND := 0.06
const HEIGHT_CROUCH := 0.034
const EYE_STAND := 0.07
const EYE_CROUCH := 0.04
const REACH := 0.18                    ## metres the mouse can reach with E
const CARRY_MAX_MASS := 0.05
const STEP_HEIGHT := 0.015             ## lips lower than this are stepped over without jumping

@export_group("Speeds (m/s)")
@export var walk_speed := 0.8
@export var sprint_speed := 2.2
@export var crouch_speed := 0.35
@export var carry_speed := 0.5
@export var drag_speed := 0.2
@export var swim_speed := 0.4
@export var climb_speed := 0.3
@export var jump_velocity := 1.55      ## ~12 cm hop
@export var gravity := 9.8
@export_group("Stamina")
@export var max_stamina := 100.0
@export var sprint_cost := 20.0        ## per second
@export var climb_cost := 15.0
@export var swim_cost := 8.0
@export var jump_cost := 12.0
@export var stamina_regen := 18.0
@export var exhausted_until := 30.0
@export_group("Health")
@export var max_health := 100.0
@export var health_regen := 4.0        ## per second, after Difficulty "regen_delay"
@export var safe_fall := 0.5           ## metres
@export var fall_damage_per_m := 70.0
@export var drown_damage := 10.0       ## per second at 0 stamina in deep water
@export_group("")
@export var has_lantern := true
@export var push_efficiency := 1.5

var stamina := 100.0
var health := 100.0
var exhausted := false
var crouched := false
var climbing := false
var swimming := false
var in_puddle := false
var lantern_on := false
var hidden := false
var carrying: RigidBody3D
var dragging: RigidBody3D
var checkpoint_id := ""
var spawn_transform := Transform3D.IDENTITY
var surface := "stone"                 ## what the mouse stands on
var visibility := 1.0                  ## 0 hidden .. 2+ very visible (lantern, lit). Cats use it (M3)
var dead := false
var last_damage_kind := ""

## Test hooks (tools/player_test.gd): override input without a keyboard
var test_walk := Vector2.ZERO          ## x = right, y = forward
var test_held := {}                    ## action -> true while held
var test_pressed := {}                 ## action -> true for one frame

var yaw := 0.0
var pitch := 0.0
var cam: Camera3D
var lantern: OmniLight3D
var _shape: CollisionShape3D
var _sense: Area3D
var _mouth: Node3D
var _eye := EYE_STAND
var _spend_timer := 0.0                ## seconds since stamina was last spent
var _hurt_timer := 99.0                ## seconds since last damage
var _air_peak := 0.0
var _was_on_floor := true
var _step_timer := 0.0
var _bob := 0.0
var _mantle := 0.0
var _carry_parent: Node
var _carry_layers := Vector2i.ZERO
var _drag_offset := 0.0
var _drag_noise_timer := 0.0
var _sense_timer := 0.0
var _prompt := ""
var _crouch_latched := false
var _shake := 0.0
var _lights: Array = []
var _lights_timer := 0.0

# ================================================================== setup
func _ready() -> void:
	add_to_group("player")
	collision_mask = 1 | (1 << 2)                       # the world and creatures (cats are solid; layer 3)
	spawn_transform = global_transform
	yaw = rotation.y
	rotation = Vector3(0, yaw, 0)
	safe_margin = 0.0005
	floor_snap_length = 0.02
	floor_max_angle = deg_to_rad(50.0)
	_shape = CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = RADIUS
	_shape.shape = capsule
	add_child(_shape)
	_set_height(HEIGHT_STAND)
	cam = Camera3D.new()
	cam.near = 0.001                       # reverse-Z depth: tiny is fine; keeps the camera out of walls it touches
	cam.position.y = EYE_STAND
	cam.current = true
	add_child(cam)
	lantern = OmniLight3D.new()
	lantern.light_color = Color(1.0, 0.62, 0.3)
	lantern.light_energy = 0.9
	lantern.omni_range = 2.0
	lantern.omni_attenuation = 1.2
	lantern.position = Vector3(0.02, -0.025, -0.03)
	lantern.visible = false
	cam.add_child(lantern)
	_mouth = Node3D.new()
	_mouth.position = Vector3(0.0, -0.035, -0.045)
	cam.add_child(_mouth)
	_sense = Area3D.new()
	_sense.collision_layer = 0
	_sense.collision_mask = Zones.LAYER
	_sense.monitorable = false
	var sphere := SphereShape3D.new()
	sphere.radius = RADIUS
	var ss := CollisionShape3D.new()
	ss.shape = sphere
	ss.position.y = 0.02
	_sense.add_child(ss)
	add_child(_sense)
	_apply_settings()
	Settings.changed.connect(_on_setting)              # a method, so it disconnects when the player is freed
	Night.gaze.connect(_on_gaze)
	stamina = max_stamina
	health = max_health

func _on_setting(_k: String, _v: Variant) -> void:
	_apply_settings()

func _apply_settings() -> void:
	cam.fov = Settings.get_value("graphics/fov")

func _set_height(h: float) -> void:
	(_shape.shape as CapsuleShape3D).height = h
	_shape.position.y = h / 2.0

func set_checkpoint(id: String, at: Transform3D) -> void:
	checkpoint_id = id
	spawn_transform = at
	checkpoint_set.emit(id)

# ================================================================== input helpers
func _held(action: String) -> bool:
	return test_held.get(action, false) or (InputMap.has_action(action) and Input.is_action_pressed(action))

func _just(action: String) -> bool:
	return test_pressed.get(action, false) or (InputMap.has_action(action) and Input.is_action_just_pressed(action))

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s: float = 0.0022 * Settings.get_value("controls/sensitivity")
		var inv := -1.0 if Settings.get_value("controls/invert_y") else 1.0
		look(e.relative.x * s, e.relative.y * s * inv)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not get_tree().paused:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func look(dx: float, dy: float) -> void:
	yaw -= dx
	pitch = clampf(pitch - dy, -1.5, 1.5)
	rotation.y = yaw
	cam.rotation.x = pitch

# ================================================================== main loop
func _physics_process(delta: float) -> void:
	if dead:
		return
	_spend_timer += delta
	_hurt_timer += delta
	_update_crouch(delta)
	_update_water()
	var input := _move_input()
	var wish := (global_basis * Vector3(input.x, 0, -input.y))
	wish.y = 0.0
	wish = wish.normalized() * minf(input.length(), 1.0)

	if swimming:
		_swim(delta, wish)
	elif _try_climb(delta, wish):
		pass
	else:
		_walk(delta, wish)

	var before := velocity
	move_and_slide()
	_push_bodies(before)
	if is_on_floor() and is_on_wall() and wish.length() > 0.1 and not climbing:
		_try_step_up(wish)
	_after_move(delta)
	_update_drag(delta)
	_update_stamina_health(delta)
	_update_senses(delta)
	_update_interact()
	_update_lantern(delta)
	_update_camera(delta)
	test_pressed.clear()
	if global_position.y < -10.0:
		damage(max_health, "fall")

func _move_input() -> Vector2:
	if test_walk != Vector2.ZERO:
		return test_walk
	return Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_back", "move_forward"))

func _update_crouch(delta: float) -> void:
	var want: bool
	if Settings.get_value("controls/crouch_toggle") and not test_held.has("crouch"):
		if _just("crouch"):
			_crouch_latched = not _crouch_latched
		want = _crouch_latched
	else:
		want = _held("crouch")
	if want != crouched and not climbing and not swimming:
		if want or not _blocked_above():
			crouched = want
			_set_height(HEIGHT_CROUCH if crouched else HEIGHT_STAND)
	_eye = lerpf(_eye, EYE_CROUCH if crouched else EYE_STAND, 1.0 - exp(-12.0 * delta))

## Step onto lips lower than STEP_HEIGHT (a floor strip, a mat edge) instead of getting stuck.
func _try_step_up(wish: Vector3) -> void:
	var up := Transform3D(global_basis, global_position + Vector3(0, STEP_HEIGHT, 0))
	if test_move(global_transform, Vector3(0, STEP_HEIGHT, 0)):
		return                                              # no headroom
	if not test_move(up, wish.normalized() * 0.01):
		global_position.y += STEP_HEIGHT

func _blocked_above() -> bool:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, HEIGHT_CROUCH, 0),
		global_position + Vector3(0, HEIGHT_STAND + 0.005, 0), 1, [get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func _ground_speed(moving: bool) -> float:
	if dragging:
		return drag_speed
	if carrying:
		return carry_speed
	if crouched:
		return crouch_speed
	if _held("sprint") and moving and not exhausted and stamina > 0.0:
		_spend(sprint_cost * get_physics_process_delta_time())
		return sprint_speed
	return walk_speed

func is_sprinting() -> bool:
	return _held("sprint") and not exhausted and not crouched and not carrying and not dragging and \
		Vector2(velocity.x, velocity.z).length() > walk_speed * 1.2

func _walk(delta: float, wish: Vector3) -> void:
	var speed := _ground_speed(wish.length() > 0.1)
	if in_puddle:
		speed *= 0.7
	var accel := 14.0 if is_on_floor() else 6.0
	velocity.x = lerpf(velocity.x, wish.x * speed, 1.0 - exp(-accel * delta))
	velocity.z = lerpf(velocity.z, wish.z * speed, 1.0 - exp(-accel * delta))
	if _mantle > 0.0:                                       # finishing a climb: pull over the edge
		_mantle -= delta
		velocity = -global_basis.z * 0.35 + Vector3.UP * 0.25
		return
	if is_on_floor():
		velocity.y = 0.0
		if _just("jump") and not crouched and not dragging and stamina >= 1.0:
			velocity.y = jump_velocity
			velocity.x = wish.x * speed                     # a hop carries you forward
			velocity.z = wish.z * speed
			_spend(jump_cost)
	else:
		velocity.y -= gravity * delta

## Hold Space while touching a rough surface = climb straight up; pull over the top. Returns true while climbing.
func _try_climb(delta: float, wish: Vector3) -> bool:
	var want := _held("jump") and not dragging and not exhausted and not crouched and stamina > 0.0
	if not want:
		climbing = false
		return false
	var fwd := -global_basis.z
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3(0, 0.03, 0)
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + fwd * (RADIUS + 0.025), 1, [get_rid()]))
	if hit.is_empty() or absf(hit.normal.y) > 0.6 or not Surfaces.climbable(Surfaces.of(hit.collider)):
		if climbing:                                       # the wall ended under our head: we reached the top
			climbing = false
			_mantle = 0.18
		return false
	climbing = true
	var n: Vector3 = hit.normal
	var side := wish - n * wish.dot(n)
	if _held("crouch"):                                      # Space + C: slide down (no stamina)
		velocity = Vector3.DOWN * 0.4 - n * 0.05 + side * 0.08
		return true
	var cost := climb_cost * (1.5 if Night.wetness > 0.5 else 1.0)
	_spend(cost * delta)
	velocity = Vector3.UP * climb_speed - n * 0.05 + side * 0.08
	return true

func _update_water() -> void:
	swimming = false
	in_puddle = false
	for a in _sense.get_overlapping_areas():
		if a is WaterVolume:
			var top: float = a.surface_y()
			var depth: float = top - a.bottom_y()
			if depth < HEIGHT_STAND:
				in_puddle = true
			elif global_position.y < top - 0.01:
				swimming = true

func _swim(delta: float, wish: Vector3) -> void:
	climbing = false
	var top := 0.0
	for a in _sense.get_overlapping_areas():
		if a is WaterVolume:
			top = a.surface_y()
	var float_y := top - 0.045                              # eye just above the water
	_spend(swim_cost * delta)
	velocity.x = lerpf(velocity.x, wish.x * swim_speed, 1.0 - exp(-5.0 * delta))
	velocity.z = lerpf(velocity.z, wish.z * swim_speed, 1.0 - exp(-5.0 * delta))
	var target_vy := 0.0
	if stamina <= 0.0:
		target_vy = -0.05                                  # too tired: sinking
		damage(drown_damage * delta, "drown")
	else:
		target_vy = clampf((float_y - global_position.y) * 6.0, -0.4, 0.4)
		if _held("jump"):
			target_vy = 0.35
	velocity.y = lerpf(velocity.y, target_vy, 1.0 - exp(-6.0 * delta))
	_air_peak = global_position.y

# ================================================================== after moving: landing, footsteps
func _after_move(delta: float) -> void:
	var on_floor := is_on_floor()
	if on_floor:
		var p := global_position + Vector3(0, 0.01, 0)
		var under := get_world_3d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(p, p + Vector3(0, -0.04, 0), 1, [get_rid()]))
		if under:
			surface = Surfaces.of(under.collider)
		if not _was_on_floor and not swimming:
			_land(_air_peak - global_position.y)
		_air_peak = global_position.y
	else:
		_air_peak = maxf(_air_peak, global_position.y)
		if climbing or swimming:
			_air_peak = global_position.y
	_was_on_floor = on_floor or climbing
	var hspeed := Vector2(velocity.x, velocity.z).length()
	if (on_floor or swimming) and hspeed > 0.05:
		_step_timer -= delta * hspeed / walk_speed
		_bob += delta * hspeed * 55.0
		if _step_timer <= 0.0:
			_step_timer = 0.28
			var r := 1.0
			if crouched:
				r = 0.3
			elif is_sprinting():
				r = 3.0
			if carrying:
				r *= 1.3
			var kind := "water" if (swimming or in_puddle) else surface
			make_noise(r * Surfaces.step_noise(kind))
			_step_sound(kind, r)

## Footstep sounds: the CC0 human footsteps, pitched up and quiet for a mouse.
const STEP_SETS := {"wood": "step_wood", "bark": "step_wood", "rope": "step_wood", "cloth": "step_soft", "mat": "step_soft",
	"straw": "step_soft", "grass": "step_grass", "mud": "step_mud", "dirt": "step_mud", "water": "step_mud"}
func _step_sound(kind: String, loud: float) -> void:
	var id: String = STEP_SETS.get(kind, "step_stone")
	Sound.play(id, global_position, linear_to_db(clampf(loud, 0.2, 3.0) * 0.12), 1.9, 0.6)

func _land(height: float) -> void:
	if height > 0.08:
		_step_sound(surface, clampf(1.0 + height * 4.0, 1.0, 4.0))
		make_noise(clampf(1.0 + height * 4.0, 1.0, 5.0) * Surfaces.step_noise(surface))
		_shake = clampf(height, 0.0, 1.0) * 0.6
	if height > safe_fall:
		damage((height - safe_fall) * fall_damage_per_m, "fall")

func make_noise(radius: float) -> void:
	noise_made.emit(radius)
	NoiseBus.emit(global_position, radius, self)

# ================================================================== stamina / health
func _spend(amount: float) -> void:
	stamina = maxf(0.0, stamina - amount * Difficulty.value("stamina_drain"))
	_spend_timer = 0.0
	if stamina <= 0.0 and not exhausted:
		exhausted = true

func _update_stamina_health(delta: float) -> void:
	if _spend_timer > 1.0 and stamina < max_stamina:
		stamina = minf(max_stamina, stamina + stamina_regen * delta)
	if exhausted and stamina >= exhausted_until:
		exhausted = false
	stamina_changed.emit(stamina, max_stamina, exhausted)
	var delay: float = Difficulty.value("regen_delay")
	var blood := Night.moon == Night.Moon.BLOOD          # no healing under a Blood Moon (MOON-2)
	if delay >= 0.0 and not blood and _hurt_timer > delay and health < max_health:
		health = minf(max_health, health + health_regen * delta)
		health_changed.emit(health, max_health)

func damage(amount: float, kind: String = "hit") -> void:
	if dead or amount <= 0.0:
		return
	health = maxf(0.0, health - amount)
	_hurt_timer = 0.0
	last_damage_kind = kind
	if kind != "drown":
		_shake = maxf(_shake, 0.5)
	damaged.emit(amount, kind)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		dead = true
		drop_item()
		died.emit()

func heal(amount: float) -> void:
	health = minf(max_health, health + amount)
	health_changed.emit(health, max_health)

## Back to the last checkpoint with full health and stamina (requirements HP-2).
func respawn() -> void:
	drop_item()
	get_tree().call_group("village", "ensure_at", spawn_transform.origin)
	global_transform = spawn_transform
	yaw = rotation.y
	rotation = Vector3(0, yaw, 0)
	velocity = Vector3.ZERO
	health = max_health
	stamina = max_stamina
	exhausted = false
	dead = false
	health_changed.emit(health, max_health)

# ================================================================== senses: hidden / visibility
func _update_senses(delta: float) -> void:
	_sense_timer -= delta
	if _sense_timer > 0.0:
		return
	_sense_timer = 0.2
	var in_hide := false
	for a in _sense.get_overlapping_areas():
		if a is HideZone and (crouched or not a.needs_crouch):
			in_hide = true
	var lit := _light_level()
	var now_hidden := in_hide or (lit < 0.15 and not lantern_on)
	visibility = 0.0 if now_hidden else maxf(lit, 0.3) * (2.0 if lantern_on else 1.0)
	if now_hidden != hidden:
		hidden = now_hidden
		hidden_changed.emit(hidden)

## 0 = deep shade .. 1 = moonlit .. >1 = in candle/lamp light (requirements HID-1, OBS-6).
func _light_level() -> float:
	var space := get_world_3d().direct_space_state
	var p := global_position + Vector3(0, 0.03, 0)
	var level := 0.0
	var moon := get_tree().get_first_node_in_group("moon_light") as DirectionalLight3D
	if moon and moon.visible and moon.light_energy > 0.05:
		var to_moon := moon.global_basis.z * 40.0
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + to_moon, 1, [get_rid()])).is_empty():
			level = moon.light_energy * (3.0 if Night.flash else 1.0)
	_lights_timer -= 0.2
	if _lights_timer <= 0.0:
		_lights_timer = 2.0
		_lights = get_tree().root.find_children("*", "OmniLight3D", true, false).filter(func(l): return l != lantern)
	for l in _lights:
		if not is_instance_valid(l):                    # its area was unloaded
			continue
		var light := l as OmniLight3D
		if not light.is_visible_in_tree() or light.light_energy < 0.2:
			continue
		var d := light.global_position.distance_to(p)
		var reach := light.omni_range * 0.55
		if d < reach and space.intersect_ray(PhysicsRayQueryParameters3D.create(light.global_position, p, 1, [get_rid()])).is_empty():
			level = maxf(level, 1.0 + light.light_energy * (1.0 - d / reach))
	return level

# ================================================================== interact / carry / drag
func _update_interact() -> void:
	var target := _interact_target()
	var prompt := ""
	if carrying:
		prompt = tr("PROMPT_DROP") + "   " + tr("PROMPT_THROW")
	elif dragging:
		prompt = tr("PROMPT_DRAGGING")
	elif target:
		if target is PropBody and target.carryable and target.mass <= CARRY_MAX_MASS:
			prompt = tr("PROMPT_PICK_UP")
		elif target is PropBody and target.draggable:
			prompt = tr("PROMPT_DRAG")
		elif target.has_method("get_prompt"):
			prompt = target.get_prompt()
	if prompt != _prompt:
		_prompt = prompt
		prompt_changed.emit(prompt)
	if _just("throw") and carrying:
		throw_item()
	elif _just("interact"):
		if carrying:
			drop_item()
		elif target is PropBody and target.carryable and target.mass <= CARRY_MAX_MASS:
			_pick_up(target)
		elif target is PropBody and target.draggable:
			_start_drag(target)
		elif target and target.has_method("interact"):
			target.interact(self)
	if dragging and not _held("interact"):
		dragging = null
		carrying_changed.emit(null)

func _interact_target() -> Node:
	var from := cam.global_position
	var to := from - cam.global_basis.z * REACH
	var exclude := [get_rid()]
	if carrying:
		exclude.append(carrying.get_rid())
	var space := get_world_3d().direct_space_state
	var low_from := global_position + Vector3(0, 0.02, 0)
	for q in [PhysicsRayQueryParameters3D.create(from, to, 1, exclude),           # where the camera looks
			PhysicsRayQueryParameters3D.create(low_from, low_from - global_basis.z * REACH, 1, exclude)]:   # at mouth height
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			continue
		var n := hit.collider as Node
		while n and not (n is PropBody or n.has_method("interact")):
			n = n.get_parent()
		if n:
			return n
	return null

func _pick_up(item: RigidBody3D) -> void:
	carrying = item
	_carry_parent = item.get_parent()
	_carry_layers = Vector2i(item.collision_layer, item.collision_mask)
	item.freeze = true
	item.collision_layer = 0
	item.collision_mask = 0
	item.reparent(_mouth, true)
	item.position = Vector3.ZERO
	carrying_changed.emit(item)

func drop_item() -> void:
	if dragging:
		dragging = null
	if not carrying:
		carrying_changed.emit(null)
		return
	var item := carrying
	carrying = null
	item.reparent(_carry_parent if is_instance_valid(_carry_parent) else get_parent(), true)
	item.global_position = global_position + Vector3(0, 0.025, 0) - global_basis.z * (RADIUS + 0.03)
	item.collision_layer = _carry_layers.x
	item.collision_mask = _carry_layers.y
	item.freeze = false
	item.linear_velocity = velocity
	item.sleeping = false
	carrying_changed.emit(null)

## Q: toss the carried item forward (e.g. a pebble onto a trap, or away to make a noise there).
func throw_item() -> void:
	var item := carrying
	drop_item()
	item.global_position = cam.global_position - cam.global_basis.z * 0.03
	item.linear_velocity = velocity - cam.global_basis.z * 2.2 + Vector3.UP * 0.8

## Blood Moon gaze: out in the open (not hidden, under the moon) = marked; every cat comes to look.
func _on_gaze() -> void:
	if dead or hidden:
		return
	var moon := get_tree().get_first_node_in_group("moon_light") as DirectionalLight3D
	if moon == null:
		return
	var p := global_position + Vector3(0, 0.03, 0)
	var open := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(p, p + moon.global_basis.z * 40.0, 1, [get_rid()])).is_empty()
	if open:
		marked.emit()
		get_tree().call_group("cats", "alert_to", global_position, true)

func _start_drag(item: RigidBody3D) -> void:
	dragging = item
	item.sleeping = false
	var flat := item.global_position - global_position
	flat.y = 0.0
	_drag_offset = clampf(flat.length(), RADIUS + 0.02, 0.2)
	carrying_changed.emit(item)

## The item follows a point in front of the mouth; scraping it makes noise depending on the floor under it.
func _update_drag(delta: float) -> void:
	if not dragging:
		return
	if not is_instance_valid(dragging):
		dragging = null
		return
	var target := global_position - global_basis.z * _drag_offset
	var to := target - dragging.global_position
	to.y = 0.0
	if to.length() > 0.25:                                  # lost grip
		dragging = null
		carrying_changed.emit(null)
		return
	var v := to * 8.0
	dragging.linear_velocity = Vector3(v.x, dragging.linear_velocity.y, v.z)
	var moving := Vector2(dragging.linear_velocity.x, dragging.linear_velocity.z).length() > 0.03
	_drag_noise_timer -= delta
	if moving and _drag_noise_timer <= 0.0:
		_drag_noise_timer = 0.3
		var top := dragging.global_position + Vector3(0, 0.05, 0)       # from above: the item may sit slightly sunk in
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(
			top, top + Vector3(0, -0.3, 0), 1, [dragging.get_rid(), get_rid()]))
		var kind: String = Surfaces.of(hit.collider) if hit else surface
		NoiseBus.emit(dragging.global_position, Surfaces.drag_noise(kind), self)
		noise_made.emit(Surfaces.drag_noise(kind))

# ================================================================== lantern / camera
func _update_lantern(delta: float) -> void:
	if _just("lantern") and has_lantern:
		set_lantern(not lantern_on)
	# storm gusts can blow the lantern out when outdoors (about once every 80 s of storm)
	if lantern_on and Night.wind > 0.7 and randf() < delta / 80.0:
		var p := global_position + Vector3(0, 0.08, 0)
		if get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + Vector3.UP * 15.0, 1, [get_rid()])).is_empty():
			set_lantern(false)

func set_lantern(on: bool) -> void:
	lantern_on = on and has_lantern
	lantern.visible = lantern_on
	lantern_changed.emit(lantern_on)

func _update_camera(delta: float) -> void:
	var bob := 0.0
	if is_on_floor() and Vector2(velocity.x, velocity.z).length() > 0.05:
		bob = sin(_bob) * 0.0025 * (2.0 if is_sprinting() else 1.0)
	var shake := Vector3.ZERO
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 2.0)
		if Settings.get_value("access/camera_shake"):
			shake = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.004
	cam.position = Vector3(0, _eye + bob, 0) + shake

## Hand momentum to loose rigid bodies we run into: impulse = mouse mass x closing speed x efficiency.
func _push_bodies(before: Vector3) -> void:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var rb := c.get_collider() as RigidBody3D
		if rb == null or rb == dragging:
			continue
		var n := c.get_normal()
		var closing := maxf(0.0, -before.dot(n))
		if closing < 0.01:
			continue
		rb.apply_impulse(-n * MASS * closing * push_efficiency, c.get_position() - rb.global_position)
