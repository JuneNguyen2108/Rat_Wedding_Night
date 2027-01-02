"""Chapter 4: the cave of the cats behind the bald mountain (mouth, hall) and the throat of rock.   blender -b -P art/cave.py
One metre here is about 16 cm of the real world, as in burrow.py. Godot z = -y. Mouth y -15..0, way in to y 7, hall round (0, 19) radius 12, flat stone (0, 26.5), its throat at the left back.
The throat (scene 39, no light) stands apart at x 60: C1 (60, 0), C2 (54.5, 12), C3 (62, 23), the last room (54, 37)."""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
import tubes; from tubes import smooth, skin, flat, length, frames
kit.SIZE.update({"cavestone": 3.4, "mud_dark": 3.0, "earth_floor": 2.6, "bark": 2.0, "clay": 1.2, "turf": 3.0, "karst": 9.0})
A = (0, 0, 1, 1); R.seed(41); KEEPERS = []
def k_(n): KEEPERS.append(n); return O(n)
def T3(b): return O(nm(b))
def u_(a, b): return R.uniform(a, b)
def lump(x, y, s=0): return .5*math.sin(x*1.1+s+1.3*math.sin(y*.7))+.5*math.sin(y*1.3+.7*s+math.sin(x*.9))
def stone(x, y, z): k = .50+.36*(.5+.5*lump(x*1.1, y*1.1+z*.8, z*.6)); w = .5+.5*math.sin(z*2.1+1.5*lump(x, y)); return k*(.86+.10*w), k*(.90+.06*w), k*.96
kit.TONE.update({"cave": stone, "ground": stone, "stone": stone, "drip": stone, "face": stone})
TUBES = []
def warren(P, r, top, key, name="cave"):                   # a passage that bends and rises
    P = smooth(P) if len(P) > 2 else [Vector(P[0]).lerp(Vector(P[1]), k/4) for k in range(5)]; k_ = lambda p, a: 1+.17*lump(p.x*1.3+3*math.cos(a), p.y*1.3+3*math.sin(a), 1); A_ = lambda v: pi*(1.08*v-.04)
    skin(name, P, lambda v, s, i: (math.cos(pi-A_(v))*r*k_(P[i], A_(v)), max(-.1, top*k_(P[i], A_(v))*max(0, math.sin(A_(v)))**.62)), 11, "cavestone"); skin("ground", P, lambda v, s, i: ((v-.5)*2.3*r, .05*lump(P[i].x*3+P[i].y*2, v*5)), 4, "cavestone"); TUBES.append(flat(P, .84*r, 2.8, key=key)); return P
def den(cx, cy, r, top, mouths, n=24, h=2.2, name="cave_den"):       # a room in the rock with ways going off at these angles (angle, half width)
    o = O(nm(name)); v0 = 2/pi*math.asin(min(1, h/top))
    for k in range(n):
        a0, a1 = 2*pi*k/n, 2*pi*(k+1)/n; am = (a0+a1)/2
        def rf(u, v, a0=a0, a1=a1): a = a0+(a1-a0)*u; b = .07*lump(a*3*(1+r/12), v*5)+.05*lump(a*9, v*9, 2); q = r*(1+b*min(1, v*5))*(math.cos(v*pi/2)**.5 if v < .999 else 0); return (cx+q*math.cos(a), cy+q*math.sin(a), top*math.sin(v*pi/2)*(1+.10*lump(a*4, v*7, 1)*min(1, v*3)))
        if any(abs((am-m+pi) % (2*pi)-pi) < math.asin(min(.99, hw/r)) for m, hw in mouths): o.sheet(lambda u, v: rf(u, v0+(1-v0)*v), 2 if r > 8 else 1, 6 if r > 8 else 3, "cavestone", uv=(a0*r/3.4, v0*1.3*top/3.4, a1*r/3.4, 1.3*top/3.4)); continue
        o.sheet(rf, 2 if r > 8 else 1, 9 if r > 8 else 6, "cavestone", uv=(a0*r/3.4, 0, a1*r/3.4, 1.3*top/3.4)); solid("ring", None, (cx+r*1.02*math.cos(am), cy+r*1.02*math.sin(am), 2), (r*.27, r*.27, 4.4))
    o.put(shade=False); g = O(nm("ground_den")); m = 16 if r > 8 else 6; g.sheet(lambda u, v: (cx-r-.3+(2*r+.6)*u, cy-r-.3+(2*r+.6)*v, .06*lump(u*22+cx, v*22)), m, m, "cavestone"); g.put()
def lips(cx, cy, r, mouths, hw=1.45, top=2.4):            # the lip of rock where a way leaves a room
    for m, _ in mouths:
        lip = T3("cave_lip"); e_ = Vector((math.cos(m), math.sin(m), 0)); f_ = Vector((-e_.y, e_.x, 0))
        def q_(u, v, e_=e_, f_=f_): a = u*pi; k = .93+.95*v; d = .14*lump(u*9+cx, v*3)+.26*v*(1-v); return tuple(Vector((cx, cy, 0))+e_*(.90*r+d)+f_*(hw*math.cos(a)*k)+Vector((0, 0, top*math.sin(a)**.7*k-.05)))
        lip.sheet(q_, 14, 3, "cavestone"); lip.sheet(lambda u, v, g=q_: g(1-u, v), 14, 3, "cavestone"); lip.put()
def mite(x, y, h, r, z=0, down=False, col=True):           # what the drops build: from the ground, or hanging
    o = T3("drip"); s = -1 if down else 1; n = 7; L = [(r*1.5, 0), (r*1.05, .10*h), (r*.80, .30*h), (r*.62, .55*h), (r*.34, .82*h), (r*.10, h)]
    L = [(q*(1+.18*math.sin(i*2.3+x)), t) for i, (q, t) in enumerate(L)]; L = L if not down else [(q, -t) for q, t in L][::-1]; o.lathe(L, "cavestone", n, caps=False); o.put(at(x, y, z, rx=u_(-4, 4), ry=u_(-4, 4), rz=u_(0, 90)))
    if col and not down and r > .22: solid("mite", None, (x, y, h/2), (r*1.9, r*1.9, h))
def boulder(x, y, s, z=0, col=True):
    o = T3("stone"); q = u_(0, 9); f = lambda u, v: (lambda a, b: (lambda k: (s*k*math.cos(a)*math.cos(b), s*k*.85*math.sin(a)*math.cos(b), s*.72*k*math.sin(b)))(1+.22*lump(a*1.5+q, b*3+q)))(u*2*pi, (v-.25)*1.33*pi/2); o.sheet(f, 9, 5, "cavestone"); o.put(at(x, y, z, rz=u_(0, 360)))
    if col: solid("boulder", None, (x, y, z+s*.3), (s*1.5, s*1.4, s*.9))
# ---------- outside: the foot of the bald mountain, grass, the hole ----------
zone("mouth")
g = O("ground_out"); g.sheet(lambda u, v: (-11+22*u, -16+18*v, .10*lump(u*20, v*16)+(.10*max(0, abs(-11+22*u)-3)**1.5)*.35), 18, 14, "turf"); g.put(); solid("floor", None, (30, 15, -.1), (120, 90, .2))
def face_(u, v):                                            # the wall of the mountain with the arch in it
    a = u*pi; k = 1+6.4*v**1.35; x = -2.0*math.cos(a)*k*(1+.10*lump(u*9, v*6)); z = 3.1*math.sin(a)**.62*k*(1+.08*lump(u*7, v*9, 2)); return (x, .25+1.7*v*v-.9*v+.55*lump(u*13, v*7)*min(1, v*3), z-.06)
O("face").sheet(face_, 30, 15, "cavestone").put()
for s in (-1, 1): o = T3("face"); o.sheet(lambda u, v, s=s: (s*(6.6+1.6*u+.7*lump(u*6, v*7, s)+1.2*v), .6-13.5*u*(1 if s > 0 else 1), 5.6*v*(1-.55*u)*(1+.15*lump(u*8, v*3))-.1), 14, 6, "cavestone"); o.sheet(lambda u, v, s=s: (s*(6.6+1.6*(1-u)+.7*lump((1-u)*6, v*7, s)+1.2*v), .6-13.5*(1-u), 5.6*v*(1-.55*(1-u))*(1+.15*lump((1-u)*8, v*3))-.1), 14, 6, "cavestone"); o.put(); solid("side", None, (s*6.9, -6.5, 2), (1.6, 16, 4.4)); solid("jamb", None, (s*4.2, .6, 2), (4.6, 1.0, 4.4))
solid("back", None, (0, -14.6, 2), (16, .5, 4.4))
for k in range(46):
    x, y = u_(-6, 6), u_(-13.5, -.8)
    if abs(x-.5*math.sin(y*.5)) < 1.0: continue
    o = T3("tuft"); h = u_(.5, 1.2); w = .42; [o.face([(-w*math.cos(q), -w*math.sin(q), 0), (w*math.cos(q), w*math.sin(q), 0), (w*math.cos(q), w*math.sin(q), h), (-w*math.cos(q), -w*math.sin(q), h)], "tuft", (0, 0, .5, 1)) for q in (0, 1.1, 2.1)]; o.put(at(x, y, 0, rz=u_(0, 180)), shade=False)
for x, y, s in ((-4.6, -3.2, 1.1), (4.4, -5.0, 1.4), (-3.2, -9.4, .8), (3.0, -1.6, .7), (5.0, -10.4, 1.0), (-5.2, -11.8, 1.3)): boulder(x, y, s)
for k in range(9): x = -1.9+.47*k; o = T3("root"); z = 3.2-.35*abs(x)**1.4; q = u_(.5, 1.5); o.tube([(x, .0, z+.5), (x+u_(-.1, .1), -.12, z-.1), (x+u_(-.2, .2), -.08, z-q)], .028, "bark", 4); o.put(shade=False)
# ---------- the hall ----------
warren([(0, -.2, 0), (0, 2.2, 0), (-1.1, 4.2, .1), (-.4, 6.2, .1), (0, 8.2, 0)], 1.75, 2.9, "in")
zone("hall"); C = (0, 19); HM = [(-pi/2, 1.9), (2.45, 1.9)]; den(*C, 12, 8.4, HM, 28, 2.9); lips(*C, 12, HM, 1.75, 2.9)
warren([(C[0]+10.6*math.cos(2.45), C[1]+10.6*math.sin(2.45), 0), (C[0]+14*math.cos(2.45), C[1]+14*math.sin(2.45), -.1), (-12.6, 29.6, -.5)], 1.6, 2.6, "down")
o = T3("stone_flat"); o.lathe([(2.9, 0), (2.75, .55), (2.55, .86), (0, .90)], "cavestone", 9, (0, 26.4, 0)); o.put(); solid("flat", None, (0, 26.4, .45), (4.6, 4.4, .9))
for a in (.4, 1.9, 3.3, 4.4): o = T3("shard"); o.lathe([(.16, 0), (.30, .14), (.34, .24)], ["c_blue", "c_white"], 9, caps=False); o.put(at(2.05*math.cos(a), 26.4+1.9*math.sin(a), .88, rx=u_(-30, 30), ry=u_(-30, 30)))
for k in range(7): T3("stub").tube([(0, 0, 0), (u_(-.05, .05), 0, u_(.25, .5))], .022, "c_red", 4).put(at(-.9+.16*k, 24.55, .86))
for x, y, h, r in ((-5.2, 12.6, 2.4, .5), (5.9, 14.2, 3.1, .6), (-7.4, 18.2, 2.0, .55), (3.4, 18.4, 1.3, .4), (-2.9, 20.4, 1.7, .42), (7.8, 21.4, 2.6, .6), (5.0, 25.8, 1.9, .45), (-5.6, 24.6, 2.3, .5), (-8.9, 14.9, 1.6, .5), (8.8, 17.4, 1.5, .5), (1.6, 13.4, .8, .3), (-2.9, 15.4, .7, .28)): mite(x, y, h, r)
for k in range(34):
    a = u_(0, 2*pi); q = 10.0*math.sqrt(u_(.02, .85)); x, y = C[0]+q*math.cos(a), C[1]+q*math.sin(a); z = 8.5*math.sqrt(max(.05, 1-(q/12)**4))-.15; mite(x, y, u_(.8, 3.0), u_(.14, .42), z, True)
LEDGE = []
for k in range(15):                                         # shelves in the wall where the others sit
    a = -pi/2+.45+k*(2*pi-.9)/14; z = (1.1, 2.6, 4.0)[k % 3]; q = 12*(.90 if k % 3 == 0 else .86 if k % 3 == 1 else .74); x, y = C[0]+q*math.cos(a), C[1]+q*math.sin(a)
    if abs(a-2.45) < .22: continue
    o = T3("stone_ledge"); o.lathe([(.35, -.9), (1.0, -.25), (1.25, 0), (0, .06)], "cavestone", 8); o.put(at(x, y, z, rz=u_(0, 90))); LEDGE.append([round(x, 2), round(y, 2), round(z+.05, 2)])
for x, y, s in ((-9.3, 21.4, 1.1), (9.4, 24.4, 1.2), (7.2, 11.2, .9), (-7.4, 11.0, 1.0), (2.9, 29.3, .9), (-3.4, 29.0, 1.0)): boulder(x, y, s)
for x, y, r in ((3.9, 11.7, 1.3), (-4.8, 21.9, 1.0)): o = T3("pool"); o.face([(x+r*math.cos(a)*(1+.2*math.sin(a*3)), y+r*.7*math.sin(a), .075) for a in [2*pi*q/12 for q in range(12)]], "black_water"); o.put(shade=False)
def crack(x, y, s):                                          # a block with a hole in it that a rat fits into and a cat does not; s: the side its mouth looks to (-1 west, 1 east)
    o = T3("cave_crack"); P = [(1.75, .05, .05), (1.62, .60, 1.30), (.9, .68, 1.50), (.05, .74, 1.58), (-.14, .98, 1.86), (.30, 1.42, 2.25), (1.2, 1.55, 2.30), (2.1, 1.20, 1.60), (2.55, .30, .30)]; n = len(P)-1
    def f(u, v):
        i = min(n-1, int(v*n)); k = v*n-i; d, w, t = (a+(b-a)*k for a, b in zip(P[i], P[i+1])); a = u*pi; j = (.34*lump(u*6+x, v*7+y)+.14*lump(u*17+y, v*19+x) if v > .45 else .10*lump(u*9+x, v*9+y)+.03); return (x-s*(d+j*.6), y+s*(w+j)*math.cos(a), max(-.05, (t+j)*math.sin(a)**.75-.04))
    o.sheet(lambda u, v: f(u, v*.34), 15, 7, "soot"); o.sheet(lambda u, v: f(u, .34+v*.66), 15, 14, "cavestone", uv=(0, .7, 1.5, 2.1)); o.put()
    for q in (-1, 1): solid("crack", None, (x-s*1.05, y+q*1.02, .9), (2.1, .76, 1.8))
    solid("crack", None, (x-s*2.05, y, .9), (.6, 2.4, 1.8))
for x, y, s in ((4.0, 15.6, -1), (-4.4, 17.6, 1), (2.9, 21.9, -1)): crack(x, y, s)
# ---------- what the one-eyed cat keeps (scene 41): hers, and what belonged to others ----------
def fur(name, mat, ash):
    o = k_(name)
    if ash: o.face([(.34*math.cos(a)*(1+.2*math.sin(a*3)), .28*math.sin(a), .012) for a in [2*pi*q/12 for q in range(12)]], "c_grey")
    for k in range(34):
        a = k*2.4; q = .15*math.sqrt(k/34); w = .018; h = .10+.12*((k*7) % 5)/5; b = a+.8; e = (.10*math.cos(b), .10*math.sin(b)); p = (q*math.cos(a), q*math.sin(a)); t = (-math.sin(b)*w, math.cos(b)*w)
        for z0, z1, c0, c1 in ((.01, h, 0, .6), (h, h*.8, .6, 1.5)): o.face([(p[0]+e[0]*c0-t[0], p[1]+e[1]*c0-t[1], z0), (p[0]+e[0]*c0+t[0], p[1]+e[1]*c0+t[1], z0), (p[0]+e[0]*c1+t[0]*.5, p[1]+e[1]*c1+t[1]*.5, z1), (p[0]+e[0]*c1-t[0]*.5, p[1]+e[1]*c1-t[1]*.5, z1)], mat)
    o.put(shade=False)
fur("her_fur", "c_white", True); fur("old_fur", "c_black", False)
# ---------- the throat: no light ever came here ----------
zone("throat"); C1, C2, C3, C4 = (60, 0), (54.5, 12), (62, 23), (54, 37.5); ang = lambda a, b: math.atan2(b[1]-a[1], b[0]-a[0])
M1 = [ang(C1, C2), .55]; M2 = [ang(C2, C1), ang(C2, C3), 2.78, 1.87]; M3 = [ang(C3, C2), ang(C3, C4), .9]; M4 = [ang(C4, C3)]; W = 1.45
def leg(a, b, ra, rb, key, bend=.6): d = Vector((b[0]-a[0], b[1]-a[1], 0)).normalized(); s = Vector((-d.y, d.x, 0)); p = Vector((*a, 0))+d*ra*.90; q = Vector((*b, 0))-d*rb*.90; warren([tuple(p), tuple(p.lerp(q, .33)+s*bend), tuple(p.lerp(q, .66)-s*bend), tuple(q)], W, 2.5, key)
def dead(a, m, ra, key, L=6.4, bend=.8): e = Vector((math.cos(m), math.sin(m), 0)); s = Vector((-e.y, e.x, 0)); p = Vector((*a, 0))+e*ra*.90; warren([tuple(p), tuple(p+e*L*.45+s*bend), tuple(p+e*L*.8+s*bend*1.3), tuple(p+e*L+s*bend*1.9)], W, 2.5, key)
for c, r, M, t in ((C1, 2.9, M1, 3.4), (C2, 3.2, M2, 4.0), (C3, 3.0, M3, 3.6)): den(*c, r, t, [(m, 1.5) for m in M], 24, 2.2); lips(*c, r, [(m, 0) for m in M], 1.42, 2.3)
den(*C4, 7.2, 6.4, [(M4[0], 1.6)], 28, 2.3); lips(*C4, 7.2, [(M4[0], 0)], 1.45, 2.4)
leg(C1, C2, 2.9, 3.2, "1"); leg(C2, C3, 3.2, 3.0, "2"); leg(C3, C4, 3.0, 7.2, "3"); dead(C1, .55, 2.9, "x1"); dead(C2, 2.78, 3.2, "x2a", bend=.6); dead(C2, 1.87, 3.2, "x2b", bend=.3); dead(C3, .9, 3.0, "x3", bend=-.7)
o = T3("stone_seat"); o.lathe([(2.2, 0), (1.9, .7), (1.5, 1.35), (1.25, 1.62), (0, 1.66)], "cavestone", 9, (53.2, 41.2, 0)); o.put(); solid("seat", None, (53.2, 41.2, .8), (3.4, 3.4, 1.6))
for x, y, h, r in ((49.5, 35.6, 2.6, .5), (58.9, 39.6, 3.4, .6), (57.3, 42.2, 1.6, .45), (50.0, 40.4, 1.5, .4), (55.9, 33.3, 1.2, .35)): mite(x, y, h, r)
for k in range(16): a = u_(0, 6.28); q = 5.4*math.sqrt(u_(.02, .9)); mite(C4[0]+q*math.cos(a), C4[1]+q*math.sin(a), u_(.6, 2.2), u_(.12, .34), 6.3*math.sqrt(max(.05, 1-(q/7.2)**4))-.1, True)
o = T3("tally")                                              # one scratch for every thing he has counted, hand under hand, as high as three legs reach
for row in range(7):
    for k in range(58):
        a = 1.05+k*.031+.008*math.sin(k*2.0); z = .75+.47*row+.05*math.sin(k*.7+row); q = 7.2*.955*(math.cos(math.asin(min(.99, z/6.4))))**.5-.10; h = .36; t = u_(-.02, .02)
        if k % 6 == 5: continue
        x, y = C4[0]+q*math.cos(a), C4[1]+q*math.sin(a); s = Vector((-math.sin(a), math.cos(a), 0))*.022; n_ = Vector((-math.cos(a), -math.sin(a), 0))*.02; p = Vector((x, y, z)); o.face([tuple(p+s), tuple(p-s), tuple(p-s*.4+n_+Vector((0, 0, h))), tuple(p+s*.4+n_+Vector((0, 0, h)))], "c_cream")
o.put(shade=False)
for e in ("x1", "x2a", "x2b", "x3"):                         # where the ground ends: nobody has ever heard a stone arrive
    T = next(t for t in TUBES if t["key"] == e); x, y, _ = T["p"][-2]; o = T3("edge"); o.face([(x+1.35*math.cos(a), y+1.35*math.sin(a), .10) for a in [2*pi*q/10 for q in range(10)]], "soot"); o.put(shade=False)
json.dump({"tubes": TUBES, "ledges": LEDGE, "rooms": [list(C1), list(C2), list(C3), list(C4)]}, open(f"{ROOT}/godot/data/cave.json", "w"))
finish("cave", keep=KEEPERS)
