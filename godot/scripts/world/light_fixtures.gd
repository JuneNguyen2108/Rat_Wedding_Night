class_name LightFixtures
## Lamps, lanterns and candles hold their own light inside a mesh (paper shade, lamp glass). With shadows on, that mesh
## would block its own light. This turns off shadow casting for every mesh close to a light that casts shadows.

const RADIUS := 0.45   ## metres around the light

static func fix(root: Node) -> int:
	var lights: Array = root.find_children("*", "OmniLight3D", true, false)
	lights.append_array(root.find_children("*", "SpotLight3D", true, false))
	var fixed := 0
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var centre := mi.global_transform * mi.get_aabb().get_center()
		for l in lights:
			if centre.distance_to((l as Node3D).global_position) < RADIUS:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				fixed += 1
				break
	return fixed
