"""Sounds of the shut eyes, of the chases, and of Chapter 3 under the floor (docs/2027-01-02-eyes-design.md). All from CC0 recordings (tools/sound_cast.txt)."""
import numpy as np
def register(m):
    SR, db, u = m.SR, m.db, m.u
    def tame(x):
        e = m.env(x if x.ndim == 1 else np.sqrt((x**2).mean(0)), 4410) if x.shape[-1] > 8820 else np.array([np.sqrt((x**2).mean())]); k = max(e.max(), 1e-6)*3.5; return k*np.tanh(x/k)
    def S(*a, **k):
        def deco(f):
            def g(): L = f(); return [tame(x) for x in L] if isinstance(L, list) else tame(L)
            g.__name__ = f.__name__; return m.sound(*a, **k)(g)
        return deco
    load, hp, lp, bell, lev, rms, cut, fade, pitch, far, room, events, blank, put, loop, even, soft = (getattr(m, k) for k in "load hp lp bell lev rms cut fade pitch far room events blank put loop even soft".split())
    def size(x, d): n = int(d*SR); return np.tile(x, n//len(x)+1)[:n] if len(x) < n else x[:n]
    def back(x, d, k=4.0): x = size(x, d)[::-1]; return x*np.exp(-k*np.linspace(1, 0, len(x)))
    def stop(x, tail=.02): return fade(x, .001, tail)
    def drop(x, r0, r1): n = len(x); sp = np.linspace(r0, r1, int(n/((r0+r1)/2))); p = np.minimum(np.cumsum(sp), n-2); return np.interp(p, np.arange(n), x)
    # ---------- his eyes ----------
    @S(db=-6)
    def lids_shut():                                       # skin over the eye, and the world is suddenly inside his own head
        o = blank(.9, False); c = lp(hp(load(396429), 90), 900); put(o, lev(fade(c[int(.2*SR):int(.5*SR)], .03, .2), -20), 0); put(o, lev(stop(lp(pitch(load(373915), .44), 90)[:int(.6*SR)], .4), -15), .07); put(o, lev(back(lp(load(375531), 900), .22, 5), -27), 0); return o
    @S(db=-9)
    def lids_open():
        o = blank(.6, False); w = [hp(x, 700) for x in events(hp(load(390801), 500), n=3, longest=.10)]; c = lp(hp(load(396429), 200), 2600); put(o, lev(fade(c[int(.5*SR):int(.8*SR)], .02, .2), -23), 0); put(o, lev(w[0], -27), .03); return o
    @S("src", -7, True)
    def red_hum():                                         # blood in the ears: a heart under everything, and a tone that is not quite there
        D = 9.6; o = blank(D); b = lp(load(33561), 130); put(o, rms(loop(even(b, .8), D), -24), 0, 1, -.3); put(o, rms(loop(even(lp(hp(load(327771), 60), 320), .8), D), -25), 0, 1, .3); k = lp(pitch(load(373915), .52), 120)[:int(.5*SR)]
        for q in range(8): put(o, lev(stop(k, .3), -18), q*1.2, 1, 0, True); put(o, lev(stop(k, .3), -23), q*1.2+.30, 1, 0, True)
        c = loop(load(372850)[int(.8*SR):int(5*SR)], 3.2, 1.0); put(o, rms(fade(size(pitch(size(c, 20), .995), D), 2, 2), -35), 0, 1, .6, True); put(o, rms(fade(size(pitch(size(c, 20), 1.057), D), 2, 2), -38), 4.8, 1, -.6, True); return o
    # ---------- nails, and only nails: where is it? ----------
    @S(db=2)
    def scratch():                                         # five hard strokes down one plank, dry and close
        c = hp(load(398490), 260); H = events(c, gap=.10, longest=.6, n=8); o = []
        for k in range(4):
            x = blank(1.7, False); t = .02
            for q in range(5):
                h = pitch(H[(k*2+q) % len(H)], u(.62, .86)); h = h[:int(.34*SR)]; put(x, lev(bell(fade(h, .006, .09), 2300, 7, 1.0), -13+u(-2, 1)), t)
                put(x, lev(lp(pitch(events(load(104002), n=3, longest=.2)[q % 3], .8), 900), -19), t); t += u(.24, .32)
            o.append(lev(room(x, .25, .08, 6000), -11))
        return o
    # ---------- running ----------
    @S("src", -7, True)
    def breath_flee():                                     # his own lungs, torn
        x = hp(load(202271), 120); a = loop(pitch(x, 1.12), 6.0, .4); w = bell(a, 1500, 5); return rms(soft(w*2.2, .8), -25)
    @S(db=-2)
    def s_gates():                                         # a gate is thrown shut beside him as he runs past
        o = []
        for k, (i, r) in enumerate(((421478, .92), (428347, .84), (406197, .9), (421478, 1.05))): x = blank(1.5); put(x, lev(pitch(cut(load(i)), r)[:int(1.3*SR)], -9), .0, 1, (-.7, .7)[k % 2]); put(x, lev(events(hp(load(340523), 200), gap=.3, longest=.25)[k % 2], -15), .05, 1, (-.6, .6)[k % 2]); put(x, lev(lp(load(332661), 130)[:int(.9*SR)], -13), 0); o.append(lev(stop(room(x, .9, .2, 3600)[:, :int(1.45*SR)], .3), -7))
        return o
    @S(db=-2)
    def s_pounce():                                        # it jumps, and lands where he was
        o = []
        for k, c in enumerate((350411, 45199, 406613)): x = blank(1.6); y = cut(load(c)); put(x, lev(fade(drop(y, .62, .44)[:int(.8*SR)], .02, .2), -11), 0, 1, (-.4, .4, 0)[k]); put(x, lev(fade(pitch(load(402238), .7), .02, .1), -14), .12); put(x, lev(lp(load(332661), 120)[:int(.9*SR)], -7), .52); put(x, lev(hp(load(420117), 300)[:int(.4*SR)]*np.exp(-np.arange(int(.4*SR))/5000), -14), .52); o.append(lev(stop(x, .2), -6))
        return o
    # ---------- under the floor ----------
    @S(db=-8)
    def step_rat():                                        # four small feet on packed earth
        N = [lev(hp(pitch(x, 1.7), 900), -25) for x in events(hp(load(398490), 300), n=8, longest=.10, gap=.06)]; F = [lev(lp(hp(pitch(x, 1.9), 240), 3800), -24) for x in events(load(403600), n=8, longest=.10)]; o = []
        for k in range(7):
            x = blank(.26, False); [put(x, F[(k+q) % len(F)], q*.055+abs(u(0, .012)), db(u(-5, 0))) for q in range(3)]; [put(x, N[(k+q) % len(N)], .01+q*.055, db(u(-8, -2))) for q in range(3)]; o.append(x)
        return o
    @S(db=0)
    def tails():                                           # three hundred tails, one beat: the whole floor of the hall is a drum
        o = []
        for r in (.52, .48): x = blank(1.8); T = [lp(pitch(q, .9), 900) for q in events(load(400188), n=2, longest=.3)]; [put(x, lev(T[k % 2], -24), abs(m.rng.normal(0, .035)), db(u(-9, 0)), u(-1, 1)) for k in range(90)]; put(x, lev(lp(pitch(load(373915), r), 130)[:int(1.1*SR)], -8), 0); put(x, lev(lp(hp(load(420117), 200), 2400)[:int(.5*SR)]*np.exp(-np.arange(int(.5*SR))/6000), -20), .03); o.append(lev(stop(room(x, 1.2, .3, 1400)[:, :int(1.75*SR)], .4), -7))
        return o
    @S(db=0)
    def giant_step():                                      # somebody walks on the boards. Down here it is the sky that bends
        b = load(354095); o = []
        for k in range(4): x = blank(1.5, False); put(x, lev(lp(pitch(events(load(400188), n=2, longest=.5)[k % 2], .42), 190), -8), .02); put(x, lev(fade(lp(pitch(b, .30+.05*k), 1300)[:int(1.1*SR)], .03, .5), -17), .05); put(x, lev(fade(hp(load(420117), 900)[int(k*.4*SR):int((k*.4+.8)*SR)], .05, .6), -30), .2); o.append(lev(room(x, .8, .22, 1200)[:, :int(1.5*SR)], -9))
        return o
    @S(db=-4)
    def giant_voice():                                     # the big ones talk above: no words, only how it is meant
        v = lp(load(183565, 16.95, 17.85), 700); L = loop(v, .7, .18); o = []
        for k, P in enumerate((((0, .5, .62, .56), (.6, .8, .58, .46)), ((0, .35, .66, .70), (.42, .4, .62, .60), (.9, .9, .60, .44)), ((0, 1.2, .52, .48),))): x = blank(2.4, False); [put(x, lev(fade(drop(size(L, d*1.5), a, b)[:int(d*SR)], .06, .2), -17), t) for t, d, a, b in P]; o.append(lev(room(lp(x, 620), 1.4, .45, 900)[:, :int(2.6*SR)], -16))
        return o
    @S(db=0)
    def trap_snap():                                       # the iron jaw in the corner of the kitchen
        o = blank(1.6); put(o, lev(cut(load(48980))[:int(.5*SR)], -5), 0, 1, -.2); put(o, lev(pitch(events(hp(load(396240), 400), gap=.1, longest=.35)[0], .8), -8), 0, 1, .2); put(o, lev(pitch(cut(load(319531, .0, 1.3)), .8)[:int(1.1*SR)], -17), .03); return lev(stop(room(o, .7, .2, 5000)[:, :int(1.5*SR)], .3), -5)
    @S(db=-2)
    def cat_below():                                       # a cat seen from the floor: every pad that comes down is a sack of earth
        o = []
        for k in range(4): x = blank(.8, False); put(x, lev(lp(pitch(events(load(403600), n=10, longest=.25)[k*2], .5), 420), -11), 0); put(x, lev(lp(load(332661), 90)[:int(.5*SR)], -13), 0); o.append(stop(x, .2))
        return o
    @S("src", -6, True)
    def under_floor():                                     # earth, old wood, water somewhere, three hundred families asleep
        D = 16.0; o = blank(D); put(o, rms(loop(even(lp(load(113173), 260), .6), D), -33), 0, 1, -.4); put(o, rms(loop(even(lp(hp(load(33561), 60), 420), .8), D), -36), 0, 1, .5); d = [lev(room(x, 1.1, .35, 3000), -29) for x in events(hp(load(422873), 300), n=6)]; N = [lev(hp(pitch(x, 1.8), 900), -37) for x in events(hp(load(398490), 300), n=6, longest=.10, gap=.06)]
        for k in range(9): put(o, d[k % len(d)][0], u(0, D), db(u(-9, 0)), u(-1, 1), True)
        for k in range(50): put(o, N[k % len(N)], u(0, D), db(u(-10, 0)), u(-1, 1), True)
        return o
