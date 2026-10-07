extends Screen
## First boot: run the menu scene on High for a few seconds and pick the preset that fits this PC (UI-1, TEC-1).
## High at >= 100 fps -> High; >= 55 fps -> Medium; slower -> Low. Ultra is never picked automatically.

const WARMUP := 1.0
const MEASURE := 4.0

var _t := 0.0
var _frames := 0
var _label: Label
var _done := false

func build() -> void:
	var v := centered_panel(640)
	_label = title(v, tr("BENCH_TITLE"), 28, UITheme.PAPER)
	Quality.set_preset(Quality.HIGH)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)   # V-Sync would cap the result at the screen rate

func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	if _t > WARMUP:
		_frames += 1
	if _t > WARMUP + MEASURE:
		_done = true
		var fps := _frames / MEASURE
		var preset := Quality.HIGH if fps >= 100.0 else (Quality.MEDIUM if fps >= 55.0 else Quality.LOW)
		Settings.set_value("graphics/preset", preset)
		Settings.set_value("general/benchmark_done", true)
		Settings.set_value("graphics/vsync", Settings.get_value("graphics/vsync"))           # restore V-Sync
		_label.text = tr("BENCH_DONE") % tr("PRESET_" + Quality.NAMES[preset].to_upper())
		print("benchmark: %.0f fps on High -> %s" % [fps, Quality.NAMES[preset]])
		await get_tree().create_timer(2.0).timeout
		game.after_benchmark()

func back() -> void:
	pass
