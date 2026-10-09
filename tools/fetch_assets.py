"""Download CC0 assets from Poly Haven into godot/assets/cc0/ and write Godot materials for the texture sets.

    python tools/fetch_assets.py            # fetch everything in MANIFEST that is missing
    python tools/fetch_assets.py --force    # fetch again

Every asset is CC0 (public domain). Sources and authors are logged in docs/ASSETS.md anyway.
Textures: albedo + normal (OpenGL) + ARM (AO / roughness / metal = Godot ORM order) -> assets/cc0/materials/<id>.tres
Models:   glTF with its textures -> assets/cc0/models/<id>/<id>.gltf
HDRIs:    .hdr -> assets/cc0/hdri/<id>.hdr
"""
import json
import os
import sys
import urllib.request

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
CC0 = os.path.join(ROOT, "godot", "assets", "cc0")
API = "https://api.polyhaven.com"
_opener = urllib.request.build_opener()
_opener.addheaders = [("User-Agent", "RatWeddingGodot-asset-fetch/1.0")]
urllib.request.install_opener(_opener)

# id -> (resolution, metres covered by one texture repeat, note)
TEXTURES = {
    "brick_floor_003": ("2k", 1.0, "brick yard paving (sân gạch)"),
    "terracotta_floor_tiles": ("2k", 1.0, "indoor terracotta floor tiles"),
    "red_dirt_mud_01": ("2k", 2.0, "red laterite mud, yard and lanes"),
    "brown_mud_leaves_01": ("2k", 2.0, "mud with fallen leaves"),
    "leafy_grass": ("2k", 2.0, "grass ground"),
    "worn_mossy_plasterwall": ("2k", 2.0, "old mossy plaster walls"),
    "yellow_plaster_02": ("2k", 2.0, "yellow lime plaster"),
    "clay_roof_tiles_02": ("2k", 1.5, "clay roof tiles"),
    "weathered_planks": ("2k", 1.5, "old wooden planks, doors"),
    "dark_wooden_planks": ("2k", 1.5, "dark furniture wood"),
    "bamboo_wall": ("1k", 1.0, "woven / split bamboo"),
    "bark_willow": ("1k", 1.0, "tree bark (banyan)"),
    "mossy_rock": ("1k", 1.5, "mossy stone"),
    "mossy_brick": ("2k", 1.5, "mossy brick walls, fences"),
    # junk-built rat homes (playtest 2026-10-09): rat-sized things, so the textures repeat every few centimetres
    "rusty_painted_metal": ("1k", 0.35, "rat homes: old tea tins"),
    "thatch_roof_angled": ("1k", 0.6, "rat homes: straw thatch"),
    "dry_decay_leaves": ("1k", 0.5, "rat homes: dried leaf roofs"),
    "clay_plaster": ("1k", 0.5, "rat homes: broken clay pots"),
    "fabric_pattern_05": ("1k", 0.25, "rat homes: cloth awnings and curtains"),
    "wood_peeling_paint_weathered": ("1k", 0.4, "rat homes: little painted doors"),
}
# ground textures used by the Terrain3D terrain also need their height (displacement) map for height blending
TERRAIN_HEIGHT = ["red_dirt_mud_01", "brown_mud_leaves_01", "leafy_grass", "brick_floor_003"]
HDRIS = {
    "rogland_moonlit_night": ("2k", "moonlit night sky (main)"),
    "qwantani_night_puresky": ("2k", "clear starry night, no ground"),
}
MODELS = {
    "mousetrap": ("1k", "spring mousetrap obstacle (OBS-1)"),
    "street_rat": ("1k", "reference / base for NPC rats"),
    "wicker_basket_01": ("1k", "basket"),
    "wooden_bucket_01": ("1k", "bucket"),
    "ceramic_pot": ("1k", "clay pot"),
    "planter_pot_clay": ("1k", "clay planter"),
    "wooden_crate_01": ("1k", "crate"),
    "rock_moss_set_01": ("1k", "mossy rocks"),
    "root_cluster_01": ("1k", "roots (banyan hamlet)"),
    "tree_stump_01": ("1k", "stump"),
    "grass_medium_01": ("1k", "grass clump"),
    "fern_02": ("1k", "fern"),
    "shrub_01": ("1k", "shrub"),
    "wooden_broom": ("1k", "broom"),
    "chinese_tea_table": ("1k", "tea table"),
    "chinese_stool": ("1k", "stool"),
    "tea_set_01": ("1k", "tea set"),
    "brass_candleholders": ("1k", "altar candle holders"),
}


def get_json(url):
    with urllib.request.urlopen(url, timeout=60) as r:
        return json.load(r)


def download(url, path, force=False):
    if os.path.exists(path) and not force:
        return False
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + ".part"
    urllib.request.urlretrieve(url, tmp)
    os.replace(tmp, path)
    return True


def material_tres(tid, files, tile):
    """Godot ORMMaterial3D text resource using the downloaded maps. Convention: mesh UVs are in METRES (Blender
    `common.cc0_mat`), so uv1_scale = 1 / tile metres."""
    rel = f"res://assets/cc0/textures/{tid}"
    ext = [("albedo", files["diff"]), ("normal", files["nor"]), ("orm", files["arm"])]
    lines = ['[gd_resource type="ORMMaterial3D" format=3]', ""]
    for i, (_, name) in enumerate(ext, 1):
        lines.append(f'[ext_resource type="Texture2D" path="{rel}/{name}" id="{i}"]')
    lines += ["", "[resource]", f'resource_name = "{tid}"',
              'albedo_texture = ExtResource("1")', "normal_enabled = true", 'normal_texture = ExtResource("2")',
              'orm_texture = ExtResource("3")', "texture_filter = 5",
              f"uv1_scale = Vector3({1.0 / tile:.4f}, {1.0 / tile:.4f}, 1)",
              f"metadata/tile_metres = {tile}", ""]
    return "\n".join(lines)


def fetch_texture(tid, res, tile, force):
    f = get_json(f"{API}/files/{tid}")
    colour = f.get("Diffuse") or f["col_01"]                      # fabrics come in colour variants instead
    pick = {"diff": colour[res]["jpg"]["url"], "nor": f["nor_gl"][res]["jpg"]["url"],
            "arm": f["arm"][res]["jpg"]["url"]}
    names = {}
    for k, url in pick.items():
        names[k] = os.path.basename(url)
        download(url, os.path.join(CC0, "textures", tid, names[k]), force)
    mpath = os.path.join(CC0, "materials", f"{tid}.tres")
    os.makedirs(os.path.dirname(mpath), exist_ok=True)
    with open(mpath, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(material_tres(tid, names, tile))
    # "_tri": world-space triplanar version for plain boxes (BoxMesh UVs are 0..1 per face, not metres)
    tri = material_tres(tid, names, tile).replace("[resource]\n", "[resource]\nuv1_triplanar = true\nuv1_world_triplanar = true\n")
    with open(os.path.join(CC0, "materials", f"{tid}_tri.tres"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write(tri)


def fetch_model(mid, res, force):
    f = get_json(f"{API}/files/{mid}")["gltf"][res]["gltf"]
    base = os.path.join(CC0, "models", mid)
    download(f["url"], os.path.join(base, os.path.basename(f["url"])), force)
    for rel, inc in f.get("include", {}).items():
        download(inc["url"], os.path.join(base, rel), force)


def fetch_hdri(hid, res, force):
    f = get_json(f"{API}/files/{hid}")["hdri"][res]["hdr"]
    download(f["url"], os.path.join(CC0, "hdri", f"{hid}.hdr"), force)


def authors(aid):
    try:
        return ", ".join(get_json(f"{API}/info/{aid}").get("authors", {}).keys())
    except Exception:
        return "?"


def main():
    force = "--force" in sys.argv
    rows = []
    for tid, (res, tile, note) in TEXTURES.items():
        print("texture", tid)
        fetch_texture(tid, res, tile, force)
        rows.append(("texture", tid, res, note))
    for tid in TERRAIN_HEIGHT:
        f = get_json(f"{API}/files/{tid}")["Displacement"][TEXTURES[tid][0]]["png"]["url"]
        print("height", tid)
        download(f, os.path.join(CC0, "textures", tid, os.path.basename(f)), force)
    for hid, (res, note) in HDRIS.items():
        print("hdri", hid)
        fetch_hdri(hid, res, force)
        rows.append(("hdri", hid, res, note))
    for mid, (res, note) in MODELS.items():
        print("model", mid)
        fetch_model(mid, res, force)
        rows.append(("model", mid, res, note))
    md = os.path.join(ROOT, "docs", "ASSETS.md")
    keep = ""                                                       # the Sounds section belongs to fetch_sounds.py
    if os.path.exists(md):
        old = open(md, encoding="utf-8").read()
        if "\n## Sounds" in old:
            keep = "\n## Sounds" + old.split("\n## Sounds", 1)[1]
    with open(md, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("# Third-party assets\n\nAll assets are **CC0** (public domain). Fetched by `tools/fetch_assets.py` into "
                 "`godot/assets/cc0/`. Credit is not required; listed here anyway.\n\n"
                 "| Kind | Asset | Res | Use | Source | Author(s) |\n|---|---|---|---|---|---|\n")
        for kind, aid, res, note in rows:
            fh.write(f"| {kind} | {aid} | {res} | {note} | [Poly Haven](https://polyhaven.com/a/{aid}) | {authors(aid)} |\n")
        fh.write(keep)
    print("done:", len(rows), "assets")


if __name__ == "__main__":
    main()
