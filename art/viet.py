"""What the houses, lanes and gardens of a northern village are made of: roofs of small tiles, panelled doors, barred windows, gates, bamboo, areca, old trees.
Shared by field.py, lane_v.py and ta_house.py. x along the front, -y is the front, as in ta_house.py."""
import kit
from kit import *
from parts import *
V = random.Random(41); vu = V.uniform
def T3(b): return O(nm(b))
def tiled(x0, x1, y0, y1, z0, z1, m="ngoi", nx=14, ny=6, sag=.07, thick=.05, eave=True, M=None, name="roof", rot_=0):
    """One slope from the eave (y0, z0) up to the ridge (y1, z1): it sags between the trusses, its edge shows the ends of the tiles."""
    M = M or Matrix(); L = math.hypot(y1-y0, z1-z0); f = lambda u, v: (x0+(x1-x0)*u, y0+(y1-y0)*v, z0+(z1-z0)*v - sag*math.sin(pi*v) - .035*math.sin(u*(x1-x0)*1.9+1)*(.4+v*.6) + .05*(2*u-1)**6*(1-v))
    k = SIZE.get(m, 1); o = T3(name); o.sheet(f, nx, ny, m, (0, 0, (x1-x0)/k, L/k)); o.put(M)
    if not eave: return f
    e = T3("eave"); n = max(4, int(abs(x1-x0)/.17)); s = 1 if y1 > y0 else -1
    for i in range(n): u = (i+.5)/n; x, y, z = f(u, 0); e.box((x, y-.015*s+vu(-.012, .012), z-thick+vu(-.006, .010)), (abs(x1-x0)/n-.018, .10, thick), m)
    e.put(M); return f
def ridge(x0, x1, y, z, M=None, r=.09, ends=True):                             # a long roll of lime mortar with a curl at each end
    M = M or Matrix(); o = T3("ridge"); n = max(3, int(abs(x1-x0)/.5)); o.tube([(x0+(x1-x0)*t/n, y, z+.04+.05*(2*t/n-1)**4) for t in range(n+1)], r, "concrete", 6)
    if ends: [o.tube([(x, y, z+.06), (x+e*.16, y, z+.16), (x+e*.20, y, z+.32), (x+e*.08, y, z+.40)], .045, "concrete", 5) for x, e in ((x0, -1), (x1, 1))]
    o.put(M)
def leaf_door(name, w, h, side=1, m="door_board", panels=(.30, .86, 1.42), M=None, put=True):
    """One leaf, hinge at the origin, running to +x*side: frame, boards set back, three rails, iron ring. Thick enough to throw a shadow line."""
    o = O(name); s = side; o.box((s*w/2, 0, 0), (w-.02, .026, h), m)
    for x in (.045, w-.045): o.box((s*x, 0, 0), (.075, .052, h), m)
    for z in (0, *panels, h-.09): o.box((s*w/2, 0, z), (w-.14, .050, .085), m)
    for a, b in zip((0, *panels), (*panels, h-.09)):
        if b-a > .34: o.box((s*w/2, 0, a+.13), (w-.25, .040, b-a-.17), m, None, 1)
    for x in range(1, 4): o.box((s*(w*x/4), -.0145, .10), (.006, .002, h-.2), "coal")
    for z in (.22, h-.30): o.box((s*.06, -.030, z), (.15, .008, .035), "rust")
    o.box((s*(w-.07), -.032, h*.52), (.045, .012, .10), "rust"); o.tube([(s*(w-.07)+.035*math.cos(a), -.045, h*.52-.01+.035*math.sin(a)) for a in [k*pi/4 for k in range(9)]], .005, "rust", 4)
    if put: o.put(M or Matrix())
    return o
def door_case(x, y, z, w, h, M=None, m="post_wood", sill=.10, th=.20):           # posts, lintel with two pegs, a high threshold to step over
    M = M or Matrix(); o = T3("door_case"); [o.box((x+s*(w/2+.045), y, z), (.10, th, h+.08), m) for s in (-1, 1)]; o.box((x, y, z+h), (w+.34, th+.02, .13), m); o.box((x, y, z), (w+.20, th+.03, sill), m) if sill else None; [o.box((x+s*w*.28, y-th/2-.035, z+h+.035), (.07, .07, .07), m) for s in (-1, 1)]; o.put(M)
def song_window(x, y, z, w, h, M=None, shutter=None, n=None):                 # upright turned bars in a heavy frame
    M = M or Matrix(); o = T3("song_window"); [o.box((x+s*w/2, y, z), (.08, .16, h), "post_wood") for s in (-1, 1)]; [o.box((x, y, q), (w+.22, .18, .08), "post_wood") for q in (z-.06, z+h-.02)]; n = n or int(w/.12)
    for k in range(1, n): o.lathe([(.013, 0), (.020, h*.25), (.013, h*.5), (.020, h*.75), (.013, h)], "post_wood", 5, (x-w/2+w*k/n, y, z), caps=False)
    if shutter is not None:
        for s in (-1, 1): c, q = math.cos(shutter), math.sin(shutter); ax = x+s*w/2; o.face([(ax, y-.09, z), (ax+s*c*w/2, y-.09-q*w/2, z), (ax+s*c*w/2, y-.09-q*w/2, z+h), (ax, y-.09, z+h)], "door_board")
    o.put(M)
def farmhouse(x, y, w, d, h, rz=0, z0=0, wall_="wall_old", roof_="ngoi", bays=3, lit=None, porch=True, solid_=False):
    """A whole house for lanes and distance: three bays, porch on posts, panel doors, barred windows, deep sagging roof."""
    M = at(x, y, z0, rz=rz); o = O(nm("farmhouse")); H = h+d*.36; o.box((0, 0, -.5), (w+.5, d+1.5 if porch else d+.4, .62), "da_ong"); k = SIZE.get(wall_, 2.5)
    for s in (-1, 1): o.face([(s*w/2, -s*d/2, .1), (s*w/2, s*d/2, .1), (s*w/2, s*d/2, h), (s*w/2, 0, H-.1), (s*w/2, -s*d/2, h)], wall_, [(0, 0), (d/k, 0), (d/k, h/k), (d/2/k, H/k), (0, h/k)])
    o.box((0, d/2, .1), (w, .16, h), wall_); b = w/bays
    for i in range(bays):
        cx = -w/2+b*(i+.5); mid = i == bays//2
        if mid: [o.box((cx+(k_-1.5)*b*.92/4, -d/2, .15), (b*.90/4, .05, h-.25), "door_board") for k_ in range(4)]; [o.box((cx, -d/2-.03, z), (b*.92, .03, .07), "post_wood") for z in (.2, h*.55, h-.18)]
        else: o.box((cx, -d/2, .1), (b, .14, h), wall_); o.box((cx, -d/2-.09, .95), (b*.46, .04, .85), lit if lit and i == 0 else "coal"); [o.box((cx-b*.22+b*.44*q/6, -d/2-.12, .93), (.03, .03, .9), "post_wood") for q in range(7)]; [o.box((cx, -d/2-.12, z), (b*.56, .06, .06), "post_wood") for z in (.90, 1.82)]
    if porch:
        for i in range(bays+1): px = -w/2+b*i; o.tube([(px, -d/2-.85, .1), (px, -d/2-.85, h-.18)], .06, "post_wood", 6); o.lathe([(.12, .1), (.10, .22)], "concrete", 7, (px, -d/2-.85, 0))
        o.box((0, -d/2-.85, h-.24), (w+.3, .10, .12), "post_wood")
    o.put(M); ov = 1.25 if porch else .55
    tiled(-w/2-.35, w/2+.35, -d/2-ov, 0, h-.30 if porch else h-.12, H, roof_, max(6, int(w)), 5, M=M); tiled(-w/2-.35, w/2+.35, d/2+.55, 0, h-.12, H, roof_, max(6, int(w)), 4, M=M)
    if roof_ == "ngoi": ridge(-w/2-.3, w/2+.3, 0, H, M)
    if solid_: solid("house", None, (x, y, z0+h/2), (w, d, h) if abs(math.sin(math.radians(rz))) < .5 else (d, w, h))
def clump(x, y, z, n=12, h0=6, h1=10, spread=.8, cards=5, lean=1.6, size=1.0):         # bamboo: stems that come out of one foot and bow under their own leaves
    o = O(nm("bamboo"))
    for i in range(n):
        a = i*2.4; r = spread*vu(.1, 1); bx, by = x+math.cos(a)*r, y+math.sin(a)*r; h = vu(h0, h1); lx, ly = math.cos(a)*lean*vu(.4, 1.3), math.sin(a)*lean*vu(.4, 1.3); P = [(bx+lx*(t/6)**2.3, by+ly*(t/6)**2.3, z-.1+h*math.sin(t/6*1.35)/math.sin(1.35)) for t in range(7)]; o.tube(P, vu(.030, .050), "bamboo_stem", 5)
        for q in range(cards+3):
            t = 2.2+3.8*q/(cards+2); k = int(min(5, t)); c = Vector(P[k]).lerp(Vector(P[k+1]), t-k)+Vector((vu(-.3, .3), vu(-.3, .3), vu(-.3, .1))); s = vu(.65, 1.15)*size*(1.15-.35*abs(t-4)/2); b = vu(0, pi); u, v = Vector((math.cos(b), math.sin(b), vu(-.25, .25)))*s, Vector((-math.sin(b)*vu(-.5, .5), math.cos(b)*vu(-.5, .5), 1)).normalized()*s; o.face([c-u-v, c+u-v, c+u+v, c-u+v], "bamboo_leaf", (0, 0, 1, 1))
    for _ in range(n): a = vu(0, 6.28); r = spread*vu(.6, 1.5); M0 = Vector((x+math.cos(a)*r, y+math.sin(a)*r, z)); b = vu(0, pi); u = Vector((math.cos(b), math.sin(b), 0))*.45; o.face([M0-u, M0+u, M0+u+Vector((0, 0, .8)), M0-u+Vector((0, 0, .8))], "tuft", (0, 0, .5, 1))
    o.put(shade=False)
def old_tree(x, y, z, h, r=.30, spread=3.0, n=7, leaf="canopy", bark="bark", cards=9, bare=0.0, cs=1.35, col=True):
    """A trunk that bends, limbs that fork and rise, lumps of leaves at the ends of the twigs."""
    t = O(nm("old_tree")); lv = O(nm("canopy")); P = [Vector((x+.18*h*.12*math.sin(k*1.3+x), y+.18*h*.12*math.cos(k*1.1+y), z-.2+h*.62*k/5)) for k in range(6)]
    for i in range(5): t.tube([P[i], P[i+1]], r*(1.25-.13*i-.12*(i > 0)), bark, 8)
    [t.tube([(x+math.cos(a)*r*2.4, y+math.sin(a)*r*2.4, z-.15), (x+math.cos(a)*r*.8, y+math.sin(a)*r*.8, z+r*1.6)], r*.34, bark, 5) for a in (.3, 1.7, 3.1, 4.4, 5.5)]
    def limb(p, d, L, w, dep):
        m = p+d*L*.55+Vector((0, 0, L*.05)); e = m+(d+Vector((vu(-.35, .35), vu(-.35, .35), vu(.15, .55)))).normalized()*L*.5; t.tube([p, m, e], w, bark, 5)
        if dep: [limb(m if q else e, (d+Vector((vu(-.9, .9), vu(-.9, .9), vu(-.1, .6)))).normalized(), L*vu(.5, .7), w*.55, dep-1) for q in range(2)]
        else:
            for q in range(cards):
                if vu(0, 1) < bare: continue
                c = e+Vector((vu(-1, 1), vu(-1, 1), vu(-.5, .6)))*cs*.75; s = cs*vu(.7, 1.15); M = Matrix.Translation(c) @ rot(vu(-65, 65), vu(-40, 40), vu(0, 360)); lv.face([M @ Vector(p_) for p_ in ((-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0))], leaf, (0, 0, 1, 1))
    for i in range(n): a = i*2.4+vu(-.3, .3); k = 3+i % 3; limb(P[min(5, k)], Vector((math.cos(a), math.sin(a), vu(.35, .9))).normalized(), spread*vu(.75, 1.1)*.62, r*.42, 1)
    t.put(); lv.put(shade=False)
    if col: solid("tree", None, (x, y, z+1), (r*2.2, r*2.2, 2.4))
def areca(x, y, z, h):
    o = O(nm("areca")); o.tube([(x+.05*math.sin(k), y+.04*math.cos(k*1.3), z-.1+h*k/6) for k in range(7)], .075, "concrete", 7); o.tube([(x, y, z+h-.1), (x, y, z+h+.6)], .075, "c_green", 7)
    for k in range(9):
        a = k*2.4; L = vu(1.3, 1.7); up = vu(.4, .9); c, s = math.cos(a), math.sin(a); o.sheet(lambda u, v: (x+c*L*v*.9+(u-.5)*.62*s*math.sin(v*2.6+.3), y+s*L*v*.9-(u-.5)*.62*c*math.sin(v*2.6+.3), z+h+.5+up*math.sin(v*2.4)-.75*v*v-.16*abs(2*u-1)), 2, 6, "banana", (0, 0, 1, 1))
    [o.lathe([(0, -.03), (.022, 0), (0, .035)], "c_green", 5, (x+.16*math.cos(q*1.1), y+.16*math.sin(q*1.1), z+h-.18-.03*(q % 3))) for q in range(12)]; o.put(shade=False)
def banana(x, y, z0, h=1.9, n=8):
    o = T3("banana"); o.tube([(x, y, z0-.1), (x+.04, y, z0+h*.6), (x, y+.03, z0+h)], .11, "bamboo_stem", 7)
    for k in range(n):
        a = k*2.4+vu(-.2, .2); L = vu(1.4, 2.1); w = vu(.20, .28); c, s = math.cos(a), math.sin(a); up = vu(.5, 1.1); dr = vu(.4, .8); o.sheet(lambda u, v: (x+c*L*v*.75-s*(u-.5)*2*w, y+s*L*v*.75+c*(u-.5)*2*w, z0+h-.05+up*math.sin(v*2.3)*.9-dr*v*v-.13*abs(u-.5)), 2, 7, "banana", (0, 0, 1, 1))
    o.put(shade=False)
def tuft(x, y, z, h=.4, w=.3, m="tuft"): o = T3("tuft"); uv = (0, 0, .5, 1) if m == "tuft" else (0, 0, 1, 1); [o.face([(-w*math.cos(q), -w*math.sin(q), 0), (w*math.cos(q), w*math.sin(q), 0), (w*math.cos(q), w*math.sin(q), h), (-w*math.cos(q), -w*math.sin(q), h)], m, uv) for q in (0, 1.05, 2.1)]; o.put(at(x, y, z-.03, rz=vu(0, 180)), shade=False)
def straw_stack(x, y, z, k=1.0):                                               # cây rơm: combed straw round a pole, a hollow where cows ate
    o = O(nm("straw_stack")); o.sheet(lambda u, v: ((1.05*k*(1-.86*v**2.2)+.10*math.sin(v*6)+.05*math.sin(u*44+v*9)-.22*math.exp(-((u-.7)/.09)**2-((v-.22)/.16)**2))*math.cos(u*2*pi), (1.05*k*(1-.86*v**2.2)+.10*math.sin(v*6)+.05*math.sin(u*44+v*9)-.22*math.exp(-((u-.7)/.09)**2-((v-.22)/.16)**2))*math.sin(u*2*pi), 2.7*k*v), 22, 10, "straw", (0, 0, 9, 4)); o.lathe([(.30*k, 2.5*k), (.26*k, 2.62*k), (0, 2.95*k)], "thatch", 9, caps=False); o.tube([(0, 0, 2.6*k), (.03, 0, 3.5*k)], .035, "post_wood", 5)
    [o.tube([(math.cos(a)*1.0*k, math.sin(a)*1.0*k, .05), (math.cos(a+.2)*1.45*k, math.sin(a+.2)*1.45*k, .02)], .012, "straw", 3) for a in [q*.42 for q in range(15)]]; o.put(at(x, y, z)); solid("stack", None, (x, y, z+1), (1.9*k, 1.9*k, 2.4))
# ---------- five kinds of houses, poor to better off: one palette (earth, broken brick, lime, grey leaf, old tile), one bay (about 2.3 m), the same low eaves ----------
def gable_wall(o, x, d, h, H, m, s):
    k = SIZE.get(m, 2.5); o.face([(x, -s*d/2, -.1), (x, s*d/2, -.1), (x, s*d/2, h), (x, 0, H), (x, -s*d/2, h)], m, [(0, 0), (d/k, 0), (d/k, h/k), (d/2/k, H/k), (0, h/k)])
def fringe(x0, x1, y, z, M, s, m="straw", n=None):                              # leaf ends that hang from an eave
    e = T3("eave"); n = n or int((x1-x0)/.09)
    for i in range(n): x = x0+(x1-x0)*(i+.5)/n; e.face([(x-.07, y+.03*s, z+.04), (x+.07, y+.03*s, z+.04), (x+.03+vu(-.04, .04), y-.05*s, z-.08-vu(0, .14)), (x-.05+vu(-.03, .03), y-.04*s, z-.12)], m)
    e.put(M, shade=False)
def roof2(w, d, he, H, over, m, M, back=.5, ends=.35, z_sag=.07):
    n = max(5, int(w)); [tiled(-w/2-ends, w/2+ends, y, 0, z, H, m, n, 5, z_sag, .05, m == "ngoi", M) for y, z in ((-d/2-over, he-.10-over*.16), (d/2+back, he-.10))]
    if m in ("la_co", "thatch"): [fringe(-w/2-ends, w/2+ends, y, z, M, s, "thatch" if m == "thatch" else "la_co") for y, z, s in ((-d/2-over, he-.10-over*.16, 1), (d/2+back, he-.10, -1))]; r = T3("roof_ridge"); r.tube([(-w/2-ends, 0, H), (0, 0, H-.05), (w/2+ends, 0, H)], .11, m, 6); [r.tube([(x, -.30, H-.16), (x+.04, 0, H+.13), (x, .30, H-.16)], .02, "bamboo_stem", 4) for x in [(-w/2)+w*q/4 for q in range(5)]]; r.put(M)
    elif m == "ngoi": ridge(-w/2-ends+.05, w/2+ends-.05, 0, H, M)
    else: T3("roof_ridge").tube([(-w/2-ends, 0, H+.02), (w/2+ends, 0, H+.02)], .07, "concrete", 6).put(M)
def patch(w, d, he, H, m, M, x=0, s=-1, over=.5):                                # a sheet of something else laid over a leak, bricks on it
    a, b = .18, .72; Y = lambda t: s*(d/2+over)*(1-t); Z = lambda t: he-.1+(H-he+.1)*t+.06; o = T3("roof_patch"); k = SIZE.get(m, 2); o.face([(x-.6, Y(a), Z(a)), (x+.6, Y(a), Z(a)), (x+.55, Y(b), Z(b)), (x-.62, Y(b), Z(b))][::1 if s < 0 else -1], m, [(0, 0), (1.2/k, 0), (1.2/k, 1.6/k), (0, 1.6/k)]); [o.box((x+q, Y(t), Z(t)), (.20, .10, .07), "laterite") for q, t in ((-.4, .25), (.3, .3), (.1, .62))]; o.put(M)
def plank_door(o, x, y, w, h, m="door_board", z=0):
    n = max(3, int(w/.19)); [o.box((x-w/2+w*(i+.5)/n, y, z), (w/n-.012, .04, h), m) for i in range(n)]; [o.box((x, y-.03, z+q), (w-.05, .03, .08), "post_wood") for q in (.25, h-.32)]; [o.box((x+s*(w/2+.05), y, z), (.10, .14, h+.1), "post_wood") for s in (-1, 1)]; o.box((x, y, z+h), (w+.3, .16, .11), "post_wood")
def hole(o, x, y, w, h, z, bars=5, lit=None, m="post_wood"): o.box((x, y, z), (w, .05, h), lit or "coal"); [o.box((x-w/2+w*(q+1)/(bars+1), y-.04, z), (.03, .03, h), "bamboo_stem" if m == "bamboo_stem" else "post_wood") for q in range(bars)]; [o.box((x, y-.04, e), (w+.16, .07, .06), "post_wood") for e in (z-.05, z+h)]; [o.box((x+s*(w/2+.04), y-.04, z), (.07, .07, h), "post_wood") for s in (-1, 1)]
def house(kind, x, y, rz=0, z0=0, w=None, lit=None, solid_=False):
    M = at(x, y, z0, rz=rz); o = O(nm("farmhouse"))
    if kind == "rom":                                                           # clay on bamboo, palm leaf almost down to the ground, a door of plaited bamboo
        w = w or 5.2; d = 3.4; h = 1.95; H = 3.55; rf = "la_co" if vu(0, 1) < .6 else "thatch"; o.box((0, -.2, -.5), (w+.7, d+1.3, .60), "yard_earth"); [gable_wall(o, s*w/2, d, h, H-.15, "vach_dat", s) for s in (-1, 1)]; [o.box((0, q*d/2, .05), (w, .10, h), "vach_dat") for q in (-1, 1)]
        o.box((-.5, -d/2-.06, .1), (.86, .03, 1.62), "coal"); o.box((-.08, -d/2-.12, .1), (.80, .03, 1.60), "wattle"); hole(o, w*.30, -d/2-.05, .62, .46, 1.0, 4, lit, "bamboo_stem"); [o.tube([(q, -d/2-.75, .08), (q+.03, -d/2-.72, h-.12)], .05, "bamboo_stem", 6) for q in (-w/2+.1, -w*.17, w*.17, w/2-.1)]; o.tube([(w/2+1.0, .3, -.05), (w/2+.05, .3, 1.75)], .05, "post_wood", 5); o.tube([(w/2+.9, -.8, -.05), (w/2+.05, -.7, 1.6)], .045, "bamboo_stem", 5); o.put(M); roof2(w, d, h, H, .95, rf, M, .7, .55, .16)
    elif kind == "gachvo":                                                      # broken brick, never plastered; tiles and a sheet of fibro where they ran out
        w = w or 6.2; d = 3.7; h = 2.2; H = 3.75; o.box((0, 0, -.5), (w+.3, d+.6, .58), "da_ong"); [gable_wall(o, s*w/2, d, h, H-.1, "wall_gachvo", s) for s in (-1, 1)]; [o.box((0, q*d/2, .05), (w, .20, h), "wall_gachvo") for q in (-1, 1)]; plank_door(o, -w*.12, -d/2-.12, 1.0, 1.82, "door_board", .08); hole(o, w*.30, -d/2-.12, .8, .7, 1.0, 6, lit); hole(o, -w*.38, -d/2-.12, .5, .45, 1.25, 3); [o.box((w*.30+q, -d/2-.10, 1.78), (.9, .12, .09), "post_wood") for q in (0,)]
        o.put(M); rf = "ngoi" if vu(0, 1) < .6 else "fibro"; roof2(w, d, h, H, .55, rf, M, .45, .30); patch(w, d, h, H, "fibro" if rf == "ngoi" else "la_co", M, vu(-w*.3, w*.3)); lean = T3("roof_lean"); lean.sheet(lambda u, v: (w/2+.1+1.7*u, -d/2+.2+(d-.6)*v, 1.95-.42*u+.02*math.sin(v*20)), 3, 6, "fibro"); [lean.tube([(w/2+1.7, q, 0), (w/2+1.7, q, 1.5)], .05, "bamboo_stem", 5) for q in (-d/2+.4, d/2-.6)]; lean.put(M)      # a lean-to for the plough and the wood
        wd = T3("firewood"); [wd.tube([(w/2+.25, -d/2+.6+.13*(q % 9), .06+.12*(q//9)), (w/2+1.1, -d/2+.62+.13*(q % 9), .06+.12*(q//9))], .055, "bark", 5) for q in range(36)]; wd.put(M)
    elif kind == "cap4":                                                        # the "level four" house of the eighties: lime wash, a parapet on the gable, a flat porch on two square pillars
        w = w or 7.0; d = 4.2; h = 2.55; H = 4.05; o.box((0, -.4, -.5), (w+.2, d+1.5, .68), "concrete"); 
        for s in (-1, 1): gable_wall(o, s*w/2, d, h, H+.12, "wall_vang", s); [o.box((s*w/2, q*(d/4), 0), (.16, .02, .02), "wall_vang") for q in (-1, 1)]
        for q in (-1, 1): o.box((0, q*d/2, .05), (w, .18, h), "wall_vang")
        plank_door(o, 0, -d/2-.12, 1.25, 1.95, "door_board", .18); [hole(o, s*w*.31, -d/2-.10, .95, 1.0, .95, 6, lit if s > 0 else None) for s in (-1, 1)]; [o.box((s*w*.31+q*.74, -d/2-.13, .95), (.44, .035, 1.0), "c_teal", None, .62) for s in (-1, 1) for q in (-1, 1)]; [o.box((s*1.45, -d/2-1.0, .15), (.22, .22, 2.2), "wall_vang") for s in (-1, 1)]; [o.box((s*1.45, -d/2-1.0, .15), (.30, .30, .16), "concrete") for s in (-1, 1)]; o.box((0, -d/2-.55, 2.33), (3.4, 1.25, .15), "concrete"); o.box((0, -d/2-1.14, 2.48), (3.4, .09, .30), "wall_vang")
        o.put(M); roof2(w-.1, d, h, H, .28, "ngoi", M, .35, .02, .04); [T3("gable_cap").tube([(s*w/2, -d/2-.3, h-.12), (s*w/2, 0, H+.16), (s*w/2, d/2+.3, h-.12)], .10, "concrete", 5).put(M) for s in (-1, 1)]
    elif kind == "go":                                                          # the one old wooden house: five bays, a front all of boards, gables of laterite
        w = w or 9.6; farm_ = w/5; d = 4.6; h = 2.25; H = 4.35; o.box((0, -.4, -.5), (w+.6, d+2.0, .72), "da_ong"); [gable_wall(o, s*w/2, d, h, H-.1, "da_ong", s) for s in (-1, 1)]; o.box((0, d/2, .1), (w, .25, h), "da_ong")
        for i in range(5):
            cx = -w/2+farm_*(i+.5)
            if i in (0, 4): [o.box((cx-farm_*.44+farm_*.88*(q+.5)/9, -d/2, .75), (.07, .05, 1.25), "door_board") for q in range(9)]; o.box((cx, -d/2+.04, .22), (farm_*.94, .05, h-.4), "coal"); o.box((cx, -d/2, .22), (farm_*.92, .06, .55), "door_board")
            else: [o.box((cx-farm_*.46+farm_*.92*(q+.5)/4, -d/2, .30), (farm_*.92/4-.02, .05, h-.42), "door_board") for q in range(4)]; [o.box((cx, -d/2-.03, z), (farm_*.92, .03, .07), "post_wood") for z in (.42, 1.1, h-.25)]
        o.box((0, -d/2, .2), (w, .16, .14), "post_wood"); [o.tube([(-w/2+farm_*i, -d/2-1.05, .2), (-w/2+farm_*i, -d/2-1.05, h-.2)], .085, "post_wood", 7) for i in range(6)]; [o.lathe([(.16, .2), (.14, .32)], "concrete", 8, (-w/2+farm_*i, -d/2-1.05, 0)) for i in range(6)]; o.box((0, -d/2-1.05, h-.26), (w+.2, .11, .15), "post_wood"); o.put(M); roof2(w, d, h, H, 1.45, "ngoi", M, .6, .38, .10)
    elif kind == "bep":                                                         # kitchen: small, sooty, low
        w = w or 3.0; d = 2.6; h = 1.8; H = 2.95; m = "vach_dat" if vu(0, 1) < .6 else "wall_gachvo"; [gable_wall(o, s*w/2, d, h, H-.1, m, s) for s in (-1, 1)]; [o.box((0, q*d/2, -.05), (w, .12, h+.05), m) for q in (-1, 1)]; o.box((-w*.15, -d/2-.08, 0), (.80, .04, 1.55), "coal"); hole(o, w*.30, -d/2-.06, .4, .35, 1.0, 2, None, "bamboo_stem"); o.box((-w*.15, -d/2-.05, 1.55), (1.1, .10, .10), "post_wood"); o.put(M); roof2(w, d, h, H, .45, "la_co" if m == "vach_dat" else "fibro", M, .4, .35, .10)
    elif kind == "chuong":                                                      # stall on posts: half a wall, a rail, a trough
        w = w or 3.0; d = 2.4; [o.tube([(s*w/2, q*d/2, -.1), (s*w/2, q*d/2, 1.9)], .07, "bark", 6) for s in (-1, 1) for q in (-1, 1)]; [o.box((0, d/2, 0), (w, .16, .95), "wall_gachvo")]; [o.box((s*w/2, 0, 0), (.16, d, .95), "wall_gachvo") for s in (-1, 1)]; [o.tube([(-w/2-.1, -d/2, z), (w/2+.1, -d/2, z+.03)], .035, "bamboo_stem", 5) for z in (.45, .85, 1.2)]; o.box((.5, -d/2+.3, 0), (.9, .35, .30), "concrete"); o.sheet(lambda u, v: (-w/2+w*u, -d/2+d*v, .03+.04*math.sin(u*19)*math.sin(v*17)), 5, 4, "straw"); o.put(M); roof2(w, d, 1.9, 2.6, .4, "la_co", M, .4, .3, .10)
    else: return farmhouse(x, y, w or 7.2, 3.9, 2.3, rz, z0, "wall_old", "ngoi", 3, lit, True, solid_)
    if solid_: solid("house", None, (x, y, z0+h/2), (w, d, h) if abs(math.sin(math.radians(rz))) < .5 else (d, w, h))
def gachvo(x, y, z, r, rz=None, dz=.012, zf=None):                               # broken brick trodden into the ground where rain makes it soft
    rz = vu(0, 360) if rz is None else rz; c, s = math.cos(math.radians(rz)), math.sin(math.radians(rz)); o = T3("gachvo"); n = 4
    def f(u, v): a, b = (u-.5)*2*r, (v-.5)*2*r; X, Y = x+a*c-b*s, y+a*s+b*c; return X, Y, (zf(X, Y) if zf else z)+dz
    o.sheet(f, n, n, "stain_gachvo", (0, 0, 1, 1)); o.put(shade=False)
def home(kind, x, y, rz=0, zf=lambda a, b: 0.0, rich=1, side=1, lit=None, w=None):
    """A whole homestead, everything where a farmer puts it: earth yard in front of the door, kitchen square to the house, stall downwind, straw next to the stall, two areca
    palms before the front, bananas behind the kitchen where the washing water runs, a jar under the eave."""
    M = at(x, y, 0, rz=rz); p = lambda a, b: (lambda v: (v.x, v.y))(M @ Vector((a, b, 0))); z = zf(x, y); house(kind, x, y, rz, z+.05, w, lit); W_ = w or {"rom": 5.2, "gachvo": 6.2, "cap4": 7.0, "go": 9.6}.get(kind, 7.2)
    kx, ky = p(side*(W_/2+1.9), -3.6); house("bep", kx, ky, rz-side*90, zf(kx, ky)); g = T3("ground_home"); g.sheet(lambda u, v: (lambda q: (*q, zf(*q)+.03))(p((u-.5)*(W_+3.2), -1.6-6.2*v)), 6, 6, "yard_earth"); g.put()
    if kind != "rom": [gachvo(*p(a, b), 0, r, zf=zf, dz=.05) for a, b, r in ((0, -3.2, 1.2), (side*2.2, -4.2, 1.0))]
    if kind != "cap4": sx, sy = p(-side*(W_/2+1.6), -4.6); house("chuong", sx, sy, rz+side*90, zf(sx, sy)); sx, sy = p(-side*(W_/2+1.2), -8.0); straw_stack(sx, sy, zf(sx, sy)-.05, vu(.75, 1.0))
    for a in (-1.6, 1.9): q = p(a, -7.4); areca(*q, zf(*q), vu(5.6, 8.0))
    for a, b in ((side*(W_/2+3.6), -2.4), (side*(W_/2+3.9), -4.3)): q = p(a, b); banana(*q, zf(*q), vu(1.6, 2.3))
    q = p(side*(W_/2-.4), -2.9); T3("jar").lathe([(.22, 0), (.36, .28), (.34, .52), (.22, .68), (.25, .72), (.20, .72), (.18, .64), (0, .60)], ["terracotta"]*5+["soot"]*2, 11, caps=False).put(at(*q, zf(*q)))

