"""The way in: landslide, slope, rice field, ditch, cotton tree, broken shrine, stone bridge, village gate.   blender -b -P art/field.py
x = east, y = north, z = up (Godot z = -y); origin = middle of the stone bridge, deck at z 0. The land itself comes from art/field_heights.npz (python art/field_heights.py).
godot/data/field.json gets the ways he may walk (with their half width) and every ear of rice."""
import sys, os, json; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import numpy as np
import kit; from kit import *; reset()
from parts import *
from viet import *; import viet
kit.SIZE.update({"cloth_dieu": .7, "ngoi": 1.7, "gao_bark": 2.4, "red_mud": 2.6, "turf": 3.0, "rock": 3.0, "wattle": .5, "dua": .4, "earth_floor": 2.2, "stream": 2.0, "rice_top": 3.2, "clay": .9, "bark": .8})
KEEPERS = []; G = random.Random(8); u_ = G.uniform
def k_(n): KEEPERS.append(n); return O(n)
def T3(b): return O(nm(b))
def mottle(x, y): return .5+.26*math.sin(x*.11+2.1*math.sin(y*.063+1))+.24*math.sin(y*.15+1.7*math.sin(x*.081+2))
# The rice land was shared out by the head in 1993: small plots, each with its own low green wall, none ripe on the same day; a few are cut already.
CX = np.cumsum(np.concatenate([[78.0], np.random.default_rng(5).uniform(13, 23, 17)])); PG = np.random.default_rng(12); RL = PG.uniform(13, 21, 20); PT = PG.random((20, 2, 16)); PV = PG.random((20, 2, 16)); PT[:, :, 0] = np.where(PT[:, :, 0] < .12, .5, PT[:, :, 0])
for c_, s_, v_ in ((4, 1, .05), (5, 0, .5), (4, 0, .4), (5, 1, .45), (3, 1, .75), (3, 0, .35), (2, 0, .8), (2, 1, .4), (1, 0, .3), (1, 1, .82), (0, 0, .6), (0, 1, .5), (6, 0, .8), (6, 1, .35)): PT[c_, s_, 0] = v_
def cell(x, y):                                          # column, side of the bank, row, metres to the nearest wall of the plot
    x = np.asarray(x, float); y = np.asarray(y, float); xw = x+1.3*np.sin(y*.05); yr = y-56+1.2*np.sin(x*.07)*np.clip((np.abs(y-56)-5)/8, 0, 1); c = np.clip(np.searchsorted(CX, xw)-1, 0, 17); q = np.abs(yr)/RL[c]; r = np.clip(np.floor(q), 0, 15).astype(int); s = (yr > 0).astype(int)
    return c, s, r, np.minimum(np.minimum(np.abs(xw-CX[c]), np.abs(xw-CX[np.clip(c+1, 0, 17)])), np.minimum(np.where(r > 0, (q-r)*RL[c], 99), (r+1-q)*RL[c]))
def crop(x, y): c, s, r, _ = cell(x, y); return np.where(PT[c, s, r] < .12, 0, np.where(PT[c, s, r] < .70, 1, 2))      # 0 cut, 1 ripe, 2 still green
bund = lambda x, y: cell(x, y)[3]
def t_land(x, y, z):
    k = mottle(x, y); f = .5+.5*math.sin(x*1.7+math.sin(y*2.3)*2)*math.sin(y*1.3+.7); d = .70+.30*k*(.6+.4*f); far = min(1, max(0, (abs(y-10)-170)/160)); w = min(1, max(0, (float(grid(H["out"].astype(float), x, y, ST*4))-2)/14)) if far > 0 or x > 372 else 0; w *= .55 if float(grid(H["lime"].astype(float), x, y, ST*4)) < .5 else .12; d *= 1-w
    if 77.5 < x < 366 and abs(y-20) < 176 and w == 0: return t_rice(x, y, z) if crop(x, y) > 0 else (d, d, d*.95)
    return d*(.88-.10*far), d*(.97-.02*far), d*(.90-.08*k)
def t_rice(x, y, z):
    c, s, r, _ = cell(x, y); a = float(PV[c, s, r]); k = .84+.16*mottle(x*2.3, y*2.1); return (k*(.92+.08*a), k*(.84+.10*a), k*(.60+.12*a)) if crop(x, y) < 2 else (k*(.62+.14*a), k*(.86+.06*a), k*(.50+.10*a))
def t_rock(x, y, z): k = .72+.28*mottle(x*1.4, y*1.4+z); return k, k, k*.97
kit.TONE.update({"rice_": t_rice, "land": t_land, "ground": t_land, "road": lambda x, y, z: (lambda k: (k, k*.98, k*.94))(.80+.20*mottle(x*2, y*2)), "bank_way": lambda x, y, z: (lambda k: (k, k, k*.95))(.78+.22*mottle(x*3, y*3)), "tyre": lambda x, y, z: (lambda k: (k, k*.97, k*.93))(.95+.75*mottle(x*3, y*3)), "hedge": t_land, "lane_wall": lambda x, y, z: (lambda k: (k*.86, k*.90, k*.86))(.55+.45*mottle(x*7, y*9+z*5)), "farmhouse": lambda x, y, z: (lambda k: (k, k, k*.97))(.72+.28*mottle(x*5, y*5+z*6)), "dua": lambda x, y, z: (.80, .66, .62), "banana": lambda x, y, z: (.80, .56, .85), "taro": lambda x, y, z: (.72, .70, .6), "cabbage": lambda x, y, z: (.72, .72, .62), "bridge": lambda x, y, z: (lambda k: (k, k*.99, k*.94))(.62+.38*mottle(x*9, y*13+z*7))})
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
    ter = smooth(366, 374, x)*(1-smooth(110, 150, np.abs(y+15)))*smooth(5.5, 10, dist(A, x, y)[0])*(grid(H["out"].astype(float), x, y, ST*4) < 200); h_ = 1.7; q_ = z/h_; fr = q_-np.floor(q_); z = z*(1-ter)+(np.floor(q_)+smooth(.66, 1.0, fr))*h_*ter
    q, _ = dist(DITCH, x, y); dp = np.hypot((x+14.5)/1.15, y-9.6); z = np.where(dp < 6.2, np.minimum(z, -1.75+1.55*np.clip((dp-3.9)/2.1, 0, 1)**1.5), z); near = np.abs(y-28) < 60; z = np.where(near & (q < 1.7), np.minimum(z, -2.62+np.clip((q-.65)/1.05, 0, 1)**1.3*1.02), z)
    return z
gz = lambda x, y: float(ground(np.array([x]), np.array([y]))[0])
# ---------- land ----------
def land(name, x0, x1, y0, y1, st, keep, mat, sink=None, shade=False, uvk=None, zone_="land"):
    zone(zone_); xs = np.arange(x0, x1+st*.5, st); ys = np.arange(y0, y1+st*.5, st); X, Y = np.meshgrid(xs, ys); Z = ground(X, Y); Z = Z if sink is None else Z + sink(X, Y); cx, cy = X[:-1, :-1]+st/2, Y[:-1, :-1]+st/2; K = keep(cx, cy); M = mat(cx, cy, (Z[:-1, :-1]+Z[1:, 1:])/2, np.maximum(np.abs(Z[1:, 1:]-Z[:-1, :-1]), np.abs(Z[1:, :-1]-Z[:-1, 1:]))/st); o = O(name)
    for j_, i in zip(*np.nonzero(K)):
        P = [(X[a, b], Y[a, b], Z[a, b]) for a, b in ((j_, i), (j_, i+1), (j_+1, i+1), (j_+1, i))]; m = M[j_, i]; k = uvk or SIZE.get(m, 3); o.face(P, m, [(p[0]/k, p[1]/k) for p in P])
        for e, (dj, di) in enumerate(((-1, 0), (0, 1), (1, 0), (0, -1))):      # an open edge hangs down like a cloth, or the sky shows under it
            if 0 <= j_+dj < K.shape[0] and 0 <= i+di < K.shape[1] and K[j_+dj, i+di]: continue
            u, w = P[e], P[(e+1) % 4]; h = min(6, 1.4+st*.5); o.face([u, (u[0], u[1], u[2]-h), (w[0], w[1], w[2]-h), w], "earth_floor" if m == "rice_top" else m, [(u[0]/k, u[1]/k), (u[0]/k, (u[1]-h)/k), (w[0]/k, (w[1]-h)/k), (w[0]/k, w[1]/k)])
    return o.put(shade=shade)
def floor_solid(o):
    me = o.data.copy(); me.materials.clear(); q = bpy.data.objects.new(o.name+"_walk-colonly", me); q.matrix_world = o.matrix_world; bpy.context.scene.collection.objects.link(q)
dA = lambda x, y: dist(A, x, y)[0]; dB = lambda x, y: dist(B, x, y)[0]; dS = lambda x, y: dist(S, x, y)[0]; dD = lambda x, y: dist(DITCH, x, y)[0]
near_ = lambda x, y: np.minimum(np.minimum(dA(x, y), dB(x, y)), dS(x, y))
def m_near(x, y, z, sl):
    m = np.full(x.shape, "turf", dtype=object); m[(x > 77) & (dB(x, y) > 1.1) & (x < 330)] = "paddy_mud"; m[dD(x, y) < 1.0] = "paddy_mud"; m[(np.abs(x-1) < 7) & (np.abs(y) < 34) & (z < -2.2)] = "paddy_mud"; m[(np.hypot(x-436, y+38) < 16) & (sl > .75)] = "red_mud"; m[(np.hypot(x-430, y+41) < 11)] = "red_mud"; m[(x > 40) & (x < 47.5) & (np.hypot(x-43, y-26.5) < 3.0)] = "earth_floor"; m[(np.hypot(x-66, y-10) < 4.6)] = "yard_earth"; m[np.hypot((x+14.5)/1.15, y-9.6) < 4.9] = "paddy_mud"; return m
hole = lambda x, y: ~((np.abs(x) < 5) & (np.abs(y) < 3) & False)
o1 = land("ground_slope", 346, 458, -54, 8, .75, lambda x, y: dA(x, y) < 7.5, m_near, zone_="slope", shade=True); floor_solid(o1)
o2 = land("ground_bank", 77, 208, 47, 65, .6, lambda x, y: dB(x, y) < 7.2, m_near, zone_="bank", shade=True); floor_solid(o2)
o3 = land("ground_edge", -42, 82, -34, 56.6, .6, lambda x, y: (dB(x, y) < 7.2) | (dS(x, y) < 6.4) & (x < 77.2) | (dB(x, y) < 9) & (x >= 77) & (y < 47.2) | (np.abs(x-1) < 11) & (np.abs(y) < 34) | (dD(x, y) < 4) & (y > -30) | (np.hypot((x+14.5)/1.15, y-9.6) < 7.4), m_near, zone_="edge", shade=True); floor_solid(o3)
def ribbon(name, W, half, tex, s0=0, s1=None, zone_="land", skip=None):      # the trodden way, a hand above the ground
    zone(zone_); o = O(name); s1 = s1 or W.len; n = int((s1-s0)/.8); L = [-1, -.6, 0, .6, 1]; P = []
    for i in range(n+1):
        v = s0+(s1-s0)*i/n; a = np.array(W.point(max(0, v-.6))); b = np.array(W.point(min(W.len, v+.6))); t = (b-a)/max(1e-6, np.hypot(*(b-a))); c = (a+b)/2; hw = half(v) if callable(half) else half; row = []
        for q in L: x, y = c[0]-t[1]*q*hw, c[1]+t[0]*q*hw; row.append((x, y, gz(x, y)+(.045 if abs(q) < .9 else .030)))
        P.append(row)
    for i in range(n):
        if skip and skip(*P[i][2][:2]): continue
        for q in range(4): o.face([P[i][q], P[i+1][q], P[i+1][q+1], P[i][q+1]], tex, [((L[q]+1)/2, i*.8/3.2), ((L[q]+1)/2, (i+1)*.8/3.2), ((L[q+1]+1)/2, (i+1)*.8/3.2), ((L[q+1]+1)/2, i*.8/3.2)])
    o.put()
ribbon("road", WA, 2.35, "road_dirt", zone_="slope"); ribbon("bank_way", WB, lambda s: float(np.interp(s, [0, 125, 160, 185, 200, 245], [1.02, 1.02, 1.1, 1.25, 1.6, 1.8])), "bank", zone_="edge", skip=lambda x, y: abs(x) < 5.4 or 69.3 < x < 72.7 and y < 14.6); ribbon("shrine_way", WS, .72, "bank", zone_="edge")
far_near = lambda x, y: near_(x, y)
def m_mid(x, y, z, sl):
    m = np.full(x.shape, "turf", dtype=object); li = grid(H["lime"].astype(float), x, y, ST*4); out = grid(H["out"].astype(float), x, y, ST*4); m[(out > 2.5) & (li > .5)] = "rock"; pd = (x > 77) & (x < 366) & (out < 1) & (np.hypot(x-262, y+176) > 30); m[((li > .3) & (sl > .5) & (out > 0)) | ((x < -70) & (sl > .38))] = "rock"; m[pd] = "rice_top"; m[pd & (crop(x, y) == 0)] = "stubble"; m[(x > 372) & (sl < .30) & (out < 200) & (np.abs(y+15) < 125) & (dA(x, y) > 11)] = "rice_top"; m[(x < -14) & (y > 110) & (out < 1)] = "rice_top"; m[np.hypot(x+152, y-272) < 84] = "rock"; return m
LOW = lambda x, y: np.where(crop(x, y) == 0, 0.0, 1.0)
def raise_(x, y): return np.where((x > 78) & (x < 366), .62, 0)*(near_(x, y) > 4) - .10
land("land_mid_a", 309, 471, -96, 60, 1.5, lambda x, y: (dA(x, y) > 4.2) & (dA(x, y) < 46), m_mid, lambda x, y: -.10 - .5*(dA(x, y) < 6.5), zone_="mid", uvk=9)
# the green roof of the rice from four metres on: he sees over it, never under it
paddy = lambda x, y: (x > 78.5) & (x < 366) & (np.abs(y-20) < 175) & (grid(H["out"].astype(float), x, y, ST*4) < 1) & (np.hypot(x-262, y+176) > 30)
lies = lambda x, y: np.sin(x*.21+1.3)*np.sin(y*.33+x*.05) > .80
land("rice_roof_near", 79, 214, 34, 78, .7, lambda x, y: paddy(x, y) & (dB(x, y) > 3.2) & (dB(x, y) < 20), lambda x, y, z, s: np.where(bund(x, y) < .62, "turf", np.where(crop(x, y) == 0, "stubble", "rice_top")).astype(object), lambda x, y: np.where(bund(x, y) < .75, .62, .05+LOW(x, y)*(.55+.07*np.sin(x*1.9+np.sin(y*1.1)*2)*np.sin(y*2.3)-.30*lies(x, y))), zone_="bank", uvk=4.0)
land("land_mid_b", 40, 256, -44, 156, 4, lambda x, y: (near_(x, y) > 3.0) & (near_(x, y) < 100), m_mid, lambda x, y: np.where(paddy(x, y), .02+.53*LOW(x, y), -.12)-.9*(near_(x, y) < 6.5)-.7*(paddy(x, y) & (dB(x, y) < 20) & (y > 34) & (y < 78))-1.6*(dD(x, y) < 5), zone_="mid", uvk=13)
land("land_mid_c", -60, 80, -70, 90, 4, lambda x, y: (near_(x, y) > 3.0) & (x < 40), m_mid, lambda x, y: -.12-.6*(near_(x, y) < 6.8)-2.5*((np.abs(x-1) < 9) & (np.abs(y) < 32))-2.6*(np.hypot((x+14.5)/1.15, y-9.6) < 9), zone_="mid", uvk=14)
land("land_far", -700, 980, -620, 740, 20, lambda x, y: (near_(x, y) > 34), m_mid, lambda x, y: np.where(paddy(x, y), .05+.4*LOW(x, y), -.2)-3.0*(near_(x, y) < 62), zone_="far", uvk=42)
# ---------- everything that grows on cards: planted by the game (field.gd), so it can sway and be left out far away ----------
FL = {k: [] for k in ("rice", "rice_g", "tuft", "low", "fern", "bush", "reed", "tree", "bamboo", "corn", "cassava", "greens", "palm", "areca")}; N_ = np.random.default_rng(11); f_ = lambda fn, x, y: float(fn(np.array([x]), np.array([y]))[0])
def sow(kind, x, y, z, size, lean=None):
    for a, b, c, k in zip(np.atleast_1d(x), np.atleast_1d(y), np.atleast_1d(z), np.broadcast_to(size, np.shape(np.atleast_1d(x)))): FL[kind].append([round(float(a), 2), round(-float(b), 2), round(float(c), 2), round(u_(0, 3.14), 2), round(u_(-.10, .14) if lean is None else lean, 2), round(float(k)*u_(.84, 1.16), 2)])
def field_(kind, x0, x1, y0, y1, st, ok, size, dz=-.02, lean=None, jit=.42):
    X, Y = np.meshgrid(np.arange(x0, x1, st), np.arange(y0, y1, st)); X = X.ravel()+N_.uniform(-jit, jit, X.size)*st; Y = Y.ravel()+N_.uniform(-jit, jit, Y.size)*st; m = ok(X, Y); X, Y = X[m], Y[m]; sow(kind, X, Y, ground(X, Y)+dz, size, lean)
wave = lambda x, y, a=.09, b=.11: np.sin(x*a+1.7*np.sin(y*b))*np.sin(y*b*1.3+1.1*np.sin(x*a*.7))
inr = lambda x, y: (x > 79.3) & (dD(x, y) > 2.4)
# --- 1. rice: nothing else grows in it; short grass on the walls between the plots, because people walk there and cut it for the buffalo
for kind, t in (("rice", 1), ("rice_g", 2)):
    own = lambda x, y: inr(x, y) & (crop(x, y) == t)
    field_(kind, 79.5, 208, 45, 67, .40, lambda x, y: own(x, y) & (dB(x, y) > 1.42) & (dB(x, y) < 5.5) & ~lies(x, y) & (bund(x, y) > .45), 1.0); field_(kind, 79.5, 208, 45, 67, .50, lambda x, y: own(x, y) & (dB(x, y) > 1.6) & (dB(x, y) < 5.5) & lies(x, y) & (bund(x, y) > .45), .95, .02, .95 if t == 1 else None)
    field_(kind, 79.5, 226, 32, 82, .80, lambda x, y: own(x, y) & (dB(x, y) >= 5.5) & (dB(x, y) < 18) & ~lies(x, y) & (bund(x, y) > .7), 1.0); field_(kind, 78.5, 81.5, -10, 112, .48, lambda x, y: (dD(x, y) > 2.4) & (dB(x, y) >= 5.5) & (crop(x, y) == t), 1.05)
    field_(kind, 79.5, 250, 10, 110, 1.9, lambda x, y: own(x, y) & (dB(x, y) >= 18) & (dB(x, y) < 46) & (bund(x, y) > 1.0), 1.1); field_(kind, 212, 364, -12, 62, .52, lambda x, y: (dA(x, y) > 2.3) & (dA(x, y) < 6.0) & (crop(x, y) == t) & (bund(x, y) > .45), 1.0); field_(kind, 212, 364, -30, 80, 1.3, lambda x, y: (dA(x, y) >= 6.0) & (dA(x, y) < 22) & (crop(x, y) == t) & (bund(x, y) > .8), 1.08)
field_("low", 79, 230, 36, 76, .42, lambda x, y: paddy(x, y) & (bund(x, y) < .55) & (dB(x, y) > 1.5) & (dB(x, y) < 20), 1.35, .56)
def wall_strip(name, P):                                 # farther off the walls are only a green line
    o = O(name)
    for a, b in zip(P, P[1:]):
        if not all(paddy(np.array([q[0]]), np.array([q[1]]))[0] for q in (a, b)) or min(f_(dB, *q) for q in (a, b)) < 20 or min(f_(dA, *q) for q in (a, b)) < 3: continue
        d = Vector((b[0]-a[0], b[1]-a[1], 0)).normalized(); n = (-d.y*.55, d.x*.55); o.face([(a[0]-n[0], a[1]-n[1], gz(*a)+.70), (b[0]-n[0], b[1]-n[1], gz(*b)+.70), (b[0]+n[0], b[1]+n[1], gz(*b)+.70), (a[0]+n[0], a[1]+n[1], gz(*a)+.70)][::1 if True else -1], "turf", (0, 0, 1.6, .5))
    if o.f: o.put(shade=False)
zone("mid")
for c_ in range(18): wall_strip(f"bund_x{c_}", [(CX[c_]-1.3*math.sin(y*.05), y) for y in np.arange(-150, 190, 5.0)])
for c_ in range(17):
    for s_ in (-1, 1):
        for r_ in range(1, 9): wall_strip(f"bund_y{c_}_{s_}_{r_}", [(x, 56+s_*RL[c_]*r_-1.2*math.sin(x*.07)) for x in np.linspace(CX[c_]-1, CX[c_+1]+1, 5)])
out_ = lambda x, y: grid(H["out"].astype(float), x, y, ST*4); lime_ = lambda x, y: grid(H["lime"].astype(float), x, y, ST*4)
TX0, TY0 = 66.0, 9.0; PX, PY = -14.5, 9.6                 # the cotton tree; the pond beside the village gate
pond = lambda x, y: np.hypot((np.asarray(x)-PX)/1.15, np.asarray(y)-PY)
# --- 2. gardens: x0, x1, y0, y1, what. Dry ground near the houses and the ditch, each with its own crop and a fence against hens
BEDS = [(41, 57, -21, -5.5, "corn"), (52.5, 60, -4.2, 2.2, "greens"), (12, 27, 4.0, 15, "cassava"), (11.5, 27, -13, -4.2, "greens"), (12, 27, -26, -14.5, "corn"), (-19.5, -9.5, -9.5, -3.2, "greens"), (-20, -9, -24, -11, "corn"), (378, 392, 4.5, 17, "cassava"), (398, 414, -16, -6, "cassava"), (436, 450, -28, -17, "cassava")]
inbed = lambda x, y, e=.4: np.any([(x > a-e) & (x < b+e) & (y > c-e) & (y < d+e) for a, b, c, d, _ in BEDS], 0)
way_ok = lambda x, y, e=0: (dA(x, y) > 2.35+e) & (dB(x, y) > 1.25+e) & (dS(x, y) > .95+e)
zone("edge")
for i_, (a, b, c, d, what) in enumerate(BEDS):
    o = O(f"garden_{i_}"); nx_, ny_ = int((b-a)/.8), int((d-c)/.4); X, Y = np.meshgrid(np.linspace(a, b, nx_+1), np.linspace(c, d, ny_+1)); Z = ground(X, Y)+.07+(.10 if what == "greens" else .05)*np.sin(Y*2*pi/1.2); K = way_ok(X, Y, .2)
    for j_ in range(ny_):
        for i in range(nx_):
            if K[j_:j_+2, i:i+2].all(): P = [(X[q], Y[q], Z[q]) for q in ((j_, i), (j_, i+1), (j_+1, i+1), (j_+1, i))]; o.face(P, "soil_rows", [(p[0]/2.4, p[1]/2.4) for p in P])
    o.put(shade=False); step = {"corn": .60, "cassava": 1.0, "greens": .55}[what]; rows = np.arange(c+.3, d-.2, 1.2 if what != "greens" else .6)
    for y in rows: x = np.arange(a+.4, b-.2, step); x = x+N_.uniform(-.12, .12, x.size); yy = np.full(x.size, y)+N_.uniform(-.06, .06, x.size); m = way_ok(x, yy, .5) & (N_.random(x.size) > .08); sow(what, x[m], yy[m], ground(x[m], yy[m])+.04, {"corn": 1.0, "cassava": 1.0, "greens": 1.0}[what])
    fe = O(f"garden_fence_{i_}")                          # split bamboo, knee high to a hen, waist high to a man
    for p, q in (((a, c), (b, c)), ((b, c), (b, d)), ((b, d), (a, d)), ((a, d), (a, c))):
        L = math.hypot(q[0]-p[0], q[1]-p[1]); n = int(L/.42); W_ = [(p[0]+(q[0]-p[0])*t/n, p[1]+(q[1]-p[1])*t/n) for t in range(n+1)]; W_ = [(x, y, gz(x, y)) if f_(lambda x, y: way_ok(x, y, .1), x, y) else None for x, y in W_]
        if min(f_(near_, *w[:2]) if w else 99 for w in W_) > 16: continue
        for k, w in enumerate(W_):
            if w is None: continue
            if k % 7: fe.box((w[0], w[1], w[2]-.05), (.035, .035, .72+.09*((k*5) % 4)), "bamboo_stem")
            else: fe.tube([(w[0], w[1], w[2]-.1), (w[0]+.02, w[1], w[2]+1.05)], .032, "bamboo_stem", 5)
            if k and W_[k-1]: [fe.face([(W_[k-1][0], W_[k-1][1], W_[k-1][2]+h), (w[0], w[1], w[2]+h), (w[0], w[1], w[2]+h+.05), (W_[k-1][0], W_[k-1][1], W_[k-1][2]+h+.05)], "bamboo_stem") for h in (.25, .60)]; [fe.face([(w[0], w[1], w[2]+h), (W_[k-1][0], W_[k-1][1], W_[k-1][2]+h), (W_[k-1][0], W_[k-1][1], W_[k-1][2]+h+.05), (w[0], w[1], w[2]+h+.05)], "bamboo_stem") for h in (.25, .60)]
    if fe.f: fe.put(shade=False)
WSX = lambda y: np.interp(y, [-160, -55, 0, 60, 110], [14, 5, 0, -4, 6]); free = lambda x, y: (dA(x, y) > 2.6) & (dB(x, y) > 1.5) & (dS(x, y) > 1.2) & (dD(x, y) > 1.5) & (np.hypot(x-430, y+41) > 7) & ~((np.abs(x-WSX(y)) < 3.7) & (np.abs(y) < 60)) & ~((np.abs(x) < 6) & (np.abs(y) < 1.4)) & ~inbed(x, y) & (pond(x, y) > 6.2)
verge = lambda x, y: (dA(x, y) > 1.75) & (dB(x, y) > .86) & (dS(x, y) > .66) & (dD(x, y) > 1.15) & (np.hypot(x-430, y+41) > 6) & ~((np.abs(x) < 5.4) & (np.abs(y) < 60)) & (np.hypot(x-TX0, y-TY0) > 1.9) & (np.hypot(x-43, y-26.4) > 1.9) & ~inbed(x, y, 0) & (pond(x, y) > 6.0)
shr = lambda x, y: np.hypot(x-43, y-26.4)                # round the broken shrine nobody has cut anything since July: only there the grass is high
# --- 3. grazed ground: the buffalo keep it short; a sheet of low grass, thin where feet go
field_("low", 78, 210, 48, 64, .30, lambda x, y: (x > 77.5) & (dB(x, y) > .84) & (dB(x, y) < 1.42) & (N_.random(x.size) < .85), .85); field_("low", -24, 78, -12, 62, .42, lambda x, y: (x < 77.6) & verge(x, y) & (near_(x, y) < 2.6) & (N_.random(x.size) < .8), .85)
field_("low", -24, 78, -34, 66, .85, lambda x, y: (x < 77) & free(x, y) & (near_(x, y) >= 1.6) & (near_(x, y) < 20) & (np.hypot(x-TX0, y-TY0) > 4.5), 1.05); field_("tuft", 37, 50, 19, 34, .55, lambda x, y: free(x, y) & (shr(x, y) > 2.2) & (shr(x, y) < 7.5), 1.05); field_("fern", 37, 50, 19, 34, 1.4, lambda x, y: free(x, y) & (shr(x, y) > 2.6) & (shr(x, y) < 8), .8)
# --- 4. the ditch and the stream: reeds and tall grass only with their feet in the water
field_("reed", 66, 76, -40, 90, 1.0, lambda x, y: (dD(x, y) > 1.45) & (dD(x, y) < 2.3) & (dB(x, y) > 2.4) & (N_.random(x.size) < .42) & (wave(x, y, .3, .21) > -.1) & ~((x > 71) & (np.abs(y-29) < 3.5)), .8); field_("reed", -9, 11, -70, 80, 1.2, lambda x, y: (np.abs(np.abs(x-1)-4.6) < 1.2) & (np.abs(y) > 5) & (N_.random(x.size) < .35), .95); field_("tuft", -9, 11, -40, 40, .7, lambda x, y: (np.abs(np.abs(x-1)-4.4) < 1.6) & (np.abs(y) > 2.6) & (N_.random(x.size) < .7) & (np.hypot(x-7.6, y+3.6) > 2.0), .8)
# --- 5. the shale slope: poor red soil. Grass at the road, fern and sim bushes on the uncut banks, planted acacia and old fan palms above
field_("low", 366, 458, -56, 10, .46, lambda x, y: verge(x, y) & (dA(x, y) < 3.8) & (N_.random(x.size) < .8), .95); field_("low", 366, 458, -56, 10, 1.0, lambda x, y: verge(x, y) & (dA(x, y) >= 3.8) & (dA(x, y) < 18), 1.15)
field_("fern", 372, 462, -62, 20, 1.5, lambda x, y: free(x, y) & (dA(x, y) > 3.2) & (dA(x, y) < 24) & (wave(x, y, .3, .34) > .38), 1.0); field_("bush", 372, 470, -90, 60, 3.4, lambda x, y: free(x, y) & (dA(x, y) > 5) & (dA(x, y) < 48) & (wave(x, y, .16, .2) > .34), .85)
field_("palm", 372, 480, -90, 70, 9.0, lambda x, y: free(x, y) & (dA(x, y) > 7) & (wave(x, y, .07, .09) > -.35), 1.0, 0)
wood_ = lambda x, y: (out_(x, y) > 5) & (lime_(x, y) < .5) & (near_(x, y) > 14)
field_("tree", 330, 760, -330, 320, 6.0, lambda x, y: wood_(x, y) & (x > 372) & (near_(x, y) < 190) & (wave(x, y, .045, .05) > -.10) & ~((np.abs(y+15) < 125) & (dA(x, y) < 40)), .9, -.4); field_("palm", 330, 700, -300, 300, 17.0, lambda x, y: wood_(x, y) & (x > 372) & (near_(x, y) < 160) & ~((np.abs(y+15) < 125) & (dA(x, y) < 34)), 1.05, -.2)
field_("tree", -420, 900, -560, 640, 10.5, lambda x, y: wood_(x, y) & ((near_(x, y) >= 190) | (x <= 372)) & (wave(x, y, .021, .023) > -.6), 1.1, -.6); field_("bush", -620, 940, -600, 700, 13.0, lambda x, y: (out_(x, y) > 8) & (lime_(x, y) >= .5) & (wave(x, y, .05, .06) > -.1), 4.6, -.8)      # limestone: only shrubs, in the cracks
# --- 6. the village seen from outside: bamboo at its back and along the stream, fruit trees between the roofs, areca above them
field_("tree", -140, -30, -120, 130, 9.0, lambda x, y: (np.abs(y) > 34) & (wave(x, y, .1, .12) > -.3), .8, -.3); field_("bamboo", -120, -26, -110, 116, 6.5, lambda x, y: (np.abs(y) > 38) & (np.abs(y) < 60), .95, -.2); field_("bamboo", -9, 13, -110, 116, 4.2, lambda x, y: (np.abs(np.abs(x-1)-8.5) < 2.2) & (np.abs(y) > 26), .9, -.2)
field_("areca", -110, -25, -40, 44, 7.5, lambda x, y: (np.abs(y) > 15) & (wave(x, y, .3, .24) > -.1), 1.0, 0); field_("bamboo", 20, 74, -110, 130, 9.0, lambda x, y: ((y < -34) | (y > 76)) & (wave(x, y, .06, .07) > -.1), .95, -.2)
# ---------- small tools ----------
def grass(x, y, h=.26, w=.18, z=None): sow("low", x, y, (gz(x, y) if z is None else z)-.02, max(.45, h*2.3))
def stone(x, y, r, mat="rock"): T3("stone").lathe([(r, 0), (r*.95, r*.35), (r*.5, r*u_(.5, .8)), (0, r*.8)], mat, 6).put(at(x, y, gz(x, y)-r*.12, rx=u_(-10, 10), rz=u_(0, 90)))
def dua(x, y, h=2.6, n=17):                             # thorny screw pine: a stem on stilts, long bent leaves
    z = gz(x, y); o = T3("dua"); o.tube([(0, 0, -.2), (.05, .03, h*.55)], .07, "bark", 6); [o.tube([(.42*math.cos(a), .42*math.sin(a), -.2), (.03, 0, h*.28)], .022, "bark", 4) for a in (0.4, 2.3, 4.4)]
    for k in range(n):
        a = k*2.4+u_(-.2, .2); L = u_(1.0, 1.7); z1 = h*u_(.05, .62); up = u_(.45, 1.1); c, s = math.cos(a), math.sin(a); w = u_(.10, .16); q = lambda t: (c*L*t*(1-.15*t), s*L*t*(1-.15*t), z1+L*up*t-1.5*up*L*t**2.6)
        for t0, t1 in ((0, .4), (.4, .75), (.75, 1)):
            p0, p1 = q(t0), q(t1); w0, w1 = w*(1-t0**2.2), w*(1-t1**2.2)+.004; o.face([(p0[0]-s*w0, p0[1]+c*w0, p0[2]), (p0[0]+s*w0, p0[1]-c*w0, p0[2]), (p1[0]+s*w1, p1[1]-c*w1, p1[2]), (p1[0]-s*w1, p1[1]+c*w1, p1[2])], "dua", (0, t0*2, 1, t1*2))
    o.put(at(x, y, z, rz=u_(0, 360)), shade=False)
def bamboo(x, y, n=9, h0=6, h1=10, spread=.9): clump(x, y, gz(x, y), n+3, h0, h1, spread, 5)
def nail_box(name, c, d, mat, M=None, tex=None): return O(name).box(c, d, mat, {"front": (tex, (0, 0, 1, 1))} if tex else None).put(M)
# ---------- B1: the landslide ----------
zone("slope"); mx, my = 430.0, -41.0; tx, ty = np.array([-12.0, -6.0])/math.hypot(12, 6)            # the road runs along (tx, ty) here
def mud_(u, v):                                          # u across the road (-1 uphill .. 1 down), v along it
    a, b = (u-.42)*22, (v-.5)*8.4; edge = max(0, 1-((v-.5)*2+.22*math.sin(u*9))**2)**.7; h = (2.5-1.5*u+.25*math.sin(u*17+v*5)+.22*math.sin(v*13+u*8)+.13*math.sin(u*41+v*23)+.10*math.sin(v*37-u*29))*edge; x, y = mx+tx*b+ty*a, my+ty*b-tx*a; return x, y, gz(x, y)+h-.12
O("landslide").sheet(mud_, 44, 22, "red_mud").put(); solid("slide", None, (mx+.4, my-.6, gz(mx, my)+.6), (3.0, 8, 2.4))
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
# the ruts are in the texture of the road; they stop at the mud
for k in range(130):                                      # clods and split shale all over it and at its foot
    u, v = u_(-.45, 1.25), u_(.02, .98); x, y, z = mud_(u, v); r = u_(.05, .16) if k % 6 else u_(.2, .42); T3("clod").lathe([(r*.8, 0), (r, r*.4), (r*.6, r*u_(.7, 1.0)), (0, r*1.05)], "rock" if k % 5 == 0 else "red_mud", 6).put(at(x, y, z-r*.25, rx=u_(-25, 25), ry=u_(-25, 25), rz=u_(0, 90)))
o = k_("tyre_end"); o.box((0, 0, 0), (.7, .3, .01), "mud"); o.put(at(435.4, -38.3, gz(435.4, -38.3)+.05, rz=rz))
o = k_("km_stone"); o.box((0, 0, 0), (.34, .18, .55), "wall_lime"); o.lathe([(.17, 0), (.15, .10), (0, .16)], "c_red", 10, (0, 0, .55)); o.put(at(442.4, -32.6, gz(442.4, -32.6)-.05, ry=6, rz=30))
[stone(mx+u_(-9, 9), my+u_(-9, 9), u_(.10, .34), "red_mud" if k % 2 else "rock") for k in range(26)]
for s in np.arange(2, WA.len, 1.15):                     # verge: grass, wild taro, stones
    x, y = WA.point(s)
    for e in (-1, 1):
        a, b = x+e*u_(1.9, 3.6)*.8, y+e*u_(1.6, 3.4)*.7
        if f_(dA, a, b) > 1.75: grass(a, b, u_(.22, .5), u_(.18, .34))
[bamboo(x, y, 8, 5, 8) for x, y in ((441, -44), (452, -38), (433, -52), (445, -25))]; [old_tree(x, y, gz(x, y), h, r, sp, 7) for x, y, h, r, sp in ((456, -24, 7, .20, 3), (449, -46, 9, .26, 3.6), (412, -47, 8, .24, 3.4), (422, -25, 6.5, .2, 3), (380, 9, 7.5, .26, 3.8), (398, -26, 7, .22, 3.2), (371, -9, 6, .2, 3))]
[solid("verge_tree", None, (x, y, gz(x, y)+1), (.5, .5, 2)) for x, y in ()]
o = O("cement_bags"); [o.box((u_(-.04, .04)+.55*(k % 2), .1*(k//2 % 2), .15*(k//2)), (.52, .36, .15), "concrete", top=.9) for k in range(6)]; o.put(at(411.5, -34.6, gz(411.5, -34.6), rz=48)); o = O("grave_a")
for x, y in ((386, -14), (372, 6), (356, 7), (58, 16), (55, 20.5), (53, 14.5)): T3("land_grave").lathe([(1.15, -.1), (1.0, .26), (.70, .50), (.35, .62), (0, .66)], "turf", 14).box((0, -1.05, -.05), (.36, .10, .45), "concrete").put(at(x, y, gz(x, y), rz=u_(-20, 20)))
def pole(x, y, wires=False):
    n = {152: "pole_b0", 108: "pole_b1", 84: "pole_b2"}.get(x); z = gz(x, y); o = k_(n) if n else T3("power_pole"); o.box((0, 0, -.3), (.24, .24, 7.6), "concrete", top=.62); [o.box((0, 0, h), (1.3, .08, .08), "rust") for h in (6.7, 6.1)]; [o.lathe([(.03, 0), (.045, .05), (.03, .10)], "c_white", 6, (a, 0, h+.08)) for h in (6.7, 6.1) for a in (-.55, .55)]; o.tube([(.55, 0, 6.85), (.75, .2, 6.1), (.7, .1, 5.4)], .008, "c_black", 4); o.put(at(x, y, z, rx=u_(-2, 2), ry=u_(-3, 3), rz=80))
[pole(x, y) for x, y in ((420, -29), (383, 2.6), (346, 6), (306, 28), (268, 44), (228, 62), (196, 60.6), (152, 60.8), (108, 60.6), (84, 60), (28, 4.6))]; [solid("pole", None, (x, y, gz(x, y)+1), (.3, .3, 2.4)) for x, y in ((420, -29), (383, 2.6), (28, 4.6))]
# ---------- scarecrows: six, all alike ----------
zone("bank"); CROWS = [(92, -132), (130, 52.2), (212, -165), (214, 168), (345, -96), (348, 112)]
def crow(i, x, y):
    z = gz(x, y) if i == 1 else float(base(x, y)); torn = i == 1; o = O(f"crow_{i}"); o.tube([(0, 0, -.2), (.01, 0, 2.55)], .055, "wood_dark", 7); o.tube([(-.72, 0, 1.72), (.72, 0, 1.76)], .028, "wattle", 6)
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
for k in range(70): a, r = u_(0, 6.28), u_(0, 1)**.5; x, y = 60+2.6*r*math.cos(a), 15.5+1.7*r*math.sin(a); (sow("tuft", x, y, gz(x, y)-.02, u_(.8, 1.2)) if f_(near_, x, y) > .5 else None)
KEEPERS.append("strange_grass"); O("strange_grass").box((0, 0, 0), (2.0, 1.4, .3), "c_green").put(at(60.6, 13.6, gz(60.6, 13.6)-.34))
# ---------- C: the cotton tree ----------
TX, TY = 66.0, 9.0; TZ = gz(TX, TY)-.15; o = O("gao_trunk")
def tr(u, v): a = u*2*pi; z = 13.5*v**1.25; r = (.92*(1-.52*v)+.95*math.exp(-z/.75)*max(0, math.cos(a*2.5+.6))**2+.03*math.sin(a*7+z)); return TX+r*math.cos(a)+.35*v*v, TY+r*math.sin(a), TZ-.1+z
o.sheet(tr, 30, 26, "gao_bark"); o.put(); solid("gao", None, (TX, TY, TZ+1.5), (1.75, 1.75, 3.4)); solid("gao_root", None, (TX, TY, TZ+.35), (2.5, 1.9, .7))
o = O("gao_limbs"); lv = O("gao_leaves")
def limb_(p, d, L, w, dep):                              # kapok limbs go out level, then turn up at the tip
    m = p+d*L*.5+Vector((0, 0, -.02*L)); e = m+(d+Vector((u_(-.3, .3), u_(-.3, .3), u_(.35, .75)))).normalized()*L*.55; o.tube([p, p.lerp(m, .5)+Vector((0, 0, .06*L)), m, e], w, "gao_bark", 7 if w > .12 else 5)
    if dep: [limb_(m.lerp(e, q), (d+Vector((u_(-.95, .95), u_(-.95, .95), u_(.0, .7)))).normalized(), L*u_(.48, .66), w*.55, dep-1) for q in (.15, .6, 1.0)]
    else:
        for q in range(5): c = e+Vector((u_(-1.2, 1.2), u_(-1.2, 1.2), u_(-.7, .8))); w_ = u_(1.0, 1.6); M = Matrix.Translation(c) @ rot(u_(-60, 60), u_(-40, 40), u_(0, 360)); lv.face([M @ Vector(p_) for p_ in ((-w_, -w_, 0), (w_, -w_, 0), (w_, w_, 0), (-w_, w_, 0))], "canopy", (0, 0, 1, 1))
for k in range(12): a = k*2.4; h = 6.6+k*.62; st_ = Vector((TX+.35*(h/13.5)**1.6, TY, TZ+h)); limb_(st_, Vector((math.cos(a), math.sin(a), u_(.12, .40))).normalized(), (7.4-.22*k)*u_(.85, 1.1), .30-.012*k, 2)
o.tube([(TX+.35, TY, TZ+13.2), (TX+.6, TY+.3, TZ+17), (TX+.3, TY, TZ+20)], .36, "gao_bark", 8); [limb_(Vector((TX+.4, TY+.1, TZ+15+k)), Vector((math.cos(k*2.1), math.sin(k*2.1), .8)).normalized(), 4.2, .16, 2) for k in range(5)]; o.put(); lv.put(shade=False)
kit.TONE["gao_leaves"] = lambda x, y, z: (lambda k: (k, k, k*.92))(max(.42, min(1, .45+(z-TZ-8)/18+.18*math.sin(x*1.9+y*1.3))))
def face_n(z, y=0): return TY+.92*(1-.52*(z/13.5)**.8)                                   # the north side of the trunk, where he passes
O("gao_nail").tube([(0, 0, 0), (0, .09, .015)], .008, "rust", 5).lathe([(.02, 0), (.02, .008)], "rust", 7, (0, .09, .01)).put(at(TX+.12, face_n(1.6)-.03, TZ+1.72)); o = k_("nghenh"); o.sheet(lambda u, v: ((u-.5)*.24, .012*math.sin(v*6)+.02*v, -.40*v), 5, 7, "p_nghenh", (1, 1, 0, 0)); o.put(at(TX+.12, face_n(1.6)+.05, TZ+1.75), shade=False)
[O(nm("nail_hole")).lathe([(.016, 0), (.012, .004)], "soot", 6).put(at(TX+x, face_n(z)+.004, TZ+z, rx=-90)) for x, z in ((-.12, 1.66), (-.02, 1.83), (.27, 1.52), (.30, 1.90), (-.22, 1.42))]
o = O("lime_pots")
for x, y, z, s in ((-1.05, 1.0, .85, 1), (-1.25, .72, .62, .9), (-.85, 1.12, .55, .8)): o.lathe([(.05*s, 0), (.10*s, .06*s), (.10*s, .12*s), (.05*s, .18*s), (.065*s, .21*s)], "c_cream" if s != .9 else "clay", 9, (TX+x, TY+y, TZ+z)); o.tube([(TX+x, TY+y, TZ+z+.2*s), (TX+x*.92, TY+y*.92, TZ+1.35)], .006, "straw", 3)
o.put(); o = O("stone_seat"); o.box((0, 0, 0), (1.0, .42, .38), "concrete", top=.94); o.put(at(68.6, 10.3, gz(68.6, 10.3)-.04, rz=60)); solid("stone_seat", None, (68.6, 10.3, gz(68.6, 10.3)+.15), (.75, .95, .38)); o = O("plank_bench"); o.box((0, 0, .36), (1.4, .24, .05), "wood"); [o.box((s*.5, 0, 0), (.08, .2, .36), "wood_dark") for s in (-1, 1)]; o.put(at(63.4, 11.9, gz(63.4, 11.9), rz=-28)); solid("plank_bench", None, (63.4, 11.9, gz(63.4, 11.9)+.2), (1.2, .7, .4))
o = O("tree_offerings"); o.lathe([(.035, 0), (.04, .02), (.035, .16), (.014, .21), (.014, .26)], "glass", 8); [o.tube([(0, 0, .2), (math.cos(k)*.08, math.sin(k)*.08, .42)], .004, "straw", 3) for k in range(5)]; o.lathe([(.06, 0), (.07, .07), (.06, .07), (.05, .05)], "clay", 9, (.22, .02, 0)); o.put(at(TX+.75, TY+1.35, gz(TX+.75, TY+1.35)))
[T3("pod").tube([(-.06, 0, .01), (0, 0, .03), (.06, 0, .01)], .016, "bark", 5).put(at(TX+u_(-4, 4), TY+u_(1.4, 5), gz(TX, TY+3)+.02, rz=u_(0, 180))) for _ in range(14)]
for _ in range(120): x, y = TX+u_(-7, 7), TY+u_(-4, 7.5); (grass(x, y, u_(.14, .36), u_(.12, .24)) if f_(near_, x, y) > 1.2 and math.hypot(x-TX, y-TY) > 2 else None)
# ---------- Chapter 2 only: the banyan that was not there in the afternoon (shown by Field.banyan) ----------
DX, DY = 141.0, 61.0; DZ = gz(DX, DY)-.25; R_ = np.random.default_rng(77); r_ = lambda a, b: float(R_.uniform(a, b)); o = k_("da_tree"); lv = k_("da_leaves")
def da(u, v):                                            # many stems grown into one: deep folds that open into roots at the foot
    a = u*2*pi; z = 5.4*v; f = abs(math.sin(a*3.5+.35*math.sin(z*1.3)+.4)); flare = math.exp(-z/.62)
    r = 1.12*(1-.30*v)+.26*f*(1-.4*v)+flare*(.25+1.15*f**3)+.25*max(0, v-.8)*5*f
    k = max(0, math.cos(a+math.radians(68)))**6*(1 if .9 < z < 2.5 else .25); r = r*(1-k)+1.16*k      # smooth where somebody has cut into it
    return DX+r*math.cos(a), DY+r*math.sin(a), DZ+z
o.sheet(da, 56, 20, "gao_bark")
def da_limb(p, d, L, w, dep):
    m = p+d*L*.55+Vector((0, 0, .10*L)); e = m+(d+Vector((r_(-.35, .35), r_(-.35, .35), r_(-.12, .35)))).normalized()*L*.5; o.tube([p, p.lerp(m, .5)+Vector((0, 0, .07*L)), m, e], w, "gao_bark", 7 if w > .13 else 5)
    if w > .10:
        for q in (.35, .8):                             # roots that hang down from it; some have reached the ground
            h = m.lerp(e, q); low = gz(h.x, h.y)-.1 if r_(0, 1) < .5 else h.z-r_(1.2, 2.6)
            if math.hypot(h.x-DX, h.y-DY) > 1.5 and h.y-56.0 > 2.3 or low > DZ+2.9: o.tube([h, h+Vector((r_(-.1, .1), r_(-.1, .1), (low-h.z)*.5)), Vector((h.x+r_(-.2, .2), h.y+r_(-.2, .2), low))], .022+.05*r_(0, 1)**2, "gao_bark", 4)
    if dep: [da_limb(m.lerp(e, q), (d+Vector((r_(-.9, .9), r_(-.9, .9), r_(-.1, .5)))).normalized(), L*r_(.5, .7), w*.58, dep-1) for q in (.25, .7, 1.0)]
    else:
        for q in range(4): c = e+Vector((r_(-1.1, 1.1), r_(-1.1, 1.1), r_(-.5, .7))); w_ = r_(1.0, 1.7); M = Matrix.Translation(c) @ rot(r_(-60, 60), r_(-40, 40), r_(0, 360)); lv.face([M @ Vector(p_) for p_ in ((-w_, -w_, 0), (w_, -w_, 0), (w_, w_, 0), (-w_, w_, 0))], "canopy", (0, 0, 1, 1))
for k in range(9): a = k*2.4+.5; da_limb(Vector((DX+.5*math.cos(a), DY+.5*math.sin(a), DZ+4.3+k*.22)), Vector((math.cos(a), math.sin(a), r_(.15, .5))).normalized(), r_(4.2, 5.6), .30-.014*k, 2)
for k in range(11):                                      # old hanging roots grown thick round the foot, away from the road
    a = math.radians(-20+k*22); q = r_(1.7, 2.5); x, y = DX+q*math.cos(a), DY+q*math.sin(a); o.tube([(DX+q*.5*math.cos(a), DY+q*.5*math.sin(a), DZ+4.8), (x, y, DZ+3.0), (x+r_(-.1, .1), y+r_(-.1, .1), gz(x, y)-.1)], r_(.05, .13), "gao_bark", 5)
o.put(); lv.put(shade=False); kit.TONE["da_leaves"] = lambda x, y, z: (lambda k: (k, k, k*.92))(max(.36, min(.9, .40+(z-DZ-5)/12)))
o = k_("da_cut"); CA = math.radians(-68)                  # bark peeled off, the pale wood bare: here it is written
def peel(u, v): a = CA+(u-.5)*1.30*(1-.12*math.cos(v*9)); z = .98+1.34*v+.05*math.sin(u*11)*(1 if v in (0, 1) else 0); q = 1.185+.012*math.sin(v*14+u*5); return DX+q*math.cos(a), DY+q*math.sin(a), DZ+z
o.sheet(peel, 10, 8, "wood_pale"); o.put()
o = k_("da_things")
for k in range(5):                                       # what people leave under an old tree: lime pots, a bowl with incense, a strip of red cloth
    a = math.radians(-168+k*11); x, y, z = DX+1.62*math.cos(a), DY+1.62*math.sin(a), DZ+1.5+.28*(k % 3); s = .8+.1*(k % 3); o.lathe([(.05*s, 0), (.10*s, .06*s), (.10*s, .12*s), (.05*s, .18*s), (.065*s, .21*s)], "c_cream" if k % 2 else "clay", 9, (x, y, z)); o.tube([(x, y, z+.2*s), (x+.1, y+.1, z+1.0), (DX+.9*math.cos(a), DY+.9*math.sin(a), DZ+3.4)], .007, "straw", 3)
bx, by = DX+2.15*math.cos(CA), DY+2.15*math.sin(CA); bz = gz(bx, by)+.02; o.lathe([(.06, 0), (.10, .05), (.11, .10), (.09, .10), (.08, .06)], "clay", 10, (bx, by, bz)); [o.tube([(bx+.03*math.cos(k*2.1), by+.03*math.sin(k*2.1), bz+.06), (bx+.06*math.cos(k*2.1), by+.06*math.sin(k*2.1), bz+.34)], .004, "c_red", 3) for k in range(3)]
o.sheet(lambda u, v: (DX+(1.36+.05*math.sin(u*40))*math.cos(CA-1.5+u*3.0), DY+(1.36+.05*math.sin(u*40))*math.sin(CA-1.5+u*3.0), DZ+2.62+.12*v+.05*math.sin(u*9)), 30, 1, "c_red", thick=True); o.put()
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
zone("bridge"); o = O("bridge"); [o.box((-3.07+3.07*k, -.36+.37*q, -.26), (3.03, .355, .26), "concrete") for k in range(3) for q in (-1, 0, 1, 2, 3) if q < 3]; [o.box((-3.07+3.07*k, s*.86, -.02), (2.98, .17, .20), "concrete") for k in range(3) for s in (-1, 1)]
[o.box((x, 0, -3.4), (.55, 2.1, 3.14), "rock", top=.86) for x in (-1.54, 1.54)]; [o.box((s*4.95, 0, -3.2), (.9, 3.4, 3.14), "rock") for s in (-1, 1)]; o.put(); solid("bridge", None, (0, 0, -.15), (10.6, 2.0, .3)); [solid("kerb", None, (0, s*.92, .4), (9.4, .2, 1.4)) for s in (-1, 1)]
b = k_("bridge_beast"); b.box((0, 0, 0), (.42, .26, .20), "rock"); b.lathe([(.12, 0), (.15, .10), (.12, .26), (.05, .33)], "rock", 8, (-.05, 0, .2)); b.lathe([(.05, 0), (.09, .06), (.08, .15), (0, .2)], "rock", 7, (.12, 0, .36)); b.put(at(5.0, 1.22, -.02, rz=10)); [T3("fern").face([(0, 0, 0), (.32, -.08, .15), (.5, 0, -.05), (.3, .08, .15)], "dua", (0, 0, 1, 1)).put(at(x, s*1.05, -.25, rz=s*90+u_(-40, 40)), shade=False) for x in np.arange(-4.6, 4.8, .55) for s in (-1, 1)]
WX, WY = 7.6, -3.6; O("wash_slab").box((0, 0, 0), (1.3, .8, .16), "rock").put(at(WX, WY, gz(WX, WY)+.02, rz=14)); o = k_("left_shirt"); o.sheet(lambda u, v: ((u-.5)*.55, .5*v, .05+.03*math.sin(u*9)*math.sin(v*7)), 7, 6, "shirt_blue"); o.put(at(WX-.1, WY-.2, gz(WX, WY)+.16, rz=20)); O("soap_dish").box((0, 0, 0), (.13, .09, .02), "c_pink").box((0, 0, .02), (.07, .045, .025), "c_yellow").put(at(WX+.5, WY+.2, gz(WX, WY)+.18)); O("bamboo_pole").tube([(9.2, -3.6, gz(9.2, -3.6)), (9.6, -2.2, gz(9.6, -2.2)+1.7)], .03, "wattle", 6).put()
[stone(u_(-3, 3), u_(-14, 14), u_(.15, .5)) for _ in range(26)]
# ---------- the village gate ----------
zone("gate"); GX_ = -22.0; gz0 = gz(GX_, 0); o = O("gate_pillars")
for s in (-1, 1): o.box((GX_, s*1.62, gz0-.2), (.62, .62, 3.35), "wall_old"); o.box((GX_, s*1.62, gz0+3.1), (.80, .80, .14), "concrete"); o.lathe([(.22, 0), (.10, .22), (.14, .34), (0, .52)], "concrete", 8, (GX_, s*1.62, gz0+3.24)); o.box((GX_, s*1.62, gz0-.1), (.78, .78, .62), "da_ong"); solid("pillar", None, (GX_, s*1.62, gz0+1.5), (.66, .66, 3.4))
o.put(); b = k_("gate_beam"); b.box((GX_, 0, gz0+2.62), (.34, 2.66, .50), "concrete", {"right": ("b_gate", (0, 0, 1, 1))}); b.put(); MG = at(GX_, 0, gz0+3.22, rz=90); [tiled(-2.35, 2.35, e*.78, 0, 0, .62, "ngoi", 10, 3, .05, M=MG) for e in (-1, 1)]; ridge(-2.3, 2.3, 0, .62, MG, .08); O("gate_beam_top").box((GX_, 0, gz0+3.10), (.5, 4.3, .13), "post_wood").put(); [O("gate_rafter").box((GX_, y, gz0+3.16), (1.5, .07, .08), "post_wood").put() for y in np.arange(-2.1, 2.2, .42)]; b = k_("b_vanhoa"); b.box((0, 0, 0), (.58, .03, .30), "wood", {"front": ("b_vanhoa", (0, 0, 1, 1))}); b.put(at(GX_+.34, 1.62, gz0+1.55, rz=90))
o = O("gate_things"); o.lathe([(.05, 0), (.07, .05), (.19, .30)], "tin", 10, (0, 0, 0)); o.put(at(GX_+.2, -1.62, gz0+3.55, rx=0, ry=80)); O("gate_hook").tube([(GX_+.33, -1.45, gz0+2.2), (GX_+.42, -1.45, gz0+2.18), (GX_+.42, -1.45, gz0+2.08)], .010, "rust", 4).put(); [O(nm("paper_scrap")).face([(0, 0, 0), (0, .10, .01), (0, .08, -.12), (0, .01, -.07)], "hy_red", (.4, .4, .5, .5)).put(at(GX_+.32, s*1.62+a, gz0+1.95-b*.4), shade=False) for s in (-1, 1) for a, b in ((-.16, 0), (.06, 1.3))]; O("gate_bar").box((0, 0, 0), (3.0, .12, .10), "wood_dark").put(at(GX_-1.0, 1.35, gz0+.06, rz=8))
O("lamp_bracket").tube([(GX_+.32, -1.75, gz0+2.75), (GX_+.62, -1.75, gz0+2.85), (GX_+.66, -1.75, gz0+2.70)], .014, "rust", 5).put()
def ywall(p, q, mat, h):
    a, b = np.array(p), np.array(q); L = np.hypot(*(b-a)); n = max(1, round(L/.8)); o = T3("lane_wall"); nn = np.array((-(b-a)[1], (b-a)[0]))/L*.15; k = SIZE.get(mat, .5)
    for i in range(n):
        c, d = a+(b-a)*i/n, a+(b-a)*(i+1)/n; z0, z1 = gz(*c)-.1, gz(*d)-.1; h0, h1 = h+.07*math.sin(i*1.7), h+.07*math.sin((i+1)*1.7)
        for s in (-1, 1): o.face([(*(c+nn*s), z0), (*(d+nn*s), z1), (*(d+nn*s), z1+h1), (*(c+nn*s), z0+h0)], mat, [(L*i/n/k, 0), (L*(i+1)/n/k, 0), (L*(i+1)/n/k, h1/k), (L*i/n/k, h0/k)])
        o.face([(*(c+nn*1.4), z0+h0), (*(d+nn*1.4), z1+h1), (*(d-nn*1.4), z1+h1), (*(c-nn*1.4), z0+h0)], "ngoi")
    o.put()
for s in (-1, 1): ywall((GX_-.3, s*1.95), (-52, s*2.1), "da_ong" if s < 0 else "wall_old", 1.75); ywall((GX_, s*1.95), (GX_+.6, s*9), "da_ong", 1.7)
zg = lambda a, b: gz(a, b)
for kind, x, y, rz_, sd in (("gachvo", -31.5, 13.5, 0, 1), ("rom", -34.5, -9.5, 90, -1), ("go", -47, 14, 0, 1), ("cap4", -49, -10.5, 90, 1), ("rom", -61, 13, 0, -1), ("ba", -65, -11, 90, 1), ("rom", -38, 28, 0, 1), ("gachvo", -36, -27, 90, 1), ("ba", -54, 29, 0, -1), ("rom", -53, -27, 90, -1), ("cap4", -72, 27, 0, 1)): home(kind, x, y, rz_, zg, side=sd)
# bamboo: one clump at each end of the gate wall and a row down the stream, where its roots hold the bank
[bamboo(x, y, n, 7, 11) for x, y, n in ((-23.5, 19.5, 12), (-23.5, -14, 12), (-24.5, 27, 11), (-24, -22, 11), (-8.4, 17, 10), (-8.0, 24, 10), (-7.8, -13, 10), (-8.2, -20, 10), (10.6, 19, 10), (10.2, -9, 9), (10.8, -17, 10))]
[old_tree(x, y, gz(x, y), h, .28, 3.6, 8, cs=1.3) for x, y, h in ((-40.5, 6.0, 7), (-42, -16, 8), (-26, 10.5, 7.5), (29.5, 13, 6.5), (-20.6, 17.2, 7))]
# the pond: duckweed, lotus, two steps for washing, taro and bananas where it is always wet
O("pond_water").sheet(lambda u, v: (PX+6.6*1.15*(2*u-1), PY+6.2*(2*v-1), -.88), 4, 4, "stream").put(shade=False)
for k in range(46):
    a, r = u_(0, 6.28), 5.2*u_(0, 1)**.5; x, y = PX+r*1.1*math.cos(a), PY+r*math.sin(a); r_ = u_(.16, .34); T3("lotus").lathe([(r_, .02), (r_*.5, 0), (0, .01)], "c_green", 9, caps=False).put(at(x, y, -.86+(.0 if k % 4 else u_(.15, .4)), rx=u_(-8, 8), ry=u_(-8, 8)), shade=False)
for k in range(3): O(nm("pond_step")).box((PX+.5, PY-5.6+k*.42, -.42-.22*k), (1.5, .44, .16), "da_ong").put()
[taro(PX+6.0*1.15*math.cos(a), PY+5.7*math.sin(a)) for a in (.2, .5, .9, 1.4, 2.0, 2.6, 3.0, 3.5, 5.6, 5.9)]; [banana(x, y, gz(x, y), h) for x, y, h in ((-20.6, 12.6, 2.0), (-20.2, 14.0, 1.6), (-8.0, 6.0, 1.7), (-20.4, -10.6, 1.9), (10.6, 4.6, 1.8))]
gachvo(-20.6, .2, 0, 1.3, zf=gz, dz=.06); gachvo(-18.4, -.3, 0, 1.0, zf=gz, dz=.055); gachvo(-6.6, 0, 0, 1.0, zf=gz, dz=.055); gachvo(-24.2, .1, 0, 1.3, zf=gz, dz=.06)      # broken brick where carts and rain make a hole: before the bridge, under the gate
for s in np.arange(WB.len-34, WB.len-3, .42):
    for e in (-1, 1): x, y = on_bank(s, e*u_(1.25, 1.75))[:2]; (grass(x, y, u_(.14, .34), u_(.12, .22)) if abs(x) > 5.5 else None)
def low_plot(c, s, r=0): x = (CX[c]+CX[c+1])/2; y = 56+(1 if s else -1)*RL[c]*(r+.5); return x, y
G2 = random.Random(3); life = {"egret": [], "wire": [], "crow": [CROWS[1][0]+.42, CROWS[1][1]+.06, round(gz(*CROWS[1])+1.80, 2)]}
x_, y_ = low_plot(4, 1); print("OBJECTS egrets at", round(x_), round(y_), "crop", int(crop(np.array([x_]), np.array([y_]))[0]))
for q in range(6): a, b = x_+G2.uniform(-5, 5), y_+G2.uniform(-4, 4); life["egret"].append([round(a, 2), round(b, 2), round(gz(a, b)+.06, 2)])
for x, y in ((228, 62), (152, 60.8), (108, 60.6)): [life["wire"].append([x+d*math.cos(math.radians(80)), y+d*math.sin(math.radians(80)), round(gz(x, y)+6.79, 2)]) for d in ((-.3, .35) if x != 108 else (.1,))]
json.dump({"ways": {"a": A, "b": B, "s": S}, "crows": [[x, y, round(gz(x, y) if i == 1 else float(base(x, y)), 2)] for i, (x, y) in enumerate(CROWS)], "marks": {"tree": [TX, TY, TZ], "gate": gz0, "shrine": [SX, SY, SZ]}, "life": life, "heights": {"a": [round(float(v), 2) for v in WA.z[::4]], "b": [round(float(v), 2) for v in WB.z[::4]], "s": [round(float(v), 2) for v in WS.z[::4]]}}, open(f"{ROOT}/godot/data/field.json", "w"), separators=(",", ":"))
json.dump({k: [v for r in L for v in r] for k, L in FL.items()}, open(f"{ROOT}/godot/data/flora.json", "w"), separators=(",", ":")); print("OBJECTS flora", {k: len(L) for k, L in FL.items()}); finish("field", keep=KEEPERS)
