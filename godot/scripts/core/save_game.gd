extends Node
## Autoload "SaveGame": one save slot per difficulty + Continue (requirements SAV-1, WLD-6).
## Files: user://save_<difficulty>.json and user://meta.json. A broken or old file never crashes the game: it is ignored.

signal saved(slot: String)

const VERSION := 1
var PREFIX: String = "user://" + ("test_" if "--profile=test" in OS.get_cmdline_user_args() else "")       ## --profile=test uses separate files
var META_PATH := PREFIX + "meta.json"

var data := {}                 ## the current slot (empty = no game running)
var meta := {"last_slot": "", "hell_unlocked": false}
var _play_start := 0.0

func _ready() -> void:
	var m = _read(META_PATH)
	if m is Dictionary:
		meta.merge(m, true)

static func new_data(difficulty: int) -> Dictionary:
	return {"version": VERSION, "slot": difficulty, "difficulty": difficulty, "chapter": 1, "checkpoint": "", "completed": [],
		"unlocked": [1], "areas": {}, "notes": [], "threads": [], "discovered": [], "checkpoint_xf": [], "playtime": 0.0,
		"updated": 0}

func slot_path(difficulty: int) -> String:
	return PREFIX + "save_%s.json" % Difficulty.KEYS[difficulty]

func has_slot(difficulty: int) -> bool:
	return load_slot_data(difficulty) is Dictionary

func load_slot_data(difficulty: int) -> Variant:
	var d = _read(slot_path(difficulty))
	if d is Dictionary and int(d.get("version", 0)) == VERSION:
		d["slot"] = d.get("slot", d["difficulty"])     # "slot" = file it lives in; "difficulty" may be lowered later
		for k in ["slot", "difficulty", "chapter"]:     # JSON numbers come back as floats
			d[k] = int(d[k])
		for k in ["completed", "unlocked"]:
			d[k] = (d[k] as Array).map(func(x): return int(x))
		return d
	return null

func can_continue() -> bool:
	return meta.last_slot != "" and has_slot(Difficulty.KEYS.find(meta.last_slot))

func start_new(difficulty: int) -> void:
	data = new_data(difficulty)
	Difficulty.set_level(difficulty)
	_play_start = Time.get_ticks_msec() / 1000.0
	save()

func load_slot(difficulty: int) -> bool:
	var d = load_slot_data(difficulty)
	if d == null:
		return false
	data = d
	Difficulty.set_level(int(d.difficulty))
	_play_start = Time.get_ticks_msec() / 1000.0
	return true

func save() -> void:
	if data.is_empty():
		return
	var now := Time.get_ticks_msec() / 1000.0
	data.playtime = float(data.playtime) + now - _play_start
	_play_start = now
	data.updated = Time.get_unix_time_from_system()
	_write(slot_path(int(data.slot)), data)
	meta.last_slot = Difficulty.KEYS[int(data.slot)]
	_write(META_PATH, meta)
	saved.emit(meta.last_slot)

func checkpoint(id: String, at := Transform3D.IDENTITY) -> void:
	data.checkpoint = id
	data.checkpoint_xf = [at.origin.x, at.origin.y, at.origin.z, at.basis.get_euler().y] if at != Transform3D.IDENTITY else []
	get_tree().call_group("village", "save_all")
	save()

## Where to continue: the last checkpoint, or [] for the chapter start.
func checkpoint_transform() -> Variant:
	var v: Array = data.get("checkpoint_xf", [])
	if v.size() == 4:
		return Transform3D(Basis(Vector3.UP, v[3]), Vector3(v[0], v[1], v[2]))
	return null

func complete_chapter(ch: int) -> void:
	if not ch in data.completed:
		data.completed.append(ch)
	if not (ch + 1) in data.unlocked:
		data.unlocked.append(ch + 1)
	data.chapter = ch + 1
	data.checkpoint = ""
	data.checkpoint_xf = []
	if int(data.difficulty) >= Difficulty.HARD:          # finished on Hard (not lowered) unlocks Hell
		meta.hell_unlocked = true
	save()

## Per-area state (moved props, opened doors, collected items): area_state("well_square")["door_open"] = true
func area_state(area: String) -> Dictionary:
	if not data.areas.has(area):
		data.areas[area] = {}
	return data.areas[area]

func collect(kind: String, id: String) -> void:      # kind: "notes" or "threads"
	if not id in data[kind]:
		data[kind].append(id)

func _read(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	return JSON.parse_string(f.get_as_text()) if f else null

func _write(path: String, d: Dictionary) -> void:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("cannot save " + path)
		return
	f.store_string(JSON.stringify(d, "\t"))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path))
