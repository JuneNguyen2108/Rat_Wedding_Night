"""Chapter 3, seen by a rat: the rat village Đụn Rạ under the communal house, the hollow under the altar of the Tạ, the roof.   blender -b -P art/burrow.py
One metre here is about 16 cm of the real world. hall x -9..9, y 0..28 (Godot z = -y), way in y -11..0, the book-keeper at (21, 13), the niche at (-10.6, 19). hollow at x 60, loft at x -60."""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
kit.SIZE.update({"earth_floor": 2.4, "mud_dark": 3.0, "clay": 1.4, "post_wood": 2.2, "wood_dark": 2.4, "bark": 2.0, "rock": 2.2, "ngoi": 5.0, "wattle": .8, "straw": .9, "pelt_cat": .5, "red_cloth": 1.4, "da_ong": 4.0, "wood": 1.6})
KEEPERS = []; A = (0, 0, 1, 1); R.seed(7)
def k_(n): KEEPERS.append(n); return O(n)
def T3(b): return O(nm(b))
def u_(a, b): return R.uniform(a, b)
def lump(x, y, s=0): return .5*math.sin(x*1.1+s+1.3*math.sin(y*.7))+.5*math.sin(y*1.3+.7*s+math.sin(x*.9))
def soil(x, y, z): k = .62+.30*(.5+.5*lump(x*1.3, y*1.3, z)); return k, k*.95, k*.88
kit.TONE.update({"cave": soil, "ground": soil, "mound": soil})
def cave(P, r, top, name="cave", mat="earth_floor", floor_mat="mud_dark", n=10):      # a tunnel along P: flat ground, a rough round roof
    o = O(nm(name)); g = O(nm("ground"))
    for p, q in zip(P, P[1:]):
        p, q = Vector(p), Vector(q); d = q-p; L = d.length; d.normalize(); s = Vector((-d.y, d.x, 0)); m = max(2, int(L/.8))
        def f(u, v, p=p, d=d, s=s, L=L):
            a = pi*(1.08*v-.04); c = p+d*L*u; k = 1+.10*lump(c.x*1.7+3*math.cos(a), c.y*1.7+3*math.sin(a), 1); w = c-s*math.cos(a)*r*k; return (w.x, w.y, max(-.1, top*k*max(0, math.sin(a))**.62))
        o.sheet(f, m, n, mat); g.sheet(lambda u, v, p=p, d=d, s=s, L=L: tuple(p+d*L*u+s*(v-.5)*2.3*r+Vector((0, 0, .03*lump((p+d*L*u).x*3, v*5)))), m, 4, floor_mat)
        c = (p+q)/2; a = math.degrees(math.atan2(d.y, d.x))
        for e in (-1, 1): w = c+s*e*(r*.98); hh = abs(d.x)*L/2+.1, abs(d.y)*L/2+.1; solid("side", None, (w.x, w.y, 1.5), (max(.3, 2*hh[0]-.4 if abs(d.x) > .5 else .3), max(.3, 2*hh[1]-.4 if abs(d.y) > .5 else .3), 3))
    o.put(); g.put()
# ---------- the village ----------
zone("hall"); W = 9; L = 28; H = 4.7
g = O("ground_hall"); g.sheet(lambda u, v: (-W-.6+(2*W+1.2)*u, -.6+(L+1.4)*v, .05*lump((u-.5)*30, v*40)), 24, 36, "mud_dark"); g.put(); solid("floor", None, (0, 9, -.1), (60, 60, .2))
def rough(p, q, nu, gap=()):                                                            # an earth wall from p to q with gaps (from, to, height)
    o = O(nm("cave_wall")); p, q = Vector(p), Vector(q); d = q-p; ln = d.length; d.normalize(); s = Vector((-d.y, d.x))
    def f(t0, t1, z0, z1, n, m): o.sheet(lambda u, v: (lambda c, z: (c.x, c.y, z))(p+d*(t0+(t1-t0)*u)+s*(.42*lump((t0+(t1-t0)*u)*1.2, (z0+(z1-z0)*v)*1.9, 2)*min(1, (z0+(z1-z0)*v))+.5*((z0+(z1-z0)*v)/H)**2), z0+(z1-z0)*v), n, m, "earth_floor")
    t = 0
    for a, b, h in list(gap)+[(ln, ln, 0)]:
        if a > t: f(t, a, 0, H+.2, max(2, int((a-t)/.9)), 6); m = p+d*(t+a)/2; solid("wall", None, (m.x, m.y, 2), (abs(d.x)*(a-t)+.3, abs(d.y)*(a-t)+.3, 4.6))
        if h: f(a, b, h, H+.2, 3, 4)
        t = b
    o.put()
rough((-W, 0), (-1.5, 0), 0); rough((1.5, 0), (W, 0), 0); O("cave_lintel").sheet(lambda u, v: (-1.6+3.2*u, -.1+.15*lump(u*4, v*4), 2.2+(H-2.0)*v), 4, 4, "earth_floor").put(); rough((W, 0), (W, L), 0, [(11.6, 14.4, 2.3)]); rough((W, L), (-W, L), 0); rough((-W, L), (-W, 0), 0, [(7.9, 10.1, 2.0)])
import tubes; from tubes import smooth, skin, flat, length
TUBES = []
def warren(P, r, top, key):                                # a tunnel that bends and rises; the game makes its sides from the json
    P = smooth(P) if len(P) > 2 else [Vector(P[0]).lerp(Vector(P[1]), k/4) for k in range(5)]; k_ = lambda p, a: 1+.10*lump(p.x*1.7+3*math.cos(a), p.y*1.7+3*math.sin(a), 1); A_ = lambda v: pi*(1.08*v-.04)
    skin("cave", P, lambda v, s, i: (math.cos(pi-A_(v))*r*k_(P[i], A_(v)), max(-.1, top*k_(P[i], A_(v))*max(0, math.sin(A_(v)))**.62)), 10, "earth_floor"); skin("ground", P, lambda v, s, i: ((v-.5)*2.3*r, .03*lump(P[i].x*3+P[i].y*2, v*5)), 4, "mud_dark"); TUBES.append(flat(P, .86*r, 2.4, key=key))
    for k in range(int(length(P)/2.2)): i = R.randrange(1, len(P)-1); f = tubes.frames(P)[i]; q = P[i]+f*u_(-.7, .7); T3("root").tube([(q.x, q.y, q.z+top*.96), (q.x+u_(-.2, .2), q.y+u_(-.2, .2), q.z+top*.8), (q.x+u_(-.3, .3), q.y+u_(-.3, .3), q.z+top*u_(.58, .72))], .03, "bark", 4).put()
def den(cx, cy, r, top, mouths, n=24):                     # a round hole in the earth, tunnels going off at these angles
    o = O(nm("cave_den")); v0 = 2/pi*math.asin(min(1, 2.0/top)); hw = math.asin(1.28/r)
    for k in range(n):
        a0, a1 = 2*pi*k/n, 2*pi*(k+1)/n; am = (a0+a1)/2
        def rf(u, v, a0=a0, a1=a1): a = a0+(a1-a0)*u; q = r*(1+.05*lump(a*3, v*5))*(math.cos(v*pi/2)**.5 if v < .999 else 0); return (cx+q*math.cos(a), cy+q*math.sin(a), top*math.sin(v*pi/2))
        if any(abs((am-m+pi) % (2*pi)-pi) < hw for m in mouths): o.sheet(lambda u, v: rf(u, v0+(1-v0)*v), 1, 3, "earth_floor"); continue
        o.sheet(rf, 1, 6, "earth_floor"); solid("ring", None, (cx+r*math.cos(am), cy+r*math.sin(am), 1.5), (r*.29, r*.29, 3))
    o.put(); O(nm("ground_den")).sheet(lambda u, v: (cx-r-.3+(2*r+.6)*u, cy-r-.3+(2*r+.6)*v, .03*lump(u*12+cx, v*12)), 6, 6, "mud_dark").put()
warren([(-7, -17.5, 0), (-7, -13.5, 0), (-4, -10.5, .35), (0, -9.8, .5), (2.4, -7.2, .3), (1.2, -4, .1), (0, -2, 0), (0, .4, 0)], 1.5, 2.3, "in"); cave([(-8.6, 19, 0), (-12.4, 19, 0)], 1.25, 2.05)
D1, D2, P1 = (12.6, 13), (20.4, 24), (20.6, 5)             # the warren: from the hall one reaches the old rat only the long way round; his short way is shut by a coin, from inside
warren([(8.6, 13, 0), (10.7, 13, 0)], 1.32, 2.15, "hall"); warren([(12.6, 15.0, 0), (12.6, 18, 0), (13.4, 21.4, .25), (15.4, 23.7, .5), (18.3, 24, 0)], 1.3, 2.05, "long"); warren([(20.4, 22.0, 0), (20.0, 20.4, 0), (20.9, 18.8, 0), (21, 16.5, 0)], 1.3, 2.05, "down")
warren([(22.5, 24, 0), (25.5, 24, 0), (28, 21.5, .3), (28.3, 16, .7), (28, 10, .5), (26, 6, .2), (22.6, 5, 0)], 1.3, 2.05, "round"); warren([(12.6, 11.0, 0), (12.6, 8, 0), (13.5, 5.6, .2), (16, 4.6, .3), (18.6, 5, 0)], 1.3, 2.05, "south"); warren([(14.6, 13, 0), (17.7, 13, 0)], 1.3, 2.1, "short")
den(*D1, 2.4, 2.9, (pi, pi/2, -pi/2, 0)); den(*D2, 2.3, 2.8, (pi, 0, -pi/2)); den(*P1, 2.3, 2.7, (pi, 0))
for cx, cy, r, mouths in ((*D1, 2.4, (pi, pi/2, -pi/2, 0)), (*D2, 2.3, (pi, 0, -pi/2)), (*P1, 2.3, (pi, 0)), (21, 13, 3.9, (pi, pi/2))):      # the same lip of earth where a tunnel leaves a den
    for m in mouths:
        q = .90*r; lip = T3("cave_lip"); e_ = Vector((math.cos(m), math.sin(m), 0)); f_ = Vector((-e_.y, e_.x, 0))
        def q_(u, v, cx=cx, cy=cy, e_=e_, f_=f_, q=q): a = u*pi; k = .95+.95*v; d = .08*lump(u*9+cx, v*3)+.20*v*(1-v); return tuple(Vector((cx, cy, 0))+e_*(q+d)+f_*(1.28*math.cos(a)*k)+Vector((0, 0, 2.03*math.sin(a)**.7*k-.05)))
        lip.sheet(q_, 14, 3, "earth_floor"); lip.sheet(lambda u, v, g=q_: g(1-u, v), 14, 3, "earth_floor"); lip.put()
c = k_("coin_door"); c.lathe([(1.22, 0), (1.25, .03), (1.25, .15), (1.22, .18), (1.06, .18), (1.04, .14), (0, .14)], "bronze", 28).box((0, 0, .13), (.46, .46, .03), "soot"); c.put(at(15.55, 13, 1.14, ry=-90))
for cx, cy, ax, w_, h_ in ((8.75, 13, -1, 1.32, 2.15), (-8.75, 19, 1, 1.25, 2.05), (0, .15, 0, 1.5, 2.3)):       # a lip of earth round each mouth: no gap between wall and tunnel
    lip = T3("cave_lip")
    def q_(u, v, cx=cx, cy=cy, ax=ax, w_=w_, h_=h_): a = u*pi; k = .97+.75*v; d = .10*lump(u*9, v*3)+.20*v*(1-v)-.25*v; e, z = w_*math.cos(a)*k, h_*math.sin(a)**.7*k-.05; return (cx+ax*d, cy+e, z) if ax else (cx+e, cy+d, z)
    lip.sheet(q_, 14, 3, "earth_floor"); lip.sheet(lambda u, v: q_(1-u, v), 14, 3, "earth_floor"); lip.put()
O("cave_end").sheet(lambda u, v: (-8.9+3.8*u, -17.4, 2.6*v), 3, 3, "earth_floor").put(); solid("end", None, (-7, -17.4, 1), (4, .3, 3)); O("cave_end2").sheet(lambda u, v: (-12.3, 17.4+3.2*u, 2.5*v), 3, 3, "earth_floor").put(); solid("end2", None, (-12.4, 19, 1), (.3, 3, 3))
dome = O("cave_mot"); dome.sheet(lambda u, v: (21+3.9*(1+.07*lump(u*19, v*6))*math.cos(u*2*pi+.38+pi)*math.cos(v*pi/2)**.45 if v < 1 else 21, 13+3.9*(1+.07*lump(u*19, v*6))*math.sin(u*2*pi+.38+pi)*math.cos(v*pi/2)**.45 if v < 1 else 13, 2.9*math.sin(v*pi/2)), 20, 6, "earth_floor") if False else None
for k in range(20):                                                                     # his round room, open to the tunnel
    a0, a1 = 2*pi*k/20, 2*pi*(k+1)/20; am = (a0+a1)/2
    def rf(u, v, a0=a0, a1=a1): a = a0+(a1-a0)*u; r = 3.9*(1+.05*lump(a*3, v*5))*(math.cos(v*pi/2)**.5 if v < .999 else 0); return (21+r*math.cos(a), 13+r*math.sin(a), 3.0*math.sin(v*pi/2)+(.0))
    if abs(am-pi) < .42 or abs(am-pi/2) < .42: dome.sheet(lambda u, v: rf(u, .58+.42*v), 1, 3, "earth_floor"); continue
    dome.sheet(rf, 1, 6, "earth_floor"); solid("ring", None, (21+3.9*math.cos(am), 13+3.9*math.sin(am), 1.5), (1.1, 1.1, 3))
dome.put(); O("ground_mot").sheet(lambda u, v: (17+8*u, 9+8*v, .03*lump(u*12, v*12)), 8, 8, "mud_dark").put()
pl = O("plank_floor")                                                                   # the floor of the communal house is their sky
for k in range(13):
    x = -W-.4+(2*W+1.0)*k/13; w = (2*W+1.0)/13-(.05 if k % 3 else .16); pl.box((x+w/2, L/2, H+u_(-.03, .05)), (w, L+1, .22), "wood_dark")
pl.put(shade=False); [T3("joist").box((0, y, H-.42), (2*W+1, .5, .46), "post_wood").put() for y in (3.2, 10.0, 16.4, 22.8)]
PILLARS = [(s*4.6, y) for y in (7, 19) for s in (-1, 1)]
for x, y in PILLARS: o = T3("foot_stone"); o.lathe([(1.75, 0), (1.85, .25), (1.72, .55), (1.45, .72)], "rock", 16, (x, y, 0)); o.put(); o = T3("column"); o.lathe([(1.12, .7), (1.18, 1.6), (1.15, H+.2)], "bark", 14, (x, y, 0), caps=False); o.put(); solid("column", None, (x, y, 1.5), (3.0, 3.0, 3))
# what they have carried down here in three hundred years
def match(o, a, b, r=.035, head=True): a, b = Vector(a), Vector(b); o.tube([a, b], r, "wood_pale", 4); head and o.tube([b-(b-a).normalized()*.12, b+(b-a).normalized()*.02], r*1.7, "c_red", 5)
def hut(x, y, rz, k):                                                                   # a mound with a round door; over the door what the family is proud of
    M = at(x, y, 0, rz=rz); r = u_(1.05, 1.45); h = u_(1.25, 1.9); o = T3("mound"); o.sheet(lambda u, v: (r*(1+.10*lump(u*9+k, v*5))*math.cos(u*2*pi)*math.cos(v*pi/2)**.7 if v < 1 else 0, .8*r*(1+.10*lump(u*9+k, v*5))*math.sin(u*2*pi)*math.cos(v*pi/2)**.7 if v < 1 else 0, h*math.sin(v*pi/2)), 14, 6, ("clay", "earth_floor", "clay")[k % 3]); o.put(M)
    d = T3("door_hole"); d.face([(.36*math.cos(a), -.83*r, .40+.42*math.sin(a)) for a in [2*pi*q/12 for q in range(12)]], "soot"); d.tube([(.40*math.cos(a), -.84*r, .40+.46*math.sin(a)) for a in [-.45+pi*1.28*q/9 for q in range(10)]], .05, "straw", 5); d.put(M, shade=False)
    q = T3("pride"); z = h*.72
    if k % 7 == 0: q.box((0, -.72*r, z), (.62, .10, .44), "c_yellow", {"front": ("labels", cell(k % 16))})
    elif k % 7 == 1: q.lathe([(.24, 0), (.24, .05), (.20, .07)], "c_teal", 12)
    elif k % 7 == 2: [match(q, (e*.12-.2, -.75*r, z-.05), (e*.12-.2+.05, -.75*r, z+.42)) for e in range(4)]
    elif k % 7 == 3: q.lathe([(.16, 0), (.16, .03), (.11, .05), (.11, .22), (.16, .24), (.16, .27)], ["wood_pale", "wood_pale", "c_pink", "wood_pale", "wood_pale"], 10)
    elif k % 7 == 4: q.box((0, -.70*r, z), (.50, .12, .62), "c_red", {"front": ("labels", cell((k*3) % 16))})
    elif k % 7 == 5: q.lathe([(.19, 0), (.22, .09)], "c_green", 12)
    else: q.tube([(-.5, -.78*r, z), (.5, -.78*r, z+.10)], .045, "c_yellow", 6).tube([(.5, -.78*r, z+.10), (.62, -.78*r, z+.112)], .03, "c_black", 5)
    q.put(M if k % 7 not in (1, 3, 5) else M @ at(0, -.80*r, z, rx=80), shade=False); solid("hut", None, (x, y, .7), (1.9*r*.8, 1.9*r*.8, 1.4))
SPOTS = [(-7.4, 2.6, 60), (-7.5, 5.7, 90), (-7.5, 9.0, 88), (-7.4, 12.4, 95), (-7.4, 15.4, 100), (7.4, 2.4, -55), (7.5, 5.4, -90), (7.5, 8.6, -92), (7.4, 16.6, -80), (7.4, 19.8, -95), (7.3, 23.0, -70), (-7.0, 23.6, 62), (-4.2, 1.9, 20), (4.3, 1.8, -24)]
for k, (x, y, a) in enumerate(SPOTS): hut(x, y, a, k)
for k in range(12):                                                                     # fences of matches, paths of broken bowl, heaps of grain
    s = (-1, 1)[k % 2]; x, y = s*u_(5.3, 5.8), 3.4+k*1.9; o = T3("match_fence"); [match(o, (x, y+e*.16, 0), (x+u_(-.04, .04), y+e*.16, u_(.42, .55)), .028) for e in range(6)]; o.tube([(x, y-.05, .30), (x, y+.9, .32)], .014, "straw", 4); o.put()
def grain(o, M, s=1.0): o.lathe([(0, -.16*s), (.045*s, -.09*s), (.055*s, 0), (.04*s, .09*s), (0, .15*s)], "rice", 6) if M is None else None
def heap(x, y, n, r, mat="straw"):
    o = T3("grain_heap"); o.sheet(lambda u, v: (x+r*math.cos(u*2*pi)*(1-v), y+r*math.sin(u*2*pi)*(1-v), .75*r*v**.8), 12, 4, mat)
    for _ in range(n): a, b = u_(0, 6.28), u_(0, 1); q = r*(1.15-b); M = Vector((x+q*math.cos(a), y+q*math.sin(a), .72*r*b+.03)); e = Vector((u_(-1, 1), u_(-1, 1), u_(-.3, .3))).normalized()*.10; o.tube([M-e, M-e*.3, M+e*.4, M+e], .034, "xoi" if mat == "rice" else "straw", 4)
    o.put()
heap(6.4, 25.6, 46, 1.25); heap(-5.9, 26.0, 40, 1.05); heap(0.6, 12.4, 0, .01)
b = T3("big_bowl"); b.lathe([(.42, 0), (.40, .12), (.78, .55), (.88, .78), (.84, .78), (.72, .52), (0, .2)], ["c_white", "c_white", "c_blue", "c_white", "c_white", "c_white"], 18, caps=False); b.put(at(3.2, 24.8, .22, rx=24, rz=20)); solid("bowl", None, (3.2, 24.8, .5), (1.5, 1.5, 1))
for x, y, a, l, m in ((-3.0, 12.2, 12, 1.9, "c_yellow"), (2.9, 14.2, 74, 2.2, "c_red"), (-2.4, 3.2, 40, 1.5, "c_blue")): o = T3("pencil"); o.tube([(0, 0, .09), (l, 0, .09)], .085, m, 6).lathe([(.085, 0), (.02, .22), (0, .26)], ["wood_pale", "coal"], 6) if False else o.tube([(0, 0, .09), (l, 0, .09)], .085, m, 6).tube([(l, 0, .09), (l+.2, 0, .09)], .035, "wood_pale", 6); o.put(at(x, y, 0, rz=a))
for k in range(16): T3("coin").lathe([(.13, 0), (.13, .03)], "bronze" if k % 2 else "alu", 10).put(at(u_(-2.6, 2.6), u_(1, 22), .02, rx=u_(-8, 8), ry=u_(-8, 8)))
for k in range(70): a = T3("chaff"); x, y = u_(-6.4, 6.4), u_(-9, 27); x *= .2 if y < 0 else 1; e = u_(0, 6.28); a.tube([(x, y, .05), (x+.16*math.cos(e), y+.16*math.sin(e), .06)], .02, "straw", 3); a.put(shade=False)
for k in range(9): y = 1.5+k*3.0; x = (-1)**k*u_(2.4, 3.2); T3("root").tube([(x, y, H-.2), (x+u_(-.3, .3), y+.2, H-1.0), (x+u_(-.5, .5), y+.1, H-u_(1.5, 2.2))], .045, "bark", 5).put()
# the head man's seat: a broken incense bowl upside down on a stone, the register hung behind it
o = T3("dais"); o.lathe([(2.3, 0), (2.2, .34), (2.0, .42)], "rock", 16, (0, 24.6, 0)); o.put(); o = T3("seat"); o.lathe([(.95, 0), (.88, .24), (.70, .62), (.52, .78), (0, .80)], ["c_blue", "c_white", "c_white", "c_white"], 18, (0, 25.2, .42)); o.put(); solid("dais", None, (0, 24.9, .4), (3.6, 3.0, .84))
o = T3("register"); o.sheet(lambda u, v: (-1.5+3.0*u, 27.0-.15*math.sin(u*pi), 1.2+1.9*v), 10, 5, "wattle"); [o.box((-1.3+.145*(q % 18), 26.80-.15*math.sin((.07+.048*(q % 18))*pi), 1.45+.36*(q//18)), (.035, .02, .20), "soot") for q in range(72)]; o.put(); [match(o2, (s*1.7, 27.1, .0), (s*1.66, 27.0, 3.4), .07) or o2.put() for s in (-1, 1) for o2 in [T3("post")]]
LAMPS = [(-3.0, 2.4), (3.4, 9.8), (-3.4, 14.8), (3.2, 20.2), (-1.9, 25.6), (1.9, 25.6)]
for x, y in LAMPS: o = T3("candle_end"); o.lathe([(.20, 0), (.24, .05), (.13, .07), (.125, .34)], ["tin", "tin", "c_red"], 10, (x, y, 0)); o.face([(x-.06, y, .34), (x+.06, y, .34), (x+.06, y, .62), (x-.06, y, .62)], "flame", A).face([(x, y-.06, .34), (x, y+.06, .34), (x, y+.06, .62), (x, y-.06, .62)], "flame", A); o.put(shade=False)
# the book-keeper: blind, among rolls of wattle with the marks of four head men
for k in (0, 1, 2, 3, 4, 6): a = -2.2+k*.72-.12*(k == 4)+.05*(k == 6); x, y = 21+3.0*math.cos(a), 13+3.0*math.sin(a); o = T3("roll"); o.lathe([(.26, 0), (.30, .5), (.27, u_(1.1, 1.7))], "wattle", 10); o.put(at(x, y, 0, rx=u_(-8, 8), ry=u_(-8, 8)))
o = T3("nest"); o.lathe([(.9, 0), (1.05, .16), (.8, .26), (.4, .14), (0, .12)], "straw", 14, (22.4, 13, 0)); o.put(); o = T3("peanut"); [o.lathe([(0, 0), (.13, .08), (.10, .2), (.14, .32), (0, .42)], "clay", 7, (20.3+.3*q, 14.9, .0)) for q in range(4)]; o.put()
# what lies in the three holes of the warren: a store of rice and peanuts, a wall of things nobody owns any more, a heap to sleep on
heap(20.9, 3.9, 40, 1.0, "rice"); heap(21.9, 5.9, 24, .7); [T3("peanut").lathe([(0, 0), (.13, .08), (.10, .2), (.14, .32), (0, .42)], "clay", 7, (19.6+.28*q, 6.5-.1*(q % 2), 0)).put() for q in range(4)]
o = T3("thimble"); o.lathe([(.30, 0), (.27, .42), (.20, .58), (0, .60)], "alu", 12, (20.0, 3.5, 0)); o.put(); o = T3("cap_"); o.lathe([(.24, 0), (.26, .07), (.22, .10)], "c_red", 12, (21.7, 3.4, 0)); o.put()
for k in range(9): a = .35+k*.27; x, y = D2[0]+2.0*math.cos(a), D2[1]+2.0*math.sin(a); o = T3("lost"); [o.lathe([(.17, 0), (.17, .03)], "c_white", 10), o.box((0, 0, .15), (.30, .06, .30), ("c_blue", "c_teal", "c_pink")[k % 3], {"front": ("labels", cell((k*5) % 16))}), o.tube([(-.3, 0, .05), (.3, 0, .09)], .05, "c_green", 6)][k % 3]; o.put(at(x, y, .03+(.5 if k % 3 == 0 else 0), rx=70 if k % 3 == 0 else 0, rz=math.degrees(a)+90))
o = T3("rags"); o.lathe([(.95, 0), (1.05, .14), (.7, .24), (.2, .14), (0, .12)], "blanket_army", 13, (D1[0]+1.0, D1[1]+1.15, 0)); o.put(); [T3("chaff").tube([(D1[0]+u_(-1.8, 1.8), D1[1]+u_(-1.8, 1.8), .04), (D1[0]+u_(-1.8, 1.8), D1[1]+u_(-1.8, 1.8), .05)], .012, "straw", 3).put(shade=False) for k in range(6)]
DENS = [(D1[0]-.9, D1[1]+1.5), (D2[0]+1.3, D2[1]-1.3), (P1[0]-.8, P1[1]-1.5)]
for x, y in DENS: o = T3("candle_end"); o.lathe([(.20, 0), (.24, .05), (.13, .07), (.125, .24)], ["tin", "tin", "c_red"], 10, (x, y, 0)); o.face([(x-.06, y, .24), (x+.06, y, .24), (x+.06, y, .52), (x-.06, y, .52)], "flame", A).face([(x, y-.06, .24), (x, y+.06, .24), (x, y+.06, .52), (x, y-.06, .52)], "flame", A); o.put(shade=False)
# the niche behind the foot of the column: one grain for every night
for k in range(7): o = k_(f"grain7_{k}"); o.tube([(-.13, 0, 0), (-.05, 0, .012), (.05, 0, .012), (.14, 0, 0)], .05, "rice", 6); o.put(at(-11.6, 18.1+.3*k, .07, rz=u_(-14, 14)), shade=False)
o = T3("moss_bed"); o.lathe([(.50, 0), (.56, .07), (.34, .10), (0, .06)], "straw", 12, (-11.7, 20.3, 0)); o.put()
# what hangs on the earth walls: roots, threads with husks, scraps of wedding paper, a shelf with a stub of candle
for cx, cy, r, n in ((21, 13, 3.55, 15), ):
    for k in range(n):
        a = -2.55+k*5.1/(n-1)
        if abs(a-pi/2) < .5: continue
        x, y = cx+r*math.cos(a), cy+r*math.sin(a); o = T3("hang"); z = u_(1.9, 2.3); q = u_(.5, 1.3)
        o.tube([(x, y, z), (x-.10*math.cos(a), y-.10*math.sin(a), z-q*.5), (x-.06*math.cos(a), y, z-q)], .022, "bark" if k % 2 else "straw", 4)
        if k % 2 == 0: [o.lathe([(0, -.07), (.05, 0), (0, .07)], "rice" if e % 2 else "clay", 5, (x-.08*math.cos(a), y-.08*math.sin(a), z-q*(.3+.22*e))) for e in range(4)]
        o.put(shade=False)
for k, (y, z, w, h, m) in enumerate(((17.85, 1.15, .46, .62, "red_cloth"), (18.5, 1.45, .34, .34, "c_red"), (19.2, 1.30, .60, .44, "c_red"), (20.0, 1.05, .40, .58, "red_cloth"), (20.45, 1.55, .26, .30, "c_yellow"))): o = T3("scrap"); o.face([(-12.12+.03*k, y-w/2, z-h/2), (-12.10+.03*k, y+w/2, z-h/2+.05), (-12.06+.03*k, y+w/2-.04, z+h/2), (-12.08+.03*k, y-w/2+.03, z+h/2-.03)][::-1], m); o.put(shade=False)
o = T3("shelf"); o.box((-12.0, 19.9, .62), (.42, .9, .06), "wood_pale").lathe([(.10, .68), (.09, .92)], "c_red", 8, (-11.98, 19.8, 0)).lathe([(.13, .68), (.15, .80), (.13, .80), (0, .70)], "c_white", 9, (-11.98, 20.15, 0)); o.put()
# ---------- the hollow under the altar ----------
zone("hollow"); X = 60; HW = 2.6; HD = 2.2; HH = 2.1
def plank_wall(p, q, hole=None):                                                        # old boards with a gnawed hole (centre along the wall, half width, height)
    p, q = Vector(p), Vector(q); d = q-p; ln = d.length; d.normalize(); o = O(nm("rotten_wall")); rz = math.degrees(math.atan2(d.y, d.x))
    for a, b, z0, z1 in ([(0, ln, 0, HH)] if not hole else [(0, hole[0]-hole[1], 0, HH), (hole[0]+hole[1], ln, 0, HH), (hole[0]-hole[1], hole[0]+hole[1], hole[2], HH)]):
        n = max(1, int((b-a)/.5+.5))
        for k in range(n): t = a+(b-a)*(k+.5)/n; o.box((t, 0, z0), ((b-a)/n-.02, .18, z1-z0), "wood_dark" if k % 3 and z0 == 0 else "post_wood")
        if z0 == 0: m = p+d*(a+b)/2; solid("rotten", None, (m.x, m.y, 1), (abs(d.x)*(b-a)+.2, abs(d.y)*(b-a)+.2, 2.4))
    if hole:
        c0, hw, hh = hole
        for sg in (-1, 1):                                                              # the boards round the hole, flush with the others, lit from both sides
            arc = [(c0+sg*hw*math.cos(q/5*pi/2), hh*math.sin(q/5*pi/2)**.6) for q in range(6)]+[(c0+sg*hw*1.02, hh*1.02)]
            for y, turn in ((-.088, sg > 0), (.088, sg < 0)): o.face([(t, y, z) for t, z in (arc[::-1] if turn else arc)], "post_wood")
        for k in range(11): t = k/10*pi; o.tube([(hole[0]+hole[1]*math.cos(t)*1.02, 0, hole[2]*math.sin(t)**.6), (hole[0]+hole[1]*math.cos(t)*u_(.74, .92), -.02, hole[2]*math.sin(t)**.6*u_(.8, .95))], .05, "wood_pale", 4)
        m = p+d*hole[0]; solid("plug", None, (m.x-d.y*-.14, m.y-d.x*.14 if abs(d.x) > .5 else m.y, .7), (abs(d.x)*hole[1]*2+.1, abs(d.y)*hole[1]*2+.1, 1.6))
    o.put(at(p.x, p.y, 0, rz=rz))
plank_wall((X-HW, -HD), (X+HW, -HD), (HW, .62, 1.15)); plank_wall((X+HW, -HD), (X+HW, HD), (HD, .55, 1.0)); plank_wall((X+HW, HD), (X-HW, HD)); plank_wall((X-HW, HD), (X-HW, -HD), (HD, .55, 1.0))
O("rotten_floor").sheet(lambda u, v: (X-5+10*u, -6+12*v, .02*lump(u*14, v*14)), 14, 14, "wood_dark").put(); solid("hfloor", None, (X, 0, -.1), (14, 14, .2)); o = O("rotten_roof"); [o.box((X-HW+.3+.6*k, 0, HH+u_(0, .05)), (.56, 2*HD+.3, .16), "wood_dark") for k in range(9)]; o.put()
O("hollow_dark").face([(X-7, -6, -.5), (X+7, -6, -.5), (X+7, -6, 4), (X-7, -6, 4)], "soot").put(shade=False)
o = T3("bed"); o.lathe([(.8, 0), (.95, .16), (.6, .24), (.2, .12), (0, .1)], "red_cloth", 14, (X+.9, 1.35, 0)); o.put(); o = T3("ash"); o.lathe([(.7, 0), (.3, .16), (0, .22)], "c_grey", 12, (X-1.7, 1.5, 0)); o.put()
for k in range(5): T3("stub").tube([(X-1.5+.16*k, 1.3+.1*k, .03), (X-1.35+.16*k, 1.75, .25+.05*k)], .02, "c_red" if k % 2 else "c_brown", 5).put()
bt = k_("old_button"); bt.lathe([(.20, 0), (.24, .03), (.20, .05), (.10, .035), (0, .035)], "c_teal", 14); bt.put(at(X-.4, 1.72, .18, rx=72)); tr = k_("trap_spring"); tr.tube([(.11*math.cos(t*.9), .11*math.sin(t*.9), .02*t) for t in range(30)], .022, "rust", 5); tr.put(at(X+1.9, .9, .1, ry=80))
b = k_("cold_bowl"); b.lathe([(.28, 0), (.27, .09), (.52, .38), (.58, .54), (.55, .54), (.47, .36), (0, .15)], ["c_white", "c_white", "c_blue", "c_white", "c_white", "c_white"], 18, caps=False); b.put(at(X, -4.0, 0))
# the paw: as long as the room is deep; it lies along -y from its elbow
p = k_("paw"); rr = [(.44, 1.4), (.42, .6), (.36, -.4), (.33, -1.3), (.40, -1.75)]
for (r0, y0), (r1, y1) in zip(rr, rr[1:]): p.sheet(lambda u, v, r0=r0, r1=r1, y0=y0, y1=y1: ((r0+(r1-r0)*v)*math.cos(-u*2*pi), y0+(y1-y0)*v, (r0+(r1-r0)*v)*math.sin(-u*2*pi)*.92), 10, 2, "pelt_cat")
def blob(o, c, r, m, nu=9, nv=6): o.sheet(lambda u, v: (c[0]+r[0]*math.cos(u*2*pi)*math.sin(v*pi), c[1]+r[1]*math.sin(u*2*pi)*math.sin(v*pi), c[2]-r[2]*math.cos(v*pi)), nu, nv, m)
blob(p, (0, -1.95, -.05), (.52, .46, .32), "pelt_cat"); blob(p, (0, -1.95, -.26), (.24, .22, .14), "hide_bare")
for k, x in enumerate((-.40, -.14, .14, .40)):
    y = -2.25-.12*(k in (1, 2)); blob(p, (x, y, -.08), (.17, .26, .18), "pelt_cat", 7, 5); blob(p, (x, y-.02, -.22), (.09, .11, .07), "hide_bare", 6, 4)
    p.tube([(x, y-.16, .02), (x*1.06, y-.36, .0), (x*1.1, y-.50, -.14), (x*1.1, y-.54, -.30)], .045, "fang", 5)
p.put(at(X, -6, -3), shade=False)
# ---------- between the tiles and the rafters of the communal house ----------
zone("loft"); X = -60; GAPS = [5.0, 11.0, 17.0]; WD = 1.15
o = O("loft_boards"); [o.box((X-1.9+.48*k, 11, -.12), (.46, 27, .12), "wood_dark" if k % 2 else "post_wood") for k in range(9)]; o.put(); solid("lfloor", None, (X, 11, -.1), (6, 27, .2)); [solid("lside", None, (X+s*(WD+.15), 11, 1), (.3, 27, 2.6)) for s in (-1, 1)]; [solid("lend", None, (X, y, 1), (3, .3, 2.6)) for y in (-1.6, 21.2)]
def tiles(y0, y1, x0=-3.2, x1=3.2): O(nm("roof_tiles")).sheet(lambda u, v: (X+x0+(x1-x0)*u, y0+(y1-y0)*v, 1.42+.14*(x0+(x1-x0)*u)+.05*math.sin(v*40)), 6, max(2, int((y1-y0)*3)), "ngoi").put()
e = -2.0
for gy in GAPS: tiles(e, gy-.55); tiles(gy-.55, gy+.55, -3.2, -.52); tiles(gy-.55, gy+.55, .52, 3.2); e = gy+.55
tiles(e, 22)
for k in range(12): T3("rafter").box((X, -1+k*2.0, 1.18), (6.4, .20, .18), "post_wood").put(at(0, 0, 0)) if all(abs(-1+k*2.0-q) > .6 for q in GAPS) else None
for s in (-1, 1): o = T3("loft_side"); [o.box((X+s*(1.55+.1*(k % 2)), -1.4+k*.9, 0), (.5, .86, 1.5), "post_wood" if k % 3 else "wood_dark") for k in range(26)]; o.put()
for k in range(26): T3("leaf_dry").tube([(X+u_(-.9, .9), u_(-1, 21), .03), (X+u_(-.9, .9), u_(-1, 21), .05)], .012, "straw", 3) if False else T3("bat_dirt").lathe([(.06, 0), (0, .05)], "soot", 5, (X+u_(-.9, .9), u_(-1, 21), 0)).put(shade=False)
o = T3("dragon"); [blob(o, (X+.1*math.sin(k), 24+.35*k, 3.0+.5*math.sin(k*.9)), (.34, .36, .36), "ngoi", 7, 5) for k in range(14)]; o.put()
json.dump({"lamps": LAMPS, "huts": [[x, y, a] for x, y, a in SPOTS], "gaps": GAPS, "pillars": PILLARS, "tubes": TUBES, "dens": DENS}, open(f"{ROOT}/godot/data/burrow.json", "w"))
finish("burrow", keep=KEEPERS)
