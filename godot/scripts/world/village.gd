class_name Village
extends Node3D
## The whole village (requirements WLD-1..6, TEC-4). Persistent: sky, player. Streamed: the areas.
## Keeps the area the player is in plus its open neighbours loaded; neighbours load on a background thread while the
## player crawls through a join; areas that are no longer next door save their state and unload.

signal area_entered(id: String)

const CHECK_EVERY := 0.25

var start_transform := Transform3D.IDENTITY          ## set by Main before the village enters the tree
var current := ""
var loaded := {}                                      ## area id -> VillageArea
var _loading := {}                                    ## area id -> scene path being loaded in the background
var _timer := 0.0
var player: Node3D

func _ready() -> void:
	add_to_group("village")
	var terrain := get_node_or_null("Terrain")
	if terrain:
		terrain.add_to_group("terrain")
	player = get_node("Player")
	if start_transform != Transform3D.IDENTITY:
		player.global_transform = start_transform
		player.spawn_transform = start_transform
		player.yaw = start_transform.basis.get_euler().y
	_on_quality(Quality.preset)
	Quality.changed.connect(_on_quality)
	var first := WorldMap.area_at(player.global_position)
	for id in needed_for(first):                       # the first areas load right away (behind the fade)
		_instantiate(id, load(WorldMap.AREAS[id].scene))
	_enter(first)
	for arg in OS.get_cmdline_user_args():           # screenshots: -- --view=x,y,z,tx,ty,tz (a free camera)
		if arg.begins_with("--bench="):
			_bench = float(arg.get_slice("=", 1))
		if arg.begins_with("--view="):
			var v := arg.get_slice("=", 1).split_floats(",")
			var cam := Camera3D.new()
			add_child(cam)
			cam.look_at_from_position(Vector3(v[0], v[1], v[2]), Vector3(v[3], v[4], v[5]))
			cam.fov = 60.0
			cam.current = true
			player.global_position = Vector3(v[3], 0.1, v[5])      # the mouse goes there too, so that area streams in
			ensure_at(player.global_position)

func chapter() -> int:
	return int(SaveGame.data.get("chapter", 1)) if not SaveGame.data.is_empty() else 1

func needed_for(id: String) -> Array:
	if id == "":
		return []
	var out := [id]
	for n in WorldMap.AREAS[id].neighbors:
		if WorldMap.is_open(n, chapter()):
			out.append(n)
	return out

func _process(delta: float) -> void:
	_bench_tick(delta)
	_poll_loading()
	# never let the mouse fall into an area that has not streamed in yet: hold it until its ground exists
	var under := WorldMap.area_at(player.global_position)
	player.set_physics_process(under == "" or loaded.has(under))
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = CHECK_EVERY
	var id := WorldMap.area_at(player.global_position)
	if id != "" and id != current:
		_enter(id)
	var need := needed_for(current)
	for n in need:
		if not loaded.has(n) and not _loading.has(n):
			var path: String = WorldMap.AREAS[n].scene
			ResourceLoader.load_threaded_request(path)
			_loading[n] = path
	for n in loaded.keys():
		if not n in need:
			unload(n)

func _enter(id: String) -> void:
	current = id
	if not SaveGame.data.is_empty():
		var seen: Array = SaveGame.data.get("discovered", [])
		if not id in seen:
			seen.append(id)
			SaveGame.data["discovered"] = seen
	area_entered.emit(id)

func _poll_loading() -> void:
	for id in _loading.keys():
		var status := ResourceLoader.load_threaded_get_status(_loading[id])
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			var scene := ResourceLoader.load_threaded_get(_loading[id]) as PackedScene
			_loading.erase(id)
			if id in needed_for(current):
				_instantiate(id, scene)
		elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("could not load area " + id)
			_loading.erase(id)

func _instantiate(id: String, scene: PackedScene) -> void:
	if loaded.has(id) or scene == null:
		return
	var area := scene.instantiate() as VillageArea
	area.area_id = id
	$Areas.add_child(area)
	loaded[id] = area

func unload(id: String) -> void:
	var area: VillageArea = loaded.get(id)
	loaded.erase(id)
	if is_instance_valid(area):
		area.save_state()
		area.queue_free()

var _bench := 0.0
var _bench_times: Array[float] = []

## --bench=SECONDS: print the average and worst frame time, then quit (performance checks, TEC-1).
func _bench_tick(delta: float) -> void:
	if _bench <= 0.0:
		return
	_bench_times.append(delta)
	if _bench_times.size() > int(_bench * 60.0) + 30:
		var t := _bench_times.slice(30)
		t.sort()
		var avg := 0.0
		for x in t:
			avg += x
		avg /= t.size()
		print("BENCH village preset=%s  avg %.1f ms (%.0f fps)  1%% worst %.1f ms" % [Quality.NAMES[Quality.preset], avg * 1000.0, 1.0 / avg, t[int(t.size() * 0.99)] * 1000.0])
		get_tree().quit()

## Load the areas around `pos` right now (respawning at a checkpoint far away).
## Far bamboo groves are the heaviest geometry: drawn only nearby, and without shadows on Low / Medium (Quality presets).
func _on_quality(_p: int) -> void:
	var shadows := Quality.value("grove_shadows") as bool
	for mi in $Surroundings.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).visibility_range_end = Quality.value("grove_range")
		(mi as MeshInstance3D).visibility_range_end_margin = 5.0
		(mi as MeshInstance3D).visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func ensure_at(pos: Vector3) -> void:
	var id := WorldMap.area_at(pos)
	for n in needed_for(id):
		if not loaded.has(n):
			_instantiate(n, load(WorldMap.AREAS[n].scene))
	if id != "":
		_enter(id)

## Save every loaded area (before a save game, leaving to the menu).
func save_all() -> void:
	for id in loaded:
		loaded[id].save_state()
