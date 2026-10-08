extends Node
## Autoload "Controls": the game's input actions with default keys, rebinding, saved to user://controls.cfg (SET-2).

var PATH: String = "user://" + ("test_" if "--profile=test" in OS.get_cmdline_user_args() else "") + "controls.cfg"
## action -> default physical keys / mouse buttons
const DEFAULTS := {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"sprint": [KEY_SHIFT],
	"crouch": [KEY_C, KEY_CTRL],
	"jump": [KEY_SPACE],                 # tap = jump, hold against a rough surface = climb
	"interact": [KEY_E],                 # tap = pick up / read / talk, hold = drag
	"throw": [KEY_Q],                    # toss what you carry
	"lantern": [KEY_F],
	"map": [KEY_M],
	"journal": [KEY_J],
	"pause": [KEY_ESCAPE],
}
const REBINDABLE := ["move_forward", "move_back", "move_left", "move_right", "sprint", "crouch", "jump", "interact", "throw",
	"lantern", "map", "journal"]

var _cfg := ConfigFile.new()

func _ready() -> void:
	_cfg.load(PATH)
	for action in DEFAULTS:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
		var keys: Array = _cfg.get_value("keys", action, DEFAULTS[action])
		_set_keys(action, keys)

func _set_keys(action: String, keys: Array) -> void:
	InputMap.action_erase_events(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

## Replace the FIRST key of an action (the second stays as an alternative).
func rebind(action: String, keycode: int) -> void:
	var keys: Array = (_cfg.get_value("keys", action, DEFAULTS[action]) as Array).duplicate()
	keys[0] = keycode
	_cfg.set_value("keys", action, keys)
	_cfg.save(PATH)
	_set_keys(action, keys)

func reset() -> void:
	if _cfg.has_section("keys"):
		_cfg.erase_section("keys")
	_cfg.save(PATH)
	for action in DEFAULTS:
		_set_keys(action, DEFAULTS[action])

func key_name(action: String) -> String:
	var keys: Array = _cfg.get_value("keys", action, DEFAULTS[action])
	return OS.get_keycode_string(keys[0]) if keys.size() > 0 else "-"
