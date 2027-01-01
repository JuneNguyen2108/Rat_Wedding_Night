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
	"c1_junction": 3.0, "c1_road": 6.5, "c1_tree": 10.5, "c1_bridge": 3.5, "c1_lane": -3.5, "c1_home": -4.5, "c1_altar": -2.5, "c1_chores": 3.0, "c1_rounds": 3.0, "c1_voice": -5.0, "c1_end": -1.0,
	"c2_field": 2.0, "c2_tent": 2.0, "c2_eyes": -6.0, "c2_maze": -3.0, "c2_held": -5.0, "c2_letters": 1.5, "c2_marks": -2.0, "c2_names": -2.0,
	"c3_bowl": 3.0, "c3_village": 8.5, "c3_paw": 2.0, "c3_letter": 1.0, "c3_roof": -4.0, "c3_moon": -4.5}
var _echo: AudioEffectReverb
var _muffle: AudioEffectLowPassFilter
var world: Node3D                     ## where sounds with a place are put (inside the picture's world)
var log: Array = []                   ## names played, for the tests
var _air := {}                        ## the night or the evening under the whole scene: name -> [player, weight]
var _calls := {}                      ## what is heard now and then from far off: name -> seconds between two
var _next := {}
var _held := 1.0                      ## 1 the night sings, 0 it holds its breath
var _hold: Tween
const FAR_CALLS := {"far_dog": 24.0, "far_howl": 30.0, "owl": 26.0, "crows": 26.0, "tu_hu": 26.0, "bamboo_groan": 9.0, "wings": 9.0, "rat_run": 5.0}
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
	if s.loop:                             # a loop played once must end: the breathing of one push used to go on for the whole scene
		s = s.duplicate()
		s.loop = false
	if n in BREATHS: db -= level * 0.75    # his own breath does not grow with the loudness of the scene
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

const BREATHS := ["breath_low", "breath_ear", "in_breath", "wake_gasp"]
## The air of a scene: beds that lie under everything until the scene ends, and far calls that come by themselves.
## Beds of a place (beds()) come and go above it. Silence is a scare: hold_breath() stops the night for a moment.
func air(w: Dictionary, calls := {}, seconds := 2.5) -> void:
	if quiet: return
	for n in w:
		if _air.has(n): continue
		var a := AudioStreamPlayer.new()
		a.stream = stream(n)
		a.stream.loop = true
		a.bus = "World"
		a.volume_db = -70
		add_child(a)
		a.play(randf() * a.stream.get_length() * 0.8)
		_air[n] = [a, 0.0]
	for n in _air.keys():
		var t := create_tween()
		var entry: Array = _air[n]
		t.tween_method(func(v: float): entry[1] = v, entry[1], float(w.get(n, 0.0)), seconds)
		if not w.has(n):
			_air.erase(n)
			var a: AudioStreamPlayer = entry[0]
			create_tween().tween_property(a, "volume_db", -70.0, seconds)
			t.tween_callback(a.queue_free)
	_calls = calls
	_next.clear()
	for n in calls: _next[n] = calls[n] * randf_range(0.25, 0.8)
## Every insect stops at once; after `seconds` they begin again, one by one. 0 = until sing().
func hold_breath(seconds := 0.0, stop := 0.12, back := 5.0) -> void:
	if _hold and _hold.is_valid(): _hold.kill()
	_hold = create_tween()
	_hold.tween_property(self, "_held", 0.0, stop)
	if seconds > 0.0:
		_hold.tween_interval(seconds)
		_hold.tween_property(self, "_held", 1.0, back).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
func sing(back := 4.0, to := 1.0) -> void:
	if _hold and _hold.is_valid(): _hold.kill()
	_hold = create_tween()
	_hold.tween_property(self, "_held", to, back)
func airs() -> Array: return _air.keys()
func _breathe(dt: float) -> void:
	for n in _air:
		var a: AudioStreamPlayer = _air[n][0]
		a.volume_db = _list[n].db + linear_to_db(maxf(0.0001, _air[n][1] * _held))
	if _held < 0.6 or not is_instance_valid(world) or get_tree().paused: return
	var c := world.get_viewport().get_camera_3d()
	if c == null: return
	for n in _calls:
		_next[n] -= dt
		if _next[n] > 0.0: continue
		_next[n] = _calls[n] * randf_range(0.6, 1.5)
		var q := randf() * TAU
		var r: float = FAR_CALLS.get(n, 20.0)
		var a = sfx(n, c.global_position + Vector3(cos(q) * r, 2.0, sin(q) * r), 0.0)
		if a:
			a.unit_size = r * 0.7
			a.max_distance = r * 4.0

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
	air({}, {}, 0.8)
	sing(0.1)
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
	hold_breath(2.5, maxf(0.02, seconds))
	music("", seconds)
	for a in _flat: a.stop()

func volume(bus: String, v: float) -> void: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(maxf(v, 0.0001)))

func _process(dt: float) -> void:
	_breathe(dt)
	for b in ["Music", "World"]:
		var i := AudioServer.get_bus_index(b)
		var base: float = Save.settings.get(b.to_lower(), 1.0)
		var want := linear_to_db(maxf(base, 0.0001)) + level + bend - _duck * (5.0 if b == "Music" else 3.0)
		AudioServer.set_bus_volume_db(i, want if bend > 0.0 else move_toward(AudioServer.get_bus_volume_db(i), want, dt * 30.0))
