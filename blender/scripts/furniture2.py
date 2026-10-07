# More Chapter 2 furniture: bedroom (left room), kitchen (right room), and shared items also used in the yard.
# Each build_* returns (object, [collision objects]). Origin = centre of the base, front = -Y, real metres.
import sys, importlib, math, random
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common, props
importlib.reload(common)
importlib.reload(props)
from common import *

ROT_X = Matrix.Rotation(math.pi / 2, 4, "X")     # turns a Z-cylinder to run along Y (for knobs on a front face)


def build_stool():
    """Round wooden stool (ghe dau): 0.34 x 0.34 x 0.32 m."""
    k = props.M()
    m = Model("stool")
    m.cyl(0.17, 0.04, (0, 0, 0.28), k["wood"], seg=20, bevel=0.004)
    cols = [col_cyl("stool_seat", 0.17, 0.04, (0, 0, 0.28), seg=12)]
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        m.beam((sx * 0.11, sy * 0.11, 0), (sx * 0.075, sy * 0.075, 0.29), 0.036, 0.036, k["wood_d"], 0.003)
        cols.append(col_box(f"stool_leg{i}", (0.045, 0.045, 0.28), (sx * 0.09, sy * 0.09, 0)))
    m.box((0.18, 0.02, 0.02), (0, -0.09, 0.12), k["wood_d"], 0.002)
    m.box((0.18, 0.02, 0.02), (0, 0.09, 0.12), k["wood_d"], 0.002)
    return m.build(), cols


def build_chest():
    """Wooden storage chest with brass fittings: 0.84 x 0.49 x 0.5 m."""
    k = props.M()
    m = Model("wooden_chest")
    m.box((0.8, 0.45, 0.32), (0, 0, 0.07), k["wood_d"], 0.008)
    m.box((0.84, 0.49, 0.07), (0, 0, 0.39), k["wood"], 0.012)
    m.box((0.78, 0.43, 0.04), (0, 0, 0.46), k["wood"], 0.02)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.box((0.07, 0.07, 0.07), (sx * 0.35, sy * 0.19, 0), k["wood_d"], 0.004)
    for x in (-0.27, 0.27):
        m.box((0.05, 0.012, 0.4), (x, -0.231, 0.07), k["brass"], 0.002)
        m.box((0.05, 0.012, 0.4), (x, 0.231, 0.07), k["brass"], 0.002)
    m.box((0.07, 0.014, 0.1), (0, -0.236, 0.29), k["brass"], 0.003)
    for sx in (-1, 1):
        m.box((0.02, 0.06, 0.02), (sx * 0.43, 0, 0.3), k["brass"], 0.002)
    return m.build(), [col_box("chest", (0.84, 0.49, 0.5), (0, 0, 0))]


def build_dresser():
    """Low dresser with two drawers and a bronze mirror: 0.95 x 0.5 x 1.25 m."""
    k = props.M()
    m = Model("dresser")
    w, wd = k["wood"], k["wood_d"]
    glass = mat("mirror_glass", (0.35, 0.38, 0.4), rough=0.05, metal=0.4)
    m.box((0.95, 0.5, 0.04), (0, 0, 0.7), w, 0.006)
    m.box((0.9, 0.46, 0.5), (0, 0, 0.2), wd, 0.006)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.box((0.06, 0.06, 0.2), (sx * 0.4, sy * 0.2, 0), wd, 0.004)
    for z in (0.22, 0.46):
        for x in (-0.21, 0.21):
            m.box((0.4, 0.02, 0.2), (x, -0.235, z - 0.02), w, 0.004)
            m.cyl(0.015, 0.015, (x, -0.26, z + 0.075 - 0.0075), k["brass"], seg=10, rot=ROT_X)
    for sx in (-1, 1):
        m.box((0.03, 0.03, 0.5), (sx * 0.2, 0.17, 0.74), wd, 0.003)
    m.cyl(0.17, 0.012, (0, 0.17, 1.03 - 0.006), k["brass"], seg=32, rot=ROT_X)
    m.cyl(0.15, 0.004, (0, 0.162, 1.03 - 0.002), glass, seg=32, rot=ROT_X)
    cols = [col_box("dresser_top", (0.95, 0.5, 0.04), (0, 0, 0.7)), col_box("dresser_body", (0.9, 0.46, 0.5), (0, 0, 0.2)),
            col_box("dresser_mirror", (0.36, 0.03, 0.5), (0, 0.17, 0.74))]
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        cols.append(col_box(f"dresser_leg{i}", (0.06, 0.06, 0.2), (sx * 0.4, sy * 0.2, 0)))
    return m.build(), cols


def build_oil_lamp():
    """Glass oil lamp, lit: 0.13 x 0.13 x 0.26 m."""
    k = props.M()
    glass = mat("lamp_glass", (0.5, 0.45, 0.3), rough=0.1, emit=(1.0, 0.55, 0.15), emit_strength=1.4)
    flame = mat("flame", (1.0, 0.8, 0.3), emit=(1.0, 0.7, 0.2), emit_strength=6)
    m = Model("oil_lamp")
    m.lathe([(0.04, 0.0), (0.062, 0.015), (0.066, 0.05), (0.03, 0.078), (0.02, 0.09)], (0, 0, 0), k["brass"], seg=20)
    m.lathe([(0.026, 0.09), (0.04, 0.14), (0.034, 0.2), (0.03, 0.255)], (0, 0, 0), glass, seg=20)
    m.sphere(0.014, (0, 0, 0.12), flame, scale=(0.7, 0.7, 1.7), seg=10, rings=6)
    return m.build(), []


def build_basket():
    """Open bamboo basket: 0.6 x 0.6 x 0.23 m."""
    k = props.M()
    m = Model("basket")
    m.lathe([(0.2, 0.0), (0.28, 0.12), (0.3, 0.22), (0.285, 0.23), (0.265, 0.2), (0.18, 0.02)], (0, 0, 0), k["mat"], seg=24)
    return m.build(), [col_cyl("basket", 0.3, 0.22, (0, 0, 0), seg=12)]


def build_basket_upturned():
    """Upturned basket propped on three pebbles: a hollow dome with a 4.5 cm gap under the rim, so a mouse can crawl
    under it (crouched) and hide. 0.56 x 0.56 x 0.35 m. Wall boxes start above the gap and leave the inside free."""
    k = props.M()
    gap = 0.045
    m = Model("basket_upturned")
    outer = [(0.275, 0.0), (0.265, 0.1), (0.225, 0.19), (0.15, 0.255), (0.06, 0.29), (0.004, 0.3)]
    inner = [(0.004, 0.288), (0.055, 0.279), (0.14, 0.245), (0.212, 0.183), (0.252, 0.097), (0.262, 0.0)]
    m.lathe(outer + inner, (0, 0, gap), k["mat"], seg=24, loop=True)
    stone = mat("prop_stone", (0.14, 0.13, 0.12), rough=0.95)
    for i in range(3):
        a = i * math.tau / 3 + 0.4
        m.sphere(0.026, (math.cos(a) * 0.268, math.sin(a) * 0.268, 0.022), stone, scale=(1.2, 1.0, 0.95), seg=8, rings=6)
    cols = [col_cyl("basket_top", 0.12, 0.03, (0, 0, 0.27 + gap), seg=10)]
    for i in range(10):
        a = i * math.tau / 10
        cols.append(col_box(f"basket_wall{i}", (0.17, 0.03, 0.26), (math.cos(a) * 0.245, math.sin(a) * 0.245, gap), rot_z=a + math.pi / 2))
    return m.build(), cols


def build_shelf():
    """Four-level bamboo shelf: 1.1 x 0.4 x 1.3 m."""
    k = props.M()
    m = Model("bamboo_shelf")
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.cyl(0.022, 1.3, (sx * 0.54, sy * 0.18, 0), k["bamboo"], seg=8)
    cols = []
    for i, z in enumerate((0.25, 0.55, 0.85, 1.15)):
        m.box((1.1, 0.38, 0.025), (0, 0, z), k["bamboo"], 0.004)
        for x in (-0.5, 0.0, 0.5):
            m.box((0.025, 0.4, 0.03), (x, 0, z - 0.03), k["wood_d"], 0.002)
        cols.append(col_box(f"shelf{i}", (1.1, 0.38, 0.03), (0, 0, z - 0.005)))
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        cols.append(col_box(f"shelf_post{i}", (0.05, 0.05, 1.3), (sx * 0.54, sy * 0.18, 0)))
    return m.build(), cols


def build_clay_pot():
    """Clay cooking pot with a lid: 0.22 x 0.22 x 0.17 m."""
    clay = mat("clay", (0.38, 0.16, 0.08), rough=0.8)
    lid = mat("clay_lid", (0.3, 0.12, 0.06), rough=0.8)
    m = Model("clay_pot")
    m.lathe([(0.065, 0.0), (0.095, 0.03), (0.108, 0.07), (0.09, 0.115), (0.08, 0.13), (0.07, 0.125), (0.082, 0.1),
             (0.095, 0.07), (0.082, 0.04), (0.05, 0.01)], (0, 0, 0), clay, seg=24, loop=True)
    m.cyl(0.085, 0.014, (0, 0, 0.128), lid, r_top=0.07, seg=20)
    m.sphere(0.014, (0, 0, 0.152), lid, seg=8, rings=5)
    return m.build(), []


def build_iron_pot():
    """Cast-iron cooking pot: 0.36 x 0.3 x 0.17 m."""
    iron = mat("cast_iron", (0.03, 0.03, 0.032), rough=0.5, metal=0.5)
    m = Model("iron_pot")
    m.lathe([(0.07, 0.0), (0.13, 0.035), (0.16, 0.1), (0.158, 0.165), (0.148, 0.165), (0.15, 0.1), (0.12, 0.045), (0.06, 0.012)],
            (0, 0, 0), iron, seg=28, loop=True)
    for sx in (-1, 1):
        m.box((0.04, 0.03, 0.025), (sx * 0.172, 0, 0.13), iron, 0.004)
    return m.build(), []


def build_stove():
    """Clay cooking stove with a glowing fire mouth: 0.55 x 0.5 x 0.5 m."""
    clay = mat("stove_clay", (0.28, 0.13, 0.07), rough=0.95)
    soot = mat("soot", (0.01, 0.01, 0.01), rough=1.0)
    ember = mat("ember_glow", (0.9, 0.2, 0.03), rough=0.6, emit=(1.0, 0.25, 0.04), emit_strength=3.0)
    m = Model("clay_stove")
    m.box((0.55, 0.5, 0.4), (0, 0, 0), clay, 0.03)
    m.box((0.19, 0.02, 0.17), (0, -0.255, 0.07), soot, 0.01)
    m.box((0.14, 0.014, 0.05), (0, -0.258, 0.075), ember, 0.004)
    m.cyl(0.14, 0.012, (0, 0.02, 0.4), soot, seg=24)
    return m.build(), [col_box("stove", (0.55, 0.5, 0.412), (0, 0, 0))]


def build_firewood_stack():
    """Stack of firewood logs: 0.66 x 0.5 x 0.45 m, logs run along Y."""
    k = props.M()
    rnd = random.Random(7)
    m = Model("firewood_stack")
    for r in range(5):
        n = 7 - (r % 2)
        for c in range(n):
            rad = 0.04 + rnd.random() * 0.012
            x = -0.3 + (c + (0.5 if r % 2 else 0.0)) * (0.62 / 6.0)
            zc = 0.05 + r * 0.082
            m.cyl(rad, 0.5, (x, 0, zc - 0.25), k["wood"] if (r + c) % 3 else k["wood_d"], seg=8, rot=ROT_X)
    return m.build(), [col_box("woodpile", (0.66, 0.5, 0.45), (0, 0, 0))]


def build_mortar():
    """Stone rice mortar: 0.48 x 0.48 x 0.3 m."""
    stone = mat("mortar_stone", (0.16, 0.15, 0.14), rough=0.95)
    m = Model("stone_mortar")
    m.lathe([(0.2, 0.0), (0.24, 0.05), (0.235, 0.28), (0.2, 0.3), (0.17, 0.3), (0.15, 0.22), (0.11, 0.1)], (0, 0, 0), stone, seg=28)
    return m.build(), [col_cyl("mortar", 0.24, 0.3, (0, 0, 0), seg=14)]


def build_pestle():
    """Wooden pestle: 0.09 x 0.09 x 0.6 m (placed lying on its side)."""
    k = props.M()
    m = Model("pestle")
    m.lathe([(0.04, 0.0), (0.046, 0.05), (0.028, 0.15), (0.028, 0.45), (0.046, 0.55), (0.04, 0.6)], (0, 0, 0), k["wood"], seg=14)
    return m.build(), []


def build_tray():
    """Large flat woven winnowing tray: 0.78 x 0.78 x 0.04 m."""
    k = props.M()
    m = Model("winnowing_tray")
    m.cyl(0.38, 0.02, (0, 0, 0), k["mat"], seg=28)
    m.lathe([(0.37, 0.0), (0.39, 0.0), (0.39, 0.04), (0.37, 0.04)], (0, 0, 0), k["bamboo"], seg=28, loop=True)
    return m.build(), [col_box("tray", (0.7, 0.7, 0.04), (0, 0, 0))]


def build_mat_roll():
    """Rolled-up sleeping mat: 0.16 x 0.16 x 0.95 m, stands upright."""
    k = props.M()
    m = Model("mat_roll")
    m.cyl(0.08, 0.95, (0, 0, 0), k["mat"], seg=16)
    for z in (0.2, 0.7):
        m.cyl(0.0815, 0.02, (0, 0, z), k["twine"], seg=16)
    return m.build(), [col_cyl("mat_roll", 0.08, 0.95, (0, 0, 0), seg=10)]


def build_rice_bin():
    """Wooden rice bin with a lid: 0.64 x 0.54 x 0.68 m."""
    k = props.M()
    m = Model("rice_bin")
    m.box((0.6, 0.5, 0.62), (0, 0, 0), k["wood_d"], 0.008)
    m.box((0.64, 0.54, 0.06), (0, 0, 0.62), k["wood"], 0.01)
    for z in (0.12, 0.5):
        m.box((0.62, 0.52, 0.025), (0, 0, z), k["iron"], 0.003)
    m.box((0.05, 0.02, 0.06), (0, -0.27, 0.58), k["brass"], 0.003)
    return m.build(), [col_box("rice_bin", (0.64, 0.54, 0.68), (0, 0, 0))]


def build_floor_mat():
    """Large woven floor mat: 2.2 x 1.6 x 0.012 m. No collision (the mouse walks over it)."""
    k = props.M()
    m = Model("floor_mat")
    m.box((2.24, 1.64, 0.006), (0, 0, 0), mat("mat_edge", (0.12, 0.04, 0.03), rough=1.0), 0.001)
    m.box((2.2, 1.6, 0.012), (0, 0, 0), k["mat"], 0.002)
    return m.build(), []


def build_bamboo_stick():
    """Loose bamboo stick: 0.02 x 0.02 x 0.45 m (placed lying on its side)."""
    k = props.M()
    m = Model("bamboo_stick")
    m.cyl(0.01, 0.45, (0, 0, 0), k["bamboo"], seg=8)
    m.cyl(0.0115, 0.012, (0, 0, 0.2), k["bamboo"], seg=8)
    return m.build(), []


FURNITURE2 = {
    "stool": build_stool, "wooden_chest": build_chest, "dresser": build_dresser, "oil_lamp": build_oil_lamp,
    "basket": build_basket, "basket_upturned": build_basket_upturned, "bamboo_shelf": build_shelf, "clay_pot": build_clay_pot,
    "iron_pot": build_iron_pot, "clay_stove": build_stove, "firewood_stack": build_firewood_stack, "stone_mortar": build_mortar,
    "pestle": build_pestle, "winnowing_tray": build_tray, "mat_roll": build_mat_roll, "rice_bin": build_rice_bin,
    "floor_mat": build_floor_mat, "bamboo_stick": build_bamboo_stick,
}
