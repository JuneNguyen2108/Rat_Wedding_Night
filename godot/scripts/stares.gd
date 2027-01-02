class_name Stares extends MultiMeshInstance3D
## Pairs of cat's eyes in one order to the graphics card. turn(): where a head looks; lids(): 0 shut, 1 open. A pair seen from the side shows one eye.
var pairs: Array = []                 ## {at, yaw, tilt, open, goal, size, gap, one, follow}
var who: Player
static func begin(to: Node3D, p: Player, n: int) -> Stares:
	var s := Stares.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = n * 2
	mm.visible_instance_count = 0
	s.multimesh = mm
	s.who = p
	s.material_override = ShaderMaterial.new()
	s.material_override.shader = preload("res://shaders/stares.gdshader")
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400))
	to.add_child(s)
	return s
## one: it has only its left eye. follow: the head turns with him.
func add(at: Vector3, yaw: float, size := 0.10, one := false, follow := false) -> Dictionary:
	var e := {"at": at, "yaw": yaw, "open": 0.0, "goal": 1.0, "size": size, "gap": size * 1.25, "one": one, "follow": follow, "phase": randf(), "rate": 3.0}
	pairs.append(e)
	multimesh.visible_instance_count = pairs.size() * 2
	return e
func all(v: float, rate := 3.0) -> void: for e in pairs:
	e.goal = v
	e.rate = rate
func _process(dt: float) -> void:
	for i in pairs.size():
		var e: Dictionary = pairs[i]
		e.open = move_toward(e.open, e.goal, dt * e.rate)
		if e.follow: e.yaw = lerp_angle(e.yaw, atan2(who.global_position.x - e.at.x, who.global_position.z - e.at.z), minf(1.0, dt * 2.5))
		for k in 2:
			var s := -1.0 if k == 0 else 1.0                        # its right eye, its left eye
			var b := Basis(Vector3.UP, e.yaw + s * 0.66) * Basis.from_scale(Vector3.ONE * e.size * 0.5)
			multimesh.set_instance_transform(i * 2 + k, Transform3D(b, e.at + Basis(Vector3.UP, e.yaw) * Vector3(s * e.gap * 0.5, 0, 0.0)))
			multimesh.set_instance_custom_data(i * 2 + k, Color(0.0 if e.one and k == 0 else e.open, e.phase, 0, 0))
