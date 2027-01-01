extends SceneTree
## Where the time goes in the browser: a scene is really played, then one thing after the other is taken away. Built and started by tools/web_test.sh cost; arguments: scenes=wake,c1_road touch=1 secs=1.5
var opt := {"scenes": "wake,c1_road,c1_lane,c1_altar", "secs": "1.5", "touch": "1", "from": "9"}
var main: Node
const HOOK := "(()=>{if(window.__gl)return;const g=window.__gl={n:{},b:0};const P=WebGL2RenderingContext.prototype;for(const k of Object.getOwnPropertyNames(P)){let f;try{f=P[k]}catch(e){continue}if(typeof f!='function')continue;P[k]=function(...a){g.n[k]=(g.n[k]||0)+1;if(k=='bufferData'||k=='bufferSubData'){const d=a[k=='bufferData'?1:2];g.b+=typeof d=='number'?d:(a[4]||a[3]&&k=='bufferData'&&a.length>4&&a[4]||(d&&d.byteLength)||0)}return f.apply(this,a)}}})()"
func _initialize() -> void: _run.call_deferred()
func js(s: String) -> Variant: return JavaScriptBridge.eval(s, true) if OS.has_feature("web") else null
func measure(n: String) -> void:
	for i in 6: await process_frame
	js("window.__gl.n={};window.__gl.b=0")
	var t := Time.get_ticks_usec()
	var k := 0
	var cpu := 0.0
	var phys := 0.0
	while Time.get_ticks_usec() - t < float(opt.secs) * 1e6:
		await process_frame
		k += 1
		cpu += Performance.get_monitor(Performance.TIME_PROCESS)
		phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
	var ms := (Time.get_ticks_usec() - t) / 1000.0 / k
	print("BENCH   %-22s %6.1f ms  (process %.1f, physics step %.1f)  draws %d, %d k triangles, %s" % [n, ms, cpu / k * 1000, phys / k * 1000,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000,
		js("(()=>{const g=window.__gl,k=%d,e=Object.entries(g.n).sort((a,b)=>b[1]-a[1]);return 'gl '+Math.round(e.reduce((s,x)=>s+x[1],0)/k)+' ('+e.slice(0,7).map(x=>x[0]+' '+Math.round(x[1]/k)).join(', ')+') '+Math.round(g.b/k/1024)+' KB'})()" % k)])
func _run() -> void:
	for a in OS.get_cmdline_user_args(): if "=" in a and not a.begins_with("--"): opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	js(HOOK)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	if opt.touch == "1": main.with_fingers()
	var demo: Node = main.find_children("*", "WebDemo", true, false)[0] if not main.find_children("*", "WebDemo", true, false).is_empty() else null
	root.get_node("Save").settings.lang = "vi"
	for s: String in opt.scenes.split(","):
		main.play(s)
		await create_timer(float(opt.from)).timeout
		if demo:
			demo.set_process(false)
			demo.level(int(opt.get("level", "2")))
		print("BENCH %s: store of sound %.0f ms, %d nodes, %d sounds, %d lights" % [s, AudioServer.get_output_latency() * 1000.0, get_node_count(), root.find_children("*", "AudioStreamPlayer", true, false).filter(func(q): return q.playing).size() + root.find_children("*", "AudioStreamPlayer3D", true, false).filter(func(q): return q.playing).size(), root.find_children("*", "Light3D", true, false).filter(func(q): return q.is_visible_in_tree()).size()])
		await measure("all")
		if main.fingers:
			main.fingers.process_mode = Node.PROCESS_MODE_DISABLED
			main.fingers.visible = false
			await measure("- fingers")
		main.hud.visible = false
		await measure("- hud")
		main.view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		await measure("- 3D picture")
		if main._print: main._print.render_target_update_mode = SubViewport.UPDATE_DISABLED
		await measure("- screen shader")
		for b in AudioServer.bus_count: for e in AudioServer.get_bus_effect_count(b): AudioServer.set_bus_effect_enabled(b, e, false)
		await measure("- echo, muffle, limiter")
		for a in root.find_children("*", "AudioStreamPlayer", true, false) + root.find_children("*", "AudioStreamPlayer3D", true, false): a.stop()
		await measure("- sounds")
		paused = true
		await measure("- story, physics")
		paused = false
		main.view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		if main._print: main._print.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		main.hud.visible = true
		if main.fingers:
			main.fingers.visible = true
			main.fingers.process_mode = Node.PROCESS_MODE_ALWAYS
		for b in AudioServer.bus_count: for e in AudioServer.get_bus_effect_count(b): AudioServer.set_bus_effect_enabled(b, e, true)
	print("RESULT cost")
	quit()
