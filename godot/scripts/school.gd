class_name School extends Place
## The yard of Hà Thành University of Culture, half empty after the holiday.
const DOOR := Vector3(-2.1, 0.16, -21.1)
var _t := 0.0
var _bar: StaticBody3D
var _swing: Tween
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
	_bar = wall(box(DOOR.x, 0.1, DOOR.z, 1.1, 2.4, 0.2))
	lamp(Vector3(-2.1, 2.75, -22.7), Color(1.0, 0.90, 0.70), 1.5, 4.6)

func shut() -> bool: return _bar != null
## The class door: 15 degrees is ajar, 95 wide open. Only `free` lets him walk through.
func class_door(deg: float, seconds := 0.9, free := false) -> void:
	if _swing: _swing.kill()
	Snd.sfx("door_creak", DOOR + Vector3.UP)
	if free and _bar:
		_bar.queue_free()
		_bar = null
	_swing = create_tween().set_trans(Tween.TRANS_SINE)
	_swing.tween_property(find("class_door"), "rotation:y", deg_to_rad(deg), seconds)

func _process(dt: float) -> void:
	_t += dt
	find("flag").rotation.y = sin(_t * 0.7) * 0.10
