class_name WebDemo extends Node
## Only in the browser: keeps the picture moving on weak computers, and copes with the mouse, which a browser gives and takes as it likes.
const SLOW := 40.0                    ## fewer pictures a second than this, twice running, and something is left out
const LOOK := 2.5                     ## seconds for each look at the speed
var main: Control
var less := 0                         ## 0 everything, 1 no glow, 2 lamps throw no shadows, 3 the sun neither and far things are left out, 4 a smaller picture and fewer plants, 5 smaller still, 6 and 7 for computers without a graphics card
var _n := 0
var _sum := 0.0
var _bad := 0
var _room: Place
var _near: OmniLight3D
var _wait := 0.0
var _was := 0.0                       ## speed before the last step down
var _stop := false                    ## in this place a poorer picture does not make it faster
var _good := 0
var _fine := 0
var _had := false                     ## the browser had given us the mouse

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	main.print_small()
	_fine = main.view.anisotropic_filtering_level
	_guess()
	if OS.has_feature("web"):
		JavaScriptBridge.eval(FileAccess.get_file_as_string("res://data/phone.js.txt"))
		if JavaScriptBridge.eval("window.__phone.touch", true):
			less = maxi(less, 3)
			main.with_fingers.call_deferred()
	get_tree().node_added.connect(func(n: Node): if n is Light3D: _dim.call_deferred(n))
## Where to begin: what the browser says about the graphics card, and what this computer needed last time (one step better, in case something else was busy then).
func _guess() -> void:
	if not OS.has_feature("web"): return
	var card := str(JavaScriptBridge.eval("(()=>{try{const g=document.createElement('canvas').getContext('webgl2');const x=g.getExtension('WEBGL_debug_renderer_info');const n=g.getParameter(x?x.UNMASKED_RENDERER_WEBGL:g.RENDERER);const l=g.getExtension('WEBGL_lose_context');if(l)l.loseContext();return n}catch(e){return ''}})()", true)).to_lower()
	var was: Variant = JavaScriptBridge.eval("(()=>{try{return parseInt(localStorage.getItem('rat_picture')||'0')}catch(e){return 0}})()", true)
	less = clampi(int(was) - 1 if was != null else 0, 0, TOP)
	for k: String in ["swiftshader", "llvmpipe", "softpipe", "basic render", "software"]: if k in card:
		less = maxi(less, TOP - 1)
		_tell("Trình duyệt đang vẽ hình không có card đồ họa nên game sẽ chậm. Hãy bật “Sử dụng tăng tốc phần cứng” trong Cài đặt > Hệ thống rồi mở lại trình duyệt.<br>This browser draws without the graphics card, so the game will be slow. Turn on “Use hardware acceleration” in Settings > System and restart the browser.")
	for k: String in ["intel", "mali", "adreno", "powervr"]: if k in card and not "arc" in card: less = maxi(less, 1)
	print("web demo: ", card, ", picture level ", less)
## A line of the page itself, above the game; a click takes it away, or 20 seconds.
func _tell(words: String) -> void:
	JavaScriptBridge.eval("(()=>{const d=document.createElement('div');d.innerHTML=%s;d.style.cssText='position:fixed;top:0;left:0;right:0;z-index:9;padding:10px 16px;background:#23160f;color:#e8d3ad;font:15px/1.45 sans-serif;text-align:center;cursor:pointer';d.onclick=()=>d.remove();setTimeout(()=>d.remove(),20000);document.body.appendChild(d)})()" % JSON.stringify(words))
func _remember() -> void:
	if OS.has_feature("web"): JavaScriptBridge.eval("try{localStorage.setItem('rat_picture','%d')}catch(e){}" % less)
## Lamps come and go: each is told what this computer can bear.
func _dim(l: Light3D) -> void:
	if not is_instance_valid(l): return
	if l is OmniLight3D and (l.shadow_enabled or l.has_meta("casts")):       # six drawings of the room for each such lamp: only the nearest may
		if not l.has_meta("casts"): l.set_meta("casts", true)
		l.shadow_enabled = l == _near and less < 2
	elif less >= (3 if l is DirectionalLight3D else 2): l.shadow_enabled = false
## The lamp nearest to him; another one only takes over when it is clearly nearer.
func _nearest() -> void:
	var eye: Vector3 = main.player.cam.global_position
	var best: OmniLight3D = _near if is_instance_valid(_near) and _near.is_visible_in_tree() else null
	for l: OmniLight3D in main.view.find_children("*", "OmniLight3D", true, false):
		if not l.has_meta("casts") or not l.is_visible_in_tree() or l.light_energy < 0.05 or l == best: continue
		if not best or l.global_position.distance_to(eye) + 1.5 < best.global_position.distance_to(eye): best = l
	if best == _near: return
	if is_instance_valid(_near): _near.shadow_enabled = false
	_near = best
	if best: best.shadow_enabled = less < 2

func _process(dt: float) -> void:
	if Save.touch and OS.has_feature("web"): _upright(dt)
	if not main.playing: return
	if main.room != _room:
		_room = main.room
		_near = null
		_wait = 0.0
		_stop = false
		_was = 0.0
		if _good >= 4 and less > (3 if Save.touch else 0) and _wish() < 0:        # it ran easily: a little more in the next place
			less -= 1
			_remember()
		_good = 0
		_spare()
		_rest()
	_wait -= dt
	if _wait <= 0.0:
		_wait = 0.4
		_nearest()
	if _wish() >= 0 and _wish() != less:
		less = _wish()
		_spare()
	var caught := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if get_tree().paused:
		_had = false
		_rest()
		return
	if _had and not caught:                # Esc: the browser takes the mouse and says nothing to the game
		main.pause(true)
		return
	_had = caught
	if dt > 0.4: return                    # loading, or the page was hidden
	_n += 1
	_sum += dt
	if _sum < LOOK: return
	var fps := _n / _sum
	_rest()
	_good = _good + 1 if fps > 56.0 else 0
	_bad = _bad + (2 if fps < 28.0 else 1) if fps < (SLOW if less < 3 else 34.0) else 0      # from level 3 on the picture itself suffers: only for 30 a second
	if _bad < 2 or less >= TOP or _stop or _wish() >= 0: return
	_bad = 0
	if (less > 4 or Save.touch) and _was > 0.0 and fps < _was * 1.06:      # it did not help: the computer is busy with something else
		less -= 1
		_stop = true
	else: less = mini(TOP, less + (2 if fps < 22.0 else 1))
	_was = fps
	_spare()
	_remember()
	print("web demo: ", roundi(fps), " pictures a second, level ", less)

## The page covers the game while the telephone stands upright or its own bars are to be seen: then the game waits.
var _peep := 0.0
func _upright(dt: float) -> void:
	_peep -= dt
	if _peep > 0.0: return
	_peep = 0.25
	if main.playing and not get_tree().paused and JavaScriptBridge.eval("window.__phone.gate", true): main.pause(true)
## Settings, "Picture quality": -1 when the game itself decides.
func _wish() -> int: return [-1, 5, 3 if not Save.touch else 4, 1 if not Save.touch else 2][int(Save.settings.gfx)]
func _rest() -> void:
	_n = 0
	_sum = 0.0

## A browser hands over the mouse only after a click, and not at once after Esc.
func _input(e: InputEvent) -> void:
	if not Save.touch and e is InputEventMouseButton and e.pressed and main.playing and not get_tree().paused and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		main.mouse(true)
		get_viewport().set_input_as_handled()

## The picture itself: 480 x 360, then 384 x 288, then 288 x 216. The words stay sharp until the last level but one.
const SIZE: Array = [1.0, 1.0, 1.0, 1.0, 0.8, 0.6, 0.5, 0.4]
const TOP := 7
func level(n: int) -> void:
	less = n
	_spare()
func _spare() -> void:
	if not is_instance_valid(_room): _room = main.room
	if not is_instance_valid(_room): return
	if less > 0: _room.env.glow_enabled = false
	main.view.anisotropic_filtering_level = Viewport.ANISOTROPY_DISABLED if less >= 5 else _fine
	for l: Light3D in main.view.find_children("*", "Light3D", true, false): _dim(l)
	if not _room is Field: main.player.cam.far = 45.0 if less >= 3 else 90.0
	if _room is Field: _room.thin(less)
	main.scale_picture(SIZE[less])
	_canvas()
## The page itself is drawn with fewer points on very fine screens (4K, telephones, Macs); the browser enlarges it.
func _canvas() -> void:
	if not OS.has_feature("web"): return
	var tall: int = [2160, 1440, 1080, 1080, 900, 720, 600, 480][less]
	JavaScriptBridge.eval("(()=>{const o=window.__dpr||(window.__dpr=window.devicePixelRatio||1);const r=Math.min(o,%d/Math.max(1,window.innerHeight));if(Math.abs(r-window.devicePixelRatio)>0.01){Object.defineProperty(window,'devicePixelRatio',{configurable:true,get:()=>r});window.dispatchEvent(new Event('resize'))}})()" % tall)
