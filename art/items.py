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
finish("items", keep=KP, merge_=False)
