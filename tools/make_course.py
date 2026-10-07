"""Writes the player scene and the M2 test course. Positions are GODOT coordinates (x, y up, z; the lane runs to -z).

    python tools/make_course.py
"""
import os

from make_scenes import Scene, fmt

GODOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot"))
CC0M = "assets/cc0/models/{0}/{0}_1k.gltf"
START = (0.0, 0.01, 0.4)

# Area3D zones: name, script, centre, box size, extra properties
ZONES = [
    ("Pool", "scripts/world/water_volume.gd", (0.0, -0.08, -7.7), (1.14, 0.14, 1.34), {}),
    ("Puddle", "scripts/world/water_volume.gd", (0.9, 0.005, -6.2), (0.5, 0.012, 0.5), {}),
    ("GrassHide", "scripts/world/hide_zone.gd", (-0.6, 0.06, -10.9), (0.8, 0.12, 0.8), {}),
    ("BasketHide", "scripts/world/hide_zone.gd", (0.6, 0.08, -10.9), (0.4, 0.16, 0.4), {"needs_crouch": "false"}),
    ("Checkpoint", "scripts/world/checkpoint.gd", (0.0, 0.1, -12.1), (2.8, 0.2, 0.2), {"id": '"course_end"'}),
    ("Crumbs", "scripts/world/food.gd", (-0.4, 0.02, -12.6), (0.06, 0.04, 0.06), {"heal": 30.0}),
    ("Exit", "scripts/world/level_exit.gd", (0.0, 0.1, -14.8), (2.8, 0.2, 0.3), {}),
]
PROPS = [  # name, glb, position, yaw, script props
    ("Pebble", "pebble_b", (0.0, 0.002, -8.7), 0, {"prop_mass": 0.04, "kind": '"clack"', "carryable": "true"}),
    ("HeavyOnTile", "chicken_boiled", (-0.5, 0.012, -9.15), 0, {"prop_mass": 1.0, "kind": '"soft"', "draggable": "true"}),
    ("HeavyOnMat", "chicken_boiled", (0.5, 0.012, -9.15), 0, {"prop_mass": 1.0, "kind": '"soft"', "draggable": "true"}),
]
STATIC = [  # name, model path, position, yaw, scale
    ("Basket", "assets/models/basket_upturned.glb", (0.6, 0.0, -10.9), 0, 1.0),
    ("Lamp", "assets/models/oil_lamp.glb", (0.0, 0.0, -11.8), 0, 1.0),
] + [(f"Grass{i}", CC0M.format("grass_medium_01"), (-0.9 + (i % 4) * 0.2, 0.0, -10.6 - (i // 4) * 0.2), i * 47, 1.4)
     for i in range(12)]
LIGHTS = [("LampLight", (0.0, 0.18, -11.8), (1.0, 0.6, 0.25), 1.5, 1.4)]
WATER_PLANES = [("PoolSurface", (0.0, -0.012, -7.7), (1.14, 1.34)), ("PuddleSurface", (0.9, 0.011, -6.2), (0.5, 0.5))]


def player_scene():
    s = Scene()
    s.node("Player", "CharacterBody3D", None, {"script": f'ExtResource("{s.script("scripts/player/player.gd")}")'})
    return s.save("scenes/player/player.tscn")


def course_scene():
    s = Scene()
    s.node("TestCourse", "Node3D", None, {"script": f'ExtResource("{s.script("scripts/lab/test_course.gd")}")'})
    s.node("SkyRig", "Node3D", ".", {"script": f'ExtResource("{s.script("scripts/world/sky_rig.gd")}")'})
    s.pack("assets/models/lab_course.glb")
    s.node("Course", None, ".", {}, instance="assets/models/lab_course.glb")
    s.sub("StandardMaterial3D", "WaterMat", {"transparency": 1, "albedo_color": "Color(0.04, 0.06, 0.07, 0.82)",
                                             "roughness": 0.04, "metallic_specular": 0.9})
    for name, pos, (w, d) in WATER_PLANES:
        s.sub("PlaneMesh", f"{name}Mesh", {"size": f"Vector2({w}, {d})", "material": 'SubResource("WaterMat")'})
        s.node(name, "MeshInstance3D", ".", {"position": fmt(pos), "mesh": f'SubResource("{name}Mesh")'})
    s.node("Zones", "Node3D", ".")
    for name, script, pos, size, extra in ZONES:
        s.sub("BoxShape3D", f"{name}Shape", {"size": fmt(size)})
        props = {"position": fmt(pos), "script": f'ExtResource("{s.script(script)}")'}
        props.update(extra)
        s.node(name, "Area3D", "Zones", props)
        s.node("Shape", "CollisionShape3D", f"Zones/{name}", {"shape": f'SubResource("{name}Shape")'})
    s.sub("SphereMesh", "RiceMesh", {"radius": 0.004, "height": 0.006})
    for i, off in enumerate([(0, 0, 0), (0.012, 0, 0.008), (-0.01, 0, 0.01)]):
        s.node(f"Rice{i}", "MeshInstance3D", "Zones/Crumbs", {"position": fmt(off), "mesh": 'SubResource("RiceMesh")'})
    s.node("Props", "Node3D", ".")
    for name, glb, pos, yaw, extra in PROPS:
        props = {"position": fmt(pos), "rotation": fmt((0, yaw, 0)), "script": f'ExtResource("{s.script("scripts/prop_body.gd")}")'}
        props.update(extra)
        s.node(name, "RigidBody3D", "Props", props)
        s.pack(f"assets/models/{glb}.glb")
        s.node("Model", None, f"Props/{name}", {}, instance=f"assets/models/{glb}.glb")
    s.node("Static", "Node3D", ".")
    for name, path, pos, yaw, sc in STATIC:
        s.pack(path)
        props = {"position": fmt(pos), "rotation": fmt((0, yaw * 0.01745, 0))}
        if sc != 1.0:
            props["scale"] = fmt((sc, sc, sc))
        s.node(name, None, "Static", props, instance=path)
    for name, pos, c, e, r in LIGHTS:
        s.node(name, "OmniLight3D", ".", {"position": fmt(pos), "light_color": f"Color({c[0]}, {c[1]}, {c[2]}, 1)",
                                          "light_energy": e, "omni_range": r, "shadow_enabled": "true"})
    s.node("Note", "StaticBody3D", ".", {"position": fmt((0.4, 0.001, -13.2)), "rotation": fmt((0, 0.4, 0)),
                                          "script": f'ExtResource("{s.script("scripts/world/note.gd")}")', "id": '"course"'})
    s.pack("scenes/player/player.tscn")
    s.node("Player", None, ".", {"position": fmt(START)}, instance="scenes/player/player.tscn")
    return s.save("scenes/lab/test_course.tscn")


if __name__ == "__main__":
    print(player_scene())
    print(course_scene())
