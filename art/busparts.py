"""The outside of an old 29-seat coach, front towards -y, origin on the ground at its middle. Door on its right (-x)."""
from parts import *
def coach(k, M, name=None, door_open=False, rack=True, near=True):
    o = O(name or nm("coach")); W, L2, F0, R1 = 1.18, 3.6, .55, 2.75; sd, fr = f"bus_side{k}", f"bus_front{k}"; body = ["c_cream", "c_yellow", "c_teal"][k]
    uv = lambda y, z, s: ((y+L2)/(2*L2)*(1 if s < 0 else -1)*1.0, .0 + (z-F0)/(1.55-F0)*.52)
    for s in (-1, 1):
        cuts = [-L2, -3.05, -2.2, -1.2, 0, 1.2, 2.4, L2]
        for a, b in zip(cuts, cuts[1:]):
            if s < 0 and a == -3.05 and door_open: o.face([(s*W, a, F0), (s*W, b, F0), (s*(W-.35), b, F0-.0), (s*(W-.35), a, F0)], "soot"); o.face([(s*(W-.36), a, F0), (s*(W-.36), b, F0), (s*(W-.36), b, R1-.45), (s*(W-.36), a, R1-.45)], "soot"); [o.box((s*(W-.18), (a+b)/2, F0-.02+q*.0), (.36, b-a, .03), "tin") for q in (0,)]; continue
            o.face([(s*W, a, F0), (s*W, b, F0), (s*W, b, 1.55), (s*W, a, 1.55)], sd, [uv(a, F0, s), uv(b, F0, s), uv(b, 1.55, s), uv(a, 1.55, s)])
        for a, b in zip(cuts, cuts[1:]):                                         # window band, with pillars
            if s < 0 and a == -3.05 and door_open: continue
            o.face([(s*W, a+.07, 1.62), (s*W, b-.07, 1.62), (s*(W-.05), b-.07, 2.25), (s*(W-.05), a+.07, 2.25)], "soot"); o.face([(s*(W+.004), a+.12, 1.66), (s*(W+.004), (a+b)/2-.03, 1.66), (s*(W-.042), (a+b)/2-.03, 2.21), (s*(W-.042), a+.12, 2.21)], "glass")
            for y0, y1 in ((a, a+.07), (b-.07, b)): o.face([(s*W, y0, 1.55), (s*W, y1, 1.55), (s*(W-.05), y1, 2.3), (s*(W-.05), y0, 2.3)], body)
            o.face([(s*W, a, 1.55), (s*W, b, 1.55), (s*W, b, 1.62), (s*W, a, 1.62)], body); o.face([(s*(W-.05), a, 2.25), (s*(W-.05), b, 2.25), (s*(W-.05), b, 2.38), (s*(W-.05), a, 2.38)], body)
            if near and R.random() < .6: q = b-.12-R.uniform(.1, .4); o.face([(s*(W+.006), q, 1.7), (s*(W+.006), b-.12, 1.7), (s*(W-.04), b-.12, 2.22), (s*(W-.04), q, 2.22)], "bus_curtain")
        prof = [(W-.05, 2.38), (W-.16, 2.58), (W-.45, 2.70), (0, R1)]
        for (x0, z0), (x1, z1) in zip(prof, prof[1:]): o.face([(s*x0, -L2, z0), (s*x0, L2, z0), (s*x1, L2, z1), (s*x1, -L2, z1)], body)
    for y, sg in ((-L2, -1), (L2, 1)):
        o.face([(-W, y, F0), (W, y, F0), (W, y, 1.55), (-W, y, 1.55)][::-sg], fr if sg < 0 else body, ([(0, 0), (1, 0), (1, .60), (0, .60)] if sg < 0 else None))
        o.face([(-W+.02, y, 1.55), (W-.02, y, 1.55), (W-.10, y-sg*.12, 2.36), (-W+.10, y-sg*.12, 2.36)][::-sg], "soot"); [o.face([(q*.06, y+sg*.006, 1.62), (q*1.06, y+sg*.006, 1.62), (q*1.0, y+sg*.006-sg*.105, 2.30), (q*.06, y+sg*.006-sg*.105, 2.30)], "glass") for q in (-1, 1)]
        o.face([(-W+.1, y-sg*.12, 2.36), (W-.1, y-sg*.12, 2.36), (W-.45, y-sg*.12, 2.70), (0, y-sg*.12, R1), (-W+.45, y-sg*.12, 2.70)][::-sg], body)
    o.box((0, -L2+.05, 2.42), (1.3, .10, .24), "soot", {"front": (fr, (.273, .81, .727, .97))}); o.box((0, -L2-.06, F0-.10), (2.3, .14, .2), "steel"); o.box((0, L2+.06, F0-.10), (2.3, .14, .2), "steel"); [o.box((q*.95, L2+.01, .85), (.18, .03, .12), "c_red") for q in (-1, 1)]; o.box((0, 0, F0-.12), (2*W-.1, 2*L2-.1, .14), "soot")
    for y in (-2.35 if False else -1.75, 2.0):
        for s in (-1, 1): Mx = at(s*(W-.12), y, .42, ry=90); q = O("w"); q.lathe([(.42, -.13), (.42, .13)], "c_black", 14); q.lathe([(.22, -.15), (.24, .15)], "c_grey", 10); [o.face([Mx @ Vector(q.v[i]) for i in f], m, [q.uv[n+t] for t in range(len(f))]) for f, m, n in zip(q.f, q.m, [sum(len(g) for g in q.f[:i]) for i in range(len(q.f))])]
    for s in (-1, 1): o.tube([(s*(W-.05), -L2+.05, 2.3), (s*(W+.22), -L2-.22, 2.25), (s*(W+.24), -L2-.24, 1.95)], .014, "c_black", 4); o.box((s*(W+.24), -L2-.24, 1.72), (.16, .03, .28), "c_black")
    o.tube([(-.75, -L2-.02, 1.60), (-.2, -L2+.05, 1.95)], .008, "c_black", 3); o.tube([(.3, -L2-.02, 1.60), (.85, -L2+.05, 1.95)], .008, "c_black", 3)
    if rack:
        [o.tube([(s*.85, -2.2, 2.86), (s*.85, 3.0, 2.86)], .015, "steel", 4) for s in (-1, 1)]; [o.tube([(-.85, y, 2.70), (-.85, y, 2.86), (.85, y, 2.86), (.85, y, 2.70)], .012, "steel", 4) for y in (-2.2, -.4, 1.3, 3.0)]
        for i in range(8 if k == 0 else 5): y = -1.8+i*.6; o.box((j(.4), y, 2.74), (R.uniform(.4, .7), .5, R.uniform(.22, .5)), R.choice(["blanket_army", "wood_pale", "c_brown", "c_blue", "mat_sedge", "c_cream"]), top=R.uniform(.8, 1))
        if k == 0: o.tube([(.3, 2.6, 2.95), (.32, 1.4, 3.0)], .03, "wood", 5)
    return o.put(M)
