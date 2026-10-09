# Headless test of every player move on the M2 test course.  Run with tools/check.sh player
extends SceneTree

var course: Node3D
var p                       # untyped: player.gd uses autoloads, which do not exist yet when this script compiles
var passed := 0
var failed := 0
var noises: Array = []

func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("  ", "PASS" if ok else "FAIL", "  ", name, "  ", detail)

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func secs(t: float) -> void:
	await frames(int(t * Engine.physics_ticks_per_second))

## Put the mouse somewhere, facing yaw (0 = towards -z, down the lane), standing, rested, unhurt.
func place(pos: Vector3, yaw_deg := 0.0) -> void:
	p.test_walk = Vector2.ZERO
	p.test_held = {}
	p.global_position = pos
	p.yaw = deg_to_rad(yaw_deg)
	p.rotation = Vector3(0, p.yaw, 0)
	p.velocity = Vector3.ZERO
	p.stamina = p.max_stamina
	p.exhausted = false
	p.health = p.max_health
	p.dead = false
	p.climbing = false
	p.set_lantern(false)
	await frames(30)

func speed_over(t: float) -> float:
	var a: Vector3 = p.global_position
	await secs(t)
	var d: Vector3 = p.global_position - a
	d.y = 0.0
	return d.length() / t

func _initialize() -> void:
	course = load("res://scenes/lab/test_course.tscn").instantiate()
	root.add_child(course)
	p = course.get_node("Player")
	p.noise_made.connect(func(r): noises.append(r))
	await frames(10)

	print("[1] moving")
	await place(Vector3(0.0, 0.02, -0.05))
	p.test_walk = Vector2(0, 1)
	await secs(0.3)
	var v := await speed_over(0.5)
	check("walk ~0.8 m/s", absf(v - 0.8) < 0.1, "%.2f m/s" % v)
	await place(Vector3(0.0, 0.02, 0.4))
	p.test_walk = Vector2(0, 1)
	p.test_held = {"sprint": true}
	await secs(0.25)
	var st0: float = p.stamina
	v = await speed_over(0.5)
	check("sprint ~2.2 m/s (still speeding up)", v > 1.75 and v < 2.4, "%.2f m/s" % v)
	check("sprinting costs ~20 stamina/s", st0 - p.stamina > 6.0, "spent %.1f in 0.5 s" % (st0 - p.stamina))

	print("[2] footstep noise by surface")
	await place(Vector3(0.0, 0.02, -0.05))
	noises.clear()
	p.test_walk = Vector2(0, 1)
	await secs(0.9)
	var tile_noise: float = noises.max() if noises.size() else 0.0
	await place(Vector3(0.7, 0.02, -0.05))
	noises.clear()
	p.test_walk = Vector2(0, 1)
	await secs(0.9)
	var mat_noise: float = noises.max() if noises.size() else 0.0
	check("walking on tiles is louder than on a mat", tile_noise > mat_noise * 2.0 and mat_noise > 0.0, "tile %.2f m, mat %.2f m" % [tile_noise, mat_noise])

	print("[3] jump")
	await place(Vector3(0.0, 0.02, -1.2))
	var y0: float = p.global_position.y
	var peak: float = y0
	p.test_pressed = {"jump": true}
	for i in 60:
		await physics_frame
		peak = maxf(peak, p.global_position.y)
	check("jump ~12 cm", absf(peak - y0 - 0.12) < 0.03, "%.3f m" % (peak - y0))
	await place(Vector3(0.0, 0.02, -1.35))
	p.test_walk = Vector2(0, 1)
	for i in 150:
		await physics_frame
		if p.global_position.z < -1.47 and p.is_on_floor():
			p.test_pressed = {"jump": true}
	await secs(1.0)
	check("hop over the 8 cm curb", p.global_position.z < -1.75, "z = %.2f" % p.global_position.z)

	print("[4] crouch gap (4.5 cm)")
	await place(Vector3(0.0, 0.02, -2.2))
	p.test_walk = Vector2(0, 1)
	await secs(1.5)
	check("standing, the mouse is blocked by the plank", p.global_position.z > -2.46, "z = %.2f" % p.global_position.z)
	p.test_held = {"crouch": true}
	await secs(2.5)
	check("crouching, it crawls under", p.global_position.z < -2.8, "z = %.2f" % p.global_position.z)

	print("[5] climbing")
	await place(Vector3(0.0, 0.02, -3.45))
	p.test_walk = Vector2(0, 1)
	p.test_held = {"jump": true}
	var top := 0.0
	for i in 400:
		await physics_frame
		top = maxf(top, p.global_position.y)
		if p.global_position.z < -3.75 and p.is_on_floor():
			break
	p.test_held = {}
	check("holding Space climbs the 0.5 m wooden wall onto the platform", p.global_position.y > 0.48 and p.global_position.z < -3.65,
		"y = %.2f z = %.2f" % [p.global_position.y, p.global_position.z])
	await place(Vector3(-1.15, 0.02, -4.9))
	p.test_walk = Vector2(0, 1)
	p.test_held = {"jump": true}
	top = 0.0
	for i in 240:
		await physics_frame
		top = maxf(top, p.global_position.y)
	check("the glazed block is too slippery to climb", top < 0.2, "highest y = %.2f" % top)

	print("[6] falls")
	await place(Vector3(1.1, 1.51, -5.2), -90)      # on the tower, facing +x
	noises.clear()
	p.test_walk = Vector2(0, 1)
	await secs(0.45)
	p.test_walk = Vector2.ZERO
	await secs(1.0)
	check("a 1.5 m fall hurts (~70)", p.health < 45.0 and p.health > 15.0, "health %.0f at %s" % [p.health, p.global_position])
	check("landing is loud", noises.size() > 0 and noises.max() >= 4.0, "loudest %.1f m" % (noises.max() if noises.size() else 0.0))

	print("[7] stamina")
	await place(Vector3(0.0, 0.02, -6.5))
	p.stamina = 5.0
	p.test_walk = Vector2(0, -1)
	p.test_held = {"sprint": true}
	await secs(0.6)
	check("sprinting to 0 stamina = exhausted", p.exhausted, "stamina %.1f" % p.stamina)
	v = await speed_over(0.4)
	check("exhausted: no sprint", v < 1.0, "%.2f m/s" % v)
	p.test_walk = Vector2.ZERO
	p.test_held = {}
	await secs(3.0)
	check("rest recovers stamina", not p.exhausted and p.stamina > 30.0, "stamina %.0f" % p.stamina)

	print("[8] water")
	await place(Vector3(0.0, 0.1, -7.7))
	await secs(1.5)
	check("the mouse swims at the surface", p.swimming and absf(p.global_position.y - (-0.055)) < 0.03, "y = %.3f swimming %s" % [p.global_position.y, p.swimming])
	var s0: float = p.stamina
	await secs(1.0)
	check("swimming tires", p.stamina < s0, "%.0f -> %.0f" % [s0, p.stamina])
	p.stamina = 0.0
	p.exhausted = true
	var h0: float = p.health
	await secs(1.0)
	check("at 0 stamina it starts to drown", p.health < h0 - 5.0, "health %.0f -> %.0f" % [h0, p.health])
	await place(Vector3(0.9, 0.02, -6.2))
	check("a puddle is not deep enough to swim", p.in_puddle and not p.swimming)

	print("[9] carry and drag")
	await place(Vector3(0.0, 0.02, -8.55))
	var pebble := course.get_node("Props/Pebble") as RigidBody3D
	p.test_pressed = {"interact": true}
	await frames(3)
	check("E picks up the 40 g pebble", p.carrying == pebble)
	p.test_walk = Vector2(0, -1)
	await secs(0.3)
	v = await speed_over(0.4)
	check("carrying: slower (0.5 m/s)", absf(v - 0.5) < 0.07, "%.2f m/s" % v)
	p.test_walk = Vector2.ZERO
	p.test_pressed = {"interact": true}
	await frames(3)
	check("E drops it", p.carrying == null and not pebble.freeze)
	for c in [["HeavyOnTile", -0.5, 3.0], ["HeavyOnMat", 0.5, 0.0]]:
		var heavy := course.get_node("Props/" + c[0]) as RigidBody3D
		await place(Vector3(c[1], 0.02, -8.95))
		p.look(0.0, 0.25)                    # look down at it
		await frames(5)
		var hpos: Vector3 = heavy.global_position
		noises.clear()
		p.test_pressed = {"interact": true}
		p.test_held = {"interact": true}
		await frames(2)
		p.test_walk = Vector2(0, -1)         # walk backwards, pulling it
		await secs(1.5)
		var moved := heavy.global_position.distance_to(hpos)
		var loud: float = noises.max() if noises.size() else 0.0
		if c[0] == "HeavyOnTile":
			check("hold E drags the 1 kg chicken", p.dragging == heavy and moved > 0.1, "moved %.2f m" % moved)
			check("dragging on tiles is loud (~4 m)", loud >= 3.0, "%.1f m" % loud)
		else:
			check("dragging on a mat is quiet", loud > 0.0 and loud < 1.5, "%.1f m" % loud)
		p.look(0.0, -0.25)

	print("[10] hiding and light")
	await place(Vector3(-0.6, 0.02, -10.9))
	await secs(0.5)
	var open_vis: float = p.visibility
	p.test_held = {"crouch": true}
	await secs(0.5)
	check("crouched in the grass = hidden", p.hidden, "visibility %.2f -> %.2f" % [open_vis, p.visibility])
	p.test_held = {}
	await secs(0.5)
	check("standing up in the grass = seen", not p.hidden)
	await place(Vector3(0.6, 0.02, -10.45), 0)
	p.test_held = {"crouch": true}
	p.test_walk = Vector2(0, 1)
	await secs(1.5)
	p.test_walk = Vector2.ZERO
	await secs(0.4)
	check("crawl under the propped basket = hidden", p.hidden, "z = %.2f" % p.global_position.z)
	await place(Vector3(0.0, 0.02, -11.6))
	await secs(0.5)
	var lit: float = p.visibility
	check("in the lamp's light you are very visible", lit > 1.2, "visibility %.2f" % lit)
	p.set_lantern(true)
	await secs(0.5)
	check("the lantern doubles it", p.visibility > lit * 1.8, "%.2f" % p.visibility)

	print("[11] food, checkpoint, death")
	await place(Vector3(-0.4, 0.02, -11.9))
	p.health = 50.0
	p.test_walk = Vector2(0, 1)
	await secs(1.4)
	check("rice crumbs heal +30", p.health >= 79.0, "health %.0f" % p.health)
	check("crossing the line sets the checkpoint", p.checkpoint_id == "course_end", p.checkpoint_id)
	p.test_walk = Vector2.ZERO
	var died := [false]
	p.died.connect(func(): died[0] = true, CONNECT_ONE_SHOT)
	p.damage(500.0, "test")
	check("health 0 = died", died[0] and p.dead)
	await secs(2.0)                          # the course respawns the mouse 1.5 s after death
	check("respawn at the checkpoint with full health", p.health == p.max_health and Vector2(p.global_position.x, p.global_position.z).distance_to(Vector2(-0.4, -12.1)) < 0.5,
		"at %s" % str(p.global_position))

	print("[12] difficulty")
	var diff = root.get_node("Difficulty")
	diff.set_level(diff.HELL)
	await place(Vector3(0.0, 0.02, -11.0))
	p.health = 50.0
	await secs(3.0)
	check("Hell: no health regeneration", p.health == 50.0, "health %.1f" % p.health)
	diff.set_level(diff.EASY)
	p.damage(1.0)
	await secs(5.0)
	check("Easy: regeneration starts after 4 s", p.health > 50.0, "health %.1f" % p.health)
	diff.set_level(diff.MEDIUM)

	print("")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
