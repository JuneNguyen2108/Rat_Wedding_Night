extends Node
## Chapter 2 story beats (requirements §9): into the Lý compound, up onto the altar, push the boiled chicken off,
## drag it out through the storeroom drain and the garden fence hole. The storm breaks once the chicken leaves the altar.
## Main adds this node next to the village when chapter 2 starts (group "chapter_script").

const STEPS := {
	"alley": "OBJ2_ALLEY",
	"yard": "OBJ2_YARD",
	"house": "OBJ2_HOUSE",
	"altar": "OBJ2_PUSH",
	"escape": "OBJ2_ESCAPE",
}
const ORDER := ["alley", "yard", "house", "altar", "escape"]
const AREA_STAGE := {"ly_alley": "alley", "ly_yard": "yard", "ly_house": "house"}
## the way (HUD guide) for each stage: the Lý gate on the square's west side, the drain at the end of the alley, the
## veranda and the main door, the rice sack (the first step up to the altar); out through the storeroom drain and
## the broken brick in the garden wall
const GUIDE := {
	"alley": [[-11.4, -14.9], [-14.5, -15.5], [-17.6, -21.0], [-18.0, -24.8], [-18.0, -26.4]],
	"yard": [[-18.0, -26.4], [-21.0, -31.0], [-24.0, -36.6], [-24.0, -38.4], [-24.0, -40.5]],
	"house": [[-21.5, -41.5], [-20.55, -42.5]],
	"altar": [],
	"escape": [[-20.5, -43.9], [-20.5, -44.9], [-14.0, -52.5], [-6.0, -56.7], [-3.4, -56.7]],
}
## the altar top in village coordinates (house_ly at (-24, -37.3), altar 6.45 m in, top 1.10 m above the 0.25 m floor)
const ALTAR := Vector3(-24.0, 1.35, -43.75)
const ALTAR_HALF := Vector2(0.8, 0.4)

var stage := ""
var chicken: Node3D
var _look := 0.0

func _ready() -> void:
	add_to_group("chapter_script")
	var village := get_tree().get_first_node_in_group("village")
	if village:
		village.area_entered.connect(_on_area)
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.has_lantern = true                          # the elder's lantern from chapter 1
	set_stage("alley")
	if not SaveGame.data.is_empty():
		if SaveGame.data.get("checkpoint", "") == "":      # a fresh start (or replay): the rain hasn't turned yet
			SaveGame.data.erase("ch2_storm")
		elif SaveGame.data.get("ch2_storm", false):
			_storm(false)
	if village and village.current != "" and AREA_STAGE.has(village.current):
		_on_area(village.current)

func set_stage(s: String) -> void:
	if ORDER.find(s) <= ORDER.find(stage):
		return
	stage = s
	get_tree().call_group("game", "objective", tr(STEPS[s]))
	get_tree().call_group("game", "guide", GUIDE[s])

func _on_area(id: String) -> void:
	if AREA_STAGE.has(id):
		set_stage(AREA_STAGE[id])

func _physics_process(delta: float) -> void:
	_look -= delta
	if not is_instance_valid(chicken):
		if _look > 0.0:
			return
		_look = 1.0
		chicken = get_tree().root.find_child("Chicken", true, false) as Node3D
		if chicken == null:
			return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player and _on_altar(player.global_position):
		set_stage("altar")
	# the chicken has left the altar top: fallen or pushed
	if stage != "escape" and chicken.global_position.y < ALTAR.y - 0.3:
		set_stage("escape")
		_storm(true)

func _on_altar(p: Vector3) -> bool:
	return absf(p.x - ALTAR.x) < ALTAR_HALF.x and absf(p.z - ALTAR.z) < ALTAR_HALF.y and p.y > ALTAR.y - 0.1

## Requirements §9: rain turns into a storm once the chicken leaves the altar.
func _storm(announce: bool) -> void:
	Night.set_weather(Night.Weather.STORM)
	if not SaveGame.data.is_empty():
		SaveGame.data["ch2_storm"] = true
	if announce:
		get_tree().call_group("game", "toast", tr("HUD_STORM"))

func on_talked(_npc: String) -> void:
	pass

func on_chicken_out() -> void:
	get_tree().call_group("game", "complete_chapter")
