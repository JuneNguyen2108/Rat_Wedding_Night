class_name Lcd extends Control
## The small screen of the phone: 96 x 84 dots, one ink, no Vietnamese marks, as phones were in 2006.
const PAPER := Color("9fb36b")
const INK := Color("1d2a18")
var mode := "idle"          ## idle ring call menu text snake off
var title := ""
var clock := "06:10"
var bars := 0
var battery := 2
var rows: Array = []
var pick := 0
var body := ""
var t := 0.0
var page := 0
var snake: Array[Vector2i] = []
var food := Vector2i(5, 5)
var way := Vector2i.RIGHT
var next := Vector2i.RIGHT
var score := 0
var dead := false
var _tick := 0.0
var _font: Font = load("res://fonts/VT323.ttf")
signal ate
signal crashed

func _ready() -> void:
	size = Vector2(96, 84)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func start_snake() -> void:
	mode = "snake"
	snake = [Vector2i(6, 5), Vector2i(5, 5), Vector2i(4, 5)]
	way = Vector2i.RIGHT
	next = way
	score = 0
	dead = false
	_food()

func steer(d: Vector2i) -> void: if d != -way and d != Vector2i.ZERO: next = d
func _food() -> void:
	food = Vector2i(randi() % 15, randi() % 10)
	while food in snake: food = Vector2i(randi() % 15, randi() % 10)

func _process(dt: float) -> void:
	t += dt
	if mode == "snake" and not dead:
		_tick += dt
		if _tick > maxf(0.11, 0.24 - score * 0.006):
			_tick = 0.0
			way = next
			var h := snake[0] + way
			if h.x < 0 or h.y < 0 or h.x > 14 or h.y > 9 or h in snake:
				dead = true
				crashed.emit()
			else:
				snake.push_front(h)
				if h == food:
					score += 1
					_food()
					ate.emit()
				else: snake.pop_back()
	queue_redraw()

func _text(s: String, x: float, y: float, c := INK, w := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void: draw_string(_font, Vector2(x, y), s, al, w, 16, c)
func _draw() -> void:
	draw_rect(Rect2(0, 0, 96, 84), PAPER if mode != "off" else Color("2a3322"))
	if mode == "off": return
	if mode != "snake":
		for i in 4: draw_rect(Rect2(2 + i * 4, 9 - i * 2, 3, 2 + i * 2), INK if i < bars else Color(INK, 0.18))
		draw_rect(Rect2(78, 2, 14, 8), INK, false)
		for i in 4: if i < battery: draw_rect(Rect2(80 + i * 3, 4, 2, 4), INK)
		draw_rect(Rect2(92, 4, 2, 4), INK)
	match mode:
		"idle":
			_text("HA THANH", 0, 32, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
			_text(clock, 0, 52, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
			_text("Menu", 0, 80, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
		"ring":
			var on := fmod(t, 0.7) < 0.42
			if on: draw_rect(Rect2(0, 22, 96, 20), INK)
			_text(title, 0, 37, PAPER if on else INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
			_text("dang goi..." if Lang.code == "vi" else "calling...", 0, 58, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
			_text("[OK]" if Save.touch else "[E]", 0, 80, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
		"alarm":
			_text("BAO THUC" if Lang.code == "vi" else "ALARM", 0, 30, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
			if fmod(t, 0.8) < 0.5: _text(clock, 0, 52, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
		"call":
			_text(title, 0, 34, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
			_text("%02d:%02d" % [int(t) / 60, int(t) % 60], 0, 54, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
		"menu":
			for i in rows.size():
				if i == pick: draw_rect(Rect2(0, 14 + i * 15, 96, 15), INK)
				_text(rows[i], 4, 26 + i * 15, PAPER if i == pick else INK)
		"text": draw_multiline_string(_font, Vector2(2, 24 - page * 12), body, HORIZONTAL_ALIGNMENT_LEFT, 93, 16, -1, INK)
		"snake":
			draw_rect(Rect2(2, 11, 92, 62), INK, false)
			_text("%03d" % (score * 7), 2, 10)
			for s in snake: draw_rect(Rect2(3 + s.x * 6, 12 + s.y * 6, 5, 5), INK)
			if fmod(t, 0.4) < 0.28 or dead: draw_rect(Rect2(4 + food.x * 6, 13 + food.y * 6, 3, 3), INK)
			if dead: _text("[OK]" if Save.touch else "[E]", 0, 84, INK, 96, HORIZONTAL_ALIGNMENT_CENTER)
