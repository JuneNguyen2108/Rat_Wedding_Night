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
# the cat's eye (top centre, as in the web version): opens as the most attentive cat gets surer, red in a chase
var _detect := 0.0                   ## 0..1, smoothed
var _chase := false
var _alert_angle := 0.0              ## where that cat is, relative to the view (0 = ahead, PI = behind)
var _alert_seen := false             ## a cat is on to you and the arrow can point at it
var _cold := 0.0                     ## 0..1: a ghost is close (cold edges, static)
var _guide: Array[Vector3] = []     ## the way to the current objective (set by the chapter script)
var _guide_i := 0
var _demo := -1.0                    ## screenshots: -- --eye=0.6 | --eye=chase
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
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--eye="):
			_demo = 2.0 if a.ends_with("chase") else float(a.get_slice("=", 1))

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
	_update_attention(delta)
	var near := INF
	if player and is_instance_valid(player):
		for g in get_tree().get_nodes_in_group("ghosts"):
			near = minf(near, (g as Node3D).global_position.distance_to(player.global_position))
	_cold = move_toward(_cold, clampf(1.0 - (near - 0.6) / 3.0, 0.0, 1.0), delta * 1.5)
	queue_redraw()

## Which cat is most on to the mouse, how sure it is, and where it is.
func _update_attention(delta: float) -> void:
	var best := 0.0
	var chase := false
	var who: Node3D = null
	for c in get_tree().get_nodes_in_group("cats"):
		if not is_instance_valid(c) or c.get("state_name") == null:
			continue
		var st: String = c.state_name
		var a: float = c.awareness
		if st in ["Chase", "Attack"]:
			a = 1.0
			chase = true
		elif st in ["Investigate", "Search", "Suspicious"]:
			a = maxf(a, 0.35)                            # it heard something, or lost you: it is looking
		if a > best:
			best = a
			who = c
	if _demo >= 0.0:
		best = minf(_demo, 1.0)
		chase = _demo > 1.0
	_chase = chase
	_detect = move_toward(_detect, best, delta * (3.0 if best > _detect else 1.2))
	if _detect > 0.3 and _demo < 0.0 and not SaveGame.data.is_empty():     # first time: explain the eye
		var seen: Array = SaveGame.data.get("hints", [])
		if not "HINT_EYE" in seen:
			seen.append("HINT_EYE")
			SaveGame.data["hints"] = seen
			show_hint("HINT_EYE")
	_alert_seen = who != null and player != null and is_instance_valid(player) and player.get("cam") != null
	if _alert_seen:
		var cam: Camera3D = player.cam
		var local := cam.global_basis.inverse() * (who.global_position - cam.global_position)
		_alert_angle = atan2(local.x, -local.z)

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
	# a ghost near: the edges go cold and the picture breaks up a little
	if _cold > 0.01 and not Settings.get_value("access/reduce_flashes"):
		for i in 5:
			var w := 50.0 + i * 40.0
			var c := Color(0.55, 0.7, 0.85, _cold * 0.05)
			draw_rect(Rect2(0, 0, w, vp.y), c)
			draw_rect(Rect2(vp.x - w, 0, w, vp.y), c)
			draw_rect(Rect2(0, 0, vp.x, w * 0.5), c)
			draw_rect(Rect2(0, vp.y - w * 0.5, vp.x, w * 0.5), c)
		for i in int(14 * _cold):
			var y := randf() * vp.y
			draw_rect(Rect2(0, y, vp.x, randf_range(1.0, 3.0)), Color(0.8, 0.9, 1.0, randf() * 0.12 * _cold))
	# crosshair dot
	draw_circle(vp / 2.0, 1.6, Color(UITheme.PAPER, 0.5))
	# noise rings around the bottom centre
	for r in _rings:
		var t: float = r[1] / 0.7
		draw_arc(Vector2(vp.x / 2.0, vp.y - 70), r[0] * (0.4 + t * 0.6), 0, TAU, 48, Color(UITheme.PAPER, 0.5 * (1.0 - t)), 2.0)
	_draw_cat_eye(vp)
	_draw_guide(vp)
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

## The cat's eye: hidden while no cat is on to you; the lids open with the most attentive cat's certainty (amber,
## a slit pupil); in a chase it turns red and glows. On Easy/Medium a small arrow round it shows where that cat is.
## Hell (minimal HUD) shows it only in a chase.
func _draw_cat_eye(vp: Vector2) -> void:
	var open := 1.0 if _chase else clampf(_detect, 0.0, 1.0)
	if open < 0.03 or (Difficulty.value("hud_minimal") and not _chase):
		return
	var c := Vector2(vp.x / 2.0, 52.0)
	var w := 44.0
	var hh := 20.0
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012) if _chase else 0.0
	var iris := Color(0.86, 0.66, 0.16) if not _chase else Color(0.95, 0.16, 0.1)
	var rim := Color(UITheme.PAPER, 0.75) if not _chase else Color(1.0, 0.25, 0.2, 0.9)
	if _chase:                                           # glow
		for i in 4:
			draw_circle(c, 30.0 + i * 7.0 + pulse * 4.0, Color(0.8, 0.05, 0.05, 0.07))
	# almond outline (upper and lower curves) and the opening (the lids close from both sides)
	var outline := PackedVector2Array()
	var opening := PackedVector2Array()
	for i in 25:
		var x := -w + i * 2.0 * w / 24.0
		var y := hh * (1.0 - pow(x / w, 2))
		outline.append(c + Vector2(x, -y))
		opening.append(c + Vector2(x, -y * open))
	for i in range(24, -1, -1):
		var x := -w + i * 2.0 * w / 24.0
		var y := hh * (1.0 - pow(x / w, 2))
		outline.append(c + Vector2(x, y))
		opening.append(c + Vector2(x, y * open))
	draw_colored_polygon(outline, Color(0.04, 0.035, 0.03, 0.82))      # the closed lid
	if open > 0.08:
		draw_colored_polygon(opening, iris.darkened(0.25))
		draw_circle(c, hh * 0.95 * minf(1.0, open * 1.4), iris)
		var slit := lerpf(2.5, 6.0, 1.0 - open) if not _chase else 2.0 + pulse * 1.5
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -hh * open), c + Vector2(slit, 0), c + Vector2(0, hh * open),
			c + Vector2(-slit, 0)]), Color(0.02, 0.01, 0.01))
	outline.append(outline[0])
	draw_polyline(outline, rim, 2.0, true)
	# where that cat is
	if _alert_seen and Difficulty.value("hud_alert_arrows"):
		var dir := Vector2(sin(_alert_angle), -cos(_alert_angle))
		var tip := c + dir * 62.0
		var side := Vector2(-dir.y, dir.x)
		draw_colored_polygon(PackedVector2Array([tip, tip - dir * 12.0 + side * 7.0, tip - dir * 12.0 - side * 7.0]), rim)
	var mark := "!" if _chase else ("?" if open < 0.75 else "!?")
	draw_string(get_theme_default_font(), c + Vector2(w + 12, 9), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, rim)

## The way to go (playtest 2026-10-10: players stood in the square not knowing about the village gate). `points` is
## a route of places; the arrow points at the next one not yet reached and moves on as the mouse gets there.
func set_guide(points: Array) -> void:
	_guide.clear()
	for p in points:
		_guide.append(p if p is Vector3 else Vector3(p[0], 0.0, p[1]))
	_guide_i = 0

func _next_guide() -> Variant:
	if _guide.is_empty() or player == null or not is_instance_valid(player):
		return null
	var at: Vector3 = player.global_position
	# reached a point (or one further on, after a shortcut): move on
	for i in range(_guide.size() - 1, _guide_i - 1, -1):
		if Vector2(_guide[i].x - at.x, _guide[i].z - at.z).length() < 1.3:
			_guide_i = mini(i + 1, _guide.size() - 1) if i < _guide.size() - 1 else i
			break
	return _guide[_guide_i]

func _draw_guide(vp: Vector2) -> void:
	if not Settings.get_value("access/guide") or player == null or player.get("cam") == null:
		return
	var g: Variant = _next_guide()
	if g == null:
		return
	var cam: Camera3D = player.cam
	var to: Vector3 = (g as Vector3) - cam.global_position
	var dist := Vector2(to.x, to.z).length()
	if dist < 0.6 and _guide_i == _guide.size() - 1:
		return                                           # arrived
	var col := Color(UITheme.GOLD, 0.85)
	var local := cam.global_basis.inverse() * to
	# a marker on the place itself while it is in front
	if local.z < 0.0:
		var sp := cam.unproject_position((g as Vector3) + Vector3(0, 0.08, 0))
		if Rect2(Vector2.ZERO, vp).grow(-30).has_point(sp):
			var r := 7.0
			draw_colored_polygon(PackedVector2Array([sp + Vector2(0, -r), sp + Vector2(r, 0), sp + Vector2(0, r), sp + Vector2(-r, 0)]), Color(col, 0.55))
			draw_string(get_theme_default_font(), sp + Vector2(12, 6), "%d m" % roundi(dist), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, col)
	# the arrow (bottom centre): which way to turn
	var ang := atan2(local.x, -local.z)
	var c := Vector2(vp.x / 2.0, vp.y - 108.0)
	var dir := Vector2(sin(ang), -cos(ang))
	var side := Vector2(-dir.y, dir.x)
	var tip := c + dir * 16.0
	draw_colored_polygon(PackedVector2Array([tip, c - dir * 10.0 + side * 11.0, c - dir * 4.0, c - dir * 10.0 - side * 11.0]), col)
	draw_string(get_theme_default_font(), c + Vector2(-40, 34), "%d m" % roundi(dist), HORIZONTAL_ALIGNMENT_CENTER, 80, 14, Color(col, 0.7))
