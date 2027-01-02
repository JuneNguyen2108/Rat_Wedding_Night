"""Cuts, cleans, layers and mixes the game's sounds from real CC0 recordings (tools/fetch_sounds.py).
    python tools/build_sound.py [name ...]   -> godot/audio/{bed,sfx,music}/*.ogg and godot/data/sounds.json
Nothing here is synthesised except the 2006 phone's own beeps and the room echo."""
import warnings; warnings.filterwarnings('ignore')
import json, os, subprocess, sys, zlib
from multiprocessing import Pool
import numpy as np, soundfile as sf
from scipy.signal import butter, sosfiltfilt, sosfilt, fftconvolve, resample_poly
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); SRC = R + "/sound_src/"; OUT = R + "/godot/audio/"; SR = 44100
REG = {}; rng = np.random.default_rng(1)
def sound(kind="sfx", db=0.0, loop=False, name=None):     # a function returns one signal, or a list of variants
    def deco(f): REG[name or f.__name__] = (kind, db, loop, f); return f
    return deco
# ---------- tools ----------
def load(i, a=0, b=None):
    x, sr = sf.read(f"{SRC}{i}.wav", always_2d=True); x = x.mean(1)
    if sr != SR: x = resample_poly(x, SR, sr)
    return x[int(a*SR):None if b is None else int(b*SR)].copy()
def hp(x, f, o=2): return sosfiltfilt(butter(o, f/(SR/2), "high", output="sos"), x, axis=-1)
def lp(x, f, o=2): return sosfiltfilt(butter(o, f/(SR/2), "low", output="sos"), x, axis=-1)
def bell(x, f, g, q=1.0):                                  # peaking filter
    A = 10**(g/40); w = 2*np.pi*f/SR; al = np.sin(w)/(2*q); c = np.cos(w); s = np.array([[1+al*A, -2*c, 1-al*A, 1+al/A, -2*c, 1-al/A]]); return sosfilt(s/s[0, 3], x, axis=-1)
def db(v): return 10**(v/20)
def fade(x, a=.004, b=.03):
    x = x.copy(); n, m = min(int(a*SR), x.shape[-1]//2), min(int(b*SR), x.shape[-1]//2)
    if n: x[..., :n] *= np.sin(np.linspace(0, np.pi/2, n))**2
    if m: x[..., -m:] *= np.cos(np.linspace(0, np.pi/2, m))**2
    return x
def env(x, n=441): m = x.shape[-1]//n; return np.sqrt((x[..., :m*n].reshape(*x.shape[:-1], m, n)**2).mean(-1))+1e-9
def lev(x, t):                                             # set the loudest 100 ms to t dB
    e = env(x if x.ndim == 1 else x.mean(0), 4410) if x.shape[-1] > 8820 else np.array([np.sqrt((x**2).mean())]); return x * db(t) / max(e.max(), 1e-7)
def rms(x, t): return x * db(t) / max(np.sqrt((x**2).mean()), 1e-7)
def soft(x, k=.89): return k*np.tanh(x/k)
def pitch(x, r): n = int(len(x)/r); return np.interp(np.arange(n)*r, np.arange(len(x)), x)      # tape speed
def cut(x, rel=-34, pre=.012, post=.05):                   # drop the silence round one sound
    e = 20*np.log10(env(x)); k = np.where(e > e.max()+rel)[0]; return fade(x[max(0, k[0]*441-int(pre*SR)):(k[-1]+1)*441+int(post*SR)])
def events(x, rel=-20, gap=.12, longest=.7, tail=-32, n=None):   # separate hits
    e = 20*np.log10(env(x, 220)); top = np.percentile(e, 99.5); on = []; last = -9e9
    for k in range(3, len(e)):
        if e[k] > top+rel and e[k] - e[k-3:k].min() > 6 and (k-last)*220/SR > gap: on.append(k); last = k
    out = []
    for q, k in enumerate(on):
        end = min(on[q+1]-3 if q+1 < len(on) else len(e), k+int(longest*SR/220)); pk = e[k:min(end, k+30)].max(); d = np.where(e[k:end] > pk+tail)[0]; end = k + (d[-1]+2 if len(d) else 4); s = x[max(0, k*220-220):end*220]
        if len(s) > .05*SR: out.append((pk, fade(s, .002, min(.05, len(s)/SR/3))))
    if not out: raise ValueError('no hits found')
    out.sort(key=lambda t: abs(t[0]-np.median([v[0] for v in out]))); out = [s for _, s in out]; return out[:n] if n else out
def hits(ids, n, low=70, t=-17, **k):                      # n similar variants out of several recordings
    L = [events(hp(load(i), low), **k) for i in ids]; o = []
    while len(o) < n and any(L): [o.append(l.pop(0)) for l in L if l and len(o) < n]
    return [lev(s, t) for s in o]
def loop(x, d, xf=1.5):                                    # seamless: the end melts into the start (equal power)
    n, m = int(d*SR), int(xf*SR)
    while x.shape[-1] < n+m: q = min(m, x.shape[-1]//3); f = np.sin(np.linspace(0, np.pi/2, q)); y = np.concatenate([x[..., :-q], x[..., -q:]*f[::-1] + x[..., :q]*f, x[..., q:]], -1); x = y
    x = x[..., :n+m].copy(); f = np.sin(np.linspace(0, np.pi/2, m)); x[..., :m] = x[..., :m]*f + x[..., n:n+m]*f[::-1]; return x[..., :n]
def even(x, k=.7, w=2.0):                                  # calm the big level changes of a field recording
    e = env(x, 4410); m = int(w*10)|1; e = np.convolve(np.pad(e, m//2, "edge"), np.ones(m)/m, "valid"); g = (np.median(e)/e)**k; return x*np.interp(np.arange(len(x)), np.arange(len(g))*4410+2205, g)
def wide(x, d=2.7): s = int(d*SR) % x.shape[-1]; return np.stack([x, np.roll(x, s)])      # one mono loop as two unrelated sides
def bedloop(i, d, t, lo=40, hi=16000, a=0, b=None, k=.7, stereo=True): x = loop(even(lp(hp(load(i, a, b), lo), min(hi, 20000)), k), d); x = rms(x, t); return wide(x, d*.43) if stereo else np.stack([x, x])
_IR = {}
def room(x, rt=.6, wet=.25, bright=5000, pre=.008):        # echo: decaying noise, darker as it dies
    key = (rt, bright)
    if key not in _IR:
        g = np.random.default_rng(5); n = int(rt*1.3*SR); t = np.arange(n)/SR; L = []
        for c in range(2): w = g.standard_normal(n); w = lp(w, bright)*np.exp(-6.9*t/rt)*.7 + lp(w, bright*.35)*np.exp(-5.2*t/rt)*.6; w[:int(.004*SR)] *= .2; L.append(w/np.sqrt((w**2).sum()))
        _IR[key] = np.stack(L)
    if x.ndim == 1: x = np.stack([x, x])
    y = np.stack([fftconvolve(x[c], _IR[key][c]) for c in (0, 1)]); p = int(pre*SR); o = np.zeros((2, y.shape[1]+p)); o[:, p:] += y*wet; o[:, :x.shape[1]] += x*(1-wet*.5); return o
def ring(x, n): o = np.zeros((*x.shape[:-1], n)); [np.add(o[..., :min(n, x.shape[-1]-k)], x[..., k:k+n], out=o[..., :min(n, x.shape[-1]-k)]) for k in range(0, x.shape[-1], n)]; return o   # wrap a tail round a loop
def put(o, x, t, g=1.0, pan=0.0, wrap=False):
    n = o.shape[-1]; k = int(t*SR); x = x*g
    if x.ndim == 1 and o.ndim == 2: x = np.stack([x*np.cos((pan+1)*np.pi/4)*1.2, x*np.sin((pan+1)*np.pi/4)*1.2])
    m = x.shape[-1]
    if wrap: idx = (np.arange(m)+k) % n; np.add.at(o, (slice(None), idx) if o.ndim == 2 else idx, x)
    elif k < n: o[..., k:k+m] += x[..., :max(0, n-k)]
    return o
def far(x, cutoff=1200, rt=1.8, wet=.6): return room(lp(x, cutoff), rt, wet, cutoff*1.5, .03)
def u(a, b): return rng.uniform(a, b)
def blank(d, st=True): return np.zeros((2, int(d*SR)) if st else int(d*SR))
def scatter(o, S, n, g=(-14, -4), pan=.9):                 # small events anywhere in a loop
    d = o.shape[-1]/SR
    for k in range(n): put(o, S[rng.integers(len(S))], (k+u(.1, .9))*d/n, db(u(*g)), u(-pan, pan), True)
    return o
# ---------- beds: what a place sounds like ----------
D = 47.0
@sound("bed", -9, True)
def dorm_morning():                                        # birds in the yard trees, a street behind the wall, somebody's radio far off
    o = bedloop(319184, D, -40, 80, 1500) + bedloop(380806, D, -46, 900, 12000) + bedloop(387964, D, -43, 500, 9000); b = [lev(far(s, 5000, 1.0, .35), -34) for s in events(hp(load(414710), 1500), rel=-14, gap=.5, longest=1.2)][:6]
    scatter(o, b, 9); r = lev(far(cut(load(411424)), 1500, 1.6, .55), -36); put(o, r, 11, 1, -.6, True); put(o, r, 34, .6, .5, True); m = lev(far(load(405019, 3, 9), 900, 1.2, .5), -36); return put(o, m, 21, 1, .3, True)
@sound("bed", -10, True)
def dorm_night():                                          # insects outside the bars, one dog, a motorbike three streets away
    o = bedloop(364993, D, -41, 60, 7000) + bedloop(398004, D, -47, 700, 6000) + bedloop(394913, D, -47, 60, 700); d = lev(far(cut(load(54545, .6, 5.0)), 1500, 2.2, .7), -37); put(o, d, 6, 1, .7, True); put(o, d, 30, .7, .6, True)
    return put(o, lev(far(load(405019, 2, 9), 500, 2.0, .6), -38), 17, 1, -.5, True)
@sound("bed", -10, True)
def corridor():                                            # voices of a full building through many doors
    o = bedloop(360702, D, -41, 150, 1100) + bedloop(23640, D, -44, 150, 900); o = ring(room(o, 1.6, .7, 2500), o.shape[-1]); s = [lev(far(x, 2200, 1.8, .7), -33) for x in events(hp(load(260118), 150), n=6)] + [lev(far(cut(load(i)), 1600, 1.9, .7), -33) for i in (433587, 151983)] + [lev(far(x, 2500, 1.8, .7), -35) for x in events(load(32912), n=3)]
    return scatter(o, s, 16)
@sound("bed", -8, True)
def schoolyard():
    o = bedloop(84359, D, -38, 120, 4000) + bedloop(319184, D, -43, 80, 1200) + bedloop(387964, D, -44, 700, 9000); q = far(load(61503, 1, 7), 1800, 1.4, .55); put(o, lev(q, -34), 5, 1, .5, True); put(o, lev(far(load(361400, 0, 5), 1500, 1.2, .6), -35), 27, 1, -.6, True); b = [lev(far(s, 5000, 1.0, .35), -33) for s in events(hp(load(414710), 1500), rel=-14, gap=.5, longest=1.2)][:6]; return scatter(o, b, 8)
@sound("bed", -9, True)
def cicadas(): return bedloop(243044, D, -40, 1500, 12000) if os.path.getsize(SRC+"243044.wav") > 4e5 else bedloop(268954, D, -40, 1500, 12000)
@sound("bed", -9, True)
def classroom():                                           # twenty people being quiet
    o = bedloop(23640, D, -52, 150, 800) + bedloop(200978, D, -50, 60, 500) + bedloop(319184, D, -50, 80, 700); w = [lev(s, -40) for s in [hp(load(390826, a, a+2.4), 250) for a in (3.2, 8.4, 11.6)] + [hp(load(235503, a, a+2.5), 200) for a in (1, 4, 6.5)]]; w = [fade(s, .1, .2) for s in w]
    p = [lev(cut(load(211246)), -36), lev(hp(load(426816, 0, 1.2), 300), -40)]; c = [lev(far(cut(load(154434)), 3000, .7, .5), -33), lev(far(events(load(383782), n=2)[0], 2500, .7, .5), -35)]; ch = [lev(far(fade(load(188204, 5, 5.6)), 2500, .7, .5), -36)]
    scatter(o, w, 14, (-8, 0)); scatter(o, [room(fade(x, .02, .1), .7, .4) for x in p], 6, (-8, 0)); scatter(o, c, 3, (-8, -2)); return scatter(o, ch, 3, (-8, -2))
@sound("bed", -7, True)
def bus_station():
    o = bedloop(407097, D, -36, 90, 2200) + bedloop(332850, D, -40, 45, 900) + bedloop(319184, D, -40, 80, 2500); h = [lev(far(cut(load(i)), 2500, 1.3, .5), -32) for i in (433578, 371833)]; put(o, h[0], 9, 1, .7, True); put(o, h[1], 31, .7, -.7, True); put(o, lev(far(cut(load(263116, .5, 3)), 5000, .9, .4), -32), 20, 1, -.4, True); return put(o, lev(far(load(133050, 1, 9), 2600, 1.0, .4), -31), 37, 1, .3, True)
@sound("bed", -9, True)
def bus_idle(): o = bedloop(379379, D, -30, 35, 900) + bedloop(392257, D, -42, 200, 4000, k=1); r = [lev(s, -36) for s in events(load(189224), n=8)]; return scatter(o, r, 26, (-14, -4))
@sound("bed", -8, True)
def bus_drive():                                           # an old coach on a bad road: engine, body, loose windows
    o = bedloop(136418, D, -29, 35, 700, k=1) + bedloop(379376, D, -33, 40, 1200, 3, 24, k=1) + bedloop(392257, D, -38, 200, 5000, k=1) + bedloop(406177, D, -41, 300, 6000, 1, 12, k=1); r = [lev(s, -32) for s in events(load(189224), n=8) + events(load(340504), n=4)]; return scatter(o, r, 60, (-16, -3))
@sound("bed", -9, True)
def lane_night():                                          # the village: insects, frogs in the ditch, wind that never stops
    o = bedloop(398004, D, -45, 600, 7000) + bedloop(149092, D, -46, 300, 3000) + bedloop(327771, D, -38, 60, 900); return o + bedloop(371719, D, -46, 800, 9000)
@sound("bed", -9, True)
def lane_dead(): return bedloop(113173, D, -36, 60, 700) + bedloop(327771, D, -40, 40, 400)           # after everybody has gone
@sound("bed", -9, True)
def lane_drip(): o = blank(D); s = [lev(room(x, 1.2, .3), -30) for x in events(hp(load(422873), 300), n=6) + events(hp(load(418009), 300), n=8)]; return scatter(o, s, 44, (-16, -3))
@sound("bed", -9, True)
def mountain(): return bedloop(327771, D, -36, 60, 1100) + bedloop(371719, D, -44, 900, 9000) + bedloop(268954, D, -48, 2000, 9000)
# ---------- things that keep sounding, placed in the room ----------
@sound("src", -14, True)
def fan_ceiling(): x = loop(even(lp(hp(load(330265), 60), 3500)), 13.0); return rms(x, -26)
@sound("src", -14, True)
def fan_table(): return rms(loop(even(lp(hp(load(245835), 70), 6000)), 13.0), -25)
@sound("src", -20, True)
def tube_hum(): return rms(loop(even(lp(hp(load(219247, 2, 13), 90), 3000)), 9.0), -30)               # a real ballast
@sound("src", -16, True)
def boil(): return rms(loop(even(hp(load(415893), 120)), 11.0), -25)
@sound("src", -14, True)
def tap_run(): return rms(loop(even(lp(hp(load(372546), 150), 11000)), 11.0), -24)
@sound("src", -14, True)
def tap_drip(): return hp(np.concatenate([load(418009, 0, 13)]), 250)*db(6)
@sound("src", -14, True)
def chickens(): return rms(loop(even(hp(load(197103), 180)), 15.0, 1.0), -25)
@sound("src", -14, True)
def snore(): x = hp(load(180148, .8, 18.6), 60); return rms(loop(x, 16.4, .6), -26)
@sound("src", -14, True)
def crowd(): return rms(loop(even(lp(load(414297), 3500)), 20.0), -26)
@sound("src", -16, True)
def projector(): return rms(loop(even(hp(lp(load(398820), 9000), 90)), 11.0), -26) + rms(loop(hp(load(330265), 900), 11.0), -36)
@sound("src", -12, True)
def engine_out(): return rms(loop(even(lp(hp(load(332850), 45), 4500)), 13.0), -22)
@sound("src", -14, True)
def flies(): return rms(loop(even(hp(load(188708), 200)), min(9.0, len(load(188708))/SR*.8)), -30)
@sound("src", -13, True)
def breath_run(): return rms(loop(hp(load(202271), 120), 7.6, .5), -30)
@sound("src", -13, True)
def breath_low(): return rms(loop(hp(load(434549), 120), 3.4, .4), -33)
# ---------- steps ----------
# A step is a soft thing: hits cut exactly at the foot, the slap taken down, dark above 3 kHz, no hiss after it, all takes equally loud to the ear.
def aw(x):                                                 # what the ear hears of it (A curve, near enough)
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1/SR)+1e-3; g = 12194**2*f**4/((f*f+20.6**2)*np.sqrt((f*f+107.7**2)*(f*f+737.9**2))*(f*f+12194**2))*1.2589; return np.fft.irfft(X*g, len(x))
def foot(i, t, d=.24, dark=2600, low=70, crest=9.0, r=1.0, att=.007):   # one step of recording i, near second t
    x = lp(hp(load(i, max(0, t-.08), t+d+.12), low), dark); x = pitch(x, r) if r != 1 else x; e = env(x, 88); q = e[:int(.24*SR/88)]; k = np.argmax(q > q.max()*.25)*88; x = x[max(0, k-int(att*SR)):][:int(d*SR)]
    n = int(.012*SR); m = np.abs(x); pk = np.array([m[max(0, j-n):j+n].max() for j in range(0, len(x), 44)]); body = np.sqrt((x[:int(.08*SR)]**2).mean()); g = np.minimum(1, db(crest)*body/np.maximum(pk, 1e-7)); g = np.convolve(np.pad(g, 8, "edge"), np.hanning(17)/np.hanning(17).sum(), "valid"); x = x*np.interp(np.arange(len(x)), np.arange(len(g))*44, g)
    x = fade(x, att, .1)*np.exp(-np.maximum(0, np.arange(len(x))/SR-.07)/.06); return even_step(x)
def even_step(x, t=-30): y = aw(np.pad(x, 2205)); c = np.convolve(y**2, np.ones(2205)/2205, "same"); return x*db(t)/max(np.sqrt(c.max()), 1e-7)
def mixd(x, y, g): n = max(len(x), len(y)); return even_step(np.pad(x, (0, n-len(x))) + g*np.pad(y, (0, n-len(y))))
@sound(db=-12)
def step_slipper(): S = [foot(388518, t, dark=2600, low=95) for t in (.12, .54, .91, 1.39, 1.88, 2.97, 3.5)]; return S + [mixd(foot(388518, t, dark=2200, low=95, r=r), foot(431902, q, dark=2600), .35) for t, q, r in ((.54, 2.26, .93), (1.39, 2.82, 1.07), (2.97, 2.26, .94))]          # soft soles on tile
@sound(db=-12)
def step_shoe(): return [mixd(foot(i, t, dark=2400, low=85), foot(388518, q, dark=1100, low=85), .5) for i, t, q in ((422756, .05, .12), (422756, .525, .54), (422762, .05, .91), (422762, .375, 1.39), (431902, 1.15, 1.88), (431902, 1.71, 2.97), (431902, 2.26, 3.5), (431902, 2.82, .54), (431902, 3.36, .91))]
@sound(db=-10)
def step_dirt(): return [foot(i, t, d=.28, dark=2600, low=70, crest=8) for i, t in ((353799, .33), (353799, 1.32), (353799, 2.28), (353799, 3.2), (353799, 4.18), (353799, 5.15), (422854, .58), (422854, 1.17), (422854, 1.76))]
@sound(db=-14)
def step_mud(): return [mixd(foot(i, t, d=.28, dark=1500, low=60, crest=8), foot(30934, q, d=.26, dark=2200, low=150, crest=7, r=r, att=.012), .5) for i, t, q, r in ((353799, .33, .02, .85), (353799, 1.32, .95, .85), (422854, .58, 2.0, .8), (353799, 3.2, 3.15, .8), (422854, 1.17, 3.88, .85), (353799, 4.18, 4.98, .85), (422854, 1.76, .02, .7), (353799, 5.15, 2.0, .7))]
@sound(db=-11)
def step_bus(): return [foot(365220, t, d=.3, dark=2000, low=80) for t in (.9, 1.6, 2.27, 2.93, 3.65, 4.32, 5.0, 5.7, 6.42, 7.13, 7.85)]
@sound(db=-10)
def run_by(): a = hp(load(316923), 90); b = hp(load(316924), 90); c = hp(load(420441, 2.4, 6.5), 90); return [lev(fade(x, .15, .5), -18) for x in (a, b, c)]
# ---------- doors, metal, furniture ----------
@sound(db=-9)
def door_creak(): return [lev(cut(x), -19) for x in (load(398746, 0, 3.2), load(398919, 0, 3.0), load(400328), load(367052))]
@sound(db=-9)
def door_close(): return [lev(cut(load(i)), -15) for i in (433587, 433586, 413274)]
@sound(db=-3)
def door_slam(): return [lev(room(cut(load(i)), 1.1, .3, 3500), -11) for i in (421478, 428347, 406197)]
@sound(db=-9)
def door_metal(): return [lev(cut(load(429130, 0, 4)), -17), lev(cut(load(48980)), -15)]
@sound(db=-9)
def knock(): return [lev(room(events(load(426372), gap=.8, longest=1.4)[k], .5, .2), -16) for k in (0, 1)]
@sound(db=-9)
def trunk_open(): return lev(cut(load(403539, 0, 1.3)), -17) if False else lev(np.concatenate([cut(load(164649)), cut(load(257439, 1.2, 4.0))]), -17)
@sound(db=-9)
def trunk_close(): return lev(cut(load(209656)), -14)
@sound(db=-10)
def drawer(): return [lev(x, -18) for x in events(load(413284), gap=1.0, longest=1.6)][:4]
@sound(db=-11)
def bed_creak(): return [lev(cut(x), -21) for x in (load(248258, 0, 1.3), load(248258, 1.3), load(164494))]
@sound(db=-10)
def chair(): return [lev(fade(hp(load(188204, a, a+l), 90), .03, .12), -19) for a, l in ((3.0, .8), (7.2, .6), (16.2, .9))]
# ---------- electricity ----------
@sound(db=-9)
def switch(): return [lev(x, -17) for x in events(hp(load(202909), 120), gap=.6, longest=.3)][:4]
@sound(db=-10)
def tube_flicker():                                        # starter clicks and the ballast catching
    c = events(hp(load(341612), 300), gap=.05, longest=.12, rel=-16) or [cut(load(330075))]; o = blank(1.6, False)
    for t, g in ((0, 1), (.11, .6), (.42, .9), (.5, .5), (.93, 1)): put(o, lev(c[int(t*10) % len(c)], -20), t, g)
    h = fade(rms(hp(load(219247, 3, 4.6), 90), -34), .3, .4); o[:len(h)] += h[:len(o)]; return o
@sound(db=-10)
def tube_off(): s = lev(events(hp(load(202909), 120), gap=.6, longest=.3)[0], -18); o = blank(.8, False); return put(put(o, s, 0), lev(pitch(cut(load(330075)), .7), -26), .18)
@sound(db=-3)
def power_trip(): b = lev(cut(load(172000, 1.0, 1.1)) if False else events(hp(load(396240), 400), gap=.1, longest=.35)[0], -14); o = blank(1.4, False); put(o, b, 0); put(o, lev(events(load(340523), gap=.2, longest=.3)[0], -12), .06); return put(o, lev(cut(load(433587)), -20), .07)
@sound(db=-9)
def spark(): return [lev(x, -20) for x in events(hp(load(396240), 500), gap=.1, longest=.3)][:4]
@sound(db=-10)
def plug_in(): return [lev(x, -18) for x in events(hp(load(340523), 200), gap=.5, longest=.25)][:3]
@sound(db=-9)
def fan_start(): return lev(fade(pitch(hp(load(433874, 14, 28), 60), 1.0), .4, 1.0), -22)
@sound(db=-10)
def screw_turn(): x = load(399012); return [lev(e, -21) for e in events(hp(x, 700), gap=.3, longest=.4)][:5] + [lev(cut(load(399011)), -21)]
@sound(db=-12)
def wire_bend(): return [lev(fade(hp(load(319531, .0, 1.3), 500)), -23), lev(fade(hp(load(319527, .1), 500)), -24)]
@sound(db=-11)
def fan_blade(): return [lev(x, -20) for x in events(hp(load(389667 if False else 217389), 150), gap=.2, longest=.3)][:4] if os.path.exists(SRC+"217389.wav") else [lev(cut(load(330075)), -20)]
# ---------- water ----------
@sound(db=-10)
def tap_open(): return lev(cut(load(257439, 1.2, 1.9)), -20)
@sound(db=-8)
def splash(): return [lev(fade(hp(load(333350, a, a+l), 100), .02, .2), -17) for a, l in ((.4, 1.1), (1.9, 1.3), (4.3, 1.4))] + [lev(cut(load(333349)), -17)]
@sound(db=-10)
def pipes(): return lev(fade(lp(room(hp(load(340567) if os.path.exists(SRC+"340567.wav") else load(332661), 60), .8, .4), 1800), .01, .5)[:, :int(2.5*SR)], -20)
@sound(db=-8)
def bucket_pour(): return lev(cut(load(417992, 0, 5)), -15)
@sound(db=-8)
def tea_pour(): return lev(fade(pitch(load(386439, .6, 4.2), 1.05), .15, .4), -20)
# ---------- paper, cloth, bags, small things ----------
@sound(db=-9)
def page(): return [lev(cut(load(211246, .3, 1.2)), -20), lev(fade(hp(load(426816, .3, 1.0), 250), .05, .2), -21), lev(fade(hp(load(426815, .2, .9), 250), .05, .2), -21)]
@sound(db=-8)
def envelope(): return lev(fade(hp(load(341805, .2, 3.2), 120), .02, .3), -19)
@sound(db=-8)
def unfold(): return lev(fade(hp(load(344597, .5, 2.6), 120), .02, .3), -19)
@sound(db=-8)
def newspaper(): return [lev(fade(hp(load(429508, a, a+2.2), 150), .05, .4), -18) for a in (.8, 7.0, 16.0)]
@sound(db=-9)
def cloth(): return [lev(fade(hp(load(431655, a, a+l), 120), .06, .25), -21) for a, l in ((.1, 1.0), (4.6, 1.0), (6.3, .9))] + [lev(fade(hp(load(396429), 120), .02, .3), -20)]
@sound(db=-9)
def zip_bag(): return [lev(cut(load(388478, 2.0, 5.2)), -18), lev(cut(load(347152)), -18)]
@sound(db=-9)
def bag(): return [lev(fade(hp(load(127555, a, a+l), 90), .03, .2), -19) for a, l in ((.2, .9), (3.0, .8), (5.4, .9))]
@sound(db=-12)
def pick_up(): return [lev(fade(hp(load(127555, a, a+l), 150), .02, .12), -23) for a, l in ((1.3, .32), (2.2, .3), (6.3, .34))]
@sound(db=-11)
def put_down(): return [lev(x, -20) for x in events(hp(load(32912), 80), gap=.4, longest=.35)][:4]
@sound(db=-10)
def paper_small(): return [lev(x, -22) for x in events(hp(load(344597), 250), gap=.3, longest=.5)][:4]
@sound(db=-10)
def crockery(): return [lev(x, -20) for x in events(hp(load(32912), 200), gap=.4, longest=.5)][:3] + [lev(cut(load(272022)), -20)]
@sound(db=-10)
def tea_glass(): return [lev(x, -21) for x in events(hp(load(322393), 400), gap=.3, longest=.5)][:4]
@sound(db=-10)
def sip(): return lev(fade(pitch(hp(load(215990 if False else 423493, 5.2, 6.0), 400), 1.25), .05, .1), -27)
@sound(db=-9)
def coins(): return [lev(x, -20) for x in events(hp(load(418860), 200), gap=.6, longest=.7)][:3]
@sound(db=-10)
def sweep(): x = hp(load(420117), 200); return [lev(fade(lp(x[int(a*SR):int((a+.62)*SR)], 6500), .16, .22), -21) for a in (.5, 1.6, 2.8, 4.1, 8.2)]
@sound(db=-8)
def chalk(): return [lev(fade(hp(load(432642, a, a+l), 150), .01, .06), -18) for a, l in ((.1, .5), (2.1, .45), (4.6, .5), (7.2, .6), (9.8, .5), (12.9, .5))]
@sound(db=-9)
def slide_change(): o = blank(1.0, False); put(o, lev(cut(load(386195)), -20), 0); return put(o, lev(events(load(340523), gap=.3, longest=.25)[1], -19), .72)
@sound(db=-9)
def pencil(): return [lev(fade(hp(load(390826, a, a+1.6), 200), .1, .2), -25) for a in (3.2, 8.5)]
@sound(db=-8)
def match(): return [lev(cut(load(423809)), -18), lev(cut(load(423811)), -18)]
@sound(db=-12)
def ui_move(): return [lev(x, -27) for x in events(hp(load(32912), 300), gap=.4, longest=.12)][:3]
@sound(db=-10)
def ui_ok(): return lev(cut(load(272022, 0, .3)), -22)
@sound(db=-9)
def notebook(): return lev(fade(hp(load(211246, .3, 1.5), 200), .02, .2), -21)
@sound(db=-9)
def teeth(): return lev(fade(lp(hp(load(119129, .3, 3.2), 300), 9000), .1, .3), -23)
# ---------- people and animals ----------
@sound(db=-9)
def gasp(): return [lev(room(cut(load(414213)), .4, .15), -17), lev(room(cut(load(344415)), .4, .15), -19)]
@sound(db=-9)
def yawn(): return [lev(cut(load(125419)), -23)]
@sound(db=-9)
def cough(): return [lev(room(cut(load(154434)), .5, .3), -19), lev(room(events(load(383782), n=1)[0], .5, .3), -20)]
@sound(db=-9)
def snort(): return [lev(x, -21) for x in events(hp(load(432996), 60), gap=.8, longest=1.6)][:3]
@sound(db=-9)
def laugh(): return [lev(room(lp(cut(load(346682)), 5000), .6, .3), -22), lev(room(lp(cut(load(324894)), 5000), .6, .3), -22)]
@sound(db=-8)
def whisper(): return [lev(room(fade(hp(load(193812, a, a+l), 200), .1, .3), .5, .2), -19) for a, l in ((2.2, 2.4), (5.2, 2.6))]
@sound(db=-6)
def scream(): return [lev(room(fade(lp(x, 4500), .02, .4), 1.6, .45, 3500), -15) for x in (load(110141, 0, 2.4), load(249791, .6), load(391358, .1, 1.1), load(169628, 1, 3), load(220817), load(222537))]
@sound(db=-6)
def crowd_panic(): x = load(124022, 4, 18); return lev(fade(room(lp(x, 2800), 1.8, .5, 3000), .8, 2.5), -15)
@sound(db=-9)
def rooster(): return [lev(far(cut(load(i)), 3500, 1.2, .4), -20) for i in (411424, 391313)]
@sound(db=-9)
def dog(): return lev(far(cut(load(54545, .6, 5.0)), 3000, 1.6, .5), -21)
@sound(db=-9)
def cat_growl(): return [lev(cut(load(363104, 5, 8.5)), -17), lev(cut(load(146968)), -18)]
@sound(db=-7)
def cat_hiss(): return [lev(cut(load(i)), -16) for i in (146961, 146962)]
@sound(db=-10)
def mouse(): return [lev(x, -24) for x in events(hp(load(143125), 700), gap=.2, longest=.4)][:4]
@sound(db=-9)
def scurry(): return lev(fade(pitch(hp(load(253638, 2, 5), 500), 1.35), .1, .5), -24)
@sound(db=-9)
def wings(): return lev(cut(load(153196)), -21)
@sound(db=-9)
def chicken_alarm(): return [lev(cut(load(316920)), -17), lev(cut(load(118960)), -18)]
@sound(db=-10)
def moto_pass(): return [lev(fade(load(405019, 2, 10), .8, 1.5), -20), lev(fade(load(432804), .5, .8), -20)]
# ---------- bus and station ----------
@sound(db=-6)
def bus_start(): a = load(241756); b = load(379386); n = int(2.2*SR); o = blank(6.0, False); o[:len(b[:int(6*SR)])] += rms(fade(b[:int(6*SR)], .1, .5), -21); return lev(o, -15)
@sound(db=-7)
def bus_door(): h = lev(fade(hp(load(388565, .1, 1.3), 300), .02, .5), -20); o = blank(2.2, False); put(o, h, 0); return put(o, lev(cut(load(48980)), -15), .75)
@sound(db=-8)
def bus_brake(): return [lev(fade(load(131171), .1, .3), -17), lev(fade(load(388568), .05, .6), -20)]
@sound(db=-5)
def bus_horn(): return lev(cut(load(371833)), -13)
@sound(db=-8)
def ticket(): return lev(fade(hp(load(327519, 3.4, 4.3), 200), .02, .1), -19)
@sound(db=-8)
def bus_knock(): return [lev(x, -17) for x in events(load(340504), n=4)]
# ---------- the bad dream ----------
@sound(db=-5)
def bowl_break(): return [lev(room(cut(load(172000, .7)), .9, .3), -14), lev(room(cut(load(233607)), .9, .3), -15)]
@sound(db=-7)
def sandal_drop(): return lev(np.concatenate([events(hp(load(354061), 130), n=2)[0], blank(.12, False), events(hp(load(354061), 130), n=2)[1]*.5]), -18)
@sound(db=-3)
def boom(): return [lev(lp(fade(load(431390), .02, .8), 220) if k else room(np.pad(load(332661), (0, 9000)), 2.4, .5, 500), -12) for k in (0, 1)]
@sound(db=-6)
def breath_ear(): return lev(fade(hp(load(422342), 80), .05, .3), -25)
@sound(db=-8)
def thunder(): return [lev(fade(lp(load(394071, 1, 14), 1500), .2, 3), -16), lev(fade(lp(load(394070), 1500), .1, 1), -16)]
@sound("src", -12, True)
def tape(): return rms(loop(even(lp(hp(load(395684), 400), 7000)), 8.0), -30)
@sound("src", -12, True)
def rain(): return rms(loop(even(hp(load(415236), 90)), 8.0, 1.2), -25)
# ---------- the phone (real 2006 phones do beep) ----------
def tone(f, d, k=1.0): t = np.arange(int(d*SR))/SR; x = np.sign(np.sin(2*np.pi*f*t))*.35 + np.sin(2*np.pi*f*t)*.65; return fade(x*k, .004, .012)
def buzzer(notes, bpm=140):                                # a tiny speaker in plastic: thin, slightly cracked, then the room
    o = blank(sum(n[1] for n in notes)*60/bpm + .3, False); t = 0
    for f, l in notes:
        if f: put(o, tone(440*2**((f-69)/12), l*60/bpm*.92), t)
        t += l*60/bpm
    x = bell(hp(soft(o*1.6), 900), 2600, 9, 1.3); x = lp(x, 6500); v = load(217389)[:200] if False else 0; return room(x, .35, .16)
def buzz(n): v = hp(load(369839), 60); return lev(v[int(.2*SR):int((.2+n)*SR)], -20)
@sound(db=-9)
def phone_alarm(): return lev(buzzer([(76, .5), (79, .5), (81, .5), (79, .5), (76, .5), (74, .5), (76, 1), (0, 1)]*2, 150), -20)
@sound(db=-9)
def phone_ring():                                          # a two-voice ringtone everybody had; own tune
    x = buzzer([(69, .5), (72, .5), (74, .5), (76, 1), (74, .5), (72, .5), (69, .5), (67, .5), (69, 1.5), (0, .5)]*2, 168); v = buzz(3.0); x = lev(x, -20); x[:, :len(v)] += v*.7; return x
@sound(db=-9)
def phone_message(): return lev(buzzer([(76, .25), (0, .12), (81, .25), (0, .12), (81, .5)], 160), -20)
@sound(db=-9)
def phone_low(): return lev(buzzer([(74, .4), (69, .4), (62, .8)], 150), -21)
@sound(db=-13)
def phone_key(): return [lev(x, -24) for x in events(hp(load(424371), 200), gap=.4, longest=.2)][:4]
@sound(db=-9)
def phone_dial():                                          # rings out in an earpiece: Vietnam's single 425 Hz tone
    o = blank(5.0, False); t = np.arange(int(1.0*SR))/SR; put(o, fade(np.sin(2*np.pi*425*t), .02, .03), .3); o = lp(hp(soft(o*1.2), 320), 3000) + rms(lp(hp(load(395684, 0, 5.0), 400), 3000), -46); return lev(fade(o, .1, .2), -24)
@sound(db=-9)
def phone_cut(): o = blank(1.6, False); t = np.arange(int(.35*SR))/SR; [put(o, fade(np.sin(2*np.pi*425*t), .01, .02), k*.7) for k in (0, 1)]; return lev(lp(hp(o, 320), 3000), -25)
@sound("src", -20, True)
def phone_line(): return rms(loop(lp(hp(load(395684), 400), 3000), 8.0), -36)
@sound(db=-9)
def phone_static(): return lev(fade(hp(load(129657, .5, 3), 200), .05, .3), -24)
@sound(db=-8)
def snake_eat(): return lev(room(tone(1400, .05), .2, .1), -26)
@sound(db=-8)
def snake_over(): return lev(buzzer([(64, .4), (60, .4), (55, .9)], 170), -23)
# ---------- the two nightmares and the print film ----------
@sound("src", -9, True)
def purr(): return rms(loop(even(lp(hp(load(155651), 25), 900), .8), 5.0, 1.0), -22)          # something heavy and content, on his chest
@sound(db=-9)
def kids(): return lev(room(fade(hp(load(416703, .3, 3.4), 250), .2, .6), .9, .3, 3500), -21)       # always the same three seconds
@sound("src", -7, True)
def heart():                                               # a soft kettledrum far down: lub-dub, 100 a minute
    x = lp(pitch(load(373915), .62), 130); x = lev(fade(x[:int(.34*SR)], .004, .2), -13); o = blank(2.4, False)
    for t in (0, .6, 1.2, 1.8): put(o, x, t, 1.0, wrap=True); put(o, x, t+.19, .62, wrap=True)
    return o
@sound(db=2)
def scare():                                               # a woman, a cat and the wedding horn in one blow; stops as if cut with a knife
    o = blank(1.5); a = cut(load(395736)); b = cut(load(315828)); c = events(hp(load(146961), 200), n=1, longest=1.2)[0]
    put(o, lev(a[:int(1.4*SR)], -10), 0, 1, -.2); put(o, lev(pitch(b, .82)[:int(1.4*SR)], -11), .0, 1, .3); put(o, lev(np.tile(c, 3)[:int(1.4*SR)], -12), .01, 1, .1); put(o, lev(pitch(cut(load(110140)), .7)[:int(1.4*SR)], -12), .02, 1, -.4)
    h = lev(load(373667)[int(.05*SR):int(1.45*SR)], -11); put(o, bell(hp(soft(h*4, .5), 380), 2700, 9, 1.5)*.5, 0); put(o, bell(hp(soft(pitch(h, 1.06)*4, .5), 380), 1200, 7, 1.5)*.45, 0, 1, .5); put(o, lev(lp(load(332661), 200), -9), 0)
    return lev(fade(soft(o*1.5, .7), .001, .02), -7)
@sound(db=0)
def scare_rise():                                          # everything runs backwards into the blow: gong, cymbal, a woman's cry, the ground; ends as if cut
    n = int(1.6*SR); o = blank(1.6); t = np.linspace(0, 1, n)
    def back(x, k): x = x[:n][::-1]; x = np.pad(x, (n-len(x), 0)); return x*np.exp(-k*(1-t))
    for x, k, l, pan in ((cut(load(369428)), 2, -15, -.3), (cut(load(375530)), 2, -14, .4), (hp(cut(load(375497)), 300), 3, -15, .8), (hp(cut(load(375493)), 300), 3, -15, -.8), (lp(load(222537, .06, 1.7), 4200), 5, -13, .15), (pitch(cut(load(110140)), .55), 6, -14, -.5)): put(o, lev(back(x, k), l), 0, 1, pan)
    put(o, lev(np.resize(lp(load(431390, .2, 2.4), 160), n)*np.exp(-3*(1-t)), -11), 0); return lev(fade(soft(o*1.3, .8), .15, .003), -9)
@sound(db=3)
def scare_big():                                           # the blow itself: the ground, metal, then two women, bowed iron and the horn torn to both sides
    n = 1.6; o = blank(n); N = o.shape[1]; w = lambda x: np.resize(x, N) if len(x) < N else x[:N]
    s1 = load(222537, .055); s2 = cut(load(395736)); s3 = cut(load(110140)); bow = load(398746, 1.6, 3.4); h = load(373667)[int(.05*SR):]
    put(o, lev(w(s1), -10), 0, 1, -.55); put(o, lev(w(pitch(s1, .94)), -11), .006, 1, .75); put(o, lev(w(s2), -11), 0, 1, .35); put(o, lev(w(pitch(s3, .7)), -11), .012, 1, -.8)
    put(o, lev(bell(soft(w(pitch(bow, 1.25))*8, .5), 2600, 6), -14), 0, 1, -.95); put(o, lev(bell(soft(w(pitch(bow, 1.33))*8, .5), 1900, 6), -14), .004, 1, .95); put(o, lev(w(hp(soft(h*30, .5), 380)), -16), 0, 1, 0)
    e = np.exp(-np.arange(N)/SR/.9); o = soft(o*1.1*(.35+.65*e), .75)
    g = lp(w(load(431390, .12, 2.4)), 95)*np.exp(-np.arange(N)/SR/1.1); k = lp(pitch(load(332661, .02), .7), 170); m = cut(load(48980)); put(o, lev(g, -8.5), 0); put(o, lev(k, -6), 0); put(o, lev(m[np.argmax(np.abs(m) > .3*np.abs(m).max()):], -9), 0); put(o, lev(hp(cut(load(375497)), 1500), -15), 0, 1, .5)
    m = o.mean(0); o = m + (o-m)*1.7; o = soft(o*1.6, .66); return fade(o, .0005, .22)
@sound(db=-3)
def wake_gasp():                                           # he comes up out of it: one hard breath in
    a = load(344415, .10, .56); b = lp(pitch(load(394732, .33, 1.05), .84), 4200); o = blank(.95, False); put(o, lev(fade(a, .01, .06), -15), 0); put(o, lev(fade(b, .05, .35), -24), .05); return lev(room(o, .35, .1), -14)
@sound(db=-6)
def bowl_roll(): x = hp(load(405761), 150); return lev(room(fade(x, .02, .2), .5, .25, 5000), -17)
@sound(db=-15)
def step_bare(): return [foot(403600, t, dark=2600, low=95) for t in (.1, 1.05, 1.58, 5.28, 5.6, 5.93, 6.55, 7.18, 7.55)]
@sound(db=-8)
def whoosh(): return [lev(fade(load(i), .01, .1), -18) for i in (402238, 395342, 425694)]
@sound(db=-3)
def block():                                               # a wood block pressed on damp paper
    H = events(load(400188), n=4, longest=.5); P = [cut(load(390877))[:int(.35*SR)], cut(load(389806))[int(.6*SR):int(.95*SR)]]; o = []
    for k, h in enumerate(H): x = blank(1.1); put(x, lev(lp(pitch(h, .8), 1600), -11), 0); put(x, lev(fade(hp(P[k % 2], 900), .004, .2), -25), .05); o.append(lev(room(x, .5, .22, 3000), -11))
    return o
@sound(db=-5)
def paper_tear(): return [lev(room(cut(load(i)), .4, .15), -15) for i in (389806, 416495, 390877)]
@sound(db=-9)
def chisel(): return [lev(x, -20) for x in events(hp(load(256953), 90), n=4, longest=.9, gap=.5)]
@sound(db=-10)
def ink(): x = lp(hp(load(387927, 0, 6), 200), 3200); return [lev(x_, -26) for x_ in events(x, gap=.25, longest=.6, n=5)]       # a wet brush on old paper
@sound(db=-3)
def thud(): return [lev(lp(pitch(h, .62), 700), -11) for h in events(load(400188), n=2, longest=.5)]
@sound(db=-5)
def in_breath(): return lev(fade(hp(cut(load(394732)), 90), .01, .1), -22)
import importlib.util as _u
_s = _u.spec_from_file_location("score", R + "/tools/score.py"); score = _u.module_from_spec(_s); _s.loader.exec_module(score); score.register(sys.modules[__name__])
_s = _u.spec_from_file_location("score2", R + "/tools/score2.py"); _m = _u.module_from_spec(_s); _s.loader.exec_module(_m); _m.register(sys.modules[__name__])
_s = _u.spec_from_file_location("sound_ch1", R + "/tools/sound_ch1.py"); _m = _u.module_from_spec(_s); _s.loader.exec_module(_m); _m.register(sys.modules[__name__])
_s = _u.spec_from_file_location("sound_hunt", R + "/tools/sound_hunt.py"); _m = _u.module_from_spec(_s); _s.loader.exec_module(_m); _m.register(sys.modules[__name__])
_s = _u.spec_from_file_location("sound_maze", R + "/tools/sound_maze.py"); _m = _u.module_from_spec(_s); _s.loader.exec_module(_m); _m.register(sys.modules[__name__])
_s = _u.spec_from_file_location("sound_eyes", R + "/tools/sound_eyes.py"); _m = _u.module_from_spec(_s); _s.loader.exec_module(_m); _m.register(sys.modules[__name__])
_s = _u.spec_from_file_location("sound_ch3", R + "/tools/sound_ch3.py"); _m = _u.module_from_spec(_s); _s.loader.exec_module(_m); _m.register(sys.modules[__name__])
_s = _u.spec_from_file_location("sound_ch4", R + "/tools/sound_ch4.py"); _m = _u.module_from_spec(_s); _s.loader.exec_module(_m); _m.register(sys.modules[__name__])
_s = _u.spec_from_file_location("score4", R + "/tools/score4.py"); _m = _u.module_from_spec(_s); _s.loader.exec_module(_m); _m.register(sys.modules[__name__])
# ---------- write ----------
def make(n):
    try: return _make(n)
    except Exception as e: import traceback; return n, None, traceback.format_exc(limit=-2)
def _make(n):
    global rng; rng = np.random.default_rng(zlib.crc32(n.encode())); kind, g, lp_, f = REG[n]; L = f(); L = L if isinstance(L, list) else [L]; files = []; info = []
    os.makedirs(OUT+kind, exist_ok=True)
    for k, x in enumerate(L):
        x = np.asarray(x, float); x = x - x.mean(-1, keepdims=x.ndim > 1); p = np.abs(x).max()
        if p > .84: x = x*.84/p if kind != 'music' else soft(x, .92)
        fn = f"{kind}/{n}" + (f"_{k}" if len(L) > 1 else ""); q = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(SR), "-ac", str(x.ndim), "-i", "-", "-c:a", "libvorbis", "-q:a", "3" if n[-2:] in ("_a", "_b", "_c") else "5", OUT+fn+".ogg"], input=(x.T if x.ndim > 1 else x).astype("<f4").tobytes(), capture_output=True); assert q.returncode == 0, q.stderr
        files.append(fn); seam = 0 if not lp_ else 20*np.log10(np.abs((x[..., 0]-x[..., -1])).max()+1e-6); info.append((x.shape[-1]/SR, 20*np.log10(np.abs(x).max()+1e-9), 20*np.log10(np.sqrt((x**2).mean())+1e-9), seam))
    return n, dict(files=files, db=g, loop=lp_, kind=kind), info
if __name__ == "__main__":
    want = sys.argv[1:] or list(REG); J = R+"/godot/data/sounds.json"; T = json.load(open(J)) if os.path.exists(J) and sys.argv[1:] else {}
    with Pool(6) as p:
        for n, e, info in p.imap_unordered(make, want):
            if e is None: print('FAILED', n, info); continue
            T[n] = e; print(f"{n:16}", " ".join(f"{d:.1f}s/{a:.0f}/{r:.0f}" + (f"/seam{s:.0f}" if e["loop"] else "") for d, a, r, s in info), flush=True)
    json.dump(dict(sorted(T.items())), open(J, "w"), indent=0); print(len(T), "sounds", sum(len(v["files"]) for v in T.values()), "files")
