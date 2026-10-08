class_name FireAnts
extends Area3D
## A trail of fire ants (kiến lửa, requirements OBS-3): crossing it hurts every second you stand in it.
## The box shape child sets the trail's size; the ants are particles inside it.

@export var damage_per_second := 8.0
@export var min_level := 0

var _victims: Array = []

func _ready() -> void:
	if Difficulty.level < min_level:
		queue_free()
		return
	add_to_group("traps")
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(func(b): if b is Player: _victims.append(b))
	body_exited.connect(func(b): _victims.erase(b))
	var box := (get_child(0) as CollisionShape3D).shape as BoxShape3D
	var ants := GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(box.size.x / 2, 0.0, box.size.z / 2)
	pm.direction = Vector3(1, 0, 0)
	pm.spread = 180.0
	pm.flatness = 1.0
	pm.initial_velocity_min = 0.02
	pm.initial_velocity_max = 0.06
	pm.gravity = Vector3.ZERO
	ants.process_material = pm
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.004, 0.002, 0.002)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.25, 0.04, 0.02)
	mesh.material = m
	ants.draw_pass_1 = mesh
	ants.amount = int(box.size.x * box.size.z * 4000.0)
	ants.lifetime = 3.0
	ants.preprocess = 3.0
	ants.position.y = -box.size.y / 2 + 0.002
	ants.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ants)

func _physics_process(delta: float) -> void:
	for v in _victims:
		if is_instance_valid(v) and not v.dead:
			v.damage(damage_per_second * delta, "ants")
