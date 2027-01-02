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
import tubes; from tubes import smooth, skin, flat, length
# ---------- the plan: rooms (x0, y0, x1, y1, floor, height), mouths in their walls, and the pipes between them ----------
# A mouth: (wall, where along it, how high above the floor). "on" is the pipe that goes on, "shut" a grating behind a bend, "mud" has fallen in, "loop" comes back into the same room.
ROOMS = [(-4, 0, 4, 5, 0, 3.3), (6.5, 16, 14.5, 21, -1.2, 3.3), (21, 25.5, 26, 30.5, -1.2, 6.4), (29.5, 36, 37.5, 41, .8, 3.3), (18.5, 49, 26.5, 54, -1.6, 3.3), (11, 64, 19, 69, 0, 3.3)]
INTO = [(0, 0), (10.5, 16), (21, 28), (33.5, 36), (22.5, 49), (15, 64)]
PIPES = [("in", 0, 0, [(0, -12, 0), (0, -6, .0), (0, 0, 0)]),
    ("on", 0, 1, [(4, 2.5, 0), (7.5, 2.5, 0), (11, 3.5, -.2), (12.5, 7, -.5), (12, 10.5, -.9), (10.5, 13, -1.2), (10.5, 16, -1.2)]),
    ("shut", 0, 0, [(-2.5, 5, 0), (-2.5, 9, .1), (-5, 11.5, .3), (-9, 11.5, .4)]), ("mud", 0, 0, [(2.3, 5, 0), (2.3, 8.5, 0), (4.5, 11, .1), (6.5, 12.5, .2)]),
    ("on", 1, 2, [(12.5, 21, -1.2), (12.5, 24.5, -1.2), (14, 27.5, -1.0), (17.5, 28, -1.2), (21, 28, -1.2)]), ("loop", 1, 1, [(6.5, 18.5, -1.2), (3, 18.5, -1.2), (.5, 20.5, -1.0), (.5, 24, -.7), (3, 26.5, -.7), (6.5, 26.5, -.9), (8.5, 24.5, -1.2), (8.5, 21, -1.2)]),
    ("on", 2, 3, [(26, 28, 2.2), (29, 28, 2.2), (32.5, 29, 1.9), (33.5, 32, 1.2), (33.5, 36, .8)]), ("shut", 2, 2, [(23.5, 30.5, -1.2), (23.5, 33.5, -1.2), (21, 35, -1.1), (17.5, 35, -1.0)]), ("mud", 2, 2, [(23.5, 25.5, -1.2), (23.5, 21.5, -1.2), (26, 19, -1.1), (29, 19, -1.0)]),
    ("on", 3, 4, [(29.5, 38.5, .8), (26, 38.5, .8), (23, 40, .4), (22.5, 44, -1.0), (22.5, 46.5, -1.6), (22.5, 49, -1.6)]), ("shut", 3, 3, [(37.5, 38.5, .8), (41.5, 38.5, .8), (44, 41, .9), (44, 45, 1.0)]), ("mud", 3, 3, [(35.5, 41, .8), (35.5, 44.5, .8), (33, 47, .9), (29.5, 47.5, 1.0)]),
    ("on", 4, 5, [(18.5, 51.5, -1.6), (15, 51.5, -1.6), (12, 53, -1.4), (11, 56.5, -1.0), (13.5, 59, -.5), (15, 61, 0), (15, 64, 0)]), ("loop", 4, 4, [(20.3, 54, -1.6), (20.3, 57.5, -1.6), (22.5, 60, -1.5), (24.7, 57.5, -1.6), (24.7, 54, -1.6)]),
    ("on", 5, 6, [(13, 69, 0), (13, 72.5, 0), (14.5, 75, 0), (15, 77, 0), (15, 80, 0)]), ("shut", 5, 5, [(11, 66.5, 0), (7.5, 66.5, 0), (5, 69, .2), (5, 73, .3)]), ("mud", 5, 5, [(19, 66.5, 0), (22.5, 66.5, 0), (25, 64, .1), (25, 60.5, .2)])]
SQUEEZE = (1, 2)                                         # the pipe he only just fits into
EX, EY = 15.0, 80.0
def radius(a, b, L, s): return PR-.34*max(0, min(1, (min(s, L-s)-1.2)/1.4)) if (a, b) == SQUEEZE else PR
def pipe_(kind, a, b, P):
    P = smooth(P); L = length(P); rr = lambda s: radius(a, b, L, s)
    ang = lambda v: -.35*pi+1.7*pi*v
    skin("pipe_run", P, lambda v, s, i: (rr(s)*math.cos(ang(v)), 1.02*rr(s)/PR+rr(s)*math.sin(ang(v))), 12, "concrete")
    skin("pipe_bed", P, lambda v, s, i: ((v-.5)*2.3*rr(s)/PR, .03*math.sin(s*9+v*5)), 3, "mud_dark"); F = tubes.frames(P); acc = 0
    for i in range(1, len(P)-1):                         # the joints, where one length of pipe meets the next
        acc += (P[i]-P[i-1]).length
        if acc > 2.5: acc = 0; q = P[i]; r = (rr(length(P[:i+1]))-.03); d = (P[i+1]-P[i]).normalized()*.10; o = O(nm("joint")); o.sheet(lambda u, v, q=q, r=r, f=F[i], d=d: tuple(q+d*u+f*r*math.cos(ang(v))+Vector((0, 0, 1.02*(r+.03)/PR+r*math.sin(ang(v))))), 1, 12, "soot"); o.put()
    for k in range(int(L/3)): i = R.randrange(1, len(P)-1); q = P[i]+F[i]*u_(-.8, .8); T3("trash").tube([(q.x, q.y, q.z+.05), (q.x+u_(-.3, .3), q.y+u_(-.3, .3), q.z+.07)], .03, ("straw", "c_blue", "c_pink", "straw")[k % 4], 4).put()
    if kind in ("shut", "mud"):
        q, f = P[-2], F[-2]; d = Vector((-f.y, f.x, 0)); e = P[-1]; T3("dark").face([tuple(e+f*s*1.4+Vector((0, 0, z))) for s, z in ((-1, -.2), (1, -.2), (1, 2.6), (-1, 2.6))], "soot").put(shade=False)
        if kind == "shut":                               # an iron grating, and what the water has pushed against it
            g = T3("grating"); [g.tube([tuple(q+f*(-.9+.3*k)), tuple(q+f*(-.9+.3*k)+Vector((0, 0, 2.2)))], .05, "rust", 5) for k in range(7)]; g.tube([tuple(q-f*1.1+Vector((0, 0, 1.1))), tuple(q+f*1.1+Vector((0, 0, 1.1)))], .05, "rust", 5); g.put()
            for k in range(9): w = q-d*u_(.1, .6)+f*u_(-.9, .9); T3("trash").tube([(w.x, w.y, q.z+.05), (w.x+u_(-.4, .4), w.y+u_(-.3, .3), q.z+u_(.1, .5))], .035, ("straw", "c_blue", "c_pink", "straw")[k % 4], 4).put()
        else:                                            # the roof has come down
            m = T3("fallen"); m.sheet(lambda u, v: tuple(q-d*(1.6*(1-v)-.2)+f*(u-.5)*2.4+Vector((0, 0, 2.1*v**.7*(1+.12*math.sin(u*9+v*7))-.05))), 8, 6, "mud_dark"); m.put(); [T3("slab_bit").box((0, 0, 0), (u_(.3, .7), u_(.2, .5), .12), "concrete").put(at(*(q-d*u_(.2, 1.3)+f*u_(-.8, .8)+Vector((0, 0, u_(.2, 1.1)))), rx=u_(-50, 50), ry=u_(-50, 50), rz=u_(0, 90))) for k in range(5)]
    return P
# ---------- rooms with round mouths ----------
MOUTHS = [[] for _ in ROOMS]
def near_wall(i, p):
    x0, y0, x1, y1, z, H = ROOMS[i]
    for w, ok, t in (("S", abs(p[1]-y0) < .01, p[0]), ("N", abs(p[1]-y1) < .01, p[0]), ("W", abs(p[0]-x0) < .01, p[1]), ("E", abs(p[0]-x1) < .01, p[1])):
        if ok: return w, t, p[2]-z
for k_i, (x, y) in enumerate(INTO): MOUTHS[k_i].append(near_wall(k_i, (x, y, ROOMS[k_i][4])))
for kind, a, b, P in PIPES:
    if kind != "in": MOUTHS[a].append(near_wall(a, P[0]))
    if kind == "loop": MOUTHS[a].append(near_wall(a, P[-1]))
def room_(i):
    x0, y0, x1, y1, z, H = ROOMS[i]; M = ("wash_wall", "da_ong", "concrete")[i % 3]; o = O(nm("shaft")); cx, cy = (x0+x1)/2, (y0+y1)/2
    for w, p, q in (("S", (x0, y0), (x1, y0)), ("N", (x1, y1), (x0, y1)), ("W", (x0, y1), (x0, y0)), ("E", (x1, y0), (x1, y1))):
        p, q = Vector((*p, 0)), Vector((*q, 0)); d = (q-p).normalized(); ln = (q-p).length; C = lambda t, h: tuple(p+d*t+Vector((0, 0, z+h)))
        def face(t0, t1, h0, h1): t1-t0 > .03 and h1-h0 > .03 and o.sheet(lambda u, v: C(t0+(t1-t0)*u, h0+(h1-h0)*v), max(1, int((t1-t0)/1.2)), max(1, int((h1-h0)/1.2)), M)
        hs = sorted(((abs(t-(p.x if w in "SN" else p.y)), h) for ww, t, h in MOUTHS[i] if ww == w)); t = 0
        for c, h in hs+[(None, 0)]:
            e = c-PR if c is not None else ln; face(t, e, 0, H)
            if e-t > .05: m = p+d*(t+e)/2; solid("shaft", None, (m.x, m.y, z+H/2), (abs(d.x)*(e-t)+.2, abs(d.y)*(e-t)+.2, H+.4))
            if c is not None:
                n = 8; top = [(c-PR*math.cos(pi*k/n), h+1.02+PR*math.sin(pi*k/n)) for k in range(n+1)]
                if h > .1: face(c-PR, c+PR, 0, h+.0); m = p+d*c; solid("step_wall", None, (m.x, m.y, z+h/2-.05), (abs(d.x)*2*PR+.2, abs(d.y)*2*PR+.2, h-.1))
                for g0, g1 in zip(top, top[1:]): o.face([C(*g0), C(*g1), C(g1[0], H), C(g0[0], H)], M)
                T3("collar").tube([C(c+1.30*math.cos(a), h+1.02+1.30*math.sin(a)) for a in [-.25*pi+1.5*pi*k/14 for k in range(15)]], .12, "concrete", 5).put(); t = c+PR
    o.put(); O(nm("pipe_floor")).sheet(lambda u, v: (x0+(x1-x0)*u, y0+(y1-y0)*v, z+.02*math.sin(u*20)*math.sin(v*9)), 10, 6, "mud_dark").put(); solid("floor", None, (cx, cy, z-.1), (x1-x0+.4, y1-y0+.4, .2))
    lid = O(nm("slab")); w5 = (x1-x0)/5; [lid.box((x0+(k+.5)*w5, cy, z+H+.02*(k % 2)), (w5-(.14 if k in (1, 2, 3) else .03), y1-y0+.3, .3), "concrete") for k in range(5)]; lid.put(shade=False)
    for k in range(9): T3("trash").tube([(a := cx+u_(-3, 3)*(x1-x0)/8, b := cy+u_(-2, 2), z+.04), (a+u_(-.3, .3), b+u_(-.3, .3), z+.06)], .035, ("c_blue", "straw", "c_pink", "c_white")[k % 4], 4).put()
    c = T3("capsule"); c.lathe([(.24, 0), (.26, .07), (.22, .10)], ("c_red", "c_yellow", "c_teal")[i % 3], 12).put(at(cx+u_(-2, 2), cy+u_(-1.6, 1.6), z+.03))
    drip = T3("streak"); [drip.face([(x0+.03, y, z+H), (x0+.03, y+w_, z+H), (x0+.03, y+w_*.6, z+u_(.4, 1.6)), (x0+.03, y+w_*.3, z+u_(.4, 1.6))], "soot") for y, w_ in ((y0+u_(.2, .6), .3), (y1-u_(.7, 1.1), .24))]; drip.put(shade=False)
OUT = []; s_at = {0: 12.0}; NEAR = {}
for kind, a, b, P in PIPES:                              # how far from the beginning everything lies: along this the water comes
    Q = smooth(P)
    if kind == "in": s0 = 0.0
    else: s0 = s_at[a]+(Vector(P[0][:2])-Vector(INTO[a])).length+(3.4 if a == 2 and kind == "on" else 0)
    if kind == "on": s_at[b] = s0+length(Q)
    OUT.append((kind, a, b, P, s0))
DATA = []
for i in range(len(ROOMS)):
    zone(f"p{i}"); room_(i)
    for kind, a, b, P, s0 in OUT:
        if a == i: Q = pipe_(kind, a, b, P); half = [round(.86*radius(a, b, length(Q), length(Q[:j+1])), 2) for j in range(len(Q))] if (a, b) == SQUEEZE and kind == "on" else 1.08; DATA.append(flat(Q, half, 2.5, s0, kind=kind, a=a, b=b, shut=kind in ("shut", "mud")))
zone("p0"); T3("dark").face([(-1.4, -12, -.2), (1.4, -12, -.2), (1.4, -12, 2.6), (-1.4, -12, 2.6)], "soot").put(shade=False); solid("back", None, (0, -12, 1), (3, .3, 3))
zone("p2"); li = T3("irons"); [li.tube([(25.84, 28+y, -1.15), (25.84, 28+y, 2.15), (25.60, 28+y, 2.32)], .035, "rust", 5) for y in (-.34, .34)]; [li.tube([(25.84, 27.66, -.95+k*.30), (25.80, 28, -.96+k*.30), (25.84, 28.34, -.95+k*.30)], .026, "rust", 5) for k in range(11)]; li.put()      # step irons for the men of the drains
ch = T3("chain")                             # a chain somebody let down the shaft to lift the slab, and roots round it: the way up
for k in range(17): z = -1.1+k*.24; ch.tube([(25.80, 28+.07*math.cos(t*pi/3)*(k % 2), z+.14*math.sin(t*pi/3)) if k % 2 else (25.80+.07*math.cos(t*pi/3), 28, z+.14*math.sin(t*pi/3)) for t in range(7)], .028, "rust", 4)
ch.put(); [T3("root").tube([(25.9, 28+y, 5.0), (25.78, 28+y*.8+.1, 2.6), (25.82, 28+y*.9, .6), (25.7, 28+y*1.3, -1.15)], .05, "bark", 5).put() for y in (-.95, -.6, .62, 1.0)] if False else [T3("root").tube([(25.9, 28+y, 2.1), (25.78, 28+y*.8+.1, 1.2), (25.82, 28+y*.9, .1), (25.7, 28+y*1.3, -1.15)], .05, "bark", 5).put() for y in (-.95, -.6, .62, 1.0)]
solid("street_floor", None, (EX, EY+15, -.1), (50, 30.4, .2))
# ---------- the street ----------
zone("street"); road = O("road"); road.sheet(lambda u, v: (EX-22+44*u, EY+30*v, .02*math.sin(u*60)*math.sin(v*40)), 22, 15, "asphalt"); road.put()
o = O("mouth_wall"); o.face([(EX-22, EY, 0), (EX-PR, EY, 0), (EX-PR, EY, 3.4), (EX-22, EY, 3.4)], "da_ong"); o.face([(EX+PR, EY, 0), (EX+22, EY, 0), (EX+22, EY, 3.4), (EX+PR, EY, 3.4)], "da_ong"); n = 8; top = [(EX+PR*math.cos(pi-pi*k/n), 1.02+PR*math.sin(pi-pi*k/n)) for k in range(n+1)]; o.face([(EX-PR, EY, 1.02), *[(a, EY, b) for a, b in top[:5]], (EX, EY, 3.4), (EX-PR, EY, 3.4)], "da_ong"); o.face([(EX, EY, 3.4), *[(a, EY, b) for a, b in top[4:]], (EX+PR, EY, 3.4)], "da_ong"); o.put(); [solid("mouth", None, (EX+s*11.7, EY, 1.7), (21, .3, 3.4)) for s in (-1, 1)]
PX, PY = EX+1.5, EY+13; po = O("iron_pole"); po.lathe([(.85, 0), (.55, .5), (.50, 9.0)], "steel", 12, (PX, PY, 0)); [po.lathe([(.56, 0), (.60, .08), (.56, .16)], "rust", 12, (PX, PY, 1.2+1.3*k), caps=False) for k in range(6)]; po.put(); solid("pole", None, (PX, PY, 2), (1.1, 1.1, 4))
bx = k_("yellow_box"); bx.box((0, 0, 0), (3.4, 2.4, 3.4), "c_yellow", {"front": ("p_postbox", A)}); bx.box((0, 0, 3.4), (3.4, 2.4, 1.2), "c_yellow"); bx.lathe([(0, 0), (0, .01)], "c_yellow", 4) if False else None; bx.box((0, 0, 4.6), (3.7, 2.7, .25), "c_yellow"); bx.box((0, -1.24, 3.72), (2.3, .06, .30), "coal"); bx.box((0, -1.42, 3.62), (2.6, .42, .07), "c_yellow"); bx.put(at(PX, PY-1.2, 7.2))
for s, m in ((-1, "wall_vang"), (1, "wall_old")): b = T3("house_front"); b.face([(EX-22 if s < 0 else EX+1, EY+27, 0), (EX-1 if s < 0 else EX+22, EY+27, 0), (EX-1 if s < 0 else EX+22, EY+27, 18), (EX-22 if s < 0 else EX+1, EY+27, 18)], m); b.box((EX+s*9, EY+26.9, 0), (6.5, .3, 12), "wood_green"); b.put()
kb = T3("kerb"); kb.box((EX, EY+18, 0), (44, 9, .9), "brick_lane"); kb.put(); solid("kerb", None, (EX, EY+22.5, .45), (44, 9, .9)); [solid("edge", None, (EX+s*9, EY+10, 2), (.3, 22, 4)) for s in (-1, 1)]; solid("edge2", None, (EX, EY+17.9, 2), (44, .3, 4))
for k in range(4): b = T3("bin_leaf"); b.sheet(lambda u, v: (EX-5+k*2.6+1.1*(u-.5), EY+5+k*1.3+.8*v, .05+.12*math.sin(u*pi)), 4, 3, "banana", A); b.put(shade=False)
bt = T3("bottle_cap"); [bt.lathe([(.26, 0), (.28, .08), (.22, .11)], "c_red" if q % 2 else "steel", 12, (EX-3+q*2.1, EY+3+q*2.2, .01)) for q in range(4)]; bt.put()
json.dump({"rooms": [list(q) for q in ROOMS], "into": [list(q) for q in INTO], "at": [round(s_at[i], 2) for i in range(len(ROOMS))], "pipes": DATA, "climb": [25.35, 28, -1.2, 2.2], "mouth": [EX, EY], "end": round(s_at[6], 2), "pole": [PX, PY]}, open(f"{ROOT}/godot/data/drain.json", "w")); print("OBJECTS way", round(s_at[6], 1), "m"); finish("drain", keep=KEEPERS)
