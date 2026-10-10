class_name ChalkArrow
extends Node3D
## A chalk arrow on the ground, drawn by the elder's rats to show the way (playtest 2026-10-10). Points along +Z.
## Faintly bright so it reads at night; only shown in its chapters.

@export var first_chapter := 1
@export var last_chapter := 6

func _ready() -> void:
	var ch: int = int(SaveGame.data.get("chapter", 1)) if not SaveGame.data.is_empty() else 1
	if ch < first_chapter or ch > last_chapter:
		queue_free()
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# shaft and head, 75 cm long: big enough to read from a mouse's eye 7 cm above the ground
	const S := 2.5
	var pts := [Vector2(-0.025, -0.15) * S, Vector2(0.025, -0.15) * S, Vector2(0.03, 0.04) * S, Vector2(0.075, 0.04) * S,
		Vector2(0.0, 0.15) * S, Vector2(-0.075, 0.04) * S, Vector2(-0.03, 0.04) * S]
	var tris := Geometry2D.triangulate_polygon(PackedVector2Array(pts))
	st.set_normal(Vector3.UP)
	for i in tris:
		st.add_vertex(Vector3(pts[i].x, 0.0, pts[i].y))
	var mesh := st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.92, 0.9, 0.82, 0.75)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.emission_enabled = true
	m.emission = Color(0.9, 0.85, 0.7)
	m.emission_energy_multiplier = 0.6
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
