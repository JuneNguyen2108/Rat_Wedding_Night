extends Screen
## The paper map (WLD-7): areas appear once discovered, the objective area is circled in red ink, a dot shows the mouse.

const PAD := 60.0

func build() -> void:
	dim(0.6)
	var paper := _Paper.new()
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.game = game
	add_child(paper)
	var close := button(self, tr("BACK"), back)
	close.position = Vector2(40, 30)

class _Paper:
	extends Control
	var game: Node

	func _draw() -> void:
		var vp := get_viewport_rect().size
		var sheet := Rect2(vp.x * 0.18, vp.y * 0.06, vp.x * 0.64, vp.y * 0.88)
		draw_rect(sheet, UITheme.PAPER)
		draw_rect(sheet.grow(-10), Color(UITheme.INK, 0.6), false, 2.0)
		# fit the whole village (all areas) into the sheet; north (−z) is up
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for id in WorldMap.AREAS:
			var b: Array = WorldMap.AREAS[id].bounds
			lo = Vector2(minf(lo.x, b[0]), minf(lo.y, b[1]))
			hi = Vector2(maxf(hi.x, b[2]), maxf(hi.y, b[3]))
		var inner := sheet.grow(-60.0)
		var k := minf(inner.size.x / (hi.x - lo.x), inner.size.y / (hi.y - lo.y))
		var off := inner.position + (inner.size - (hi - lo) * k) / 2.0
		var to_map := func(x: float, z: float) -> Vector2: return off + (Vector2(x, z) - lo) * k
		var seen: Array = SaveGame.data.get("discovered", [])
		var ch := Chapters.get_chapter(int(SaveGame.data.get("chapter", 1)))
		var font := get_theme_default_font()
		for id in WorldMap.AREAS:
			var a: Dictionary = WorldMap.AREAS[id]
			var b: Array = a.bounds
			var r := Rect2(to_map.call(b[0], b[1]), Vector2(b[2] - b[0], b[3] - b[1]) * k)
			if id in seen:
				draw_rect(r, Color(UITheme.INK, 0.08))
				draw_rect(r, Color(UITheme.INK, 0.75), false, 2.0)
				draw_string(font, r.position + Vector2(8, 22), tr(a.name), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 12, 16, UITheme.INK)
			if id == ch.get("objective_area", ""):
				draw_arc(r.get_center(), minf(r.size.x, r.size.y) * 0.45, 0, TAU, 40, Color(UITheme.RED, 0.85), 3.0)
		var player = game.player if game else null
		if player and is_instance_valid(player):
			var p: Vector2 = to_map.call(player.global_position.x, player.global_position.z)
			draw_circle(p, 6.0, UITheme.RED)
			draw_circle(p, 2.5, UITheme.PAPER)
		draw_string(font, sheet.position + Vector2(sheet.size.x - 70, 40), tr("MAP_NORTH"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UITheme.INK)
