extends Node
## Sound (autoload): one-shots, weather ambience, music and the low-health heartbeat (requirements §13, M6).
## Files: res://assets/audio/<id>.ogg (tools/fetch_sounds.py). An id with numbered files (step_wood_0.., thunder_1..)
## plays a random one of them. 3D one-shots pause with the game; ambience and music keep going under menus.
##   Sound.play("cat_hiss", cat.global_position)      3D, Sfx bus
##   Sound.ui("ui_click")                              2D, Sfx bus, also while paused
##   Sound.music("music_chase")                        crossfade ("" = silence)

const DIR := "res://assets/audio/"
const FADE := 2.5
## weather -> [loop, volume dB]; wind under everything
const WEATHER_LOOPS := {0: ["", -80.0], 1: ["rain_loop", -6.0], 2: ["storm_loop", -3.0], 3: ["", -80.0]}
const WIND_DB := {0: -16.0, 1: -14.0, 2: -8.0, 3: -12.0}

var _cache := {}                 # id -> Array[AudioStream]
var _weather: AudioStreamPlayer
var _wind: AudioStreamPlayer
var _music: Array[AudioStreamPlayer] = []
var _music_id := ""
var _heart: AudioStreamPlayer
var _player: Node
var _chase_check := 0.0
var in_game := false             ## main sets it: night / chase music only while playing

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_weather = _loop_player("Ambience")
	_wind = _loop_player("Ambience")
	for i in 2:
		_music.append(_loop_player("Music"))
	_heart = _loop_player("Sfx")
	Night.weather_changed.connect(_on_weather)
	Night.lightning_warning.connect(_on_rumble)
	Night.thunder.connect(_on_thunder)
	Night.gaze_warning.connect(_on_gaze_warning)
	_on_weather(Night.weather)

func _loop_player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	p.volume_db = -80.0
	add_child(p)
	return p

## All variants of a sound id.
func streams(id: String) -> Array:
	if _cache.has(id):
		return _cache[id]
	var out := []
	if ResourceLoader.exists(DIR + id + ".ogg"):
		out.append(load(DIR + id + ".ogg"))
	else:
		for i in range(0, 10):
			var p := "%s%s_%d.ogg" % [DIR, id, i]
			if ResourceLoader.exists(p):
				out.append(load(p))
	_cache[id] = out
	return out

func _pick(id: String) -> AudioStream:
	var s := streams(id)
	return null if s.is_empty() else s[randi() % s.size()]

## A one-shot at a place in the world (pauses with the game).
func play(id: String, at: Vector3, volume_db := 0.0, pitch := 1.0, unit_size := 2.0) -> AudioStreamPlayer3D:
	var stream := _pick(id)
	if stream == null:
		return null
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.bus = "Sfx"
	p.volume_db = volume_db
	p.pitch_scale = pitch * randf_range(0.94, 1.06)
	p.unit_size = unit_size
	p.max_distance = 30.0
	p.attenuation_filter_cutoff_hz = 6000.0
	p.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(p)
	p.global_position = at
	p.finished.connect(p.queue_free)
	p.play()
	return p

## A one-shot without position (UI, the player's own body, thunder).
func ui(id: String, volume_db := 0.0, pitch := 1.0, bus := "Sfx") -> void:
	var stream := _pick(id)
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = bus
	p.volume_db = volume_db
	p.pitch_scale = pitch
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

## Crossfade to a music track ("" fades out).
func music(id: String) -> void:
	if id == _music_id:
		return
	_music_id = id
	var old := _music[0]
	var new := _music[1]
	_music.reverse()
	_fade(old, -80.0, true)
	if id == "":
		return
	var s := _pick(id)
	if s == null:
		return
	if s is AudioStreamOggVorbis:
		s.loop = true
	new.stream = s
	new.volume_db = -40.0
	new.play()
	_fade(new, -6.0 if id != "music_chase" else -3.0)

func _fade(p: AudioStreamPlayer, to_db: float, stop_after := false) -> void:
	var tw := create_tween()
	tw.tween_property(p, "volume_db", to_db, FADE)
	if stop_after:
		tw.tween_callback(p.stop)

func _set_loop(p: AudioStreamPlayer, id: String, db: float) -> void:
	if id == "":
		_fade(p, -80.0, true)
		return
	var s := _pick(id)
	if s == null:
		return
	if p.stream != s:
		if s is AudioStreamOggVorbis:
			s.loop = true
		p.stream = s
		p.volume_db = -40.0
		p.play()
	_fade(p, db)

func _on_weather(w: int) -> void:
	_set_loop(_weather, WEATHER_LOOPS[w][0], WEATHER_LOOPS[w][1])
	_set_loop(_wind, "wind_loop", WIND_DB[w])

## A flash is coming: far rumble.
func _on_rumble(_seconds: float) -> void:
	ui("thunder", -16.0, 0.7, "Ambience")

## The clap (it masks noise for `seconds`, so it must be loud).
func _on_thunder(_seconds: float) -> void:
	ui("thunder", 0.0, 1.0, "Ambience")

## Blood Moon: Ông Mèo is about to look.
func _on_gaze_warning(_seconds: float) -> void:
	ui("growl", -2.0, 0.8)

func _process(delta: float) -> void:
	var g := get_tree().get_first_node_in_group("game")
	in_game = g != null and g.get("in_game") == true
	if not in_game:
		_heart.volume_db = move_toward(_heart.volume_db, -80.0, delta * 40.0)
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	# heartbeat under 35 % health
	var hp := 1.0
	if _player and "health" in _player and "max_health" in _player:
		hp = _player.health / maxf(_player.max_health, 1.0)
	var heart_db := -80.0 if hp > 0.35 else lerpf(-4.0, -20.0, hp / 0.35)
	if heart_db > -70.0 and not _heart.playing:
		var s := _pick("heartbeat")
		if s:
			if s is AudioStreamOggVorbis:
				s.loop = true
			_heart.stream = s
			_heart.play()
	_heart.volume_db = move_toward(_heart.volume_db, heart_db, delta * 30.0)
	# chase music while any cat is chasing
	_chase_check -= delta
	if _chase_check <= 0.0:
		_chase_check = 0.5
		var chased := false
		for c in get_tree().get_nodes_in_group("cats"):
			if c.get("state_name") in ["Chase", "Attack"]:
				chased = true
				break
		music("music_chase" if chased else "music_night")
