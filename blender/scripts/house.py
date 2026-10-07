# Chapter 2: the Lý house shell (nhà ba gian). Origin = centre of the FRONT edge of the raised floor, on the ground.
# x = across (±5.1), y = depth (0 front .. 7.1 back), z = up. Floor top at z = 0.25.
# Door openings in the front wall (y = 0.8): left x -3.0..-1.8, centre -0.7..0.7, right 1.8..3.0.
import sys, importlib
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *

FLOOR = 0.25
FW_Y = 0.8                     # front wall plane
FY0, FZ0 = -0.4, 2.6           # front eave (y, z)
RY, RZ = 3.55, 3.9             # ridge
BY, BZ = 7.5, 2.75             # back eave


def roof_under(y):
    """Height of the roof underside (just below the tiles) at depth y."""
    if y <= RY:
        return FZ0 + (y - FY0) * (RZ - FZ0) / (RY - FY0) - 0.06
    return BZ + (BY - y) * (RZ - BZ) / (BY - RY) - 0.06


def build_house():
    plaster = tex_mat("plaster_t", "plaster.png", (1.5, 1.5), rough=0.95)
    tile = tex_mat("floor_tile_t", "floor_tile.png", (0.6, 0.6), rough=0.55)
    roof = tex_mat("roof_tile_t", "roof_tile.png", (0.8, 0.8), rough=0.8)
    brick = tex_mat("brick_t", "brick.png", (1.2, 1.2), rough=0.9)
    wd = tex_mat("wood_dark_t", "wood_dark.png", (1.0, 1.0), rough=0.7)
    wl = tex_mat("wood_t", "wood_planks.png", (1.0, 1.0), rough=0.65)
    stone = mat("stone", (0.22, 0.2, 0.18), rough=0.95)
    ridge_m = mat("ridge_clay", (0.2, 0.07, 0.045), rough=0.85)

    m = Model("house_ch2")
    cols = []

    # ---- foundation + tiled floor
    m.box((10.4, 7.3, 0.22), (0, 3.55, 0), brick, 0.005)
    m.box((10.2, 7.1, 0.03), (0, 3.55, 0.22), tile, 0.0)
    # ---- back wall
    m.box((10.4, 0.2, 2.6), (0, 7.15, FLOOR), plaster, 0.004)
    m.box((10.4, 0.06, 0.12), (0, 7.05, FLOOR), wd, 0.003)                          # skirting board
    # ---- gable side walls
    pts = [(0.0, FLOOR), (7.1, FLOOR), (7.1, roof_under(7.1)), (RY, roof_under(RY)), (0.0, roof_under(0.0))]
    for sx in (-1, 1):
        x0, x1 = (sx * 5.0, sx * 5.2)
        m.prism_yz(pts, min(x0, x1), max(x0, x1), plaster)
    # ---- front wall with three door openings
    top = 2.4
    for x0, x1 in ((-5.0, -3.0), (-1.8, -0.7), (0.7, 1.8), (3.0, 5.0)):
        m.box((x1 - x0, 0.15, top), ((x0 + x1) / 2, FW_Y, FLOOR), plaster, 0.004)
        cols.append(col_box(f"fw_{x0}", (x1 - x0, 0.15, top), ((x0 + x1) / 2, FW_Y, FLOOR)))
    for x0, x1 in ((-3.0, -1.8), (-0.7, 0.7), (1.8, 3.0)):
        m.box((x1 - x0 + 0.1, 0.17, 0.35), ((x0 + x1) / 2, FW_Y, FLOOR + 2.05), wd, 0.006)       # lintel beam
        cols.append(col_box(f"lintel_{x0}", (x1 - x0, 0.15, 0.35), ((x0 + x1) / 2, FW_Y, FLOOR + 2.05)))
        for x in (x0 - 0.04, x1 + 0.04):                                                   # door jambs
            m.box((0.08, 0.17, 2.05), (x, FW_Y, FLOOR), wd, 0.004)
    m.box((10.2, 0.15, 0.32), (0, FW_Y, FLOOR + top), plaster, 0.0)                          # wall band under the roof
    cols.append(col_box("fw_band", (10.2, 0.15, 0.32), (0, FW_Y, FLOOR + top)))
    # ---- interior partitions between the rooms
    for sx in (-1, 1):
        m.box((0.08, 3.5, 2.2), (sx * 1.85, 2.6, FLOOR), wl, 0.004)
        m.box((0.1, 3.5, 0.1), (sx * 1.85, 2.6, FLOOR), wd, 0.003)
        m.box((0.1, 3.5, 0.1), (sx * 1.85, 2.6, FLOOR + 2.1), wd, 0.003)
        cols.append(col_box(f"partition_{sx}", (0.08, 3.5, 2.2), (sx * 1.85, 2.6, FLOOR)))
    # ---- veranda pillars with stone plinths and capitals
    for x in (-3.4, -1.2, 1.2, 3.4):
        m.cyl(0.125, 0.07, (x, 0.25, FLOOR), stone, seg=16, bevel=0.003)
        m.cyl(0.085, 2.3, (x, 0.25, FLOOR + 0.07), wd, r_top=0.075, seg=16)
        m.box((0.22, 0.22, 0.06), (x, 0.25, FLOOR + 2.37), wd, 0.004)
        cols.append(col_box(f"pillar_{x}", (0.17, 0.17, 2.4), (x, 0.25, FLOOR)))
    m.box((10.4, 0.16, 0.14), (0, 0.25, FLOOR + 2.43), wd, 0.005)                        # front tie beam
    # ---- roof frame (visible from inside): tie beams, rafters, ridge and eave plates
    for x in (-4.8, -3.6, -2.4, -1.2, 0.0, 1.2, 2.4, 3.6, 4.8):
        m.beam((x, -0.1, 2.72), (x, 7.2, 2.72), 0.09, 0.11, wd, 0.004)
    nF = Vector((0, -(RZ - FZ0), RY - FY0)).normalized()          # up-slope normals (front, back)
    nB = Vector((0, (RZ - BZ), BY - RY)).normalized()
    for x in [-5.3 + i * 0.6 for i in range(19)]:
        a = Vector((x, FY0, FZ0)) - nF * 0.085
        b = Vector((x, RY, RZ)) - nF * 0.085
        m.beam(a, b, 0.07, 0.085, wd, 0.003)
        a = Vector((x, BY, BZ)) - nB * 0.085
        b = Vector((x, RY, RZ)) - nB * 0.085
        m.beam(a, b, 0.07, 0.085, wd, 0.003)
    wl2 = tex_mat("wood_t", "wood_planks.png", (1.0, 1.0), rough=0.65)
    for n_, (y0, z0, y1, z1) in ((nF, (FY0, FZ0, RY, RZ)), (nB, (BY, BZ, RY, RZ))):         # ceiling boards between rafters
        a = Vector((0, y0, z0)) - n_ * 0.07
        b = Vector((0, y1, z1)) - n_ * 0.07
        m.beam(a, b, 10.7, 0.02, wl2, 0.0)
    m.beam((-5.4, RY, RZ - 0.18), (5.4, RY, RZ - 0.18), 0.12, 0.14, wd, 0.004)          # ridge beam
    for y in (1.2, 2.3, 4.8, 5.9):                                                          # purlins
        z = (FZ0 + (y - FY0) * (RZ - FZ0) / (RY - FY0) - 0.17) if y < RY else (BZ + (BY - y) * (RZ - BZ) / (BY - RY) - 0.17)
        m.beam((-5.4, y, z), (5.4, y, z), 0.07, 0.07, wd, 0.003)
    # ---- tiled roof (two slopes), eave fascia and ridge cap
    m.beam((0, FY0, FZ0), (0, RY, RZ), 10.8, 0.07, roof, 0.0)
    m.beam((0, BY, BZ), (0, RY, RZ), 10.8, 0.07, roof, 0.0)
    m.beam((0, FY0 - 0.01, FZ0 - 0.03), (0, FY0 - 0.01, FZ0 + 0.1), 10.8, 0.035, wd, 0.002)
    m.beam((0, BY + 0.01, BZ - 0.03), (0, BY + 0.01, BZ + 0.1), 10.8, 0.035, wd, 0.002)
    m.beam((-5.45, RY, RZ + 0.05), (5.45, RY, RZ + 0.05), 0.3, 0.16, ridge_m, 0.01)       # ridge cap
    for sx in (-1, 1):                                                                       # ridge end ornaments
        m.box((0.3, 0.3, 0.3), (sx * 5.45, RY, RZ - 0.0), ridge_m, 0.02)

    ob = m.build()
    # ---- collision (static): floor, back wall, side walls, plus the pieces collected above
    cols += [col_box("foundation", (10.4, 7.3, 0.22), (0, 3.55, 0)),
             col_box("floor_tiles", (10.2, 7.1, 0.03), (0, 3.55, 0.22)),
             col_box("back_wall", (10.4, 0.2, 2.6), (0, 7.15, FLOOR)),
             col_box("side_wall_l", (0.2, 7.1, 2.7), (-5.1, 3.55, FLOOR)),
             col_box("side_wall_r", (0.2, 7.1, 2.7), (5.1, 3.55, FLOOR))]
    return ob, cols


def build_and_export():
    clear_all()
    ob, cols = build_house()
    ob.name = "house_ch2"
    print(stats(ob), "|", len(cols), "colliders")
    path = export_glb([ob] + cols, "house_ch2")
    return ob, cols, path
