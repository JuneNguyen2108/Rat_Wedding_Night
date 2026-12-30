"""The village lane of the nightmare: 40 m that repeat for ever.   blender -b -P art/lane.py
The lane runs along -y (Godot +z is behind him, he walks towards -z). Segment = y 0 .. 40. Doors, lanterns and the marquee stay separate."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
W = 1.75; L = 40.0; KEEPERS = []
# ground: soft ruts, periodic along the lane so the joints never show
kit.ZONE = "lane"
def rut(x, y): return -.045*math.exp(-((abs(x)-.62)/.22)**2) + .03*math.exp(-(x/.35)**2) + .012*math.sin(y*2*pi/5+x*3) + .07*max(0, abs(x)-1.35)
O("ground").sheet(lambda u, v: ((u-.5)*5.2, v*L, rut((u-.5)*5.2, v*L)), 16, 100, "mud", (0, 0, 5.2/3, L/3-1/3)).put(); solid("ground", None, (0, L/2, -.1), (9, L+2, .2))
[solid("side", None, (s*(W+.25), L/2, 1.2), (.3, L+2, 2.4)) for s in (-1, 1)]
def gatehouse(y, s, k):                                                         # tiled gate with two leaves that slam
    x = s*(W+.28); o = O(nm("gate")); [o.box((x, y+t*.78, 0), (.5, .34, 2.45), "village_wall") for t in (-1, 1)]; o.box((x, y, 2.35), (.52, 1.9, .3), "laterite"); o.put()
    r = O(nm("gate_roof")); [r.sheet(lambda u, v, q=q: (x+q*.75*v, y-1.2+2.4*u, 3.05-.42*v+.05*(2*u-1)**4), 6, 2, "roof_tile") for q in (-1, 1)]; r.tube([(x, y-1.25, 3.12), (x, y-.6, 3.06), (x, y+.6, 3.06), (x, y+1.25, 3.12)], .07, "roof_tile", 5); r.box((x, y, 2.62), (.4, 1.9, .42), "village_wall"); r.put()
    for t, tag in ((-1, "a"), (1, "b")):
        n = f"leaf_{k}{tag}"; KEEPERS.append(n); d = O(n); d.box((0, -t*.30, 0), (.05, .60, 2.2), "door_old"); [d.box((-s*.035, -t*.30, z), (.03, .56, .09), "door_old") for z in (.25, 1.1, 1.95)]; d.box((-s*.05, -t*.52, 1.15), (.03, .05, .12), "rust"); d.put(at(x-s*.12, y+t*.61, .06))
    c = O(nm("couplet")); [c.box((x-s*.256, y+t*.78, 1.0), (.008, .22, 1.1), "couplet", {("left" if s > 0 else "right"): ("couplet", (0, 0, 1, 1))}) for t in (-1, 1)]; c.put()
def run(y0, y1, s, mat, h=1.7, broken=0):
    n = max(1, round((y1-y0)/.5)); o = O(nm("wall")); x = s*(W+.12)
    H = [h + .04*math.sin(i*1.7+y0) - (broken*max(0, 1-abs(i/n-.5)*3) if broken else 0) for i in range(n+1)]
    for i in range(n):
        a, b = y0+(y1-y0)*i/n, y0+(y1-y0)*(i+1)/n; F_ = lambda xx: [(xx, a, 0), (xx, b, 0), (xx, b, H[i+1]), (xx, a, H[i])]; k = SIZE.get(mat, .5); uv = [(a/k, 0), (b/k, 0), (b/k, H[i+1]/k), (a/k, H[i]/k)]; o.face(F_(x), mat, uv); o.face(F_(x+s*.3), mat, uv); o.face([(x, a, H[i]), (x, b, H[i+1]), (x+s*.3, b, H[i+1]), (x+s*.3, a, H[i])], mat)
    if not broken: [o.box((x+s*.15, y0+(y1-y0)*(i+.5)/n, H[i]-.02), (.44, (y1-y0)/n, .07), "roof_tile") for i in range(n)]
    o.put()
def hut(y, s, w=4.2, mat="thatch"):                                             # house behind the wall: only roof and gable show
    x = s*(W+2.6); o = O(nm("hut")); o.box((x, y, 0), (2.6, w, 2.1), "village_wall"); [o.sheet(lambda u, v, q=q: (x+q*2.0*v, y-w/2-.35+(w+.7)*u, 3.7-1.75*v), 7, 3, mat) for q in (-1, 1)]; o.face([(x-1.3, y-w/2, 2.1), (x+1.3, y-w/2, 2.1), (x, y-w/2, 3.6)], "village_wall"); o.face([(x-1.3, y+w/2, 2.1), (x+1.3, y+w/2, 2.1), (x, y+w/2, 3.6)], "village_wall"); o.box((x-s*1.31, y+.7, 1.1), (.04, .7, .7), "soot"); o.put()
def bamboo(y, s, n=9):
    o = O(nm("bamboo"))
    for i in range(n): a = R.uniform(-.5, .5); b = R.uniform(-1.0, 1.0); h = R.uniform(4.2, 6.4); lean = s*-R.uniform(.5, 1.5); P = [(s*(W+.9)+a+lean*(t/5)**2, y+b+.2*math.sin(t+i), h*t/5) for t in range(6)]; o.tube(P, .035, "c_green" if i % 3 else "c_yellow", 5); [o.face([(P[4][0]+c*math.cos(q)*q2, P[4][1]+c*math.sin(q)*q2, P[4][2]+dz) for c, q2, dz in ((-.6, 1, -.4), (.0, .2, .1), (.6, 1, -.4), (.0, .2, -.5))], "leaves", (0, 0, 1, 1)) for q in (0.4, 1.9, 3.0)]
    o.put(shade=False)
def lantern(y, s, k, z=2.3): n = f"lantern_{k}"; KEEPERS.append(n); O(n).lathe([(.05, 0), (.15, .06), (.18, .16), (.15, .27), (.05, .33)], ["c_black", "lantern", "lantern", "c_black"], 10).put(at(s*(W-.02), y, z), shade=False); O(nm("lantern_arm")).tube([(s*(W+.2), y, z+.5), (s*(W-.02), y, z+.52), (s*(W-.02), y, z+.33)], .012, "rust", 4).put()
def jar(x, y, h=.6, r=.24): O(nm("jar")).lathe([(r*.6, 0), (r, h*.4), (r*.95, h*.75), (r*.6, h*.95), (r*.68, h), (r*.55, h), (r*.5, h*.9), (0, h*.86)], ["terracotta"]*5+["soot"]*2, 10, caps=False).put(at(x, y, 0))
def tray(x, y): O(nm("tray")).lathe([(.28, 0), (.32, .03), (.30, .03), (.27, .008), (0, .008)], "tin", 14, caps=False).put(at(x, y, .02, rx=j(6), rz=j(40))); [bowl(at(x+a, y+b, .035, rx=j(20)), inside="rice") for a, b in ((-.1, .08), (.12, .05), (0, -.12))]
def basket(x, y, r=.24, h=.3): O(nm("basket")).lathe([(r*.7, 0), (r, h), (r*1.08, h), (r*.95, h-.02), (r*.6, .02), (0, .02)], "mat_sedge", 10, caps=False).put(at(x, y, 0, rx=j(5)))
run(0, 3.4, -1, "village_wall"); gatehouse(4.4, -1, 0); run(5.4, 9.2, -1, "laterite", 1.55); run(9.2, 12.0, -1, "village_wall", 1.8, .9); gatehouse(13.0, -1, 2); run(14.0, 20.5, -1, "village_wall", 1.9); gatehouse(21.5, -1, 4); run(22.5, 27.0, -1, "laterite", 1.5, .5); run(27, 31.4, -1, "village_wall", 1.75); gatehouse(32.4, -1, 6); run(33.4, 40, -1, "village_wall", 1.7)
run(0, 6.8, 1, "laterite", 1.6); gatehouse(7.8, 1, 1); run(8.8, 15.2, 1, "village_wall", 1.85); gatehouse(16.2, 1, 3); run(17.2, 20, 1, "laterite", 1.6, .7); run(20, 25.8, 1, "village_wall", 1.8); gatehouse(26.8, 1, 5); run(27.8, 34.6, 1, "village_wall", 1.7); gatehouse(35.6, 1, 7); run(36.6, 40, 1, "laterite", 1.6)
[hut(y, s, w, m) for y, s, w, m in ((3.5, 1, 4.6, "thatch"), (12.4, 1, 4.0, "roof_tile"), (22.5, 1, 4.6, "thatch"), (31.6, 1, 4.4, "roof_tile"), (8.5, -1, 4.4, "roof_tile"), (17.6, -1, 4.6, "thatch"), (28.5, -1, 4.8, "thatch"), (37.0, -1, 4.0, "roof_tile"))]
[bamboo(y, s, n) for y, s, n in ((0.6, -1, 8), (10.6, -1, 10), (8.0, 1, 8), (18.6, 1, 11), (25.0, -1, 9), (27.4, 1, 7), (37.6, 1, 9), (39.4, -1, 8))]
[lantern(y, s, k) for k, (y, s) in enumerate(((2.2, 1), (9.4, -1), (14.6, 1), (19.8, -1), (24.6, 1), (30.2, -1), (34.0, 1), (38.6, -1)))]
jar(-1.5, 2.6); jar(-1.52, 3.05, .45, .19); jar(1.5, 10.2, .7, .27); jar(1.48, 28.6); jar(-1.5, 34.4, .5, .2); jar(-1.48, 34.9, .66, .25); tray(-1.25, 6.4); tray(1.2, 19.0); tray(-1.2, 29.0); basket(1.45, 5.2); basket(1.42, 5.8, .2, .22); basket(-1.45, 24.2); basket(-1.42, 17.0, .28, .34)
for i in range(26): y = R.uniform(0, 40); s = R.choice((-1, 1)); sandal(at(s*R.uniform(.2, 1.5), y, .02, rz=R.uniform(0, 360)), R.choice(["c_brown", "c_blue", "c_red", "c_green"])) if i < 7 else O(nm("stone")).lathe([(R.uniform(.05, .13), 0), (R.uniform(.03, .08), R.uniform(.03, .08))], "concrete", 6).put(at(s*R.uniform(1.0, 1.62), y, -.01))
for i in range(60): y = R.uniform(0, 40); s = R.choice((-1, 1)); O(nm("grass")).face([(-.22, 0, 0), (.22, 0, 0), (.22, 0, .32), (-.22, 0, .32)], "grass", (0, 0, 1, 1)).face([(0, -.22, 0), (0, .22, 0), (0, .22, .32), (0, -.22, .32)], "grass", (0, 0, 1, 1)).put(at(s*R.uniform(1.42, 1.66), y, 0, rz=j(90)), shade=False)
for y, s in ((11.2, 1), (23.6, -1), (36.4, 1)): new("broom").tube([(0, 0, 0), (0, .25, 1.5)], .013, "wood", 5).lathe([(.13, -.05), (.03, .45)], "straw", 8).put(at(s*1.52, y, .05, rz=-90*s))
O("cart").box((0, 0, .45), (.9, 1.5, .06), "wood_dark").box((.44, 0, .5), (.04, 1.5, .3), "wood_dark").box((-.44, 0, .5), (.04, 1.5, .3), "wood_dark").put(at(1.25, 33.0, .0, rx=14, rz=6)); [O(nm("cartwheel")).lathe([(.38, -.03), (.38, .03)], "wood_dark", 12).put(at(1.25+s*.52, 32.9, .38, ry=90, rz=6)) for s in (-1, 1)]
for i, y in enumerate((1.5, 11.5, 21.8, 31.0)):                                   # strings of red paper over the lane
    o = O(nm("bunting")); P = [(-1.95+3.9*t/12, y+.5*math.sin(t*.5), 2.75-.5*4*(t/12)*(1-t/12)) for t in range(13)]; o.tube(P, .006, "c_black", 3); [o.face([(P[t][0]-.09, P[t][1], P[t][2]), (P[t][0]+.09, P[t][1], P[t][2]), (P[t][0], P[t][1], P[t][2]-.24)], "red_cloth" if t % 2 else "c_yellow", [(0, 1), (.3, 1), (.15, .4)]) for t in range(1, 12)]; o.put(shade=False)
finish("lane", keep=KEEPERS)
