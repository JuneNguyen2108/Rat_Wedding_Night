"""Walls, floors, doors and yard things shared by every place."""
import kit
from kit import *
from props import *
def zone(z, origin=None): kit.ZONE = z; kit.ORIGIN = origin or Matrix()
def wall(p, q, z0, h, a, b, holes=(), th=.2, ua=0, ub=0, inner=None, collide=True):
    """Both faces, the thickness of the openings, and solid boxes. a = face on the left of p->q, b = right. holes (s0, z0, s1, z1)."""
    p, q = Vector((*p, z0)), Vector((*q, z0)); L = (q-p).length; d = (q-p)/L; n = Vector((-d.y, d.x, 0)) * th/2; up = Vector((0, 0, 1)); o = O("wall")
    S = sorted({0, L, *[k for v in holes for k in (v[0], v[2])], *[i*L/max(1, round(L/.4)) for i in range(max(1, round(L/.4)))]}); T = sorted({0, h, *[k for v in holes for k in (v[1], v[3])], *[t for t in (.12, .5, 1.0, 1.6, 2.1, 2.7) if t < h]})
    for s0, s1 in zip(S, S[1:]):
        for t0, t1 in zip(T, T[1:]):
            m = ((s0+s1)/2, (t0+t1)/2)
            if s1-s0 < 1e-5 or any(v[0] < m[0] < v[2] and v[1] < m[1] < v[3] for v in holes): continue
            for tex, sg, u in ((a, 1, ua), (b, -1, ub)):
                if not tex: continue
                P = [p + d*s + up*t + n*sg for s, t in ((s0, t0), (s1, t0), (s1, t1), (s0, t1))]; lift = 3.25-h if tex == "facade" and h < 2 else 0; U = [(u + s/5.0*(-sg), (t+lift)/3.25) for s, t in ((s0, t0), (s1, t0), (s1, t1), (s0, t1))]; o.face(P[::-1] if sg > 0 else P, tex, U[::-1] if sg > 0 else U)
    for s0, t0, s1, t1 in holes:
        for (A, B), nn in ((((s0, t0), (s0, t1)), 1), (((s1, t1), (s1, t0)), 1), (((s0, t1), (s1, t1)), 1), (((s1, t0), (s0, t0)), 1)):
            if A[1] == B[1] == 0: continue
            P = [p + d*A[0] + up*A[1] + n, p + d*B[0] + up*B[1] + n, p + d*B[0] + up*B[1] - n, p + d*A[0] + up*A[1] - n]; o.face(P, inner or a or b)
    for e, sg in ((0, 1), (L, -1)): P = [p + d*e + n*sg, p + d*e - n*sg, p + d*e - n*sg + up*h, p + d*e + n*sg + up*h]; o.face(P, a or b)
    o.put()
    if collide:
        doors = sorted(v for v in holes if v[1] == 0); c = 0; ax = abs(d.x) > .5
        for s0, s1 in zip([0]+[v[2] for v in doors], [v[0] for v in doors]+[L]):
            if s1 - s0 > .02: m = p + d*(s0+s1)/2 + up*h/2; solid("w", None, m, (s1-s0, th, h) if ax else (th, s1-s0, h))
def floor(x0, x1, y0, y1, z, top, under=None, k=.45, th=.15, col=True):
    o = O("slab"); a, b = max(1, round((x1-x0)/k)), max(1, round((y1-y0)/k))
    for i in range(a):
        for q in range(b):
            X = [x0+(x1-x0)*(i+e)/a for e in (0, 1)]; Y = [y0+(y1-y0)*(q+e)/b for e in (0, 1)]
            if top: o.face([(X[0],Y[0],z), (X[1],Y[0],z), (X[1],Y[1],z), (X[0],Y[1],z)], top)
            if under: o.face([(X[0],Y[1],z-th), (X[1],Y[1],z-th), (X[1],Y[0],z-th), (X[0],Y[0],z-th)], under)
    o.put()
    if col: solid("f", None, ((x0+x1)/2, (y0+y1)/2, z-th/2), (x1-x0, y1-y0, th))
def door(name, x, y, z, mat="wood_green", w=.95, rz=0, sticker=None, number=None, swing=0, dy=0):   # leaf with its hinge at the origin, opened by swing
    d = O(name); d.box((w/2, 0, .01), (w, .04, 2.09), mat)
    for s in (1, -1):
        for zz, h in ((.14, .62), (.9, .52), (1.52, .46)): d.box((w/2, s*.022, zz), (w-.26, .008, h), mat); d.box((w/2, s*.027, zz+.05), (w-.36, .006, h-.1), mat)
    d.box((w-.08, -.04, 1.02), (.03, .04, .14), "steel"); d.box((w-.08, .04, 1.02), (.03, .04, .14), "steel"); [d.box((.01, 0, zz), (.03, .06, .09), "rust") for zz in (.25, 1.05, 1.8)]
    if sticker: d.box((w/2, -.03, 1.35), (.22, .003, .28), sticker, {"front": (sticker, (0,0,1,1))})
    return d.put(at(x, y, z, rz=rz+swing))
def plate(k, x, y, z, rz=0): new("plate").box((0, -.008, 0), (.3, .012, .17), "c_blue", {"front": ("plates", (k%4/4+.008, 1-(k//4)/4-.196, (k%4+1)/4-.008, 1-(k//4)/4-.052))}).put(at(x, y, z, rz=rz))
CL = ["shirt_white", "shirt_white", "shirt_blue", "shirt_check", "trousers", "trousers", "c_grey", "blanket_army", "c_black", "shirt_blue", "c_cream", "jacket"]
def laundry(x0, x1, y, z, n, line=True):
    if line: new("washing_line").tube([(x0, y, z+.05), ((x0+x1)/2, y, z), (x1, y, z+.05)], .006, "steel", 4).put()
    for k in range(n):
        x = x0 + (x1-x0)*(k+.5)/n + j(.05); m = R.choice(CL); c = R.random(); zz = z - .02
        if m == "trousers" and c < .8: trousers(at(x, y, zz, rz=j(14)+90*(R.random() < .6)))
        elif c < .72: garment("laundry", at(x, y, zz, rz=R.choice((90, 74, 0, 100, 180))+j(16)), m, R.uniform(.42, .54), R.uniform(.52, .72), .15, long=R.random() < .3)
        elif c < .88: towel(at(x, y, zz+.03, rz=j(10)), R.choice(["towel_pink", "towel_blue"]), .3, .45)
        else: [O(nm("sock")).box((q*.06, 0, -.2), (.05, .015, .2), R.choice(["c_grey", "c_white", "c_black"])).put(at(x, y, zz)) for q in (-1, 1)]
def pot_plant(x, y, z, s=1.0, kind=0):
    m = R.choice(["terracotta", "tin", "c_blue", "c_cream"]); O(nm("flowerpot")).lathe([(.09*s, 0), (.13*s, .2*s), (.14*s, .2*s), (.12*s, .17*s), (0, .16*s)], [m, m, m, "coal"], 9, caps=False).put(at(x, y, z)); p = new("plant"); n = R.randint(9, 15)
    for k in range(n):
        a = k*2.4+j(.3); l = R.uniform(.16, .34)*s; r = R.uniform(.3, 1); p.sheet(lambda u, v: (math.cos(a)*l*v*r+(u-.5)*.05*s*math.sin(a)*math.sin(v*pi*.9+.2), math.sin(a)*l*v*r-(u-.5)*.05*s*math.cos(a)*math.sin(v*pi*.9+.2), .16*s+l*1.2*v-l*.9*v*v*r), 1, 4, "c_green" if k % 4 else "c_yellow")
    p.put(at(x, y, z))
def bicycle(M, m="iron_green"):
    b = new("bicycle"); rr = .32
    for x in (-.5, .5):
        c = [(x + rr*math.cos(a*pi/9), 0, rr + rr*math.sin(a*pi/9)) for a in range(19)]; b.tube(c, .017, "c_black", 5); [b.tube([(x, .012*(-1)**a, rr), (x + (rr-.02)*math.cos(a*pi/8), 0, rr + (rr-.02)*math.sin(a*pi/8))], .0022, "steel", 3) for a in range(16)]; b.tube([(x, -.04, rr), (x, .04, rr)], .02, "steel", 6); b.sheet(lambda u, v, x=x: (x+(rr+.035)*math.cos(.4+u*2.3), (v-.5)*.05, rr+(rr+.035)*math.sin(.4+u*2.3)), 7, 1, m)
    for P in ([(-.5, 0, rr), (-.12, 0, .27), (.36, 0, .72)], [(-.12, 0, .27), (-.22, 0, .82)], [(-.2, 0, .72), (.34, 0, .8)], [(-.5, 0, rr), (-.2, 0, .74)], [(.5, 0, rr), (.36, 0, .72), (.32, 0, .98)]): b.tube(P, .014, m, 5)
    b.tube([(.22, -.26, .98), (.3, -.2, 1.0), (.32, 0, .99), (.3, .2, 1.0), (.22, .26, .98)], .011, "steel", 5); b.box((-.24, 0, .82), (.24, .14, .05), "c_black", top=.8); b.box((-.56, 0, .68), (.36, .13, .02), "rust"); b.tube([(-.12, -.08, .27), (-.12, .08, .27)], .05, "steel", 8); b.tube([(-.12, .08, .27), (-.02, .1, .16)], .009, "steel", 4); b.tube([(-.12, -.08, .27), (-.22, -.1, .38)], .009, "steel", 4); b.box((.44, 0, .78), (.24, .26, .2), "steel", {"top": ("c_black", None)}, 1.2) if R.random() < .5 else b.lathe([(0, 0), (.045, .03), (.045, .05)], "steel", 8, (.4, 0, .84)); return b.put(M)
def stove(x, y, z):                                  # bep than to ong with its honeycomb coals
    O(nm("coal_stove")).lathe([(.15, 0), (.16, .28), (.12, .28), (.11, .2), (0, .2)], ["tin", "terracotta", "terracotta", "coal"], 11, caps=False).box((0, -.16, .04), (.1, .03, .08), "coal").put(at(x, y, z)); 
def coals(x, y, z, n): [new("coal_cake").lathe([(.065, 0), (.065, .1)], "coal", 10).put(at(x+(k%3)*.14+j(.01), y+j(.01), z+(k//3)*.102)) for k in range(n)]
def bulb(x, y, z, l=.35): new("bulb").tube([(0, 0, 0), (0, 0, -l)], .004, "c_black", 3).lathe([(.02, -.05-l), (.02, -l)], "c_black", 7).lathe([(0, -.13-l), (.03, -.1-l), (.018, -.05-l)], "c_white", 8, caps=False).put(at(x, y, z))
def meter(x, y, z, rz=0): new("electric_meter").box((0, -.05, 0), (.17, .1, .23), "c_black", {"front": ("labels", cell(6))}).box((0, -.03, .25), (.12, .06, .08), "c_white").put(at(x, y, z, rz=rz))
def pipe(P, r=.05, m="tin"): new("pipe").tube(P, r, m, 8).put()
def louvre(x0, x1, y, z0, z1, axis="x"):              # slanted concrete slats, as on block B8
    o = new("louvre"); n = int((z1-z0)/.13)
    for k in range(n):
        z = z0 + .06 + k*.13; P = [(x0, -.09, z+.075), (x1, -.09, z+.075), (x1, .09, z), (x0, .09, z)] if axis == "x" else None; o.face([(a, y+b, c) for a, b, c in P], "concrete"); o.face([(a, y+b, c-.02) for a, b, c in P][::-1], "concrete"); o.face([(x0, y-.09, z+.055), (x1, y-.09, z+.055), (x1, y-.09, z+.075), (x0, y-.09, z+.075)], "concrete")
    [o.box((x, y, z0), (.07, .2, z1-z0), "concrete") for x in (x0, (x0+x1)/2, x1)]; o.put()
def shuttered(x0, x1, z, y, closed=True, mat="wood_green"):   # front window of a room seen from the corridor
    frame(nm("room_window"), x0, x1, z+1.0, z+2.2, y, .07, .2, mat).put(); b = new("room_bars"); [b.box((x0+.1+i*.11, y-.04, z+1.05), (.014, .014, 1.1), "rust") for i in range(int((x1-x0-.1)/.11))]; b.put()
    if closed:
        for s in (0, 1): w = (x1-x0-.14)/2; o = new("shutter"); o.box((x0+.07+w*(s+.5), y+.03, z+1.07), (w-.006, .03, 1.06), mat); [o.box((x0+.07+w*(s+.5), y+.012, z+1.14+k*.09), (w-.1, .012, .05), mat) for k in range(10)]; o.put()

def tree(x, y, z0, h, s=1.0, leaf="leaves", n=20, flowers=None):
    O(nm("tree")).tube([(x, y, z0), (x+.05, y+.05, z0+h*.35), (x-.08, y, z0+h*.7), (x+.05, y, z0+h)], .16*s, "bark", 8).put(); solid("tree", None, (x, y, z0+1), (.4, .4, 2)); lv = O(nm("leaves"))
    for k in range(int(n*s)):
        a = k*2.4; r = R.uniform(.4, 2.1)*s; z = z0 + h*R.uniform(.62, 1.08); c = Vector((x+r*math.cos(a), y+r*math.sin(a), z)); w = R.uniform(1.0, 1.7)*s; M = Matrix.Translation(c) @ rot(R.uniform(-50, 50), R.uniform(-30, 30), R.uniform(0, 180)); lv.face([M @ Vector(p) for p in ((-w, -w, 0), (w, -w, 0), (w, w, 0), (-w, w, 0))], leaf, (0, 0, 1, 1))
        if k % 3 == 0: O(nm("branch")).tube([(x, y, z-h*.12), tuple(c)], .035*s, "bark", 5).put()
        if flowers and k % 2 == 0: q = w*.55; lv.face([M @ Vector(p) for p in ((-q, -q, .12), (q, -q, .12), (q, q, .12), (-q, q, .12))], flowers, (0, 0, 1, 1))
    lv.put(shade=False)
def sag(a, b, d, m="c_black", r=.018): a, b = Vector(a), Vector(b); new("power_line").tube([tuple(a.lerp(b, t/9) - Vector((0, 0, d*4*(t/9)*(1-t/9)))) for t in range(10)], r, m, 4).put()
def picture(b, M, tex, w, h, uv=(0, 0, 1, 1), t=.02, edge="wood"): return O(nm(b)).box((0, 0, 0), (w, t, h), edge, {"front": (tex, uv)}).put(M)
def finish(name, look=None, keep=(), limit=60000, merge_=True):
    """Shade, merge, export and report one place. look = data/<look>.json with the things to look at."""
    import json, time; t0 = time.time(); names = {o.name for o, _ in OBJS}; kit.KEEP |= set(keep)
    if look: kit.KEEP |= {n for e in json.load(open(f"{ROOT}/godot/data/{look}.json", encoding="utf-8")) for n in e.get("nodes", [])}
    miss = sorted(n for n in kit.KEEP if n not in names); tris = sum(len(p.vertices)-2 for o, _ in OBJS for p in o.data.polygons)
    corner_shade(); print("OBJECTS", name, len(names), "TRIS", tris, "MATS", len(MATS), "%.0fs" % (time.time()-t0)); print("Error missing", miss) if miss else None
    if merge_: merge()
    export(f"{ROOT}/godot/art/{name}.glb"); json.dump({"total": len(names), "tris": tris, "places": kit.COUNT}, open(f"{ROOT}/godot/data/{name}_objects.json", "w"), indent=1)
def house(x, y, w, d, h, tex, rz, roof="roof_tile", shop=False, z0=0):                    # its front looks to -y before rz
    M = at(x, y, z0, rz=rz); o = O(nm("house")); o.box((0, 0, 0), (w, d, h), tex); o.box((0, 0, h), (w+.3, d+.3, .22), "concrete"); n = max(1, int(w//2.2)); fl = max(1, int(h//3.1))
    if roof == "roof_tile": [o.sheet(lambda u, v, e=e: (-w/2-.3+(w+.6)*u, e*(d/2+.4)*(1-v), h+.15+1.5*v), 6, 3, "roof_tile") for e in (-1, 1)]; [o.face([(e*w/2, -d/2, h+.2), (e*w/2, d/2, h+.2), (e*w/2, 0, h+1.6)], tex) for e in (-1, 1)]
    else: [o.box((e*w/2, 0, h+.2), (.12, d, .7), tex) for e in (-1, 1)]; o.box((0, -d/2, h+.2), (w, .12, .7), tex); o.lathe([(.5, 0), (.5, 1.0), (.1, 1.2)], "steel", 10, (w*.2, 0, h+.6))
    for f in range(fl):
        for k in range(n):
            wx = -w/2+(k+.5)*w/n; z = f*3.1
            if shop and f == 0: o.box((wx, -d/2-.03, .05), (w/n-.35, .06, 2.4), "wood_green" if k % 2 else "tin"); [o.box((wx, -d/2-.075, .2+q*.28), (w/n-.4, .02, .03), "rust") for q in range(8)]; continue
            o.box((wx, -d/2-.03, z+1.0), (1.2, .08, 1.35), "wood_green"); [o.box((wx+e*.29, -d/2-.075, z+1.07), (.5, .02, 1.2), "glass" if (k+f) % 3 else "wood_dark") for e in (-1, 1)]; o.box((wx, -d/2-.25, z+2.42), (1.5, .5, .05), "tin_roof")
            if (k+f) % 2: o.box((wx, -d/2-.3, z+.82), (1.4, .5, .08), "concrete"); [o.box((wx-.65+q*.13, -d/2-.53, z+.9), (.02, .02, .5), "rust") for q in range(11)]
    o.put(M)
