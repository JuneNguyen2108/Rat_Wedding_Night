class_name Junction extends Place
## Mường Khoang, ten to four on a white afternoon after rain. A tea stall, a locked hall, and the road to Bồ Hóng.
const VIEWS := {"off": [-1.1, 1.6, -4.0, -54, -3], "bus": [-1.0, 1.6, -7.0, 180, -2], "stall": [6.2, 1.6, -4.0, 0, -8], "seat": [6, 0.98, -6.62, 0, -14], "hall": [13.0, 1.6, -4.6, -5, 2], "window": [11.9, 1.8, -8.2, 10, -16], "sign": [-3.4, 1.6, -2.6, 24, 12], "way": [-6.0, 1.6, -3.4, 4, 0], "west": [-1, 1.6, -3.5, 90, 0], "east": [2, 1.6, -3.5, -90, 0], "south": [4, 1.6, -4.5, 180, 0], "boy": [7.0, 1.4, -5.2, -8, -20], "back": [-6.5, 1.6, -13, 180, 0], "post": [1.6, 1.5, -3.4, -40, -14]}
var bus_on := 0.0                       ## metres it has driven off
var bus_wall: StaticBody3D
var drumming := false
var _next := 0.0
var _beat := 0
var _t := 0.0
func _ready() -> void:
	name = "junction"
	step_kind = "dirt"
	room_echo = 0.02
	load_model("res://art/junction.glb")
	start = Transform3D(Basis(Vector3.UP, -0.95), Vector3(-1.1, 0.05, -4.0))
	air(Color(0.80, 0.82, 0.82), Color(0.74, 0.78, 0.80), 0.78, Color(0.78, 0.80, 0.80), 10.0, 95.0, 0.92)
	sunlight(Vector3(-55, 24, 0), Color(0.98, 0.96, 0.90), 0.95, 34)
	Mood.night = 0.05
	bus_wall = wall(AABB(Vector3(-2.2, 0, -2.6), Vector3(7.4, 2.6, 2.5)))
	for x in [-15.3, 19.4]: wall(AABB(Vector3(x, 0, -20), Vector3(0.4, 3.0, 28)))      # the district road, both ways
	person("driver", Vector3(-2.35, 0, -3.35), 0.9)
	person("luot", Vector3(6.05, 0, -8.28), 0.0, "sit").seat = 0.28
	person("chien", Vector3(7.62, 0, -6.95), -PI / 2, "drum").seat = 0.26
	var c := people.chien as Person
	c.pose = "sit"
	find("tea_pool").scale = Vector3(0.01, 1, 0.01)
	find("chopstick").visible = false
	var smoke := particles(Color(0.42, 0.42, 0.42, 0.13), 22, 2.4, Vector3(5.1, 0.4, -1.0), Vector3(0.1, 0.05, 0.1), 0.5, true)
	smoke.gravity = Vector3(0.25, 0.35, 0.1)
	smoke.name = "exhaust"
	steam(at("kettle") + Vector3(0.16, 0.12, 0), 0.10, 9)
	lamp(at("kettle") + Vector3(0, -0.12, 0.2), Color(1.0, 0.45, 0.16), 0.5, 1.4)
	Snd.src("kettle", self, at("kettle"), -8, 1.2)
	Snd.src("radio", self, at("radio"), -14, 0.9)
	Snd.beds({"junction": 0.8})
	Snd.room(0.03, 0.8)

func vis(n: String, on: bool) -> void: find(n).visible = on
func shot(_n: float) -> void:
	Mood.night = 0.05
	(who as Player).torch.visible = false
## The bus shuts its door and goes; the bags on its roof get smaller.
func drive_off() -> void:
	bus_wall.queue_free()
	(get_node("exhaust") as CPUParticles3D).emitting = false
	var b := find("bus")
	Snd.sfx("bus_start", b.global_position + Vector3(-2.5, 0.8, 0), 0)
	var a := Snd.src("bus_drive", b, Vector3(0, 0.8, -2.5), -4, 4.0)
	a.max_distance = 80
	var t := create_tween()
	t.tween_property(b, "position:x", b.position.x - 78.0, 11.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(b, "position:y", 0.02, 0.15).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(a, "volume_db", a.volume_db - 40.0, 3.0).set_delay(8.0)
	await t.finished
	if is_instance_valid(b): b.visible = false
	if is_instance_valid(a): a.stop()

func _process(dt: float) -> void:
	_t += dt
	find("hen_a").rotation.x = 0.5 * maxf(0.0, sin(_t * 1.7)) * maxf(0.0, sin(_t * 9.0))
	find("hen_b").rotation.x = 0.5 * maxf(0.0, sin(_t * 1.3 + 2.0)) * maxf(0.0, sin(_t * 8.0))
	find("dog").scale.y = 1.0 + 0.03 * sin(_t * 1.9)
	if not drumming: return
	_next -= dt
	if _next <= 0.0:                          # two quick, one rest: the beat of the drum he will hear tonight
		Snd.sfx("stick_tap", Vector3(7.2, 0.35, -6.95), 1.0 if _beat % 2 == 0 else -2.0)
		_next = 0.30 if _beat % 2 == 0 else 0.92
		_beat += 1
## Where he can go before he turns round by himself (the tests ask).
func allowed(q: Vector3) -> bool: return q.x > -14.8 and q.x < 19.3 and q.z > -19.0 and q.z < 6.0
