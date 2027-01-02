class_name Beast extends Node3D
## The rats of the wedding and the cat (art/beasts.py). One skin over bones; every movement is made here. Looks along +z like a Person.
## Rats: ratred ratblue ratserv ratbride coc; a rat is 1 m high at scale 1. Cat: 1 m at the shoulder at scale 1.
static var _lib: Node3D
var kind := ""
var sk: Skeleton3D
var skin: MeshInstance3D
var pose := "stand"              ## rats: stand walk run sit eat carry play drum bow sniff crawl    cat: stand walk run sit lie stalk pounce
var watch: Node3D
var watch_at := Vector3.INF
var chin := 0.42                 ## how far a rat lifts its nose when it looks at somebody: so the teeth are seen and not the top of its head
var open := 0.0                  ## the mouth, 0 to 1
var breath := 1.0
var scared := 0.0                ## the back goes up
var swing_tail := 1.0
var paw := 0.0                   ## the cat lifts its right forepaw, as in the picture
var speed := 1.0
var afoot := false                 ## somebody else carries it along: its legs walk
var hold := false                 ## it has stopped to listen (hunt.gd); its way waits
var hands := {}
signal stepped(hard: float)
signal arrived
var _rest := {}                  ## bone -> [number, rest turn, turn of its parent]
var _now := {}
var _t := randf() * 9.0
var _walk := 0.0
var _path: Array = []
var _yaw := 0.0
var _tilt := 0.0
var _last := 0
var _jaw := 0.0

static func make(who: String, size := 1.0) -> Beast:
	if _lib == null: _lib = Place.scene("res://art/beasts.glb").instantiate()
	var b := Beast.new()
	b.kind = who
	b.name = who
	var n: Node3D = _lib.find_child(who, true, false).duplicate()
	b.add_child(n)
	b.sk = n if n is Skeleton3D else n.find_children("*", "Skeleton3D", true, false)[0]
	Place.dress(b)
	b.skin = b.sk.find_children("*", "MeshInstance3D", true, false)[0]
	b.skin.custom_aabb = b.skin.mesh.get_aabb().grow(0.5)
	b.skin.visibility_range_end = 0.0
	b.scale = Vector3.ONE * size
	for i in b.sk.get_bone_count():
		var p := b.sk.get_bone_parent(i)
		b._rest[b.sk.get_bone_name(i)] = [i, b.sk.get_bone_rest(i).basis.get_rotation_quaternion(), b.sk.get_bone_global_rest(p).basis.get_rotation_quaternion() if p >= 0 else Quaternion.IDENTITY, b.sk.get_bone_rest(i).origin]
	b._pose(1.0)
	return b
func is_cat() -> bool: return kind.begins_with("cat")
## Something in a hand ("L" or "R"); it keeps the world's upright when `plumb` is set.
func give(what: Node3D, hand := "R", at := Vector3.ZERO, turned := Vector3.ZERO) -> Node3D:
	if not hands.has(hand):
		var a := BoneAttachment3D.new()
		sk.add_child(a)
		a.bone_name = "hand" + hand
		hands[hand] = a
	hands[hand].add_child(what)
	what.position = at
	what.rotation = turned
	return what
func shadow_only(on := true) -> void: skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if on else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
## Black against the light, only the eyes stay.
func black(on := true) -> void:
	for s in skin.mesh.get_surface_count():
		var n := skin.mesh.surface_get_material(s).resource_name
		if n == "back_eye": continue
		var m := skin.get_surface_override_material(s).duplicate() as ShaderMaterial
		m.set_shader_parameter("black", 0.96 if on else 0.0)
		skin.set_surface_override_material(s, m)
## Its left (-1) or right (1) eye, wherever the head is now.
func eye_at(side := 1.0) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(_rest.head[0]) * (Vector3(0.055 * side, 0.190, -0.060) if is_cat() else Vector3(0.060 * side, 0.108, -0.046))
func head_at() -> Vector3: return sk.global_transform * sk.get_bone_global_pose(_rest.head[0]).origin
func face_to(p: Vector3, seconds := 0.0) -> void:
	var y := atan2(p.x - global_position.x, p.z - global_position.z)
	if seconds <= 0.0: rotation.y = y
	else: create_tween().tween_property(self, "rotation:y", rotation.y + wrapf(y - rotation.y, -PI, PI), seconds).set_trans(Tween.TRANS_SINE)
func go(points: Array, pace := 0.9, then := "stand") -> void:
	_path = points.duplicate()
	speed = pace
	pose = "run" if pace > 2.6 else ("carry" if pose == "carry" else "walk")
	while not _path.is_empty() and is_inside_tree(): await get_tree().process_frame
	if is_inside_tree(): pose = then
	arrived.emit()
func stop() -> void:
	_path.clear()
	_round.clear()
func moving() -> bool: return (afoot or not _path.is_empty()) and not hold
## Round and round this way, until it gets another one.
func patrol(points: Array, pace := 0.7, how := "walk") -> void:
	_round = points.duplicate()
	_path = points.duplicate()
	speed = pace
	pose = how
var _round: Array = []

## Turn a bone by these angles about the axes of the whole body (x: nod, y: turn, z: lean).
func _bend(n: String, e: Vector3) -> void:
	var r: Array = _rest[n]
	var q := Quaternion.from_euler(e)
	sk.set_bone_pose_rotation(r[0], r[2].inverse() * q * r[2] * r[1])
func _lift(n: String, d: Vector3) -> void:
	var r: Array = _rest[n]
	sk.set_bone_pose_position(r[0], r[3] + r[2].inverse() * d)

func _rat() -> Dictionary:
	var s := sin(_t * 1.7 * breath)
	var a := {"root": Vector3.ZERO, "y": 0.0, "hips": Vector3(0.05, 0, 0), "spine": Vector3(0.10 + s * 0.015, 0, 0), "chest": Vector3(0.10 + s * 0.02, 0, 0), "neck": Vector3(-0.1, 0, 0), "head": Vector3.ZERO,
		"armL": Vector3(0.1 + s * 0.03, 0, 0.1), "armR": Vector3(0.08 - s * 0.03, 0, -0.1), "foreL": Vector3(-0.25, 0, 0), "foreR": Vector3(-0.3, 0, 0), "handL": Vector3(0.25, 0, 0), "handR": Vector3(0.25, 0, 0),
		"legL": Vector3.ZERO, "legR": Vector3.ZERO, "shinL": Vector3.ZERO, "shinR": Vector3.ZERO, "footL": Vector3.ZERO, "footR": Vector3.ZERO}
	var w := _walk
	if pose in ["walk", "run", "carry", "play_walk", "drum_walk"] and (moving() or pose != "carry"):
		var k := 0.52 if pose != "run" else 0.95
		a.legL.x = -sin(w) * k
		a.legR.x = sin(w) * k
		a.shinL.x = maxf(0.0, sin(w - 1.9)) * k * 1.5
		a.shinR.x = maxf(0.0, sin(w - 1.9 + PI)) * k * 1.5
		a.footL.x = -0.3 * sin(w - 0.8) * k
		a.footR.x = 0.3 * sin(w - 0.8) * k
		a.y = 0.030 * absf(cos(w)) - 0.012
		a.hips.z = 0.10 * sin(w)                       # they waddle: too short in the leg for clothes like ours
		a.chest.z = -0.09 * sin(w)
		a.head.z = 0.05 * sin(w + 0.6)
		a.armL.x += 0.35 * sin(w) * k
		a.armR.x -= 0.35 * sin(w) * k
	match pose:
		"run":
			a.hips.x = 0.55
			a.neck.x = -0.45
			a.armL.x = -0.5 + 0.7 * sin(w)
			a.armR.x = -0.5 - 0.7 * sin(w)
		"carry":
			a.armL = Vector3(-0.45, 0, 0.02)
			a.armR = Vector3(-0.45, 0, -0.02)
			a.foreL.x = -0.10
			a.foreR.x = -0.10
		"play", "play_walk":                            # a horn at the lips
			a.armL = Vector3(-1.0, 0, -0.25)
			a.armR = Vector3(-1.15, 0, 0.25)
			a.foreL.x = -1.0
			a.foreR.x = -1.0
			a.neck.x = -0.3 + 0.05 * sin(_t * 5.0)
		"drum", "drum_walk":
			a.armL = Vector3(-0.7 - maxf(0.0, sin(w * 2.0 if pose == "drum_walk" else _t * 7.0)) * 0.7, 0, 0.1)
			a.armR = Vector3(-0.7 - maxf(0.0, -sin(w * 2.0 if pose == "drum_walk" else _t * 7.0)) * 0.7, 0, -0.1)
		"bow":
			a.hips.x = 0.30
			a.spine.x = 0.55
			a.chest.x = 0.45
			a.neck.x = 0.1
			a.armL = Vector3(-0.9, 0, -0.15)
			a.armR = Vector3(-0.9, 0, 0.15)
		"sniff":                                       # upright, nose in the air, not a hair moving but the nose
			a.hips.x = -0.06
			a.spine.x = -0.05
			a.chest.x = -0.08
			a.neck = Vector3(-0.25, 0.0, 0)
			a.head = Vector3(-0.15 + 0.035 * sin(_t * 23.0), 0, 0)
			a.armL = Vector3(-0.55, 0, 0.0)
			a.armR = Vector3(-0.55, 0, 0.0)
			a.foreL.x = -0.9
			a.foreR.x = -0.9
			a.handL.x = 0.8
			a.handR.x = 0.8
		"sit", "eat":
			a.y = -0.17
			a.legL = Vector3(-1.45, 0.30, 0)
			a.legR = Vector3(-1.45, -0.30, 0)
			a.shinL.x = 1.2
			a.shinR.x = 1.2
			if pose == "eat":                            # both hands to the mouth, quickly, like a rat with a grain
				var g := sin(_t * 15.0)
				a.hips.x = 0.25
				a.chest.x = 0.38
				a.neck.x = 0.05
				a.armL = Vector3(-0.30 + g * 0.05, 0, -0.30)
				a.armR = Vector3(-0.30 - g * 0.05, 0, 0.30)
				a.foreL.x = -0.55 - g * 0.10
				a.foreR.x = -0.55 + g * 0.10
				a.head.x = 0.12 + g * 0.06
		"crawl":
			a.y = -0.24
			a.hips.x = 1.15
			a.spine.x = 0.12
			a.chest.x = 0.1
			a.neck.x = -0.75
			a.head.x = -0.35
			a.legL = Vector3(-1.35 - 0.45 * sin(w), 0.35, 0)
			a.legR = Vector3(-1.35 + 0.45 * sin(w), -0.35, 0)
			a.shinL.x = 1.2
			a.shinR.x = 1.2
			a.armL = Vector3(-1.3 + 0.5 * sin(w), 0, 0.15)
			a.armR = Vector3(-1.3 - 0.5 * sin(w), 0, -0.15)
			a.foreL.x = 0.1
			a.foreR.x = 0.1
	return a
func _feline() -> Dictionary:
	var s := sin(_t * 1.3 * breath)
	var a := {"root": Vector3.ZERO, "y": 0.0, "pelvis": Vector3.ZERO, "spine": Vector3(s * 0.012, 0, 0), "chest": Vector3(s * 0.015, 0, 0), "neck": Vector3.ZERO, "head": Vector3.ZERO}
	for k in ["L", "R"]: for n in ["uarm", "farm", "hand", "thigh", "shin", "foot"]: a[n + k] = Vector3.ZERO
	var low := 0.0
	var k := 0.0
	match pose:
		"walk": k = 0.40
		"stalk":
			k = 0.34
			low = 0.55
		"run": k = 0.85
	if k > 0.0:
		for q: Array in [["L", 0.0, 0.25], ["R", 0.5, 0.75]]:
			var h: float = _walk + q[1] * TAU                # hind foot, then the forefoot of the same side, as cats go
			var f: float = _walk + q[2] * TAU
			a["thigh" + q[0]].x = -sin(h) * k
			a["shin" + q[0]].x = maxf(0.0, cos(h)) * k * 0.9
			a["foot" + q[0]].x = -maxf(0.0, cos(h)) * k * 1.1 + 0.15 * sin(h) * k
			a["uarm" + q[0]].x = -sin(f) * k
			a["farm" + q[0]].x = -maxf(0.0, cos(f)) * k * 1.3
			a["hand" + q[0]].x = maxf(0.0, cos(f)) * k * 1.8
		a.chest.z = 0.07 * sin(_walk + PI / 2) * (k / 0.4)
		a.pelvis.z = -0.07 * sin(_walk) * (k / 0.4)
		a.y = 0.018 * cos(_walk * 2.0)
		a.head.x = 0.05 * sin(_walk * 2.0)
		if pose == "run":
			a.spine.x = 0.25 * sin(_walk)
			a.pelvis.x = -0.35 * sin(_walk)
	if pose == "pounce": low = 0.9
	if low > 0.0:                                     # folded between its shoulder blades
		a.y -= 0.30 * low
		for q in ["L", "R"]:
			a["uarm" + q].x += 0.75 * low
			a["farm" + q].x -= 1.05 * low
			a["hand" + q].x += 0.35 * low
			a["thigh" + q].x -= 0.55 * low
			a["shin" + q].x += 0.95 * low
			a["foot" + q].x -= 0.45 * low
		a.neck.x = 0.28 * low
		a.head.x -= 0.25 * low
	if pose == "sit":
		a.root.x = -0.62
		a.y = -0.12
		for q in ["L", "R"]:
			a["uarm" + q].x = 0.56
			a["thigh" + q].x = -0.55
			a["shin" + q].x = 1.45
			a["foot" + q].x = -0.35
		a.neck.x = 0.25
		a.head.x = 0.35
	if pose == "lie":
		a.y = -0.52
		for q in ["L", "R"]:
			a["uarm" + q].x = -0.55
			a["farm" + q].x = -0.95
			a["hand" + q].x = 0.1
			a["thigh" + q].x = -1.1
			a["shin" + q].x = 1.75
			a["foot" + q].x = -0.7
	if paw > 0.0:                                     # one paw up, as on the print
		a.uarmR.x = lerpf(a.uarmR.x, -0.95, paw)
		a.farmR.x = lerpf(a.farmR.x, -0.95, paw)
		a.handR.x = lerpf(a.handR.x, 0.9, paw)
	if scared > 0.0:
		a.spine.x += 0.3 * scared
		a.chest.x += 0.25 * scared
	return a
func _pose(k: float) -> void:
	var a := _feline() if is_cat() else _rat()
	if _now.is_empty(): _now = a.duplicate()
	for n in a:
		_now[n] = lerp(_now[n], a[n], k)
		if n != "y" and n not in ["neck", "head"]: _bend(n, _now[n])
	_lift("root", Vector3(0, _now.y, 0))
	_bend("neck", _now.neck + Vector3(_tilt * 0.45, _yaw * 0.45, 0))
	_bend("head", _now.head + Vector3(_tilt * 0.55, _yaw * 0.55, 0.10 * sin(_t * 0.7) * breath * (1.0 if is_cat() else 0.5)))
	_bend("jaw", Vector3(_jaw * (0.75 if is_cat() else 0.45), 0, 0))
	for i in range(1, 6):
		var w := swing_tail * (0.16 if is_cat() else 0.10)
		_bend("tail%d" % i, Vector3((-0.10 if is_cat() else 0.0) * sin(_t * 0.8 - i * 0.6) * swing_tail, w * sin(_t * (1.5 if is_cat() else 2.1) - i * 0.85), 0))
func _process(dt: float) -> void:
	_t += dt
	if not _path.is_empty() and not hold:
		var d: Vector3 = _path[0] - global_position
		d.y = 0
		if d.length() < 0.05 + speed * dt:
			_path.pop_front()
			if _path.is_empty(): _path = _round.duplicate()
		else:
			rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, dt * 6.0))
			global_position += d.normalized() * speed * dt
			global_position.y = move_toward(global_position.y, _path[0].y, speed * dt)
	var going := not hold and pose in ["walk", "run", "stalk", "crawl", "play_walk", "drum_walk"] or (pose == "carry" and moving())
	if going: _walk += dt * speed * ((3.0 if pose != "run" else 2.1) if is_cat() else 6.5) / maxf(0.2, scale.y)
	var beat := int(floor(_walk / (PI / 2 if is_cat() else PI)))
	if beat != _last and going: stepped.emit(1.0)
	_last = beat
	var to := watch_at
	if watch and is_instance_valid(watch): to = watch.cam.global_position if watch is Player else watch.global_position + Vector3.UP * 1.2
	var want := Vector2.ZERO
	if to != Vector3.INF:
		var l: Vector3 = global_transform.affine_inverse() * to - (Vector3(0, 1.08, 0.5) if is_cat() else Vector3(0, 0.86, 0.1))
		want = Vector2(clampf(atan2(l.x, l.z), -1.75, 1.75), clampf(-atan2(l.y, Vector2(l.x, l.z).length()) - (0.0 if is_cat() else chin), -1.35, 1.0))
	elif pose == "sniff": want = Vector2(1.15 * sin(_t * 0.9), 0.0)
	_yaw = lerpf(_yaw, want.x, minf(1.0, dt * 5.0))
	_tilt = lerpf(_tilt, want.y, minf(1.0, dt * 5.0))
	_jaw = lerpf(_jaw, open + (0.10 + 0.10 * sin(_t * 30.0) if pose == "eat" else 0.0), minf(1.0, dt * 14.0))
	if visible: _pose(1.0 if dt > 0.5 else minf(1.0, dt * (16.0 if going else 8.0)))
