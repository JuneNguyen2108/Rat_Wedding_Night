extends Control
## Holds the low-resolution picture, the player, the place, the interface and the story. Also takes test pictures.
const RES := Vector2i(480, 360)
var res := RES                         ## on a telephone the picture is as wide as its glass; the words stay in the 4:3 middle
const PLACES := {"dorm": preload("res://scripts/dorm.gd"), "lane": preload("res://scripts/lane.gd"), "school": preload("res://scripts/school.gd"), "classroom": preload("res://scripts/classroom.gd"),
	"station": preload("res://scripts/station.gd"), "bus": preload("res://scripts/bus.gd"), "film": preload("res://scripts/film.gd")}
var view := SubViewport.new()
var player := Player.new()
var room: Place
var body: Person                       ## Dũng's own body, seen only in mirrors
var frame := AspectRatioContainer.new()
var wall := AspectRatioContainer.new()  ## holds the picture alone
var picture := ColorRect.new()
var hud := Hud.new()
var phone := Phone.new()
var story: Story
var menu: Menu
var screen := ShaderMaterial.new()
var looked: Dictionary = {}
var _left := 0.0
var step_lag := 0.0                    ## in the nightmare his steps are heard after his feet
var trail := SubViewport.new()         ## the last pictures, slowly fading: only while his head is gone
var fingers: Fingers
var playing := false                   ## false while a menu page covers everything

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE              # or it keeps every click for itself, and only E works
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(PRESET_FULL_RECT)
	black.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(black)
	view.size = RES
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.positional_shadow_atlas_size = 2048
	view.audio_listener_enable_3d = true
	view.process_mode = PROCESS_MODE_PAUSABLE
	add_child(view)
	view.add_child(player)
	player.stepped.connect(func(hard: float):
		if room == null: return
		if step_lag > 0.0: await get_tree().create_timer(step_lag, false).timeout
		if room: Snd.step(room.step_kind, hard))
	body = Person.make("dung")
	body.layer(1 << 10)
	for m in body.parts.values(): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(body)
	for q in [wall, frame]:
		q.ratio = 4.0 / 3.0
		q.set_anchors_preset(PRESET_FULL_RECT)
		q.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(q)
	screen.shader = preload("res://shaders/screen.gdshader")
	screen.set_shader_parameter("view", view.get_texture())
	trail.size = RES
	trail.disable_3d = true
	trail.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	trail.render_target_update_mode = SubViewport.UPDATE_DISABLED
	ghost = TextureRect.new()
	ghost.texture = view.get_texture()
	ghost.size = RES
	ghost.modulate.a = 0.10
	trail.add_child(ghost)
	add_child(trail)
	screen.set_shader_parameter("trail", trail.get_texture())
	picture.material = screen
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	wall.add_child(picture)
	frame.add_child(hud)
	resized.connect(_widen)
	phone.player = player
	player.cam.add_child(phone)
	story = Chapter4.new()                      # the prologue and Chapters 1 to 3, one after the other
	story.main = self
	story.process_mode = PROCESS_MODE_PAUSABLE
	add_child(story)
	menu = Menu.new()
	menu.main = self
	var sheet := Control.new()                  # the menu fills the whole picture, also the wide one of a telephone
	sheet.mouse_filter = MOUSE_FILTER_IGNORE
	frame.add_child(sheet)
	sheet.add_child(menu)
	menu.set_anchors_preset(PRESET_FULL_RECT)
	for c in [hud.shade, menu]: cover(c)
	Lang.changed.connect(_texts)
	if OS.has_feature("web"):
		var demo := WebDemo.new()
		demo.name = "WebDemo"
		demo.main = self
		add_child(demo)
	var shots := ""
	var scene := ""
	if "--touch" in OS.get_cmdline_user_args(): with_fingers()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): shots = a.trim_prefix("--shots=")
		if a.begins_with("--scene="): scene = a.trim_prefix("--scene=")
		if a == "--bench":
			_bench()
			return
		if a == "--idle": return
		if a.begins_with("--film="):
			_film_shots(a.trim_prefix("--film="))
			return
	if shots != "": _shots(shots)
	elif scene != "": play(scene)
	else: menu.home()

func _exit_tree() -> void:
	Snd.silence()
	for k in [Person, Items, Beast]:
		if k._lib: k._lib.free()
		k._lib = null

## Between two scenes: player, phone, page, picture and sound go back to nothing. No scene has to remember to tidy up.
func clean() -> void:
	player.reset()
	phone.reset()
	hud.reset()
	story.hunt.stop()
	story.lids.stop()
	for c in player.hand.get_children(): if c is Paws or c is CatPaws: c.free()
	screen.set_shader_parameter("blind", 0.0)
	Mood.stop()
	Mood.trip = 0.0
	step_lag = 0.0
	Snd.clear()
	for t in _flashes.values(): t.kill()
	_flashes.clear()
	for k in ["drops", "warmth", "beat", "lids", "ink", "shut", "faded", "calm", "flee"]: screen.set_shader_parameter(k, 0.0)
	for k in ["plate_on", "tear", "through", "wood"]: screen.set_shader_parameter(k, 0.0)
	screen.set_shader_parameter("stamp", 1.0)
	screen.set_shader_parameter("sweep", -1.0)
	fine(false)
	looked = {}
	_left = 0.0
	if body: body.visible = true
## The film is printed on finer paper than the game.
func fine(on: bool) -> void:
	_fine = on
	view.size = Vector2i(Vector2(res) * ((1.0 if _scale < 1.0 else 2.0) if on else _scale))
	screen.set_shader_parameter("size", Vector2(view.size))
	if _print: _print.size = view.size
var ghost: TextureRect
## The telephone's glass is filled from edge to edge (4:3 on a tablet, 21:9 at most). Only the hands-on version asks for it; the game for the computer stays 4:3.
func _widen() -> void:
	var w := clampf(size.x / maxf(size.y, 1.0), 4.0 / 3.0, 2.34) if Save.touch else 4.0 / 3.0
	var r := Vector2i(roundi(180.0 * w) * 2, RES.y)
	wall.ratio = w if Save.touch else 4.0 / 3.0
	if r != res:
		res = r
		trail.size = res
		ghost.size = res
		fine(_fine)
	_covers = _covers.filter(func(q): return is_instance_valid(q))
	for c in _covers: _stretch(c)
var _covers: Array = []
## Black, cloth, bars: they must reach as far as the picture, not only over the middle where the words are.
func cover(c: Control) -> void:
	_covers.append(c)
	_stretch(c)
func _stretch(c: Control) -> void:
	var out := maxf(0.0, size.y * (wall.ratio - 4.0 / 3.0) * 0.5) + (2.0 if wall.ratio > 1.34 else 0.0)
	c.offset_left = -out
	c.offset_right = out
var _fine := false
var _scale := 1.0
## Only the browser asks for this (web_demo.gd): a smaller picture for a weak computer.
func scale_picture(v: float) -> void:
	_scale = v
	fine(_fine)
## Also for the browser: the work of the screen shader is done once for every point of the small picture, not for every point of the window. It looks the same, for every value in it belongs to a point of the small picture.
var _print: SubViewport
func print_small() -> void:
	if _print: return
	_print = SubViewport.new()
	_print.disable_3d = true
	_print.size = view.size
	_print.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var sheet := ColorRect.new()
	sheet.set_anchors_preset(PRESET_FULL_RECT)
	sheet.material = screen
	_print.add_child(sheet)
	add_child(_print)
	picture.material = null
	picture.color = Color.BLACK
	var big := TextureRect.new()
	big.texture = _print.get_texture()
	big.texture_filter = TEXTURE_FILTER_NEAREST
	big.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	big.stretch_mode = TextureRect.STRETCH_SCALE
	big.set_anchors_preset(PRESET_FULL_RECT)
	big.mouse_filter = MOUSE_FILTER_IGNORE
	picture.add_child(big)
	picture.move_child(big, 0)
var _flashes := {}

func open(n: String) -> Place:
	if room:
		view.remove_child(room)
		room.queue_free()
	player.target = {}
	room = (PLACES[n] if PLACES.has(n) else load("res://scripts/%s.gd" % n)).new()           # Chapter 1 places are found by their file name
	room.who = player
	Snd.world = room
	view.add_child(room)
	player.can_run = true
	player.cam.make_current()
	player.cam.fov = 62
	player.put(room.start.origin, room.start.basis.get_euler().y)
	looked = {}
	hud.caption.text = ""
	if OS.has_feature("web"): _speck()
	return room
## The browser stands still for 2 s when it draws a person for the first time in a new light. Better now, while it is dark, than in the middle of a fright: one person, a dot high, for a few pictures.
func _speck() -> void:
	var q := Person.make("mum")
	q.process_mode = Node.PROCESS_MODE_DISABLED
	q.scale = Vector3.ONE * 0.001
	q.position = Vector3(0, 0, -0.35)
	player.cam.add_child(q)
	if story.scene.begins_with("c2_") or story.scene.begins_with("c3_") or story.scene.begins_with("c4_") or story.scene in ["c1_home", "c1_altar", "c1_chores", "c1_rounds", "c1_voice", "c1_end"]:      # the same for the rats and the cat, and for a lamp that throws a shadow
		var o := OmniLight3D.new()
		o.light_energy = 0.01
		o.omni_range = 0.5
		o.shadow_enabled = true
		q.add_child(o)
		o.top_level = true
		o.global_position = player.cam.global_position
		for n in ["cat", "ratserv"]:
			var b := Beast.make(n)
			b.process_mode = Node.PROCESS_MODE_DISABLED
			q.add_child(b)
		if story.scene in ["c2_tent", "c2_eyes", "c2_maze"]:               # and for the shadows on the cloth
			var h := Shades.open(q, 1, AABB(Vector3.ONE * -2, Vector3.ONE * 4))
			h.lay(0, Vector3.ZERO, Vector3.RIGHT, Vector3.UP)
	for i in 4: await get_tree().process_frame
	if is_instance_valid(q): q.queue_free()

func play(scene: String) -> void:
	menu.still()
	playing = true
	menu.visible = false
	hud.visible = true
	mouse(true)
	story.run(scene)

func mouse(caught: bool) -> void:
	if Save.touch: return
	if DisplayServer.get_name() != "headless": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if caught else Input.MOUSE_MODE_VISIBLE

func pause(on: bool) -> void:
	if not playing: return
	get_tree().paused = on
	mouse(not on)
	if on: menu.paused()
	else: menu.visible = false

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and "--idle" not in OS.get_cmdline_user_args() and playing and not get_tree().paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: pause(true)

func _texts() -> void:
	if not looked.is_empty(): hud.caption.text = Lang.pick(looked.text)

func _input(e: InputEvent) -> void:
	if not playing or get_tree().paused: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: hand(e.relative)
	if e is InputEventMouseButton and e.pressed and story.held and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: story.near_item(1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1)

## The mouse, or a finger, has moved so far.
func hand(rel: Vector2) -> void:
	if story.held: story.turn_item(rel)
	elif story.job.on: story.job.move(rel, _grip())
	elif story.pad: story.pad.move(rel, _grip())
	else: player.look(rel)
## A telephone: no mouse to catch, bigger letters and menus, buttons for the fingers.
func with_fingers() -> void:
	if fingers: return
	Save.touch = true
	Engine.max_fps = 60                                       # a screen of 120 pictures a second only makes a telephone hot, and then slow
	get_window().content_scale_factor = 1.25
	fingers = Fingers.new()
	fingers.main = self
	add_child(fingers)
	_widen()
	Lang.changed.emit()
	if menu.visible: menu.show_page(menu.page)

## The hand is closed: left button, or E.
func _grip() -> bool: return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_action_pressed("use")
## No mouse at hand: the arrow keys turn things, write and work, and if he likes they are his eyes too.
func _arrows(dt: float) -> void:
	var d := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if story.held:                                             # on lines of its own: a one-line if inside would swallow every elif below
		if d != Vector2.ZERO: story.turn_item(d * 380.0 * dt)
	elif story.job.on:
		if d != Vector2.ZERO or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): story.job.keys(d, _grip(), dt)
	elif story.pad:
		if d != Vector2.ZERO: story.pad.move(d * 170.0 * dt, _grip(), true)
		else: story.pad.lift(_grip())
	elif Save.settings.arrows and not hud.choosing and not phone.mine: player.stick(d, dt)

func _unhandled_input(e: InputEvent) -> void:
	if not playing: return
	if e.is_action_pressed("ui_cancel"):
		if get_tree().paused: menu.back()
		elif phone.mine: phone.put_away()
		else: pause(true)
		get_viewport().set_input_as_handled()
		return
	if get_tree().paused: return
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	var ok: bool = e.is_action_pressed("use") or click
	var is_ := func(a: String, b: String) -> int: return int(e.is_action_pressed(a) or e.is_action_pressed(b))
	var d := Vector2i(is_.call("right", "look_right") - is_.call("left", "look_left"), is_.call("back", "look_down") - is_.call("fwd", "look_up"))
	if hud.choosing:
		if e is InputEventKey and e.pressed and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_3: hud.take(e.physical_keycode - KEY_1)
		elif d.y != 0: hud.move_pick(d.y)
		elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: hud.move_pick(-1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		elif ok: hud.take(hud._pick)
		return
	if phone.mine and (d != Vector2i.ZERO or ok): phone.key(d, ok)
	elif (story.speaking or story.filming) and (e.is_action_pressed("skip") or ok): story.skip()
	elif story.held:
		if ok or e.is_action_pressed("skip"): story.close_item()
		elif e is InputEventKey and e.pressed and e.physical_keycode in [KEY_W, KEY_S]: story.near_item(1 if e.physical_keycode == KEY_W else -1)
	elif story.job.on or story.pad: return                     # E is his hand now
	elif e.is_action_pressed("eyes"): story.lids.press()
	elif ok: use()
	elif e.is_action_pressed("torch") and not player.beast:
		player.torch.visible = not player.torch.visible
		Snd.sfx("phone_key")
	elif e.is_action_pressed("phone") and story.phone_free(): phone.toggle()

func use() -> void:
	if story.wants("answer"):
		story.used("answer")
		return
	var e := player.target
	if e.is_empty():
		_left = 0.0
		return
	if e.has("id"):
		story.used(e.id)
		return
	match e.get("act", ""):
		"light":
			room.toggle_tube()
			Snd.sfx("switch", e.center)
			if room.tube_on and Mood.night > 0.2: Snd.sfx("tube_flicker", room.tube.position)
		"climb": Snd.sfx("bed_creak")
		"door":
			if not e.has("busy"): Snd.sfx("door_creak", e.body.global_position)
			room.swing(e)
			return
		_: Snd.sfx(e.get("sound", "pick_up"), e.center, -4)
	say(e)

## Drops on the eyes, the warmth of tea, one heartbeat: short effects of the picture itself.
func _flash(k: String, v: float, seconds: float) -> void:
	if _flashes.has(k): _flashes[k].kill()
	_flashes[k] = create_tween()
	_flashes[k].tween_method(func(x: float): screen.set_shader_parameter(k, x), v, 0.0, seconds)
func wet(v: float) -> void: _flash("drops", v, 2.2)
func warm() -> void: _flash("warmth", 1.0, 3.0)
func pulse(v: float) -> void: _flash("beat", v, 0.7)

func _verb(t: Dictionary) -> String:
	if t.has("verb"): return t.verb
	match t.get("act", ""):
		"light": return "use"
		"door": return "close" if t.open != (t.nodes[0] in ["door_204", "wash_door"]) else "open"
	return "look"

func say(e: Dictionary) -> void:           ## the short text of a thing he looks at
	looked = e
	hud.who.text = ""
	hud.caption.text = Lang.pick(e.text)
	_left = 2.2 + hud.caption.text.length() * 0.055

## Settings, "Show frame rate": pictures a second, the slowest of them, and in the browser the picture level.
var _count: Label
var _ticks := [0, 0.0, 0.0]
func _speed(dt: float) -> void:
	if not Save.settings.fps:
		if _count: _count.visible = false
		return
	if _count == null:
		_count = Label.new()
		_count.z_index = 5
		_count.position = Vector2(10, 6)
		_count.mouse_filter = MOUSE_FILTER_IGNORE
		_count.add_theme_font_size_override("font_size", 19)
		_count.add_theme_constant_override("outline_size", 6)
		_count.add_theme_color_override("font_outline_color", Color.BLACK)
		add_child(_count)
	_count.visible = true
	_ticks = [_ticks[0] + 1, _ticks[1] + dt, maxf(_ticks[2], dt)]
	if _ticks[1] < 0.5: return
	var demo := get_node_or_null("WebDemo") as WebDemo
	_count.text = "%d FPS  (%d ms)%s" % [roundi(_ticks[0] / _ticks[1]), roundi(_ticks[2] * 1000.0), "  L%d" % demo.less if demo else ""]
	_ticks = [0, 0.0, 0.0]
func _process(dt: float) -> void:
	_speed(dt)
	trail.render_target_update_mode = SubViewport.UPDATE_ALWAYS if Mood.trip > 0.12 else SubViewport.UPDATE_DISABLED
	if body:
		body.global_position = player.global_position
		body.rotation.y = player.rotation.y + PI
		if player.seat != Vector3.INF:
			body.pose = "sit"
			body.position.y -= 0.42
		else: body.pose = "walk" if player.velocity.length() > 0.4 else "stand"
		body.watch_at = player.cam.global_position - player.cam.global_basis.z * 3.0
	if not playing or get_tree().paused: return
	_arrows(dt)
	if _left > 0.0: _left -= dt
	elif not looked.is_empty():
		looked = {}
		if not story.speaking: hud.caption.text = ""
	if story.speaking: looked = {}
	var t := player.target
	var quiet: bool = story.speaking or story.busy or hud.choosing or story.held != null or phone.up or not looked.is_empty() or player.still or story.hunt.dying or story.lids.shut and not story.lids.touch
	hud.prompt.text = ("" if story.speaking or story.verb == "-" else Lang.ui(story.verb) if story.verb != "" else Lang.ui("answer" if phone.lcd.mode == "ring" else "dial")) if story.wants("answer") else ("" if t.is_empty() or quiet else ("" if Save.touch else "[E]  ") + "%s: %s" % [Lang.ui(_verb(t)), Lang.pick(t.name)])
	hud.dot.visible = not quiet and hud.shade.color.a < 0.5 and player.cam.current
	if hud.prompt.text == "" and not quiet and player.seat != Vector3.INF and player.can_rise and not player.frozen: hud.prompt.text = Lang.ui("down")
	_sparks()

## Small marks over things the story wants, only from near.
func _sparks() -> void:
	var c := hud.sparks
	var want := []
	if room and not story.busy and not story.speaking and player.cam.current and not (story.lids.shut and not story.lids.touch):
		for e in room.things:
			if not e.has("id"): continue
			var d: float = e.center.distance_to(player.cam.global_position)
			if d < 3.4 and not player.cam.is_position_behind(e.center): want.append([player.cam.unproject_position(e.center) / Vector2(view.size) * c.size, d])
	while c.get_child_count() < want.size():
		var r := ColorRect.new()
		r.mouse_filter = MOUSE_FILTER_IGNORE
		r.size = Vector2(7, 7)
		r.pivot_offset = Vector2(3.5, 3.5)
		r.rotation = PI / 4
		c.add_child(r)
	for i in c.get_child_count():
		var r: ColorRect = c.get_child(i)
		r.visible = i < want.size()
		if not r.visible: continue
		r.position = want[i][0] - Vector2(3.5, 3.5)
		r.color = Color(1.0, 0.82, 0.45, clampf((3.4 - want[i][1]) / 1.2, 0.0, 1.0) * (0.55 + 0.3 * sin(Time.get_ticks_msec() * 0.004)))

# ---------- pictures and speed ----------
const VIEWS := {"dorm": {                                  # x, eye height, z, turn, tilt
	"door": [0, 1.6, 3.75, 0, -5], "back": [0, 1.6, -2.6, 180, -4], "bunks": [0.5, 1.6, 0.6, 38, -8], "desk": [0.6, 1.5, 0.9, -110, -14], "kitchen": [-0.35, 1.5, 1.6, 135, -20], "table": [0.9, 1.6, -1.8, 140, -24], "tuan": [0.6, 1.7, -2.2, -110, -6], "mybed": [-0.8, 1.75, -2.4, 60, -10],
	"corridor": [-0.6, 1.6, 5.35, 90, -2], "corridor2": [-11.6, 1.6, 5.3, -90, -2], "corridor3": [2.0, 1.6, 5.2, -84, -4], "out": [1.6, 1.6, 5.7, 200, -8], "n203": [-5.2, 1.6, 3.7, 0, -10], "n203b": [-4.6, 1.6, -2.9, 165, -8],
	"peek202": [-8.45, 1.6, 4.75, 12, -8], "peek205": [7.0, 1.6, 4.75, 12, -8], "wash": [11.9, 1.6, 4.9, -48, -10], "wmirror": [14.6, 1.6, 5.2, -92, 0], "wc": [13.4, 1.6, 2.4, 12, -20], "pan": [12.5, 1.6, 0.9, 0, -50], "tank": [13.6, 1.6, 2.6, -120, -16],
	"stairs": [9.6, 1.6, 5.8, 0, -8], "stairs_down": [10.37, 1.6, 4.0, 0, -36], "landing": [9.5, 3.3, -0.4, 180, -24], "ground": [9.5, -1.8, 5.7, 90, -4], "guard": [7.05, -1.85, 5.3, 8, -8], "yard": [6.0, -2.1, 17.2, 8, 14], "yard2": [-1.0, -2.1, 15.0, -40, 10], "third": [7.0, 5.0, 5.2, 90, -2], "top": [-1.95, 2.15, -2.65, -120, -14],
	"fan": [-0.25, 1.45, -2.95, 22, -32], "fan2": [-0.28, 0.78, -2.41, 16, -2], "fan3": [0.25, 0.8, -3.0, 87, -4], "fan4": [-0.16, 1.6, -2.1, 14, -38], "flask": [0.1, 1.35, -3.05, -10, -30], "cup": [1.6, 1.55, 0.24, -90, -2], "mu": [1.5, 1.55, 0.88, -90, 0], "pao": [-1.25, 1.55, 1.42, 90, -2], "vn": [-1.35, 1.55, 0.47, 90, -2], "band": [-0.9, 1.55, 3.0, 180, 0], "tin": [0.75, 1.4, -0.75, 80, -38], "hongha": [1.5, 1.5, 0.45, -90, -50], "bike": [4.0, -2.1, 8.2, 0, -30],
	"yc1": [-13.2, -2.1, 7.0, -150, 4], "yc2": [-13.2, -2.1, 11.2, 60, 4], "yc3": [16.8, -2.1, 11.2, -60, 4], "yc4": [16.8, -2.1, 7.0, 150, 4], "yc5": [-13.2, -2.1, 11.2, 0, 8], "yc6": [16.8, -2.1, 11.2, 0, 8], "yc7": [16.8, -2.1, 7.0, 20, 0], "yc8": [2, -2.1, 11.2, 180, 6], "sh1": [9.5, -1.8, 5.2, 0, 0], "sh2": [8.1, -1.8, -0.6, -120, 10], "sh3": [9.5, 5.0, 5.6, 0, 10], "sh4": [10.9, 1.6, 5.9, 45, 25]},
	"lane": {"go": [0, 1.6, -2, 0, -4], "wall": [0.6, 1.6, -9, 60, -4], "gate": [0, 1.6, -11, 62, -4], "back": [0, 1.6, -20, 180, -4], "ground": [0, 1.6, -30, 0, -40], "nb": [-0.4, 1.6, -7.6, -30, -10], "kitchen": [0, 1.6, -33.5, 0, -2], "mum": [0.25, 1.6, -41.0, 4, -12], "table": [0, 1.6, -40.6, 0, -34], "doorway": [0, 1.6, -42.0, 180, -4], "march": [0, 1.6, -20, 180, -4]},
	"school": {"gate": [-0.4, 1.6, 3.6, 0, 0], "stall": [2.6, 1.6, -3.4, -50, -8], "tea": [4.2, 1.2, -4.6, -45, -14], "yard": [-1, 1.6, -9, 20, 2], "back": [0, 1.6, -15, 180, 2], "shed": [4, 1.6, -13, -60, 0], "class": [-2.0, 1.6, -17.0, 0, 6], "board": [-5.0, 1.6, -12.6, 40, -2],
		"c1": [-14.2, 1.6, 3.7, -35, 4], "c2": [14.2, 1.6, 3.7, 35, 4], "c3": [-14.2, 1.6, -19.8, -140, 6], "c4": [14.2, 1.6, -19.8, 140, 6], "gapl": [-9.8, 1.6, -17.0, 50, 4], "gapr": [9.8, 1.6, -17.0, -50, 4], "street": [-0.4, 1.6, 1.5, 180, 2], "street2": [6.0, 1.6, 3.9, 200, 6], "left": [0, 1.6, -8, 90, 6], "right": [0, 1.6, -8, -90, 6], "roof": [-3, 1.6, -9, 0, 32],
		"arcade": [-10.4, 1.76, -20.0, -90, 0], "arcade2": [10.4, 1.76, -20.0, 90, 0], "ajar": [-2.0, 1.76, -19.4, 0, -4], "bars": [5.0, 1.76, -20.45, 0, -6], "bars2": [-6.0, 1.76, -20.45, 0, -6], "hall": [-2.1, 1.76, -21.5, 0, -2], "hall_l": [-1.3, 1.76, -21.5, 45, -4], "hall_r": [-2.9, 1.76, -21.5, -45, -4], "hall_up": [-2.1, 1.76, -21.6, 0, 40], "hall_out": [-2.1, 1.76, -23.8, 180, 0], "hall_down": [-2.1, 1.76, -21.4, 0, -55]},
	"classroom": {"in": [2.95, 1.6, -7.4, 130, -6], "seat": [1.05, 1.22, -2.15, 8, 2], "rear": [0, 1.7, -0.2, 0, -4], "board": [1.55, 1.75, -7.5, 0, -2], "chart": [-1.0, 1.4, -4.6, 20, 4], "book": [1.05, 1.22, -2.20, 0, -36], "window": [1.6, 1.6, -5.4, 80, -4],
		"k1": [-3.2, 1.6, 0.8, -40, 0], "k2": [3.2, 1.6, 0.8, 40, 0], "k3": [-3.2, 1.6, -7.2, -140, -2], "k4": [3.2, 1.6, -7.2, 140, -2], "exit": [2.6, 1.6, -7.3, -100, 0], "win0": [-3.1, 1.6, -0.6, 90, -4], "win0d": [-3.1, 1.6, -0.6, 70, -35], "win1": [-3.1, 1.6, -3.2, 60, 4], "win2": [-3.1, 1.6, -5.8, 120, 4], "win2d": [-3.1, 1.6, -5.8, 90, -40], "win1u": [-3.1, 1.6, -3.2, 90, 35], "rwin": [3.0, 1.6, -5.6, -90, -4], "rwin2": [3.0, 1.6, -2.2, -50, 0], "rwin3": [3.0, 1.6, -5.4, -130, -25], "rwinu": [3.0, 1.6, -2.2, -100, 25], "up": [0, 1.6, -3, 0, 60], "aback": [0, 1.75, -7.6, 180, -6]},
	"station": {"in": [1.0, 1.6, 1.8, 0, -1], "hall": [-4.4, 1.6, -3.8, 90, 0], "window": [-7.4, 1.6, -4.2, 90, -2], "watch": [-3.0, 1.6, -0.9, 20, -20], "bread": [3.6, 1.6, 0.4, -28, -14], "coaches": [0.6, 1.6, -6.6, -28, 0], "coach": [2.8, 1.6, -8.6, -34, 2], "wide": [7.5, 2.2, 1.5, 45, -4], "s1": [11.0, 1.6, 2.6, 50, 4], "s2": [-12.4, 1.6, 2.6, -40, 4], "s3": [-12.4, 1.6, -12.0, -130, 4], "s4": [11.0, 1.6, -12.0, 130, 4], "s5": [0, 1.6, -11.0, 180, 6], "s6": [0, 1.6, -11.0, 0, 6], "s7": [-10, 1.6, -5, 90, 8], "s8": [9.5, 1.6, -5, -90, 8], "s9": [1, 1.6, 1.8, 180, 0], "s10": [-6, 1.6, -11, 60, 6], "s11": [6, 1.6, -11, -40, 6], "s12": [0, 1.6, -4, 0, 45]},
	"bus": {"seat": [-0.45, 1.24, -0.50, 0, -4], "hen": [-0.45, 1.24, -0.50, -70, -20], "aisle": [0, 1.6, -1.4, 0, -6], "front": [0, 1.6, -5.4, 0, -6], "side": [-0.45, 1.24, -0.50, 75, 4], "back": [0, 1.6, -5.8, 180, -8], "paper": [0, 1.6, -4.3, 50, -40]}}
## --shots=folder,place,view+view,night+night[,script line]
func _shots(arg: String) -> void:
	var p := arg.split(",")
	hud.fade(0, 0)
	menu.visible = false
	open(p[1])
	if p[1] == "bus": room.hang_mirror(player.cam)
	if p[1] == "dorm": Mirror.make(room, player.cam, Vector3(16.265, 1.60, 5.30), -PI / 2, 0.66, 0.46)
	if p[1] == "lane":
		room.neighbour(10.0, 1.0)
		if "kitchen" in p[2] or "mum" in p[2] or "doorway" in p[2]: room.come_home()
		if "march" in p[2]:
			room.march.visible = true
			room.march.position.z = -15.5
	player.set_physics_process(false)
	var spots: Dictionary = VIEWS[p[1]] if VIEWS.has(p[1]) else room.views() if room.has_method("views") else room.get_script().get_script_constant_map().VIEWS
	for n in p[3].split("+"):
		Mood.night = float(n)
		if p.size() > 4: Mood.trip = float(p[4])
		if room.has_method("shot"): room.shot(float(n))
		if p[1] == "lane":
			room.tide = 0.5 * Mood.trip
			room.dusk = 1.0 - Mood.night
		for k in (p[2].split("+") if p[2] != "all" else spots.keys()):
			var c: Array = spots[k]
			player.position = Vector3(c[0], c[1] - 1.6, c[2])
			player.cam.position.y = 1.6
			player.rotation.y = deg_to_rad(c[3])
			player.cam.rotation.x = deg_to_rad(c[4])
			player.reset_physics_interpolation()
			for i in 14: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%s_%s%s.png" % [p[0], p[1], k, n, "" if p.size() < 5 else "_t" + p[4]])
	get_tree().quit()

## --film=folder,3+9+15   the film at these seconds; 999 is the menu wall
func _film_shots(arg: String) -> void:
	menu.visible = false
	hud.visible = true
	var f: Film = open("film")
	f.hud = hud
	f.screen = screen
	fine(true)
	f.cam.make_current()
	Mood.night = 0.0
	hud.fade(0, 0)
	for n in Film.SETS: f._build(n)
	for q in arg.get_slice(",", 1).split("+"):
		if float(q) > 900.0:
			f.t = -1.0
			clean()
			f.menu_view()
			hud.fade(0, 0)
			menu.home()
		else: f.t = maxf(0.0, float(q) - 0.9)
		for i in 300:
			await get_tree().process_frame
			if (i > 60) if not is_instance_valid(f) or f.t < 0.0 else f.t >= float(q): break
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/film_%05.1f.png" % [arg.get_slice(",", 0), float(q)])
	get_tree().quit()

func _bench() -> void:
	menu.visible = false
	hud.fade(0, 0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	player.set_physics_process(false)
	for q in [["dorm", Vector3(0, 0, 2.6), 0.0], ["dorm", Vector3(9.5, -3.7, 14.5), 0.42], ["lane", Vector3(0, 0, -20), 1.0], ["school", Vector3(0, 0, -4), 0.0], ["classroom", Vector3(0, 0, -1), 0.0], ["station", Vector3(0, 0, 0), 0.1], ["bus", Vector3(0, 0, -1), 0.5], ["junction", Vector3(-1, 0, -5), 0.05], ["field", Vector3(20, 1, 0), 0.5], ["village", Vector3(0, 0, -20), 0.9], ["house", Vector3(0, 0.15, -2), 0.95], ["tent", Vector3(0, 0, -6), 0.9], ["tent", Vector3(0, 0, -19), 0.9], ["burrow", Vector3(0, 0, -1), 0.5], ["drain", Vector3(0, 0, -2), 0.8]]:
		open(q[0])
		if q[0] == "bus": room.hang_mirror(player.cam)
		player.position = q[1]
		Mood.night = q[2]
		for i in 40: await get_tree().process_frame
		var t := Time.get_ticks_usec()
		var worst := 0
		for i in 400:
			player.rotation.y = i * TAU / 400.0
			var a := Time.get_ticks_usec()
			await get_tree().process_frame
			if i > 60: worst = maxi(worst, Time.get_ticks_usec() - a)
		print("%s night %.2f: %.0f fps, slowest frame %.1f ms, %d draw calls" % [q[0], q[2], 400e6 / (Time.get_ticks_usec() - t), worst / 1000.0, RenderingServer.viewport_get_render_info(view.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)])
	get_tree().quit()
