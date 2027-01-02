extends SceneTree
## Only for the browser: a wall, a yard or a person is made of up to 60 surfaces, one for every texture, and a telephone chokes on so many calls.
## Here the textures go into two stacks (128 and 256 points) and every model gets one surface for all solid ones and one for all with holes. It looks the same.
## Works on a copy of the project (tools/web_lean.sh); steps: "pack" writes lean/*.png, then an import, then "join" writes lean/*.scn.
const MODELS := ["dorm", "lane", "lane_v0", "lane_v1", "village", "kitchen", "school", "classroom", "station", "bus", "junction", "field", "ta_house", "people", "items", "tent", "beasts", "burrow", "drain", "cave", "forge"]
const DYNAMIC := ["mud", "stream", "cloth_dieu", "lantern", "print", "print_stare", "ember", "flame", "tube", "glass"]      ## surfaces the game changes while it runs
const ALIVE := ["village_wall", "laterite", "roof_tile", "thatch", "door_old", "couplet", "red_cloth", "clay", "wood_dark", "brick_lane", "da_ong", "wall_old"]     ## lane.gd, village.gd
const ALIVE_IN := ["lane", "lane_v0", "lane_v1", "village", "kitchen"]
const COLS := 8
const PARTS := ["hips", "legL", "shinL", "legR", "shinR", "torso", "armL", "foreL", "armR", "foreR", "head"]      ## as in person.gd
var CUT: Array
var FOLIAGE: Array
var layer := {}                         ## texture name -> [stack, number]
func _initialize() -> void: _run.call_deferred()
func fits(n: String) -> bool: return n != "" and not (n in DYNAMIC or n.begins_with("back_") or n.begins_with("scene_") or n.begins_with("face_") or n.begins_with("palm")) and FileAccess.file_exists("res://art/tex/%s.png" % n)
func named(m: MeshInstance3D, s: int) -> String: return m.mesh.surface_get_material(s).resource_name if m.mesh.surface_get_material(s) else ""
func meshes(root_: Node) -> Array: return ([root_] if root_ is MeshInstance3D else []) + root_.find_children("*", "MeshInstance3D", true, false)
func scene(n: String) -> Node: return (load("res://art/%s.glb" % n) as PackedScene).instantiate()
func _run() -> void:
	var c: Dictionary = (load("res://scripts/place.gd") as Script).get_script_constant_map()
	CUT = c.CUT
	FOLIAGE = c.FOLIAGE
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://lean"))
	if "pack" in OS.get_cmdline_user_args(): pack_()
	else: join()
	quit()
func pack_() -> void:
	var stacks := {"s": [], "b": [], "p": []}
	var names := {}
	var skin := {}
	for n in MODELS:
		var r := scene(n)
		if n == "people": for m: MeshInstance3D in meshes(r): for s in m.mesh.get_surface_count(): skin[named(m, s)] = 1
		if n != "people": for m: MeshInstance3D in meshes(r): for s in m.mesh.get_surface_count(): if fits(named(m, s)): names[named(m, s)] = 1
		r.free()
	var all := names.keys()
	all.sort()
	for n: String in all:
		var i := Image.load_from_file(ProjectSettings.globalize_path("res://art/tex/%s.png" % n))
		var big := maxi(i.get_width(), i.get_height())
		if big > 256: continue                     # a few posters and maps: they stay as they are
		var k := "s" if big <= 128 and 128 % i.get_width() == 0 and 128 % i.get_height() == 0 else "b"
		i.convert(Image.FORMAT_RGBA8)
		i.fix_alpha_edges()
		var e := 128 if k == "s" else 256
		if i.get_width() != e or i.get_height() != e: i.resize(e, e, Image.INTERPOLATE_NEAREST)
		layer[n] = [k, stacks[k].size()]
		stacks[k].append(i)
	var who := skin.keys()                             # people: everything 128 points; a face is four pictures one after the other
	who.sort()
	for n: String in who:
		var i := Image.load_from_file(ProjectSettings.globalize_path("res://art/tex/%s.png" % n))
		i.convert(Image.FORMAT_RGBA8)
		layer["who:" + n] = [n.begins_with("face_") and i.get_width() == 256, stacks.p.size()]
		if layer["who:" + n][0]: for f in 4: stacks.p.append(i.get_region(Rect2i(f % 2 * 128, f / 2 * 128, 128, 128)))
		else:
			if i.get_width() != 128 or i.get_height() != 128: i.resize(128, 128, Image.INTERPOLATE_NEAREST)
			stacks.p.append(i)
	for k in stacks:
		var e := 256 if k == "b" else 128
		var rows := ceili(stacks[k].size() / float(COLS))
		var sheet := Image.create(COLS * e, rows * e, false, Image.FORMAT_RGBA8)
		for n in stacks[k].size(): sheet.blit_rect(stacks[k][n], Rect2i(0, 0, e, e), Vector2i(n % COLS * e, n / COLS * e))
		sheet.save_png("res://lean/%s.png" % k)
		FileAccess.open("res://lean/%s.png.import" % k, FileAccess.WRITE).store_string("[remap]\n\nimporter=\"2d_array_texture\"\ntype=\"CompressedTexture2DArray\"\n\n[params]\n\ncompress/mode=0\ncompress/channel_pack=0\nmipmaps/generate=true\nmipmaps/limit=-1\nslices/horizontal=%d\nslices/vertical=%d\n" % [COLS, rows])
		print("lean: stack ", k, " ", stacks[k].size(), " textures")
	FileAccess.open("res://lean/layers.json", FileAccess.WRITE).store_string(JSON.stringify(layer))
func join() -> void:
	layer = JSON.parse_string(FileAccess.get_file_as_string("res://lean/layers.json"))
	people()
	for n in MODELS:
		if n == "people": continue
		var r := scene(n)
		var before := 0
		var after := 0
		var done := {}                                     # models share meshes
		for m: MeshInstance3D in meshes(r):
			before += m.mesh.get_surface_count()
			if not done.has(m.mesh): done[m.mesh] = joined(m, n in ALIVE_IN) if m.mesh.get_surface_count() > 1 and not m.name.begins_with("road") else m.mesh
			m.mesh = done[m.mesh]
			after += m.mesh.get_surface_count()
		var p := PackedScene.new()
		p.pack(r)
		var bad := ResourceSaver.save(p, "res://lean/%s.scn" % n, ResourceSaver.FLAG_COMPRESS)
		print("lean: ", n, " ", before, " -> ", after, " surfaces", "" if bad == OK else "  FAILED %d" % bad)
		r.free()
## A person: eleven parts become one mesh; every point knows its part (COLOR.a), the shader moves it (lean_person.gdshader, Person._bones).
func people() -> void:
	var r := scene("people")
	for h in r.get_children():
		var who := String(h.name).get_slice("_", 0)
		var v := PackedVector3Array()
		var no := PackedVector3Array()
		var co := PackedColorArray()
		var uv := PackedVector2Array()
		var u2 := PackedVector2Array()
		var ix := PackedInt32Array()
		for m: MeshInstance3D in meshes(h):
			var part := PARTS.find(String(m.name).get_slice("_", 1))
			for s in m.mesh.get_surface_count():
				var n := named(m, s)
				var q: Array = layer["who:" + n]
				var a: Array = m.mesh.surface_get_arrays(s)
				var from := v.size()
				v.append_array(a[Mesh.ARRAY_VERTEX])
				no.append_array(a[Mesh.ARRAY_NORMAL])
				for i in a[Mesh.ARRAY_VERTEX].size():
					var c: Color = a[Mesh.ARRAY_COLOR][i] if a[Mesh.ARRAY_COLOR] else Color.WHITE
					co.append(Color(c.r, c.g, c.b, part / 15.0))
					uv.append(a[Mesh.ARRAY_TEX_UV][i] * (2.0 if q[0] else 1.0))
					u2.append(Vector2(float(q[1]), 2.0 if q[0] else (0.5 if n in CUT else 0.0)))
				if a[Mesh.ARRAY_INDEX]: for i in a[Mesh.ARRAY_INDEX]: ix.append(from + i)
				else: for i in a[Mesh.ARRAY_VERTEX].size(): ix.append(from + i)
			m.mesh = null
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = no
		arr[Mesh.ARRAY_COLOR] = co
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = u2
		arr[Mesh.ARRAY_INDEX] = ix
		var one := ArrayMesh.new()
		one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mat := StandardMaterial3D.new()
		mat.resource_name = "lean_p_person"
		one.surface_set_material(0, mat)
		var skin := MeshInstance3D.new()
		skin.name = who + "_skin"
		skin.mesh = one
		skin.custom_aabb = AABB(Vector3.ONE * -1.3, Vector3.ONE * 2.6)
		h.add_child(skin)
		skin.owner = r
	var p := PackedScene.new()
	p.pack(r)
	print("lean: people ", r.get_child_count(), " in one piece each", "" if ResourceSaver.save(p, "res://lean/people.scn", ResourceSaver.FLAG_COMPRESS) == OK else "  FAILED")
	r.free()
func joined(m: MeshInstance3D, lane: bool) -> Mesh:
	var groups := {}
	var rest := []
	for s in m.mesh.get_surface_count():
		var n := named(m, s)
		if not layer.has(n) or m.mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			rest.append(s)
			continue
		var hole := 0.30 if n in FOLIAGE else (0.5 if n in CUT or n.begins_with("stain") else 0.0)
		var k := "lean_%s_%s%s" % [layer[n][0], "cut" if hole > 0.0 else "solid", "_alive" if lane and n in ALIVE else ""]
		if not groups.has(k): groups[k] = []
		groups[k].append([s, float(layer[n][1]), hole])
	var out := ArrayMesh.new()
	out.resource_name = m.mesh.resource_name
	for k: String in groups:
		var v := PackedVector3Array()
		var no := PackedVector3Array()
		var co := PackedColorArray()
		var uv := PackedVector2Array()
		var u2 := PackedVector2Array()
		var ix := PackedInt32Array()
		var bo := PackedInt32Array()                          # rats and the cat have bones
		var we := PackedFloat32Array()
		for q in groups[k]:
			var a: Array = m.mesh.surface_get_arrays(q[0])
			var from := v.size()
			var c: int = a[Mesh.ARRAY_VERTEX].size()
			v.append_array(a[Mesh.ARRAY_VERTEX])
			no.append_array(a[Mesh.ARRAY_NORMAL])
			uv.append_array(a[Mesh.ARRAY_TEX_UV])
			if a[Mesh.ARRAY_BONES]:
				bo.append_array(a[Mesh.ARRAY_BONES])
				we.append_array(a[Mesh.ARRAY_WEIGHTS])
			if a[Mesh.ARRAY_COLOR]: co.append_array(a[Mesh.ARRAY_COLOR])
			else:
				var w := PackedColorArray()
				w.resize(c)
				w.fill(Color.WHITE)
				co.append_array(w)
			var l := PackedVector2Array()
			l.resize(c)
			l.fill(Vector2(q[1], q[2]))
			u2.append_array(l)
			if a[Mesh.ARRAY_INDEX]: for i in a[Mesh.ARRAY_INDEX]: ix.append(from + i)
			else: for i in c: ix.append(from + i)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = no
		arr[Mesh.ARRAY_COLOR] = co
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = u2
		arr[Mesh.ARRAY_INDEX] = ix
		if not bo.is_empty():
			arr[Mesh.ARRAY_BONES] = bo
			arr[Mesh.ARRAY_WEIGHTS] = we
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mat := StandardMaterial3D.new()
		mat.resource_name = k
		out.surface_set_material(out.get_surface_count() - 1, mat)
	for s in rest:
		out.add_surface_from_arrays(m.mesh.surface_get_primitive_type(s), m.mesh.surface_get_arrays(s))
		out.surface_set_material(out.get_surface_count() - 1, m.mesh.surface_get_material(s))
	return out
