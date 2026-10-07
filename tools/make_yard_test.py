"""Writes the cat scene and the M3 test yard (enemies, hazards). GODOT coordinates (x, y up, z).

    python tools/make_yard_test.py
"""
import math

from make_scenes import Scene, fmt, look

CC0M = "assets/cc0/models/{0}/{0}_1k.gltf"
MAT = "assets/cc0/materials/{0}.tres"

CATS = [  # name, start (0 patrol, 1 guard, 2 sleep), fur, position, yaw deg, min_level, patrol points [(pos, sheltered)]
    ("PatrolCat", 0, (1.0, 0.55, 0.22), (-1.5, 0.0, 1.0), 90, 0,
     [((-1.5, 0.0, 1.0), False), ((1.5, 0.0, 1.0), False), ((1.5, 0.0, -1.5), False), ((-1.5, 0.0, -1.5), False),
      ((0.6, 0.25, -3.4), True), ((-0.8, 0.25, -3.6), True)]),
    ("SleepCat", 2, (0.45, 0.47, 0.52), (-2.2, 0.25, -3.9), 30, 0, []),
    ("GuardCat", 1, (0.16, 0.15, 0.17), (2.6, 0.0, -1.9), 200, 2, []),
]
BOXES = [  # name (surface word inside), size, centre, material id
    ("Crate_wood", (0.6, 0.4, 0.4), (0.8, 0.2, 2.2), "weathered_planks"),
]
HIDES = [("GrassHide", (-2.6, 0.06, 1.2), (0.9, 0.12, 0.9))]


def cat_scene():
    s = Scene()
    s.node("Cat", "CharacterBody3D", None, {"script": f'ExtResource("{s.script("scripts/enemies/cat.gd")}")'})
    s.pack("assets/models/cat.glb")
    s.node("Model", None, ".", {}, instance="assets/models/cat.glb")
    return s.save("scenes/enemies/cat.tscn")


def yard_scene():
    s = Scene()
    s.node("TestYard", "Node3D", None, {"script": f'ExtResource("{s.script("scripts/lab/test_yard.gd")}")'})
    s.node("SkyRig", "Node3D", ".", {"script": f'ExtResource("{s.script("scripts/world/sky_rig.gd")}")'})
    s.pack("assets/models/lab_yard_corner.glb")
    s.node("YardCorner", None, ".", {}, instance="assets/models/lab_yard_corner.glb")
    for name, size, pos, mid in BOXES:
        s.sub("BoxShape3D", f"{name}Shape", {"size": fmt(size)})
        s.sub("BoxMesh", f"{name}Mesh", {"size": fmt(size), "material": f'ExtResource("{s.texture(MAT.format(mid))}")'})
        s.node(name, "StaticBody3D", ".", {"position": fmt(pos)})
        s.node("Shape", "CollisionShape3D", name, {"shape": f'SubResource("{name}Shape")'})
        s.node("Mesh", "MeshInstance3D", name, {"mesh": f'SubResource("{name}Mesh")'})
    s.node("Nav", "NavigationRegion3D", ".", {"script": f'ExtResource("{s.script("scripts/world/nav_bake.gd")}")'})
    s.node("Zones", "Node3D", ".")
    tufts = [f"assets/models/grass_tuft_{c}.glb" for c in "abc"]      # single clumps (the Poly Haven grass is a whole field)
    for t in tufts:
        s.pack(t)
    for name, pos, size in HIDES:
        s.sub("BoxShape3D", f"{name}Shape", {"size": fmt(size)})
        s.node(name, "Area3D", "Zones", {"position": fmt(pos), "script": f'ExtResource("{s.script("scripts/world/hide_zone.gd")}")'})
        s.node("Shape", "CollisionShape3D", f"Zones/{name}", {"shape": f'SubResource("{name}Shape")'})
        for i in range(9):
            gx, gz = pos[0] - 0.3 + (i % 3) * 0.3, pos[2] - 0.3 + (i // 3) * 0.3
            s.node(f"{name}Grass{i}", None, "Zones", {"position": fmt((gx, 0.0, gz)), "rotation": fmt((0, i * 0.9, 0)),
                                                       "scale": fmt((1.8, 1.8, 1.8))}, instance=tufts[i % 3])
    s.node("Incense", "Node3D", ".", {"position": fmt((2.8, 0.0, 3.2)),
                                      "script": f'ExtResource("{s.script("scripts/world/safe_zone.gd")}")'})
    s.node("Cats", "Node3D", ".")
    s.pack("scenes/enemies/cat.tscn")
    for name, start, fur, pos, yaw, min_level, points in CATS:
        props = {"position": fmt(pos), "rotation": fmt((0, math.radians(yaw), 0)), "start": start,
                 "fur": f"Color({fur[0]}, {fur[1]}, {fur[2]}, 1)", "min_level": min_level}
        if points:
            props["patrol_path"] = f'NodePath("../{name}Path")'
        s.node(name, None, "Cats", props, instance="scenes/enemies/cat.tscn")
        if points:
            s.node(f"{name}Path", "Node3D", "Cats")
            for i, (p, dry) in enumerate(points):
                pp = {"position": fmt(p)}
                if dry:
                    pp["metadata/sheltered"] = "true"
                s.node(f"P{i}", "Marker3D", f"Cats/{name}Path", pp)
    cam, tgt = (3.2, 2.6, 4.6), (-0.4, 0.1, -0.6)
    pitch, yaw = look(cam, tgt)
    s.node("Overview", "Camera3D", ".", {"position": fmt(cam), "rotation": fmt((pitch, yaw, 0)), "fov": 62})
    s.pack("scenes/player/player.tscn")
    s.node("Player", None, ".", {"position": fmt((0.0, 0.05, 2.6))}, instance="scenes/player/player.tscn")
    return s.save("scenes/lab/test_yard.tscn")


if __name__ == "__main__":
    print(cat_scene())
    print(yard_scene())
