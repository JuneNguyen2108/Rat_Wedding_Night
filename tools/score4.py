"""The score of Chapter 4, the cats: the same tune and the same players as tools/score2.py. Every piece has layers a, b, c of the same length (Snd.score, Snd.tension).
The rhythm of the chapter, two beats and three, is in all of them: in the forge as iron, in the kitchen as a harp, in the throat as claws, in the count as the drum."""
import numpy as np
import importlib.util as _u, os
_s = _u.spec_from_file_location("score2x", os.path.join(os.path.dirname(os.path.abspath(__file__)), "score2.py")); q2 = _u.module_from_spec(_s); _s.loader.exec_module(q2)
TRUNG, SAO, VLA, SPIC, TRANH, CHUONG, TREM, CELLO, PIZZ, OBOE, M8 = (getattr(q2, k) for k in "TRUNG SAO VLA SPIC TRANH CHUONG TREM CELLO PIZZ OBOE M8".split())
CALL = ((0, 0), (.8, -2), (2.3, -1), (3.0, -3), (3.7, 0))          # her name, and come and eat
def register(m):
    reg = dict(m.REG); K = q2.register(m); m.REG.clear(); m.REG.update(reg); P, layers, drum, gong, hold = (K[k] for k in "P layers drum gong hold".split()); T2 = [(q, l*2) for q, l in M8]
    def call(p, bank, n, every=12, t0=0, v=-4, pan=0.0, tr=0):       # the five beats on one instrument
        for k in range(int((p.n-t0)/every+.001)):
            for (t, w), e in zip(CALL, (0, -2, 0, 0, 3)): p.seq(bank, [n+e+tr], t0+k*every+t, v+w, pan, 0, 1, 0, 1.2)
        return p
    # ---------- 34: forty pairs of eyes ----------
    def ha_a():
        p = P(66, 48, 61); [p.pad(CELLO, n, k*12, 13, -7, -.3, 3, 1100).pad(VLA, n+12, k*12, 13, -13, .4, 4, 1800) for k, n in enumerate((45, 44, 45, 41))]; p.sing(SAO, [(69, 3), (72, 1), (71, 5)], 4, -9, .4, bend=1.5).sing(SAO, [(64, 2), (67, 1), (65, 6)], 28, -9, -.4, bend=1.5)
        return p.rep(PIZZ, (45, 0, 0, 0, 0, 0, 52, 0, 0, 51, 0, 0), 1, v=-5, pan=.1)
    def ha_b(): return P(66, 48, 62).rep(SPIC, (57, 57, 0, 57, 0, 0, 58, 0), .5, v=-7, pan=.3, d=.2).pad(TREM, 69, 0, 25, -14, .5, 3, 5000).pad(TREM, 70, 24, 25, -14, -.5, 3, 5000).beat(((0, 0), (2.5, -5)), -6, .6, True)
    def ha_c(): return P(66, 48, 63).pad(TREM, 75, 0, 49, -7, .3, .5, 6000).pad(TREM, 81, 0, 49, -9, -.3, .5, 6500).beat(((0, 0), (1, -3), (2, -1), (3, -3)), -2, .7).pad(CELLO, 46, 0, 49, -6, 0, .5, 900)
    layers("hang", -6, (ha_a, ha_b, ha_c))
    # ---------- 35: a guard on his round; the harp walks on soft feet ----------
    def gd_a():
        p = P(92, 64, 64); [p.seq(TRANH, c, k*8, -5, -.25, every=1).seq(PIZZ, (c[0]-12+12, 0, 0, c[2], 0, 0, c[1], 0), k*8, -6, .2, every=1) for k, c in enumerate(((45, 0, 52, 57, 0, 60, 57, 0), (45, 0, 52, 57, 0, 62, 60, 57), (43, 0, 50, 55, 0, 59, 55, 0), (40, 0, 52, 55, 0, 59, 57, 52))*2)]
        return p.sing(SAO, T2, 16, -7, .3).sing(SAO, [(64, 2), (67, 2), (69, 4), (67, 2), (64, 2), (62, 4)], 40, -9, -.3)
    def gd_b(): return P(92, 64, 65).rep(SPIC, (57, 0, 57, 60, 0, 57, 0, 62), .5, v=-7, pan=.3, d=.18).wood((0, 1.5, 3), -9, .5).beat(((0, 0), (2.5, -5)), -7, .8, True)
    def gd_c(): return P(92, 64, 66).pad(TREM, 70, 0, 33, -7, .4, .4, 6000).pad(TREM, 76, 32, 33, -7, -.4, .4, 6500).beat(((0, 0), (.5, -4), (2, -1), (3, -3)), -2, .9)
    layers("giu_dong", -6, (gd_a, gd_b, gd_c))
    # ---------- 36: he counts, and does not move ----------
    def nb_a(): p = P(54, 40, 67); [p.pad(CELLO, n, k*10, 11, -7, -.2, 2.5, 800) for k, n in enumerate((45, 45, 44, 43))]; return p.beat(((0, 0), (1, -6)), -9, .48, True, bar=5, d=1.8).rep(CELLO, (57, 0, 0, 56, 0), 2, v=-10, pan=.3, lp_=1600, d=3)
    def nb_b(): return call(P(54, 40, 68), TRUNG, 45, 10, 1, -8, .5).pad(TREM, 69, 0, 41, -13, .4, 4, 4500)
    def nb_c(): return P(54, 40, 69).pad(TREM, 75, 0, 41, -8, -.4, 1, 6000).pad(CELLO, 46, 0, 41, -6, .2, 1, 900).beat(((0, 0), (1, -4), (2, -2), (3, -4), (4, -2)), -4, .55, bar=5)
    layers("nam_buoc", -6, (nb_a, nb_b, nb_c))
    # ---------- 37: one plucked string and a hum ----------
    def ca_a():
        p = P(63, 56, 70); [p.seq(TRANH, c, k*7, -4, -.15, every=1) for k, c in enumerate(((57, 64, 69, 0, 72, 0, 69), (53, 60, 65, 0, 69, 0, 65), (55, 62, 67, 0, 71, 0, 67), (52, 59, 64, 0, 67, 0, 64))*2)]
        return p.sing(VLA, [(69, 2), (72, 1), (74, 1), (76, 3)], 7, -10, .25, cut=1800).sing(VLA, [(74, 1), (72, 1), (74, 1), (69, 4)], 21, -10, .25, cut=1800).sing(VLA, [(72, 2), (76, 1), (74, 4)], 35, -10, .25, cut=1800).sing(VLA, [(72, 2), (71, 1), (69, 4)], 49, -10, .25, cut=1800)
    def ca_b(): return call(P(63, 56, 71), CHUONG, 81, 14, 7, -14, .4)
    layers("cho_am", -6, (ca_a, ca_b))
    # ---------- 38: gate after gate, a layer more at each ----------
    def do_a(): p = P(76, 64, 72); return p.rep(PIZZ, (45, 0, 52, 0, 45, 0, 51, 0), 1, v=-3, pan=-.1).sing(CELLO, T2, 0, -6, -.3, -12, cut=1800).sing(CELLO, T2, 32, -6, -.3, -12, cut=1800).pad(VLA, 57, 0, 65, -15, .4, 3, 2000)
    def do_b(): return P(76, 64, 73).rep(TRUNG, (57, 64, 0, 60, 57, 0, 63, 0), .5, v=-6, pan=.35).beat(((0, 0), (1.5, -4), (3, -4)), -5, .8, True).sing(SAO, T2, 16, -8, .3).sing(SAO, T2, 48, -8, .3)
    def do_c(): return P(76, 64, 74).rep(SPIC, (57, 57, 58, 57, 57, 63, 57, 58), .5, v=-5, pan=-.3, d=.18).horn(T2, 0, -7, .2, 0).horn(T2, 32, -7, -.2, 0).beat(((0, 0), (1, -3), (2, -1), (2.5, -4), (3, -2)), -2, .85)
    layers("chung_no", -6, (do_a, do_b, do_c))
    # ---------- 39: no light ----------
    def hd_a():
        p = P(50, 40, 75); [p.pad(CELLO, n, k*10, 11, -6, (-.4, .4)[k % 2], 3, 600) for k, n in enumerate((40, 41, 40, 38+12-12))]; p.pad(VLA, 64, 5, 14, -19, .6, 5, 1500).pad(VLA, 65, 22, 14, -19, -.6, 5, 1500)
        return p.seq(CHUONG, (0, 88, 0, 0, 81, 0, 0, 82), 0, -17, .5, every=5)
    def hd_b(): return P(50, 40, 76).beat(((0, 0), (.45, -3), (.9, -4)), -8, .5, True, bar=5, d=1.6).pad(TREM, 65, 0, 41, -14, -.4, 4, 3500)
    def hd_c(): return P(50, 40, 77).pad(TREM, 70, 0, 41, -7, .3, .3, 5500).pad(TREM, 71, 0, 41, -8, -.3, .3, 5500).beat(((0, 0), (1, -3), (2, -1), (3, -3), (4, -1)), -2, .6, bar=5)
    layers("hong_da", -6, (hd_a, hd_b, hd_c))
    # ---------- 40: the wedding drum counts; there is less and less to play ----------
    def de_a(): return call(P(70, 48, 78), PIZZ, 45, 12, 0, -5).beat(((0, 0), (2, -4)), -3, .66, bar=4, d=1.8).pad(CELLO, 45, 0, 49, -12, 0, 3, 700)
    def de_b(): return P(70, 48, 79).horn([(q, l*1.5) for q, l in M8], 0, -8, .3, 0).horn([(q, l*1.5) for q, l in M8], 24, -8, .3, 0).rep(TRUNG, (57, 0, 60, 64, 0, 62, 60, 0), .5, v=-8, pan=-.35)
    def de_c(): return P(70, 48, 80).sing(CELLO, [(q, l*1.5) for q, l in M8], 0, -4, -.2, -12, cut=2600).sing(CELLO, [(q, l*1.5) for q, l in M8], 24, -4, -.2, -12, cut=2600).pad(VLA, 57, 0, 49, -11, .3, 2).wood((0, 1, 2, 3), -9, .5)
    layers("dem", -6, (de_a, de_b, de_c))
    # ---------- 41: one cello ----------
    def tt_a():
        p = P(58, 48, 81); p.sing(CELLO, [(69, 2), (72, 1), (74, 1), (76, 3), (74, 1), (72, 1), (74, 1), (69, 2)], 0, -3, -.1, -12, cut=2400).sing(CELLO, [(72, 2), (76, 1), (79, 1), (76, 2), (74, 2), (72, 1), (74, 1), (69, 2)], 14, -3, -.1, -12, cut=2400).sing(CELLO, [(65, 3), (69, 1), (67, 4), (64, 2), (62, 2), (57, 5)], 29, -4, -.1, -12+12-12, cut=2400)
        return p.pad(VLA, 57, 0, 25, -17, .4, 4, 1500).pad(VLA, 53, 24, 25, -17, .4, 4, 1500)
    def tt_b(): return call(P(58, 48, 82), TRANH, 57, 12, 2, -7, .3)
    layers("ten_no", -6, (tt_a, tt_b))
