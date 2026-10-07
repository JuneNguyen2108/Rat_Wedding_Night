extends Node
## Autoload "NoiseBus": every sound that cats can hear goes through here (requirements NOI-1).
## Listeners join group "noise_listeners" and implement hear_noise(position: Vector3, radius: float).
## The radius is in metres BEFORE weather: rain halves it, thunder hides it (Night.hearing_factor()).

signal made(position: Vector3, radius: float, source: Node)

func emit(position: Vector3, radius: float, source: Node = null) -> void:
	var r := radius * Night.hearing_factor()
	if r <= 0.01:
		return
	made.emit(position, r, source)
	get_tree().call_group("noise_listeners", "hear_noise", position, r)
