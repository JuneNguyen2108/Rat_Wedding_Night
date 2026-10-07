class_name SafeZone
extends Node3D
## Burning incense (requirements §8 đình courtyard, MOON-2): cats will not chase into it; ghosts avoid it.
## Under a Blood Moon it burns out (burn_seconds, then the zone stops protecting).

@export var radius := 0.6
@export var burn_seconds := 240.0          ## only counts down under a Blood Moon

var burning := true

func _ready() -> void:
	add_to_group("safe_zone")
	if get_child_count() == 0:                 # default look: a stick of incense with a glowing tip and a faint light
		var stick := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.003
		cyl.bottom_radius = 0.003
		cyl.height = 0.25
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.35, 0.1, 0.05)
		cyl.material = m
		stick.mesh = cyl
		stick.position.y = 0.125
		add_child(stick)
		var glow := OmniLight3D.new()
		glow.light_color = Color(1.0, 0.45, 0.15)
		glow.light_energy = 0.35
		glow.omni_range = 0.5
		glow.position.y = 0.26
		add_child(glow)

func _process(delta: float) -> void:
	if burning and Night.moon == Night.Moon.BLOOD:
		burn_seconds -= delta
		if burn_seconds <= 0.0:
			burning = false
			for c in get_children():
				if c is OmniLight3D:
					c.visible = false

func contains(p: Vector3) -> bool:
	var d := p - global_position
	d.y = 0.0
	return burning and d.length() < radius
