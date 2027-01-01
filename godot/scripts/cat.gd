class_name Cat extends Node3D
## The one that comes back. A shape, two eyes and nothing else: 0.30 m at the shoulder when scale is 1. Looks along +z like a Person.
var body: MeshInstance3D
var head := Node3D.new()
var eyes: MeshInstance3D
var tail: MeshInstance3D
var low := 0.0                        ## 1 pressed to the ground
var watch := Vector3.INF
var pace := 0.0                       ## metres a second; it moves its shoulders
var _t := randf() * 9.0
var _blink := 3.0
var blinks := true

static func make(half := false, lit := false) -> Cat:
	var c := Cat.new()
	c.body = Items.make("catbody_item")
	c.add_child(c.body)
	c.add_child(c.head)
	c.head.add_child(Items.make("cathead_item"))
	c.eyes = Items.make("cateye_item")
	c.head.add_child(c.eyes)
	c.tail = Items.make("cathalf_item" if half else "cattail_item")
	c.add_child(c.tail)
	c.tail.position = Vector3(0, 0.25, -0.40)
	c.eyes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not lit: for m in [c.body, c.head, c.tail]: Lids.black(m)
	var g := c.eyes.get_surface_override_material(0).duplicate() as ShaderMaterial
	g.set_shader_parameter("black", 0.0)
	c.eyes.set_surface_override_material(0, g)
	c._place(0.0)
	return c
func see(on: bool) -> void: eyes.visible = on
func shadow_only() -> void:
	for m in find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	eyes.visible = false
func face_to(at: Vector3) -> void: rotation.y = atan2(at.x - global_position.x, at.z - global_position.z)
func _place(dt: float) -> void:
	_t += dt * (1.0 + pace * 2.2)
	var k := minf(1.0, pace * 0.5)
	body.scale.y = 1.0 - 0.62 * low
	body.rotation.z = 0.06 * sin(_t * 2.0) * k
	head.position = Vector3(0.012 * sin(_t) * k, (0.335 - 0.225 * low) + 0.012 * sin(_t * 2.0) * k, 0.13)
	tail.position.y = 0.25 - 0.17 * low
	tail.rotation.z = 0.25 * sin(_t * 0.9)
	if watch != Vector3.INF:
		var l := (global_transform.affine_inverse() * watch) - head.position
		head.rotation.y = lerp_angle(head.rotation.y, clampf(atan2(l.x, l.z), -1.5, 1.5), minf(1.0, dt * 7.0))
		head.rotation.x = lerp_angle(head.rotation.x, clampf(-atan2(l.y, Vector2(l.x, l.z).length()), -0.8, 0.8), minf(1.0, dt * 7.0))
func _process(dt: float) -> void:
	_place(dt)
	_blink -= dt
	if _blink < -0.13: _blink = randf_range(3.0, 7.0)
	eyes.scale.y = 0.08 if blinks and _blink < 0.0 else 1.0
