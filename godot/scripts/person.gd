class_name Person extends Node3D
## Someone made of jointed parts. The body moves by itself: breathing, blinking, turning the head, talking, walking, sitting, sleeping.
static var _lib: Node3D
const FACE := {"open": Vector2(0, 0), "shut": Vector2(0.5, 0), "talk": Vector2(0, 0.5), "stare": Vector2(0.5, 0.5)}
var kind := ""
var pose := "stand": set = set_pose     ## stand sit walk run doze write hold wave cook crouch lie
var watch: Node3D                       ## looks at this one
var watch_at := Vector3.INF             ## or at this point
var stare := false                      ## the blank night face
var asleep := false
var stare_pace := 1.6                   ## how fast a staring head comes round
var speed := 1.0
var seat := 0.44                        ## height he sits at
var parts := {}
var _face: ShaderMaterial
var _t := randf() * 10.0
var _blink := randf_range(1.0, 5.0)
var _talk := 0.0
var _yaw := 0.0
var _tilt := 0.0
var _now := {}
var _walk := 0.0
var _path: Array = []
signal arrived

static func make(who: String) -> Person:
	if _lib == null: _lib = Place.scene("res://art/people.glb").instantiate()
	var p := Person.new()
	p.kind = who
	p.name = who
	var h: Node3D = _lib.find_child(who + "_hips", true, false).duplicate()
	p.add_child(h)
	Place.dress(p)
	for n in [h] + h.find_children("*", "MeshInstance3D", true, false): p.parts[String(n.name).get_slice("_", 1)] = n
	if p.parts.has("skin"):                      # in the browser he is one mesh (tools/web_lean.gd)
		p._face = Place.surface("lean_p_person").duplicate()
		p.parts.skin.set_surface_override_material(0, p._face)
		p._bones()
	else: for m: MeshInstance3D in p.parts.values():
		for s in m.mesh.get_surface_count():
			var q: String = m.mesh.surface_get_material(s).resource_name
			if q.begins_with("face_"):
				if p._face == null: p._face = Place.surface(q).duplicate()
				m.set_surface_override_material(s, p._face)
	p.parts["hips"].set_meta("y", h.position.y)
	return p

## A rat of paper and paste over the face, tied with a red cord.
func mask(on := true) -> void:
	var m: Node = parts.head.get_node_or_null("mask")
	if on and m == null:
		m = Items.make("mask_item")
		m.name = "mask"
		parts.head.add_child(m)
	if m: m.visible = on
func give(item: String, at := Vector3(0, -0.35, 0.02), turned := Vector3.ZERO) -> void:      ## into the right hand
	var m := Items.make(item)
	parts.foreR.add_child(m)
	m.position = at
	m.rotation = turned
func blush(v: float) -> void: if _face: _face.set_shader_parameter("blush", v)
func layer(n: int) -> void: for m in parts.values(): m.layers = n
func shadow_only() -> void: for m in parts.values(): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
func set_pose(v: String) -> void:
	pose = v
	if v == "doze": asleep = true
	elif v != "lie": asleep = false
func talk(seconds: float) -> void: _talk = seconds
func hush() -> void: _talk = 0.0

## Walk through points on the floor, then stop.
func go(points: Array, pace := 1.25, then := "stand") -> void:
	_path = points.duplicate()
	speed = pace
	pose = "run" if pace > 2.4 else "walk"
	while not _path.is_empty() and is_inside_tree(): await get_tree().process_frame
	if is_inside_tree(): pose = then
	arrived.emit()

func turn(yaw: float, seconds := 0.5) -> void: create_tween().tween_property(self, "rotation:y", rotation.y + wrapf(yaw - rotation.y, -PI, PI), seconds).set_trans(Tween.TRANS_SINE)
func face_to(p: Vector3, seconds := 0.5) -> void: turn(atan2(p.x - global_position.x, p.z - global_position.z), seconds)

func _angles() -> Dictionary:                    ## target angles about x (and z for the arms), hips height
	var s := sin(_t * 1.5)
	var a := {"legL": 0.0, "legR": 0.0, "shinL": 0.0, "shinR": 0.0, "armL": 0.04 + s * 0.02, "armR": 0.02 - s * 0.02, "foreL": -0.14, "foreR": -0.18, "torso": 0.0, "zL": 0.07, "zR": -0.07, "nod": 0.0, "h": 1.0}
	match pose:
		"walk", "run":
			var k := 0.5 if pose == "walk" else 0.95
			var w := _walk
			a.legL = -sin(w) * k
			a.legR = sin(w) * k
			a.shinL = maxf(0.0, sin(w - 1.9)) * k * 1.7
			a.shinR = maxf(0.0, sin(w - 1.9 + PI)) * k * 1.7
			a.armL = sin(w) * k * 0.8
			a.armR = -sin(w) * k * 0.8
			a.foreL = -0.25 if pose == "walk" else -1.3
			a.foreR = a.foreL
			a.torso = 0.03 if pose == "walk" else 0.26
			a.h = 1.0 + absf(cos(w)) * 0.02 - 0.012
		"sit", "doze", "write", "tea":
			a.legL = -1.5
			a.legR = -1.46
			a.shinL = 1.48
			a.shinR = 1.42
			a.armL = -0.35
			a.armR = -0.38
			a.foreL = -0.75
			a.foreR = -0.72
			a.h = -1.0
			if pose == "doze":
				a.nod = 0.62 + s * 0.03
				a.torso = 0.10 + s * 0.012
			if pose == "write":
				a.torso = 0.16
				a.nod = 0.42
				a.armR = -0.72 + sin(_t * 5.0) * 0.015
				a.foreR = -1.0 + sin(_t * 7.3) * 0.03
				a.armL = -0.66
				a.foreL = -0.95
			if pose == "tea":
				a.armR = -0.7
				a.foreR = -1.5 + s * 0.08
		"cook":
			a.armR = -0.75 + sin(_t * 2.2) * 0.05
			a.foreR = -0.75 + cos(_t * 2.2) * 0.07
			a.armL = -0.3
			a.foreL = -0.5
			a.torso = 0.16
			a.nod = 0.3
		"sweep":
			a.armR = -0.62 + sin(_t * 2.6) * 0.13
			a.foreR = -0.50 + sin(_t * 2.6 + 0.6) * 0.10
			a.armL = -0.75 + sin(_t * 2.6) * 0.13
			a.foreL = -0.80
			a.torso = 0.24
			a.nod = 0.22
			a.zL = -0.25
		"crouch":
			a.legL = -2.0
			a.legR = -1.9
			a.shinL = 2.2
			a.shinR = 2.1
			a.torso = 0.35
			a.armL = -0.7
			a.armR = -0.8
			a.foreL = -0.6
			a.foreR = -0.7 + sin(_t * 2.2) * 0.08
			a.h = 0.46
		"hold":
			a.armL = -0.45
			a.armR = -0.5
			a.foreL = -1.05
			a.foreR = -1.1
		"point":
			a.armR = -1.45 + s * 0.02
			a.foreR = -0.12
		"wave":
			a.armR = -2.5
			a.foreR = -0.4 + sin(_t * 9.0) * 0.35
		"reach":                                  # arms out towards someone
			a.armL = -1.35 + s * 0.05
			a.armR = -1.3 - s * 0.05
			a.foreL = -0.15
			a.foreR = -0.2
		"play":                                   # horn at the lips
			a.armL = -0.9
			a.armR = -1.0
			a.foreL = -1.35
			a.foreR = -1.25
			a.nod = -0.12
			a.torso = -0.05 + sin(_t * 3.3) * 0.04
		"drum":
			a.armL = -0.7 - maxf(0.0, sin(_t * 10.4)) * 0.5
			a.armR = -0.7 - maxf(0.0, sin(_t * 10.4 + PI)) * 0.5
			a.foreL = -0.9
			a.foreR = -0.9
		"lie": a.h = 0.13
	return a

## Where every part is, seen from the hips; three rows each. The order is that of tools/web_lean.gd.
func _bones() -> void:
	var b := PackedVector4Array()
	var torso: Transform3D = parts.torso.transform
	var at := [Transform3D(), parts.legL.transform, parts.legL.transform * parts.shinL.transform, parts.legR.transform, parts.legR.transform * parts.shinR.transform, torso,
		torso * parts.armL.transform, torso * parts.armL.transform * parts.foreL.transform, torso * parts.armR.transform, torso * parts.armR.transform * parts.foreR.transform, torso * parts.head.transform]
	for q: Transform3D in at:
		b.append(Vector4(q.basis.x.x, q.basis.y.x, q.basis.z.x, q.origin.x))
		b.append(Vector4(q.basis.x.y, q.basis.y.y, q.basis.z.y, q.origin.y))
		b.append(Vector4(q.basis.x.z, q.basis.y.z, q.basis.z.z, q.origin.z))
	_face.set_shader_parameter("bones", b)
func _process(dt: float) -> void:
	_t += dt
	if not _path.is_empty():
		var d: Vector3 = _path[0] - global_position
		d.y = 0
		if d.length() < 0.06 + speed * dt: _path.pop_front()
		else:
			rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, dt * 8))
			global_position += d.normalized() * speed * dt
			global_position.y = move_toward(global_position.y, _path[0].y, speed * dt * 0.8)
	if pose in ["walk", "run"]: _walk += dt * speed * (4.4 if pose == "walk" else 3.0)
	var a := _angles()
	if _now.is_empty(): _now = a.duplicate()
	var k := 1.0 if pose in ["walk", "run", "drum"] and dt < 0.5 else minf(1.0, dt * 6)
	for n in a: _now[n] = lerpf(_now[n], a[n], maxf(k, minf(1.0, dt * 6)))
	for n in ["legL", "legR", "shinL", "shinR", "foreL", "foreR"]: parts[n].rotation.x = _now[n]
	parts.armL.rotation = Vector3(_now.armL, 0, _now.zL)
	parts.armR.rotation = Vector3(_now.armR, 0, _now.zR)
	parts.torso.rotation.x = _now.torso + sin(_t * 1.5) * 0.008
	var y: float = parts.hips.get_meta("y")
	parts.hips.position.y = (seat + 0.09) if a.h < 0 else y * _now.h
	if pose == "lie":
		parts.hips.rotation.x = -PI / 2
	else: parts.hips.rotation.x = 0
	# head
	var want := Vector2.ZERO
	var to := watch_at
	if watch and is_instance_valid(watch): to = watch.cam.global_position if watch is Player else watch.global_position + Vector3.UP * 1.5
	if to != Vector3.INF and not asleep:
		var l: Vector3 = parts.torso.global_transform.affine_inverse() * to - Vector3(0, 0.62, 0)
		if l.z > -0.25 * l.length() or stare: want = Vector2(clampf(atan2(l.x, l.z), -3.0 if stare else -1.25, 3.0 if stare else 1.25), clampf(-atan2(l.y, Vector2(l.x, l.z).length()), -0.5, 0.5))
	elif not asleep and pose in ["stand", "sit", "tea"]: want = Vector2(sin(_t * 0.31) * 0.35 * sin(_t * 0.13 + 1.0), 0.05)
	_yaw = lerpf(_yaw, want.x, minf(1.0, dt * (stare_pace if stare else 4.5)))
	_tilt = lerpf(_tilt, want.y + _now.nod * (1.0 if to == Vector3.INF or asleep else 0.0), minf(1.0, dt * 4.5))
	_talk = maxf(0.0, _talk - dt)
	var chat := sin(_t * 6.1) * 0.03 if _talk > 0 else 0.0
	parts.head.rotation = Vector3(_tilt + chat, _yaw, sin(_t * 1.1) * 0.025 * (1.0 if _talk > 0 else 0.3))
	# face
	_blink -= dt
	if _blink < -0.12: _blink = randf_range(1.8, 6.0)
	var f := "open"
	if asleep: f = "shut"
	elif stare: f = "stare"
	elif _talk > 0 and fmod(_t * 5.4 + sin(_t * 3.0), 1.0) < 0.5: f = "talk"
	elif _blink < 0: f = "shut"
	if _face: _face.set_shader_parameter("shift", FACE[f])
	if parts.has("skin") and visible: _bones()
