class_name HUD
extends Control
## In-game HUD (UI-4), minimal: health and stamina bars appear only when they change, the hidden/seen eye, the
## interaction prompt, the objective line, noise rings (Easy/Medium), damage flash and a "Saved" note.

const BAR := Vector2(200, 6)

var player: Node
var _hp := 1.0
var _st := 1.0
var _exhausted := false
var _bars_alpha := 0.0
var _bars_timer := 0.0
var _eye_open := 1.0
var _visibility := 1.0
var _rings: Array = []            # [radius_px, age]
var _flash := 0.0
var _prompt: Label
var _objective: Label
var _toast: Label
var _hint: Label
var _sub: Label                      ## subtitles: who is speaking and what they say
var _tip: Label                      ## tutorial hints
var _say_queue: Array = []
var _say_left := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UITheme.get_theme()
	_prompt = _label(22, HORIZONTAL_ALIGNMENT_CENTER)
	_objective = _label(20, HORIZONTAL_ALIGNMENT_LEFT)
	_objective.modulate.a = 0.0
	_toast = _label(18, HORIZONTAL_ALIGNMENT_RIGHT)
	_toast.modulate.a = 0.0
	_hint = _label(15, HORIZONTAL_ALIGNMENT_RIGHT)
	_hint.modulate = Color(1, 1, 1, 0.55)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_sub = _label(24, HORIZONTAL_ALIGNMENT_CENTER)
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub.add_theme_constant_override("outline_size", 8)
	_tip = _label(19, HORIZONTAL_ALIGNMENT_LEFT)
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip.add_theme_color_override("font_color", UITheme.GOLD)
	_tip.modulate.a = 0.0
	_layout()
	SaveGame.saved.connect(func(_s): toast(tr("HUD_SAVED")))

func _label(size: int, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.horizontal_alignment = align
	add_child(l)
	return l

## Fixed boxes from the window size (labels never grow off screen).
func _layout() -> void:
	var vp := get_viewport_rect().size
	_prompt.position = Vector2(vp.x / 2.0 - 300, vp.y - 180)
	_prompt.size = Vector2(600, 32)
	_objective.position = Vector2(36, 26)
	_objective.size = Vector2(vp.x * 0.6, 30)
	_toast.position = Vector2(vp.x - 336, 26)
	_toast.size = Vector2(300, 30)
	_hint.position = Vector2(vp.x - 736, vp.y - 40)
	_hint.size = Vector2(700, 24)
	if _sub:
		_sub.position = Vector2(vp.x * 0.15, vp.y - 140)
		_sub.size = Vector2(vp.x * 0.7, 60)
		_tip.position = Vector2(36, vp.y - 150)
		_tip.size = Vector2(minf(520, vp.x * 0.4), 60)

## Subtitles: [[speaker_key, line_key], ...] shown one after another (time depends on length). Accessibility: size, on/off.
func say(seq: Array) -> void:
	_say_queue = seq.duplicate()
	_say_left = 0.0

## A tutorial hint near the bars, with key names filled in.
func show_hint(key: String) -> void:
	_tip.text = _keys(tr(key))
	var tw := create_tween()
	tw.tween_property(_tip, "modulate:a", 1.0, 0.4)
	tw.tween_interval(6.0)
	tw.tween_property(_tip, "modulate:a", 0.0, 1.0)

func _update_subtitles(delta: float) -> void:
	_say_left -= delta
	if _say_left > 0.0:
		return
	if _say_queue.is_empty():
		_sub.text = ""
		return
	var line: Array = _say_queue.pop_front()
	var text := tr(line[1])
	_sub.add_theme_font_size_override("font_size", int(24 * float(Settings.get_value("access/subtitle_size"))))
	_sub.text = ("%s: %s" % [tr(line[0]), text]) if Settings.get_value("access/subtitles") else ""
	_say_left = 2.2 + text.length() * 0.055

func bind(p: Node) -> void:
	player = p
	p.health_changed.connect(func(v, m): _hp = v / m; _show_bars())
	p.stamina_changed.connect(_on_stamina)
	p.prompt_changed.connect(func(t): _prompt.text = _keys(t))
	p.noise_made.connect(func(r):
		if Difficulty.value("hud_noise_rings"):
			_rings.append([clampf(r * 34.0, 10.0, 180.0), 0.0]))
	p.damaged.connect(func(_a, _k): _flash = 1.0; _show_bars())
	p.hidden_changed.connect(func(_h): _show_bars())
	p.marked.connect(func(): toast(tr("HUD_MARKED")))
	if not Night.gaze_warning.is_connected(_on_gaze_warning):
		Night.gaze_warning.connect(_on_gaze_warning)

func _on_gaze_warning(_s: float) -> void:
	if visible:
		toast(tr("HUD_GAZE"))

func set_objective(t: String, hint := "") -> void:
	_objective.text = t
	_hint.text = hint
	var tw := create_tween()
	_objective.modulate.a = 0.0
	tw.tween_property(_objective, "modulate:a", 1.0, 0.8)
	if not Difficulty.value("hud_objective_marker"):
		tw.tween_interval(7.0)
		tw.tween_property(_objective, "modulate:a", 0.0, 1.5)

func toast(t: String) -> void:
	_toast.text = t
	var tw := create_tween()
	tw.tween_property(_toast, "modulate:a", 1.0, 0.3)
	tw.tween_interval(1.5)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.8)

func _keys(t: String) -> String:
	for action in Controls.DEFAULTS:
		t = t.replace("{%s}" % action, Controls.key_name(action))
	return t

func _on_stamina(v: float, m: float, exhausted: bool) -> void:
	var s := v / m
	if absf(s - _st) > 0.002 or exhausted != _exhausted:
		_show_bars()
	_st = s
	_exhausted = exhausted

func _show_bars() -> void:
	_bars_timer = 2.5

func _process(delta: float) -> void:
	_update_subtitles(delta)
	_bars_timer -= delta
	var want := 1.0 if (_bars_timer > 0.0 or _hp < 0.999) else 0.0
	_bars_alpha = move_toward(_bars_alpha, want, delta * 2.5)
	if player and is_instance_valid(player):
		_visibility = player.visibility
		_eye_open = move_toward(_eye_open, 0.0 if player.hidden else 1.0, delta * 4.0)
	for r in _rings:
		r[1] += delta
	_rings = _rings.filter(func(r): return r[1] < 0.7)
	_flash = maxf(0.0, _flash - delta * 2.0)
	queue_redraw()

func _draw() -> void:
	var vp := get_viewport_rect().size
	# damage flash: red at the screen edges
	if _flash > 0.0:
		for i in 6:
			var w := 40.0 + i * 25.0
			var c := Color(0.6, 0.0, 0.0, _flash * 0.09)
			draw_rect(Rect2(0, 0, w, vp.y), c)
			draw_rect(Rect2(vp.x - w, 0, w, vp.y), c)
			draw_rect(Rect2(0, 0, vp.x, w * 0.6), c)
			draw_rect(Rect2(0, vp.y - w * 0.6, vp.x, w * 0.6), c)
	# crosshair dot
	draw_circle(vp / 2.0, 1.6, Color(UITheme.PAPER, 0.5))
	# noise rings around the bottom centre
	for r in _rings:
		var t: float = r[1] / 0.7
		draw_arc(Vector2(vp.x / 2.0, vp.y - 70), r[0] * (0.4 + t * 0.6), 0, TAU, 48, Color(UITheme.PAPER, 0.5 * (1.0 - t)), 2.0)
	if Difficulty.value("hud_minimal") and _bars_alpha <= 0.0:
		return
	# bars
	var a := _bars_alpha
	var origin := Vector2(36, vp.y - 46)
	draw_rect(Rect2(origin, BAR), Color(0, 0, 0, 0.5 * a))
	draw_rect(Rect2(origin, Vector2(BAR.x * _hp, BAR.y)), Color(UITheme.RED.lightened(0.15), a))
	var so := origin + Vector2(0, 12)
	draw_rect(Rect2(so, BAR), Color(0, 0, 0, 0.5 * a))
	var sc := Color(UITheme.LANTERN, a) if _exhausted else Color(UITheme.PAPER, 0.85 * a)
	draw_rect(Rect2(so, Vector2(BAR.x * _st, BAR.y)), sc)
	if _exhausted:
		draw_string(get_theme_default_font(), so + Vector2(BAR.x + 12, 7), tr("HUD_EXHAUSTED"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(UITheme.LANTERN, a))
	if Difficulty.value("hud_minimal"):
		return
	# eye: open = can be seen (brighter = more visible), closed line = hidden
	var e := Vector2(36 + 18, vp.y - 82)
	var bright := clampf(0.35 + _visibility * 0.3, 0.35, 1.0)
	var col := Color(UITheme.PAPER, bright)
	var h := 9.0 * _eye_open
	var pts := PackedVector2Array()
	for i in 17:
		var x := -18.0 + i * 36.0 / 16.0
		pts.append(e + Vector2(x, -h * (1.0 - pow(x / 18.0, 2))))
	for i in range(16, -1, -1):
		var x := -18.0 + i * 36.0 / 16.0
		pts.append(e + Vector2(x, h * (1.0 - pow(x / 18.0, 2))))
	draw_polyline(pts, col, 2.0, true)
	if _eye_open > 0.2:
		draw_circle(e, 4.0 * _eye_open, col)
	else:
		draw_string(get_theme_default_font(), e + Vector2(28, 6), tr("HUD_HIDDEN"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(UITheme.PAPER, 0.7))
