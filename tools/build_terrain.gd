# Builds the village terrain (Terrain3D) from the layout: packed CC0 ground textures, heights, texture painting.
#   godot --headless --path godot --script res://../tools/build_terrain.gd
# Output: godot/assets/terrain/ (textures/*.res, assets.tres, data/ regions). The village scene uses them.
extends SceneTree

const OUT := "res://assets/terrain/"
const SPACING := 0.25                       # metres between terrain vertices
# Terrain3D places an imported image at the corner of the 64 m region containing its position, so the image starts
# exactly on the region grid and covers whole regions: x -64..64, z -192..64 (the village is x -36..44, z -132..16).
const X0 := -64.0
const Z0 := -192.0
const W := 128.0                            # metres east
const D := 256.0                            # metres south
## id, metres per texture repeat
const TEX := [["red_dirt_mud_01", 2.0], ["brown_mud_leaves_01", 2.0], ["leafy_grass", 2.5], ["brick_floor_003", 1.2]]
enum { MUD, LEAVES, GRASS, BRICK }

var noise := FastNoiseLite.new()
var noise2 := FastNoiseLite.new()
var paint := FastNoiseLite.new()

func _initialize() -> void:
	for d in ["textures", "data"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT + d))
	noise.seed = 3
	noise.frequency = 0.35
	noise2.seed = 9
	noise2.frequency = 2.2
	paint.seed = 21
	paint.frequency = 0.25
	var assets := _pack_textures()
	ResourceSaver.save(assets, OUT + "assets.tres")
	var terrain := Terrain3D.new()
	terrain.vertex_spacing = SPACING
	terrain.assets = assets
	root.add_child(terrain)
	await process_frame
	var imgs := _maps()
	terrain.data.import_images(imgs, Vector3(X0, 0, Z0), 0.0, 1.0)
	terrain.data.save_directory(OUT + "data")
	print("terrain: %d regions, height range %s" % [terrain.data.get_region_count(), str(terrain.data.get_height_range())])
	quit()

func _file(dir: String, keys: Array) -> String:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".import"):
			continue
		for k in keys:
			if k in f:
				return dir + f
	return ""

## Terrain3D wants albedo + height in alpha, and normal + roughness in alpha (all the same size, with mipmaps).
func _pack_textures() -> Terrain3DAssets:
	var assets := Terrain3DAssets.new()
	for i in TEX.size():
		var id: String = TEX[i][0]
		var dir := ProjectSettings.globalize_path("res://assets/cc0/textures/%s/" % id)
		var alb := Image.load_from_file(_file(dir, ["_diff"]))
		var hgt := Image.load_from_file(_file(dir, ["_disp", "displacement"]))
		var nor := Image.load_from_file(_file(dir, ["_nor_gl"]))
		var arm := Image.load_from_file(_file(dir, ["_arm"]))
		for img in [alb, hgt, nor, arm]:
			img.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
			if img.get_format() != Image.FORMAT_RGB8:
				img.convert(Image.FORMAT_RGB8)
		var ah := Terrain3DUtil.pack_image(alb, hgt, false, false, false, 0)        # height from R
		var nr := Terrain3DUtil.pack_image(nor, arm, false, false, false, 1)        # roughness from G of ARM
		var tex := []
		for pair in [[ah, "alb_h"], [nr, "nrm_r"]]:
			var img: Image = pair[0]
			img.generate_mipmaps()
			img.compress(Image.COMPRESS_S3TC, Image.COMPRESS_SOURCE_GENERIC)
			var it := ImageTexture.create_from_image(img)
			var path := OUT + "textures/%s_%s.res" % [id, pair[1]]
			ResourceSaver.save(it, path)
			tex.append(load(path))
		var ta := Terrain3DTextureAsset.new()
		ta.name = id
		ta.id = i
		ta.albedo_texture = tex[0]
		ta.normal_texture = tex[1]
		ta.uv_scale = 1.0 / float(TEX[i][1])
		ta.detiling_rotation = 0.3
		assets.set_texture(i, ta)
		print("packed ", id)
	return assets

## Height (metres) and texture painting for a ground point, from the village layout (tools/make_village.py).
func _height(x: float, z: float) -> float:
	if _in(x, z, -30, -60.7, -26, -53.7):                                # the Lý garden pond: a hollow 0.3 m deep
		var e := minf(minf(x + 30, -26 - x), minf(z + 60.7, -53.7 - z))
		return -0.3 * smoothstep(0.0, 0.8, e)
	if _in(x, z, -12, -24, 12, -6) or _in(x, z, -5, -84, 27, -62) or _in(x, z, -40, -51.7, -3, -25.3) or _in(x, z, -24, -25.3, -12, -6):
		return 0.0                                                       # flat: square, đình, the Lý compound and alley
	var h := noise.get_noise_2d(x, z) * 0.025 + noise2.get_noise_2d(x, z) * 0.008
	if _in(x, z, -0.5, -46, 2.6, -24):
		h *= 0.4                                                         # the lane's beaten path
	var r := Vector2(x, z - 2.0).length()                                # mound round the banyan
	h += 0.15 * (1.0 - smoothstep(1.5, 6.0, r))
	if _in(x, z, 3.6, -45.5, 5.4, -24.5):                                 # the ditch along the lane
		var across := 1.0 - absf(x - 4.5) / 0.9
		var along := smoothstep(-45.5, -44.5, z) * (1.0 - smoothstep(-25.5, -24.5, z))
		h -= 0.22 * smoothstep(0.0, 0.6, across) * along
	return h

func _texture(x: float, z: float) -> Array:                              # [base, overlay, blend 0..1]
	var n := paint.get_noise_2d(x, z) * 0.5 + 0.5
	if _in(x, z, -12, -24, 12, -6) or _in(x, z, -5, -84, 27, -62):
		return [BRICK, MUD, clampf((n - 0.72) * 4.0, 0.0, 0.6)]          # brick paving with mud in the cracks
	if _in(x, z, -3, -46, 7, -24):
		return [LEAVES, GRASS, clampf((n - 0.55) * 3.0, 0.0, 1.0)]
	if _in(x, z, -40, -51.7, -3, -25.3) or _in(x, z, -24, -25.3, -12, -6):
		return [MUD, LEAVES, clampf((n - 0.6) * 3.0, 0.0, 0.8)]        # the Lý yard and alley: beaten mud
	if _in(x, z, -40, -61.7, -3, -51.7):
		return [GRASS, MUD, clampf((n - 0.55) * 3.0, 0.0, 1.0)]        # the back garden
	if _in(x, z, -12, -6, 12, 12) or _in(x, z, -3, -62, 23, -46):
		return [MUD, GRASS, clampf((n - 0.6) * 3.0, 0.0, 1.0)]
	return [GRASS, MUD, clampf((n - 0.5) * 2.5, 0.0, 1.0)]

func _in(x: float, z: float, x0: float, z0: float, x1: float, z1: float) -> bool:
	return x >= x0 and x <= x1 and z >= z0 and z <= z1

func _maps() -> Array:
	var w := int(W / SPACING)
	var d := int(D / SPACING)
	var height := Image.create(w, d, false, Image.FORMAT_RF)
	var control := Image.create(w, d, false, Image.FORMAT_RF)
	for j in d:
		for i in w:
			var x := X0 + i * SPACING
			var z := Z0 + j * SPACING
			height.set_pixel(i, j, Color(_height(x, z), 0, 0, 1))
			var t := _texture(x, z)
			var bits: int = Terrain3DUtil.enc_base(t[0]) | Terrain3DUtil.enc_overlay(t[1]) | Terrain3DUtil.enc_blend(int(t[2] * 255.0))
			control.set_pixel(i, j, Color(Terrain3DUtil.as_float(bits), 0, 0, 1))
	return [height, control, null]
