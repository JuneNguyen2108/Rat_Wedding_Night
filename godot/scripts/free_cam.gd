extends Camera3D
## Free-fly camera for inspecting levels.
##   WASD move · Q/E down/up · Shift fast · Ctrl slow
##   Look: arrow keys, OR hold the RIGHT mouse button and move, OR click once to capture the mouse (Esc releases)
##   1 = house-scale speed (3 m/s) · 2 = mouse-scale speed (0.4 m/s, camera drops to mouse eye height)

@export var sensitivity := 0.0022
@export var key_turn_speed := 1.8
var speed := 3.0
var yaw := 0.0
var pitch := 0.0

func _ready() -> void:
	yaw = rotation.y
	pitch = rotation.x
	near = 0.01
	_make_help()

func _make_help() -> void:
	var layer := CanvasLayer.new()
	var label := Label.new()
	label.text = "WASD move · Q/E down/up · Shift fast · Ctrl slow\nLook: arrow keys, or hold right mouse, or click to capture the mouse (Esc releases)\n1 = house speed · 2 = mouse speed"
	label.position = Vector2(14, 10)
	label.add_theme_color_override("font_color", Color(1, 0.92, 0.7))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 6)
	layer.add_child(label)
	add_child(layer)

func _look(dx: float, dy: float) -> void:
	yaw -= dx
	pitch = clampf(pitch - dy, -1.55, 1.55)
	rotation = Vector3(pitch, yaw, 0.0)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			_look(e.relative.x * sensitivity, e.relative.y * sensitivity)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif e.keycode == KEY_1:
			speed = 3.0
		elif e.keycode == KEY_2:
			speed = 0.4
			if position.y > 0.5:
				position.y = 0.32

func _process(delta: float) -> void:
	var turn := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT): turn.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT): turn.x += 1.0
	if Input.is_key_pressed(KEY_UP): turn.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN): turn.y += 1.0
	if turn != Vector2.ZERO:
		_look(turn.x * key_turn_speed * delta, turn.y * key_turn_speed * delta)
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
