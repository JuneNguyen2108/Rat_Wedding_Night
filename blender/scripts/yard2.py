# Extra yard models for Chapter 2: cover, hiding places and clutter so the mouse has room to run and hide.
# Same conventions as props.py: origin = centre of the base, front = -Y, metres. Each builder returns (object, [colliders]).
import sys, importlib, math, random
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common, props
importlib.reload(common)
importlib.reload(props)
from common import *

ROT_X = Matrix.Rotation(math.pi / 2, 4, "X")
ROT_Y = Matrix.Rotation(math.pi / 2, 4, "Y")


def build_hand_cart():
    """Two-wheeled wooden hand cart (xe keo), tipped on its shafts: 1.5 x 0.8 x 0.7 m. Mice can hide under the bed."""
    k = props.M()
    m = Model("hand_cart")
    w, wd, iron = k["wood"], k["wood_d"], k["iron"]
    # bed raised 0.3 m on two side rails
    for sx in (-1, 1):
        m.box((1.1, 0.06, 0.06), (0.0, sx * 0.3, 0.27), wd, 0.004)
    m.box((1.1, 0.64, 0.03), (0, 0, 0.33), w, 0.004)
    for sx in (-1, 1):
        m.box((1.1, 0.03, 0.22), (0, sx * 0.325, 0.36), w, 0.004)
    m.box((0.03, 0.64, 0.22), (-0.55, 0, 0.36), w, 0.004)
    m.box((0.03, 0.64, 0.22), (0.55, 0, 0.36), w, 0.004)
    # shafts forward (+X), resting on the ground at the end
    for sx in (-1, 1):
        m.beam((0.5, sx * 0.3, 0.3), (1.5, sx * 0.3, 0.04), 0.045, 0.045, wd, 0.004)
    m.beam((1.45, -0.3, 0.06), (1.45, 0.3, 0.06), 0.03, 0.03, wd, 0.003)
    # wheels (x axis -> rotate cylinders about X to lie along Y)
    for sy in (-1, 1):
        m.cyl(0.3, 0.05, (-0.1, sy * 0.38, 0.3 - 0.025), wd, seg=24, bevel=0.004, rot=ROT_X)
        m.cyl(0.04, 0.09, (-0.1, sy * 0.38, 0.3 - 0.045), iron, seg=12, rot=ROT_X)
    cols = [col_box("cart_bed", (1.12, 0.66, 0.04), (0, 0, 0.31)),
            col_box("cart_side_l", (1.12, 0.04, 0.22), (0, -0.325, 0.33)), col_box("cart_side_r", (1.12, 0.04, 0.22), (0, 0.325, 0.33)),
            col_box("cart_back", (0.04, 0.66, 0.22), (-0.55, 0, 0.33)), col_box("cart_front", (0.04, 0.66, 0.22), (0.55, 0, 0.33)),
            col_box("cart_wheel_l", (0.5, 0.05, 0.5), (-0.1, -0.38, 0.0)), col_box("cart_wheel_r", (0.5, 0.05, 0.5), (-0.1, 0.38, 0.0))]
    return m.build(), cols


def build_barrel():
    """Wooden barrel with iron hoops: 0.55 x 0.55 x 0.8 m."""
    k = props.M()
    m = Model("barrel")
    m.lathe([(0.2, 0.0), (0.26, 0.2), (0.28, 0.4), (0.26, 0.6), (0.2, 0.8)], (0, 0, 0), k["wood"], seg=24)
    for z, r in ((0.08, 0.235), (0.25, 0.27), (0.55, 0.27), (0.72, 0.235)):
        m.cyl(r + 0.004, 0.025, (0, 0, z), k["iron"], seg=24)
    return m.build(), [col_cyl("barrel", 0.27, 0.8, (0, 0, 0), seg=14)]


def build_crate():
    """Slatted wooden crate: 0.6 x 0.45 x 0.4 m."""
    k = props.M()
    m = Model("crate")
    for z in (0.0, 0.1, 0.2, 0.3):
        m.box((0.6, 0.02, 0.095), (0, -0.215, z), k["wood"], 0.003)
        m.box((0.6, 0.02, 0.095), (0, 0.215, z), k["wood"], 0.003)
        m.box((0.02, 0.41, 0.095), (-0.29, 0, z), k["wood"], 0.003)
        m.box((0.02, 0.41, 0.095), (0.29, 0, z), k["wood"], 0.003)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.box((0.04, 0.04, 0.4), (sx * 0.28, sy * 0.205, 0), k["wood_d"], 0.003)
    m.box((0.56, 0.41, 0.02), (0, 0, 0.0), k["wood_d"], 0.002)
    return m.build(), [col_box("crate", (0.6, 0.45, 0.4), (0, 0, 0))]


def build_straw_pile():
    """Loose pile of rice straw: 1.1 x 0.9 x 0.9 m with a solid core (the mouse can hop onto the loose edge)."""
    rnd = random.Random(11)
    straw = tex_mat("thatch_t", "thatch.png", (0.6, 0.6), rough=1.0)
    m = Model("straw_pile")
    m.sphere(0.5, (0, 0, 0.05), straw, scale=(1.1, 0.9, 0.7), seg=18, rings=10)
    for i in range(40):
        a = rnd.random() * math.tau
        r = rnd.random() * 0.45
        m.blade((math.cos(a) * r * 1.1, math.sin(a) * r * 0.9, 0.12 + rnd.random() * 0.12), 0.18 + rnd.random() * 0.18, 0.02,
                rnd.random() * math.tau, 0.1 + rnd.random() * 0.12, straw, segs=2)
    return m.build(), [col_cyl("straw_core", 0.32, 0.25, (0, 0, 0), seg=10)]


def build_brick_stack():
    """Neat stack of bricks: 0.5 x 0.3 x 0.4 m."""
    brick = tex_mat("brick_t", "brick.png", (0.6, 0.6), rough=0.9)
    m = Model("brick_stack")
    for r in range(8):
        for c in range(2):
            x = -0.12 + c * 0.245 + (0.06 if r % 2 else 0.0) - 0.03
            m.box((0.23, 0.11, 0.045), (x, -0.08, r * 0.05), brick, 0.002)
            m.box((0.23, 0.11, 0.045), (x, 0.08, r * 0.05), brick, 0.002)
    return m.build(), [col_box("bricks", (0.5, 0.3, 0.4), (0, 0, 0))]


def build_drying_rack():
    """Bamboo drying rack with hanging cloth: 1.3 x 0.5 x 1.1 m. Hide under the hem."""
    k = props.M()
    cloth = mat("rack_cloth", (0.2, 0.14, 0.09), rough=1.0)
    m = Model("drying_rack")
    for sx in (-1, 1):
        m.beam((sx * 0.6, -0.22, 0), (sx * 0.6, 0.0, 1.1), 0.04, 0.04, k["bamboo"], 0.003)
        m.beam((sx * 0.6, 0.22, 0), (sx * 0.6, 0.0, 1.1), 0.04, 0.04, k["bamboo"], 0.003)
    m.beam((-0.62, 0, 1.08), (0.62, 0, 1.08), 0.035, 0.035, k["bamboo"], 0.003)
    m.box((1.1, 0.012, 0.55), (0, 0, 0.5), cloth, 0.002)
    cols = [col_box("rack_leg_a", (0.05, 0.05, 1.1), (-0.6, -0.1, 0)), col_box("rack_leg_b", (0.05, 0.05, 1.1), (-0.6, 0.1, 0)),
            col_box("rack_leg_c", (0.05, 0.05, 1.1), (0.6, -0.1, 0)), col_box("rack_leg_d", (0.05, 0.05, 1.1), (0.6, 0.1, 0)),
            col_box("rack_bar", (1.26, 0.04, 0.04), (0, 0, 1.06))]
    return m.build(), cols


def build_bush():
    """Dense leafy shrub: 1.2 x 1.2 x 0.9 m. Foliage only (no collision) - the mouse can squeeze in and hide."""
    rnd = random.Random(31)
    leaf = mat("bush_leaf", (0.03, 0.12, 0.025), rough=0.8)
    leaf2 = mat("bush_leaf2", (0.05, 0.16, 0.03), rough=0.8)
    stem = mat("bush_stem", (0.07, 0.04, 0.02), rough=0.9)
    m = Model("bush")
    for i in range(5):
        a = i * math.tau / 5
        m.beam((0, 0, 0), (math.cos(a) * 0.25, math.sin(a) * 0.25, 0.4), 0.025, 0.025, stem, 0.0)
    for i in range(34):
        a = rnd.random() * math.tau
        r = 0.15 + rnd.random() * 0.4
        z = 0.2 + rnd.random() * 0.55
        m.sphere(0.14 + rnd.random() * 0.1, (math.cos(a) * r, math.sin(a) * r, z), leaf if i % 2 else leaf2,
                 scale=(1, 1, 0.7), seg=8, rings=6)
    return m.build(), [col_cyl("bush_trunk", 0.04, 0.4, (0, 0, 0), seg=8)]


def build_log():
    """Fallen log: 1.0 x 0.28 x 0.28 m (lies along X)."""
    k = props.M()
    m = Model("log")
    m.cyl(0.13, 1.0, (0, 0, 0.13 - 0.5), k["wood_d"], r_top=0.115, seg=14, rot=ROT_Y)
    return m.build(), [col_box("log", (1.0, 0.26, 0.26), (0, 0, 0))]


def build_basket_pile():
    """A heap of old tied sacks: 0.7 x 0.5 x 0.35 m."""
    k = props.M()
    m = Model("sack_pile")
    m.sphere(0.2, (-0.15, 0, 0.12), k["sack"], scale=(1.3, 1.0, 0.65), seg=14, rings=8)
    m.sphere(0.2, (0.15, 0.06, 0.12), k["sack"], scale=(1.2, 1.0, 0.65), seg=14, rings=8)
    m.sphere(0.18, (0.0, -0.06, 0.26), k["sack"], scale=(1.3, 1.0, 0.6), seg=14, rings=8)
    return m.build(), [col_box("sack_pile", (0.7, 0.5, 0.34), (0, 0, 0))]


YARD2 = {
    "hand_cart": build_hand_cart, "barrel": build_barrel, "crate": build_crate, "straw_pile": build_straw_pile,
    "brick_stack": build_brick_stack, "drying_rack": build_drying_rack, "bush": build_bush, "log": build_log,
    "sack_pile": build_basket_pile,
}
