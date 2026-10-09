# Junk-built rat homes for the banyan hamlet (playtest 2026-10-09, Albert: "those houses look bad, redo").
# The rats live in what the dead human village left behind: a broken clay jar on its side, an old tea tin, a dried
# bottle gourd, and the elder's house of two stacked tea crates under real thatch. Rat-sized (a rat is ~22 cm long).
# Real CC0 textures through cc0_mat (Poly Haven, swapped in Godot); colliders carry surface words for climbing.
# Run inside Blender:  exec(open(".../rat_homes.py").read()); export_registry(HOMES)
import sys, importlib, math, random
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *
from mathutils import Matrix, Vector
import bmesh


def _mats():
    return {
        "planks": cc0_mat("weathered_planks"),
        "dark": cc0_mat("dark_wooden_planks"),
        "thatch": cc0_mat("thatch_roof_angled"),
        "leaves": cc0_mat("dry_decay_leaves"),
        "clay": cc0_mat("clay_plaster"),
        "tin": cc0_mat("rusty_painted_metal"),
        "cloth": cc0_mat("fabric_pattern_05"),
        "door": cc0_mat("wood_peeling_paint_weathered"),
        "bamboo": cc0_mat("bamboo_wall"),
        "paper": mat("paper_window", (0.9, 0.6, 0.3), rough=0.8, emit=(1.0, 0.55, 0.2), emit_strength=2.5),
        "hole": mat("rat_door", (0.035, 0.022, 0.014), rough=0.95),
        "red": mat("tet_red", (0.55, 0.04, 0.03), rough=0.55),
        "gold": mat("tet_gold", (0.85, 0.62, 0.2), rough=0.4, metal=0.6),
        "gourd": mat("dried_gourd", (0.11, 0.065, 0.025), rough=0.5),        # linear: a dark tan in sRGB
        "twig": mat("twig", (0.22, 0.14, 0.07), rough=0.9),
        "lantern": mat("lantern_tiny", (0.6, 0.03, 0.02), rough=0.6, emit=(1.0, 0.2, 0.05), emit_strength=3.0),
    }


def _rotate(m, faces, rot, pivot=(0, 0, 0)):
    verts = list({v for f in faces for v in f.verts})
    bmesh.ops.rotate(m.bm, verts=verts, cent=Vector(pivot), matrix=rot)


def _move(m, faces, d):
    verts = list({v for f in faces for v in f.verts})
    bmesh.ops.translate(m.bm, verts=verts, vec=Vector(d))


def _straw_tufts(m, mt, x0, x1, y, z, n, rnd, length=0.05):
    """Loose straw ends hanging off a thatch edge."""
    for i in range(n):
        x = x0 + (x1 - x0) * (i + rnd.random()) / n
        m.blade((x, y, z), -length, 0.006, rnd.uniform(0, 6.28), 0.012, mt, segs=2)


# ------------------------------------------------------------------------------------------------ the elder's house
def build_elder_home():
    """Two stacked wooden tea crates; thatch gable roof on the upper one; a cloth awning over a curtained door;
    paper windows; red Tết couplets; a porch rail of chopsticks. 0.62 x 0.46 x ~0.62 m."""
    M = _mats()
    rnd = random.Random(7)
    m = Model("rat_home_elder")
    W, D, H = 0.62, 0.44, 0.30
    # lower crate: slatted sides with gaps (dark behind them)
    m.box((W - 0.02, D - 0.02, H - 0.01), (0, 0, 0), M["hole"], 0.0)
    for k in range(4):
        z = 0.008 + k * 0.074
        m.box((W, 0.012, 0.062), (0, -D / 2, z), M["planks"], 0.002)            # front slats
        m.box((W, 0.012, 0.062), (0, D / 2, z), M["planks"], 0.002)
        m.box((0.012, D, 0.062), (-W / 2, 0, z), M["planks"], 0.002)
        m.box((0.012, D, 0.062), (W / 2, 0, z), M["planks"], 0.002)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.box((0.022, 0.022, H), (sx * (W / 2 - 0.004), sy * (D / 2 - 0.004), 0), M["dark"], 0.002)   # corner posts
    m.box((W + 0.02, D + 0.02, 0.014), (0, 0, H), M["planks"], 0.002)            # its lid = the upper floor
    # door with a cloth curtain, and a cloth awning on two chopsticks
    m.box((0.13, 0.006, 0.17), (-0.12, -D / 2 - 0.004, 0.0), M["hole"], 0.0)
    m.box((0.12, 0.004, 0.13), (-0.12, -D / 2 - 0.008, 0.035), M["cloth"], 0.0)
    awn = m.box((0.22, 0.12, 0.004), (-0.12, -D / 2 - 0.06, 0.205), M["cloth"], 0.0)
    _rotate(m, awn, Matrix.Rotation(math.radians(-14), 3, "X"), (-0.12, -D / 2, 0.21))
    for sx in (-1, 1):
        m.beam((-0.12 + sx * 0.1, -D / 2 - 0.115, 0.0), (-0.12 + sx * 0.1, -D / 2 - 0.115, 0.19), 0.006, 0.006, M["twig"], 0.0)
    # paper windows (lit)
    m.box((0.1, 0.006, 0.07), (0.15, -D / 2 - 0.003, 0.13), M["paper"], 0.0)
    m.box((0.12, 0.008, 0.012), (0.15, -D / 2 - 0.006, 0.12), M["dark"], 0.0)
    m.box((0.006, 0.08, 0.06), (W / 2 + 0.003, 0.05, 0.14), M["paper"], 0.0)
    # red couplets beside the door with gold characters
    for sx, ch in ((-1, "福"), (1, "喜")):
        x = -0.12 + sx * 0.095
        m.box((0.03, 0.004, 0.11), (x, -D / 2 - 0.007, 0.04), M["red"], 0.0)
        m.text(ch, (x, -D / 2 - 0.011, 0.095), M["gold"], size=0.022, extrude=0.002)
    # porch: a plank step and a chopstick rail
    m.box((0.3, 0.07, 0.012), (-0.12, -D / 2 - 0.035, 0.0), M["planks"], 0.002)
    for i in range(6):
        m.beam((0.03 + i * 0.045, -D / 2 - 0.05, 0.0), (0.03 + i * 0.045, -D / 2 - 0.05, 0.07), 0.005, 0.005, M["twig"], 0.0)
    m.beam((0.02, -D / 2 - 0.05, 0.07), (0.27, -D / 2 - 0.05, 0.07), 0.006, 0.006, M["twig"], 0.0)
    # upper crate, set back
    w2, d2, h2 = 0.42, 0.32, 0.2
    y2 = 0.04
    m.box((w2, d2, h2), (0.06, y2, H + 0.014), M["planks"], 0.003)
    m.box((0.08, 0.006, 0.06), (0.06, y2 - d2 / 2 - 0.003, H + 0.09), M["paper"], 0.0)
    m.box((0.1, 0.008, 0.012), (0.06, y2 - d2 / 2 - 0.006, H + 0.08), M["dark"], 0.0)
    # thatch gable roof over the upper crate
    top = H + 0.014 + h2
    over = 0.06
    gy0, gy1 = y2 - d2 / 2 - over, y2 + d2 / 2 + over
    m.prism_yz([(gy0, top - 0.02), (gy1, top - 0.02), ((gy0 + gy1) / 2, top + 0.17)], 0.06 - w2 / 2 - over, 0.06 + w2 / 2 + over, M["thatch"])
    m.box((w2 + 2 * over + 0.02, 0.03, 0.03), (0.06, (gy0 + gy1) / 2, top + 0.155), M["dark"], 0.003)      # ridge
    _straw_tufts(m, M["thatch"], 0.06 - w2 / 2 - over, 0.06 + w2 / 2 + over, gy0 + 0.01, top - 0.015, 14, rnd)
    # two tiny red lanterns on the eave
    for x in (-0.12, 0.24):
        m.beam((x, gy0 + 0.02, top - 0.02), (x, gy0 + 0.02, top - 0.06), 0.002, 0.002, M["twig"], 0.0)
        m.sphere(0.018, (x, gy0 + 0.02, top - 0.08), M["lantern"], scale=(1, 1, 1.25), seg=10, rings=6)
    cols = [col_box("rat_home_elder_crate_wood", (W, D, H + 0.014), (0, 0, 0)),
            col_box("rat_home_elder_upper_wood", (w2, d2, h2), (0.06, y2, H + 0.014)),
            col_box("rat_home_elder_roof_straw", (w2 + 2 * over, gy1 - gy0, 0.17), (0.06, (gy0 + gy1) / 2, top - 0.02))]
    return m.build(), cols


# ------------------------------------------------------------------------------------------------ the jar
def build_pot_home():
    """A big clay jar (chum) lying on its side, half sunk in the ground; its mouth closed by a woven bamboo door with
    a round hole; the crack in its top patched with dried leaves; a bamboo-tube chimney. ~0.6 x 0.42 x 0.38 m."""
    M = _mats()
    rnd = random.Random(3)
    m = Model("rat_home_pot")
    R, L = 0.2, 0.58
    prof = [(0.06, 0.0), (0.15, 0.02), (0.19, 0.1), (R, 0.22), (0.19, 0.36), (0.15, 0.46), (0.11, 0.52), (0.115, 0.56), (0.115, L)]
    body = m.lathe(prof, (0, 0, 0), M["clay"], seg=28)
    # lie it down: its axis along -Y (mouth to the front), sunk 3 cm into the ground
    _rotate(m, body, Matrix.Rotation(math.radians(90), 3, "X"))
    _move(m, body, (0, L / 2, R - 0.03))
    mouth_y = -L / 2
    # bamboo door in the mouth, a dark round doorway in it
    door = m.cyl(0.108, 0.012, (0, 0, 0), M["bamboo"], seg=20)
    _rotate(m, door, Matrix.Rotation(math.radians(90), 3, "X"))
    _move(m, door, (0, mouth_y - 0.004, R - 0.03))
    hole = m.cyl(0.05, 0.006, (0, 0, 0), M["hole"], seg=16)
    _rotate(m, hole, Matrix.Rotation(math.radians(90), 3, "X"))
    _move(m, hole, (0.0, mouth_y - 0.012, R - 0.06))
    # leaf patch over the broken top, and a chimney
    m.sphere(0.11, (0.04, 0.05, 2 * R - 0.05), M["leaves"], scale=(1.1, 1.3, 0.28), seg=14, rings=8)
    m.cyl(0.02, 0.14, (-0.07, 0.12, 2 * R - 0.06), M["bamboo"], seg=10)
    m.cyl(0.024, 0.012, (-0.07, 0.12, 2 * R + 0.075), M["twig"], seg=10)
    # a glowing chink in the clay beside the door, and a step stone
    m.box((0.035, 0.01, 0.05), (0.13, mouth_y + 0.06, R + 0.02), M["paper"], 0.0)
    m.box((0.14, 0.08, 0.025), (0.0, mouth_y - 0.06, 0.0), M["planks"], 0.003)
    _straw_tufts(m, M["thatch"], -0.1, 0.12, 0.0, 2 * R - 0.05, 8, rnd, 0.035)
    cols = [col_box("rat_home_pot_clay_plaster", (0.36, L, 2 * R - 0.03), (0, 0, 0)),
            col_box("rat_home_pot_roof_straw", (0.24, 0.3, 0.05), (0.04, 0.05, 2 * R - 0.06))]
    return m.build(), cols


# ------------------------------------------------------------------------------------------------ the tea tin
def build_tin_home():
    """An old square tea tin, rust through its red paint: a door cut in it with the flap bent open, a round lit
    window, the lid propped up as a roof under a thatch of straw. 0.26 x 0.22 x ~0.44 m."""
    M = _mats()
    rnd = random.Random(11)
    m = Model("rat_home_tin")
    W, D, H = 0.26, 0.22, 0.34
    m.box((W, D, H), (0, 0, 0), M["tin"], 0.006)
    # paper label band with 茶 (tea)
    m.box((W + 0.004, D + 0.004, 0.08), (0, 0, 0.2), M["red"], 0.004)
    m.text("茶", (0.06, -D / 2 - 0.004, 0.24), M["gold"], size=0.05, extrude=0.002)
    # door: a dark cut, the cut flap bent outwards
    m.box((0.09, 0.006, 0.13), (-0.055, -D / 2 - 0.002, 0.0), M["hole"], 0.0)
    flap = m.box((0.09, 0.004, 0.13), (-0.055, -D / 2 - 0.002, 0.0), M["tin"], 0.0)
    _rotate(m, flap, Matrix.Rotation(math.radians(-65), 3, "Z"), (-0.1, -D / 2, 0.0))
    # round window
    win = m.cyl(0.03, 0.006, (0, 0, 0), M["paper"], seg=16)
    _rotate(m, win, Matrix.Rotation(math.radians(90), 3, "X"))
    _move(m, win, (0.07, -D / 2 - 0.002, 0.11))
    ring = m.lathe([(0.03, -0.003), (0.036, -0.003), (0.036, 0.003), (0.03, 0.003)], (0, 0, 0), M["twig"], seg=16, loop=True)
    _rotate(m, ring, Matrix.Rotation(math.radians(90), 3, "X"))
    _move(m, ring, (0.07, -D / 2 - 0.004, 0.11))
    # the lid, propped up at the back as a lean-to roof, with straw on it
    lid = m.box((W + 0.03, D + 0.05, 0.02), (0, 0, 0), M["tin"], 0.004)
    _rotate(m, lid, Matrix.Rotation(math.radians(-16), 3, "X"))
    _move(m, lid, (0, -0.015, H + 0.035))
    th = m.box((W + 0.05, D + 0.07, 0.035), (0, 0, 0), M["thatch"], 0.008)
    _rotate(m, th, Matrix.Rotation(math.radians(-16), 3, "X"))
    _move(m, th, (0, -0.015, H + 0.055))
    m.beam((-W / 2 + 0.02, D / 2 - 0.01, H), (-W / 2 + 0.02, D / 2 - 0.01, H + 0.09), 0.008, 0.008, M["twig"], 0.0)
    m.beam((W / 2 - 0.02, D / 2 - 0.01, H), (W / 2 - 0.02, D / 2 - 0.01, H + 0.09), 0.008, 0.008, M["twig"], 0.0)
    _straw_tufts(m, M["thatch"], -W / 2 - 0.02, W / 2 + 0.02, -D / 2 - 0.05, H + 0.02, 10, rnd, 0.04)
    # a bottle-cap doormat
    m.cyl(0.035, 0.008, (-0.055, -D / 2 - 0.05, 0.0), M["red"], seg=14)
    cols = [col_box("rat_home_tin_metal", (W, D, H), (0, 0, 0)),
            col_box("rat_home_tin_roof_straw", (W + 0.05, D + 0.07, 0.11), (0, 0, H))]
    return m.build(), cols


# ------------------------------------------------------------------------------------------------ the gourd
def build_gourd_home():
    """A dried bottle gourd standing up: round door in the lower bulb under a leaf hood, a window in the upper bulb
    reached by a twig ladder, the stem left on top. ~0.36 wide, 0.56 tall."""
    M = _mats()
    m = Model("rat_home_gourd")
    prof = [(0.05, 0.0), (0.12, 0.012), (0.165, 0.06), (0.175, 0.13), (0.16, 0.2), (0.12, 0.26), (0.085, 0.3),
            (0.08, 0.33), (0.1, 0.37), (0.115, 0.42), (0.1, 0.47), (0.06, 0.505), (0.02, 0.515)]
    m.lathe(prof, (0, 0, 0), M["gourd"], seg=28)
    m.cyl(0.012, 0.05, (0.0, 0.0, 0.51), M["twig"], seg=8, r_top=0.008)
    # door in the lower bulb, with a dried-leaf hood
    door = m.cyl(0.055, 0.012, (0, 0, 0), M["hole"], seg=18)
    _rotate(m, door, Matrix.Rotation(math.radians(90), 3, "X"))
    _move(m, door, (0.0, -0.166, 0.08))
    hood = m.sphere(0.08, (0.0, -0.17, 0.155), M["leaves"], scale=(1.2, 0.55, 0.3), seg=12, rings=6)
    # window in the upper bulb, and the twig ladder up to it
    win = m.cyl(0.03, 0.01, (0, 0, 0), M["paper"], seg=14)
    _rotate(m, win, Matrix.Rotation(math.radians(90), 3, "X"))
    _move(m, win, (0.0, -0.112, 0.42))
    for sx in (-1, 1):
        m.beam((0.08 + sx * 0.025, -0.2, 0.0), (0.05 + sx * 0.025, -0.115, 0.4), 0.006, 0.006, M["twig"], 0.0)
    for i in range(7):
        t = (i + 0.7) / 7.5
        y = -0.2 + 0.085 * t
        z = 0.4 * t
        m.beam((0.08 - 0.03 * t - 0.03, y, z), (0.08 - 0.03 * t + 0.03, y, z), 0.005, 0.005, M["twig"], 0.0)
    m.box((0.12, 0.07, 0.02), (0.0, -0.21, 0.0), M["planks"], 0.003)
    cols = [col_cyl("rat_home_gourd_wood", 0.17, 0.3, (0, 0, 0)),
            col_cyl("rat_home_gourd_top_wood", 0.11, 0.22, (0, 0, 0.3))]
    return m.build(), cols


HOMES = {"rat_home_elder": build_elder_home, "rat_home_pot": build_pot_home, "rat_home_tin": build_tin_home,
         "rat_home_gourd": build_gourd_home}
