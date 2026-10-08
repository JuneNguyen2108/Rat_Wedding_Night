class_name PropBody
extends RigidBody3D
## A touchable object. Its collision hulls are built from the meshes of its model (a child scene), so any glTF prop
## becomes a real physical body: it can be pushed, knocked over, roll, fall, and make noise when it hits something.
##
## Impacts go through the NoiseBus autoload (rain and thunder change how far they carry); cats listen to it.

@export var prop_mass := 0.1               ## kilograms (real-world mass)
@export_enum("clack", "soft", "wood") var kind := "clack"   ## impact sound character
@export var friction := 0.7
@export var bounce := 0.15
@export var start_asleep := true           ## rest in place until something touches it
@export var carryable := false             ## the player can carry it in the mouth (E), up to 50 g
@export var draggable := false             ## the player can drag it (hold E): heavy items like the chicken

signal made_noise(position: Vector3, loudness: float)

const SOUNDS := {"clack": "hit_plate", "soft": "hit_soft", "wood": "hit_wood"}
const MIN_IMPACT := 0.45                   ## m/s change in speed that counts as a hit

var _last_velocity := Vector3.ZERO
var _cooldown := 0.0
var _sound: AudioStreamPlayer3D

func _ready() -> void:
	mass = prop_mass
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 4
	linear_damp = 0.05
	angular_damp = 0.5
	var pm := PhysicsMaterial.new()
	pm.friction = friction
	pm.bounce = bounce
	physics_material_override = pm
	_build_hulls()
	_sound = AudioStreamPlayer3D.new()
	_sound.bus = "Sfx"
	var ss: Array = Sound.streams(SOUNDS.get(kind, "hit_wood")) if prop_mass < 0.5 or kind == "soft" else Sound.streams("hit_wood_heavy")
	_sound.stream = ss[0] if not ss.is_empty() else preload("res://assets/audio/thud.ogg")
	_sound.unit_size = 2.5
	_sound.max_distance = 18.0
	add_child(_sound)
	if start_asleep:
		sleeping = true

func _build_hulls() -> void:
	var inv := global_transform.affine_inverse()
	for node in find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		var shape := mi.mesh.create_convex_shape(true, false)
		if shape == null:
			continue
		var cs := CollisionShape3D.new()
		cs.shape = shape
		cs.transform = inv * mi.global_transform
		add_child(cs)

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var v := state.linear_velocity
	var dv := (v - _last_velocity).length()
	var before := _last_velocity
	_last_velocity = v
	if _cooldown > 0.0:
		_cooldown -= state.step
		return
	_check_crush(state, before.length())
	if dv > MIN_IMPACT and state.get_contact_count() > 0:
		_cooldown = 0.12
		# loudness = how far (metres) the sound carries; heavier and faster = louder
		var loudness := dv * sqrt(mass) * 3.0
		if _soft_landing(state):
			loudness *= SOFT_DAMP
		_on_impact(state.transform.origin, loudness, dv)

## Landing on a cushion, blankets, straw or a mat is muffled (requirements §9.1: push the chicken onto the cushion).
const SOFT_DAMP := 0.2
const SOFT_SURFACES := ["cloth", "straw", "mat", "grass"]
func _soft_landing(state: PhysicsDirectBodyState3D) -> bool:
	for i in state.get_contact_count():
		var other := state.get_contact_collider_object(i)
		if other is PropBody and other.kind == "soft":
			return true
		if other is Node and not (other is PropBody) and Surfaces.of(other) in SOFT_SURFACES:
			return true
	return false

## Something heavy landing on the mouse hurts it (requirements OBS-4): damage = mass x speed x 12.
var _crush_cd := 0.0
func _check_crush(state: PhysicsDirectBodyState3D, speed_before: float) -> void:
	_crush_cd = maxf(0.0, _crush_cd - state.step)
	if mass < 0.15 or _crush_cd > 0.0:
		return
	for i in state.get_contact_count():
		var other := state.get_contact_collider_object(i)
		if other is Player and speed_before > 1.0:          # speed just before the hit (the solver has already stopped it)
			_crush_cd = 0.5
			other.damage(mass * speed_before * 12.0, "crush")
			return

func _on_impact(at: Vector3, loudness: float, speed: float) -> void:
	made_noise.emit(at, loudness)
	NoiseBus.emit(at, loudness, self)
	_sound.pitch_scale = clampf(0.35 / maxf(mass, 0.05) + 0.7, 0.8, 1.6) * randf_range(0.94, 1.06)   # small things ring higher
	_sound.volume_db = clampf(-22.0 + loudness * 3.0, -22.0, 2.0)
	_sound.play()
