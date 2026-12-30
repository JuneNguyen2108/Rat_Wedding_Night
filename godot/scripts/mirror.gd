class_name Mirror extends MeshInstance3D
## A true flat mirror: a second camera stands behind the glass and looks out through it.
var eye: Camera3D
var _view := SubViewport.new()
var _cam := Camera3D.new()
var _w := 1.0
var _h := 1.0

## Glass of w x h metres at p, facing the way yaw points (0 = +z).
static func make(parent: Node3D, player_cam: Camera3D, p: Vector3, yaw: float, w: float, h: float, pixels := 220, tilt := 0.0) -> Mirror:
	var m := Mirror.new()
	m.eye = player_cam
	m._w = w
	m._h = h
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	m.mesh = q
	m._view.size = Vector2i(pixels, int(pixels * h / w))
	m._view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	m._view.positional_shadow_atlas_size = 1024
	m._cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF      # before they enter the tree, or the picture may stay at the origin
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	m.add_child(m._view)
	m._view.add_child(m._cam)
	parent.add_child(m)
	m.position = p
	m.rotation = Vector3(tilt, yaw, 0)
	m._cam.make_current()
	m._cam.cull_mask = 0xFFFFF & ~(1 << 12) & ~(1 << 13)
	m.layers = 1 << 12
	player_cam.cull_mask |= 1 << 12
	var s := ShaderMaterial.new()
	s.shader = preload("res://shaders/glass.gdshader")
	s.set_shader_parameter("view", m._view.get_texture())
	m.material_override = s
	return m

func _process(_dt: float) -> void:
	var n := global_basis.z.normalized()
	var d := (eye.global_position - global_position).dot(n)
	var on := d > 0.05 and eye.global_position.distance_to(global_position) < 12.0
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if not on: return
	var p := eye.global_position - n * d * 2.0
	_cam.global_transform = Transform3D(Basis(-global_basis.x.normalized(), global_basis.y.normalized(), -n), p)
	var c := _cam.global_transform.affine_inverse() * global_position
	_cam.set_frustum(_h, Vector2(c.x, c.y), maxf(0.01, d), 60.0)
