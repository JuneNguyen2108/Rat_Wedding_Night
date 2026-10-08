# M3 hazards (requirements ENM-4, OBS-1, OBS-2): village ghost, spring mousetrap (separate snap bar), bamboo cage trap.
# Front = -Y, origin = centre of the base, metres. Exported pieces are assembled and animated in Godot.
import sys, importlib, math
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *


def build_ghost():
    """Hồn làng: a villager in a long áo, arms hanging, head bowed. 1.6 m tall. The look (pale, see-through,
    glowing edges) comes from the Godot shader; the material here is only a placeholder."""
    m = Model("ghost")
    pale = mat("ghost_pale", (0.7, 0.75, 0.8), rough=1.0)
    robe = [(0.02, 0.0), (0.27, 0.02), (0.24, 0.35), (0.2, 0.7), (0.17, 1.05), (0.19, 1.28), (0.16, 1.36), (0.07, 1.42)]
    m.lathe(robe, (0, 0, 0), pale, seg=20)
    m.sphere(0.1, (0, -0.03, 1.5), pale, scale=(0.9, 0.95, 1.1), seg=16, rings=10)               # head, bowed forward
    m.lathe([(0.0, 1.4), (0.18, 1.5), (0.2, 1.56), (0.16, 1.66), (0.0, 1.7)], (0, -0.02, 0), pale, seg=16)  # hair / khăn
    for sx in (-1, 1):
        m.beam((sx * 0.19, 0.0, 1.32), (sx * 0.24, -0.04, 0.88), 0.09, 0.09, pale, 0.02)       # arms hanging
        m.sphere(0.045, (sx * 0.245, -0.05, 0.85), pale, seg=8, rings=6)
    return m.build(), []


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
