class_name House extends Place
## The house of the Tạ family, its yard and the kitchen. Built once, used in Chapters 1, 2, 3, 5 and 6.
## Front wall at z 0, the rooms behind it (z -5.5), the yard before it (z 9). Everything dangerous stays outside: band_at() walks it round the walls.
const FLOOR := 0.15
const VIEWS := {"door": [0, 1.75, -0.6, 0, -6], "altar": [0, 1.75, -3.7, 0, -8], "back": [0, 1.75, -4.2, 180, -6], "table": [0.3, 1.75, -1.2, -38, -34], "tray": [0.62, 1.6, -1.66, -45, -52], "right": [0.6, 1.75, -3.3, -80, -6], "boys": [2.4, 1.75, -2.9, -60, -14], "ti": [2.9, 1.75, -3.2, 10, -28],
	"parents": [-2.0, 1.75, -4.0, 80, -14], "parents2": [-3.0, 1.75, -4.6, 200, -8], "tham": [-2.0, 1.75, -1.5, 80, -16], "tham2": [-2.9, 1.75, -0.6, 10, -12], "roof": [0, 1.2, -4.0, 180, 50], "dust": [0.12, 1.62, -4.35, -8, -22], "side": [3.6, 1.75, -3.7, -90, -8], "passage": [5.6, 1.65, -3.7, -90, -4],
	"kitchen": [7.5, 1.66, -3.6, -100, -10], "hearth": [9.7, 1.66, -3.3, -30, -28], "kback": [10.6, 1.66, -3.3, 100, -10], "yard": [0, 1.6, 7.9, 0, 2], "yard2": [-4.6, 1.6, 7.4, -50, 0], "yard3": [8.6, 1.6, 7.6, 40, 0], "gate": [0, 1.75, 0.3, 180, -4], "gate2": [0, 1.6, 6.9, 180, -10], "line": [0.3, 1.6, 2.0, 120, -6], "step": [0.3, 1.75, -0.2, 190, -42], "lie": [-0.72, 0.55, -4.0, 180, 4], "peek": [2.9, 1.5, 0.05, 180, -8]}
var leaf := {}                       ## name -> {nodes, shut angles, open angles, body, open}
var flames := {}                     ## lamp name -> OmniLight3D
var barred := {}                     ## front, side, win0, win1, gate -> bool
var moon := 1.0: set = _set_moon     ## the gap in the clouds
var held: OmniLight3D                ## the lamp or the match in his hand
var glow := 0.0                      ## how strongly the red leaks in now
var muffled := true                  ## the doors are shut: the band is heard through wood and earth
var red := OmniLight3D.new()
var leak := Color(1.0, 0.16, 0.05)   ## the colour that comes in at the cracks
var band: Array[AudioStreamPlayer3D] = []
var band_loud := -80.0
var band_place := Vector3(0, 1.2, 14)
var band_pitch := 1.0
var _slit := {}
var _t := 0.0
var breath: CPUParticles3D

func _ready() -> void:
	name = "house"
	load_model("res://art/ta_house.glb")
	step_kind = "dirt"
	room_echo = 0.05
	start = Transform3D(Basis(), Vector3(0, 0.05, 7.8))
	air(Color(0.022, 0.030, 0.050), Color(0.30, 0.38, 0.52), 0.16, Color(0.012, 0.016, 0.026), 3.0, 24.0)
	sunlight(Vector3(-46, 160, 0), Color(0.50, 0.62, 0.86), 0.30, 26)              # the moon, 48 degrees high in the south
	for n in ["front_a", "front_b", "side_leaf", "kitchen_leaf", "gate_a", "gate_b"]: find(n).set_meta("yaw", find(n).rotation.y)
	_leaf("front", [["front_a", -1.75], ["front_b", 1.75]], box(0, FLOOR, -0.06, 1.2, 1.95, 0.08))
	_leaf("side", [["side_leaf", -1.65]], box(4.69, FLOOR, -3.72, 0.08, 1.9, 0.86))
	_leaf("kitchen", [["kitchen_leaf", 0.0]], AABB())
	_leaf("gate", [["gate_a", -1.5], ["gate_b", 1.5]], box(0, 0, 9.0, 1.34, 2.0, 0.10))
	for q in ["front", "side", "gate"]: bar(q, q == "gate", false)
	for q in ["win0", "win1"]: bar(q, false, false)
	for n in ["lamp_table", "lamp_altar"]:
		var o := lamp(at(n + "_flame") + Vector3(0, 0.03, 0), Color(1.0, 0.66, 0.32), 0.0, 5.2, true)
		flames[n] = o
		find(n + "_flame").visible = false
	for n in ["parasol", "track", "grain", "stove_fire", "straw_wisp", "heap", "mum_slippers", "blanket_down", "mat_down", "pillow", "claws", "scratches", "scratches_door", "slit_door", "slit_win0", "slit_win1", "slit_side", "slit_eaves"]: vis(n, false)
	for n in ["slit_door", "slit_win0", "slit_win1", "slit_side", "slit_eaves"]:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color = Color.BLACK
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		find(n).set_surface_override_material(0, m)
		_slit[n] = m
	for n in ["lamp_table", "lamp_altar", "lamp_table_flame", "lamp_altar_flame", "food_cover", "cook_pot", "stove_fire", "straw_wisp"]: find(n).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # a lamp does not stand in its own light
	red.light_color = Color(1.0, 0.13, 0.05)
	red.omni_range = 9.0
	red.light_energy = 0.0
	red.shadow_enabled = true
	add_child(red)
	flames["stove"] = lamp(at("stove_fire") + Vector3(0, 0.15, 0.15), Color(1.0, 0.46, 0.16), 0.0, 4.2, true)
	breath = particles(Color(0.8, 0.86, 0.95, 0.045), 7, 1.3, Vector3.ZERO, Vector3(0.03, 0.02, 0.02), 0.08, true)
	breath.emitting = false
	var dust := particles(Color(0.7, 0.66, 0.55, 0.25), 40, 9.0, Vector3(0, 1.6, -2.7), Vector3(4.4, 1.0, 2.5), 0.009)
	dust.gravity = Vector3(0, -0.002, 0)
	wall(box(0, 0, 9.35, 1.8, 3, 0.2))
	Mood.night = 1.0
	moon = 1.0                         # a default value never runs its own setter

## Pictures (tools/shots.sh): 0 lamps and fire lit, 0.5 moon only, 1 the band outside the door.
func shot(n: float) -> void:
	Mood.night = 1.0
	for l in ["lamp_table", "lamp_altar", "stove"]: light(l, n < 0.4)
	band_place = Vector3(0.6, 1.2, 2.6)
	glow = 1.0 if n > 0.8 else 0.0
func vis(n: String, on: bool) -> void:
	var m := find(n)
	if m: m.visible = on
func _set_moon(v: float) -> void:
	moon = v
	sun.light_energy = lerpf(0.3, 3.0, v)
	env.ambient_light_energy = lerpf(1.1, 2.7, v)

# ---------- doors and bars ----------
func _leaf(n: String, parts: Array, box_: AABB) -> void:
	leaf[n] = {"parts": parts, "open": false, "body": wall(box_) if box_.size != Vector3.ZERO else null}
func door(n: String, open_: bool, seconds := 0.9, sound := "door_creak") -> void:
	var l: Dictionary = leaf[n]
	if l.open == open_: return
	l.open = open_
	set_meta("ways", get_meta("ways", 0) + 1)
	if l.body: l.body.process_mode = Node.PROCESS_MODE_INHERIT
	if l.body and open_: l.body.collision_layer = 0
	if sound != "" and seconds > 0.0: Snd.sfx(sound, at(l.parts[0][0]))
	if seconds <= 0.0:
		for q in l.parts: find(q[0]).rotation.y = find(q[0]).get_meta("yaw") + (q[1] if open_ else 0.0)
	else:
		var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
		for q in l.parts: t.tween_property(find(q[0]), "rotation:y", find(q[0]).get_meta("yaw") + (q[1] if open_ else 0.0), seconds)
		await t.finished
	if l.body and not open_: l.body.collision_layer = 1
func bar(n: String, on: bool, sound := true) -> void:
	barred[n] = on
	vis("bar_" + n, on)
	if sound: Snd.sfx("bar_in" if on and Snd.has("bar_in") else ("bar_out" if Snd.has("bar_out") else "block"), at("bar_" + n))

# ---------- light ----------
func light(n: String, on: bool, energy := 1.15) -> void:
	vis(n + "_flame" if n != "stove" else "stove_fire", on)
	create_tween().tween_property(flames[n], "light_energy", energy if on else 0.0, 0.5 if on else 0.15)
	flames[n].set_meta("on", on)
	flames[n].set_meta("e", energy)
func lit(n: String) -> bool: return flames[n].get_meta("on", false)
## A light for his own hand: a match (as wide as a hand) or the lamp (two metres). The story hangs it on what he carries.
func hand_light(kind: String) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.68, 0.34) if kind == "lamp" else Color(1.0, 0.60, 0.26)
	o.light_energy = 1.25 if kind == "lamp" else 0.9
	o.omni_range = 5.2 if kind == "lamp" else 2.4
	o.shadow_enabled = false
	o.position = Vector3(0, 0.12, 0)
	o.set_meta("e", o.light_energy)
	return o

# ---------- what goes round the house ----------
const ROUND := [Vector3(0, 0.6, 8.4), Vector3(0, 0.6, 2.2), Vector3(4.2, 0.6, 2.2), Vector3(5.9, 0.6, 0.6), Vector3(5.9, 0.6, -4.3), Vector3(4.6, 0.6, -6.4), Vector3(0, 0.6, -6.5), Vector3(-4.6, 0.6, -6.3), Vector3(-5.35, 0.6, -2.6), Vector3(-5.2, 0.6, 1.4), Vector3(-1.6, 0.6, 2.4), Vector3(0, 0.6, 8.4)]
static func on_round(u: float) -> Vector3:                       ## 0 gate, 0.2 the yard, 0.4 kitchen side, 0.6 behind, 0.8 altar side, 1 gate
	var L := 0.0
	for i in ROUND.size() - 1: L += ROUND[i].distance_to(ROUND[i + 1])
	var d := clampf(u, 0.0, 1.0) * L
	for i in ROUND.size() - 1:
		var s: float = ROUND[i].distance_to(ROUND[i + 1])
		if d <= s: return ROUND[i].lerp(ROUND[i + 1], d / s)
		d -= s
	return ROUND[-1]
const LAYERS := ["wedding_drum", "wedding_horn", "wedding_gong", "many_feet"]
func strike_up() -> void:
	if not band.is_empty(): return
	for n in LAYERS:
		if not Snd.has(n): continue
		var a := Snd.src(n, self, band_place, -80, 2.6)
		a.max_distance = 70
		a.set_meta("layer", n)
		band.append(a)
func hush_band() -> void:
	for a in band:
		a.stop()
		a.queue_free()
	band.clear()
	glow = 0.0
	band_loud = -80.0

func _process(dt: float) -> void:
	_t += dt
	for n in flames:
		var o: OmniLight3D = flames[n]
		if o.get_meta("on", false) and o.light_energy > 0.4: o.light_energy = o.get_meta("e") * (0.92 + 0.10 * sin(_t * 9.0 + o.position.x) * sin(_t * 5.3) + 0.04 * sin(_t * 23.0))
	if held and is_instance_valid(held): held.light_energy = held.get_meta("e") * (0.93 + 0.09 * sin(_t * 11.0) * sin(_t * 4.7))
	red.position = band_place + Vector3(0, 0.3, 0)
	var beat := 0.78 + 0.22 * maxf(0.0, sin(_t * 10.4))
	red.light_energy = glow * 2.6 * beat
	for n in _slit:
		var c: Vector3 = {"slit_door": Vector3(0, 1, 0), "slit_win0": Vector3(-3.4, 1, 0), "slit_win1": Vector3(2.9, 1, 0), "slit_side": Vector3(4.7, 1, -3.7), "slit_eaves": Vector3(0, 1, -2.7)}[n]
		var near := clampf(1.0 - (Vector2(c.x - band_place.x, c.z - band_place.z).length() - 1.5) / (4.0 if n != "slit_eaves" else 6.5), 0.0, 1.0)
		var v := glow * near * beat * (0.5 if n == "slit_eaves" else 1.0)
		if n == "slit_door" and leaf.front.open: v = 0.0
		vis(n, v > 0.01)
		_slit[n].albedo_color = Color(leak * v, 1.0)
	for a in band:
		if not is_instance_valid(a): continue
		a.global_position = band_place + Vector3(0, 0.7, 0)
		a.volume_db = Snd._list[a.get_meta("layer")].db + band_loud + 5.0
		a.pitch_scale = band_pitch
		a.attenuation_filter_cutoff_hz = 1700.0 if muffled else 8000.0
		a.attenuation_filter_db = -26.0 if muffled else -12.0
	if breath.emitting: breath.global_position = (who as Player).cam.global_position - (who as Player).cam.global_basis.z * 0.60 + Vector3.DOWN * 0.24
