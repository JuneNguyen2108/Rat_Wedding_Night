extends Node
## Main (scenes/main.tscn, the game's start scene): first-boot flow, the screen stack, loading levels, pause, death,
## chapter start / end (requirements UI-1..5, SAV-1, HP-2). Levels and screens call it through the group "game".

const MENU_SCENE := "res://scenes/lab/look_test.tscn"
const SCREENS := "res://scripts/ui/screens/"

var world: Node3D
var ui: CanvasLayer
var hud: HUD
var fade: ColorRect
var stack: Array = []
var level: Node
var player: Node
var chapter := 0
var in_game := false

func _ready() -> void:
	add_to_group("game")
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = Node3D.new()
	world.name = "World"
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	ui = CanvasLayer.new()
	ui.layer = 20
	add_child(ui)
	hud = HUD.new()
	hud.visible = false
	ui.add_child(hud)
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 90
	add_child(fade_layer)
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 1)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade)
	Night.set_weather(Night.Weather.RAIN)              # the menu: a rainy night outside the house
	_load_world(MENU_SCENE)
	_fade_to(0.0)
	var target := _goto_target()
	if target != "":
		_goto(target)
		return
	if Settings.get_value("general/language") == "":
		replace_all("language")
	elif not Settings.get_value("general/benchmark_done"):
		replace_all("benchmark")
	else:
		show_menu()

# ------------------------------------------------------------------ screens
func push(script: Variant, args := {}) -> Screen:
	if script is String:
		script = load(SCREENS + script + ".gd")
	var s: Screen = script.new()
	s.game = self
	for k in args:
		s.set(k, args[k])
	ui.add_child(s)
	stack.append(s)
	_screen_sound((script as Script).resource_path.get_file().get_basename())
	return s

const SCREEN_MUSIC := {"main_menu": "music_menu", "language": "music_menu", "cutscene": "dizi", "chapter_complete": ""}
const SCREEN_STING := {"chapter_intro": "gong", "chapter_complete": "gong", "death": "growl", "note_reader": "ui_note",
	"journal": "ui_note", "map": "ui_note", "pause": "ui_open"}
func _screen_sound(id: String) -> void:
	if SCREEN_MUSIC.has(id):
		Sound.music(SCREEN_MUSIC[id])
	if SCREEN_STING.has(id):
		Sound.ui(SCREEN_STING[id], -4.0)

func back() -> void:
	if stack.is_empty():
		return
	stack.pop_back().queue_free()
	if stack.is_empty() and in_game:
		resume()

func clear_screens() -> void:
	for s in stack:
		s.queue_free()
	stack.clear()

func replace_all(script: Variant, args := {}) -> Screen:
	clear_screens()
	return push(script, args)

# ------------------------------------------------------------------ boot
func after_language() -> void:
	if Settings.get_value("general/benchmark_done"):
		show_menu()
	else:
		replace_all("benchmark")

func after_benchmark() -> void:
	show_menu()

func show_menu() -> void:
	in_game = false
	hud.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	replace_all("main_menu")

func go_menu() -> void:
	if in_game:
		get_tree().call_group("village", "save_all")
		SaveGame.save()
	in_game = false
	Night.gaze_enabled = false
	get_tree().paused = false
	await _fade_to(1.0)
	Night.set_weather(Night.Weather.RAIN)
	Night.set_moon(Night.Moon.NORMAL)
	_load_world(MENU_SCENE)
	show_menu()
	_fade_to(0.0)

func quit_game() -> void:
	replace_all("farewell")

# ------------------------------------------------------------------ starting a chapter
func new_game(difficulty: int) -> void:
	SaveGame.start_new(difficulty)
	start_chapter(1)

func continue_game() -> void:
	if SaveGame.load_slot(Difficulty.KEYS.find(SaveGame.meta.last_slot)):
		start_chapter(int(SaveGame.data.chapter), true)

func replay_chapter(id: int) -> void:
	if SaveGame.load_slot(Difficulty.KEYS.find(SaveGame.meta.last_slot)):
		SaveGame.data.checkpoint = ""
		start_chapter(id)

func start_chapter(id: int, resume_checkpoint := false) -> void:
	var c := Chapters.get_chapter(id)
	if c.is_empty() or c.scene == "":
		show_menu()
		return
	chapter = id
	if not resume_checkpoint:
		SaveGame.data.checkpoint = ""
	get_tree().paused = false
	var card := func(): replace_all("chapter_intro", {"chapter": id})
	if not Cutscenes.panels("ch%d_intro" % id).is_empty():
		replace_all("cutscene", {"id": "ch%d_intro" % id, "on_done": card})
	else:
		card.call()

## Called by the chapter intro card: load the level and play.
func enter_chapter(id: int) -> void:
	var c := Chapters.get_chapter(id)
	await _fade_to(1.0)
	var moon: int = c.moon
	if randf() < Difficulty.value("blood_moon_random"):
		moon = Night.Moon.BLOOD
	Night.set_weather(c.weather)
	Night.set_moon(moon)
	Night.wetness = 1.0 if Night.is_raining() else 0.0
	var start: Variant = SaveGame.checkpoint_transform() if SaveGame.data.get("checkpoint", "") != "" else null
	if start == null and c.has("start"):
		var s: Array = c.start
		start = Transform3D(Basis(Vector3.UP, s[3]), Vector3(s[0], s[1], s[2]))
	_load_world(c.scene, func(lvl):
		if start != null and "start_transform" in lvl:
			lvl.start_transform = start)
	player = get_tree().get_first_node_in_group("player")
	if player:
		hud.bind(player)
		player.died.connect(_on_died)
		var cp_id: String = SaveGame.data.get("checkpoint", "")
		if start != null and "start_transform" not in level:     # single-scene levels (test course)
			player.global_transform = start
		if cp_id != "":
			player.set_checkpoint(cp_id, player.global_transform)
	clear_screens()
	in_game = true
	Night.gaze_enabled = true
	hud.visible = true
	SaveGame.data.chapter = id
	SaveGame.save()
	var help := tr("COURSE_HELP") if c.scene == Chapters.PLACEHOLDER else ""
	hud.set_objective(tr(c.objective), help)
	var story := "res://scripts/chapters/chapter%d.gd" % id
	if ResourceLoader.exists(story):
		var node := Node.new()
		node.name = "ChapterScript"
		node.set_script(load(story))
		level.add_child(node)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_fade_to(0.0)

func complete_chapter() -> void:
	if not in_game:
		return
	SaveGame.complete_chapter(chapter)
	in_game = false
	Night.gaze_enabled = false
	hud.visible = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var dawn := func(): replace_all("chapter_complete", {"chapter": chapter})
	if not Cutscenes.panels("ch%d_outro" % chapter).is_empty():
		replace_all("cutscene", {"id": "ch%d_outro" % chapter, "on_done": dawn})
	else:
		dawn.call()

# ------------------------------------------------------------------ in game
func _unhandled_input(e: InputEvent) -> void:
	if not in_game or not stack.is_empty():
		return
	if e.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		pause()
	elif e.is_action_pressed("map"):
		pause()
		push("map")
	elif e.is_action_pressed("journal"):
		pause()
		push("journal")

func pause() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	push("pause")

func resume() -> void:
	clear_screens()
	get_tree().paused = false
	if in_game:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func retry() -> void:
	clear_screens()
	get_tree().paused = false
	if player:
		player.respawn()
	in_game = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# ------------------------------------------------------------------ called by levels (group "game")
func say(seq: Array) -> void:
	hud.say(seq)

func hint(key: String) -> void:
	hud.show_hint(key)

func objective(text: String) -> void:
	hud.set_objective(text)

## The way to the current objective: [[x, z], ...] or Vector3s (HUD arrow; the "Show the way" setting).
func guide(points: Array) -> void:
	hud.set_guide(points)

func toast(text: String) -> void:
	hud.toast(text)

func read_note(id: String) -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var key := "NOTE_" + id.to_upper()
	push("note_reader", {"title_key": key + "_TITLE", "body_key": key + "_BODY"})

func _on_died() -> void:
	await get_tree().create_timer(0.9).timeout
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	push("death", {"kind": player.last_damage_kind})

# ------------------------------------------------------------------ helpers
## Command line shortcuts for screenshots and quick tests:  -- --lang=vi --goto=menu|settings|difficulty|chapters|credits|
## play|pause|death|note|dawn
func _goto_target() -> String:
	var target := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			TranslationServer.set_locale(a.get_slice("=", 1))
		elif a.begins_with("--goto="):
			target = a.get_slice("=", 1)
	return target

func _goto(target: String) -> void:
	if target.begins_with("cut:"):                          # --goto=cut:ch1_intro[:panel]
		var parts := target.split(":")
		show_menu()
		push("cutscene", {"id": parts[1], "on_done": show_menu, "start": int(parts[2]) if parts.size() > 2 else 0})
		return
	if target in ["play", "pause", "death", "note", "dawn"]:
		if SaveGame.data.is_empty():
			SaveGame.data = SaveGame.new_data(Difficulty.level)
		chapter = 1
		enter_chapter(1)
		await get_tree().create_timer(0.6).timeout
		match target:
			"pause":
				pause()
			"death":
				player.damage(500.0, "fall")
			"note":
				read_note("course")
			"dawn":
				complete_chapter()
		return
	show_menu()
	if target != "menu":
		push(target, {"in_game": false})


func _load_world(path: String, setup := Callable()) -> void:
	if level:
		level.queue_free()
		level = null
		player = null
	level = load(path).instantiate()
	if setup.is_valid():
		setup.call(level)
	world.add_child(level)

func _fade_to(alpha: float) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", alpha, 0.45)
	await tw.finished
