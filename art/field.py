"""The way in: landslide, slope, rice field, ditch, cotton tree, broken shrine, stone bridge, village gate.   blender -b -P art/field.py
x = east, y = north, z = up (Godot z = -y); origin = middle of the stone bridge, deck at z 0. The land itself comes from art/field_heights.npz (python art/field_heights.py).
godot/data/field.json gets the ways he may walk (with their half width) and every ear of rice."""
import sys, os, json; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import numpy as np
import kit; from kit import *; reset()
from parts import *
kit.SIZE.update({"cloth_dieu": .7, "gao_bark": 2.4, "red_mud": 2.6, "turf": 3.0, "rock": 3.0, "wattle": .5, "dua": .4, "earth_floor": 2.2, "stream": 2.0, "rice_top": 3.2, "clay": .9, "bark": .8})
KEEPERS = []; G = random.Random(8); u_ = G.uniform
def k_(n): KEEPERS.append(n); return O(n)
def T3(b): return O(nm(b))
H = np.load(HERE + "/field_heights.npz"); Z0 = H["z"].astype(float); X0, Y0, ST = float(H["x0"]), float(H["y0"]), float(H["step"])
def grid(a, x, y, st):
    i = np.clip((np.asarray(x, float) - X0) / st, 0, a.shape[1]-1.001); j_ = np.clip((np.asarray(y, float) - Y0) / st, 0, a.shape[0]-1.001); i0 = i.astype(int); j0 = j_.astype(int); f = i-i0; g = j_-j0
    return (a[j0, i0]*(1-f)+a[j0, i0+1]*f)*(1-g) + (a[j0+1, i0]*(1-f)+a[j0+1, i0+1]*f)*g
base = lambda x, y: grid(Z0, x, y, ST)
def smooth(a, b, v): t = np.clip((v-a)/(b-a), 0, 1); return t*t*(3-2*t)
# x, y, half width he may use
A = [(452, -30, 1.5), (446, -32.5, 1.7), (436, -38, 1.6), (430, -41, 1.0), (424, -44, 1.7), (416, -36, 1.8), (408, -27, 2.2), (402, -19, 2.4), (392, -8, 1.8), (378, -3, 1.6), (365, 0, 1.4), (352, 0, 1.2)]
B = [(206, 56, .9), (188, 56, .9), (165, 56, 1.0), (130, 56, 1.0), (95, 56, .9), (81, 56, .9), (76, 50, 1.0), (73.6, 42, 1.0), (73.2, 30, 1.0), (73.1, 20, 1.0), (72.6, 14.5, .6), (69, 13.1, .4), (66.3, 12.0, 1.9), (62, 9, 2.2), (56, 4.5, 1.6), (50, 2, 1.8), (42, .3, 1.3), (34, -1, 1.0), (18, 0, 1.3), (6, 0, .75), (4.6, 0, .62), (-4.6, 0, .62), (-7, 0, 1.0), (-22, 0, 1.05), (-40, 0, 1.3)]
S = [(50, 2, 1.4), (48.5, 9, .9), (46.2, 18, .9), (43.6, 24.6, 1.8)]
DITCH = [(48, -190), (66, -110), (70, -40), (71, 10), (71, 60), (66, 130)]
def dist(P, x, y):                                     # distance to a line, and how far along it
    x = np.asarray(x, float); y = np.asarray(y, float); best = np.full(x.shape, 1e9); along = np.zeros(x.shape); L = 0
    for p, q in zip(P, P[1:]):
        dx, dy = q[0]-p[0], q[1]-p[1]; l = math.hypot(dx, dy); t = np.clip(((x-p[0])*dx + (y-p[1])*dy) / l**2, 0, 1); d = np.hypot(x-p[0]-t*dx, y-p[1]-t*dy); m = d < best; best = np.where(m, d, best); along = np.where(m, L+t*l, along); L += l
    return best, along
class Way:
    def __init__(s, P, flat=None, sig=5):
        s.P = P; s.len = sum(math.hypot(q[0]-p[0], q[1]-p[1]) for p, q in zip(P, P[1:])); s.s = np.arange(0, s.len+.5, .5); s.xy = np.array([s.point(v) for v in s.s]); z = base(s.xy[:, 0], s.xy[:, 1])
        if flat: z = flat(s.xy[:, 0], s.xy[:, 1], z)
        k = np.exp(-(np.arange(-20, 20.5, .5)/sig)**2); s.z = np.convolve(np.pad(z, 40, "edge"), k/k.sum(), "valid")
    def point(s, v):
        for p, q in zip(s.P, s.P[1:]):
            l = math.hypot(q[0]-p[0], q[1]-p[1])
            if v <= l: return p[0]+(q[0]-p[0])*v/l, p[1]+(q[1]-p[1])*v/l
            v -= l
        return s.P[-1][:2]
    def height(s, v): return np.interp(v, s.s, s.z)
def bridge_flat(x, y, z): z = np.where(np.abs(x) < 13, .0, z); z = np.where((x > 70) & (x < 76.5) & (y < 50), -1.62, z); return np.where((x > 60) & (x < 70), -1.55, z)
WA, WB, WS = Way(A), Way(B, bridge_flat, 3.2), Way(S)
def ground(x, y):
    x = np.asarray(x, float); y = np.asarray(y, float); z = base(x, y)
    d, s = dist(S, x, y); w = 1-smooth(1.0, 4, d); z = z*(1-w)+WS.height(s)*w
    d, s = dist(A, x, y); w = 1-smooth(2.1, 8, d); z = z*(1-w)+WA.height(s)*w
    d, s = dist(B, x, y); t = WB.height(s); paddy = smooth(73, 78, x); t = t - .30*paddy*smooth(.85, 1.25, d); w = np.where(x > 77, 1-smooth(9, 17, d), 1-smooth(1.7, 5.5, d)); w = w*smooth(4.5, 5.3, np.abs(x)); z = z*(1-w)+t*w
    q, _ = dist(DITCH, x, y); near = np.abs(y-28) < 60; z = np.where(near & (q < 1.7), np.minimum(z, -2.62+np.clip((q-.65)/1.05, 0, 1)**1.3*1.02), z)
    return z
gz = lambda x, y: float(ground(np.array([x]), np.array([y]))[0])
# ---------- land ----------
def land(name, x0, x1, y0, y1, st, keep, mat, sink=None, shade=False, uvk=None, zone_="land"):
    zone(zone_); xs = np.arange(x0, x1+st*.5, st); ys = np.arange(y0, y1+st*.5, st); X, Y = np.meshgrid(xs, ys); Z = ground(X, Y); Z = Z if sink is None else Z + sink(X, Y); cx, cy = X[:-1, :-1]+st/2, Y[:-1, :-1]+st/2; K = keep(cx, cy); M = mat(cx, cy, (Z[:-1, :-1]+Z[1:, 1:])/2, np.maximum(np.abs(Z[1:, 1:]-Z[:-1, :-1]), np.abs(Z[1:, :-1]-Z[:-1, 1:]))/st); o = O(name)
    for j_, i in zip(*np.nonzero(K)):
        P = [(X[a, b], Y[a, b], Z[a, b]) for a, b in ((j_, i), (j_, i+1), (j_+1, i+1), (j_+1, i))]; m = M[j_, i]; k = uvk or SIZE.get(m, 3); o.face(P, m, [(p[0]/k, p[1]/k) for p in P])
        for e, (dj, di) in enumerate(((-1, 0), (0, 1), (1, 0), (0, -1))):      # an open edge hangs down like a cloth, or the sky shows under it
            if 0 <= j_+dj < K.shape[0] and 0 <= i+di < K.shape[1] and K[j_+dj, i+di]: continue
            u, w = P[e], P[(e+1) % 4]; h = min(6, 1.4+st*.5); o.face([u, (u[0], u[1], u[2]-h), (w[0], w[1], w[2]-h), w], m, [(u[0]/k, u[1]/k), (u[0]/k, (u[1]-h)/k), (w[0]/k, (w[1]-h)/k), (w[0]/k, w[1]/k)])
    return o.put(shade=shade)
def floor_solid(o):
    me = o.data.copy(); me.materials.clear(); q = bpy.data.objects.new(o.name+"_walk-colonly", me); q.matrix_world = o.matrix_world; bpy.context.scene.collection.objects.link(q)
dA = lambda x, y: dist(A, x, y)[0]; dB = lambda x, y: dist(B, x, y)[0]; dS = lambda x, y: dist(S, x, y)[0]; dD = lambda x, y: dist(DITCH, x, y)[0]
near_ = lambda x, y: np.minimum(np.minimum(dA(x, y), dB(x, y)), dS(x, y))
def m_near(x, y, z, sl):
    m = np.full(x.shape, "turf", dtype=object); m[(x > 77) & (dB(x, y) > 1.1) & (x < 330)] = "mud"; m[dD(x, y) < 1.0] = "mud"; m[(np.abs(x-1) < 7) & (np.abs(y) < 34) & (z < -2.2)] = "mud"; m[(np.hypot(x-436, y+38) < 16) & (sl > .75)] = "red_mud"; m[(np.hypot(x-430, y+41) < 11)] = "red_mud"; m[(x > 40) & (x < 47.5) & (np.hypot(x-43, y-26.5) < 3.0)] = "earth_floor"; m[(np.hypot(x-66, y-10) < 2.9)] = "earth_floor"; return m
hole = lambda x, y: ~((np.abs(x) < 5) & (np.abs(y) < 3) & False)
o1 = land("ground_slope", 346, 458, -54, 8, .75, lambda x, y: dA(x, y) < 7.5, m_near, zone_="slope", shade=True); floor_solid(o1)
o2 = land("ground_bank", 77, 208, 47, 65, .6, lambda x, y: dB(x, y) < 7.2, m_near, zone_="bank", shade=True); floor_solid(o2)
o3 = land("ground_edge", -42, 82, -34, 56.6, .6, lambda x, y: (dB(x, y) < 7.2) | (dS(x, y) < 6.4) & (x < 77.2) | (dB(x, y) < 9) & (x >= 77) & (y < 47.2) | (np.abs(x-1) < 11) & (np.abs(y) < 34) | (dD(x, y) < 4) & (y > -30), m_near, zone_="edge", shade=True); floor_solid(o3)
def ribbon(name, W, half, tex, s0=0, s1=None, zone_="land", skip=None):      # the trodden way, a hand above the ground
    zone(zone_); o = O(name); s1 = s1 or W.len; n = int((s1-s0)/.8); L = [-1, -.6, 0, .6, 1]; P = []
    for i in range(n+1):
        v = s0+(s1-s0)*i/n; a = np.array(W.point(max(0, v-.6))); b = np.array(W.point(min(W.len, v+.6))); t = (b-a)/max(1e-6, np.hypot(*(b-a))); c = (a+b)/2; hw = half(v) if callable(half) else half; row = []
        for q in L: x, y = c[0]-t[1]*q*hw, c[1]+t[0]*q*hw; row.append((x, y, gz(x, y)+(.028 if abs(q) < .9 else -.03)))
        P.append(row)
    for i in range(n):
        if skip and skip(*P[i][2][:2]): continue
        for q in range(4): o.face([P[i][q], P[i+1][q], P[i+1][q+1], P[i][q+1]], tex, [((L[q]+1)/2, i*.8/3.2), ((L[q]+1)/2, (i+1)*.8/3.2), ((L[q+1]+1)/2, (i+1)*.8/3.2), ((L[q+1]+1)/2, i*.8/3.2)])
    o.put()
ribbon("road", WA, 1.9, "road_dirt", zone_="slope"); ribbon("bank_way", WB, lambda s: float(np.interp(s, [0, 125, 160, 185, 200, 245], [.85, .85, .9, 1.0, 1.35, 1.6])), "bank", zone_="edge", skip=lambda x, y: abs(x) < 5.4 or 69.3 < x < 72.7 and y < 14.6); ribbon("shrine_way", WS, .55, "bank", zone_="edge")
far_near = lambda x, y: near_(x, y)
def m_mid(x, y, z, sl):
    m = np.full(x.shape, "turf", dtype=object); li = grid(H["lime"].astype(float), x, y, ST*4); out = grid(H["out"].astype(float), x, y, ST*4); m[(out > 9) & (li > .5)] = "rock"; m[(x > 77) & (x < 366) & (out < 1) & (np.hypot(x-262, y+176) > 30)] = "rice_top"; m[(x > 364) & (sl < .22) & (out < 200) & (np.abs(y+15) < 140) & (dA(x, y) > 5)] = "rice_top"; m[(x < -14) & (y > 110) & (out < 1)] = "rice_top"; m[np.hypot(x+152, y-272) < 84] = "rock"; m[(x > 364) & (sl > 1.4) & (np.abs(y+15) < 140)] = "red_mud"; return m
def raise_(x, y): return np.where((x > 78) & (x < 366), .62, 0)*(near_(x, y) > 4) - .10
land("land_mid_a", 309, 471, -96, 60, 3, lambda x, y: (dA(x, y) > 4.2) & (dA(x, y) < 46), m_mid, lambda x, y: -.10 - .5*(dA(x, y) < 6.5), zone_="mid")
# the green roof of the rice from four metres on: he sees over it, never under it
paddy = lambda x, y: (x > 78.5) & (x < 366) & (np.abs(y-20) < 175) & (grid(H["out"].astype(float), x, y, ST*4) < 1) & (np.hypot(x-262, y+176) > 30)
land("rice_roof_near", 79, 214, 34, 78, 1.0, lambda x, y: paddy(x, y) & (dB(x, y) > 3.2) & (dB(x, y) < 20), lambda x, y, z, s: np.full(x.shape, "rice_top", dtype=object), lambda x, y: .60+.07*np.sin(x*1.9+np.sin(y*1.1)*2)*np.sin(y*2.3)-.35*(np.sin(x*.21+1.3)*np.sin(y*.33+x*.05) > .72), zone_="bank", uvk=6.5)
land("land_mid_b", 40, 256, -44, 156, 4, lambda x, y: (near_(x, y) > 3.0) & (near_(x, y) < 100), m_mid, lambda x, y: np.where(paddy(x, y), .55, -.12)-.9*(near_(x, y) < 6.5)-.7*(paddy(x, y) & (dB(x, y) < 20) & (y > 34) & (y < 78))-1.6*(dD(x, y) < 5), zone_="mid", uvk=26)
land("land_mid_c", -60, 80, -70, 90, 4, lambda x, y: (near_(x, y) > 3.0) & (x < 40), m_mid, lambda x, y: -.12-.6*(near_(x, y) < 6.8)-2.5*((np.abs(x-1) < 9) & (np.abs(y) < 32)), zone_="mid", uvk=14)
land("land_far", -700, 980, -620, 740, 20, lambda x, y: (near_(x, y) > 34), m_mid, lambda x, y: np.where(paddy(x, y), .45, -.2)-3.0*(near_(x, y) < 62), zone_="far", uvk=130)
# ---------- rice, to be planted by the game ----------
rice = []
def plant(x0, x1, y0, y1, st, ok, size):
    for x in np.arange(x0, x1, st):
        for y in np.arange(y0, y1, st):
            a, b = x+u_(-.4, .4)*st, y+u_(-.4, .4)*st
            if ok(a, b): lie = math.sin(a*.21+1.3)*math.sin(b*.33+a*.05) > .72; rice.append([round(a, 2), round(-b, 2), round(gz(a, b)-(.02 if not lie else -.02), 2), round(u_(0, 3.14), 2), round((u_(.75, 1.1) if lie else u_(-.12, .2)), 2), round(size*u_(.86, 1.14), 2)])
f_ = lambda fn, x, y: float(fn(np.array([x]), np.array([y]))[0])
plant(79.5, 207, 47, 65, .47, lambda a, b: 1.45 < f_(dB, a, b) < 4.6 and f_(dD, a, b) > 2.4, 1.0)
plant(82, 212, 38, 74, 1.5, lambda a, b: 4.6 <= f_(dB, a, b) < 18, .84)
plant(346, 364, -9, 9, .55, lambda a, b: 1.9 < f_(dA, a, b) < 6.5, 1.0)
# ---------- small tools ----------
def grass(x, y, h=.26, w=.18, z=None): z = gz(x, y) if z is None else z; T3("grass").face([(-w, 0, 0), (w, 0, 0), (w, 0, h), (-w, 0, h)], "grass", (0, 0, 1, 1)).face([(0, -w, 0), (0, w, 0), (0, w, h), (0, -w, h)], "grass", (0, 0, 1, 1)).put(at(x, y, z-.02, rz=u_(0, 180)), shade=False)
def stone(x, y, r, mat="rock"): T3("stone").lathe([(r, 0), (r*.95, r*.35), (r*.5, r*u_(.5, .8)), (0, r*.8)], mat, 6).put(at(x, y, gz(x, y)-r*.12, rx=u_(-10, 10), rz=u_(0, 90)))
def dua(x, y, h=2.6, n=17):                             # thorny screw pine: a stem on stilts, long bent leaves
    z = gz(x, y); o = T3("dua"); o.tube([(0, 0, -.2), (.05, .03, h*.55)], .07, "bark", 6); [o.tube([(.42*math.cos(a), .42*math.sin(a), -.2), (.03, 0, h*.28)], .022, "bark", 4) for a in (0.4, 2.3, 4.4)]
    for k in range(n):
        a = k*2.4+u_(-.2, .2); L = u_(1.0, 1.7); z1 = h*u_(.05, .62); up = u_(.45, 1.1); c, s = math.cos(a), math.sin(a); w = u_(.10, .16); q = lambda t: (c*L*t*(1-.15*t), s*L*t*(1-.15*t), z1+L*up*t-1.5*up*L*t**2.6)
        for t0, t1 in ((0, .4), (.4, .75), (.75, 1)):
            p0, p1 = q(t0), q(t1); w0, w1 = w*(1-t0**2.2), w*(1-t1**2.2)+.004; o.face([(p0[0]-s*w0, p0[1]+c*w0, p0[2]), (p0[0]+s*w0, p0[1]-c*w0, p0[2]), (p1[0]+s*w1, p1[1]-c*w1, p1[2]), (p1[0]-s*w1, p1[1]+c*w1, p1[2])], "dua", (0, t0*2, 1, t1*2))
    o.put(at(x, y, z, rz=u_(0, 360)), shade=False)
def bamboo(x, y, n=9, h0=6, h1=10, spread=.9):
    z = gz(x, y); o = T3("bamboo")
    for i in range(n):
        a, b, h = u_(-spread, spread), u_(-spread, spread), u_(h0, h1); lx, ly = u_(-2, 2), u_(-2, 2); P = [(x+a+lx*(t/5)**2, y+b+ly*(t/5)**2, z-.1+h*t/5-(.5*(t/5)**4)) for t in range(6)]; o.tube(P, .045, "dua" if i % 3 else "wattle", 5)
        for t in (2, 3, 4, 5):
            for q in (0, .8, 1.6, 2.4, 3.2, 4.0, 4.8, 5.6): c = Vector(P[t])+Vector((0, 0, u_(-.6, .3))); e = Vector((math.cos(q+i), math.sin(q+i), u_(-.75, -.1)))*u_(.6, 1.35); sd = Vector((-e.y, e.x, 0)).normalized()*.13; o.face([c-sd*.2, c+e*.5-sd, c+e, c+e*.5+sd], "dua", (.1, 0, .9, 1))
    o.put(shade=False)
def nail_box(name, c, d, mat, M=None, tex=None): return O(name).box(c, d, mat, {"front": (tex, (0, 0, 1, 1))} if tex else None).put(M)
# ---------- B1: the landslide ----------
zone("slope"); mx, my = 430.0, -41.0; tx, ty = np.array([-12.0, -6.0])/math.hypot(12, 6)            # the road runs along (tx, ty) here
def mud_(u, v):                                          # u across the road (-1 uphill .. 1 down), v along it
    a, b = (u-.42)*22, (v-.5)*8.4; edge = max(0, 1-((v-.5)*2+.22*math.sin(u*9))**2)**.7; h = (2.5-1.5*u+.25*math.sin(u*17+v*5)+.22*math.sin(v*13+u*8))*edge; x, y = mx+tx*b+ty*a, my+ty*b-tx*a; return x, y, gz(x, y)+h-.12
O("landslide").sheet(mud_, 26, 14, "red_mud").put(); solid("slide", None, (mx+.4, my-.6, gz(mx, my)+.6), (3.0, 8, 2.4))
for a, b, L, r, rz in ((-2.0, .9, 7.5, .06, 62), (-1.0, .4, 6.5, .05, 71), (.4, 1.6, 8.0, .065, 55), (1.3, -.6, 6.0, .05, 84), (-.4, -2.2, 6.8, .055, 48)):
    x, y = mx+tx*b+ty*a, my+ty*b-tx*a; z = gz(x, y)+1.55; q = math.radians(rz); T3("fallen_bamboo").tube([(x-L/2*math.cos(q), y-L/2*math.sin(q), z-.7), (x, y, z+.25), (x+L/2*math.cos(q), y+L/2*math.sin(q), z-.9)], r, "wattle", 6).put()
    [T3("bamboo_leaves").face([(0, -.2, 0), (.7, -.35, -.2), (1.1, 0, -.5), (.7, .3, -.2)], "dua", (0, 0, 1, 1)).put(at(x+u_(-2.5, 2.5)*math.cos(q), y+u_(-2.5, 2.5)*math.sin(q), z+u_(-.1, .3), rz=u_(0, 360)), shade=False) for _ in range(9)]
for a, b, s in ((3.8, .8, 1.2), (-4.6, 1.8, 1.4), (5.6, -1.4, 1.0)):
    x, y = mx+tx*b+ty*a, my+ty*b-tx*a; o = T3("root_plate"); o.lathe([(.1*s, -.25), (.75*s, 0), (.7*s, .12), (0, .2)], "red_mud", 10); [o.tube([(0, 0, 0), (math.cos(k*.9)*.8*s, math.sin(k*.9)*.8*s, u_(-.3, .2)), (math.cos(k*.9+.2)*1.2*s, math.sin(k*.9+.2)*1.2*s, u_(-.6, .1))], .03, "bark", 4) for k in range(7)]; o.put(at(x, y, gz(x, y)+1.5*s, rx=70, rz=u_(0, 180)))
ex, ey = 436.4, -37.8; rz = math.degrees(math.atan2(ty, tx))
o = O("lime_line"); o.sheet(lambda u, v: (438.6+tx*(.18*v+.12*math.sin(u*7))+ty*(u-.5)*3.7, -36.7+ty*.18*v-tx*(u-.5)*3.7, gz(438.6+ty*(u-.5)*3.7, -36.7-tx*(u-.5)*3.7)+.045), 14, 1, "c_white"); o.put()
b = O("b_dich"); b.box((0, 0, 1.0), (.95, .03, .64), "wood", {"back": ("b_dich", (0, 0, 1, 1))}); [b.box((s*.38, .03, 0), (.05, .05, 1.75), "wood_dark") for s in (-1, 1)]; bx, by = 437.3+ty*1.65, -37.35-tx*1.65; b.put(at(bx, by, gz(bx, by)-.05, rx=-3, rz=rz+90)); KEEPERS.append("b_dich")
o = O("rag_rope"); P0, P1 = (437.6+ty*1.4, -37.2-tx*1.4), (437.6-ty*2.4, -37.2+tx*2.4); q = lambda t: (P0[0]+(P1[0]-P0[0])*t, P0[1]+(P1[1]-P0[1])*t, gz(437.6, -37.2)+.95-.45*math.sin(t*pi)*(1 if t < .999 else 1)); o.tube([q(t/8) for t in range(9)], .008, "straw", 4); [o.face([q(t), (q(t)[0]+.05, q(t)[1]+.05, q(t)[2]), (q(t)[0]+.04, q(t)[1]+.03, q(t)[2]-.26), (q(t)[0]-.02, q(t)[1], q(t)[2]-.22)], "c_red") for t in (.15, .35, .52, .7, .88)]; o.put()
T3("rag_post").tube([(P1[0], P1[1], gz(*P1)-.1), (P1[0], P1[1], gz(*P1)+1.05)], .03, "wattle", 6).put()
for s in (-.72, .72):                                    # the tyre marks end in the mud
    o = O(nm("tyre_marks")); [o.face([(446-(446-435.2)*t/10+ty*(s-.11), -32.5-(38.4-32.5)*t/10-tx*(s-.11), 0), (446-(446-435.2)*(t+1)/10+ty*(s-.11), -32.5-(38.4-32.5)*(t+1)/10-tx*(s-.11), 0), (446-(446-435.2)*(t+1)/10+ty*(s+.11), -32.5-(38.4-32.5)*(t+1)/10-tx*(s+.11), 0), (446-(446-435.2)*t/10+ty*(s+.11), -32.5-(38.4-32.5)*t/10-tx*(s+.11), 0)], "bark") for t in range(10)]
    for i, v in enumerate(o.v): o.v[i] = Vector((v.x, v.y, gz(v.x, v.y)+.05))
    o.put()
KEEPERS += [n for n in ()]; o = k_("tyre_end"); o.box((0, 0, 0), (.7, .3, .01), "mud"); o.put(at(435.4, -38.3, gz(435.4, -38.3)+.05, rz=rz))
o = k_("km_stone"); o.box((0, 0, 0), (.34, .18, .55), "wall_lime"); o.lathe([(.17, 0), (.15, .10), (0, .16)], "c_red", 10, (0, 0, .55)); o.put(at(442.4, -32.6, gz(442.4, -32.6)-.05, ry=6, rz=30))
[stone(mx+u_(-9, 9), my+u_(-9, 9), u_(.10, .34), "red_mud" if k % 2 else "rock") for k in range(26)]
for s in np.arange(2, WA.len, 1.15):                     # verge: grass, wild taro, stones
    x, y = WA.point(s)
    for e in (-1, 1):
        a, b = x+e*u_(1.9, 3.6)*.8, y+e*u_(1.6, 3.4)*.7
        if f_(dA, a, b) > 1.75: grass(a, b, u_(.22, .5), u_(.18, .34))
[bamboo(x, y, 8, 5, 8) for x, y in ((441, -44), (452, -38), (433, -52), (417, -48), (445, -25))]; [tree(x, y, gz(x, y), 5.5, 1.1, n=16) for x, y in ((456, -24), (449, -45), (413, -46), (423, -26), (380, 8))]
[solid("verge_tree", None, (x, y, gz(x, y)+1), (.5, .5, 2)) for x, y in ()]
o = O("cement_bags"); [o.box((u_(-.04, .04)+.55*(k % 2), .1*(k//2 % 2), .15*(k//2)), (.52, .36, .15), "concrete", top=.9) for k in range(6)]; o.put(at(411.5, -34.6, gz(411.5, -34.6), rz=48)); o = O("grave_a")
for x, y in ((386, -14), (372, 6), (356, 7), (58, 16), (55, 20.5), (53, 14.5)): T3("grave").lathe([(1.0, -.1), (.85, .30), (.35, .55), (0, .58)], "turf", 10).box((0, -1.05, -.05), (.36, .10, .45), "concrete").put(at(x, y, gz(x, y), rz=u_(-20, 20)))
def pole(x, y, wires=False):
    z = gz(x, y); o = T3("power_pole"); o.box((0, 0, -.3), (.24, .24, 7.6), "concrete", top=.62); [o.box((0, 0, h), (1.3, .08, .08), "rust") for h in (6.7, 6.1)]; [o.lathe([(.03, 0), (.045, .05), (.03, .10)], "c_white", 6, (a, 0, h+.08)) for h in (6.7, 6.1) for a in (-.55, .55)]; o.tube([(.55, 0, 6.85), (.75, .2, 6.1), (.7, .1, 5.4)], .008, "c_black", 4); o.put(at(x, y, z, rx=u_(-2, 2), ry=u_(-3, 3), rz=80))
[pole(x, y) for x, y in ((420, -29), (383, 2.6), (346, 6), (306, 28), (268, 44), (228, 62), (196, 60.6), (152, 60.8), (108, 60.6), (84, 60), (28, 4.6))]; [solid("pole", None, (x, y, gz(x, y)+1), (.3, .3, 2.4)) for x, y in ((420, -29), (383, 2.6), (28, 4.6))]
# ---------- scarecrows: six, all alike ----------
zone("bank"); CROWS = [(92, -132), (130, 52.2), (212, -165), (214, 168), (345, -96), (348, 112)]
def crow(i, x, y):
    z = gz(x, y) if i == 1 else float(base(x, y)); torn = i == 1; o = O(f"crow_{i}"); o.tube([(0, 0, -.2), (.01, 0, 2.55)], .045, "wattle", 7); o.tube([(-.72, 0, 1.72), (.72, 0, 1.76)], .028, "wattle", 6)
    o.lathe([(.04, 1.98), (.15, 2.03), (.17, 2.18), (.12, 2.32), (.03, 2.38)], "straw", 9); o.lathe([(.36, 2.24), (.10, 2.44), (0, 2.52)], "wattle", 14, caps=False); o.put(at(x, y, z, rz=8)); c = O(f"cloth_{i}"); lo = 1.0 if torn else .32
    c.sheet(lambda u, v: ((.10+.27*math.sin(min(1, v*1.7)*1.45)-.10*v*(1-v)+.035*math.sin(u*2*pi*5+v*3)*v)*math.cos(u*2*pi)*1.35, (.10+.24*math.sin(min(1, v*1.7)*1.45)+.035*math.sin(u*2*pi*5+v*3)*v)*math.sin(u*2*pi), 1.98-(1.98-lo+(.30*abs(math.sin(u*2*pi*3.5+1))*v if torn else .03*math.sin(u*12)))*v), 18, 8, "cloth_dieu")
    for s in (-1, 1): c.sheet(lambda u, v: (s*(.12+.60*v), .085*math.cos(u*2*pi), 1.76+.085*math.sin(u*2*pi)-.10*abs(math.sin(u*pi))*v), 8, 4, "cloth_dieu")
    c.put(at(x, y, z, rz=8)); t = O(f"tie_{i}"); [t.lathe([(r, h), (r+.012, h+.02), (r, h+.04)], "straw", 12, caps=False) for r, h in ((.17, 1.90), (.335, 1.22))]; t.put(at(x, y, z, rz=8)); KEEPERS.extend((f"crow_{i}", f"cloth_{i}", f"tie_{i}"))
    if torn:
        m = k_("post_marks")
        for g in range(8): h = .30+.085*g; [m.box((-.035+.017*q+(.012 if q == 3 else 0), .046, h), (.005, .006, .055), "soot") for q in range(4)]
        m.put(at(x, y, z, rz=8))
[crow(i, x, y) for i, (x, y) in enumerate(CROWS)]
# ---------- B4: work put down in the middle ----------
def on_bank(s, side=0.0): x, y = WB.point(s); a = np.array(WB.point(s+.4))-np.array((x, y)); a /= np.hypot(*a); x, y = x-a[1]*side, y+a[0]*side; return x, y, gz(x, y)+.03
x, y, z = on_bank(31, .62); o = k_("sheaf")
for k in range(9):      # stalks fan out to both sides of the tie, ears at the end
    q = -.5+k*.125; h = .05+.05*(k % 3)+.10*(1-abs(k-4)/4)
    for s_ in (-1, 1): o.face([(0, -.10+.025*k, h+.05), (s_*.62, q*.75-.10, h-.03), (s_*.62, q*.75+.12, h-.02), (0, -.07+.025*k, h+.06)], "rice_card" if s_ > 0 else "straw", (0, 0, 1, 1) if s_ < 0 else [(0, 1), (0, 0), (1, 0), (1, 1)])
o.tube([(0, -.16, .02), (0, -.13, .17), (0, 0, .235), (0, .13, .17), (0, .16, .02)], .016, "wattle", 5); o.put(at(x, y, z, rz=8), shade=False)
x, y, z = on_bank(32.7, .55); o = k_("sickle"); A_ = [-.35+k*.33 for k in range(10)]; R0 = lambda k: .040*math.sin(pi*min(1, (k+.6)/9.6))+.004     # her D: a straight handle, a round blade
for k in range(9):
    a, b = A_[k], A_[k+1]; f = lambda t, d: ((.20+d)*math.cos(t), 0, .20*0+.24+(.24+d)*-math.sin(t-.9)); o.face([f(a, R0(k)), f(b, R0(k+1)), f(b, -R0(k+1)), f(a, -R0(k))], "steel"); o.face([f(a, -R0(k)), f(b, -R0(k+1)), f(b, R0(k+1)), f(a, R0(k))], "steel")
o.tube([(.17, 0, .46), (.20, 0, .52), (.05, 0, .68)], .019, "wood", 6)
o.put(at(x, y, z-.03, rx=-38, rz=70), shade=False)
x, y, z = on_bank(34.0, -.55); o = k_("non"); o.lathe([(.23, 0), (.11, .09), (0, .17)], "wattle", 16, caps=False); o.tube([(-.2, 0, .02), (-.1, .20, .01), (.18, .1, .01)], .006, "c_pink", 3); o.put(at(x, y, z)); x, y, z = on_bank(34.7, -.60); o = k_("flask"); o.lathe([(.055, 0), (.06, .02), (.06, .20), (.03, .24), (.03, .27)], ["c_blue", "c_blue", "c_blue", "c_red"], 9); o.put(at(x, y, z)); x, y, z = on_bank(35.6, .5); k_("sandal").box((0, 0, 0), (.095, .25, .022), "c_blue").tube([(-.04, .05, .02), (0, .09, .06), (.04, .05, .02)], .008, "c_blue", 4).put(at(x, y, z, rz=60))
x, y, z = on_bank(37.4, .62); O("carry_pole").tube([(-.95, 0, .05), (0, 0, .07), (.95, .06, .05)], .022, "wattle", 6).put(at(x, y, z, rz=5)); [O(nm("basket")).lathe([(.14, 0), (.27, .22), (.28, .24), (.24, .22), (.12, .03)], "wattle", 12, caps=False).put(at(x+d, y+.05, z)) for d in (-.6, .7)]
x, y, z = on_bank(40.2, -.6); O("string_bundle").lathe([(.07, 0), (.10, .05), (.07, .10)], "straw", 9).put(at(x, y, z)); O("whetstone").box((.25, .1, 0), (.20, .07, .05), "concrete").put(at(x, y, z, rz=20))
[stone(*on_bank(s, u_(-.9, .9))[:2], u_(.04, .09)) for s in np.arange(4, WB.len-40, 4.5)]
for s in np.arange(.5, 128, .62):
    for e in (-1, 1): x, y, z = on_bank(s, e*u_(.72, 1.15)); grass(x, y, u_(.16, .40), u_(.14, .26))
[T3("snail_eggs").lathe([(.012, 0), (.02, .03), (.012, .07)], "c_pink", 6).put(at(x, y, gz(x, y)+u_(.25, .4))) for x, y in ((174, 57.5), (150, 54.4), (143, 57.6), (120, 54.5), (104, 57.5))]
for s in (52, 53.0, 53.9, 54.9): x, y, z = on_bank(s, .1*(-1)**int(s)); O(nm("buffalo_print")).lathe([(.10, 0), (.07, .004)], "soot", 8).put(at(x, y, z+.004))
# ---------- B6: the ditch ----------
zone("edge")
def water(name, P, half, z, y0, y1, tex="stream"):
    W = Way([(*p, 1) for p in P]); o = k_(name); n = 70; V = []
    for i in range(n+1): s = W.len*i/n; a = np.array(W.point(max(0, s-.5))); b = np.array(W.point(min(W.len, s+.5))); t = (b-a)/np.hypot(*(b-a)); c = (a+b)/2; V.append([(c[0]-t[1]*half*q, c[1]+t[0]*half*q, z) for q in (-1, 1)])
    [o.face([V[i][0], V[i+1][0], V[i+1][1], V[i][1]], tex, [(0, i*.8), (0, i*.8+.8), (1, i*.8+.8), (1, i*.8)]) for i in range(n) if y0 < V[i][0][1] < y1]; o.put(shade=False)
water("ditch_water", [(66, -110), (70, -40), (71, 10), (71, 60), (66, 130)], 1.35, -2.02, -60, 100); water("stream_water", [(14, -160), (5, -55), (0, 0), (-4, 60), (6, 110)], 3.4, -2.92, -90, 90)
o = O("ditch_plank"); [o.box((0, -.17+.34*k, 0), (3.9, .31, .07), "wood" if k else "wood_dark") for k in range(2)]; PZ = float(WB.height(dist(B, np.array([71.0]), np.array([13.7]))[1])[0]); o.put(at(70.85, 13.75, PZ-.02, rz=math.degrees(math.atan2(1.4, 3.6)))); [solid("plank", None, (70.85+k*.93, 13.75+k*.36, PZ-.05), (1.1, 1.0, .2)) for k in (-1.7, -1, 0, 1, 1.7)]; [solid("lid", None, (71, y, max(gz(68.9, y), gz(73.1, y))-.115), (4.3, 3.0, .22)) for y in np.arange(8.5, 45, 3.0)]
[grass(71+e*u_(1.35, 1.9), y, u_(.25, .55), u_(.16, .3)) for y in np.arange(-6, 58, .55) for e in (-1, 1) if not (12 < y < 15.5) and not (e > 0 and 27 < y < 31.5)]
def taro(x, y, z=None):
    z = gz(x, y) if z is None else z; o = T3("taro")
    for k in range(5): a = k*1.3+u_(0, .5); h = u_(.26, .46); c, s = math.cos(a), math.sin(a); o.tube([(0, 0, 0), (c*.12, s*.12, h)], .010, "c_green", 4); lf = [(.02, 0, .05), (.02, -.13, .05), (.16, -.15, .02), (.42, 0, -.12), (.16, .15, .02), (.02, .13, .05)]; W_ = [(c*u*.68-s*v*.62, s*u*.68+c*v*.62, h+w*.7) for u, v, w in lf]; [o.face([W_[0], W_[q], W_[q+1]], "leaf_green" if False else "c_green") for q in range(1, 5)]
    o.put(at(x, y, z-.02), shade=False)
[taro(71+e*u_(1.0, 1.5), y) for y, e in ((-3, 1), (4, -1), (9, 1), (19, -1), (22.5, 1), (25, -1), (33.5, 1), (36, -1), (40, 1), (44, -1), (47, 1))]; [T3("hyacinth").lathe([(.02, 0), (.10, .04), (.05, .09)], "c_green", 6).lathe([(.0, .09), (.03, .12), (0, .17)], "c_teal" if k % 4 == 0 else "c_green", 5).put(at(71+u_(-.9, .3), 15.5+k*.33+u_(-.1, .1), -2.05)) for k in range(22)]
o = O("eel_trap"); o.lathe([(.05, 0), (.10, .12), (.10, .55), (.03, .72)], "wattle", 9, caps=False); o.put(at(72.45, 34.2, gz(72.45, 34.2)+.06, rx=84, rz=20)); O("fish_jar").lathe([(.05, 0), (.055, .02), (.05, .09)], "glass", 8, caps=False).put(at(72.55, 32.1, gz(72.55, 32.1), rx=60)); O("wash_stone").box((0, 0, -.12), (.75, .5, .16), "rock", top=.9).put(at(72.35, 29.2, gz(72.6, 29.2)+.03, rz=4))
for k in range(70): a, r = u_(0, 6.28), u_(0, 1)**.5; x, y = 60+2.6*r*math.cos(a), 15.5+1.7*r*math.sin(a); (grass(x, y, u_(.4, .7), u_(.2, .32)) if f_(near_, x, y) > .5 else None)
KEEPERS.append("strange_grass"); O("strange_grass").box((0, 0, 0), (2.0, 1.4, .3), "c_green").put(at(60.6, 13.6, gz(60.6, 13.6)-.34))
# ---------- C: the cotton tree ----------
TX, TY = 66.0, 9.0; TZ = gz(TX, TY)-.15; o = O("gao_trunk")
def tr(u, v): a = u*2*pi; z = 13.5*v**1.25; r = (.92*(1-.52*v)+.95*math.exp(-z/.75)*max(0, math.cos(a*2.5+.6))**2+.03*math.sin(a*7+z)); return TX+r*math.cos(a)+.35*v*v, TY+r*math.sin(a), TZ-.1+z
o.sheet(tr, 30, 26, "gao_bark"); o.put(); solid("gao", None, (TX, TY, TZ+1.5), (1.75, 1.75, 3.4)); solid("gao_root", None, (TX, TY, TZ+.35), (2.5, 1.9, .7))
o = O("gao_thorns"); [o.lathe([(.035, 0), (0, .07)], "gao_bark", 4, caps=False) for _ in ()]; lv = O("gao_leaves")
for k in range(24):
    a = k*2.4; h = 7.5+k*.72; L = max(1.6, 8.6-.26*k)*u_(.8, 1.1); b = O(nm("gao_branch")); st_ = Vector((TX+.35*min(1, h/13.5), TY, TZ+h)); en = st_+Vector((math.cos(a)*L, math.sin(a)*L, u_(.8, 2.2))); md = st_.lerp(en, .5)+Vector((0, 0, .5)); b.tube([tuple(st_), tuple(md), tuple(en)], max(.05, .24-.008*k), "gao_bark", 6); b.put()
    for q in range(11): c = st_.lerp(en, u_(.42, 1.08))+Vector((u_(-1, 1), u_(-1, 1), u_(-.6, 1.0))); w = u_(.8, 1.45); M = Matrix.Translation(c) @ rot(u_(-60, 60), u_(-40, 40), u_(0, 360)); lv.face([M @ Vector(p) for p in ((-w, -w, 0), (w, -w, 0), (w, w, 0), (-w, w, 0))], "leaves", (0, 0, 1, 1))
O("gao_top").tube([(TX+.35, TY, TZ+13.2), (TX+.6, TY+.3, TZ+19), (TX+.3, TY, TZ+25)], .30, "gao_bark", 7).put(); lv.put(shade=False)
def face_n(z, y=0): return TY+.92*(1-.52*(z/13.5)**.8)                                   # the north side of the trunk, where he passes
O("gao_nail").tube([(0, 0, 0), (0, .09, .015)], .008, "rust", 5).lathe([(.02, 0), (.02, .008)], "rust", 7, (0, .09, .01)).put(at(TX+.12, face_n(1.6)-.03, TZ+1.72)); o = k_("nghenh"); o.sheet(lambda u, v: ((u-.5)*.24, .012*math.sin(v*6)+.02*v, -.40*v), 5, 7, "p_nghenh", (1, 1, 0, 0)); o.put(at(TX+.12, face_n(1.6)+.05, TZ+1.75), shade=False)
[O(nm("nail_hole")).lathe([(.016, 0), (.012, .004)], "soot", 6).put(at(TX+x, face_n(z)+.004, TZ+z, rx=-90)) for x, z in ((-.12, 1.66), (-.02, 1.83), (.27, 1.52), (.30, 1.90), (-.22, 1.42))]
o = O("lime_pots")
for x, y, z, s in ((-1.05, 1.0, .85, 1), (-1.25, .72, .62, .9), (-.85, 1.12, .55, .8)): o.lathe([(.05*s, 0), (.10*s, .06*s), (.10*s, .12*s), (.05*s, .18*s), (.065*s, .21*s)], "c_cream" if s != .9 else "clay", 9, (TX+x, TY+y, TZ+z)); o.tube([(TX+x, TY+y, TZ+z+.2*s), (TX+x*.92, TY+y*.92, TZ+1.35)], .006, "straw", 3)
o.put(); o = O("stone_seat"); o.box((0, 0, 0), (1.0, .42, .38), "concrete", top=.94); o.put(at(68.6, 10.3, gz(68.6, 10.3)-.04, rz=60)); solid("stone_seat", None, (68.6, 10.3, gz(68.6, 10.3)+.15), (.75, .95, .38)); o = O("plank_bench"); o.box((0, 0, .36), (1.4, .24, .05), "wood"); [o.box((s*.5, 0, 0), (.08, .2, .36), "wood_dark") for s in (-1, 1)]; o.put(at(63.4, 11.9, gz(63.4, 11.9), rz=-28)); solid("plank_bench", None, (63.4, 11.9, gz(63.4, 11.9)+.2), (1.2, .7, .4))
o = O("tree_offerings"); o.lathe([(.035, 0), (.04, .02), (.035, .16), (.014, .21), (.014, .26)], "glass", 8); [o.tube([(0, 0, .2), (math.cos(k)*.08, math.sin(k)*.08, .42)], .004, "straw", 3) for k in range(5)]; o.lathe([(.06, 0), (.07, .07), (.06, .07), (.05, .05)], "clay", 9, (.22, .02, 0)); o.put(at(TX+.75, TY+1.35, gz(TX+.75, TY+1.35)))
[T3("pod").tube([(-.06, 0, .01), (0, 0, .03), (.06, 0, .01)], .016, "bark", 5).put(at(TX+u_(-4, 4), TY+u_(1.4, 5), gz(TX, TY+3)+.02, rz=u_(0, 180))) for _ in range(14)]
for _ in range(120): x, y = TX+u_(-7, 7), TY+u_(-4, 7.5); (grass(x, y, u_(.14, .36), u_(.12, .24)) if f_(near_, x, y) > 1.2 and math.hypot(x-TX, y-TY) > 2 else None)
# ---------- hedge ----------
for y in np.arange(-46, 62, 1.25):
    for q in (0, 1):
        x = 37.2-q*2.2+u_(-.7, .7); yy = y+u_(-.6, .6)+q
        if f_(dB, x, yy) > 1.75 and f_(dS, x, yy) > 2.2: dua(x, yy, u_(2.4, 3.6), 15 if abs(yy) > 14 else 22)
[dua(x, y, u_(2.0, 3.0)) for x, y in ((40.5, 29.6), (43.2, 30.6), (46.2, 29.4), (47.4, 26.3), (39.6, 26.2), (47.8, 21.6), (33.6, 1.8), (34.6, -4.0), (31.6, 2.4), (31.4, -3.4))]
for s in np.arange(150, WB.len-8, .7):
    for e in (-1, 1): x, y = on_bank(s, e*u_(1.1, 2.3))[:2]; (grass(x, y, u_(.16, .42), u_(.14, .28)) if abs(x) > 5.6 and f_(dD, x, y) > 1.5 and math.hypot(x-TX, y-TY) > 2.2 else None)
for s in np.arange(.5, WS.len-2, .5):
    for e in (-1, 1): x, y = WS.point(s); x += e*u_(.6, 1.3); grass(x, y, u_(.25, .6), u_(.16, .3))
# ---------- the shrine that was knocked down ----------
SX, SY = 43.0, 26.4; SZ = gz(SX, SY); o = k_("shrine_base"); o.box((0, 0, -.1), (1.9, 1.4, .34), "rock"); o.box((0, .1, .24), (1.45, 1.0, .20), "concrete"); [o.box((-.45+.30*k, -.05, .43), (.16, .07, .012), "soot") for k in range(4)]; o.put(at(SX, SY, SZ)); solid("shrine", None, (SX, SY, SZ+.15), (1.9, 1.4, .5))
for k in range(46): a = u_(0, 6.28); r = u_(.5, 2.2); T3("brick").box((0, 0, 0), (.21, .10, .06), "laterite" if k % 4 else "wall_lime", top=u_(.8, 1)).put(at(SX+r*math.cos(a)*1.1, SY+.4+r*math.sin(a)*.7, max(SZ+(.44 if abs(r*math.cos(a)) < .6 and abs(r*math.sin(a)*.7+.4) < .5 else 0), gz(SX+r*math.cos(a)*1.1, SY+.4+r*math.sin(a)*.7))-.01, rx=u_(-25, 25), ry=u_(-25, 25), rz=u_(0, 180)))
o = O("shrine_wall"); [o.box((-.72+.21*k, .55, .44), (.20, .11, u_(.10, .46) if k in (0, 1, 6) else .08), "laterite") for k in range(7)]; o.put(at(SX, SY, SZ)); [T3("tile_bit").box((0, 0, 0), (.16, .12, .02), "roof_tile").put(at(SX+u_(-1.8, 1.8), SY+u_(-1.2, 1.4), gz(SX, SY-1.2)+.02, rx=u_(-20, 20), rz=u_(0, 180))) for _ in range(12)]
k_("burnt_name").box((0, 0, 0), (.44, .11, .04), "soot").box((-.12, -.057, .012), (.14, .004, .018), "c_yellow").box((-.02, -.057, .005), (.02, .004, .032), "c_yellow").put(at(SX+.55, SY-.42, SZ+.45, rz=24)); k_("saucer").lathe([(.03, 0), (.07, .018), (.075, .022), (.03, .008)], "c_white", 12).put(at(SX-.5, SY-.40, SZ+.445)); O("hammer_handle").tube([(0, 0, 0), (.62, .05, .02)], .02, "wood_pale", 6).put(at(SX-1.5, SY-.75, gz(SX-1.5, SY-.75)+.03, rz=-20))
b = k_("b_tuc"); b.box((0, 0, 1.02), (.62, .025, .50), "wood", {"front": ("b_tuc", (0, 0, 1, 1))}); b.box((0, .03, 0), (.06, .05, 1.3), "wood_dark"); b.put(at(SX+1.75, SY-1.1, gz(SX+1.75, SY-1.1)-.05, ry=5, rz=38)); O("scorch").lathe([(.5, 0), (.42, .006)], "coal", 12).put(at(SX-1.35, SY+.1, gz(SX-1.35, SY+.1)+.02))
# ---------- D: bridge ----------
zone("bridge"); o = O("bridge"); [o.box((-3.07+3.07*k, -.36+.37*q, -.26), (3.03, .355, .26), "concrete" if (k+q) % 2 else "rock") for k in range(3) for q in (-1, 0, 1, 2, 3) if q < 3]; [o.box((-3.07+3.07*k, s*.86, -.02), (2.98, .17, .20), "rock") for k in range(3) for s in (-1, 1)]
[o.box((x, 0, -3.4), (.55, 2.1, 3.14), "rock", top=.86) for x in (-1.54, 1.54)]; [o.box((s*4.95, 0, -3.2), (.9, 3.4, 3.14), "rock") for s in (-1, 1)]; o.put(); solid("bridge", None, (0, 0, -.15), (10.6, 2.0, .3)); [solid("kerb", None, (0, s*.92, .4), (9.4, .2, 1.4)) for s in (-1, 1)]
b = k_("bridge_beast"); b.box((0, 0, 0), (.42, .26, .20), "rock"); b.lathe([(.12, 0), (.15, .10), (.12, .26), (.05, .33)], "rock", 8, (-.05, 0, .2)); b.lathe([(.05, 0), (.09, .06), (.08, .15), (0, .2)], "rock", 7, (.12, 0, .36)); b.put(at(5.0, 1.22, -.02, rz=10)); [T3("fern").face([(0, 0, 0), (.32, -.08, .15), (.5, 0, -.05), (.3, .08, .15)], "dua", (0, 0, 1, 1)).put(at(x, s*1.05, -.25, rz=s*90+u_(-40, 40)), shade=False) for x in np.arange(-4.6, 4.8, .55) for s in (-1, 1)]
WX, WY = 7.6, -3.6; O("wash_slab").box((0, 0, 0), (1.3, .8, .16), "rock").put(at(WX, WY, gz(WX, WY)+.02, rz=14)); o = k_("left_shirt"); o.sheet(lambda u, v: ((u-.5)*.55, .5*v, .05+.03*math.sin(u*9)*math.sin(v*7)), 7, 6, "shirt_blue"); o.put(at(WX-.1, WY-.2, gz(WX, WY)+.16, rz=20)); O("soap_dish").box((0, 0, 0), (.13, .09, .02), "c_pink").box((0, 0, .02), (.07, .045, .025), "c_yellow").put(at(WX+.5, WY+.2, gz(WX, WY)+.18)); O("bamboo_pole").tube([(9.2, -3.6, gz(9.2, -3.6)), (9.6, -2.2, gz(9.6, -2.2)+1.7)], .03, "wattle", 6).put()
[stone(u_(-3, 3), u_(-14, 14), u_(.15, .5)) for _ in range(26)]
# ---------- the village gate ----------
zone("gate"); GX_ = -22.0; gz0 = gz(GX_, 0); o = O("gate_pillars")
for s in (-1, 1): o.box((GX_, s*1.62, gz0-.2), (.62, .62, 3.35), "wall_lime"); o.box((GX_, s*1.62, gz0+3.1), (.80, .80, .14), "concrete"); o.lathe([(.22, 0), (.10, .22), (.14, .34), (0, .52)], "concrete", 8, (GX_, s*1.62, gz0+3.24)); o.box((GX_, s*1.62, gz0-.1), (.74, .74, .5), "laterite"); solid("pillar", None, (GX_, s*1.62, gz0+1.5), (.66, .66, 3.4))
o.put(); b = k_("gate_beam"); b.box((GX_, 0, gz0+2.62), (.34, 2.66, .50), "concrete", {"right": ("b_gate", (0, 0, 1, 1))}); b.put(); b = k_("b_vanhoa"); b.box((0, 0, 0), (.58, .03, .30), "wood", {"front": ("b_vanhoa", (0, 0, 1, 1))}); b.put(at(GX_+.34, 1.62, gz0+1.55, rz=90))
o = O("gate_things"); o.lathe([(.05, 0), (.07, .05), (.19, .30)], "tin", 10, (0, 0, 0)); o.put(at(GX_+.2, -1.62, gz0+3.55, rx=0, ry=80)); O("gate_hook").tube([(GX_+.33, -1.45, gz0+2.2), (GX_+.42, -1.45, gz0+2.18), (GX_+.42, -1.45, gz0+2.08)], .010, "rust", 4).put(); [O(nm("paper_scrap")).face([(0, 0, 0), (0, .10, .01), (0, .08, -.12), (0, .01, -.07)], "hy_red", (.4, .4, .5, .5)).put(at(GX_+.32, s*1.62+a, gz0+1.95-b*.4), shade=False) for s in (-1, 1) for a, b in ((-.16, 0), (.06, 1.3))]; O("gate_bar").box((0, 0, 0), (3.0, .12, .10), "wood_dark").put(at(GX_-1.0, 1.35, gz0+.06, rz=8))
O("lamp_bracket").tube([(GX_+.32, -1.75, gz0+2.75), (GX_+.62, -1.75, gz0+2.85), (GX_+.66, -1.75, gz0+2.70)], .014, "rust", 5).put()
def ywall(p, q, mat, h):
    a, b = np.array(p), np.array(q); L = np.hypot(*(b-a)); n = max(1, round(L/.8)); o = T3("lane_wall"); nn = np.array((-(b-a)[1], (b-a)[0]))/L*.15; k = SIZE.get(mat, .5)
    for i in range(n):
        c, d = a+(b-a)*i/n, a+(b-a)*(i+1)/n; z0, z1 = gz(*c)-.1, gz(*d)-.1; h0, h1 = h+.07*math.sin(i*1.7), h+.07*math.sin((i+1)*1.7)
        for s in (-1, 1): o.face([(*(c+nn*s), z0), (*(d+nn*s), z1), (*(d+nn*s), z1+h1), (*(c+nn*s), z0+h0)], mat, [(L*i/n/k, 0), (L*(i+1)/n/k, 0), (L*(i+1)/n/k, h1/k), (L*i/n/k, h0/k)])
        o.face([(*(c+nn*1.4), z0+h0), (*(d+nn*1.4), z1+h1), (*(d-nn*1.4), z1+h1), (*(c-nn*1.4), z0+h0)], "roof_tile")
    o.put()
for s in (-1, 1): ywall((GX_-.3, s*1.95), (-52, s*2.1), "laterite" if s < 0 else "village_wall", 1.75); ywall((GX_, s*1.95), (GX_+.6, s*9), "laterite", 1.5)
for x, y, w, rz_ in ((-29, 7.5, 5.6, 12), (-31, -7.5, 5.2, 190), (-40, 8.5, 6.0, -8), (-42, -8.6, 5.4, 176), (-52, 9.0, 5.4, 4), (-55, -9.0, 6, 184), (-34, 17, 6, 20), (-36, -18, 6, 160), (-62, 3, 6.5, 90)): house(x, y, w, 3.8, 2.3, "village_wall", rz_, "roof_tile", z0=gz(x, y)-.2)
[bamboo(x, y, n, 7, 12) for x, y, n in ((-23, 5.2, 12), (-22.5, -5.6, 12), (-24, 9, 11), (-24, -10, 11), (-21, 13.5, 11), (-21, -15, 11), (-18, 19, 10), (-18, -21, 10), (-24, 26, 10), (-24, -28, 10), (-10, 6.5, 9), (-9.5, -7, 9), (-14, 9, 9), (-15, -9.5, 9), (12, 6.8, 9), (13, -7.6, 9), (21, 8.4, 9), (22, -8, 9), (-30, 36, 10), (-30, -38, 10), (-38, 27, 10), (-40, -28, 10))]
[tree(x, y, gz(x, y), h, 1.3, n=16) for x, y, h in ((-37, 13, 7), (-47, -14, 8), (-28, -14, 6.5), (24, 13, 5.5), (-46, 15, 7))]
# the strip between bridge and hedge: stacks of straw, bananas, a bed of greens, so it is not one bare lawn
def banana(x, y, h=1.7, n=7):
    z0 = gz(x, y)
    o = T3("banana"); o.tube([(x, y, z0-.1), (x+.03, y, z0+h*.6), (x, y+.02, z0+h)], .10, "c_green", 6)
    for k in range(n):
        a = k*2.4+u_(-.2, .2); L = u_(1.3, 1.9); w = .24; c, s = math.cos(a), math.sin(a); up = u_(.5, .95)
        o.sheet(lambda u, v: (x+c*L*v*.75-s*(u-.5)*2*w, y+s*L*v*.75+c*(u-.5)*2*w, z0+h-.05+up*math.sin(v*2.3)*.9-.55*v*v-.10*abs(u-.5)), 2, 6, "banana", (0, 0, 1, 1))
for x, y, k in ((-13.5, 6.0, 1.0), (-16, -6.6, .85), (-12.5, 14, 1.1), (-14, -16, 1.0), (11, 13, .9)):
    st = O("straw_stack"); st.lathe([(1.0*k, 0), (1.12*k, .5*k), (1.05*k, 1.2*k), (.75*k, 1.9*k), (.3*k, 2.5*k), (.05, 2.8*k)], "straw", 11, caps=False); st.tube([(0, 0, 2.6*k), (.03, 0, 3.2*k)], .035, "wood", 5); st.put(at(x, y, gz(x, y)-.05))
[banana(x, y, h) for x, y, h in ((-9.5, 5.4, 1.6), (-10.4, 6.6, 2.0), (-8.6, -5.6, 1.7), (-18.5, 5.4, 1.9), (-19, -5.8, 1.7), (9.5, 6.4, 1.5), (-10.0, -12, 2.1), (-17, 11, 2.0))]
for r in range(4):
    for q in range(9): x, y = -7.6-q*.7, (3.4+r*.55)*(1 if r % 2 else -1); T3("cabbage").lathe([(.02, 0), (.16, .06), (.19, .13), (.10, .12)], "c_green", 7, caps=False).put(at(x+u_(-.08, .08), y+u_(-.08, .08), gz(x, y)-.02, rz=u_(0, 90)))
for s in np.arange(WB.len-34, WB.len-3, .42):
    for e in (-1, 1): x, y = on_bank(s, e*u_(1.25, 1.75))[:2]; (grass(x, y, u_(.14, .34), u_(.12, .22)) if abs(x) > 5.5 else None)
json.dump({"ways": {"a": A, "b": B, "s": S}, "crows": [[x, y, round(gz(x, y) if i == 1 else float(base(x, y)), 2)] for i, (x, y) in enumerate(CROWS)], "rice": rice, "marks": {"tree": [TX, TY, TZ], "gate": gz0, "shrine": [SX, SY, SZ]}, "heights": {"a": [round(float(v), 2) for v in WA.z[::4]], "b": [round(float(v), 2) for v in WB.z[::4]], "s": [round(float(v), 2) for v in WS.z[::4]]}}, open(f"{ROOT}/godot/data/field.json", "w"), separators=(",", ":"))
print("Error-free rice", len(rice)); finish("field", keep=KEEPERS)
