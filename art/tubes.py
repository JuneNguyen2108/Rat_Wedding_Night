"""Crooked pipes and tunnels for Chapter 3 (drain.py, burrow.py): a path in three dimensions becomes a tube; the same path goes to the game, which makes the walls to bump into from it (Place.gallery)."""
import math
from mathutils import Vector
import kit, parts
from parts import *
from kit import *
pi = math.pi
pi = math.pi
def smooth(P, times=3):                                  # corners become bends; the two ends stay where they are
    P = [Vector(p) for p in P]
    for _ in range(times):
        Q = [P[0]]
        for a, b in zip(P, P[1:]): Q += [a.lerp(b, .25), a.lerp(b, .75)]
        P = [Q[0], *Q[2:-2], P[-1]] if len(Q) > 5 else Q + [P[-1]]
    R = [P[0]]                                           # even steps of about 70 cm
    for p in P[1:]:
        if (p-R[-1]).length > .68: R.append(p)
    R[-1] = P[-1] if (R[-1]-P[-1]).length < .5 else R[-1]
    if (R[-1]-P[-1]).length > .01: R.append(P[-1])
    return R
def length(P): return sum((b-a).length for a, b in zip(P, P[1:]))
def frames(P):                                           # at each point: where "right" is
    F = []
    for i in range(len(P)): d = P[min(i+1, len(P)-1)]-P[max(i-1, 0)]; d.z = 0; d.normalize(); F.append(Vector((d.y, -d.x, 0)))
    return F
def skin(name, P, ring, n, mat, put=True, **kw):         # ring(t 0..1 across, s metres along, i) -> (right, up)
    F = frames(P); L = [0]
    for a, b in zip(P, P[1:]): L.append(L[-1]+(b-a).length)
    o = O(nm(name)); m = len(P)-1
    def f(u, v): i = min(m, int(round(u*m))); r, z = ring(v, L[i], i); w = P[i]+F[i]*r; return (w.x, w.y, P[i].z+z)
    o.sheet(f, m, n, mat); return o.put(**kw) if put else o
def flat(P, half, top, s0=0.0, **kw):                    # for the json
    return {"p": [[round(q.x, 3), round(q.y, 3), round(q.z, 3)] for q in P], "half": half, "top": top, "s": round(s0, 3), **kw}
