"""Sounds of Chapter 1, cut from recordings that are already on the cast list (tools/sound_cast.txt). build_sound.py loads this file."""
import numpy as np
def register(m):
    S, SR, D = m.sound, m.SR, m.D; load, hp, lp, lev, cut, fade, pitch, room, events, blank, put, scatter, u, foot, bedloop, loop, even, rms = (getattr(m, k) for k in "load hp lp lev cut fade pitch room events blank put scatter u foot bedloop loop even rms".split())
    def feet(): return [foot(403600, t, dark=2000, low=95) for t in (.1, 1.05, 1.58, 5.28, 5.6, 5.93, 6.55, 7.18)] + [foot(388518, t, dark=1900, low=95) for t in (.12, .54, .91, 1.39, 1.88, 2.97)] + [foot(353799, t, d=.24, dark=1800, low=80, crest=8) for t in (.33, 1.32, 2.28, 3.2, 4.18)]
    @S("src", -6, True)
    def many_feet():                                        # a crowd that tries to walk softly
        o = blank(9.0); F = [lev(pitch(f, r), -24) for f in feet() for r in (1.12, 1.35)]; scatter(o, F, 118, (-13, -3)); c = loop(lp(hp(load(396429), 250), 2600), 9.0); return o + lev(m.wide(c, 4.1), -36)
    @S(db=-5)
    def feet_yard():                                        # they come into the yard, and stop at the step
        o = blank(4.6); F = [lev(f, -21) for f in feet()]
        for k in range(46): put(o, F[m.rng.integers(len(F))], u(0, 3.7)**.95, m.db(u(-11, -1)), u(-.8, .8))
        return fade(room(o, .5, .12, 3000), .5, .4)
    @S(db=-5)
    def bar_in():
        H = events(load(104002), n=4, longest=.4); a = hp(load(429143), 120); o = []
        for k in range(3): x = blank(.95, False); put(x, lev(fade(lp(a[int(.15*SR):int(.60*SR)], 3000), .05, .12), -23), 0); put(x, lev(H[k % len(H)], -13), .40+.03*k); o.append(lev(room(x, .3, .12), -13))
        return o
    @S(db=-6)
    def bar_out():
        H = events(load(104002), n=4, longest=.4); a = hp(load(413284), 120); o = []
        for k in range(2): x = blank(.9, False); put(x, lev(pitch(H[(k+1) % len(H)], 1.15), -17), 0); put(x, lev(fade(lp(a[int(.1*SR):int(.62*SR)], 3200), .04, .15), -20), .08); o.append(lev(room(x, .3, .12), -15))
        return o
    @S(db=-7)
    def oc():                                               # a dry wooden hinge that is not a hinge: two short calls
        a = hp(load(398746, 0, 3.2), 200); e = m.env(a); p = int(np.argmax(e[20:-60])+20)*441; g = lp(hp(pitch(a[max(0, p-int(.05*SR)):p+int(.30*SR)], .80), 260), 1900); o = []
        for q, gap in ((1.0, .62), (.92, .74), (1.06, .50)):
            x = blank(2.0, False); s = m.bell(m.bell(fade(pitch(g, q), .02, .14), 520, 7, 2), 1150, 6, 2.5); put(x, lev(s, -19), .05); put(x, lev(pitch(s, .94), -21), .05+gap); o.append(lev(room(x, .8, .28, 2600), -18))
        return o
    @S(db=-4)
    def tile_step():                                        # weight on an old roof: the tile gives, its neighbour ticks
        T = events(hp(load(138058), 90), n=4, longest=.4); c = events(hp(load(32912), 400), gap=.3, longest=.2)[:3]; o = []
        for k in range(4): x = blank(1.1, False); put(x, lev(lp(pitch(T[k % len(T)], .60), 1500), -14), 0); put(x, lev(lp(pitch(c[k % len(c)], .55), 2600), -25), .10+.05*k); o.append(lev(room(x, .4, .15, 2500), -14))
        return o
    @S(db=-6)
    def earth():                                            # somebody small pushes loose earth under a door
        b = hp(load(376797), 160); o = []
        for a in (.4, 1.7, 3.0, 4.4): x = fade(lp(b[int(a*SR):int((a+.55)*SR)], 3400), .05, .2); y = blank(.8, False); put(y, lev(x, -20), 0); put(y, lev(lp(pitch(x[:int(.25*SR)], 1.5), 5000), -27), .22); o.append(y)
        return o
    @S(db=-8)
    def claw():                                             # one nail drawn slowly over trodden earth
        c = hp(load(398490), 180); H = events(c, gap=.12, longest=.6, n=6); b = lp(hp(load(420117), 300), 3200); o = []
        for k, h in enumerate(H[:4]): x = blank(.95, False); h = fade(lp(pitch(h, .62), 2700), .03, .15); put(x, lev(h, -20), .02); put(x, lev(fade(b[int((.5+k)*SR):int((1.1+k)*SR)], .08, .25), -30), 0); o.append(lev(x, -20))
        return o
    @S("src", -20, True)
    def lamp_flame(): return rms(loop(even(lp(hp(load(327771), 200), 900)), 7.0), -34)
    @S("src", -8, True)
    def straw_fire():
        o = blank(8.0, False); P = [lev(x, -24) for x in events(hp(load(429508), 700), gap=.05, longest=.12, n=14)]; o += rms(loop(even(lp(load(113176), 420)), 8.0), -33)
        for k in range(130): put(o, P[m.rng.integers(len(P))], u(0, 8), m.db(u(-20, -5)), wrap=True)
        return o
    @S("bed", -10, True)
    def stream(): x = bedloop(423488, D, -40, 250, 3800); y = bedloop(372546, D, -42, 200, 2600); return x + y
    @S("bed", -9, True)
    def field(): return bedloop(371719, D, -38, 150, 5200) + bedloop(327771, D, -44, 60, 700) + bedloop(113173, D, -47, 60, 500)      # wind over ripe rice, no birds
    @S("bed", -10, True)
    def field_far(): return bedloop(268954, D, -40, 1500, 6500) + bedloop(398004, D, -46, 600, 7000)                                    # insects, only behind him
    @S("bed", -10, True)
    def frogs(): return bedloop(149092, D, -38, 250, 4200) + bedloop(262001, D, -44, 250, 4200)
    @S("bed", -9, True)
    def junction():
        o = bedloop(327771, D, -42, 60, 900) + bedloop(387964, D, -46, 900, 9000) + bedloop(371719, D, -46, 500, 8000); c = [lev(x, -32) for x in events(hp(load(118960), 250), n=5, longest=1.2, gap=.4)]; return scatter(o, c, 9, (-12, -3))
    @S("src", -9, True)
    def hall_phone(): x = hp(load(432689), 250); return lev(room(lp(loop(x, min(9.0, len(x)/SR-1.6)), 3600), .9, .35, 2600), -19)        # the old bell, behind a locked door
    @S("src", -11, True)
    def kettle(): return rms(loop(even(hp(load(118202), 500), k=.9), 8.0), -30)
    @S(db=-9)
    def cough_old(): return [lev(room(pitch(cut(load(154434)), .84), .4, .2), -18), lev(room(pitch(events(load(383782), n=1)[0], .80), .4, .2), -19)]
    @S(db=-13)
    def cough_kid(): return lev(room(pitch(cut(load(154434)), 1.62), .3, .1), -22)
    @S(db=-10)
    def stick_tap(): return [lev(lp(pitch(h, 1.25), 3800), -20) for h in events(load(104002), n=4, longest=.3)]                          # a chopstick on a plastic stool
    @S(db=-8)
    def cloth_wind(): x = hp(load(431655), 120); return [lev(fade(pitch(x[int(a*SR):int((a+1.1)*SR)], .8), .2, .5), -22) for a in (.0, .5) if len(x) > (a+1.1)*SR] or lev(fade(cut(x), .1, .3), -22)
