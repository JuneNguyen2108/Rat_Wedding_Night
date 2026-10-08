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
    """A straight wall from (x0, z0) to (x1, z1) as a box piece."""
    cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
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


HAMLET = [
    # the banyan (village_art.py): trunk, buttress roots and aerial roots are climbable bark; rat houses between roots
    ("glb", "assets/models/banyan.glb", (0.0, 0.0, 2.0), 0, 1.0),
    *[("glb", f"assets/models/{m}.glb", (x, 0.0, z), yaw, 1.0, True) for m, x, z, yaw in [
        ("rat_house", -2.2, 4.6, 30), ("rat_house", 2.6, 4.0, -40), ("rat_house", -3.1, 0.8, 80),
        ("rat_house", 3.3, 0.4, -90), ("rat_house_big", -1.4, 5.6, 10), ("rat_house_big", 1.9, -1.6, 180),
        ("rat_house", -2.6, -1.2, 130), ("rat_house", 0.6, 6.4, -10)]],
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
    ("glb", "assets/models/well.glb", (2.0, 0.0, -18.0), 0, 1.0),
    ("glb", "assets/models/ox_cart.glb", (-4.0, 0.0, -14.0), 20, 1.0),
    *ruins(-1, [-10.0, -17.0, -25.5], [6.0, 7.5, 6.0]),
    *ruins(1, [-9.5, -17.5, -25.0], [7.5, 6.0, 7.5]),
    # a fallen door resting on two bricks: 4.5 cm gap to crawl under (teaches crouch)
    ("box", "fallen_door_block_brick_a", (0.1, 0.045, 0.3), (-1.55, 0.0225, -22.0), "mossy_brick"),
    ("box", "fallen_door_block_brick_b", (0.1, 0.045, 0.3), (1.55, 0.0225, -22.0), "mossy_brick"),
    ("box", "fallen_door_wood", (3.2, 0.06, 1.0), (0.0, 0.075, -22.0), "weathered_planks"),
    ("box", "rubble_brick_l", (8.0, 0.8, 0.6), (-6.0, 0.4, -22.0), "mossy_brick"),
    ("box", "rubble_brick_r", (8.0, 0.8, 0.6), (6.0, 0.4, -22.0), "mossy_brick"),
    ("prop", "cup", "tea_cup", (0.6, 0.0, -19.0), 0, {"prop_mass": 0.08, "kind": '"clack"'}),
    ("prop", "pebble_square", "pebble_b", (-0.5, 0.0, -17.0), 0, {"prop_mass": 0.04, "carryable": "true"}),
    # west: the wired-shut gate to the Lý alley (chapter 2)
    ("lock", "gate_ly_wood", (0.3, 2.0, 2.4), (-12.0, 1.0, -20.0), "weathered_planks", 2),
    # north: the village gate (cổng làng) to the bamboo lane, 5 cm gap under its doors
    wall("gate_wall_brick_w", -12, -32, -1.4, -32, 2.6, "mossy_brick", 0.5),
    wall("gate_wall_brick_e", 3.4, -32, 12, -32, 2.6, "mossy_brick", 0.5),
    ("glb", "assets/models/village_gate.glb", (1.0, 0.0, -32.0), 0, 1.0),
    ("checkpoint", "cp_gate", (1.0, 0.1, -30.8), (3.0, 0.2, 0.4), {"id": '"village_gate"', "kind": '"area"'}),
    ("light", "lamp_square", (2.0, 0.9, -18.0), (1.0, 0.6, 0.25), 0.8, 2.5),
    ("note", "square", (3.2, 0.001, -18.6), 0.5),
    ("hint", "HINT_SPRINT", (0.0, 0.06, -8.0), (6.0, 0.2, 1.5)),
    ("hint", "HINT_CROUCH", (0.0, 0.06, -21.0), (4.0, 0.2, 1.2)),
    ("hint", "HINT_NOISE", (0.6, 0.06, -18.6), (1.5, 0.2, 1.5)),
    ("ghost", "SquareGhost", (-9.0, 0.0, -12.0), [(-9.0, 0.0, -12.0), (8.0, 0.0, -13.0), (8.0, 0.0, -27.0), (-9.0, 0.0, -27.0)]),
    ("thread", "ch1_square", (-10.6, 0.01, -29.5)),
]

BAMBOO_LANE = [
    *hedge("hedge_bamboo_lane_w", -0.2, -74, -0.2, -32.6, seed=0),
    *hedge("hedge_bamboo_lane_e", 2.6, -74, 2.6, -32.6, seed=2),
    ("glb", "assets/models/straw_pile.glb", (0.7, 0.0, -41.0), 30, 0.8, True),
    ("glb", "assets/models/hand_cart.glb", (1.2, 0.0, -50.0), 90, 0.75, True),
    ("hide", "hide_straw", (0.6, 0.06, -41.0), (0.9, 0.12, 0.7), {"needs_crouch": "false"}),
    ("hide", "hide_cart", (1.2, 0.06, -50.0), (0.6, 0.12, 1.0), {}),
    ("hide", "hide_grass_lane_a", (0.5, 0.06, -58.0), (0.6, 0.12, 1.4), {}),
    ("hide", "hide_grass_lane_b", (1.8, 0.06, -65.0), (0.6, 0.12, 1.4), {}),
    # the ditch beyond the east hedge, and a fence to the rice field (chapter 3)
    ("water", "ditch", (4.5, -0.12, -55.0), (1.6, 0.2, 30.0), {}),
    ("lock", "rice_fence_wood", (0.15, 1.2, 30.0), (6.9, 0.6, -55.0), "weathered_planks", 3),
    ("cat", "LaneScout", 0, GINGER, (1.0, 0.0, -60.0), 180, 0,
     [((1.0, 0.0, -60.0), False), ((1.0, 0.0, -44.0), False), ((1.2, 0.0, -52.0), False), ((1.0, 0.0, -68.0), False)]),
    ("prop", "mousetrap_lane", None, (1.6, 0.0, -46.0), 0, {}),
    ("cat", "LaneScoutHard", 0, BLACK, (1.2, 0.0, -38.0), 0, 2,
     [((1.2, 0.0, -38.0), False), ((1.0, 0.0, -56.0), False)]),
    ("trap", "mousetrap_lane_hard", (0.6, 0.0, -66.0), 2),
    ("light", "incense_pole", (1.9, 1.2, -56.0), (1.0, 0.55, 0.25), 0.9, 3.0),
    ("hint", "HINT_HIDE", (1.0, 0.06, -35.0), (2.4, 0.2, 1.5)),
    ("hint", "HINT_TRAP", (1.4, 0.06, -44.5), (2.0, 0.2, 1.0)),
    ("note", "lane", (0.4, 0.001, -62.0), 0.8),
    ("thread", "ch1_lane", (2.2, 0.01, -72.5)),
]

STALLS = [(-3, -80), (1, -80), (5, -80), (-3, -88), (1, -88), (9, -84), (13, -84), (13, -90)]
MARKET = [
    wall("market_wall_brick_w", -8, -96, -8, -74, 1.8, "mossy_brick"),
    wall("market_wall_brick_e_a", 18, -96, 18, -86.2, 1.8, "mossy_brick"),
    wall("market_wall_brick_e_b", 18, -85.8, 18, -74, 1.8, "mossy_brick"),
    ("lock", "back_alley_boards_wood", (0.3, 0.3, 0.6), (18.0, 0.15, -86.0), "weathered_planks", 2),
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

AREAS = {"hamlet": HAMLET, "well_square": WELL_SQUARE, "bamboo_lane": BAMBOO_LANE, "market": MARKET, "dinh": DINH}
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
            _, name, pos, c, e, r = p
            s.node(name, "OmniLight3D", "Lights", {"position": fmt(pos), "light_color": f"Color({c[0]}, {c[1]}, {c[2]}, 1)",
                                                   "light_energy": e, "omni_range": r, "shadow_enabled": "true"})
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
    for x in range(-40, 49, 3):
        ring += [(x, 20.0), (x, -136.0)]
    for z in range(-136, 21, 3):
        ring += [(-40.0, z), (48.0, z)]
    for i, (x, z) in enumerate(ring):
        for row in range(2):
            path = f"assets/models/bamboo_clump_{1 + (i + row) % 3}.glb"
            s.pack(path)
            off = 3.0 * row
            px = x + rnd.uniform(-1, 1) + (off if x >= 48 else -off if x <= -40 else 0)
            pz = z + rnd.uniform(-1, 1) + (off if z >= 20 else -off if z <= -136 else 0)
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
