extends Node3D
## Preview of the cat animations: one cat per animation, frozen at a point in the cycle (metadata "anim", "at").

func _ready() -> void:
	for c in get_children():
		if not c.has_meta("anim"):
			continue
		var ap := c.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap == null:
			push_error("no AnimationPlayer in " + c.name)
			continue
		ap.play(c.get_meta("anim"))
		ap.seek(ap.current_animation_length * c.get_meta("at"), true)
		ap.pause()
		for mi in c.find_children("*", "MeshInstance3D", true, false):
			var m := StandardMaterial3D.new()
			m.albedo_texture = load("res://assets/textures/fur.png") if ResourceLoader.exists("res://assets/textures/fur.png") else null
			m.albedo_color = Color(1.0, 0.55, 0.22)
			m.roughness = 0.95
			mi.set_surface_override_material(0, m)
