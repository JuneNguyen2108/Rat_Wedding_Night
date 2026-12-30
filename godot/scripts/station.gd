class_name Station extends Place
## The western bus station, a corner of it, ten to nine on a pale morning.
func _ready() -> void:
	name = "station"
	load_model("res://art/station.glb")
	step_kind = "shoe"
	start = Transform3D(Basis(), Vector3(1.0, 0.02, 1.6))
	air(Color(0.74, 0.76, 0.75), Color(0.76, 0.78, 0.78), 0.80, Color(0.74, 0.75, 0.73), 6.0, 60.0, 0.9)
	sunlight(Vector3(-42, 30, 0), Color(0.96, 0.92, 0.84), 1.35, 36)
	lamp(Vector3(-10.0, 2.7, -4.2), Color(0.86, 0.97, 0.78), 1.3, 5.0)
	read_things("station_look")
	person("seller", Vector3(-10.1, 0.14, -4.2), PI / 2, "sit").seat = 0.45
	person("watch", Vector3(-3.7, 0, -3.35), 0.0, "sit").seat = 0.28
	person("bread", Vector3(4.6, 0, -2.45), 0.0, "hold")
	person("driver", Vector3(3.1, 0, -11.0), -0.5)
	person("pas0", Vector3(-8.05, 0.14, -8.2), PI / 2, "doze").seat = 0.45
	person("pas1", Vector3(-8.05, 0.14, -9.2), PI / 2, "sit").seat = 0.45
	person("pas2", Vector3(-8.05, 0.14, -0.6), PI / 2, "sit").seat = 0.45
	person("pas3", Vector3(-2.6, 0, -11.4), 0.7)
	person("pas4", Vector3(-3.3, 0, -10.9), 2.2)
	person("pas5", Vector3(-2.0, 0, -6.0), -0.8)
	person("pas6", Vector3(7.6, 0, -6.4), 2.0)
	person("stu1", Vector3(2.4, 0, -5.2), -1.9)
	person("hen", Vector3(1.9, 0, -12.6), -0.9)
	stroll()
	var smoke := particles(Color(0.42, 0.42, 0.42, 0.13), 26, 2.6, at("coach_0") + Vector3(1.3, -1.0, -3.6), Vector3(0.1, 0.05, 0.1), 0.6, true)
	smoke.gravity = Vector3(0.25, 0.35, 0.1)
	Snd.src("engine_out", self, at("coach_0") + Vector3(0, -0.4, 2.0), -2, 2.4)
	Snd.src("crowd", self, Vector3(-7.6, 1.4, -8), -4, 2.0)
	Snd.beds({"bus_station": 1.0})
	Snd.room(0.10, 0.8)
	Mood.night = 0.1
	calls()

func stroll() -> void:                          ## two people who are always on the way somewhere
	for a in [["pas7", [Vector3(-6.6, 0, -11.8), Vector3(-6.4, 0, 0.0), Vector3(8.6, 0, 0.6), Vector3(-6.4, 0, 0.0)], 1.1], ["stu3", [Vector3(8.0, 0, -2.6), Vector3(-0.6, 0, -8.0), Vector3(-6.5, 0, -7.0), Vector3(-0.6, 0, -8.0)], 1.35]]: _round(a)
func _round(a: Array) -> void:
	var p := person(a[0], a[1][0])
	while is_inside_tree():
		await p.go(a[1].slice(1) + [a[1][0]], a[2])
		if not is_inside_tree(): return
		await get_tree().create_timer(randf_range(1, 4), false).timeout

func calls() -> void:                           ## what a station sounds like from time to time
	while is_inside_tree():
		await get_tree().create_timer(randf_range(5, 13), false).timeout
		if not is_inside_tree(): return
		match randi() % 4:
			0: Snd.sfx("moto_pass", Vector3(randf_range(-8, 8), 0.6, 5.5))
			1: Snd.sfx("bus_horn", Vector3(-3, 1.5, 7), -8)
			2: Snd.sfx("cough", Vector3(-8.0, 1.2, -8.2), -4)
			3: Snd.sfx("bus_brake", Vector3(9, 1, -9), -6)
