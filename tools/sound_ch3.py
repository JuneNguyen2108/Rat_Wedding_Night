"""Sounds of Chapter 3 that nothing else makes (docs/2027-01-02-chapter3-design.md). All from CC0 recordings already in tools/sound_cast.txt."""
import numpy as np
def register(m):
    SR, db, u, S = m.SR, m.db, m.u, m.sound
    load, hp, lp, bell, lev, rms, cut, fade, pitch, room, events, blank, put, loop, even, soft = (getattr(m, k) for k in "load hp lp bell lev rms cut fade pitch room events blank put loop even soft".split())
    @S("src", -3, True)
    def flood():                                           # a wall of water in a pipe, heard from in front
        D = 8.0; o = blank(D); r = load(372546); put(o, rms(loop(even(lp(hp(pitch(r, .55), 60), 1500), .8), D), -19), 0, 1, -.3); put(o, rms(loop(even(lp(pitch(load(417992, 0, 5), .5), 700), .8), D), -21), 0, 1, .3); put(o, rms(loop(even(hp(r, 1200), .8), D), -31), 0); return o
    @S(db=0)
    def s_tile():                                          # a paw comes through the roof
        o = []
        for k in range(3): x = blank(1.8); b = cut(load((172000, 233607)[k % 2])); put(x, lev(pitch(b, .62)[:int(1.2*SR)], -6), .04, 1, (-.4, .4, 0)[k]); put(x, lev(lp(load(332661), 120)[:int(.9*SR)], -7), .02); put(x, lev(fade(cut(load((350411, 45199, 406613)[k]))[:int(.7*SR)], .01, .2), -13), .20); [put(x, lev(pitch(t, .8), -19), .35+.13*q, 1, u(-.8, .8)) for q, t in enumerate(events(load(138058), n=6, longest=.2))]; o.append(x)
        return o
    @S(db=-1)
    def s_reach():                                         # the whole arm of a cat in a hole made for a rat
        o = []
        for k in range(3): x = blank(1.3); put(x, lev(fade(load(402238), .01, .1), -12), 0); put(x, lev(lp(pitch(cut(load(109359)), .7), 2400)[:int(.8*SR)], -9), .08); put(x, lev(hp(pitch(events(load(398490), gap=.1, longest=.6, n=5)[k], .7), 300), -12), .14, 1, (-.5, .5, 0)[k]); o.append(x)
        return o
    @S(db=-3)
    def s_thread():                                        # cloth between small teeth, and it gives
        o = []
        for k in range(3): x = blank(1.1); c = hp(load(431655), 300); put(x, lev(fade(pitch(c, 1.1+.1*k)[int(.1*SR):int(.8*SR)], .01, .2), -11), .02); put(x, lev(lp(load(332661), 150)[:int(.5*SR)], -14), .1); o.append(x)
        return o
