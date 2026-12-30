"""Room 204 of the class building: 7 x 9 m, board at y 9.   Godot z = -y."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
zone("class"); H = 3.4; X = 3.6; Y0, Y1 = -1.2, 9.0; C = "class_wall"; KP = ["lesson_print", "class_fan_0", "class_fan_1", "chalk_piece", "chalk_board", "class_exit"]
floor(-X, X, Y0, Y1, 0, "tile_plain", None, .6, .1); floor(-X, X, Y0, Y1, H+.1, None, "ceiling", .7, .1, False)
WIN = [(1.0, .9, 2.6, 2.5), (3.6, .9, 5.2, 2.5), (6.2, .9, 7.8, 2.5)]
wall((-X, Y0), (-X, Y1), 0, H, C, C, WIN); wall((X, Y1), (X, Y0), 0, H, C, C, [(.75, 0, 1.75, 2.3), (2.6, 1.2, 4.2, 2.4), (6.0, 1.2, 7.6, 2.4)]); wall((-X, Y1), (X, Y1), 0, H, C, C); wall((X, Y0), (-X, Y0), 0, H, C, C)
for s0, z0, s1, z1 in WIN:                                                        # left windows: yard, sun, bars, shutters folded back
    y0, y1 = Y0+s0, Y0+s1; f = O(nm("window_frame")); [f.box((-X, y, z0), (.24, .07, z1-z0), "wood_green") for y in (y0+.03, (y0+y1)/2, y1-.03)]; [f.box((-X, (y0+y1)/2, z), (.24, y1-y0, .07), "wood_green") for z in (z0-.03, z1-.04)]; f.put(); b = new("bars"); [b.box((-X-.03, y0+.1+i*.13, z0), (.014, .014, z1-z0), "rust") for i in range(12)]; b.put()
    for y, q in ((y0-.38, 1), (y1+.38, -1)): s = new("shutter"); s.box((-X-.16, y, z0), (.04, .78, z1-z0), "wood_green"); s.put()
    o = new("curtain"); o.sheet(lambda u, v: (-X+.14+.03*math.sin(u*22), y0-.12+.42*u, z1+.12-(z1-z0+.2)*v), 10, 4, "curtain"); o.tube([(-X+.13, y0-.2, z1+.13), (-X+.13, y1+.2, z1+.13)], .01, "steel", 4); o.put()
for s0, z0, s1, z1 in ((2.6, 1.2, 4.2, 2.4), (6.0, 1.2, 7.6, 2.4)): y0, y1 = Y1-s1, Y1-s0; f = O(nm("window_frame")); [f.box((X, y, z0), (.24, .07, z1-z0), "wood_green") for y in (y0+.03, (y0+y1)/2, y1-.03)]; [f.box((X, (y0+y1)/2, z), (.24, y1-y0, .07), "wood_green") for z in (z0-.03, z1-.04)]; f.put(); b = new("bars"); [b.box((X, y0+.1+i*.13, z0), (.014, .014, z1-z0), "rust") for i in range(12)]; b.put()
door("class_exit", X-.02, Y1-1.72, 0, "wood_green", .95, rz=90); solid("exit", None, (X, Y1-1.25, 1.1), (.2, 1.0, 2.2)); frame("door_frame", 0, 1.0, 0, 2.3, 0, .07, .24).put(at(X, Y1-1.75, 0, rz=90))
# front: platform, board, chart, banner
O("platform").box((-.0, Y1-.75, 0), (6.6, 1.5, .16), "wood").put(); solid("platform", None, (0, Y1-.75, .08), (6.6, 1.5, .16))
O("chalk_board").box((.5, Y1-.13, .95), (4.2, .05, 1.35), "wood", {"front": ("school_board", (0, 0, 1, 1))}).put(); t = O("board_tray"); t.box((.5, Y1-.18, .90), (4.2, .10, .04), "wood"); t.put(); O("chalk_piece").box((0, 0, 0), (.05, .012, .012), "c_white").put(at(1.3, Y1-.2, .942, rz=20)); [new("chalk").box((0, 0, 0), (.04, .011, .011), R.choice(["c_white", "c_yellow", "c_pink"])).put(at(x, Y1-.2, .942, rz=j(40))) for x in (.2, .32, 1.9, 2.05)]; new("duster").box((0, 0, 0), (.14, .06, .05), "wood", {"bottom": ("c_grey", None)}).put(at(-.9, Y1-.2, .94))
O("lesson_print").box((-2.6, Y1-.13, 1.18), (1.62, .006, 1.215), "c_cream", {"front": ("print", (0, 0, 1, 1))}).put(shade=False)      # a school chart: she pulls it down out of its case
r = O("chart_case"); r.box((-2.6, Y1-.13, 2.40), (1.74, .07, .07), "wood"); [r.box((-2.6+e*.8, Y1-.12, 2.47), (.02, .02, .14), "steel") for e in (-1, 1)]; r.put(); [paper("wall_"+n, at(x, Y1-.104, z, rz=j(2)), t, w, h) for n, x, z, t, w, h in (("roster", -3.15, 1.95, "p_timetable", .42, .52), ("praise", -2.62, 1.98, "p_merit", .40, .50), ("clipping", -2.08, 1.92, "p_news2", .44, .54), ("duty", -2.85, 1.42, "p_duty", .30, .40))]
picture("banner", at(.4, Y1-.11, 2.62), "banner", 4.4, .5, edge="red_cloth"); O("flag_small").box((2.95, Y1-.1, 2.55), (.62, .02, .44), "c_red", {"front": ("flag", (0, 0, 1, 1))}).put(); O("class_clock").disc((3.2, Y1-.115, 2.35), .001, "c_white", (0, 0, 1, 1)).put()
# teacher's table
kit.ORIGIN = at(2.3, Y1-1.05, .16); table("teacher_table", 0, 0, 1.3, .62, .76, "wood"); O("table_cloth").sheet(lambda u, v: (-.66+1.32*u, -.325-.015*math.sin(u*30), .765-.5*v), 14, 2, "blanket_green").put(); O("vase").lathe([(.04, 0), (.06, .08), (.03, .16), (.045, .2)], "c_teal", 8).put(at(.45, .1, .76)); fl = O("flowers"); [fl.tube([(.45, .1, .94), (.45+.09*math.cos(a), .1+.09*math.sin(a), 1.14+.03*math.sin(a*3))], .004, "c_green", 3).lathe([(.0, 0), (.035, .03), (.0, .05)], R.choice(["c_red", "c_yellow", "c_pink"]), 6, (.45+.09*math.cos(a), .1+.09*math.sin(a), 1.12+.03*math.sin(a*3))) for a in (0, 1.2, 2.5, 3.8, 5.1)]; fl.put(shade=False); stack(-.45, .05, .76, 5, 12); O("roll_book").box((0, 0, 0), (.24, .32, .015), "c_blue", {"top": ("p_duty", (0, 0, 1, 1))}).put(at(-.02, -.05, .762, rz=-8)); cup(at(.2, .15, .76), "c_teal"); cup(at(.25, -.12, .76)); kit.ORIGIN = Matrix(); chair(at(2.3, Y1-.45, .16, rz=0))
[j(9) for _ in range(3)]      # keeps the dice of everything below as they were
# desks: bench and desk in one frame, two rows of five
def desk(x, y, k):
    o = O(nm("desk")); o.box((0, 0, .70), (1.7, .42, .035), "desk_top"); o.box((0, .18, .42), (1.62, .02, .28), "wood"); o.box((0, .02, .52), (1.62, .36, .015), "wood"); o.box((0, -.62, .42), (1.7, .30, .035), "desk_top"); [o.box((s*.78, -.05, 0), (.05, .40, .70), "wood") for s in (-1, 1)]; [o.box((s*.78, -.62, 0), (.05, .26, .42), "wood") for s in (-1, 1)]; [o.box((s*.78, -.35, .1), (.04, .4, .05), "wood") for s in (-1, 1)]; o.put(at(x, y, 0, rz=j(1.2))); solid("desk", None, (x, y, .36), (1.7, .46, .72)); solid("bench", None, (x, y-.62, .21), (1.7, .3, .42))
    for q in range(3):
        if R.random() < .62: xx = x-.55+q*.55+j(.06); b_ = (at(xx, y+j(.05), .737, rz=j(14)), R.randrange(8)); (x > 0 and k == 2 and q < 2) or book(*b_)      # his own place is kept free for the textbook
        if R.random() < .3: bottle(at(x-.6+q*.6, y+.12, .735), "glass", "c_blue")
        if R.random() < .4: new("pen").box((0, 0, 0), (.14, .008, .008), R.choice(["c_blue", "c_red", "c_black"])).put(at(x-.5+q*.5, y-.12, .737, rz=j(50)))
        if R.random() < .4: carton(at(x-.5+q*.5, y+.02, .54, rz=j(10)), (.24, .2, .1), R.randrange(8), "c_brown", "schoolbag")
for k in range(5): desk(-1.75, .55+k*1.15 if k < 4 else 4.75, k) if k < 4 else None; desk(1.55, .55+k*1.2, k)
for k, y in enumerate((1.7, 5.4)):
    o = O(f"class_fan_{k}"); o.lathe([(.12, -.03), (.13, .05), (.05, .10)], "c_cream", 10); [o.box((.36*math.cos(a)*1.0, .36*math.sin(a), 0), (.02, .02, .008), "c_cream") for a in (0, 2.09, 4.19)]
    for a in (0, 2.094, 4.189): c, s = math.cos(a), math.sin(a); o.face([(.1*c-.05*s, .1*s+.05*c, .0), (.1*c+.05*s, .1*s-.05*c, .02), (.62*c+.07*s, .62*s-.07*c, .02), (.62*c-.07*s, .62*s+.07*c, .0)], "c_cream")
    o.put(at(0, y, H-.62)); O(nm("fan_rod")).tube([(0, y, H-.52), (0, y, H)], .014, "c_cream", 5).put()
for y in (.4, 3.4, 6.6): new("tube").box((0, 0, 0), (1.2, .07, .06), "c_white").put(at(1.7, y, H-.08)); new("tube").box((0, 0, 0), (1.2, .07, .06), "c_white").put(at(-1.7, y, H-.08))
for side, s, z, t, w, h in (("r", 4.6, 2.2, "p_map", .8, 1.0), ("r", 0.2, 2.1, "p_news2", .5, .6), ("r", .95, 2.05, "p_merit", .36, .45), ("b", -2.2, 2.3, "p_board", 1.5, 1.0), ("b", .2, 2.3, "print", 1.2, .9), ("b", 2.2, 2.2, "p_timetable", .42, .52)):
    M = at(X-.104, s, z, rz=-90) if side == "r" else at(s, Y0+.104, z, rz=180); paper("wall_"+t, M, t, w, h)
O("cupboard").box((0, 0, 0), (1.1, .42, 1.8), "wood").box((-.27, -.215, .1), (.5, .015, 1.6), "wood_dark").box((.27, -.215, .1), (.5, .015, 1.6), "wood_dark").put(at(-2.9, Y0+.34, 0, rz=180), col=True); stack(-3.1, Y0+.35, 1.8, 6); stack(-2.6, Y0+.35, 1.8, 3); O("globe").lathe([(.09, 0), (.02, .03), (.02, .08), (.11, .16), (.14, .24), (.11, .32), (0, .37)], ["wood", "wood", "wood", "c_blue", "c_blue", "c_blue"], 10).put(at(-2.35, Y0+.34, 1.8)); new("broom").tube([(0, 0, 0), (0, .22, 1.4)], .012, "wood", 5).lathe([(.12, -.05), (.03, .4)], "straw", 8).put(at(3.3, Y0+.3, .1)); bucket(at(3.0, Y0+.35, 0), "c_red"); [paper("floor_paper", at(j(2.8), R.uniform(0, 7), .005, rx=-90, rz=j(180)), "pages", .15, .2, 0) for _ in range(5)]
# yard outside the windows, corridor outside the door
zone("out"); XC = X+2.4; GR = -3.6
[tree(-8.5, y, GR, 7.6, 1.2, "flame_leaves", 22, "flame_flowers") for y in (2.2, 7.4)]; floor(-26, -X-.1, -20, 30, GR, "yard", None, 4, .1, False); floor(XC, 28, -20, 30, GR, "yard", None, 4, .1, False)
wall((-13.2, -20), (-13.2, 30), GR, 2.6, "school_wall", "school_wall", collide=False); [house(-18.6, y, w, 5, h, t, 90, "roof_tile" if h < 7 else "flat", z0=GR) for y, w, h, t in ((-12.5, 6.4, 6.4, "gallery"), (-5.6, 6.6, 9.5, "facade"), (1.2, 6.2, 6.4, "gallery"), (7.8, 6.4, 9.5, "facade"), (14.6, 6.4, 6.4, "facade"), (21.6, 6.6, 9.5, "gallery"))]
for i in range(6): bicycle(at(-12.3, -1+i*.7, GR, rz=88+j(8)), R.choice(["iron_blue", "rust", "c_black"]))
bn = O("yard_bench"); bn.box((0, 0, .4), (.4, 1.6, .08), "concrete"); [bn.box((0, e*.6, 0), (.34, .14, .4), "concrete") for e in (-1, 1)]; bn.put(at(-6.6, 4.8, GR))
bb = O("backdrop_city"); [bb.face(P, "back_city", (0, 0, 2.2, 1)) for P in ([(-26, -20, -6), (-26, 30, -6), (-26, 30, 13), (-26, -20, 13)], [(28, 30, -6), (28, -20, -6), (28, -20, 13), (28, 30, 13)], [(-26, 30, -6), (28, 30, -6), (28, 30, 13), (-26, 30, 13)], [(28, -20, -6), (-26, -20, -6), (-26, -20, 13), (28, -20, 13)])]; bb.put(shade=False)
# the corridor: floor, ceiling, parapet, pillars, closed ends; over the parapet the other wing of the school
floor(X+.1, XC+.1, Y0-1, Y1+1, 0, "tile_plain", None, .7, .1); floor(X, XC+.35, Y0-1, Y1+1, 3.3, None, "ceiling", .8, .1, False); wall((XC, Y0-1), (XC, Y1+1), 0, 1.0, "school_wall", "school_wall")
[wall((X, a), (X, b), 0, 3.3, "school_wall", "school_wall", collide=False) for a, b in ((Y0-1, Y0), (Y1, Y1+1))]; [wall((X, y), (XC+.1, y), 0, 3.3, "school_wall", "school_wall", collide=False) for y in (Y0-1, Y1+1)]
[O(nm("pillar")).box((XC, y, 0), (.3, .3, 3.3), "concrete").put() for y in (-2.0, .9, 3.8, 6.7, 9.6)]; rl = O("parapet_top"); [rl.box((XC, Y0-1+.5+k, 1.0), (.3, 1.0, .06), "concrete") for k in range(12)]; rl.put()
door("corridor_door", X+1.75, Y1+.87, 0, "wood_green", 1.0, rz=180); frame("corridor_frame", X+.7, X+1.8, 0, 2.35, Y1+.86, .07, .12).put(); plate(5, X+1.25, Y1+.86, 2.5); door("corridor_door_2", X+.75, Y0-.87, 0, "wood_green", 1.0); frame("corridor_frame_2", X+.7, X+1.8, 0, 2.35, Y0-.86, .07, .12).put()
for y in (1.6, 5.3, 8.1): pot_plant(XC, y, 1.06, .7)
bn = O("corridor_bench"); bn.box((0, 0, .42), (.34, 1.5, .04), "wood"); [bn.box((0, e*.6, 0), (.3, .05, .42), "wood") for e in (-1, 1)]; bn.put(at(XC-.42, 3.0, 0)); bucket(at(XC-.4, 5.4, 0), "c_blue"); O("corridor_tube").box((0, 0, 0), (.06, 1.2, .05), "c_white").put(at(X+1.2, 4.0, 3.2))
for k, y in enumerate((-13, -2.4, 8.2, 18.8, 29.4)): house(17.6, y, 10.4, 5, 7.0, "facade", -90, "roof_tile", z0=GR)
[tree(11.2, y, GR, 7.2, 1.2, "flame_leaves", 20, "flame_flowers") for y in (-1.6, 5.2, 12.4)]
finish("classroom", look="class_look", keep=KP)
