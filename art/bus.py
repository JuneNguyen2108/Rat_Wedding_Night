"""Inside the last bus to Mường Khoang. Rear at y 0, driver at y 8.   Godot z = -y, so the bus drives towards -z."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
zone("bus"); W = 1.16; L = 8.0; KP = ["driver_mirror", "newspaper", "chicken_cage", "scenery_l", "scenery_r", "scenery_front", "scenery_near", "road", "steering", "bus_door", "letter_seat"]; KP += [f"hen_{i}" for i in range(4)] + [f"curtain_{i}" for i in range(12)]
floor(-W, W, 0, L, 0, "bus_floor", None, .5, .05)
CU = [0, 1.15, 2.35, 3.55, 4.75, 5.95, 7.0, L]; cu = 0
for s in (-1, 1):
    o = O(nm("side"))
    for i, (a, b) in enumerate(zip(CU, CU[1:])):
        dr = s > 0 and i == 5                                                    # the door is on the right side, just behind the driver's line
        if not dr: o.face([(s*W, a, 0), (s*W, b, 0), (s*W, b, .82), (s*W, a, .82)], "bus_panel"); o.box((s*(W-.02), (a+b)/2, .80), (.07, b-a, .05), "steel"); [o.box((s*W, y, .82), (.06, .07, .95), "bus_panel") for y in (a+.035, b-.035)]; o.box((s*W, (a+b)/2, 1.28), (.03, b-a-.1, .025), "steel"); o.box((s*(W-.0), (a+b)/2+.02, .84), (.03, .03, .92), "steel")
        o.face([(s*W, a, 1.75), (s*W, b, 1.75), (s*(W-.10), b, 2.0), (s*(W-.10), a, 2.0)], "bus_panel"); o.face([(s*(W-.10), a, 2.0), (s*(W-.10), b, 2.0), (s*.6, b, 2.14), (s*.6, a, 2.14)], "bus_panel")
        if i < 6 and not dr:
            c = O(f"curtain_{cu}"); cu += 1; w = R.uniform(.22, .5); c.sheet(lambda u, v: (s*(W-.06)+.018*math.sin(u*20), b-.06-w*u*(1+.1*v), 1.78-.92*v), 9, 4, "bus_curtain"); c.put()
    o.put()
while cu < 12: KP.remove(f"curtain_{cu}"); cu += 1
ce = O("ceiling"); [ce.face([(-.6, y, 2.14), (.6, y, 2.14), (.6, y+1, 2.14), (-.6, y+1, 2.14)], "bus_panel") for y in range(8)]; ce.put(); [new("lamp").box((0, y, 2.10), (.3, .16, .04), "c_cream").put() for y in (2.2, 5.0)]
d = O("bus_door"); d.box((W, 6.475, 0), (.05, 1.0, .9), "bus_panel"); d.box((W, 6.475, .9), (.03, 1.0, .06), "steel"); [d.box((W, 6.475+a, .0), (.05, .06, 1.8), "bus_panel") for a in (-.47, 0, .47)]; d.box((W-.03, 6.9, .95), (.05, .04, .3), "steel"); d.put(); solid("side", None, (-W, L/2, 1), (.1, L, 2)); solid("side", None, (W, L/2, 1), (.1, L, 2)); solid("rear", None, (0, 0, 1), (2.4, .1, 2)); solid("front", None, (0, 6.75, 1), (2.4, .1, 2))
# rear and front walls
o = O("ends"); o.face([(-W, 0, 0), (W, 0, 0), (W, 0, 1.0), (-W, 0, 1.0)], "bus_panel"); [o.box((x, 0, 1.0), (w, .07, .85), "bus_panel") for x, w in ((-W+.08, .16), (0, .08), (W-.08, .16))]; o.box((0, 0, 1.80), (2*W, .07, .34), "bus_panel"); o.face([(-W, L, 0), (W, L, 0), (W, L, .92), (-W, L, .92)], "bus_panel"); o.box((0, L-.2, .80), (2*W, .42, .14), "bus_panel", top=.96); [o.box((x, L, .9), (.10, .07, 1.0), "bus_panel") for x in (-W+.05, 0, W-.05)]; o.box((0, L-.02, 1.82), (2*W, .12, .32), "bus_panel"); o.put(); picture("sticker", at(.62, L-.12, 1.80), "bus_sticker", .42, .3, t=.01, edge="c_white"); picture("sticker", at(-.62, 0.05, 1.82, rz=180), "bus_sticker", .36, .26, t=.01, edge="c_white")
# driver's corner: he sits on the left
kit.ORIGIN = at(-.62, 7.15, 0); s_ = O("driver_seat"); s_.box((0, -.1, 0), (.4, .4, .38), "c_black"); s_.box((0, -.1, .38), (.48, .48, .1), "bus_seat"); s_.box((0, -.34, .46), (.48, .09, .62), "bus_seat"); s_.put(); O("steering").tube([(.22*math.cos(a*pi/7), .22*math.sin(a*pi/7), 0) for a in range(15)], .016, "c_black", 5).tube([(-.22, 0, 0), (.22, 0, 0)], .012, "c_black", 4).tube([(0, 0, 0), (0, -.22, 0)], .012, "c_black", 4).put(at(0, .42, .92, rx=35)); O("column").tube([(0, .42, .9), (0, .62, .55)], .025, "c_black", 6).put(); O("gear").tube([(.36, .2, 0), (.34, .12, .62)], .012, "steel", 5).lathe([(0, .60), (.03, .62), (.03, .66), (0, .69)], "c_red", 7, (.34, .12, 0)).put()
kit.ORIGIN = Matrix(); da = O("dash"); [da.disc((-.78+k*.14, L-.425, .87), .05, "p_watch", (0, 0, 1, 1), 10) for k in range(4)]; da.box((.1, L-.3, .94), (.2, .12, .04), "c_yellow"); da.box((.1, L-.3, .98), (.08, .06, .14), "c_red"); da.tube([(.1, L-.3, 1.12), (.11, L-.3, 1.2)], .003, "c_red", 3); da.put(); O("fringe").sheet(lambda u, v: (-W+.1+2*(W-.1)*u, L-.09, 1.84-(.10+.05*(int(u*28) % 2))*v), 56, 1, "red_cloth").put(shade=False); [O(nm("charm")).tube([(x, L-.12, 1.84), (x, L-.12, 1.62)], .003, "c_red", 3).lathe([(0, 1.52), (.03, 1.57), (0, 1.62)], "c_yellow", 6, (x, L-.12, 0)).put() for x in (.18, .3)]
m = O("driver_mirror"); m.box((0, 0, 0), (.86, .012, .26), "steel"); m.put(at(0, L-.42, 1.83, rx=9.7, rz=-6.3) @ at(0, 0, -.13), shade=False); new("mirror_back").box((0, .02, -.015), (.90, .02, .29), "c_black").put(at(0, L-.42, 1.83, rx=9.7, rz=-6.3) @ at(0, 0, -.13)); O("mirror_arm").tube([(0, L-.40, 1.95), (0, L-.3, 2.12)], .012, "c_black", 4).put()
# seats
def seat(x, y, k=0):
    o = O(nm("seat")); o.box((x, y, .0), (.38, .30, .32), "c_black", top=.8); o.box((x, y, .32), (.44, .44, .11), "bus_seat"); o.box((x, y-.24, .38), (.44, .09, .66), "bus_seat"); o.box((x, y-.24, 1.03), (.30, .08, .15), "c_cream"); o.tube([(x-.2, y-.295, .98), (x-.2, y-.32, 1.03), (x+.2, y-.32, 1.03), (x+.2, y-.295, .98)], .012, "steel", 4); o.put()
ROW = [1.62+.78*k for k in range(7)]
for k, y in enumerate(ROW):
    for x in (-.90, -.45, .45, .90):
        if k == 6 and x > 0: continue
        seat(x, y)
    solid("seats", None, (-.71, y-.05, .5), (.90, .55, 1.0)); solid("seats", None, (.71, y-.05, .5), (.90, .55, 1.0)) if k < 6 else None
o = O("last_bench"); o.box((0, .44, 0), (2.2, .44, .34), "c_black"); o.box((0, .44, .34), (2.24, .48, .11), "bus_seat"); o.box((0, .16, .42), (2.24, .1, .66), "bus_seat"); o.put(); solid("bench", None, (0, .35, .3), (2.3, .5, .6))
O("newspaper").box((0, 0, 0), (.24, .30, .012), "p_news1", {"top": ("p_torn", (0, .45, .8, 1))}).put(at(-.45, ROW[4], .435, rz=12)); O("letter_seat").box((0, 0, 0), (.1, .1, .01), "c_cream").put(at(-.2, .5, .46))
# racks, luggage, clutter
for s in (-1, 1):
    r = O(nm("rack")); [r.tube([(s*(W-.12-q*.12), .3, 1.70+q*.0), (s*(W-.12-q*.12), 6.0, 1.70)], .009, "steel", 4) for q in range(4)]; [r.tube([(s*(W-.05), y, 1.66), (s*(W-.50), y, 1.70), (s*(W-.50), y, 1.95)], .010, "steel", 4) for y in (.4, 2.0, 3.6, 5.2)]; r.put()
    y = .6
    while y < 5.6: w = R.uniform(.32, .6); O(nm("luggage")).box((s*(W-.32), y+w/2, 1.71), (.34, w-.05, R.uniform(.16, .27)), R.choice(["blanket_army", "c_brown", "c_blue", "c_red", "mat_sedge", "wood_pale", "blanket_flower", "c_green"]), top=R.uniform(.82, .97)).put(); y += w + R.choice((0, 0, .1, .3))
hr = O("handrail"); [hr.tube([(s*.24, .8, 2.06), (s*.24, 6.6, 2.06)], .012, "steel", 5) for s in (-1, 1)]; [hr.tube([(s*.24, y, 2.06), (s*.24, y, 2.14)], .01, "steel", 4) for s in (-1, 1) for y in (1, 3.6, 6.4)]; hr.put(); [O(nm("strap")).sheet(lambda u, v: (s*.24+.025*(u-.5), y, 2.05-.2*v), 1, 2, "c_brown").put() for s in (-1, 1) for y in (2.0, 3.0, 4.4, 5.6)]
cg = O("chicken_cage"); w, dp, h = .52, .42, .40; [cg.tube([(-w/2+w*k/9, y, 0), (-w/2+w*k/9, y, h)], .006, "c_yellow", 3) for k in range(10) for y in (-dp/2, dp/2)]; [cg.tube([(x, -dp/2+dp*k/7, 0), (x, -dp/2+dp*k/7, h)], .006, "c_yellow", 3) for k in range(8) for x in (-w/2, w/2)]; [cg.tube([(-w/2, -dp/2, z), (w/2, -dp/2, z), (w/2, dp/2, z), (-w/2, dp/2, z), (-w/2, -dp/2, z)], .009, "wood_pale", 4) for z in (0, .2, h)]; [cg.tube([(-w/2+w*k/9, -dp/2, h), (-w/2+w*k/9, dp/2, h)], .006, "c_yellow", 3) for k in range(10)]; cg.box((0, 0, 0), (w, dp, .012), "straw"); cg.put(at(.90, .47, .46), shade=False)
for i, (x, y, rz, m) in enumerate(((-.14, -.07, 20, "c_orange"), (.03, .08, -30, "c_brown"), (.15, -.05, 80, "c_cream"), (-.06, .10, 160, "c_orange"))):
    h_ = O(f"hen_{i}"); h_.lathe([(.0, .01), (.06, .04), (.075, .09), (.05, .15), (0, .17)], m, 8); h_.lathe([(.03, .13), (.026, .20), (.022, .235), (0, .25)], m, 7, (0, -.05, 0)); h_.box((0, -.085, .205), (.012, .03, .012), "c_yellow"); h_.box((0, -.05, .24), (.008, .04, .03), "c_red"); [h_.box((s*.021, -.062, .215), (.006, .01, .01), "c_black") for s in (-1, 1)]; h_.face([(-.03, .05, .10), (.03, .05, .10), (.03, .12, .19), (-.03, .12, .19)], m); h_.put(at(.90+x, .47+y, .47, rz=rz))
for x, y, m in ((-.2, 2.6, "c_red"), (.18, 4.4, "c_blue"), (-.15, 5.5, "c_white"), (.2, 1.3, "c_brown")): new("litter").box((0, 0, 0), (.09, .07, .006), m).put(at(x, y, .003, rz=j(90))); 
O("sack").lathe([(.17, 0), (.22, .16), (.18, .36), (.07, .44), (.1, .5)], "c_cream", 9).put(at(.62, 5.95, 0)); carton(at(.9, 6.0-.05, 0, rz=8), (.36, .3, .32), 7, "wood_pale", "box"); bottle(at(-.2, 3.3, 0, rx=90, rz=30), "glass", "c_blue"); sandal(at(.38, 3.9, .0, rz=20), "c_blue")
# outside: strips that slide past
zone("out"); O("scenery_l").face([(-9, 40, -2.6), (-9, -32, -2.6), (-9, -32, 8), (-9, 40, 8)], "scene_city", (0, 0, 2, 1)).put(shade=False); O("scenery_r").face([(9, -32, -2.6), (9, 40, -2.6), (9, 40, 8), (9, -32, 8)], "scene_city", (0, 0, 2, 1)).put(shade=False); fr = O("scenery_front"); fr.face([(-14, 26, -3.5), (14, 26, -3.5), (14, 26, 7), (-14, 26, 7)], "scene_hills", (0, 0, .6, 1)); fr.face([(14, -20, -3.5), (-14, -20, -3.5), (-14, -20, 7), (14, -20, 7)], "scene_hills", (0, 0, .6, 1)); fr.put(shade=False)
r = O("road"); [r.face([(x0, -20, -.9), (x1, -20, -.9), (x1, 26, -.9), (x0, 26, -.9)], m, (0, 0, 1 if m == "asphalt" else 3, 12)) for x0, x1, m in ((-3, 3, "asphalt"), (-9, -3, "yard"), (3, 9, "yard"))]; r.put(shade=False)
n_ = O("scenery_near"); [n_.box((s*(3.6+(i % 3)*.5), -18+i*2.9, -.9), (.10, .10, 5.5), "bark").face([(s*(3.6+(i % 3)*.5), -18+i*2.9-1.6, 1.4), (s*(3.6+(i % 3)*.5), -18+i*2.9+1.6, 1.4), (s*(3.6+(i % 3)*.5), -18+i*2.9+1.6, 4.6), (s*(3.6+(i % 3)*.5), -18+i*2.9-1.6, 4.6)], "leaves", (0, 0, 1, 1)) for i in range(16) for s in (-1, 1)]; n_.put(shade=False)
finish("bus", look="bus_look", keep=KP)
