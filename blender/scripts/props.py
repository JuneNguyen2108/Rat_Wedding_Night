# Chapter 2 (Lý house) furniture and props. Every build_* returns (object, [collision objects]).
# Origin = centre of the base, front = -Y, real size in metres. Run inside Blender via the Blender MCP.
import sys, importlib
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *

# ---------------------------------------------------------------- materials
def M():
    d = {}
    d["wood"] = tex_mat("wood_t", "wood_planks.png", (1.0, 1.0), rough=0.65)
    d["wood_d"] = tex_mat("wood_dark_t", "wood_dark.png", (1.0, 1.0), rough=0.7)
    d["mat"] = tex_mat("straw_mat_t", "straw_mat.png", (0.8, 0.8), rough=0.95)
    d["lacq"] = mat("lacquer", rough=0.25)
    d["lacq_d"] = mat("lacquer_d", rough=0.3)
    d["gold"] = mat("gold", (0.75, 0.46, 0.07), rough=0.38, metal=0.3)
    d["cloth"] = mat("cloth", rough=0.95)
    d["ceramic"] = mat("ceramic", rough=0.25)
    d["brass"] = mat("brass", (0.6, 0.4, 0.1), rough=0.4, metal=0.3)
    d["iron"] = mat("iron", (0.05, 0.05, 0.055), rough=0.5, metal=0.8)
    d["bamboo"] = mat("bamboo", rough=0.55)
    d["straw"] = mat("straw", rough=0.95)
    d["sack"] = mat("sack", (0.26, 0.19, 0.1), rough=1.0)
    d["twine"] = mat("twine", (0.12, 0.07, 0.03), rough=1.0)
    return d


# ---------------------------------------------------------------- furniture
def build_chair():
    """Armchair (ghế bành): 0.58 x 0.52 x 1.0 m, seat height 0.45. Front = -Y."""
    k = M()
    m = Model("chair")
    wd, w = k["wood_d"], k["wood"]
    for sx in (-1, 1):
        m.box((0.045, 0.045, 0.43), (sx * 0.225, -0.215, 0), wd, 0.004)            # front legs
        m.box((0.05, 0.05, 1.0), (sx * 0.225, 0.215, 0), wd, 0.004)                # back posts
        m.box((0.02, 0.43, 0.03), (sx * 0.225, 0, 0.14), wd, 0.002)                 # side stretchers
        m.box((0.02, 0.43, 0.07), (sx * 0.225, 0, 0.36), wd, 0.002)                 # side aprons
        m.box((0.036, 0.036, 0.25), (sx * 0.245, -0.18, 0.465), wd, 0.003)         # arm posts
        m.box((0.05, 0.44, 0.04), (sx * 0.245, 0.02, 0.715), w, 0.004)             # armrests
    m.box((0.43, 0.02, 0.03), (0, -0.215, 0.14), wd, 0.002)                          # front stretcher
    m.box((0.43, 0.02, 0.07), (0, -0.215, 0.36), wd, 0.002)                          # front apron
    m.box((0.5, 0.5, 0.04), (0, 0, 0.43), w, 0.006)                                   # seat
    m.box((0.44, 0.03, 0.035), (0, 0.215, 0.5), wd, 0.002)                           # back lower rail
    m.box((0.58, 0.04, 0.11), (0, 0.215, 0.89), w, 0.008)                            # top rail (crest)
    m.box((0.5, 0.025, 0.035), (0, 0.215, 0.83), wd, 0.002)                          # under-crest rail
    for x in (-0.15, -0.05, 0.05, 0.15):
        m.box((0.045, 0.02, 0.3), (x, 0.215, 0.53), wd, 0.002)                       # splats
    ob = m.build()
    cols = [col_box("chair_seat", (0.5, 0.5, 0.05), (0, 0, 0.41)),
            col_box("chair_back", (0.56, 0.05, 0.55), (0, 0.215, 0.45)),
            col_box("chair_arm_l", (0.06, 0.44, 0.04), (-0.245, 0.02, 0.69)),
            col_box("chair_arm_r", (0.06, 0.44, 0.04), (0.245, 0.02, 0.69))]
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        cols.append(col_box(f"chair_leg{i}", (0.055, 0.055, 0.41), (sx * 0.225, sy * 0.215, 0)))
    return ob, cols


def build_low_table():
    """Low tea table (bàn nước): 1.54 x 1.04 x 0.45 m."""
    k = M()
    m = Model("low_table")
    wd, w = k["wood_d"], k["wood"]
    m.box((1.5, 1.0, 0.045), (0, 0, 0.40), w, 0.006)
    m.box((1.54, 1.04, 0.012), (0, 0, 0.438), wd, 0.004)                              # edge moulding
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 0.68, sy * 0.43
            m.box((0.065, 0.065, 0.4), (x, y, 0), wd, 0.005)
            m.box((0.085, 0.085, 0.03), (x, y, 0.37), wd, 0.004)                      # capital
    for sy in (-1, 1):
        m.box((1.36, 0.025, 0.09), (0, sy * 0.43, 0.3), wd, 0.003)
        m.box((1.36, 0.03, 0.04), (0, sy * 0.43, 0.12), wd, 0.003)
    for sx in (-1, 1):
        m.box((0.025, 0.86, 0.09), (sx * 0.68, 0, 0.3), wd, 0.003)
        m.box((0.03, 0.86, 0.04), (sx * 0.68, 0, 0.12), wd, 0.003)
    ob = m.build()
    cols = [col_box("table_top", (1.54, 1.04, 0.06), (0, 0, 0.39))]
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        cols.append(col_box(f"table_leg{i}", (0.07, 0.07, 0.39), (sx * 0.68, sy * 0.43, 0)))
    return ob, cols


def build_plank_bed():
    """Wooden plank bed (phản) with a woven mat and a pillow: 1.9 x 1.3 x 0.42 m."""
    k = M()
    m = Model("plank_bed")
    wd, w = k["wood_d"], k["wood"]
    for i, y in enumerate((-0.52, -0.26, 0.0, 0.26, 0.52)):
        m.box((1.9, 0.255, 0.04), (0, y, 0.30), w, 0.004)
    for sy in (-1, 1):
        m.box((1.9, 0.09, 0.09), (0, sy * 0.6, 0.24), wd, 0.006)
    for sx in (-1, 1):
        m.box((0.09, 1.2, 0.07), (sx * 0.85, 0, 0.26), wd, 0.005)
        for sy in (-1, 1):
            m.box((0.09, 0.09, 0.3), (sx * 0.85, sy * 0.57, 0), wd, 0.006)
            m.box((0.1, 0.1, 0.02), (sx * 0.85, sy * 0.57, 0), wd, 0.004)
    m.box((1.7, 1.1, 0.012), (0, 0, 0.34), k["mat"], 0.002)                            # straw mat
    m.cyl(0.06, 0.38, (0.65, 0, 0.412 - 0.19), k["cloth"], seg=16, rot=Matrix.Rotation(math.pi / 2, 4, "Y"))   # pillow
    ob = m.build()
    cols = [col_box("bed_top", (1.9, 1.3, 0.12), (0, 0, 0.28))]
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        cols.append(col_box(f"bed_leg{i}", (0.09, 0.09, 0.3), (sx * 0.85, sy * 0.57, 0)))
    return ob, cols


def build_wardrobe():
    """Two-door wardrobe (tủ): 1.08 x 0.56 x 1.58 m, front = -Y."""
    k = M()
    m = Model("wardrobe")
    wd, w = k["wood_d"], k["wood"]
    m.box((1.0, 0.5, 0.1), (0, 0, 0.0), wd, 0.006)                                    # plinth
    m.box((1.0, 0.5, 1.38), (0, 0, 0.1), wd, 0.006)                                   # carcass
    m.box((1.08, 0.56, 0.06), (0, 0, 1.48), w, 0.008)                                 # crown
    m.box((1.04, 0.52, 0.03), (0, 0, 1.45), wd, 0.004)
    for sx in (-1, 1):
        x = sx * 0.245
        m.box((0.46, 0.02, 1.26), (x, -0.255, 0.16), w, 0.004)                        # door
        m.box((0.36, 0.012, 0.5), (x, -0.268, 0.22), wd, 0.003)                       # lower panel
        m.box((0.36, 0.012, 0.5), (x, -0.268, 0.86), wd, 0.003)                       # upper panel
        m.box((0.02, 0.02, 0.14), (sx * 0.055, -0.275, 0.72), k["brass"], 0.003)     # handle
        m.box((0.05, 0.016, 0.05), (sx * 0.055, -0.268, 0.82), k["brass"], 0.003)    # lock plate
    m.box((0.012, 0.02, 1.26), (0, -0.258, 0.16), wd, 0.002)                           # centre seam
    ob = m.build()
    return ob, [col_box("wardrobe", (1.08, 0.56, 1.54), (0, 0, 0))]


def build_rice_sack():
    """Sack of rice (bao gạo): ~0.40 x 0.40 x 0.52 m."""
    k = M()
    m = Model("rice_sack")
    m.lathe([(0.17, 0.0), (0.2, 0.04), (0.205, 0.14), (0.19, 0.28), (0.15, 0.39), (0.09, 0.45), (0.055, 0.49),
             (0.07, 0.52), (0.04, 0.53)], (0, 0, 0), k["sack"], seg=24)
    m.cyl(0.06, 0.02, (0, 0, 0.45), k["twine"], seg=12)
    ob = m.build()
    return ob, [col_box("sack", (0.4, 0.4, 0.5), (0, 0, 0))]


def build_broom():
    """Straw broom with a thick bamboo handle (chổi). Upright, origin at the bottom of the head. 0.2 x 0.2 x 1.06 m.
    Used as a LEANING RAMP from the tea table to the altar: the handle is 6 cm thick with a flat-topped collider so the
    mouse can jump on it and walk up it."""
    k = M()
    m = Model("broom")
    m.cyl(0.1, 0.17, (0, 0, 0), k["straw"], r_top=0.04, seg=20)                      # squat straw head
    m.cyl(0.046, 0.025, (0, 0, 0.12), k["twine"], seg=14)                              # binding
    m.cyl(0.03, 0.96, (0, 0, 0.1), k["bamboo"], seg=14)                                # thick bamboo handle
    for z in (0.4, 0.7, 0.98):
        m.cyl(0.034, 0.016, (0, 0, z), k["bamboo"], seg=14)                            # nodes
    cols = [col_box("broom_handle", (0.085, 0.07, 1.0), (0, 0, 0.07)),
            col_cyl("broom_head", 0.09, 0.15, (0, 0, 0), seg=12)]
    return m.build(), cols


def build_plank():
    """Loose wooden plank (tấm ván): 0.1 x 1.1 x 0.02 m."""
    k = M()
    m = Model("plank")
    m.box((0.1, 1.1, 0.02), (0, 0, 0), k["wood"], 0.002)
    return m.build(), [col_box("plank", (0.1, 1.1, 0.02), (0, 0, 0))]


def build_door(name, w, gap):
    """Plank door leaf, 2.05 m tall, with a mouse gap at the bottom (gap, metres)."""
    k = M()
    m = Model(name)
    h = 2.05
    n = max(1, round(w / 0.12))
    pw = w / n
    for i in range(n):
        m.box((pw - 0.006, 0.04, h - gap), (-w / 2 + (i + 0.5) * pw, 0, gap), k["wood_d"], 0.003)
    for z in (0.28, h - 0.45):
        m.box((w, 0.03, 0.08), (0, -0.035, z), k["wood"], 0.003)                         # cross rails
    m.box((0.05, 0.02, 0.05), (w / 2 - 0.12, -0.05, 1.0), k["iron"], 0.003)
    m.cyl(0.035, 0.008, (w / 2 - 0.12, -0.055, 0.985), k["brass"], seg=16, rot=Matrix.Rotation(math.pi / 2, 4, "X"))
    m.box((0.02, 0.04, 0.02), (w / 2 - 0.12, -0.075, 0.97), k["brass"], 0.002)
    ob = m.build()
    return ob, [col_box(name, (w, 0.05, h - gap), (0, 0, gap))]


def build_portrait(name, seed):
    """Framed ancestor portrait: 0.32 x 0.025 x 0.42 m. Image mapped once across the picture."""
    k = M()
    img = tex_mat(f"portrait_{seed}", f"portrait_{seed}.png", (0.27, 0.37), rough=0.6, offset=(0.135, -0.025))
    m = Model(name)
    m.box((0.32, 0.025, 0.42), (0, 0, 0), k["wood_d"], 0.004)
    m.box((0.27, 0.006, 0.37), (0, -0.0105, 0.025), img, 0.0)
    return m.build(), []


def build_sign_phuc():
    """Gilded plaque with 福祿壽 (Phúc Lộc Thọ): 1.2 x 0.05 x 0.3 m."""
    k = M()
    m = Model("sign_phuc")
    m.box((1.2, 0.04, 0.3), (0, 0, 0), k["lacq"], 0.008)
    for z in (0.012, 0.272):
        m.box((1.16, 0.006, 0.016), (0, -0.0215, z), k["gold"], 0)
    for x in (-0.58, 0.58):
        m.box((0.016, 0.006, 0.26), (x, -0.0215, 0.02), k["gold"], 0)
    m.text("福祿壽", (0, -0.02, 0.15), k["gold"], size=0.17, extrude=0.014)
    return m.build(), []


def build_couplet(name, chars):
    """Vertical couplet board (câu đối): 0.2 x 0.03 x 1.6 m with 4 gilded characters."""
    k = M()
    m = Model(name)
    m.box((0.2, 0.025, 1.6), (0, 0, 0), k["lacq"], 0.006)
    for z in (0.02, 1.565):
        m.box((0.18, 0.005, 0.015), (0, -0.0145, z), k["gold"], 0)
    for x in (-0.09, 0.09):
        m.box((0.014, 0.005, 1.55), (x, -0.0145, 0.025), k["gold"], 0)
    for i, ch in enumerate(chars):
        m.text(ch, (0, -0.013, 1.37 - i * 0.37), k["gold"], size=0.13, extrude=0.01)
    return m.build(), []


def build_teapot():
    """Porcelain teapot: 0.2 x 0.12 x 0.14 m."""
    k = M()
    blue = mat("tea_blue", (0.02, 0.07, 0.3), rough=0.25)
    m = Model("teapot")
    m.lathe([(0.04, 0.0), (0.07, 0.02), (0.08, 0.06), (0.07, 0.095), (0.04, 0.108), (0.03, 0.108), (0.03, 0.104)],
            (0, 0, 0), k["ceramic"], seg=24)
    m.lathe([(0.0805, 0.04), (0.0815, 0.05), (0.0805, 0.062)], (0, 0, 0), blue, seg=24)
    m.sphere(0.014, (0, 0, 0.115), k["ceramic"], seg=10, rings=6)
    m.cyl(0.014, 0.1, (-0.075, 0, 0.04), k["ceramic"], r_top=0.007, seg=10, rot=Matrix.Rotation(-math.radians(55), 4, "Y"))
    pts = [(0.078, 0, 0.095), (0.115, 0, 0.09), (0.125, 0, 0.055), (0.085, 0, 0.03)]
    for a, b in zip(pts, pts[1:]):
        m.beam(a, b, 0.014, 0.012, k["ceramic"], 0.002)
    return m.build(), []


def build_tea_cup():
    """Small porcelain tea cup (chén): 6.4 cm wide, 4.5 cm tall."""
    k = M()
    m = Model("tea_cup")
    m.lathe([(0.02, 0.0), (0.024, 0.004), (0.034, 0.04), (0.0335, 0.045), (0.0315, 0.045), (0.0305, 0.012),
             (0.018, 0.006)], (0, 0, 0), k["ceramic"], seg=24)
    return m.build(), []


def build_lantern():
    """Hanging red paper lantern. ORIGIN = the hanging point (top of the cord). ~0.26 x 0.26 x 0.62 m, hangs down."""
    k = M()
    paper = mat("lantern_paper", (0.55, 0.02, 0.012), rough=0.7, emit=(1.0, 0.18, 0.04), emit_strength=2.0)
    m = Model("lantern_hanging")
    m.cyl(0.003, 0.3, (0, 0, -0.3), k["twine"], seg=6)                                  # cord
    m.cyl(0.05, 0.02, (0, 0, -0.32), k["gold"], seg=16)
    m.lathe([(0.04, -0.34), (0.09, -0.37), (0.125, -0.45), (0.115, -0.52), (0.09, -0.57), (0.04, -0.6)],
            (0, 0, 0), paper, seg=24)
    m.cyl(0.05, 0.02, (0, 0, -0.62), k["gold"], seg=16)
    m.cyl(0.004, 0.09, (0, 0, -0.71), k["cloth"], seg=6)
    m.sphere(0.012, (0, 0, -0.72), k["cloth"], seg=8, rings=5)
    return m.build(), []


# ---------------------------------------------------------------- altar and offerings (textured / carved upgrade)
def build_altar():
    """Lacquered altar table (bàn thờ) with the hanging red cloth and a carved gold 福: 1.72 x 0.66 x 1.10 m."""
    k = M()
    m = Model("altar_table")
    L, G = k["lacq"], k["gold"]
    m.box((1.72, 0.66, 0.05), (0, 0, 1.05), L, 0.008)
    for sy in (-1, 1):
        m.box((1.62, 0.012, 0.004), (0, sy * 0.285, 1.10), G, 0)
    for sx in (-1, 1):
        m.box((0.012, 0.56, 0.004), (sx * 0.805, 0, 1.10), G, 0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 0.74, sy * 0.24
            m.box((0.07, 0.07, 1.05), (x, y, 0.0), L, 0.006)
            m.box((0.088, 0.088, 0.03), (x, y, 0.0), G, 0.004)
            m.box((0.085, 0.085, 0.02), (x, y, 0.93), G, 0.004)
    m.box((1.5, 0.025, 0.14), (0, -0.255, 0.90), L, 0.004)
    m.box((1.5, 0.025, 0.14), (0, 0.255, 0.90), L, 0.004)
    for sx in (-1, 1):
        m.box((0.025, 0.44, 0.14), (sx * 0.74, 0, 0.90), L, 0.004)
    m.box((1.46, 0.006, 0.02), (0, -0.271, 0.96), G, 0)
    m.box((1.46, 0.006, 0.02), (0, -0.271, 0.87), G, 0)
    m.box((1.5, 0.02, 0.62), (0, 0.255, 0.28), k["wood_d"], 0.003)
    m.box((1.5, 0.48, 0.03), (0, 0, 0.20), k["wood"], 0.004)
    m.box((1.0, 0.012, 0.86), (0, -0.30, 0.12), k["cloth"], 0.001)                     # hanging cloth
    m.box((1.0, 0.016, 0.028), (0, -0.302, 0.12), G, 0.001)
    m.box((1.0, 0.016, 0.028), (0, -0.302, 0.95), G, 0.001)
    for sx in (-1, 1):
        m.box((0.02, 0.016, 0.86), (sx * 0.49, -0.302, 0.12), G, 0.001)
    m.text("福", (0, -0.306, 0.54), G, size=0.5, extrude=0.012)                         # carved gold "Phúc"
    ob = m.build()
    cols = [col_box("altar_top", (1.72, 0.66, 0.05), (0, 0, 1.05)),
            col_box("altar_cloth", (1.0, 0.016, 0.86), (0, -0.30, 0.12)),
            col_box("altar_back", (1.5, 0.03, 0.62), (0, 0.255, 0.1)),
            col_box("altar_shelf", (1.5, 0.48, 0.03), (0, 0, 0.20))]
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        cols.append(col_box(f"altar_leg{i}", (0.075, 0.075, 1.05), (sx * 0.74, sy * 0.24, 0)))
    return ob, cols


def build_incense_bowl():
    k = M()
    m = Model("incense_bowl")
    m.lathe([(0.05, 0.0), (0.075, 0.01), (0.092, 0.04), (0.088, 0.07), (0.098, 0.082),
             (0.09, 0.084), (0.072, 0.07), (0.066, 0.04), (0.04, 0.02)], (0, 0, 0), k["gold"], seg=32)
    for sx in (-0.02, 0.0, 0.02):
        y = 0.0 if sx else 0.015
        m.cyl(0.0025, 0.16, (sx, y, 0.06), mat("incense_stick", (0.25, 0.08, 0.04), 0.9), seg=6)
        m.cyl(0.0028, 0.008, (sx, y, 0.212), mat("ember", (0.8, 0.1, 0.02), 0.5, emit=(1, 0.2, 0.02)), seg=6)
    return m.build(), []


def build_tablet():
    k = M()
    m = Model("ancestor_tablet")
    m.box((0.16, 0.07, 0.03), (0, 0, 0), k["lacq_d"], 0.004)
    m.box((0.12, 0.024, 0.25), (0, 0, 0.03), k["lacq"], 0.004)
    m.box((0.145, 0.034, 0.018), (0, 0, 0.28), k["gold"], 0.003)
    m.box((0.09, 0.004, 0.17), (0, -0.0135, 0.07), k["gold"], 0)
    m.box((0.07, 0.005, 0.15), (0, -0.0158, 0.08), mat("tablet_paper", "paper", 0.9), 0)
    m.text("祖", (0, -0.0185, 0.155), k["lacq_d"], size=0.075, extrude=0.003)
    return m.build(), []


def build_candlestick():
    k = M()
    m = Model("candlestick")
    m.lathe([(0.04, 0.0), (0.04, 0.012), (0.022, 0.03), (0.012, 0.045), (0.016, 0.07), (0.012, 0.095),
             (0.03, 0.115), (0.03, 0.125), (0.02, 0.125)], (0, 0, 0), k["gold"], seg=24)
    m.cyl(0.018, 0.22, (0, 0, 0.125), k["lacq"], seg=20)
    m.cyl(0.0022, 0.016, (0, 0, 0.345), mat("wick", "ink", 0.9), seg=6)
    return m.build(), []


def build_fruit_tray():
    k = M()
    m = Model("fruit_tray")
    m.lathe([(0.05, 0.0), (0.045, 0.012), (0.035, 0.03), (0.06, 0.05), (0.15, 0.07), (0.16, 0.085),
             (0.15, 0.088), (0.05, 0.06), (0.03, 0.045)], (0, 0, 0), k["gold"], seg=32)
    return m.build(), []


def build_orange():
    m = Model("orange")
    m.sphere(0.035, (0, 0, 0.033), mat("orange", (0.8, 0.22, 0.02), 0.5), scale=(1, 1, 0.94), seg=20, rings=12)
    m.sphere(0.006, (0, 0, 0.066), mat("stem", (0.06, 0.15, 0.03), 0.8), seg=8, rings=5)
    return m.build(), []


def build_plate():
    """Blue-rimmed plate, 0.32 m wide (large enough for the chicken)."""
    k = M()
    s = 1.28
    m = Model("plate")
    pf = [(0.07, 0.0), (0.07, 0.003), (0.11, 0.014), (0.124, 0.02), (0.116, 0.02), (0.106, 0.01), (0.065, 0.007)]
    m.lathe([(r * s, z) for r, z in pf], (0, 0, 0), k["ceramic"], seg=48)
    m.lathe([(0.1 * s, 0.0125), (0.124 * s, 0.0205), (0.1245 * s, 0.0207), (0.1 * s, 0.0127)], (0, 0, 0),
            mat("plate_blue", (0.02, 0.06, 0.28), 0.25), seg=48, loop=True)
    return m.build(), []


def build_chicken():
    k = M()
    m = Model("chicken_boiled")
    skin = mat("chicken_skin", (0.62, 0.34, 0.07), 0.38)
    comb = mat("comb", (0.5, 0.02, 0.02), 0.5)
    m.sphere(0.075, (0, 0, 0.065), skin, scale=(0.95, 1.35, 0.8), seg=24, rings=14)
    m.sphere(0.04, (0, 0.085, 0.075), skin, scale=(0.9, 0.8, 0.9), seg=16, rings=10)
    m.sphere(0.03, (0, -0.1, 0.08), skin, scale=(0.9, 1.1, 0.8), seg=14, rings=8)
    for sx in (-1, 1):
        m.sphere(0.04, (sx * 0.06, 0.02, 0.06), skin, scale=(0.5, 1.2, 0.8), seg=14, rings=8)
        m.sphere(0.028, (sx * 0.055, 0.075, 0.025), skin, scale=(0.9, 1.5, 0.6), seg=14, rings=8)
    m.cyl(0.018, 0.1, (0, 0.1, 0.07), skin, r_top=0.014, seg=12, rot=Matrix.Rotation(-0.55, 4, "X"))
    m.sphere(0.024, (0, 0.135, 0.15), skin, scale=(0.9, 1.15, 0.95), seg=16, rings=10)
    m.cyl(0.006, 0.03, (0, 0.152, 0.148), mat("beak", (0.7, 0.45, 0.08), 0.5), r_top=0.001, seg=8,
          rot=Matrix.Rotation(math.pi / 2, 4, "X"))
    m.box((0.008, 0.03, 0.025), (0, 0.13, 0.165), comb, 0.002)
    for sx in (-1, 1):
        m.sphere(0.0035, (sx * 0.016, 0.145, 0.158), mat("eye", "ink", 0.2), seg=8, rings=5)
    return m.build(), []


# registry: file name -> builder (called with no args)
PROPS = {
    "altar_table": build_altar, "incense_bowl": build_incense_bowl, "ancestor_tablet": build_tablet,
    "candlestick": build_candlestick, "fruit_tray": build_fruit_tray, "orange": build_orange,
    "plate": build_plate, "chicken_boiled": build_chicken,
    "chair": build_chair, "low_table": build_low_table, "plank_bed": build_plank_bed, "wardrobe": build_wardrobe,
    "rice_sack": build_rice_sack, "broom": build_broom, "plank": build_plank,
    "door_main": lambda: build_door("door_main", 1.4, 0.045),
    "door_right": lambda: build_door("door_right", 1.2, 0.045),
    "door_left": lambda: build_door("door_left", 1.2, 0.0),
    "portrait_a": lambda: build_portrait("portrait_a", "a"), "portrait_b": lambda: build_portrait("portrait_b", "b"),
    "sign_phuc": build_sign_phuc,
    "couplet_left": lambda: build_couplet("couplet_left", "福如東海"),
    "couplet_right": lambda: build_couplet("couplet_right", "壽比南山"),
    "teapot": build_teapot, "tea_cup": build_tea_cup, "lantern_hanging": build_lantern,
}


def build_and_export(names=None, log=True):
    """Build each prop at the origin, export it (with its collision shapes), then delete it from the scene."""
    out = {}
    for name in (names or PROPS):
        ob, cols = PROPS[name]()
        ob.name = name
        objs = [ob] + cols
        path = export_glb(objs, name)
        out[name] = (len(ob.data.polygons), tuple(round(v, 3) for v in ob.dimensions), len(cols))
        if log:
            print(f"{name}: {out[name][0]} faces, {out[name][1]} m, {out[name][2]} colliders")
        for o in objs:
            bpy.data.objects.remove(o, do_unlink=True)
    return out
