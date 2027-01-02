"""The score under every scene: each piece has layers of the same length that play together (Snd.score, Snd.tension):
a = always there, b = something is near, c = it has him. One small tune, A C D E D C D A, runs through all of them: the wedding, what his mother hummed, what the rat whistles.
Real instruments (Versilian and other CC0 samples): marimba as dan t'rung, flute as sao, harp as dan tranh, glockenspiel, violas, cellos, drums, a choir."""
import numpy as np
TRUNG = {41: 373582, 48: 373579, 55: 373585, 59: 373577, 65: 373583, 72: 373580, 79: 373586, 83: 373578, 89: 373584}
SAO = {60: 373305, 69: 373302, 72: 373294, 76: 373298, 81: 373290}
VLA = {50: 374444, 65: 374462, 72: 374443, 83: 374454}
SPIC = {52: 374410, 55: 374575, 57: 374544, 59: 374392, 62: 374538, 66: 374541, 69: 374534, 72: 374419, 76: 374399, 79: 374402, 83: 374393, 86: 374421}
TRANH = {45: 373555, 52: 373567, 55: 373572, 57: 373564, 59: 373559, 62: 373565, 69: 373556, 72: 373563, 76: 373568, 83: 373560}
CHUONG = {79: 373367, 84: 373364, 91: 373368, 96: 373365}
TREM = {62: 372845, 64: 373784, 69: 373792, 84: 374614}
CELLO = {47: 372854, 57: 372853, 60: 372857, 71: 372855}; PIZZ = {36: 372713, 50: 372728, 57: 372710, 40: 372730, 43: 372760}
OBOE = {58: 373665, 62: 373668, 65: 373671, 70: 373666, 74: 373669, 77: 373672, 82: 373667, 86: 373670}
M8 = [(69, 1), (72, .5), (74, .5), (76, 1.5), (74, .5), (72, .5), (74, .5), (69, 2)]                     # the tune
def register(m):
    S = m.sound; SR = m.SR; C = {}; db = m.db
    def smp(i):
        if i not in C: x = m.load(i); e = m.env(x); k = np.where(e > e.max()*.06)[0][0]; C[i] = m.lev(x[max(0, k*441-200):], -14)
        return C[i]
    def note(bank, n, d, rel=.12, att=.004, bend=0.0):
        b = min(bank, key=lambda q: abs(q-n)); x = smp(bank[b]); r = 2**((n-b)/12); k = int((d+rel)*SR); t = np.arange(k)/SR
        sp = r*2**(-bend*np.exp(-t/.06)/12); p = np.cumsum(sp); last = len(x)-2
        if p[-1] > last: p = p[:max(8, np.searchsorted(p, last))]
        y = np.interp(p, np.arange(len(x)), x); return m.fade(y, att, min(rel+.02, len(y)/SR*.5))
    def hold(bank, n, d, a=1.5, cut=3000):                 # a held string or voice, as long as wanted
        b = min(bank, key=lambda q: abs(q-n)); x = smp(bank[b]); u = min(len(x)/SR-.6, 5.2); L = m.loop(x[int(.5*SR):int((.5+u)*SR)], u*.72, u*.24); L = m.pitch(np.tile(L, int(d/(u*.72)*2**((n-b)/12))+2), 2**((n-b)/12))[:int(d*SR)]; return m.lp(m.fade(L, min(a, d/2), min(a, d/2)), cut)
    def drum(r=1.0, d=1.2, soft=False): x = m.pitch(smp(373915 if soft else 373919), r)[:int(d*SR)]; b = m.lev(m.lp(m.pitch(m.load(345440), .8), 700), -20); x = x*np.exp(-np.arange(len(x))/(d*.32*SR)); x = np.pad(x, (0, max(0, len(b)-len(x)))); x[:len(b)] += b; return m.fade(x, .001, .1)
    W = lambda: [m.lev(x, -19) for x in m.events(m.load(402465), n=3, longest=.14)]
    def snare(k): x = m.pitch(smp((348609, 348608)[k % 2]), (.95, 1.08)[k % 2])[:int(.16*SR)]; return m.lev(m.fade(x*np.exp(-np.arange(len(x))/2200), .001, .05), -19)
    def gong(r=1.0, d=6): return m.lev(m.fade(m.pitch(m.load(375533), r)[:int(d*SR)], .002, d*.5), -15)
    def ken(x): x = m.hp(x, 380); x = m.bell(m.bell(m.bell(x, 1150, 7, 1.4), 2700, 10, 1.6), 4300, 5, 2); return m.lp(m.soft(x*3.2, .5), 8200)
    class P:                                               # one layer: beats in, sound out
        def __init__(s, bpm, beats, seed=1): s.b = 60/bpm; s.n = beats; s.D = beats*s.b; s.o = m.blank(s.D); s.g = np.random.default_rng(seed)
        def put(s, x, t, v=0.0, pan=0.0, loose=.006): m.put(s.o, x, max(0, t*s.b+abs(s.g.normal(0, loose))), db(v), pan, True); return s
        def seq(s, bank, notes, t0=0.0, v=-4, pan=0.0, tr=0, every=None, acc=3, d=None, lp_=None, bend=0.0, rel=.25):   # notes: [n or 0], evenly spaced, or [(n, beats)]
            t = t0
            for k, q in enumerate(notes):
                n, l = (q, every) if every else q
                if n: x = note(bank, n+tr, (d or l)*s.b, rel, .004, bend); s.put(m.lp(x, lp_) if lp_ else x, t, v-(0 if k % 4 == 0 else acc)+s.g.normal(0, .8), pan)
                t += l
            return s
        def rep(s, bank, notes, every, **k):               # the same figure till the end
            n = int(s.n/(len(notes)*every)+.001)
            for q in range(n): s.seq(bank, notes, q*len(notes)*every, every=every, **k)
            return s
        def sing(s, bank, tune, t0, v=-6, pan=0.0, tr=0, legato=1.04, cut=4200, bend=.5):
            t = t0
            for n, l in tune:
                if n: s.put(m.lp(note(bank, n+tr+s.g.normal(0, .03), l*s.b*legato, .22, .05, s.g.uniform(.1, 1)*bend), cut), t, v+s.g.normal(0, .6), pan, .012)
                t += l
            return s
        def horn(s, tune, t0, v=-8, pan=0.0, tr=0, far=True):
            o = np.zeros(int((sum(l for _, l in tune)*s.b+1)*SR)); t = 0
            for n, l in tune:
                if n: m.put(o, note(OBOE, n+tr+s.g.normal(0, .06), l*s.b*.97, .09, .004, s.g.uniform(.4, 1.6)), t, s.g.uniform(.8, 1))
                t += l*s.b
            o = ken(o); o = m.lev(m.far(o, 2200, 2.6, .55) if far else o, -14); m.put(s.o, o, t0*s.b, db(v), pan, True); return s
        def pad(s, bank, n, t, l, v=-12, pan=0.0, a=1.5, cut=3000): m.put(s.o, hold(bank, n, l*s.b, a, cut), t*s.b, db(v), pan, True); return s
        def beat(s, pat, v=-4, r=1.0, soft=False, pan=0.0, bar=4, d=1.1):
            A = [drum(r*q, d, soft) for q in (.98, 1.0, 1.03)]
            for k in range(int(s.n/bar+.001)):
                for t, w in pat: s.put(A[s.g.integers(3)], k*bar+t, v+w, pan, .004)
            return s
        def wood(s, pat, v=-8, pan=.4, bar=4):
            w = W()
            for k in range(int(s.n/bar+.001)):
                for q, t in enumerate(pat): s.put(w[(k+q) % len(w)], k*bar+t, v-(3 if q % 2 else 0), pan if q % 2 else -pan)
            return s
        def end(s, t, rt=1.4, wet=.24, bright=3800): return m.rms(m.ring(m.room(s.o, rt, wet, bright), int(s.D*SR)), t)
    def layers(name, db_, fs, lev=(-25, -24, -22), **k):
        for q, f in zip("abc", fs): S("music", db_, True, f"{name}_{q}")((lambda f=f, t=lev["abc".index(q)]: f().end(t, **k)))
    # ---------- Hanoi by day: a harp at an open window ----------
    def hn_a():
        p = P(84, 64, 1)
        for k, c in enumerate(((57, 64, 69, 72, 76, 72, 69, 64), (53, 60, 65, 69, 72, 69, 65, 60), (55, 62, 67, 71, 74, 71, 67, 62), (52, 59, 64, 67, 71, 67, 64, 59))*2): p.seq(TRANH, c, k*8, -5, -.2, every=1)
        return p.sing(SAO, M8, 16, -10, .3).sing(SAO, [(76, 1), (79, .5), (76, .5), (74, 1), (72, 1), (69, 3)], 40, -11, .3).pad(VLA, 57, 0, 32, -19, 0, 3).pad(VLA, 55, 32, 32, -19, 0, 3)
    def hn_b(): return P(84, 64, 2).rep(TRUNG, (57, 0, 64, 0, 60, 64, 0, 62), .5, v=-8, pan=.3)
    layers("ha_noi", -12, (hn_a, hn_b))
    # ---------- the way home: the sao plays what his mother hummed ----------
    E1 = [(69, 2), (72, 1), (74, 1), (76, 3), (74, 1), (72, 1), (74, 1), (69, 4), (0, 2)]; E2 = [(67, 1), (69, 1), (72, 2), (74, 1), (72, 1), (69, 2), (67, 1), (64, 1), (69, 4), (0, 2)]
    def ve_a():
        p = P(66, 64, 3); p.sing(SAO, E1, 4, -5, .15).sing(SAO, E2, 24, -6, .15).sing(SAO, [(76, 1), (79, 1), (81, 3), (79, 1), (76, 2), (74, 1), (72, 1), (69, 5)], 44, -7, .15)
        for k, c in enumerate(((45, 52, 57, 60), (43, 50, 55, 59), (41, 48, 53, 57), (40, 47, 52, 55))*4): p.seq(TRANH, c, k*4, -6, -.3, every=1)
        for k, n in enumerate((57, 55, 53, 52)): p.pad(VLA, n, k*16, 17, -15, .2, 3)
        return p
    def ve_b():
        p = P(66, 64, 4)
        for k, (n, q) in enumerate(((45, 51), (44, 51), (45, 52), (43, 49))): p.pad(CELLO, n, k*16, 17, -7, -.3, 3, 1600).pad(VLA, n+12.2, k*16+2, 14, -12, .4, 3)
        return p.beat(((0, 0), (.5, -6)), -6, .7, True, bar=8, d=2)
    layers("duong_ve", -8, (ve_a, ve_b))
    # ---------- the village with nobody in it ----------
    def la_a():
        p = P(60, 48, 5)
        for t, n in ((0, 57), (1, 63), (2, 64), (6, 57), (7, 63), (8, 69), (12, 55), (13, 61), (14, 62), (19, 57), (20, 60), (21, 59), (24, 57), (25, 63), (26, 64), (30, 69), (31, 75), (32, 76), (36, 55), (37, 61), (38, 64), (43, 57), (44, 56)): p.put(note(TRANH, n, 2.5, 1.0), t, -3, -.25 if n < 62 else .3)
        for t, n, l in ((0, 57, 14), (12, 58.1, 14), (24, 57, 14), (36, 56, 13)): p.pad(VLA, n, t, l, -10, .3, 3).pad(CELLO, n-12, t, l, -11, -.3, 3, 1500)
        return p.sing(SAO, [(69, 1.5), (72, .5), (74, 1), (75, 4)], 15, -11, .5, bend=1.5).sing(SAO, [(76, 1), (75, 1), (69, 4)], 40, -12, -.4, bend=1.5)
    def la_b(): return P(120, 96, 6).rep(SPIC, (57, 57, 58, 57, 57, 60, 57, 58), .5, v=-6, pan=.25, tr=0, d=.2).beat(((0, 0), (.5, -5)), -3, .8, True, d=1.4).rep(CELLO, (45, 45, 46, 45), 2, v=-5, pan=-.3, lp_=1400)
    def la_c():
        p = P(120, 96, 7)
        for k, n in enumerate((69, 70, 72, 73, 75, 76)): p.pad(TREM, n, k*16, 17, -8, -.4+.15*k, 1.0, 5000).pad(TREM, n+6, k*16, 17, -12, .4, 1.0, 6000)
        return p.beat(((0, 0), (1, -4), (2, -1), (3, -4), (3.5, -6)), -3, .9).horn([(81, 1), (79, .5), (81, 2.5), (82, 4)], 20, -8, .4).horn([(81, 1), (79, .5), (81, 2.5), (80, 4)], 68, -8, -.4)
    layers("lang", -7, (la_a, la_b, la_c))
    # ---------- on tiptoe past them ----------
    def re_a(): return P(104, 80, 8).rep(TRUNG, (45, 0, 52, 51, 0, 45, 0, 57, 56, 0), .5, v=-4, pan=-.2).rep(TRANH, (57, 0, 0, 0, 0, 63, 0, 0, 0, 0), 1, v=-7, pan=.35).wood((0, 2.5), -10, .6, 5).pad(CELLO, 45, 0, 42, -14, 0, 3, 900).pad(CELLO, 44, 40, 42, -14, 0, 3, 900)
    def re_b(): return P(104, 80, 9).rep(SPIC, (57, 57, 63, 57, 57, 57, 62, 57, 60, 57), .5, v=-5, pan=.3, d=.2).beat(((0, 0), (2.5, -3)), -3, .85, bar=5).rep(CELLO, (45, 0, 46, 0, 51), 1, v=-5, pan=-.3, lp_=1500)
    def re_c():
        p = P(104, 80, 10)
        for k in range(8): p.pad(TREM, 69+k*.5, k*10, 11, -7, (-.5, .5)[k % 2], .5, 6000)
        return p.beat(((0, 0), (1, -3), (2, -2), (3, -3), (4, -1), (4.5, -4)), -2, 1.0, bar=5).rep(SPIC, (69, 70, 69, 75, 70), .25, v=-8, pan=-.3, d=.1)
    layers("ren", -7, (re_a, re_b, re_c))
    # ---------- walking in the row: the song of those who carry ----------
    def ru_a():
        p = P(72, 64, 11); ch = m.loop(smp(126543)[int(1*SR):int(9*SR)], 6, 1.5)
        for k, n in enumerate((45, 43, 41, 45)): y = m.pitch(np.tile(ch, 5), 2**((n-50)/12))[:int(17*p.b*SR)]; p.put(m.fade(y, 2, 2), k*16, -4, (-.3, .3)[k % 2])
        return p.seq(TRANH, (57, 64, 69, 64, 55, 62, 67, 62, 53, 60, 65, 60, 57, 64, 70, 64)*2, 0, -6, .3, every=2).wood((0, 2), -9, .5)
    def ru_b(): return P(72, 64, 12).beat(((0, 0), (1.5, -6), (2, -3)), -2, .8).sing(CELLO, [(57, 2), (60, 1), (62, 1), (64, 4), (63, 8)]*4, 0, -5, -.2, cut=2000)
    def ru_c(): return P(72, 64, 13).pad(TREM, 76, 0, 33, -6, .4, 1, 6000).pad(TREM, 75, 32, 33, -6, -.4, 1, 6000).pad(TREM, 69, 0, 64, -8, 0, 1).beat(((0, 0), (.75, -4), (1.5, -2), (2.25, -4), (3, -1)), -2, .95)
    layers("ruoc", -7, (ru_a, ru_b, ru_c))
    # ---------- before the cat ----------
    def le_a():
        p = P(54, 48, 14); ch = m.loop(smp(126543)[int(1*SR):int(9*SR)], 6, 1.5)
        for k, n in enumerate((38, 37, 38, 36)): p.put(m.fade(m.pitch(np.tile(ch, 5), 2**((n-50)/12))[:int(13*p.b*SR)], 2, 2), k*12, -3)
        for t in (0, 24): p.put(gong(.62, 9), t, -6)
        for t, n in ((3, 57), (4, 60), (5, 62), (6, 64), (9, 63), (15, 57), (16, 55), (17, 51), (27, 57), (28, 60), (29, 62), (30, 64), (33, 63), (39, 52), (40, 51), (41, 45)): p.put(note(TRANH, n, 3, 1.2), t, -3, .25)
        return p.pad(VLA, 57, 0, 24, -14, .4, 4).pad(VLA, 56, 24, 24, -14, .4, 4)
    def le_b(): return P(108, 96, 15).beat(((0, 0), (.5, -4)), -1, .6, d=2).rep(CELLO, (33+12, 0, 0, 34+12), 1, v=-3, pan=-.2, lp_=1200).rep(SPIC, (57, 0, 58, 0), 1, v=-9, pan=.4, d=.2)
    def le_c(): return P(108, 96, 16).pad(TREM, 69, 0, 50, -6, -.4, 1.5, 6000).pad(TREM, 70, 48, 50, -6, .4, 1.5, 6000).horn([(69, 2), (72, 1), (74, 1), (75, 6)], 8, -6, .3).horn([(81, 2), (79, 1), (75, 5)], 56, -7, -.3).beat(((0, 0), (1, -3), (2, 0), (3, -3)), -2, .8)
    layers("le_vat", -7, (le_a, le_b, le_c))
    # ---------- counting: five forward, two back ----------
    def de_a(): return P(92, 80, 17).rep(TRUNG, (57, 60, 62, 64, 69, 0, 0, 64, 62, 0), .5, v=-3, pan=-.15).rep(TRUNG, (33+12, 0, 0, 0, 0), 1, v=-3, pan=.2).rep(CHUONG, (0,)*9+(81,), 1, v=-15, pan=.5).pad(CELLO, 45, 0, 42, -12, -.3, 3, 1000).pad(CELLO, 43, 40, 42, -12, .3, 3, 1000).sing(SAO, [(69, 2), (72, 1), (74, 1), (76, 3), (75, 3)], 40, -10, .4, bend=1.2)
    def de_b(): return P(92, 80, 18).beat(((0, 0), (1, -5), (2, -5), (3, -5), (4, -2)), -2, .8, True, bar=5, d=1.3).rep(SPIC, (57, 58, 57, 60, 57), .5, v=-6, pan=.3, d=.2)
    def de_c(): return P(92, 80, 19).pad(TREM, 69, 0, 41, -6, -.4, 1, 6000).pad(TREM, 75, 20, 62, -8, .4, 1, 6000).beat(((0, 0), (1, -2), (2, -2), (3, -2), (4, 0), (4.5, -3)), -2, 1.0, bar=5).horn([(81, .5), (79, .5), (81, 1), (84, 1), (82, 3)], 30, -7)
    layers("dem_nguoi", -7, (de_a, de_b, de_c))
    # ---------- a wedding in a music box that runs down ----------
    WZ = ((69, 0, 72), (74, 76, 74), (72, 74, 69), (0, 0, 67), (69, 0, 76), (79, 76, 74), (72, 0, 75), (0, 0, 0))
    def ra_a():
        p = P(88, 48, 20); g = p.g
        for r in range(2):
            for k, bar in enumerate(WZ):
                for q, n in enumerate(bar):
                    if n: p.put(m.lp(note(CHUONG, n+12+g.normal(0, .16)-(.5 if r and k > 5 else 0), 1.2, .8), 5200), r*24+k*3+q+(.10*k if r else 0), -6, .2)
        for k in range(16): p.put(note(TRANH, (45, 43, 41, 45)[k//2 % 4], 2, .8), k*3, -4, -.3); [p.put(note(TRANH, (57, 55, 53, 57)[k//2 % 4]+w, 1, .5), k*3+1+j, -10, -.1) for j, w in enumerate((3, 7))]
        return p.pad(VLA, 57, 0, 25, -17, .4, 4).pad(VLA, 56.3, 24, 25, -16, .4, 4)
    def ra_b():
        p = P(88, 48, 21); ch = m.loop(smp(126543)[int(1*SR):int(9*SR)], 6, 1.5); [p.put(m.fade(m.pitch(np.tile(ch, 6), 2**((n-50)/12))[:int(25*p.b*SR)], 3, 3), t, v, q) for t, n, v, q in ((0, 45, -3, -.3), (0, 51, -8, .4), (24, 44, -3, -.3), (24, 50, -8, .4))]
        return p.beat(((0, 0), (1, -7)), -3, .65, True, bar=3, d=1.8)
    def ra_c(): return P(88, 48, 22).pad(TREM, 69, 0, 49, -6, -.5, .6, 6500).pad(TREM, 70, 0, 49, -6, .5, .6, 6500).pad(TREM, 82, 12, 36, -10, 0, 2, 7000).beat(((0, 0), (1, 0), (2, 0)), -2, .9, bar=3)
    layers("rap", -7, (ra_a, ra_b, ra_c))
    # ---------- behind the bar of the door ----------
    def th_a(): return P(112, 64, 23).rep(CELLO, (45, 45, 0, 45, 46, 0, 45, 0), .5, v=-3, pan=-.2, lp_=1700, d=.3).wood((0, 1.5, 3), -8, .5).rep(TRANH, (69, 0, 0, 0, 70, 0, 0, 0, 69, 0, 0, 0, 63, 0, 0, 0), 1, v=-7, pan=.35).pad(VLA, 57, 0, 34, -15, .3, 3).pad(VLA, 58, 32, 34, -15, .3, 3)
    def th_b(): return P(112, 64, 24).rep(SPIC, (57, 57, 58, 57, 60, 57, 58, 56), .25, v=-6, pan=.25, d=.12).beat(((0, 0), (1.5, -3), (3, -5)), -2, .8)
    def th_c(): return P(112, 64, 25).pad(TREM, 76, 0, 33, -6, .4, .5, 6500).pad(TREM, 77, 32, 33, -6, -.4, .5, 6500).beat(((0, 0), (.5, -4), (1, -2), (2, 0), (2.5, -4), (3, -2)), -1, .95).rep(SPIC, (69, 70, 72, 73), .25, v=-8, pan=-.4, d=.1)
    layers("then_cua", -7, (th_a, th_b, th_c))
    # ---------- letters never sent ----------
    def lt_a():
        p = P(63, 48, 26); p.sing(SAO, E1, 2, -6, .2, -0).sing(CELLO, [(57, 3), (60, 1), (62, 1), (64, 4), (62, 1), (60, 2), (57, 5)], 22, -6, -.2, cut=2400)
        for k, c in enumerate(((45, 57, 60, 64), (43, 55, 59, 62), (41, 53, 57, 60), (40, 52, 55, 59))*3): p.seq(TRANH, c, k*4, -4, -.25, every=1)
        for k, n in enumerate((60, 59, 57, 55)*3): p.pad(VLA, n, k*4, 4.6, -14, .3, .8)
        return p
    def lt_b(): return P(63, 48, 27).pad(CELLO, 45, 0, 25, -6, -.3, 3, 1200).pad(CELLO, 44, 24, 25, -6, -.3, 3, 1200).pad(VLA, 63, 6, 16, -9, .4, 3).pad(VLA, 62.4, 30, 16, -9, .4, 3).beat(((0, 0), (.5, -6)), -6, .7, True, bar=8, d=2)
    layers("la_thu", -7, (lt_a, lt_b))
    # ---------- who stands up? four voices, one for every name that is given back ----------
    G = (57, 60, 62, 64, 62, 60, 62, 57)
    def gt_a(): return P(80, 64, 28).beat(((0, 0), (.5, -4)), -1, .62, True, d=2).pad(CELLO, 45, 0, 33, -7, -.3, 2, 1100).pad(CELLO, 44, 32, 33, -7, -.3, 2, 1100).rep(TRANH, (57, 0, 63, 0, 0, 0, 0, 0), 1, v=-3, pan=.3).wood((1, 3), -9, .6).pad(VLA, 57, 0, 64, -16, .4, 4)
    def gt_b(): return P(80, 64, 29).rep(SPIC, (57, 57, 58, 57, 57, 60, 57, 58), .5, v=-5, pan=.3, d=.2).beat(((0, 0), (1, -5), (2, -2), (3, -5)), -2, .8)
    def gt_c(): return P(80, 64, 30).pad(TREM, 69, 0, 33, -5, -.4, .7, 6500).pad(TREM, 75, 0, 33, -7, .4, .7, 6500).pad(TREM, 70, 32, 33, -5, .4, .7, 6500).pad(TREM, 76, 32, 33, -7, -.4, .7, 6500).beat(((0, 0), (.75, -3), (1.5, -1), (2.5, -2), (3.25, -3)), -1, .95)
    layers("goi_ten", -6, (gt_a, gt_b, gt_c))
    def nhan_ten():                                        # the name is said: everything that was hinted at, at once, then it is torn off (40 s)
        p = P(96, 64, 31); ch = m.loop(smp(126543)[int(1*SR):int(9*SR)], 6, 1.5)
        for k, n in enumerate((45, 41, 43, 40)*2): p.put(m.fade(m.pitch(np.tile(ch, 3), 2**((n-50)/12))[:int(9*p.b*SR)], .6, .8), k*8, -5).pad(CELLO, n, k*8, 9, -4, -.3, .5, 2200).pad(VLA, n+12, k*8, 9, -8, .3, .5).pad(VLA, n+19, k*8, 9, -10, .1, .5)
        T = [(q, l*2) for q, l in M8]; p.sing(CELLO, T, 0, -2, -.1, -12, cut=3200).horn(T+[(76, 2), (79, 1), (81, 5)], 16, -4, .2).horn(T, 32, -3, -.2, 0, False).horn(T, 32, -6, .3, -12).sing(SAO, [(q, l*2) for q, l in M8], 48, -6, .2, 12)
        p.beat(((0, 0), (1.5, -4), (2, -1), (3, -4), (3.5, -5)), -1, .85); [p.put(gong(.7, 6), t, -5) for t in (0, 16, 32, 48)]; [p.put(snare(q), q*.5, -12-(4 if q % 2 else 0)+min(6, q*.08), .3) for q in range(128)]; return p
    S("music", -5, True, "nhan_ten")(lambda: nhan_ten().end(-20, 1.8, .28))
    # ---------- the small ones under the floor ----------
    R_ = ((57, 0, 64, 60, 0, 62, 57, 0), (55, 0, 62, 59, 0, 60, 55, 0), (53, 0, 60, 57, 0, 59, 53, 55), (52, 0, 59, 55, 57, 59, 60, 62))
    def ch_a():
        p = P(100, 64, 32)
        for k in range(16): p.seq(TRUNG, R_[k//2 % 4], k*4, -3, -.2, every=.5)
        p.seq(TRANH, (45, 0, 52, 0, 43, 0, 50, 0, 41, 0, 48, 0, 40, 0, 47, 0)*2, 0, -3, .25, every=2); p.wood((0, .5, 1.5, 2, 3, 3.5), -11, .5)
        return p.sing(SAO, M8, 16, -8, .2, 0).sing(SAO, [(76, 1), (74, .5), (72, .5), (74, 1), (69, 1), (67, 1), (64, 1), (69, 2)], 48, -8, .2)
    def ch_b(): return P(100, 64, 33).beat(((0, 0), (1.5, -4), (2.5, -3)), -3, 1.0).rep(SPIC, (57, 0, 57, 58, 0, 57, 0, 60), .5, v=-6, pan=.3, d=.2).pad(CELLO, 45, 0, 64, -9, -.3, 2, 1200)
    def ch_c(): return P(100, 64, 34).pad(TREM, 69, 0, 33, -6, -.4, .6, 6500).pad(TREM, 72.5, 32, 33, -6, .4, .6, 6500).rep(TRUNG, (57, 58, 57, 63), .25, v=-5, pan=-.3).beat(((0, 0), (1, -2), (2, 0), (3, -2), (3.5, -4)), -1, 1.1)
    layers("chuot", -7, (ch_a, ch_b, ch_c))
    # ---------- a paw as big as a door ----------
    def bt_a(): return P(126, 84, 35).rep(TRUNG, (45, 0, 46, 0, 0, 51, 0), .5, v=-2, pan=-.25).rep(PIZZ, (33+12, 0, 0, 0, 34+12, 0, 0), 1, v=-3, pan=.2).wood((0, 2, 3), -9, .6, 3.5).pad(VLA, 57, 0, 43, -14, .4, 3).pad(VLA, 58, 42, 43, -14, .4, 3)
    def bt_b(): return P(126, 84, 36).rep(SPIC, (57, 57, 58, 57, 57, 63, 57), .5, v=-5, pan=.3, d=.18).beat(((0, 0), (2, -2), (3, -4)), -2, .85, bar=3.5)
    def bt_c(): return P(126, 84, 37).pad(TREM, 76, 0, 43, -5, .4, .4, 6500).pad(TREM, 82, 21, 63, -8, -.4, .4, 7000).beat(((0, 0), (1, -3), (2, 0), (2.5, -4), (3, -2)), 0, .9, bar=3.5).rep(TRUNG, (57, 58, 63, 64, 69, 70, 75), .25, v=-5, pan=-.2)
    layers("ban_tay", -6, (bt_a, bt_b, bt_c))
    # ---------- through the pipes, and the water comes ----------
    def co_a():
        p = P(138, 96, 38)
        for k in range(24): p.seq(TRUNG, ((57, 64, 69, 64, 60, 64, 67, 64), (55, 62, 67, 62, 59, 62, 65, 62), (53, 60, 65, 60, 57, 60, 64, 60), (52, 59, 64, 59, 55, 59, 63, 59))[k//2 % 4], k*4, -4, (-.3, .3)[k % 2], every=.5)
        return p.rep(CELLO, (45, 43, 41, 40), 8, v=-3, pan=-.2, lp_=1500, d=7).sing(SAO, [(q, l*2) for q, l in M8], 32, -8, .3).sing(SAO, [(81, 2), (79, 2), (76, 4), (74, 2), (72, 2), (69, 4)], 64, -8, .3)
    def co_b(): return P(138, 96, 39).beat(((0, 0), (1.5, -3), (2, -1), (3, -3), (3.5, -4)), -1, 1.0).rep(SPIC, (57, 57, 60, 57, 62, 57, 60, 57), .5, v=-5, pan=.3, d=.18)
    def co_c(): return P(138, 96, 40).pad(TREM, 69, 0, 49, -5, -.4, .6, 6500).pad(TREM, 75, 48, 49, -5, .4, .6, 6500).horn([(69, 2), (72, 1), (74, 1), (76, 3), (74, 1), (72, 1), (74, 1), (70, 6)], 8, -4, .2, 0, False).horn([(81, 2), (84, 1), (86, 1), (88, 3), (86, 1), (84, 2), (82, 6)], 56, -4, -.2, 0, False).beat(((0, 0), (.5, -5), (1, -2), (2, 0), (2.5, -5), (3, -2)), 0, .8).rep(SPIC, (69, 70, 72, 70), .25, v=-8, pan=-.3, d=.1)
    layers("cong", -6, (co_a, co_b, co_c))
    # ---------- on the roof, moon ----------
    def ma_a():
        p = P(58, 48, 41); p.sing(SAO, [(69, 2), (72, 1), (74, 1), (76, 4), (75, 4)], 2, -5, -.3, bend=1.4).sing(SAO, [(69, 1), (67, 1), (64, 4)], 18, -7, .4, bend=1.4).sing(SAO, [(76, 2), (79, 1), (81, 5), (80, 3)], 28, -6, -.3, bend=1.4).sing(SAO, [(72, 1), (74, 1), (69, 5)], 40, -7, .4)
        for k, n in enumerate((57, 55, 57, 52)): p.pad(VLA, n, k*12, 13, -10, .3, 3).pad(CELLO, n-12, k*12, 13, -10, -.3, 3, 1400)
        return p.seq(CHUONG, (0, 0, 88, 0, 0, 0, 81, 0, 0, 84, 0, 0), 0, -14, .4, every=4)
    def ma_b(): return P(116, 96, 42).rep(SPIC, (57, 0, 58, 57, 0, 57, 63, 0), .5, v=-4, pan=.3, d=.2).beat(((0, 0), (1.5, -4)), -3, .8, True)
    def ma_c(): return P(116, 96, 43).pad(TREM, 76, 0, 49, -5, -.4, .5, 6500).pad(TREM, 77, 48, 49, -5, .4, .5, 6500).beat(((0, 0), (1, -3), (1.5, -4), (2, -1), (3, -2)), -1, 1.0).rep(TRUNG, (69, 70, 75, 76), .25, v=-7, pan=-.3)
    layers("mai", -6, (ma_a, ma_b, ma_c))
    # ---------- one small rat against a cat ----------
    def rm_a():
        p = P(132, 96, 44)
        for k in range(24): p.seq(TRUNG, ((57, 57, 64, 57, 60, 57, 64, 69), (53, 53, 60, 53, 57, 53, 60, 65), (55, 55, 62, 55, 59, 55, 62, 67), (57, 57, 64, 57, 62, 57, 63, 68))[k//2 % 4], k*4, -4, .3, every=.5)
        T = [(q, l*2) for q, l in M8]
        for t in (0, 32, 64): p.sing(CELLO, T, t, -3, -.25, -12, cut=3000).sing(VLA, T, t+16, -6, .2, 0)
        return p
    def rm_b(): return P(132, 96, 45).beat(((0, 0), (1, -4), (1.5, -3), (2, -1), (3, -2), (3.5, -4)), -1, 1.0).rep(SPIC, (57, 60, 57, 62, 57, 64, 62, 60), .5, v=-5, pan=-.3, d=.18)
    def rm_c(): return P(132, 96, 46).pad(TREM, 76, 0, 97, -6, .4, .6, 6500).horn([(q, l*2) for q, l in M8], 0, -3, .2, 12, False).horn([(q, l*2) for q, l in M8], 32, -3, -.2, 13, False).horn([(q, l*2) for q, l in M8], 64, -3, .2, 12, False).beat(((0, 0), (.5, -4), (1, -2), (2, 0), (2.5, -4), (3, -1)), 0, .85)
    layers("dem_ram", -6, (rm_a, rm_b, rm_c))
    # ---------- the theme of the game: title, ends of chapters ----------
    def chu_de():
        p = P(72, 96, 47); T = [(q, l*2) for q, l in M8]; U = [(76, 2), (79, 1), (76, 1), (74, 2), (72, 2), (74, 1), (76, 1), (74, 1), (72, 1), (69, 4)]; A = ((45, 52, 57, 60, 64, 60, 57, 52), (41, 48, 53, 57, 60, 57, 53, 48), (43, 50, 55, 59, 62, 59, 55, 50), (40, 47, 52, 55, 59, 55, 52, 47))
        for k in range(24): p.seq(TRANH, A[k//2 % 4], k*4, -5 if k < 16 else -3, -.25, every=.5)
        p.sing(SAO, T, 8, -5, .2).sing(SAO, U, 24, -5, .2).horn(T, 44, -5, -.25, 0).sing(SAO, T, 60, -4, .2, 12).sing(CELLO, T, 60, -3, -.2, -12, cut=3000).horn(U, 76, -7, .3)
        for k, n in enumerate((57, 53, 55, 52)*3): p.pad(VLA, n, k*8, 8.6, -14 if k < 5 else -10, .3, 1.5).pad(CELLO, n-12, k*8, 8.6, -13 if k < 5 else -8, -.3, 1.5, 1500)
        for k in range(5, 12): p.put(drum(.75, 2), k*8, -6).put(drum(1.1, 1, True), k*8+1, -13).put(drum(.8, 1.6), k*8+4, -9)
        [p.put(gong(.7, 7), t, -11) for t in (40, 72)]; return p
    S("music", -6, True, "chu_de")(lambda: chu_de().end(-22, 2.2, .3))
    # ---------- small signs ----------
    def sign(ns, bank, gap, d=2.6, extra=None):
        o = m.blank(d+1.5); [m.put(o, note(bank, n, 1.6, .9), k*gap, db(-2*(k == 0)), -.2+.15*k) for k, n in enumerate(ns)]
        if extra: extra(o)
        return m.lev(m.room(o, 1.8, .3, 4200)[:, :int((d+1.2)*SR)], -15)
    S("sfx", -5, False, "st_xong")(lambda: [sign((69, 74, 76), TRANH, .13), sign((72, 76, 79), TRANH, .13), sign((69, 72, 76), TRANH, .13)])
    S("sfx", -3, False, "st_sai")(lambda: sign((45, 51, 52), TRANH, .03, 2.6, lambda o: m.put(o, drum(.6, 2), 0, .8)))
    S("sfx", -2, False, "st_chuong")(lambda: sign((57, 60, 62, 64), TRANH, .34, 5.0, lambda o: (m.put(o, gong(.62, 6), 0, .7), m.put(o, drum(.7, 2.2), 0, .9), m.put(o, hold(CELLO, 45, 5.5, 1.2, 1600), .1, .5))))
    S("sfx", -6, False, "wedding_gong_hit")(lambda: [m.lev(m.room(gong(r, 4.5), 1.6, .3, 3500), -13) for r in (.95, 1.02)])
    S("sfx", -3, False, "st_thay")(lambda: sign((69, 75), TREM, .02, 2.2))
    for k, n in enumerate((69, 72, 74, 76)): S("sfx", -3, False, f"st_ten{k+1}")(lambda n=n: sign((n-12, n, n+12), TRANH, .09, 3.2, lambda o: m.put(o, hold(VLA, n-12, 3.5, .8), .05, .35)))
    return dict(P=P, layers=layers, drum=drum, gong=gong, hold=hold, note=note)
