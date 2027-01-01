"""Chapter 3, the seven drains on the way to the post box: pipes side by side, only one of them goes on. At the end the street, and a yellow box as high as a tower.   blender -b -P art/drain.py
One metre is about 16 cm. Godot z = -y."""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
kit.SIZE.update({"concrete": 2.6, "wash_wall": 4.0, "mud_dark": 3.0, "da_ong": 3.6, "c_yellow": 1, "brick_lane": 3.0, "rust": .8, "wood_dark": 2.0})
KEEPERS = []; A = (0, 0, 1, 1); R.seed(5)
def k_(n): KEEPERS.append(n); return O(n)
def T3(b): return O(nm(b))
def u_(a, b): return R.uniform(a, b)
def wet(x, y, z): k = (.55+.3*min(1, z/1.6))*(.85+.15*math.sin(x*2.1+y*1.7)); return k, k, k*.96
kit.TONE.update({"pipe": wet, "shaft": wet}); PR = 1.25; GAP = 3.3; ROOM = 4.4; LONG = 11.0
def pipe_(x, y0, y1, shut=False):
    o = O(nm("pipe_run")); n = max(2, int((y1-y0)/1.0)); o.sheet(lambda u, v: (x+PR*math.cos(-.35*pi+1.7*pi*v), y0+(y1-y0)*u, 1.02+PR*math.sin(-.35*pi+1.7*pi*v)), n, 12, "concrete")
    [o.sheet(lambda u, v, c=c: (x+(PR-.03)*math.cos(-.35*pi+1.7*pi*v), c+.10*u, 1.02+(PR-.03)*math.sin(-.35*pi+1.7*pi*v)), 1, 12, "soot") for c in [y0+2.6*q for q in range(1, int((y1-y0)/2.6)+1)]]; o.put()
    O(nm("pipe_bed")).sheet(lambda u, v: (x-1.15+2.3*u, y0+(y1-y0)*v, .0+.03*math.sin(v*50+u*3)), 3, n, "mud_dark").put(); [solid("pipe", None, (x+s*1.2, (y0+y1)/2, 1.2), (.2, y1-y0, 2.6)) for s in (-1, 1)]
    if shut:                                                                            # an iron grating, and what the water has pushed against it
        g = T3("grating"); [g.tube([(x-.9+.3*k, y1-.7, 0), (x-.9+.3*k, y1-.7, 2.2)], .05, "rust", 5) for k in range(7)]; g.tube([(x-1.1, y1-.7, 1.1), (x+1.1, y1-.7, 1.1)], .05, "rust", 5); g.put(); solid("grating", None, (x, y1-.7, 1.2), (2.4, .2, 2.6)); [T3("trash").tube([(x+u_(-.9, .9), y1-1.0-u_(0, .4), .05), (x+u_(-.9, .9), y1-1.1-u_(0, .5), u_(.1, .3))], .03, ("straw", "c_blue", "c_pink", "straw")[k % 4], 4).put() for k in range(9)]; T3("dark").face([(x-1.4, y1, -.2), (x+1.4, y1, -.2), (x+1.4, y1, 2.6), (x-1.4, y1, 2.6)], "soot").put(shade=False)
WAY = [1, 0, 2, 0, 2, 1]                                                                # which of the three goes on
X = 0; Y = 0; ROOMS = []; zone("p0"); pipe_(0, -12, 0); solid("floor", None, (0, 40, -.1), (60, 130, .2)); T3("dark").face([(-1.4, -12, -.2), (1.4, -12, -.2), (1.4, -12, 2.6), (-1.4, -12, 2.6)], "soot").put(shade=False); solid("back", None, (0, -12, 1), (3, .3, 3))
for i, w in enumerate(WAY):
    zone(f"p{i+1}"); HW_ = GAP+1.7; H = 3.3; o = O(nm("shaft")); M = ("wash_wall", "da_ong", "concrete")[i % 3]
    def side(p, q, holes):                                                              # a wall with round mouths in it
        xs = sorted(holes); t = p[0]
        for h in xs+[None]:
            e = h-PR if h is not None else q[0]
            if e-t > .05: o.face([(t, p[1], 0), (e, p[1], 0), (e, p[1], H), (t, p[1], H)], M); solid("shaft", None, ((t+e)/2, p[1], 1.5), (e-t, .2, 3.4))
            if h is not None:
                n = 8; top = [(h+PR*math.cos(pi-pi*k/n), 1.02+PR*math.sin(pi-pi*k/n)) for k in range(n+1)]; o.face([(h-PR, p[1], 1.02), *[(a, p[1], b) for a, b in top[:n//2+1]], (h, p[1], H), (h-PR, p[1], H)], M); o.face([(h, p[1], H), *[(a, p[1], b) for a, b in top[n//2:]], (h+PR, p[1], H)], M)
                T3("collar").tube([(h+1.30*math.cos(a), p[1], 1.02+1.30*math.sin(a)) for a in [-.25*pi+1.5*pi*k/14 for k in range(15)]], .12, "concrete", 5).put(); t = h+PR
    side((X-HW_, Y), (X+HW_, Y), [X]); side((X-HW_, Y+ROOM), (X+HW_, Y+ROOM), [X-GAP, X, X+GAP])
    for s in (-1, 1): o.face([(X+s*HW_, Y, 0), (X+s*HW_, Y+ROOM, 0), (X+s*HW_, Y+ROOM, H), (X+s*HW_, Y, H)], M); solid("shaft_end", None, (X+s*HW_, Y+ROOM/2, 1.5), (.2, ROOM, 3.4))
    o.put(); O(nm("pipe_floor")).sheet(lambda u, v: (X-HW_+2*HW_*u, Y+ROOM*v, .02*math.sin(u*20)*math.sin(v*9)), 10, 5, "mud_dark").put()
    lid = O(nm("slab")); [lid.box((X-HW_+(k+.5)*2*HW_/5, Y+ROOM/2, H+.02*(k % 2)), (2*HW_/5-(.14 if k in (1, 2, 3) else .03), ROOM+.3, .3), "concrete") for k in range(5)]; lid.put(shade=False)
    for k in range(7): T3("trash").tube([(a := X+u_(-4, 4), b := Y+u_(.4, 4), .04), (a+u_(-.3, .3), b+u_(-.3, .3), .06)], .035, ("c_blue", "straw", "c_pink", "c_white")[k % 4], 4).put()
    T3("capsule").lathe([(.24, 0), (.26, .07), (.22, .10)], ("c_red", "c_yellow", "c_teal")[i % 3], 12).put(at(X+u_(-3.6, 3.6), Y+u_(.8, 3.6), .03)); ROOMS.append([X, Y]); nx = X+(w-1)*GAP
    for k in range(3): pipe_(X+(k-1)*GAP, Y+ROOM, Y+ROOM+(LONG if k == w else 6.5), k != w)
    X = nx; Y += ROOM+LONG
# ---------- the street ----------
zone("street"); EX, EY = X, Y; road = O("road"); road.sheet(lambda u, v: (EX-22+44*u, EY+30*v, .02*math.sin(u*60)*math.sin(v*40)), 22, 15, "asphalt"); road.put()
o = O("mouth_wall"); o.face([(EX-22, EY, 0), (EX-PR, EY, 0), (EX-PR, EY, 3.4), (EX-22, EY, 3.4)], "da_ong"); o.face([(EX+PR, EY, 0), (EX+22, EY, 0), (EX+22, EY, 3.4), (EX+PR, EY, 3.4)], "da_ong"); n = 8; top = [(EX+PR*math.cos(pi-pi*k/n), 1.02+PR*math.sin(pi-pi*k/n)) for k in range(n+1)]; o.face([(EX-PR, EY, 1.02), *[(a, EY, b) for a, b in top[:5]], (EX, EY, 3.4), (EX-PR, EY, 3.4)], "da_ong"); o.face([(EX, EY, 3.4), *[(a, EY, b) for a, b in top[4:]], (EX+PR, EY, 3.4)], "da_ong"); o.put(); [solid("mouth", None, (EX+s*11.7, EY, 1.7), (21, .3, 3.4)) for s in (-1, 1)]
PX, PY = EX+1.5, EY+13; po = O("iron_pole"); po.lathe([(.85, 0), (.55, .5), (.50, 9.0)], "steel", 12, (PX, PY, 0)); [po.lathe([(.56, 0), (.60, .08), (.56, .16)], "rust", 12, (PX, PY, 1.2+1.3*k), caps=False) for k in range(6)]; po.put(); solid("pole", None, (PX, PY, 2), (1.1, 1.1, 4))
bx = k_("yellow_box"); bx.box((0, 0, 0), (3.4, 2.4, 3.4), "c_yellow", {"front": ("p_postbox", A)}); bx.box((0, 0, 3.4), (3.4, 2.4, 1.2), "c_yellow"); bx.lathe([(0, 0), (0, .01)], "c_yellow", 4) if False else None; bx.box((0, 0, 4.6), (3.7, 2.7, .25), "c_yellow"); bx.box((0, -1.24, 3.72), (2.3, .06, .30), "coal"); bx.box((0, -1.42, 3.62), (2.6, .42, .07), "c_yellow"); bx.put(at(PX, PY-1.2, 7.2))
for s, m in ((-1, "wall_vang"), (1, "wall_old")): b = T3("house_front"); b.face([(EX-22 if s < 0 else EX+1, EY+27, 0), (EX-1 if s < 0 else EX+22, EY+27, 0), (EX-1 if s < 0 else EX+22, EY+27, 18), (EX-22 if s < 0 else EX+1, EY+27, 18)], m); b.box((EX+s*9, EY+26.9, 0), (6.5, .3, 12), "wood_green"); b.put()
kb = T3("kerb"); kb.box((EX, EY+18, 0), (44, 9, .9), "brick_lane"); kb.put(); solid("kerb", None, (EX, EY+22.5, .45), (44, 9, .9)); [solid("edge", None, (EX+s*9, EY+10, 2), (.3, 22, 4)) for s in (-1, 1)]; solid("edge2", None, (EX, EY+17.9, 2), (44, .3, 4))
for k in range(4): b = T3("bin_leaf"); b.sheet(lambda u, v: (EX-5+k*2.6+1.1*(u-.5), EY+5+k*1.3+.8*v, .05+.12*math.sin(u*pi)), 4, 3, "banana", A); b.put(shade=False)
bt = T3("bottle_cap"); [bt.lathe([(.26, 0), (.28, .08), (.22, .11)], "c_red" if q % 2 else "steel", 12, (EX-3+q*2.1, EY+3+q*2.2, .01)) for q in range(4)]; bt.put()
json.dump({"rooms": [[round(a, 3), round(b, 3)] for a, b in ROOMS], "way": WAY, "gap": GAP, "room": ROOM, "long": LONG, "mouth": [EX, EY], "pole": [PX, PY]}, open(f"{ROOT}/godot/data/drain.json", "w")); finish("drain", keep=KEEPERS)
