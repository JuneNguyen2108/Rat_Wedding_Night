"""School yard with the tea stall.   Godot: x same, z = -y. He enters at the gate (y 0) and walks to the class building (y 21)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
zone("yard"); KP = ["class_door", "tea_glass_hot", "peanut_candy", "flag", "school_drum", "drum_stick", "inner_light", "hall_glow"]
kit.SIZE["school_wall"] = 5
floor(-15, 15, -5, 27, 0, "yard", None, 1.6, .1); floor(-15, 15, -12, -5, -.04, "asphalt", None, 2.0, .1)
def face_wall(x0, x1, y, z0, h, holes=(), tex="school_wall", th=.25): wall((x0, y), (x1, y), z0, h, tex, tex, holes, th)
# ---- class building: ground arcade, upper gallery, tiled roof ----
Y = 21.0; X = 11.0
pil = O("pillars"); [pil.box((x, Y-2.2, 0), (.42, .42, 7.0), "school_wall") for x in [-X+i*2.75 for i in range(9)]]; pil.put(); [solid("pil", None, (-X+i*2.75, Y-2.2, 1.5), (.42, .42, 3)) for i in range(9)]
floor(-X-.2, X+.2, Y-2.6, Y, .15, "granito", None, .9, .3); floor(-X, X, Y, Y+4.4, .13, "granito", None, 1.4, .3); solid("step", None, (0, Y-2.7, .04), (22.4, .5, .12), 12)
D = [(-7.6, 1), (-2.1, 1), (3.4, 1), (8.9, 1)]; hol = lambda: [q for x, _ in D for q in ((x-.55+X, 0, x+.55+X, 2.35), (x+.95+X, .95, x+2.35+X, 2.25), (x-2.35+X, .95, x-.95+X, 2.25)) if q[0] > .1 and q[2] < 2*X-.1]
DEEP = 4.4; YB = Y + DEEP; VX0, VX1, VY = -3.4, -.8, Y + 3.2                          # the building is a real shell: back wall YB, vestibule behind the class door VX0..VX1 to VY
def blind(x0, x1, z0, z1):                                                          # a window whose shutters are closed
    frame(nm("window"), x0, x1, z0, z1, Y-.1, .07, .14, "wood_green").put(); s = new("shutter_shut"); w = (x1-x0-.14)/2
    for q in (0, 1): s.box((x0+.07+w*(q+.5), Y-.145, z0+.07), (w-.008, .03, z1-z0-.14), "wood_green"); [s.box((x0+.07+w*(q+.5), Y-.166, z0+.13+k*.105), (w-.1, .012, .05), "wood_green") for k in range(int((z1-z0-.25)/.105))]
    s.put()
for f, z in ((0, .15), (1, 3.55)):
    shut = [x+a+X for x in (-2.1,) for a in (.95, -2.35)] if f == 0 else []
    face_wall(-X, X, Y, z, 3.4, [h for h in hol() if not any(abs(h[0]-a) < .01 for a in shut)])
    if f: floor(-X-.2, X+.2, Y-2.4, Y, z, "tile_plain", "ceiling", .9, .15, False); g = O("rail"); g.box((0, Y-2.3, z), (2*X, .14, .9), "school_wall"); [g.box((-X+.5+i*1.0, Y-2.3, z+.9), (1.0, .2, .06), "concrete") for i in range(22)]; [g.box((s*(X-.07), Y-1.15, z), (.14, 2.3, .95), "school_wall") for s in (-1, 1)]; g.put()
    for x, _ in D:
        mine = f == 0 and x == -2.1
        if mine: door("class_door", x-.5, Y+.10, z, "wood_green", 1.0, swing=15)                                  # ajar, opens into the building
        else: door(nm("shut_door"), x-.5, Y-.02, z, "wood_green", 1.0); solid("d", None, (x, Y, z+1.1), (1.1, .2, 2.2))
        frame(nm("door_frame"), x-.55, x+.55, z, z+2.4, Y, .07, .3).put(); plate(3 if mine else 8+(D.index((x, 1))+f*4) % 4, x, Y-.16, z+2.5)
        for a in (.95, -2.35):
            if -X+.1 < x+a and x+a+1.4 < X-.1:
                if mine: blind(x+a, x+a+1.4, z+.95, z+2.25); continue
                frame(nm("window"), x+a, x+a+1.4, z+.95, z+2.25, Y, .07, .3, "wood_green").put(); b = new("bars"); [b.box((x+a+.15+i*.16, Y-.05, z+1.0), (.016, .016, 1.2), "rust") for i in range(8)]; b.put(); s = new("shutter_open"); [s.box((x+a+(.0 if q < 0 else 1.4)+q*.3, Y-.2, z+1.0), (.6, .03, 1.2), "wood_green") for q in (-1, 1)]; s.put()
new("dark").box((0, Y+.5, 3.55), (2*X-.3, .04, 3.4), "soot").put()                      # upstairs the rooms are dark
for s in (-1, 1): wall((s*X, Y), (s*X, YB), 0, 7.1, "school_wall", "school_wall")
wall((X, YB), (-X, YB), 0, 7.1, "school_wall", "school_wall"); floor(-X-.4, X+.4, Y-2.6, YB, 7.08, None, "ceiling", 1.4, .06, False)
def room(x0, x1, side):                                                             # an empty room, seen through its bars: light off, desks pushed together
    zone("rooms"); a, b_ = x0+.13, x1-.13; y0, y1 = Y+.14, YB-.13; floor(a, b_, y0, y1, .165, "floor_dim", None, .8, .02, False); floor(a, b_, y0, y1, 3.5, None, "ceiling_dim", .8, .02, False)
    H_ = [(h[0]-X-a, h[1], h[2]-X-a, h[3]) for h in hol() if h[0]-X > a and h[2]-X < b_]
    for p, q, h in (((b_, y1), (a, y1), ()), ((b_, y0), (b_, y1), ()), ((a, y1), (a, y0), ()), ((a, y0), (b_, y0), H_)): wall(p, q, .15, 3.36, "class_dim", None, h, th=.02, collide=False)
    bx = b_-.05 if side > 0 else a+.05; O(nm("dim_board")).box((bx, Y+2.3, 1.1), (.05, 2.6, 1.2), "wood_dim", {"left" if side > 0 else "right": ("board_dim", (0, 0, 1, 1))}).put()
    def desk(x, y, z, up=1, rz=0):
        o = O(nm("dim_desk")); o.box((0, 0, .69), (1.5, .42, .035), "wood_dim"); o.box((0, .18, .42), (1.42, .02, .27), "wood_dim"); [o.box((e*.7, 0, 0), (.05, .38, .69), "wood_dim") for e in (-1, 1)]; o.put(at(x, y, z, rz=rz) @ (Matrix() if up > 0 else at(0, 0, .725, rx=180)))
    n = int((x1-x0-1.0)//1.6); [desk(x0+1.2+k*1.6+j(.05), y1-.35, .165, 1, j(4)) for k in range(n)]; [desk(x0+1.2+k*1.6+j(.08), y1-.35, .89, -1, j(5)) for k in range(n) if k % 3 != 1]; [desk(x0+1.4+k*1.7, Y+2.2+j(.2), .165, 1, j(16)) for k in range(n) if k % 2 == 0]
    for k in range(2):
        c = O(nm("dim_chair")); [c.box((x, y, 0), (.035, .035, .44 if y < 0 else .9), "wood_dim") for x in (-.18, .18) for y in (-.18, .18)]; c.box((0, 0, .43), (.42, .42, .025), "wood_dim"); [c.box((0, .18, q), (.36, .02, .06), "wood_dim") for q in (.58, .7, .82)]; c.put(at(x0+1.0+k*(x1-x0-2.4)+j(.2), Y+1.3+j(.2), .165, rz=j(80)))
    [new("dim_paper").box((0, 0, 0), (.21, .29, .002), "class_dim").put(at(x0+.8+R.random()*(x1-x0-1.6), Y+.6+R.random()*2.6, .168, rz=j(90))) for _ in range(5)]
room(-X, -4.8, -1); room(.8, 6.15, 1); room(6.15, X, 1)
# the vestibule: what is behind the class door
zone("vestibule"); C = "class_wall"; floor(VX0, VX1, Y-.12, VY, .16, "tile_plain", None, .5, .12); floor(VX0, VX1, Y+.12, VY, 3.2, None, "ceiling", .5, .05, False)
wall((VX0, Y+.12), (VX0, VY), .15, 3.06, None, C, ua=.4); wall((VX1, VY), (VX1, Y+.12), .15, 3.06, None, C, ub=.7, ua=.2); wall((VX0, VY), (VX1, VY), .15, 3.06, None, C)
wall((VX0, Y+.14), (VX1, Y+.14), .15, 3.06, C, None, [(.75, 0, 1.85, 2.35)], th=.03, collide=False)
door("inner_door", -2.35, VY-.13, .16, "wood_green", 1.0, sticker="p_timetable"); frame("inner_frame", -2.42, -1.28, .15, 2.62, VY-.12, .07, .1).box((-1.85, VY-.12, 2.27), (1.1, .1, .06), "wood_green").put(); O("inner_light").box((-1.85, VY-.108, 2.32), (1.0, .01, .24), "c_white").put(shade=False); plate(3, -1.85, VY-.11, 2.72)
bn = O("wait_bench"); bn.box((0, 0, .40), (.36, 1.5, .04), "wood"); bn.box((.17, 0, .62), (.03, 1.5, .28), "wood"); [bn.box((0, e*.62, 0), (.32, .05, .40), "wood") for e in (-1, 1)]; bn.put(at(VX1-.32, Y+1.75, .16), col=True)
[paper("hall_paper", M, t, w, h) for M, t, w, h in ((at(VX1-.108, Y+1.2, 2.2, rz=-90, ry=2), "p_timetable", .42, .52), (at(VX1-.108, Y+1.75, 2.25, rz=-90, ry=-2), "p_rules", .42, .56), (at(VX1-.108, Y+2.3, 2.1, rz=-90, ry=3), "p_map", .5, .4), (at(VX1-.108, Y+2.78, 2.3, rz=-90), "p_news1", .36, .46), (at(VX1-.108, Y+.55, 2.1, rz=-90), "p_merit", .3, .38), (at(-1.08, VY-.108, 2.0, ry=-3), "p_news3", .28, .34), (at(VX0+.108, Y+1.3, 2.2, rz=90, ry=-2), "p_calendar", .42, .56), (at(VX0+.108, Y+2.85, 2.1, rz=90, ry=2), "p_duty", .28, .28))]
O("hall_board").box((0, -.03, 0), (1.1, .05, .8), "wood", {"front": ("notice_board", (0, 0, 1, 1))}).put(at(VX0+.105, Y+2.1, 1.25, rz=90)); cb = O("hall_shelf"); [cb.box((0, 0, q), (.62, .28, .025), "wood") for q in (.1, .42, .74)]; [cb.box((e*.3, 0, 0), (.025, .28, .78), "wood") for e in (-1, 1)]; cb.put(at(VX0+.27, VY-.5, .16, rz=90), col=True); [shoe(at(VX0+.27, VY-.66+k*.32, .285+(k % 2)*.32, rz=-90), m) for k, m in enumerate(("c_black", "c_brown"))]; stack(VX0+.27, VY-.55, .925, 5, 80); sandal(at(-2.85, VY-1.1, .162, rz=60), "c_blue")
new("broom").tube([(0, 0, 0), (0, .16, 1.35)], .012, "wood", 5).lathe([(.12, -.05), (.03, .4)], "straw", 8).put(at(-2.62, VY-.32, .2)); O("umbrella_hall").lathe([(.004, 0), (.03, .1), (.035, .4), (.012, .55), (.01, .62)], "c_blue", 7).tube([(0, 0, .6), (0, 0, .7), (.03, 0, .73), (.05, 0, .7)], .008, "wood", 5).put(at(-1.05, VY-.2, .17, ry=6)); O("hall_tube").box((0, 0, 0), (.06, 1.2, .045), "c_white").put(at(-2.1, Y+1.7, 3.10)); O("hall_glow").lathe([(.014, -.56), (.014, .56)], "c_white", 7).put(at(-2.1, Y+1.7, 3.085, rx=90), shade=False)
socket(at(VX0+.105, Y+.6, 1.3, rz=90)); cable("hall_wire", [(VX0+.12, Y+.6, 1.4), (VX0+.12, Y+.6, 3.0), (-2.1, Y+.6, 3.14), (-2.1, Y+1.1, 3.13)], "c_white"); zone("yard")
for i in range(8): x0 = -X+i*2.75; o = O(nm("arch")); o.sheet(lambda u, v: (x0+2.75*u, Y-2.2+.12, 3.4-.0-(.15+.55*abs(2*u-1)**3)*v), 8, 1, "school_wall"); o.sheet(lambda u, v: (x0+2.75*u, Y-2.2-.12, 3.4-(.15+.55*abs(2*u-1)**3)*v), 8, 1, "school_wall"); o.put()
r = O("roof"); [r.sheet(lambda u, v, q=q: (-X-.6+(2*X+1.2)*u, Y+q*(4.2 if q < 0 else 5.0)*v, 9.4-2.4*v), 20, 4, "roof_tile") for q in (-1, 1)]; r.face([(-X-.1, Y-3.6, 7.1), (-X-.1, Y+4.6, 7.1), (-X-.1, Y, 9.3)], "school_wall"); r.face([(X+.1, Y-3.6, 7.1), (X+.1, Y+4.6, 7.1), (X+.1, Y, 9.3)], "school_wall"); r.box((0, Y-2.2, 6.9), (2*X+.4, .5, .22), "concrete"); r.put()
picture("banner", at(0, Y-2.46, 5.15), "banner", 7.0, .8, edge="red_cloth"); picture("sign", at(0, Y-2.46, 6.15), "school_sign", 2.6, .85, edge="c_blue")
# ---- yard walls, gate ----
for s in (-1, 1): wall((s*15, -5), (s*15, 27), 0, 2.4, "school_wall", "school_wall"); wall((s*15, -5), (s*2.4, -5), 0, 2.2, "school_wall", "school_wall")
g = O("gate"); [g.box((s*2.2, -5, 0), (.6, .6, 3.4), "school_wall") for s in (-1, 1)]; g.box((0, -5, 3.2), (5.6, .5, .9), "school_wall", {"front": ("school_sign", (0, 0, 1, 1)), "back": ("school_sign", (0, 0, 1, 1))}); [g.box((s*2.2, -5, 4.1), (.75, .75, .12), "concrete") for s in (-1, 1)]; g.put(); [solid("g", None, (s*2.2, -5, 1.7), (.6, .6, 3.4)) for s in (-1, 1)]
for s in (-1, 1): o = O(nm("gate_leaf")); [o.box((s*(1.9-.0), -4.9+.15*i, .1), (.03, .03, 2.0), "iron_blue") for i in range(13)]; [o.box((s*1.9, -4.0, z), (.04, 1.9, .05), "iron_blue") for z in (.15, 1.1, 2.05)]; o.put()
solid("street_end", None, (0, -9.4, 1.5), (30, .3, 3)); floor(-34, 34, -22, -12, -.05, "asphalt", None, 4, .1, False); [floor(15 if s > 0 else -34, 34 if s > 0 else -15, -12, 34, -.05, "yard", None, 5, .1, False) for s in (-1, 1)]; floor(-15, 15, 27, 34, -.05, "yard", None, 5, .1, False)
# ---- the two gaps beside the building: a wall with an iron door, a wall with a ladder and a hedge ----
wall((X, Y+.6), (15, Y+.6), 0, 3.0, "school_wall", "school_wall", [(1.3, 0, 2.5, 2.1)]); wall((-15, Y+.6), (-X, Y+.6), 0, 3.0, "school_wall", "school_wall")
for s in (-1, 1): cp = new("coping"); [cp.box((s*(X+.25+k*.5), Y+.6, 3.0), (.5, .34, .07), "concrete") for k in range(8)]; cp.put()
door("side_door", 12.33, Y+.6, 0, "iron_blue", 1.14); solid("side", None, (12.9, Y+.6, 1.1), (1.3, .2, 2.2)); new("dark").box((12.9, Y+.72, 0), (1.3, .02, 2.2), "soot").put()
for q in range(9): pot_plant(-14.5+q*.32, Y+.22, 0, 1.5+j(.3))
carton(at(11.6, Y+.2, 0, rz=8), (.6, .4, .5), 7, "wood_pale", "box"); ld = new("ladder"); [ld.tube([(x, 0, 0), (x, .36, 2.7)], .025, "wood", 5) for x in (0, .42)]; [ld.tube([(0, .04+k*.04, .3+k*.3), (.42, .04+k*.04, .3+k*.3)], .016, "wood", 4) for k in range(8)]; ld.put(at(-11.65, Y+.08, 0))
# ---- neighbours looking over the wall, and the houses across the street ----
zone("around")
for x, w, h, t in ((-24, 6, 6.4, "facade"), (-17.6, 5.4, 9.5, "gallery"), (-12.0, 4.6, 6.4, "school_wall"), (-7.2, 4.2, 9.5, "facade"), (-2.6, 4.4, 6.4, "gallery"), (2.0, 4.0, 9.5, "school_wall"), (6.6, 4.4, 6.4, "facade"), (11.4, 4.6, 9.5, "gallery"), (17.2, 6, 6.4, "facade"), (24, 6, 9.5, "school_wall")): house(x, -14.6, w, 5, h, t, 180, "roof_tile" if h < 7 else "flat", True)
for s in (-1, 1):
    for y, w, h, t in ((-1.5, 6.4, 6.4, "facade"), (5.6, 6.6, 9.5, "gallery"), (12.6, 6.4, 6.4, "school_wall"), (19.6, 6.4, 9.5, "facade"), (27.0, 7, 6.4, "gallery")): h = h if s < 0 else 15.9-h; house(s*18.6, y+(1.2 if s > 0 else 0), w, 5, h, t, -90*s, "roof_tile" if h < 7 else "flat")
for x, w, h, t in ((-12.4, 6, 6.4, "gallery"), (12.6, 6, 9.5, "facade")): house(x, 30.9, w, 5, h, t, 0, "flat" if h > 7 else "roof_tile")
zone("yard")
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
bb = O("backdrop_city"); [bb.face(P, "back_city", (0, 0, 2.5, 1)) for P in ([(-34, 34, -2), (34, 34, -2), (34, 34, 18), (-34, 34, 18)], [(-34, -22, -2), (-34, 34, -2), (-34, 34, 18), (-34, -22, 18)], [(34, 34, -2), (34, -22, -2), (34, -22, 18), (34, 34, 18)], [(34, -22, -2), (-34, -22, -2), (-34, -22, 18), (34, -22, 18)])]; bb.put(shade=False)
[sag((-16, y, 6.2+.4*k), (16, y+2, 6.4+.4*k), .7) for k, y in enumerate((-6, -6.3, -6.6))]; po = O("poles"); [po.box((x, -6.4, 0), (.3, .24, 7.4), "concrete", top=.7) for x in (-9, 10)]; po.put()
[pot_plant(x, Y-2.75, 0, 1.3) for x in (-9.6, -4.1, -.2, 4.2, 9.6)]; carton(at(9.8, Y-.6, .15, rz=8), (.5, .4, .4), 7, "wood_pale", "box"); basket_ = bucket(at(-9.9, Y-.5, .15), "c_green"); new("broom").tube([(0, 0, 0), (0, .22, 1.4)], .012, "wood", 5).lathe([(.12, -.05), (.03, .4)], "straw", 8).put(at(-9.4, Y-.45, .2))
finish("school", look="school_look", keep=KP)
