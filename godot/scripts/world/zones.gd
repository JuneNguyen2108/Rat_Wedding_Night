class_name Zones
## Collision layer used by every gameplay zone (Area3D): hide zones, water, food, checkpoints.
## The player senses them with a small Area3D whose mask is this layer.
const LAYER := 1 << 7          # physics layer 8

static func setup(area: Area3D) -> void:
	area.collision_layer = LAYER
	area.collision_mask = 0
	area.monitorable = true
	area.monitoring = false
