class_name WebDemo extends Node
## Only in the browser: keeps the picture moving on weak computers, and copes with the mouse, which a browser gives and takes as it likes.
const SLOW := 42.0                    ## fewer pictures a second than this, twice running, and something is left out
const LOOK := 2.5                     ## seconds for each look at the speed
var main: Control
var less := 0                         ## 0 everything, 1 no glow, 2 lamps throw no shadows, 3 the sun neither and far things are left out
var _n := 0
var _sum := 0.0
var _bad := 0
var _room: Place
var _had := false                     ## the browser had given us the mouse

func _ready() -> void: process_mode = Node.PROCESS_MODE_ALWAYS

func _process(dt: float) -> void:
	if not main.playing: return
	if main.room != _room:
		_room = main.room
		_spare()
		_rest()
	var caught := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if get_tree().paused:
		_had = false
		_rest()
		return
	if _had and not caught:                # Esc: the browser takes the mouse and says nothing to the game
		main.pause(true)
		return
	_had = caught
	if dt > 0.4: return                    # loading, or the page was hidden
	_n += 1
	_sum += dt
	if _sum < LOOK: return
	_bad = _bad + (2 if _n / _sum < SLOW / 2.0 else 1) if _n / _sum < SLOW else 0
	_n = 0
	_sum = 0.0
	if _bad >= 2 and less < 3:
		less += 1
		_bad = 0
		_spare()
		print("web demo: slow, picture level ", less)

func _rest() -> void:
	_n = 0
	_sum = 0.0

## A browser hands over the mouse only after a click, and not at once after Esc.
func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and main.playing and not get_tree().paused and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		main.mouse(true)
		get_viewport().set_input_as_handled()

func _spare() -> void:
	if less == 0 or not is_instance_valid(_room): return
	_room.env.glow_enabled = false
	for l: Light3D in main.view.find_children("*", "Light3D", true, false):
		if less >= (3 if l is DirectionalLight3D else 2): l.shadow_enabled = false
	if less >= 3: main.player.cam.far = 45
