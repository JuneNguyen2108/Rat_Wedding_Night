"""Sounds of the night built around one rule (docs/2027-01-01-hunt-design.md): while it makes a noise, go; when it falls silent, stand.
Every loop can be cut dead at any moment. Every fright has a sound of its own, used once. All from CC0 recordings (tools/sound_cast.txt)."""
import numpy as np
def register(m):
    SR, db, u = m.SR, m.db, m.u
    def tame(x):                                           # no click sticks out of a soft sound: peaks stay within 11 dB of its loudest tenth of a second
        e = m.env(x if x.ndim == 1 else np.sqrt((x**2).mean(0)), 4410) if x.shape[-1] > 8820 else np.array([np.sqrt((x**2).mean())]); k = max(e.max(), 1e-6)*3.5; return k*np.tanh(x/k)
    def S(*a, **k):
        def deco(f):
            def g(): L = f(); return [tame(x) for x in L] if isinstance(L, list) else tame(L)
            g.__name__ = f.__name__; return m.sound(*a, **k)(g)
        return deco
    load, hp, lp, bell, lev, rms, cut, fade, pitch, far, room, events, blank, put, scatter, loop, even, soft, env, foot, wide = (getattr(m, k) for k in "load hp lp bell lev rms cut fade pitch far room events blank put scatter loop even soft env foot wide".split())
    def size(x, d): n = int(d*SR); return np.tile(x, n//len(x)+1)[:n] if len(x) < n else x[:n]
    def back(x, d, k=4.0): x = size(x, d)[::-1]; return x*np.exp(-k*np.linspace(1, 0, len(x)))
    def drop(x, r0, r1): n = len(x); sp = np.linspace(r0, r1, int(n/((r0+r1)/2))); p = np.minimum(np.cumsum(sp), n-2); return np.interp(p, np.arange(n), x)      # the voice slides down
    def stop(x, tail=.02): return fade(x, .001, tail)
    def wide_(x, d=.011): k = int(d*SR); return np.stack([x, np.pad(x, (k, 0))[:len(x)]])
    # ---------- what you may walk under ----------
    @S("src", -5, True)
    def rat_gnaw():                                        # wet, greedy, quick: a mouth too small for a rice bowl
        D = 6.0; o = blank(D, False); a = loop(even(hp(load(233168), 120), .6), D, .6); b = loop(even(hp(pitch(load(390801, .6), 1.25), 300), .5), D, .6); t = loop(hp(load(119129), 900), D, .6)
        o += rms(bell(pitch(size(a, D*1.3), 1.3)[:len(o)], 900, 5), -20)+rms(b, -25)+rms(t, -36); C = [lev(x, -22) for x in events(hp(load(406431), 500), n=3, longest=.3)+events(hp(load(406427), 500), n=3, longest=.3)]
        for k in range(9): put(o, C[m.rng.integers(len(C))], k*D/9+u(0, .3), db(u(-9, -1)), wrap=True)
        return loop(np.concatenate([o, o[:int(.5*SR)]]), D, .3)
    @S("src", -5, True)
    def rat_teeth():                                       # the one that walks: teeth ground together, small nails on earth, a mutter
        D = 5.6; o = blank(D, False); t = loop(even(hp(pitch(load(119129), .74), 350), .4), D, .5); e = .35+.65*np.clip(np.sin(np.arange(len(t))/SR*2*np.pi*(8/D))*3, 0, 1); o += rms(t*e, -23)
        N = [lev(hp(pitch(x, 1.5), 700), -24) for x in events(hp(load(398490), 300), n=6, longest=.14, gap=.08)]
        for k in range(16): put(o, N[k % len(N)], k*D/16+u(0, .03), db(u(-6, 0)), wrap=True)
        v = fade(lp(hp(pitch(load(429331, .5, 4.6), 1.55), 420), 3600), .2, .3)[::-1]; put(o, lev(v, -25), .3, wrap=True); put(o, lev(v[:int(1.2*SR)], -28), 3.6, wrap=True); return o
    @S("src", -4, True)
    def purr_big():                                        # the whole house is its chest: you feel it in the floor before you hear it
        D = 11.0; a = loop(even(lp(load(33561), 220), .5), D); b = loop(even(lp(hp(pitch(load(395918), .60), 30), 1100), .7), D); c = loop(even(lp(hp(pitch(load(155651), .80), 40), 1800), .6), D)
        return rms(soft(rms(a, -19)+rms(bell(b, 110, 6), -17)+rms(c, -23), .8), -17)
    @S("src", -5, True)
    def march():                                           # the procession: a drum for feet that are too small, two shawms a hair apart, a gong every other bar
        B = 60/74; D = 16*B; o = blank(D); dr = lambda r, d: lev(lp(pitch(load(373919), r), 900)[:int(d*SR)]*np.exp(-np.arange(int(d*SR))/(.3*SR)), -12)
        for b in range(4):
            for t, r, g in ((0, .92, 0), (1, 1.02, -6), (2, .92, -1), (2.5, 1.06, -7), (3, 1.0, -4), (3.5, 1.1, -10)): put(o, fade(dr(r, 1.1), .001, .3), (b*4+t)*B+abs(m.rng.normal(0, .007)), db(g), -.08, True)
        g = lev(fade(pitch(load(375533), 1.12)[:int(5*SR)], .002, 2.5), -19); put(o, g, 0, 1, -.35, True); put(o, g, 8*B, .8, .3, True)
        for b in range(8): put(o, lev(fade(hp(load(375514), 900)[:int(.34*SR)], .001, .2), -25), (b*2+1)*B, 1, .5, True)
        OB = {62: 373668, 65: 373671, 70: 373666, 74: 373669}
        def note(q, d, det): i = min(OB, key=lambda k: abs(k-q)); x = cut(load(OB[i])); r = 2**((q-i+det)/12); x = pitch(x, r)[:int(d*SR)]; n = len(x); w = 1+.006*np.sin(np.arange(n)/SR*2*np.pi*5.1); x = np.interp(np.minimum(np.cumsum(w), n-2), np.arange(n), x); return fade(lp(soft(bell(bell(hp(x, 380), 1150, 7, 1.4), 2700, 9, 1.6)*6, .5), 6800), .03, .12)
        for q, t, d in ((69, 0, 2.6), (72, 3, .8), (70, 4, 2.4), (65, 6.6, 1.2), (64, 8, 3.2), (69, 11.5, .5), (70, 12, 1.4), (64, 13.6, 2.2)):
            put(o, lev(note(q, d*B, 0), -19), t*B, 1, -.3, True); put(o, lev(note(q, d*B, .34), -21), t*B+.03, 1, .35, True)
        F = [lev(hp(pitch(x, 1.5), 200), -24) for x in events(load(403600), n=10, longest=.2)]
        for k in range(32):
            for q in range(5): put(o, F[m.rng.integers(len(F))], k*B/2+abs(m.rng.normal(.02, .03)), db(u(-10, -2)), u(-.9, .9), True)
        return m.ring(room(o, 1.2, .18, 3600), o.shape[-1])
    # ---------- under it all ----------
    @S("src", -9, True)
    def hunt_low():                                        # cellos an octave too low, iron drawn over iron somewhere under the house
        D = 30.0; o = blank(D); c = loop(load(372854)[int(.8*SR):int(6*SR)], 4, 1.2)
        for r, t, d, g, pan in ((.42, 0, 17, 0, -.5), (.445, 9, 15, -3, .5), (.40, 18, 15, -1, -.2), (.60, 21, 10, -11, .7)): put(o, lev(lp(fade(size(pitch(size(c, 20), r), d), 4, 4), 700), -22), t, db(g), pan, True)
        put(o, lev(fade(pitch(load(375551), .35), .6, 5), -32), 12, 1, .6, True); put(o, lev(fade(lp(load(431390), 120), .5, 1), -26), 24, 1, 0, True); return o
    @S("src", -6, True)
    def hunt_high():                                       # somebody has seen you: bows that shiver, closer and closer together
        D = 7.0; o = blank(D); a = loop(hp(load(372862, .6), 90), D, 1.0); b = loop(hp(load(372850, .6), 250), D, 1.0); put(o, rms(a, -24), 0, 1, -.5); put(o, rms(pitch(size(a, D*1.1), 1.06)[:int(D*SR)], -26), 0, 1, .5); put(o, rms(b, -31), 0, 1, .2); n = int(D*SR); k = .6+.4*np.sin(np.arange(n)/SR*2*np.pi*2)**2
        return loop(np.concatenate([o*k, (o*k)[:, :int(SR)]], -1), D, .6)
    @S("src", -5, True)
    def breath_big():                                      # air through a nose as wide as a door
        D = 7.0; o = blank(D, False); i = lp(hp(pitch(load(394732, .2), .5), 60), 900); e = lp(hp(pitch(load(410343, .6, 5), .8), 40), 420); put(o, lev(fade(i[:int(2.4*SR)], .5, .7), -21), .1, wrap=True); put(o, lev(fade(e[:int(3.2*SR)], .4, 1.4), -19), 3.0, wrap=True); put(o, lev(fade(lp(load(395918, 1, 4), 500), .4, 1.2), -25), 3.1, wrap=True); return o
    # ---------- the rule ----------
    @S(db=-3)
    def hush():                                            # the noise stops: the room is sucked empty, then one low blow you feel more than hear
        o = blank(1.1, False); put(o, lev(back(lp(load(375530), 2500), .26, 5), -22), 0); k = lp(pitch(load(373915), .48), 110)[:int(.7*SR)]; put(o, lev(stop(k, .4), -13), .26); return stop(o, .2)
    @S(db=-8)
    def may_go():                                          # and it begins again: a small breath let out
        return lev(fade(lp(hp(load(394732, .9, 1.7), 300), 2600), .1, .5), -30)
    @S(db=-3)
    def nose():
        x = hp(load(260248), 200); return [lev(room(fade(pitch(x[int(a*SR):int((a+1.15)*SR)], 1.35), .01, .06), .3, .1), -17) for a in (.4, 1.7, 3.1)]
    @S(db=-8)
    def rat_cry():
        v = cut(hp(load(397651), 1500)); q = hp(load(143125), 400); p = cut(hp(load(233155), 250)); o = []
        for k, (a, r) in enumerate(((.35, 1.9), (.0, 2.2), (.8, 1.7))): x = blank(.75, False); put(x, lev(stop(pitch(p[int(a*SR):int((a+1.2)*SR)], r), .12), -15), 0); put(x, lev(stop(v[:int(.5*SR)], .1), -20), .03); put(x, lev(stop(q[int((6+k)*SR):int((6.5+k)*SR)], .1), -21), .05); o.append(lev(room(stop(x, .1), .5, .15), -14))
        return o
    @S(db=-5)
    def rat_talk():                                        # they say something to each other. It is nearly words
        w = hp(load(120671), 200); k = hp(load(428504, 1, 6), 300); o = []
        for a, r in ((.1, 1.5), (.8, 1.7), (1.3, 1.4)): x = pitch(w[int(a*SR):int((a+1.2)*SR)][::-1], r); y = pitch(k[int((a*2)*SR):int((a*2+1.0)*SR)][::-1], 1.35); n = min(len(x), len(y)); o.append(lev(room(fade(lev(x[:n], -18)+lev(lp(y[:n], 3000), -23), .03, .12), .4, .15), -18))
        return o
    @S(db=-3)
    def lamp_hood(): c = cut(hp(load(398490), 200)); return lev(stop(np.concatenate([lev(lp(events(load(104002), n=1, longest=.2)[0], 1800), -20), lev(lp(c[:int(.12*SR)], 2500), -28)])), -19)      # the hand goes round the glass
    # ---------- the cat ----------
    @S(db=-4)
    def cat_tread():                                       # no claws out, no hurry: only weight
        T = [lp(pitch(x, .5), 260) for x in events(load(400188), n=2, longest=.5)]; c = lp(hp(load(420117), 200), 1500); o = []
        for k in range(4): x = blank(.8, False); put(x, lev(stop(T[k % len(T)], .2), -13), .02); put(x, lev(fade(c[int((.3+k)*SR):int((.75+k)*SR)], .08, .25), -27), 0); o.append(lev(pitch(x, (1, .93, 1.06, .97)[k]), -13))
        return o
    @S(db=-3)
    def cat_song():                                        # far off, and answered by nothing
        x = cut(load(406613)); y = cut(load(350411)); return [lev(far(drop(x, .85, .62), 1500, 2.6, .6), -19), lev(far(drop(y, .72, .5), 1200, 2.8, .65), -19)]
    @S(db=-2)
    def cat_speaks():                                      # very near, very low, nearly a word
        y = cut(load(350411)); a = cut(hp(load(395917), 60)); return [lev(room(fade(lp(drop(y, .5, .36), 1900), .04, .3), .4, .12), -14), lev(room(fade(lp(drop(a[int(1.4*SR):int(2.9*SR)], .6, .42), 1800), .05, .3), .4, .12), -14)]
    @S(db=-5)
    def cat_roar():
        n = 2.6; o = blank(n); r = cut(load(326743)); f = cut(load(45199)); y = cut(load(350411)); l = load(270383)
        put(o, lev(stop(size(pitch(r, .8), 2.4), .5), -9), 0, 1, -.1); put(o, lev(stop(pitch(f, .55)[:int(2.3*SR)], .5), -11), .02, 1, .5); put(o, lev(stop(pitch(y, .45)[:int(2.4*SR)], .5), -11), 0, 1, -.6); put(o, lev(lp(stop(size(l, 2.4), .6), 400), -10), 0); return lev(fade(room(soft(o*1.4, .7), .8, .14, 4000), .001, .4), -7)
    @S(db=-1)
    def cat_spit(): x = cut(hp(load(395917), 90)); y = cut(hp(load(49784, 5, 8), 90)); return [lev(stop(pitch(x[:int(1.1*SR)], .74), .15), -11), lev(stop(pitch(y[:int(1.2*SR)], .7), .2), -11)]
    @S(db=-5)
    def claws_wood():                                      # four nails, slowly, down the whole door
        c = hp(load(398490), 160); H = events(c, gap=.12, longest=.7, n=6); t = hp(load(378292), 250); o = []
        for k in range(3): x = blank(1.5, False); [put(x, lev(fade(pitch(H[(k+q) % len(H)], .45+.05*q), .02, .2), -19), .03+q*.035) for q in range(4)]; put(x, lev(fade(lp(pitch(t[int((.3+k*.5)*SR):int((1.3+k*.5)*SR)], .7), 3800), .05, .3), -24), .05); o.append(lev(room(x, .35, .14, 3500), -15))
        return o
    @S(db=-7)
    def door_bends():                                      # something leans on the planks
        b = hp(load(104008) if False else load(354095), 60); w = load(109359); o = []
        for k in range(3): x = blank(1.6, False); put(x, lev(fade(lp(pitch(b, .30+.04*k), 1800), .05, .4)[:int(1.5*SR)], -17), 0); put(x, lev(lp(pitch(events(load(104002), n=3, longest=.3)[k], .5), 500), -14), .04); o.append(lev(room(x, .5, .16, 2500), -14))
        return o
    @S(db=-3)
    def roof_tread():                                      # the thatch sinks and the bamboo under it complains
        s = hp(load(429508), 300); b = load(354095); T = [lp(pitch(x, .5), 240) for x in events(load(400188), n=2, longest=.5)]; o = []
        for k in range(4): x = blank(1.3, False); put(x, lev(T[k % 2], -15), 0); put(x, lev(fade(lp(s[int((.4+k)*SR):int((1.0+k)*SR)], 4200), .05, .3), -22), .02); put(x, lev(fade(lp(pitch(b, .5+.06*k), 1400), .05, .3)[:int(.9*SR)], -24), .18); o.append(lev(x, -15))
        return o
    @S(db=-6)
    def grit(): s = hp(load(376797), 900); return [lev(fade(s[int(a*SR):int((a+.9)*SR)], .1, .6), -28) for a in (.4, 1.9, 3.2)]      # dust that comes down from the roof
    # ---------- frights: each of them is heard once in the game ----------
    @S(db=-5)
    def s_bowl():                                          # it turns: a bowl goes to pieces, and a cry much too high for that body
        o = blank(1.25); b = cut(load(172000)); p = cut(hp(load(233155), 250)); put(o, lev(stop(b[:int(.9*SR)], .2), -9), 0, 1, .2); put(o, lev(stop(pitch(p, 1.75)[:int(1.1*SR)], .03), -9), .03, 1, -.2); put(o, lev(hp(pitch(cut(load(397651)), .8), 800), -14), .03, 1, .6); put(o, lev(lp(load(332661), 160)[:int(.9*SR)], -11), 0); return lev(stop(o[:, :int(1.13*SR)], .004), -7)
    @S(db=0)
    def s_eyes():                                          # no blow at all: a bow pressed into the string until it screams, and the glass of the photograph cracks
        n = 2.1; o = blank(n); a = load(372850, .5); g = cut(load(233607)); w = lambda r, d: fade(hp(soft(size(pitch(a, r), d)*10, .5), 300), 1.1, .006); put(o, lev(w(1.0, n), -15), 0, 1, -.7); put(o, lev(w(1.061, n), -15), 0, 1, .7); put(o, lev(w(1.5, n), -19), 0, 1, 0); e = np.linspace(0, 1, o.shape[1])**2.2; o = o*e; put(o, lev(stop(g[:int(.25*SR)], .1), -14), n-.27, 1, .1); return lev(stop(o, .004), -9)
    @S(db=-2)
    def s_under():                                         # silence, and a wet nose at his ear. That is all
        x = hp(load(260248), 120); o = blank(1.5); put(o, lev(fade(pitch(x[int(1.7*SR):int(2.7*SR)], .95), .005, .05), -12), .0, 1, -.85); k = lp(pitch(load(373915), .40), 90)[:int(1.1*SR)]; put(o, lev(stop(k, .5), -11), .34); return o
    @S(db=-3)
    def s_take():                                          # a cry that is bitten off
        o = blank(2.2); p = cut(hp(load(233155), 200)); put(o, lev(stop(pitch(p, 1.5)[:int(.55*SR)], .004), -9), 0, 1, .1); put(o, lev(stop(pitch(load(403646) if False else load(354095), .62), .2), -8), .54, 1, -.1); put(o, lev(lp(pitch(load(378292, .6, 1.6), .55), 2600), -11), .56, 1, .2); put(o, lev(stop(lp(load(332661), 200)[:int(.5*SR)], .2), -9), .54); c = hp(load(233168), 90); put(o, lev(fade(pitch(c[:int(1.3*SR)], .62), .02, .3), -17), .95, 1, 0); return lev(stop(o, .1), -8)
    @S(db=-4)
    def s_face():                                          # its mouth opens: everything that ever hissed
        o = blank(1.5); x = cut(hp(load(395917), 80)); y = cut(hp(load(45199), 80)); z = cut(load(326743)); q = cut(load(222537)); put(o, lev(pitch(x, .62)[:int(1.4*SR)], -10), 0, 1, -.5); put(o, lev(pitch(y, .6)[:int(1.4*SR)], -10), .0, 1, .5); put(o, lev(pitch(z, .7)[:int(1.4*SR)], -9), 0); put(o, lev(bell(pitch(q, .8)[:int(1.3*SR)], 2300, 6), -14), .05, 1, .1); put(o, lev(lp(load(332661), 120)[:int(1.2*SR)], -9), 0); return lev(stop(soft(o*1.5, .72), .004), -6)
    @S(db=0)
    def s_chairs():                                        # ninety-nine people put down their bowls and turn round
        o = blank(2.0); c = cut(load(188204)); C = [lev(x, -18) for x in events(hp(load(406431), 400), n=3, longest=.3)+events(hp(load(406429), 400), n=3, longest=.3)+events(hp(load(406438), 400), n=2, longest=.3)]
        for k in range(26): a = u(0, max(.1, len(c)/SR-.6)); put(o, lev(fade(pitch(c[int(a*SR):int((a+.55)*SR)], u(.7, 1.3)), .01, .05), -17), u(0, .16), db(u(-9, 0)), u(-1, 1))
        for k in range(44): put(o, C[m.rng.integers(len(C))], abs(m.rng.normal(.0, .07)), db(u(-8, 0)), u(-1, 1))
        put(o, lev(lp(load(332661), 120)[:int(.6*SR)], -13), .0); o = o[:, :int(.86*SR)]; return lev(stop(o, .01), -8)
    @S(db=-2)
    def s_dark():                                          # the current goes: a fuse, and everybody breathes in at once
        o = blank(2.4); put(o, lev(cut(load(104002))[:int(.4*SR)], -9), 0); h = lp(load(345440), 260); put(o, lev(fade(drop(size(h, 1.6), 1.0, .25), .001, .7), -13), 0); g = cut(load(324895)); put(o, lev(fade(pitch(g, .82), .15, .01)[:int(1.5*SR)], -13), .55, 1, -.3); put(o, lev(fade(pitch(g, .9), .15, .01)[:int(1.4*SR)], -15), .6, 1, .6); return lev(stop(o[:, :int(2.0*SR)], .004), -8)
    @S(db=0)
    def s_rip():                                           # four nails come through the cloth beside his face
        o = blank(1.2); r = [cut(hp(load(i), 200)) for i in (416495, 390864, 390877)]
        for k in range(5): put(o, lev(stop(pitch(r[k % 3], (.8, .9, .7, 1.0, .85)[k])[:int(.8*SR)], .06), -11), .012*k, 1, (-.9, -.4, .2, .7, 0)[k])
        x = cut(hp(load(49784, 5, 8), 90)); put(o, lev(pitch(x, .66)[:int(.9*SR)], -13), .12, 1, .3); return lev(stop(o, .05), -7)
    @S(db=-3)
    def s_paw():                                           # the shutter comes in
        o = blank(2.0); w = cut(load(109359)); put(o, lev(w[:int(1.6*SR)], -7), 0, 1, -.2); put(o, lev(pitch(cut(load(104003)), .8)[:int(1.5*SR)], -12), .01, 1, .4); put(o, lev(pitch(load(354095), .8), -10), .05, 1, .6); put(o, lev(pitch(cut(load(326743)), .75)[:int(1.6*SR)], -11), .10); put(o, lev(lp(load(332661), 150)[:int(1.2*SR)], -8), 0); return lev(stop(soft(o*1.2, .75), .25), -6)
    @S(db=0)
    def s_near():                                          # a hand's breadth behind his neck: one word of a cat, whispered
        o = blank(1.8); y = cut(load(350411)); put(o, lev(fade(lp(drop(y, .42, .33), 1400), .02, .3)[:int(1.6*SR)], -12), 0, 1, .8); b = lp(hp(pitch(load(394732, .2), .55), 80), 1500)[::-1]; put(o, lev(fade(b[:int(1.4*SR)], .1, .4), -16), .05, 1, .9); return stop(o, .2)
    @S(db=-3)
    def s_last():                                          # all of it backwards, into one beat of a heart
        n = 3.4; o = blank(n); L = [(load(375531), 1, -14, -.4), (load(375493), 1, -17, .7), (cut(load(326743)), .8, -13, 0), (cut(load(45199)), .6, -14, .5), (cut(hp(load(233155), 200)), 1.4, -17, -.7), (cut(load(324895)), .9, -16, 0)]
        for x, r, l, pan in L: put(o, lev(back(pitch(x, r), 2.6, 5.0), l), 0, 1, pan)
        k = lp(pitch(load(373915), .5), 120)[:int(.7*SR)]; put(o, lev(stop(k, .4), -8), 2.62); return o
    # ---------- being caught ----------
    @S(db=-2)
    def die_rats():                                        # first two hands, then twenty, then cloth over the mouth
        o = blank(3.0); v = hp(load(143125), 300); p = cut(hp(load(233155), 250)); E = [lev(stop(x, .03), -17) for x in events(v, n=10, longest=.3)]
        for k in range(60): put(o, pitch(E[m.rng.integers(len(E))], u(.8, 1.5)), 1.7*(k/60)**.7, db(-16+14*k/60), u(-1, 1))
        put(o, lev(pitch(p, 1.6)[:int(1.0*SR)], -14), .9, 1, -.5); put(o, lev(pitch(p, 1.9)[:int(.9*SR)], -14), 1.1, 1, .6); n = int(1.95*SR); y = o[:, :n].copy(); z = lp(o*.9, 300); o = np.concatenate([y*np.concatenate([np.ones(n-4410), np.linspace(1, 0, 4410)]), np.zeros((2, o.shape[1]-n))], -1); c = lp(hp(load(420117), 150), 1400)
        put(o, lev(fade(c[int(.3*SR):int(1.2*SR)], .05, .5), -14), 1.85); k = lp(pitch(load(373915), .6), 120)[:int(.4*SR)]; [put(o, lev(stop(k, .2), -13-4*q), 2.1+.42*q) for q in range(2)]; return lev(stop(o, .2), -9)
    @S(db=-2)
    def die_cat():                                         # a rush of weight, the mouth shuts, and it is warm and dark and quiet
        o = blank(3.4); put(o, lev(back(lp(load(332661), 300), .5, 4), -14), 0); x = cut(hp(load(45199), 80)); put(o, lev(stop(pitch(x, .58)[:int(.7*SR)], .004), -8), .42, 1, 0); put(o, lev(pitch(cut(load(326743)), .8)[:int(.62*SR)], -9), .45); put(o, lev(pitch(load(354095), .55)[:int(.9*SR)], -8), 1.08, 1, 0); put(o, lev(stop(lp(load(332661), 120)[:int(.6*SR)], .3), -9), 1.08)
        P = lp(load(33561, 1, 3.4), 160); put(o, lev(fade(P, .5, .9), -18), 1.4); k = lp(pitch(load(373915), .5), 100)[:int(.5*SR)]; [put(o, lev(stop(k, .3), -13-3*q), 1.7+.62*q) for q in range(3)]; return lev(stop(o, .3), -8)
