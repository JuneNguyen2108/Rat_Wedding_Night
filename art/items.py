"""Things held in the hand. Front = -y (towards the eye), centred."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit; from kit import *; reset()
from parts import *
A = (0, 0, 1, 1); KP = []
def it(n): KP.append(n); return O(n)
def sheet2(n, w, h, front, back, curl=.006, uv=A): it(n).sheet(lambda u, v: ((u-.5)*w, -curl*math.sin(u*pi)-curl*(1-v)**2*2, (v-.5)*h), 6, 6, front, uv).sheet(lambda u, v: ((.5-u)*w, -curl*math.sin(u*pi)-curl*(1-v)**2*2+.001, (v-.5)*h), 6, 6, back, A).put(shade=False)
b = it("phone"); b.box((0, 0, -.056), (.046, .019, .112), "c_blue", {"back": ("c_black", None)}, .97); b.box((0, -.0102, .004), (.040, .002, .042), "c_grey"); b.box((0, -.0115, .050), (.018, .002, .003), "c_black")
for r in range(4): [b.box((-.0125+.0125*c, -.0112, -.050+.0105*r), (.0105, .003, .0075), "c_white") for c in range(3)]
b.box((0, -.0112, -.006), (.014, .003, .007), "c_cream"); [b.box((s*.0135, -.0112, -.005), (.009, .003, .005), "c_grey") for s in (-1, 1)]; b.box((.014, 0, .056), (.008, .010, .012), "c_black"); b.put(shade=False)
it("phone_screen").face([(-.0175, -.01215, .009), (.0175, -.01215, .009), (.0175, -.01215, .040), (-.0175, -.01215, .040)], "c_green", A).put(shade=False)
h = it("phone_hand"); FC = ("front", "back", "left", "right", "top", "bottom"); q0 = len(h.f)                                                        # right hand round the phone: palm behind, thumb over the keys
h.box((.010, .023, -.082), (.060, .024, .074), "face_dung", top=.96); h.tube([(.034, .024, -.074), (.0335, .004, -.052), (.026, -.013, -.036), (.012, -.0165, -.026)], .0085, "face_dung", 6)
for k_ in range(4): h.tube([(-.010, .028, -.074+.019*k_), (-.029, .018, -.074+.019*k_), (-.0285, -.006, -.072+.019*k_), (-.019, -.0125, -.071+.019*k_)], .0078-.0006*(k_ == 0), "face_dung", 6)
h.tube([(.012, .024, -.070), (.026, .030, -.115), (.075, .055, -.26), (.12, .08, -.38)], .027, "face_dung", 8)
h.uv = [(.235+.012*(i % 3), .925+.006*(i % 2)) for i in range(len(h.uv))]; h.put(shade=True)
sheet2("letter_item", .165, .227, "p_letter", "c_cream"); sheet2("note_item", .15, .2, "p_longnote", "pages"); sheet2("torn_item", .25, .29, "p_torn", "p_news1", .01); sheet2("ticket_item", .15, .075, "p_ticket", "c_cream", .003); sheet2("photo_item", .15, .12, "p_family", "c_cream", .002); sheet2("logbook_item", .19, .25, "p_logbook", "c_green", .003); sheet2("notice_item", .3, .225, "notice_board", "wood", 0)
e = it("envelope_item"); e.box((0, 0, -.058), (.185, .004, .116), "c_cream", {"front": ("p_envelope", A), "back": ("p_envelope_back", A)}); e.put(shade=False); e = it("envelope_open"); e.box((0, 0, -.058), (.185, .004, .116), "c_cream", {"front": ("p_envelope_back", A), "back": ("p_envelope", A)}); e.put(shade=False)
c = it("card_item"); c.box((0, 0, -.027), (.086, .002, .054), "c_white", {"front": ("p_card", A)}); c.tube([(-.004, 0, .026), (-.03, .01, .08), (.0, .02, .12), (.03, .01, .08), (.004, 0, .026)], .0022, "c_red", 4); c.put(shade=False)
b = it("brush_item"); b.tube([(-.10, 0, 0), (.06, 0, 0)], .0062, "wood_dark", 8); b.tube([(.06, 0, 0), (.075, 0, 0)], .0075, "c_yellow", 8); b.lathe([(.0075, 0), (.0095, .012), (.006, .03), (0, .046)], ["c_cream", "coal", "coal"], 8); b.v[-0:] = b.v; q = len(O("x").v)
n = 96; L_ = b.v[-n:]; b.v[-n:] = [Vector((.075+p.z, p.x, p.y)) for p in L_]; b.tube([(-.10, 0, 0), (-.112, .0, -.012), (-.105, 0, -.028)], .0015, "c_red", 3); b.put(shade=False)
it("marble_item").lathe([(.011*math.sin(pi*k/8), .011-.011*math.cos(pi*k/8)) for k in range(9)], ["c_blue", "c_teal", "c_white", "c_orange", "c_white", "c_teal", "c_blue", "c_blue"], 10).put(at(0, 0, -.011), shade=False)
w = it("watch_item"); w.box((0, 0, -.018), (.034, .009, .036), "c_yellow", {"front": ("p_watch", A)}); [w.box((0, .002, s*.045-.027), (.018, .003, .054), "c_brown") for s in (-1, 1)]; w.put(shade=False)
for n_, cv, m in (("notebook_item", (.5, 0, .75, .5), "c_green"), ("textbook_item", (0, 0, .25, .5), "c_brown")): t = .012 if m == "c_green" else .034; it(n_).box((0, 0, -.105), (.15, t, .21), m, {"front": ("books", cv), "right": ("pages", None), "top": ("pages", None), "bottom": ("pages", None)}).put(shade=False)
c = it("charger_item"); c.box((0, 0, -.02), (.045, .03, .05), "c_black"); [c.box((s*.009, 0, .03), (.004, .002, .016), "steel") for s in (-1, 1)]; c.tube([(0, 0, -.02), (.03, 0, -.06), (-.02, .01, -.09), (.03, 0, -.12)], .0025, "c_black", 4); c.put(shade=False)
p = it("polo_item"); p.box((0, 0, -.13), (.24, .035, .26), "c_white", {"front": ("polo", (.12, .3, .88, 1))}, .97); p.put(shade=False); b = it("bowl_item"); b.lathe([(.034, 0), (.037, .01), (.075, .06), (.070, .06), (.045, .02), (0, .018)], ["c_blue", "c_white", "c_white", "c_white", "c_white"], 12, caps=False); b.put(at(0, 0, -.03), shade=False)
s_ = it("screwdriver_item"); s_.tube([(-.05, 0, 0), (.02, 0, 0)], .011, "c_red", 7); s_.tube([(.02, 0, 0), (.10, 0, 0)], .003, "steel", 5); s_.put(shade=False); it("chalk_item").box((0, 0, 0), (.010, .010, .055), "c_white").put(at(0, 0, -.03), shade=False)
b = it("bread_item"); b.lathe([(0, -.11), (.028, -.07), (.036, 0), (.028, .07), (0, .11)], "c_orange", 8); b.put(at(0, 0, 0, ry=80), shade=False); it("water_item").lathe([(.034, 0), (.034, .17), (.014, .21), (.016, .24)], ["glass", "glass", "c_blue"], 9).put(at(0, 0, -.12), shade=False); it("comb_item").box((0, 0, 0), (.14, .004, .012), "c_red").put(shade=False)
b = it("bag_item"); b.sheet(lambda u, v: (.25*math.cos(u*6.283)*(1-.12*v), .13*math.sin(u*6.283)*(1-.5*v), .28*v), 14, 4, "blanket_army"); b.box((0, 0, 0), (.44, .22, .01), "blanket_army"); [b.tube([(-.10, s*.10, .20), (-.09, s*.10, .36), (.09, s*.10, .36), (.10, s*.10, .20)], .010, "c_brown", 5) for s in (-1, 1)]; b.tube([(-.18, 0, .285), (.18, 0, .285)], .006, "c_yellow", 4); b.put(shade=True)
# ---------- the nightmares ----------
m = it("mask_item"); g = lambda u, v: Vector(((u-.5)*.225*(1-.30*abs(2*v-1)**3), -.128+.30*abs(u-.5)**1.7*.62+.03*abs(2*v-1)**3, -.012+.265*v))            # sits over the face of a person's head
m.sheet(g, 12, 12, "rat_mask", A); m.sheet(lambda u, v: g(1-u, v)+Vector((0, .006, 0)), 6, 6, "mask_back"); m.lathe([(.034, 0), (.026, .03), (.012, .052), (0, .056)], ["mask_back", "mask_back", "c_black"], 9); q = m.v[-36:]
n = 0
for i_, v_ in enumerate(m.v):
    if i_ >= len(m.v)-(4*18+3*9)-9 and abs(v_.x) < .036 and v_.y > -.04 and v_.z < .06 and abs(v_.x**2+v_.y**2) < .0013: m.v[i_] = Vector((v_.x, -.118-v_.z, .082+v_.y*.9)); n += 1
for s in (-1, 1): m.sheet(lambda u, v, s=s: (s*(.070+.062*math.sin(u*pi)*1.0-.0+.03*(v-.5)), -.075+.012*math.sin(v*pi), .215+.13*u), 6, 3, "rat_mask", (.40, .82, .60, .98)); m.disc((s*.088, -.080, .272), .046, "rat_mask", (.05, .62, .22, .80), 12); m.disc((s*.088, -.083, .270), .030, "c_red", A, 10)
m.tube([(-.10, -.055, .13), (-.09, .06, .14), (0, .115, .14), (.09, .06, .14), (.10, -.055, .13)], .004, "c_red", 4); m.put(shade=False)
def fz(u, v):                                                                     # the face that comes down: same numbers as face_scare
    X = (u-.5)*.20*(1-.30*abs(2*v-1)**3.2); Z = -.17+.34*v; r = math.sqrt(max(0, 1-(X/.108)**2)); y = -.085*r; e = sum(math.exp(-(((X-s*.036)/.017)**2+((Z-.046)/.014)**2)) for s in (-1, 1)); y += .030*e - .022*math.exp(-((X/.010)**2+((Z-.012)/.024)**2)) - .012*math.exp(-(((abs(X)-.052)/.018)**2+((Z-.006)/.02)**2)); mo = ((X/.040)**2+((Z+.078)/.056)**2)
    if mo < 1: y += .055*(1-mo)**.5
    return (X, y, Z)
h = it("scare_item"); h.sheet(fz, 26, 34, "face_scare", A); g_ = random.Random(4)
for k in range(64):                                                               # wet hair, hanging past the forehead because he sees her upside down
    a = -1.0+2.0*k/63; x = .098*a; y0 = -.02-.055*math.sqrt(max(0, 1-a*a)); L = g_.uniform(.26, .55); w = g_.uniform(.004, .009); sw = g_.uniform(-.03, .03); P = [(x, y0+.03, .105), (x*1.12, y0-.012, .17), (x*1.15+sw*.4, y0-.004, .17+L*.5), (x*1.1+sw, y0+.01, .17+L)]
    for p_, q_ in zip(P, P[1:]): h.face([(p_[0]-w, p_[1], p_[2]), (p_[0]+w, p_[1], p_[2]), (q_[0]+w*.7, q_[1], q_[2]), (q_[0]-w*.7, q_[1], q_[2])], "c_hair", (0, 0, .1, .5))
for s in (-1, 1): h.sheet(lambda u, v, s=s: (s*(.090+.02*math.sin(v*4)+.012*u), -.03+.07*u, .16-.36*v), 3, 6, "c_hair")
h.put(shade=False)
b = it("broom_item"); b.tube([(0, 0, .55), (0, 0, -.42)], .012, "wood", 6); b.lathe([(.14, -.86), (.10, -.62), (.03, -.40)], "straw", 9, caps=False); b.put(shade=False)
b = it("guest_item"); [b.sheet(lambda u, v, s=s: (s*(.205*u), -.140+.28*v, .012+.012*math.sin(u*pi)**.6), 6, 1, f"guest_{'lr'[s > 0]}", ((1, 0, 0, 1) if s < 0 else (0, 0, 1, 1))) for s in (-1, 1)]; b.box((0, 0, 0), (.43, .30, .010), "c_red"); b.put(shade=False)
b = it("vdoor_item"); [b.box((s*.245, 0, 0), (.485, .045, 2.10), "door_old") for s in (-1, 1)]; [b.box((s*.245, -.03, z), (.45, .02, .08), "door_old") for s in (-1, 1) for z in (.25, 1.05, 1.80)]; [b.box((s*.06, -.045, 1.05), (.02, .02, .11), "rust") for s in (-1, 1)]; [b.box((s*.535, -.02, 0), (.09, .10, 2.18), "wood_dark") for s in (-1, 1)]; b.box((0, -.02, 2.12), (1.18, .12, .12), "wood_dark"); b.box((0, -.045, 1.22), (.40, .004, .40), "c_red", {"front": ("p_hy", A)}); b.put(shade=False)
c = it("cloth_item"); c.box((0, 0, -.01), (1.36, .74, .012), "red_cloth"); c.sheet(lambda u, v: (-.68+1.36*u, -.372-.014*math.sin(u*34)*v, -.62*v), 30, 3, "red_cloth"); [c.sheet(lambda u, v, s=s: (s*(.682+.014*math.sin(u*20)*v), -.37+.74*u, -.62*v), 16, 3, "red_cloth") for s in (-1, 1)]; c.put(shade=False)
def tail(n, P): o = it(n); q = len(P)-1; [o.tube([P[k], P[k+1]], .026*(1-k/q)+.005, "face_p0", 6) for k in range(q)]; o.uv = [(.235+.012*(i % 3), .925+.006*(i % 2)) for i in range(len(o.uv))]; o.put(shade=False)
tail("tail_item", [(.05*math.sin(k*.9)*k/7, .03+.075*k, .30*max(0, 1-k/2.4)**2+.012) for k in range(10)])                  # comes out from under a hem and lies on the ground behind it
tail("tail_hang", [(.02*math.sin(k*.8), .015*k, -.055*k) for k in range(8)]+[(.05, .16, -.41), (.10, .20, -.425), (.17, .20, -.43), (.23, .16, -.43)])      # over the edge of a stool
sheet2("chep_item", .165, .22, "p_chep", "c_cream"); sheet2("rule_item", .165, .22, "p_rule", "c_cream"); sheet2("mumnote_item", .10, .125, "p_mumnote", "c_cream", .002)
# Chapter 2: the letters of the tin, grandfather's words, the cat (only ever seen as a shape)
for n_ in ("l20", "l23", "l05", "l09", "l12", "l14"): sheet2(n_+"_item", .165, .227, "p_"+n_, "c_cream", .008)
sheet2("ledger_item", .20, .235, "p_ledger", "c_brown", .010); sheet2("idbo_item", .06, .08, "p_id_bo", "c_cream", .002); sheet2("idme_item", .06, .08, "p_id_me", "c_cream", .002); sheet2("seal_item", .05, .05, "p_seal", "c_red", .001); sheet2("myname_item", .16, .08, "p_myname", "c_red", .003)
for n_, m_ in (("backong_item", "p_back_ong"), ("backba_item", "p_back_ba")): b = it(n_); b.box((0, 0, -.147), (.235, .020, .295), "wood_dark", {"front": (m_, A)}); b.put(shade=False)
c = it("chest_item"); c.box((0, 0, 0), (.72, .40, .34), "wood_dark"); [c.box((x, -.205, .02), (.05, .012, .30), "rust") for x in (-.27, .27)]; c.box((0, -.21, .20), (.10, .012, .09), "bronze"); c.put()
c = it("chestlid_item"); c.box((0, -.20, 0), (.74, .42, .05), "wood_dark"); c.put()
c = it("hole_item")                                                                    # a hand's breadth hacked out of a shutter
_h = [.030+.010*((k*7) % 5)/5+.006*((k*3) % 4)/4 for k in range(16)]
def _sq(t): return 1/max(abs(math.cos(t)), abs(math.sin(t)))
def _p(r, t, y): return (r*math.cos(t), y, r*math.sin(t))
for k in range(16):
    a_, b_ = [2*pi*(k+e)/16 for e in (0, 1)]; r0, r1 = _h[k], _h[(k+1) % 16]
    c.face([_p(r0, a_, 0), _p(r1, b_, 0), _p(.42*_sq(b_), b_, 0), _p(.42*_sq(a_), a_, 0)], "door_board"); c.face([_p(r0, a_, 0), _p(r0*1.05, a_, .03), _p(r1*1.05, b_, .03), _p(r1, b_, 0)], "wood_pale")
c.put(shade=False)
def lump(o, c_, r_, m_="cat_black", nu=8, nv=5): o.sheet(lambda u, v: (c_[0]+r_[0]*math.cos(u*2*pi)*math.sin(v*pi), c_[1]+r_[1]*math.sin(u*2*pi)*math.sin(v*pi), c_[2]-r_[2]*math.cos(v*pi)), nu, nv, m_)
c = it("catbody_item"); lump(c, (0, 0, .235), (.085, .10, .085)); lump(c, (0, .17, .225), (.072, .16, .070)); lump(c, (0, .33, .22), (.080, .10, .080)); [lump(c, (s*.062, -.005, .245), (.036, .05, .062)) for s in (-1, 1)]                    # 0.30 m at the shoulder; looks to -y (the player)
[c.tube([(s*.062, y, .22), (s*.064, y-.012, .11), (s*.062, y+.006, .02), (s*.062, y-.030, .012)], r, "cat_black", 6) for s in (-1, 1) for y, r in ((-.02, .024), (.34, .026))]; c.put(shade=False)
c = it("cathead_item"); lump(c, (0, -.01, 0), (.062, .058, .052), nu=10, nv=6); lump(c, (0, -.058, -.018), (.026, .022, .018)); lump(c, (0, .06, -.02), (.05, .07, .05))
for s in (-1, 1): c.face([(s*.016, -.005, .042), (s*.058, .004, .026), (s*.052, .010, .104)], "cat_black"); c.face([(s*.016, .022, .040), (s*.058, .022, .026), (s*.052, .010, .104)], "cat_black"); c.face([(s*.016, -.005, .042), (s*.016, .022, .040), (s*.052, .010, .104)], "cat_black")
c.put(shade=False)
c = it("cateye_item"); [c.face([(s*.028-.0115, -.070, -.0095), (s*.028+.0115, -.070, -.0095), (s*.028+.0115, -.066, .0115), (s*.028-.0115, -.066, .0115)], "back_cateye", A) for s in (-1, 1)]; c.put(shade=False)
c = it("cattail_item"); c.tube([(0, 0, 0), (.01, .09, .05), (.0, .17, .13), (-.02, .20, .23), (.0, .18, .32), (.03, .20, .38)], .017, "cat_black", 6); c.put(shade=False)
c = it("cathalf_item"); c.tube([(0, 0, 0), (.005, .05, .03), (.0, .09, .07)], .018, "cat_black", 6); c.put(shade=False)
# ninety-nine guests: seen only as black shapes against red. Body seated on a chair of .45 m, looks to -y; head apart, its neck at 0; ears for those who are not people
c = it("guestbody_item"); loft_ = lambda P, n=9: c.sheet(lambda u, v: (lambda k, t: ((P[k][1]+(P[k+1][1]-P[k][1])*t)*math.sin(u*2*pi), P[k][3]+(P[k+1][3]-P[k][3])*t-(P[k][2]+(P[k+1][2]-P[k][2])*t)*math.cos(u*2*pi), P[k][0]+(P[k+1][0]-P[k][0])*t))(min(len(P)-2, int(v*(len(P)-1))), v*(len(P)-1)-min(len(P)-2, int(v*(len(P)-1)))), n, len(P)-1, "cat_black")
loft_([(.44, .17, .13, .04), (.60, .15, .11, .02), (.80, .19, .12, -.01), (.93, .20, .10, -.02), (1.00, .07, .07, -.02), (1.06, .05, .05, -.03)])
[c.tube([(s*.09, .03, .50), (s*.10, -.36, .49), (s*.10, -.38, .04)], .068, "cat_black", 6).tube([(s*.19, -.02, .92), (s*.24, -.10, .68), (s*.13, -.34, .78)], .042, "cat_black", 6) for s in (-1, 1)]; c.put(shade=False)
c = it("guesthead_item"); lump(c, (0, -.02, .13), (.088, .100, .118), nu=9, nv=6); c.tube([(0, 0, -.02), (0, 0, .08)], .045, "cat_black", 6); c.put(shade=False)
c = it("guestear_item"); [c.face([(s*.03, 0, .20), (s*.105, 0, .16), (s*.115, .01, .33)], "cat_black") for s in (-1, 1)]; c.lathe([(.055, 0), (.0, .13)], "cat_black", 7, (0, 0, 0)); c.v[-14:] = [Vector((p.x, -.09-p.z, .10+p.y)) for p in c.v[-14:]]; c.put(shade=False)
# the six gifts and the lanterns of the rats' wedding (the Dong Ho print "Dam cuoi chuot"); z 0 = where the hands hold it
c = it("lan_item"); c.tube([(0, .05, -.05), (0, -.10, .24), (0, -.24, .34)], .009, "bamboo_stem", 5).tube([(0, -.24, .34), (0, -.245, .27)], .003, "soot", 4).lathe([(.03, .03), (.075, .07), (.092, .145), (.075, .22), (.03, .26)], ["c_black", "lantern", "lantern", "c_black"], 9, (0, -.245, 0)); [c.tube([(x, -.245+y, .03), (x*1.2, -.245+y*1.2, -.07)], .004, "red_cloth", 4) for x, y in ((0, 0), (.012, .006), (-.010, .010))]; c.put(shade=False)
c = it("carp_item"); c.sheet(lambda u, v: ((.030*math.sin(v*pi)**.7)*math.cos(u*2*pi), -.16+.32*v, .05+(.062*math.sin(v*pi)**.7)*math.sin(u*2*pi)+.02*math.sin(v*3)), 9, 8, "c_orange"); c.face([(0, .15, .05), (0, .25, .12), (0, .22, .055), (0, .25, -.01)], "c_orange").face([(0, .25, .12), (0, .15, .05), (0, .25, -.01), (0, .22, .055)], "c_orange").face([(0, -.07, .11), (0, .02, .155), (0, .08, .105)], "c_red").face([(0, -.07, .11), (0, .08, .105), (0, .02, .155)], "c_red"); [c.disc((s*.026, -.12, .065), .011, "c_black", (0, 0, 1, 1), 7) for s in (-1, 1)]; c.lathe([(.0, -.035), (.19, -.035), (.205, -.015), (.19, -.012), (0, -.02)], "wood_dark", 12, (0, 0, 0)); c.put(shade=False)
c = it("rooster_item"); c.sheet(lambda u, v: (.065*math.sin(v*pi)**.6*math.cos(u*2*pi), -.10+.22*v, .06+.075*math.sin(v*pi)**.6*math.sin(u*2*pi)+.05*v), 8, 6, "fur"); c.tube([(0, -.07, .09), (0, -.12, .19), (0, -.135, .24)], .030, "c_orange", 6).tube([(0, -.13, .245), (0, -.19, .235)], .012, "c_yellow", 5); [c.face([(0, -.16+.022*k, .262), (0, -.145+.022*k, .262), (0, -.150+.022*k, .305-.006*k)], "c_red").face([(0, -.16+.022*k, .262), (0, -.150+.022*k, .305-.006*k), (0, -.145+.022*k, .262)], "c_red") for k in range(3)]; [c.tube([(s*.02, .10, .10), (s*.03, .20, .24), (s*.05, .27, .16), (s*.05, .28, .06)], .012, "c_black" if s else "c_green", 4) for s in (-1, 0, 1)]; [c.tube([(s*.03, 0, .0), (s*.03, .0, -.05)], .008, "c_yellow", 4) for s in (-1, 1)]; c.put(shade=False)
c = it("censer_item"); c.lathe([(.0, -.03), (.055, -.03), (.085, .03), (.075, .07), (.06, .07), (.0, .055)], "bronze", 10, (0, 0, 0)); [c.tube([(.02*math.cos(k*2.1), .02*math.sin(k*2.1), .05), (.04*math.cos(k*2.1), .04*math.sin(k*2.1), .22)], .0035, "c_red", 4).box((.04*math.cos(k*2.1), .04*math.sin(k*2.1), .22), (.008, .008, .010), "ember") for k in range(3)]; c.put(shade=False)
c = it("parasolup_item"); c.tube([(0, 0, -.35), (0, -.03, .95)], .012, "bamboo_stem", 5).sheet(lambda u, v: (.44*math.cos(u*2*pi)*v, -.03+.44*math.sin(u*2*pi)*v, .97-.17*v*v), 12, 3, "robe_red").sheet(lambda u, v: ((.44+.01*math.sin(u*24*pi))*math.cos(u*2*pi), -.03+(.44+.01*math.sin(u*24*pi))*math.sin(u*2*pi), .80-.10*v), 24, 1, "robe_red"); c.put(shade=False)
c = it("horn_item"); c.tube([(0, .02, .02), (0, -.20, -.06)], .010, "wood_dark", 6); c.sheet(lambda u, v: ((.012+.045*v*v)*math.cos(u*2*pi), -.20-.09*v, -.06-.035*v+(.012+.045*v*v)*math.sin(u*2*pi)), 9, 3, "bronze"); c.put(shade=False)
c = it("drumlet_item"); c.lathe([(.0, -.075), (.13, -.075), (.155, 0), (.13, .075), (.0, .075)], ["c_cream", "c_red", "c_red", "c_cream"], 12, (0, -.10, -.06)); c.put(shade=False)
c = it("sedan_item"); c.tube([(-.62, 0, 0), (.62, 0, 0)], .02, "bamboo_stem", 6); c.put(shade=False)                     # only the pole: what hangs from it is hung by the game
c = it("gongbox_item"); [c.box((x, y, 0), (.05, .05, .62), "wood_dark") for x in (-.24, .24) for y in (-.24, .24)]; c.box((0, 0, .0), (.54, .54, .06), "wood_dark").box((0, 0, .58), (.60, .60, .05), "robe_red"); c.sheet(lambda u, v: (.34*(1-v)*(1 if math.cos(u*2*pi) > 0 else -1)*min(1, abs(math.cos(u*2*pi))*1.5), .34*(1-v)*(1 if math.sin(u*2*pi) > 0 else -1)*min(1, abs(math.sin(u*2*pi))*1.5), .63+.24*v**.7), 12, 4, "robe_red"); [c.face([(x, y, .05), (-y, x, .05), (-y, x, .58), (x, y, .58)], "robe_red") for x, y in ((-.24, .24), (.24, .24), (.24, -.24))]; c.put(shade=False)
c = it("tibook_item"); c.box((0, 0, 0), (.16, .21, .012), "labels"); c.put(shade=False)
finish("items", keep=KP, merge_=False)
