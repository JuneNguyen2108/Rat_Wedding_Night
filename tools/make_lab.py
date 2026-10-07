"""Writes godot/scenes/lab/look_test.tscn (milestone M1 look test). Positions here are GODOT coordinates (x, y up, z).

    python tools/make_lab.py
"""
import math
import random

from make_scenes import Scene, fmt, look

CC0M = "assets/cc0/models/{0}/{0}_1k.gltf"

# name, model (cc0 id or "proto:<glb>"), position, yaw degrees, scale, extra rotation (x, z degrees)
PROPS = [
    ("Mousetrap", "mousetrap", (0.6, 0.03, 0.5), 30, 1.0),
    ("Basket", "wicker_basket_01", (-1.5, 0.03, 0.15), 0, 1.0),
    ("Bucket", "wooden_bucket_01", (1.7, 0.03, -1.15), 20, 1.0),
    ("PotA", "ceramic_pot", (3.25, 0.0, 1.7), 0, 0.85),
    ("PotB", "ceramic_pot", (3.3, 0.0, 0.85), 70, 0.7),
    ("Planter", "planter_pot_clay", (1.35, 0.25, -2.75), 0, 1.0),
    ("Crate", "wooden_crate_01", (-2.55, 0.0, -1.35), 15, 1.0),
    ("Rocks", "rock_moss_set_01", (1.6, 0.0, 3.6), 40, 0.45),
    ("Stump", "tree_stump_01", (-2.7, 0.0, 2.5), 0, 0.7),
    ("Broom", "wooden_broom", (-1.75, 0.25, -2.48), 90, 1.0),
    ("Stool", "chinese_stool", (-1.0, 0.25, -3.5), 10, 1.0),
    ("Rat", "street_rat", (0.12, 0.12, -2.28), 200, 1.0),
    ("Fern1", "fern_02", (3.45, 0.0, -0.3), 0, 0.8),
    ("Fern2", "fern_02", (-3.0, 0.0, -2.0), 120, 0.7),
    ("Shrub", "shrub_01", (-3.5, 0.0, 0.8), 60, 0.6),
    ("Jar", "proto:jar_large", (-2.75, 0.25, -4.1), 0, 1.0),
    ("Lantern", "proto:lantern_hanging", (0.0, 2.62, -2.6), 0, 1.0),
    ("Lantern2", "proto:lantern_hanging", (-2.0, 2.62, -2.6), 0, 1.0),
    ("OilLamp", "proto:oil_lamp", (0.95, 0.25, -4.3), 0, 1.0),
    ("Haystack", "proto:haystack", (-2.4, 0.0, 3.6), 30, 0.8),
    ("Well", "proto:well", (6.2, 0.0, 1.5), 0, 1.0),
]
BACKDROP = [  # bamboo and banana around the yard (outside the fence / behind the house)
    ("bamboo_clump_a", (5.6, 3.8)), ("bamboo_clump_b", (5.4, -1.8)), ("bamboo_clump_a", (4.9, -4.6)),
    ("bamboo_clump_b", (-4.9, -5.6)), ("bamboo_clump_a", (-1.5, -6.4)), ("bamboo_clump_b", (2.6, -6.6)),
    ("bamboo_clump_a", (-5.6, 3.2)), ("bamboo_clump_b", (-1.0, 6.4)), ("bamboo_clump_a", (3.4, 6.8)),
    ("banana_plant", (-4.3, -0.8)), ("banana_plant", (4.8, 1.0)), ("banana_plant", (-3.8, 4.9)),
]
LIGHTS = [  # name, position, colour, energy, range, shadow priority
    ("LanternLight", (0.0, 2.2, -2.6), (1.0, 0.45, 0.18), 3.0, 6.5, 2),
    ("LanternLight2", (-2.0, 2.2, -2.6), (1.0, 0.45, 0.18), 2.0, 5.5, 1),
    ("LampLight", (0.95, 0.43, -4.3), (1.0, 0.6, 0.25), 0.7, 2.4, 0),
]
CAMERAS = {  # name: (position, target, fov)
    "Wide": ((2.7, 1.5, 4.3), (-0.4, 0.6, -2.4), 60),
    "Mouse": ((0.78, 0.10, 0.85), (-0.1, 0.3, -2.4), 78),
    "Fence": ((3.35, 0.07, -0.9), (3.5, 0.15, 1.6), 78),
}


def grass(rnd):
    """Grass clumps along the walls, fence and the edges of the paving."""
    spots = []
    for _ in range(60):
        side = rnd.choice(["fence", "front", "left", "edge"])
        if side == "fence":
            p = (rnd.uniform(3.2, 3.7), rnd.uniform(-2.0, 3.6))
        elif side == "front":
            p = (rnd.uniform(-3.5, 3.5), rnd.uniform(2.5, 4.2))
        elif side == "left":
            p = (rnd.uniform(-4.0, -2.2), rnd.uniform(-2.2, 2.0))
        else:
            p = (rnd.choice([-2.05, 2.65]) + rnd.uniform(-0.15, 0.15), rnd.uniform(-0.4, 2.2))
        spots.append(p)
    return spots


def main():
    rnd = random.Random(5)
    s = Scene()
    s.node("LookTest", "Node3D", None, {"script": f'ExtResource("{s.script("scripts/lab/look_test.gd")}")'})
    s.node("SkyRig", "Node3D", ".", {"script": f'ExtResource("{s.script("scripts/world/sky_rig.gd")}")'})
    s.pack("assets/models/lab_yard_corner.glb")
    s.node("YardCorner", None, ".", {}, instance="assets/models/lab_yard_corner.glb")
    s.node("Props", "Node3D", ".")
    for name, mid, pos, yaw, sc in PROPS:
        path = f"assets/models/{mid[6:]}.glb" if mid.startswith("proto:") else CC0M.format(mid)
        s.pack(path)
        props = {"position": fmt(pos), "rotation": fmt((0, math.radians(yaw), 0))}
        if sc != 1.0:
            props["scale"] = fmt((sc, sc, sc))
        s.node(name, None, "Props", props, instance=path)
    s.node("Grass", "Node3D", ".")
    gpath = CC0M.format("grass_medium_01")
    s.pack(gpath)
    for i, (x, z) in enumerate(grass(rnd)):
        sc = rnd.uniform(1.0, 2.2)
        s.node(f"Grass{i}", None, "Grass", {"position": fmt((x, 0.0, z)), "rotation": fmt((0, rnd.uniform(0, 6.28), 0)),
                                             "scale": fmt((sc, sc, sc))}, instance=gpath)
    s.node("Backdrop", "Node3D", ".")
    for i, (glb, (x, z)) in enumerate(BACKDROP):
        path = f"assets/models/{glb}.glb"
        s.pack(path)
        sc = rnd.uniform(0.9, 1.3)
        s.node(f"Plant{i}", None, "Backdrop", {"position": fmt((x, 0.0, z)), "rotation": fmt((0, rnd.uniform(0, 6.28), 0)),
                                                "scale": fmt((sc, sc, sc))}, instance=path)
    s.node("Lights", "Node3D", ".")
    for name, pos, c, e, r, prio in LIGHTS:
        s.node(name, "OmniLight3D", "Lights", {"position": fmt(pos), "light_color": f"Color({c[0]}, {c[1]}, {c[2]}, 1)",
                                                "light_energy": e, "omni_range": r, "omni_attenuation": 1.0,
                                                "shadow_enabled": "true", "metadata/priority": prio})
    s.node("Cameras", "Node3D", ".")
    for name, (cam, target, fov) in CAMERAS.items():
        pitch, yaw = look(cam, target)
        s.node(name, "Camera3D", "Cameras", {"position": fmt(cam), "rotation": fmt((pitch, yaw, 0)), "fov": fov,
                                             "near": 0.004 if cam[1] < 0.2 else 0.02})
    text = s.text()
    # light nodes join the "shadow_light" group (Quality decides which ones cast shadows)
    for name, *_ in LIGHTS:
        text = text.replace(f'[node name="{name}" type="OmniLight3D" parent="Lights"]',
                            f'[node name="{name}" type="OmniLight3D" parent="Lights" groups=["shadow_light"]]')
    import os
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "scenes", "lab", "look_test.tscn")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "w", encoding="utf-8", newline="\n").write(text)
    print("scenes/lab/look_test.tscn")


if __name__ == "__main__":
    main()
