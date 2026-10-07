class_name HideZone
extends Area3D
## A place to hide (requirements HID-1): grass, straw, under a basket, cart or bed, behind a jar.
## The mouse is hidden here when crouched (or always, if needs_crouch is off — e.g. deep inside a straw pile).

@export var needs_crouch := true

func _ready() -> void:
	Zones.setup(self)
	add_to_group("hide_zone")
