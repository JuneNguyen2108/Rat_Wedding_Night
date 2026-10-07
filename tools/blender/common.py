# Shared helpers for building game models in Blender (run inside Blender, via the Blender MCP).
# Conventions: units = metres, Z up in Blender (exported glTF is Y up), origin at the centre of the base,
# front of the model faces -Y in Blender (= +Z in Godot/glTF).
import bpy, bmesh, math, os
from mathutils import Matrix, Vector

ROOT = "C:/Users/LucyS/Rat_Wedding_Night"
MODEL_DIR = ROOT + "/assets/models"
BLEND_DIR = ROOT + "/assets/blend"
os.makedirs(MODEL_DIR, exist_ok=True)
os.makedirs(BLEND_DIR, exist_ok=True)

# Đông Hồ / Tết palette (linear-ish sRGB values; Blender treats these as linear, so they are already darkened)
PAL = {
    "lacquer":   (0.34, 0.015, 0.012),
    "lacquer_d": (0.16, 0.008, 0.008),
    "gold":      (0.60, 0.36, 0.06),
    "wood":      (0.12, 0.055, 0.025),
    "wood_d":    (0.06, 0.028, 0.014),
    "cloth":     (0.30, 0.012, 0.015),
    "ceramic":   (0.70, 0.66, 0.58),
    "glaze":     (0.045, 0.02, 0.01),
    "paper":     (0.75, 0.68, 0.52),
    "ink":       (0.01, 0.009, 0.008),
    "bamboo":    (0.34, 0.26, 0.10),
    "straw":     (0.40, 0.30, 0.11),
    "brick":     (0.30, 0.10, 0.06),
    "plaster":   (0.55, 0.50, 0.40),
}


def clear_all():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.images, bpy.data.curves):
        for b in list(blocks):
            if b.users == 0:
                blocks.remove(b)


def mat(name, color=None, rough=0.6, metal=0.0, emit=None, emit_strength=3.0):
    """Principled material, created once and reused by name. `color` is a PAL key or an RGB tuple."""
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    col = PAL[color or name] if not isinstance(color, tuple) else color
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*col, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = emit_strength
    return m


class Model:
    """Collects boxes/cylinders/spheres into one mesh with several material slots."""

    def __init__(self, name):
        self.name = name
        self.bm = bmesh.new()
        self.mats = []

    def _slot(self, m):
        if m not in self.mats:
            self.mats.append(m)
        return self.mats.index(m)

    def _finish_part(self, before, m, bevel):
        new_faces = [f for f in self.bm.faces if f not in before]
        slot = self._slot(m)
        for f in new_faces:
            f.material_index = slot
        if bevel:
            edges = list({e for f in new_faces for e in f.edges})
            bmesh.ops.bevel(self.bm, geom=edges, offset=bevel, segments=2, affect="EDGES", profile=0.7)
            new_faces = [f for f in self.bm.faces if f not in before]
            for f in new_faces:
                f.material_index = slot
        return new_faces

    def box(self, size, loc, m, bevel=0.003, rot_z=0.0):
        """size=(x,y,z) metres; loc=(x,y,z_bottom) = centre of the base."""
        before = set(self.bm.faces)
        mx = (Matrix.Translation((loc[0], loc[1], loc[2] + size[2] / 2))
              @ Matrix.Rotation(rot_z, 4, "Z")
              @ Matrix.Diagonal((size[0], size[1], size[2], 1)))
        bmesh.ops.create_cube(self.bm, size=1.0, matrix=mx)
        return self._finish_part(before, m, bevel)

    def cyl(self, r, h, loc, m, r_top=None, seg=24, bevel=0.0, rot=None):
        """Cylinder/cone along Z. loc = centre of the base."""
        before = set(self.bm.faces)
        mx = Matrix.Translation((loc[0], loc[1], loc[2] + h / 2))
        if rot:
            mx = mx @ rot
        bmesh.ops.create_cone(self.bm, cap_ends=True, cap_tris=False, segments=seg,
                              radius1=r, radius2=r if r_top is None else r_top, depth=h, matrix=mx)
        return self._finish_part(before, m, bevel)

    def sphere(self, r, loc, m, scale=(1, 1, 1), seg=24, rings=14):
        before = set(self.bm.faces)
        mx = Matrix.Translation(loc) @ Matrix.Diagonal((scale[0], scale[1], scale[2], 1))
        bmesh.ops.create_uvsphere(self.bm, u_segments=seg, v_segments=rings, radius=r, matrix=mx)
        return self._finish_part(before, m, 0)

    def lathe(self, profile, loc, m, seg=32):
        """Surface of revolution. profile = [(radius, height), ...] from bottom to top (metres). Closed at both ends."""
        before = set(self.bm.faces)
        ring_verts = []
        for r, z in profile:
            ring = [self.bm.verts.new((loc[0] + r * math.cos(a), loc[1] + r * math.sin(a), loc[2] + z))
                    for a in (2 * math.pi * i / seg for i in range(seg))]
            ring_verts.append(ring)
        for k in range(len(ring_verts) - 1):
            a, b = ring_verts[k], ring_verts[k + 1]
            for i in range(seg):
                j = (i + 1) % seg
                self.bm.faces.new((a[i], a[j], b[j], b[i]))
        # Cap both ends (profile radii must be > 0).
        self.bm.faces.new(list(reversed(ring_verts[0])))
        self.bm.faces.new(ring_verts[-1])
        bmesh.ops.recalc_face_normals(self.bm, faces=[f for f in self.bm.faces if f not in before])
        return self._finish_part(before, m, 0)

    def build(self, sharp_deg=32):
        """Create the Blender object (sharp edges above sharp_deg, smooth elsewhere)."""
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces[:])
        lim = math.radians(sharp_deg)
        for f in self.bm.faces:
            f.smooth = True
        for e in self.bm.edges:
            if len(e.link_faces) == 2 and e.calc_face_angle(0) > lim:
                e.smooth = False
        me = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(me)
        self.bm.free()
        for m in self.mats:
            me.materials.append(m)
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def place(ob, x=0, y=0, z=0, rot_z=0):
    ob.location = (x, y, z)
    ob.rotation_euler = (0, 0, rot_z)
    return ob


def export_glb(objs, filename, apply_modifiers=True):
    """Export the given objects as one .glb into assets/models/."""
    if not isinstance(objs, (list, tuple)):
        objs = [objs]
    bpy.context.view_layer.update()   # make freshly linked objects selectable
    for o in list(bpy.context.view_layer.objects):
        if o is not None:
            o.select_set(False)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    path = f"{MODEL_DIR}/{filename}.glb"
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True,
                              export_apply=apply_modifiers, export_yup=True, export_materials="EXPORT")
    return path


def stats(ob):
    me = ob.data
    d = ob.dimensions
    return f"{ob.name}: {len(me.polygons)} faces, size {d.x:.3f} x {d.y:.3f} x {d.z:.3f} m"
