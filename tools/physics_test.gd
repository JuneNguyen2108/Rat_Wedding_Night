# Headless physics regression test for Chapter 2.  Run with tools/check.sh
extends SceneTree

var level: Node
var passed := 0
var failed := 0
var listener: Node             # a fake "cat": collects every noise the props make
var heard: Array:
	get: return listener.get("heard")

func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
		print("  PASS  ", name, "  ", detail)
	else:
		failed += 1
		print("  FAIL  ", name, "  ", detail)

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func secs(t: float) -> void:
	await frames(int(t * Engine.physics_ticks_per_second))

func prop(name: String) -> RigidBody3D:
	return level.get_node("Props/" + name) as RigidBody3D

func spawn_player(at: Vector3) -> CharacterBody3D:
	var p: CharacterBody3D = load("res://scenes/mouse_player.tscn").instantiate()
	level.add_child(p)
	p.global_position = at
	return p

func _initialize() -> void:
	print("physics ticks/s = ", Engine.physics_ticks_per_second)
	level = load("res://scenes/chapter2_level.tscn").instantiate()
	root.add_child(level)
	var gs := GDScript.new()
	gs.source_code = "extends Node
var heard: Array = []
func hear_noise(at: Vector3, loudness: float) -> void:
	heard.append([at, loudness])
"
	gs.reload()
	listener = Node.new()
	listener.set_script(gs)
	listener.add_to_group("noise_listeners")
	root.add_child(listener)
	await frames(5)

	# 1. everything placed on shelves and the ground stays put
	print("[1] resting props stay put")
	var props: Array = level.get_node("Props").get_children()
	var start := {}
	for p in props:
		start[p.name] = p.global_position
	await secs(3.0)
	var worst := 0.0
	var worst_name := ""
	var fallen := 0
	for p in props:
		var d: float = (p.global_position - start[p.name]).length()
		if d > worst:
			worst = d
			worst_name = p.name
		if p.global_position.y < -0.2:
			fallen += 1
	check("%d props at rest (eggs may settle a little in their nest)" % props.size(), worst < 0.02, "max drift %.1f mm (%s)" % [worst * 1000.0, worst_name])
	check("nothing fell through the world", fallen == 0, "%d below y=-0.2" % fallen)

	# 2. a dropped pebble lands on the house floor and goes to sleep
	print("[2] drop test")
	var pebble := RigidBody3D.new()
	pebble.set_script(load("res://scripts/prop_body.gd"))
	pebble.set("prop_mass", 0.09)
	pebble.set("start_asleep", false)
	pebble.add_child(load("res://assets/models/pebble_a.glb").instantiate())
	pebble.position = Vector3(1.5, 0.6, -3.0)
	level.add_child(pebble)
	await secs(2.5)
	check("pebble rests on the tiled floor", absf(pebble.global_position.y - 0.25) < 0.012, "y = %.3f (floor top 0.250)" % pebble.global_position.y)
	check("pebble fell asleep", pebble.sleeping)
	check("impact made noise", heard.size() > 0, "%d noise events" % heard.size())

	# 3. knock the chicken off the altar: it falls, lands, and a cat would hear it
	print("[3] chicken knocked off the altar")
	listener.get("heard").clear()
	var chicken := prop("ChickenBoiled")
	chicken.apply_impulse(Vector3(0.0, 0.8, 3.0))
	await secs(3.5)
	check("chicken was knocked off the altar (top is 1.35)", chicken.global_position.y < 1.0, "y = %.3f" % chicken.global_position.y)
	var loud := 0.0
	for h in heard:
		loud = maxf(loud, h[1])
	check("the fall was loud enough to wake a sleeping cat", loud > 1.5, "loudest %.1f m" % loud)

	# 4. light objects move when the mouse pushes them; heavy ones barely
	print("[4] mouse pushing")
	var bowl := prop("ClayBowl1")          # 0.22 kg at (2.2, 0, 5.9)
	var bucket := prop("Bucket")           # 0.6 kg
	var sand := prop("Sandal1")            # 0.12 kg
	var pebble_b := prop("PebbleB1")       # 0.04 kg at (1.2, 0, 4.6)
	var player := spawn_player(Vector3(1.2, 0.002, 5.0))
	player.test_dir = Vector3(0, 0, -1)
	var b0 := pebble_b.global_position
	await secs(1.6)
	var moved_light := (pebble_b.global_position - b0).length()
	check("a 40 g pebble is shoved by the mouse", moved_light > 0.04, "moved %.0f mm" % (moved_light * 1000.0))
	player.global_position = Vector3(3.7, 0.002, 4.7)
	player.velocity = Vector3.ZERO
	var k0 := bucket.global_position
	await secs(1.2)
	var moved_heavy := (bucket.global_position - k0).length()
	check("a 600 g bucket barely moves", moved_heavy < moved_light * 0.5, "moved %.0f mm" % (moved_heavy * 1000.0))

	# 5. walls and gaps
	print("[5] walls and gaps")
	player.global_position = Vector3(2.0, 0.002, 6.8)
	player.velocity = Vector3.ZERO
	player.test_dir = Vector3(0, 0, 1)
	await secs(3.0)
	check("the fence stops the mouse", player.global_position.z < 7.31, "z = %.3f (wall face 7.30)" % player.global_position.z)

	player.global_position = Vector3(-3.8, 0.002, 8.0)
	player.velocity = Vector3.ZERO
	player.test_dir = Vector3(0, 0, -1)
	await secs(3.0)
	check("the mouse crawls out of the drain tunnel into the yard", player.global_position.z < 6.8, "z = %.2f" % player.global_position.z)

	player.global_position = Vector3(-3.3, 0.002, 1.8)
	player.velocity = Vector3.ZERO
	player.test_dir = Vector3(0, 0, -1)
	await secs(6.0)
	check("the mouse climbs the roof-tile ramp onto the veranda", absf(player.global_position.y - 0.25) < 0.02 and player.global_position.z < 0.0,
		"y = %.3f z = %.2f" % [player.global_position.y, player.global_position.z])

	player.test_crouch = false
	player.global_position = Vector3(0.0, 0.252, -0.45)
	player.velocity = Vector3.ZERO
	player.test_dir = Vector3(0, 0, -1)
	await secs(3.0)
	check("standing, the mouse cannot pass the 4.5 cm door gap", player.global_position.z > -0.78, "z = %.3f (door at -0.80)" % player.global_position.z)

	player.test_crouch = true
	player.global_position = Vector3(0.0, 0.252, -0.45)
	player.velocity = Vector3.ZERO
	await secs(3.5)
	check("crouching, the mouse crawls under the door", player.global_position.z < -1.0, "z = %.3f" % player.global_position.z)
	player.test_dir = Vector3.ZERO

	# 6. the leaning broom is a real ramp from the tea table to the altar
	print("[6] broom ramp")
	var altar_top := 1.35
	chicken.queue_free()                       # test 3 left the chicken lying on the tea table, in the mouse's way
	await frames(3)
	player.test_crouch = false
	player.test_jump = true
	player.global_position = Vector3(0.4, 0.705, -4.8)
	player.velocity = Vector3.ZERO
	player.test_dir = Vector3(0, 0, -1)
	var best := 0.0
	for i in int(7.0 * Engine.physics_ticks_per_second):
		await physics_frame
		best = maxf(best, player.global_position.y)
	check("hopping from the tea table onto the broom and up to the altar", best > altar_top - 0.03,
		"highest y = %.3f (altar top %.2f)" % [best, altar_top])
	player.test_jump = false
	player.global_position = Vector3(0.4, 0.96, -5.62)       # standing on the pole itself
	player.velocity = Vector3.ZERO
	player.test_dir = Vector3(0, 0, -1)
	var held := false
	var reached_altar := false
	for i in int(7.0 * Engine.physics_ticks_per_second):
		await physics_frame
		var pp := player.global_position
		if i == 60:
			held = pp.y > 0.9                          # still on the pole half a second later
		if pp.y > altar_top - 0.04 and pp.z < -6.2:    # stepped onto the altar top: stop walking
			reached_altar = true
			break
	check("the mouse stands on the pole (does not fall through)", held, "")
	check("and walks along it onto the altar", reached_altar, "y = %.3f z = %.2f" % [player.global_position.y, player.global_position.z])
	player.test_dir = Vector3.ZERO

	# 7. guard cats see the mouse in the open, are blocked by cover, and turn towards noises
	print("[7] guard cats")
	var cat := level.get_node("Cats/GuardBlack") as CatGuard
	cat.scan_degrees = 0.0                       # head stays straight ahead for the test
	var seen := [0]
	cat.spotted.connect(func(_m): seen[0] += 1)
	var ahead: Vector3 = cat.global_position + cat.global_transform.basis.z * 1.0
	player.velocity = Vector3.ZERO
	player.global_position = Vector3(ahead.x, 0.003, ahead.z)
	await secs(1.0)
	check("the cat sees the mouse standing in front of it", seen[0] >= 1, "spotted %d time(s)" % seen[0])
	var wall := StaticBody3D.new()
	var ws := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 0.6, 0.05)
	ws.shape = box
	wall.add_child(ws)
	level.add_child(wall)
	var between: Vector3 = (cat.global_position + ahead) / 2.0
	wall.global_position = Vector3(between.x, 0.3, between.z)
	wall.look_at(wall.global_position + cat.global_transform.basis.z)
	await secs(2.5)                              # wait out the cooldown
	var before: int = seen[0]
	await secs(2.0)
	check("a solid object between them hides the mouse", seen[0] == before, "no new sightings (%d)" % seen[0])
	wall.queue_free()
	var behind: Vector3 = cat.global_position - cat.global_transform.basis.z * 1.0
	player.global_position = Vector3(behind.x, 0.003, behind.z)
	await secs(2.5)
	before = seen[0]
	await secs(2.0)
	check("the cat does not see the mouse behind its back", seen[0] == before, "no new sightings (%d)" % seen[0])
	var head := cat.get_node("Head") as Node3D
	cat.hear_noise(cat.global_position + cat.global_transform.basis.x * 1.5, 2.0)   # a noise 1.5 m to its left (+X in local space)
	await secs(1.0)
	check("a noise to its side turns the head towards it", head.rotation.y > 0.5, "head yaw %.2f rad" % head.rotation.y)
	player.global_position = Vector3(-3.8, 0.002, 8.0)
	player.velocity = Vector3.ZERO

	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
