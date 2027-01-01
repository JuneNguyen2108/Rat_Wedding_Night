"""The plan of the maze (Chapter 2, scene 23b) -> godot/data/maze.json.   python -X utf8 art/maze_plan.py [picture.png]
The right way is, metre for metre, the 18 strokes of the two characters he copied on the blackboard (stroke_pad.gd S), in the order of writing. Where the chalk leaves the board
a black cloth hangs: he goes in there and comes out where the next stroke begins. Only when that way is whole are the false ones added: dead ends, sewn-up curtains, rings, and some that come back."""
import re, json, math, random, os, sys
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); K = .30; HW = 1.08; G = random.Random(20270101)
src = open(R + "/godot/scripts/stroke_pad.gd", encoding="utf-8").read(); S = json.loads(re.search(r"const S := (\[.*?\]\])\n", src, re.S).group(1))
S = [[((x-128)*K, (y-52)*K) for x, y in s] for s in S]; assert len(S) == 18
sub = lambda a, b: (a[0]-b[0], a[1]-b[1]); add = lambda a, b, k=1: (a[0]+b[0]*k, a[1]+b[1]*k); ln = lambda a: math.hypot(*a); dot = lambda a, b: a[0]*b[0]+a[1]*b[1]; dist = lambda a, b: ln(sub(a, b))
def unit(a): l = ln(a) or 1; return a[0]/l, a[1]/l
def near(p, a, b): d = sub(b, a); t = max(0, min(1, dot(sub(p, a), d)/(dot(d, d) or 1))); return dist(p, add(a, d, t)), t
def cross(a, b, c, d):                                    # where two pieces meet, or None
    r, s = sub(b, a), sub(d, c); k = r[0]*s[1]-r[1]*s[0]
    if abs(k) < 1e-9: return None
    q = sub(c, a); t = (q[0]*s[1]-q[1]*s[0])/k; u = (q[0]*r[1]-q[1]*r[0])/k; return add(a, r, t) if -1e-6 <= t <= 1+1e-6 and -1e-6 <= u <= 1+1e-6 else None
true = [(s[i], s[i+1]) for s in S for i in range(len(s)-1)]; segs = [(a, b, "true") for a, b in true]
def gap(a, b, c, d): return 0 if cross(a, b, c, d) else min(near(a, c, d)[0], near(b, c, d)[0], near(c, a, b)[0], near(d, a, b)[0])
# strokes that nearly touch would open into each other by a slit: make a real opening of it
for i, (a, b) in enumerate(true):
    for c, d in true[:i]:
        g = gap(a, b, c, d)
        if .05 < g < 2*HW+.25:
            o = min(((near(a, c, d), a, c, d), (near(b, c, d), b, c, d), (near(c, a, b), c, a, b), (near(d, a, b), d, a, b)), key=lambda q: q[0][0]); p = o[1]; q = add(o[2], sub(o[3], o[2]), o[0][1]); segs.append((p, q, "near"))
X0, X1 = min(p[0] for s in S for p in s)-7, max(p[0] for s in S for p in s)+7; Y0, Y1 = min(p[1] for s in S for p in s)-7, max(p[1] for s in S for p in s)+7
CL = 2*HW+.34
def clear(p, q, skip, start=True, end=False):             # may a cloth way run here without breaking into another one?
    L = dist(p, q); n = int(L/.3)+1; d = unit(sub(q, p)); lo = CL if start else 0; hi = L-CL if end else L
    for k in range(n+1):
        t = L*k/n; w = add(p, d, t)
        if not (X0 < w[0] < X1 and Y0 < w[1] < Y1): return False
        for m, (a, b, _) in enumerate(segs):
            if near(w, a, b)[0] < CL and not (m in skip[0] and t < skip[2]) and not (m in skip[1] and t > L-skip[3]): return False
    return True
def on(p): return [m for m, (a, b, _) in enumerate(segs) if near(p, a, b)[0] < .06]
def reach(m, d): e = unit(sub(segs[m][1], segs[m][0])); s = abs(d[0]*e[1]-d[1]*e[0]); return s
DIR = [(math.cos(k*math.pi/4), math.sin(k*math.pi/4)) for k in range(8)]
def fan(p, d, s):                                         # the narrowest angle to what already leaves from here (as a cosine)
    return max([dot(d, unit(sub(e, p))) for m in s for e in segs[m][:2] if dist(e, p) > .1] or [0])
def grow(p, d, L, kind):
    s = on(p); f = fan(p, d, s)
    if f > .62: return False
    w = math.sqrt(1-max(0, f)**2)
    q = add(p, d, L)
    if not clear(p, q, (s, [], CL/w+.05, 0)): return False
    segs.append((p, q, kind)); return True
def point(m, r): a, b, _ = segs[m]; L = dist(a, b); return add(a, unit(sub(b, a)), r*L)
n_true = len(segs)
for a in range(50000):                                    # first many ways off the strokes, then ways off the false ways
    m = G.randrange(n_true) if a < 9000 or G.random() < .2 else G.randrange(len(segs)); r = G.choice((0, 1, G.random(), G.random(), G.random())); grow(point(m, r), G.choice(DIR), G.choice((4.2, 5.4, 6.8, 8.4)) if a < 30000 else G.choice((3.8, 5.0)), "false")
def dead(p, but): return not any(near(p, a, b)[0] < .2 for m, (a, b, _) in enumerate(segs) if m != but)
rings = back = 0
for m in range(len(segs)-1, n_true-1, -1):                # some dead ends break through into another way: rings, and roads back to the right one
    a, b, _ = segs[m]
    for p in (a, b):
        if not dead(p, m) or not on(p): continue
        best = None
        for d in DIR:
            for j, (c, e, k) in enumerate(segs):
                if j == m: continue
                x = cross(p, add(p, d, 7), c, e)
                if x and dist(p, x) > CL and fan(p, d, [m]) < .2 and reach(j, d) > .7 and (not best or dist(p, x) < best[0]) and clear(p, x, ([m], on(x), CL, CL/reach(j, d)+.05)): best = (dist(p, x), x, k)
        if best and G.random() < .8: segs.append((p, best[1], "ring")); rings += 1; back += best[2] == "true"
for a in range(9000):                                     # and from the strokes straight into a false way: whoever goes wrong there may come out right
    m = G.randrange(n_true); p = point(m, G.random()); d = G.choice(DIR); s = on(p); f = fan(p, d, s)
    if f > .62: continue
    hit = sorted((dist(p, x), j, x) for j, (c, e, k) in enumerate(segs) if j not in s for x in [cross(p, add(p, d, 9), c, e)] if x)
    if hit and hit[0][0] > CL+.6 and reach(hit[0][1], d) > .6 and segs[hit[0][1]][2] != "true" and clear(p, hit[0][2], (s, on(hit[0][2]), CL/math.sqrt(1-max(0, f)**2)+.05, CL/reach(hit[0][1], d)+.05)): segs.append((p, hit[0][2], "ring")); rings += 1; back += 1
# ---------- the net of ways ----------
N = []
def node(p):
    for i, q in enumerate(N):
        if dist(p, q) < .12: return i
    N.append(p); return len(N)-1
E = {}
for i, (a, b, k) in enumerate(segs):
    P = [a, b]+[x for j, (c, d, _) in enumerate(segs) if j != i for x in [cross(a, b, c, d)] if x]+[p for c, d, _ in segs for p in (c, d) if near(p, a, b)[0] < .06]; P = sorted({node(p) for p in P}, key=lambda q: dist(N[q], a))
    for u, v in zip(P, P[1:]):
        e = (min(u, v), max(u, v)); E[e] = "true" if k == "true" or E.get(e) == "true" else k
AD = {i: [] for i in range(len(N))}; [(AD[u].append(v), AD[v].append(u)) for u, v in E]
def dist_to(p): return min(near(p, a, b)[0] for a, b in true)
C = []                                                     # curtains: x, z, the way one goes through, kind (0 opens, 1 sewn up)
for i, A in AD.items():
    if len(A) < 3: continue
    D = [unit(sub(N[j], N[i])) for j in A]
    for d, j in zip(D, A):
        t = [math.acos(max(-1, min(1, dot(d, e)))) for e in D if e != d]; r = max([HW/math.tan(q/2) for q in t]+[.3])+.12
        if r > 2.9 or dist(N[i], N[j]) < r+.55: continue
        p = add(N[i], d, r)
        far = 7.0 if E[(min(i, j), max(i, j))] == "true" else 1.3             # few curtains on the right way, long runs between them
        if any(dist(p, (c[0], c[1])) < (far if c[4] else 1.3) for c in C): continue
        sewn = len(AD[j]) == 1 and E[(min(i, j), max(i, j))] != "true" and G.random() < .55; C.append([round(p[0], 3), round(p[1], 3), round(math.atan2(d[0], d[1]), 4), int(sewn), int(far > 2)])
out = []
for s in S:                                               # for every stroke: its points, its length, the curtains on it, and whether its end is a dead end
    L = sum(dist(a, b) for a, b in zip(s, s[1:])); cu = []
    for i, c in enumerate(C):
        t = 0
        for a, b in zip(s, s[1:]):
            g, u = near((c[0], c[1]), a, b)
            if g < .3 and abs(dot(unit(sub(b, a)), (math.sin(c[2]), math.cos(c[2])))) > .8: cu.append([round(t+u*dist(a, b), 2), i])
            t += dist(a, b)
    e = min(range(len(N)), key=lambda q: dist(N[q], s[-1])); out.append({"p": [[round(x, 3), round(y, 3)] for x, y in s], "len": round(L, 2), "curtains": sorted(cu), "dead": len(AD[e]) == 1})
ends = [i for i in AD if len(AD[i]) == 1 and dist_to(N[i]) > 1.2]; W = []
KIND = ["horse", "altar", "chairs", "wreath", "coffin", "servant", "wreath", "servant"]; G.shuffle(ends)
for q, i in enumerate(ends): d = unit(sub(N[AD[i][0]], N[i])); p = add(N[i], d, -.30); W.append([KIND[q % 8], round(p[0], 3), round(p[1], 3), round(math.atan2(d[0], d[1]), 4)])
LA = []                                                    # storm lanterns on the walls
for (u, v) in sorted(E):
    L = dist(N[u], N[v]); n = int(L/2.6); d = unit(sub(N[v], N[u])); nn = (-d[1], d[0])
    for k in range(n): s = G.choice((-1, 1)); p = add(add(N[u], d, L*(k+.5)/n), nn, s*(HW-.16)); (not any(dist(p, (c[0], c[1])) < .6 for c in C) and all(near(p, *q[:2])[0] > HW-.2 for q in segs if near(p, *q[:2])[0] < HW-.2)) and LA.append([round(p[0], 3), round(p[1], 3)])
LA = [q for q in LA if min(near(q, N[u], N[v])[0] for u, v in E) > HW-.25][::2]
json.dump({"half": HW, "box": [round(q, 2) for q in (X0-2, Y0-2, X1+2, Y1+2)], "strokes": out, "edges": [[*(round(c, 3) for c in N[u]), *(round(c, 3) for c in N[v]), int(k == "true")] for (u, v), k in E.items()], "curtains": C, "things": W, "lanterns": LA}, open(R + "/godot/data/maze.json", "w"))
# ---------- is it whole? ----------
for s in S:
    for a, b in zip(s, s[1:]):
        for k in range(21): p = add(a, sub(b, a), k/20); assert min(near(p, N[u], N[v])[0] for u, v in E) < .01
seen = {0}; todo = [0]
while todo:
    for j in AD[todo.pop()]:
        if j not in seen: seen.add(j); todo.append(j)
T = sum(q["len"] for q in out); F = sum(dist(N[u], N[v]) for (u, v), k in E.items() if k != "true")
print(f"right way {T:.0f} m in 18 strokes; false ways {F:.0f} m, {len(segs)-n_true} of them, {rings} rings ({back} back to the right way), {len(ends)} dead ends, {sum(c[3] for c in C)} sewn of {len(C)} curtains, {len(LA)} lanterns; one net: {len(seen) == len(N)}; curtains on strokes {[len(q['curtains']) for q in out]}; dead stroke ends {[i+1 for i, q in enumerate(out) if q['dead']]}")
if len(sys.argv) > 1:
    from PIL import Image, ImageDraw
    Z = 20; I = Image.new("RGB", (int((X1-X0+4)*Z), int((Y1-Y0+4)*Z)), (40, 6, 6)); D = ImageDraw.Draw(I); q = lambda p: ((p[0]-X0+2)*Z, (p[1]-Y0+2)*Z)
    for (u, v), k in E.items():
        D.line([q(N[u]), q(N[v])], fill=(150, 120, 90), width=int(2*HW*Z)); [D.ellipse([q(p)[0]-HW*Z, q(p)[1]-HW*Z, q(p)[0]+HW*Z, q(p)[1]+HW*Z], fill=(150, 120, 90)) for p in (N[u], N[v])]
    for a, b in true: D.line([q(a), q(b)], fill=(255, 255, 255), width=5)
    for i, s in enumerate(S): D.text(q(s[0]), str(i+1), fill=(0, 0, 255))
    for c in C: d = (math.cos(c[2])*HW, -math.sin(c[2])*HW); D.line([q(add(c[:2], d)), q(add(c[:2], d, -1))], fill=(0, 0, 0) if c[3] else (220, 30, 20), width=4)
    for l in LA: D.ellipse([q(l)[0]-4, q(l)[1]-4, q(l)[0]+4, q(l)[1]+4], fill=(255, 200, 0))
    I.save(sys.argv[1])
