"""Generates the Godot scenes for Chapter 2 from placement tables written in Blender house-local coordinates.

    python tools/make_scenes.py

Blender house-local frame: origin = centre of the FRONT edge of the house floor, x across, y into the house (the yard is at
negative y), z up.  Blender (x, y, z) -> Godot (x, z, -y).  A Blender yaw (about Z) is the same angle about Godot Y;
a Blender pitch (about X) is the same angle about Godot X.

Outputs (godot/scenes/):
  chapter2_house.tscn        house shell + static furniture + lights (no physics props)
  chapter2_level.tscn        the whole level: sky/moon, ground, yard, plants, house, and every loose PHYSICAL prop
  chapter2_play.tscn         level + the mouse player  (project main scene: F5)
  chapter2_walkthrough.tscn  level + free-fly camera
  mouse_player.tscn          the player
  preview/*.tscn             level + fixed cameras (used for screenshots)
"""
import glob
import math
import os
import random

GODOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot"))
FLOOR = 0.25


def v(x, y, z):                         # Blender -> Godot position
    return (x, z, -y)


def gz(x, z, h=0.0):                    # Godot-ish ground coords (x, z) -> Blender house-local (x, y, z)
    return (x, -z, h)


def fmt(t):
    return "Vector3(" + ", ".join((f"{c:.4f}".rstrip("0").rstrip(".") or "0") for c in t) + ")"


class Scene:
    def __init__(self):
        self.scenes, self.scripts, self.textures, self.subs, self.nodes = {}, {}, {}, [], []

    def pack(self, path):
        return self.scenes.setdefault(path, f"{len(self.scenes) + 1}_{os.path.splitext(os.path.basename(path))[0]}")

    def script(self, path):
        return self.scripts.setdefault(path, f"s{len(self.scripts) + 1}")

    def texture(self, path):
        return self.textures.setdefault(path, f"t{len(self.textures) + 1}")

    def sub(self, kind, id_, props):
        self.subs.append((kind, id_, props))

    def node(self, name, type_=None, parent=None, props=None, instance=None):
        self.nodes.append((name, type_, parent, dict(props or {}), instance))

    def text(self):
        out = ["[gd_scene format=3]", ""]
        out += [f'[ext_resource type="PackedScene" path="res://{p}" id="{i}"]' for p, i in self.scenes.items()]
        out += [f'[ext_resource type="Script" path="res://{p}" id="{i}"]' for p, i in self.scripts.items()]
        out += [f'[ext_resource type="Texture2D" path="res://{p}" id="{i}"]' for p, i in self.textures.items()]
        out.append("")
        for kind, id_, props in self.subs:
            out.append(f'[sub_resource type="{kind}" id="{id_}"]')
            out += [f"{k} = {val}" for k, val in props.items()]
            out.append("")
        for name, type_, parent, props, instance in self.nodes:
            head = f'[node name="{name}"'
            if type_:
                head += f' type="{type_}"'
            if parent:
                head += f' parent="{parent}"'
            if instance:
                head += f' instance=ExtResource("{self.scenes[instance]}")'
            out.append(head + "]")
            out += [f"{k} = {val}" for k, val in props.items()]
            out.append("")
        return "\n".join(out)

    def save(self, rel):
        path = os.path.join(GODOT, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(self.text())
        return rel


def xform(pos, rx=0.0, rz=0.0, scale=None):
    p = {"position": fmt(v(*pos))}
    a, b = math.radians(rx), math.radians(rz)
    if a or b:
        p["rotation"] = fmt((a, b, 0.0))
    if scale is not None:
        p["scale"] = fmt(scale if isinstance(scale, tuple) else (scale, scale, scale))
    return p


def model(name):
    return f"assets/models/{name}.glb"


def add(s, parent, name, glb, pos, rx=0, rz=0, scale=None):
    props = xform(pos, rx, rz, scale)
    s.pack(model(glb))
    s.node(name, None, parent, props, instance=model(glb))


# ================================================================== the house (static)
ALT = (0.0, 6.45, FLOOR)
TOP = FLOOR + 1.10
LT = FLOOR + 0.45

HOUSE_STATIC = {
    "Doors": [("DoorMain", "door_main", (0, 0.8, FLOOR), 0, 0),
              ("DoorRight", "door_right", (2.4, 0.8, FLOOR), 0, 0),
              ("DoorLeft", "door_left", (-2.4, 0.8, FLOOR), 0, 0)],
    "Altar": [("AltarTable", "altar_table", ALT, 0, 0)],
    "WallDecor": [("PortraitA", "portrait_a", (-0.45, 7.0375, 1.84), 0, 0),
                  ("PortraitB", "portrait_b", (0.45, 7.0375, 1.84), 0, 0),
                  ("SignPhuc", "sign_phuc", (0.0, 7.03, 2.3), 0, 0),
                  ("CoupletLeft", "couplet_left", (-1.35, 7.0375, 0.7), 0, 0),
                  ("CoupletRight", "couplet_right", (1.35, 7.0375, 0.7), 0, 0)],
    "Furniture": [("LowTable", "low_table", (0.0, 4.9, FLOOR), 0, 0),
                  ("ChairLeft", "chair", (-1.25, 4.9, FLOOR), 0, 90),
                  ("ChairRight", "chair", (1.25, 4.9, FLOOR), 0, -90),
                  ("PlankRamp", "plank", (-0.25, 3.9688, 0.457), 26.1, 0),
                  ("Broom", "broom", (0.4, 5.38, LT), -49.5, 0),
                  ("PlankBed", "plank_bed", (-3.5, 5.4, FLOOR), 0, 0),
                  ("Wardrobe", "wardrobe", (-4.72, 2.0, FLOOR), 0, 90),
                  ("RiceSack1", "rice_sack", (3.6, 5.7, FLOOR), 0, 0),
                  ("RiceSack2", "rice_sack", (4.1, 5.5, FLOOR), 0, 40),
                  ("RiceSack3", "rice_sack", (3.85, 6.2, FLOOR), 0, 100)],
    "Lanterns": [("LanternCentre", "lantern_hanging", (0.0, 2.0, 2.665), 0, 0),
                 ("LanternLeft", "lantern_hanging", (-3.6, 2.0, 2.665), 0, 0),
                 ("LanternRight", "lantern_hanging", (3.6, 2.0, 2.665), 0, 0)],
}
LIGHTS = [  # name, position, colour, energy, range, shadow
    ("CandleLightL", (-0.68, 6.57, TOP + 0.42), (1.0, 0.6, 0.25), 1.4, 3.8, True),
    ("CandleLightR", (0.68, 6.57, TOP + 0.42), (1.0, 0.6, 0.25), 1.4, 3.8, True),
    ("LanternLightCentre", (0.0, 2.0, 2.2), (1.0, 0.42, 0.16), 0.9, 3.6, False),
    ("LanternLightLeft", (-3.6, 2.0, 2.2), (1.0, 0.42, 0.16), 0.9, 3.6, False),
    ("LanternLightRight", (3.6, 2.0, 2.2), (1.0, 0.42, 0.16), 0.9, 3.6, False),
]


def build_house_scene():
    s = Scene()
    s.node("Chapter2House", "Node3D")
    add(s, ".", "House", "house_ch2", (0, 0, 0))
    for group, items in HOUSE_STATIC.items():
        s.node(group, "Node3D", ".")
        for name, glb, pos, rx, rz in items:
            add(s, group, name, glb, pos, rx, rz)
    s.node("Lights", "Node3D", ".")
    for name, pos, c, e, r, sh in LIGHTS:
        p = xform(pos)
        p.update({"light_color": f"Color({c[0]}, {c[1]}, {c[2]}, 1)", "light_energy": e, "omni_range": r})
        if sh:
            p["shadow_enabled"] = "true"
        s.node(name, "OmniLight3D", "Lights", p)
    return s.save("scenes/chapter2_house.tscn")


# ================================================================== physical props: (mass kg, sound kind)
DYN = {
    "incense_bowl": (0.9, "clack"), "ancestor_tablet": (0.25, "wood"), "candlestick": (0.4, "clack"),
    "fruit_tray": (0.4, "clack"), "orange": (0.17, "soft"), "plate": (0.5, "clack"), "chicken_boiled": (1.0, "soft"),
    "teapot": (0.55, "clack"), "tea_cup": (0.08, "clack"),
    "pebble_a": (0.09, "clack"), "pebble_b": (0.04, "clack"), "pebble_c": (0.17, "clack"),
    "sandal": (0.12, "soft"), "clay_bowl": (0.22, "clack"), "bucket": (0.6, "wood"), "egg": (0.06, "soft"),
}

ALTAR_PROPS = [  # name, glb, position, yaw
    ("IncenseBowl", "incense_bowl", (0.0, 6.43, TOP), 0),
    ("AncestorTablet", "ancestor_tablet", (0.0, 6.62, TOP), 0),
    ("CandlestickL", "candlestick", (-0.68, 6.57, TOP), 0),
    ("CandlestickR", "candlestick", (0.68, 6.57, TOP), 0),
    ("FruitTray", "fruit_tray", (-0.38, 6.40, TOP), 0),
    ("Orange1", "orange", (-0.308, 6.40, TOP + 0.075), 0),
    ("Orange2", "orange", (-0.452, 6.40, TOP + 0.075), 40),
    ("Orange3", "orange", (-0.38, 6.472, TOP + 0.075), 80),
    ("Orange4", "orange", (-0.38, 6.328, TOP + 0.075), 120),
    ("Orange5", "orange", (-0.38, 6.40, TOP + 0.077), 20),
    ("Plate", "plate", (0.34, 6.40, TOP), 0),
    ("ChickenBoiled", "chicken_boiled", (0.34, 6.40, TOP + 0.021), 0),
    ("Teapot", "teapot", (-0.15, 4.88, LT), 20),
    ("TeaCup1", "tea_cup", (0.35, 4.8, LT), 0),
    ("TeaCup2", "tea_cup", (0.45, 5.0, LT), 0),
    ("TeaCup3", "tea_cup", (0.25, 5.05, LT), 0),
]


def yard_static(rnd):
    """(name, glb, blender pos, pitch, yaw, scale)."""
    items = [
        ("YardGround", "yard_ground", (0, -3.7, -0.2), 0, 0, None),
        ("WallLeft", "wall_side", gz(-5.2, 3.8), 0, 90, None),
        ("WallRight", "wall_side", gz(5.2, 3.8), 0, 90, None),
        ("WallFrontA", "wall_front_a", gz(-4.625, 7.4), 0, 0, None),
        ("WallFrontB", "wall_front_b", gz(0.825, 7.4), 0, 0, None),
        ("WallDrainLintel", "wall_drain_lintel", gz(-3.8, 7.4), 0, 0, None),
        ("DrainTunnel", "drain_tunnel", gz(-3.8, 7.4), 0, 0, None),
        ("Well", "well", gz(3.0, 5.0), 0, 0, None),
        ("JarLarge1", "jar_large", gz(-4.6, 5.8), 0, 0, None),
        ("JarMedium1", "jar_medium", gz(-4.65, 5.05), 0, 0, None),
        ("JarLarge2", "jar_large", gz(-4.25, 4.2), 0, 0, None),
        ("JarMedium2", "jar_medium", gz(-3.85, 6.1), 0, 0, None),
        ("Haystack", "haystack", gz(-2.6, 3.6), 0, 0, None),
        ("ChickenCoop", "chicken_coop", gz(3.75, 1.9), 0, 0, None),
        ("TileRamp", "tile_ramp", (-3.3, -0.503, 0.0959), 13.77, 0, None),
        ("WoodRamp", "wood_ramp", (3.0, -0.504, 0.1007), 13.77, 0, None),
    ]
    # flagstone path from the drain to the veranda, plus a few strays
    pts = [(-3.8, 6.9), (-3.7, 6.2), (-3.55, 5.5), (-3.65, 4.7), (-3.5, 3.9), (-3.4, 3.1), (-3.45, 2.3), (-3.3, 1.6),
           (-2.0, 6.5), (-1.2, 5.6), (0.8, 6.2), (1.5, 5.0), (2.0, 3.5)]
    for i, (x, z) in enumerate(pts):
        items.append((f"Flagstone{i + 1}", "flagstone_a" if i % 2 else "flagstone_b", gz(x + rnd.uniform(-0.06, 0.06), z, -0.004), 0, rnd.randint(0, 180), None))
    return items


def plants(rnd):
    """Grass tufts (inside/along the fence), banana plants and bamboo clumps (outside). No collision."""
    items = []
    patches = [(-4.7, 2.0, 0.35, 0.8, 10), (4.7, 6.0, 0.35, 0.7, 8), (-3.0, 6.6, 0.45, 0.3, 8), (0.6, 3.8, 0.3, 0.3, 5),
               (-1.0, 6.95, 1.2, 0.15, 10), (4.9, 3.4, 0.15, 1.1, 8), (-4.95, 4.0, 0.15, 1.9, 10), (0.0, 0.9, 2.5, 0.25, 7),
               (-2.0, 1.2, 0.5, 0.3, 4), (-3.8, 8.6, 0.5, 0.6, 7), (-7.5, 4.0, 1.5, 3.0, 22), (7.5, 4.0, 1.5, 3.0, 22),
               (0.0, 9.5, 5.0, 1.2, 26)]
    n = 0
    for cx, cz, hx, hz, count in patches:
        for _ in range(count):
            n += 1
            glb = rnd.choice(["grass_tuft_a", "grass_tuft_b", "grass_tuft_c"])
            items.append((f"Grass{n}", glb, gz(cx + rnd.uniform(-hx, hx), cz + rnd.uniform(-hz, hz)), 0, rnd.randint(0, 359),
                          rnd.uniform(0.8, 1.25)))
    for i, (x, z) in enumerate([(-6.4, 2.4), (6.5, 5.2), (-6.6, 6.3), (6.2, 0.8), (-7.2, -2.5)]):
        items.append((f"Banana{i + 1}", "banana_plant", gz(x, z), 0, rnd.randint(0, 359), rnd.uniform(0.9, 1.15)))
    for i, (x, z) in enumerate([(-9, 10), (-5.5, 11.5), (-1, 12.5), (4, 11), (8.5, 11.5), (11, 6.5), (-11, 6), (-10.5, 1.5),
                                (10.5, 0.5), (-8.5, -6), (9, -5), (0, -11), (-4.5, -10), (5, -10.5), (13, 12), (-13, 11)]):
        items.append((f"Bamboo{i + 1}", "bamboo_clump_a" if i % 2 else "bamboo_clump_b", gz(x, z), 0, rnd.randint(0, 359), rnd.uniform(0.85, 1.2)))
    return items


YARD_PROPS = [  # name, glb, blender pos, yaw
    ("PebbleA1", "pebble_a", gz(-2.2, 6.0, 0.001), 0), ("PebbleB1", "pebble_b", gz(1.2, 4.6, 0.001), 30),
    ("PebbleC1", "pebble_c", gz(-0.6, 1.8, 0.001), 60), ("PebbleA2", "pebble_a", gz(2.2, 1.0, 0.001), 90),
    ("PebbleB2", "pebble_b", gz(-4.0, 3.2, 0.001), 120), ("PebbleA3", "pebble_a", gz(-3.9, 6.9, 0.001), 10),
    ("PebbleB3", "pebble_b", gz(-3.7, 6.7, 0.001), 20), ("PebbleC2", "pebble_c", gz(0.4, 6.6, 0.001), 40),
    ("PebbleB4", "pebble_b", gz(1.9, 2.4, 0.001), 70), ("PebbleA4", "pebble_a", gz(3.6, 3.7, 0.001), 150),
    ("PebbleB5", "pebble_b", gz(-1.4, 3.1, 0.001), 5),
    ("Sandal1", "sandal", gz(0.9, 0.3, 0.001), 15), ("Sandal2", "sandal", gz(1.05, 0.25, 0.001), 160),
    ("Sandal3", "sandal", gz(-1.6, 0.35, 0.001), -20),
    ("ClayBowl1", "clay_bowl", gz(2.2, 5.9, 0.001), 0), ("ClayBowl2", "clay_bowl", gz(-1.3, 2.4, 0.001), 40),
    ("Bucket", "bucket", gz(3.7, 4.3, 0.001), 30),
    ("Egg1", "egg", gz(3.40, 1.62, 0.134), 0, 90), ("Egg2", "egg", gz(3.55, 1.78, 0.134), 90, 90),
]


def add_dynamic(s, group, name, glb, pos, yaw, pitch=0):
    mass, kind = DYN[glb]
    props = xform(pos, pitch, yaw)
    props.update({"script": f'ExtResource("{s.script("scripts/prop_body.gd")}")', "prop_mass": mass, "kind": f'"{kind}"'})
    s.node(name, "RigidBody3D", group, props)
    s.pack(model(glb))
    s.node("Model", None, f"{group}/{name}", {}, instance=model(glb))


def sky_and_ground(s, ambient=0.8):
    s.sub("ProceduralSkyMaterial", "SkyMat", {
        "sky_top_color": "Color(0.012, 0.02, 0.06, 1)", "sky_horizon_color": "Color(0.06, 0.08, 0.15, 1)",
        "sky_curve": 0.18, "ground_horizon_color": "Color(0.05, 0.06, 0.1, 1)", "ground_bottom_color": "Color(0.02, 0.02, 0.03, 1)",
        "sky_energy_multiplier": 0.9})
    s.sub("Sky", "SkyRes", {"sky_material": 'SubResource("SkyMat")'})
    s.sub("Environment", "Env", {
        "background_mode": 2, "sky": 'SubResource("SkyRes")', "ambient_light_source": 2,
        "ambient_light_color": "Color(0.3, 0.36, 0.52, 1)", "ambient_light_energy": ambient, "tonemap_mode": 3,
        "glow_enabled": "true", "glow_intensity": 0.5, "fog_enabled": "true",
        "fog_light_color": "Color(0.05, 0.07, 0.12, 1)", "fog_density": 0.004})
    s.sub("StandardMaterial3D", "GroundMat", {"albedo_texture": f'ExtResource("{s.texture("assets/textures/dirt_grass.png")}")',
                                              "roughness": 1.0, "uv1_scale": "Vector3(60, 60, 1)"})
    s.sub("PlaneMesh", "GroundMesh", {"material": 'SubResource("GroundMat")', "size": "Vector2(120, 120)"})
    s.sub("BoxShape3D", "GroundShape", {"size": "Vector3(120, 0.2, 120)"})
    s.sub("StandardMaterial3D", "MoonMat", {"shading_mode": 0, "albedo_color": "Color(0.92, 0.95, 1, 1)", "disable_fog": "true"})
    s.sub("SphereMesh", "MoonMesh", {"radius": 3.4, "height": 6.8, "material": 'SubResource("MoonMat")'})
    s.node("WorldEnvironment", "WorldEnvironment", ".", {"environment": 'SubResource("Env")'})
    s.node("Moonlight", "DirectionalLight3D", ".", {"rotation": fmt((math.radians(-48), math.radians(35), 0)),
                                                    "light_color": "Color(0.62, 0.72, 1, 1)", "light_energy": 1.0,
                                                    "shadow_enabled": "true", "directional_shadow_mode": 0, "directional_shadow_max_distance": 32.0})
    s.node("Moon", "MeshInstance3D", ".", {"position": fmt((38, 74, 55)), "mesh": 'SubResource("MoonMesh")'})
    s.node("Ground", "StaticBody3D", ".", {"position": fmt((0, 0, 0))})
    s.node("Collision", "CollisionShape3D", "Ground", {"position": fmt((0, -0.1, 0)), "shape": 'SubResource("GroundShape")'})
    s.node("Surface", "MeshInstance3D", "Ground", {"position": fmt((0, -0.012, 0)), "mesh": 'SubResource("GroundMesh")'})


def build_level_scene():
    rnd = random.Random(2)
    s = Scene()
    s.node("Chapter2Level", "Node3D")
    sky_and_ground(s)
    s.pack("scenes/chapter2_house.tscn")
    s.node("House", None, ".", {}, instance="scenes/chapter2_house.tscn")
    s.node("Yard", "Node3D", ".")
    for name, glb, pos, rx, rz, sc in yard_static(rnd):
        add(s, "Yard", name, glb, pos, rx, rz, sc)
    s.node("Plants", "Node3D", ".")
    for name, glb, pos, rx, rz, sc in plants(rnd):
        add(s, "Plants", name, glb, pos, rx, rz, sc)
    s.node("Props", "Node3D", ".")
    for item in ALTAR_PROPS + YARD_PROPS:
        add_dynamic(s, "Props", *item)
    s.node("SpawnPoint", "Marker3D", ".", {"position": fmt((-3.8, 0.002, 8.0))})
    return s.save("scenes/chapter2_level.tscn")


def build_player_scene():
    s = Scene()
    s.script("scripts/mouse_player.gd")
    s.sub("CapsuleShape3D", "MouseCapsule", {"radius": 0.016, "height": 0.06})
    s.node("MousePlayer", "CharacterBody3D", None, {"script": 'ExtResource("s1")'})
    s.node("CollisionShape3D", "CollisionShape3D", ".", {"position": fmt((0, 0.03, 0)), "shape": 'SubResource("MouseCapsule")'})
    s.node("Camera3D", "Camera3D", ".", {"position": fmt((0, 0.07, 0)), "current": "true"})
    return s.save("scenes/mouse_player.tscn")


def look(cam, target):
    fx, fy, fz = target[0] - cam[0], target[1] - cam[1], target[2] - cam[2]
    return math.asin(fy / math.sqrt(fx * fx + fy * fy + fz * fz)), math.atan2(-fx, -fz)


def wrapper(rel, cam=None, target=None, fov=65.0, free_cam=False, player=False):
    s = Scene()
    s.node("Root", "Node3D")
    s.pack("scenes/chapter2_level.tscn")
    s.node("Chapter2Level", None, ".", {}, instance="scenes/chapter2_level.tscn")
    if player:
        s.pack("scenes/mouse_player.tscn")
        s.node("MousePlayer", None, ".", {"position": fmt((-3.8, 0.002, 8.0))}, instance="scenes/mouse_player.tscn")
    else:
        pitch, yaw = look(cam, target)
        props = {"position": fmt(cam), "rotation": fmt((pitch, yaw, 0)), "fov": fov, "current": "true", "near": 0.01}
        if free_cam:
            props["script"] = f'ExtResource("{s.script("scripts/free_cam.gd")}")'
        s.node("Camera3D", "Camera3D", ".", props)
    return s.save(rel)


VIEWS = {
    "yard_wide":   ((0, 3.6, 13.5), (0, 0.4, 3.5), 62),
    "house_front": ((9, 3.4, 6.5), (0, 1.5, -1), 62),
    "yard_well":   ((1.3, 0.55, 6.5), (3.0, 0.45, 5.0), 62),
    "yard_coop":   ((2.3, 0.45, 4.1), (3.75, 0.3, 1.9), 62),
    "mouse_start": ((-3.8, 0.07, 8.3), (-3.8, 0.06, 6.0), 80),
    "mouse_yard":  ((-3.4, 0.07, 6.9), (-1.0, 0.25, 2.6), 80),
    "mouse_ramp":  ((-3.3, 0.07, 2.4), (-3.3, 0.3, -0.5), 75),
    "veranda_front": ((0, 1.7, 5.2), (0, 1.5, 0), 60),
    "ramp_close":  ((-2.6, 0.45, 1.6), (-3.3, 0.1, 0.5), 60),
    "int_altar":   ((0, 1.3, -1.4), (0, 1.15, -6.5), 72),
    "int_altar_close": ((0.2, 1.05, -4.7), (0, 1.5, -6.5), 55),
    "int_table":   ((0, 1.45, -2.4), (0, 0.55, -4.9), 70),
    "int_left":    ((-2.3, 1.6, -1.2), (-3.5, 0.3, -5.4), 82),
    "int_right":   ((2.3, 1.6, -1.2), (3.9, 0.3, -5.7), 82),
}


def main():
    print(build_house_scene())
    print(build_level_scene())
    print(build_player_scene())
    print(wrapper("scenes/chapter2_play.tscn", player=True))
    print(wrapper("scenes/chapter2_walkthrough.tscn", (-2.5, 1.7, 11.5), (0, 1.0, 3.0), 70, free_cam=True))
    for old in glob.glob(os.path.join(GODOT, "scenes", "preview", "*.tscn")):
        os.remove(old)
    for name, (cam, target, fov) in VIEWS.items():
        wrapper(f"scenes/preview/{name}.tscn", cam, target, fov)
    print(f"{len(VIEWS)} preview scenes")


if __name__ == "__main__":
    main()
