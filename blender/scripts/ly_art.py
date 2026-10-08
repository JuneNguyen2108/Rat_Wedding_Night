# M5: the Lý family compound (Chapter 2). The altar room follows requirements §9.1: real Tết furniture the mouse climbs
# from low to high (rice sack -> sập gụ -> blankets -> tủ chè -> bánh chưng stack -> altar), the embroidered cloth
# route, the pillar-and-beam route. Lacquered (sơn mài) surfaces are named "lacquer" (too slippery to climb).
# Front = -Y, origin = centre of the base, metres.
import sys, importlib, math, random
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common, props
importlib.reload(common)
importlib.reload(props)
from common import *


def _m():
    return {
        "lacq": mat("lacquer_red", (0.32, 0.015, 0.012), rough=0.18),
        "lacq_d": mat("lacquer_dark", (0.06, 0.012, 0.01), rough=0.2),
        "gold": mat("gold", (0.6, 0.36, 0.06), rough=0.38, metal=0.3),
        "raw": cc0_mat("weathered_planks"), "dark": cc0_mat("dark_wooden_planks"),
        "cloth_red": mat("cloth_red", (0.35, 0.02, 0.02), rough=0.95),
        "cloth_gold": mat("cloth_gold", (0.55, 0.38, 0.08), rough=0.9),
        "leaf": mat("dong_leaf", (0.06, 0.16, 0.05), rough=0.8),
        "string": mat("bamboo_string", (0.5, 0.42, 0.22), rough=0.9),
        "blanket": mat("blanket", (0.22, 0.16, 0.3), rough=1.0), "blanket2": mat("blanket2", (0.5, 0.36, 0.2), rough=1.0),
        "straw": cc0_mat("bamboo_wall"), "plaster": cc0_mat("yellow_plaster_02"), "brick": cc0_mat("mossy_brick"),
        "tile": cc0_mat("clay_roof_tiles_02"), "mud": mat("earth_floor", (0.16, 0.11, 0.07), rough=1.0),
    }


def build_altar_lacquer():
    """The ancestral altar (bàn thờ), lacquered red and gold: 1.72 x 0.66 x 1.10. Too slippery to climb, except by its
    embroidered cloth (y môn) that hangs in front with its hem 18 cm above the floor."""
    k = _m()
    m = Model("altar_lacquer")
    m.box((1.72, 0.66, 0.05), (0, 0, 1.05), k["lacq"], 0.008)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.box((0.07, 0.07, 1.05), (sx * 0.74, sy * 0.24, 0), k["lacq"], 0.006)
            m.box((0.09, 0.09, 0.03), (sx * 0.74, sy * 0.24, 0.0), k["gold"], 0.004)
    m.box((1.5, 0.48, 0.03), (0, 0, 0.2), k["lacq_d"], 0.004)
    m.box((1.5, 0.025, 0.14), (0, -0.255, 0.9), k["lacq"], 0.004)
    m.box((1.62, 0.006, 0.02), (0, -0.333, 1.08), k["gold"], 0)
    # the embroidered cloth: red with a gold border and a gold phoenix lozenge, hem at 0.18
    m.box((1.1, 0.012, 0.87), (0, -0.34, 0.18), k["cloth_red"], 0.001)
    for z in (0.18, 1.02):
        m.box((1.1, 0.016, 0.03), (0, -0.342, z), k["cloth_gold"], 0.001)
    m.box((0.32, 0.016, 0.32), (0, -0.344, 0.45), k["cloth_gold"], 0.001, rot_z=0.0)
    for sx in (-1, 1):
        m.box((0.03, 0.016, 0.87), (sx * 0.535, -0.342, 0.18), k["cloth_gold"], 0.001)
        for i in range(6):
            m.cyl(0.004, 0.06, (sx * 0.45 + i * 0.02 * -sx, -0.343, 0.12), k["cloth_gold"], seg=4)   # tassels
    cols = [col_box("altar_top_lacquer", (1.72, 0.66, 0.05), (0, 0, 1.05)),
            col_box("altar_shelf_lacquer", (1.5, 0.48, 0.03), (0, 0, 0.2)),
            col_box("altar_cloth", (1.1, 0.02, 0.92), (0, -0.345, 0.18))]
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        cols.append(col_box(f"altar_leg_lacquer_{i}", (0.075, 0.075, 1.05), (sx * 0.74, sy * 0.24, 0)))
    return m.build(), cols


def build_sap_gu():
    """Sập gụ: a low, heavy platform bed of dark wood, 1.9 x 1.2, top at 0.52; carved apron, raw wood top (climbable
    from the side via its carved apron)."""
    k = _m()
    m = Model("sap_gu")
    m.box((1.9, 1.2, 0.06), (0, 0, 0.46), k["dark"], 0.01)
    m.box((1.84, 1.14, 0.16), (0, 0, 0.3), k["dark"], 0.006)                       # carved apron
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.box((0.12, 0.12, 0.3), (sx * 0.85, sy * 0.5, 0), k["dark"], 0.01)
            m.sphere(0.06, (sx * 0.85, sy * 0.5, 0.05), k["dark"], scale=(1.2, 1.2, 0.8), seg=10, rings=6)  # bulb feet
    cols = [col_box("sap_top_wood", (1.9, 1.2, 0.06), (0, 0, 0.46)), col_box("sap_apron_wood", (1.84, 1.14, 0.16), (0, 0, 0.3))]
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        cols.append(col_box(f"sap_leg_wood_{i}", (0.12, 0.12, 0.3), (sx * 0.85, sy * 0.5, 0)))
    return m.build(), cols


def build_tu_che():
    """Tủ chè: a long low cabinet, lacquered black with gold, 1.4 x 0.45 x 0.8. Its sides are lacquer (slippery); its
    top is a plain wooden board people put the offerings on."""
    k = _m()
    m = Model("tu_che")
    m.box((1.4, 0.45, 0.76), (0, 0, 0), k["lacq_d"], 0.006)
    m.box((1.44, 0.48, 0.04), (0, 0, 0.76), k["raw"], 0.006)
    for x in (-0.5, -0.17, 0.17, 0.5):
        m.box((0.3, 0.01, 0.5), (x, -0.23, 0.12), k["lacq"], 0.003)
        m.box((0.26, 0.012, 0.03), (x, -0.235, 0.58), k["gold"], 0)
        m.box((0.03, 0.02, 0.03), (x, -0.24, 0.36), k["gold"], 0.002)
    return m.build(), [col_box("tu_che_side_lacquer", (1.4, 0.45, 0.76), (0, 0, 0)),
                       col_box("tu_che_top_wood", (1.44, 0.48, 0.04), (0, 0, 0.76))]


def build_banh_chung_stack():
    """Two bánh chưng (square sticky-rice cakes in dong leaves) tied with bamboo string, stacked: 0.25 x 0.25 x 0.25.
    The strings make it climbable (collider named rope)."""
    k = _m()
    m = Model("banh_chung_stack")
    for i in range(2):
        z = i * 0.125
        m.box((0.24, 0.24, 0.12), (0, 0, z), k["leaf"], 0.012, rot_z=0.3 * i)
        for j in range(2):
            a = 0.3 * i + j * math.pi / 2
            m.box((0.255, 0.008, 0.125), (0, 0, z), k["string"], 0.0, rot_z=a)
            m.box((0.008, 0.255, 0.125), (math.cos(a + 1.2) * 0.04, math.sin(a + 1.2) * 0.04, z), k["string"], 0.0, rot_z=a)
    return m.build(), [col_box("banh_chung_rope", (0.24, 0.24, 0.25), (0, 0, 0))]


def build_blanket_stack():
    """Folded blankets and a rolled pillow on the sập: 0.5 x 0.4 x 0.2 of soft cloth (climbable)."""
    k = _m()
    m = Model("blanket_stack")
    m.box((0.5, 0.4, 0.07), (0, 0, 0), k["blanket"], 0.02)
    m.box((0.48, 0.38, 0.07), (0.01, 0.01, 0.07), k["blanket2"], 0.02)
    m.cyl(0.05, 0.42, (0, 0.0, 0.19 - 0.21), k["cloth_red"], seg=14, rot=Matrix.Rotation(math.pi / 2, 4, "Y"))
    return m.build(), [col_box("blanket_stack_cloth", (0.5, 0.4, 0.2), (0, 0, 0))]


def build_incense_box():
    """A small wooden incense box that fell off the altar: 0.16 x 0.08 x 0.08 (a step up to the cloth's hem)."""
    k = _m()
    m = Model("incense_box")
    m.box((0.16, 0.08, 0.08), (0, 0, 0), k["raw"], 0.004)
    m.box((0.12, 0.005, 0.05), (0, -0.041, 0.015), k["cloth_red"], 0)
    return m.build(), [col_box("incense_box_wood", (0.16, 0.08, 0.08), (0, 0, 0))]


def build_sap_cushion():
    """A flat sập cushion (soft): drag it under the altar so the chicken lands quietly. 0.45 x 0.45 x 0.06.
    Loose physics prop: no static collider."""
    k = _m()
    m = Model("sap_cushion")
    m.box((0.45, 0.45, 0.06), (0, 0, 0), k["cloth_red"], 0.02)
    m.box((0.3, 0.3, 0.004), (0, 0, 0.06), k["cloth_gold"], 0.0)
    return m.build(), []


def build_pillar_beam():
    """A raw wooden house pillar (2.75 m, climbable) with a cross beam running 1.6 m towards the altar, and the cord of
    a hanging lantern dropping from the beam's end to 0.25 m above the altar. Origin = pillar foot."""
    k = _m()
    m = Model("pillar_beam")
    m.cyl(0.11, 2.75, (0, 0, 0), k["raw"], r_top=0.1, seg=14)
    m.box((1.75, 0.12, 0.12), (0.8, 0, 2.55), k["raw"], 0.01)
    m.cyl(0.006, 1.05, (1.6, 0, 1.5), mat("cord", (0.3, 0.05, 0.03), rough=1.0), seg=6)
    return m.build(), [col_cyl("pillar_wood", 0.11, 2.75, (0, 0, 0), seg=10), col_box("beam_wood", (1.75, 0.12, 0.12), (0.8, 0, 2.55)),
                       col_box("lantern_cord_rope", (0.02, 0.02, 1.05), (1.6, 0, 1.5))]


def build_kitchen_house():
    """Nhà ngang: the kitchen house, 6 x 4 m, earthen floor, plastered walls, thatch roof. Doorway at the front (-Y)
    and a back door to the main house side (+Y), both plank doors with a 4.5 cm gap; a smoke-blackened gable."""
    k = _m()
    m = Model("kitchen_house")
    cols = []
    W, D, H = 6.0, 4.0, 2.3
    m.box((W, D, 0.04), (0, 0, 0), k["mud"], 0.0)
    cols.append(col_box("kitchen_floor_mud", (W, D, 0.04), (0, 0, 0)))
    for sy, door_x in ((-1, -1.2), (1, 1.6)):
        y = sy * (D / 2 - 0.1)
        for a, b in ((-W / 2, door_x - 0.55), (door_x + 0.55, W / 2)):
            m.box((b - a, 0.2, H), ((a + b) / 2, y, 0), k["plaster"], 0.006)
            cols.append(col_box(f"kitchen_wall_plaster_{sy}_{a}", (b - a, 0.2, H), ((a + b) / 2, y, 0)))
        m.box((1.1, 0.2, H - 2.0), (door_x, y, 2.0), k["plaster"], 0.006)
        cols.append(col_box(f"kitchen_lintel_plaster_{sy}", (1.1, 0.2, H - 2.0), (door_x, y, 2.0)))
        m.box((1.0, 0.05, 1.955), (door_x, y, 0.045), k["raw"], 0.004)         # door, 4.5 cm gap
        cols.append(col_box(f"kitchen_door_wood_{sy}", (1.0, 0.06, 1.955), (door_x, y, 0.045)))
    for sx in (-1, 1):
        m.box((0.2, D, H), (sx * (W / 2 - 0.1), 0, 0), k["plaster"], 0.006)
        cols.append(col_box(f"kitchen_side_plaster_{sx}", (0.2, D, H), (sx * (W / 2 - 0.1), 0, 0)))
    m.prism_yz([(-D / 2 - 0.5, H), (D / 2 + 0.5, H), (0.0, H + 1.4)], -W / 2 - 0.3, W / 2 + 0.3, k["straw"])
    cols.append(col_box("kitchen_roof_straw", (W + 0.6, D + 1.0, 0.3), (0, 0, H)))
    return m.build(), cols


def build_compound_wall(length=10.0, hole=True):
    """A brick compound wall 1.6 m high with a tiled cap; optionally a drain hole 0.12 x 0.09 at its middle."""
    k = _m()
    m = Model(f"compound_wall_{int(length)}{'_drain' if hole else ''}")
    cols = []
    if hole:
        for sx in (-1, 1):
            seg = (length - 0.12) / 2
            m.box((seg, 0.3, 1.6), (sx * (0.06 + seg / 2), 0, 0), k["brick"], 0.006)
            cols.append(col_box(f"wall_brick_{sx}", (seg, 0.3, 1.6), (sx * (0.06 + seg / 2), 0, 0)))
        m.box((0.12, 0.3, 1.51), (0, 0, 0.09), k["brick"], 0.006)
        cols.append(col_box("wall_brick_over_drain", (0.12, 0.3, 1.51), (0, 0, 0.09)))
    else:
        m.box((length, 0.3, 1.6), (0, 0, 0), k["brick"], 0.006)
        cols.append(col_box("wall_brick", (length, 0.3, 1.6), (0, 0, 0)))
    m.box((length + 0.1, 0.42, 0.1), (0, 0, 1.6), k["tile"], 0.01)
    return m.build(), cols


def build_bamboo_fence(length=10.0):
    """The back-garden fence of split bamboo, 1.2 m, with a gap at the bottom of one panel (a mouse hole, 7 cm)."""
    k = _m()
    m = Model("bamboo_fence")
    bamboo = mat("bamboo_culm", (0.3, 0.33, 0.11), rough=0.55)
    cols = []
    n = int(length / 0.06)
    for i in range(n):
        x = -length / 2 + (i + 0.5) * length / n
        z0 = 0.07 if abs(x) < 0.12 else 0.0
        m.cyl(0.026, 1.2 - z0, (x, 0, z0), bamboo, seg=6)
    for z in (0.35, 0.95):
        m.box((length, 0.04, 0.04), (0, 0.04, z), k["string"], 0.0)
    for sx in (-1, 1):
        seg = length / 2 - 0.12
        cols.append(col_box(f"fence_bamboo_{sx}", (seg, 0.08, 1.2), (sx * (0.12 + seg / 2), 0, 0)))
    cols.append(col_box("fence_bamboo_over_hole", (0.24, 0.08, 1.13), (0, 0, 0.07)))
    return m.build(), cols


def build_pig_sty():
    """An empty pig sty in the back garden: low brick pen with a tiled lean-to roof. 2.4 x 1.6."""
    k = _m()
    m = Model("pig_sty")
    cols = []
    for (sx, sy, w, d) in ((0, -0.8, 2.4, 0.12), (0, 0.8, 2.4, 0.12), (-1.2, 0, 0.12, 1.6), (1.2, 0, 0.12, 1.6)):
        if sy == -0.8:
            for a, b in ((-1.2, -0.3), (0.3, 1.2)):
                m.box((b - a, 0.12, 0.7), ((a + b) / 2, sy, 0), k["brick"], 0.004)
                cols.append(col_box(f"sty_brick_{a}", (b - a, 0.12, 0.7), ((a + b) / 2, sy, 0)))
            continue
        m.box((w, d, 0.7), (sx, sy, 0), k["brick"], 0.004)
        cols.append(col_box(f"sty_brick_{sx}_{sy}", (w, d, 0.7), (sx, sy, 0)))
    m.beam((0, 0.85, 1.4), (0, -0.2, 0.9), 2.6, 0.05, k["tile"], 0.0)
    return m.build(), cols


LY = {"altar_lacquer": build_altar_lacquer, "sap_gu": build_sap_gu, "tu_che": build_tu_che,
      "banh_chung_stack": build_banh_chung_stack, "blanket_stack": build_blanket_stack, "incense_box": build_incense_box,
      "sap_cushion": build_sap_cushion, "pillar_beam": build_pillar_beam, "kitchen_house": build_kitchen_house,
      "compound_wall_10_drain": lambda: build_compound_wall(10.0, True), "compound_wall_10": lambda: build_compound_wall(10.0, False),
      "bamboo_fence": build_bamboo_fence, "pig_sty": build_pig_sty}
