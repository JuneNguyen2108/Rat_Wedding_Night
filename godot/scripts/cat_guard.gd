class_name CatGuard
extends Node3D
## A cat guarding the Chapter 2 level. Not a full AI yet: it scans with its head, flicks its tail, and listens.
##
## Guard (sitting): the head sweeps left and right; the cat SEES the mouse when it is inside the view cone, close enough and
## nothing solid is between them (hide under a basket, cart or behind a jar and the line of sight is blocked).
## Sleeper: breathes slowly; a loud noise nearby makes it lift its head and turn towards the sound.
## Both: hear_noise() (group "noise_listeners") turns the head to the sound and holds it for a few seconds.
##
## Emits `spotted` when the mouse is seen. Gameplay (chasing, catching) comes later.

@export var sleeping := false
@export var scan_degrees := 70.0           ## head sweep, each side of the body's forward direction
@export var scan_speed := 0.35             ## rad/s
@export var view_distance := 3.5           ## metres
@export var view_half_angle := 38.0        ## degrees
@export var hearing_scale := 3.0           ## a noise of loudness L is heard up to L x hearing_scale metres

signal spotted(mouse: Node3D)
signal heard(position: Vector3)

var _head: Node3D
var _tail: Node3D
var _body: Node3D
var _t := randf() * 10.0
var _look_at_noise := 0.0                   ## seconds left staring at a noise
var _noise_yaw := 0.0
var _alert := 0.0
var _seen_cooldown := 0.0
var _mouse: Node3D
var _own_colliders: Array[RID] = []

func _ready() -> void:
	add_to_group("noise_listeners")
	_head = get_node_or_null("Head")
	_tail = get_node_or_null("Tail")
	_body = get_node_or_null("Body")
	for c in find_children("*", "CollisionObject3D", true, false):
		_own_colliders.append((c as CollisionObject3D).get_rid())

func hear_noise(at: Vector3, loudness: float) -> void:
	if global_position.distance_to(at) > loudness * hearing_scale:
		return
	var local := to_local(at)
	_noise_yaw = atan2(local.x, local.z)         # model front is +Z in Godot
	_look_at_noise = 3.5 if not sleeping else 6.0
	_alert = 1.0
	heard.emit(at)

func _physics_process(delta: float) -> void:
	_t += delta
	_look_at_noise = maxf(0.0, _look_at_noise - delta)
	_alert = move_toward(_alert, 1.0 if _look_at_noise > 0.0 else 0.0, delta * 1.5)
	_seen_cooldown = maxf(0.0, _seen_cooldown - delta)
	if sleeping:
		_animate_sleeper()
	else:
		_animate_guard(delta)
		_look_for_mouse()

func _animate_guard(delta: float) -> void:
	if _head:
		var target := sin(_t * scan_speed) * deg_to_rad(scan_degrees)
		if _look_at_noise > 0.0:
			target = clampf(_noise_yaw, -deg_to_rad(110.0), deg_to_rad(110.0))
		_head.rotation.y = lerp_angle(_head.rotation.y, target, 1.0 - exp(-(2.0 + 6.0 * _alert) * delta))
		_head.rotation.x = lerpf(_head.rotation.x, -0.12 * _alert, 1.0 - exp(-3.0 * delta))
	if _tail:
		_tail.rotation.y = sin(_t * 0.9) * 0.18 + sin(_t * 2.3) * 0.05 * (1.0 + _alert * 2.0)
	if _body:
		_body.scale.y = 1.0 + sin(_t * 1.6) * 0.012

func _animate_sleeper() -> void:
	var breath := sin(_t * 1.3) * 0.025
	scale = Vector3(1.0 + breath * 0.5, 1.0 + breath, 1.0 + breath * 0.5)
	if _look_at_noise > 0.0:
		rotation.y = lerp_angle(rotation.y, rotation.y + _noise_yaw, 0.02)

## Direct line of sight to the mouse inside the view cone, blocked by anything solid.
func _look_for_mouse() -> void:
	if _mouse == null or not is_instance_valid(_mouse):
		_mouse = get_tree().get_first_node_in_group("player") as Node3D
		return
	var eye := (_head.global_position if _head else global_position) + Vector3(0, 0.06, 0)
	var target := _mouse.global_position + Vector3(0, 0.03, 0)
	var to := target - eye
	if to.length() > view_distance:
		return
	var forward := (_head.global_transform.basis.z if _head else global_transform.basis.z)
	forward.y = 0.0
	to.y = 0.0
	if to.length() < 0.001 or forward.normalized().angle_to(to.normalized()) > deg_to_rad(view_half_angle):
		return
	if _seen_cooldown > 0.0:
		return
	var q := PhysicsRayQueryParameters3D.create(eye, target, 1, _own_colliders)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty() and hit.collider != _mouse:
		return                                   # something solid is in the way
	_seen_cooldown = 2.0
	spotted.emit(_mouse)
