class_name RatNPC
extends Node3D
## A rat of the hamlet (NPC). E talks: its lines play as subtitles while the mouse can keep moving. Some rats do
## something when you talk to them (the elder hands over the lantern; Thầy Cúng ends the chapter). The model is the
## CC0 Poly Haven street rat; it breathes and turns to look at the mouse when it is near.

signal talked(npc: String)

@export var npc := "worker"                 ## elder · ut · thay_cung · worker
@export var lines: PackedStringArray = []   ## strings.csv keys, said in order
@export var size := 1.0

const MODEL := "res://assets/cc0/models/street_rat/street_rat_1k.gltf"

var _model: Node3D
var _t := randf() * 10.0
var _base_yaw := 0.0
var _spoken := 0

func _ready() -> void:
	add_to_group("npcs")
	_model = load(MODEL).instantiate()
	_model.scale = Vector3.ONE * size
	add_child(_model)
	_base_yaw = rotation.y
	var body := StaticBody3D.new()                        # something for the interact ray to hit
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.1, 0.08, 0.2) * size
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position.y = 0.04 * size
	body.add_child(cs)
	body.collision_layer = 1
	add_child(body)

func get_prompt() -> String:
	return tr("PROMPT_TALK") % tr("NPC_" + npc.to_upper())

func interact(_player: Node) -> void:
	if lines.is_empty():
		return
	var name_key := "NPC_" + npc.to_upper()
	if npc == "worker":                                   # workers say one line each time
		get_tree().call_group("game", "say", [[name_key, lines[_spoken % lines.size()]]])
		_spoken += 1
	else:
		var seq := []
		for l in lines:
			seq.append([name_key, l])
		get_tree().call_group("game", "say", seq)
	talked.emit(npc)
	get_tree().call_group("chapter_script", "on_talked", npc)

func _process(delta: float) -> void:
	_t += delta
	_model.scale = Vector3.ONE * size * Vector3(1.0, 1.0 + sin(_t * 2.4) * 0.025, 1.0)
	var mouse := get_tree().get_first_node_in_group("player") as Node3D
	var want := _base_yaw
	if mouse and global_position.distance_to(mouse.global_position) < 1.0:
		var d := mouse.global_position - global_position
		want = atan2(d.x, d.z)
	rotation.y = lerp_angle(rotation.y, want, 1.0 - exp(-3.0 * delta))
