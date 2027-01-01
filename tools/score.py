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
    # ---------- the maze: what is played for the dead, and much too fast ----------
    DIRGE = [(81,1.5),(79,.25),(81,.25),(76,1),(74,1),(72,.5),(74,.5),(76,.5),(74,.5),(69,2),  (74,1),(76,.5),(74,.5),(72,.5),(69,.5),(67,1),(69,.5),(72,.5),(74,1),(69,2),
             (84,1.5),(81,.5),(79,.5),(81,.5),(76,1),(74,.5),(76,.5),(79,.5),(76,.5),(74,2),  (72,.5),(74,.5),(72,.5),(69,.5),(67,1),(64,1),(67,.5),(69,.5),(72,.5),(67,.5),(69,2)]
    MB = 144; MBAR = 32*60/MB
    def mring(o, t, wet=.16): return m.rms(m.ring(m.room(o, .9, wet, 4200), int(MBAR*SR)), t)
    def maze_drum():                                       # big drum, rim, clappers, cymbals: nobody walks to this
        o = m.blank(MBAR); g = np.random.default_rng(12); b = 60/MB; A = [drum(False, r, .8) for r in (.98, 1.02, 1.06)]; B = [drum(True, 1.25, .6)]; W = [m.lev(x, -19) for x in m.events(m.load(402465), n=3, longest=.15)]
        for k in range(8):
            for t, q, v in ((0, 0, 0), (.75, 1, -5), (1.5, 0, -2), (2, 1, -4), (2.5, 0, -1), (3, 0, -3), (3.25, 1, -6), (3.5, 0, -3), (3.75, 1, -5)): m.put(o, (B if q else A)[g.integers(len(B if q else A))], (k*4+t)*b+abs(g.normal(0, .004)), m.db(v), -.1, True)
            for q in range(16): m.put(o, snare(q), (k*4+q*.25)*b+abs(g.normal(0, .004)), m.db(-7-5*(q % 4 != 0)+g.normal(0, 1)), .35, True)
            for q in range(8): m.put(o, W[q % len(W)], (k*4+q*.5+.25)*b, m.db(-7), -.5, True)
            for q in (1, 3): m.put(o, cym(q//2, .9), (k*4+q)*b, m.db(-6), .4, True)
        m.put(o, gong(375533, .9, 5), 0, m.db(-3), 0, True); m.put(o, gong(375533, .95, 5), MBAR/2, m.db(-5), 0, True); return mring(o, -20)
    def maze_horn():                                       # two shawms that weep the same tune and cannot agree
        a = horn(DIRGE, 0, MB, 1.5, 21); b = horn(DIRGE, 0, MB, 2.6, 22); c = horn(DIRGE, -12, MB, 1.8, 23); o = m.blank(MBAR); m.put(o, a, 0, 1, -.3, True); m.put(o, b, .03, .75, .35, True); m.put(o, c, .01, .5, 0, True); return mring(o, -20, .22)
    def maze_cry():                                        # near: bows that shiver, the tune a fifth up and torn, a voice that holds one note for ever
        o = m.blank(MBAR); h = horn(DIRGE, 7, MB, 4.0, 31); m.put(o, m.lev(m.hp(h, 700), -20), 0, 1, .5, True); s = m.loop(m.hp(m.load(372862, .6), 120), 4, 1.0)
        for r, p in ((1.0, -.6), (1.06, .6), (.5, 0)): x = np.tile(m.pitch(s, r), 12)[:int(MBAR*SR)]; m.put(o, m.fade(m.rms(x, -24), .3, .3), 0, 1, p, True)
        x, base = hum_note(); L = m.loop(x, .7, .18)
        for n, p in ((57, -.3), (64, .3), (58, 0)): y = np.tile(m.pitch(L, 2**((n-base)/12)), 40)[:int(MBAR*SR)]; m.put(o, m.fade(m.rms(y, -27), .4, .4), 0, 1, p, True)
        return mring(o, -19, .25)
    S("music", -7, True, "maze_drum")(maze_drum); S("music", -9, True, "maze_horn")(maze_horn); S("music", -8, True, "maze_cry")(maze_cry)
    # ---------- running for his life: three layers at 184, each louder the nearer it is ----------
    RB = 184; RBAR = 32*60/RB
    def rring(o, t, wet=.14): return m.rms(m.ring(m.room(o, .8, wet, 4600), int(RBAR*SR)), t)
    def chase_drum():                                      # two big drums that fall over each other, a low string that saws
        o = m.blank(RBAR); g = np.random.default_rng(41); b = 60/RB; A = [drum(False, r, .7) for r in (.86, .92, 1.0)]; T = [drum(False, r, .5) for r in (1.35, 1.5)]
        for k in range(8):
            for t, v in ((0, 1), (1, -3), (1.5, -6), (2, 0), (3, -2), (3.5, -4)): m.put(o, A[g.integers(3)], (k*4+t)*b+abs(g.normal(0, .003)), m.db(v), -.1, True)
            for t in ((.5, .75, 2.5, 2.75) if k % 2 else (.5, 1.25, 2.5, 3.25, 3.75)): m.put(o, T[g.integers(2)], (k*4+t)*b, m.db(-5), .35, True)
            for q in range(8): m.put(o, snare(q), (k*4+q*.5)*b, m.db(-9-4*(q % 2)), .4, True)
            for q in range(8): n = (33, 33, 34, 33, 33, 36, 34, 33)[q] - (2 if k in (3, 7) else 0); m.put(o, m.lp(m.fade(play(CELLO, n+12, .5*b*.9, 0, .04), .004, .05), 1500), (k*4+q*.5)*b, m.db(0 if q % 4 == 0 else -4), -.3, True)
        for t in (0, RBAR/2): m.put(o, gong(375533, .8, 4), t, m.db(-3), 0, True); m.put(o, cym(0, 2), t, m.db(-4), .3, True)
        return rring(o, -19)
    def chase_horn():                                      # the wedding tune, twice too fast, and the second shawm half a tone off
        T = [(81,.5),(79,.5),(81,1),(84,.5),(81,.5),(79,.5),(76,.5),(81,.5),(79,.5),(76,.5),(74,.5),(76,2), (81,.5),(79,.5),(81,1),(84,.5),(86,.5),(88,1),(87,.5),(86,.5),(84,.5),(81,.5),(82,2)]
        T = T+[(88,.5),(86,.5),(88,1),(91,.5),(88,.5),(86,.5),(84,.5),(88,.5),(86,.5),(84,.5),(81,.5),(84,2), (81,.5),(80,.5),(81,.5),(80,.5),(81,1),(84,1),(82,.5),(81,.5),(79,.5),(76,.5),(75,2)]
        o = m.blank(RBAR); m.put(o, horn(T, 0, RB, 2.2, 43), 0, 1, -.35, True); m.put(o, horn(T, 1, RB, 3.2, 44), .02, .6, .4, True); return rring(o, -20, .2)
    def chase_cry():                                       # it is at his neck: bows that climb and climb, a voice, iron
        o = m.blank(RBAR); s = m.loop(m.hp(m.load(372862, .6), 150), 4, 1.0); n = int(RBAR/2*SR)
        for h in range(2):
            for r0, r1, p in ((.8, 1.35, -.6), (.85, 1.44, .6), (1.2, 2.0, 0)): ph = np.cumsum(np.linspace(r0, r1, n)) % (len(s)-2); x = np.interp(ph, np.arange(len(s)), s); m.put(o, m.fade(m.rms(x, -23), .25, .02), h*RBAR/2, 1, p, True)
        for k in range(16): m.put(o, m.lev(m.fade(m.hp(m.load(375551), 500)[:int(.25*SR)], .002, .12), -22), k*2*60/RB, 1, (-.5, .5)[k % 2], True)
        x, base = hum_note(); L = m.loop(x, .7, .18); y = np.tile(m.pitch(L, 2**((69-base)/12)), 60)[:int(RBAR*SR)]; m.put(o, m.fade(m.rms(y, -26), .2, .2), 0, 1, 0, True); return rring(o, -19, .22)
    S("music", -5, True, "chase_drum")(chase_drum); S("music", -8, True, "chase_horn")(chase_horn); S("music", -8, True, "chase_cry")(chase_cry)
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
    # ---------- the small films, and the people under the floor ----------
    def soft_oboe(tune, tr, bpm, seed=5):                  # the same player, when nobody has told him to be a shawm
        g = np.random.default_rng(seed); o = np.zeros(int((sum(d for _, d in tune)*60/bpm+2)*SR)); t = 0
        for q, d in tune:
            s = d*60/bpm
            if q: m.put(o, m.fade(play(OBOE, q+tr, s*.96, g.uniform(.05, .25), .16), .05, .12), t, g.uniform(.8, 1))
            t += s
        return m.lp(m.hp(o, 200), 4200)
    def dig():                                             # four holes at night: a spade-slow drum, two cellos a hair apart, and a cry that is not finished
        D = 32.0; o = m.blank(D)
        for t, n, d, v in ((0, 33, 16, -6), (0, 34.2, 16, -10), (15, 31, 17, -6), (15, 37.1, 17, -11), (8, 45.3, 10, -16), (22, 46, 9, -16)): pad(o, n, t, d, v, -.3 if n < 36 else .4, 1100, True, 2)
        for k in range(8): m.put(o, m.room(drum(True, .8, 1.5), 1.5, .3, 1200), k*4+.02, m.db(-4 if k % 2 == 0 else -9), 0, True)
        m.put(o, m.lev(m.far(m.load(375550), 1500, 2.5, .5), -27), 14, 1, -.5, True); m.put(o, m.lev(m.load(375552), -27), 27, 1, .6, True); return m.rms(o, -23)
    S("music", -7, True, "dig")(dig)
    def elegy():                                           # what his mother hummed, and who hums it now
        T = [(69,2),(72,1),(74,1),(76,3),(74,1),(72,1),(74,1),(69,2),(0,2), (67,1),(69,1),(72,2),(74,1),(72,1),(69,2),(67,1),(64,1),(69,3),(0,3)]; b = 66; D = sum(d for _, d in T)*60/b; o = m.blank(D); h = soft_oboe(T, -12, b); m.put(o, m.lev(m.room(h, 1.8, .3, 3000), -22), 0, 1, .1, True)
        for k, n in enumerate((45, 52, 57, 60, 43, 50, 55, 59, 41, 48, 53, 57, 40, 47, 52, 56)): play_ = k*D/16; pizz(o, n, play_, -7, -.25); pizz(o, n+12, play_+D/32, -15, .3)
        for k, n in enumerate((33, 31, 29, 28)): pad(o, n, k*D/4, D/4+1, -13, 0, 800)
        return m.rms(o, -26)
    S("music", -7, True, "elegy")(elegy)
    def rat_home():                                        # a village that lives on what falls: plucked strings, two sticks, somebody small and proud
        b = 60/96; D = 32*b; o = m.blank(D); W = [m.lev(x, -25) for x in m.events(m.load(402465), n=3, longest=.12)]; g = np.random.default_rng(51)
        L = (45, 0, 52, 57, 43, 0, 50, 55, 41, 0, 48, 53, 40, 47, 52, 0)
        for k, n in enumerate(L):
            if n: pizz(o, n, k*2*b, -4, -.25); pizz(o, n+12, (k*2+1.5)*b, -11, .2)
        for q, d, t in ((69, .4, 0), (72, .4, .5), (74, .4, 1), (69, .4, 2), (67, .4, 2.5), (69, .6, 3), (64, .4, 5), (67, .4, 5.5), (69, .8, 6), (76, .4, 8), (74, .4, 8.5), (72, .4, 9), (74, .4, 10), (69, .6, 10.5), (67, .4, 12), (64, .4, 12.5), (67, .4, 13), (69, .9, 14)):
            for r in (0, 16): m.put(o, m.lp(play(PIZZ, q-12, d, 0, .3), 2600), (t+r)*b, m.db(-3), .35, True)
        for k in range(64): m.put(o, W[k % len(W)], k*.5*b+abs(g.normal(0, .01)), m.db(-4 if k % 4 == 0 else -11), (.5, -.5)[k % 2], True)
        pad(o, 33, 0, D*.6, -17, 0, 500); return m.rms(m.ring(m.room(o, 1.0, .25, 2600), int(D*SR)), -28)
    S("music", -7, True, "rat_home")(rat_home)
    def lua():                                             # two of them on the beam
        T = [(0,2),(69,1),(72,1),(76,2),(74,1),(72,1),(74,3),(0,1),(72,1),(69,1),(67,2),(69,4),(0,2),(76,1),(79,1),(81,2),(79,1),(76,1),(74,2),(76,1),(72,1),(69,4),(0,2)]; b = 72; D = sum(d for _, d in T)*60/b; o = m.blank(D); m.put(o, m.lev(m.room(soft_oboe(T, 0, b, 9), 2.0, .35, 3200), -23), 0, 1, .15, True)
        N = int(D/(60/b)/2)
        for k in range(N): n = (45, 52, 57, 60, 43, 50, 55, 59)[k//2 % 8]; pizz(o, n, k*2*60/b, -8, -.3); pizz(o, n+12, (k*2+1)*60/b, -14, .35)
        for k, n in enumerate((45, 43, 41, 45)): pad(o, n, k*D/4, D/4+1, -17, 0, 1000)
        return m.rms(o, -28)
    S("music", -7, True, "lua")(lua)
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
    def film():                                            # 120 s, fourteen lines. Every blow is a block on paper; the pictures are cut to these times (film.gd CUTS)
        ENDS = (31.75, 49.0, 85.0, 102.0, 120.0); B_ = [m.blank(120.0) for _ in ENDS]; at_ = lambda t: B_[next(k for k, e in enumerate(ENDS) if t < e)]      # what sounds in one part stops dead where the part ends
        D1 = drum(False, 1.1, 1.6); big = m.room(D1, 1.8, .35, 2500); g = np.random.default_rng(8)
        def put(x, t, *z): m.put(at_(t), x, t, *z)
        def pad_(n, t, *z): pad(at_(t), n, t, *z)
        def pizz_(n, t, *z): pizz(at_(t), n, t, *z)
        def far_(tune, tr, bpm, wob, t, lv, pan, lo=1500): put(m.lev(m.far(horn(tune, tr, bpm, wob), lo, 3, .65), lv), t, 1, pan)
        put(m.lev(m.far(m.load(375550), 1800, 2.5, .5), -30), .6, 1, -.3); pad_(33, .6, 10, -15, 0, 700, False, 2)
        for t, v in ((4.5, -5), (10, -4), (16, -3), (21.5, -5), (25, -4), (34, -3), (35.1, -5), (36.2, -5), (39, -3), (40.1, -5), (41.2, -5), (44, -3), (49, -6), (53, -4), (59, -4), (65, -2), (70.5, -3)):
            put(big, t, m.db(v)); put(m.room(drum(True, 1.25), 1.2, .3, 2500), t+.3, m.db(v-6))
        # one plucked string for the thread, all the way through the first half
        P = ((5.0, 57), (6.4, 60), (7.8, 64), (9.0, 62), (10.4, 57), (11.6, 64), (12.8, 67), (14.0, 69), (15.0, 67), (16.4, 52), (18.2, 59), (20.0, 57), (22.2, 55), (23.8, 57))
        for t, n in P: pizz_(n, t, -6, -.25, False); pizz_(n-12, t+.02, -12, .2, False)
        for t, n, d, v in ((10, 40, 7, -13), (10, 45.1, 7, -16), (16, 33, 9.5, -11), (16, 40, 9.5, -14), (34, 33, 10.5, -11), (39, 40.9, 5.5, -14), (44, 32, 9.5, -10), (44, 39, 9.5, -14), (53, 31, 6.5, -9), (53, 43.2, 6.5, -13), (59, 30, 6.5, -9), (59, 42.1, 6.5, -13), (65, 33, 6, -10), (65, 40, 6, -13)): pad_(n, t, d, v, .3 if n > 36 else -.3, 1200+t*18, False, min(1.4, d/4))
        far_([(69, 3), (72, 1), (74, 4), (72, 1), (69, 4)], 0, 84, 1.2, 17.0, -24, -.4)                          # someone plays, over the next mountain
        # the photograph: a held chord thins out as they go. One dry click for every one of the ninety-nine
        for n, d, v in ((45, 3.6, -12), (52, 4.6, -13), (57, 5.6, -13), (33, 7.6, -11)): pad_(n, 25.1, d, v, (n-45)/30, 1500, False, .8)
        for i in range(99): put(snare(i), 25+1.3+5.4*(i/98)**.45, m.db(-6 if i < 12 else -12-4*i/98), float(g.uniform(-.5, .5)))
        pad_(69, 31.8, 1.2, -22, 0, 3000, False, .4)
        h = m.blank(1.3); m.put(h, D1, 0, 1.1); m.put(h, m.lev(play(OBOE, 57, .9, 3.0), -14), 0, .9); m.put(h, m.lev(play(OBOE, 58.2, .9, 3.0), -14), 0, .8); put(m.lev(m.fade(m.room(h, 1.2, .3, 3500)[:, :int(1.1*SR)], .001, .4), -12), 32.9)     # his other face
        # the gifts: a little wedding music, politely
        near = m.far(horn(TUNE[:10], 0, 104, 1.3), 3200, 2, .4); put(m.fade(m.lev(near, -20), .01, .6), 34.6, 1, .3)
        for k in range(16): put(snare(k), 34.6+k*.577, m.db(-13 if k % 2 else -9), .3)
        for k, t in enumerate((44.8, 46.0, 47.2, 48.4)): put(m.lev(m.fade(m.pitch(smp(375493)[:int(1.2*SR)], 1.5+.05*k), .001, .8), -26), t, 1, -.4+k*.25)            # a chopstick on a bowl
        put(big, 49, m.db(-6)); put(m.lev(m.far(m.load(375552), 2200, 2.5, .5), -29), 49.6, 1, .4); pad_(33, 49.1, 4.2, -15, 0, 600, False, .8)
        for k in range(13): put(m.lp(drum(True, .9+.02*k), 500), 53.5+5.2*(1-(1-k/13)**1.7), m.db(-14+k*.8), 0)                    # it runs
        for i in range(4): put(m.room(m.lev(play(PIZZ, 45+i*1.05, 1.4, .6, .5), -15), 1.6, .4, 2500), 59.7+i*.75, 1, (-.6, .6, -.6, .6)[i]); put(m.lev(m.fade(m.hp(m.load(375550)[:int(1.6*SR)], 800), .3, .8), -30), 59.7+i*.75, 1, (-.6, .6, -.6, .6)[i])
        for k in range(7): put(snare(k), 65+k*.75, m.db(-9)); put(m.lev(m.far(horn([(69, 1), (67, 1)], -12, 90, 2), 900, 2.5, .6), -25), 65+k*.75, .6, -.2+k*.08)
        far_([(69, 2), (67, 1), (64, 3), (62, 2)], -12, 76, 2.6, 71.0, -23, .2, 1100); pad_(32, 70.6, 5.4, -10, 0, 900, False, .8)
        # the band
        bars = 4; dr = drums(bars, True, 1.6)[:, :int(9*SR)]; mt = metal(bars)[:, :int(9*SR)]; n = dr.shape[1]; hn = horns(1.5)[:, :n]; hb = horns(2.2, 3)[:, :n]
        put(dr*np.linspace(.75, 1.15, n), 76, m.db(-2)); put(mt, 76, m.db(-5)); put(m.rms(hn, -18)*np.linspace(.7, 1.2, n), 76, m.db(-2)); put(m.rms(hb, -25)*np.linspace(0, 1, n)**2, 76, m.db(-2))
        for q in np.arange(80.2, 84.9, .15): put(snare(int(g.integers(2))), q, m.db(-9+(q-80)*1.2), .3)
        put(big, 85, m.db(-3))
        for k in range(7): put(m.room(m.lev(m.load(345440)[:int(.6*SR)], -14), .8, .3, 3000), 85.25+k*.17, m.db(-10+k), -.6+k*.2)                       # the doors
        put(big, 86.5, m.db(-1)); put(gong(375530, .72, 5), 86.5, m.db(-7)); pad_(33, 86.6, 3.6, -12, 0, 700, False, .6)
        hit = m.blank(5.4); m.put(hit, D1, 0, 1.2); m.put(hit, D1, .30, 1.0); m.put(hit, gong(375530, .72, 5.2), .02, 1.1); m.put(hit, cym(0, 3), 0, .5); hit = m.room(hit, 2.2, .3, 2500)[:, :int(5.4*SR)]; put(m.fade(m.lev(hit, -11), .001, 1.2), 90)
        far_([(69, 3), (72, 1), (74, 2), (69, 3)], -12, 66, 1.6, 91.2, -25, -.2, 1200)
        put(big, 95.5, m.db(-5)); pad_(33, 95.6, 5.4, -11, 0, 800, False, 1.0); pad_(57.4, 96.5, 4.4, -20, .3, 3000, False, 3.0)
        for k in range(10): put(m.lp(drum(True, .8), 260), 96.4+k*.44+(k % 2)*.12, m.db(-10+k*.7))                                                      # a heart: the reader's
        hit = m.blank(5.0); m.put(hit, D1, 0, 1.3); m.put(hit, gong(375530, .60, 5), .0, 1.2); pad(hit, 33, .02, 4.8, -9, 0, 900, False, 1.2); hit = m.room(hit, 2.6, .3, 2500)[:, :int(5*SR)]; put(m.fade(m.lev(hit, -9.5), .001, 1.6), 102)
        far_([(69, 4), (67, 1), (69, 1), (72, 2), (69, 4)], 0, 72, 1.3, 111.0, -23, 0, 2200); pad_(33, 111, 7.3, -14, 0, 700, False, 2.5); pad_(44.9, 114.6, 3.7, -15, .2, 1400, False, 2.5)
        # ---- the bed: plucked eighths and strings in the middle of the ear, so that a telephone plays them too. It never stops.
        A, E, D, X = (57, 64, 69, 64, 60, 64, 67, 64), (52, 59, 64, 59, 55, 59, 62, 59), (50, 57, 62, 57, 53, 57, 65, 57), (57, 63, 69, 63, 58, 63, 70, 63)
        for t0, t1, P_, step, v in ((4.5, 16, A, .577, -9), (16, 25, D, .2885, -11), (25.6, 31.6, A, .2885, -9), (34, 39, A, .2885, -10), (39, 44, D, .2885, -10), (44, 49, E, .577, -7), (49.2, 53, E, .577, -8), (53, 59, D, .2, -10), (59, 65, X, .375, -8),
                                    (65, 70.5, A, .375, -9), (70.5, 76, X, .2885, -8), (86.8, 90, E, .4, -8), (90.6, 95.5, A, .4, -8), (95.5, 101.6, X, .3, -8), (103.2, 118, A, .577, -8)):
            for k, t in enumerate(np.arange(t0+.02, t1-.05, step)): pizz_(P_[k % 8], t, v-(3 if k % 2 else 0)+(4*(t-t0)/(t1-t0) if step < .35 else 0), -.35+.1*(k % 8), False); (pizz_(P_[k % 8]+12, t+step/2, v-9, .4, False) if step > .5 else None)
        for t, n, d, v in ((0, 57, 5, -18), (4.5, 57, 6, -14), (4.5, 64, 12, -17), (10, 60, 6.5, -15), (16, 62, 9.4, -14), (16, 57, 9.4, -15), (34, 57, 5.4, -14), (34, 64, 5.4, -16), (39, 62, 5.2, -14), (39, 57, 5.2, -15), (44, 59, 5, -13), (44, 64, 5, -15), (49, 52, 4.4, -12), (49, 63, 4.4, -16),
                           (53, 57, 6.4, -12), (53, 62, 6.4, -13), (59, 58, 6.4, -12), (59, 63, 6.4, -13), (65, 57, 5.8, -13), (65, 64, 5.8, -14), (70.5, 58, 5.6, -11), (70.5, 63, 5.6, -12), (86.4, 59, 4, -12), (90, 57, 6, -13), (90, 64, 6, -15), (95.5, 58, 6.6, -12), (95.5, 63, 6.6, -13), (102.6, 57, 9, -12), (102.6, 64, 9, -14), (110, 57, 9.6, -13), (110, 60, 9.6, -15)): pad_(n, t, d, v, .3 if n % 2 else -.3, 3200, False, 1.0)
        far_(TUNE[:10], -12, 92, 1.2, 5.0, -21, .3, 2600); far_(TUNE[24:33], 0, 100, 1.2, 39.2, -21, -.3, 2600); far_(TUNE[10:20], -12, 80, 1.8, 44.6, -21, .3, 2400); far_(TUNE[:10], -12, 100, 2.4, 53.4, -21, -.3, 2400); far_([(70, 2), (69, 1), (63, 3), (70, 1), (69, 2)], -12, 92, 3, 59.6, -21, .2, 2400); far_(TUNE[:9], -12, 100, 1.6, 65.2, -20, 0, 2600); far_([(69, 2), (70, 2), (69, 1), (63, 3)], 0, 100, 2.6, 95.9, -21, .2, 2400); far_(TUNE[:10], 0, 84, 1.0, 104.0, -18, 0, 3600)
        # ---- what you would hear if you stood inside each picture
        import soundfile as sf_
        J_ = __import__("json").load(open(m.R + "/godot/data/sounds.json"))
        def fx(n, t, d, v, pan=0.0, a=.05, off=0.0, k=0):
            x, sr = sf_.read(m.OUT + J_[n]["files"][k % len(J_[n]["files"])] + ".ogg", always_2d=True); x = x.mean(1)[int(off*sr):]; x = m.resample_poly(x, SR, sr) if sr != SR else x
            if len(x) < d*SR and J_[n]["loop"]: x = np.tile(x, int(d*SR/len(x))+1)
            put(m.fade(m.lev(x[:int(d*SR)], v), a, min(.6, d*.3)), t, 1, pan)
        for z in (("match", .5, 1.6, -22), ("mountain", 0, 6, -30, 0, 1.5), ("cloth", 4.9, 1.2, -26), ("bed_creak", 7.2, 2, -28, .4), ("mountain", 10, 7, -27, 0, 1), ("bus_drive", 15.6, 9.6, -23, .1, .8), ("bus_horn", 19.4, 2, -25, .5), ("crowd", 25, 6.6, -21, 0, .3), ("gasp", 31.9, 1, -25), ("scurry", 32.9, 1.1, -21),
                  ("splash", 34.15, 1.2, -21, -.6), ("chicken_alarm", 35.25, 1.2, -23), ("match", 36.35, 1.6, -23, .6), ("unfold", 39.15, 1.2, -21, -.6), ("breath_low", 40.3, 1.6, -26), ("heart", 41.3, 2.6, -21, .6), ("crowd", 44, 5, -27, 0, .4), ("crockery", 45.2, 2.8, -25, -.4), ("bowl_roll", 49.7, 3, -25, .3), ("mountain", 49, 11, -23, 0, .8),
                  ("cicadas", 53, 6.2, -29, 0, .6), ("run_by", 56.2, 2.6, -19), ("rain", 59, 6.4, -23, 0, .3), ("thunder", 59.1, 5, -21), ("cat_growl", 61.4, 3, -20, -.4), ("cat_hiss", 64.1, 1, -20, .4), ("whisper", 70.9, 4.6, -22, .3, .4), ("heart", 71, 5, -20), ("crowd_panic", 80.5, 4.5, -25, 0, 1.5), ("bus_horn", 82.2, 1.8, -23), ("door_creak", 85.1, 1.6, -19), ("door_slam", 86.45, 1.6, -17),
                  ("crowd", 90.4, 5.2, -29, 0, .8), ("laugh", 93.2, 2.2, -27, .5), ("breath_ear", 96.2, 5.4, -22, -.4, .4), ("whisper", 98.6, 3.3, -21, .4, 1.4), ("mountain", 102.5, 17.4, -25, 0, 2.5), ("cicadas", 108.6, 10.8, -29, .3, 2), ("purr", 114.4, 4.6, -23, 0, .8), ("cat_growl", 117.2, 2.4, -24)):
            fx(*z)
        for k in range(14): fx("step_dirt", 65.1+k*.375, .4, -22, -.7+k*.1, .004, 0, k)
        for k in range(5): fx("chisel", 90.8+k*.55, .5, -23, -.4+k*.2, .004, 0, k)
        o = m.blank(120.0)
        for x, e in zip(B_, ENDS): n = int(e*SR); x[:, n:] = 0; x[:, n-600:n] *= np.linspace(1, 0, 600); o += x
        
        # the same strength from the first second to the last: quiet parts come up, blows stay blows
        e = np.maximum(m.env(m.hp(o.mean(0), 200), 4410), 1e-4); e = np.convolve(np.pad(e, 15, "edge"), np.ones(31)/31, "valid"); g_ = np.clip((m.db(-23)/e)**.6, .6, 3.2); o = o*np.interp(np.arange(o.shape[1]), np.arange(len(g_))*4410+2205, g_)
        o[:, int(118.2*SR):] *= np.linspace(1, 0, o.shape[1]-int(118.2*SR)); return m.soft(o*1.15, .9)
    S("music", -3, False, "intro_film")(film)
