class_name Chapters
## The six chapters (requirements §2, §7 MOON-3). `scene` is empty until the chapter's map exists; Ch1 and Ch2 use the
## M2 test course as a placeholder until milestones M4 / M5 build their real maps.

const PLACEHOLDER := "res://scenes/lab/test_course.tscn"
const VILLAGE := "res://scenes/world/village.tscn"

const LIST := [
	{"id": 1, "night": "Mùng 1", "title": "CH1_TITLE", "objective": "CH1_OBJ", "scene": VILLAGE,
		"start": [0.6, 0.05, 6.4, 1.1], "objective_area": "dinh",
		"weather": Night.Weather.CLEAR, "moon": Night.Moon.NORMAL},
	{"id": 2, "night": "Mùng 3", "title": "CH2_TITLE", "objective": "CH2_OBJ", "scene": VILLAGE,
		"start": [-6.0, 0.05, -21.6, 1.5708], "objective_area": "ly_house",
		"weather": Night.Weather.RAIN, "moon": Night.Moon.NORMAL},
	{"id": 3, "night": "Mùng 5", "title": "CH3_TITLE", "objective": "CH3_OBJ", "scene": "",
		"weather": Night.Weather.FOG, "moon": Night.Moon.NORMAL},
	{"id": 4, "night": "Mùng 7", "title": "CH4_TITLE", "objective": "CH4_OBJ", "scene": "",
		"weather": Night.Weather.STORM, "moon": Night.Moon.BLOOD},
	{"id": 5, "night": "Mùng 9", "title": "CH5_TITLE", "objective": "CH5_OBJ", "scene": "",
		"weather": Night.Weather.RAIN, "moon": Night.Moon.BLOOD},
	{"id": 6, "night": "Mùng 10", "title": "CH6_TITLE", "objective": "CH6_OBJ", "scene": "",
		"weather": Night.Weather.STORM, "moon": Night.Moon.BLOOD},
]

static func get_chapter(id: int) -> Dictionary:
	for c in LIST:
		if c.id == id:
			return c
	return {}
