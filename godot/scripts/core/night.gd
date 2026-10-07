extends Node
## Autoload "Night": tonight's weather and moon (requirements WEA-1..5, MOON-1..4).
## Visuals are done by SkyRig (scripts/world/sky_rig.gd) in each area; gameplay (cats, noise) reads the state and
## listens to the signals here.

enum Weather { CLEAR, RAIN, STORM, FOG }
enum Moon { NORMAL, BLOOD }

signal weather_changed(weather: int)
signal moon_changed(moon: int)
signal lightning_warning(seconds: float)   ## distant rumble: a flash is coming (hide!)
signal lightning(active: bool)             ## true during the 0.5 s flash: cats see much farther
signal thunder(seconds: float)             ## loud thunder: masks all noise for `seconds`

var weather := Weather.CLEAR
var moon := Moon.NORMAL
var wetness := 0.0                         ## 0 dry .. 1 soaked (follows the rain slowly)
var wind := 0.0                            ## 0 calm .. 1 gale
var flash := false                         ## lightning flash in progress
var thunder_left := 0.0                    ## seconds of noise masking left

func _ready() -> void:
	for a in OS.get_cmdline_user_args():      # e.g.  -- --weather=storm --moon=blood
		var v := a.get_slice("=", 1).to_upper()
		if a.begins_with("--weather=") and Weather.has(v):
			weather = Weather[v]
		elif a.begins_with("--moon=") and Moon.has(v):
			moon = Moon[v]
	wetness = 1.0 if weather in [Weather.RAIN, Weather.STORM] else 0.0

func set_weather(w: int) -> void:
	weather = w
	weather_changed.emit(w)

func set_moon(m: int) -> void:
	moon = m
	moon_changed.emit(m)

func is_raining() -> bool:
	return weather == Weather.RAIN or weather == Weather.STORM

## Multiplier on how far cats hear (rain hides noise; thunder hides everything).
func hearing_factor() -> float:
	if thunder_left > 0.0:
		return 0.0
	return 0.5 if is_raining() else 1.0

## Multiplier on how far cats see.
func sight_factor() -> float:
	var f := 1.0
	if weather == Weather.FOG:
		f *= 0.5
	if moon == Moon.BLOOD:
		f *= 1.3
	if flash:
		f *= 3.0
	return f

func _process(delta: float) -> void:
	var target_wet := 1.0 if is_raining() else 0.0
	wetness = move_toward(wetness, target_wet, delta / (40.0 if target_wet > wetness else 120.0))
	var target_wind := 0.85 if weather == Weather.STORM else (0.3 if weather == Weather.RAIN else 0.08)
	wind = move_toward(wind, target_wind, delta * 0.2)
	thunder_left = maxf(0.0, thunder_left - delta)
