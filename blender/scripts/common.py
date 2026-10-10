# Shared helpers for building game models in Blender (run inside Blender, via the Blender MCP).
# Conventions: units = metres, Z up in Blender (glTF export is Y up), origin at the centre of the base,
# the FRONT of a model faces -Y in Blender (= +Z in Godot).
# Blender (x, y, z)  ->  Godot (x, z, -y).
import bpy, bmesh, math, os
from mathutils import Matrix, Vector

ROOT = "C:/Users/LucyS/Rat_Wedding_Night_3D"
MODEL_DIR = ROOT + "/godot/assets/models"
TEX_DIR = ROOT + "/godot/assets/textures"
BLEND_DIR = ROOT + "/blender/blend"
for _d in (MODEL_DIR, TEX_DIR, BLEND_DIR):
    os.makedirs(_d, exist_ok=True)

# Flat-colour palette (linear values; already darkened) used when a material has no texture.
PAL = {
    "lacquer": (0.34, 0.015, 0.012), "lacquer_d": (0.16, 0.008, 0.008), "gold": (0.60, 0.36, 0.06),
    "wood": (0.12, 0.055, 0.025), "wood_d": (0.06, 0.028, 0.014), "cloth": (0.30, 0.012, 0.015),
    "ceramic": (0.70, 0.66, 0.58), "glaze": (0.045, 0.02, 0.01), "paper": (0.75, 0.68, 0.52),
    "ink": (0.01, 0.009, 0.008), "bamboo": (0.34, 0.26, 0.10), "straw": (0.40, 0.30, 0.11),
    "brick": (0.30, 0.10, 0.06), "plaster": (0.55, 0.50, 0.40),
}

UV_TILE = {}      # material name -> (tile width m, tile height m) used by the box UV projection


def clear_all():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.curves):
        for b in list(blocks):
            if b.users == 0:
                blocks.remove(b)


def mat(name, color=None, rough=0.6, metal=0.0, emit=None, emit_strength=3.0):
    """Flat-colour Principled material, created once and reused by name."""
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


def tex_mat(name, file, tile=(1.0, 1.0), rough=0.8, metal=0.0, tint=None, offset=(0.0, 0.0)):
    """Material with an image texture from godot/assets/textures. `tile` = metres covered by one texture repeat.
    `tint` (r,g,b) multiplies the texture (for darker/lighter variants of one image)."""
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    img = bpy.data.images.get(file) or bpy.data.images.load(f"{TEX_DIR}/{file}")
    img.colorspace_settings.name = "sRGB"
    tn = nt.nodes.new("ShaderNodeTexImage")
    tn.image = img
    if tint:
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        mix.inputs["Factor"].default_value = 1.0
        mix.inputs["B"].default_value = (*tint, 1)
        nt.links.new(tn.outputs["Color"], mix.inputs["A"])
        nt.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
    else:
        nt.links.new(tn.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    UV_TILE[name] = (tile[0], tile[1], offset[0], offset[1])
    return m


CC0_TEX = ROOT + "/godot/assets/cc0/textures"


def cc0_mat(tid):
    """Material for a Poly Haven texture set fetched by tools/fetch_assets.py. Named `cc0_<id>`: Godot swaps it for
    res://assets/cc0/materials/<id>.tres when the scene loads (scripts/core/cc0_materials.gd). UVs are written in METRES
    (tile 1 x 1 here; the Godot material scales by 1 / its tile size). In Blender it is a flat colour taken from the
    texture's average, so the exported .glb stays small (no embedded images)."""
    name = f"cc0_{tid}"
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    diff = next(f for f in os.listdir(f"{CC0_TEX}/{tid}") if "_diff" in f or "_col_01" in f)   # fabrics: colour variants
    img = bpy.data.images.load(f"{CC0_TEX}/{tid}/{diff}", check_existing=True)
    small = img.copy()
    small.scale(8, 8)
    px = list(small.pixels)
    avg = tuple(sum(px[i::4]) / 64 for i in range(3))
    bpy.data.images.remove(small)
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*avg, 1)
    bsdf.inputs["Roughness"].default_value = 0.85
    UV_TILE[name] = (1.0, 1.0, 0.0, 0.0)
    return m


class Model:
    """Collects boxes/cylinders/spheres/prisms into one mesh with several material slots and box-projected UVs."""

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

    def beam(self, p0, p1, w, h, m, bevel=0.003):
        """Rectangular beam between two 3D points; w = horizontal-ish width, h = thickness."""
        before = set(self.bm.faces)
        a, b = Vector(p0), Vector(p1)
        d = b - a
        z = d.normalized()
        up = Vector((0, 0, 1)) if abs(z.z) < 0.99 else Vector((0, 1, 0))   # near-vertical beams: width along X, thickness along Y
        x = up.cross(z).normalized()
        y = z.cross(x).normalized()
        basis = Matrix(((x.x, y.x, z.x, 0), (x.y, y.y, z.y, 0), (x.z, y.z, z.z, 0), (0, 0, 0, 1)))
        mx = Matrix.Translation((a + b) / 2) @ basis @ Matrix.Diagonal((w, h, d.length, 1))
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

    def lathe(self, profile, loc, m, seg=32, loop=False):
        """Surface of revolution. profile = [(radius, height), ...] bottom -> top, closed at both ends by flat discs.
        loop=True makes a RING instead (a hollow torus-like band): the last profile point joins the first, no discs."""
        before = set(self.bm.faces)
        rings = []
        for r, z in profile:
            rings.append([self.bm.verts.new((loc[0] + r * math.cos(a), loc[1] + r * math.sin(a), loc[2] + z))
                          for a in (2 * math.pi * i / seg for i in range(seg))])
        for k in range(len(rings) - 1):
            a, b = rings[k], rings[k + 1]
            for i in range(seg):
                j = (i + 1) % seg
                self.bm.faces.new((a[i], a[j], b[j], b[i]))
        if loop:
            a_, b_ = rings[-1], rings[0]
            for i in range(seg):
                j = (i + 1) % seg
                self.bm.faces.new((a_[i], a_[j], b_[j], b_[i]))
        else:
            self.bm.faces.new(list(reversed(rings[0])))
            self.bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(self.bm, faces=[f for f in self.bm.faces if f not in before])
        return self._finish_part(before, m, 0)

    def prism_yz(self, pts, x0, x1, m):
        """Polygon in the (y, z) plane extruded along X from x0 to x1 (e.g. gable walls). pts = [(y, z), ...]."""
        before = set(self.bm.faces)
        verts = [self.bm.verts.new((x0, y, z)) for y, z in pts]
        face = self.bm.faces.new(verts)
        ret = bmesh.ops.extrude_face_region(self.bm, geom=[face])
        moved = [g for g in ret["geom"] if isinstance(g, bmesh.types.BMVert)]
        bmesh.ops.translate(self.bm, verts=moved, vec=(x1 - x0, 0, 0))
        bmesh.ops.recalc_face_normals(self.bm, faces=[f for f in self.bm.faces if f not in before])
        return self._finish_part(before, m, 0)

    def text(self, string, loc, m, size=0.1, extrude=0.01, font="C:/Windows/Fonts/msyh.ttc", align="CENTER"):
        """Real 3D lettering (any font on this PC, e.g. Chinese characters) facing the FRONT (-Y).
        loc = centre of the text; the letters stand on the XZ plane and are extruded towards -Y."""
        before = set(self.bm.faces)
        cu = bpy.data.curves.new("tmp_text", "FONT")
        cu.body = string
        cu.size = size
        cu.extrude = extrude / 2
        cu.align_x = align
        cu.align_y = "CENTER"
        try:
            cu.font = bpy.data.fonts.get(font) or bpy.data.fonts.load(font)
        except Exception:
            pass
        ob = bpy.data.objects.new("tmp_text", cu)
        bpy.context.scene.collection.objects.link(ob)
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        bmesh_tmp = bmesh.new()
        bmesh_tmp.from_mesh(me)
        # text lies in XY facing +Z; rotate 90 deg about X so it faces -Y, then move
        mx = Matrix.Translation(loc) @ Matrix.Rotation(math.pi / 2, 4, "X")
        bmesh.ops.transform(bmesh_tmp, matrix=mx, verts=bmesh_tmp.verts)
        tmp_me = bpy.data.meshes.new("tmp_text_me")
        bmesh_tmp.to_mesh(tmp_me)
        bmesh_tmp.free()
        self.bm.from_mesh(tmp_me)
        bpy.data.objects.remove(ob, do_unlink=True)
        bpy.data.curves.remove(cu)
        bpy.data.meshes.remove(me)
        bpy.data.meshes.remove(tmp_me)
        return self._finish_part(before, m, 0)

    def blade(self, base, height, width, heading, lean, m, segs=3, taper=0.92):
        """One grass blade: a tapered strip that bends towards `heading` (radians) by `lean` metres at the tip."""
        before = set(self.bm.faces)
        dx, dy = math.cos(heading), math.sin(heading)
        px, py = -dy, dx                                  # horizontal perpendicular
        rows = []
        for i in range(segs + 1):
            t = i / segs
            cx = base[0] + dx * lean * t * t
            cy = base[1] + dy * lean * t * t
            cz = base[2] + height * t * (1 - 0.25 * t)            # from the base to the tip (droops a little)
            w = width * (1 - taper * t) / 2
            rows.append((self.bm.verts.new((cx - px * w, cy - py * w, cz)), self.bm.verts.new((cx + px * w, cy + py * w, cz))))
        for (l0, r0), (l1, r1) in zip(rows, rows[1:]):
            self.bm.faces.new((l0, r0, r1, l1))
        return self._finish_part(before, m, 0)

    def _project_uvs(self, me):
        """Box (tri-planar) UV projection in metres, scaled per material by UV_TILE."""
        uv = self.bm.loops.layers.uv.verify()
        for f in self.bm.faces:
            t = UV_TILE.get(self.mats[f.material_index].name, (1.0, 1.0, 0.0, 0.0)) if f.material_index < len(self.mats) else (1.0, 1.0, 0.0, 0.0)
            tw, th, ou, ov = t
            n = f.normal
            ax = max(range(3), key=lambda i: abs(n[i]))
            for l in f.loops:
                c = l.vert.co
                a, b = ((c.y, c.z), (c.x, c.z), (c.x, c.y))[ax]
                l[uv].uv = ((a + ou) / tw, (b + ov) / th)

    def build(self, sharp_deg=32):
        """Create the Blender object (sharp edges above sharp_deg, smooth elsewhere), with UVs."""
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces[:])
        lim = math.radians(sharp_deg)
        for f in self.bm.faces:
            f.smooth = True
        for e in self.bm.edges:
            if len(e.link_faces) == 2 and e.calc_face_angle(0) > lim:
                e.smooth = False
        self._project_uvs(None)
        me = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(me)
        self.bm.free()
        for m in self.mats:
            me.materials.append(m)
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def col_box(name, size, loc, rot_z=0.0):
    """Invisible collision box. Godot turns any node whose name ends in '-colonly' into a StaticBody3D with a
    collision shape built from this mesh (the mesh itself is not drawn). loc = centre of the base."""
    bm = bmesh.new()
    mx = (Matrix.Translation((loc[0], loc[1], loc[2] + size[2] / 2)) @ Matrix.Rotation(rot_z, 4, "Z")
          @ Matrix.Diagonal((size[0], size[1], size[2], 1)))
    bmesh.ops.create_cube(bm, size=1.0, matrix=mx)
    me = bpy.data.meshes.new(name + "-colonly")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name + "-colonly", me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def col_cyl(name, r, h, loc, seg=16):
    """Invisible cylinder collider (see col_box). loc = centre of the base."""
    bm = bmesh.new()
    mx = Matrix.Translation((loc[0], loc[1], loc[2] + h / 2))
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r, radius2=r, depth=h, matrix=mx)
    me = bpy.data.meshes.new(name + "-colonly")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name + "-colonly", me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def place(ob, x=0, y=0, z=0, rot_z=0):
    ob.location = (x, y, z)
    ob.rotation_euler = (0, 0, rot_z)
    return ob


def export_glb(objs, filename):
    """Export the given objects as one .glb into godot/assets/models/."""
    if not isinstance(objs, (list, tuple)):
        objs = [objs]
    bpy.context.view_layer.update()
    for o in list(bpy.context.view_layer.objects):
        if o is not None:
            o.select_set(False)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    path = f"{MODEL_DIR}/{filename}.glb"
    import logging
    logging.disable(logging.INFO)          # the glTF exporter is very chatty
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True,
                              export_apply=True, export_yup=True, export_materials="EXPORT")
    logging.disable(logging.NOTSET)
    return path


def stats(ob):
    d = ob.dimensions
    return f"{ob.name}: {len(ob.data.polygons)} faces, size {d.x:.3f} x {d.y:.3f} x {d.z:.3f} m"


def export_registry(registry, names=None, log=True):
    """Build each model of a {name: builder} registry at the origin, export it with its collision shapes, delete it."""
    out = {}
    for name in (names or registry):
        ob, cols = registry[name]()
        ob.name = name
        objs = [ob] + cols
        export_glb(objs, name)
        out[name] = (len(ob.data.polygons), tuple(round(v, 3) for v in ob.dimensions), len(cols))
        if log:
            print(f"{name}: {out[name][0]} faces, {out[name][1]} m, {out[name][2]} colliders")
        for o in objs:
            bpy.data.objects.remove(o, do_unlink=True)
    return out
