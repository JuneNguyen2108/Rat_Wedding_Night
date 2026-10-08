# M4.3 village art (Chapter 1): the banyan and the rat hamlet, and (later sections) the square, lane, market, đình.
# Blender frame: x east, y NORTH (= Godot -z), z up. Models are built around their own origin and placed by
# tools/make_village.py. Colliders: low-poly copies named "<surface word>...-colonly" (concave mesh collision), so the
# mouse can climb roots and bark (Surfaces: bark / wood / straw are climbable).
import sys, importlib, math, random
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *


# ------------------------------------------------------------------ helpers
def tube(bm, pts, radii, seg=10, twist=0.0):
    """A smooth tube through `pts` (Vectors) with a radius per point; returns the new faces. Closed at both ends."""
    rings = []
    prev_n = None
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        n = prev_n if prev_n is not None else (Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0)))
        n = (n - d * n.dot(d)).normalized()                       # keep the frame from flipping (parallel transport)
        prev_n = n
        b = d.cross(n)
        ring = []
        for k in range(seg):
            a = k / seg * math.tau + twist * i
            ring.append(bm.verts.new(p + (n * math.cos(a) + b * math.sin(a)) * radii[i]))
        rings.append(ring)
    faces = []
    for i in range(len(rings) - 1):
        for k in range(seg):
            j = (k + 1) % seg
            faces.append(bm.faces.new((rings[i][k], rings[i][j], rings[i + 1][j], rings[i + 1][k])))
    faces.append(bm.faces.new(list(reversed(rings[0]))))
    faces.append(bm.faces.new(rings[-1]))
    return faces


def curve(p0, p1, sag, n, wobble=0.0, rnd=None):
    """Points from p0 to p1 bending by `sag` (a Vector offset at the middle), with optional wobble."""
    pts = []
    for i in range(n + 1):
        t = i / n
        p = p0.lerp(p1, t) + sag * (4 * t * (1 - t))
        if wobble and rnd and 0 < i < n:
            p += Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.5, 0.5))) * wobble
        pts.append(p)
    return pts


def mesh_object(name, bm, mats):
    for f in bm.faces:
        f.smooth = True
    uv = bm.loops.layers.uv.verify()
    for f in bm.faces:                                            # box-projected UVs in metres
        n = f.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        for l in f.loops:
            c = l.vert.co
            a, b = ((c.y, c.z), (c.x, c.z), (c.x, c.y))[ax]
            l[uv].uv = (a, b)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for m in mats:
        me.materials.append(m)
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def collider(name, bm):
    me = bpy.data.meshes.new(name + "-colonly")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name + "-colonly", me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def set_mat(faces, idx):
    for f in faces:
        f.material_index = idx


# ------------------------------------------------------------------ the banyan
def build_banyan():
    """The giant banyan (cây đa) of the hamlet: a trunk of fused strands ~3 m wide, buttress roots running out up to
    5 m (climbable bark paths), five great limbs with hanging aerial roots, a dark canopy 12 m up. Origin = trunk base."""
    rnd = random.Random(4)
    bark, leaf, leaf2 = cc0_mat("bark_willow"), mat("banyan_leaf", (0.02, 0.07, 0.025), rough=0.8), mat("banyan_leaf2", (0.03, 0.1, 0.03), rough=0.8)
    bm = bmesh.new()
    col = bmesh.new()
    # trunk: 9 strands twisting together
    for s in range(9):
        a0 = s / 9 * math.tau
        r0 = 1.05 + rnd.uniform(-0.15, 0.15)
        pts, radii = [], []
        for i in range(13):
            t = i / 12
            a = a0 + t * 1.3
            r = r0 * (1.0 - 0.45 * t) + 0.15 * math.sin(t * 7 + s)
            pts.append(Vector((math.cos(a) * r, math.sin(a) * r, t * 7.5)))
            radii.append((0.42 - 0.18 * t) * (1.25 if i == 0 else 1.0))
        set_mat(tube(bm, pts, radii, seg=9), 0)
    tube(col, [Vector((0, 0, -0.2)), Vector((0, 0, 7.0))], [1.35, 0.8], seg=12)          # trunk collider
    # buttress roots radiating out over the ground (paths the mouse can climb and run along)
    for k in range(8):
        a = k / 8 * math.tau + rnd.uniform(-0.2, 0.2)
        length = rnd.uniform(3.2, 5.2)
        d = Vector((math.cos(a), math.sin(a), 0))
        pts = curve(d * 1.0 + Vector((0, 0, 0.9)), d * length + Vector((0, 0, -0.08)), Vector((0, 0, -0.35)) + d.cross(Vector((0, 0, 1))) * rnd.uniform(-0.6, 0.6), 8, 0.06, rnd)
        radii = [0.45 * (1 - i / 9) ** 1.3 + 0.05 for i in range(9)]
        set_mat(tube(bm, pts, radii, seg=8), 0)
        tube(col, pts, [r * 0.9 for r in radii], seg=6)
    # great limbs, aerial roots, canopy
    for k in range(5):
        a = k / 5 * math.tau + 0.4
        d = Vector((math.cos(a), math.sin(a), 0))
        start = d * 0.6 + Vector((0, 0, 6.8))
        end = d * rnd.uniform(6.5, 8.5) + Vector((0, 0, rnd.uniform(8.5, 10.5)))
        pts = curve(start, end, Vector((0, 0, 1.0)), 8, 0.15, rnd)
        set_mat(tube(bm, pts, [0.45 - 0.035 * i for i in range(9)], seg=8), 0)
        for j in range(5):                                         # aerial roots hanging from the limb
            p = pts[rnd.randint(2, 7)]
            drop = rnd.uniform(3.5, p.z + 0.1)
            root = curve(p, p + Vector((rnd.uniform(-0.3, 0.3), rnd.uniform(-0.3, 0.3), -drop)), Vector((0.1, 0, 0)), 6, 0.04, rnd)
            set_mat(tube(bm, root, [0.05 - 0.004 * i for i in range(7)], seg=5), 0)
            if p.z - drop < 0.3:                                    # reaches the ground: a rope to climb
                tube(col, root, [0.05] * 7, seg=4)
        for j in range(16):                                        # leaf masses round the limb's outer half
            c = pts[rnd.randint(3, 8)] + Vector((rnd.uniform(-1.6, 1.6), rnd.uniform(-1.6, 1.6), rnd.uniform(0.2, 1.8)))
            r = rnd.uniform(0.9, 1.6)
            res = bmesh.ops.create_icosphere(bm, subdivisions=3, radius=r,
                                             matrix=Matrix.Translation(c) @ Matrix.Diagonal((1, 1, 0.6, 1)))
            for v in res["verts"]:                                  # lumpy foliage, not a ball
                off = v.co - c
                v.co += off.normalized() * r * 0.28 * math.sin(off.x * 5.1 + j) * math.sin(off.y * 4.3) * math.cos(off.z * 6.7)
            set_mat({f for v in res["verts"] for f in v.link_faces}, 1 + j % 2)
    ob = mesh_object("banyan", bm, [bark, leaf, leaf2])
    return ob, [collider("banyan_bark", col)]


def build_rat_house(name="rat_house", w=0.26, d=0.2, h=0.2):
    """A rat family's house between the roots: bark-plank walls, paper windows glowing, straw roof, a round door."""
    wood, straw = cc0_mat("weathered_planks"), cc0_mat("bamboo_wall")
    paper = mat("paper_window", (0.9, 0.6, 0.3), rough=0.8, emit=(1.0, 0.55, 0.2), emit_strength=2.5)
    dark = mat("rat_door", (0.04, 0.025, 0.015), rough=0.9)
    m = Model(name)
    m.box((w, d, h), (0, 0, 0), wood, 0.004)
    m.prism_yz([(-d / 2 - 0.03, h), (d / 2 + 0.03, h), (0, h + 0.13)], -w / 2 - 0.03, w / 2 + 0.03, straw)
    m.cyl(0.035, 0.004, (0.04, -d / 2 - 0.002, 0.045 - 0.002), dark, seg=12, rot=Matrix.Rotation(math.pi / 2, 4, "X"))
    m.box((0.07, 0.006, 0.09), (0.04, -d / 2 - 0.003, 0.0), dark, 0.0)
    for x in (-0.07, ):
        m.box((0.05, 0.006, 0.045), (x, -d / 2 - 0.003, 0.1), paper, 0.0)
    m.box((0.006, 0.05, 0.045), (w / 2 + 0.003, 0.0, 0.1), paper, 0.0)
    return m.build(), [col_box(f"{name}_wood", (w, d, h), (0, 0, 0)), col_box(f"{name}_roof_straw", (w + 0.06, d + 0.06, 0.1), (0, 0, h))]


def build_lantern_string():
    """A string of tiny red wedding lanterns, 2 m long, sagging: hung between roots and houses. Origin = left end."""
    red = mat("lantern_tiny", (0.6, 0.03, 0.02), rough=0.6, emit=(1.0, 0.2, 0.05), emit_strength=3.0)
    cord = mat("cord", (0.05, 0.03, 0.02), rough=1.0)
    bm = bmesh.new()
    pts = curve(Vector((0, 0, 0)), Vector((2.0, 0, 0)), Vector((0, 0, -0.25)), 10)
    set_mat(tube(bm, pts, [0.0025] * 11, seg=4), 0)
    for i in range(1, 10):
        res = bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=6, radius=0.022,
                                        matrix=Matrix.Translation(pts[i] + Vector((0, 0, -0.035))) @ Matrix.Diagonal((1, 1, 1.3, 1)))
        set_mat({f for v in res["verts"] for f in v.link_faces}, 1)
    return mesh_object("lantern_string", bm, [cord, red]), []


def build_root_bridge():
    """A twig-and-twine bridge between two roots, 1.2 m long, 8 cm wide (where cô Út waits). Climbable wood."""
    wood = cc0_mat("weathered_planks")
    twine = mat("twine_b", (0.15, 0.1, 0.05), rough=1.0)
    m = Model("root_bridge")
    for i in range(13):
        m.box((0.08, 0.02, 0.008), (0, -0.6 + i * 0.1 + 0.05, 0.0), wood, 0.001)
    for sx in (-1, 1):
        m.beam((sx * 0.045, -0.6, 0.06), (sx * 0.045, 0.6, 0.06), 0.004, 0.004, twine, 0.0)
    return m.build(), [col_box("root_bridge_wood", (0.08, 1.2, 0.01), (0, 0, 0))]


ART = {"banyan": build_banyan, "rat_house": build_rat_house, "lantern_string": build_lantern_string,
       "root_bridge": build_root_bridge,
       "rat_house_big": lambda: build_rat_house("rat_house_big", 0.36, 0.26, 0.26)}


# ------------------------------------------------------------------ bamboo, gate, houses, cart, stall, đình
def build_bamboo_clump(seed=1, culms=14, height=8.0):
    """A clump of bamboo (tre): curved culms with nodes and leaf sprays. ~1.8 m across, up to 8 m tall. No collider
    (hedges get an invisible box). Leaves are double-sided strips."""
    rnd = random.Random(seed)
    culm = mat("bamboo_culm", (0.3, 0.33, 0.11), rough=0.55)
    node = mat("bamboo_node", (0.16, 0.17, 0.06), rough=0.6)
    leaf = mat("bamboo_leaf", (0.05, 0.13, 0.03), rough=0.75)
    bm = bmesh.new()
    for c in range(culms):
        base = Vector((rnd.uniform(-0.6, 0.6), rnd.uniform(-0.6, 0.6), 0))
        lean = Vector((base.x, base.y, 0)).normalized() * rnd.uniform(0.6, 1.8) if base.length > 0.05 else Vector((0.5, 0, 0))
        h = height * rnd.uniform(0.7, 1.05)
        top = base + lean + Vector((0, 0, h))
        pts = curve(base, top, lean * 0.6, 10)
        r0 = rnd.uniform(0.028, 0.045)
        set_mat(tube(bm, pts, [r0 * (1 - 0.6 * i / 10) for i in range(11)], seg=6), 0)
        for i in range(1, 10):                                    # nodes
            r = r0 * (1.15 - 0.6 * i / 10)
            res = bmesh.ops.create_cone(bm, cap_ends=True, segments=6, radius1=r, radius2=r, depth=0.025,
                                        matrix=Matrix.Translation(pts[i]))
            set_mat({f for v in res["verts"] for f in v.link_faces}, 1)
        for i in range(3, 10):                                    # leaf sprays on the upper part
            p = pts[i]
            for k in range(rnd.randint(9, 14)):
                a = rnd.uniform(0, math.tau)
                d = Vector((math.cos(a), math.sin(a), rnd.uniform(-0.6, -0.1))).normalized()
                q = p + d * rnd.uniform(0.05, 0.3)
                side = d.cross(Vector((0, 0, 1))).normalized() * 0.018
                tip = q + d * rnd.uniform(0.18, 0.3) + Vector((0, 0, -0.06))
                v = [bm.verts.new(x) for x in (q - side, q + side, tip)]
                set_mat([bm.faces.new(v)], 2)
    return mesh_object(f"bamboo_clump_{seed}", bm, [culm, node, leaf]), []


def build_village_gate():
    """Cổng làng: two brick pillars, a tiled roof over a 3 m opening, plank doors (shut, 4.5 cm gap underneath: the
    mouse crawls under). Origin = centre of the opening on the ground; the wall runs along X."""
    brick, wood, roof = cc0_mat("mossy_brick"), cc0_mat("dark_wooden_planks"), cc0_mat("clay_roof_tiles_02")
    red = mat("plaque_red", (0.3, 0.02, 0.015), rough=0.4)
    gold = mat("gold", (0.6, 0.36, 0.06), rough=0.38, metal=0.3)
    m = Model("village_gate")
    cols = []
    for sx in (-1, 1):
        m.box((0.8, 0.8, 3.6), (sx * 2.0, 0, 0), brick, 0.01)
        m.box((1.0, 1.0, 0.15), (sx * 2.0, 0, 3.6), brick, 0.01)
        cols.append(col_box(f"gate_pillar_brick_{sx}", (0.8, 0.8, 3.6), (sx * 2.0, 0, 0)))
    m.box((3.2, 0.6, 0.5), (0, 0, 3.1), brick, 0.01)                          # lintel
    m.box((1.6, 0.06, 0.45), (0, -0.33, 3.12), red, 0.005)                      # plaque
    m.box((1.5, 0.065, 0.02), (0, -0.335, 3.5), gold, 0)
    m.box((1.5, 0.065, 0.02), (0, -0.335, 3.15), gold, 0)
    m.prism_yz([(-0.9, 3.75), (0.9, 3.75), (0.0, 4.5)], -3.0, 3.0, roof)        # roof
    m.box((6.2, 0.2, 0.18), (0, 0, 4.42), roof, 0.02)                          # ridge
    for sx in (-1, 1):
        m.beam((sx * 3.0, 0, 4.45), (sx * 3.35, 0, 4.85), 0.16, 0.16, roof, 0.02)  # upswept ends
        m.box((1.52, 0.1, 2.6), (sx * 0.755, 0, 0.045), wood, 0.004)           # door leaves meet in the middle (no slit);
        cols.append(col_box(f"gate_door_wood_{sx}", (1.52, 0.12, 2.6), (sx * 0.755, 0, 0.045)))   # 4.5 cm gap below
        m.box((0.04, 0.12, 0.04), (sx * 0.15, -0.06, 1.3), gold, 0.002)        # door rings
    cols.append(col_box("gate_lintel_brick", (3.2, 0.6, 0.5), (0, 0, 3.1)))
    return m.build(), cols


def build_house_ruin(seed=2, width=6.0):
    """The front of a dead villager's house: plaster wall on a brick base, a doorway with a fallen door leaf, a window
    with a shutter hanging open, a tiled eave half fallen in. Origin = centre of the wall foot; the front faces -Y."""
    rnd = random.Random(seed)
    plaster, brick = cc0_mat("worn_mossy_plasterwall"), cc0_mat("mossy_brick")
    wood, roof = cc0_mat("weathered_planks"), cc0_mat("clay_roof_tiles_02")
    dark = mat("ruin_dark", (0.015, 0.012, 0.01), rough=1.0)
    m = Model(f"house_ruin_{seed}")
    cols = []
    w, h = width, 2.8
    door_x, win_x = -w * 0.18, w * 0.22
    segs = [(-w / 2, door_x - 0.6), (door_x + 0.6, win_x - 0.55), (win_x + 0.55, w / 2)]
    for i, (a, b) in enumerate(segs):
        m.box((b - a, 0.3, h), ((a + b) / 2, 0, 0), plaster, 0.01)
        cols.append(col_box(f"ruin_wall_plaster_{i}", (b - a, 0.3, h), ((a + b) / 2, 0, 0)))
    m.box((w, 0.34, 0.4), (0, 0, 0), brick, 0.01)                               # brick skirting
    m.box((1.2, 0.3, h - 2.2), (door_x, 0, 2.2), plaster, 0.01)                  # over the door
    m.box((1.1, 0.3, 1.0), (win_x, 0, 0), plaster, 0.01)                        # under the window
    m.box((1.1, 0.3, h - 2.0), (win_x, 0, 2.0), plaster, 0.01)
    cols += [col_box("ruin_over_door_plaster", (1.2, 0.3, 0.6), (door_x, 0, 2.2)),
             col_box("ruin_sill_plaster", (1.1, 0.3, 1.0), (win_x, 0, 0))]
    m.box((1.2, 0.32, 2.2), (door_x, 0.05, 0.0), dark, 0)                        # dark interior behind the openings
    m.box((1.1, 0.32, 1.0), (win_x, 0.05, 1.0), dark, 0)
    m.box((0.5, 0.05, 1.0), (win_x - 0.3, -0.25, 1.0), wood, 0.003, rot_z=0.5)    # one shutter hanging open
    m.beam((door_x + 0.3, -1.2, 0.03), (door_x + 0.3, -0.2, 1.7), 0.9, 0.05, wood, 0.003)   # fallen door leaning
    cols.append(col_box("ruin_door_wood", (0.9, 0.05, 2.0), (door_x + 0.3, -0.7, 0.0)))
    for x in [-w / 2 + 0.25 + i * 0.5 for i in range(int(w / 0.5))]:              # rafters, some gone
        if rnd.random() < 0.75:
            m.beam((x, 0.2, h + 0.4), (x, -0.9, h - 0.1), 0.06, 0.07, wood, 0.002)
    m.beam((-w / 2, 0.2, h + 0.5), (w * 0.15, -0.95, h), w * 0.65, 0.05, roof, 0.0)
    m.beam((w * 0.25, 0.2, h + 0.5), (w * 0.4, -0.7, 0.4), w * 0.3, 0.05, roof, 0.0)     # collapsed part
    cols.append(col_box("ruin_rubble_tile", (w * 0.25, 0.8, 0.3), (w * 0.35, -0.6, 0)))
    return m.build(), cols


def build_ox_cart():
    """Overturned ox cart: bed on its side, one wheel up, shafts in the air. 2.4 x 1.4 x 1.3 m."""
    wood, dark = cc0_mat("weathered_planks"), cc0_mat("dark_wooden_planks")
    m = Model("ox_cart")
    m.box((2.2, 0.08, 1.2), (0, 0.0, 0.0), wood, 0.004)
    for z in (0.1, 1.05):
        m.box((2.2, 0.5, 0.08), (0, -0.29, z), wood, 0.004)
    m.cyl(0.55, 0.08, (-0.3, 0.55, 1.2), dark, seg=24, rot=Matrix.Rotation(0.2, 4, "X"))
    m.cyl(0.07, 0.12, (-0.3, 0.55, 1.18), dark, seg=10, rot=Matrix.Rotation(0.2, 4, "X"))
    m.cyl(0.55, 0.08, (0.4, -0.75, 0.0), dark, seg=24, rot=Matrix.Rotation(math.pi / 2, 4, "X"))
    for sx in (-1, 1):
        m.beam((1.0, sx * 0.4, 0.1), (2.4, sx * 0.4, 1.3), 0.07, 0.07, dark, 0.004)
    return m.build(), [col_box("cart_bed_wood", (2.2, 0.12, 1.2), (0, 0, 0)),
                       col_box("cart_side_wood", (2.2, 0.5, 0.1), (0, -0.29, 0.1))]


def build_market_stall(seed=3):
    """A market stall: four bamboo posts, a plank table at 0.72 m, a sloped straw roof at 1.5-1.8 m. 2.4 x 1.0."""
    rnd = random.Random(seed)
    wood, straw = cc0_mat("weathered_planks"), cc0_mat("bamboo_wall")
    bamboo = mat("bamboo_culm", (0.3, 0.33, 0.11), rough=0.55)
    m = Model(f"market_stall_{seed}")
    cols = []
    for i, (dx, dz) in enumerate([(-1.1, -0.4), (1.1, -0.4), (-1.1, 0.4), (1.1, 0.4)]):
        hgt = 1.5 if dz < 0 else 1.8
        m.cyl(0.035, hgt, (dx, dz, 0), bamboo, seg=8)
        cols.append(col_box(f"stall_post_wood_{i}", (0.07, 0.07, hgt), (dx, dz, 0)))
    m.box((2.4, 1.0, 0.05), (0, 0, 0.7), wood, 0.004)
    m.box((2.3, 0.9, 0.03), (0, 0, 0.22), wood, 0.004)
    cols += [col_box("stall_table_wood", (2.4, 1.0, 0.05), (0, 0, 0.7)), col_box("stall_shelf_wood", (2.3, 0.9, 0.03), (0, 0, 0.22))]
    m.beam((0, -0.7, 1.45), (0, 0.6, 1.85), 2.8, 0.08, straw, 0.0)
    cols.append(col_box("stall_roof_straw", (2.8, 1.3, 0.08), (0, -0.05, 1.6)))
    if rnd.random() < 0.6:
        m.box((0.8, 0.02, 0.5), (rnd.uniform(-0.6, 0.6), 0.52, 1.0), straw, 0.0, rot_z=0.2)
    return m.build(), cols


def build_dinh():
    """The đình (communal house): stone platform with steps, 5 x 2 round columns, lattice doors, a huge tiled hip roof
    with upswept corners (đầu đao) and dragon ridge ends. 18 x 8 m footprint; front faces -Y."""
    stone, wood, roof = cc0_mat("mossy_rock"), cc0_mat("dark_wooden_planks"), cc0_mat("clay_roof_tiles_02")
    lat = mat("lattice", (0.08, 0.035, 0.02), rough=0.7)
    m = Model("dinh")
    cols = []
    m.box((20.0, 9.0, 0.6), (0, 0, 0), stone, 0.02)
    cols.append(col_box("dinh_platform_stone", (20.0, 9.0, 0.6), (0, 0, 0)))
    for i in range(3):                                                          # steps 0.4, 0.2 high
        top = 0.6 - 0.2 * (i + 1)
        if top <= 0:
            break
        m.box((6.0, 0.35, top), (0, -4.5 - 0.35 * i - 0.175, 0), stone, 0.01)
        cols.append(col_box(f"dinh_step_stone_{i}", (6.0, 0.35, top), (0, -4.5 - 0.35 * i - 0.175, 0)))
    for row, y in enumerate((-2.6, 2.6)):
        for x in (-8.0, -4.0, 0.0, 4.0, 8.0):
            m.cyl(0.2, 3.6, (x, y, 0.6), wood, r_top=0.18, seg=14)
            m.cyl(0.3, 0.12, (x, y, 0.6), stone, seg=12)
            cols.append(col_cyl(f"dinh_column_wood_{row}_{int(x)}", 0.2, 3.6, (x, y, 0.6), seg=8))
    m.box((16.6, 0.2, 3.3), (0, 2.8, 0.6), wood, 0.004)                          # back wall
    for x in (-6.0, -2.0, 2.0, 6.0):                                             # lattice doors
        m.box((3.5, 0.08, 2.8), (x, -1.0, 0.6), lat, 0.004)
        cols.append(col_box(f"dinh_door_wood_{int(x)}", (3.5, 0.1, 2.8), (x, -1.0, 0.6)))
    m.box((18.0, 6.2, 0.3), (0, 0, 4.2), wood, 0.004)                            # tie beams / ceiling
    eave, ridge_z = 4.4, 7.4
    m.prism_yz([(-4.6, eave), (4.6, eave), (0.0, ridge_z)], -8.0, 8.0, roof)
    for sx in (-1, 1):
        x0 = sx * 8.0
        bmh = m.bm
        before = set(bmh.faces)
        v = [bmh.verts.new(p) for p in ((x0, -4.6, eave), (x0, 4.6, eave), (x0, 0, ridge_z), (x0 + sx * 2.4, 0, eave))]
        bmh.faces.new((v[0], v[2], v[3]) if sx > 0 else (v[0], v[3], v[2]))
        bmh.faces.new((v[1], v[3], v[2]) if sx > 0 else (v[1], v[2], v[3]))
        m._finish_part(before, roof, 0)
        for sy in (-1, 1):                                                       # upswept corners (đầu đao) at the eave corners
            m.beam((x0, sy * 4.6, eave + 0.05), (x0 + sx * 0.9, sy * 5.5, eave + 1.0), 0.24, 0.24, roof, 0.03)
            m.beam((x0, sy * 4.6, eave + 0.05), (x0 + sx * 1.6, sy * 2.3, ridge_z - 1.5), 0.2, 0.2, roof, 0.02)   # hip ridge
    m.box((16.4, 0.4, 0.4), (0, 0, ridge_z - 0.1), roof, 0.03)                    # ridge
    for sx in (-1, 1):
        m.beam((sx * 8.1, 0, ridge_z), (sx * 8.7, 0, ridge_z + 1.0), 0.3, 0.3, roof, 0.05)   # dragon ends
    cols.append(col_box("dinh_roof_tile", (20.0, 9.5, 3.0), (0, 0, eave)))
    return m.build(), cols


def build_incense_burner():
    """Lư hương: a bronze tripod cauldron with a domed lid on a stone pedestal, incense sticks. 1.0 m wide, 1.6 m."""
    stone = cc0_mat("mossy_rock")
    bronze = mat("bronze", (0.25, 0.17, 0.08), rough=0.35, metal=0.85)
    ember = mat("ember_glow2", (1.0, 0.3, 0.05), emit=(1.0, 0.35, 0.08), emit_strength=6.0)
    stick = mat("incense_stick", (0.25, 0.08, 0.04), 0.9)
    m = Model("incense_burner")
    m.box((1.0, 1.0, 0.8), (0, 0, 0), stone, 0.03)
    m.lathe([(0.0, 0.8), (0.3, 0.82), (0.42, 0.95), (0.4, 1.15), (0.33, 1.2), (0.3, 1.18)], (0, 0, 0), bronze, seg=24)
    m.lathe([(0.32, 1.2), (0.3, 1.35), (0.15, 1.45), (0.04, 1.55), (0.0, 1.58)], (0, 0, 0), bronze, seg=24)
    for a in (0, 120, 240):
        r = math.radians(a)
        m.beam((math.cos(r) * 0.3, math.sin(r) * 0.3, 0.95), (math.cos(r) * 0.36, math.sin(r) * 0.36, 0.8), 0.06, 0.06, bronze, 0.01)
    for i in range(7):
        x = -0.15 + i * 0.05
        m.cyl(0.003, 0.3, (x, 0.0, 1.2), stick, seg=5)
        m.cyl(0.004, 0.01, (x, 0.0, 1.5), ember, seg=5)
    return m.build(), [col_box("burner_stone", (1.0, 1.0, 0.8), (0, 0, 0)), col_cyl("burner_bronze_metal", 0.42, 0.75, (0, 0, 0.8), seg=10)]


def build_stone_dragon():
    """A stone dragon (rồng đá) lying along the đình steps: a long body with three humps and a raised head. 3 m."""
    stone = cc0_mat("mossy_rock")
    bm = bmesh.new()
    pts = [Vector((0, y, 0.2 + 0.25 * max(0.0, math.sin(y * 3.2)))) for y in [i * 0.15 - 1.5 for i in range(21)]]
    pts.append(Vector((0, 1.62, 0.75)))
    pts.append(Vector((0, 1.68, 0.95)))
    set_mat(tube(bm, pts, [0.06 + 0.16 * math.sin(i / 22 * math.pi) for i in range(23)], seg=10), 0)
    res = bmesh.ops.create_icosphere(bm, subdivisions=2, radius=0.22, matrix=Matrix.Translation((0, 1.72, 1.0)) @ Matrix.Diagonal((0.9, 1.4, 0.8, 1)))
    set_mat({f for v in res["verts"] for f in v.link_faces}, 0)
    for sx in (-1, 1):
        res = bmesh.ops.create_cone(bm, cap_ends=True, segments=5, radius1=0.05, radius2=0.0, depth=0.35,
                                    matrix=Matrix.Translation((sx * 0.1, 1.6, 1.25)) @ Matrix.Rotation(-0.6, 4, "X"))
        set_mat({f for v in res["verts"] for f in v.link_faces}, 0)
    return mesh_object("stone_dragon", bm, [stone]), [col_box("dragon_stone", (0.4, 3.4, 0.5), (0, 0.1, 0))]


ART.update({
    "bamboo_clump_1": lambda: build_bamboo_clump(1), "bamboo_clump_2": lambda: build_bamboo_clump(2, 11, 7.0),
    "bamboo_clump_3": lambda: build_bamboo_clump(3, 16, 9.0),
    "village_gate": build_village_gate, "house_ruin_1": lambda: build_house_ruin(2, 6.0),
    "house_ruin_2": lambda: build_house_ruin(5, 7.5), "ox_cart": build_ox_cart,
    "market_stall_1": lambda: build_market_stall(3), "market_stall_2": lambda: build_market_stall(8),
    "dinh": build_dinh, "incense_burner": build_incense_burner, "stone_dragon": build_stone_dragon,
})
