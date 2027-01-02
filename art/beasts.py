"""The rats of the wedding and the cat.   blender -b -P art/beasts.py
One skin over a few bones each, so the game can move them (godot/scripts/beast.gd). Front = -y, feet at z 0. A rat is 1.0 high, the cat 1.0 at the shoulder; the game scales them."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
import bmesh
V = Vector; S = (-1, 1); A = (0, 0, 1, 1); R = random.Random(11)
# ---------- flesh: tapered limbs and lumps melted into one skin ----------
class Flesh:
    def __init__(s): s.bm = bmesh.new()
    def ball(s, c, r): r = (r,)*3 if isinstance(r, (int, float)) else r; bmesh.ops.create_uvsphere(s.bm, u_segments=14, v_segments=9, radius=1, matrix=Matrix.Translation(c) @ Matrix.Diagonal((*r, 1))); return s
    def limb(s, P, n=10):                                       # P = [(x, y, z, radius) ...]
        for p, q in zip(P, P[1:]):
            a, b = V(p[:3]), V(q[:3]); d = b-a; m = Matrix.Translation((a+b)/2) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4()
            bmesh.ops.create_cone(s.bm, cap_ends=True, segments=n, radius1=p[3], radius2=q[3], depth=d.length, matrix=m); s.ball(a, p[3]); s.ball(b, q[3])
        return s
    def skin(s, voxel, tris, smooth=4, cuts=(), push=None):
        me = bpy.data.meshes.new("f"); s.bm.to_mesh(me); o = bpy.data.objects.new("f", me); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active = o
        def mod(k, **a): m = o.modifiers.new("m", k); [setattr(m, x, y) for x, y in a.items()]; return m
        mod("REMESH", mode="VOXEL", voxel_size=voxel); mod("SMOOTH", factor=.5, iterations=smooth)
        for c, d, r in cuts:
            b = bpy.data.meshes.new("c"); x = bmesh.new(); bmesh.ops.create_cube(x, size=1, matrix=Matrix.Translation(c) @ rot(*r) @ Matrix.Diagonal((*d, 1))); x.to_mesh(b); q = bpy.data.objects.new("c", b); bpy.context.scene.collection.objects.link(q); mod("BOOLEAN", object=q, operation="DIFFERENCE", solver="EXACT"); q.hide_render = True
        g = bpy.context.evaluated_depsgraph_get(); e = bpy.data.meshes.new_from_object(o.evaluated_get(g)); o.modifiers.clear(); o.data = e
        if push:
            for v in e.vertices: v.co = push(v.co.copy())
        n = sum(len(p.vertices)-2 for p in e.polygons); mod("DECIMATE", ratio=min(1, tris/n)); g = bpy.context.evaluated_depsgraph_get(); g.update(); e = bpy.data.meshes.new_from_object(o.evaluated_get(g)); bpy.data.objects.remove(o)
        return [v.co.copy() for v in e.vertices], [tuple(p.vertices) for p in e.polygons]
# ---------- one creature ----------
def dist(p, a, b): d = b-a; t = max(0, min(1, (p-a).dot(d)/max(d.length_squared, 1e-9))); return (p-(a+d*t)).length
class Beast:
    def __init__(s, name, bones): s.name = name; s.B = bones; s.v = []; s.f = []; s.m = []; s.uv = []; s.c = []; s.w = []; s.smooth = []      # bones: {name: (parent, head, tail)}
    def add(s, pts, faces, mat, col=(1, 1, 1), bone=None, near=None, uv=None, k=.30, smooth=True):
        b = len(s.v); s.v += [V(p) for p in pts]; z = k
        for p in pts:
            p = V(p)
            if bone: s.w.append([(bone, 1.0)] if isinstance(bone, str) else bone(p))
            else:
                L = sorted((dist(p, V(s.B[n][1]), V(s.B[n][2])), n) for n in near); e = [(1/(d+.012)**4, n) for d, n in L[:3]]; t = sum(x for x, _ in e); s.w.append([(n, x/t) for x, n in e])
            s.c.append(col(p) if callable(col) else col)
        for f in faces:
            q = [V(pts[i]) for i in f]; n = (q[1]-q[0]).cross(q[-1]-q[0]); a = max(range(3), key=lambda i: abs(n[i])); s.f.append(tuple(b+i for i in f)); s.m.append(mat(sum(q, V())/len(q), n.normalized()) if callable(mat) else mat); s.smooth.append(smooth)
            s.uv += uv(f) if uv else [((p.y if a == 0 else p.x)/z, (p.y if a == 2 else p.z)/z) for p in q]
        return s
    def kit_(s, o, bone, col=(1, 1, 1), smooth=False):             # something made with kit.Obj, in world places
        i = 0
        for f, m in zip(o.f, o.m): u_ = o.uv[i:i+len(f)]; i += len(f); s.add([o.v[q] for q in f], [tuple(range(len(f)))], m, col, bone, uv=lambda _, u_=u_: list(u_), smooth=smooth)
        return s
    def cone(s, a, b, r, mat, bone, n=5, col=(1, 1, 1), bend=V((0, 0, 0))):      # a tooth, a claw
        a, b = V(a), V(b); d = (b-a).normalized(); x = d.orthogonal().normalized(); y = d.cross(x); m = (a+b)/2+bend; rings = [[c+(x*math.cos(2*pi*i/n)+y*math.sin(2*pi*i/n))*q for i in range(n)] for c, q in ((a, r), (m, r*.68))]; P = rings[0]+rings[1]+[b]
        return s.add(P, [(i, (i+1) % n, n+(i+1) % n, n+i) for i in range(n)]+[(n+i, n+(i+1) % n, 2*n) for i in range(n)], mat, col, bone, uv=lambda f: [((i % n)/n, 0.02 if i == 2*n else .98 if i < n else .5) for i in f])
    def finish(s):
        ar = bpy.data.armatures.new(s.name+"_rig"); ro = bpy.data.objects.new(s.name, ar); bpy.context.scene.collection.objects.link(ro); bpy.context.view_layer.objects.active = ro; bpy.ops.object.mode_set(mode="EDIT")
        for n, (p, h, t) in s.B.items(): b = ar.edit_bones.new(n); b.head = h; b.tail = t; b.parent = ar.edit_bones[p] if p else None
        bpy.ops.object.mode_set(mode="OBJECT"); me = bpy.data.meshes.new(s.name+"_skin"); me.from_pydata(s.v, [], s.f); names = list(dict.fromkeys(s.m)); [me.materials.append(material(n)) for n in names]
        for p, m, q in zip(me.polygons, s.m, s.smooth): p.material_index = names.index(m); p.use_smooth = q
        l = me.uv_layers.new(name="UVMap"); [setattr(l.data[i], "uv", u) for i, u in enumerate(s.uv)]; ca = me.color_attributes.new("Color", "BYTE_COLOR", "CORNER")
        for lo in me.loops: ca.data[lo.index].color = (*s.c[lo.vertex_index], 1)
        me.color_attributes.active_color = ca; o = bpy.data.objects.new(s.name+"_skin", me); bpy.context.scene.collection.objects.link(o)
        for n in s.B: o.vertex_groups.new(name=n)
        for i, w in enumerate(s.w): [o.vertex_groups[n].add([i], x, "REPLACE") for n, x in w if x > .01]
        o.parent = ro; m = o.modifiers.new("rig", "ARMATURE"); m.object = ro; print("OBJECTS", s.name, "triangles", sum(len(f)-2 for f in s.f), "surfaces", len(names))
def patchy(p, sc=6.0, seed=0): return .5+.25*math.sin(p.x*sc*1.3+seed+2*math.sin(p.z*sc))+.25*math.sin(p.y*sc+1.7*math.sin(p.x*sc*.8+seed))
def ear(b, base, tip, w, bone, col, inner="hide_bare", torn=.0):                 # two thin sheets; the rim has pieces missing
    base, tip = V(base), V(tip); up = tip-base; side = up.cross(V((0, 1, 0))).normalized()*w; n = 7; P = []
    for k in range(n+1): t = k/n*pi; r = 1-torn*(k in (3, 5)); P.append(base+side*math.cos(t)*(1.0-.25*math.sin(t))+up*math.sin(t)*r)
    c = base+up*.30+V((0, .22*w, 0)); pts = P+[c]; F = [(k, k+1, n+1) for k in range(n)]; b.add(pts, F, inner, (.62, .36, .33), bone, smooth=True); b.add([p+V((0, .010, 0)) for p in pts], [f[::-1] for f in F], "pelt_rat", col, bone)
# ---------- the cat ----------
def cat(name="cat", pelt="pelt_cat", base=(.15, .15), sick=True, both=False, stripes=False):      # black and starved; the white one and the tabby are house cats
    B = {"root": (None, (0, .35, 0), (0, .35, .2)), "pelvis": ("root", (0, .78, .90), (0, .95, .86)), "spine": ("root", (0, .78, .92), (0, .38, 1.02)), "chest": ("spine", (0, .38, 1.02), (0, -.12, .92)), "neck": ("chest", (0, -.12, .96), (0, -.46, 1.08)), "head": ("neck", (0, -.46, 1.08), (0, -.80, 1.06)), "jaw": ("head", (0, -.50, .99), (0, -.84, .93))}
    for s, t in ((1, "L"), (-1, "R")):
        B["uarm"+t] = ("chest", (s*.13, -.06, .92), (s*.18, .06, .52)); B["farm"+t] = ("uarm"+t, (s*.18, .06, .52), (s*.165, -.03, .13)); B["hand"+t] = ("farm"+t, (s*.165, -.03, .13), (s*.165, -.20, .03))
        B["thigh"+t] = ("pelvis", (s*.11, .80, .86), (s*.17, .56, .52)); B["shin"+t] = ("thigh"+t, (s*.17, .56, .52), (s*.15, .92, .26)); B["foot"+t] = ("shin"+t, (s*.15, .92, .26), (s*.15, .76, .03))
    T = [(0, .95, .88), (0, 1.14, .78), (0, 1.34, .70), (0, 1.55, .68), (0, 1.76, .74), (0, 1.95, .88)]
    for k in range(5): B[f"tail{k+1}"] = ("pelvis" if k == 0 else f"tail{k}", T[k], T[k+1])
    b = Beast(name, B); f = Flesh(); pale = base[0] > .3
    f.limb([(0, .86, .87, .105), (0, .66, .93, .085), (0, .44, .98, .095), (0, .18, .93, .155), (0, -.06, .90, .150), (0, -.22, .98, .118), (0, -.42, 1.07, .092)], 14)
    f.ball((0, .10, .80), (.145, .26, .17)); [f.ball((s*.095, .02, 1.02), (.070, .13, .100)) for s in S]; f.ball((0, .52, .90), (.07, .18, .09))                                        # a deep chest and no belly
    if not sick: f.ball((0, .42, .86), (.135, .36, .155)); f.ball((0, .80, .88), (.12, .17, .13))
    for k in range(9 if sick else 0): y = .88-.118*k; f.ball((0, y, (.985, 1.0, 1.02, 1.055, 1.07, 1.075, 1.07, 1.05, 1.06)[k]), (.016, .030, .028))           # every bone of the back can be counted
    for s in S:
        for k in range(6 if sick else 0): y = .34-.075*k; f.limb([(s*.02, y+.07, 1.03, .012), (s*.115, y+.03, .96, .014), (s*.145, y, .85, .014), (s*.10, y-.03, .72, .010)], 6)
        f.limb([(s*.075, .05, 1.09, .045), (s*.155, -.04, .90, .092), (s*.185, .06, .53, .056), (s*.165, -.03, .15, .038), (s*.165, -.07, .055, .050)]); f.ball((s*.165, -.13, .038), (.052, .075, .036)); [f.limb([(s*.165+e*.026, -.13, .035, .020), (s*.165+e*.034, -.215, .022, .016)], 7) for e in (-1.4, -.5, .5, 1.4)]
        f.limb([(s*.085, .84, .95, .045), (s*.12, .78, .84, .098), (s*.17, .57, .53, .056), (s*.15, .91, .27, .032), (s*.15, .84, .06, .030)]); f.ball((s*.15, .78, .034), (.046, .085, .032)); [f.limb([(s*.15+e*.024, .76, .032, .018), (s*.15+e*.031, .685, .020, .014)], 7) for e in (-1.4, -.5, .5, 1.4)]
    f.limb([(*T[k], .034-.0045*k) for k in range(6)], 8)
    P, F = f.skin(.017, 2300, 3)
    def col(p):
        k = base[0]+base[1]*patchy(p, 5.5); k *= (.42 if stripes and math.sin(p.y*27+2.2*math.sin(p.z*5)+abs(p.x)*6) > .25 else 1); k *= .72+.28*min(1, max(0, (p.z-.0)/.9)); k *= 1.15 if p.z > 1.0 else 1; bald = sick and patchy(p, 8.5, 3) > .86 and p.z > .35; return (.40, .24, .22) if bald else ((k, k*.97, k*.92) if pale and not stripes else (k, k*.96, k*.95))
    b.add(P, F, pelt, col, None, [n for n in B if n not in ("root", "jaw", "head")]+["head"], k=.42)
    for s in S:
        for e in (-1.4, -.5, .5, 1.4): b.cone((s*.165+e*.035, -.222, .030), (s*.165+e*.040, -.275, -.002), .009, "fang", "handL" if s > 0 else "handR", bend=V((0, 0, .014)), col=(.8, .75, .7)); b.cone((s*.15+e*.032, .682, .026), (s*.15+e*.036, .64, .0), .007, "fang", "footL" if s > 0 else "footR", bend=V((0, 0, .010)), col=(.8, .75, .7))
    # the head: too long in the mouth; the grin goes back to where the ears begin
    h = Flesh(); h.ball((0, -.50, 1.115), (.118, .125, .105)); h.ball((0, -.64, 1.080), (.088, .12, .070)); h.ball((0, -.755, 1.050), (.058, .062, .046)); h.ball((0, -.42, 1.08), (.085, .10, .085))
    for s in S: h.ball((s*.078, -.565, 1.075), (.052, .075, .045)); h.ball((s*.034, -.775, 1.045), (.036, .042, .032)); h.limb([(s*.018, -.66, 1.145, .018), (s*.060, -.60, 1.165, .021), (s*.098, -.535, 1.150, .018)], 7)
    def sock(p):
        for s in S:
            c = V((s*.056, -.640, 1.118)); d = (p-c).length
            if d < .056: p = p+V((-s*.010, .040, 0))*(1-d/.056)**.7
        return p
    P, F = h.skin(.0115, 1250, 3, cuts=[((0, -.72, .945), (.40, .58, .15), (-4, 0, 0))], push=sock)
    def under(p): return p.z < 1.028+.06*(p.y+.72) and p.y < -.44
    def hc(p):
        k = base[0]+.01+base[1]*.8*patchy(p, 11); k *= (.42 if stripes and p.y > -.66 and math.sin(p.x*70+1.5*math.sin(p.z*30)) > .2 and p.z > 1.10 else 1); s = min((p-V((e*.056, -.635, 1.118))).length for e in S); k *= .25 if s < .040 else (.55 if s < .058 else 1)
        if p.y < -.77: k *= .62
        scar = not both and sick and p.x < 0 and abs((p.x+.056)*1.0+(p.z-1.118)*.35) < .010 and p.y < -.50; return (.75, .42, .38) if scar else (k, k*.95, k*.94)
    def hm(c, n): return "maw" if sick and n.z < -.55 and c.z < 1.035 and -.95 < c.y < -.45 else pelt
    b.add(P, F, hm, hc, "head", k=.34)
    j = Flesh(); j.limb([(-.088, -.475, 1.000, .024), (-.064, -.62, .972, .026), (-.028, -.755, .958, .024), (.028, -.755, .958, .024), (.064, -.62, .972, .026), (.088, -.475, 1.000, .024)], 8); j.ball((0, -.62, .957), (.066, .15, .020)); j.ball((0, -.49, .985), (.075, .05, .030))
    P, F = j.skin(.0105, 520, 2); b.add(P, F, lambda c, n: "maw" if sick and n.z > .35 else pelt, hc, "jaw", k=.34)
    b.add([(x*.040*w, y, z) for y, z, w in ((-.52, .998, 1), (-.62, .992, 1.1), (-.72, .985, .8), (-.765, .978, .3)) for x in (-1, 1)], [(2*i, 2*i+1, 2*i+3, 2*i+2) for i in range(3)], "maw", (1, .55, .55), "jaw")
    for s in (S if sick else ()):                                     # teeth: four long ones and far too many small ones
        b.cone((s*.040, -.775, 1.022), (s*.043, -.792, .905), .0115, "fang", "head", 6, bend=V((0, -.012, 0))); b.cone((s*.034, -.770, .972), (s*.034, -.778, 1.050), .009, "fang", "jaw", 6, bend=V((0, -.008, 0)))
        for k in range(11): t = k/10; y = -.752+.29*t; x = .046+.050*t; L = .040*(1-.35*t)*R.uniform(.75, 1.2); b.cone((s*x, y, 1.018+.018*t), (s*(x+.004), y-.004, 1.018+.018*t-L), .0062, "fang", "head", 4)
        for k in range(10): t = k/9; y = -.742+.26*t; x = .034+.050*t; L = .034*(1-.3*t)*R.uniform(.75, 1.2); b.cone((s*x, y, .978+.022*t), (s*(x+.002), y-.004, .978+.022*t+L), .0055, "fang", "jaw", 4)
        [b.cone((s*q, -.800, 1.016), (s*q, -.804, .990), .0035, "fang", "head", 4) for q in (.007, .018, .028)]
    for s in S:
        ok = s > 0 or both; c = V((s*.055, -.648, 1.118)); N = V((s*.34, -.90, .16)).normalized(); X = V((0, 0, 1)).cross(N).normalized(); Y = N.cross(X); rad = .0335; pts = [c+N*.020]; n = 14
        for e, o in ((.6, .015), (1.0, .0)): pts += [c+N*o+(X*math.cos(2*pi*i/n)+Y*math.sin(2*pi*i/n))*rad*e for i in range(n)]
        uv_ = [(.5, .5)]+[(.5+.48*e*math.cos(2*pi*i/n)*(-1), .5+.48*e*math.sin(2*pi*i/n)) for e in (.6, 1.0) for i in range(n)]
        b.add(pts, [(0, 1+i, 1+(i+1) % n) for i in range(n)]+[(1+i, 1+n+i, 1+n+(i+1) % n, 1+(i+1) % n) for i in range(n)], "back_eye" if ok else "eye_blind", (1, 1, 1), "head", uv=lambda f: [uv_[i] for i in f])
        E = [V((s*.030, -.52, 1.205)), V((s*.118, -.49, 1.165)), V((s*.126, -.470, 1.275 if ok else 1.235)), V((s*.075, -.455, 1.19))]; b.add(E, [(0, 1, 2)], "hide_bare", (.12, .065, .06), "head"); b.add(E, [(0, 2, 3), (3, 2, 1)], pelt, (.16, .15, .15) if sick else tuple(base[0]*.9 for _ in S+(1,)), "head")
        for k in range(5): p = V((s*.055, -.765, 1.045+.008*k)); q = p+V((s*R.uniform(.07, .11), .03-.02*k, -.028+.016*k)); b.add([p, p+V((0, 0, .0022)), q], [(0, 1, 2)], "c_cream", (.34, .33, .31), "head")
    b.add([(-.014, -.806, 1.062), (.014, -.806, 1.062), (0, -.814, 1.046), (0, -.800, 1.072)], [(0, 2, 1), (0, 1, 3)], "maw", (.6, .4, .4), "head"); b.finish()
# ---------- a rat in somebody's wedding clothes ----------
def rat(name, tone=(1, 1, 1), robe="robe_red", hat=None, tail=1.0, long=True, bald=.80, patch=False, veil=False):
    B = {"root": (None, (0, .05, 0), (0, .05, .1)), "hips": ("root", (0, .10, .40), (0, .11, .50)), "spine": ("hips", (0, .11, .50), (0, .09, .68)), "chest": ("spine", (0, .09, .68), (0, -.02, .80)), "neck": ("chest", (0, -.02, .80), (0, -.11, .85)), "head": ("neck", (0, -.11, .85), (0, -.40, .80)), "jaw": ("head", (0, -.17, .795), (0, -.34, .755))}
    for s, t in ((1, "L"), (-1, "R")):
        B["arm"+t] = ("chest", (s*.115, .02, .745), (s*.165, .05, .575)); B["fore"+t] = ("arm"+t, (s*.165, .05, .575), (s*.135, -.10, .505)); B["hand"+t] = ("fore"+t, (s*.135, -.10, .505), (s*.125, -.20, .485))
        B["leg"+t] = ("hips", (s*.075, .09, .40), (s*.095, -.03, .22)); B["shin"+t] = ("leg"+t, (s*.095, -.03, .22), (s*.085, .07, .07)); B["foot"+t] = ("shin"+t, (s*.085, .07, .07), (s*.085, -.11, .015))
    T = [(0, .17, .36), (0, .30, .20), (0, .48, .07), (.03, .70, .025), (-.03, .92, .022), (.02, 1.14, .022)]; T = [V(T[0])+(V(p)-V(T[0]))*tail for p in T]; T = [V((p.x, p.y, max(p.z, .022))) for p in T]
    for k in range(5): B[f"tail{k+1}"] = ("hips" if k == 0 else f"tail{k}", T[k], T[k+1])
    b = Beast(name, B); f = Flesh(); f.limb([(0, .11, .40, .115), (0, .12, .54, .120), (0, .09, .69, .105), (0, .0, .79, .075), (0, -.09, .84, .062)], 12)
    for s in S:
        f.limb([(s*.085, .03, .745, .050), (s*.165, .05, .575, .030), (s*.135, -.10, .505, .021), (s*.128, -.145, .495, .024)], 8); f.limb([(s*.07, .09, .39, .075), (s*.095, -.03, .22, .045), (s*.085, .07, .07, .024), (s*.085, .0, .025, .024)], 8)
    P, F = f.skin(.0145, 560 if long else 800, 2); tr, tg, tb = tone
    def col(p): k = .36+.32*patchy(p, 13); q = patchy(p, 17, 4) > bald; return (.74, .46, .42) if q or p.z < .07 else (k*tr, k*tg, k*tb)
    def mat(c, n): return "hide_bare" if c.z < .06 or (c.y < -.085 and c.z < .56 and abs(c.x) > .09) else "pelt_rat"
    b.add(P, F, mat, col, None, [n for n in B if n not in ("root", "jaw", "head") and not n.startswith("tail")], k=.26)
    for s, t in ((1, "L"), (-1, "R")):                                 # hands like ours, only longer; feet like a rat's
        for e in range(4): p = V((s*(.108+.016*e), -.160, .498)); m = p+V((s*(.006*(e-1.5)), -.055, .004)); q = m+V((0, -.040, -.030)); o = Obj("x"); o.tube([p, m, q], .0075, "hide_bare", 5); b.kit_(o, "hand"+t, (1, .78, .72), True); b.cone(q, q+V((0, -.018, -.022)), .005, "fang", "hand"+t, 4, (.7, .6, .5))
        o = Obj("x"); o.tube([(s*.102, -.135, .492), (s*.082, -.165, .482), (s*.080, -.19, .470)], .0075, "hide_bare", 5); b.kit_(o, "hand"+t, (1, .78, .72), True)
        for e in range(4): p = V((s*.085+(e-1.5)*.014, -.01, .018)); q = p+V(((e-1.5)*.012, -.13+.012*abs(e-1.5), -.006)); o = Obj("x"); o.tube([p, q], .0095, "hide_bare", 5); b.kit_(o, "foot"+t, (1, .72, .66), True); b.cone(q, q+V((0, -.028, -.008)), .005, "fang", "foot"+t, 4, (.7, .6, .5))
    o = Flesh(); o.limb([(*T[k], .027-.0038*k) for k in range(6)], 7); P, F = o.skin(.0085 if tail < .7 else .0105, 190, 1); b.add(P, F, "hide_bare", lambda p: (.95, .70, .66), None, [f"tail{k+1}" for k in range(5)], k=.16)
    # the head
    h = Flesh(); h.limb([(0, -.06, .845, .070), (0, -.155, .870, .072), (0, -.26, .840, .050), (0, -.365, .805, .028), (0, -.405, .798, .019)], 12)
    for s in S: h.ball((s*.046, -.185, .842), (.034, .050, .034)); h.ball((s*.022, -.355, .792), (.022, .035, .018)); h.limb([(s*.020, -.235, .890, .010), (s*.052, -.175, .902, .012)], 6)
    def sock(p):
        for s in S:
            c = V((s*.054, -.222, .872)); d = (p-c).length
            if d < .028: p = p+V((-s*.014, .008, 0))*(1-d/.028)**.7
        return p
    P, F = h.skin(.0078, 620, 2, cuts=[((0, -.30, .735), (.3, .34, .09), (-7, 0, 0))], push=sock)
    def hc(p):
        k = .40+.28*patchy(p, 24); s = min((p-V((e*.054, -.222, .872))).length for e in S); k *= .45 if s < .026 else 1; q = patchy(p, 30, 2) > bald+.02 or p.y < -.385; return (.74, .42, .39) if q else (k*tr, k*tg, k*tb)
    b.add(P, F, lambda c, n: "maw" if n.z < -.5 and c.z < .80 and c.y < -.16 else ("hide_bare" if c.y < -.39 else "pelt_rat"), hc, "head", k=.20)
    j = Flesh(); j.limb([(-.030, -.170, .778, .014), (-.010, -.340, .762, .012), (.010, -.340, .762, .012), (.030, -.170, .778, .014)], 6); j.ball((0, -.24, .766), (.026, .09, .010)); P, F = j.skin(.0075, 190, 1); b.add(P, F, lambda c, n: "maw" if n.z > .4 else "pelt_rat", hc, "jaw", k=.20)
    for s in S:
        b.cone((s*.0095, -.392, .784), (s*.0080, -.388, .692), .0105, "fang", "head", 5, (1, .70, .26), V((0, -.016, 0))); b.cone((s*.0075, -.345, .766), (s*.007, -.372, .826), .0080, "fang", "jaw", 5, (1, .70, .26), V((0, -.008, 0)))      # the four gnawing teeth
        o = Obj("x"); o.sheet(lambda u, v, s=s: (s*.052+.0165*math.sin(v*pi)*math.cos(u*2*pi), -.224+.0165*math.sin(v*pi)*math.sin(u*2*pi), .873+.0165*math.cos(v*pi)), 8, 5, "c_black"); b.kit_(o, "head", (.5, .2, .2), True); o = Obj("x"); o.face([(s*.0655, -.242, .874), (s*.0680, -.229, .874), (s*.0680, -.229, .887), (s*.0655, -.242, .887)], "back_eye", (.45, .2, .55, .3)); b.kit_(o, "head")
        if not veil: ear(b, (s*.056, -.115, .915), (s*.100, -.085, .975), .034, "head", (.6*tr, .6*tg, .6*tb), torn=.55 if s > 0 else .28)
        for k in range(6): p = V((s*.026, -.370, .800-.004*k)); q = p+V((s*R.uniform(.05, .09), R.uniform(-.02, .03), .024-.012*k)); b.add([p, p+V((0, 0, .002)), q], [(0, 1, 2)], "c_cream", (.9, .9, .85), "head")
    # clothes: a wedding robe to the ground, or a servant's vest
    n = 16; rows = [(.775, .088, .078, .01), (.74, .145, .120, .035), (.62, .158, .142, .07), (.50, .150, .140, .085), (.36, .175, .165, .075), (.20, .200, .195, .055), (.055, .225, .225, .045)] if long else [(.775, .088, .078, .01), (.74, .145, .120, .035), (.62, .158, .142, .07), (.50, .155, .145, .085), (.38, .172, .158, .085)]
    def rim(z, rx, ry, oy, k): return [V((rx*math.sin(2*pi*i/n)*(1+.03*math.sin(i*2.3+k)*k/3), oy-ry*math.cos(2*pi*i/n)*(1+.04*math.sin(i*3.1+k)*k/3), z+(R.uniform(-.03, .03) if k == len(rows)-1 else 0))) for i in range(n)]
    P = [p for k, r in enumerate(rows) for p in rim(*r, k)]; F = [(k*n+i, k*n+(i+1) % n, (k+1)*n+(i+1) % n, (k+1)*n+i) for k in range(len(rows)-1) for i in range(n)]
    def rw(p):
        if p.z > .70: return [("chest", 1.0)]
        if p.z > .56: return [("chest", .4), ("spine", .6)]
        if p.z > .42: return [("spine", .3), ("hips", .7)]
        q = min(1, max(0, (.42-p.z)/.36))*.55; t = max(-1, min(1, p.x/.12)); return [("hips", 1-q), ("legL", q*(.5+.5*t)), ("legR", q*(.5-.5*t))]
    b.add(P, F, robe, lambda p: (lambda k: (k, k, k))(.62+.38*min(1, p.z/.5)*(.8+.2*math.sin(p.x*40))), rw, k=.34)
    for s, t in ((1, "L"), (-1, "R")):                                  # wide sleeves
        a, e, w = V(B["arm"+t][1]), V(B["arm"+t][2]), V(B["hand"+t][1]); C = [(a, .062), (a.lerp(e, .6), .060), (e, .062), (e.lerp(w, .75), .078 if long else .05)]; C = C if long else C[:3]; P = []
        for k, (c, r) in enumerate(C): d = (C[min(k+1, len(C)-1)][0]-C[max(k-1, 0)][0]).normalized(); x = d.orthogonal().normalized(); y = d.cross(x); P += [c+(x*math.cos(2*pi*i/9)+y*math.sin(2*pi*i/9))*r for i in range(9)]
        b.add(P, [(k*9+i, k*9+(i+1) % 9, (k+1)*9+(i+1) % 9, (k+1)*9+i) for k in range(len(C)-1) for i in range(9)], robe, (.82, .82, .82), None, ["arm"+t, "fore"+t], k=.34)
    if patch: o = Obj("x"); o.face([(-.05, -.082, .60), (.03, -.085, .60), (.03, -.078, .68), (-.05, -.075, .68)], "blanket_army"); b.kit_(o, "chest")
    if hat == "khan": o = Obj("x"); o.tube([(.080*math.sin(a*2*pi/12), -.095-.085*math.cos(a*2*pi/12), .915+.012*math.cos(a*2*pi/12)) for a in range(13)], .020, "robe_blue" if robe != "robe_blue" else "c_black", 6); b.kit_(o, "head", (.8, .8, .8), True)
    if veil:                                                             # the bride: one red cloth over everything; ears and snout lift it
        def cloth(u, v):
            t = u*2*pi; q = v**1.25; r = (.085*min(1, v*3.2)**.55+.075*v); fold = 1+.10*v*math.sin(t*7+1.3*math.sin(t*2)); fr = max(0, math.cos(t))**3
            x = r*1.05*math.sin(t)*fold; y = -.155-r*1.15*math.cos(t)*fold-.155*fr*min(1, v*2.6)*(1-.45*max(0, v-.4)); z = .955-.30*q+.022*v*math.sin(t*5)
            return (x, y, z+sum(.060*math.exp(-((x-e*.075)/.026)**2-((y+.105)/.035)**2) for e in S))
        o = Obj("x"); o.sheet(cloth, 24, 9, "robe_red", uv=(0, 0, 2, 1)); b.kit_(o, "head", (1, .92, .92), True)
    b.finish()
cat(); cat("catwhite", "pelt_white", (.82, .16), False, True); cat("catmuop", "pelt_muop", (.62, .30), False, True, True)
rat("ratred", (.80, .70, .62), "robe_red", "khan"); rat("ratblue", (.62, .58, .56), "robe_blue", "khan"); rat("ratserv", (.95, .78, .62), "robe_green", None, long=False, bald=.72); rat("ratbride", (1, .98, .96), "robe_red", None, veil=True, bald=.95)
rat("coc", (1.0, .84, .66), "blanket_army" if os.path.exists(TEX+"blanket_army.png") else "robe_green", None, tail=.36, long=False, patch=False, bald=.86)
bpy.ops.export_scene.gltf(filepath=ROOT+"/godot/art/beasts.glb", export_format="GLB", export_yup=True, export_apply=False, export_vertex_color="ACTIVE", export_image_format="NONE", export_animations=False, export_normals=True, export_skins=True, export_def_bones=False)
