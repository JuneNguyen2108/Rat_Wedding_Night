class_name DongHo
## Đông Hồ woodblock-style painter for cut-scene stills (ART-4), ported from the web game's src/art/dongho.js.
## Flat natural pigments, thick black outlines, rice paper. Draws onto any CanvasItem inside its _draw().
## Coordinates are a 1600 x 900 panel; the caller scales the canvas to the screen.

const W := 1600.0
const H := 900.0
const PAPER := Color("e9dcbe")
const INK := Color("1a1612")
const RED := Color("b3322a")
const YELLOW := Color("dfae3e")
const INDIGO := Color("2c4566")
const GREEN := Color("4b7436")
const WHITE := Color("f1e8d2")
const BROWN := Color("7a5a3a")
const GREY := Color("8c7d6c")
const PINK := Color("d99a90")

static var _paper: ImageTexture

## ------------------------------------------------------------ path helper (canvas-like: move/line/quad/bezier/ellipse)
class Pen:
	var pts := PackedVector2Array()
	var xf := Transform2D.IDENTITY
	func move(x: float, y: float) -> Pen:
		pts = PackedVector2Array([xf * Vector2(x, y)])
		return self
	func line(x: float, y: float) -> Pen:
		pts.append(xf * Vector2(x, y))
		return self
	func quad(cx: float, cy: float, x: float, y: float) -> Pen:
		var p0 := xf.affine_inverse() * pts[pts.size() - 1]
		for i in range(1, 13):
			var t := i / 12.0
			pts.append(xf * (p0 * (1 - t) * (1 - t) + Vector2(cx, cy) * 2 * t * (1 - t) + Vector2(x, y) * t * t))
		return self
	func bez(c1x: float, c1y: float, c2x: float, c2y: float, x: float, y: float) -> Pen:
		var p0 := xf.affine_inverse() * pts[pts.size() - 1]
		for i in range(1, 17):
			var t := i / 16.0
			var u := 1.0 - t
			pts.append(xf * (p0 * u * u * u + Vector2(c1x, c1y) * 3 * u * u * t + Vector2(c2x, c2y) * 3 * u * t * t + Vector2(x, y) * t * t * t))
		return self
	func ellipse(cx: float, cy: float, rx: float, ry: float, rot := 0.0) -> Pen:
		pts = PackedVector2Array()
		for i in 32:
			var a := i / 32.0 * TAU
			pts.append(xf * (Vector2(cx, cy) + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot)))
		return self
	func rect(x: float, y: float, w: float, h: float) -> Pen:
		pts = PackedVector2Array([xf * Vector2(x, y), xf * Vector2(x + w, y), xf * Vector2(x + w, y + h), xf * Vector2(x, y + h)])
		return self

static func pen(xf: Transform2D) -> Pen:
	var p := Pen.new()
	p.xf = xf
	return p

## Filled shape with an ink outline.
static func shape(ci: CanvasItem, fill: Color, p: Pen, lw := 5.0) -> void:
	if p.pts.size() < 3:
		return
	var poly := p.pts
	if Geometry2D.triangulate_polygon(poly).is_empty():
		poly = Geometry2D.convex_hull(poly)
	ci.draw_colored_polygon(poly, fill)
	var closed := p.pts.duplicate()
	closed.append(p.pts[0])
	ci.draw_polyline(closed, INK, lw, true)

static func stroke(ci: CanvasItem, p: Pen, color: Color, lw: float) -> void:
	ci.draw_polyline(p.pts, color, lw, true)

## ------------------------------------------------------------ backgrounds
static func paper_texture() -> ImageTexture:
	if _paper == null:
		var img := Image.create(400, 225, false, Image.FORMAT_RGB8)
		var n := FastNoiseLite.new()
		n.frequency = 0.03
		var f := FastNoiseLite.new()
		f.frequency = 0.25
		for j in 225:
			for i in 400:
				var v := 220.0 + n.get_noise_2d(i, j) * 30.0 + f.get_noise_2d(i * 0.2, j * 3.0) * 16.0
				img.set_pixel(i, j, Color8(clampi(int(v + 12), 0, 255), clampi(int(v + 2), 0, 255), clampi(int(v - 26), 0, 255)))
		_paper = ImageTexture.create_from_image(img)
	return _paper

static func paper(ci: CanvasItem) -> void:
	ci.draw_texture_rect(paper_texture(), Rect2(0, 0, W, H), false)

static func frame(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(11, 11, W - 22, H - 22), INK, false, 22.0)
	ci.draw_rect(Rect2(34, 34, W - 68, H - 68), RED, false, 5.0)

static func inscription(ci: CanvasItem, text: String, right := false) -> void:
	var font := UITheme.title_font()
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
	var bx := W - 70 - tw - 90 if right else 70.0
	ci.draw_rect(Rect2(bx, 70, tw + 90, 70), Color(PAPER, 0.92))
	ci.draw_rect(Rect2(bx, 70, tw + 90, 70), INK, false, 4.0)
	ci.draw_string(font, Vector2(bx + 20, 122), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, INK)
	ci.draw_rect(Rect2(bx + tw + 36, 84, 40, 40), RED)
	ci.draw_string(ThemeDB.fallback_font, Vector2(bx + tw + 41, 116), "囍", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, WHITE)

static func ground(ci: CanvasItem, y: float, color := Color("8a7a52")) -> void:
	ci.draw_rect(Rect2(40, y, W - 80, H - 40 - y), color)
	ci.draw_line(Vector2(40, y), Vector2(W - 40, y), INK, 5.0)

static func moon(ci: CanvasItem, x: float, y: float, r := 70.0) -> void:
	ci.draw_circle(Vector2(x, y), r, WHITE)
	ci.draw_arc(Vector2(x, y), r, 0, TAU, 48, INK, 5.0, true)

static func smoke(ci: CanvasItem, x: float, y: float, s := 1.0) -> void:
	var p := pen(Transform2D.IDENTITY).move(x, y).bez(x - 20 * s, y - 40 * s, x + 30 * s, y - 70 * s, x, y - 120 * s) \
		.bez(x - 25 * s, y - 150 * s, x + 20 * s, y - 180 * s, x + 6 * s, y - 210 * s)
	stroke(ci, p, Color(0.16, 0.14, 0.12, 0.55), 3.0)

## ------------------------------------------------------------ figures
## Upright rat in clothes. dir 1 faces right. o: robe, hat (khan/groom/bride/none), hold (incense/list/fan/lantern), kneel, bow, fur
static func rat(ci: CanvasItem, x: float, y: float, s := 1.0, dir := 1, o := {}) -> void:
	var base := Transform2D(0, Vector2(s * dir, s), 0, Vector2(x, y))
	var fur: Color = o.get("fur", GREY)
	var robe: Color = o.get("robe", INDIGO)
	stroke(ci, pen(base).move(-30, -20).bez(-120, -10, -110, -110, -170, -90), INK, 9.0 * s)
	stroke(ci, pen(base).move(-30, -20).bez(-120, -10, -110, -110, -170, -90), PINK, 4.0 * s)
	shape(ci, PINK, pen(base).ellipse(-18, -4, 22, 8))
	shape(ci, PINK, pen(base).ellipse(24, -4, 22, 8))
	var t := base * Transform2D(float(o.get("bow", 0.0)), Vector2.ZERO)
	var rh := 80.0 if o.get("kneel", false) else 120.0
	shape(ci, robe, pen(t).move(-48, -8).quad(-56, -rh * 0.6, -34, -rh - 10).line(36, -rh - 10).quad(58, -rh * 0.6, 48, -8))
	shape(ci, YELLOW if robe == RED else RED, pen(t).rect(-40, -rh * 0.55, 80, 10), 2.0)
	var hy := -rh - 46
	shape(ci, fur, pen(t).move(-34, hy + 8).quad(-30, hy - 34, 10, hy - 30).quad(52, hy - 18, 78, hy + 6).quad(40, hy + 26, -6, hy + 34).quad(-36, hy + 30, -34, hy + 8))
	shape(ci, PINK, pen(t).ellipse(-6, hy - 34, 18, 22, -0.3), 4.0)
	shape(ci, INK, pen(t).ellipse(30, hy - 6, 6, 6), 1.0)
	shape(ci, INK, pen(t).ellipse(80, hy + 6, 6, 5), 1.0)
	for k in [-6, 2, 10]:
		stroke(ci, pen(t).move(66, hy + 8).line(108, hy + k * 1.6), INK, 2.0)
	match o.get("hat", "none"):
		"khan":
			shape(ci, INK, pen(t).ellipse(-2, hy - 26, 32, 14))
		"groom":
			shape(ci, RED, pen(t).rect(-26, hy - 66, 50, 40))
			shape(ci, YELLOW, pen(t).rect(-34, hy - 30, 66, 10), 4.0)
		"bride":
			shape(ci, YELLOW, pen(t).ellipse(0, hy - 30, 70, 14))
	shape(ci, robe, pen(t).ellipse(40, -rh * 0.62, 14, 30, -0.9), 4.0)
	match o.get("hold", ""):
		"incense":
			stroke(ci, pen(t).move(56, -rh * 0.72).line(80, -rh - 40), RED, 4.0)
		"list":
			shape(ci, WHITE, pen(t).rect(52, -rh * 0.9, 40, 70), 3.0)
		"fan":
			shape(ci, YELLOW, pen(t).move(56, -rh * 0.7).line(80, -rh - 20).line(110, -rh * 0.75), 4.0)
		"lantern":
			stroke(ci, pen(t).move(56, -rh * 0.7).line(70, -rh - 10), INK, 3.0)
			shape(ci, RED, pen(t).ellipse(70, -rh + 30, 22, 28), 4.0)

## Big folk-print cat (Ông Mèo or a scout).
static func cat(ci: CanvasItem, x: float, y: float, s := 1.0, dir := 1, o := {}) -> void:
	var t := Transform2D(0, Vector2(s * dir, s), 0, Vector2(x, y))
	var fur: Color = o.get("fur", Color("2a221c"))
	shape(ci, fur, pen(t).move(-160, 0).quad(-190, -180, -60, -230).quad(80, -250, 120, -150).quad(150, -60, 120, 0))
	stroke(ci, pen(t).move(-150, -20).bez(-260, -30, -250, -200, -200, -230), INK, 34.0 * s)
	stroke(ci, pen(t).move(-150, -20).bez(-260, -30, -250, -200, -200, -230), fur, 24.0 * s)
	for i in 5:
		stroke(ci, pen(t).move(-120 + i * 40, -200 + i * 6).quad(-110 + i * 40, -150, -128 + i * 40, -110), Color("c07a2a"), 8.0 * s)
	shape(ci, fur, pen(t).move(40, -230).line(60, -330).line(100, -270).quad(140, -280, 170, -270).line(200, -330).line(210, -240).quad(240, -170, 160, -140).quad(70, -130, 40, -230))
	for ex in [110, 175]:
		shape(ci, Color("e8f060"), pen(t).ellipse(ex, -220, 16, 12), 4.0)
		shape(ci, INK, pen(t).rect(ex - 3, -232, 6, 24), 1.0)
	if o.get("fangs", false):
		for fx in [128, 160]:
			shape(ci, WHITE, pen(t).move(fx, -168).line(fx + 8, -168).line(fx + 4, -146), 1.0)
	for k in [-8, 0, 8]:
		stroke(ci, pen(t).move(175, -180).line(240, -185 + k * 2), WHITE, 2.0)
		stroke(ci, pen(t).move(115, -180).line(60, -185 + k * 2), WHITE, 2.0)
	shape(ci, RED, pen(t).move(60, -150).quad(130, -120, 200, -160).line(205, -140).quad(130, -100, 58, -130), 4.0)
	shape(ci, fur, pen(t).ellipse(60, -6, 40, 14))
	shape(ci, fur, pen(t).ellipse(130, -6, 40, 14))

static func banyan(ci: CanvasItem, x: float, y: float, s := 1.0) -> void:
	var t := Transform2D(0, Vector2(s, s), 0, Vector2(x, y))
	shape(ci, BROWN, pen(t).move(-60, 0).quad(-30, -150, -70, -300).line(70, -300).quad(30, -150, 70, 0))
	for i in 9:
		stroke(ci, pen(t).move(-160 + i * 40, -300).quad(-150 + i * 40, -150, -165 + i * 42, 0), INK, 3.0)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 7
	for i in 16:
		var a := i / 16.0 * PI
		shape(ci, GREEN if i % 2 else Color("3d6430"), pen(t).ellipse(260 * cos(a), -330 - 150 * sin(a) + rnd.randf() * 30, 110, 70), 4.0)

static func house(ci: CanvasItem, x: float, y: float, s := 1.0, dark := true) -> void:
	var t := Transform2D(0, Vector2(s, s), 0, Vector2(x, y))
	shape(ci, Color("cbbd9a"), pen(t).rect(-220, -170, 440, 170))
	shape(ci, INK if dark else YELLOW, pen(t).rect(-60, -130, 120, 130))
	for wx in [-170, 110]:
		shape(ci, INK, pen(t).rect(wx, -120, 60, 60))
	shape(ci, Color("6a4030"), pen(t).move(-290, -150).quad(-240, -170, -200, -270).line(200, -270).quad(240, -170, 290, -150).quad(0, -190, -290, -150))
	for side in [-1, 1]:
		shape(ci, Color("6a4030"), pen(t).move(side * 300, -250).quad(side * 260, -270, side * 230, -300).line(side * 200, -270), 4.0)

static func lantern(ci: CanvasItem, x: float, y: float, s := 1.0) -> void:
	var t := Transform2D(0, Vector2(s, s), 0, Vector2(x, y))
	stroke(ci, pen(t).move(0, -80).line(0, -40), INK, 3.0)
	shape(ci, RED, pen(t).ellipse(0, 0, 34, 42))
	shape(ci, YELLOW, pen(t).rect(-16, -46, 32, 8), 3.0)
	shape(ci, YELLOW, pen(t).rect(-16, 38, 32, 8), 3.0)

## The đình: stone base, columns, a big curved roof with upswept corners.
static func dinh(ci: CanvasItem, x: float, y: float, s := 1.0) -> void:
	var t := Transform2D(0, Vector2(s, s), 0, Vector2(x, y))
	shape(ci, Color("9a8a70"), pen(t).rect(-330, -40, 660, 40))
	shape(ci, Color("5a3020"), pen(t).rect(-270, -200, 540, 160))
	for cx in [-240, -120, 0, 120, 240]:
		shape(ci, BROWN, pen(t).rect(cx - 10, -200, 20, 160), 3.0)
	shape(ci, Color("6a4030"), pen(t).move(-380, -190).quad(-300, -215, -250, -320).line(250, -320).quad(300, -215, 380, -190).quad(0, -230, -380, -190))
	for side in [-1, 1]:
		shape(ci, Color("6a4030"), pen(t).move(side * 380, -190).quad(side * 420, -220, side * 430, -270).line(side * 350, -205), 4.0)
	shape(ci, Color("6a4030"), pen(t).rect(-260, -340, 520, 22), 4.0)

## The family altar at Tết: red cloth, candles, the boiled chicken on its plate, bánh chưng.
static func altar(ci: CanvasItem, x: float, y: float, s := 1.0) -> void:
	var t := Transform2D(0, Vector2(s, s), 0, Vector2(x, y))
	shape(ci, Color("3a1a12"), pen(t).rect(-260, -230, 520, 230))
	shape(ci, RED, pen(t).rect(-200, -220, 400, 200))
	shape(ci, YELLOW, pen(t).rect(-70, -170, 140, 100), 3.0)
	shape(ci, Color("2a1008"), pen(t).rect(-280, -250, 560, 24))
	for cx in [-220, 220]:
		shape(ci, RED, pen(t).rect(cx - 12, -340, 24, 90), 3.0)
		shape(ci, YELLOW, pen(t).move(cx, -380).quad(cx + 14, -355, cx, -340).quad(cx - 14, -355, cx, -380), 2.0)
	chicken(ci, x - 40 * s, y - 256 * s, 0.9 * s)
	shape(ci, GREEN, pen(t).rect(90, -330, 80, 80), 3.0)
	stroke(ci, pen(t).move(130, -330).line(130, -250), YELLOW, 3.0)

static func incense_burner(ci: CanvasItem, x: float, y: float, s := 1.0) -> void:
	var t := Transform2D(0, Vector2(s, s), 0, Vector2(x, y))
	shape(ci, Color("9a8a70"), pen(t).rect(-60, -80, 120, 80))
	shape(ci, Color("6a5030"), pen(t).move(-55, -80).quad(-60, -140, 0, -150).quad(60, -140, 55, -80))
	smoke(ci, x - 8 * s, y - 150 * s, 0.6 * s)
	smoke(ci, x + 10 * s, y - 150 * s, 0.5 * s)

static func chicken(ci: CanvasItem, x: float, y: float, s := 1.0, thread := false) -> void:
	var t := Transform2D(0, Vector2(s, s), 0, Vector2(x, y))
	shape(ci, WHITE, pen(t).ellipse(0, 6, 90, 16), 4.0)
	shape(ci, Color("e6b448"), pen(t).move(-70, 0).quad(-80, -70, -10, -80).quad(60, -80, 70, -30).quad(80, 0, -70, 0))
	shape(ci, Color("e6b448"), pen(t).move(-60, -40).quad(-110, -90, -90, -130).quad(-60, -120, -40, -60))
	shape(ci, RED, pen(t).move(-98, -132).line(-90, -150).line(-80, -134), 3.0)
	if thread:
		stroke(ci, pen(t).move(-70, -70).quad(-50, -40, -40, -66), RED, 6.0)

static func fish(ci: CanvasItem, x: float, y: float, s := 1.0) -> void:
	var t := Transform2D(0, Vector2(s, s), 0, Vector2(x, y))
	shape(ci, Color("b8c8c8"), pen(t).move(-90, 0).quad(0, -60, 90, 0).quad(0, 60, -90, 0))
	shape(ci, Color("b8c8c8"), pen(t).move(-80, 0).line(-130, -36).line(-130, 36))
	shape(ci, INK, pen(t).ellipse(56, -6, 6, 6), 1.0)

static func tribute_list(ci: CanvasItem, x: float, y: float) -> void:
	shape(ci, WHITE, pen(Transform2D.IDENTITY).rect(x, y, 260, 330))
	var font := UITheme.title_font()
	var items := ["Gà · 雞", "Cá · 魚", "Trầu · 蔞", "Rượu · 酒"]
	for i in items.size():
		ci.draw_string(font, Vector2(x + 28, y + 70 + i * 70), items[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 44, INK)
