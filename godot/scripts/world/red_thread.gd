class_name RedThread
extends Area3D
## A red thread (chỉ đỏ) collectible (requirements MOON-2): only there under a Blood Moon. Collected ones are saved.

@export var id := ""

func _ready() -> void:
	var taken: Array = SaveGame.data.get("threads", []) if not SaveGame.data.is_empty() else []
	if Night.moon != Night.Moon.BLOOD or id in taken:
		queue_free()
		return
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(func(b):
		if b is Player:
			if not SaveGame.data.is_empty():
				SaveGame.collect("threads", id)
			get_tree().call_group("game", "toast", tr("HUD_THREAD") % (SaveGame.data.get("threads", []) as Array).size())
			queue_free())
	var mesh := TorusMesh.new()                    # a small loop of red thread with a faint glow
	mesh.inner_radius = 0.008
	mesh.outer_radius = 0.012
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.7, 0.03, 0.02)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.1, 0.05)
	m.emission_energy_multiplier = 1.5
	mesh.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position.y = 0.01
	add_child(mi)
	var shape := SphereShape3D.new()
	shape.radius = 0.04
	var cs := CollisionShape3D.new()
	cs.shape = shape
	add_child(cs)
