class_name Phone extends Node3D
## Dũng's phone, held in the hand. Calls belong to the story; messages, the snake game and the torch are his.
const TEXTS := [["Hai", "May mo gi ma 3h sang nhan tin 'dung ve' cho tao the?", "Why did you text me 'dont go' at 3 am?"], ["Hanh", "Mai hoc bu nhe. Nho mang de cuong!", "Make-up class tomorrow. Bring the outline!"], ["Long", "Mua ho tao 2 goi mi. Tien tra sau.", "Get me 2 noodle packs. Pay u later."], ["888", "TK con 4.444d. Hay nap them tien.", "Balance 4.444d. Please top up."]]
var lcd := Lcd.new()
var up := false
var mine := false                    ## he took it out himself, so he may put it away
var _view := SubViewport.new()
var _light := OmniLight3D.new()
var _where := "root"
var player: Player
signal answered

func _ready() -> void:
	_view.size = Vector2i(96, 84)
	_view.disable_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	_view.add_child(lcd)
	var body := Items.make("phone")
	add_child(body)
	var glass := Items.make("phone_screen")
	add_child(glass)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = _view.get_texture()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.disable_fog = true
	(glass as MeshInstance3D).set_surface_override_material(0, m)
	var arm := Items.make("phone_hand")
	add_child(arm)
	for n in [body, glass, arm]: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_light.light_color = Color(1.0, 0.92, 0.80)
	_light.light_energy = 0.12
	_light.omni_range = 0.7
	_light.position = Vector3(0, 0, 0.12)
	add_child(_light)
	position = Vector3(0.0, -0.34, -0.20)
	rotation_degrees = Vector3(-8, -9, -4)
	visible = false
	lcd.ate.connect(func(): Snd.sfx("snake_eat"))
	lcd.crashed.connect(func(): Snd.sfx("snake_over"))

func raise(on: bool) -> void:
	up = on
	if on: visible = true
	if _slide: _slide.kill()
	_slide = create_tween().set_trans(Tween.TRANS_SINE)
	var t := _slide
	t.tween_property(self, "position", Vector3(0.042, -0.026, -0.185) if on else Vector3(0.0, -0.34, -0.20), 0.35)
	if not on: t.tween_callback(func(): visible = up)

func menu() -> void:
	_where = "root"
	lcd.mode = "menu"
	lcd.pick = 0
	lcd.rows = ["Tin nhan (4)", "Ran san moi", "Den pin", "Tat"] if Lang.code == "vi" else ["Inbox (4)", "Snake", "Torch", "Close"]

func toggle() -> void:
	if up:
		if mine: put_away()
		return
	mine = true
	Snd.sfx("phone_key")
	raise(true)
	menu()
	player.frozen = true

func reset() -> void:
	if _slide: _slide.kill()
	mine = false
	up = false
	visible = false
	lcd.mode = "idle"
	position = Vector3(0.0, -0.34, -0.20)
var _slide: Tween
func put_away() -> void:
	mine = false
	lcd.mode = "idle"
	raise(false)
	player.frozen = false

func key(d: Vector2i, ok: bool) -> void:          ## arrows and E while he plays with it
	if not mine: return
	if lcd.mode == "snake":
		if lcd.dead and ok: menu()
		else: lcd.steer(d)
		return
	if lcd.mode == "text":
		if ok or d.x < 0: _inbox()
		return
	if d.y != 0:
		lcd.pick = wrapi(lcd.pick + d.y, 0, lcd.rows.size())
		Snd.sfx("phone_key")
	if d.x < 0 and _where == "inbox": menu()
	if not ok: return
	Snd.sfx("phone_key")
	if _where == "inbox":
		lcd.mode = "text"
		var x: Array = TEXTS[lcd.pick]
		lcd.body = x[0] + ":\n" + (x[1] if Lang.code == "vi" else x[2])
		return
	match lcd.pick:
		0: _inbox()
		1: lcd.start_snake()
		2:
			player.torch.visible = not player.torch.visible
			put_away()
		3: put_away()

func _inbox() -> void:
	_where = "inbox"
	lcd.mode = "menu"
	lcd.pick = 0
	lcd.rows = TEXTS.map(func(x): return x[0])
