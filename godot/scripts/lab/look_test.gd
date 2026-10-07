extends Node3D
## M1 look test. Command-line options (after `--`):
##   --preset=low|medium|high|ultra   --weather=clear|rain|storm|fog   --moon=normal|blood
##   --cam=wide|mouse|fence           --strike=N  (lightning at frame N, for screenshots)
##   --bench=SECONDS                   (print average / worst frame time, then quit)

var _frame := 0
var _strike_at := -1
var _bench := 0.0
var _times: Array[float] = []
var _label: Label

func _ready() -> void:
	var cam := "wide"
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		if a.begins_with("--cam="):
			cam = v
		elif a.begins_with("--strike="):
			_strike_at = int(v)
		elif a.begins_with("--bench="):
			_bench = float(v)
	print("CC0 materials applied: ", CC0Materials.apply(self), " · light fixtures fixed: ", LightFixtures.fix(self))
	var c := get_node_or_null("Cameras/" + cam.capitalize()) as Camera3D
	if c:
		c.current = true
	if get_tree().get_first_node_in_group("game"):            # used as the main menu background
		set_process_unhandled_input(false)
		_label = Label.new()
	elif _bench <= 0.0 and not OS.has_feature("movie"):
		var layer := CanvasLayer.new()
		layer.layer = 60
		_label = Label.new()
		_label.position = Vector2(14, 10)
		_label.add_theme_color_override("font_outline_color", Color.BLACK)
		_label.add_theme_constant_override("outline_size", 6)
		_label.text = "[1-4 preset · W weather · B blood moon · L lightning · C camera]"
		layer.add_child(_label)
		add_child(layer)
	else:
		_label = Label.new()

## Keys for trying it by hand (F6 in the editor):
## 1-4 preset · W weather (clear → rain → storm → fog) · B Blood Moon on/off · L lightning now · C next camera
func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	match e.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4:
			Quality.set_preset(e.keycode - KEY_1)
		KEY_W:
			Night.set_weather((Night.weather + 1) % Night.Weather.size())
		KEY_B:
			Night.set_moon(Night.Moon.NORMAL if Night.moon == Night.Moon.BLOOD else Night.Moon.BLOOD)
		KEY_L:
			($SkyRig as SkyRig).strike()
		KEY_C:
			var cams := $Cameras.get_children()
			var i := cams.find(get_viewport().get_camera_3d())
			(cams[(i + 1) % cams.size()] as Camera3D).current = true
	_label.text = "%s · %s · %s moon   [1-4 preset · W weather · B blood moon · L lightning · C camera]" % [
		Quality.NAMES[Quality.preset], Night.Weather.keys()[Night.weather], Night.Moon.keys()[Night.moon]]

func _process(delta: float) -> void:
	_frame += 1
	if _frame == _strike_at:
		($SkyRig as SkyRig).strike()
	if _bench > 0.0 and _frame > 30:
		_times.append(delta)
		if _times.size() >= int(_bench * 60.0):
			_times.sort()
			var avg := 0.0
			for t in _times:
				avg += t
			avg /= _times.size()
			print("BENCH preset=%s weather=%s moon=%s  avg %.1f ms (%.0f fps)  1%% worst %.1f ms" % [
				Quality.NAMES[Quality.preset], Night.Weather.keys()[Night.weather], Night.Moon.keys()[Night.moon],
				avg * 1000.0, 1.0 / avg, _times[int(_times.size() * 0.99)] * 1000.0])
			get_tree().quit()
