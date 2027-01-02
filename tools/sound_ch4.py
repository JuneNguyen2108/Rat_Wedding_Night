"""Sounds of Chapter 4, the cats (docs/2027-01-02-chapter4-design.md). All from CC0 recordings (tools/sound_cast.txt). BEATS are the same as in godot/scripts/chapter4.gd: "Tuyết ơi. Ăn cơm không?" as a cat hears it."""
import numpy as np
BEATS = (0, .40, 1.15, 1.50, 1.85)
def register(m):
    SR, db, u, S = m.SR, m.db, m.u, m.sound
    load, hp, lp, bell, lev, rms, cut, fade, pitch, far, room, events, blank, put, loop, even, soft = (getattr(m, k) for k in "load hp lp bell lev rms cut fade pitch far room events blank put loop even soft".split())
    def glide(x, r0, r1, d): n = int(d*SR); sp = np.linspace(r0, r1, n); p = np.cumsum(sp); return np.interp(p, np.arange(len(x)), x, right=0)
    def words(i, a, r, top, heavy=1.0):                    # five syllables: a tone that rises, a level one; three level ones, the last lifts like a question
        x = load(i, a); o = blank(3.0, False)
        for t, (r0, r1, d) in zip(BEATS, ((1.06, 1.34, .24), (1.04, .98, .36), (1.02, 1.02, .22), (.98, .96, .24), (1.0, 1.14, .42))):
            s = lev(fade(glide(x, r*r0, r*r1, d), .025, .09), -13); b = lev(lp(pitch(load(373915), .7), 260)[:int(.12*SR)], -25)*heavy; put(o, s, t, db(u(-1, 1))); put(o, b, t)
        return lev(room(lp(bell(o, 520, 5), top), .35, .16, 1800), -13)
    @S(db=1)
    def ti_calls(): return [words(183565, a, r, 1150) for a, r in ((8.05, 1.0), (8.1, 1.06))]
    @S(db=1)
    def man_calls(): return [words(275808, .10, 1.22, 900, 1.6)]
    # ---------- the four men ----------
    @S(db=-1)
    def anvil_hit():
        A = [cut(load(i)) for i in (386117, 386114)]+events(load(420102), gap=.5, longest=.7, n=3); o = []
        for k, a in enumerate(A): x = blank(1.5); put(x, lev(bell(a[:int(.7*SR)], 2600, 4), -12), 0); put(x, lev(far(a[:int(.5*SR)], 3600, 1.1, .6), -24), .02); o.append(x)
        return o
    @S(db=0)
    def quench(): x = blank(3.2); q = load(405755); q = cut(q, -46); put(x, lev(hp(q, 500)[:int(2.4*SR)], -12), 0); put(x, lev(lp(load(405754)[int(.2*SR):int(2.2*SR)], 3000), -18), .05); return [x]
    @S(db=0)
    def laugh_men():                                       # three of them, under a roof; it is louder than it has to be
        o = []
        for a, b, r in ((.1, 2.6, .94), (0, 2.7, .86)): x = blank(3.0); put(x, lev(fade(pitch(load(399089, a, b), r), .05, .25), -15), 0, 1, -.15); put(x, lev(fade(load(421723, .2, 2.0), .03, .2), -18), .3, 1, .3); o.append(lp(x, 2600))
        return o
    @S(db=0)
    def laugh_one(): c = load(421723); return [lev(far(fade(pitch(c[int(.15*SR):int(1.75*SR)], r), .01, .1), 2400, .7, .3), -14) for r in (.90, .96)]
    @S(db=0)
    def cough_two():                                       # dry, twice, before he speaks
        a = load(432380); y = [fade(hp(a[int(s*SR):int(e*SR)], 150), .01, .10) for s, e in ((.80, 1.55), (2.38, 3.15), (6.15, 6.95))]; o = []
        for p, q in ((0, 1), (2, 1)): x = blank(1.9); put(x, lev(lp(y[p], 3800), -13), .02); put(x, lev(lp(y[q], 3800), -15), .62); o.append(x)
        return o
    @S(db=0)
    def pipe_smoke():                                      # a bamboo water pipe: the long pull, then the breath let go
        x = blank(4.2); b = load(420869, 1.6, 4.2); n = len(b); b = b*(.35+.65*np.linspace(0, 1, n)**1.5); put(x, lev(fade(lp(hp(pitch(b, .82), 140), 2600), .05, .12), -13), 0); put(x, lev(fade(lp(load(410792, .4, 3.0), 1400), .05, .1), -19), .1)
        a = load(202271); a = fade(lp(hp(pitch(a[int(.3*SR):int(1.5*SR)], .7), 300), 3000), .2, .7); put(x, lev(a, -22), 3.0 if len(a)/SR < 1.3 else 2.7); return [x]
    @S(db=-1)
    def jar_lid(): x = blank(1.6); put(x, lev(lp(pitch(events(load(400188), n=2, longest=.5)[0], .8), 1500), -10), .0); put(x, lev(lp(pitch(cut(load(389685)), .55), 1500)[:int(1.0*SR)], -14), .02); put(x, lev(lp(load(332661), 130)[:int(.6*SR)], -13), .01); return [x]
    # ---------- the cats ----------
    @S(db=-3)
    def cat_trill(): x = load(200336); return [lev(room(fade(x[int(a*SR):int(b*SR)], .02, .08), .3, .1, 5000), -14) for a, b in ((3.35, 4.25), (7.55, 8.5), (5.1, 5.95))]+[lev(room(cut(load(415107)), .3, .1, 5000), -14)]
    @S(db=-3)
    def mew_small(): return [lev(lp(far(fade(load(418159, 1.95, 2.75), .02, .1), 2600, .9, .35), 3500), -15)]
    @S(db=1)
    def cobra_hiss():                                      # everything else has stopped for it
        x = blank(4.6); h = hp(load(406089, .4, 4.9), 900); put(x, lev(fade(bell(h, 3800, 5), .12, .6), -12), 0); put(x, lev(hp(cut(load(343927)), 1200), -14), 3.6, 1, .3); return [x]
    @S(db=1)
    def cobra_bite(): x = blank(1.4); put(x, lev(hp(cut(load(343928)), 800), -9), 0); put(x, lev(lp(pitch(events(load(400188), n=2, longest=.3)[1], .7), 700), -7), .10); y = cut(load(350411)); put(x, lev(fade(y[:int(.9*SR)], .01, .3), -11), .14); return [x]
    @S(db=-1)
    def rice_rustle():                                     # something small between the stalks
        a = hp(load(411070), 900); b = hp(load(319206), 700); o = []
        for k, t in enumerate((.3, 1.9, 3.4, 5.2, 6.6)):
            x = blank(.8, False)
            for q in range(3): s = a[int((t+.22*q)*SR):int((t+.22*q+.12)*SR)]; put(x, lev(lp(fade(s, .01, .06), 7000), -16+u(-3, 1)), .17*q+u(0, .04))
            put(x, lev(fade(b[int((.9+.3*k)*SR):int((1.3+.3*k)*SR)], .02, .1), -20), .1); o.append(x)
        return o
    @S(db=0)
    def rice_crash(): a = hp(load(411070), 300); x = blank(1.3); put(x, lev(fade(a[int(.35*SR):int(1.25*SR)], .005, .35), -11), 0); put(x, lev(lp(pitch(events(load(400188), n=2, longest=.3)[0], .6), 400), -12), .02); return [x]
    # ---------- rock ----------
    T = lambda r=1.0, k=0: (lambda c: lev(hp(pitch(c[k % len(c)], r), 500), -15))(events(hp(load(389692), 400), gap=.25, longest=.16, n=6))
    def knock_(r, k): x = blank(.30, False); put(x, T(r, k), 0); put(x, lev(lp(pitch(events(load(104002), n=3, longest=.2)[k % 3], .9), 1600), -16), 0); return x
    @S(db=1)
    def claw_tap(): return [lev(room(knock_(1.0+.05*k, k), 1.7, .34, 3600), -12) for k in range(4)]
    @S(db=2)
    def tap_back():                                        # from somewhere else, heavier, and not an echo
        return [lev(room(knock_(.62+.03*k, k), 2.4, .5, 2600), -12) for k in range(4)]
    @S(db=1)
    def joints():                                          # forty of them change, and nobody cries out
        B = [hp(x, 200) for x in events(load(249811), gap=.08, longest=.3, n=6)]+[cut(load(395423))]; o = []
        for k in range(3):
            x = blank(2.6); [put(x, lev(pitch(B[(q*3+k) % len(B)], u(.55, 1.1)), -17+u(-5, 3)), u(0, 1.9), 1, u(-.9, .9)) for q in range(11)]; o.append(room(x[:, :int(2.4*SR)].mean(0), 1.4, .3, 3000))
        return [lev(x, -12) for x in o]
    @S(db=1)
    def sledge():                                          # a hammer as long as a leg, on old brick, at noon
        H = events(load(344438), gap=.45, longest=.9, n=4); return [(lambda x: (put(x, lev(h, -10), 0), put(x, lev(lp(load(332661), 120)[:int(.8*SR)], -11), .01), put(x, lev(far(h, 1500, 1.4, .6), -22), .05), x)[-1])(blank(1.8)) for h in H]
    @S(db=1)
    def crawl_rock():                                      # one pull of something that has no eyes: stone under a belly, joints, nails that come last
        g = lp(pitch(load(390858), .55), 1500); B = [hp(x, 200) for x in events(load(249811), gap=.08, longest=.3, n=6)]; o = []
        for k in range(4):
            x = blank(1.15, False); a = int((.2+.35*k)*SR) % max(1, len(g)-SR); put(x, lev(fade(g[a:a+int(.8*SR)], .12, .3), -12), 0); put(x, lev(pitch(B[k], .6), -20), .22)
            for q in range(3): put(x, lev(T(.8, k+q), -19), .62+.07*q)
            o.append(lev(fade(hp(room(x, .45, .16, 2600), 75)[..., :int(1.6*SR)], .004, .3), -12))   # short: a new one comes every 1.1 s
        return o
    @S(db=1)
    def paw_grope():                                       # a forepaw in a hole made for a rat: it feels along the stone and finds nothing
        g = hp(load(390858), 350); o = []
        for k in range(3):
            x = blank(1.3, False)
            for q in range(3): a = int((.1+.3*k+.22*q)*SR) % max(1, len(g)-SR//2); put(x, lev(fade(pitch(g[a:a+int(.34*SR)], .8+.1*q), .03, .1), -13-2*q), .05+.30*q); put(x, lev(T(1.1, k+q), -16), .02+.30*q)
            o.append(lev(room(x, .3, .12, 3500), -12))
        return o
    @S(db=-1)
    def lord_pounce():                                     # no warning: the stone lets go of him, and then the whole weight
        x = blank(1.5); put(x, lev(T(.5, 1), -14), 0); put(x, lev(fade(hp(pitch(cut(load(350411)), .62), 70)[:int(1.1*SR)], .01, .35), -10), .10); put(x, lev(lp(pitch(events(load(400188), n=2, longest=.3)[1], .5), 500), -7), .34); return [x]
    # ---------- beds ----------
    @S("bed", -8, True)
    def rain_tiles():                                      # heard by somebody who lies on them
        D = 31.0; o = m.bedloop(415236, D, -30, 250, 9000)+m.bedloop(398737, D, -36, 120, 5000)+m.bedloop(398741, D, -37, 500, 7000); w = [lev(hp(s, 900), -30) for s in events(hp(load(422873), 600), gap=.15, longest=.15)][:5]; return m.scatter(o, w, 60)
    @S("bed", -7, True)
    def cave_air():
        D = 37.0; o = m.bedloop(392668, D, -36, 60, 6000)+np.stack([rms(loop(even(lp(pitch(load(327771), .6), 220), .8), D), -36)]*2); w = [lev(far(s, 3200, 2.6, .5), -27) for s in events(load(422873), gap=.15, longest=.3)][:5]; return m.scatter(o, w, 16)
    @S("bed", -7, True)
    def many_breaths():                                    # forty that sleep, or do as if
        D = 29.0; o = blank(D); a = lp(hp(load(33561), 60), 900)
        for k in range(26): s = pitch(a[int(u(0, max(.1, len(a)/SR-3))*SR):][:int(2.4*SR)], u(.5, .9)); s = s*np.sin(np.linspace(0, np.pi, len(s)))**2; put(o, lev(s, -27+u(-6, 2)), u(0, D), 1, u(-1, 1), True)
        return m.ring(room(o, 1.6, .35, 2000), o.shape[-1])
