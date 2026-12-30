"""The music, written for this game and played by real instruments (Versilian chamber samples, CC0): oboe as ken, timpani as trong, gong, cymbals, cellos."""
import numpy as np
TUNE = [(69,1),(72,.5),(74,.5),(76,1.5),(74,.5),(72,.5),(74,.5),(69,1),(67,1),(69,1),  (76,1),(79,.5),(76,.5),(74,1),(72,1),(74,.5),(76,.5),(74,.5),(72,.5),(69,2),
        (81,1.5),(79,.5),(76,1),(79,1),(76,.5),(74,.5),(72,1),(74,2),  (72,.5),(74,.5),(76,1),(69,1),(67,1),(64,.5),(67,.5),(69,3),
        (69,.5),(72,.5),(74,1),(76,.5),(79,.5),(76,1),(74,.5),(72,.5),(69,1),(67,1),(69,1),  (72,.5),(74,.5),(76,1),(74,.5),(72,.5),(69,1),(67,.5),(64,.5),(67,1),(69,2)]
BPM = 100; BAR = 48*60/BPM
OBOE = {58: 373665, 62: 373668, 65: 373671, 70: 373666, 74: 373669, 77: 373672, 82: 373667, 86: 373670}
CELLO = {47: 372854, 57: 372853, 60: 372857, 71: 372855}; PIZZ = {36: 372713, 50: 372728, 57: 372710, 40: 372730, 43: 372760}
def register(m):
    S = m.sound; SR = m.SR; C = {}
    def smp(i):
        if i not in C: x = m.load(i); e = m.env(x); k = np.where(e > e.max()*.06)[0][0]; C[i] = m.lev(x[max(0, k*441-200):], -14)
        return C[i]
    def play(bank, note, d, bend=0.0, rel=.09):            # nearest sample at the right speed, with a scoop into the note
        b = min(bank, key=lambda q: abs(q-note)); x = smp(bank[b]); n = int((d+rel)*SR); t = np.arange(n)/SR; sp = 2**((note-b)/12) * 2**(-bend*np.exp(-t/.045)/12); p = np.cumsum(sp); p = np.minimum(p, len(x)-2); return m.fade(np.interp(p, np.arange(len(x)), x), .006, rel)
    def ken(x):                                            # the oboe pushed into a village shawm: nasal, loud, a little torn
        x = m.hp(x, 380); x = m.bell(m.bell(m.bell(x, 1150, 7, 1.4), 2700, 10, 1.6), 4300, 5, 2); return m.lp(m.soft(x*3.2, .5), 8200)
    def horn(tune, tr=0, bpm=BPM, wob=1.0, seed=3, scale=1.0):
        g = np.random.default_rng(seed); n = sum(d for _, d in tune)*60/bpm; o = np.zeros(int((n+.5)*SR)); t = 0
        for k, (q, d) in enumerate(tune):
            s = d*60/bpm*scale
            if d >= 1 and g.random() < .55: a = play(OBOE, q+tr+(3 if g.random() < .5 else 2), .055, .2, .02); m.put(o, a, max(0, t-.05), .7)
            m.put(o, play(OBOE, q+tr+g.normal(0, .07)*wob, s*.97, g.uniform(.3, 1.6)*wob), t+abs(g.normal(0, .008)), g.uniform(.8, 1.0)); t += d*60/bpm
        return ken(o)
    def drum(soft=False, r=1.25, d=1.1): x = m.pitch(smp(373919 if not soft else 373915), r)[:int(d*SR)]; b = m.lp(m.pitch(m.load(345440), .8), 700); b = m.lev(b, -20); x = x*np.exp(-np.arange(len(x))/(d*.32*SR)); x[:len(b)] += b[:len(x)]; return m.fade(x, .001, .1)
    def snare(k): x = m.pitch(smp((348609, 348608)[k % 2]), (.95, 1.08)[k % 2])[:int(.16*SR)]; return m.lev(m.fade(x*np.exp(-np.arange(len(x))/2200), .001, .05), -19)
    def cym(k=0, d=2.5): return m.lev(m.fade(m.hp(m.load((375493, 375497)[k % 2])[:int(d*SR)], 400), .001, d*.6), -18)
    def gong(i=375533, r=1.0, d=6): return m.lev(m.fade(m.pitch(m.load(i), r)[:int(d*SR)], .002, d*.5), -15)
    BEAT = 60/BPM
    def drums(bars=12, double=True, dens=1.0):
        o = m.blank(bars*4*BEAT); g = np.random.default_rng(4); A = [drum(False, r) for r in (1.22, 1.25, 1.28)]; B = [drum(True, 1.3)]
        for b in range(bars):
            for t, k, v in ((0, 0, 0), (.5, 0, -2), (2, 1, -5), (2.5, 0, -1), (3, 0, -3), (3.5, 1, -8)): m.put(o, (B if k else A)[g.integers(len(B if k else A))], (b*4+t)*BEAT + abs(g.normal(0, .006)), m.db(v + g.normal(0, .8)), -.05, True)
            for q in range(16):
                if g.random() < (.8 if q % 2 == 0 else .42)*dens: m.put(o, snare(q), (b*4+q*.25)*BEAT + abs(g.normal(0, .005)), m.db(-3 - 6*(q % 4 != 0) + g.normal(0, 1)), .35, True)
        return o
    def metal(bars=12):
        o = m.blank(bars*4*BEAT); g = np.random.default_rng(6)
        for b in range(bars):
            if b % 2 == 0: m.put(o, gong(375533, 1.5, 3.0), b*4*BEAT, m.db(-2), -.3, True)
            for q in (1, 3): m.put(o, cym(q//2, 1.3), (b*4+q)*BEAT + abs(g.normal(0, .008)), m.db(-7 + g.normal(0, 1)), .3, True)
        return o
    def stem(x, t): x = np.stack([x, x]) if x.ndim == 1 else x; y = m.ring(m.room(x, 1.1, .22, 4500), int(BAR*SR)); return m.rms(y, t)
    def horns(wob=1.0, tr=0): a = horn(TUNE, tr, wob=wob, seed=3); b = horn(TUNE, tr, wob=wob*1.7, seed=9); o = m.blank(BAR); m.put(o, a, 0, 1, -.25, True); m.put(o, b, .018, .7, .3, True); return o
    S("src", -8, True, "wedding_drum")(lambda: stem(drums(), -20)); S("src", -10, True, "wedding_horn")(lambda: stem(horns(), -20)); S("src", -12, True, "wedding_gong")(lambda: stem(metal(), -23))
    S("sfx", -4, False, "far_drum")(lambda: m.lev(m.far(np.concatenate([drum(False, 1.1, 1.6)]), 420, 3.2, .75), -17))
    S("sfx", -3, False, "near_drum")(lambda: [m.lev(m.room(drum(False, r, 1.6), 1.6, .3, 2500), -11) for r in (1.15, 1.22)])
    def hum_note():                                        # one held note of a real voice, mouth nearly shut
        x = m.load(183565, 16.95, 17.85); x = m.lp(m.lp(x, 700), 900); return x, 61.2
    def humming():
        x, base = hum_note(); T = TUNE[:20]; bpm = 74; o = m.blank(16*60/bpm + .6, False); t = 0
        for q, d in T: n = int(d*60/bpm*1.04*SR); r = 2**((q-12-base)/12); s = m.pitch(x, r); L = m.loop(s, max(.25, len(s)/SR*.6), min(.2, len(s)/SR*.3)); y = np.tile(L, n//len(L)+2)[:n]; y = m.lev(m.lp(y, 1300), -20); m.put(o, m.fade(y, .09, .14), t, 1.0 if d >= 1 else .85); t += d*60/bpm
        g = np.random.default_rng(2); b = m.lp(m.hp(g.standard_normal(len(o)), 500), 2500)*.0; return m.lev(m.room(m.lp(o+b, 1200), .5, .3, 2000), -22)
    S("sfx", -8, False, "hum")(humming)
    def morph():                                           # the bus horn holds one note, and the note turns into the ken
        h = m.lev(m.cut(m.load(371833)), -14); f = h[int(.35*SR):int(1.1*SR)]; h = np.concatenate([h[:int(.35*SR)], np.tile(m.loop(f, .5, .2), 8)])[:int(3.4*SR)]; o = m.blank(9.0); m.put(o, m.fade(h, .01, 1.6), 0)
        T = [(69, 5), (72, .5), (74, .5), (76, 3), (74, .5), (72, .5), (69, 4)]; k = horn(T, 0, 104, 1.6); k = m.lev(k, -14); n = int(2.4*SR); k[:n] *= np.linspace(0, 1, n)**1.5; m.put(o, k, .9); return m.lev(m.room(o, 1.8, .35, 4000)[:, :int(10*SR)], -13)
    S("sfx", -4, False, "horn_morph")(morph)
    # ---------- pieces ----------
    def pad(o, note, t, d, g=0.0, pan=0.0, cut=2500, wrap=True, a=2.5):
        b = min(CELLO, key=lambda q: abs(q-note)); x = m.loop(smp(CELLO[b])[int(.8*SR):int(6.2*SR)], 4.0, 1.2); x = m.pitch(np.tile(x, int(d/4*2**((note-b)/12))+2), 2**((note-b)/12))[:int(d*SR)]; m.put(o, m.lp(m.fade(x, a, a), cut), t, m.db(g), pan, wrap)
    def unease():
        D = 64.0; o = m.blank(D)
        for t, n, d in ((0, 33, 24), (18, 34, 22), (36, 31, 20), (50, 33, 18)): pad(o, n, t, d, -6, -.4, 900); pad(o, n+12.12, t+3, d-3, -12, .5, 1400)
        pad(o, 63, 26, 12, -20, .6, 3000); m.put(o, m.lev(m.fade(m.load(375550), .5, 2), -30), 12, 1, .5, True); m.put(o, m.lev(m.far(m.load(375551), 2500, 2.5, .6), -31), 44, 1, -.5, True); m.put(o, m.lev(m.far(drum(True, .9, 2), 300, 3, .7), -30), 31, 1, 0, True); return m.rms(o, -29)
    S("music", -8, True, "unease")(unease)
    def nightmare():
        D = 48.0; o = m.blank(D)
        for t, n, d in ((0, 33, 26), (0, 34.1, 26), (22, 32, 28), (22, 38.9, 28)): pad(o, n, t, d, -4, -.5 if n < 34 else .5, 1500)
        for t in (6, 20, 37): m.put(o, m.fade(m.pitch(m.load(373943), .8)[:int(7*SR)], 3, 3)*6, t, 1, 0, True)
        for t, n in ((10, 75), (28, 76.2), (40, 74.6)): pad(o, n, t, 7, -13, .2, 5000, a=1.5)
        m.put(o, m.lev(m.load(375552), -22), 15, 1, -.7, True); m.put(o, m.lev(m.load(375550), -20), 33, 1, .7, True); return m.rms(o, -24)
    S("music", -8, True, "nightmare_bed")(nightmare)
    def riser():                                           # climbs for ever and never arrives: five voices an octave apart, each fading in low and out high
        D = 20.0; N = 5; x = m.loop(smp(CELLO[47])[int(.8*SR):int(6.2*SR)], 4.0, 1.2); n = int(D*SR); T = np.arange(n)/SR; o = np.zeros((2, n)); L = len(x)
        for k in range(N):
            for c, det in ((0, .995), (1, 1.006)):
                u = (T/D + k)/N; r = 2**(u*N - 2.6)*det; ph = np.cumsum(r); ph += L*(k*.37+c*.21); ph = ph % (L-2); g = np.sin(np.pi*u)**2; o[c] += np.interp(ph, np.arange(L), x)*g
        o = m.lp(o, 3800); q = int(.03*SR); o[:, :q] = o[:, :q]; return m.rms(o, -23)
    S("music", -8, True, "riser")(riser)
    def pizz(o, n, t, g=0, pan=0, wrap=True): m.put(o, play(PIZZ, n, 1.6, 0, .5), t, m.db(g), pan, wrap)
    def menu():                                            # one ken far down the valley, a few plucked notes, a great deal of air
        D = 72.0; o = m.blank(D); b = 60/58
        for k, n in enumerate((45, 52, 57, 52, 43, 50, 55, 50, 41, 48, 53, 48, 40, 47, 52, 55)): pizz(o, n, k*4.5, -5, -.2); pizz(o, n+12, k*4.5+2.25, -13, .3)
        h = m.lev(m.far(horn(TUNE[:20], -12, 58, .8, 5), 1500, 3.4, .72), -27); m.put(o, h, 9.0, 1, .25, True); h = m.lev(m.far(horn(TUNE[20:36], -12, 58, .8, 7), 1300, 3.4, .75), -29); m.put(o, h, 40.0, 1, -.3, True); pad(o, 33, 0, 38, -15, -.3, 700); pad(o, 28, 35, 38, -15, .3, 700); return m.rms(m.ring(m.room(o, 2.2, .25, 2500), int(D*SR)), -27)
    S("music", -7, True, "menu")(menu)
    def letter():
        D = 48.0; o = m.blank(D)
        for k, n in enumerate((45, 57, 52, 48, 43, 55, 50, 47)): pizz(o, n, k*6, -8, -.2); pizz(o, n+7 if n < 50 else n, k*6+3, -14, .3)
        for t, n, d in ((0, 45, 22), (18, 43, 18), (32, 45, 18)): pad(o, n, t, d, -14, .1, 900)
        return m.rms(m.ring(m.room(o, 1.8, .3, 2500), int(D*SR)), -31)
    S("music", -8, True, "letter")(letter)
    def radio():                                           # what plays in room 205 all morning: a plucked tune through a small loudspeaker
        D = 44.0; o = m.blank(D, False); b = 60/88; t = 0
        for n, d in [(q-12, d) for q, d in TUNE[:36]]+[(q-24, d) for q, d in TUNE[:28]]:
            if t < D-1: m.put(o, play(PIZZ, n, d*b+.2, 0, .3), t, 1, 0, True)
            t += d*b
        for k in range(int(D/b/2)): m.put(o, play(PIZZ, (45, 40, 43, 40)[k//4 % 4], .8, 0, .3), k*2*b, .6, 0, True)
        o = m.lp(m.hp(m.soft(o*2, .4), 420, 3), 3400, 3); h = m.rms(m.loop(m.lp(m.hp(m.load(395684), 900), 4000), D), -48); return m.rms(o, -27) + h
    S("src", -16, True, "radio")(radio)
    def film():                                            # 75 s. Every blow is a block on paper; the pictures are cut to these times (film.gd CUTS)
        o = m.blank(75.0); D1 = drum(False, 1.1, 1.6); big = m.room(D1, 1.8, .35, 2500); air = lambda a, d, g, i=327771: m.put(o, m.fade(m.rms(m.loop(m.load(i), d), g), .8, .8), a)
        m.put(o, m.lev(m.far(m.load(375550), 1800, 2.5, .5), -30), .6, 1, -.3); m.put(o, m.lev(m.far(m.load(375552), 2200, 2.5, .5), -31), 2.6, 1, .4); pad(o, 33, 1.0, 6.5, -15, 0, 700, False, 2)
        for t, g in ((4.2, -5), (7, -3), (12, -4), (13, -7), (17, -4), (22, -3), (26, -4), (27, -7), (31, -3), (35, -3), (36.6, -4), (39, -5)):
            m.put(o, big, t, m.db(g)); m.put(o, m.room(drum(True, 1.25), 1.2, .3, 2500), t+.3, m.db(g-6))
        for t, n, d, g in ((7, 33, 11, -12), (12, 40, 10, -13), (17, 45, 6, -14), (22, 33, 10, -11), (22, 34.1, 9, -17), (31, 32, 9, -10), (35, 38.9, 10, -13), (39, 31, 5.5, -9), (39, 43.2, 5.5, -13)): pad(o, n, t, d, g, .3 if n > 34 else -.3, 1100+t*60, False, min(1.6, d/4))
        far = m.far(horn([(69, 3), (72, 1), (74, 4), (72, 1), (69, 4)], 0, 84, 1.2), 1500, 3, .7); m.put(o, m.lev(far, -24), 14.0, 1, -.4)
        near = m.far(horn([(76, 2), (74, .5), (72, .5), (74, 1), (69, 2), (67, 1), (69, 3)], 0, 92, 1.5), 3200, 2, .45); m.put(o, m.lev(near, -19), 26.6, 1, .3)
        for k in range(5): m.put(o, snare(k), 31+k*.8, m.db(-10)); m.put(o, m.lev(m.far(horn([(69, 1), (67, 1)], -12, 90, 2), 900, 2.5, .6), -26), 31+k*.8, .6, -.2+k*.1)
        for k in range(7): m.put(o, m.room(m.lev(m.load(345440)[:int(.6*SR)], -14), .8, .3, 3000), 35.25+k*.17, m.db(-10+k), -.6+k*.2)                       # the doors
        for k in range(11): m.put(o, m.lp(drum(True, .9+.02*k), 500), 39.2+4.6*(1-(1-k/11)**1.7), m.db(-14+k*.9), 0)                                            # it runs
        bars = 4; dr = drums(bars, True, 1.6)[:, :int(9*SR)]; mt = metal(bars)[:, :int(9*SR)]; n = dr.shape[1]; hn = horns(1.5)[:, :n]; hb = horns(2.2, 3)[:, :n]                        # the band
        m.put(o, dr*np.linspace(.75, 1.15, n), 44, m.db(-2)); m.put(o, mt, 44, m.db(-5)); m.put(o, m.rms(hn, -18)*np.linspace(.7, 1.2, n), 44, m.db(-2)); m.put(o, m.rms(hb, -25)*np.linspace(0, 1, n)**2, 44, m.db(-2))
        g = np.random.default_rng(8)
        for q in np.arange(48.2, 52.9, .15): m.put(o, snare(int(g.integers(2))), q, m.db(-9+(q-48)*1.2), .3)
        a = int(53.0*SR); o[:, a:] = 0; o[:, a-300:a] *= np.linspace(1, 0, 300)                                                                                  # cut
        m.put(o, big, 53, m.db(-1)); m.put(o, gong(375530, .72, 5), 53, m.db(-6)); pad(o, 33, 53.1, 4.4, -13, 0, 700, False, .8); m.put(o, m.lev(m.far(horn([(69, 2), (67, 1), (64, 3)], -12, 70, 2.4), 1100, 2.5, .6), -26), 53.8, 1, .2)
        hit = m.blank(4.2); m.put(hit, D1, 0, 1.2); m.put(hit, D1, .30, 1.0); m.put(hit, gong(375530, .72, 4.2), .02, 1.1); m.put(hit, cym(0, 3), 0, .5); hit = m.room(hit, 2.2, .3, 2500)[:, :int(4.0*SR)]; m.put(o, m.fade(m.lev(hit, -10), .001, .8), 57)
        a = int(61.0*SR); o[:, a:] = 0; o[:, a-400:a] *= np.linspace(1, 0, 400)                                                                                  # nothing at all
        hit = m.blank(6.0); m.put(hit, D1, 0, 1.3); m.put(hit, gong(375530, .60, 6), .0, 1.2); pad(hit, 33, .02, 5.6, -9, 0, 900, False, 1.2); hit = m.room(hit, 2.6, .3, 2500)[:, :int(6*SR)]; m.put(o, m.fade(m.lev(hit, -9.5), .001, 3.0), 62); return o*.9
    S("music", -3, False, "intro_film")(film)
