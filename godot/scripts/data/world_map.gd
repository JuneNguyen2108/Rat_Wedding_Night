class_name WorldMap
## The one connected village (requirements WLD-1..7). Every area is a scene authored in VILLAGE coordinates (metres,
## x = east, z = south), so areas fit together without offsets. `bounds` = [x0, z0, x1, z1] on the ground.
## An area is reachable once SaveGame chapter >= `unlock`. Joins between neighbours are physical squeeze points in the
## area scenes (tunnel, gate gap, drain, fence hole, ditch); locked ones carry a PathLock until their chapter.

const AREAS := {
	"hamlet": {"name": "AREA_HAMLET", "bounds": [-12.0, -6.0, 12.0, 12.0], "unlock": 1,
		"neighbors": ["well_square"], "scene": "res://scenes/world/areas/hamlet.tscn"},
	"well_square": {"name": "AREA_WELL_SQUARE", "bounds": [-12.0, -32.0, 12.0, -6.0], "unlock": 1,
		"neighbors": ["hamlet", "bamboo_lane", "ly_alley"], "scene": "res://scenes/world/areas/well_square.tscn"},
	"bamboo_lane": {"name": "AREA_BAMBOO_LANE", "bounds": [-3.0, -74.0, 7.0, -32.0], "unlock": 1,
		"neighbors": ["well_square", "market", "rice_field"], "scene": "res://scenes/world/areas/bamboo_lane.tscn"},
	"market": {"name": "AREA_MARKET", "bounds": [-8.0, -96.0, 18.0, -74.0], "unlock": 1,
		"neighbors": ["bamboo_lane", "dinh", "back_alley", "ly_garden"], "scene": "res://scenes/world/areas/market.tscn"},
	"dinh": {"name": "AREA_DINH", "bounds": [-10.0, -128.0, 22.0, -96.0], "unlock": 1,
		"neighbors": ["market"], "scene": "res://scenes/world/areas/dinh.tscn"},
	# chapter 2: the Lý family compound, west of the bamboo lane (requirements §9)
	"ly_alley": {"name": "AREA_LY_ALLEY", "bounds": [-24.0, -32.0, -12.0, -14.0], "unlock": 2,
		"neighbors": ["well_square", "ly_yard"], "scene": "res://scenes/world/areas/ly_alley.tscn"},
	"ly_yard": {"name": "AREA_LY_YARD", "bounds": [-40.0, -50.0, -3.0, -32.0], "unlock": 2,
		"neighbors": ["ly_alley", "ly_house"], "scene": "res://scenes/world/areas/ly_yard.tscn"},
	"ly_house": {"name": "AREA_LY_HOUSE", "bounds": [-40.0, -64.0, -3.0, -50.0], "unlock": 2,
		"neighbors": ["ly_yard", "ly_garden"], "scene": "res://scenes/world/areas/ly_house.tscn"},
	"ly_garden": {"name": "AREA_LY_GARDEN", "bounds": [-40.0, -74.0, -3.0, -64.0], "unlock": 2,
		"neighbors": ["ly_house", "market"], "scene": "res://scenes/world/areas/ly_garden.tscn"},
	# later chapters: joins exist (locked) but the areas are built later
	"back_alley": {"name": "AREA_BACK_ALLEY", "bounds": [18.0, -92.0, 32.0, -78.0], "unlock": 4,
		"neighbors": ["market"], "scene": ""},
	"rice_field": {"name": "AREA_RICE_FIELD", "bounds": [7.0, -70.0, 44.0, -36.0], "unlock": 3,
		"neighbors": ["bamboo_lane"], "scene": ""},
}

static func area_at(p: Vector3) -> String:
	for id in AREAS:
		var b: Array = AREAS[id].bounds
		if p.x >= b[0] and p.x < b[2] and p.z >= b[1] and p.z < b[3]:
			return id
	return ""

static func is_open(id: String, chapter: int) -> bool:
	return AREAS.has(id) and chapter >= int(AREAS[id].unlock) and AREAS[id].scene != ""
