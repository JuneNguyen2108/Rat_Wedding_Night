class_name VillageArea
extends Node3D
## Root of one village area scene (requirements WLD-6). Remembers what changed while the player was here — moved loose
## props, eaten food — and puts it back when the area streams in again.

@export var area_id := ""

func _ready() -> void:
	add_to_group("village_area")
	CC0Materials.apply(self)
	LightFixtures.fix(self)
	restore_state()

func _props() -> Array:
	return find_children("*", "RigidBody3D", true, false).filter(func(n): return n is PropBody)

func save_state() -> void:
	if SaveGame.data.is_empty():
		return
	var st := SaveGame.area_state(area_id)
	var props := {}
	for pb in _props():
		var t: Transform3D = pb.global_transform
		props[String(get_path_to(pb))] = [t.origin.x, t.origin.y, t.origin.z, t.basis.get_euler().x, t.basis.get_euler().y, t.basis.get_euler().z]
	st["props"] = props

func restore_state() -> void:
	if SaveGame.data.is_empty():
		return
	var st := SaveGame.area_state(area_id)
	var props: Dictionary = st.get("props", {})
	for path in props:
		var pb := get_node_or_null(NodePath(path)) as RigidBody3D
		if pb:
			var v: Array = props[path]
			pb.global_transform = Transform3D(Basis.from_euler(Vector3(v[3], v[4], v[5])), Vector3(v[0], v[1], v[2]))
	var eaten: Array = st.get("food", [])
	for f in find_children("*", "Area3D", true, false):
		if f is Food and f.id != "" and f.id in eaten:
			f.queue_free()

## Food calls this when eaten so it stays gone.
func food_eaten(id: String) -> void:
	if id == "" or SaveGame.data.is_empty():
		return
	var st := SaveGame.area_state(area_id)
	var eaten: Array = st.get("food", [])
	if not id in eaten:
		eaten.append(id)
	st["food"] = eaten
