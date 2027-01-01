extends SceneTree
## Where one can walk, as a small map.   --script tests/map.gd -- house x0 x1 z0 z1 [step]
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var a := OS.get_cmdline_user_args()
	a = a.slice(a.find("map") + 1)
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 4: await process_frame
	var r = main.open(a[0])
	if a[0] == "house": for d in ["front", "side", "gate"]:
		r.bar(d, false, false)
		r.door(d, true, 0.0, "")
	for i in 6: await physics_frame
	var c := CapsuleShape3D.new()
	c.radius = 0.19
	c.height = 1.3
	var st := float(a[5]) if a.size() > 5 else 0.2
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = c
	q.exclude = [main.player.get_rid()]
	var low := CapsuleShape3D.new()
	low.radius = 0.19
	low.height = 0.5
	var z := float(a[4])
	while z >= float(a[3]):
		var s := "%6.1f " % z
		var x := float(a[1])
		while x <= float(a[2]):
			var g: Dictionary = main.player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 1.2, z), Vector3(x, -0.8, z), 1))
			q.shape = c
			q.transform.origin = Vector3(x, (g.position.y if g else 0.0) + 0.78, z)
			var ok: bool = main.player.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
			s += " " if g.is_empty() else ("." if ok and g.position.y < 0.35 else ("#" if g.position.y > 1.1 else ("o" if g.position.y > 0.35 else "x")))
			x += st
		print(s)
		z -= st
	quit()
