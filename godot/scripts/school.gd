class_name School extends Place
## The yard of Hà Thành University of Culture, half empty after the holiday.
var _t := 0.0
func _ready() -> void:
	name = "school"
	load_model("res://art/school.glb")
	step_kind = "dirt"
	start = Transform3D(Basis(), Vector3(-0.4, 0.02, 3.4))
	air(Color(0.78, 0.82, 0.80), Color(0.80, 0.80, 0.76), 0.62, Color(0.82, 0.80, 0.70), 8.0, 75.0, 0.75)
	sunlight(Vector3(-34, 38, 0), Color(1.0, 0.86, 0.62), 2.9, 42)
	read_things("school_look")
	front("notice_board", find("notice_board").global_basis * Vector3(0, 0, 1))
	steam(at("tea_glass_hot") + Vector3(0, 0.06, 0), 0.05, 6)
	var petals := particles(Color(0.80, 0.16, 0.08), 26, 7.0, Vector3(4.6, 4.6, -5.4), Vector3(3.0, 0.4, 3.0), 0.05)
	petals.gravity = Vector3(0.05, -0.55, 0.1)
	petals.angular_velocity_max = 160
	person("thom", Vector3(5.0, 0, -6.1), 0.0, "sit").seat = 0.26
	person("hanh", Vector3(4.45, 0, -4.55), PI, "tea").seat = 0.26
	people.hanh.rotation.y = 2.4
	person("stu0", Vector3(-3.1, 0, -7.2), PI / 2, "sit").seat = 0.46
	person("stu3", Vector3(-2.2, 0, -6.6), -PI / 2 - 0.6)
	person("stu5", Vector3(-6.0, 0.15, -19.8), 0.5)
	person("stu2", Vector3(-5.3, 0.15, -19.6), -0.6)
	person("pas0", Vector3(6.5, 0.15, -18.7), PI)
	Snd.src("crowd", self, Vector3(-4.5, 1.3, -18.0), -8, 1.6)
	Snd.beds({"schoolyard": 1.0, "cicadas": 0.5})
	Snd.room(0.05, 0.7)
	Mood.night = 0.0
	wall(box(0, 0, 4.6, 6, 3, 0.2))

func _process(dt: float) -> void:
	_t += dt
	find("flag").rotation.y = sin(_t * 0.7) * 0.10
