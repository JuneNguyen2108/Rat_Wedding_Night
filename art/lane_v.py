"""The real lane of Bồ Hóng: forty metres, two versions (lane_v0, lane_v1) that scripts/village.gd sets one behind the other.   blender -b -P art/lane_v.py
Same axes, gate places and leaf names as the dreamt lane (art/lane.py), so that he recognises it; everything else is as in the old villages of the north: walls of laterite and
earth, brick laid on edge, gates with a roof of their own, three-bay houses behind the walls, areca, bamboo. Looked at for it: docs/reference/village (never used as textures)."""
import sys, os; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); from importlib import import_module
import kit; from kit import *
from parts import *
import viet; from viet import *
W = 1.75; L = 40.0; GATES = [(-1, 4.4), (1, 7.8), (-1, 13.0), (1, 16.2), (-1, 21.5), (1, 26.8), (-1, 32.4), (1, 35.6)]
def rut(x, y): return -.045*math.exp(-((abs(x)-.62)/.22)**2) + .03*math.exp(-(x/.35)**2) + .012*math.sin(y*2*pi/5+x*3) + .07*max(0, abs(x)-1.35)
def blot(x, y, z): k = .66+.34*(.5+.27*math.sin(y*1.31+2*math.sin(z*1.7+y*.4))+.23*math.sin(y*.47+z*2.1)); g = .5+.5*math.sin(y*.83+z*.9); return k, k*(.96+.04*g), k*(.88+.06*g)
def build(v):
    g = random.Random(50+v); u = g.uniform; viet.V.seed(9+v); KEEP_ = []
    kit.TONE.update({"wall": blot, "gate": blot, "farmhouse": lambda x, y, z: (lambda k: (k[0]*.9, k[1]*.9, k[2]*.86))(blot(x, y+x, z)), "roof": lambda x, y, z: (lambda k: (k, k, k))(.62+.38*(.5+.5*math.sin(x*1.1+2*math.sin(y*.9)))), "ground": lambda x, y, z: (lambda k: (k, k, k*.95))(.64+.36*(.5+.5*math.sin(y*.8+3*math.sin(x*1.3+y*.21)))), "banana": lambda x, y, z: (.80, .56, .85)})
    kit.ZONE = "lane"; E_ = [-2.6, -2.1, -1.75, -1.45, -1.22, -.95, -.62, -.3, 0, .3, .62, .95, 1.22, 1.45, 1.75, 2.1, 2.6]; o = O("ground")
    for j_ in range(80):
        y0, y1 = L*j_/80, L*(j_+1)/80
        for a, b in zip(E_, E_[1:]):
            m = "yard_earth"; k = 40/12; P = [(a, y0), (b, y0), (b, y1), (a, y1)]; o.face([(x, y, rut(x, y)) for x, y in P], m, [(x/k, y/k) for x, y in P])
    o.put(); solid("ground", None, (0, L/2, -.1), (9, L+2, .2)); [solid("side", None, (s*(W+.25), L/2, 1.2), (.3, L+2, 2.4)) for s in (-1, 1)]
    # earth, and broken brick thrown into the holes: a good deal before a rich gate, none before a poor one
    for k, (x, y, r) in enumerate([(.1, 2.6, 1.15), (-.5, 4.4, 1.0), (.4, 7.6, 1.2), (.9, 9.2, .8), (-.3, 12.6, 1.15), (-.8, 14.4, .8), (.5, 18.8, .9), (-.4, 21.6, 1.2), (.2, 23.4, 1.0), (.7, 26.9, 1.1), (-.6, 30.2, .8), (-.2, 32.5, 1.15), (.5, 35.5, 1.1), (-.1, 38.2, .9)]): y = min(38.7, max(1.3, y+(1.3 if v else 0)*((k % 3)-1))); gachvo(x*(-1 if v else 1), y, 0, r, zf=rut, dz=.008+.002*(k % 3))
    for k in range(60): s = g.choice((-1, 1)); y = u(0, L); x = s*u(1.0, 1.5); O(nm("lane_brick")).box((0, 0, -.03), (u(.07, .16), u(.05, .10), .055), "laterite").put(at(x, y, rut(x, y)+.006, rz=u(0, 180), rx=u(-8, 8)))            # halves and quarters kicked to the side
    # ---------- walls ----------
    def cap(x, ya, yb, H, m="ngoi"):
        for q in (-1, 1): tiled(-(yb-ya)/2, (yb-ya)/2, -.30, 0, 0, .17, m, max(2, int((yb-ya)/.8)), 2, .0, .035, True, at(x, (ya+yb)/2, H, rz=90 if q > 0 else -90), "roof_cap")
        ridge(-(yb-ya)/2, (yb-ya)/2, 0, .13, at(x, (ya+yb)/2, H, rz=90), .055, False)
    def run(ya, yb, s, mat, h=1.8, broken=0, tiles=True, foot=True):
        n = max(2, round((yb-ya)/.32)); o = O(nm("wall")); x = s*(W+.12); k = SIZE.get(mat, .5); t = .32; hh = []
        for i in range(n+1): y = ya+(yb-ya)*i/n; d = max(0, 1-abs((i/n-.5)*2.6)) if broken else 0; hh.append(h+.025*math.sin(y*1.7)-broken*d-(.10*u(0, 1) if d > .02 else 0))
        bow = lambda y, z: s*.035*math.sin(y*.9+s)*z/1.8
        for i in range(n):
            a, b = ya+(yb-ya)*i/n, ya+(yb-ya)*(i+1)/n; h0, h1 = hh[i], hh[i+1]
            for q in range(3): z0, z1 = q/3, (q+1)/3; P = [(a, h0*z0), (b, h1*z0), (b, h1*z1), (a, h0*z1)]; o.face([(x+bow(y, z)+s*.03*z/1.8, y, z) for y, z in P], mat, [(y/k, z/k) for y, z in P])
            o.face([(x+s*t, a, 0), (x+s*t, b, 0), (x+s*t, b, h1), (x+s*t, a, h0)], mat, [(a/k, 0), (b/k, 0), (b/k, h1/k), (a/k, h0/k)]); o.face([(x+bow(a, h0)+s*.03, a, h0), (x+bow(b, h1)+s*.03, b, h1), (x+s*t, b, h1), (x+s*t, a, h0)], mat)
        o.put()
        if foot: b_ = O(nm("wall_foot")); [b_.box((x+s*.02+u(-.012, .012), ya+(yb-ya)*(i+.5)/(n//2), -.05), (.16+u(0, .04), (yb-ya)/(n//2)-.02, .24+u(0, .10)), "da_ong" if mat != "da_ong" else "concrete") for i in range(n//2)]; b_.put()
        if tiles and not broken: cap(x+s*.14, ya, yb, h-.02, "ngoi" if mat != "vach_dat" else "la_co")
        if broken: [O(nm("wall_rubble")).box((0, 0, 0), (u(.10, .24), u(.08, .18), u(.06, .14)), mat).put(at(s*u(1.35, 1.7), (ya+yb)/2+u(-.7, .7), .02, rx=u(-20, 20), ry=u(-20, 20), rz=u(0, 180))) for _ in range(9)]
        for _ in range(int((yb-ya)*2.2)): y = u(ya, yb); tuft(s*u(1.50, 1.62), y, .03, u(.16, .42), u(.12, .24), g.choice(("tuft", "tuft", "fern")))
        for _ in range(int((yb-ya)*.5)): y = u(ya, yb); (tuft(x+s*.1, y, h+.12, u(.12, .26), u(.10, .18), "fern") if not broken else None)
    def fence(ya, yb, s):                                                       # split bamboo, so that the yard behind can be seen through it
        x = s*(W+.14); o = O(nm("wall_fence")); n = int((yb-ya)/.105)
        for i in range(n): y = ya+(yb-ya)*(i+.5)/n; h = 1.45+u(-.12, .16); o.box((x+u(-.012, .012), y, -.05), (.014, .052, h), "bamboo_stem", None, .8) if i % 11 != 7 else None
        [o.tube([(x-s*.02, ya, z), (x-s*.02, (ya+yb)/2, z-.03), (x-s*.02, yb, z)], .019, "bamboo_stem", 5) for z in (.35, 1.15)]; [o.tube([(x+s*.05, y, -.1), (x+s*.05, y, 1.72)], .042, "bamboo_stem", 6) for y in np_arange(ya, yb, 1.3)]; o.put()
        for _ in range(int((yb-ya)*3)): tuft(s*u(1.52, 1.72), u(ya, yb), .03, u(.2, .5), u(.14, .26))
    def np_arange(a, b, st): r = []; [r.append(a+st*i) for i in range(int((b-a)/st)+1)]; return r+[b]
    # ---------- gates ----------
    def leaves_(k, s, y, style):
        for t, tag in ((-1, "a"), (1, "b")):
            n = f"leaf_{k}{tag}"; KEEP_.append(n); x = s*(W+.28); d = leaf_door(n, .605, 2.2, t*s, "door_board" if style % 3 else "door_old", (.34, 1.02, 1.62), put=False); Mz = rot(0, 0, -90*s); d.v = [Mz @ p for p in d.v]; d.put(at(x-s*.12, y+t*.61, .06))
    def gate(k, s, y, style):
        x = s*(W+.28); o = O(nm("gate")); leaves_(k, s, y, style); [o.box((x, y+t*.655, 0), (.17, .10, 2.36), "post_wood") for t in (-1, 1)]; o.box((x, y, 2.26), (.19, 1.46, .13), "post_wood"); o.box((x-s*.05, y, 0), (.24, 1.24, .085), "post_wood"); o.box((x-s*.26, y, -.02), (.42, 1.5, .07), "concrete")
        if style == 0:                                                          # tall brick gate with two roofs, one above the other
            [o.box((x, y+t*.90, 0), (.52, .40, 2.75), "wall_old") for t in (-1, 1)]; [o.box((x, y+t*.90, 0), (.60, .48, .40), "da_ong") for t in (-1, 1)]; o.box((x, y, 2.39), (.50, 1.42, .36), "wall_old"); o.box((x, y, 2.75), (.62, 2.36, .08), "concrete"); o.box((x, y, 3.12), (.40, 1.5, .46), "wall_old"); [o.box((x-s*.21, y+t*.36, 3.20), (.02, .34, .26), "soot") for t in (-1, 1)]; o.box((x, y, 3.58), (.50, 1.64, .06), "concrete")
            for wd, z, r in ((1.32, 2.83, .62), (.95, 3.64, .52)): [tiled(-wd, wd, -r, 0, 0, .34, "ngoi", 7, 3, .03, .04, True, at(x, y, z, rz=90 if q > 0 else -90)) for q in (-1, 1)]; ridge(-wd+.05, wd-.05, 0, .33, at(x, y, z, rz=90), .06)
        elif style == 1:                                                        # two posts and a hat of thatch
            [o.tube([(x+s*.05, y+t*.86, -.1), (x+s*.03, y+t*.86, 2.5)], .085, "post_wood", 7) for t in (-1, 1)]; [o.tube([(x+q*.40, y-1.2, 2.42), (x+q*.40, y+1.2, 2.42)], .035, "bamboo_stem", 5) for q in (-1, 1)]; [o.box((x, y+t*.98, 0), (.30, .26, 1.95), "da_ong") for t in (-1, 1)]
            for q in (-1, 1): tiled(-1.35, 1.35, -.78, 0, 2.26, 2.98, "thatch", 9, 4, .05, .05, False, at(x, y, 0, rz=90 if q > 0 else -90)); e = O(nm("roof_fringe")); [e.face([(x+q*(.76+u(0, .05)), y-1.35+.09*i, 2.32), (x+q*.76, y-1.35+.09*i+.10, 2.32), (x+q*(.80+u(0, .05)), y-1.35+.09*i+u(0, .1), 2.32-u(.10, .24))], "straw") for i in range(30)]; e.put()
            r = O(nm("roof_ridge")); r.tube([(x, y-1.38, 2.98), (x, y, 2.95), (x, y+1.38, 2.98)], .085, "thatch", 6); [r.tube([(x-.24, y+a, 2.80), (x+.05, y+a, 3.08), (x+.10, y+a, 3.12)], .018, "bamboo_stem", 4) for a in (-.9, -.3, .3, .9)]; r.put()
        elif style == 2:                                                        # an arch of laterite with grass on its head
            [o.box((x, y+t*.96, 0), (.56, .52, 2.36), "da_ong") for t in (-1, 1)]; n = 9
            for i in range(n): a0, a1 = pi*i/n, pi*(i+1)/n; R0, R1 = .70, 1.22; f = lambda r, a: (y-math.cos(a)*r, 2.30+math.sin(a)*r*.62); P = [f(R0, a0), f(R0, a1), f(R1, a1), f(R1, a0)]; [o.face([(xx, p[0], p[1]) for p in P], "da_ong") for xx in (x-.28, x+.28)]; o.face([(x-.28, *P[3]), (x+.28, *P[3]), (x+.28, *P[2]), (x-.28, *P[2])], "da_ong"); o.face([(x-.28, *P[0]), (x+.28, *P[0]), (x+.28, *P[1]), (x-.28, *P[1])], "da_ong")
            o.box((x+s*.04, y, 2.36), (.05, 1.36, .42), "post_wood"); [tuft(x+u(-.2, .2), y+a, 2.32+.62*math.sqrt(max(0, 1.44-a*a))*1.0-.02, u(.16, .34), .16, "fern") for a in (-.8, -.4, .1, .5, .9)]
        else:                                                                   # pillars of the eighties, plaster and a ball
            [o.box((x, y+t*.92, 0), (.44, .44, 2.72), "wall_old") for t in (-1, 1)]; [o.box((x, y+t*.92, z), (.56, .56, .08), "concrete") for t in (-1, 1) for z in (.42, 2.52, 2.72)]; [o.lathe([(.05, 2.80), (.10, 2.86), (.15, 2.98), (.10, 3.10), (0, 3.14)], "concrete", 9, (x, y+t*.92, 0)) for t in (-1, 1)]; o.box((x, y, 2.40), (.16, 1.42, .30), "concrete"); o.tube([(x, y-.7, 2.72), (x, y-.35, 2.92), (x, y, 2.98), (x, y+.35, 2.92), (x, y+.7, 2.72)], .018, "rust", 4); [o.tube([(x, y+a, 2.70), (x, y+a, 2.96-.25*abs(a))], .010, "rust", 4) for a in (-.45, -.15, .15, .45)]
        o.put()
        if style in (0, 3) or k == 6: c = O(nm("couplet")); [c.box((x-s*(.262 if style == 0 else .222), y+t*.91, .95), (.008, .20, 1.15), "couplet", {("left" if s > 0 else "right"): ("couplet", (0, 0, 1, 1))}) for t in (-1, 1)]; c.put()
    ST = [0, 2, 3, 1, 2, 0, 0, 3] if v == 0 else [1, 0, 2, 3, 0, 1, 2, 2]; hw = [1.10, .99, 1.22, 1.14]; [gate(k, s, y, ST[k]) for k, (s, y) in enumerate(GATES)]
    MATS_ = ["da_ong", "wall_gachvo", "vach_dat", "wall_old", "wall_gachvo", "da_ong", "vach_dat"]
    for s in (-1, 1):
        G_ = [(y, hw[ST[k]]) for k, (q, y) in enumerate(GATES) if q == s]; a = 0; i = 0 if s < 0 else 2
        for y, w in G_+[(L, 0)]:
            b = y-w; m = (a+b)/2 if b-a > 3.4 else b; cut = [(a, m), (m, b)] if b-a > 3.4 else [(a, b)]
            for p, q in cut:
                if q-p < .15: continue
                kind = (i*7+v*3+(2 if s > 0 else 0)) % 9
                if kind in (1, 4, 7) and q-p > 1.5 and 1 < p < 38: fence(p, q, s)
                elif kind == 6 and q-p > 1.5: run(p, q, s, MATS_[i % 7], 1.75, .85)
                else: run(p, q, s, MATS_[(i+3*v) % 7], 1.50+.10*((i*3) % 5), 0, MATS_[(i+3*v) % 7] not in ('wall_gachvo',))
                i += 1
            a = y+w
    # ---------- behind the walls ----------
    kit.ZONE = "yards"
    # every yard its own family: what the house is made of, and with it the fence, the kitchen, the trees. The door never looks straight at the lane gate.
    KINDS = [("cap4", 4.0, 1), ("rom", 14.0, 1), ("go", 25.5, 1), ("gachvo", 36.0, 1), ("gachvo", 8.8, -1), ("ba", 18.4, -1), ("rom", 28.6, -1), ("cap4", 37.4, -1)] if v == 0 else [("gachvo", 3.4, 1), ("ba", 13.6, 1), ("rom", 24.0, 1), ("cap4", 34.4, 1), ("rom", 8.4, -1), ("go", 19.6, -1), ("gachvo", 30.8, -1), ("rom", 38.4, -1)]
    for i, (kind, y, s) in enumerate(KINDS):
        dp = {"rom": 6.2, "gachvo": 5.6, "cap4": 6.6, "go": 7.4, "ba": 6.6}[kind]; turn = (i*5+v) % 3; rz = 90*s+180 if turn else (90*s+180)+(90 if i % 2 else -90); rz += u(-5, 5); x = s*(W+dp); house(kind, x, y, rz, 0, None if turn else {"go": 7.2}.get(kind))
        q = s*(W+u(1.0, 1.7)); areca(q, y-1.3, 0, u(5.8, 7.8)); (areca(q+s*.3, y+1.2, 0, u(5.4, 7.2)) if kind != "rom" else None)            # areca before the house
        by = min(39.2, y+3.9); house("chuong" if i % 3 == 0 else "bep", s*(W+3.0), by, 90*s+180 if i % 2 else 0, 0); banana(s*(W+1.2), min(39.6, by+1.7), 0, u(1.7, 2.3)); (straw_stack(s*(W+2.5), max(.8, y-3.7), 0, u(.7, .95)) if kind in ("rom", "gachvo", "ba") else None)      # bananas where the kitchen water runs out, straw by the stall
    for s in (-1, 1): y_ = O(nm("ground_yard")); y_.sheet(lambda a, b: (s*(W+.1+9*a), L*b, -.02), 6, 20, "yard_earth"); y_.put()
    for y, s, n in (((11.2, 1, 11), (22.8, -1, 10)) if v == 0 else ((29.0, 1, 11), (14.0, -1, 10))): clump(s*(W+2.0), y, 0, n, 6, 9, .5, 4, 1.5, .85)            # bamboo only on the line between two families
    old_tree(-(W+3.0), 23.9-9*v, 0, 7.0, .28, 3.6, 8, cs=1.2); old_tree(W+3.2, 30.6-11*v, 0, 6.2, .24, 3.2, 7, cs=1.1)            # a longan and a jackfruit
    # ---------- things of every day along the foot of the walls ----------
    kit.ZONE = "lane"
    def jar(x, y, h=.6, r=.24): O(nm("jar")).lathe([(r*.6, 0), (r, h*.4), (r*.95, h*.75), (r*.6, h*.95), (r*.68, h), (r*.55, h), (r*.5, h*.9), (0, h*.86)], ["terracotta"]*5+["soot"]*2, 12, caps=False).put(at(x, y, rut(x, y)))
    for i in range(7): s = g.choice((-1, 1)); y = (3+i*5.6+v*2.4) % 39; ok = all(abs(y-gy) > 1.5 or q != s for q, gy in GATES); (jar(s*1.52, y, u(.42, .68), u(.18, .26)), jar(s*1.50, y+.52, u(.35, .5), u(.15, .2))) if ok else None
    for i in range(5):
        s = g.choice((-1, 1)); y = (6+i*8.1+v*3.3) % 39
        if all(abs(y-gy) > 1.6 or q != s for q, gy in GATES): [O(nm("brick_pile")).box((0, 0, 0), (.21, .10, .06), "laterite").put(at(s*1.54+u(-.04, .04), y+.11*(q % 5), .03+.062*(q//5), rz=u(-6, 6))) for q in range(14)]
    for y, s in ((3.4, -1), (18.2, 1), (30.6, -1)):
        y = (y+7*v) % 39; o = O(nm("drying_tray")); o.lathe([(.36, 0), (.40, .05), (.37, .05), (.34, .015), (0, .012)], "wattle", 16, caps=False); o.put(at(s*1.62, y, .42, ry=-s*70))
    for i, y in enumerate((2.0, 20.6, 39.0)):
        s = 1 if i % 2 else -1; o = O(nm("power_pole")); o.box((s*1.58, y, -.2), (.17, .17, 6.4), "concrete", None, .7); [o.box((s*1.58, y, z), (.9, .06, .06), "rust") for z in (5.7, 5.2)]; [o.lathe([(.025, 0), (.04, .04), (.025, .09)], "c_white", 6, (s*1.58+a, y, z+.06)) for z in (5.7, 5.2) for a in (-.38, .38)]; o.put()
    for a in (-.38, .38): sag((-1.58+a, 2.0, 5.8), (1.58+a, 20.6, 5.8), .5, r=.010); sag((1.58+a, 20.6, 5.8), (-1.58+a, 39, 5.8), .5, r=.010)
    for i in range(8): x = u(-1.5, 1.5); y = u(0, L); O(nm("leaf_litter")).box((0, 0, 0), (.09, .05, .003), "straw").put(at(x, y, rut(x, y)+.02, rz=u(0, 180)), shade=False)
    for k in range(8): n = f"lantern_{k}"; KEEP_.append(n); O(n).box((0, 0, 0), (.01, .01, .01), "soot").put(at(0, 0, -.3))      # the dreamt lane has lanterns here; nobody lit any tonight
    return KEEP_
import subprocess
if "--" in sys.argv: v = int(sys.argv[-1]); reset(); K = build(v); finish(f"lane_v{v}", keep=K)
else:
    P = [subprocess.Popen([bpy.app.binary_path, "-b", "--factory-startup", "-P", os.path.abspath(__file__), "--", str(v)]) for v in (0, 1)]; [p.wait() for p in P]
