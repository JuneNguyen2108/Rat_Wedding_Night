extends Node
## Chapter 1 story beats (requirements §8): objectives follow where the mouse is and who it has talked to.
## Main adds this node next to the village when chapter 1 starts (group "chapter_script").

const STEPS := {               # stage -> objective key
	"elder": "OBJ1_ELDER",
	"tunnel": "OBJ1_TUNNEL",
	"square": "OBJ1_SQUARE",
	"lane": "OBJ1_LANE",
	"market": "OBJ1_MARKET",
	"dinh": "OBJ1_DINH",
}
const AREA_STAGE := {"well_square": "square", "bamboo_lane": "lane", "market": "market", "dinh": "dinh"}
const ORDER := ["elder", "tunnel", "square", "lane", "market", "dinh"]
## the way (HUD guide): round the banyan's roots, through the root tunnel, under the fallen door, under the village
## gate, up the bamboo lane, between the stalls to the incense (the robot mouse in tools/route_test.gd walks it)
const ROUTE := [[-4.6, 6.6], [-5.6, 2.0], [-4.6, -3.6], [0.0, -5.2], [0.0, -7.2], [-0.8, -11.0], [0.0, -15.1],
	[0.0, -17.9], [1.0, -22.6], [1.0, -25.6], [1.3, -29.0], [1.2, -33.8], [0.45, -35.6], [0.45, -38.0], [1.3, -39.0],
	[1.0, -42.6], [1.4, -46.5], [8.0, -48.2], [8.0, -53.3], [11.0, -54.7], [11.0, -61.3], [11.0, -65.6]]
const ELDER := [[-1.0, 5.6]]

var stage := ""

func _ready() -> void:
	add_to_group("chapter_script")
	var village := get_tree().get_first_node_in_group("village")
	if village:
		village.area_entered.connect(_on_area)
	var player := get_tree().get_first_node_in_group("player")
	var has_lantern: bool = SaveGame.data.get("ch1_lantern", false) if not SaveGame.data.is_empty() else false
	if player:
		player.has_lantern = has_lantern
	set_stage("tunnel" if has_lantern else "elder")
	if village and village.current != "" and AREA_STAGE.has(village.current):
		_on_area(village.current)

func set_stage(s: String) -> void:
	if ORDER.find(s) <= ORDER.find(stage):
		return
	var first := stage == "" or stage == "elder"
	stage = s
	get_tree().call_group("game", "objective", tr(STEPS[s]))
	if s == "elder":
		get_tree().call_group("game", "guide", ELDER)
	elif first:
		get_tree().call_group("game", "guide", ROUTE)

func _on_area(id: String) -> void:
	if AREA_STAGE.has(id):
		set_stage(AREA_STAGE[id])

func on_talked(npc: String) -> void:
	match npc:
		"elder":
			var player := get_tree().get_first_node_in_group("player")
			if player and not player.has_lantern:
				player.has_lantern = true
				player.set_lantern(true)
				if not SaveGame.data.is_empty():
					SaveGame.data["ch1_lantern"] = true
				get_tree().call_group("game", "hint", "HINT_LANTERN")
			set_stage("tunnel")
		"thay_cung":
			await get_tree().create_timer(6.0).timeout       # let him finish his lines
			get_tree().call_group("game", "complete_chapter")
