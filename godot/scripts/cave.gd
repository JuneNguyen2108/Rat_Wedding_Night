class_name Cave extends Place
## Chapter 4 (art/cave.py): the hole behind the bald mountain, the hall of the cats, and apart from it the throat of rock where no light ever came. One metre is 16 cm.
const VIEWS := {"out": [0, 1.3, 11.5, 0, 4], "mouth": [0, 1.3, 4.0, 0, 6], "in": [0, 1.3, -7.6, 0, 6], "hall": [0, 1.3, -12.0, 0, 4], "left": [-3, 1.3, -18, 70, 6], "right": [2, 1.3, -18, -80, 8], "back": [0, 1.3, -24, 180, 6], "stone": [0, 1.3, -21.5, 0, 0], "down": [-6, 1.3, -24, 55, 2], "c1": [60, 1.3, 1.6, 20, 0], "c2": [54.5, 1.3, -11, 0, 0], "c3": [62, 1.3, -22, 30, 0], "c4": [56.5, 1.3, -33, 25, 6]}
var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cave.json"))
var tubes := {}                      ## name of a passage -> its points
var cold: OmniLight3D                ## what the moon leaves in the hall
var fire: OmniLight3D
var _t := 0.0
func _ready() -> void:
	name = "cave"
	load_model("res://art/cave.glb")
	step_kind = "rat"
	room_echo = 0.34
	start = Transform3D(Basis(), Vector3(0, 0.05, 11.0))
	for q in data.tubes:
		var P: Array = q.p.map(func(e): return Vector3(e[0], e[2], -e[1]))
		gallery(P, q.half, q.top, str(q.key).begins_with("x") or q.key == "down")
		tubes[q.key] = P
	air(Color(0.030, 0.042, 0.072), Color(0.34, 0.42, 0.60), 0.85, Color(0.010, 0.013, 0.022), 4.0, 34.0)
	sunlight(Vector3(-52, 24, 0), Color(0.56, 0.68, 0.98), 1.5, 30)
	lamp(Vector3(0.6, 2.2, 1.2), Color(0.50, 0.62, 0.92), 1.2, 7.0)
	cold = lamp(Vector3(0, 6.0, -19), Color(0.44, 0.56, 0.84), 2.1, 16.0)
	lamp(Vector3(0, 1.8, -7.0), Color(0.46, 0.58, 0.86), 0.9, 6.0)
	lamp(Vector3(-0.6, 3.0, -25.4), Color(0.62, 0.68, 0.84), 1.1, 7.0)
	fire = lamp(Vector3(54.6, 2.6, -36.5), Color(0.50, 0.62, 0.86), 0.0, 12.0)
	var drips := particles(Color(0.7, 0.8, 1.0, 0.35), 16, 1.5, Vector3(0, 7.0, -19), Vector3(9, 0.3, 9), 0.05)
	drips.gravity = Vector3(0, -7, 0)
	Mood.night = 0.85
func shot(_n: float) -> void: pass
## The throat: nothing but what a claw strikes out of it.
func dark() -> void:
	env.background_color = Color.BLACK
	env.ambient_light_energy = 0.09
	env.fog_light_color = Color.BLACK
	env.fog_depth_begin = 1.5
	env.fog_depth_end = 9.0
	sun.visible = false
	cold.light_energy = 0.0
func room_at(i: int) -> Vector3: return Vector3(data.rooms[i][0], 0.05, -data.rooms[i][1])
func ledges() -> Array: return data.ledges.map(func(e): return Vector3(e[0], e[2], -e[1]))
