"""What the real lane has and the dreamt one had not: the village gate behind him, the home gate with its carved cross, forty things left lying.   blender -b -P art/village.py
Same axes as art/lane_v.py: y runs along the lane (Godot z = -y). The lengths of lane_v0/1.glb are set in scripts/village.gd."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
from viet import *
kit.ZONE = "village"; W = 1.75; KP = ["gate_bar", "cross_mark", "rice_line", "chalk_game", "pole_box", "gate_text"]
def rut(x, y): return -.045*math.exp(-((abs(x)-.62)/.22)**2) + .03*math.exp(-(x/.35)**2) + .012*math.sin(y*2*pi/5+x*3) + .07*max(0, abs(x)-1.35)
def lay(n, x, y, w, d, tex, dz=.012, rz=0, uv=(0, 0, 1, 1)):                      # something flat that follows the ground
    c, s = math.cos(math.radians(rz)), math.sin(math.radians(rz))
    def f(u, v): a, b = (u-.5)*w, (v-.5)*d; X, Y = x+a*c-b*s, y+a*s+b*c; return X, Y, rut(X, Y)+dz
    return O(nm(n)).sheet(f, 8, 8, tex, uv).put(shade=False)
# ---------- the village gate, from inside ----------
O("ground_out").sheet(lambda u, v: ((u-.5)*9, -14+14.02*v, rut((u-.5)*4.4, v*14)), 12, 24, "mud").put(); solid("out", None, (0, -7, -.1), (9, 14, .2))
for s in (-1, 1):
    o = O(nm("gate_pillar")); o.box((s*1.62, -.9, 0), (.62, .62, .35), "da_ong"); o.box((s*1.62, -.9, .35), (.54, .54, 2.35), "wall_old"); o.box((s*1.62, -.9, 2.7), (.68, .68, .10), "concrete"); o.lathe([(.26, 2.8), (.30, 2.92), (.16, 3.08), (.20, 3.2), (.03, 3.42)], "concrete", 9, (s*1.62, -.9, 0)); o.put(col=True)
    o = O(nm("gate_wing")); [o.box((s*(2.1+k*.62), -.9, 0), (.64, .30, 1.9-.14*k), "da_ong" if k % 2 else "wall_old") for k in range(4)]; o.put(); solid("wing", None, (s*3.0, -.9, 1.2), (2.4, .4, 2.4))
    O(nm("couplet")).box((s*1.62, -.625, .8), (.30, .012, 1.5), "couplet", {"back": ("couplet", (0, 0, 1, 1))}).put()
O("gate_text").box((0, -.9, 3.05), (3.5, .40, .46), "wall_old").put(); MG = at(0, -.9, 3.52); [tiled(-2.35, 2.35, q*.80, 0, 0, .52, "ngoi", 12, 3, .05, .05, True, MG) for q in (-1, 1)]; ridge(-2.3, 2.3, 0, .52, MG, .08); [O(nm("gate_rafter")).box((x_, -.9, 3.46), (.07, 1.45, .08), "post_wood").put() for x_ in (-2.0, -1.5, -1.0, -.5, 0, .5, 1.0, 1.5, 2.0)]
[solid("out_side", None, (s*2.4, -7, 1.2), (.3, 14, 2.4)) for s in (-1, 1)]
b = O("gate_bar"); [b.tube([(-1.45, -.5, z), (-.4, -.5, z-.03), (.5, -.5, z-.03), (1.45, -.5, z)], .045, "wood_pale", 7) for z in (.55, 1.08)]; [b.box((q*1.36, -.52, .42), (.05, .05, .8), "mat_sedge") for q in (-1, 1)]; b.put()
# ---------- swept earth in front of four gates, by brooms that were no brooms ----------
def arc(x, y, r, a0, a1, n=3):                                                   # fine scratches side by side, as of thin tails
    o = O(nm("tail_arc"))
    for k in range(n): q = r+k*.055; o.tube([(x+q*math.cos(a0+(a1-a0)*t/7), y+q*math.sin(a0+(a1-a0)*t/7), rut(x+q*math.cos(a0+(a1-a0)*t/7), y)+.016) for t in range(8)], .008, "swept_earth", 3)
    o.put(shade=False)
for i in range(54): y = R.choice((13, 13, 21.5, 21.5, 16.2, 7.8, 27, 32.4, 32.4))+R.uniform(-1.4, 1.4); a = R.uniform(0, 6); arc(R.uniform(-1.1, 1.1), y, R.uniform(.15, .4), a, a+R.uniform(1.0, 2.2), R.choice((2, 3, 4)))
# ---------- a game that stopped in the middle ----------
g = O("chalk_game"); q = .34
for k, (a, b) in enumerate(((0, 0), (0, 1), (-.5, 2), (.5, 2), (0, 3), (-.5, 4), (.5, 4))):
    for (x0, y0, x1, y1) in ((0, 0, 1, 0), (1, 0, 1, 1), (1, 1, 0, 1), (0, 1, 0, 0))[:4 if k < 6 else 2]:
        P = [(.78+(a+x0+(x1-x0)*t/4)*q, 9.9+(b+y0+(y1-y0)*t/4)*q) for t in range(5)]; g.tube([(X, Y, rut(X, Y)+.012) for X, Y in P], .008, "c_white", 3)
g.put(shade=False); O("chalk_piece").box((0, 0, 0), (.05, .014, .014), "c_white").put(at(1.32, 11.7, rut(1.3, 11.7)+.02, rz=30)); O("tile_shard").box((0, 0, 0), (.09, .07, .015), "terracotta").put(at(.9, 10.75, rut(.9, 10.75)+.012, rz=20))
sandal(at(1.42, 11.1, .02, rz=70), "c_pink")
# ---------- one grain after another across the lane ----------
o = O("rice_line")
for k in range(46): x = -1.62+3.24*k/45; y = 25.2+.22*math.sin(k*.33)+R.uniform(-.012, .012); o.box((x, y, rut(x, y)+.006), (.026, .012, .010), "c_cream")
o.put(shade=False); O("torn_sack").lathe([(.22, 0), (.27, .16), (.23, .42), (.10, .52), (.13, .60)], "mat_sedge", 9).put(at(1.50, 25.35, .03, ry=8)); [O(nm("grain")).box((0, 0, 0), (.02, .012, .01), "c_cream").put(at(1.3+R.uniform(-.12, .1), 25.3+R.uniform(-.2, .2), .035, rz=R.uniform(0, 180)), shade=False) for _ in range(30)]
# ---------- the fourth gate on the left ----------
HX, HY = -(W+.28), 32.4
c = O("cross_mark"); [c.face([(HX+.267, HY+.90+a*.07+b*.010, .80+d*a*.07-d*b*.010) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], "soot", (0, 0, 1, 1)) for d in (-1, 1)]; c.put(shade=False)
O("incense_cup").lathe([(.045, 0), (.05, .09), (.04, .09), (.035, .02), (0, .02)], "c_blue", 8, caps=False).tube([(0, 0, .02), (.01, 0, .24)], .003, "c_red", 3).tube([(.012, .01, .02), (.02, .02, .21)], .003, "c_red", 3).put(at(-1.62, HY+1.18, .05))
# ---------- things put down and not taken up again ----------
def crate(x, y, rz=0): O(nm("crate")).box((0, 0, 0), (.42, .3, .26), "wood_pale").put(at(x, y, .03, rz=rz))
bicycle(at(-1.42, 9.9, .06, rz=88), "rust"); solid("bike", None, (-1.5, 9.9, .5), (.4, 1.5, 1.0))
stool(at(1.45, 4.3, .03), "wood"); bowl(at(1.44, 4.32, .29), "c_white"); O("betel_knife").box((0, 0, 0), (.14, .02, .006), "steel").put(at(1.36, 4.26, .285, rz=30))
bucket(at(-1.52, 16.4, .04), "tin"); bucket(at(1.5, 21.2, .04), "iron_blue"); basin(at(-1.45, 17.1, .03), "alu", .22); towel(at(-1.70, 17.9, 1.35, rz=90), "towel_blue", .3, .55)
o = O("hen_cage"); o.lathe([(.34, 0), (.36, .20), (.24, .42), (.08, .50)], "wattle", 11, caps=False); o.put(at(1.42, 13.9, .04)); [O(nm("feather")).box((0, 0, 0), (.06, .015, .003), "c_white").put(at(1.1+R.uniform(-.3, .3), 13.7+R.uniform(-.5, .5), .03, rz=R.uniform(0, 180)), shade=False) for _ in range(7)]
for k in range(9): O(nm("firewood")).tube([(-1.62+.0*k, 27.9+.09*(k % 5), .09+.10*(k//5)), (-1.30, 27.92+.09*(k % 5), .08+.10*(k//5))], .042, "bark", 6).put()
O("tray_stack").lathe([(.30, 0), (.34, .03), (.31, .03), (.31, .06), (.34, .09), (.31, .09), (.31, .12), (.34, .15), (0, .13)], "tin", 13).put(at(-1.42, 20.0, .04)); [bowl(at(-1.42+a, 20.0+b, .175, rx=180 if k % 2 else 0), "c_white") for k, (a, b) in enumerate(((-.12, .05), (.08, -.1), (.1, .1)))]
o = O("schoolbag"); o.box((0, 0, 0), (.30, .11, .34), "c_blue", top=.9); o.tube([(-.08, .06, .32), (-.09, .12, .5), (.09, .12, .5), (.08, .06, .32)], .012, "c_blue", 4); o.put(at(-1.735, 7.4, 1.0, rz=90)); O("bag_nail").box((0, 0, 0), (.02, .06, .02), "rust").put(at(-1.72, 7.4, 1.47))
O("dog_chain").tube([(1.62, 18.6, .55), (1.50, 18.5, .10), (1.30, 18.3, .05), (1.12, 18.5, .045), (1.05, 18.8, .05)], .010, "rust", 4).lathe([(.055, 0), (.06, .02), (.05, .02)], "c_brown", 9, (1.05, 18.85, .045)).put(); bowl(at(1.38, 19.3, .04), "alu")
O("ladder").box((-.16, 0, 0), (.04, .05, 2.5), "wood").box((.16, 0, 0), (.04, .05, 2.5), "wood").put(at(1.55, 29.4, .04, ry=0, rx=-9)); [O(nm("rung")).box((1.55, 29.4+.158*k*.3+.03, .3+k*.31), (.32, .03, .03), "wood").put() for k in range(7)]
crate(1.45, 33.9, 12); crate(1.42, 34.35, -6); carton(at(1.45, 34.1, .30, rz=20), (.34, .26, .2), 7, "wood_pale", "box"); O("wedding_cloth").sheet(lambda u, v: (1.70-.03*math.sin(u*9), 30.6+1.3*u, 1.62-.5*v-.10*math.sin(u*pi)), 8, 3, "red_cloth").put(shade=False)
paper("p_merit", at(-(W+.12)+.004, 6.4, 1.52, rz=90), "p_merit", .36, .48); paper("b_dich", at((W+.12)-.004, 3.2, 1.45, rz=-90), "b_dich", .48, .32); paper("p_torn", at(-(W+.12)+.004, 18.8, 1.5, rz=90), "p_wc2006", .4, .5)
# the pole with the dead loudspeaker, wires over the lane
O("pole_box").tube([(1.60, 1.5, 0), (1.62, 1.5, 6.6)], .085, "concrete", 7).box((1.62, 1.5, 5.9), (.9, .07, .07), "wood").put(); solid("pole", None, (1.62, 1.5, 1), (.25, .25, 2)); O("horn").lathe([(.03, 0), (.05, .12), (.22, .36), (.24, .37)], "c_grey", 11, caps=False).put(at(1.55, 1.42, 4.9, rx=68, rz=16)); [sag((1.62+a, 1.5, 6.0), (-1.9+a, 39, 5.6), .8) for a in (-.35, .35)]; meter(1.52, 1.5, 1.9, rz=-90)
for i in range(20): y = R.uniform(.3, 39); s = R.choice((-1, 1)); O(nm("litter")).box((0, 0, 0), (R.uniform(.04, .1), R.uniform(.03, .08), .004), R.choice(["c_red", "red_cloth", "c_cream", "c_yellow"])).put(at(s*R.uniform(.3, 1.5), y, .03, rz=R.uniform(0, 180)), shade=False)
finish("village", keep=KP)
