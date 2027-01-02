"""Chapter 4, scene 36: the forge of Dậu at the end of the hamlet, seen from its own roof in the rain.   blender -b -P art/forge.py
House x -4.4..4.4, y 0..4.6; front slope from the eave (y -.7, z 2.25) to the ridge (y 2.3, z 4.10); the yard y -8..0. Godot z = -y. He lies on the front slope, the gap in the tiles is at (1.3, .9)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
from viet import *
kit.SIZE.update({"ngoi": 1.5, "yard_earth": 3.0, "wall_gachvo": 2.0, "da_ong": 1.4, "post_wood": .9, "bark": .8, "rust": .6, "coal": .8, "fibro": 1.6, "clay": .9, "terracotta": 1.0})
A = (0, 0, 1, 1); R.seed(19); KEEPERS = []
def k_(n): KEEPERS.append(n); return O(n)
def T3(b): return O(nm(b))
def u_(a, b): return R.uniform(a, b)
SL = lambda x, y: 2.25+(y+.7)/3.0*1.85                      # height of the front slope
zone("roof")
tiled(-4.9, 4.9, -.7, 2.3, 2.25, 4.10, "ngoi", 26, 10, .0, .05); tiled(-4.9, 4.9, 5.3, 2.3, 2.25, 4.10, "ngoi", 18, 6, .0, .05); ridge(-4.8, 4.8, 2.3, 4.10)
for k in range(64):                                          # tiles that have slipped, moss, leaves
    x, y = u_(-4.6, 4.6), u_(-.5, 2.1)
    if abs(x-1.3) < .6 and abs(y-.9) < .5: continue
    o = T3("slip"); o.box((0, 0, 0), (.17, .22, .018), "ngoi" if k % 4 else "c_green"); o.put(at(x, y, SL(x, y)+.012, rx=31.7+u_(-7, 9), rz=u_(-16, 16)))
g = k_("gap_glow"); g.face([(-.30, -.20, 0), (.26, -.24, 0), (.32, .18, 0), (-.05, .26, 0), (-.34, .12, 0)], "flame", A); g.put(at(1.3, .9, SL(1.3, .9)+.030, rx=31.7), shade=False)
for k in range(13): a = 2*pi*k/13; x, y = 1.3+.36*math.cos(a), .9+.27*math.sin(a); o = T3("broken"); o.box((0, 0, 0), (u_(.10, .17), u_(.12, .20), .020), "ngoi"); o.put(at(x, y, SL(x, y)+.035, rx=31.7+u_(-10, 14), rz=u_(0, 90)))
ch = T3("chimney"); ch.box((-2.6, 1.5, 2.9), (.62, .62, 1.75), "wall_gachvo").box((-2.6, 1.5, 4.65), (.74, .74, .09), "concrete").box((-2.6, 1.5, 4.72), (.42, .42, .04), "soot"); ch.put(); solid("chimney", None, (-2.6, 1.5, 3.9), (.7, .7, 2))
for x, y, z in ((-4.2, 1.7, .25), (3.6, 1.9, .22)): o = T3("brick"); [o.box((.26*q, 0, 0), (.22, .11, .06), "da_ong") for q in range(3)]; o.put(at(x, y, SL(x, y)+.02, rx=31.7, rz=4))
v = T3("vine"); [v.tube([(4.6-.35*k, -.66+.05*k, SL(0, -.66+.05*k)+.03), (4.4-.35*k, -.3+.1*k, SL(0, -.3+.1*k)+.05), (4.1-.3*k, .1+.1*k, SL(0, .1+.1*k)+.04)], .014, "c_green", 4) for k in range(5)]; v.put()
for k in range(22): x, y = u_(2.3, 4.7), u_(-.6, .6); o = T3("vine_leaf"); o.face([(-.08, 0, 0), (0, -.07, .02), (.08, 0, 0), (0, .10, .02)], "c_green"); o.put(at(x, y, SL(x, y)+.05, rx=31.7, rz=u_(0, 360)), shade=False)
zone("forge")
o = T3("wall"); [gable_wall(o, s*4.4, 4.6, 2.3, 4.0, "wall_gachvo", s) for s in (-1, 1)]; o.box((0, 4.6, 0), (8.8, .2, 2.3), "wall_gachvo"); o.box((-3.0, 0, 0), (2.8, .2, 2.3), "wall_gachvo"); o.box((3.9, 0, 0), (1.0, .2, 2.3), "wall_gachvo"); [o.box((x, -.1, 0), (.16, .16, 2.3), "post_wood") for x in (-1.5, 1.1, 3.4)]; o.put(at(0, 2.3-2.3, 0) if False else Matrix())
O("yard").sheet(lambda u, v: (-7.5+15*u, -9+14.5*v, .05*math.sin(u*11)*math.sin(v*9)), 16, 14, "yard_earth").put(); [T3("puddle").face([(x+r*k*math.cos(a), y+r*.6*k*math.sin(a), .065) for a in [2*pi*q/18 for q in range(18)] for k in [.82+.20*math.sin(a*2+x)+.13*math.sin(a*5+y)]], "puddle").put(shade=False) for x, y, r in ((-1.9, -3.2, .9), (2.1, -4.9, .7), (4.6, -2.2, .5))]
jar = O("jar_big"); jar.lathe([(.30, 0), (.48, .22), (.55, .50), (.50, .78), (.40, .92), (.43, .97)], "terracotta", 16, caps=False).lathe([(.40, .90), (.20, .88), (0, .88)], "black_water", 16, caps=False); jar.put(at(2.6, -1.9, .03))
lid = k_("jar_lid"); lid.box((0, 0, 0), (.92, .92, .035), "door_board"); [lid.box((0, e, .035), (.80, .07, .03), "wood_dark") for e in (-.26, .26)]; lid.put(at(2.6, -1.9, 1.005, rz=17))
w = k_("jar_white"); w.sheet(lambda u, v: (.27*(u-.5)*2*math.cos(v*1.2-.6), .19*(v-.5)*2, .020+.035*math.sin(u*pi)*math.sin(v*pi)), 7, 6, "pelt_white"); w.tube([(.22, .02, .022), (.31, .10, .018), (.28, .20, .014), (.16, .25, .012)], .020, "pelt_white", 6); w.put(at(2.6, -1.9, .925, rz=28), shade=False)
o = T3("stump"); o.lathe([(.26, 0), (.24, .48)], "bark", 10, (-.2, -1.3, 0)); o.put(); o = T3("anvil"); o.box((0, 0, 0), (.26, .18, .10), "rust").box((0, 0, .10), (.14, .12, .10), "rust").box((0, 0, .20), (.52, .17, .12), "steel", top=.96).tube([(.26, 0, .28), (.44, 0, .30)], .045, "steel", 6); o.put(at(-.2, -1.3, .48, rz=20))
o = T3("hammer"); o.tube([(0, 0, 0), (.42, 0, .02)], .016, "wood", 5).box((.42, 0, -.03), (.08, .16, .08), "rust"); o.put(at(-.35, -1.32, .83, rz=-35))
o = T3("coal_heap"); [o.box((u_(-.5, .5), u_(-.4, .4), u_(0, .18)), (.13, .11, .10), "coal") for _ in range(34)]; o.put(at(-3.4, -.9, 0)); o = T3("scrap"); [o.tube([(u_(-.6, .6), u_(-.3, .3), .05+.03*q), (u_(-.6, .6), u_(-.3, .3), .10+.03*q)], .016, "rust", 4) for q in range(14)]; o.put(at(4.6, -.7, 0))
o = T3("plough"); o.tube([(0, 0, .1), (.5, .1, .55), (1.1, .1, .75)], .035, "wood", 5).box((0, 0, 0), (.22, .30, .04), "rust"); o.put(at(-4.6, -2.0, 0, rz=40)); bicycle(at(-5.6, -3.6, 0, rz=75))
for (x0, y0, x1, y1) in ((-7.2, -8.4, -1.1, -8.4), (1.1, -8.4, 7.2, -8.4), (-7.2, -8.4, -7.2, 4.5), (7.2, -8.4, 7.2, 4.5)): o = T3("wall_yard"); L = math.hypot(x1-x0, y1-y0); o.box((L/2, 0, 0), (L, .22, 1.45), "da_ong").box((L/2, 0, 1.45), (L, .30, .06), "concrete"); o.put(at(x0, y0, 0, rz=math.degrees(math.atan2(y1-y0, x1-x0))))
o = T3("poster"); o.face([(-.27, 0, 0), (.27, 0, 0), (.27, 0, .72), (-.27, 0, .72)], "poster_cat", A); o.put(at(-1.95, -8.27, .45, rz=180), shade=False); [o_.put() for o_ in [T3("gate_post").box((s*1.1, -8.4, 0), (.34, .34, 2.0), "da_ong") for s in (-1, 1)]]
banana(5.9, 1.5, 0, 2.4); banana(6.4, .2, 0, 1.9); areca(-6.2, -6.9, 0, 7.2); areca(6.1, -7.2, 0, 6.0); clump(-11, 9, 0, 9, 7, 10, 1.1, 4)
for kind, x, y, rz in (("rom", -12.5, -2, 78), ("gachvo", 12.6, -4.5, -84), ("rom", -6, -15.5, 172), ("cap4", 6.5, -17, 186), ("go", 1, 15, 4)): house(kind, x, y, rz)
O("land").sheet(lambda u, v: (-34+68*u, -34+68*v, -.12+.1*math.sin(u*30)*math.sin(v*27)), 12, 12, "turf").put()
finish("forge", keep=KEEPERS)
