class_name Bongde extends Node3D
## What the second nightmare adds to the dormitory: the pressed blanket, the red thread, the village doors, the guest book, the mirror downstairs.
const BAYS := {"door_202": -10.4, "door_203": -5.2, "door_204": 0.0, "door_205": 5.2}
const BOOK := Vector3(6.92, -2.345, 4.20)
const GLASS := Vector3(5.16, -2.42, 4.24)
## the way of the thread, from his chest to the guard's window
const WAY := [Vector3(-1.95, 1.62, -2.75), Vector3(-1.75, 1.60, -2.1), Vector3(-1.40, 1.36, -2.0), Vector3(-1.28, 0.03, -1.85), Vector3(-0.95, 0.03, -1.2), Vector3(-0.98, 0.03, 1.8), Vector3(-0.25, 0.03, 3.3), Vector3(0.05, 0.05, 4.2),
	Vector3(0.7, 0.03, 5.1), Vector3(4.2, 0.03, 5.45), Vector3(8.0, 0.03, 5.1), Vector3(10.0, 0.03, 4.9), Vector3(10.37, 0.03, 3.9)]
## once the stairs have brought him back: out from under the door behind him and down again
const TURN := [Vector3(8.63, 0.03, 3.66), Vector3(8.85, 0.03, 4.6), Vector3(9.55, 0.03, 4.95), Vector3(10.2, 0.03, 4.6), Vector3(10.37, 0.03, 3.9)]
const UP := 8.63                               ## the middle of the flight that goes up from a floor, and of the one that comes down to it
const DOWN := 10.37
const LAST := [Vector3(UP, -3.37, 3.66), Vector3(8.3, -3.37, 5.2), Vector3(7.1, -3.37, 4.9), Vector3(6.98, -3.30, 4.32), Vector3(6.98, -2.36, 4.36), Vector3(6.96, -2.335, 4.22)]
var d: Dorm
var blanket := MeshInstance3D.new()
var foot: Array[Vector2] = [Vector2(-0.08, 0.7), Vector2(0.09, 0.66), Vector2(-0.09, 0.78), Vector2(0.08, 0.76)]
var deep: Array[float] = [0.0, 0.0, 0.0, 0.0]
var pad: StrokePad
var groom: Person
var mirror: Mirror
var prints := Node3D.new()
var threads := Node3D.new()
var way: Node3D                                ## from his bunk to the stairs
var turn: Node3D
var above: Node3D                              ## the lower half of the same stairs, one floor higher, only while he is on them
var up_door: Node3D                            ## shuts the stairs up
var back_door: Node3D                          ## shuts the stairs behind him, on the landing
var front: Node3D                              ## the village door over his own room, once he has left it
var _cloth := ShaderMaterial.new()
var _past: Array = []

func _init(dorm: Dorm) -> void: d = dorm
func _ready() -> void:
	name = "bongde"
	for e in d.things: e.body.collision_layer &= ~2                # nothing here is what it was: only what the dream offers can be used
	# the blanket
	d.find("dung_blanket").visible = false
	var pl := PlaneMesh.new()
	pl.size = Vector2(0.92, 1.72)
	pl.subdivide_width = 44
	pl.subdivide_depth = 80
	blanket.mesh = pl
	_cloth.shader = preload("res://shaders/blanket.gdshader")
	_cloth.set_shader_parameter("tex", (d.find("dung_blanket").get_active_material(0) as ShaderMaterial).get_shader_parameter("tex"))
	blanket.material_override = _cloth
	blanket.extra_cull_margin = 0.4
	add_child(blanket)
	blanket.position = Vector3(-1.97, 1.52, -2.32)
	_press()
	# the thread, not there yet
	add_child(threads)
	threads.visible = false
	way = thread(WAY)
	var stair := _stair()
	thread(stair, true)
	above = thread(([Vector3(DOWN, -1.67, 0.55)] + stair.slice(31)).map(func(v): return v + Vector3(0, 3.4, 0)), true)      # from under the door on the landing
	turn = thread(TURN)
	thread(LAST)
	above.visible = false
	turn.visible = false
	up_door = _bar(Vector3(UP, 0.0, 3.62), 0.0)
	back_door = _bar(Vector3(DOWN, 1.7, 0.62), PI)
	_shut(back_door, false)
	# wet feet from the door to the bunk
	add_child(prints)
	for i in 13:
		var q := MeshInstance3D.new()
		var m := QuadMesh.new()
		m.size = Vector2(0.13, 0.13)
		q.mesh = m
		q.material_override = Place.surface("wetprint").duplicate()
		q.material_override.set_shader_parameter("cut", 1.0)
		prints.add_child(q)
		var u := i / 12.0
		var a := Vector3(0.1, 0.012, 3.7).lerp(Vector3(-0.95, 0.012, 1.6), minf(1.0, u * 2.2)).lerp(Vector3(-1.05, 0.012, -1.7), maxf(0.0, u * 1.7 - 0.7))
		q.position = a + Vector3(0.09 if i % 2 else -0.09, 0.001 * (i % 3), 0)
		q.rotation = Vector3(-PI / 2, 0.15, 0)
	prints.visible = false
	for k in BAYS: if k not in ["door_204", "door_205"]: _gate(BAYS[k])
	for x in [-3.6, -2.35, 1.42, 2.68, 3.94, 6.50]: _gate(x)                    # more doors than the house ever had
	for k in ["door_203", "door_205", "door_202"]: Snd.src("snore", self, Vector3(BAYS[k], 1.2, 3.6), 5, 1.3)      # the same sleeper behind every door

	for i in 2: _sign("sign_f2", Vector3([8.72, 9.6][i], [2.25, 2.35][i], [6.18, 4.9][i]), PI if i == 0 else -PI / 2)
	_desk()
	_glass()

## Down one storey, lying on every step (10 of 28 x 17 cm to a flight, art/building.py), so that it never runs through the concrete.
func _stair() -> Array:
	var a := [Vector3(DOWN, 0.03, 3.9)]
	for k in 10:                                 # down to the landing
		var y := -0.17 * k
		var z := 3.22 - 0.28 * k
		var x := DOWN + 0.07 * sin(k * 0.8)
		a.append_array([Vector3(x, y + 0.025, z + 0.12), Vector3(x, y + 0.04, z - 0.01), Vector3(x, y - 0.135, z - 0.035)])
	a.append_array([Vector3(10.25, -1.67, 0.2), Vector3(9.9, -1.67, -0.22), Vector3(9.1, -1.67, -0.25), Vector3(8.72, -1.67, 0.1), Vector3(UP, -1.67, 0.6)])
	for k in 10:                                 # and round, down to the floor
		var y := -1.7 - 0.17 * k
		var z := 0.98 + 0.28 * k
		var x := UP + 0.07 * sin(k * 0.8)
		a.append_array([Vector3(x, y + 0.025, z - 0.12), Vector3(x, y + 0.04, z + 0.01), Vector3(x, y - 0.135, z + 0.035)])
	a.append(LAST[0])
	return a

func thread(p: Array, steps := false) -> Node3D:
	var c := Curve3D.new()
	for i in p.size():
		var a: Vector3 = p[maxi(0, i - 1)]
		var b: Vector3 = p[mini(p.size() - 1, i + 1)]
		var t := (b - a) * 0.12
		if steps or absf(t.y) > 0.05: t = Vector3.ZERO
		c.add_point(p[i], -t, t)
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var l := c.get_baked_length()
	var n := int(l / (0.03 if steps else 0.12)) + 1
	var was := Vector3.INF
	for i in n + 1:
		var u := l * i / n
		var q := c.sample_baked(u)
		if steps: pass
		elif absf(p[0].y - q.y) < 0.02 or q.y < 0.1: q += Vector3(sin(u * 2.3) * 0.05, 0, sin(u * 1.7 + 1.0) * 0.05) * smoothstep(0.0, 0.6, u) * smoothstep(0.0, 0.6, l - u)
		if was != Vector3.INF:
			var r := 0.009
			for w in [[Vector3(r, 0, r * 0.2), Vector3(-r, 0, -r * 0.2)], [Vector3(0, r, 0), Vector3(0, -r, 0)], [Vector3(0, 0, r), Vector3(0, 0, -r)]]:
				for v in [was + w[0], q + w[0], q + w[1], was + w[0], q + w[1], was + w[1]]: s.add_vertex(v)
		was = q
	var m := MeshInstance3D.new()
	m.mesh = s.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.78, 0.05, 0.04)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	threads.add_child(m)
	return m

## The real door of 204. It stands open in the model; "swing" is what shuts it.
func leaf(open: bool) -> void:
	for e in d.things: if e.get("nodes", []) == ["door_204"]:
		e.leaf.rotation.y = e.shut + (0.0 if open else deg_to_rad(e.swing))
func _gate(x: float) -> Node3D:                 ## a village door in front of a dormitory door
	var v := Items.make("vdoor_item")
	add_child(v)
	v.position = Vector3(x, 0.0, 4.27)
	v.layers = 1 << 4
	var w := d.wall(Place.box(x, 0, 4.2, 1.2, 2.2, 0.16))
	v.set_meta("wall", w)
	return v
func _bar(at: Vector3, yaw: float) -> Node3D:    ## a village door across a flight of stairs, as wide as the steps
	var v := Items.make("vdoor_item")
	add_child(v)
	v.position = at
	v.rotation.y = yaw
	v.scale.x = 1.46 / (v as MeshInstance3D).get_aabb().size.x
	v.layers = 1 << 4
	v.set_meta("wall", d.wall(Place.box(at.x, at.y, at.z, 1.6, 2.6, 0.16)))
	return v
func _shut(v: Node3D, on: bool) -> void:
	v.visible = on
	(v.get_meta("wall") as StaticBody3D).collision_layer = 1 if on else 0
## The stairs have put him back a storey: the way down is open, the way he came is shut, and the line goes on from here.
func come_round() -> void:
	_shut(up_door, false)
	_shut(back_door, true)
	way.visible = false
	above.visible = true
	turn.visible = true
	Snd.sfx("door_close", back_door.position + Vector3.UP, -4)
## He stands on the floor again: these stairs are shut behind him as well. One line is left, and it goes down.
func shut_up() -> void:
	_shut(up_door, true)
	above.visible = false
	Snd.sfx("door_close", up_door.position + Vector3.UP, 0)
func shut_own() -> void:
	if front == null: front = _gate(0.0)
func own_door(show: bool) -> void:               ## the green door of 204 back in its place, or the village door over it
	if front: front.visible = not show

func _sign(tex: String, at: Vector3, yaw: float) -> void:
	var q := MeshInstance3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(0.62, 0.31)
	q.mesh = m
	q.material_override = Place.surface(tex)
	q.layers = 1 << 4
	add_child(q)
	q.position = at
	q.rotation.y = yaw

# ---------- something walks up him ----------
func _press() -> void:
	_cloth.set_shader_parameter("foot", PackedVector2Array(foot))
	_cloth.set_shader_parameter("deep", PackedFloat32Array(deep))
func press(i: int, to: Vector2, seconds := 0.30) -> void:      ## one foot is lifted and set down again
	var t := create_tween()
	t.tween_method(func(v: float):
		deep[i] = v
		_press(), deep[i], 0.0, seconds * 0.4)
	t.tween_callback(func(): foot[i] = to)
	t.tween_method(func(v: float):
		deep[i] = v
		_press(), 0.0, 1.0, seconds * 0.6)
func lift() -> void:
	for i in 4: deep[i] = 0.0
	_press()
func sit_on() -> void:                          ## all four on the chest of whoever lies there
	foot = [Vector2(-0.07, -0.62), Vector2(0.08, -0.65), Vector2(-0.08, -0.42), Vector2(0.09, -0.40)]
	deep = [1.0, 1.0, 1.0, 1.0]
	_press()

# ---------- downstairs ----------
func _desk() -> void:
	var c := Items.make("cloth_item")
	add_child(c)
	c.position = Vector3(6.95, -2.375, 4.23)
	c.scale = Vector3(0.80, 0.55, 0.52)
	c.layers = 1 << 6
	var b := Items.make("guest_item")
	add_child(b)
	b.position = BOOK
	b.layers = 1 << 6
	var br := Items.make("brush_item")
	add_child(br)
	br.position = BOOK + Vector3(0.30, 0.02, 0.02)
	br.rotation.y = 0.3
	br.layers = 1 << 6
	var v := SubViewport.new()
	v.size = Vector2i(256, 352)
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var bg := TextureRect.new()
	bg.texture = load("res://art/tex/guest_r.png")
	v.add_child(bg)
	pad = StrokePad.new()
	pad.strokes = StrokePad.NAME
	pad.unit = Vector2(0.62, 0.62)
	pad.off = Vector2(34, 246)
	pad.colour = Color(0.07, 0.05, 0.05)
	pad.chalk = false
	pad.thick = 2.5
	v.add_child(pad)
	pad.size = Vector2(256, 352)
	var q := MeshInstance3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(0.200, 0.275)
	q.mesh = m
	var s := StandardMaterial3D.new()
	s.albedo_texture = v.get_texture()
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.roughness = 1.0
	s.metallic_specular = 0.0
	q.material_override = s
	q.layers = 1 << 6
	add_child(q)
	q.position = BOOK + Vector3(0.106, 0.034, 0.0)
	q.rotation.x = -PI / 2
	var o := OmniLight3D.new()                   # one candle's worth of light on the page
	o.light_color = Color(1.0, 0.70, 0.40)
	o.light_energy = 0.9
	o.omni_range = 2.2
	o.position = BOOK + Vector3(-0.35, 0.55, 0.30)
	o.light_cull_mask = 1 << 6 | 1 << 8
	o.name = "candle"
	add_child(o)

func _glass() -> void:
	for f in [[Vector3(-0.41, 0, 0), Vector3(0.08, 1.92, 0.05)], [Vector3(0.41, 0, 0), Vector3(0.08, 1.92, 0.05)], [Vector3(0, 0.92, 0), Vector3(0.90, 0.09, 0.05)], [Vector3(0, -0.92, 0), Vector3(0.90, 0.09, 0.05)], [Vector3(0, 0, -0.03), Vector3(0.80, 1.84, 0.02)]]:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = f[1]
		m.mesh = b
		m.material_override = Place.surface("wood_dark")
		m.layers = 1 << 6
		add_child(m)
		m.position = GLASS + f[0]
	mirror = Mirror.make(self, d.who.cam, GLASS + Vector3(0, 0, 0.012), 0.0, 0.74, 1.76, 200)
	groom = Person.make("groom")
	add_child(groom)
	groom.layer(1 << 10)
	groom.visible = false
	for v in [[Vector3(-0.7, 0.55, 0.7), Color(1.0, 0.62, 0.40), 1.5], [Vector3(0.6, -0.4, 0.9), Color(1.0, 0.25, 0.16), 0.9]]:      # he has his own light in there
		var o := OmniLight3D.new()
		o.position = GLASS + v[0]
		o.light_color = v[1]
		o.light_energy = v[2]
		o.omni_range = 3.5
		o.light_cull_mask = 1 << 10
		add_child(o)

## The one in the glass does what he does, a second late.
func follow(dt: float) -> void:
	var p: Player = d.who
	_past.append([p.global_position, p.rotation.y + PI, p.velocity.length()])
	var k := maxi(0, _past.size() - int(1.0 / maxf(dt, 0.004)))
	groom.global_position = _past[k][0]
	groom.rotation.y = _past[k][1]
	groom.pose = "walk" if _past[k][2] > 0.4 else "stand"
	groom.watch_at = groom.global_position + groom.global_basis.z * 3.0 + Vector3.UP * 1.55
	if _past.size() > 400: _past = _past.slice(200)
