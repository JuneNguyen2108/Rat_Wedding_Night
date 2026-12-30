"""School yard with the tea stall.   Godot: x same, z = -y. He enters at the gate (y 0) and walks to the class building (y 21)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
zone("yard"); KP = ["class_door", "tea_glass_hot", "peanut_candy", "flag", "school_drum", "drum_stick"]
kit.SIZE["school_wall"] = 5
floor(-15, 15, -5, 27, 0, "yard", None, 1.6, .1); floor(-15, 15, -12, -5, -.04, "asphalt", None, 2.0, .1)
def face_wall(x0, x1, y, z0, h, holes=(), tex="school_wall", th=.25): wall((x0, y), (x1, y), z0, h, tex, tex, holes, th)
# ---- class building: ground arcade, upper gallery, tiled roof ----
Y = 21.0; X = 11.0
pil = O("pillars"); [pil.box((x, Y-2.2, 0), (.42, .42, 7.0), "school_wall") for x in [-X+i*2.75 for i in range(9)]]; pil.put(); [solid("pil", None, (-X+i*2.75, Y-2.2, 1.5), (.42, .42, 3)) for i in range(9)]
floor(-X-.2, X+.2, Y-2.6, Y+3, .15, "granito", None, .9, .3); solid("step", None, (0, Y-2.7, .04), (22.4, .5, .12), 12)
D = [(-7.6, 1), (-2.1, 1), (3.4, 1), (8.9, 1)]; hol = lambda: [q for x, _ in D for q in ((x-.55+X, 0, x+.55+X, 2.35), (x+.95+X, .95, x+2.35+X, 2.25), (x-2.35+X, .95, x-.95+X, 2.25)) if q[0] > .1 and q[2] < 2*X-.1]
for f, z in ((0, .15), (1, 3.55)):
    face_wall(-X, X, Y, z, 3.4, hol())
    if f: floor(-X-.2, X+.2, Y-2.4, Y, z, "tile_plain", "ceiling", .9, .15, False); g = O("rail"); g.box((0, Y-2.3, z), (2*X, .14, .9), "school_wall"); [g.box((-X+.5+i*1.0, Y-2.3, z+.9), (1.0, .2, .06), "concrete") for i in range(22)]; g.put()
    for x, _ in D:
        n = "class_door" if f == 0 and x == -2.1 else None
        if n: door(n, x-.5, Y-.08, z, "wood_green", 1.0, swing=-72)
        else: door(nm("shut_door"), x-.5, Y-.02, z, "wood_green", 1.0); solid("d", None, (x, Y, z+1.1), (1.1, .2, 2.2))
        frame(nm("door_frame"), x-.55, x+.55, z, z+2.4, Y, .07, .3).put(); plate(8+(D.index((x, 1))+f*4) % 4, x, Y-.16, z+2.5)
        for a in (.95, -2.35):
            if -X+.1 < x+a and x+a+1.4 < X-.1: frame(nm("window"), x+a, x+a+1.4, z+.95, z+2.25, Y, .07, .3, "wood_green").put(); b = new("bars"); [b.box((x+a+.15+i*.16, Y-.05, z+1.0), (.016, .016, 1.2), "rust") for i in range(8)]; b.put(); s = new("shutter_open"); [s.box((x+a+(.0 if q < 0 else 1.4)+q*.3, Y-.2, z+1.0), (.6, .03, 1.2), "wood_green") for q in (-1, 1)]; s.put(); new("dark").box((x+a+.7, Y+.5, z+.9), (1.4, .02, 1.4), "soot").put()
new("dark").box((-2.1, Y+2.5, .15), (3, .02, 3), "soot").put()
for i in range(8): x0 = -X+i*2.75; o = O(nm("arch")); o.sheet(lambda u, v: (x0+2.75*u, Y-2.2+.12, 3.4-.0-(.15+.55*abs(2*u-1)**3)*v), 8, 1, "school_wall"); o.sheet(lambda u, v: (x0+2.75*u, Y-2.2-.12, 3.4-(.15+.55*abs(2*u-1)**3)*v), 8, 1, "school_wall"); o.put()
r = O("roof"); [r.sheet(lambda u, v, q=q: (-X-.6+(2*X+1.2)*u, Y+q*4.2*v, 9.4-2.4*v), 20, 4, "roof_tile") for q in (-1, 1)]; r.face([(-X-.1, Y-3.6, 7.1), (-X-.1, Y+4, 7.1), (-X-.1, Y, 9.3)], "school_wall"); r.face([(X+.1, Y-3.6, 7.1), (X+.1, Y+4, 7.1), (X+.1, Y, 9.3)], "school_wall"); r.box((0, Y-2.2, 6.9), (2*X+.4, .5, .22), "concrete"); r.put()
picture("banner", at(0, Y-2.46, 5.15), "banner", 7.0, .8, edge="red_cloth"); picture("sign", at(0, Y-2.46, 6.15), "school_sign", 2.6, .85, edge="c_blue")
# ---- yard walls, gate ----
for s in (-1, 1): wall((s*15, -5), (s*15, 27), 0, 2.4, "school_wall", "school_wall"); wall((s*15, -5), (s*2.4, -5), 0, 2.2, "school_wall", "school_wall")
g = O("gate"); [g.box((s*2.2, -5, 0), (.6, .6, 3.4), "school_wall") for s in (-1, 1)]; g.box((0, -5, 3.2), (5.6, .5, .9), "school_wall", {"front": ("school_sign", (0, 0, 1, 1)), "back": ("school_sign", (0, 0, 1, 1))}); [g.box((s*2.2, -5, 4.1), (.75, .75, .12), "concrete") for s in (-1, 1)]; g.put(); [solid("g", None, (s*2.2, -5, 1.7), (.6, .6, 3.4)) for s in (-1, 1)]
for s in (-1, 1): o = O(nm("gate_leaf")); [o.box((s*(1.9-.0), -4.9+.15*i, .1), (.03, .03, 2.0), "iron_blue") for i in range(13)]; [o.box((s*1.9, -4.0, z), (.04, 1.9, .05), "iron_blue") for z in (.15, 1.1, 2.05)]; o.put()
floor(-15, 15, -12.0, -5, -.02, None, None); solid("street_end", None, (0, -9.4, 1.5), (30, .3, 3))
# ---- flag, drum, notice board, benches, bikes ----
fp = O("flagpole"); fp.lathe([(.9, 0), (.9, .2), (.6, .2), (.6, .4), (.05, .4), (.035, 7.6)], "granito", 10, (0, 12.5, 0)); fp.put(); solid("fp", None, (0, 12.5, 1), (1.3, 1.3, 2)); O("flag").sheet(lambda u, v: (.05+1.5*u, 12.5+.10*math.sin(u*7+v), 6.4+1.0*v-.12*u), 8, 3, "flag", (0, 0, 1, 1)).put(shade=False)
dr = O("school_drum"); dr.lathe([(.34, -.42), (.44, -.2), (.46, 0), (.44, .2), (.34, .42)], "c_red", 16, caps=False).lathe([(.0, -.425), (.34, -.42)], "skin" if False else "c_skin", 16, caps=False).lathe([(.34, .42), (0, .425)], "c_skin", 16, caps=False); dr.put(at(6.1, Y-1.5, 1.25, rx=90)); sd = O("drum_stand"); [sd.box((6.1+a, Y-1.5+b, .15), (.07, .07, .85), "wood_dark") for a in (-.38, .38) for b in (-.3, .3)]; [sd.box((6.1, Y-1.5+b, .85), (.86, .06, .07), "wood_dark") for b in (-.3, .3)]; sd.put(col=True); O("drum_stick").tube([(0, 0, 0), (.0, .0, .34)], .014, "wood", 5).put(at(6.55, Y-1.8, .5, rx=10))
picture("notice_board", at(-10.9, 14.0, 1.0, rz=-90), "notice_board", 2.4, 1.5) if False else O("notice_board").box((0, 0, 1.0), (2.4, .06, 1.5), "wood", {"front": ("notice_board", (0, 0, 1, 1))}).box((-1.1, .02, 0), (.08, .08, 2.7), "wood").box((1.1, .02, 0), (.08, .08, 2.7), "wood").box((0, -.15, 2.55), (2.7, .5, .05), "tin_roof").put(at(-6.6, 14.6, 0, rz=24), col=True)
for x, y, rz in ((-3.4, 7.2, 90), (7.6, 12.6, 0), (-8.0, 10.2, 8)): b = O(nm("stone_bench")); b.box((0, 0, .38), (1.5, .4, .08), "granito"); [b.box((s*.55, 0, 0), (.14, .34, .38), "granito") for s in (1, -1)]; b.put(at(x, y, 0, rz=rz), col=True)
[bicycle(at(-14.0, 1.5+i*.62, 0, rz=8+j(7)), R.choice(["iron_blue", "iron_green", "rust", "c_black"])) for i in range(17)]; solid("bikes", None, (-14.0, 6.5, .5), (1.7, 11, 1)); sh = O("bike_shed"); [sh.tube([(x, y, 0), (x, y, 2.2+(x+13)*.1)], .035, "rust", 6) for x in (-14.7, -12.9) for y in (1, 6.4, 11.8)]; sh.sheet(lambda u, v: (-14.9+2.3*u, .6+11.6*v, 2.05+.28*u+.02*math.sin(v*150)), 2, 60, "tin_roof"); sh.put()
# ---- trees ----
[tree(x, y, 0, h, s, "flame_leaves", 22, "flame_flowers") for x, y, h, s in ((6.6, 4.8, 6.4, 1.25), (-6.4, 4.4, 6.8, 1.2), (9.6, 15.0, 6.2, 1.05), (-10.6, 17.4, 6.6, 1.0))]; [tree(x, y, 0, 8.0, 1.2) for x, y in ((-11.5, 25.5), (12, 25.5))]
for x, y in ((6.6, 4.8), (-6.4, 4.4), (9.6, 15.0), (-10.6, 17.4)): O(nm("tree_ring")).lathe([(1.0, 0), (1.0, .32), (.8, .32), (.8, .12), (0, .14)], ["granito", "granito", "granito", "coal"], 10, (x, y, 0), caps=False).put(); solid("ring", None, (x, y, .16), (1.7, 1.7, .32))
lf = O("fallen"); 
for _ in range(260): x, y = R.uniform(-12, 12), R.uniform(-3, 18); M = at(x, y, .006+R.random()*.01, rz=R.uniform(0, 360)); q = R.uniform(.03, .07); lf.face([M @ Vector(p) for p in ((-q, -q*.6, 0), (q, -q*.6, 0), (q, q*.6, 0), (-q, q*.6, 0))], R.choice(["c_red", "c_red", "c_orange", "c_brown", "c_green"]))
lf.put(shade=False)
# ---- Mrs Thơm's tea stall under the tree ----
kit.ORIGIN = at(5.0, 5.4, 0); tb = table("tea_table", 0, 0, 1.1, .6, .42, "wood"); O("tea_cloth").box((0, 0, .42), (1.06, .56, .008), "towel_blue").put()
O("teapot_basket").lathe([(.16, 0), (.19, .2), (.17, .3), (.0, .36)], "mat_sedge", 12).tube([(.1, 0, .3), (.2, 0, .34), (.24, 0, .31)], .018, "c_brown", 6).put(at(-.34, .08, .43)); [O(nm("candy_jar")).lathe([(.07, 0), (.075, .17), (.05, .19), (.055, .22), (0, .225)], [m, m, "tin", "tin"], 10).put(at(x, .16, .43)) for x, m in ((.02, "c_orange"), (.2, "c_cream"), (.38, "c_pink"))]
[new("tea_glass").lathe([(.028, 0), (.034, .09)], "glass", 8).put(at(x, y, .43)) for x, y in ((-.05, -.1), (.05, -.16), (.44, -.05))]; O("tea_glass_hot").lathe([(.028, 0), (.034, .09), (.030, .085), (0, .08)], ["glass", "glass", "c_brown"], 8, caps=False).put(at(-.18, -.2, .43)); O("peanut_candy").lathe([(.10, 0), (.12, .02)], "c_white", 10).put(at(.24, -.16, .43)); [O("candy").box((0, 0, 0), (.05, .035, .012), "c_orange").put(at(.24+a, -.16+b, .452+c, rz=q)) for a, b, c, q in ((0, 0, 0, 10), (.04, .03, 0, 60), (-.04, .02, 0, -30), (.01, .02, .013, 80))]
[stool(at(x, y, 0, rz=j(30)), m) for x, y, m in ((-.55, -.85, "c_blue"), (.35, -.95, "c_red"), (1.05, -.3, "c_blue"), (-1.1, -.1, "c_red"), (.1, .62, "c_blue"), (1.0, .8, "c_red"))]; stove(1.25, .95, 0) if False else None
um = O("umbrella"); um.tube([(.75, .55, 0), (.75, .55, 2.35)], .025, "steel", 6); um.lathe([(1.45, 1.95), (.8, 2.25), (0, 2.42)], ["c_blue", "c_blue"], 12, (.75, .55, 0), caps=False); um.put(); picture("tea_sign", at(-.86, .38, 0, rx=-10, rz=-14), "tea_sign", .5, .62); O("thermos").lathe([(.065, 0), (.07, .24), (.05, .28), (.05, .33), (.0, .34)], ["c_red", "c_red", "c_white", "c_white"], 10).put(at(-.52, .36, 0)); bucket(at(.78, .3, 0), "c_blue"); new("sugarcane").tube([(0, 0, 0), (.1, .1, 1.3)], .02, "c_green", 5).put(at(.3, .75, 0)); basin(at(.55, .75, 0), "c_green", .2, .1)
kit.ORIGIN = Matrix()
# ---- behind the walls ----
bb = O("backdrop_city"); [bb.face(P, "back_city", (0, 0, 2.5, 1)) for P in ([(-34, 34, -2), (34, 34, -2), (34, 34, 16), (-34, 34, 16)], [(-26, -22, -2), (-26, 36, -2), (-26, 36, 15), (-26, -22, 15)], [(26, 36, -2), (26, -22, -2), (26, -22, 15), (26, 36, 15)], [(34, -22, -2), (-34, -22, -2), (-34, -22, 13), (34, -22, 13)])]; bb.put(shade=False)
[sag((-16, y, 6.2+.4*k), (16, y+2, 6.4+.4*k), .7) for k, y in enumerate((-6, -6.3, -6.6))]; po = O("poles"); [po.box((x, -6.4, 0), (.3, .24, 7.4), "concrete", top=.7) for x in (-9, 10)]; po.put()
[pot_plant(x, Y-2.75, 0, 1.3) for x in (-9.6, -4.1, -.2, 4.2, 9.6)]; carton(at(9.8, Y-.6, .15, rz=8), (.5, .4, .4), 7, "wood_pale", "box"); basket_ = bucket(at(-9.9, Y-.5, .15), "c_green"); new("broom").tube([(0, 0, 0), (0, .22, 1.4)], .012, "wood", 5).lathe([(.12, -.05), (.03, .4)], "straw", 8).put(at(-9.4, Y-.45, .2))
finish("school", look="school_look", keep=KP)
