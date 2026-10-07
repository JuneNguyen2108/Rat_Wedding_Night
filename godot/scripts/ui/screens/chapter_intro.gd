extends Screen
## "Chương 1 · Mùng 1" title card before a chapter (cut-scene panels come later, ART-4). Any key continues.

var chapter := 1
var _ready_for_key := false

func build() -> void:
	var bg := ColorRect.new()
	bg.color = UITheme.INK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var c := Chapters.get_chapter(chapter)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := column(center, 14)
	title(v, (tr("CHAPTER_N") % chapter) + " · " + c.night, 28, UITheme.GOLD)
	title(v, tr(c.title), 64, UITheme.PAPER)
	var o := text(v, tr(c.objective), 22, UITheme.PAPER_DIM)
	o.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if c.scene == Chapters.PLACEHOLDER:
		text(v, tr("PLACEHOLDER_LEVEL"), 16, UITheme.PAPER_DIM).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var k := text(v, tr("PRESS_ANY_KEY"), 18, UITheme.RED.lightened(0.3))
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.8)
	get_tree().create_timer(1.0).timeout.connect(func(): _ready_for_key = true)

func _unhandled_input(e: InputEvent) -> void:
	if _ready_for_key and ((e is InputEventKey or e is InputEventMouseButton) and e.pressed):
		get_viewport().set_input_as_handled()
		_ready_for_key = false
		game.enter_chapter(chapter)
