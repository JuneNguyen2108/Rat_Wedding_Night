extends Node3D
## M1 look test. Command-line options (after `--`):
##   --preset=low|medium|high|ultra   --weather=clear|rain|storm|fog   --moon=normal|blood
##   --cam=wide|mouse|fence           --strike=N  (lightning at frame N, for screenshots)
##   --bench=SECONDS                   (print average / worst frame time, then quit)

var _frame := 0
var _strike_at := -1
var _bench := 0.0
var _times: Array[float] = []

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
