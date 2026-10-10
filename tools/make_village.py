"""Writes the village (Chapter 1 world): scenes/world/village.tscn and one scene per area in scenes/world/areas/.
Everything is in VILLAGE coordinates (Godot: x east, y up, z south; metres). Areas are tables of pieces:

    ("box", name, size, centre, material)            static box with a collider; the name carries its surface word
    ("glb", model_path, position, yaw_deg, scale)    a model (its *-colonly colliders come along)
    ("hide" | "water" | "checkpoint" | "food" | "exit", name, centre, size, extra props)   gameplay zones
    ("lock", name, size, centre, material, chapter)  a PathLock (solid until that chapter)
    ("cat", name, start, fur, position, yaw, min_level, [patrol points])
    ("prop", name, glb, position, yaw, props)        loose PropBody
    ("light", name, position, colour, energy, range)
    ("safe", name, position, radius)                 incense (SafeZone)
    ("note", id, position, yaw)

    python tools/make_village.py
"""
import math
import os
import random

from make_scenes import Scene, fmt

MAT = "assets/cc0/materials/{0}.tres"
GRASS = ["assets/models/grass_tuft_a.glb", "assets/models/grass_tuft_b.glb", "assets/models/grass_tuft_c.glb"]

GINGER, BLACK, GREY = (1.0, 0.55, 0.22), (0.16, 0.15, 0.17), (0.45, 0.47, 0.52)


def wall(name, x0, z0, x1, z1, h, mat, t=0.3, y=0.0):
    """A straight wall from (x0, z0) to (x1, z1) as a box piece. Walls standing on the ground go 10 cm into it, so
    the terrain's small bumps never leave a gap underneath (tools/wall_probe.gd)."""
    cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
    if y == 0.0:
        y, h = -0.1, h + 0.1
    if abs(x1 - x0) >= abs(z1 - z0):
        return ("box", name, (abs(x1 - x0), h, t), (cx, y + h / 2, cz), mat)
    return ("box", name, (t, h, abs(z1 - z0)), (cx, y + h / 2, cz), mat)


def ground(name, x0, z0, x1, z1, mat):
    return ("box", name, (x1 - x0, 0.4, z1 - z0), ((x0 + x1) / 2, -0.2, (z0 + z1) / 2), mat)


# ====================================================================== areas
def hedge(name, x0, z0, x1, z1, h=3.0, seed=0):
    """A bamboo hedge: an invisible solid wall with bamboo clumps planted along it every ~1.7 m."""
    rnd = random.Random(hash(name) & 0xffff)
    pieces = [wall(name, x0, z0, x1, z1, h, "bamboo_wall", 0.6) + (True,)]       # True = invisible collider
    length = math.hypot(x1 - x0, z1 - z0)
    n = max(1, int(length / 1.7))
    for i in range(n):
        t = (i + 0.5) / n
        x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
        pieces.append(("glb", f"assets/models/bamboo_clump_{1 + (i + seed) % 3}.glb",
                       (x + rnd.uniform(-0.2, 0.2), 0.0, z + rnd.uniform(-0.2, 0.2)), rnd.uniform(0, 360), rnd.uniform(0.75, 1.0), True))
    return pieces


def ruins(side, z_list, widths):
    """Ruined house fronts along the west (x=-11.5, facing east) or east (x=11.5, facing west) side of the square."""
    out = []
    for z, w in zip(z_list, widths):
        out.append(("glb", f"assets/models/house_ruin_{1 if w < 7 else 2}.glb", (side * 11.4, 0.0, z), -90 * side, 1.0))
    return out


RAT_HOMES = [   # model, x, z, yaw (door = model front, +z at yaw 0)
    ("rat_home_elder", -1.6, 7.6, 180), ("rat_home_pot", -3.7, 5.2, 131), ("rat_home_tin", 2.6, 4.4, -133),
    ("rat_home_gourd", -3.4, 0.9, 72), ("rat_home_tin", 3.9, -0.6, -56), ("rat_home_pot", 1.9, -1.8, -27),
    ("rat_home_gourd", -2.4, -1.6, 34)]
HAMLET = [
    # the banyan (village_art.py): trunk, buttress roots and aerial roots are climbable bark; rat houses between roots
    ("glb", "assets/models/banyan.glb", (0.0, 0.0, 2.0), 0, 1.0),
    # junk-built homes (blender/scripts/rat_homes.py, playtest 2026-10-09), doors facing the banyan, clear of the
    # start, the route round the roots and the NPCs
    *[("glb", f"assets/models/{m}.glb", (x, 0.0, z), yaw, 1.25, True) for m, x, z, yaw in RAT_HOMES],
    # a small warm light at each door (no shadow: cheap) so the homes read at night
    *[("light", f"door_light_{i}", (x + 0.32 * math.sin(math.radians(yaw)), 0.22, z + 0.32 * math.cos(math.radians(yaw))),
       (1.0, 0.55, 0.25), 0.35, 1.1, False) for i, (m, x, z, yaw) in enumerate(RAT_HOMES)],
    ("glb", "assets/models/lantern_string.glb", (-2.3, 0.62, 4.7), -20, 1.0),
    ("glb", "assets/models/lantern_string.glb", (2.5, 0.6, 4.1), 130, 1.0),
    ("glb", "assets/models/lantern_string.glb", (-3.0, 0.7, 0.9), 95, 1.0),
    ("glb", "assets/models/root_bridge.glb", (2.6, 0.3, 0.3), 90, 1.0),
    # hamlet edge: bamboo on three sides, the old village wall to the north with a root tunnel under it
    *hedge("hedge_bamboo_w", -12, -5.5, -12, 12, seed=0),
    *hedge("hedge_bamboo_e", 12, -5.5, 12, 12, seed=1),
    *hedge("hedge_bamboo_s", -12, 12, 12, 12, seed=2),
    wall("wall_brick_n_a", -12, -6, -0.06, -6, 1.6, "mossy_brick", 0.4),
    wall("wall_brick_n_b", 0.06, -6, 12, -6, 1.6, "mossy_brick", 0.4),
    ("box", "tunnel_roof_bark", (0.12, 1.5, 0.4), (0.0, 0.85, -6.0), "bark_willow"),     # 10 cm high root tunnel
    ("checkpoint", "cp_hamlet", (0.6, 0.1, 6.0), (1.2, 0.2, 1.2), {"id": '"hamlet_start"', "kind": '"chapter_start"'}),
    ("light", "lantern_hamlet_a", (-2.2, 0.5, 4.7), (1.0, 0.4, 0.15), 1.2, 2.5),
    ("light", "lantern_hamlet_b", (2.5, 0.5, 4.0), (1.0, 0.4, 0.15), 1.2, 2.5),
    ("light", "lantern_hamlet_c", (-3.0, 0.55, 0.9), (1.0, 0.4, 0.15), 1.0, 2.2),
    ("light", "window_glow_a", (1.9, 0.18, -1.2), (1.0, 0.6, 0.3), 0.6, 1.2),
    ("food", "crumbs_hamlet", (-3.0, 0.02, 4.0), (0.06, 0.04, 0.06), {"id": '"hamlet_1"'}),
    ("npc", "Elder", "elder", (-1.0, 0.0, 5.3), 60, ["SAY_ELDER_1", "SAY_ELDER_2", "SAY_ELDER_3"], 1.25),
    ("npc", "Ut", "ut", (2.6, 0.31, 0.25), -90, ["SAY_UT_1", "SAY_UT_2"], 0.95),
    ("npc", "WorkerA", "worker", (-2.8, 0.0, 4.0), 20, ["SAY_WORKER_1", "SAY_WORKER_2", "SAY_WORKER_3"], 1.0),
    ("npc", "WorkerB", "worker", (2.0, 0.0, 3.5), -60, ["SAY_WORKER_4", "SAY_WORKER_5"], 0.9),
    ("hint", "HINT_MOVE", (0.6, 0.06, 6.4), (1.0, 0.2, 1.0)),
    ("hint", "HINT_TALK", (-0.5, 0.06, 5.3), (1.0, 0.2, 1.0)),
    ("hint", "HINT_CLIMB", (1.5, 0.06, 0.0), (2.0, 0.2, 2.0)),
    ("hint", "HINT_TUNNEL", (0.0, 0.06, -4.8), (2.0, 0.2, 1.2)),
    ("thread", "ch1_hamlet", (-3.4, 0.01, -2.2)),
]

WELL_SQUARE = [
    ("glb", "assets/models/well.glb", (2.0, 0.0, -12.5), 0, 1.0),
    ("glb", "assets/models/ox_cart.glb", (-4.0, 0.0, -9.5), 20, 1.0),
    *ruins(-1, [-10.4, -19.3], [7.5, 6.0]),
    *ruins(1, [-10.0, -18.6], [7.5, 6.0]),
    # a fallen door resting on two bricks: 4.5 cm gap to crawl under (teaches crouch)
    ("box", "fallen_door_block_brick_a", (0.1, 0.045, 0.3), (-1.55, 0.0225, -16.5), "mossy_brick"),
    ("box", "fallen_door_block_brick_b", (0.1, 0.045, 0.3), (1.55, 0.0225, -16.5), "mossy_brick"),
    ("box", "fallen_door_wood", (3.2, 0.06, 1.0), (0.0, 0.075, -16.5), "weathered_planks"),
    ("box", "rubble_brick_l", (8.0, 0.8, 0.6), (-6.0, 0.4, -16.5), "mossy_brick"),
    ("box", "rubble_brick_r", (8.0, 0.8, 0.6), (6.0, 0.4, -16.5), "mossy_brick"),
    ("prop", "cup", "tea_cup", (0.6, 0.0, -13.5), 0, {"prop_mass": 0.08, "kind": '"clack"'}),
    ("prop", "pebble_square", "pebble_b", (-0.5, 0.0, -11.5), 0, {"prop_mass": 0.04, "carryable": "true"}),
    # west: the wired-shut gate to the Lý alley (chapter 2), between the two ruins
    ("lock", "gate_ly_wood", (0.3, 2.0, 1.2), (-12.0, 1.0, -14.9), "weathered_planks", 2),
    # north: the village gate (cổng làng) to the bamboo lane, 5 cm gap under its doors
    wall("gate_wall_brick_w", -12, -24, -1.4, -24, 2.6, "mossy_brick", 0.5),
    wall("gate_wall_brick_e", 3.4, -24, 12, -24, 2.6, "mossy_brick", 0.5),
    ("glb", "assets/models/village_gate.glb", (1.0, 0.0, -24.0), 0, 1.0),
    ("checkpoint", "cp_gate", (1.0, 0.1, -22.8), (3.0, 0.2, 0.4), {"id": '"village_gate"', "kind": '"area"'}),
    ("light", "lamp_square", (2.0, 0.9, -12.5), (1.0, 0.6, 0.25), 0.8, 2.5),
    ("note", "square", (3.2, 0.001, -13.1), 0.5),
    ("hint", "HINT_SPRINT", (0.0, 0.06, -7.5), (6.0, 0.2, 1.5)),
    ("hint", "HINT_CROUCH", (0.0, 0.06, -15.5), (4.0, 0.2, 1.2)),
    ("hint", "HINT_NOISE", (0.6, 0.06, -13.1), (1.5, 0.2, 1.5)),
    ("ghost", "SquareGhost", (-9.0, 0.0, -8.5), [(-9.0, 0.0, -8.5), (8.0, 0.0, -9.0), (8.0, 0.0, -21.0), (-9.0, 0.0, -21.0)]),
    ("thread", "ch1_square", (-10.6, 0.01, -22.5)),
    # chalk arrows the elder's rats drew (playtest 2026-10-10): chapter 1 to the village gate, chapter 2 to the Lý gate
    ("arrow", (-0.4, 0.004, -8.6), 180, 1, 1), ("arrow", (0.0, 0.004, -13.8), 180, 1, 1),
    ("arrow", (0.7, 0.004, -20.2), 177, 1, 1), ("arrow", (1.0, 0.004, -22.0), 180, 1, 1),
    ("arrow", (-7.8, 0.004, -14.9), -90, 2, 2), ("arrow", (-10.4, 0.004, -14.9), -90, 2, 2),
    ("arrow", (-4.0, 0.004, -10.0), -125, 2, 2),
]

# Playtest 2026-10-09: a patrol and a watcher (+1 on Hard); something to hide in or behind every 2 m, both sides.
LANE_COVER = [   # (model, x, z, yaw, scale, hide zone size or None)
    ("straw_pile", 0.7, -27.8, 30, 0.8, (0.9, 0.7)),
    ("basket_upturned", 2.0, -29.8, 0, 1.0, (0.4, 0.4)),
    ("jar_large", 0.45, -31.6, 0, 0.8, None),
    ("crate", 2.1, -33.0, 15, 0.9, None),
    ("sack_pile", 0.6, -34.6, 70, 0.8, (0.6, 0.5)),
    ("hand_cart", 1.4, -36.8, 90, 0.75, (0.6, 1.0)),
    ("basket_upturned", 0.5, -39.6, 0, 1.0, (0.4, 0.4)),
    ("jar_medium", 2.2, -40.4, 0, 1.0, None),
    ("straw_pile", 2.0, -42.4, 200, 0.7, (0.8, 0.6)),
    ("crate", 0.5, -44.0, -10, 0.8, None),
]
BAMBOO_LANE = [
    *hedge("hedge_bamboo_lane_w", -0.2, -46, -0.2, -24.6, seed=0),
    *hedge("hedge_bamboo_lane_e", 2.6, -46, 2.6, -24.6, seed=2),
    *[("glb", f"assets/models/{m}.glb", (x, 0.0, z), yaw, sc, True) for m, x, z, yaw, sc, _ in LANE_COVER],
    *[("hide", f"hide_lane_{i}", (x, 0.06, z), (hz[0], 0.12, hz[1]), {"needs_crouch": "false"})
      for i, (m, x, z, yaw, sc, hz) in enumerate(LANE_COVER) if hz],
    ("hide", "hide_grass_lane_a", (1.8, 0.06, -26.0), (0.6, 0.12, 1.2), {}),
    ("hide", "hide_grass_lane_b", (1.9, 0.06, -38.4), (0.5, 0.12, 1.0), {}),
    ("hide", "hide_grass_lane_c", (0.5, 0.06, -42.0), (0.5, 0.12, 1.0), {}),
    # the ditch beyond the east hedge, and a fence to the rice field (chapter 3)
    ("water", "ditch", (4.5, -0.12, -35.0), (1.6, 0.2, 20.0), {}),
    ("lock", "rice_fence_wood", (0.15, 1.2, 20.0), (6.9, 0.6, -35.0), "weathered_planks", 3),
    # the patrol walks the whole lane; the watcher sits in the middle and turns its head (Guard)
    ("cat", "LaneScout", 0, GINGER, (1.2, 0.0, -44.5), 0, 0,
     [((1.2, 0.0, -44.5), False), ((1.3, 0.0, -35.5), False), ((1.2, 0.0, -25.8), False), ((1.3, 0.0, -35.5), False)]),
    ("cat", "LaneWatch", 1, BLACK, (2.05, 0.0, -38.6), 15, 0, []),
    ("cat", "LaneScoutHard", 0, GREY, (1.2, 0.0, -26.0), 180, 2,
     [((1.2, 0.0, -26.0), False), ((1.1, 0.0, -43.0), False)]),
    ("prop", "mousetrap_lane", None, (1.7, 0.0, -32.0), 0, {}),
    ("prop", "pebble_lane", "pebble_b", (1.0, 0.0, -30.6), 0, {"prop_mass": 0.04, "carryable": "true"}),
    ("trap", "mousetrap_lane_hard", (0.9, 0.0, -41.2), 2),
    ("light", "incense_pole", (1.9, 1.2, -35.5), (1.0, 0.55, 0.25), 0.9, 3.0),
    ("hint", "HINT_HIDE", (1.0, 0.06, -25.6), (2.4, 0.2, 1.2)),
    ("hint", "HINT_TRAP", (1.4, 0.06, -31.0), (2.0, 0.2, 1.0)),
    ("note", "lane", (0.4, 0.001, -41.0), 0.8),
    ("thread", "ch1_lane", (2.2, 0.01, -45.3)),
]

STALLS = [(-3, -80), (1, -80), (5, -80), (-3, -88), (1, -88), (9, -84), (13, -84), (13, -90)]
MARKET = [
    wall("market_wall_brick_w", -8, -96, -8, -74, 1.8, "mossy_brick"),
    wall("market_wall_brick_e_a", 18, -96, 18, -86.2, 1.8, "mossy_brick"),
    wall("market_wall_brick_e_b", 18, -85.8, 18, -74, 1.8, "mossy_brick"),
    ("lock", "back_alley_boards_wood", (0.3, 0.3, 0.6), (18.0, 0.15, -86.0), "weathered_planks", 4),
    wall("market_wall_brick_n_a", -8, -96, 4.0, -96, 1.8, "mossy_brick"),
    wall("market_wall_brick_n_b", 8.0, -96, 18, -96, 1.8, "mossy_brick"),
    *[("glb", f"assets/models/market_stall_{1 + i % 2}.glb", (x, 0.0, z), 180 if i % 3 else 0, 1.0) for i, (x, z) in enumerate(STALLS)],
    ("box", "fallen_sign_wood", (3.0, 0.08, 0.6), (7.0, 0.3, -91.0), "dark_wooden_planks"),
    ("food", "crumbs_market_a", (1.0, 0.76, -80.0), (0.06, 0.04, 0.06), {"id": '"market_1"'}),
    ("food", "crumbs_market_b", (9.0, 0.02, -86.0), (0.06, 0.04, 0.06), {"id": '"market_2"'}),
    ("cat", "MarketSleeper", 2, GREY, (3.0, 0.0, -84.0), 90, 1, []),
    ("cat", "MarketGuardHell", 1, BLACK, (11.0, 0.0, -87.0), 200, 3, []),
    ("ghost", "MarketGhost", (-6.0, 0.0, -78.0), [(-6.0, 0.0, -78.0), (16.0, 0.0, -78.0), (16.0, 0.0, -93.0), (-6.0, 0.0, -93.0)], 2),
    ("note", "market", (-3.0, 0.761, -88.0), 0.0),
    ("checkpoint", "cp_market", (2.0, 0.1, -75.2), (4.0, 0.2, 0.4), {"id": '"market"', "kind": '"area"'}),
    ("light", "lamp_market", (5.0, 0.95, -80.0), (1.0, 0.6, 0.25), 0.9, 3.0),
]

DINH = [
    ("glb", "assets/models/dinh.glb", (6.0, 0.0, -119.0), 0, 1.0),
    ("glb", "assets/models/incense_burner.glb", (6.0, 0.0, -108.0), 0, 1.0),
    ("glb", "assets/models/stone_dragon.glb", (1.0, 0.0, -111.0), 0, 1.0),
    ("glb", "assets/models/stone_dragon.glb", (11.0, 0.0, -111.0), 0, 1.0),
    wall("dinh_wall_brick_w", -10, -128, -10, -96, 2.2, "mossy_brick"),
    wall("dinh_wall_brick_e", 22, -128, 22, -96, 2.2, "mossy_brick"),
    ("safe", "incense", (6.0, 0.9, -108.0), 3.2),
    ("light", "incense_glow", (6.0, 1.7, -108.0), (1.0, 0.5, 0.2), 1.6, 5.0),
    ("light", "dinh_lamp_a", (2.0, 2.4, -115.0), (1.0, 0.55, 0.22), 1.4, 5.0),
    ("light", "dinh_lamp_b", (10.0, 2.4, -115.0), (1.0, 0.55, 0.22), 1.4, 5.0),
    ("npc", "ThayCung", "thay_cung", (6.0, 0.0, -109.3), 180, ["SAY_THAY_1", "SAY_THAY_2", "SAY_THAY_3"], 1.15),
]


# ====================================================================== Chapter 2: the Lý compound (M5)
HOUSE_O = (-24.0, -49.6)            # village position of house_ly's origin (centre of the front edge of its floor)
FL = 0.25                          # house floor height


def hl(x, y, h=0.0):
    """House-local (Blender x across, y into the house, h above the floor) -> village (x, height, z)."""
    return (HOUSE_O[0] + x, FL + h, HOUSE_O[1] - y)


ALT_TOP = 1.10
LY_ALLEY = [
    wall("alley_wall_brick_s", -24, -14, -12, -14, 1.6, "mossy_brick"),
    wall("alley_wall_brick_w", -24, -32, -24, -14, 1.6, "mossy_brick"),
    wall("alley_wall_brick_e_a", -12.3, -32, -12.3, -22.6, 1.6, "mossy_brick"),
    wall("alley_wall_brick_e_b", -12.3, -20.6, -12.3, -14, 1.6, "mossy_brick"),
    ("water", "alley_puddle_a", (-16.0, 0.005, -24.0), (1.4, 0.012, 1.0), {}),
    ("water", "alley_puddle_b", (-20.0, 0.005, -28.5), (1.0, 0.012, 1.6), {}),
    ("glb", "assets/models/crate.glb", (-22.6, 0.0, -18.0), 20, 1.0, True),
    ("glb", "assets/models/basket_upturned.glb", (-14.0, 0.0, -29.0), 0, 1.0, True),
    ("hide", "alley_basket_hide", (-14.0, 0.06, -29.0), (0.4, 0.12, 0.4), {"needs_crouch": "false"}),
    ("glb", "assets/models/straw_pile.glb", (-22.5, 0.0, -26.0), 0, 0.7, True),
    ("hide", "alley_straw_hide", (-22.5, 0.06, -26.0), (0.8, 0.12, 0.6), {"needs_crouch": "false"}),
    ("light", "alley_lantern", (-18.0, 1.8, -30.5), (1.0, 0.4, 0.15), 0.6, 3.0),
    ("thread", "ch2_alley", (-23.4, 0.01, -15.0)),
    ("checkpoint", "cp_ly_alley", (-18.0, 0.1, -29.5), (3.0, 0.2, 1.0), {"id": '"ly_alley"', "kind": '"area"'}),
    ("hint", "HINT_DRAIN", (-18.0, 0.06, -30.6), (2.0, 0.2, 1.4)),
    ("arrow", (-15.8, 0.004, -25.2), -166, 2, 2), ("arrow", (-17.8, 0.004, -29.7), 180, 2, 2),   # (old layout)
]

LY_YARD = [
    ("glb", "assets/models/compound_wall_10_drain.glb", (-18.0, 0.0, -32.0), 0, 1.0),
    wall("compound_wall_brick_s_a", -40, -32, -23, -32, 1.6, "mossy_brick"),
    wall("compound_wall_brick_s_b", -13, -32, -3, -32, 1.6, "mossy_brick"),
    wall("compound_wall_brick_w_yard", -40, -50, -40, -32, 1.6, "mossy_brick"),
    wall("compound_wall_brick_e_yard", -3, -50, -3, -32, 1.6, "mossy_brick"),
    ("glb", "assets/models/well.glb", (-34.0, 0.0, -40.0), 0, 1.0, True),
    *[("glb", f"assets/models/{j}.glb", (x, 0.0, z), 0, 1.0, True) for j, x, z in
      [("jar_large", -38.8, -35.5), ("jar_medium", -38.9, -37.0), ("jar_large", -38.6, -43.0), ("jar_medium", -38.0, -46.5)]],
    ("glb", "assets/models/haystack.glb", (-8.5, 0.0, -37.0), 0, 1.0, True),
    ("glb", "assets/models/chicken_coop.glb", (-6.5, 0.0, -45.0), 180, 1.0, True),
    ("glb", "assets/models/hand_cart.glb", (-27.0, 0.0, -36.0), 75, 1.0, True),
    ("hide", "yard_cart_hide", (-27.0, 0.06, -36.0), (0.7, 0.12, 1.3), {}),
    ("glb", "assets/models/straw_pile.glb", (-16.0, 0.0, -44.0), 20, 1.0, True),
    ("hide", "yard_straw_hide", (-16.0, 0.06, -44.0), (1.0, 0.12, 0.8), {"needs_crouch": "false"}),
    ("glb", "assets/models/basket_upturned.glb", (-20.0, 0.0, -41.0), 0, 1.0, True),
    ("hide", "yard_basket_hide", (-20.0, 0.06, -41.0), (0.4, 0.12, 0.4), {"needs_crouch": "false"}),
    ("glb", "assets/models/basket_upturned.glb", (-11.0, 0.0, -47.5), 0, 1.0, True),
    ("hide", "yard_basket_hide_b", (-11.0, 0.06, -47.5), (0.4, 0.12, 0.4), {"needs_crouch": "false"}),
    ("glb", "assets/models/sack_pile.glb", (-31.0, 0.0, -46.8), 30, 1.0, True),
    ("hide", "yard_grass_a", (-36.0, 0.06, -33.5), (1.4, 0.12, 0.8), {}),
    ("hide", "yard_grass_b", (-5.0, 0.06, -33.6), (1.6, 0.12, 0.8), {}),
    ("hide", "yard_grass_c", (-23.0, 0.06, -33.4), (2.0, 0.12, 0.6), {}),
    ("glb", "assets/models/tile_ramp.glb", (-27.3, 0.0959, -49.097), 0, 1.0),
    ("prop", "yard_pebble_a", "pebble_b", (-18.5, 0.0, -35.0), 0, {"prop_mass": 0.04, "carryable": "true"}),
    ("prop", "yard_pebble_b", "pebble_b", (-25.0, 0.0, -43.0), 0, {"prop_mass": 0.04, "carryable": "true"}),
    ("prop", "yard_bucket", "bucket", (-33.0, 0.0, -41.4), 30, {"prop_mass": 0.6, "kind": '"wood"'}),
    ("cat", "YardGuardA", 0, GINGER, (-30.0, 0.0, -38.0), 90, 0,
     [((-30.0, 0.0, -38.0), False), ((-14.0, 0.0, -38.0), False), ((-14.0, 0.0, -46.0), False), ((-30.0, 0.0, -46.0), False),
      ((-27.0, 0.0, -49.5), True), ((-21.0, 0.0, -49.5), True)]),
    ("cat", "YardGuardB", 0, BLACK, (-12.0, 0.0, -41.0), 270, 0,
     [((-12.0, 0.0, -41.0), False), ((-24.0, 0.0, -42.0), False), ((-24.0, 0.0, -35.0), False),
      ((-17.0, 0.0, -49.5), True), ((-29.0, 0.0, -49.5), True)]),
    ("cat", "YardGuardHard", 0, GREY, (-36.0, 0.0, -44.0), 0, 2,
     [((-36.0, 0.0, -44.0), False), ((-36.0, 0.0, -34.0), False), ((-32.0, 0.0, -49.5), True)]),
    ("ghost", "YardGhost", (-38.0, 0.0, -48.0), [(-38.0, 0.0, -48.0), (-6.0, 0.0, -48.0), (-6.0, 0.0, -34.0), (-38.0, 0.0, -34.0)], 2),
    ("thread", "ch2_yard", (-39.4, 0.01, -49.5)),
    ("hint", "HINT_RAIN", (-18.0, 0.06, -33.5), (3.0, 0.2, 1.5)),
    ("light", "yard_lantern", (-24.0, 2.6, -49.3), (1.0, 0.42, 0.16), 0.8, 4.0),
]

# the altar room (requirements §9.1): rice sack -> sập gụ -> blankets -> tủ chè -> bánh chưng -> altar;
# the cloth hem from the incense box; the pillar, beam and lantern cord
LY_HOUSE = [
    ("glb", "assets/models/house_ly.glb", (HOUSE_O[0], 0.0, HOUSE_O[1]), 0, 1.0),
    ("glb", "assets/models/door_main.glb", hl(0.0, 0.8), 0, 1.0),
    ("glb", "assets/models/door_right.glb", hl(2.4, 0.8), 0, 1.0),
    ("glb", "assets/models/door_left.glb", hl(-2.4, 0.8), 0, 1.0),
    ("glb", "assets/models/altar_lacquer.glb", hl(0.0, 6.45), 0, 1.0),
    ("glb", "assets/models/tu_che.glb", hl(1.6, 6.76), 0, 1.0),
    ("glb", "assets/models/banh_chung_stack.glb", hl(1.0, 6.7, 0.80), 15, 1.0),
    ("glb", "assets/models/sap_gu.glb", hl(2.2, 5.85), 0, 1.0),
    ("glb", "assets/models/blanket_stack.glb", hl(1.55, 6.15, 0.52), 0, 1.0),
    ("glb", "assets/models/rice_sack.glb", hl(3.45, 5.5), 0, 1.0),
    ("glb", "assets/models/incense_box.glb", hl(0.0, 5.95), 10, 1.0),
    ("glb", "assets/models/pillar_beam.glb", hl(-1.6, 6.45), 0, 1.0),
    ("glb", "assets/models/portrait_a.glb", hl(-0.45, 7.0375, 1.59), 0, 1.0),
    ("glb", "assets/models/portrait_b.glb", hl(0.45, 7.0375, 1.59), 0, 1.0),
    ("glb", "assets/models/sign_phuc.glb", hl(0.0, 7.03, 2.05), 0, 1.0),
    ("glb", "assets/models/couplet_left.glb", hl(-1.35, 7.0375, 0.45), 0, 1.0),
    ("glb", "assets/models/couplet_right.glb", hl(1.35, 7.0375, 0.45), 0, 1.0),
    ("glb", "assets/models/low_table.glb", hl(0.0, 3.6), 0, 1.0),
    ("glb", "assets/models/chair.glb", hl(-1.25, 3.6), 90, 1.0),
    ("glb", "assets/models/chair.glb", hl(1.25, 3.6), -90, 1.0),
    # bedroom (left) and storeroom (right)
    ("glb", "assets/models/plank_bed.glb", hl(-3.5, 5.4), 0, 1.0),
    ("glb", "assets/models/wardrobe.glb", hl(-4.72, 2.0), 90, 1.0),
    ("glb", "assets/models/dresser.glb", hl(-4.72, 3.4), 90, 1.0),
    ("glb", "assets/models/wooden_chest.glb", hl(-4.35, 6.72), 0, 1.0),
    ("glb", "assets/models/rice_bin.glb", hl(4.4, 6.6), 0, 1.0),
    ("glb", "assets/models/rice_sack.glb", hl(4.4, 5.6), 40, 1.0),
    ("glb", "assets/models/rice_sack.glb", hl(4.6, 4.9), 100, 1.0),
    ("glb", "assets/models/bamboo_shelf.glb", hl(4.78, 3.0), -90, 1.0),
    ("glb", "assets/models/firewood_stack.glb", hl(2.6, 6.7), 0, 1.0),
    ("glb", "assets/models/lantern_hanging.glb", hl(-3.6, 2.0, 2.415), 0, 1.0),
    ("glb", "assets/models/lantern_hanging.glb", hl(3.6, 2.0, 2.415), 0, 1.0),
    # the kitchen house (nhà ngang), turned side-on; its back door opens into a fenced passage with the mouse hole
    ("glb", "assets/models/kitchen_house.glb", (-13.5, 0.0, -53.0), 90, 1.0),
    ("glb", "assets/models/clay_stove.glb", (-12.6, 0.04, -55.3), 180, 1.0),
    ("glb", "assets/models/firewood_stack.glb", (-14.6, 0.04, -55.4), 0, 1.0),
    ("glb", "assets/models/bamboo_shelf.glb", (-11.9, 0.04, -51.8), 270, 1.0),
    ("glb", "assets/models/floor_mat.glb", (-13.5, 0.045, -52.8), 90, 0.6),
    ("glb", "assets/models/bamboo_fence.glb", (-17.15, 0.0, -50.4), 0, 0.33),
    ("glb", "assets/models/bamboo_fence.glb", (-17.15, 0.0, -56.6), 0, 0.33),
    wall("compound_wall_brick_w_house", -40, -64, -40, -50, 1.6, "mossy_brick"),
    wall("compound_wall_brick_e_house", -3, -64, -3, -50, 1.6, "mossy_brick"),
    # loose things: the offerings, the chicken, the cushion
    ("prop", "Chicken", "chicken_boiled", hl(0.34, 6.40, ALT_TOP + 0.021), 0, {"prop_mass": 1.0, "kind": '"soft"', "draggable": "true"}),
    ("prop", "Plate", "plate", hl(0.34, 6.40, ALT_TOP), 0, {"prop_mass": 0.5, "kind": '"clack"'}),
    ("prop", "IncenseBowl", "incense_bowl", hl(0.0, 6.6, ALT_TOP), 0, {"prop_mass": 0.9, "kind": '"clack"'}),
    ("prop", "Tablet", "ancestor_tablet", hl(0.0, 6.70, ALT_TOP), 0, {"prop_mass": 0.25, "kind": '"wood"'}),
    ("prop", "CandleL", "candlestick", hl(-0.68, 6.57, ALT_TOP), 0, {"prop_mass": 0.4, "kind": '"clack"'}),
    ("prop", "CandleR", "candlestick", hl(0.68, 6.57, ALT_TOP), 0, {"prop_mass": 0.4, "kind": '"clack"'}),
    ("prop", "FruitTray", "fruit_tray", hl(-0.38, 6.40, ALT_TOP), 0, {"prop_mass": 0.4, "kind": '"clack"'}),
    ("prop", "Cushion", "sap_cushion", hl(2.6, 5.7, 0.52), 0, {"prop_mass": 0.4, "kind": '"soft"', "draggable": "true"}),
    ("prop", "TeaCup", "tea_cup", hl(0.3, 3.5, 0.45), 0, {"prop_mass": 0.08, "kind": '"clack"'}),
    ("prop", "KitchenPot", "clay_pot", (-12.6, 0.45, -55.3), 0, {"prop_mass": 0.9, "kind": '"clack"'}),
    ("food", "crumbs_kitchen", (-13.0, 0.06, -53.6), (0.06, 0.04, 0.06), {"id": '"kitchen_1"'}),
    ("cat", "KitchenSleeper", 2, GREY, (-13.4, 0.04, -55.0), 30, 0, []),
    ("cat", "HallSleeper", 2, GINGER, hl(-1.4, 3.6)[0:1] + (0.25,) + hl(-1.4, 3.6)[2:], 120, 1, []),
    ("note", "kitchen", (-14.4, 0.05, -51.0), 0.3),
    ("note", "bedroom", hl(-3.5, 5.4, 0.36), 0.2),
    ("note", "altar", hl(0.45, 6.98, 1.15), 0.0),
    ("thread", "ch2_house", hl(4.6, 6.8, 0.0)),
    ("checkpoint", "cp_ly_house", hl(0.0, 2.0, 0.05), (3.0, 0.2, 1.5), {"id": '"ly_house"', "kind": '"area"'}),
    ("checkpoint", "cp_ly_kitchen", (-13.5, 0.15, -52.0), (1.6, 0.2, 1.4), {"id": '"ly_kitchen"', "kind": '"extra"'}),
    ("checkpoint", "cp_ly_altar", hl(-0.4, 6.4, ALT_TOP + 0.05), (0.5, 0.15, 0.4), {"id": '"ly_altar"', "kind": '"extra"'}),
    ("hint", "HINT_LACQUER", hl(0.0, 5.4, 0.0), (1.8, 0.2, 0.8)),
    ("hint", "HINT_SLIDE", hl(0.0, 6.45, ALT_TOP + 0.02), (1.6, 0.2, 0.6)),
    ("hint", "HINT_DRAG", hl(0.34, 6.2, ALT_TOP + 0.02), (0.6, 0.2, 0.3)),
    ("light", "candle_l", hl(-0.68, 6.57, ALT_TOP + 0.42), (1.0, 0.6, 0.25), 1.4, 3.8),
    ("light", "candle_r", hl(0.68, 6.57, ALT_TOP + 0.42), (1.0, 0.6, 0.25), 1.4, 3.8),
    ("light", "hall_lantern", hl(0.0, 2.0, 1.95), (1.0, 0.42, 0.16), 0.9, 3.6),
    ("light", "stove_glow", (-12.6, 0.25, -54.9), (1.0, 0.35, 0.08), 0.8, 2.0),
]

LY_GARDEN = [
    wall("compound_wall_brick_w_garden", -40, -74, -40, -64, 1.6, "mossy_brick"),
    # a broken brick in the east wall (0.34 m, authored at z -69): the way into the market with the chicken
    wall("compound_wall_brick_e_garden_a", -3.15, -74, -3.15, -69.17, 1.6, "mossy_brick"),
    wall("compound_wall_brick_e_garden_b", -3.15, -68.83, -3.15, -64, 1.6, "mossy_brick"),
    wall("compound_wall_brick_e_garden_over_hole", -3.15, -69.17, -3.15, -68.83, 1.3, "mossy_brick", 0.3, 0.3),
    wall("garden_fence_bamboo", -40, -74, -3, -74, 1.2, "bamboo_wall", 0.1),
    ("water", "pond", (-28.0, -0.16, -69.5), (3.6, 0.28, 6.6), {}),
    ("glb", "assets/models/pig_sty.glb", (-14.0, 0.0, -69.0), 0, 1.0, True),
    *[("glb", "assets/models/banana_plant.glb", (x, 0.0, z), r, 1.1, True) for x, z, r in
      [(-35.0, -66.0, 10), (-33.0, -72.0, 80), (-22.0, -72.5, 150), (-9.0, -66.5, 200)]],
    ("glb", "assets/models/bush.glb", (-20.0, 0.0, -66.5), 30, 1.0, True),
    ("hide", "garden_grass_a", (-24.0, 0.06, -70.0), (2.0, 0.12, 1.0), {}),
    ("hide", "garden_grass_b", (-10.0, 0.06, -72.0), (1.6, 0.12, 0.8), {}),
    ("chicken_exit", "garden_hole_exit", (-2.8, 0.1, -69.0), (0.5, 0.3, 0.6)),
    ("note", "garden", (-14.0, 0.75, -68.2), 0.0),
    ("thread", "ch2_garden", (-29.0, 0.01, -64.6)),
]

# ====================================================================== the compact layout (playtest 2026-10-09)
# The market, the đình and the Lý compound are still authored in the first (2026-10-08) coordinates above; remap()
# moves them into the compact village: the lane is 22 m (was 42), the market/đình moved north and 5 m east, the Lý
# compound follows the new alley gate and its yard is 12 m deep (was 18). House interiors move rigidly (hl() offsets
# and the §9.1 altar chain are unchanged).
def remap(pieces, fx, fz):
    """Move a table: positions, patrol/ghost routes, and long boxes/zones (both ends moved, so they shrink or grow)."""
    def mp(p):
        return (round(fx(p[0]), 4), p[1], round(fz(p[2]), 4))

    def span(c, size, f, long=1.5):
        if size <= long:
            return f(c), size
        a, b = f(c - size / 2), f(c + size / 2)
        return (a + b) / 2, abs(b - a)

    out = []
    for p in pieces:
        k = p[0]
        if k in ("box", "lock"):
            size, pos = p[2], p[3]
            cx, sx = span(pos[0], size[0], fx)
            cz, sz = span(pos[2], size[2], fz)
            p = (k, p[1], (round(sx, 4), size[1], round(sz, 4)), (round(cx, 4), pos[1], round(cz, 4))) + p[4:]
        elif k in ("hide", "water", "checkpoint", "food", "exit", "hint", "chicken_exit"):
            pos, size = p[2], p[3]
            cx, sx = span(pos[0], size[0], fx)
            cz, sz = span(pos[2], size[2], fz)
            p = (k, p[1], (round(cx, 4), pos[1], round(cz, 4)), (round(sx, 4), size[1], round(sz, 4))) + p[4:]
        elif k == "glb":
            p = (k, p[1], mp(p[2])) + p[3:]
        elif k == "cat":
            p = p[:4] + (mp(p[4]),) + p[5:7] + ([(mp(pt), dry) for pt, dry in p[7]],)
        elif k == "ghost":
            p = (k, p[1], mp(p[2]), [mp(pt) for pt in p[3]]) + p[4:]
        elif k == "prop":
            p = p[:3] + (mp(p[3]),) + p[4:]
        elif k == "npc":
            p = p[:3] + (mp(p[3]),) + p[4:]
        elif k == "arrow":
            p = (k, mp(p[1])) + p[2:]
        elif k in ("light", "safe", "note", "thread", "trap"):
            p = (k, p[1], mp(p[2])) + p[3:]
        else:
            raise ValueError(k)
        out.append(p)
    return out


def named(pieces, *names):
    return [p for p in pieces if p[1] not in names]


ALLEY_DZ = 6.7                                    # the old alley gate (z -21.6) -> the new one (z -14.9)
HOUSE_DZ = 12.3                                   # the Lý house front: z -49.6 -> -37.3
YARD_K = (-46.0 + HOUSE_DZ + 25.3) / -14.0         # yard z -32..-46 squeezed into -25.3..-33.7, the eaves part moves rigidly


def yard_z(z):
    return -25.3 + (z + 32.0) * YARD_K if z >= -46.0 else z + HOUSE_DZ


def market_z(z):
    return -46.0 + (z + 74.0) * (16.0 / 22.0)


MARKET_C = remap(named(MARKET, "market_wall_brick_w"), lambda x: x + 5.0, market_z) + [
    # west wall: a broken brick at z -56.7 opens into the Lý back garden (closed until chapter 2)
    wall("market_wall_brick_w_a", -2.85, -62, -2.85, -56.87, 1.8, "mossy_brick"),
    wall("market_wall_brick_w_b", -2.85, -56.53, -2.85, -46, 1.8, "mossy_brick"),
    wall("market_wall_brick_w_over_hole", -2.85, -56.87, -2.85, -56.53, 1.5, "mossy_brick", 0.3, 0.3),
    ("lock", "garden_hole_boards_wood", (0.08, 0.3, 0.5), (-2.65, 0.15, -56.7), "weathered_planks", 2),
]
DINH_C = remap(named(DINH, "dinh_wall_brick_w", "dinh_wall_brick_e"), lambda x: x + 5.0, lambda z: z + 42.0) + [
    wall("dinh_wall_brick_w", -5, -84, -5, -62, 2.2, "mossy_brick"),
    wall("dinh_wall_brick_e", 27, -84, 27, -62, 2.2, "mossy_brick"),
    wall("dinh_wall_brick_n", -5, -84, 27, -84, 2.2, "mossy_brick"),
]
LY_ALLEY_C = remap(LY_ALLEY, lambda x: x, lambda z: z + ALLEY_DZ)
LY_YARD_C = remap(LY_YARD, lambda x: x, yard_z)
LY_HOUSE_C = remap(LY_HOUSE, lambda x: x, lambda z: z + HOUSE_DZ)
LY_GARDEN_C = remap(LY_GARDEN, lambda x: x, lambda z: z + HOUSE_DZ)

AREAS = {"hamlet": HAMLET, "well_square": WELL_SQUARE, "bamboo_lane": BAMBOO_LANE, "market": MARKET_C, "dinh": DINH_C,
         "ly_alley": LY_ALLEY_C, "ly_yard": LY_YARD_C, "ly_house": LY_HOUSE_C, "ly_garden": LY_GARDEN_C}
ZONE_SCRIPTS = {"hide": "scripts/world/hide_zone.gd", "water": "scripts/world/water_volume.gd",
                "checkpoint": "scripts/world/checkpoint.gd", "food": "scripts/world/food.gd", "exit": "scripts/world/level_exit.gd"}


def area_scene(area_id, pieces):
    s = Scene()
    s.node(area_id, "Node3D", None, {"script": f'ExtResource("{s.script("scripts/world/area.gd")}")', "area_id": f'"{area_id}"'})
    s.node("Static", "Node3D", ".")
    s.node("Decor", "Node3D", ".")
    s.node("Zones", "Node3D", ".")
    s.node("Props", "Node3D", ".")
    s.node("Cats", "Node3D", ".")
    s.node("NPCs", "Node3D", ".")
    s.node("Lights", "Node3D", ".")
    n = 0
    for p in pieces:
        n += 1
        kind = p[0]
        if kind in ("box", "lock"):
            _, name, size, pos, mat = p[:5]
            hidden = kind == "box" and len(p) > 5 and p[5] is True
            s.sub("BoxShape3D", f"S{n}", {"size": fmt(size)})
            s.sub("BoxMesh", f"M{n}", {"size": fmt(size), "material": f'ExtResource("{s.texture(MAT.format(mat + "_tri"))}")'})
            props = {"position": fmt(pos)}
            if kind == "lock":
                props.update({"script": f'ExtResource("{s.script("scripts/world/path_lock.gd")}")', "unlock_chapter": p[5]})
            s.node(name, "StaticBody3D", "Static", props)
            s.node("Shape", "CollisionShape3D", f"Static/{name}", {"shape": f'SubResource("S{n}")'})
            if not hidden:
                s.node("Mesh", "MeshInstance3D", f"Static/{name}", {"mesh": f'SubResource("M{n}")'})
        elif kind == "glb":
            _, path, pos, yaw, sc = p[:5]
            on_ground = len(p) > 5 and p[5]
            s.pack(path)
            s.node(f"Model{n}", None, "Decor" if on_ground else "Static",
                   {"position": fmt(pos), "rotation": fmt((0, math.radians(yaw), 0)), "scale": fmt((sc, sc, sc))}, instance=path)
        elif kind in ZONE_SCRIPTS:
            _, name, pos, size, extra = p
            s.sub("BoxShape3D", f"S{n}", {"size": fmt(size)})
            props = {"position": fmt(pos), "script": f'ExtResource("{s.script(ZONE_SCRIPTS[kind])}")'}
            props.update(extra)
            s.node(name, "Area3D", "Zones", props)
            s.node("Shape", "CollisionShape3D", f"Zones/{name}", {"shape": f'SubResource("S{n}")'})
            if kind == "hide":
                for i in range(6):
                    gx = pos[0] - size[0] / 3 + (i % 3) * size[0] / 3
                    gz = pos[2] - size[2] / 4 + (i // 3) * size[2] / 2
                    s.pack(GRASS[i % 3])
                    s.node(f"{name}_grass{i}", None, "Zones", {"position": fmt((gx, 0.0, gz)), "rotation": fmt((0, i * 1.1, 0)),
                                                                "scale": fmt((1.8, 1.8, 1.8))}, instance=GRASS[i % 3])
            if kind == "food":
                s.sub("SphereMesh", f"Rice{n}", {"radius": 0.004, "height": 0.006})
                for i, off in enumerate([(0, 0, 0), (0.012, 0, 0.008), (-0.01, 0, 0.01)]):
                    s.node(f"Rice{i}", "MeshInstance3D", f"Zones/{name}", {"position": fmt(off), "mesh": f'SubResource("Rice{n}")'})
            if kind == "water":
                s.sub("StandardMaterial3D", f"W{n}", {"transparency": 1, "albedo_color": "Color(0.04, 0.06, 0.07, 0.85)",
                                                       "roughness": 0.04})
                s.sub("PlaneMesh", f"WM{n}", {"size": f"Vector2({size[0]}, {size[2]})", "material": f'SubResource("W{n}")'})
                s.node(f"{name}_surface", "MeshInstance3D", "Zones",
                       {"position": fmt((pos[0], pos[1] + size[1] / 2 - 0.002, pos[2])), "mesh": f'SubResource("WM{n}")'})
        elif kind == "cat":
            _, name, start, fur, pos, yaw, min_level, points = p
            s.pack("scenes/enemies/cat.tscn")
            props = {"position": fmt(pos), "rotation": fmt((0, math.radians(yaw), 0)), "start": start,
                     "fur": f"Color({fur[0]}, {fur[1]}, {fur[2]}, 1)", "min_level": min_level}
            if points:
                props["patrol_path"] = f'NodePath("../{name}Path")'
            s.node(name, None, "Cats", props, instance="scenes/enemies/cat.tscn")
            if points:
                s.node(f"{name}Path", "Node3D", "Cats")
                for i, (pt, dry) in enumerate(points):
                    pp = {"position": fmt(pt)}
                    if dry:
                        pp["metadata/sheltered"] = "true"
                    s.node(f"P{i}", "Marker3D", f"Cats/{name}Path", pp)
        elif kind == "prop":
            _, name, glb, pos, yaw, extra = p
            if glb is None:                                    # a mousetrap
                s.node(name, "Node3D", "Props", {"position": fmt(pos), "rotation": fmt((0, math.radians(yaw), 0)),
                                                  "script": f'ExtResource("{s.script("scripts/hazards/mousetrap.gd")}")'})
                continue
            props = {"position": fmt(pos), "rotation": fmt((0, math.radians(yaw), 0)),
                     "script": f'ExtResource("{s.script("scripts/prop_body.gd")}")'}
            props.update(extra)
            s.node(name, "RigidBody3D", "Props", props)
            s.pack(f"assets/models/{glb}.glb")
            s.node("Model", None, f"Props/{name}", {}, instance=f"assets/models/{glb}.glb")
        elif kind == "light":
            _, name, pos, c, e, r = p[:6]
            shadow = "true" if len(p) < 7 or p[6] else "false"
            s.node(name, "OmniLight3D", "Lights", {"position": fmt(pos), "light_color": f"Color({c[0]}, {c[1]}, {c[2]}, 1)",
                                                   "light_energy": e, "omni_range": r, "shadow_enabled": shadow})
        elif kind == "safe":
            _, name, pos, radius = p
            s.node(name, "Node3D", "Zones", {"position": fmt(pos), "radius": radius,
                                              "script": f'ExtResource("{s.script("scripts/world/safe_zone.gd")}")'})
        elif kind == "npc":
            _, name, npc, pos, yaw, lines, size = p
            arr = ", ".join(f'"{l}"' for l in lines)
            s.node(name, "Node3D", "NPCs", {"position": fmt(pos), "rotation": fmt((0, math.radians(yaw), 0)), "npc": f'"{npc}"',
                                            "lines": f"PackedStringArray({arr})", "size": size,
                                            "script": f'ExtResource("{s.script("scripts/world/rat_npc.gd")}")'})
        elif kind == "hint":
            _, key, pos, size = p
            s.sub("BoxShape3D", f"S{n}", {"size": fmt(size)})
            s.node(f"Hint_{key}", "Area3D", "Zones", {"position": fmt(pos), "key": f'"{key}"',
                                                     "script": f'ExtResource("{s.script("scripts/world/tutorial_hint.gd")}")'})
            s.node("Shape", "CollisionShape3D", f"Zones/Hint_{key}", {"shape": f'SubResource("S{n}")'})
        elif kind == "thread":
            _, tid, pos = p
            s.node(f"Thread_{tid}", "Area3D", "Zones", {"position": fmt(pos), "id": f'"{tid}"',
                                                        "script": f'ExtResource("{s.script("scripts/world/red_thread.gd")}")'})
        elif kind == "ghost":
            _, name, pos, route = p[:4]
            s.node(name, "Node3D", "Cats", {"position": fmt(pos), "route_path": f'NodePath("../{name}Route")',
                                            "min_level": p[4] if len(p) > 4 else 0,
                                            "script": f'ExtResource("{s.script("scripts/enemies/ghost.gd")}")'})
            s.pack("assets/models/ghost.glb")
            s.node("Model", None, f"Cats/{name}", {}, instance="assets/models/ghost.glb")
            s.node(f"{name}Route", "Node3D", "Cats")
            for i, pt in enumerate(route):
                s.node(f"P{i}", "Marker3D", f"Cats/{name}Route", {"position": fmt(pt)})
        elif kind == "trap":
            _, name, pos, min_level = p
            s.node(name, "Node3D", "Props", {"position": fmt(pos), "min_level": min_level,
                                             "script": f'ExtResource("{s.script("scripts/hazards/mousetrap.gd")}")'})
        elif kind == "chicken_exit":
            _, name, pos, size = p
            s.sub("BoxShape3D", f"S{n}", {"size": fmt(size)})
            s.node(name, "Area3D", "Zones", {"position": fmt(pos), "script": f'ExtResource("{s.script("scripts/world/chicken_exit.gd")}")'})
            s.node("Shape", "CollisionShape3D", f"Zones/{name}", {"shape": f'SubResource("S{n}")'})
        elif kind == "arrow":
            _, pos, yaw, c0, c1 = p
            s.node(f"Arrow{n}", "Node3D", "Decor", {"position": fmt(pos), "rotation": fmt((0, math.radians(yaw), 0)),
                                                    "first_chapter": c0, "last_chapter": c1,
                                                    "script": f'ExtResource("{s.script("scripts/world/chalk_arrow.gd")}")'})
        elif kind == "note":
            _, nid, pos, yaw = p
            s.node(f"Note_{nid}", "StaticBody3D", "Props", {"position": fmt(pos), "rotation": fmt((0, yaw, 0)), "id": f'"{nid}"',
                                                            "script": f'ExtResource("{s.script("scripts/world/note.gd")}")'})
    s.node("Nav", "NavigationRegion3D", ".", {"script": f'ExtResource("{s.script("scripts/world/nav_bake.gd")}")'})
    return s.save(f"scenes/world/areas/{area_id}.tscn")


def village_scene():
    s = Scene()
    s.node("Village", "Node3D", None, {"script": f'ExtResource("{s.script("scripts/world/village.gd")}")'})
    s.node("SkyRig", "Node3D", ".", {"script": f'ExtResource("{s.script("scripts/world/sky_rig.gd")}")'})
    s.node("Terrain", "Terrain3D", ".", {"data_directory": '"res://assets/terrain/data"', "vertex_spacing": 0.25,
                                         "assets": f'ExtResource("{s.resource("assets/terrain/assets.tres", "Terrain3DAssets")}")',
                                         "collision_mode": 3})
    s.node("Areas", "Node3D", ".")
    # the village sits inside bamboo groves: a ring of clumps hides the edge of the world (shown within 45 m)
    s.node("Surroundings", "Node3D", ".")
    rnd = random.Random(12)
    ring = []
    for x in range(-46, 49, 3):
        ring += [(x, 20.0), (x, -92.0)]
    for z in range(-92, 21, 3):
        ring += [(-46.0, z), (48.0, z)]
    for i, (x, z) in enumerate(ring):
        for row in range(2):
            path = f"assets/models/bamboo_clump_{1 + (i + row) % 3}.glb"
            s.pack(path)
            off = 3.0 * row
            px = x + rnd.uniform(-1, 1) + (off if x >= 48 else -off if x <= -46 else 0)
            pz = z + rnd.uniform(-1, 1) + (off if z >= 20 else -off if z <= -92 else 0)
            sc = rnd.uniform(0.9, 1.3)
            s.node(f"Grove{i}_{row}", None, "Surroundings", {"position": fmt((px, 0.0, pz)), "rotation": fmt((0, rnd.uniform(0, 6.28), 0)),
                                                             "scale": fmt((sc, sc, sc))}, instance=path)
    s.pack("scenes/player/player.tscn")
    s.node("Player", None, ".", {"position": fmt((0.6, 0.05, 6.0))}, instance="scenes/player/player.tscn")
    return s.save("scenes/world/village.tscn")


if __name__ == "__main__":
    for aid, pieces in AREAS.items():
        print(area_scene(aid, pieces))
    print(village_scene())
