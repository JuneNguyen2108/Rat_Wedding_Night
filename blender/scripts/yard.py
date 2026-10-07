# Chapter 2 yard and outdoor props (everything outside the house). Each build_* returns (object, [collision objects]).
# Origin = centre of the base; front = -Y; real metres. Run inside Blender via the Blender MCP.
import sys, importlib, random
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *


def K():
    d = {}
    d["brick"] = tex_mat("brick_t", "brick.png", (1.2, 1.2), rough=0.9)
    d["dirt"] = tex_mat("dirt_grass_t", "dirt_grass.png", (2.0, 2.0), rough=1.0)
    d["roof"] = tex_mat("roof_tile_t", "roof_tile.png", (0.8, 0.8), rough=0.8)
    d["wood"] = tex_mat("wood_t", "wood_planks.png", (1.0, 1.0), rough=0.65)
    d["wood_d"] = tex_mat("wood_dark_t", "wood_dark.png", (1.0, 1.0), rough=0.7)
    d["thatch"] = tex_mat("thatch_t", "thatch.png", (0.8, 0.8), rough=1.0)
    d["stone"] = mat("stone", (0.2, 0.19, 0.17), rough=0.95)
    d["stone_l"] = mat("stone_light", (0.13, 0.12, 0.11), rough=0.9)
    d["glaze"] = mat("jar_glaze", (0.085, 0.036, 0.016), rough=0.18)
    d["ochre"] = mat("jar_ochre", (0.3, 0.17, 0.05), rough=0.3)
    d["bamboo"] = mat("bamboo", rough=0.55)
    d["bamboo_g"] = mat("bamboo_green", (0.1, 0.2, 0.05), rough=0.5)
    d["leaf"] = mat("leaf", (0.06, 0.2, 0.045), rough=0.55)
    d["banana"] = mat("banana_leaf", (0.07, 0.3, 0.06), rough=0.45)
    d["grass1"] = mat("grass_a", (0.09, 0.2, 0.05), rough=0.7)
    d["grass2"] = mat("grass_b", (0.14, 0.26, 0.06), rough=0.7)
    d["water"] = mat("well_water", (0.01, 0.03, 0.04), rough=0.04, metal=0.2)
    d["iron"] = mat("iron", (0.05, 0.05, 0.055), rough=0.5, metal=0.5)
    d["twine"] = mat("twine", (0.12, 0.07, 0.03), rough=1.0)
    d["rubber"] = mat("rubber_sandal", (0.02, 0.2, 0.1), rough=0.6)
    d["strap"] = mat("sandal_strap", (0.75, 0.72, 0.65), rough=0.6)
    d["clay"] = mat("clay", (0.38, 0.16, 0.08), rough=0.8)
    d["egg"] = mat("egg", (0.8, 0.7, 0.58), rough=0.45)
    d["moss"] = mat("moss", (0.02, 0.05, 0.018), rough=1.0)
    return d


def _align(direction):
    """Rotation matrix taking +Z onto `direction`."""
    return Vector((0, 0, 1)).rotation_difference(Vector(direction).normalized()).to_matrix().to_4x4()


# ---------------------------------------------------------------- ground, fence, drain
def build_ground():
    """Yard ground slab (dirt + grass patches): 11.2 x 8.0 x 0.2 m. Place with its TOP at ground level."""
    k = K()
    m = Model("yard_ground")
    m.box((11.2, 8.0, 0.2), (0, 0, 0), k["dirt"], 0.0)
    return m.build(), [col_box("yard_ground", (11.2, 8.0, 0.2), (0, 0, 0))]


def build_wall(name, length, gap=0.0):
    """Brick fence wall along X with a tiled cap: length x 0.3 x 1.5 m. gap > 0 leaves an opening underneath."""
    k = M_ = K()
    H, th = 1.5, 0.2
    m = Model(name)
    z0 = gap if gap else 0.0
    if not gap:
        m.box((length, 0.24, 0.1), (0, 0, 0), k["stone"], 0.004)
    m.box((length, th, H - 0.06 - (0.1 if not gap else gap)), (0, 0, 0.1 if not gap else gap), k["brick"], 0.004)
    m.box((length + 0.06, 0.3, 0.06), (0, 0, H - 0.06), k["roof"], 0.004)
    return m.build(), [col_box(name, (length, th, H - z0), (0, 0, z0))]


def build_drain_tunnel():
    """Stone drain tunnel through which the mouse leaves its burrow: inner width 0.31 m, inner height 0.1 m, 0.8 m long.
    Origin at the fence line; it runs towards -Y (outside the yard)."""
    k = K()
    m = Model("drain_tunnel")
    for sx in (-1, 1):
        m.box((0.05, 0.8, 0.1), (sx * 0.18, -0.4, 0), k["stone"], 0.004)
    m.box((0.41, 0.8, 0.03), (0, -0.4, 0.1), k["stone_l"], 0.004)
    m.box((0.3, 0.78, 0.004), (0, -0.4, 0.0), k["moss"], 0.0)                         # damp moss on the floor
    cols = [col_box("drain_wall_l", (0.05, 0.8, 0.1), (-0.18, -0.4, 0)),
            col_box("drain_wall_r", (0.05, 0.8, 0.1), (0.18, -0.4, 0)),
            col_box("drain_roof", (0.41, 0.8, 0.03), (0, -0.4, 0.1))]
    return m.build(), cols


# ---------------------------------------------------------------- yard furniture
def build_well():
    """Brick well with a stone coping and a wooden windlass frame: 1.2 m wide, 1.35 m tall."""
    k = K()
    m = Model("well")
    m.lathe([(0.45, 0.0), (0.45, 0.65), (0.36, 0.65), (0.36, 0.1)], (0, 0, 0), k["brick"], seg=32)
    m.lathe([(0.34, 0.65), (0.5, 0.65), (0.5, 0.71), (0.34, 0.71)], (0, 0, 0), k["stone_l"], seg=32, loop=True)
    m.cyl(0.355, 0.004, (0, 0, 0.3), k["water"], seg=32)
    for sx in (-1, 1):
        m.box((0.07, 0.07, 1.35), (sx * 0.58, 0, 0), k["wood_d"], 0.004)
        m.box((0.16, 0.16, 0.05), (sx * 0.58, 0, 0), k["stone"], 0.004)
    m.box((1.3, 0.07, 0.07), (0, 0, 1.28), k["wood"], 0.004)
    m.cyl(0.035, 0.9, (0, 0, 1.2 - 0.45), k["wood"], seg=12, rot=Matrix.Rotation(math.pi / 2, 4, "Y"))   # windlass roller (centre z = 1.2)
    m.cyl(0.005, 0.5, (0.12, 0, 0.62), k["twine"], seg=6)                                            # rope
    m.box((0.06, 0.04, 0.2), (0.4, 0.03, 1.12), k["iron"], 0.002)                                      # crank
    cols = [col_cyl("well_body", 0.5, 0.71, (0, 0, 0), seg=20),
            col_box("well_post_l", (0.08, 0.08, 1.35), (-0.58, 0, 0)), col_box("well_post_r", (0.08, 0.08, 1.35), (0.58, 0, 0))]
    return m.build(), cols


def build_jar(name, r, h):
    """Glazed water jar (chum) with a wooden lid. Slippery: not climbable."""
    k = K()
    m = Model(name)
    prof = [(0.62 * r, 0.0), (0.9 * r, 0.08 * h), (1.05 * r, 0.35 * h), (1.0 * r, 0.62 * h), (0.75 * r, 0.85 * h),
            (0.55 * r, 0.93 * h), (0.6 * r, 0.955 * h), (0.5 * r, 0.96 * h)]
    m.lathe(prof, (0, 0, 0), k["glaze"], seg=32)
    m.lathe([(1.045 * r, 0.3 * h), (1.06 * r, 0.33 * h), (1.06 * r, 0.37 * h), (1.045 * r, 0.4 * h)], (0, 0, 0), k["ochre"], seg=32, loop=True)
    m.cyl(0.62 * r, 0.04, (0, 0, 0.955 * h), k["wood"], seg=24, bevel=0.003)
    m.cyl(0.06 * r, 0.03, (0, 0, 0.955 * h + 0.04), k["wood_d"], seg=10)
    return m.build(), [col_cyl(name, r * 1.02, h + 0.04, (0, 0, 0), seg=20)]


def build_haystack():
    """Straw stack (đống rơm): 1.5 m wide, 0.62 m tall."""
    k = K()
    m = Model("haystack")
    m.lathe([(0.75, 0.0), (0.72, 0.12), (0.6, 0.3), (0.4, 0.48), (0.15, 0.58), (0.03, 0.62)], (0, 0, 0), k["thatch"], seg=24)
    return m.build(), [col_cyl("haystack", 0.58, 0.46, (0, 0, 0), seg=16)]


def build_coop():
    """Bamboo chicken coop with a thatch roof, perch and nest box: 1.16 x 0.9 x 0.82 m. The front wall starts 6 cm above
    the ground, a mouse-sized gap. Front = -Y."""
    k = K()
    W, D, H = 1.0, 0.75, 0.75
    m = Model("chicken_coop")
    m.box((W, D, 0.02), (0, 0, 0.05), k["wood"], 0.003)                                          # floor board
    m.box((W - 0.1, D - 0.1, 0.03), (0, 0, 0.07), k["thatch"], 0.004)                              # straw bedding
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.cyl(0.022, H, (sx * W / 2, sy * D / 2, 0.0), k["bamboo"], seg=8)
    for z in (0.22, 0.45, 0.7):                                                                     # rails
        for sy in (-1, 1):
            m.box((W, 0.02, 0.022), (0, sy * D / 2, z), k["bamboo"], 0.002)
        for sx in (-1, 1):
            m.box((0.02, D, 0.022), (sx * W / 2, 0, z), k["bamboo"], 0.002)
    n = int(W / 0.05)
    for i in range(n):                                                                              # slats: back, front
        x = -W / 2 + 0.03 + i * (W - 0.06) / (n - 1)
        m.cyl(0.008, H - 0.06, (x, D / 2, 0.06), k["bamboo"], seg=6)
        m.cyl(0.008, H - 0.06, (x, -D / 2, 0.06), k["bamboo"], seg=6)
    n = int(D / 0.05)
    for i in range(n):                                                                              # slats: sides
        y = -D / 2 + 0.03 + i * (D - 0.06) / (n - 1)
        for sx in (-1, 1):
            m.cyl(0.008, H - 0.06, (sx * W / 2, y, 0.06), k["bamboo"], seg=6)
    m.cyl(0.015, W - 0.06, (0, 0.05, 0.36 - (W - 0.06) / 2), k["wood_d"], seg=8, rot=Matrix.Rotation(math.pi / 2, 4, "Y"))   # perch (centre z = 0.36)
    m.box((W + 0.16, D + 0.16, 0.05), (0, 0, H), k["thatch"], 0.01)                                # roof
    m.box((W + 0.16, 0.12, 0.05), (0, 0, H + 0.05), k["thatch"], 0.01)
    # nest box in the back-left corner (open towards the front)
    m.box((0.3, 0.26, 0.02), (-0.28, 0.2, 0.09), k["wood"], 0.002)
    m.box((0.3, 0.02, 0.17), (-0.28, 0.32, 0.09), k["wood"], 0.002)
    for sx in (-1, 1):
        m.box((0.02, 0.26, 0.15), (-0.28 + sx * 0.14, 0.2, 0.09), k["wood"], 0.002)
    m.lathe([(0.1, 0.11), (0.095, 0.14), (0.06, 0.17), (0.03, 0.18)], (-0.28, 0.2, 0), k["thatch"], seg=12)
    cols = [col_box("coop_floor", (W, D, 0.02), (0, 0, 0.05)),
            col_box("coop_back", (W, 0.03, H - 0.05), (0, D / 2, 0.05)),
            col_box("coop_side_l", (0.03, D, H - 0.05), (-W / 2, 0, 0.05)),
            col_box("coop_side_r", (0.03, D, H - 0.05), (W / 2, 0, 0.05)),
            col_box("coop_front", (W, 0.03, H - 0.06), (0, -D / 2, 0.06)),
            col_box("coop_roof", (W + 0.16, D + 0.16, 0.1), (0, 0, H)),
            col_box("coop_nest_floor", (0.3, 0.26, 0.02), (-0.28, 0.2, 0.09)),
            col_box("coop_nest_back", (0.3, 0.03, 0.17), (-0.28, 0.32, 0.09)),
            col_box("coop_nest_side_l", (0.02, 0.26, 0.15), (-0.42, 0.2, 0.09)),
            col_box("coop_nest_side_r", (0.02, 0.26, 0.15), (-0.14, 0.2, 0.09))]
    return m.build(), cols


# ---------------------------------------------------------------- plants (no collision)
def build_grass_tuft(name, seed, tall):
    k = K()
    rnd = random.Random(seed)
    m = Model(name)
    for i in range(34):
        a = rnd.random() * math.tau
        r = rnd.random() * 0.045
        h = tall * (0.55 + 0.45 * rnd.random())
        m.blade((math.cos(a) * r, math.sin(a) * r, 0), h, 0.016, rnd.random() * math.tau, h * (0.2 + 0.5 * rnd.random()),
                k["grass1"] if i % 2 else k["grass2"])
    return m.build(), []


def build_bamboo_clump(name, seed):
    """Clump of tall bamboo (background): ~5 m tall, 1 m wide."""
    k = K()
    rnd = random.Random(seed)
    m = Model(name)
    for i in range(9):
        a = rnd.random() * math.tau
        r = 0.12 + rnd.random() * 0.3
        base = Vector((math.cos(a) * r, math.sin(a) * r, 0))
        h = 3.8 + rnd.random() * 1.6
        tilt = 0.04 + rnd.random() * 0.1
        d = Vector((math.cos(a) * math.sin(tilt), math.sin(a) * math.sin(tilt), math.cos(tilt)))
        rad = 0.018 + rnd.random() * 0.012
        center = base + d * (h / 2)
        m.cyl(rad, h, (center.x, center.y, center.z - h / 2), k["bamboo_g"], r_top=rad * 0.7, seg=8, rot=_align(d))
        for t in [0.12 * h + j * 0.42 for j in range(int(h / 0.42))]:                                # nodes
            p = base + d * t
            m.cyl(rad * 1.25, 0.018, (p.x, p.y, p.z - 0.009), k["bamboo"], seg=8, rot=_align(d))
        for j in range(int(h * 4)):                                                                    # leaves on the upper part
            t = h * (0.55 + 0.45 * rnd.random())
            p = base + d * t
            phi = rnd.random() * math.tau
            q = p + Vector((math.cos(phi) * 0.3, math.sin(phi) * 0.3, -0.1 - 0.1 * rnd.random()))
            m.beam(tuple(p), tuple(q), 0.04, 0.004, k["leaf"], 0)
    return m.build(), []


def build_banana_plant(name, seed):
    """Banana plant (cây chuối): 1.2 m trunk, six drooping leaves. ~2.6 m tall, 2 m wide."""
    k = K()
    rnd = random.Random(seed)
    m = Model(name)
    m.cyl(0.1, 1.3, (0, 0, 0), k["banana"], r_top=0.065, seg=14)
    for i in range(6):
        phi = i * math.tau / 6 + rnd.random() * 0.5
        d = Vector((math.cos(phi), math.sin(phi), 0))
        p = Vector((0, 0, 1.28))
        widths = (0.3, 0.34, 0.3, 0.2)
        for seg, w in enumerate(widths):
            up = 0.2 - 0.12 * seg
            q = p + d * 0.34 + Vector((0, 0, up - 0.02 * seg * seg))
            m.beam(tuple(p), tuple(q), w, 0.006, k["banana"], 0)
            p = q
    return m.build(), []


# ---------------------------------------------------------------- loose, touchable props (dynamic in Godot)
def build_pebble(name, r, seed):
    k = K()
    rnd = random.Random(seed)
    stone = mat(f"pebble_{seed}", (0.2 + rnd.random() * 0.06, 0.19 + rnd.random() * 0.05, 0.17 + rnd.random() * 0.04), rough=0.9)
    m = Model(name)
    m.sphere(r, (0, 0, 0), stone, scale=(1.0, 0.85, 0.7), seg=12, rings=8)
    for v in m.bm.verts:
        f = 1 + 0.22 * (rnd.random() - 0.5) * 2
        v.co.x *= f
        v.co.y *= 1 + 0.15 * (rnd.random() - 0.5)
        v.co.z *= f
    lo = min(v.co.z for v in m.bm.verts)
    for v in m.bm.verts:
        v.co.z -= lo
    return m.build(sharp_deg=50), []


def build_sandal():
    """Rubber sandal (dép): 0.1 x 0.27 x 0.05 m."""
    k = K()
    m = Model("sandal")
    m.box((0.085, 0.11, 0.016), (0, 0.07, 0), k["rubber"], 0.005)
    m.box((0.1, 0.17, 0.016), (0, -0.065, 0), k["rubber"], 0.006)
    m.box((0.016, 0.03, 0.03), (0, -0.07, 0.016), k["strap"], 0.003)
    for sx in (-1, 1):
        m.beam((sx * 0.005, -0.065, 0.034), (sx * 0.046, 0.0, 0.016), 0.014, 0.008, k["strap"], 0.002)
    return m.build(), []


def build_bowl():
    k = K()
    m = Model("clay_bowl")
    m.lathe([(0.035, 0.0), (0.04, 0.004), (0.075, 0.055), (0.078, 0.06), (0.072, 0.06), (0.068, 0.052), (0.032, 0.008)],
            (0, 0, 0), k["clay"], seg=28)
    return m.build(), []


def build_bucket():
    """Small wooden bucket with iron bands and a rope handle: 0.26 x 0.26 x 0.44 m."""
    k = K()
    m = Model("bucket")
    m.lathe([(0.11, 0.0), (0.13, 0.24), (0.122, 0.24), (0.104, 0.02)], (0, 0, 0), k["wood_d"], seg=24)
    for z in (0.05, 0.19):
        r = 0.11 + 0.02 * z / 0.24 + 0.002
        m.cyl(r, 0.018, (0, 0, z), k["iron"], seg=24)
    pts = [(0.13 * math.cos(a), 0.0, 0.24 + 0.2 * math.sin(a)) for a in [math.pi * i / 8 for i in range(9)]]
    for a, b in zip(pts, pts[1:]):
        m.beam(a, b, 0.012, 0.012, k["twine"], 0.001)
    return m.build(), []


def build_egg():
    k = K()
    m = Model("egg")
    m.sphere(0.022, (0, 0, 0.03), k["egg"], scale=(1, 1, 1.36), seg=14, rings=10)
    return m.build(), []


# ---------------------------------------------------------------- ramps, paving
def build_ramp(name, width, length, thick, kind):
    k = K()
    m = Model(name)
    m.box((width, length, thick), (0, 0, 0), k["roof"] if kind == "tile" else k["wood"], 0.004)
    return m.build(), [col_box(name, (width, length, thick), (0, 0, 0))]


def build_flagstone(name, w, d, seed):
    k = K()
    rnd = random.Random(seed)
    m = Model(name)
    m.box((w, d, 0.012), (0, 0, 0), k["stone_l"], 0.004, rot_z=rnd.random() * 0.4)
    m.box((w * 0.7, d * 0.8, 0.012), (rnd.random() * 0.04, rnd.random() * 0.04, 0), k["stone_l"], 0.004, rot_z=rnd.random())
    return m.build(), []


YARD = {
    "yard_ground": build_ground,
    "wall_side": lambda: build_wall("wall_side", 7.4),
    "wall_front_a": lambda: build_wall("wall_front_a", 1.35),
    "wall_front_b": lambda: build_wall("wall_front_b", 8.95),
    "wall_drain_lintel": lambda: build_wall("wall_drain_lintel", 0.3, gap=0.08),
    "drain_tunnel": build_drain_tunnel,
    "well": build_well,
    "jar_large": lambda: build_jar("jar_large", 0.28, 0.62),
    "jar_medium": lambda: build_jar("jar_medium", 0.22, 0.5),
    "haystack": build_haystack,
    "chicken_coop": build_coop,
    "grass_tuft_a": lambda: build_grass_tuft("grass_tuft_a", 11, 0.26),
    "grass_tuft_b": lambda: build_grass_tuft("grass_tuft_b", 12, 0.34),
    "grass_tuft_c": lambda: build_grass_tuft("grass_tuft_c", 13, 0.18),
    "bamboo_clump_a": lambda: build_bamboo_clump("bamboo_clump_a", 21),
    "bamboo_clump_b": lambda: build_bamboo_clump("bamboo_clump_b", 22),
    "banana_plant": lambda: build_banana_plant("banana_plant", 31),
    "pebble_a": lambda: build_pebble("pebble_a", 0.02, 1),
    "pebble_b": lambda: build_pebble("pebble_b", 0.015, 2),
    "pebble_c": lambda: build_pebble("pebble_c", 0.025, 3),
    "sandal": build_sandal,
    "clay_bowl": build_bowl,
    "bucket": build_bucket,
    "egg": build_egg,
    "tile_ramp": lambda: build_ramp("tile_ramp", 0.14, 1.06, 0.03, "tile"),
    "wood_ramp": lambda: build_ramp("wood_ramp", 0.12, 1.06, 0.025, "wood"),
    "flagstone_a": lambda: build_flagstone("flagstone_a", 0.34, 0.24, 5),
    "flagstone_b": lambda: build_flagstone("flagstone_b", 0.28, 0.3, 6),
}
