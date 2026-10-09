# Chapter 1 on all four difficulties (M4 "done when"): what each difficulty puts in the village, and a robot mouse
# that walks the whole route from the hamlet to Thầy Cúng by itself (steering, hopping, climbing, crawling).
#   tools/check.sh route
extends SceneTree

var passed := 0
var failed := 0
var save
var diff
var night

## The route: [x, z, crouch]. Around the banyan's roots, through the root tunnel, under the fallen door and the
## village gate, up the bamboo lane (between its cover, around the trap), between the market stalls, to the incense
## at the đình. Compact layout (2026-10-09).
const ROUTE := [
	[-4.6, 6.6, false], [-5.6, 2.0, false], [-4.6, -3.6, false], [0.0, -5.2, false], [0.0, -7.2, false],
	[-0.8, -11.0, false], [0.0, -15.1, false], [0.0, -17.9, true], [1.0, -22.6, false], [1.0, -25.6, true],
	[1.3, -29.0, false], [1.1, -31.0, false], [1.2, -33.8, false], [0.45, -35.6, false], [0.45, -38.0, false],
	[1.3, -39.0, false], [1.2, -41.0, false], [1.0, -42.6, false], [1.4, -44.0, false], [1.4, -46.5, false],
	[8.0, -48.2, false], [8.0, -53.3, false], [11.0, -54.7, false], [11.0, -61.3, false], [11.0, -63.1, false],
	[11.0, -64.4, false],
]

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

func load_village(level: int) -> Node3D:
	diff.set_level(level)
	save.data = save.new_data(level)
	night.set_moon(night.Moon.BLOOD if randf() < diff.value("blood_moon_random") else night.Moon.NORMAL)
	night.set_weather(night.Weather.CLEAR)
	var v: Node3D = load("res://scenes/world/village.tscn").instantiate()
	root.add_child(v)
	await frames(10)
	return v

func _initialize() -> void:
	save = root.get_node("SaveGame")
	diff = root.get_node("Difficulty")
	night = root.get_node("Night")

	print("[what each difficulty puts in the village]")
	var expect := {0: 2, 1: 3, 2: 4, 3: 5}                       # 2 lane cats always (playtest 2026-10-09)
	for level in [0, 1, 2, 3]:
		var v := await load_village(level)
		v.ensure_at(Vector3(1.0, 0.0, -35.0))                     # the lane: lane + square + market loaded
		await frames(20)
		var cats := get_nodes_in_group("cats").size()
		var ghosts := get_nodes_in_group("ghosts").size()
		var traps := get_nodes_in_group("traps").size()
		var sleeping := get_nodes_in_group("cats").filter(func(c): return c.state_name == "Sleep").size()
		var name: String = ["Easy", "Medium", "Hard", "Hell"][level]
		check("%s: %d cats in the lane and market" % [name, expect[level]], cats == expect[level], "%d cats, %d ghosts, %d traps, %d asleep" % [cats, ghosts, traps, sleeping])
		if level == 3:
			check("Hell: every night is a Blood Moon, no cat sleeps", night.moon == night.Moon.BLOOD and sleeping == 0)
			check("Hell: red threads are out (Blood Moon)", get_nodes_in_group("cats").size() > 0 and v.find_children("Thread_*", "Area3D", true, false).size() > 0)
		if level == 2:
			check("Hard: an extra trap and a second ghost", traps >= 2 and ghosts >= 2, "%d traps, %d ghosts" % [traps, ghosts])
		v.queue_free()
		await frames(5)

	print("[a robot mouse walks the whole route, Medium, cats asleep for the test]")
	var v := await load_village(1)
	night.set_moon(night.Moon.NORMAL)
	var p = v.get_node("Player")
	p.global_position = Vector3(0.6, 0.05, 6.4)
	await secs(1.0)
	var reached := 0
	for i in ROUTE.size():
		var wp: Array = ROUTE[i]
		var goal := Vector3(wp[0], 0, wp[1])
		var t := 0.0
		var stuck := 0.0
		var last: Vector3 = p.global_position
		var ok := false
		while t < 45.0:
			for c in get_nodes_in_group("cats") + get_nodes_in_group("ghosts"):
				c.process_mode = Node.PROCESS_MODE_DISABLED
			var d: Vector3 = goal - p.global_position
			d.y = 0.0
			if d.length() < 0.25:
				ok = true
				break
			p.yaw = atan2(-d.x, -d.z)
			p.rotation = Vector3(0, p.yaw, 0)
			p.test_walk = Vector2(0, 1)
			p.test_held = {"crouch": true} if wp[2] else {}
			await frames(12)
			t += 0.1
			var moved: float = Vector2(p.global_position.x - last.x, p.global_position.z - last.z).length()
			last = p.global_position
			stuck = stuck + 0.1 if moved < 0.01 else 0.0
			if stuck > 0.3 and stuck < 1.2:
				p.test_pressed = {"jump": true}                           # hop over a root or a lip
			elif stuck >= 1.2 and not wp[2]:
				p.test_held = {"jump": true}                             # hold to climb something rough
			if stuck > 4.0:
				p.global_position += Vector3(0, 0.05, 0) - d.normalized() * 0.2   # back off and retry
				stuck = 0.0
			p.health = p.max_health
			p.stamina = p.max_stamina
		if not ok:
			check("route step %d (%.1f, %.1f) reached" % [i, wp[0], wp[1]], false, "stuck at %s" % str(p.global_position))
			break
		reached += 1
	check("the mouse walked from the hamlet to the đình (%d steps)" % ROUTE.size(), reached == ROUTE.size(), "%d / %d" % [reached, ROUTE.size()])
	var thay = v.loaded.get("dinh").get_node("NPCs/ThayCung") if v.loaded.has("dinh") else null
	check("and stands by Thầy Cúng", thay != null and thay.global_position.distance_to(p.global_position) < 3.5)
	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
