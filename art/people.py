"""Everybody in the prologue.   blender -b -P art/people.py
Each person is a small tree of parts (hips > torso > head, arms, legs) so the game can move them. Front = -y. Feet at z 0, hips the root."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
TAU = 2*pi; HIP, SHO, THI, SHI, UPA, FOR = .90, .46, .43, .43, .27, .25
def ring(z, rx, ry, oy=0, n=10): return [Vector((rx*math.sin(TAU*(i/n-.5)), oy - ry*math.cos(TAU*(i/n-.5)), z)) for i in range(n+1)]      # starts at the back, i = n/2 is the front
def loft(o, rows, mat, uv=None, n=10, caps=True, skip=None):
    """rows = (z, rx, ry, oy) from the bottom. uv(i, k, p) or wraps the picture once round."""
    G = [ring(*r, *([0] if len(r) == 3 else []), n=n) for r in rows]; m = len(rows)-1; z0, z1 = rows[0][0], rows[-1][0]
    U = uv or (lambda i, p: (i/n, (p.z-z0)/(z1-z0)*.98+.01))
    for k in range(m):
        for i in range(n):
            q = [G[k][i], G[k][i+1], G[k+1][i+1], G[k+1][i]]
            if skip and skip(sum(q, Vector())/4, i): continue
            mm = mat(sum(q, Vector())/4) if callable(mat) else mat; o.face(q, mm, [U(a, p) for a, p in zip((i, i+1, i+1, i), q)])
    if caps:
        mm = mat(G[0][0]) if callable(mat) else mat; mt = mat(G[-1][0]) if callable(mat) else mat; sk = uv is skin_uv; o.face(G[0][:-1][::-1], mm, [(.235, .93) if sk else (.5, .02)]*n); o.face(G[-1][:-1], mt, [(.235, .93) if sk else (.5, .98)]*n)
    return o
HEAD = [(-.012, .020, .024, -.030), (.004, .040, .044, -.022), (.035, .055, .066, -.012), (.075, .066, .080, -.004), (.115, .071, .088, 0), (.155, .074, .092, .004), (.195, .070, .086, .008), (.228, .050, .062, .012), (.246, .018, .024, .014)]
def face_uv(back=.004):
    def U(i, p):
        x = max(-.078, min(.078, p.x)) if p.y < .03 else math.copysign(.071, p.x or 1); return ((x+.08)/.16*.5, .5 + max(.004, min(.246, p.z))/.25*.5)
    return U
def grow(k, dz=0): return [(z*1.0+dz, rx+k, ry+k, oy) for z, rx, ry, oy in HEAD]
def hair(o, kind, mat):
    G = [(.0, .066, .078, .012), (.04, .074, .088, .012), (.08, .080, .096, .010), (.12, .083, .101, .009), (.16, .084, .103, .010), (.20, .078, .096, .012), (.235, .056, .070, .014), (.262, .018, .022, .016), (.265, .001, .001, .016)]
    def cut(front, side, back):          # keep what is above the hair line: front, over the ears, nape
        def f(c, i):
            a = abs(math.atan2(c.x, -c.y)); lim = front if a < .75 else (front + (side-front)*(a-.75)/.55 if a < 1.3 else (side + (back-side)*min(1, (a-1.3)/.8))); return c.z < lim
        return f
    kw = dict(uv=lambda i, p: (i*.23, p.z*4), caps=False, n=14)
    if kind in ("short", "messy", "old", "part"): loft(o, G, mat, skip=cut(.196 if kind != "old" else .222, .135, .05), **kw)
    if kind == "short": o.sheet(lambda u, v: ((u-.5)*.135, -.098-.012*math.sin(v*pi)+.02*abs(u-.5), .232-.045*v-.01*(int(u*6) % 2)), 6, 2, mat)
    if kind == "part": o.sheet(lambda u, v: ((u-.42)*.15, -.096-.010*v, .234-.055*v*(.3+u)), 5, 2, mat)
    if kind == "messy":
        for k in range(26): a = k*2.4; q = .03+.055*(k/26)**.5; c = Vector((q*math.sin(a), .012-q*1.2*math.cos(a), .262-.9*q*q*9)); d = Vector((math.sin(a), -math.cos(a), .9)).normalized()*R.uniform(.03, .055); s = d.cross(Vector((0, 0, 1))).normalized()*.018; o.face([c-s, c+s, c+d], mat, [(0, 0), (.1, 0), (.05, .2)])
        o.sheet(lambda u, v: ((u-.5)*.14, -.100-.008*v, .236-.05*v-.018*(int(u*7) % 2)*v), 7, 1, mat)
    if kind in ("bob", "long", "pony", "bun", "tie"):
        loft(o, G, mat, skip=cut(.192, .10 if kind in ("pony", "bun", "tie") else .0, .03 if kind in ("pony", "bun", "tie") else -.1), **kw); o.sheet(lambda u, v: ((u-.5)*.13, -.099-.006*math.sin(v*pi)+.03*(u-.5)**2, .230-(.036+.03*abs(u-.35))*v), 6, 2, mat)
    if kind == "bob": loft(o, [(-.035, .092, .070, .045), (.02, .092, .094, .025), (.09, .088, .100, .012)], mat, skip=lambda c, i: abs(math.atan2(c.x, -c.y)) < 1.25, uv=kw["uv"], n=14, caps=False)
    if kind == "long": loft(o, [(-.24, .088, .030, .095), (-.12, .094, .045, .080), (.0, .092, .080, .035), (.09, .088, .100, .012)], mat, skip=lambda c, i: abs(math.atan2(c.x, -(c.y-.02))) < 1.35, uv=kw["uv"], n=14, caps=False)
    if kind in ("pony", "bun"):                                                     # loose strands by the ears
        for s in (-1, 1): o.sheet(lambda u, v, s=s: (s*(.076+.006*math.sin(v*pi)), -.066+.030*u*(1-.6*v), .185-(.150 if kind == "pony" else .10)*v), 2, 4, mat); o.sheet(lambda u, v, s=s: (s*(.074+.006*math.sin(v*pi)), -.036-.030*u*(1-.6*v), .185-(.150 if kind == "pony" else .10)*v), 2, 4, mat)
    if kind == "pony": loft(o, [(-.20, .012, .010, .150), (-.10, .030, .022, .150), (.05, .036, .028, .145), (.14, .022, .020, .122), (.165, .010, .010, .10)], mat, uv=kw["uv"], n=6); o.box((0, .118, .138), (.045, .03, .024), "c_red")
    if kind in ("bun", "tie"): o.lathe([(.015, -.035), (.040, -.02), (.046, .005), (.036, .03), (.01, .042)], mat, 8, (0, .125, .10))
def head(o, face, h):
    H = HEAD; U = face_uv(); loft(o, H, face, uv=U, n=14); q = lambda x, z: ((x+.08)/.16*.5, .5+z/.25*.5)
    nw = .0125; A, B, C, D, E = (0, -.092, .138), (-nw, -.086, .094), (nw, -.086, .094), (0, -.112, .098), (0, -.090, .088)     # the nose stands out of the painted face
    o.face([B, D, A], face, [q(-nw, .094), q(0, .1), q(0, .138)]); o.face([D, C, A], face, [q(0, .1), q(nw, .094), q(0, .138)]); o.face([B, E, D], face, [q(-nw, .09), q(0, .088), q(0, .098)]); o.face([E, C, D], face, [q(0, .088), q(nw, .09), q(0, .098)])
    for s in (-1, 1): o.box((s*.078, .010, .098), (.012, .030, .048), face, {k: (face, (.03, .72, .06, .78)) for k in ("front", "back", "left", "right", "top", "bottom")}, .8)
    loft(o, [(-.075, .048, .050, .012), (.0, .046, .048, .010), (.045, .044, .046, .012)], face, uv=lambda i, p: (.02 if i % 2 else .05, .56+p.z*.3), n=8, caps=False)
def limb(o, a, b, r0, r1, mat, n=7, uv=None, bend=0): return loft(o, [(b, r1, r1*.95), ((a+b)/2, (r0+r1)/2*1.03, (r0+r1)/2*1.02), (a-.02, r0, r0), (a+.012, r0*.55, r0*.6)], mat, uv=uv, n=n)
def skin_uv(i, p): return (.235 + .02*(i % 2), .93)
def person(who, face, top, hairs="short", hmat="c_hair", legs="trousers", feet="c_black", tall=1.0, fat=1.0, long=False, woman=False, hat=None, extra=None, skirt=None, bare=False):
    kit.ZONE = who; P = {}; W = 1.0*fat; k = .92 if woman else 1.0; face = "face_"+face; top = "top_"+top
    def part(name, at_, up, draw): o = O(f"{who}_{name}"); draw(o); e = o.put(at(*at_)); P[name] = (e, up); return o
    s_ = .195*k*(.5+.5*W)
    def torso(o):
        w = .165*k*W; b = .108*W*(1.0 if not woman else .96); belly = .02*(W-1)*5
        loft(o, [(-.085, w*1.03, b*1.04), (.06, w*.98, b*(.98+belly), -.01*belly), (.20, w*(.93 if woman else 1.0), b*(.98+belly*1.2), -.02*belly), (.33, w*1.10, b*1.08, -.008 if woman else 0), (.415, w*1.13, b*.92, .004), (.455, w*.90, b*.80, .008), (.488, w*.48, b*.60, .012), (.505, .05, .05, .012)], top, n=12)
        if extra: extra(o)
    def hips(o): loft(o, [(-.12, .146*k*W, .096*W), (-.06, .150*k*W, .098*W), (.03, .120*k*W, .078*W)], legs, n=10)
    part("hips", (0, 0, HIP), None, hips); part("torso", (0, 0, HIP), "hips", torso)
    def hd(o): head(o, face, None); hair(o, hairs, hmat) if hairs else None; hat(o) if hat else None
    part("head", (0, -.004, HIP+.545), "torso", hd)
    for s, t in ((1, "L"), (-1, "R")):                                            # his own left is +x when the front is -y
        def upper(o):
            limb(o, .035, -UPA, .058*(.6+.4*W), .043*(.6+.4*W), top if long else (face if bare else (lambda c: top if c.z > -.135 else face)), uv=(lambda i, p: (.05+.02*(i % 2), .55+p.z) if p.z > -.135 or long else skin_uv(i, p)) if not bare else skin_uv)
            if not long and not bare: loft(o, [(-.165, .058, .056), (-.02, .059, .058), (.032, .036, .040)], top, uv=lambda i, p: (.1+.03*i, .10 if p.z < -.1 else .5), n=7)
        def fore(o):
            m = top if long else face; limb(o, .015, -FOR+.02, .042, .032, m, uv=(lambda i, p: (.05+.02*(i % 2), .5+p.z)) if long else skin_uv)
            U = {q: (face, (.235, .92, .245, .94)) for q in ("front", "back", "left", "right", "top", "bottom")}; o.box((0, -.004, -FOR-.075), (.034, .074, .10), face, U, 1.04); o.box((0, -.010, -FOR-.13), (.026, .062, .06), face, U, 1.12); o.box((0, -.047, -FOR-.07), (.024, .024, .062), face, U)
        part("arm"+t, (s*s_, 0, HIP+.400), "torso", upper); part("fore"+t, (s*s_, 0, HIP+.400-UPA), "arm"+t, fore)
        lw = .082*(.5+.5*W); part("leg"+t, (s*.082*k, 0, HIP-.03), "hips", lambda o: limb(o, .05, -THI, lw, .060, legs, 8)); 
        def shin(o):
            limb(o, .02, -SHI+.03, .060, .052, legs, 8); f = feet
            if f.startswith("sandal"): U = {q: (face, (.235, .92, .245, .94)) for q in ("front", "back", "left", "right", "top")}; o.box((0, -.055, -SHI+.012-.0), (.078, .22, .04), face, U, .8); o.box((0, -.055, -SHI-.012), (.088, .24, .024), "c_blue"); o.box((0, -.09, -SHI+.03), (.086, .05, .026), "c_blue")
            else: o.box((0, -.052, -SHI-.012), (.086, .25, .022), "c_white" if f == "c_blue" else "c_black"); o.box((0, -.052, -SHI+.01), (.084, .242, .055), f, top=.78); o.box((0, .012, -SHI+.05), (.080, .10, .05), f, top=.9)
        part("shin"+t, (s*.082*k, 0, HIP-.03-THI), "leg"+t, shin)
    for n_, (e, up) in P.items():
        if up: w = e.matrix_world.copy(); e.parent = P[up][0]; bpy.context.view_layer.update(); e.matrix_parent_inverse = Matrix(); e.matrix_world = w
    P["hips"][0].scale = (tall,)*3; P["hips"][0].location.z *= tall
def cone(o): o.lathe([(.235, .125), (.12, .215), (.0, .315)], "mat_sedge", 14, (0, .01, 0), caps=False); o.lathe([(.0, .305), (.12, .205), (.235, .125)], "c_cream", 14, (0, .01, 0), caps=False); [o.tube([(s*.075, -.02, .14), (s*.05, -.035, .02), (0, -.045, -.018)], .005, "c_red", 4) for s in (-1, 1)]
def cap(m, badge=False):
    def f(o): o.lathe([(.100, .172), (.108, .20), (.112, .235), (.085, .272), (.0, .284)], m, 12, (0, .010, 0), caps=False); o.sheet(lambda u, v: ((u-.5)*.17, -.085-.075*v*math.sin(u*pi)**.5, .176-.022*v), 6, 1, "c_black" if badge else m); o.box((0, -.103, .205), (.026, .01, .026), "c_yellow") if badge else None
    return f
def scarf(m):                                                                     # tied under the chin
    def f(o): loft(o, [(-.02, .070, .078, .010), (.03, .080, .094, .010), (.09, .089, .106, .010), (.16, .091, .110, .010), (.215, .080, .100, .012), (.255, .050, .062, .014), (.272, .012, .016, .016)], m, skip=lambda c, i: abs(math.atan2(c.x, -c.y)) < .78 and .02 < c.z < .19, uv=lambda i, p: (i*.15, p.z*2), n=14); o.box((0, -.085, -.035), (.05, .03, .035), m)
    return f
def khan(o): o.tube([(.098*math.sin(a*TAU/12), .010-.112*math.cos(a*TAU/12), .195+.012*math.cos(a*TAU/12)) for a in range(13)], .022, "c_blue", 6)
def bag(o): o.box((-.23, .02, -.18), (.09, .28, .24), "c_brown", top=.94); o.box((-.28, .02, -.10), (.012, .26, .15), "c_brown")
def cord(o): o.tube([(-.055, -.05, .49), (-.03, -.122, .40), (0, -.126, .28), (.03, -.122, .40), (.055, -.05, .49)], .004, "c_red", 4); o.box((0, -.128, .20), (.055, .004, .08), "c_white", {"front": ("p_card", (0, 0, 1, 1))} if os.path.exists(TEX+"p_card.png") else None)
def shirt_tail(o): loft(o, [(-.20, .175, .120), (-.05, .170, .112)], "top_baba", n=10, uv=lambda i, p: (i/10, .24+p.z), caps=False)
def apron(o): o.sheet(lambda u, v: ((u-.5)*.34, -.125-.02*math.sin(u*pi), .12-.42*v), 5, 3, "c_green")
def dress(m):
    def f(o): loft(o, [(-.62, .20, .15), (-.30, .185, .13), (-.05, .172, .112)], m, n=10, uv=lambda i, p: (i/10, .55+p.z*.7), caps=False)
    return f
def ao_dai(m):                                                                    # two long panels, open at the sides from the waist
    def f(o):
        for s in (-1, 1): o.sheet(lambda u, v, s=s: ((u-.5)*(.30+.05*v)*-s, s*(.112+.03*v+.012*math.sin(u*pi)), -.02-.80*v), 5, 4, m, (.05, .08, .45, .80))
        o.lathe([(.056, .488), (.052, .525)], m, 10, (0, .008, 0), caps=False)
    return f
person("dung", "dung", "polo", "short", feet="c_blue"); person("long", "long", "tank", "messy", legs="c_blue", feet="sandal", fat=1.12, tall=.97, bare=True); person("tuan", "tuan", "m2", "messy", feet="sandal", tall=1.02)
person("thom", "thom", "baba", "bun", "c_grey", legs="c_black", feet="sandal", tall=.91, fat=1.08, long=True, woman=True, extra=shirt_tail)
person("hanh", "hanh", "hanh", "pony", feet="c_blue", tall=.95, woman=True, extra=bag); person("van", "van", "van", "long", legs="c_white", feet="c_cream", tall=.96, long=True, woman=True, extra=ao_dai("top_van"))
person("guard", "guard", "guard", "old", "c_grey", legs="iron_green", tall=.96, fat=1.15, long=True, hat=cap("iron_green", True)); person("seller", "seller", "seller", "bob", woman=True, tall=.95)
person("watch", "watch", "vest", "part", legs="c_brown", feet="sandal", tall=.97, long=True, hat=cap("c_brown")); person("bread", "bread", "bread", None, legs="c_black", feet="sandal", tall=.94, long=True, woman=True, hat=lambda o: (scarf("towel_blue")(o), cone(o)), extra=apron)
person("driver", "driver", "driver", "short", tall=1.0, fat=1.22); person("hen", "hen", "hen", None, legs="c_black", feet="sandal", tall=.92, long=True, woman=True, hat=scarf("curtain"))
for i, (h, m, fem, l) in enumerate((("long", "polo", 1, 0), ("part", "polo", 0, 0), ("bob", "polo", 1, 0), ("messy", "polo", 0, 0), ("pony", "polo", 1, 0), ("short", "polo", 0, 0))): person(f"stu{i}", f"p{i}", m, h, feet="c_blue" if i % 2 else "c_black", tall=(.94 if fem else 1.0)+.01*i, woman=bool(fem), long=bool(l))
for i, (f, t, h, hm, fem, l, hat, fat) in enumerate((("p6", "m0", "old", "c_hair", 0, 1, None, 1.1), ("p7", "bread", "bun", "c_hair", 1, 1, None, 1.0), ("p8", "m3", "old", "c_grey", 0, 1, cap("c_black"), .95), ("p9", "m1", "part", "c_hair", 0, 1, None, 1.0), ("p5", "m4", "old", "c_hair", 0, 1, cap("c_blue"), 1.05), ("p4", "m2", "long", "c_hair", 1, 1, None, .95), ("p7", "baba", None, "c_hair", 1, 1, scarf("towel_pink"), 1.1), ("p8", "m5", "old", "c_grey", 0, 1, None, 1.0))): person(f"pas{i}", f, t, h, hm, legs="trousers" if not fem else "c_black", feet="sandal" if i % 3 == 0 else "c_black", tall=(.93 if fem else .98), woman=bool(fem), long=bool(l), hat=hat, fat=fat)
for i, (t, h, hat, x) in enumerate((("rags", "old", None, None), ("wed_blue", None, khan, dress("top_wed_blue")), ("m4", None, cone, None), ("wed_red", "bun", khan, dress("top_wed_red")), ("baba", "long", None, shirt_tail), ("m5", "messy", None, None))): person(f"vil{i}", "blur", t, h, legs="c_black" if i % 2 else "c_brown", feet="sandal", tall=.94+.02*(i % 3), long=True, woman=i in (3, 4), hat=hat, extra=x)
def tail(m): return lambda o: loft(o, [(-.20, .175, .120), (-.05, .170, .112)], m, n=10, uv=lambda i, p: (i/10, .24+p.z), caps=False)
person("mum", "mum", "mum", "long", "c_hair", legs="c_black", feet="sandal", tall=.92, long=True, woman=True, extra=tail("top_mum")); person("nb", "nb", "nb", None, legs="c_black", feet="sandal", tall=.93, fat=1.08, long=True, woman=True, hat=scarf("towel_pink"), extra=tail("top_nb"))
person("kid", "p3", "kid", "messy", legs="c_blue", feet="sandal", tall=.64, bare=False); person("kidb", "p4", "kid2", "bob", legs="c_brown", feet="sandal", tall=.60, woman=True)
person("luot", "p7", "rags", "bun", "c_grey", legs="c_black", feet="sandal", tall=.90, fat=1.04, long=True, woman=True, extra=tail("top_rags")); person("chien", "p5", "polo", "messy", legs="c_blue", feet="sandal", tall=.70)
person("dad", "p6", "m1", "old", "c_grey", legs="c_brown", feet="sandal", tall=.98, long=True); person("tham", "p7", "seller", "pony", legs="c_black", feet="sandal", tall=.93, long=True, woman=True, extra=tail("top_seller")); person("ti", "p3", "kid2", "messy", legs="c_blue", feet="sandal", tall=.66)
person("groom", "groom", "wed_red", "short", legs="c_black", feet="c_black", long=True, hat=khan, extra=dress("top_wed_red"))
for o, _ in OBJS:                                                                # soft dark under arms and chin, no ray casting: these move
    me = o.data; ca = me.color_attributes.new("Color", "BYTE_COLOR", "CORNER"); part_ = o.name.split("_")[1]
    for p in me.polygons:
        for li in p.loop_indices: n = p.normal; k = .90 + .10*n.z + (.04 if abs(n.x) < .5 and n.y < 0 else 0); k *= .8 if part_ == "hips" else 1; ca.data[li].color = (k, k, k, 1)
    me.color_attributes.active_color = ca
who = sorted({o.name.split("_")[0] for o, _ in OBJS}); T = {w: sum(len(p.vertices)-2 for o, _ in OBJS for p in o.data.polygons if o.name.startswith(w+"_")) for w in who}
print("OBJECTS people", len(who), "triangles", min(T.values()), "to", max(T.values())); export(ROOT + "/godot/art/people.glb")
