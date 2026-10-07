class_name NavBake
extends NavigationRegion3D
## Bakes a navmesh for CATS from the static colliders of its parent level when the level loads (requirements ENM-1).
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
	var src := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, src, get_parent())
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	navigation_mesh = nm
	print("navmesh: %d polygons" % nm.get_polygon_count())
