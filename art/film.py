"""Eight small sets for the 60 second film, each 100 m apart along x.   Set k has its origin at x = 100 k."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *; from busparts import coach
KP = []; S = lambda k: at(100*k, 0, 0)
def keep(n): KP.append(n); return O(n)
def floorboards(k, w=3, mat="wood_dark"): O(nm("boards")).sheet(lambda u, v: ((u-.5)*w, (v-.5)*w, 0), 6, 6, mat).put(S(k))
# 0 ---- mountain road from above, bus ----
zone("s0"); PATH = lambda t: (-26+52*t, 9*math.sin(t*5.2)+2, 0)
def hill(x, y):
    c = 9*math.sin((x+26)/52*5.2)+2; d = y-c; return (min(16, max(0, d-3.4))*1.05 if d > 0 else -min(22, max(0, -d-3.0))*1.1) + (1.6*math.sin(x*.21+y*.13)*math.sin(y*.17) if abs(d) > 4 else 0)
O("hills").sheet(lambda u, v: (-62+124*u, -48+96*v, hill(-62+124*u, -48+96*v)-.06), 62, 62, "jungle").put(S(0), shade=False)
rd = O("road0"); n = 60; [rd.face([(-60+120*i/n, 9*math.sin((-34+120*i/n)/52*5.2)+2-2.2, .02), (-60+120*(i+1)/n, 9*math.sin((-34+120*(i+1)/n)/52*5.2)+2-2.2, .02), (-60+120*(i+1)/n, 9*math.sin((-34+120*(i+1)/n)/52*5.2)+2+2.2, .02), (-60+120*i/n, 9*math.sin((-34+120*i/n)/52*5.2)+2+2.2, .02)], "asphalt") for i in range(n)]; rd.put(S(0), shade=False)
pi_ = O("pines")
for _ in range(1500):
    x, y = R.uniform(-60, 60), R.uniform(-46, 46); c = 9*math.sin((x+26)/52*5.2)+2
    if abs(y-c) < 4.4: continue
    z = hill(x, y)-.3; h = R.uniform(3, 6.5); w = h*.30; a = R.uniform(0, 3.1)
    for q in (a, a+1.57): dx, dy = w*math.cos(q), w*math.sin(q); pi_.face([(x-dx, y-dy, z), (x+dx, y+dy, z), (x+dx, y+dy, z+h), (x-dx, y-dy, z+h)], "pine", (0, 0, 1, 1))
pi_.put(S(0), shade=False); coach(0, S(0), "film_coach", near=False); KP.append("film_coach")
# 1 ---- scarecrow in red cloth ----
zone("s1"); O("field").sheet(lambda u, v: ((u-.5)*16, (v-.5)*16, .05*math.sin(u*40)*math.sin(v*31)), 20, 20, "mud").put(S(1)); s_ = O("scarecrow"); s_.tube([(0, 0, 0), (0, 0, 2.0)], .04, "wood_dark", 6); s_.tube([(-.75, 0, 1.45), (.75, 0, 1.47)], .032, "wood_dark", 6)
s_.lathe([(.10, .80), (.17, 1.0), (.20, 1.35), (.12, 1.52), (.05, 1.56)], "straw", 9); s_.lathe([(.05, 1.58), (.11, 1.66), (.12, 1.78), (.06, 1.88)], "straw", 9); [s_.lathe([(.0, 0), (.06, .06), (.05, .22), (.0, .26)], "straw", 6, (q*.70, 0, 1.34)) for q in (-1, 1)]
for i in range(60): a = R.uniform(0, 6.28); z = R.choice([.8, .85, 1.4, 1.6]); q = Vector((.14*math.cos(a), .14*math.sin(a), z)); d = Vector((math.cos(a), math.sin(a), R.uniform(-.9, .2)))*R.uniform(.08, .2); s_.face([q+Vector((0, 0, .008)), q+d, q-Vector((0, 0, .008))], "straw", [(0, 0), (.3, .3), (0, .1)])
s_.put(S(1)); [keep(f"wrap_{k}").sheet(lambda u, v, k=k: ((.215+.012*k-.02*abs(k-2))*math.cos(u*6.283*1.02+k), (.215+.012*k-.02*abs(k-2))*math.sin(u*6.283*1.02+k), .86+.13*k+.15*v+.05*math.sin(u*6.28+k*2)), 14, 2, "red_cloth").put(S(1)) for k in range(5)]
keep("wrap_tail").sheet(lambda u, v: (.2+.75*u, -.18-.25*u+.05*math.sin(u*9), 1.28-.14*v-.18*math.sin(u*pi)), 9, 2, "red_cloth").put(S(1)); [O(nm("reeds")).face([(-.5, 0, 0), (.5, 0, 0), (.5, 0, 1.0), (-.5, 0, 1.0)], "grass", (0, 0, 1, 1)).put(S(1) @ at(R.uniform(-6, 6), R.uniform(1.5, 7), 0, rz=j(80)), shade=False) for _ in range(70)]
# 2 ---- five bowls ----
zone("s2"); O("altar").box((0, 0, 0), (2.4, 1.1, .72), "wood_dark").box((0, 0, .72), (2.5, 1.2, .05), "wood").put(S(2)); O("altar_cloth").sheet(lambda u, v: (-1.1+2.2*u, -.61, .765-.4*v), 12, 2, "red_cloth").put(S(2)); O("wall2").face([(-3, 1.4, 0), (3, 1.4, 0), (3, 1.4, 3), (-3, 1.4, 3)], "village_wall").put(S(2))
for k in range(5): M = S(2) @ at(-.52+.26*k, -.25, .77); O(f"film_bowl_{k}").lathe([(.042, 0), (.046, .012), (.082, .060), (.076, .060), (.050, .02), (0, .018)], ["c_blue", "c_white", "c_white", "c_white", "c_white"], 14, caps=False).put(M); keep(f"rice_{k}").lathe([(.050, .02), (.074, .055), (.060, .085), (.030, .105), (0, .112)], "rice", 12).put(M); new("chopsticks").box((0, 0, .062), (.006, .24, .006), "wood").box((.018, .0, .062), (.006, .24, .006), "wood").put(M @ at(rz=70))
for x in (-.85, .85): O(nm("film_candle")).lathe([(.05, 0), (.055, .03), (.02, .045), (.018, .24)], ["c_yellow", "c_yellow", "c_red"], 9).put(S(2) @ at(x, .15, .77))
ls = keep("ladle"); ls.lathe([(0, 0), (.04, .015), (.055, .045), (.05, .045)], "wood", 9, caps=False); ls.tube([(.05, 0, .04), (.30, 0, .13)], .008, "wood", 5); ls.lathe([(.05, .04), (.03, .065), (0, .075)], "rice", 9); ls.put(S(2) @ at(0, -.25, 1.1))
# 3 ---- the hand with three short fingers writes on sand ----
zone("s3"); t = O("sand_tray"); t.box((0, 0, 0), (1.0, .8, .03), "wood_dark"); [t.box(c, d, "wood_dark") for c, d in (((0, .39, .03), (1.0, .03, .05)), ((0, -.39, .03), (1.0, .03, .05)), ((.49, 0, .03), (.03, .8, .05)), ((-.49, 0, .03), (.03, .8, .05)))]; t.put(S(3)); O("sand_top").sheet(lambda u, v: (-.475+.95*u, -.375+.75*v, .052+.004*math.sin(u*23+v*9)*math.sin(v*31)), 24, 20, "sand").put(S(3), shade=False); floorboards(3, 4)
h = keep("old_hand"); SK = "face_guard"; U = (SK, (.235, .92, .245, .94)); FC = {q: U for q in ("front", "back", "left", "right", "top", "bottom")}
h.box((0, .02, .0), (.085, .10, .032), SK, FC, .9); loftp = [(.0, .07, .012), (.01, .16, .02), (.03, .34, .10), (.04, .50, .24)]; h.tube([(a, b, c+.012) for a, b, c in loftp], .031, "c_skin", 8); h.tube([(.045, .52, .27), (.03, .36, .13)], .062, "top_wed_blue", 9)
for k, (x, l) in enumerate(((-.034, .034), (-.012, .036), (.011, .032), (.033, .074))): h.box((x, -.03-l/2, .006), (.019, l, .020), SK, FC, .85); h.box((x, -.03-l-.006, .004), (.016, .014, .016), SK, FC, .8)      # three short fingers, one whole
h.box((-.052, .012, -.004), (.020, .062, .020), SK, FC, .8); h.tube([(.033, -.095, -.028), (.026, -.045, .05), (.010, .03, .16)], .0045, "wood", 5); h.put(S(3) @ at(0, 0, .10))
# strokes drawn in the sand: thin dark ribbons, shown one after another (the sign for 'mouse', then a cross-out)
ST = [[(-.10, .20), (-.16, .17)], [(-.17, .18), (-.17, .06)], [(-.12, .13), (-.17, .13)], [(-.02, .19), (.05, .19), (.05, .06)], [(-.01, .13), (.05, .13)], [(-.17, .06), (.05, .06)], [(-.16, .03), (-.17, -.18), (-.12, -.15)], [(-.11, -.02), (-.08, -.05)], [(-.11, -.09), (-.08, -.12)], [(-.03, .03), (-.04, -.18), (.01, -.15)], [(.01, -.02), (.04, -.05)], [(.01, -.09), (.04, -.12)], [(.08, .03), (.10, -.12), (.20, -.20), (.22, -.13)]]
for k, L in enumerate(ST):
    o = keep(f"stroke_{k}"); 
    for (x0, y0), (x1, y1) in zip(L, L[1:]): d = Vector((x1-x0, y1-y0, 0)).normalized()*.007; e = Vector((-d.y, d.x, 0)); o.face([Vector((x0, y0, .060))-d-e, Vector((x1, y1, .060))+d-e*.6, Vector((x1, y1, .060))+d+e*.6, Vector((x0, y0, .060))-d+e], "coal")
    o.put(S(3), shade=False)
# 4 ---- the door sill, small feet go by ----
zone("s4"); f = O("sill"); f.box((0, 0, 0), (3, .16, .14), "wood_dark"); [f.box((s*1.0, 0, .1), (.16, .16, 2.2), "wood_dark") for s in (-1, 1)]; [f.box((s*2.2, 0, 0), (2.3, .12, 2.3), "village_wall") for s in (-1, 1)]; f.put(S(4)); O("yard4").sheet(lambda u, v: ((u-.5)*8, -.1-6*v, .01*math.sin(u*30)), 10, 6, "laterite").put(S(4)); O("floor4").sheet(lambda u, v: ((u-.5)*4, 3*v, 0), 6, 5, "laterite").put(S(4)); O("bench4").box((-1.15, .55, 0), (.35, .8, .4), "wood").put(S(4))
for k in range(9):                                                                # a hem of silk, two shoes 5 cm long, sometimes the end of a tail
    c = ("top_wed_red", "top_wed_blue", "c_green", "top_wed_blue", "c_yellow")[k % 5]; b = keep(f"walk_{k}"); b.lathe([(.085, .045), (.075, .14), (.05, .26), (.035, .31)], c, 9, caps=False); b.lathe([(.0, .255), (.05, .28), (.058, .33), (.035, .38), (0, .39)], "c_grey", 8); b.lathe([(.052, .355), (.056, .385), (.0, .40)], "c_black", 8); [b.lathe([(.0, 0), (.024, .004), (.022, .012), (0, .014)], "c_pink", 6, (q*.045, .0, .385)) for q in (-1, 1)]; b.box((0, -.062, .30), (.022, .05, .022), "c_grey", top=.5)
    if k % 3 != 2: b.tube([(0, .06, .07), (0, .14, .03), (.02, .22, .015), (.05, .28, .012)], .007, "c_pink", 5)
    b.put(S(4) @ at(0, 0, 0))
    for q in (-1, 1): sh = keep(f"foot_{k}_{'a' if q < 0 else 'b'}"); sh.box((0, -.012, 0), (.034, .075, .022), "c_black" if k % 2 else "c_red", top=.8); sh.tube([(0, .008, .02), (0, .008, .075)], .009, "c_grey", 5); sh.put(S(4) @ at(q*.035, 0, 0))
# 5 ---- red paper with four scratches, pulled off a nail ----
zone("s5"); O("wall5").face([(-1.6, 0, 0), (1.6, 0, 0), (1.6, 0, 2.6), (-1.6, 0, 2.6)], "door_old").put(S(5)); [O(nm("bar5")).box((0, -.03, z), (3.2, .05, .12), "door_old").put(S(5)) for z in (.5, 2.1)]; o = keep("slash_paper"); o.sheet(lambda u, v: ((u-.5)*.36, -.012-.03*(1-v)*abs(u-.5)*2, -.48*(1-v)), 6, 6, "p_slash", (0, 0, 1, 1)); o.put(S(5) @ at(0, -.06, 1.56), shade=False); O("nail").box((0, -.075, 1.535), (.012, .05, .012), "rust").put(S(5)); O("pale_patch").face([(-.19, -.004, 1.08), (.19, -.004, 1.08), (.19, -.004, 1.57), (-.19, -.004, 1.57)], "wood_pale").put(S(5))
h = keep("pull_hand"); SK = "face_dung"; U = (SK, (.235, .92, .245, .94)); FC = {q: U for q in FC}; h.tube([(0, 0, 0), (.02, -.26, -.10), (.06, -.55, -.26)], .036, "c_skin", 8); h.box((0, .03, -.03), (.08, .10, .05), SK, FC, .9); [h.box((-.03+.02*i, .10, -.012), (.017, .075, .018), SK, FC, .9) for i in range(4)]; h.box((-.045, .06, -.045), (.02, .06, .02), SK, FC); h.put(S(5) @ at(0, -.12, 1.10))
# 6 ---- the paw ----
zone("s6"); O("ground6").sheet(lambda u, v: ((u-.5)*6, (v-.5)*6, .02*math.sin(u*31)*math.sin(v*23)), 12, 12, "laterite").put(S(6)); p = keep("paw")
p.sheet(lambda u, v: ((.20+.05*(1-v)**2)*math.cos(u*6.283), (.19+.05*(1-v)**2)*math.sin(u*6.283)+.25*(1-v)**2, -.05-1.6*(1-v)), 14, 8, "fur"); p.lathe([(.20, -.06), (.25, .04), (.26, .14), (.22, .26), (.10, .32), (0, .33)], "fur", 14)
for k in range(4): x = -.17+.113*k; y = -.12-.05*(1 if k in (1, 2) else 0); p.lathe([(0, -.02), (.055, .01), (.074, .08), (.062, .15), (0, .19)], "fur", 9, (x, y, .20)); p.lathe([(0, -.002), (.026, .01), (.022, .03), (0, .036)], "c_pink", 8, (x, y-.066, .24)); p.tube([(x, y-.03, .37), (x, y-.055, .44), (x, y-.10, .485), (x, y-.15, .49)], .011, "c_cream", 6)
p.lathe([(0, 0), (.075, .02), (.08, .06), (0, .10)], "c_pink", 10, (0, -.21, .08)); p.put(S(6) @ at(0, 0, 0))
# 7 ---- the print on an old wall ----
zone("s7"); O("wall7").face([(-1.6, 0, 0), (1.6, 0, 0), (1.6, 0, 2.4), (-1.6, 0, 2.4)], "village_wall").put(S(7)); O("film_print").box((0, -.02, .78), (1.12, .012, .84), "c_cream", {"front": ("print", (0, 0, 1, 1))}).put(S(7)); KP.append("film_print"); f = O("print_rods"); [f.tube([(-.62, -.03, z), (.62, -.03, z)], .016, "wood_dark", 6) for z in (.77, 1.63)]; f.tube([(-.4, -.03, 1.63), (0, -.02, 1.95), (.4, -.03, 1.63)], .004, "c_black", 3); f.put(S(7))
finish("film", keep=KP)
