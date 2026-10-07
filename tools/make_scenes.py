"""Generates the Godot scenes for the Chapter 2 house from a placement table (Blender house-local coordinates).

    python tools/make_scenes.py

Blender (x, y, z)  ->  Godot (x, z, -y).  A Blender rotation about Z (yaw) is the same angle about Godot Y;
a Blender rotation about X (pitch) is the same angle about Godot X.
Outputs: godot/scenes/chapter2_house.tscn and godot/scenes/preview/*.tscn
"""
import math, os

GODOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot")
FLOOR = 0.25


def v(x, y, z):                       # Blender -> Godot position
    return (x, z, -y)


def fmt(t):
    return "Vector3(" + ", ".join(f"{c:.4f}".rstrip("0").rstrip(".") or "0" for c in t) + ")"


class Scene:
    def __init__(self):
        self.ext, self.subs, self.nodes, self.scripts = {}, [], [], {}

    def res(self, path):
        if path not in self.ext:
            self.ext[path] = f"{len(self.ext) + 1}_{os.path.splitext(os.path.basename(path))[0]}"
        return self.ext[path]

    def sub(self, kind, id_, props):
        self.subs.append((kind, id_, props))

    def node(self, name, type_=None, parent=None, props=None, glb=None, scene=None):
        self.nodes.append((name, type_, parent, props or {}, glb, scene))

    def text(self):
        out = ["[gd_scene format=3]", ""]
        for path, id_ in self.ext.items():
            out.append(f'[ext_resource type="PackedScene" path="res://{path}" id="{id_}"]')
        for path, id_ in self.scripts.items():
            out.append(f'[ext_resource type="Script" path="res://{path}" id="{id_}"]')
        out.append("")
        for kind, id_, props in self.subs:
            out.append(f'[sub_resource type="{kind}" id="{id_}"]')
            out += [f"{k} = {val}" for k, val in props.items()]
            out.append("")
        for name, type_, parent, props, glb, scene in self.nodes:
            head = f'[node name="{name}"'
            if type_:
                head += f' type="{type_}"'
            if parent:
                head += f' parent="{parent}"'
            if glb or scene:
                head += f' instance=ExtResource("{self.res(glb or scene)}")'
            out.append(head + "]")
            out += [f"{k} = {val}" for k, val in props.items()]
            out.append("")
        return "\n".join(out)

    def save(self, rel):
        # two-pass: first walk nodes so every ext_resource id exists, then render
        for n in self.nodes:
            if n[4] or n[5]:
                self.res(n[4] or n[5])
        path = os.path.join(GODOT, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(self.text())
        return path


def xform(pos, rot_x=0.0, rot_z=0.0):
    """Properties for a Node3D from Blender-space position + degrees (pitch about X, yaw about Z)."""
    p = {"position": fmt(v(*pos))}
    rx, ry = math.radians(rot_x), math.radians(rot_z)
    if rx or ry:
        p["rotation"] = fmt((rx, ry, 0.0))
    return p


# ------------------------------------------------------------------ the house placement table
# (node name, glb file (without .glb), position (house-local Blender coords), pitch deg, yaw deg)
ALT = (0.0, 6.45, FLOOR)             # altar origin
TOP = FLOOR + 1.10                   # altar top surface
LT = FLOOR + 0.45                    # low-table top surface

PLACE = {
    "House": [("House", "house_ch2", (0, 0, 0), 0, 0)],
    "Doors": [("DoorMain", "door_main", (0, 0.8, FLOOR), 0, 0),
              ("DoorRight", "door_right", (2.4, 0.8, FLOOR), 0, 0),
              ("DoorLeft", "door_left", (-2.4, 0.8, FLOOR), 0, 0)],
    "Altar": [("AltarTable", "altar_table", ALT, 0, 0),
              ("IncenseBowl", "incense_bowl", (0.0, 6.43, TOP), 0, 0),
              ("AncestorTablet", "ancestor_tablet", (0.0, 6.62, TOP), 0, 0),
              ("CandlestickL", "candlestick", (-0.68, 6.57, TOP), 0, 0),
              ("CandlestickR", "candlestick", (0.68, 6.57, TOP), 0, 0),
              ("FruitTray", "fruit_tray", (-0.38, 6.40, TOP), 0, 0),
              ("Orange1", "orange", (-0.312, 6.40, TOP + 0.075), 0, 0),
              ("Orange2", "orange", (-0.448, 6.40, TOP + 0.075), 0, 40),
              ("Orange3", "orange", (-0.38, 6.468, TOP + 0.075), 0, 80),
              ("Orange4", "orange", (-0.38, 6.332, TOP + 0.075), 0, 120),
              ("Orange5", "orange", (-0.38, 6.40, TOP + 0.125), 0, 20),
              ("Plate", "plate", (0.34, 6.40, TOP), 0, 0),
              ("ChickenBoiled", "chicken_boiled", (0.34, 6.40, TOP + 0.021), 0, 0)],
    "WallDecor": [("PortraitA", "portrait_a", (-0.45, 7.0375, 1.84), 0, 0),
                  ("PortraitB", "portrait_b", (0.45, 7.0375, 1.84), 0, 0),
                  ("SignPhuc", "sign_phuc", (0.0, 7.03, 2.3), 0, 0),
                  ("CoupletLeft", "couplet_left", (-1.35, 7.0375, 0.7), 0, 0),
                  ("CoupletRight", "couplet_right", (1.35, 7.0375, 0.7), 0, 0)],
    "Furniture": [("LowTable", "low_table", (0.0, 4.9, FLOOR), 0, 0),
                  ("ChairLeft", "chair", (-1.25, 4.9, FLOOR), 0, 90),
                  ("ChairRight", "chair", (1.25, 4.9, FLOOR), 0, -90),
                  ("Teapot", "teapot", (-0.15, 4.88, LT), 0, 20),
                  ("TeaCup1", "tea_cup", (0.35, 4.8, LT), 0, 0),
                  ("TeaCup2", "tea_cup", (0.45, 5.0, LT), 0, 0),
                  ("TeaCup3", "tea_cup", (0.25, 5.05, LT), 0, 0),
                  ("PlankRamp", "plank", (-0.25, 3.96, 0.475), 26.1, 0),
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

LIGHTS = [  # name, position (Blender house-local), colour, energy, range, shadow
    ("CandleLightL", (-0.68, 6.57, TOP + 0.42), (1.0, 0.6, 0.25), 1.4, 3.8, True),
    ("CandleLightR", (0.68, 6.57, TOP + 0.42), (1.0, 0.6, 0.25), 1.4, 3.8, True),
    ("LanternLightCentre", (0.0, 2.0, 2.2), (1.0, 0.42, 0.16), 0.9, 3.6, False),
    ("LanternLightLeft", (-3.6, 2.0, 2.2), (1.0, 0.42, 0.16), 0.9, 3.6, False),
    ("LanternLightRight", (3.6, 2.0, 2.2), (1.0, 0.42, 0.16), 0.9, 3.6, False),
]


def build_house_scene():
    s = Scene()
    s.node("Chapter2House", "Node3D")
    for group, items in PLACE.items():
        if group != "House":
            s.node(group, "Node3D", ".")
    for group, items in PLACE.items():
        for name, glb, pos, rx, rz in items:
            s.node(name, None, "." if group == "House" else group, xform(pos, rx, rz), glb=f"assets/models/{glb}.glb")
    s.node("Lights", "Node3D", ".")
    for name, pos, c, e, r, sh in LIGHTS:
        p = xform(pos)
        p.update({"light_color": f"Color({c[0]}, {c[1]}, {c[2]}, 1)", "light_energy": e, "omni_range": r})
        if sh:
            p["shadow_enabled"] = "true"
        s.node(name, "OmniLight3D", "Lights", p)
    return s.save("scenes/chapter2_house.tscn")


# ------------------------------------------------------------------ preview scenes (lights, ground, camera)
HOUSE_Z0 = 0.0     # the house scene sits at the Godot origin; its front edge is at z = 0 and the back wall at z = -7.15


def look(cam, target):
    """Yaw/pitch (radians) so a Camera3D at `cam` (Godot coords) looks at `target`."""
    fx, fy, fz = target[0] - cam[0], target[1] - cam[1], target[2] - cam[2]
    yaw = math.atan2(-fx, -fz)
    pitch = math.asin(fy / math.sqrt(fx * fx + fy * fy + fz * fz))
    return pitch, yaw


def preview(name, cam, target, fov=65.0, mouse=None, night=0.7, free_cam=False):
    s = Scene()
    s.sub("Environment", "Env", {
        "background_mode": 1, "background_color": "Color(0.02, 0.03, 0.06, 1)", "ambient_light_source": 2,
        "ambient_light_color": "Color(0.3, 0.36, 0.52, 1)", "ambient_light_energy": night, "tonemap_mode": 3,
        "glow_enabled": "true", "glow_intensity": 0.5, "fog_enabled": "true",
        "fog_light_color": "Color(0.05, 0.07, 0.11, 1)", "fog_density": 0.006})
    s.sub("StandardMaterial3D", "GroundMat", {"albedo_color": "Color(0.17, 0.13, 0.09, 1)", "roughness": 0.95})
    s.sub("BoxMesh", "GroundMesh", {"material": 'SubResource("GroundMat")', "size": "Vector3(40, 0.2, 40)"})
    s.node("Preview", "Node3D")
    s.node("WorldEnvironment", "WorldEnvironment", ".", {"environment": 'SubResource("Env")'})
    s.node("Moonlight", "DirectionalLight3D", ".", {"rotation": fmt((math.radians(-48), math.radians(35), 0)),
                                                    "light_color": "Color(0.62, 0.72, 1, 1)", "light_energy": 1.0,
                                                    "shadow_enabled": "true"})
    s.node("Ground", "MeshInstance3D", ".", {"position": fmt((0, -0.1, -4)), "mesh": 'SubResource("GroundMesh")'})
    s.node("Chapter2House", None, ".", {}, scene="scenes/chapter2_house.tscn")
    if mouse:
        s.sub("CapsuleMesh", "MouseMesh", {"radius": 0.016, "height": 0.06})
        s.sub("StandardMaterial3D", "MouseMat", {"albedo_color": "Color(0.75, 0.7, 0.65, 1)"})
        s.node("MouseMarker", "MeshInstance3D", ".", {"position": fmt(mouse), "mesh": 'SubResource("MouseMesh")',
                                                      "surface_material_override/0": 'SubResource("MouseMat")'})
    pitch, yaw = look(cam, target)
    cam_props = {"position": fmt(cam), "rotation": fmt((pitch, yaw, 0)), "fov": fov, "current": "true", "near": 0.01}
    if free_cam:
        s.scripts["scripts/free_cam.gd"] = "1_freecam"
        cam_props["script"] = 'ExtResource("1_freecam")'
    s.node("Camera3D", "Camera3D", ".", cam_props)
    return s.save(f"scenes/{name}.tscn" if free_cam else f"scenes/preview/{name}.tscn")


def main():
    print(build_house_scene())
    views = {
        "ext_3q":      ((9.5, 3.4, 8.0), (0, 1.5, -3.6), 62, None),
        "ext_front":   ((0, 1.7, 9.5), (0, 1.5, -3.0), 62, None),
        "int_altar":   ((0, 1.3, -1.4), (0, 1.15, -6.5), 72, None),
        "int_left":    ((-2.3, 1.6, -1.2), (-3.5, 0.3, -5.4), 82, None),
        "int_right":   ((2.3, 1.6, -1.2), (3.9, 0.3, -5.7), 82, None),
        "int_lantern": ((0, 1.0, -3.6), (0, 2.2, -2.0), 62, None),
        "int_altar_close": ((0.2, 1.05, -4.7), (0, 1.5, -6.5), 55, None),
        "int_table":   ((0, 1.45, -2.4), (0, 0.55, -4.9), 70, None),
        "mouse_pov":   ((0.25, 0.33, -0.2), (0, 0.85, -6.4), 75, (0.05, 0.3, -0.45)),
    }
    # walk-through: fly around the house yourself (this is the scene to press F5 on)
    print(preview("chapter2_walkthrough", (0, 1.5, 4.5), (0, 1.2, -3.0), 70, None, 0.8, free_cam=True))
    for name, (cam, target, fov, mouse) in views.items():
        print(preview(name, cam, target, fov, mouse))


if __name__ == "__main__":
    main()
