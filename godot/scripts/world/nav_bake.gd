class_name NavBake
extends NavigationRegion3D
## Bakes a navmesh for CATS from the static colliders of its parent level when the level loads (requirements ENM-1).
## In the village every area has its own, cut 20 cm short of the area border and never joined to its neighbours:
## a cat lives in its area (it streams in and out with it) and gives up a chase at the border.
## Cat-sized agent: radius 10 cm, height 28 cm, steps up to 30 cm (they hop onto the veranda), so the 4-8 cm mouse gaps
## under doors and fences never connect for them.

const CELL := 0.05
const CELL_H := 0.02

func _ready() -> void:
	var nm := NavigationMesh.new()
	nm.cell_size = CELL
	nm.cell_height = CELL_H
	nm.agent_radius = 0.1
	nm.agent_height = 0.28
	nm.agent_max_climb = 0.3
	nm.agent_max_slope = 50.0
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = 1
	nm.region_min_size = 1
	var map := get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(map, CELL)
	NavigationServer3D.map_set_cell_height(map, CELL_H)
	NavigationServer3D.map_set_edge_connection_margin(map, 0.01)   # areas never join: a cat stays in its own area
	var src := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, src, get_parent())
	_add_terrain(src)
	# cats walk at ground level only: without this the tops of hedges, walls and roofs got navmesh too and a patrol
	# snapped up there (playtest 2026-10-09: "no cat in the bamboo lane": it was walking on top of the hedge)
	var b := src.get_bounds()
	nm.filter_baking_aabb = AABB(Vector3(b.position.x, -1.0, b.position.z), Vector3(b.size.x, 1.8, b.size.z))
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	navigation_mesh = nm
	print("navmesh: %d polygons" % nm.get_polygon_count())

## Terrain3D collision is not a scene node, so its ground is added by hand (only the part under this area).
func _add_terrain(src: NavigationMeshSourceGeometryData3D) -> void:
	var terrain := get_tree().get_first_node_in_group("terrain")
	var area := get_parent()
	if terrain == null or not "area_id" in area or not WorldMap.AREAS.has(area.area_id):
		return
	var b: Array = WorldMap.AREAS[area.area_id].bounds
	const INSET := 0.2                                   # stop short of the border (the next area's walls are not here)
	var box := AABB(Vector3(b[0] + INSET, -2.0, b[1] + INSET), Vector3(b[2] - b[0] - 2 * INSET, 4.0, b[3] - b[1] - 2 * INSET))
	var faces: PackedVector3Array = terrain.generate_nav_mesh_source_geometry(box, false)
	if faces.is_empty():                                 # terrain region not ready yet: the static colliders still bake
		return
	src.add_faces(faces, Transform3D.IDENTITY)
