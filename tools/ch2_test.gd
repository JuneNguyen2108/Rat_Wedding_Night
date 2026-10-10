# Chapter 2 through the real game (Main): intro cut-scene, the Lý compound opens, objectives per area, the altar climb
# is made of real steps (requirements §9.1), pushing the chicken off brings the storm, the chicken through the garden
# fence hole ends the night.  Run with tools/check.sh ch2
extends SceneTree

var main: Node
var last_hit := ""
var passed := 0
var failed := 0

func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("  ", "PASS" if ok else "FAIL", "  ", name, "  ", detail)

func secs(t: float) -> void:
	await create_timer(t, true, false, true).timeout

func top() -> String:
	return "-" if main.stack.is_empty() else (main.stack.back().get_script() as Script).resource_path.get_file().get_basename()

func goto(p: Vector3, wait := 2.0) -> void:
	main.player.velocity = Vector3.ZERO
	main.player.global_position = p
	await secs(wait)

## House-local (x across, y into the house, h above the floor) -> village, as in tools/make_village.py
func hl(x: float, y: float, h := 0.0) -> Vector3:
	return Vector3(-24.0 + x, 0.25 + h, -37.3 - y)

## Height of the first static (non-prop) thing below `from`, and what it is made of.
func probe(from: Vector3) -> Array:
	var space: PhysicsDirectSpaceState3D = main.player.get_world_3d().direct_space_state
	var ex: Array[RID] = [main.player.get_rid()]
	for i in 8:
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 3.0)
		q.exclude = ex
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			return [-1.0, ""]
		if hit.collider is RigidBody3D:
			ex.append(hit.collider.get_rid())
			continue
		return [hit.position.y - 0.25, Surfaces.of(hit.collider)]
	return [-1.0, ""]

## What the side of something is made of: a ray sideways at height h.
func side(from: Vector3, dir: Vector3) -> String:
	var space: PhysicsDirectSpaceState3D = main.player.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * 0.6)
	q.exclude = [main.player.get_rid()]
	var hit := space.intersect_ray(q)
	last_hit = "" if hit.is_empty() else "%s at %s" % [String(hit.collider.get_path()).get_slice("/Areas/", 1), hit.position]
	return "" if hit.is_empty() else Surfaces.of(hit.collider)

func _initialize() -> void:
	for f in ["settings.cfg", "controls.cfg", "meta.json", "save_medium.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_" + f))
	var settings = root.get_node("Settings")
	settings._cfg = ConfigFile.new()
	settings.set_value("general/language", "en")
	settings.set_value("general/benchmark_done", true)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await secs(0.5)
	var save = root.get_node("SaveGame")
	var night = root.get_node("Night")
	save.start_new(1)
	save.complete_chapter(1)

	print("[intro]")
	main.start_chapter(2)
	await secs(0.3)
	check("chapter 2 starts with its intro cut-scene", top() == "cutscene", top())
	check("4 painted panels", main.stack.back().panels.size() == 4 if "panels" in main.stack.back() else true)
	main.stack.back()._finish()
	await secs(0.3)
	check("then the chapter title card", top() == "chapter_intro", top())
	main.enter_chapter(2)
	await secs(2.5)
	check("chapter 2 is the village, story script running", main.level.has_method("ensure_at") and main.level.has_node("ChapterScript"))
	var story = main.level.get_node("ChapterScript")
	check("it rains", night.weather == night.Weather.RAIN)
	check("start: the well square", main.level.current == "well_square", main.level.current)
	check("first objective: the Lý alley", story.stage == "alley", story.stage)
	check("the Lý alley is open in chapter 2", main.level.loaded.has("ly_alley"))
	var sq = main.level.loaded["well_square"]
	check("the alley gate lock is gone", sq.get_node_or_null("Static/gate_ly") == null or not sq.get_node("Static/gate_ly").is_inside_tree())

	print("[into the compound]")
	await goto(Vector3(-18.0, 0.05, -18.0))
	check("in the alley", main.level.current == "ly_alley", main.level.current)
	await goto(Vector3(-20.0, 0.05, -30.0))
	check("in the yard: objective = into the house", story.stage == "yard", story.stage)
	for i in 10:                                       # threaded streaming: give it up to 5 s more
		if main.level.loaded.has("ly_house"):
			break
		await secs(0.5)
	check("the house is streamed in next to the yard", main.level.loaded.has("ly_house"))
	var yard = main.level.loaded["ly_yard"]
	var guards := 0
	for c in yard.get_node("Cats").get_children():
		if c.is_in_group("cats"):
			guards += 1
	check("2 yard guards on Medium", guards == 2, str(guards))
	await goto(hl(0.0, 3.0, 0.02))
	check("in the house: objective = the altar", story.stage == "house", story.stage)

	print("[the altar climb, §9.1]")
	var heights := {}
	for step in [["rice sack", hl(3.45, 5.5)], ["sập", hl(2.6, 5.4)], ["blankets", hl(1.55, 6.15)], ["tủ chè", hl(2.0, 6.76)],
			["bánh chưng", hl(1.0, 6.7)], ["altar", hl(-0.1, 6.25)]]:
		var r := probe(step[1] + Vector3(0, 1.6, 0))
		heights[step[0]] = r[0]
		print("     %-10s top %.2f m  (%s)" % [step[0], r[0], r[1]])
	check("rice sack about 0.50 m", absf(heights["rice sack"] - 0.50) < 0.08, "%.2f" % heights["rice sack"])
	check("sập about 0.52 m", absf(heights["sập"] - 0.52) < 0.04, "%.2f" % heights["sập"])
	check("blankets above the sập", heights["blankets"] > heights["sập"] + 0.1)
	check("tủ chè top 0.80 m: a hop up from the blankets", heights["tủ chè"] > heights["blankets"] - 0.01 and heights["tủ chè"] - heights["blankets"] < 0.12,
		"%.2f -> %.2f" % [heights["blankets"], heights["tủ chè"]])
	check("bánh chưng stack above the cabinet", heights["bánh chưng"] > heights["tủ chè"] + 0.15, "%.2f" % heights["bánh chưng"])
	check("altar top 1.10 m: a hop up from the bánh chưng", heights["altar"] - heights["bánh chưng"] < 0.12 and heights["altar"] > 1.0,
		"%.2f -> %.2f" % [heights["bánh chưng"], heights["altar"]])
	var lacquer := side(hl(0.0, 5.6, 0.6), Vector3.FORWARD)
	check("the altar front is cloth (route B) or lacquer", lacquer in ["cloth", "glazed"], lacquer)
	var cab := side(hl(1.6, 6.49, 0.4), Vector3.FORWARD)          # from the gap between the sập and the cabinet
	check("the tủ chè side is lacquer: not climbable", cab == "glazed", cab + " " + last_hit)
	var sack := side(hl(3.45, 5.1, 0.25), Vector3.FORWARD)
	check("the rice sack is climbable sacking", Surfaces.climbable(sack), sack)
	var pillar := side(hl(-1.6, 6.0, 1.0), Vector3.FORWARD)
	check("the house pillar is raw wood (route C)", pillar == "wood", pillar)

	print("[the chicken]")
	var chicken: RigidBody3D = main.level.loaded["ly_house"].get_node("Props/Chicken")
	check("the chicken rests on the altar", chicken.global_position.y > 1.3, "y %.2f" % chicken.global_position.y)
	check("too heavy to carry, can be dragged", not chicken.carryable and chicken.draggable)
	var box := AABB()
	for mi in chicken.find_children("*", "MeshInstance3D", true, false):
		box = box.merge((mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()) if box.size != Vector3.ZERO else (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
	check("the chicken fits the storeroom drain (0.32 x 0.24)", minf(box.size.x, box.size.z) < 0.30 and box.size.y < 0.22, str(box.size))
	var drain := side(hl(3.5, 6.8, 0.1), Vector3.FORWARD)
	check("the storeroom drain is open at the floor", drain == "", drain)
	var gap := side(Vector3(-3.7, 0.1, -56.7), Vector3.RIGHT)
	check("the garden wall has a broken brick into the market, open at the bottom", gap == "", gap + " " + last_hit)
	await goto(hl(-0.3, 6.3, 1.12), 1.0)
	check("standing on the altar: objective = push it off", story.stage == "altar", story.stage)
	chicken.global_position = hl(2.6, 5.7, 0.62)
	chicken.sleeping = false
	await secs(1.5)
	check("off the altar: objective = escape", story.stage == "escape", story.stage)
	check("the storm breaks", night.weather == night.Weather.STORM)
	check("the storm is saved", save.data.get("ch2_storm", false))

	print("[escape]")
	await goto(Vector3(-10.0, 0.05, -57.0))
	check("in the back garden", main.level.current == "ly_garden", main.level.current)
	chicken.global_position = Vector3(-2.8, 0.15, -56.7)
	chicken.sleeping = false
	await secs(1.0)
	check("the chicken through the fence hole ends the night: outro", top() == "cutscene", top())
	main.stack.back()._finish()
	await secs(0.3)
	check("then dawn", top() == "chapter_complete", top())
	check("chapter 3 unlocked", 3 in save.data.unlocked)

	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
