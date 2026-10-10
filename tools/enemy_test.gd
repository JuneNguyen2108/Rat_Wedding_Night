# Headless tests for M3 enemies on the test yard (cats; ghosts, wisps and traps are added below as they are built).
# Run with tools/check.sh enemy
extends SceneTree

var yard: Node3D
var p                                   # Player (untyped: its script uses autoloads)
var night
var diff
var passed := 0
var failed := 0

func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("  ", "PASS" if ok else "FAIL", "  ", name, "  ", detail)

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func secs(t: float) -> void:
	await frames(int(t * Engine.physics_ticks_per_second))

func place_mouse(pos: Vector3, crouch := false) -> void:
	p.test_walk = Vector2.ZERO
	p.test_held = {"crouch": true} if crouch else {}
	p.global_position = pos
	p.velocity = Vector3.ZERO
	p.health = p.max_health
	p.stamina = p.max_stamina
	p.dead = false
	p.set_lantern(false)

## Put a cat somewhere, facing a point, in a state, calm.
func place_cat(cat, pos: Vector3, face: Vector3, state := "Guard") -> void:
	cat.process_mode = Node.PROCESS_MODE_INHERIT
	cat.global_position = pos
	cat.velocity = Vector3.ZERO
	var d: Vector3 = face - pos
	cat.rotation = Vector3(0, atan2(d.x, d.z), 0)
	cat.home = cat.global_transform
	cat.awareness = 0.0
	cat.force_state(state)

func reset_world() -> void:
	night.set_weather(night.Weather.CLEAR)
	night.set_moon(night.Moon.NORMAL)
	night.thunder_left = 0.0
	night.flash = false
	night.wetness = 0.0

func _initialize() -> void:
	seed(7)                                             # patrol pauses and search spots are random: keep runs repeatable
	night = root.get_node("Night")
	diff = root.get_node("Difficulty")
	diff.set_level(diff.MEDIUM)
	yard = load("res://scenes/lab/test_yard.tscn").instantiate()
	root.add_child(yard)
	p = yard.get_node("Player")
	await frames(20)
	var cat = yard.get_node("Cats/PatrolCat")
	var sleeper = yard.get_node("Cats/SleepCat")
	sleeper.process_mode = Node.PROCESS_MODE_DISABLED     # out of the way unless tested
	place_mouse(Vector3(3.3, 0.02, 3.8))                  # far corner, behind the crate side

	print("[1] patrol")
	var a: Vector3 = cat.global_position
	await secs(4.0)
	check("the cat patrols its route", cat.state_name == "Patrol" and cat.global_position.distance_to(a) > 0.5,
		"%s, moved %.2f m" % [cat.state_name, cat.global_position.distance_to(a)])

	print("[2] sight and attack")
	place_mouse(Vector3(0.0, 0.02, 1.0))
	place_cat(cat, Vector3(0.0, 0.0, -0.6), Vector3(0.0, 0.0, 1.0))
	await secs(1.5)
	check("seeing the mouse in the open starts a chase", cat.state_name in ["Chase", "Attack"], cat.state_name)
	var first := [0.0]
	p.damaged.connect(func(amount, _k): first[0] = amount if first[0] == 0.0 else first[0])
	await secs(3.0)
	check("it catches up and swipes: -34 per hit on Medium", first[0] == 34.0, "first hit %.0f, health now %.0f" % [first[0], p.health])

	print("[3] hiding")
	place_mouse(Vector3(-2.6, 0.02, 1.2), true)
	await secs(0.5)
	place_cat(cat, Vector3(-2.6, 0.0, -0.4), Vector3(-2.6, 0.0, 1.2))
	await secs(3.0)
	check("crouched in grass, the cat does not see the mouse 1.6 m away", cat.state_name == "Guard" and cat.awareness < 0.3,
		"%s, awareness %.2f" % [cat.state_name, cat.awareness])
	place_mouse(Vector3(0.8, 0.02, 2.8))
	place_cat(cat, Vector3(0.8, 0.0, 1.4), Vector3(0.8, 0.0, 2.8))
	await secs(3.0)
	check("behind the crate, the line of sight is blocked", cat.state_name == "Guard" and cat.awareness < 0.3,
		"%s, awareness %.2f" % [cat.state_name, cat.awareness])

	print("[4] hearing and weather")
	place_mouse(Vector3(3.3, 0.02, 3.8))
	for case in [["clear", 2.0, true], ["rain", 2.0, false], ["thunder", 6.0, false]]:
		reset_world()
		if case[0] == "rain":
			night.set_weather(night.Weather.RAIN)
		if case[0] == "thunder":
			night.thunder_left = 3.0
		place_cat(cat, Vector3(-1.5, 0.0, -1.5), Vector3(-1.5, 0.0, -3.0))     # facing away
		await frames(5)
		root.get_node("NoiseBus").emit(Vector3(-1.5, 0.0, 0.0), case[1])
		await frames(5)
		var heard: bool = cat.state_name == "Investigate"
		var label: String = {"clear": "a 2 m noise 1.5 m away is heard", "rain": "in rain the same noise is not heard",
			"thunder": "under thunder even a 6 m noise is not heard"}[case[0]]
		check(label, heard == case[2], cat.state_name)
	reset_world()
	place_cat(cat, Vector3(-1.5, 0.0, -1.5), Vector3(-1.5, 0.0, -3.0))
	root.get_node("NoiseBus").emit(Vector3(-1.5, 0.0, 0.0), 2.0)
	await secs(2.5)
	check("it walks to the noise", cat.global_position.z > -1.1, "z %.2f" % cat.global_position.z)

	print("[5] lightning and Blood Moon")
	reset_world()
	place_mouse(Vector3(2.0, 0.02, 0.5))
	place_cat(cat, Vector3(-2.5, 0.0, 3.0), Vector3(2.0, 0.0, 0.5))
	await secs(1.5)
	check("5 m away in moonlight: not seen", cat.awareness < 0.3, "awareness %.2f" % cat.awareness)
	night.set_weather(night.Weather.STORM)
	yard.get_node("SkyRig").strike()
	await secs(0.6)
	check("a lightning flash reveals the mouse", cat.awareness > 0.5 or cat.state_name in ["Chase", "Suspicious"],
		"awareness %.2f, %s" % [cat.awareness, cat.state_name])
	reset_world()
	night.set_moon(night.Moon.BLOOD)
	check("Blood Moon: cats 20% faster", absf(cat.speed_mult() - 1.2) < 0.01, "x%.2f" % cat.speed_mult())
	check("Blood Moon: cats see 30% farther", absf(cat.sight_distance() - 3.5 * 1.3) < 0.01, "%.2f m" % cat.sight_distance())
	reset_world()

	print("[6] the sleeping cat")
	sleeper.process_mode = Node.PROCESS_MODE_INHERIT
	cat.process_mode = Node.PROCESS_MODE_DISABLED
	place_mouse(Vector3(3.3, 0.02, 3.8))
	place_cat(sleeper, Vector3(-2.2, 0.25, -3.9), Vector3(-2.2, 0.25, -2.0), "Sleep")
	await frames(5)
	root.get_node("NoiseBus").emit(Vector3(-2.2, 0.25, -2.9), 0.8)
	await frames(5)
	check("a soft sound does not wake it", sleeper.state_name == "Sleep", sleeper.state_name)
	root.get_node("NoiseBus").emit(Vector3(-2.2, 0.25, -2.9), 4.0)
	await frames(5)
	check("a loud one does", sleeper.state_name == "Investigate", sleeper.state_name)
	sleeper.process_mode = Node.PROCESS_MODE_DISABLED
	cat.process_mode = Node.PROCESS_MODE_INHERIT

	print("[7] difficulty")
	check("the Hard-only guard cat is absent on Medium", not yard.has_node("Cats/GuardCat"))
	diff.set_level(diff.HELL)
	place_mouse(Vector3(0.0, 0.02, 1.0))
	place_cat(cat, Vector3(0.0, 0.0, 0.75), Vector3(0.0, 0.0, 1.0), "Chase")
	cat.awareness = 1.0
	await secs(1.5)
	check("Hell: one swipe kills", p.dead, "health %.0f" % p.health)
	p.respawn()
	diff.set_level(diff.EASY)
	check("Easy: cats 20% slower", absf(cat.speed_mult() - 0.8) < 0.01)
	diff.set_level(diff.MEDIUM)

	print("[8] mouse-sized gaps and safe places")
	var map: RID = yard.get_world_3d().navigation_map
	var path := NavigationServer3D.map_get_path(map, Vector3(3.2, 0.0, 1.2), Vector3(4.6, 0.0, 1.2), true)
	var through_gap := false
	for i in range(1, path.size()):
		var u: Vector3 = path[i - 1]
		var w: Vector3 = path[i]
		if (u.x - 3.9) * (w.x - 3.9) < 0.0 and absf((u.z + w.z) * 0.5 - 1.2) < 0.4:
			through_gap = true
	check("a cat's path to the other side of the fence goes around, not through the 8 cm drain", path.size() > 0 and not through_gap,
		"%d points" % path.size())
	place_mouse(Vector3(2.8, 0.02, 3.2))
	place_cat(cat, Vector3(2.8, 0.0, 1.6), Vector3(2.8, 0.0, 3.2), "Chase")
	cat.awareness = 1.0
	cat.target_pos = p.global_position
	await secs(1.0)
	check("a cat will not chase into the incense", cat.state_name == "Search" and p.health == p.max_health, cat.state_name)
	night.set_weather(night.Weather.RAIN)
	check("in rain the cat keeps to its 2 sheltered patrol points", cat._patrol_points().size() == 2, str(cat._patrol_points().size()))
	reset_world()

	await hazards(cat)
	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func hazards(cat) -> void:
	var bus = root.get_node("NoiseBus")
	var noises := []
	bus.made.connect(func(_pos, r, _src): noises.append(r))

	print("[9] village ghost")
	cat.process_mode = Node.PROCESS_MODE_DISABLED       # the last section's cat would hunt the mouse meanwhile
	var ghost = yard.get_node("Hazards/Ghost")
	var g0: Vector3 = ghost.global_position
	place_mouse(Vector3(3.3, 0.02, 3.8))
	await secs(4.5)                                      # it may stop to stare at the mouse first (1.5-3 s)
	check("the ghost walks its route", ghost.global_position.distance_to(g0) > 0.3, "moved %.2f m" % ghost.global_position.distance_to(g0))
	place_mouse(Vector3(0.0, 0.04, -0.4))
	place_cat(cat, Vector3(-1.0, 0.0, 2.2), Vector3(-1.0, 0.0, 4.0))       # facing away, 3 m off
	await frames(10)
	noises.clear()
	ghost._cooldown = 0.0
	ghost.global_position = Vector3(0.1, 0.0, -0.4)
	await frames(6)
	check("passing through a ghost chills you (stamina -40)", absf(p.stamina - 60.0) < 3.0, "stamina %.0f" % p.stamina)
	check("and it wails (6 m)", noises.has(6.0), str(noises))
	await frames(5)
	check("the wail brings the cat", cat.state_name == "Investigate", cat.state_name)
	diff.set_level(diff.HELL)
	place_cat(cat, Vector3(-3.0, 0.0, 3.8), Vector3(-3.0, 0.0, 4.5))
	cat.process_mode = Node.PROCESS_MODE_DISABLED     # a Hell cat drawn by the wail would kill the mouse (respawn later)
	ghost._cooldown = 0.0
	ghost._follow = 0.0
	ghost.global_position = Vector3(-2.0, 0.0, -0.4)
	place_mouse(Vector3(0.0, 0.04, -0.4))
	await secs(1.0)
	check("Hell: the ghost follows you", ghost.global_position.distance_to(p.global_position) < 1.8,
		"%.2f m away" % ghost.global_position.distance_to(p.global_position))
	diff.set_level(diff.MEDIUM)
	ghost.global_position = Vector3(-3.0, 0.0, -0.4)
	ghost._follow = 0.0
	ghost.process_mode = Node.PROCESS_MODE_DISABLED

	print("[10] ma trơi")
	var wisp = yard.get_node("Hazards/Wisp")
	wisp.process_mode = Node.PROCESS_MODE_DISABLED
	wisp.global_position = Vector3(-1.0, wisp.global_position.y, 3.4)   # its home: open ground (it wanders)
	place_mouse(Vector3(-1.0, 0.02, 3.4))
	await secs(1.2)
	check("standing in a wisp's glow makes you very visible", p.visibility > 1.2, "visibility %.2f" % p.visibility)

	print("[11] traps")
	var trap = yard.get_node("Hazards/Mousetrap")
	noises.clear()
	place_mouse(Vector3(1.8, 0.03, 3.03))
	await frames(10)
	check("stepping on the bait snaps the trap (-40)", not trap.armed and absf(p.health - 60.0) < 1.0, "health %.0f" % p.health)
	check("with a loud 5 m snap", noises.has(5.0))
	var trap2: Node3D = load("res://scripts/hazards/mousetrap.gd").new()
	trap2.position = Vector3(2.4, 0.0, 3.0)
	yard.get_node("Hazards").add_child(trap2)
	place_mouse(Vector3(2.4, 0.02, 3.3))                 # facing -z, the trap 0.3 m ahead
	var pebble = yard.get_node("Hazards/Pebble")
	pebble.global_position = Vector3(2.4, 0.08, 3.03)
	pebble.sleeping = false
	await secs(0.5)
	check("a dropped pebble snaps it harmlessly", not trap2.armed and p.health == p.max_health)
	var cage = yard.get_node("Hazards/Cage")
	place_mouse(Vector3(-1.6, 0.02, 3.85))
	p.test_walk = Vector2(0, 1)
	await secs(1.2)
	p.test_walk = Vector2.ZERO
	await secs(0.7)
	check("walking in for the bait drops the cage door", not cage.open, "mouse z %.2f" % p.global_position.z)
	p.global_position = Vector3(-1.6, 0.03, 3.47)        # at the back wall, inside
	p.test_walk = Vector2(0, 1)
	p.test_held = {"jump": true}
	var top := 0.0
	for i in 480:
		await physics_frame
		top = maxf(top, p.global_position.y)
		if p.global_position.z < 3.38:
			break
	p.test_held = {}
	await secs(1.0)
	p.test_walk = Vector2.ZERO
	check("climbing the back wall gets you out through the window", p.global_position.z < 3.42, "z %.2f, climbed to %.2f" % [p.global_position.z, top])
	place_mouse(Vector3(0.0, 0.02, 3.85))
	await secs(1.0)
	check("standing in fire ants hurts (~8/s)", p.health < 95.0 and p.health > 85.0, "health %.1f" % p.health)
	place_mouse(Vector3(0.0, 0.02, 2.9))
	var pot = yard.get_node("Hazards/HeavyPot")
	pot.global_position = Vector3(0.0, 0.5, 2.9)
	pot.linear_velocity = Vector3.ZERO
	pot.sleeping = false
	await secs(0.8)
	check("a 0.9 kg pot falling on you hurts", p.health < 85.0, "health %.0f" % p.health)

	print("[12] Blood Moon gaze")
	ghost.process_mode = Node.PROCESS_MODE_DISABLED
	night.set_moon(night.Moon.BLOOD)
	night.gaze_enabled = true
	place_mouse(Vector3(0.0, 0.04, -0.8))
	place_cat(cat, Vector3(-1.5, 0.0, 3.0), Vector3(-1.5, 0.0, 4.5))
	await secs(0.3)
	var marked := [false]
	p.marked.connect(func(): marked[0] = true)
	night.gaze.emit()
	await frames(3)
	check("in the open under the gaze: marked, the cat comes", marked[0] and cat.state_name == "Investigate", cat.state_name)
	place_mouse(Vector3(-2.6, 0.02, 1.2), true)
	place_cat(cat, Vector3(-1.5, 0.0, 3.0), Vector3(-1.5, 0.0, 4.5))
	await secs(0.5)
	marked[0] = false
	night.gaze.emit()
	await frames(3)
	check("hidden in the grass: not marked", not marked[0] and cat.state_name == "Guard", cat.state_name)
	p.health = 50.0
	await secs(8.0)
	check("no healing under a Blood Moon", p.health == 50.0, "health %.1f" % p.health)
	night.gaze_enabled = false
	reset_world()

	print("[13] throwing")
	place_mouse(Vector3(1.0, 0.02, 3.6))
	pebble.global_position = Vector3(1.0, 0.01, 3.47)
	pebble.sleeping = false
	await secs(0.3)
	p.look(0.0, 0.3)
	await frames(2)
	p.test_pressed = {"interact": true}
	await frames(3)
	var had: bool = p.carrying == pebble
	p.look(0.0, -0.3)
	p.test_pressed = {"throw": true}
	await frames(3)
	var from: Vector3 = pebble.global_position
	await secs(0.6)
	check("Q throws what you carry", had and p.carrying == null and pebble.global_position.distance_to(from) > 0.3,
		"flew %.2f m" % pebble.global_position.distance_to(from))
