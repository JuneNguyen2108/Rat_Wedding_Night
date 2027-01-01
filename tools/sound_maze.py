"""Sounds of the maze, of the lane that begins again, and of the sky over the field (docs/2027-01-01-loop-maze-design.md). All from CC0 recordings (tools/sound_cast.txt)."""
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
    def drop(x, r0, r1): n = len(x); sp = np.linspace(r0, r1, int(n/((r0+r1)/2))); p = np.minimum(np.cumsum(sp), n-2); return np.interp(p, np.arange(n), x)
    def back(x, d, k=4.0): x = size(x, d)[::-1]; return x*np.exp(-k*np.linspace(1, 0, len(x)))
    def stop(x, tail=.02): return fade(x, .001, tail)
    def paws(): return [lev(lp(hp(pitch(x, 1.25), 160), 2600), -20) for x in events(load(403600), n=12, longest=.16)]
    def cries(): return [cut(load(350411)), cut(load(406613)), cut(hp(load(395917), 90)), cut(hp(load(49784, 5, 8), 90)), cut(load(45199))]
    @S("src", -6, True)
    def swarm_walk():                                      # a hundred small weights on trodden earth, none of them in step
        D = 6.0; o = blank(D, False); F = paws()
        for k in range(190): put(o, F[m.rng.integers(len(F))], u(0, D), db(u(-16, -4)), wrap=True)
        c = loop(even(lp(hp(load(420117), 400), 2600), .5), D, .6); return rms(o, -26)+rms(c, -37)
    @S("src", -3, True)
    def swarm_run():                                       # the same hundred, running: paws like rain, claws on earth, a breath here, half a cry there
        D = 7.0; o = blank(D, False); F = paws()
        for k in range(620): put(o, F[m.rng.integers(len(F))], (k+u(-2, 2))*D/620, db(u(-12, 0)), wrap=True)
        g = loop(even(hp(pitch(load(376797), .8), 700), .4), D, .6); put(o, rms(g, -34), 0, 1, wrap=True); C = cries()
        for k in range(9): x = C[k % 5]; a = u(0, max(.1, len(x)/SR-.7)); put(o, lev(fade(pitch(x[int(a*SR):int((a+u(.3, .7))*SR)], u(.7, 1.35)), .03, .12), -25), k*D/9+u(0, .4), db(u(-5, 0)), wrap=True)
        return rms(soft(o*1.2, .8), -20)
    @S(db=-4)
    def s_eyes_open():                                     # nothing that strikes: a bow on glass, and a hundred wet lids
        o = blank(2.4); a = load(372850, .5); put(o, lev(fade(hp(size(pitch(a, .75), 2.2), 300), 1.3, .4), -22), 0, 1, -.5); put(o, lev(fade(hp(size(pitch(a, .79), 2.2), 300), 1.3, .4), -22), 0, 1, .5); W = [lev(hp(x, 900), -24) for x in events(hp(load(390801), 500), n=6, longest=.10)]
        for k in range(40): put(o, W[m.rng.integers(len(W))], .5+u(0, 1.5), db(u(-10, 0)), u(-1, 1))
        return o
    @S(db=-3)
    def s_swarm():                                         # one cry, and then all of them
        o = blank(3.0); C = cries(); put(o, lev(stop(drop(C[0], .9, .7)[:int(.5*SR)], .05), -12), 0, 1, 0)
        for k in range(34): x = C[m.rng.integers(5)]; a = u(0, max(.1, len(x)/SR-1.3)); put(o, lev(fade(drop(x[int(a*SR):int((a+u(.6, 1.3))*SR)], u(.6, 1.5), u(.5, 1.2)), .02, .15), -18), .36+abs(m.rng.normal(0, .5)), db(u(-9, 0)), u(-1, 1))
        put(o, lev(lp(load(332661), 140)[:int(1.4*SR)], -12), .36); return lev(stop(room(o, .7, .14, 5000)[:, :int(2.9*SR)], .5), -8)
    @S(db=-5)
    def s_lift():                                          # the cloth goes over his face, and the chalk lifts from the board
        o = []; c = hp(load(396429), 200); t = [lev(x, -20) for x in events(hp(load(398490), 500), n=4, longest=.12)]
        for k in range(3): x = blank(.7, False); put(x, lev(fade(c[int((.2+.5*k)*SR):int((.75+.5*k)*SR)], .03, .2), -18), 0); put(x, lev(fade(lp(pitch(load(425694), .7), 1400)[:int(.5*SR)], .05, .2), -22), .02); put(x, t[k], .40); o.append(x)
        return o
    @S(db=-2)
    def s_trip():                                          # the earth goes from under his foot; the music is torn off
        o = blank(1.0, False); c = hp(load(396429), 150); put(o, lev(fade(pitch(c, 1.3)[:int(.35*SR)], .005, .1), -14), .02); put(o, lev(stop(lp(pitch(events(load(420117), n=1, longest=.4)[0], .8), 2500), .1), -13), .0); put(o, lev(back(lp(load(375531), 3000), .42, 5), -18), 0); return o
    @S(db=-1)
    def body_fall():                                       # knees, hands, chin
        o = blank(1.2, False); T = [lp(pitch(x, .62), 420) for x in events(load(400188), n=2, longest=.5)]; g = lp(hp(load(420117), 200), 3200)
        for t, l, k in ((0, -14, 0), (.09, -11, 1), (.19, -15, 0)): put(o, lev(stop(T[k], .15), l), t)
        put(o, lev(fade(g[:int(.5*SR)], .005, .3), -20), .03); put(o, lev(fade(hp(load(414213), 200)[:int(.45*SR)], .01, .12), -21), .10); return lev(o, -10)
    @S(db=-2)
    def s_drag():                                          # a body over dry earth, in three pulls, and ten nails that find nothing
        o = blank(3.1); g = lp(hp(load(420117), 120), 3600); s = hp(load(386195), 120); n = [lev(hp(pitch(x, .8), 500), -20) for x in events(hp(load(398490), 200), n=6, longest=.4)]; C = cries()
        for t, d, l in ((0, .85, -13), (.92, .95, -10), (1.85, 1.1, -8)): put(o, lev(fade(size(pitch(g, .8), d), .04, .12), l-3), t, 1, -.2); put(o, lev(fade(lp(size(pitch(s, .6), d), 1800), .05, .15), l-7), t, 1, .2)
        for k in range(16): put(o, n[k % len(n)], .15+k*.17+u(0, .05), db(u(-7, 0)), (-.5, .5)[k % 2])
        for k in range(12): x = C[k % 5]; put(o, lev(fade(pitch(x[:int(.8*SR)], u(.6, 1.1)), .05, .2), -22+k*.7), .5+k*.19, 1, u(-1, 1))
        o = o[:, :int(2.95*SR)]; return lev(stop(o, .01), -8)
    @S(db=-3)
    def s_written():                                       # high above it: one great gong, far down, and a whole village that answers amen in its throat
        o = blank(7.0); put(o, lev(fade(pitch(load(375533), .55)[:int(6.5*SR)], .002, 3), -13), 0); v = lp(load(183565, 16.95, 17.85), 900); L = loop(v, .7, .18)
        for r, p in ((.5, -.5), (.503, .5), (.75, -.2), (.374, .2)): put(o, lev(fade(size(pitch(size(L, 9), r), 5.6), 2.0, 2.0), -23), .8, 1, p)
        return lev(room(o, 2.2, .3, 3000)[:, :int(7*SR)], -12)
    # ---------- the lane that begins again ----------
    @S(db=-3)
    def s_loop():                                          # the world is turned over like a page: everything backwards into one dull beat
        o = blank(1.9); put(o, lev(back(hp(load(375493), 200), .75, 5), -15), 0, 1, -.6); put(o, lev(back(cut(load(324895)), .75, 4), -17), 0, 1, .6); k = lp(pitch(load(373915), .46), 110)[:int(.8*SR)]; put(o, lev(stop(k, .5), -9), .74); c = load(372850, .5); put(o, lev(fade(hp(size(pitch(c, .5), 1.1), 200), .02, .9), -22), .74); return stop(o, .2)
    @S(db=-4)
    def run_up():                                          # bare small feet come running up behind him, and stop where he could touch them
        o = blank(2.4, False); F = [lev(lp(hp(pitch(x, 1.3), 150), 3400), -15) for x in events(load(403600), n=10, longest=.2)]; t = 0; k = 0
        while t < 1.75: put(o, F[k % len(F)], t, db(-20+20*t/1.75)); t += .17-.02*t; k += 1
        b = lp(hp(pitch(load(394732, .1), 1.25), 300), 3000); put(o, lev(fade(b[:int(.5*SR)], .05, .2), -24), 1.86); return o
    @S(db=-3)
    def name_call():                                       # somebody calls from the gate. The voice is right, the breath in it is not
        v = lp(hp(load(183565, 16.95, 17.85), 120), 2600); L = loop(v, .7, .18); o = blank(2.2, False)
        for t, d, r0, r1, l in ((0, .42, 1.12, 1.05, -19), (.50, .9, 1.02, .80, -17)): put(o, lev(fade(drop(size(L, d*1.3), r0, r1)[:int(d*SR)], .05, .22), l), t)
        return [lev(room(far(o, 2200, 1.4, .35), 1.2, .2, 2600), -18)]
    # ---------- the sky over the field ----------
    @S("src", -6, True)
    def sky_march():                                       # the same feet, but overhead, and the earth they tread is above them
        D = 6.4; o = blank(D); F = [lev(lp(pitch(x, .8), 900), -18) for x in events(load(403600), n=8, longest=.25)]
        for k in range(20):
            for q in range(4): put(o, F[m.rng.integers(len(F))], k*D/20+abs(m.rng.normal(.02, .03)), db(u(-9, 0)), u(-.8, .8), True)
        return m.ring(room(lp(o, 1500), 2.4, .5, 1400), int(D*SR))
    @S(db=-3)
    def pole_bow():                                        # concrete that bends: a long low groan of iron, wires that sing
        b = load(375551); w = hp(load(319527), 300); o = []
        for k in range(3): x = blank(3.0, False); put(x, lev(fade(lp(pitch(b, .34+.05*k), 900)[:int(2.6*SR)], .25, 1.0), -16), 0); put(x, lev(fade(pitch(w, .5+.1*k)[:int(1.8*SR)], .2, .8), -25), .3); put(x, lev(fade(lp(pitch(load(354095), .3), 700)[:int(1.4*SR)], .1, .5), -20), .2); o.append(x)
        return o
