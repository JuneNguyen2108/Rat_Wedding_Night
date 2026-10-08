class_name CageTrap
extends Node3D
## Bamboo cage trap (requirements OBS-2). Walk in for the bait and the door drops behind you (4 m clatter). The way out
## is to climb the back wall to the high window before a cat comes. The cage is bamboo: climbable.

signal closed

@export var min_level := 0
const DROP := 0.21

var open := true
var _door: Node3D

func _ready() -> void:
	if Difficulty.level < min_level:
		queue_free()
		return
	add_to_group("traps")
	add_child(load("res://assets/models/cage_trap.glb").instantiate())
	_door = load("res://assets/models/cage_door.glb").instantiate()
	_door.position = Vector3(0, 0.22 + DROP, 0.16)          # held up above the opening (front = +Z)
	add_child(_door)
	var bait := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.008
	s.height = 0.012
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.95, 0.85, 0.55)
	s.material = m
	bait.mesh = s
	bait.position = Vector3(0, 0.014, -0.06)
	add_child(bait)
	var trigger := Area3D.new()
	trigger.collision_layer = 0
	trigger.collision_mask = 1
	var box := BoxShape3D.new()
	box.size = Vector3(0.16, 0.05, 0.12)
	var cs := CollisionShape3D.new()
	cs.shape = box
	cs.position = Vector3(0, 0.03, -0.06)
	trigger.add_child(cs)
	add_child(trigger)
	trigger.body_entered.connect(func(b):
		if open and b is Player:
			await get_tree().create_timer(0.4).timeout
			close())

func close() -> void:
	open = false
	var tw := create_tween()
	tw.tween_property(_door, "position:y", 0.22, 0.12).set_ease(Tween.EASE_IN)
	NoiseBus.emit(global_position, 4.0, self)
	closed.emit()
