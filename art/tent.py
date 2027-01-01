"""The wedding tent without people: Chapter 2 (docs/2027-01-01-chapter2-design.md).   blender -b -P art/tent.py
He comes from y -9 (Godot z 9) to the gate at y -1.6; the tent is y 0 .. 21.2, x -4.5 .. 4.5; behind its back wall a way of cloth runs to y 48. Godot z = -y."""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
kit.SIZE.update({"red_cloth": .9, "chicken_skin": .3, "xoi": .2, "yard_earth": 2.6, "swept_earth": 2.6, "back_red": 1, "back_feast": 1})
KEEPERS = []; W = 4.5; L = 21.2; EA = 2.35; RI = 3.55; A = (0, 0, 1, 1)
def k_(n): KEEPERS.append(n); return O(n)
def T3(b): return O(nm(b))
def u_(a, b): return R.uniform(a, b)
def dusk(x, y, z): k = .55+.45*(.5+.26*math.sin(x*.9+2*math.sin(y*.7))+.24*math.sin(y*1.1+1.5*math.sin(x*.6+1))); return k, k, k*.96
kit.TONE.update({"earth": dusk, "yard": dusk})
def fold(o, p, q, z0, z1, mat="red_cloth", n=None, deep=.05, uv=None, sag=.0):          # a hanging cloth between two points of the ground
    p, q = Vector(p), Vector(q); d = q-p; ln = d.length; nn = Vector((-d.y, d.x))/ln; n = n or max(4, int(ln*4)); ph = u_(0, 6)
    return o.sheet(lambda u, v: ((p+d*u+nn*deep*math.sin(u*ln*5.5+ph)*(1.1-.6*v)).x, (p+d*u+nn*deep*math.sin(u*ln*5.5+ph)*(1.1-.6*v)).y, z0+(z1-z0)*v-sag*math.sin(u*pi)*v), n, 3, mat, uv)
# ---------- the yard, the gate, the tent from outside ----------
zone("outside")
g = O("yard_ground"); g.sheet(lambda u, v: (-16+32*u, -14+15.2*v, .012*math.sin(u*40)*math.sin(v*17)), 26, 13, "yard_earth"); g.put(); solid("ground", None, (0, 18, -.1), (40, 72, .2))
for k in range(26): T3("broken_brick").box((u_(-3.4, 3.4), u_(-9, -.6), -.045), (u_(.12, .26), u_(.10, .18), .06), "laterite" if k % 2 else "da_ong").put()
for s in (-1, 1):                                                                       # low walls of the yard, the pillars at its mouth, dark trees
    o = O(nm("yard_wall")); o.box((s*6.2, -5.2, 0), (.26, 9.2, 1.05), "village_wall", top=.98); o.box((s*6.2, -5.2, 1.05), (.36, 9.3, .07), "ngoi"); o.put()
    o = O(nm("pillar")); o.box((s*1.75, -9.7, 0), (.42, .42, 2.3), "village_wall"); o.box((s*1.75, -9.7, 2.3), (.56, .56, .10), "laterite"); o.lathe([(.16, 0), (.20, .16), (.10, .34), (.0, .44)], "terracotta", 8, (s*1.75, -9.7, 2.4)); o.put(); solid("wall_side", None, (s*3.9, -9.8, 1.2), (4.1, .4, 2.4)); solid("wall_side", None, (s*4.4, -5, 1.2), (.3, 10, 2.4))
    for k in range(3): T3("bush").sheet(lambda u, v: (s*(7.4+k*.9)+(u-.5)*3.0, -8+k*2.6, 3.4*v), 1, 1, "tree_far", A).put(shade=False)
    o = O(nm("bench_stack")); [o.box((s*4.0, -2.6, .02+.34*q), (.42, .42, .05), "c_red") for q in range(3)]; [o.box((s*4.0+a*.17, -2.6+b*.17, 0), (.04, .04, .70), "c_red") for a in (-1, 1) for b in (-1, 1)]; o.put()
o = O("dinh_roof"); o.sheet(lambda u, v: (-9+18*u, 27.0+3*v, 4.6+3.2*v+1.1*abs(u-.5)**2*4*(1-v)), 12, 4, "ngoi"); o.put(shade=False)                                    # the communal house behind, only a roof against the sky
f = O("feast_front")                                                                    # the wall he sees while he walks up: they sit behind it
f.face([(-W-.35, -.03, 0), (-1.0, -.03, 0), (-1.0, -.03, EA), (-W-.35, -.03, EA)], "back_feast", (0, 0, .66, 1)); f.face([(1.0, -.03, 0), (W+.35, -.03, 0), (W+.35, -.03, EA), (1.0, -.03, EA)], "back_feast", (.34, 0, 1, 1)); f.face([(-W-.35, -.03, EA), (W+.35, -.03, EA), (0, -.03, RI+.05)], "back_red", [(0, .2), (1, .2), (.5, 1)]); f.face([(-1.0, -.03, 1.98), (1.0, -.03, 1.98), (1.0, -.03, EA), (-1.0, -.03, EA)], "back_red", (.4, .6, .6, .9))
for s in (-1, 1): f.face([(s*(W+.35), 0, 0), (s*(W+.35), L, 0), (s*(W+.35), L, EA), (s*(W+.35), 0, EA)], "back_feast", (0, 0, 3, 1)); f.sheet(lambda u, v, s=s: (s*(W+.6)*(1-v), L*u, EA-.10+(RI+.12-EA)*v), 10, 2, "back_red", (0, .2, 3, .9))
f.put(shade=False); KEEPERS.append("feast_front")
def frond(o, a, b, w=.34, n=9, lean=.0):                                                 # one leaf of a coconut palm bent along a pole
    a, b = Vector(a), Vector(b); d = b-a
    for k in range(n):
        t = (k+.5)/n; p = a+d*t
        for s in (-1, 1): e = Vector((d.normalized().z*s*w, -.05-u_(0, .12), -d.normalized().x*s*w)); q = p+e*(1-.45*t)-Vector((0, 0, .10+u_(0, .08))); o.face([p+Vector((0, 0, .035)), p-Vector((0, 0, .035)), q-Vector((0, 0, .02)), q+Vector((0, 0, .012))], "dua", (0, 0, 1, 1))
g = O("arch"); GY = -1.7                                                                 # welcome gate of coconut leaves
[g.tube([(s*1.28, GY, 0), (s*1.28, GY, 2.35), (s*.75, GY, 2.82), (0, GY, 3.0)], .045, "bamboo_stem", 7) for s in (-1, 1)]; g.tube([(-1.28, GY, 2.32), (1.28, GY, 2.32)], .035, "bamboo_stem", 6)
for s in (-1, 1): [frond(g, (s*1.28, GY-.03, z), (s*1.28, GY-.03, z+.85)) for z in (.05, .75, 1.45)]; frond(g, (s*1.28, GY-.03, 2.3), (s*.4, GY-.03, 2.95)); frond(g, (s*.9, GY-.03, 2.75), (0, GY-.03, 3.05)); solid("arch", None, (s*1.30, GY, 1.2), (.24, .24, 2.4))
g.put(); O("arch_board").box((0, GY-.06, 2.36), (1.16, .02, .54), "c_red", {"front": ("p_nghenh_wet", A)}).put(shade=False); [T3("paper_flower").lathe([(0, 0), (.06, .02), (.075, .06), (.03, .05)], "c_pink" if q % 2 else "c_yellow", 7).put(at(x, GY-.10, z, rx=90)) for q, (x, z) in enumerate(((-1.28, 2.42), (1.28, 2.42), (-.78, 2.92), (.78, 2.92), (0, 3.08), (-1.3, 1.5), (1.3, 1.5)))]
for s in (-1, 1):                                                                       # two red parasols, upside down on their poles
    o = O(nm("parasol")); o.tube([(0, 0, 0), (0, 0, 2.1)], .022, "bamboo_stem", 6); o.sheet(lambda u, v: (.62*math.cos(u*2*pi)*v, .62*math.sin(u*2*pi)*v, 1.55+.36*v*v), 14, 3, "red_cloth"); o.sheet(lambda u, v: (.62*math.cos(u*2*pi), .62*math.sin(u*2*pi), 1.91+.13*v), 28, 1, "c_yellow"); o.put(at(s*2.15, GY-.1, 0)); solid("parasol", None, (s*2.15, GY-.1, 1), (.2, .2, 2))
[solid("tent_front", None, (s*2.8, 0, 1.2), (3.6, .16, 2.4)) for s in (-1, 1)]
# ---------- inside ----------
zone("tent")
O("earth_floor").sheet(lambda u, v: (-W-.4+(2*W+.8)*u, L*v, .006*math.sin(u*31)*math.sin(v*43)), 16, 34, "swept_earth").put()
wl = O("cloth_walls")
for s in (-1, 1): [fold(wl, (s*W, a), (s*W, a+L/7), 0, EA, deep=.06) for a in [L/7*q for q in range(7)]]
fold(wl, (-W, .06), (-.95, .06), 0, EA); fold(wl, (.95, .06), (W, .06), 0, EA); fold(wl, (-W, L), (2.55, L), 0, EA); fold(wl, (3.75, L), (W, L), 0, EA); fold(wl, (2.55, L), (3.75, L), 2.0, EA); wl.put()
[solid("side", None, (s*(W+.02), L/2, 1.2), (.2, L, 2.4)) for s in (-1, 1)]; solid("back", None, ((-W+2.6)/2, L+.05, 1.2), (W+2.6, .2, 2.4)); solid("back", None, ((3.7+W)/2, L+.05, 1.2), (W-3.7, .2, 2.4))
rf = O("cloth_roof")
for k in range(7):
    a, b = L/7*k, L/7*(k+1)
    for s in (-1, 1): rf.sheet(lambda u, v, s=s: (s*W*(1-v), a+(b-a)*u, EA+(RI-EA)*v-.20*math.sin(u*pi)*(.4+.6*math.sin(v*pi))), 6, 5, "red_cloth")
[rf.face([(-W, y, EA-.02), (W, y, EA-.02), (0, y, RI+.02)], "red_cloth") for y in (.05, L-.01)]; rf.put()
for k in range(8):                                                                      # bamboo frame, with what people hang on it
    y = min(L-.1, max(.12, L/7*k))
    for s in (-1, 1): T3("pole").tube([(s*(W-.13), y, 0), (s*(W-.13), y, EA)], .042, "bamboo_stem", 7).tube([(s*(W-.13), y, EA-.05), (0, y, RI-.10)], .032, "bamboo_stem", 6).put()
    T3("tie").tube([(-W+.13, y, EA-.06), (W-.13, y, EA-.06)], .034, "bamboo_stem", 6).put()
    if 0 < k < 7:
        ch = T3("paper_chain"); n = 15
        for q in range(n): x = -W+.4+(2*W-.8)*(q+.5)/n; ch.face([(x-.09, y, EA-.16-.34*math.sin((q+.5)/n*pi)), (x+.09, y, EA-.16-.34*math.sin((q+.5)/n*pi)), (x, y, EA-.36-.34*math.sin((q+.5)/n*pi))], ("c_pink", "c_yellow", "c_white", "c_red")[q % 4])
        ch.put(shade=False)
def storm(x, y, z): o = T3("storm_lantern"); o.lathe([(.07, 0), (.08, .05), (.045, .07)], "c_teal", 9); o.lathe([(.045, .07), (.065, .13), (.04, .20)], "glass", 9, caps=False); o.lathe([(.05, .20), (.04, .26), (.0, .28)], "c_teal", 9); [o.tube([(e*.075, 0, .05), (e*.085, 0, .16), (e*.05, 0, .25)], .005, "steel", 4) for e in (-1, 1)]; o.tube([(0, 0, .28), (0, 0, .5)], .004, "steel", 3); o.face([(-.014, 0, .08), (.014, 0, .08), (.014, 0, .14), (-.014, 0, .14)], "flame", A); o.put(at(x, y, z))
LAMPS = [(-3.2, 3.8), (3.2, 9.0), (-3.2, 14.2), (3.0, 19.2)]; [storm(x, y, 1.78) for x, y in LAMPS]
CH = []                                                                                 # where a guest sits: x, y, the way he looks
def chair(x, y, a, mat="c_red"):                                                        # moulded plastic with a back; a = degrees, looks to -y at 0
    o = T3("plastic_chair"); [o.box((s*.17, t*.16, 0), (.035, .035, .43), mat, top=.9) for s in (-1, 1) for t in (-1, 1)]; o.box((0, 0, .42), (.40, .38, .03), mat, top=.95); o.box((0, .185, .47), (.38, .022, .36), mat, top=.9); o.put(at(x, y, 0, rz=a))
def dishes(cx, cy, n, k, z=.75):
    q = O(nm("tray")); q.lathe([(.30, 0), (.33, .018), (.32, .022), (.29, .008), (0, .008)], "alu", 18, caps=False); q.put(at(cx, cy, z)); M = lambda x, y, r=0: at(cx+x, cy+y, z+.01, rz=r)
    h = T3("boiled_chicken"); lump_(h, (0, 0, .055), (.085, .062, .052), "chicken_skin"); [lump_(h, (s*.035, -.07, .04), (.022, .045, .022), "chicken_skin") for s in (-1, 1)]; lump_(h, (0, .085, .09), (.018, .03, .024), "chicken_skin"); h.box((0, .118, .088), (.010, .022, .010), "c_orange"); h.tube([(-.06, -.03, .05), (0, 0, .112), (.06, .03, .05)], .004, "c_red", 4); h.put(M(-.12, .06, 40*k))
    T3("sticky_rice").lathe([(.075, 0), (.085, .012), (.07, .03), (.03, .058), (0, .062)], ["c_white", "xoi", "xoi", "xoi"], 11, caps=False).put(M(.13, .10)); T3("soup").lathe([(.045, 0), (.092, .062), (.086, .062), (0, .050)], ["c_white", "c_white", "old_food"], 12, caps=False).put(M(.02, -.13))
    n_ = T3("rolls"); n_.lathe([(.06, 0), (.085, .014), (0, .010)], "c_white", 11, caps=False); [n_.tube([(-.045, -.03+.02*e, .024+.004*(e % 2)), (.045, -.03+.02*e, .026)], .011, "chicken_skin", 5) for e in range(4)]; n_.put(M(-.17, -.12, 20*k)); T3("rau").lathe([(.02, 0), (.07, .02), (.045, .045), (0, .05)], "greens", 7).put(M(.19, -.05))
    bottle(at(cx+.40, cy+.10, z), "glass", "c_white", .034, .25, 5+k % 4); bottle(at(cx-.40, cy+.16, z), "c_orange", "c_red", .032, .23, 2)
    for e in range(n):
        a = 2*pi*(e+.5)/n; x, y = cx+.44*math.cos(a), cy+.44*math.sin(a); o = T3("bowl_down"); o.lathe([(.058, 0), (.050, .030), (.030, .046), (.028, .052)], ["c_white", "c_blue", "c_white"], 9); o.put(at(x, y, z)); T3("sticks").tube([(-.10, 0, .004), (.10, 0, .004)], .0035, "c_brown", 3).tube([(-.10, .012, .004), (.10, .014, .004)], .0035, "c_brown", 3).put(at(x-.10*math.sin(a), y+.10*math.cos(a), z, rz=math.degrees(a)))
def lump_(o, c_, r_, m_, nu=8, nv=5): o.sheet(lambda u, v: (c_[0]+r_[0]*math.cos(u*2*pi)*math.sin(v*pi), c_[1]+r_[1]*math.sin(u*2*pi)*math.sin(v*pi), c_[2]-r_[2]*math.cos(v*pi)), nu, nv, m_)
def table(cx, cy, n, k, r=.60):
    o = T3("round_table"); o.lathe([(r, .71), (r, .74)], "red_cloth", 18); o.sheet(lambda u, v: ((r+.004+.035*math.sin(u*2*pi*9)*v)*math.cos(-u*2*pi), (r+.004+.035*math.sin(u*2*pi*9)*v)*math.sin(-u*2*pi), .74-.42*v), 36, 2, "red_cloth"); o.tube([(0, 0, 0), (0, 0, .7)], .04, "steel", 6); o.box((0, 0, 0), (.7, .06, .03), "steel"); o.box((0, 0, 0), (.06, .7, .03), "steel"); o.put(at(cx, cy, 0)); solid("table", None, (cx, cy, .4), (1.34, 1.34, .8)); dishes(cx, cy, n, k)
    for e in range(n):
        a = 2*pi*(e+.5)/n; x, y = cx+(r+.32)*math.cos(a), cy+(r+.32)*math.sin(a); chair(x, y, math.degrees(a)-90 if n == 8 else math.degrees(a)-90, ("c_red", "c_blue", "c_red", "c_cream", "c_red", "c_blue", "c_cream")[(k*3+e) % 7]); CH.append([round(x, 3), round(y, 3), round(a, 4), k])
ROWS = [2.7+2.42*q for q in range(6)]
for k, (s, y) in enumerate([(s, y) for y in ROWS for s in (-1, 1)]): table(s*2.30, y, 8, k)
GUESTS = CH[:]; CH = []; table(-2.25, 17.6, 5, 13, .56); FAMILY = CH[:]; CH = GUESTS                 # five stools, five bowls; one of them is his
# the other corner: what a wedding needs
o = O("gift_table"); o.box((2.6, 17.3, .70), (1.3, .62, .04), "red_cloth"); o.sheet(lambda u, v: (1.95+1.3*u, 16.985-.012*math.sin(u*40)*v, .72-.66*v), 26, 2, "red_cloth"); [o.box((2.6+a*.58, 17.3+b*.24, 0), (.05, .05, .7), "wood") for a in (-1, 1) for b in (-1, 1)]; o.put(); solid("gift", None, (2.6, 17.3, .4), (1.34, .66, .8))
bx = O("heart_box"); bx.box((2.25, 17.32, .74), (.26, .20, .22), "c_red", {"front": ("p_hy", A)}); bx.box((2.25, 17.32, .955), (.12, .02, .008), "coal"); bx.put(); [T3("envelope").box((2.62+u_(-.16, .16), 17.28+u_(-.12, .12), .742+.004*q), (.11, .07, .003), "c_red" if q % 3 else "c_pink").put() for q in range(14)]; [T3("betel_tray").lathe([(.09, 0), (.13, .05), (.12, .05), (0, .02)], "c_red", 12, caps=False).lathe([(.08, .03), (.05, .12), (0, .15)], "greens", 8).put(at(3.0, 17.35, .74))]
for k, (x, y) in enumerate(((3.75, 18.0), (3.95, 16.2))): o = T3("loudspeaker"); o.box((x, y, 0), (.42, .36, .95), "c_black"); o.disc((x-.0, y-.182, .34), .15, "c_grey", (.1, .1, .9, .9)); o.disc((x, y-.182, .70), .09, "c_grey", (.1, .1, .9, .9)); o.put(); solid("speaker", None, (x, y, .5), (.44, .38, 1.0))
dr = O("wedding_drum"); dr.lathe([(.22, .32), (.27, .5), (.22, .70)], ["c_red", "c_red"], 14); dr.lathe([(.225, .70), (.0, .705)], "c_cream", 14, caps=False); [dr.tube([(.26*math.cos(a), .26*math.sin(a), 0), (.05*math.cos(a), .05*math.sin(a), .5)], .018, "wood", 5) for a in (.5, 2.6, 4.7)]; dr.put(at(3.55, 19.0, 0)); O("horn").lathe([(.055, 0), (.02, .06), (.012, .34), (.02, .36)], "bronze", 9, caps=False).put(at(3.2, 18.95, .02, ry=80)); solid("drum", None, (3.55, 19.0, .4), (.5, .5, .8))
# the long table of the two families
LY = 19.9; o = O("long_table"); o.box((0, LY, .78), (3.0, .74, .04), "red_cloth"); o.sheet(lambda u, v: (-1.5+3.0*u, LY-.375-.016*math.sin(u*70)*v, .80-.76*v), 60, 2, "red_cloth"); [o.sheet(lambda u, v, s=s: (s*(1.502+.014*math.sin(u*18)*v), LY-.37+.74*u, .80-.76*v), 14, 2, "red_cloth") for s in (-1, 1)]; o.put(); solid("long", None, (0, LY, .45), (3.06, .80, .9))
bw = O("incense_bowl"); bw.lathe([(.06, 0), (.10, .04), (.115, .10), (.12, .13), (.10, .13), (0, .118)], ["c_blue", "c_white", "c_white", "c_blue", "coal"], 14, caps=False); bw.put(at(0, LY, .82)); st = k_("tent_sticks"); [st.tube([(x, 0, 0), (x*1.4, 0, .19)], .0026, "c_red", 4) for x in (-.016, .016)]; [st.tube([(x*1.4, 0, .19), (x*1.5, .01, .24), (x*1.1+.02, .02, .262)], .0026, "c_grey", 4) for x in (-.016, .016)]; st.put(at(0, LY, .94), shade=False)
for s, m in ((-1, "p_id_bo"), (1, "p_id_me")): o = k_("tent_photo_l" if s < 0 else "tent_photo_r"); o.box((0, 0, 0), (.36, .024, .46), "wood", {"front": (m, (.02, .14, .98, .98))}); o.put(at(s*.42, LY+.06, .83, rx=-9, rz=-s*9), shade=False); q = k_("glare_l" if s < 0 else "glare_r"); q.box((0, -.016, .022), (.316, .004, .416), "c_white"); q.put(at(s*.42, LY+.06, .83, rx=-9, rz=-s*9), shade=False)
[T3("red_candle").lathe([(.022, 0), (.020, .20)], "c_red", 7).face([(-.012, 0, .20), (.012, 0, .20), (.012, 0, .25), (-.012, 0, .25)], "flame", A).put(at(x, LY-.05, .82)) for x in (-.95, .95)]; [T3("fruit").lathe([(.09, 0), (.14, .05), (.13, .05), (0, .02)], "c_white", 11, caps=False).put(at(x, LY, .82)) for x in (-1.22, 1.22)]
for x in (-1.22, 1.22): [lump_(T3("orange"), (0, 0, .045), (.045, .045, .042), "c_orange") for _ in ()]; o = T3("oranges"); [lump_(o, (.05*math.cos(a), .05*math.sin(a), .07), (.042, .042, .04), "c_orange", 7, 4) for a in (0, 2.1, 4.2)]; lump_(o, (0, 0, .13), (.042, .042, .04), "c_orange", 7, 4); o.put(at(x, LY, .82))
bd = O("hy_board"); bd.box((0, L-.12, 1.05), (1.5, .02, 1.05), "red_cloth", {"front": ("p_hy", A)}); bd.put(shade=False)
[T3("floor_scrap").face([(x, y, .012), (x+.05, y+.01, .012), (x+.045, y+.05, .013), (x-.005, y+.04, .013)], ("c_pink", "c_white", "paper" if False else "c_yellow", "c_red")[q % 4]).put(shade=False) for q in range(46) for x, y in ((u_(-1.0, 1.0), u_(.6, 18.8)),)]
# ---------- the way out is only more cloth ----------
zone("maze")
P = [(3.15, 21.2), (3.15, 25.0), (.6, 27.6), (.6, 32.0), (-2.0, 34.6), (-2.0, 39.0), (0, 41.6), (0, 47.5)]; H = 1.25; mz = O("maze_cloth"); json_way = P
def side(P, h):
    out = []
    for i, p in enumerate(P):
        a = Vector(P[max(i-1, 0)]); b = Vector(P[min(i+1, len(P)-1)]); d1 = (Vector(p)-a).normalized() if i else (b-Vector(p)).normalized(); d2 = (b-Vector(p)).normalized() if i < len(P)-1 else d1; n = Vector((-d1.y-d2.y, d1.x+d2.x)).normalized(); out.append(Vector(p)+n*h/max(.5, n.dot(Vector((-d1.y, d1.x)))))
    return out
for h in (-H, H):
    S = side(P, h)
    for a, b in zip(S, S[1:]):
        n = max(1, round((b-a).length/2.2)); [fold(mz, a+(b-a)*q/n-(b-a).normalized()*.16, a+(b-a)*(q+1)/n+(b-a).normalized()*.16, 0, 2.7, deep=.09) for q in range(n)]; c = (a+b)/2; d = b-a; ln = d.length; m = max(1, int(ln/.5)) if abs(d.x) > .1 and abs(d.y) > .1 else 1
        for q in range(m): p = a+d*(q+.5)/m; e = (abs(d.x)/m+.12, abs(d.y)/m+.12); solid("maze", None, (p.x, p.y, 1.2), (max(e[0], .16), max(e[1], .16), 2.4))
for h in (-H, H):                                                                       # what holds the cloth, and what the feast has left behind it
    S = side(P, h*.965)
    for e, (a, b) in enumerate(zip(S, S[1:])):
        d = b-a; n = max(1, round(d.length/1.15)); g = d.normalized(); nn = Vector((-g.y, g.x))*(-1 if h > 0 else 1)
        for q in range(n):
            c = a+d*(q+.5)/n; T3("maze_pole").tube([(c.x, c.y, 0), (c.x, c.y, 2.62)], .034, "bamboo_stem", 6).put(); w = (q+e*2+(h > 0)) % 5
            c2 = c+g*.45+nn*.10
            if w == 0: o = T3("maze_hy"); o.box((0, 0, 0), (.42, .012, .42), "red_cloth", {"front": ("p_hy", A)}); o.put(at(c2.x, c2.y, 1.35, rz=math.degrees(math.atan2(nn.y, nn.x))+90), shade=False)
            elif w == 1: storm(c.x+nn.x*.16, c.y+nn.y*.16, 1.95)
            elif w == 2: chair(c2.x+nn.x*.06, c2.y+nn.y*.06, u_(0, 360), ("c_blue", "c_cream", "c_green")[(q+e) % 3])
            elif w == 3: o = T3("maze_flag"); [o.face([(c.x+d.x*j/n/5, c.y+d.y*j/n/5, 2.36), (c.x+d.x*(j+.7)/n/5, c.y+d.y*(j+.7)/n/5, 2.36), (c.x+d.x*(j+.35)/n/5+nn.x*.05, c.y+d.y*(j+.35)/n/5+nn.y*.05, 2.12)], ("c_cream", "c_red", "c_blue", "c_green")[j % 4]) for j in range(5)]; o.put()
A_, B_ = side(P, -H), side(P, H); [mz.sheet(lambda u, v, i=i: tuple((A_[i]+(A_[i+1]-A_[i])*v)*(1-u)+(B_[i]+(B_[i+1]-B_[i])*v)*u)+(2.66-.28*math.sin(u*pi),), 6, 6, "red_cloth") for i in range(len(P)-1)]; fold(mz, (-1.5, 47.55), (1.5, 47.55), 0, 2.7); mz.put()
A_, B_ = side(P, -H-.35), side(P, H+.35); fl = O("earth_maze"); [fl.sheet(lambda u, v, i=i: tuple((A_[i]+(A_[i+1]-A_[i])*v)*(1-u)+(B_[i]+(B_[i+1]-B_[i])*v)*u)+(.004,), 4, 6, "swept_earth") for i in range(len(P)-1)]; fl.put()
for k in range(6):                                                                      # curtains he runs through; each is one object, so it can fly open
    i, t = ((0, .02), (1, .5), (2, .7), (3, .5), (4, .7), (5, .5))[k]; a, b = Vector(P[i]), Vector(P[i+1]); d = (b-a).normalized(); c = a+(b-a)*t; w = .62 if k == 0 else 1.2
    for s, tag in ((-1, "a"), (1, "b")): o = k_(f"curtain_{k}{tag}"); o.sheet(lambda u, v: (s*(w-w*1.05*u), .05*math.sin(u*14)*(1.1-.5*v), 2.05*v+(.0 if k == 0 else .3*v)), 9, 3, "red_cloth"); o.put(at(c.x, c.y, 0, rz=math.degrees(math.atan2(d.y, d.x))-90))
for s, tag in ((-1, "a"), (1, "b")): o = k_(f"entry_{tag}"); o.sheet(lambda u, v: (s*(1.0-1.03*u), .05*math.sin(u*14)*(1.1-.5*v), 2.0*v), 9, 3, "red_cloth"); o.put(at(0, .02, 0))
d = O("own_door"); [d.box((s*.30, 47.3, .15), (.585, .05, 1.92), "door_board") for s in (-1, 1)]; [d.box((s*.30, 47.265, z), (.50, .03, .07), "post_wood") for s in (-1, 1) for z in (.4, 1.77)]; [d.box((s*.66, 47.3, 0), (.10, .24, 2.15), "door_old") for s in (-1, 1)]; d.box((0, 47.3, 2.07), (1.42, .24, .10), "door_old"); d.box((0, 47.2, 0), (1.42, .3, .14), "wood_dark"); d.put(); solid("own_door", None, (0, 47.45, 1.2), (3, .2, 2.4))
json.dump({"guests": GUESTS, "family": FAMILY, "lamps": LAMPS, "rows": ROWS, "way": json_way, "long": LY, "table": [-2.25, 17.6]}, open(f"{ROOT}/godot/data/tent.json", "w"))
finish("tent", keep=KEEPERS)
