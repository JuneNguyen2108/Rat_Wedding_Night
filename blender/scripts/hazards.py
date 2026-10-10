# M3 hazards (requirements ENM-4, OBS-1, OBS-2): village ghost, spring mousetrap (separate snap bar), bamboo cage trap.
# Front = -Y, origin = centre of the base, metres. Exported pieces are assembled and animated in Godot.
import sys, importlib, math
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *


NECK = 1.5                       # the ghost's head is a separate object, pivoting at the top of the neck


def build_ghost():
    """Hồn làng (playtest 2026-10-10: "not scary at all"): a dead village woman, 1.75 m, hunched, in a dirty white
    mourning robe whose torn hem fades to nothing; arms too long, fingers to the knees. The head (exported as a separate
    object `ghost_head`, origin at the neck) hangs tilted under long black hair, one eye glowing through it, the mouth
    a long black hole, the white khăn tang band round the head. Materials are named for the Godot ghost shader:
    ghost_robe, ghost_skin, ghost_hair, ghost_eye, ghost_mouth, ghost_band."""
    import random
    rnd = random.Random(13)
    robe = mat("ghost_robe", (0.62, 0.6, 0.55), rough=1.0)
    skin = mat("ghost_skin", (0.42, 0.47, 0.52), rough=1.0)
    hair = mat("ghost_hair", (0.01, 0.01, 0.012), rough=1.0)
    band = mat("ghost_band", (0.7, 0.68, 0.62), rough=1.0)
    m = Model("ghost")
    # robe: narrow shoulders, hanging loose, hunched forward (lathe, then lean the top part forward)
    prof = [(0.02, 0.05), (0.3, 0.06), (0.27, 0.3), (0.23, 0.62), (0.19, 0.95), (0.165, 1.2), (0.18, 1.34), (0.15, 1.43), (0.06, 1.5)]
    body = m.lathe(prof, (0, 0, 0), robe, seg=22)
    for v in {v for f in body for v in f.verts}:
        k = max(0.0, (v.co.z - 0.6) / 0.9)
        v.co.y -= 0.12 * k * k                                   # hunch
        v.co.x *= 1.0 - 0.15 * max(0.0, v.co.z - 1.25)          # sloping shoulders
    # torn strips round the hem: some reach the ground, some stop short (the shader dissolves the bottom)
    for a in range(26):
        ang = a / 26 * math.tau + rnd.uniform(-0.08, 0.08)
        r = 0.29
        x, y = math.cos(ang) * r, math.sin(ang) * r
        m.blade((x * 0.95, y * 0.95, 0.42 + rnd.uniform(-0.06, 0.06)), -(0.3 + rnd.uniform(0.0, 0.14)), 0.11, ang, 0.04, robe, segs=4, taper=0.45)
    # arms: too long, hanging slightly forward; long fingers
    for sx in (-1, 1):
        sh = (sx * 0.17, -0.12, 1.36)
        el = (sx * 0.22, -0.2, 0.98)
        wr = (sx * 0.21, -0.27, 0.6)
        m.beam(sh, el, 0.075, 0.075, robe, 0.02)                  # sleeve
        m.beam(el, wr, 0.05, 0.05, skin, 0.015)                   # bare forearm, thin
        m.sphere(0.04, (wr[0], wr[1] - 0.01, wr[2] - 0.03), skin, scale=(0.7, 0.5, 1.3), seg=10, rings=6)
        for f in range(4):
            fx = wr[0] + sx * (-0.03 + f * 0.02)
            tip = (fx + sx * 0.005, wr[1] - 0.03 - 0.01 * f, wr[2] - 0.2 - 0.03 * (f % 2))
            m.beam((fx, wr[1] - 0.01, wr[2] - 0.05), tip, 0.008, 0.008, skin, 0.0)
    # the neck, long, leaning forward to the head pivot
    m.beam((0.0, -0.13, 1.42), (0.0, -0.16, NECK + 0.02), 0.06, 0.06, skin, 0.015)
    ob = m.build()

    h = Model("ghost_head")                                      # built round the pivot (0, 0, 0) = neck top
    face = h.sphere(0.1, (0.0, -0.03, 0.11), skin, scale=(0.85, 0.95, 1.2), seg=18, rings=12)
    h.sphere(0.022, (-0.035, -0.115, 0.13), mat("ghost_mouth", (0.0, 0.0, 0.0), rough=1.0), scale=(1.1, 0.6, 0.9), seg=10, rings=6)   # empty socket
    h.sphere(0.014, (0.038, -0.118, 0.13), mat("ghost_eye", (0.85, 0.95, 1.0), rough=0.3, emit=(0.7, 0.9, 1.0), emit_strength=6.0), seg=10, rings=6)
    h.sphere(0.03, (0.0, -0.105, 0.035), mat("ghost_mouth", (0.0, 0.0, 0.0), rough=1.0), scale=(0.7, 0.5, 1.8), seg=10, rings=6)       # the mouth, too long
    h.lathe([(0.093, 0.15), (0.099, 0.152), (0.099, 0.172), (0.093, 0.174)], (0.0, -0.025, 0.0), band, seg=20, loop=True)        # khăn tang
    for sx in (-1, 1):
        h.blade((sx * 0.03, 0.08, 0.18), -0.45, 0.035, math.pi / 2 + sx * 0.2, 0.06, band, segs=4)                        # its tails
    # hair: wide strands from the crown down the back to the waist, and a curtain over the face that leaves a gap for
    # the one glowing eye
    for i in range(30):
        ang = i / 30 * math.tau
        if math.sin(ang) < -0.35:
            continue                                             # the face side is the curtain below
        base = (math.cos(ang) * 0.108, -0.03 + math.sin(ang) * 0.115, 0.19)
        h.blade(base, -rnd.uniform(0.7, 1.0), 0.05, ang, 0.03, hair, segs=6, taper=0.4)
    for k in range(11):
        x = -0.1 + k * 0.02
        if 0.022 < x < 0.052:
            continue                                             # the gap: the eye looks out here
        h.blade((x, -0.148 - 0.006 * (k % 2), 0.2), -rnd.uniform(0.5, 0.8), 0.03, -math.pi / 2, 0.015, hair, segs=6, taper=0.35)
    h.sphere(0.11, (0.0, 0.0, 0.17), hair, scale=(1.0, 1.0, 0.6), seg=16, rings=10)    # the crown (top and back only)
    head = h.build()
    head.location = (0.0, -0.17, NECK)
    return ob, [head]


def build_trap_base():
    """Spring mousetrap base (bẫy chuột): 0.1 x 0.05 board with the spring, catch and a lump of bait. 10 cm long."""
    wood = cc0_mat("weathered_planks")
    metal = mat("trap_metal", (0.35, 0.35, 0.37), rough=0.35, metal=0.9)
    bait = mat("trap_bait", (0.95, 0.85, 0.55), rough=0.7)
    m = Model("trap_base")
    m.box((0.05, 0.1, 0.008), (0, 0, 0), wood, 0.001)
    for sx in (-1, 1):
        m.cyl(0.004, 0.012, (sx * 0.018, 0.006, 0.008), metal, seg=8, rot=Matrix.Rotation(math.pi / 2, 4, "Y"))  # spring coils
    m.box((0.003, 0.05, 0.002), (0, -0.018, 0.008), metal, 0)                                   # catch bar
    m.box((0.014, 0.014, 0.002), (0, -0.03, 0.008), metal, 0)                                    # bait plate
    m.sphere(0.006, (0, -0.03, 0.013), bait, scale=(1.2, 1.0, 0.7), seg=8, rings=6)
    return m.build(), [col_box("trap_base_metal", (0.05, 0.1, 0.008), (0, 0, 0))]


def build_trap_bar():
    """The snap bar (U-shaped wire). Origin = the hinge; set open it lies flat towards +Y, it snaps over to -Y."""
    metal = mat("trap_metal", (0.35, 0.35, 0.37), rough=0.35, metal=0.9)
    m = Model("trap_bar")
    for sx in (-1, 1):
        m.beam((sx * 0.022, 0, 0), (sx * 0.022, 0.045, 0), 0.0025, 0.0025, metal, 0)
    m.beam((-0.022, 0.045, 0), (0.022, 0.045, 0), 0.0025, 0.0025, metal, 0)
    return m.build(), []


def build_cage():
    """Bamboo cage trap (lồng bẫy): 0.32 long, 0.2 wide, 0.22 high, open front (the door is separate), high window in
    the back wall (12-19 cm up) to climb out through. Colliders named bamboo (climbable)."""
    k = mat("cage_bamboo", (0.45, 0.36, 0.16), rough=0.6)
    m = Model("cage_trap")
    L, W, H = 0.32, 0.2, 0.22
    cols = [col_box("cage_floor_bamboo", (W, L, 0.008), (0, 0, 0))]
    m.box((W, L, 0.008), (0, 0, 0), k, 0.001)
    for sx in (-1, 1):                                                          # side walls: bars
        for i in range(9):
            y = -L / 2 + 0.02 + i * (L - 0.04) / 8
            m.cyl(0.004, H, (sx * W / 2, y, 0), k, seg=6)
        cols.append(col_box(f"cage_side_bamboo_{sx}", (0.01, L, H), (sx * W / 2, 0, 0)))
    for i in range(7):                                                          # top bars
        x = -W / 2 + 0.015 + i * (W - 0.03) / 6
        m.cyl(0.004, L, (x, 0, H - L / 2), k, seg=6, rot=Matrix.Rotation(math.pi / 2, 4, "X"))
    cols.append(col_box("cage_top_bamboo", (W, L, 0.01), (0, 0, H)))
    # back wall (+Y) with a window 0.12-0.19 m up, 0.1 wide
    for x in [-W / 2 + 0.015 + i * (W - 0.03) / 7 for i in range(8)]:
        if abs(x) < 0.05:
            m.cyl(0.004, 0.12, (x, L / 2, 0), k, seg=6)
            m.cyl(0.004, H - 0.19, (x, L / 2, 0.19), k, seg=6)
        else:
            m.cyl(0.004, H, (x, L / 2, 0), k, seg=6)
    cols += [col_box("cage_back_low_bamboo", (W, 0.012, 0.12), (0, L / 2, 0)),
             col_box("cage_back_high_bamboo", (W, 0.012, H - 0.19), (0, L / 2, 0.19)),
             col_box("cage_back_l_bamboo", ((W - 0.1) / 2, 0.012, 0.07), (-(W + 0.1) / 4, L / 2, 0.12)),
             col_box("cage_back_r_bamboo", ((W - 0.1) / 2, 0.012, 0.07), ((W + 0.1) / 4, L / 2, 0.12))]
    m.box((W + 0.01, 0.012, 0.01), (0, -L / 2, H - 0.01), k, 0.001)              # lintel over the door
    return m.build(), cols


def build_cage_door():
    """The cage door: bars in a frame, 0.2 x 0.22. Origin at the top (it slides down)."""
    k = mat("cage_bamboo", (0.45, 0.36, 0.16), rough=0.6)
    m = Model("cage_door")
    for i in range(8):
        x = -0.09 + i * 0.18 / 7
        m.cyl(0.004, 0.21, (x, 0, -0.21), k, seg=6)
    m.box((0.2, 0.01, 0.01), (0, 0, -0.215), k, 0.001)
    m.box((0.2, 0.01, 0.01), (0, 0, -0.01), k, 0.001)
    return m.build(), [col_box("cage_door_bamboo", (0.2, 0.012, 0.21), (0, 0, -0.21))]


HAZARDS = {"ghost": build_ghost, "trap_base": build_trap_base, "trap_bar": build_trap_bar, "cage_trap": build_cage,
           "cage_door": build_cage_door}
