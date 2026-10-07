# M2 test course: one lane of stations that exercise every player move. Blender frame: the lane runs along +Y
# (Godot -Z, the player's forward). Collider names carry their surface word (Surfaces.gd): wood, brick, tile, mat, glazed...
import sys, importlib
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *

POOL = (-0.6, 0.6, 7.0, 8.4)      # x0, x1, y0, y1 of the pool hole
POOL_DEPTH = 0.15


def build_course():
    mud, paving = cc0_mat("red_dirt_mud_01"), cc0_mat("brick_floor_003")
    tiles, brick = cc0_mat("terracotta_floor_tiles"), cc0_mat("mossy_brick")
    wood, planks, rock = cc0_mat("dark_wooden_planks"), cc0_mat("weathered_planks"), cc0_mat("mossy_rock")
    straw = cc0_mat("bamboo_wall")
    glaze = mat("glaze_dark", (0.03, 0.02, 0.012), rough=0.12)
    m = Model("lab_course")
    cols = []

    def solid(name, size, loc, material, bevel=0.003):
        m.box(size, loc, material, bevel)
        cols.append(col_box(name, size, loc))

    # ground in four pieces around the pool hole, 0.2 thick, top at z = 0
    x0, x1, y0, y1 = POOL
    solid("ground_mud_a", (3.0, y0 + 1.0, 0.2), (0, (y0 - 1.0) / 2, -0.2), mud, 0)
    solid("ground_mud_b", (3.0, 16.0 - y1, 0.2), (0, (y1 + 15.0) / 2 + 0.5, -0.2), mud, 0)
    solid("ground_mud_c", (1.5 + x0, y1 - y0, 0.2), ((-1.5 + x0) / 2, (y0 + y1) / 2, -0.2), mud, 0)
    solid("ground_mud_d", (1.5 - x1, y1 - y0, 0.2), ((1.5 + x1) / 2, (y0 + y1) / 2, -0.2), mud, 0)
    # pool: brick basin
    solid("pool_floor_brick", (x1 - x0, y1 - y0, 0.05), ((x0 + x1) / 2, (y0 + y1) / 2, -POOL_DEPTH - 0.05), brick, 0)
    for nm, size, loc in (("pool_wall_brick_a", (x1 - x0, 0.03, POOL_DEPTH), ((x0 + x1) / 2, y0 + 0.015, -POOL_DEPTH)),
                          ("pool_wall_brick_b", (x1 - x0, 0.03, POOL_DEPTH), ((x0 + x1) / 2, y1 - 0.015, -POOL_DEPTH)),
                          ("pool_wall_brick_c", (0.03, y1 - y0, POOL_DEPTH), (x0 + 0.015, (y0 + y1) / 2, -POOL_DEPTH)),
                          ("pool_wall_brick_d", (0.03, y1 - y0, POOL_DEPTH), (x1 - 0.015, (y0 + y1) / 2, -POOL_DEPTH))):
        solid(nm, size, loc, brick, 0.002)
    # 1. strips of different floors (footstep noise): paving, tiles, mat
    solid("strip_paving", (0.6, 1.0, 0.01), (-0.7, 0.5, 0), paving, 0.002)
    solid("strip_tile", (0.6, 1.0, 0.01), (0.0, 0.5, 0), tiles, 0.002)
    solid("strip_mat", (0.6, 1.0, 0.01), (0.7, 0.5, 0), straw, 0.002)
    # 2. curb to hop over (8 cm)
    solid("step_stone", (3.0, 0.15, 0.08), (0, 1.6, 0), rock, 0.01)
    # 3. crouch gap: a plank on two blocks, 4.5 cm underneath
    solid("gap_block_wood_l", (0.08, 0.3, 0.045), (-0.36, 2.6, 0), wood)
    solid("gap_block_wood_r", (0.08, 0.3, 0.045), (0.36, 2.6, 0), wood)
    solid("gap_plank_wood", (0.8, 0.3, 0.3), (0, 2.6, 0.045), planks)
    for side in (-1, 1):                                       # side walls so you have to go under
        solid(f"gap_wall_brick_{side}", (1.1, 0.3, 0.6), (side * 0.95, 2.6, 0), brick)
    # 4. wooden wall to climb (0.5 m) onto a platform, then a 0.5 m drop (safe)
    solid("climb_wall_wood", (1.0, 0.05, 0.5), (0, 3.6, 0), wood)
    solid("climb_platform_wood", (1.0, 0.6, 0.5), (0, 3.925, 0), planks)
    for side in (-1, 1):
        solid(f"climb_side_brick_{side}", (1.0, 0.65, 0.6), (side * 1.0, 3.9, 0), brick)
    # 5. glazed block: too slippery to climb (to the left of the lane)
    solid("glazed_block", (0.4, 0.4, 0.4), (-1.15, 5.2, 0), glaze, 0.03)
    # 6. tower (1.5 m, rough wood: climbable) for the fall-damage test, to the right
    solid("tower_wood", (0.3, 0.3, 1.5), (1.1, 5.2, 0), wood)
    # 8. tiled and matted floors for dragging (8.8 .. 10.2)
    solid("drag_tile", (0.8, 1.4, 0.01), (-0.5, 9.5, 0), tiles, 0.002)
    solid("drag_mat", (0.8, 1.4, 0.01), (0.5, 9.5, 0), straw, 0.002)
    # lane borders (low brick kerbs)
    for side in (-1, 1):
        solid(f"kerb_brick_{side}", (0.1, 16.0, 0.12), (side * 1.55, 7.5, 0), brick, 0.005)
    return m.build(), cols


LAB = {"lab_course": build_course}
