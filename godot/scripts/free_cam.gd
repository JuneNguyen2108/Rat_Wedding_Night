extends Camera3D
## Free-fly camera for inspecting levels.
## WASD move, Q/E down/up, mouse look, Shift = fast, Ctrl = slow, Esc = release/capture the mouse.
## 1 = house-scale speed (3 m/s), 2 = mouse-scale speed (0.4 m/s, camera drops to 7 cm eye height).

@export var sensitivity := 0.0022
var speed := 3.0
var yaw := 0.0
var pitch := 0.0

func _ready() -> void:
	yaw = rotation.y
	pitch = rotation.x
	near = 0.01
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x * sensitivity
		pitch = clampf(pitch - e.relative.y * sensitivity, -1.55, 1.55)
		rotation = Vector3(pitch, yaw, 0.0)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		elif e.keycode == KEY_1:
			speed = 3.0
		elif e.keycode == KEY_2:
			speed = 0.4
			position.y = 0.32 if position.y < 1.0 else position.y   # mouse eye height on the house floor

func _process(delta: float) -> void:
	var d := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): d -= basis.z
	if Input.is_key_pressed(KEY_S): d += basis.z
	if Input.is_key_pressed(KEY_A): d -= basis.x
	if Input.is_key_pressed(KEY_D): d += basis.x
	if Input.is_key_pressed(KEY_E): d += Vector3.UP
	if Input.is_key_pressed(KEY_Q): d -= Vector3.UP
	if d == Vector3.ZERO:
		return
	var mult := 1.0
	if Input.is_key_pressed(KEY_SHIFT): mult = 4.0
	if Input.is_key_pressed(KEY_CTRL): mult = 0.25
	position += d.normalized() * speed * mult * delta
