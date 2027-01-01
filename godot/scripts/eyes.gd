class_name Eyes extends Node3D
## Pairs of eyes at the height of a knee that give back the light. That is all anybody ever sees of them: they shut when he looks straight at them or comes near.
var who: Player
var pairs: Array = []                 ## {n, shy, patience, seen, shut, blink, gone}
var brave := false                    ## these do not shut
signal went(at: Vector3)

static func open(room: Node3D, p: Player) -> Eyes:
	var e := Eyes.new()
	e.who = p
	room.add_child(e)
	return e
## `shy`: they are gone when he is nearer than that; `patience`: seconds they bear being looked at.
func add(at: Vector3, shy := 3.5, patience := 0.7, wide := 0.075) -> Dictionary:
	var n := Node3D.new()
	add_child(n)
	n.global_position = at
	for s in [-1, 1]:
		var q := MeshInstance3D.new()
		var b := QuadMesh.new()
		b.size = Vector2(1, 0.8)
		q.mesh = b
		q.material_override = _stuff()
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.position.x = s * wide * 0.5
		n.add_child(q)
	var e := {"n": n, "shy": shy, "patience": patience, "seen": 0.0, "blink": randf_range(1.0, 4.0), "gone": false, "wide": wide}
	pairs.append(e)
	return e
static var _m: StandardMaterial3D
static func _stuff() -> StandardMaterial3D:
	if _m == null:
		_m = StandardMaterial3D.new()
		_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_m.albedo_color = Color(1.0, 0.66, 0.22)
		_m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_m.disable_fog = true
	return _m
func shut(e: Dictionary) -> void:
	if e.gone: return
	e.gone = true
	e.n.visible = false
	went.emit(e.n.global_position)
func _process(dt: float) -> void:
	if not is_instance_valid(who): return
	var eye := who.cam.global_position
	var look := -who.cam.global_basis.z
	for e in pairs:
		if e.gone: continue
		var n: Node3D = e.n
		var d := n.global_position - eye
		var far := d.length()
		n.look_at_from_position(n.global_position, n.global_position + Vector3(d.x, 0, d.z).normalized() + Vector3(0.0001, 0, 0))
		var size := maxf(0.030, far * 0.0125)                     # never smaller than three pixels
		for q: MeshInstance3D in n.get_children():
			q.scale = Vector3(size, size, 1)
			q.position.x = signf(q.position.x) * maxf(e.wide * 0.5, far * 0.0180)
		e.blink -= dt
		if e.blink < 0.0: e.blink = randf_range(1.6, 5.0)
		n.visible = e.blink > 0.13
		if brave: continue
		e.seen += dt if look.angle_to(d) < 0.14 and far < 16.0 else 0.0
		if e.seen > e.patience or far < e.shy: shut(e)
