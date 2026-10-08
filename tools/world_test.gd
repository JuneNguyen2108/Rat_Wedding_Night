# Headless tests for the connected village (M4): streaming, area state, locks, joins.  tools/check.sh world
extends SceneTree

var village: Node3D
var p
var save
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

func goto(pos: Vector3, settle := 1.5) -> void:
	p.test_walk = Vector2.ZERO
	p.test_held = {}
	p.velocity = Vector3.ZERO
	p.global_position = pos
	await secs(settle)

func loaded() -> Array:
	var ids: Array = village.loaded.keys()
	ids.sort()
	return ids

func _initialize() -> void:
	save = root.get_node("SaveGame")
	save.data = save.new_data(1)
	village = load("res://scenes/world/village.tscn").instantiate()
	root.add_child(village)
	p = village.get_node("Player")
	await secs(1.0)

	print("[1] streaming")
	check("start: the hamlet and its neighbour are loaded", loaded() == ["hamlet", "well_square"], str(loaded()))
	check("the hamlet is discovered", "hamlet" in save.data.discovered)
	await goto(Vector3(1.0, 0.05, -50.0), 2.0)
	check("in the bamboo lane: lane + square + market loaded, hamlet unloaded",
		loaded() == ["bamboo_lane", "market", "well_square"], str(loaded()))
	check("the locked rice field (chapter 3) is not loaded", not "rice_field" in loaded())
	await goto(Vector3(6.0, 0.05, -104.0), 2.0)
	check("at the đình: đình + market", loaded() == ["dinh", "market"], str(loaded()))
	check("discovered so far: hamlet, lane, đình", save.data.discovered.size() >= 3, str(save.data.discovered))

	print("[2] area state")
	await goto(Vector3(0.0, 0.05, -16.0), 2.0)
	var cup = village.loaded["well_square"].get_node("Props/cup")
	cup.global_position = Vector3(3.0, 0.3, -12.0)
	cup.sleeping = false
	await secs(1.0)
	var moved: Vector3 = cup.global_position
	await goto(Vector3(6.0, 0.05, -104.0), 2.0)
	check("leaving unloads the square", not "well_square" in loaded())
	await goto(Vector3(0.0, 0.05, -16.0), 2.0)
	var cup2 = village.loaded["well_square"].get_node("Props/cup")
	check("coming back: the cup is where you left it", cup2.global_position.distance_to(moved) < 0.05,
		"%s vs %s" % [str(cup2.global_position), str(moved)])
	await goto(Vector3(-3.0, 0.05, 4.5), 0.5)
	p.health = 50.0
	p.test_walk = Vector2(0, 1)
	p.rotation.y = 0.0
	p.yaw = 0.0
	await secs(1.0)
	p.test_walk = Vector2.ZERO
	var ate: bool = p.health > 70.0
	await goto(Vector3(6.0, 0.05, -104.0), 2.0)
	await goto(Vector3(-3.0, 0.05, 6.0), 2.0)
	check("rice crumbs eaten stay eaten", ate and village.loaded["hamlet"].get_node_or_null("Zones/crumbs_hamlet") == null,
		"ate %s" % ate)

	print("[3] joins and locks")
	check("chapter 1: the gate to the Lý alley is shut", village.loaded["well_square"].get_node_or_null("Static/gate_ly_wood") != null)
	var map: RID = village.get_world_3d().navigation_map
	await secs(1.0)
	var path := NavigationServer3D.map_get_path(map, Vector3(0.0, 0.0, -4.0), Vector3(0.0, 0.0, -8.0), true)
	var end_gap: float = path[path.size() - 1].distance_to(Vector3(0.0, 0.0, -8.0)) if path.size() > 0 else 99.0
	check("cats cannot follow through the root tunnel", end_gap > 1.0, "closest %.2f m" % end_gap)
	await goto(Vector3(0.0, 0.05, -5.3), 0.5)
	p.rotation.y = 0.0
	p.yaw = 0.0
	p.test_walk = Vector2(0, 1)
	await secs(2.5)
	check("the mouse runs through the root tunnel into the square", p.global_position.z < -6.4 and village.current == "well_square",
		"z %.2f, in %s" % [p.global_position.z, village.current])
	await goto(Vector3(1.0, 0.05, -31.2), 0.5)
	p.test_walk = Vector2(0, 1)
	await secs(1.5)
	check("standing, the village gate stops you", p.global_position.z > -31.95, "z %.2f" % p.global_position.z)
	p.test_held = {"crouch": true}
	await secs(2.0)
	check("crouched, you crawl under it into the lane", p.global_position.z < -32.3, "z %.2f" % p.global_position.z)
	save.data.chapter = 2
	village.unload("well_square")
	await goto(Vector3(0.0, 0.05, -16.0), 2.0)
	check("chapter 2: the Lý alley gate is open", village.loaded["well_square"].get_node_or_null("Static/gate_ly_wood") == null)

	print("[4] safety")
	save.data.chapter = 1
	village.unload("market")
	village.unload("dinh")
	p.global_position = Vector3(6.0, 0.05, -104.0)      # an area that is not loaded yet
	await secs(2.0)
	check("teleporting into an unloaded area: held, not fallen", not p.dead and p.global_position.y > -0.1, "y %.2f" % p.global_position.y)
	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
