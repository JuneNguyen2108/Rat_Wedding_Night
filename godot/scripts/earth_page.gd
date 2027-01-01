class_name EarthPage extends Control
## Grandfather's yard, long ago: bare earth, a stick, two strokes. A hand with three short fingers guides the boy's.
var pad := StrokePad.new()
var _sheet := TextureRect.new()
var _edge := TextureRect.new()
var _hand := Control.new()
const NHAN := [[[63, 4], [60, 34], [46, 66], [10, 102]], [[60, 36], [74, 66], [114, 100]]]

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_sheet.texture = load("res://art/tex/swept_earth.png")
	_sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sheet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sheet.modulate = Color(1.02, 0.80, 0.52)
	add_child(_sheet)
	_sheet.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pad.chalk = false
	pad.strokes = NHAN
	pad.unit = Vector2(1.5, 1.5)
	pad.off = Vector2(26, 14)
	pad.colour = Color(0.20, 0.11, 0.05)
	pad.thick = 5.0
	add_child(pad)
	pad.size = Vector2(240, 184)
	add_child(_hand)
	_hand.draw.connect(_old_hand)
	var g := GradientTexture2D.new()
	g.width = 64
	g.height = 64
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.9)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0.16, 0.08, 0.03, 0.0))
	g.gradient.set_color(1, Color(0.10, 0.05, 0.02, 0.92))
	g.gradient.add_point(0.45, Color(0.16, 0.08, 0.03, 0.05))
	_edge.texture = g
	_edge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_edge)
	_edge.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
func _process(_dt: float) -> void:
	var k := size.y * 0.86 / pad.size.y
	pad.scale = Vector2.ONE * k
	pad.position = Vector2((size.x - pad.size.x * k) * 0.5, size.y * 0.02)
	_hand.scale = pad.scale
	_hand.position = pad.position + pad.hand * k
	_hand.queue_redraw()
## Seen from above, from the lower right: sleeve, back of the hand, a stick, and three fingers that end too soon.
func _old_hand() -> void:
	var skin := Color(0.50, 0.31, 0.17)
	var dark := Color(0.33, 0.19, 0.10)
	var f := func(c: Color, q: Array): _hand.draw_colored_polygon(PackedVector2Array(q), c)
	f.call(Color(0, 0, 0, 0.22), [Vector2(6, 8), Vector2(40, 8), Vector2(110, 74), Vector2(78, 100), Vector2(30, 44)])
	_hand.draw_line(Vector2.ZERO, Vector2(16, -34), Color(0.42, 0.29, 0.15), 3.6)
	_hand.draw_line(Vector2(1, 0), Vector2(17, -34), Color(0.62, 0.45, 0.25), 1.2)
	f.call(Color(0.24, 0.15, 0.09), [Vector2(50, 26), Vector2(130, 92), Vector2(98, 124), Vector2(32, 50)])
	f.call(Color(0.31, 0.20, 0.12), [Vector2(50, 26), Vector2(130, 92), Vector2(118, 104), Vector2(43, 36)])
	f.call(dark, [Vector2(14, 6), Vector2(30, -6), Vector2(52, 22), Vector2(36, 50), Vector2(20, 34)])
	f.call(skin, [Vector2(16, 4), Vector2(30, -6), Vector2(52, 22), Vector2(42, 36), Vector2(24, 26)])
	for i in 3:                                                        # one joint each, round and smooth at the end
		var a := Vector2(17 + i * 6, 3 - i * 5)
		f.call([skin, dark, skin][i], [a, a + Vector2(-8, -5), a + Vector2(-10, -1), a + Vector2(-7, 3), a + Vector2(3, 7)])
		_hand.draw_circle(a + Vector2(-8, -2), 2.6, Color(0.62, 0.40, 0.25))
	f.call(skin, [Vector2(20, 26), Vector2(6, 4), Vector2(3, 1), Vector2(1, 5), Vector2(8, 20), Vector2(24, 40)])        # the thumb
	f.call(Color(0.66, 0.48, 0.33), [Vector2(3, 1), Vector2(1, 5), Vector2(4, 9), Vector2(7, 5)])
