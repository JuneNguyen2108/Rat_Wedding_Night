extends CharacterBody3D
## Mouse-sized first-person controller (6 cm tall, eye height 7 cm). Real-world scale:
## it walks, sprints, crouches, jumps ~12 cm, and PUSHES loose objects with real momentum (30 g mouse).
## Not yet: climbing, stamina, health, lantern (see the roadmap).
##
## WASD move · Shift sprint · C crouch · Space jump · mouse look (click to capture, Esc releases; or hold right mouse)
## R = back to the start · T = toss a pebble (physics test)

const MOUSE_MASS := 0.03
const EYE_STAND := 0.07
const EYE_CROUCH := 0.04
const HEIGHT_STAND := 0.06
const HEIGHT_CROUCH := 0.034
const RADIUS := 0.016

@export var walk_speed := 0.55
@export var sprint_speed := 1.4
@export var crouch_speed := 0.25
@export var jump_velocity := 1.55
@export var gravity := 9.8
@export var sensitivity := 0.0022
@export var push_efficiency := 1.5       ## how much of the mouse's momentum is handed to what it pushes

var yaw := 0.0
var pitch := 0.0
var spawn_transform := Transform3D.IDENTITY
var test_jump := false
var test_crouch := false
var test_dir := Vector3.ZERO            ## set by tests: overrides the keyboard (world-space direction)
var _crouched := false
var _eye := EYE_STAND

@onready var cam: Camera3D = $Camera3D
@onready var body_shape: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
	add_to_group("player")
	spawn_transform = global_transform
	yaw = rotation.y
	rotation = Vector3.ZERO
	rotation.y = yaw
	safe_margin = 0.0005
	floor_snap_length = 0.02
	floor_max_angle = deg_to_rad(50.0)
	cam.near = 0.004
	cam.fov = 75.0
	_set_height(HEIGHT_STAND)
	_make_help()

func _make_help() -> void:
	var layer := CanvasLayer.new()
	var label := Label.new()
	label.text = "WASD move · Shift sprint · C crouch · Space jump · R restart · T toss a pebble\nLook: click to capture the mouse (Esc releases), or hold right mouse, or arrow keys"
	label.position = Vector2(14, 10)
	label.add_theme_color_override("font_color", Color(1, 0.92, 0.7))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 6)
	layer.add_child(label)
	add_child(layer)

func _set_height(h: float) -> void:
	(body_shape.shape as CapsuleShape3D).height = h
	body_shape.position.y = h / 2.0

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			_look(e.relative.x * sensitivity, e.relative.y * sensitivity)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif e.keycode == KEY_R:
			global_transform = spawn_transform
			velocity = Vector3.ZERO
		elif e.keycode == KEY_T:
			_toss_pebble()

func _look(dx: float, dy: float) -> void:
	yaw -= dx
	pitch = clampf(pitch - dy, -1.5, 1.5)
	rotation.y = yaw
	cam.rotation.x = pitch

func _toss_pebble() -> void:
	var rb := RigidBody3D.new()
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.012
	shape.shape = sphere
	rb.add_child(shape)
	rb.mass = 0.03
	rb.continuous_cd = true
	get_parent().add_child(rb)
	var fwd := -cam.global_transform.basis.z
	rb.global_position = cam.global_position + fwd * 0.05
	rb.linear_velocity = fwd * 2.0
	get_tree().create_timer(15.0).timeout.connect(rb.queue_free)

func _physics_process(delta: float) -> void:
	# crouch (cannot stand up under something low)
	var want_crouch := Input.is_key_pressed(KEY_C) or test_crouch
	if want_crouch != _crouched:
		if want_crouch or not _blocked_above():
			_crouched = want_crouch
			_set_height(HEIGHT_CROUCH if _crouched else HEIGHT_STAND)
	_eye = lerpf(_eye, EYE_CROUCH if _crouched else EYE_STAND, 1.0 - exp(-12.0 * delta))
	cam.position.y = _eye

	var turn := Input.get_axis("ui_left", "ui_right")
	if turn != 0.0:
		_look(turn * 1.8 * delta, 0.0)
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir -= global_transform.basis.z
	if Input.is_key_pressed(KEY_S): dir += global_transform.basis.z
	if Input.is_key_pressed(KEY_A): dir -= global_transform.basis.x
	if Input.is_key_pressed(KEY_D): dir += global_transform.basis.x
	if test_dir != Vector3.ZERO:
		dir = test_dir
	dir.y = 0.0
	dir = dir.normalized()
	var speed := crouch_speed if _crouched else (sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed)
	var accel := 14.0 if is_on_floor() else 3.0
	velocity.x = lerpf(velocity.x, dir.x * speed, 1.0 - exp(-accel * delta))
	velocity.z = lerpf(velocity.z, dir.z * speed, 1.0 - exp(-accel * delta))
	if is_on_floor():
		velocity.y = 0.0
		if (Input.is_key_pressed(KEY_SPACE) or test_jump) and not _crouched:
			velocity.y = jump_velocity
	else:
		velocity.y -= gravity * delta

	var before := velocity
	move_and_slide()
	_push_bodies(before)

	if global_position.y < -5.0:
		global_transform = spawn_transform
		velocity = Vector3.ZERO

func _blocked_above() -> bool:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, HEIGHT_CROUCH, 0), global_position + Vector3(0, HEIGHT_STAND + 0.005, 0), 1, [get_rid()])
	return not space.intersect_ray(q).is_empty()

## Hand momentum to loose rigid bodies we run into: impulse = mouse mass x closing speed x efficiency.
func _push_bodies(before: Vector3) -> void:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var rb := c.get_collider() as RigidBody3D
		if rb == null:
			continue
		var n := c.get_normal()                     # points from the object towards us
		var closing := maxf(0.0, -before.dot(n))
		if closing < 0.01:
			continue
		rb.apply_impulse(-n * MOUSE_MASS * closing * push_efficiency, c.get_position() - rb.global_position)
