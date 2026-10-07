class_name WaterVolume
extends Area3D
## Water the mouse can swim in (requirements MOV-5, OBS-5). The water surface is the top of the first box shape.
## Shallower than the mouse's height = a puddle (slow, splashy) instead of swimming.

func _ready() -> void:
	Zones.setup(self)
	add_to_group("water")

func surface_y() -> float:
	for c in get_children():
		if c is CollisionShape3D and c.shape is BoxShape3D:
			return (c as CollisionShape3D).global_position.y + (c.shape as BoxShape3D).size.y * 0.5 * global_basis.get_scale().y
	return global_position.y

func bottom_y() -> float:
	for c in get_children():
		if c is CollisionShape3D and c.shape is BoxShape3D:
			return (c as CollisionShape3D).global_position.y - (c.shape as BoxShape3D).size.y * 0.5 * global_basis.get_scale().y
	return global_position.y - 1.0
