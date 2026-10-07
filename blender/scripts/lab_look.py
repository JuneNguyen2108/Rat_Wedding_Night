# M1 look test: a corner of a Vietnamese house yard built with the CC0 PBR materials (cc0_mat), real scale.
# Blender frame: x across, y = into the house (house at +y, yard at -y), z up. Godot: (x, z, -y).
import sys, importlib, math
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *

FLOOR = 0.25          # veranda floor height
EDGE = 2.4            # y of the veranda's front edge
WALL = 4.6            # y of the house front wall


def build_yard_corner():
    mud, paving = cc0_mat("red_dirt_mud_01"), cc0_mat("brick_floor_003")
    tiles, brick = cc0_mat("terracotta_floor_tiles"), cc0_mat("mossy_brick")
    plaster, planks = cc0_mat("worn_mossy_plasterwall"), cc0_mat("weathered_planks")
    lime = cc0_mat("yellow_plaster_02")
    dark, roof, rock = cc0_mat("dark_wooden_planks"), cc0_mat("clay_roof_tiles_02"), cc0_mat("mossy_rock")
    m = Model("lab_yard_corner")
    cols = []
    # ground: mud everywhere, brick paving in front of the veranda
    m.box((9.0, 9.0, 0.2), (0.5, 0.2, -0.2), mud, 0.0)
    cols.append(col_box("ground", (9.0, 9.0, 0.2), (0.5, 0.2, -0.2)))
    m.box((4.6, 2.8, 0.03), (0.3, 0.9, 0.0), paving, 0.004)
    cols.append(col_box("paving", (4.6, 2.8, 0.03), (0.3, 0.9, 0.0)))
    # raised veranda + house floor: brick plinth, terracotta top
    m.box((6.6, WALL - EDGE + 0.3, FLOOR - 0.03), (0.0, (EDGE + WALL + 0.3) / 2, 0.0), brick, 0.006)
    m.box((6.6, WALL - EDGE + 0.3, 0.03), (0.0, (EDGE + WALL + 0.3) / 2, FLOOR - 0.03), tiles, 0.002)
    cols.append(col_box("veranda", (6.6, WALL - EDGE + 0.3, FLOOR), (0.0, (EDGE + WALL + 0.3) / 2, 0.0)))
    # stone step in front of the door
    m.box((0.9, 0.35, 0.12), (0.0, EDGE - 0.17, 0.0), rock, 0.02)
    cols.append(col_box("step", (0.9, 0.35, 0.12), (0.0, EDGE - 0.17, 0.0)))
    # house front wall (plaster on a brick skirting) with a door opening 1.2 x 2.0
    for x0, x1 in ((-3.3, -0.6), (0.6, 3.3)):
        m.box((x1 - x0, 0.2, 0.35), ((x0 + x1) / 2, WALL, FLOOR), brick, 0.004)
        m.box((x1 - x0, 0.2, 2.25), ((x0 + x1) / 2, WALL, FLOOR + 0.35), lime, 0.004)
        cols.append(col_box(f"wall_{x0}", (x1 - x0, 0.2, 2.6), ((x0 + x1) / 2, WALL, FLOOR)))
    m.box((1.2, 0.2, 0.6), (0.0, WALL, FLOOR + 2.0), lime, 0.004)
    m.box((1.34, 0.24, 0.12), (0.0, WALL - 0.02, FLOOR + 2.0), dark, 0.006)                 # lintel
    for x in (-0.64, 0.64):
        m.box((0.08, 0.24, 2.0), (x, WALL - 0.02, FLOOR), dark, 0.004)                      # jambs
    cols.append(col_box("lintel", (1.2, 0.2, 0.6), (0.0, WALL, FLOOR + 2.0)))
    # door leaves: left shut, right ajar (45 deg) with a 4 cm mouse gap under them
    m.box((0.6, 0.05, 1.96), (-0.3, WALL + 0.06, FLOOR + 0.04), planks, 0.003)
    cols.append(col_box("door_l", (0.6, 0.05, 1.96), (-0.3, WALL + 0.06, FLOOR + 0.04)))
    a = math.radians(50)                                   # hinge at x = 0.6, leaf swung inwards
    cx, cy = 0.6 - math.cos(a) * 0.3, WALL + 0.06 + math.sin(a) * 0.3
    m.box((0.6, 0.05, 1.96), (cx, cy, FLOOR + 0.04), planks, 0.003, rot_z=-a)
    cols.append(col_box("door_r", (0.6, 0.05, 1.96), (cx, cy, FLOOR + 0.04), rot_z=-a))
    # side wall on the left
    m.box((0.2, WALL - EDGE + 0.5, 2.6), (-3.3, (EDGE + WALL) / 2 + 0.15, FLOOR), plaster, 0.004)
    cols.append(col_box("side_wall", (0.2, WALL - EDGE + 0.5, 2.6), (-3.3, (EDGE + WALL) / 2 + 0.15, FLOOR)))
    # pillars on stone plinths
    for x in (-2.0, 2.0):
        m.cyl(0.13, 0.08, (x, EDGE + 0.2, FLOOR), rock, seg=16, bevel=0.004)
        m.cyl(0.085, 2.35, (x, EDGE + 0.2, FLOOR + 0.08), dark, r_top=0.078, seg=16)
        cols.append(col_box(f"pillar_{x}", (0.17, 0.17, 2.45), (x, EDGE + 0.2, FLOOR)))
    m.box((6.8, 0.16, 0.16), (0.0, EDGE + 0.2, FLOOR + 2.4), dark, 0.006)                  # tie beam
    # eave: rafters + clay tiles sloping down towards the yard, with an overhang
    y_hi, z_hi, y_lo, z_lo = WALL + 0.3, FLOOR + 3.05, EDGE - 0.75, FLOOR + 2.45
    for x in [-3.2 + i * 0.5 for i in range(14)]:
        m.beam((x, y_hi, z_hi - 0.08), (x, y_lo, z_lo - 0.08), 0.06, 0.08, dark, 0.003)
    m.beam((0.0, y_hi, z_hi), (0.0, y_lo, z_lo), 7.0, 0.05, roof, 0.0)
    m.beam((0.0, y_lo - 0.01, z_lo - 0.04), (0.0, y_lo - 0.01, z_lo + 0.08), 7.0, 0.04, dark, 0.002)   # fascia
    # mossy brick fence on the right side of the yard, with a drain gap at the bottom
    for y0, y1 in ((-3.8, -1.3), (-1.1, 2.2)):
        m.box((0.3, y1 - y0, 1.45), (3.9, (y0 + y1) / 2, 0.0), brick, 0.004)
        m.box((0.42, y1 - y0, 0.08), (3.9, (y0 + y1) / 2, 1.45), roof, 0.004)
        cols.append(col_box(f"fence_{y0}", (0.3, y1 - y0, 1.45), (3.9, (y0 + y1) / 2, 0.0)))
    m.box((0.3, 0.2, 1.37), (3.9, -1.2, 0.08), brick, 0.004)                                 # over the 8 cm drain gap
    cols.append(col_box("fence_gap_top", (0.3, 0.2, 1.37), (3.9, -1.2, 0.08)))
    return m.build(), cols


LAB = {"lab_yard_corner": build_yard_corner}
