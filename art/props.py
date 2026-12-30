"""Things found in a Hanoi student dormitory of 2006. Every function builds one object and places it."""
from kit import *
O = Obj; H = 3.25; N = {}
def nm(b): N[b] = N.get(b, 0) + 1; return b if N[b] == 1 else f"{b}_{N[b]}"
def new(b): return O(nm(b))
def j(a=4): return R.uniform(-a, a)
def frame(name, x0, x1, z0, z1, y, t=.07, dep=.16, mat="wood_green"):
    o = O(name); [o.box((x, y, z0), (t, dep, z1-z0), mat) for x in (x0+t/2, x1-t/2)]; [o.box(((x0+x1)/2, y, z), (x1-x0, dep, t), mat) for z in (z0, z1-t)]; return o
def shutter(name, w, h, M, mat="wood_green"):
    o = O(name); t = .055
    for x in (t/2, w-t/2): o.box((x, 0, 0), (t, .035, h), mat)
    for z in (0, h*.33, h*.66, h-t): o.box((w/2, 0, z), (w, .035, t), mat)
    for k in range(3): 
        if k != 1 or "broken" not in name: o.box((w/2, 0, h*(k*.33)+.05), (w-.08, .006, h*.29), "glass")
        else: o.box((w/2, -.01, h*.36), (w-.05, .004, h*.28), "p_news1", {"front": ("p_news1", (0,0,1,1)), "back": ("p_news1", (0,0,1,1))})
    o.tube([(w-.03, -.03, h*.5), (w-.03, -.05, h*.5), (w-.03, -.05, h*.42)], .006, "rust", 4); return o.put(M)
def drape(o, x0, x1, z1, z0, y, mat, folds=5, amp=.035, sag=0): return o.sheet(lambda u, v: (x0+(x1-x0)*u*(1-.12*v), y+amp*math.sin(u*folds*2*pi)*(.4+.6*v), z1-(z1-z0)*v - sag*math.sin(u*pi)), folds*3, 4, mat)
def garment(name, M, mat, w=.46, h=.62, sleeve=.17, front=None, long=False):   # shirt on a wire hanger; hook at the origin
    o = O(nm(name)); o.tube([(0, 0, .0), (.015, 0, .03), (-.01, 0, .05)], .004, "steel", 4); z = -.03; sl = .5 if long else .22
    body = [(-w*.13, z+.01), (w*.13, z+.01), (w*.5, z-.07), (w*.47, z-.07-sl*.8), (w*.44, z-h), (-w*.44, z-h), (-w*.47, z-.07-sl*.8), (-w*.5, z-.07)]
    for s in (1, -1):
        P = [(x, -s*(.026 if abs(x) < w*.45 else .012), q) for x, q in body]; m = front or mat; fm = lambda x, q: ((x/w+.5) if s > 0 else (.5-x/w), 1+(q-z-.01)/h)
        uv = [fm(x, q) for x, q in body] if front and s > 0 else [((x/w+.5)*.9, (q-z)/h*.9) for x, q in body]; o.face(P[::-1] if s > 0 else P, m if s > 0 else mat, uv[::-1] if s > 0 else uv)
        a = w*.5; arm = [(a, z-.07), (a+sleeve*.55, z-.07-sl*.85), (a+sleeve*.05, z-.07-sl), (a-.02, z-.2)]
        for k in (1, -1): Q = [(k*x, -s*.028, q) for x, q in arm]; o.face(Q if (s*k > 0) == False else Q[::-1], mat)
    return o.put(M)
def trousers(M, mat="trousers"): o = new("trousers"); [o.box((s*.095, 0, -.95), (.15, .035, .82), mat, top=1.12) for s in (1, -1)]; o.box((0, 0, -.16), (.36, .045, .14), mat); o.tube([(-.16, 0, -.03), (.16, 0, -.03)], .004, "steel", 4); return o.put(M)
def book(M, k, w=.15, d=.21, t=.025, cover=None):
    o = new("book"); c = cell(4+(cover if cover is not None else k % 4), 4, 2); s = (k%8/8, .5, (k%8+1)/8, 1); base = ["c_brown", "c_blue", "c_yellow", "c_green"][k % 4]
    o.box((0, 0, 0), (w, d, t), base, {"top": ("books", c), "left": ("books", [(s[2], s[3]), (s[2], s[1]), (s[0], s[1]), (s[0], s[3])]), "front": ("pages", None), "back": ("pages", None), "right": ("pages", None)}); return o.put(M)
def standing(M, k, h=.21, d=.15, t=.028):
    o = new("book"); s = (k%8/8, .5, (k%8+1)/8, 1); base = ["c_brown", "c_blue", "c_yellow", "c_green", "c_grey", "c_cream", "c_orange", "c_black"][k%8]; return o.box((0, 0, 0), (t, d, h), base, {"front": ("books", s), "top": ("pages", None), "back": ("pages", None)}).put(M)
def stack(x, y, z, n, rz=0):
    for i in range(n): t = R.uniform(.014, .04); book(at(x+j(.01), y+j(.01), z, rz=rz+j(14)), R.randrange(8), R.uniform(.13, .17), R.uniform(.19, .24), t); z += t
    return z
def row(x, y, z, n, rz=0, lean=True):
    a = math.radians(rz); q = 0
    for i in range(n): t = R.uniform(.018, .042); q += t/2; standing(at(x+math.cos(a)*q, y+math.sin(a)*q, z, ry=(9 if lean and i == n-1 else 0), rz=rz), R.randrange(8), R.uniform(.18, .24), R.uniform(.13, .17), t); q += t/2 + .001
def cup(M, mat="c_white", r=.036, h=.08, b="cup"): return new(b).lathe([(r*.8, 0), (r, h), (r*.88, h), (r*.7, .012), (0, .012)], [mat, mat, mat, "c_brown"], 8, caps=False).put(M)
def bowl(M, mat="c_white", r=.075, inside=None): return new("bowl").lathe([(r*.45, 0), (r*.5, .012), (r, .06), (r*.93, .06), (r*.6, .025), (0, .022)], ["c_blue", mat, mat, mat, inside or mat], 10, caps=False).put(M)
def bottle(M, mat, cap="c_red", r=.034, h=.24, label=None, b="bottle"): return new(b).lathe([(r, 0), (r, h*.62), (r*.42, h*.8), (r*.38, h*.9), (r*.45, h*.9), (r*.45, h)], [mat, mat, mat, cap, cap], 8, uv=(0, cell(label), "labels") if label is not None else None).put(M)
def can(M, k, r=.05, h=.12, mat="tin", b="can"): return new(b).lathe([(r, 0), (r, h)], mat, 10, uv=(0, cell(k), "labels")).put(M)
def carton(M, d, k, mat="c_cream", b="carton"): c = ("labels", cell(k)); return new(b).box((0, 0, 0), d, mat, {"front": c, "top": c, "back": c}).put(M)
def noodle(M): return new("noodle_pack").box((0, 0, 0), (.115, .10, .026), "c_red", {"top": ("labels", cell(0))}, .94).put(M)
def paper(b, M, tex, w, h, curl=.012): return O(nm(b)).sheet(lambda u, v: ((u-.5)*w, -.004-curl*max(0, (abs(u-.5)*2)**4*(1-v)**2), (v-1)*h), 5, 3, tex, (0,0,1,1)).put(M)       # hangs from its top edge
def tack(M): return new("tack").box((0, -.004, -.006), (.014, .006, .012), R.choice(["c_red", "c_yellow", "c_blue", "c_white"])).put(M)
def poster(b, side, s, z, tex, w, h, r=None):      # side l r b f: which wall; s = position along it
    r = j(3) if r is None else r; M = {"l": at(-1.985, s, z, rz=90), "r": at(1.985, s, z, rz=-90), "b": at(s, 3.485, z), "f": at(s, -3.485, z, rz=180)}[side] @ rot(0, r, 0); o = paper(b, M, tex, w, h); [tack(M @ at(x, -.004, -.012)) for x in (-w/2+.014, w/2-.014)]; return o
def sandal(M, mat, pair=True):
    for s in (1, -1):
        o = new("sandal"); o.sheet(lambda u, v: ((u-.5)*.095*(1-.25*abs(v-.35)), (v-.5)*.25, .016+.012*max(0, .35-v)), 3, 4, mat).box((0, -.0, 0), (.085, .23, .015), "c_black", top=.96); o.tube([(-.042, .02, .02), (-.02, .06, .055), (.02, .06, .055), (.042, .02, .02)], .008, mat, 4); o.put(M @ at(s*.062, j(.03), 0, rz=j(12)))
def shoe(M, mat="c_black", sole="c_white"):
    for s in (1, -1): o = new("shoe"); o.box((0, 0, 0), (.09, .27, .025), sole); o.box((0, .06, .025), (.084, .13, .07), mat, top=.8); o.box((0, -.065, .025), (.084, .125, .04), mat, top=.82); [o.box((0, -.02-k*.025, .066+.008*(2-k)), (.05, .008, .006), "c_white") for k in range(3)]; o.put(M @ at(s*.06, j(.02), 0, rz=j(9)))
def cable(b, pts, mat="c_black", r=.005): return O(nm(b)).tube(pts, r, mat, 4).put()
def strip(M, n=4):                                 # extension lead with plugs in it
    new("extension").box((0, 0, 0), (.06*n+.05, .06, .032), "c_white", {"top": ("labels", cell(8))} if n < 2 else None).put(M)
    for i in range(n):
        x = -.03*(n-1)+i*.06; new("socket").box((x, 0, .032), (.05, .05, .003), "c_white", {"top": ("labels", cell(8))}).put(M)
        if i != n-2: new("plug").box((x, 0, .035), (.032, .028, .034), R.choice(["c_black", "c_white", "c_grey"]), top=.8).put(M)
def socket(M): return new("wall_socket").box((0, -.02, 0), (.09, .025, .09), "c_white", {"front": ("labels", cell(8))}).put(M)
def towel(M, mat, w=.32, h=.62): return new("towel").sheet(lambda u, v: ((u-.5)*w*(1-.05*math.sin(v*3)), .012*math.sin(u*9), -abs(v-.42)*h*1.0 + (0 if v < .42 else 0)), 5, 8, mat).put(M) if False else new("towel").sheet(lambda u, v: ((u-.5)*w, (-.014 if v < .5 else .014)+.012*math.sin(u*9), -abs(v-.5)*2*h*(1 if v < .5 else .75)), 5, 6, mat).put(M)
def basin(M, mat, r=.2, h=.12): return new("basin").lathe([(r*.72, 0), (r, h), (r*1.06, h), (r*1.06, h-.012), (r*.96, h-.004), (r*.68, .012), (0, .012)], mat, 12, caps=False).put(M)
def bucket(M, mat): return new("bucket").lathe([(.1, 0), (.14, .26), (.148, .26), (.13, .25), (.095, .012), (0, .012)], mat, 10, caps=False).tube([(-.14, 0, .25), (-.1, .09, .19), (.1, .09, .19), (.14, 0, .25)], .005, "steel", 4).put(M)
def stool(M, mat):
    o = new("stool"); [o.box((x, y, 0), (.05, .05, .25), mat, top=.8) for x in (-.11, .11) for y in (-.11, .11)]; o.box((0, 0, .24), (.29, .29, .03), mat, top=.94); [o.box((0, y, .1), (.2, .02, .03), mat) for y in (-.11, .11)]; [o.box((x, 0, .1), (.02, .2, .03), mat) for x in (-.11, .11)]; return o.put(M, col=True)
def chair(M):
    o = new("chair"); [o.box((x, y, 0), (.035, .035, .44 if y < 0 else .9), "wood") for x in (-.18, .18) for y in (-.18, .18)]; o.box((0, 0, .43), (.42, .42, .025), "wood"); [o.box((0, .18, z), (.36, .02, .06), "wood") for z in (.58, .7, .82)]; [o.box((0, y, .2), (.34, .02, .03), "wood") for y in (-.18, .18)]; return o.put(M, col=True)
def pillow(M, mat): return new("pillow").sheet(lambda u, v: ((u-.5)*.5, (v-.5)*.34, .015+.085*(math.sin(u*pi)*math.sin(v*pi))**.45), 6, 5, mat).put(M)
def quilt(M, mat, w=.7, d=.42, h=.13, b="blanket"):   # folded
    o = new(b); z = 0
    for i in range(3): o.box((j(.012), j(.012), z), (w-i*.02, d-i*.015, h/3-.004), mat, top=.98); z += h/3
    return o.put(M)
def rumple(M, mat, w=.8, d=1.2, amp=.07, b="blanket", lump=None):
    p = [R.uniform(0, 6) for _ in range(5)]
    def f(u, v): e = min(1, 6*min(u, 1-u, v, 1-v)); z = .012+e*(amp*(.5+.5*math.sin(u*7+p[0]+v*3))*(.5+.5*math.sin(v*9+p[1]-u*2))+.02) + (lump(u, v) if lump else 0); return ((u-.5)*w+.03*math.sin(v*8+p[2]), (v-.5)*d+.03*math.sin(u*7+p[3]), z)
    return new(b).sheet(f, 9, 12, mat).put(M)
def bunk(tag, x, y, iron, s):                        # s = +1: open side looks to +x. Length along y 1.9, width .88, decks at .42 and 1.52
    w, l = .88, 1.9; o = O(tag+"_frame"); X = (x-w/2+.02, x+w/2-.02); Y = (y-l/2+.02, y+l/2-.02)
    for a in X:
        for b in Y: o.box((a, b, 0), (.04, .04, 2.0), iron)
    for z in (.36, 1.46):
        for a in X: o.box((a, y, z), (.03, l, .05), iron)
        for b in Y: o.box((x, b, z), (w, .03, .05), iron)
    for b in Y:
        for z in (.72, .92, 1.75, 1.95): o.box((x, b, z), (w-.05, .02, .02), iron)
        for a in (-.2, 0, .2): o.box((x+a, b, 1.5), (.015, .015, .46), iron)
    fr = x+s*(w/2-.02); [o.box((fr, y+.25, z), (.02, 1.36, .02), iron) for z in (1.68, 1.8)]; [o.box((fr, y+q, 1.5), (.015, .015, .3), iron) for q in (-.42, .25, .9)]
    for i in range(6): o.box((fr+s*.02, y-l/2+.26, .25+i*.25), (.02, .36, .025), iron)
    [o.box((fr+s*.02, y-l/2+.08+k*.36, .0), (.022, .022, 1.75), iron) for k in (0, 1)]; o.put(); solid(tag, None, (x, y, .37), (w, l, .1)); solid(tag+"_top", None, (x, y, 1.52), (w, l, .16)); [solid(tag+f"_post{k}", None, (x, b, 1.1), (w, .06, 1.8)) for k, b in enumerate(Y)]
    for z in (.41, 1.51):
        p = O(nm(tag+"_boards")); n = 6; [p.box((x-w/2+.07+k*(w-.14)/(n-1), y, z-.02), ((w-.14)/(n-1)-.012, l-.05, .02), "wood_pale") for k in range(n)]; p.put()
        new("sedge_mat").sheet(lambda u, v: (x+(u-.5)*(w-.08), y+(v-.5)*(l-.1), z+.006+.004*math.sin(v*21)+.012*(v > .97)), 5, 10, "mat_sedge", (0, 0, .9, 1.9)).put()
def shelf(M, w=.7, d=.17, mat="wood_pale"): o = new("wall_shelf").box((0, -d/2, 0), (w, d, .018), mat); [o.box((x, -.06, -.1), (.02, .12, .1), "rust", top=.6) for x in (-w*.36, w*.36)]; return o.put(M)
def mosquito(x, y, z, s, up):                         # net: tied up in a bundle, or hanging down
    c = new("net_cord"); [c.tube([(x+a, y+b, z+1.0), (x+a*1.0, y+b*1.05, z+1.1)], .004, "c_white", 4) for a in (-.4, .4) for b in (-.88, .88)]; c.put()
    if up: new("mosquito_net").sheet(lambda u, v: (x-s*.05+(v-.5)*.6, y+(u-.5)*1.72, z+.98-.13*math.sin(v*pi)-.03*math.sin(u*17)), 9, 4, "net").put()
    else:
        o = new("mosquito_net"); o.sheet(lambda u, v: (x+(u-.5)*.8, y+(v-.5)*1.76, z+1.0-.04*math.sin(u*pi)*math.sin(v*pi)), 4, 6, "net"); fr = x+s*.41
        o.sheet(lambda u, v: (fr+.02*math.sin(u*31)*v, y-.88+u*.8, z+1.0-v*.95), 9, 4, "net"); [o.sheet(lambda u, v, b=b: (x+(u-.5)*.8, y+b+.015*math.sin(u*20)*v, z+1.0-v*.95), 6, 4, "net") for b in (-.88, .88)]; o.put()
def table(b, x, y, w, d, h, mat, rz=0):
    o = O(b); o.box((0, 0, h-.035), (w, d, .035), mat); [o.box((a*(w/2-.05), c*(d/2-.05), 0), (.05, .05, h-.035), mat) for a in (1, -1) for c in (1, -1)]; [o.box((0, c*(d/2-.05), h-.12), (w-.12, .02, .085), mat) for c in (1, -1)]; [o.box((a*(w/2-.05), 0, h-.12), (.02, d-.12, .085), mat) for a in (1, -1)]; return o.put(at(x, y, 0, rz=rz), col=True)
