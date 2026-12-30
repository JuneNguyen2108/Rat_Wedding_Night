extends Node
## One value from 0 (day) to 1 (night). Light, fog, screen, sound and surfaces all follow it.
signal changed(night: float)
var night := 0.0: set = _set_night

var _move: Tween
func _set_night(v: float) -> void:
	night = clampf(v, 0.0, 1.0)
	RenderingServer.global_shader_parameter_set(&"night", night)
	changed.emit(night)

func move_to(v: float, seconds := 2.0) -> void:
	stop()
	_move = create_tween()
	_move.tween_property(self, "night", v, seconds)
func stop() -> void: if _move: _move.kill()

## The second value: how far his head is gone, 0 to 1. Alcohol first, the other thing after. Separate from night.
var trip := 0.0: set = _set_trip
var stretch := 0.0                    ## how much the far end moves away
func _set_trip(v: float) -> void:
	trip = clampf(v, 0.0, 1.0)
	var calm: float = 0.35 if Save.settings.calm else 1.0
	RenderingServer.global_shader_parameter_set(&"trip", trip * calm)
	RenderingServer.global_shader_parameter_set(&"sights", trip)
	stretch = 0.0 if calm < 1.0 else smoothstep(0.3, 0.9, trip)
	RenderingServer.global_shader_parameter_set(&"stretch", stretch)
