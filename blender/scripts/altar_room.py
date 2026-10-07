# Chapter 2 altar room props. Run inside Blender: exec(open(".../altar_room.py").read())
# Call run() after importing. Each build_* returns a Blender object with its origin at the centre of its base, real size in metres.
import sys, importlib
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night/tools/blender")
import common
importlib.reload(common)
from common import *

LACQ = lambda: mat("lacquer", rough=0.28)
LACQD = lambda: mat("lacquer_d", rough=0.3)
GOLD = lambda: mat("gold", rough=0.32, metal=0.85)
WOOD = lambda: mat("wood", rough=0.7)
WOODD = lambda: mat("wood_d", rough=0.75)
CLOTH = lambda: mat("cloth", rough=0.95)
CERAMIC = lambda: mat("ceramic", rough=0.25)


def build_altar():
    """Lacquered ancestor-altar table (bàn thờ) with a hanging red cloth. 1.72 x 0.66 x 1.10 m."""
    m = Model("altar_table")
    # top slab with a gold border inlay
    m.box((1.72, 0.66, 0.05), (0, 0, 1.05), LACQ(), bevel=0.008)
    for sy in (-1, 1):
        m.box((1.62, 0.012, 0.004), (0, sy * 0.285, 1.10), GOLD(), bevel=0)
    for sx in (-1, 1):
        m.box((0.012, 0.56, 0.004), (sx * 0.805, 0, 1.10), GOLD(), bevel=0)
    # legs with gold foot caps and carved-looking collars
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 0.74, sy * 0.24
            m.box((0.07, 0.07, 1.05), (x, y, 0.0), LACQ(), bevel=0.006)
            m.box((0.088, 0.088, 0.03), (x, y, 0.0), GOLD(), bevel=0.004)
            m.box((0.085, 0.085, 0.02), (x, y, 0.93), GOLD(), bevel=0.004)
    # aprons (front, back, sides) under the top
    m.box((1.5, 0.025, 0.14), (0, -0.255, 0.90), LACQ(), bevel=0.004)
    m.box((1.5, 0.025, 0.14), (0, 0.255, 0.90), LACQ(), bevel=0.004)
    for sx in (-1, 1):
        m.box((0.025, 0.44, 0.14), (sx * 0.74, 0, 0.90), LACQ(), bevel=0.004)
    m.box((1.46, 0.006, 0.02), (0, -0.271, 0.96), GOLD(), bevel=0)
    m.box((1.46, 0.006, 0.02), (0, -0.271, 0.87), GOLD(), bevel=0)
    # back panel and lower shelf
    m.box((1.5, 0.02, 0.62), (0, 0.255, 0.28), WOODD(), bevel=0.003)
    m.box((1.5, 0.48, 0.03), (0, 0, 0.20), WOOD(), bevel=0.004)
    # hanging red cloth (bức y môn) with gold fringe and a round gold "phúc" medallion
    m.box((1.0, 0.012, 0.86), (0, -0.30, 0.12), CLOTH(), bevel=0.001)
    m.box((1.0, 0.016, 0.028), (0, -0.302, 0.12), GOLD(), bevel=0.001)
    m.box((1.0, 0.016, 0.028), (0, -0.302, 0.95), GOLD(), bevel=0.001)
    for sx in (-1, 1):
        m.box((0.02, 0.016, 0.86), (sx * 0.49, -0.302, 0.12), GOLD(), bevel=0.001)
    m.cyl(0.14, 0.006, (0, -0.31, 0.54), GOLD(), seg=32, rot=Matrix.Rotation(math.pi / 2, 4, "X"))
    m.cyl(0.10, 0.008, (0, -0.314, 0.54), CLOTH(), seg=32, rot=Matrix.Rotation(math.pi / 2, 4, "X"))
    return m.build()


def build_incense_bowl():
    """Brass incense burner (lư hương) with 3 incense sticks. ~0.18 x 0.18 x 0.23 m."""
    m = Model("incense_bowl")
    m.lathe([(0.05, 0.0), (0.075, 0.01), (0.092, 0.04), (0.088, 0.07), (0.098, 0.082),
             (0.09, 0.084), (0.072, 0.07), (0.066, 0.04), (0.04, 0.02)], (0, 0, 0), GOLD(), seg=32)
    for sx in (-0.02, 0.0, 0.02):
        m.cyl(0.0025, 0.16, (sx, 0.0 if sx else 0.015, 0.06), mat("incense_stick", (0.25, 0.08, 0.04), 0.9), seg=6)
        m.cyl(0.0028, 0.008, (sx, 0.0 if sx else 0.015, 0.212), mat("ember", (0.8, 0.1, 0.02), 0.5, emit=(1, 0.2, 0.02)), seg=6)
    return m.build()


def build_tablet():
    """Ancestor tablet (bài vị). 0.16 x 0.07 x 0.31 m."""
    m = Model("ancestor_tablet")
    m.box((0.16, 0.07, 0.03), (0, 0, 0), LACQD(), bevel=0.004)
    m.box((0.12, 0.024, 0.25), (0, 0, 0.03), LACQ(), bevel=0.004)
    m.box((0.145, 0.034, 0.018), (0, 0, 0.28), GOLD(), bevel=0.003)
    m.box((0.09, 0.004, 0.17), (0, -0.0135, 0.07), GOLD(), bevel=0)
    m.box((0.07, 0.005, 0.15), (0, -0.0158, 0.08), mat("tablet_paper", "paper", 0.9), bevel=0)
    return m.build()


def build_candlestick():
    """Brass candlestick with a red candle. 0.08 x 0.08 x 0.36 m."""
    m = Model("candlestick")
    m.lathe([(0.04, 0.0), (0.04, 0.012), (0.022, 0.03), (0.012, 0.045), (0.016, 0.07), (0.012, 0.095),
             (0.03, 0.115), (0.03, 0.125), (0.02, 0.125)], (0, 0, 0), GOLD(), seg=24)
    m.cyl(0.018, 0.22, (0, 0, 0.125), LACQ(), seg=20)
    m.cyl(0.0022, 0.016, (0, 0, 0.345), mat("wick", "ink", 0.9), seg=6)
    return m.build()


def build_fruit_tray():
    """Footed brass tray for the five-fruit offering (mâm ngũ quả). 0.32 x 0.32 x 0.1 m."""
    m = Model("fruit_tray")
    m.lathe([(0.05, 0.0), (0.045, 0.012), (0.035, 0.03), (0.06, 0.05), (0.15, 0.07), (0.16, 0.085),
             (0.15, 0.088), (0.05, 0.06), (0.03, 0.045)], (0, 0, 0), GOLD(), seg=32)
    return m.build()


def build_orange():
    """Orange (r = 3.5 cm)."""
    m = Model("orange")
    m.sphere(0.035, (0, 0, 0.033), mat("orange", (0.8, 0.22, 0.02), 0.5), scale=(1, 1, 0.94), seg=20, rings=12)
    m.sphere(0.006, (0, 0, 0.066), mat("stem", (0.06, 0.15, 0.03), 0.8), seg=8, rings=5)
    return m.build()


def build_plate():
    """Blue-rimmed ceramic plate (đĩa). Diameter 0.25 m, height 0.02 m."""
    m = Model("plate")
    m.lathe([(0.07, 0.0), (0.07, 0.003), (0.11, 0.014), (0.124, 0.02), (0.116, 0.02), (0.106, 0.01),
             (0.065, 0.007)], (0, 0, 0), CERAMIC(), seg=40)
    m.lathe([(0.1, 0.0125), (0.124, 0.0205), (0.1245, 0.0207), (0.1, 0.0127)], (0, 0, 0),
            mat("plate_blue", (0.02, 0.06, 0.28), 0.25), seg=40)
    return m.build()


def build_chicken():
    """Boiled chicken (gà luộc), golden skin, lying on its belly with the neck curled up. ~0.24 x 0.12 x 0.17 m."""
    m = Model("chicken_boiled")
    skin = mat("chicken_skin", (0.62, 0.34, 0.07), 0.38)
    comb = mat("comb", (0.5, 0.02, 0.02), 0.5)
    m.sphere(0.075, (0, 0, 0.065), skin, scale=(0.95, 1.35, 0.8), seg=24, rings=14)           # body
    m.sphere(0.04, (0, 0.085, 0.075), skin, scale=(0.9, 0.8, 0.9), seg=16, rings=10)           # breast
    m.sphere(0.03, (0, -0.1, 0.08), skin, scale=(0.9, 1.1, 0.8), seg=14, rings=8)              # tail
    for sx in (-1, 1):
        m.sphere(0.04, (sx * 0.06, 0.02, 0.06), skin, scale=(0.5, 1.2, 0.8), seg=14, rings=8)   # wings tucked
        m.sphere(0.028, (sx * 0.055, 0.075, 0.025), skin, scale=(0.9, 1.5, 0.6), seg=14, rings=8)  # drumsticks
    m.cyl(0.018, 0.1, (0, 0.1, 0.07), skin, r_top=0.014, seg=12, rot=Matrix.Rotation(-0.55, 4, "X"))  # neck
    m.sphere(0.024, (0, 0.135, 0.15), skin, scale=(0.9, 1.15, 0.95), seg=16, rings=10)         # head
    m.cyl(0.006, 0.03, (0, 0.152, 0.148), mat("beak", (0.7, 0.45, 0.08), 0.5), r_top=0.001, seg=8,
          rot=Matrix.Rotation(math.pi / 2, 4, "X"))
    m.box((0.008, 0.03, 0.025), (0, 0.13, 0.165), comb, bevel=0.002)                           # comb
    for sx in (-1, 1):
        m.sphere(0.0035, (sx * 0.016, 0.145, 0.158), mat("eye", "ink", 0.2), seg=8, rings=5)
    return m.build()


BUILDERS = [build_altar, build_incense_bowl, build_tablet, build_candlestick, build_fruit_tray, build_orange,
            build_plate, build_chicken]


def run(preview=True):
    clear_all()
    objs = []
    for fn in BUILDERS:
        ob = fn()
        print(stats(ob))
        print("  exported:", export_glb(ob, ob.name))
        objs.append(ob)
    if preview:  # lay the models out for viewing AFTER exporting (the .glb files keep the origin at the base)
        x = -1.2
        altar = objs[0]
        place(altar, 0, 0, 0)
        # put the offerings on the altar top
        top = 1.10
        place(objs[1], 0.0, -0.02, top)       # incense bowl
        place(objs[2], 0.0, 0.17, top)        # tablet
        place(objs[3], -0.68, 0.12, top)      # candlestick L
        r = bpy.data.objects.new("candlestick_R", objs[3].data)   # linked duplicate (same mesh)
        bpy.context.scene.collection.objects.link(r)
        place(r, 0.68, 0.12, top)
        place(objs[4], -0.38, -0.05, top)     # fruit tray
        place(objs[5], -0.38, -0.05, top + 0.075)
        place(objs[6], 0.34, -0.05, top)      # plate
        place(objs[7], 0.34, -0.05, top + 0.02)
    return objs

