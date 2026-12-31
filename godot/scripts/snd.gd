extends Node
## Every sound of the game. Sounds are named in data/sounds.json; a name with several takes never plays the same take twice running.
const FADE := 1.2
var _list: Dictionary = {}
var _last := {}
var _flat: Array[AudioStreamPlayer] = []
var _space: Array[AudioStreamPlayer3D] = []
var _beds := {}
var _going: Array = []                ## every sound started with src(), so that a new scene can end what an old one left on
var _out := {}                        ## flat player -> the tween that fades it away
var _music: AudioStreamPlayer
var _music_name := ""
var _duck := 0.0
var bend := 0.0                       ## extra dB for a moment: a scare
var level := 0.0                      ## dB for the whole scene, measured so that days are not whispers and the nightmare is not a wall
const LEVEL := {"dream": -3.0, "wake": 3.0, "school": 6.5, "class": 13.0, "letter": 4.5, "night": 3.0, "pack": 5.0, "station": 5.5, "bus": 6.0, "film": 3.0,
	"c1_junction": 3.0, "c1_road": 11.0, "c1_tree": 8.0, "c1_bridge": 3.5, "c1_lane": 0.5, "c1_home": 6.0, "c1_altar": 1.0, "c1_chores": 5.0, "c1_rounds": 2.0, "c1_voice": 2.5, "c1_end": 3.5}
var _echo: AudioEffectReverb
var _muffle: AudioEffectLowPassFilter
var world: Node3D                     ## where sounds with a place are put (inside the picture's world)
var log: Array = []                   ## names played, for the tests
var quiet := false                    ## places shown behind the menu make no sound of their own

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_list = JSON.parse_string(FileAccess.get_file_as_string("res://data/sounds.json"))
	for b in ["Music", "World", "UI", "Voice"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	var w := AudioServer.get_bus_index("World")
	_muffle = AudioEffectLowPassFilter.new()
	_muffle.cutoff_hz = 20000
	AudioServer.add_bus_effect(w, _muffle)
	_echo = AudioEffectReverb.new()
	_echo.room_size = 0.5
	_echo.damping = 0.6
	_echo.hipass = 0.15
	_echo.wet = 0.08
	AudioServer.add_bus_effect(w, _echo)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -0.8
	AudioServer.add_bus_effect(0, lim)
	for i in 14:
		var a := AudioStreamPlayer.new()
		add_child(a)
		_flat.append(a)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)

func has(n: String) -> bool: return _list.has(n)
func stream(n: String) -> AudioStream:
	if not _list.has(n):
		push_error("no sound called " + n)
		return null
	var f: Array = _list[n].files
	var k := randi() % f.size()
	if f.size() > 1 and _last.get(n, -1) == k: k = (k + 1) % f.size()
	_last[n] = k
	var s: AudioStreamOggVorbis = load("res://audio/%s.ogg" % f[k])
	s.loop = _list[n].loop
	return s

## The room: how much it rings (0 to 1), its size, and whether everything sounds behind a wall.
func room(wet: float, size := 0.5, cutoff := 20000.0) -> void:
	if quiet: return
	var t := create_tween().set_parallel()
	t.tween_property(_echo, "wet", wet, 0.6)
	t.tween_property(_echo, "room_size", size, 0.6)
	t.tween_property(_muffle, "cutoff_hz", cutoff, 0.6)

## One sound. With a place it comes from there, else from the player himself.
func sfx(n: String, at := Vector3.INF, db := 0.0, pitch := 1.0) -> Node:
	if quiet and not n.begins_with("ui_"): return null
	log.append(n)
	var s := stream(n)
	if s == null: return null
	var p := pitch * (randf_range(0.96, 1.04) if _list[n].files.size() > 1 else 1.0)
	if at != Vector3.INF and is_instance_valid(world):
		var a := AudioStreamPlayer3D.new()
		a.stream = s
		a.volume_db = _list[n].db + db + 5.0
		a.pitch_scale = p
		a.bus = "World"
		a.unit_size = 2.2
		a.max_distance = 45
		a.attenuation_filter_cutoff_hz = 9000
		world.add_child(a)
		a.global_position = at
		a.finished.connect(a.queue_free)
		a.play()
		return a
	for a in _flat.slice(0, -1):              # the last one belongs to the voice
		if a.playing: continue
		if _out.has(a) and _out[a].is_valid(): _out[a].kill()
		a.stream = s
		a.volume_db = _list[n].db + db
		a.pitch_scale = p
		a.bus = "UI" if n.begins_with("ui_") else "World"
		a.play()
		return a
	return null

## A foot on the ground: soft, never twice alike, and not lifted by the loudness of the scene.
var _foot := 1.0
func step(kind: String, hard: float) -> void:
	_foot = -_foot
	var a := sfx("step_" + kind, Vector3.INF, -level * 0.75 + (1.5 if hard > 1.2 else (-6.0 if hard < 0.5 else 0.0)) + _foot * 0.5 + randf_range(-1.8, 0.0), randf_range(0.95, 1.05) + _foot * 0.02)
	if a: a.set_meta("step", true)

## A sound that goes on, tied to a thing or a spot. Free it or stop() it to end it.
func src(n: String, parent: Node3D, at := Vector3.ZERO, db := 0.0, size := 1.6) -> AudioStreamPlayer3D:
	if not quiet: log.append(n)
	var a := AudioStreamPlayer3D.new()
	a.stream = stream(n)
	a.volume_db = _list[n].db + db + 5.0
	a.bus = "World"
	a.unit_size = size
	a.max_distance = 40
	a.attenuation_filter_cutoff_hz = 7000
	parent.add_child(a)
	a.position = at
	a.set_meta("name", n)
	if quiet: return a
	a.play(randf() * maxf(0.0, a.stream.get_length() - 0.5))
	_going = _going.filter(func(q): return is_instance_valid(q))
	_going.append(a)
	return a

## Called between two scenes: whatever the last one started ends here, wherever it was hung up.
func clear() -> void:
	for a in _going:
		if is_instance_valid(a) and not a.is_queued_for_deletion():
			a.stop()
			a.queue_free()
	_going.clear()
	hush()
	_duck = 0.0
	bend = 0.0
	beds({}, 0.8)
	music("", 0.8)
	room(0.08, 0.5)
	for a in _flat.slice(0, -1): if a.playing:
		_out[a] = create_tween()
		_out[a].tween_property(a, "volume_db", -70.0, 0.35)
		_out[a].tween_callback(a.stop)
## Loops that sound now, by name (tests).
func going() -> Array: return _going.filter(func(a): return is_instance_valid(a) and not a.is_queued_for_deletion() and a.playing).map(func(a): return a.get_meta("name"))

## Background of the place: {name: weight}. What is not named fades out.
func beds(w: Dictionary, seconds := FADE) -> void:
	if quiet: return
	for n in w:
		if _beds.has(n) and is_instance_valid(_beds[n]): continue
		var a := AudioStreamPlayer.new()
		a.stream = stream(n)
		a.stream.loop = true
		a.bus = "World"
		a.volume_db = -70
		add_child(a)
		a.play(randf() * a.stream.get_length() * 0.8)
		_beds[n] = a
	for n in _beds.keys():
		var a: AudioStreamPlayer = _beds[n]
		var v: float = w.get(n, 0.0)
		var t := create_tween()
		t.tween_property(a, "volume_db", (_list[n].db + linear_to_db(v)) if v > 0.001 else -70.0, seconds if v > 0.001 else seconds * 1.3)
		if v <= 0.001:
			_beds.erase(n)
			t.tween_callback(a.queue_free)

func music(n: String, seconds := 1.5, from := 0.0) -> void:
	if n == _music_name: return
	_music_name = n
	if n != "": log.append(n)
	var old := _music
	if old.playing:
		var t := create_tween()
		t.tween_property(old, "volume_db", -60.0, maxf(0.05, seconds))
		t.tween_callback(old.queue_free)
	else: old.queue_free()
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	if n == "": return
	_music.stream = stream(n)
	_music.volume_db = -50.0 if seconds > 0.1 else float(_list[n].db)
	_music.play(from)
	if seconds > 0.1: create_tween().tween_property(_music, "volume_db", float(_list[n].db), seconds)

func music_time() -> float: return _music.get_playback_position() + AudioServer.get_time_since_last_mix() if _music.playing else -1.0

## Everything but the voice steps back while somebody speaks.
func duck(on: bool) -> void: _duck = 1.0 if on else 0.0

func voice(path: String) -> float:                 ## plays a recording when there is one; gives its length
	if not FileAccess.file_exists(path): return 0.0
	var s := AudioStreamMP3.load_from_file(path)
	if s == null: return 0.0
	var a: AudioStreamPlayer = _flat[-1]
	a.stream = s
	a.bus = "Voice"
	a.volume_db = 0
	a.play()
	return s.get_length()
func hush() -> void: _flat[-1].stop()

func silence(seconds := 0.0) -> void:              ## everything stops at once, as in the film
	beds({}, maxf(0.02, seconds))
	music("", seconds)
	for a in _flat: a.stop()

func volume(bus: String, v: float) -> void: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(maxf(v, 0.0001)))

func _process(dt: float) -> void:
	for b in ["Music", "World"]:
		var i := AudioServer.get_bus_index(b)
		var base: float = Save.settings.get(b.to_lower(), 1.0)
		var want := linear_to_db(maxf(base, 0.0001)) + level + bend - _duck * (5.0 if b == "Music" else 3.0)
		AudioServer.set_bus_volume_db(i, want if bend > 0.0 else move_toward(AudioServer.get_bus_volume_db(i), want, dt * 30.0))
