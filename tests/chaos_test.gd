extends SceneTree
## Presses anything at any time, as nobody sensible would; says where he got to and whether the scene broke. Run: tools/chaos.sh c4_name
var opt := {}
func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if "=" in a: opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	go.call_deferred()
func go() -> void:
	seed(int(opt.get("seed", "1")))
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10: await process_frame
	var st = main.story
	var p = main.player
	main.menu.visible = false
	main.play(opt.from)
	var lo := Vector3.ONE * 999
	var hi := -lo
	var acts := ["fwd", "fwd", "fwd", "back", "left", "right", "run", "crouch"]
	var held := ""
	var falls := 0
	var stuck := 0
	for f in 60 * 75:
		await physics_frame
		if paused: paused = false
		if f % 40 == 0:
			if held != "": Input.action_release(held)
			held = acts.pick_random() if opt.get("way", "") == "" else opt.way
			Input.action_press(held)
			if opt.get("way", "") == "": p.rotation.y += randf_range(-1.2, 1.2)
		if f % 23 == 0: main.use()
		if f % 57 == 0 and st.lids.on: st.lids.press()
		if f % 31 == 0 and st.speaking: st.skip()
		if f % 31 == 0 and main.hud.choosing: main.hud.take(randi() % main.hud.box.get_child_count())
		if not p.frozen and not st.filming and st.scene == opt.from:
			lo = lo.min(p.global_position)
			hi = hi.max(p.global_position)
		if st.scene != opt.from and st.scene != "": break
	print("CHAOS %s now %s lo %s hi %s step '%s' busy %s" % [opt.from, st.scene, lo.snapped(Vector3.ONE * 0.1), hi.snapped(Vector3.ONE * 0.1), st.step, st.busy])
	quit()
