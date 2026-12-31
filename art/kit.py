"""Small low-poly modelling kit for Blender in the background. Metres; z up; exported to .glb for Godot."""
import bpy, math, random, os
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); TEX = ROOT + "/godot/art/tex/"
R = random.Random(3); MATS = {}; OBJS = []; pi = math.pi
SIZE = {"floor": 1.6, "ceiling": 3.2, "mat_sedge": 1.0, "wood": .9, "wood_dark": .9, "wood_green": .9, "wood_pale": .8, "concrete": 1.5, "net": .16, "tile_plain": 1.6, "tile_wet": .8, "tile_white": 1.2, "yard": 3.0, "granito": .8, "vent": .22, "bark": .8, "facade": 3.4, "gallery": 5.0, "tin_roof": .8,
    "mud": 3.0, "paddy_mud": 3.0, "laterite": 1.4, "village_wall": 2.6, "roof_tile": 1.0, "thatch": 1.0, "door_old": 1.0, "red_cloth": .8, "puddle": 1, "asphalt": 3.0, "desk_top": 1.1, "bus_seat": .5, "bus_floor": .8, "bus_panel": 1.0, "bus_curtain": .5, "sand": .8, "fur": .35, "rice": .12, "straw": .4, "jungle": 5.0, "coal": .4, "ngoi": 1.7, "brick_lane": 1.5, "da_ong": 1.9, "wall_old": 2.5, "door_board": .8, "post_wood": .7, "yard_brick": 2.4, "bamboo_stem": .6, "yard_earth": 3.2, "gachvo_floor": 1.5, "wall_gachvo": 1.6, "vach_dat": 2.0, "wall_vang": 2.8, "la_co": 1.8, "fibro": 2.4, "soil_rows": 2.4, "stubble": 3.0}   # metres per repeat, else .5
TONE = {}                                          # start of an object's name -> f(x, y, z) giving (r, g, b) 0..1: large patches of colour on land and walls
CARDS = ("net", "back_city", "back_block", "leaves", "vent", "flame_leaves", "flame_flowers", "pine", "grass", "canopy", "bamboo_leaf", "bamboo_far", "tuft", "fern", "reed", "bush", "tree_far", "banana", "dua", "road_dirt", "bank", "grass_low", "corn", "cassava", "greens", "co_palm", "areca_far")
SHIFT = False; ORIGIN = Matrix(); ZONE = "out"; KEEP = set(); COUNT = {}
def ramp(v): return max(0, min(1, (v - .85) / .2))
def shifted(p, soft=False):                      # spreads the old 4 x 7 m room to 5 x 8 m
    x = math.copysign(.5 * (ramp(abs(p[0])) if soft else abs(p[0]) > .95), p[0]); return Vector((x, .5 if p[1] > -.46 else -.5, 0))
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def material(n):
    if n not in MATS:
        m = bpy.data.materials.new(n); m.use_nodes = True; t = m.node_tree; b = next(x for x in t.nodes if x.type == "BSDF_PRINCIPLED"); i = t.nodes.new("ShaderNodeTexImage"); i.image = bpy.data.images.load(TEX + n + ".png"); i.interpolation = "Closest"; t.links.new(i.outputs["Color"], b.inputs["Base Color"]); MATS[n] = m
    return MATS[n]
def cell(k, n=4, m=4): return (k % n / n, 1 - (k // n + 1) / m, (k % n + 1) / n, 1 - k // n / m)       # atlas cell -> u0 v0 u1 v1
def rot(x=0, y=0, z=0): return Matrix.Rotation(math.radians(z), 4, "Z") @ Matrix.Rotation(math.radians(y), 4, "Y") @ Matrix.Rotation(math.radians(x), 4, "X")
def at(x=0, y=0, z=0, rx=0, ry=0, rz=0): return Matrix.Translation((x, y, z)) @ rot(rx, ry, rz)
class Obj:
    def __init__(s, name): s.name = name; s.v = []; s.f = []; s.uv = []; s.m = []; s.M = Matrix()
    def face(s, pts, mat, uv=None):
        P = [s.M @ Vector(p) for p in pts]; b = len(s.v); s.v += P; s.f.append(tuple(range(b, b + len(P)))); s.m.append(mat)
        if uv is None or len(uv) == 4 and not hasattr(uv[0], "__len__"):
            if uv: u0, v0, u1, v1 = uv; uv = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)][:len(P)]
            else:                                   # box mapping in metres
                q = [Vector(p) for p in pts]; n = (q[1]-q[0]).cross(q[-1]-q[0]); k = SIZE.get(mat, .5); a = max(range(3), key=lambda i: abs(n[i])); o = s.off
                uv = [((p.y if a == 0 else p.x) / k + o, (p.y if a == 2 else p.z) / k + o) for p in q]
        s.uv += list(uv); return s
    off = 0
    def box(s, c, d, mat, faces=None, top=None):    # c = centre of the base; faces: {"front": (mat, uv)}; top = scale of the top
        x, y, z = c; a, b, h = d[0]/2, d[1]/2, d[2]; t = top or 1; at_, bt = a*t, b*t
        p = [(x-a, y-b, z), (x+a, y-b, z), (x+a, y+b, z), (x-a, y+b, z), (x-at_, y-bt, z+h), (x+at_, y-bt, z+h), (x+at_, y+bt, z+h), (x-at_, y+bt, z+h)]
        for n, q in dict(front=(0,1,5,4), right=(1,2,6,5), back=(2,3,7,6), left=(3,0,4,7), top=(4,5,6,7), bottom=(3,2,1,0)).items():
            m, uv = (faces or {}).get(n, (mat, None))
            if m: s.face([p[i] for i in q], m, uv)
        return s
    def lathe(s, prof, mat, n=8, c=(0, 0, 0), uv=None, caps=True):   # prof = [(radius, z)] bottom to top
        x, y, z = c; ring = lambda r, h: [(x + r*math.cos(2*pi*i/n), y + r*math.sin(2*pi*i/n), z + h) for i in range(n)]; L = [0]
        for (r0, h0), (r1, h1) in zip(prof, prof[1:]): L.append(L[-1] + math.hypot(r1-r0, h1-h0))
        for k in range(len(prof)-1):
            A, B = ring(*prof[k]), ring(*prof[k+1]); mm = mat[k] if isinstance(mat, (list, tuple)) else mat; z_ = SIZE.get(mm, .5)
            for i in range(n):
                j = (i+1) % n; ru = max(prof[k][0], prof[k+1][0]) * 2 * pi / z_
                q = [(i/n*ru, L[k]/z_), ((i+1)/n*ru, L[k]/z_), ((i+1)/n*ru, L[k+1]/z_), (i/n*ru, L[k+1]/z_)]
                if uv and uv[0] == k: u0, v0, u1, v1 = uv[1]; w = (u1-u0)*2; f0 = abs((i*2/n) % 2 - 1); f1 = abs(((i+1)*2/n) % 2 - 1); q = [(u0 + (u1-u0)*f0, v0), (u0 + (u1-u0)*f1, v0), (u0 + (u1-u0)*f1, v1), (u0 + (u1-u0)*f0, v1)]; mm = uv[2]
                if prof[k][0] < 1e-4: s.face([A[i], B[j], B[i]], mm, [q[0], q[2], q[3]])
                elif prof[k+1][0] < 1e-4: s.face([A[i], A[j], B[i]], mm, [q[0], q[1], q[3]])
                else: s.face([A[i], A[j], B[j], B[i]], mm, q)
        if caps:
            m0 = mat[0] if isinstance(mat, (list, tuple)) else mat; m1 = mat[-1] if isinstance(mat, (list, tuple)) else mat
            if prof[0][0] > 1e-4: s.face(ring(*prof[0])[::-1], m0)
            if prof[-1][0] > 1e-4: s.face(ring(*prof[-1]), m1)
        return s
    def disc(s, c, r, mat, uv, n=12):                # printed round face looking along -y
        x, y, z = c; u0, v0, u1, v1 = uv; P = [(math.cos(2*pi*i/n), math.sin(2*pi*i/n)) for i in range(n)]
        return s.face([(x + a*r, y, z + b*r) for a, b in P], mat, [((u0+u1)/2 + a*(u1-u0)/2, (v0+v1)/2 + b*(v1-v0)/2) for a, b in P])
    def tube(s, pts, r, mat, n=5, closed=False):
        P = [Vector(p) for p in pts]; rings = []; k = SIZE.get(mat, .5); L = 0; U = []
        for i, p in enumerate(P):
            d = (P[min(i+1, len(P)-1)] - P[max(i-1, 0)]).normalized(); a = d.cross(Vector((0, 0, 1)) if abs(d.z) < .9 else Vector((1, 0, 0))).normalized(); b = d.cross(a); rings.append([p + a*r*math.cos(2*pi*j/n) + b*r*math.sin(2*pi*j/n) for j in range(n)]); L += (p - P[i-1]).length if i else 0; U.append(L / k)
        for i in range(len(P)-1):
            for j in range(n): q = (j+1) % n; w = 2*pi*r/k/n; s.face([rings[i][q], rings[i][j], rings[i+1][j], rings[i+1][q]], mat, [(w*(j+1), U[i]), (w*j, U[i]), (w*j, U[i+1]), (w*(j+1), U[i+1])])
        s.face(rings[0], mat); s.face(rings[-1][::-1], mat); return s
    def sheet(s, f, nu, nv, mat, uv=None, thick=False):   # surface f(u, v) -> point
        G = [[Vector(f(i/nu, j/nv)) for i in range(nu+1)] for j in range(nv+1)]; k = SIZE.get(mat, .5); lu = sum((G[0][i+1]-G[0][i]).length for i in range(nu)) / k; lv = sum((G[j+1][0]-G[j][0]).length for j in range(nv)) / k; u0, v0, u1, v1 = uv or (0, 0, lu, lv)
        for j in range(nv):
            for i in range(nu): q = lambda a, b: (u0 + (u1-u0)*a/nu, v0 + (v1-v0)*b/nv); s.face([G[j][i], G[j][i+1], G[j+1][i+1], G[j+1][i]], mat, [q(i, j), q(i+1, j), q(i+1, j+1), q(i, j+1)])
        return s
    def put(s, M=None, col=False, shade=True):       # finish as one object, origin at its placement
        M = M or Matrix(); me = bpy.data.meshes.new(s.name); me.from_pydata(s.v, [], s.f); names = list(dict.fromkeys(s.m)); [me.materials.append(material(n)) for n in names]
        for p, m in zip(me.polygons, s.m): p.material_index = names.index(m)
        l = me.uv_layers.new(name="UVMap"); [setattr(l.data[i], "uv", uv) for i, uv in enumerate(s.uv)]
        if SHIFT:
            if s.name.split("_")[0] in ("wire", "line", "cable"):
                for v in me.vertices: v.co = (M @ v.co) + shifted(M @ v.co, True)
                M = Matrix()
            else: q = [M @ v.co for v in me.vertices]; M = Matrix.Translation(shifted(sum(q, Vector()) / len(q))) @ M
        M = ORIGIN @ M; COUNT[ZONE] = COUNT.get(ZONE, 0) + 1
        o = bpy.data.objects.new(s.name, me); o["zone"] = ZONE; o.matrix_world = M; bpy.context.scene.collection.objects.link(o); OBJS.append((o, shade))
        if col: solid(s.name, o)
        return o
def solid(name, o=None, c=None, d=None, tilt=0):             # invisible box to bump into
    if not o: c = Vector(c); c = ORIGIN @ (c + shifted(c) if SHIFT else c)
    if o: P = [o.matrix_world @ v.co for v in o.data.vertices]; lo = [min(p[i] for p in P) for i in range(3)]; hi = [max(p[i] for p in P) for i in range(3)]; c = [(a+b)/2 for a, b in zip(lo, hi)]; d = [max(b-a, .02) for a, b in zip(lo, hi)]
    h = [q/2 for q in d]; me = bpy.data.meshes.new("c"); me.from_pydata([(x*h[0], y*h[1], z*h[2]) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)], [], [(0,1,3,2), (4,6,7,5), (0,4,5,1), (2,3,7,6), (0,2,6,4), (1,5,7,3)]); q = bpy.data.objects.new(f"{name}_box-convcolonly", me); q.location = c; q.rotation_euler.x = math.radians(tilt); bpy.context.scene.collection.objects.link(q)
def corner_shade(rays=18, reach=.55, floor=.34):     # soft dark in corners and under things, kept in vertex colours
    V = []; F = []; dep = bpy.context.evaluated_depsgraph_get(); 
    for o, sh in OBJS:
        if any(m.name in CARDS or m.name.startswith("stain") for m in o.data.materials): continue
        b = len(V); V += [o.matrix_world @ v.co for v in o.data.vertices]; F += [tuple(b+i for i in p.vertices) for p in o.data.polygons]
    T = BVHTree.FromPolygons(V, F); g = random.Random(1); D = []
    for i in range(rays): z = 1 - (i+.5)/rays; a = i*2.39996; r = math.sqrt(1-z*z); D.append(Vector((r*math.cos(a), r*math.sin(a), z)))
    for o, sh in OBJS:
        me = o.data; ca = me.color_attributes.new("Color", "BYTE_COLOR", "CORNER"); N = o.matrix_world.to_3x3(); tone = next((f for q, f in TONE.items() if o.name.startswith(q)), None)
        for p in me.polygons:
            n = (N @ p.normal).normalized(); q = n.to_track_quat("Z", "Y"); cen = o.matrix_world @ p.center
            for li in p.loop_indices:
                k = 1.0
                if sh:
                    w = o.matrix_world @ me.vertices[me.loops[li].vertex_index].co; w = w.lerp(cen, .06) + n*.004; hit = 0
                    for d in D:
                        h = T.ray_cast(w, q @ d, reach)
                        if h[0]: hit += 1 - (h[3] / reach) * .7
                    k = max(floor, 1 - 1.15 * hit / rays)
                if tone: t = tone(*(o.matrix_world @ me.vertices[me.loops[li].vertex_index].co)); ca.data[li].color = (k*t[0], k*t[1], k*t[2], 1)
                else: ca.data[li].color = (k, k, k, 1)
        me.color_attributes.active_color = ca
def merge():                                     # one mesh per place, except the things the game talks to
    zones = {}
    for o, _ in OBJS:
        if o.name not in KEEP: zones.setdefault(o["zone"], []).append(o)
    for z, L in zones.items():
        bpy.ops.object.select_all(action="DESELECT"); [o.select_set(True) for o in L]; e = bpy.data.objects.new("zone_" + z, bpy.data.meshes.new("zone_" + z)); bpy.context.scene.collection.objects.link(e); e.select_set(True); bpy.context.view_layer.objects.active = e
        e.data.uv_layers.new(name="UVMap"); e.data.color_attributes.new("Color", "BYTE_COLOR", "CORNER"); bpy.ops.object.join(); e.data.color_attributes.active_color = e.data.color_attributes["Color"]
def export(path):
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, export_apply=False, export_vertex_color="ACTIVE", export_image_format="NONE", export_animations=False, export_normals=True)
