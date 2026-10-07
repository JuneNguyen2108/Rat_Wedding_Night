# Cat models for Chapter 2 (guards). Real size: a sitting cat is ~0.4 m tall, giant next to a 6 cm mouse.
# The sitting cat is three parts so Godot can animate it: body (static collider), head (origin = neck, scans left/right),
# tail (origin = tail root, sways). The sleeping cat is one curled mesh.
# Front = -Y, origin = centre of the base.
import sys, importlib, math
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *

FURS = {                       # name -> (tint of the grey fur texture, belly/chest colour)
    "ginger": ((1.0, 0.52, 0.2), (0.9, 0.78, 0.6)),
    "grey": ((0.42, 0.44, 0.5), (0.75, 0.75, 0.78)),
    "black": ((0.16, 0.15, 0.17), (0.3, 0.28, 0.28)),
}

NECK = (0.0, -0.05, 0.36)      # where the head joint sits on the body (body frame)
TAIL_ROOT = (0.0, 0.17, 0.05)


def _mats(fur):
    tint, belly = FURS[fur]
    return (tex_mat(f"fur_{fur}", "fur.png", (0.5, 0.5), rough=0.95, tint=tint),
            mat(f"belly_{fur}", tuple(c ** 2.2 for c in belly), rough=0.95),
            mat("cat_eye", (1.0, 0.7, 0.1), rough=0.2, emit=(1.0, 0.65, 0.05), emit_strength=4.0),
            mat("cat_pupil", (0.0, 0.0, 0.0), rough=0.4),
            mat("cat_nose", (0.5, 0.15, 0.15), rough=0.6),
            mat("whisker", (0.8, 0.8, 0.8), rough=0.5))


def build_cat_sit_body(fur="ginger"):
    """Sitting cat body (no head, no tail): 0.28 x 0.38 x 0.38 m."""
    f, belly, *_ = _mats(fur)
    m = Model(f"cat_{fur}_body")
    m.sphere(0.13, (0, 0.05, 0.14), f, scale=(1.0, 1.15, 1.05), seg=20, rings=12)              # haunches
    m.sphere(0.1, (0, -0.02, 0.26), f, scale=(0.85, 0.85, 1.35), seg=20, rings=12)              # chest / back
    m.sphere(0.07, (0, -0.075, 0.24), belly, scale=(0.9, 0.5, 1.5), seg=14, rings=8)            # white chest
    for sx in (-1, 1):
        m.cyl(0.03, 0.22, (sx * 0.05, -0.095, 0.0), f, r_top=0.026, seg=10)                      # front legs
        m.sphere(0.034, (sx * 0.05, -0.115, 0.018), belly, scale=(0.9, 1.35, 0.6), seg=10, rings=6)   # paws
        m.sphere(0.075, (sx * 0.1, 0.03, 0.09), f, scale=(0.6, 1.2, 1.0), seg=12, rings=8)       # thighs
        m.sphere(0.03, (sx * 0.095, -0.075, 0.015), belly, scale=(0.9, 1.6, 0.55), seg=10, rings=6)   # hind paws
    cols = [col_box("cat_haunch", (0.28, 0.32, 0.22), (0, 0.04, 0)), col_box("cat_chest", (0.2, 0.2, 0.38), (0, -0.01, 0))]
    return m.build(), cols


def build_cat_head(fur="ginger"):
    """Cat head with ears, glowing eyes, whiskers. Origin = neck joint (base of the skull)."""
    f, belly, eye, pupil, nose, whisker = _mats(fur)
    m = Model(f"cat_{fur}_head")
    m.sphere(0.075, (0, 0, 0.065), f, scale=(1.08, 0.95, 0.88), seg=22, rings=14)                # skull
    m.sphere(0.04, (0, -0.06, 0.04), belly, scale=(1.1, 0.8, 0.7), seg=14, rings=8)              # muzzle
    m.sphere(0.011, (0, -0.095, 0.052), nose, seg=8, rings=6)
    for sx in (-1, 1):
        m.cyl(0.032, 0.06, (sx * 0.05, 0.0, 0.1), f, r_top=0.004, seg=4)                          # ears
        m.cyl(0.018, 0.04, (sx * 0.05, -0.014, 0.104), nose, r_top=0.003, seg=4)
        m.sphere(0.0165, (sx * 0.034, -0.06, 0.08), eye, scale=(1.0, 0.5, 1.15), seg=12, rings=8)   # glowing eyes
        m.sphere(0.0065, (sx * 0.034, -0.0725, 0.08), pupil, scale=(0.55, 0.4, 1.7), seg=8, rings=6)
        for dz in (-0.008, 0.0, 0.008):
            m.beam((sx * 0.03, -0.085, 0.045 + dz), (sx * 0.1, -0.09, 0.045 + dz * 3), 0.0012, 0.0012, whisker, 0.0)
    cols = [col_box("cat_skull", (0.15, 0.15, 0.13), (0, -0.01, 0.0))]
    return m.build(), cols


def build_cat_tail(fur="ginger"):
    """Cat tail curling around the paws (rests on the ground). Origin = tail root. Mesh points along +Y then bends to -X."""
    f, *_ = _mats(fur)
    m = Model(f"cat_{fur}_tail")
    pts = [(0.0, 0.0, 0.0), (0.0, 0.1, -0.02), (-0.06, 0.2, -0.03), (-0.16, 0.24, -0.035), (-0.24, 0.19, -0.035), (-0.27, 0.1, -0.035)]
    for i in range(len(pts) - 1):
        r = 0.026 - i * 0.002
        m.beam(pts[i], pts[i + 1], r * 2, r * 2, f, 0.0)
        m.sphere(r, pts[i + 1], f, seg=10, rings=6)
    return m.build(), []


def build_cat_sleep(fur="grey"):
    """Cat asleep, curled into a loaf: 0.44 x 0.36 x 0.2 m. The glowing eyes stay shut (no glow)."""
    f, belly, *_ = _mats(fur)
    m = Model(f"cat_{fur}_sleep")
    m.sphere(0.2, (0, 0.02, 0.11), f, scale=(1.0, 1.1, 0.55), seg=24, rings=12)                  # body
    m.sphere(0.075, (-0.12, -0.17, 0.065), f, scale=(1.1, 0.95, 0.85), seg=18, rings=10)         # head resting on the paws
    m.sphere(0.036, (-0.12, -0.235, 0.05), belly, scale=(1.1, 0.8, 0.7), seg=10, rings=6)
    for sx in (-1, 1):
        m.cyl(0.028, 0.045, (-0.12 + sx * 0.05, -0.18, 0.1), f, r_top=0.004, seg=4)              # ears
        m.sphere(0.028, (-0.12 + sx * 0.05, -0.215, 0.03), belly, scale=(1.0, 1.5, 0.6), seg=8, rings=6)   # paws tucked in
    pts = [(0.16, 0.12, 0.03), (0.2, 0.0, 0.03), (0.18, -0.12, 0.03), (0.1, -0.2, 0.03)]         # tail wrapped round
    for i in range(len(pts) - 1):
        m.beam(pts[i], pts[i + 1], 0.045, 0.045, f, 0.0)
        m.sphere(0.0235, pts[i + 1], f, seg=10, rings=6)
    return m.build(), [col_box("cat_sleep", (0.4, 0.4, 0.2), (0, 0, 0))]


CATS = {
    "cat_ginger_body": lambda: build_cat_sit_body("ginger"), "cat_ginger_head": lambda: build_cat_head("ginger"),
    "cat_ginger_tail": lambda: build_cat_tail("ginger"),
    "cat_black_body": lambda: build_cat_sit_body("black"), "cat_black_head": lambda: build_cat_head("black"),
    "cat_black_tail": lambda: build_cat_tail("black"),
    "cat_grey_sleep": lambda: build_cat_sleep("grey"),
}
