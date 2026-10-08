class_name Mousetrap
extends Node3D
## Spring mousetrap (requirements OBS-1). Stepping on the bait snaps it: damage + a loud 5 m noise. A pebble (or any
## loose prop) dropped or thrown onto the bait snaps it harmlessly. Easy: the bait glows. Hell: may sit at another spot.

signal snapped(hurt: bool)

@export var damage := 40.0
@export var min_level := 0
@export var alt_positions: Array[Vector3] = []     ## Hell picks one of these (local offsets) at random

const NOISE := 5.0
var armed := true
var _bar_pivot: Node3D
var _bait_light: OmniLight3D

func _ready() -> void:
	if Difficulty.level < min_level:
		queue_free()
		return
	add_to_group("traps")
	if Difficulty.level == Difficulty.HELL and not alt_positions.is_empty() and randf() < 0.6:
		position += alt_positions[randi() % alt_positions.size()]
	add_child(load("res://assets/models/trap_base.glb").instantiate())
	_bar_pivot = Node3D.new()
	_bar_pivot.position = Vector3(0, 0.009, -0.006)         # the hinge, at the springs (bait is towards +Z)
	add_child(_bar_pivot)
	var bar: Node3D = load("res://assets/models/trap_bar.glb").instantiate()
	_bar_pivot.add_child(bar)
	_bar_pivot.rotation.x = 0.0                              # open: the bar lies back over -Z
	var trigger := Area3D.new()
	trigger.collision_layer = 0
	trigger.collision_mask = 1
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.045, 0.03, 0.05)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = Vector3(0, 0.02, 0.022)
	trigger.add_child(cs)
	add_child(trigger)
	trigger.body_entered.connect(_on_body)
	if Difficulty.value("traps_highlighted"):
		_bait_light = OmniLight3D.new()
		_bait_light.light_color = Color(1.0, 0.2, 0.1)
		_bait_light.light_energy = 0.4
		_bait_light.omni_range = 0.25
		_bait_light.position = Vector3(0, 0.03, 0.03)
		add_child(_bait_light)

func _on_body(body: Node3D) -> void:
	if not armed:
		return
	if body is Player:
		snap(body)
	elif body is RigidBody3D:
		snap(null)

func snap(victim: Node) -> void:
	armed = false
	var tw := create_tween()
	tw.tween_property(_bar_pivot, "rotation:x", deg_to_rad(178.0), 0.05)
	if is_instance_valid(_bait_light):
		_bait_light.queue_free()
	NoiseBus.emit(global_position, NOISE, self)
	Sound.play("trap_snap", global_position, 0.0, 1.3)
	if victim:
		victim.damage(damage, "trap")
	snapped.emit(victim != null)
