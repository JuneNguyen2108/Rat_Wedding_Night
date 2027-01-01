class_name Slate extends Control
## What he remembers of the blackboard, small at the top of the picture: the strokes he has walked in white, the one he is walking faint, with the chalk as far as he has come.
var done := 0                    ## strokes that are whole
var part := 0.0                  ## how much of this one, 0 to 1
var help := 0.0                  ## 0 the faint stroke hardly shows, 1 it is plain, with an arrow at its end
var lost := false
var _t := 0.0
var _seen := Vector4.ZERO
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
func _process(dt: float) -> void:
	_t += dt
	var now := Vector4(done, snappedf(part, 0.02), help, floorf(_t * 2.0) if lost else 0.0)
	if now == _seen: return
	_seen = now
	queue_redraw()
func _draw() -> void:
	var h := size.y * 0.168
	var k := h / 104.0
	var o := Vector2(size.x * 0.5 - 101.0 * k, size.y * (0.125 if Save.touch else 0.066))
	draw_rect(Rect2(o - Vector2(8, 5) * k, Vector2(218, 110) * k), Color(0.035, 0.055, 0.045, 0.80))
	draw_rect(Rect2(o - Vector2(8, 5) * k, Vector2(218, 110) * k), Color(0.34, 0.22, 0.13), false, 3.0 * maxf(1.0, k))
	var chalk := Color(0.94, 0.93, 0.86)
	for i in mini(done + 1, StrokePad.S.size()):
		var p := PackedVector2Array()
		for q in StrokePad.S[i]: p.append(o + Vector2(q[0], q[1]) * k)
		if i < done:
			draw_polyline(p, chalk, 3.4 * k)
			continue
		var faint := chalk
		faint.a = (0.26 + 0.24 * help) * (0.55 if lost and int(_t * 2.0) % 2 else 1.0)
		draw_polyline(p, faint, 3.0 * k)
		var L := 0.0
		for j in p.size() - 1: L += p[j].distance_to(p[j + 1])
		var left := L * part
		for j in p.size() - 1:
			var l := p[j].distance_to(p[j + 1])
			if left <= 0.0: break
			draw_line(p[j], p[j].lerp(p[j + 1], minf(1.0, left / l)), chalk, 3.4 * k)
			left -= l
		draw_circle(p[0], 3.6 * k, Color(0.90, 0.20, 0.12))                       # where it begins
		var d := (p[-1] - p[-2]).normalized()                                      # and which way it ends
		draw_colored_polygon(PackedVector2Array([p[-1] + d * 6.0 * k, p[-1] + d.orthogonal() * 3.6 * k, p[-1] - d.orthogonal() * 3.6 * k]), faint)
