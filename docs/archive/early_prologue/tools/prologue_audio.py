"""Composes and synthesises every sound of the prologue from nothing (no samples, no downloads, no licences).
    python tools/prologue_audio.py [name ...]     -> prologue_audio/{music,ambience,sfx}/*.ogg + index.html
Loops are built on circular buffers (events wrap, filters and reverb are circular), so they repeat without a seam.
Needs numpy, scipy and ffmpeg."""
import os, subprocess, sys, zlib, html
from multiprocessing import Pool
import numpy as np
from scipy.signal import lfilter

SR = 44100
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "prologue_audio")
rng = np.random.default_rng(0)
REG = {}                                   # name -> (kind, loop, description, function)

def sound(kind, desc, loop=False, name=None):
    def deco(f):
        REG[name or f.__name__] = (kind, loop, desc, f); return f
    return deco

# ---------- basics ----------
def T(d): return np.arange(int(d * SR)) / SR
def noise(d): return rng.standard_normal(int(d * SR))
def u(a, b): return rng.uniform(a, b)
def note(s): 
    n = {"C":0,"D":2,"E":4,"F":5,"G":7,"A":9,"B":11}[s[0]] + (1 if "#" in s else -1 if "b" in s else 0)
    return 440.0 * 2 ** ((n + 12 * (int(s[-1]) - 4) - 9) / 12)
def shape(x, gain):                        # circular filter: gain(freqs)
    X = np.fft.rfft(x, axis=-1); f = np.fft.rfftfreq(x.shape[-1], 1 / SR)
    return np.fft.irfft(X * gain(np.maximum(f, 1.0)), x.shape[-1], axis=-1)
def band(lo, hi, o=2): return lambda f: 1 / np.sqrt((1 + (lo / f) ** (2 * o)) * (1 + (f / hi) ** (2 * o)))
def low(hi, o=2): return lambda f: 1 / np.sqrt(1 + (f / hi) ** (2 * o))
def high(lo, o=2): return lambda f: 1 / np.sqrt(1 + (lo / f) ** (2 * o))
def peaks(ps, floor=0.02): return lambda f: floor + sum(g * np.exp(-0.5 * ((f - c) / w) ** 2) for c, w, g in ps)
def filt(x, g):                            # non-circular: pad with silence
    y = shape(np.concatenate([x, np.zeros(SR // 4)]), g); return y[:len(x)]
def env(n, a=0.005, r=0.05):
    e = np.ones(n); A = max(1, min(int(a * SR), n)); R = max(1, min(int(r * SR), n))
    e[:A] *= np.linspace(0, 1, A); e[-R:] *= np.linspace(1, 0, R) ** 1.5; return e
def decay(d, tau): return np.exp(-T(d) / tau)
def curve(d, pts):                         # breakpoint curve [(time, value)]
    return np.interp(T(d), *zip(*pts))
def sat(x, k): return np.tanh(x * k) / np.tanh(k)
class Mix:
    def __init__(s, d, ch=1, loop=False): s.n = int(d * SR); s.b = np.zeros((ch, s.n)); s.loop = loop
    def add(s, x, t=0.0, g=1.0, pan=0.0):
        i = int(t * SR)
        if s.loop: idx = (i + np.arange(len(x))) % s.n
        else:
            x = x[:max(0, s.n - i)]; idx = i + np.arange(len(x))
        if s.b.shape[0] == 1: np.add.at(s.b[0], idx, x * g)
        else:
            for c, w in enumerate((np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4))): np.add.at(s.b[c], idx, x * g * w * 1.2)
        return s
def reverb(b, size=1.5, wet=0.25, bright=4000, pre=0.012, loop=False):
    b = np.atleast_2d(b); n = b.shape[1] if loop else b.shape[1] + int(size * SR); out = np.zeros((b.shape[0], n))
    for c in range(b.shape[0]):
        L = min(int(size * 1.3 * SR), n - int(pre * SR) - 1)
        ir = np.zeros(n); ir[int(pre * SR):int(pre * SR) + L] = rng.standard_normal(L) * np.exp(-np.arange(L) / SR * 6.9 / size)
        ir = shape(ir, band(180, bright, 1)); ir /= np.sqrt((ir ** 2).sum())
        x = np.zeros(n); x[:b.shape[1]] = b[c]
        out[c] = x + wet * np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(ir), n)
    return out
def tape(b, wow=0.0025, hiss=0.004, hi=6500, loop_len=None):   # worn VHS: pitch drift, dull top, hiss
    b = np.atleast_2d(b); n = b.shape[1]; d = n / SR; t = np.arange(n)
    dev = sum(a * np.sin(2 * np.pi * max(1, round(f * d)) * t / n + p) / (2 * np.pi * f) for f, a, p in ((0.7, 1, 0), (1.9, .5, 1), (6.3, .35, 2))) * wow * SR
    y = np.stack([np.interp((t + dev) % n, np.arange(n + 1), np.append(c, c[0])) for c in b])
    return shape(sat(y / (np.abs(y).max() + 1e-9), 1.6), low(hi, 2)) * np.abs(b).max() + hiss * shape(rng.standard_normal(b.shape), band(900, 7000, 1)) * np.abs(b).max() * 2

# ---------- instruments ----------
def harm(f, amp, kmax=11000, jitter=0.0):  # additive voice, f = frequency curve, amp(freq)
    if jitter: f = f * (1 + jitter * filt(rng.standard_normal(len(f)), low(18)) * 25)
    ph = 2 * np.pi * np.cumsum(f) / SR; y = np.zeros(len(f)); fm = f.mean()
    for k in range(1, int(min(60, kmax / fm)) + 1): y += amp(k * f) * np.sin(k * ph + k * 0.7) * (k * f < 0.45 * SR)
    return y
KEN = peaks([(950, 260, 1.0), (1750, 380, .85), (3100, 600, .55), (4600, 900, .22)], .05)
def ken(f, d, loud=1.0, sour=0.0):         # ken bau: shell of a double reed, scoops up, late vibrato
    n = int(d * SR); t = np.arange(n) / SR
    fc = f * (1 + sour) * (1 - 0.055 * np.exp(-t / 0.035)) * (1 + 0.011 * np.clip((t - .14) / .25, 0, 1) * np.sin(2 * np.pi * 5.7 * t + u(0, 6)))
    y = harm(fc, KEN, jitter=.0012) + 0.10 * filt(noise(d)[:n], band(1500, 5000))
    return sat(y / 4, 1.5) * env(n, .018, .05) * (0.86 + .14 * np.sin(2 * np.pi * 5.7 * t)) * loud * .55
def drum(f=108, tone=1.0, d=0.55, slap=.5): # trong com, played with the hand
    t = T(d); fc = f * (1 + .75 * np.exp(-t / .018)); ph = 2 * np.pi * np.cumsum(fc) / SR
    y = sum(a * np.sin(ph * r) * np.exp(-t / (tau * tone)) for r, a, tau in ((1, 1, .16), (1.59, .45, .08), (2.14, .28, .055), (2.65, .16, .04)))
    y += slap * filt(noise(d), band(500, 3200)) * np.exp(-t / .009); return y * env(len(t), .001, .05) * .8
def bigdrum(d=1.6): return drum(58, 2.6, d, .25)
def gong(f=430, d=2.6, hard=1.0):          # thanh la, small brass gong
    t = T(d); y = 0
    for r, a, tau in ((1, 1, 1.0), (1.007, .7, .9), (1.483, .6, .6), (1.932, .55, .5), (2.546, .4, .33), (2.63, .35, .3), (3.31, .3, .2), (4.18, .22, .13), (5.43, .16, .08)):
        y = y + a * np.sin(2 * np.pi * f * r * np.cumsum(1 + .012 * np.exp(-t / .08)) / SR + u(0, 6)) * np.exp(-t / (tau * d / 2.6))
    return (y + hard * filt(noise(d), band(2500, 9000)) * np.exp(-t / .006)) * env(len(t), .001, .2) * .3
def coins(d=.12): return sum(np.sin(2 * np.pi * u(4200, 9000) * T(d)) * decay(d, u(.01, .035)) for _ in range(7)) * .06
def pluck(f, d=1.6, bright=.5, damp=.996): # dan nguyet: Karplus-Strong string
    P = SR / f - .5; N = int(P); fr = P - N; n = int(d * SR); x = np.zeros(n)
    x[:N] = lfilter([bright], [1, bright - 1], rng.uniform(-1, 1, N)); a = np.zeros(N + 2); a[0] = 1; a[N] = -damp * (1 - fr); a[N + 1] = -damp * fr
    y = lfilter([1], a, x); return filt(y, high(90)) * env(n, .001, .1) * .9
def pad(f, d, hi=700, det=.004):
    y = sum(harm(np.full(int(d * SR), f * (1 + e)), lambda q: 200 / (q + 100), 3000) for e in (-det, 0.0, det * .8)); return filt(y, low(hi)) * env(len(y), d * .3, d * .35) * .25
A_ = peaks([(850, 130, 1), (1250, 160, .75), (2700, 300, .4), (3500, 400, .2)], .015)
O_ = peaks([(480, 90, 1), (880, 110, .5), (2500, 300, .12)], .01)
E_ = peaks([(430, 80, 1), (2100, 220, .4), (2800, 300, .25)], .01)
M_ = peaks([(180, 160, 1), (900, 150, .05)], .004)
def scream(d, f0, up=1.5):
    n = int(d * SR); f = f0 * curve(d, [(0, .75), (d * .15, up), (d * .55, up * .96), (d, .7)]) * (1 + .02 * np.sin(2 * np.pi * u(6, 9) * T(d)))
    y = harm(f, A_, jitter=.006) + .5 * filt(noise(d)[:n], band(900, 4000)); return sat(y / 1.5, 2.6) * env(n, .04, d * .4) * .6
def syll(f0, vow, d, rough=.002):
    f = f0 * curve(d, [(0, 1), (d * .4, u(.94, 1.12)), (d, u(.85, 1.05))]); y = harm(f, vow, 5000, rough)
    return y * env(len(y), .025, .05)
def babble(d, voices, ch=2, loop=True, hi=2500):  # a crowd with no words
    m = Mix(d, ch, loop)
    for v in range(voices):
        f0 = rng.choice([110, 125, 140, 200, 225, 250]) * u(.92, 1.08); t = u(0, 1.5); p = u(-.9, .9); g = u(.3, 1)
        while t < d - .4:
            for _ in range(rng.integers(3, 11)):
                s = u(.09, .24); m.add(syll(f0, [A_, O_, E_][rng.integers(3)], s), t, g * u(.5, 1), p); t += s + u(0, .05)
                if rng.random() < .35: m.add(filt(noise(.07), band(2500, 6000)) * env(int(.07 * SR), .01, .03), t - .05, g * .12, p)
            t += u(.4, 2.6)
    return shape(m.b, low(hi, 1)) * .3
def murmur(x, g): return x * g / (np.sqrt((x ** 2).mean()) + 1e-9)

# ---------- the wedding tune (original, pentatonic D E G A B, two-beat wedding rhythm) ----------
PH = {"a": [("D5",1),("E5",.5),("D5",.5),("B4",1),("A4",1),("B4",.5),("A4",.5),("G4",1),("E4",1),("G4",1)],
      "b": [("A4",1),("B4",.5),("D5",.5),("E5",1.5),("D5",.5),("B4",.5),("D5",.5),("A4",1),("G4",1),(None,1)],
      "c": [("G5",1.5),("E5",.5),("D5",1),("E5",1),("B4",.5),("D5",.5),("B4",.5),("A4",.5),("G4",1),(None,1)],
      "d": [("E4",1),("G4",.5),("A4",.5),("B4",1),("A4",1),("G4",.5),("E4",.5),("D4",1),("G4",2)]}
FORM = "abadcb"; BEAT = .6; WED = 48 * BEAT
def tune(form=FORM):
    t = 0
    for p in form:
        for nn, b in PH[p]:
            if nn: yield t, nn, b
            t += b
def st_horn(sour=0.0):
    m = Mix(WED, 1, True)
    for t, nn, b in tune(): m.add(ken(note(nn), b * BEAT * .97, u(.85, 1), sour), t * BEAT)
    return m.b
def st_drum():
    m = Mix(WED, 1, True)
    for bar in range(24):
        t = bar * 2 * BEAT
        m.add(drum(104, 1.1), t, 1); m.add(drum(122, .9), t + BEAT, .75)
        if bar % 2: m.add(drum(150, .4, .25, .9), t + BEAT * 1.5, .35)
        if bar % 4 == 3: [m.add(drum(150, .4, .25, .9), t + BEAT * (1 + .25 * i), .3 + .08 * i) for i in (1, 2, 3)]
    return m.b
def st_gong():
    m = Mix(WED, 1, True)
    for bar in range(24):
        m.add(gong(430), bar * 2 * BEAT + u(-.012, .02), .9 if bar % 2 == 0 else .45)      # someone out of step
        for i in range(4): m.add(coins(), (bar * 2 + i * .5) * BEAT, .5 if i % 2 else .8)
    return m.b
sound("music", "Wedding band, drum only. Circles the player", True, "wedding_drum")(lambda: st_drum())
sound("music", "Wedding band, horn only", True, "wedding_horn")(lambda: st_horn())
sound("music", "Wedding band, small gong and coin clappers", True, "wedding_gong")(lambda: st_gong())
@sound("music", "The whole band far away, heard through walls", True)
def wedding_far():
    x = .7 * st_drum() + .5 * st_horn(.004) + .35 * st_gong(); x = np.vstack([x, x])
    return tape(reverb(shape(x, band(120, 1100, 1)), 2.8, 1.1, 1600, .05, True), .004)
@sound("music", "Dorm and school by day: lazy moon lute, a little silly", True)
def day_theme():
    b = 60 / 92; bars = 16; m = Mix(bars * 4 * b, 2, True)
    ch = [("G2","D3","B3"),("E2","B2","G3"),("A2","E3","C4"),("D2","A2","F#3")] * 4
    for i, (r, f5, th) in enumerate(ch):
        t = i * 4 * b
        m.add(pluck(note(r), 1.4, .25, .993), t, .9); m.add(pluck(note(f5), 1.2, .25, .993), t + 2 * b, .7)
        for k in (1, 3): m.add(pluck(note(th), .35, .4, .985), t + k * b, .4, .3)
        m.add(drum(170, .35, .2, .8), t + 1.5 * b, .14, -.3); m.add(drum(170, .35, .2, .8), t + 3 * b, .18, -.3); m.add(coins(), t + 3.5 * b, .5, .5)
    mel = [("D5",1),("B4",.5),("D5",.5),("E5",1),("D5",1),("B4",1.5),("A4",.5),("G4",1),(None,1),("A4",1),("B4",.5),("A4",.5),("E4",1),("G4",1),("A4",3),(None,1)]
    m2 = [("G5",.5),("E5",.5),("D5",1),("B4",1),("D5",1),("E5",.5),("D5",.5),("B4",1),("G4",1),(None,1),("A4",.5),("C5",.5),("A4",1),("E4",1),("F#4",1),("G4",3),(None,1)]
    t = 0
    for part in (mel, m2, mel, m2):
        for nn, k in part:
            if nn:
                m.add(pluck(note(nn), 1.3, .7), (t + u(0, .03)) * b, .62, .1)
                if k >= 1 and rng.random() < .4: m.add(pluck(note(nn), .5, .7), (t + .5) * b, .3, .1)   # the lute's repeated note
            t += k
    return tape(reverb(m.b, .7, .22, 5000, loop=True), .0015, .002, 9000)
@sound("music", "Letter, evening dorm: low drone, one string that never resolves", True)
def unease():
    d = 64; m = Mix(d, 2, True)
    for i, r in enumerate(["D2","D2","Eb2","D2"]):
        m.add(pad(note(r), 24, 420), i * 16, .55, -.3); m.add(pad(note(r) * 1.5, 22, 380, .007), i * 16 + 3, .3, .4)
    for t, nn in ((4,"D4"),(9.5,"Eb4"),(20,"A4"),(27,"G#4"),(38,"D4"),(41,"Eb4"),(52,"D5"),(57.5,"G#4")): m.add(pluck(note(nn), 3.5, .35, .998), t, .35, u(-.6, .6))
    for t in (15, 47): m.add(bigdrum(), t, .5)
    return tape(reverb(m.b, 3.5, .8, 2500, .03, True), .004)
@sound("music", "Nightmare bed: breathing dark, reversed gongs, rising beating tones", True)
def nightmare_bed():
    d = 48; m = Mix(d, 2, True)
    for i in range(4): m.add(pad(36.7 * (1 + .03 * (i % 2)), 18, 260, .012), i * 12, .9, 0)
    for i, f in enumerate((587, 622, 554, 659)): m.add(harm(np.full(int(9 * SR), float(f)), lambda q: 100 / q, 2500) * env(9 * SR, 4, 4) * (1 + .5 * np.sin(2 * np.pi * (3 + i) * T(9))), i * 12 + 2, .05, (-1) ** i * .8)
    for t in (5, 16, 29, 41): m.add(gong(190, 5)[::-1] * env(5 * SR, .1, .02), t, .8, u(-.7, .7))
    for i in range(48): m.add(drum(46, 1.4, .5, 0), i, .5); m.add(drum(42, 1.2, .5, 0), i + .28, .32)
    return tape(reverb(m.b, 4, .7, 2200, .03, True), .007, .008, 5000)
@sound("music", "Intro film score, 60 s: engine, band builds, dead stop at 0:46, title gong at 0:52")
def intro_film():
    m = Mix(60, 2); eng = engine(16, 27, 2)
    m.b[:, :16 * SR] += eng * curve(16, [(0, 0), (2, .5), (8, .4), (16, 0)])
    for i, r in enumerate(["D2","D2","Bb1","D2","Eb2","D2"]): m.add(pad(note(r), 11, 500), i * 7 + 2, .5 + .05 * i, (-1) ** i * .3)
    for t in range(6, 25, 2): m.add(drum(104, 1.2), t, .25 + .02 * t); m.add(drum(122, 1), t + 1, .15 + .015 * t)
    for t, nn in ((12,"D4"),(13.5,"E4"),(15,"G4"),(16,"A4"),(18,"B4"),(19.5,"A4"),(21,"G4"),(22,"E4"),(23,"D4")): m.add(pluck(note(nn), 2.5, .5, .998), t, .5, .25)
    for t in np.arange(25, 46, .5):
        k = (t - 25) / 21; m.add(drum(104 if t % 1 == 0 else 128, 1.1), t, .6 + .35 * k, -.15)
        if t >= 32: m.add(coins(), t + .25, .7, .5)
    for t in range(25, 46, 2): m.add(gong(430), t, .4 + .02 * (t - 25), .35)
    for t in np.arange(39, 46, 1): m.add(bigdrum(), t, .7)
    b = .5
    for t, nn, k in tune("ad"): m.add(ken(note(nn), k * b * .97, .32), 32 - 8 + t * b, .5, -.5)        # far, from 0:24
    for t, nn, k in tune("ab"): 
        if t * b < 14: m.add(ken(note(nn), k * b * .97), 32 + t * b, .5 + .03 * t * b, .1)
    for t, nn, k in tune("cb"):
        if t * b < 6.9: m.add(ken(note(nn), k * b * .97), 40 - 1 + t * b, .5, 0) if t * b > 0 else None; m.add(ken(note(nn) * 1.059, k * b * .97, .8), 39 + t * b, .32, .6)   # second horn, a semitone wrong
    x = reverb(m.b, 1.6, .3)[:, :60 * SR]
    x[:, 46 * SR:] *= np.maximum(0, 1 - np.arange(14 * SR) / (.05 * SR))             # tape is cut
    q = Mix(60, 2); q.add(filt(noise(6), band(1500, 6000)) * .010, 46)
    for _ in range(26): q.add(filt(noise(.03), high(3000)) * decay(.03, .003), u(46.3, 51.6), u(.02, .07), u(-.5, .5))   # incense burning
    q.add(gong(98, 7.8, .2), 52, 1.5); q.add(bigdrum(2.5), 52, 1.3); q.add(pad(36.7, 7.8, 300), 52, .5)
    y = tape(x + reverb(q.b, 3.5, .5)[:, :60 * SR], .002, .0015, 8500); y[:, -2 * SR:] *= np.linspace(1, 0, 2 * SR); return y

# ---------- ambience (stereo loops) ----------
def engine(d, fire, ch=2, rough=1.0):      # diesel: firing pulses through a tin body
    n = int(d * SR); k = round(fire * d); f = k / d; t = np.arange(n) / SR; ph = (f * t) % 1
    pulses = np.exp(-ph * 9) * (1 + .22 * np.sin(2 * np.pi * round(f / 6 * d) / d * t) + .1 * np.sin(2 * np.pi * round(f / 3 * d) / d * t))
    x = pulses * (1 + rough * .5 * shape(rng.standard_normal(n), low(300)) * 6)
    y = shape(x - x.mean(), peaks([(55, 25, 1), (118, 30, .8), (240, 60, .5), (520, 120, .25), (1300, 400, .08)], .01))
    r = shape(rng.standard_normal((ch, n)), band(80, 500, 1)) * .5; return np.stack([y] * ch) / (y.std() * 5) + r * .12
def loopnoise(d, g, ch=2): x = shape(rng.standard_normal((ch, int(d * SR))), g); return x / x.std()
def slow(d, lo, hi, k=3): 
    t = T(d) / d; y = sum(np.sin(2 * np.pi * i * t + u(0, 6)) / i for i in range(1, k + 1)); y = (y - y.min()) / (y.max() - y.min()); return lo + (hi - lo) * y
def motorbike(d=6, f0=70):
    f = f0 * curve(d, [(0, 1), (d * .45, 1.25), (d * .55, 1.02), (d, .8)]); y = harm(f, lambda q: 150 / (q + 60), 3500, .004); return filt(y, band(80, 1500, 1)) * curve(d, [(0, 0), (d * .5, 1), (d, 0)]) ** 2 * .3
def beep(d=.35, f=410): return (harm(np.full(int(d * SR), float(f)), peaks([(1200, 500, 1), (2400, 500, .5)], .1), 6000) + harm(np.full(int(d * SR), f * 1.26), peaks([(1200, 500, .8)], .1), 6000)) * env(int(d * SR), .01, .06) * .25
def bird(): 
    d = u(.08, .16); f = u(2600, 4200); return np.sin(2 * np.pi * np.cumsum(f * curve(d, [(0, 1), (d / 2, u(1.1, 1.4)), (d, .9)])) / SR) * env(int(d * SR), .01, .05)
def cicada(d, f=4700): return loopnoise(d, peaks([(f, 260, 1), (f * 1.35, 400, .4)], 0)) * (.6 + .4 * np.sin(2 * np.pi * round(94 * d) / d * T(d))) * slow(d, .1, 1)
def crickets(m, d, g=.12):
    for c in range(4):
        f = u(3900, 5000); p = u(-.9, .9); t = u(0, 1); per = u(.55, .9)
        while t < d:
            for i in range(3): m.add(np.sin(2 * np.pi * f * T(.028)) * env(int(.028 * SR), .008, .012), t + i * .045, g * u(.6, 1), p)
            t += per * u(.97, 1.03)
def drip(): 
    d = .12; return np.sin(2 * np.pi * np.cumsum(curve(d, [(0, u(900, 1300)), (.03, 700), (d, u(1500, 2100))])) / SR) * decay(d, .025) * .6
def fanhum(d): return (loopnoise(d, band(150, 1400, 1)) * .10 * (1 + .35 * np.sin(2 * np.pi * round(11 * d) / d * T(d))) + .05 * sum(np.sin(2 * np.pi * 100 * k * T(d)) / k for k in (1, 2, 3)))
@sound("ambience", "Dorm room, morning: fan, motorbikes below, birds, voices in the corridor", True)
def dorm_morning():
    d = 40; m = Mix(d, 2, True); m.b += fanhum(d) + loopnoise(d, low(260, 1)) * .05 + murmur(babble(d, 4, hi=700), .012)
    for t, g in ((3, .5), (14, .35), (22, .6), (33, .3)): m.add(motorbike(u(5, 8), u(60, 95)), t, g, u(-.8, .8))
    for t in (9, 9.5, 26): m.add(beep(.22, u(380, 450)), t, .10, .6)
    for _ in range(26): m.add(bird(), u(0, d), u(.02, .07), u(-1, 1))
    return m.b
@sound("ambience", "Dorm room, night: crickets, a tired fluorescent tube, dripping tap", True)
def dorm_night():
    d = 40; m = Mix(d, 2, True); crickets(m, d); m.b += tube(d) * .10 + loopnoise(d, low(180, 1)) * .05
    for t in np.arange(2, d, 3.1): m.add(drip(), t + u(0, .2), .10, .7)
    m.add(motorbike(8, 62), 17, .18, -.8); return reverb(m.b, .8, .2, loop=True)
def tube(d): return sum(np.sin(2 * np.pi * 100 * k * T(d) + k) / k ** .6 for k in range(1, 18)) * .2
@sound("ambience", "Wash area and stairs: running water, echoing voices, buckets", True)
def corridor():
    d = 32; m = Mix(d, 2, True); m.b += loopnoise(d, band(900, 6000, 1)) * .05 * slow(d, .3, 1) + murmur(babble(d, 7, hi=1500), .035)
    for _ in range(30): m.add(drip(), u(0, d), u(.05, .2), u(-1, 1))
    for t in (7, 21): m.add(metal(230, .7), t, .22, u(-.6, .6))
    return reverb(m.b, 1.8, .8, 3000, loop=True)
@sound("ambience", "School yard and tea stall: cicadas, students talking, bicycle bell", True)
def schoolyard():
    d = 44; m = Mix(d, 2, True); m.b += cicada(d) * .07 + cicada(d, 5300)[::-1] * .04 + murmur(babble(d, 12), .05) + loopnoise(d, low(300, 1)) * .04
    for t in (11, 30): [m.add(bell(), t + i * .14, .10, .5) for i in range(2)]
    for t in (5, 18, 25, 39): m.add(clink(), t, .15, -.4)
    for _ in range(20): m.add(bird(), u(0, d), u(.02, .06), u(-1, 1))
    return m.b
@sound("ambience", "Classroom: projector fan, chairs, a few whispers, far cicadas", True)
def classroom():
    d = 36; m = Mix(d, 2, True); m.b += loopnoise(d, band(200, 2600, 1)) * .06 + .03 * np.sin(2 * np.pi * 100 * T(d)) + shape(cicada(d), low(3500)) * .03 + murmur(babble(d, 3, hi=1200), .010)
    for t in (6, 15, 27): m.add(creak(.35, 40, 80), t, .10, u(-.8, .8))
    for t in (11, 31): m.add(paper(.5), t, .10, u(-.8, .8))
    return reverb(m.b, .9, .35, loop=True)
@sound("ambience", "Bus station: idling engines, horns, sellers and crowd", True)
def bus_station():
    d = 44; m = Mix(d, 2, True); m.b += engine(d, 26) * .16 + engine(d, 31)[::-1] * .08 + murmur(babble(d, 20), .075) + loopnoise(d, low(400, 1)) * .04
    for t, f in ((4, 330), (4.6, 330), (17, 290), (29, 370), (36, 310)): m.add(beep(u(.25, .8), f), t, .2, u(-.9, .9))
    for t in (10, 24, 38): m.add(motorbike(6, u(65, 90)), t, .35, u(-.8, .8))
    return m.b
@sound("ambience", "Bus interior, driving: engine, rattling windows, road", True)
def bus_drive():
    d = 40; m = Mix(d, 2, True); m.b += engine(d, 42) * .30 + loopnoise(d, band(60, 700, 1)) * .10 * slow(d, .6, 1)
    for _ in range(110): m.add(filt(noise(.05), band(1800, 5200)) * decay(.05, .008), u(0, d), u(.02, .08), u(-1, 1))
    for _ in range(12): m.add(drum(60, .5, .3, .2), u(0, d), u(.1, .25))
    return m.b
@sound("ambience", "Bus interior, engine idling before it leaves", True)
def bus_idle():
    d = 24; return engine(d, 24) * .28 + murmur(babble(d, 4, hi=900), .02) + loopnoise(d, low(300, 1)) * .04
@sound("ambience", "Village lane in the dream: hollow wind, wet dripping dark", True)
def lane_night():
    d = 40; m = Mix(d, 2, True); w = np.stack([loopnoise(d, peaks([(f, 60, 1), (f * 2.1, 120, .3)], .01))[i] * slow(d, .1, 1, 5) for i, f in enumerate((310, 370))]); m.b += w * .09 + loopnoise(d, low(160, 1)) * .08
    for _ in range(24): m.add(drip(), u(0, d), u(.02, .10), u(-1, 1))
    return reverb(m.b, 2.4, .5, 2500, loop=True)

# ---------- effects ----------
def metal(f=400, d=.6): return sum(np.sin(2 * np.pi * f * r * T(d) + u(0, 6)) * decay(d, tau) * a for r, a, tau in ((1, 1, .15), (2.76, .7, .1), (5.4, .5, .06), (8.9, .3, .03), (3.9, .4, .08))) * .3 + filt(noise(d), high(2000)) * decay(d, .004) * .4
def bell(): return sum(np.sin(2 * np.pi * f * T(.7)) * decay(.7, .16) * a for f, a in ((2350, 1), (2372, .8), (6100, .3))) * .3
def clink(): return sum(np.sin(2 * np.pi * f * u(.97, 1.03) * T(.3)) * decay(.3, tau) for f, tau in ((2900, .05), (4700, .035), (7300, .02))) * .25
def wood(f=180, d=.35): return sum(a * np.sin(2 * np.pi * f * r * T(d)) * decay(d, tau) for r, a, tau in ((1, 1, .05), (2.3, .6, .03), (3.9, .4, .018), (5.8, .25, .01))) * .5 + filt(noise(d), band(300, 2500)) * decay(d, .008) * .5
def creak(d=1.2, f1=30, f2=95):            # stick-slip pulses through a wooden body
    r = curve(d, [(0, f1), (d * .6, f2), (d, f1 * 1.3)]) * (1 + .10 * filt(noise(d), low(9)) * 45); ph = np.cumsum(np.abs(r)) / SR; p = np.diff(np.floor(ph), prepend=0) * rng.uniform(.5, 1, len(r))
    return sat(filt(p, peaks([(480, 50, 1), (910, 70, .9), (1650, 120, .6), (2700, 200, .3)], 0)) * 30, 1.2) * env(len(p), .05, .15) * .6
def paper(d=.6, g=60):
    n = int(d * SR); e = np.zeros(n)
    for _ in range(int(g * d)): i = rng.integers(0, max(1, n - 900)); L = rng.integers(80, 900); e[i:i + L] += np.exp(-np.arange(L) / (L / 4)) * u(.1, 1)
    return filt(noise(d)[:n] * e, band(1500, 9000, 1)) * env(n, .02, .1) * .35
def switch(): return np.concatenate([metal(1900, .04) * .8, np.zeros(int(.015 * SR)), metal(2600, .06) * .5])
def step(kind):
    lo, hi, tau, th = {"concrete": (300, 2600, .014, .25), "tile": (700, 4800, .010, .15), "wet_dirt": (120, 1500, .035, .5)}[kind]; d = .32; m = Mix(d)
    for t, g in ((0, 1), (u(.07, .1), .55)):
        m.add(filt(noise(.2), band(lo * u(.9, 1.1), hi * u(.85, 1.15))) * decay(.2, tau) + th * drum(85, .3, .2, 0), t, g)
        if kind == "wet_dirt": m.add(filt(noise(.12), band(1500, 5000)) * env(int(.12 * SR), .05, .06), t + .03, .12 * g)
    return m.b
for _k, _d in (("concrete", "Footstep, concrete"), ("tile", "Footstep, cement tile"), ("wet_dirt", "Footstep, wet village lane")):
    for _i in range(4): sound("sfx", f"{_d} {_i + 1}", False, f"step_{_k}_{_i}")(lambda k=_k: step(k))
def sq(f, d): t = T(d); return np.sign(np.sin(2 * np.pi * f * t)) * env(len(t), .002, .01) * .3
def phone(seq, b):                         # tiny speaker
    m = Mix(sum(k for _, k in seq) * b + .05); t = 0
    for nn, k in seq:
        if nn: m.add(sq(note(nn), k * b * .85), t)
        t += k * b
    return filt(m.b[0], band(900, 5000, 2))
sound("sfx", "Phone alarm that wakes him (repeats)", True, "phone_alarm")(lambda: phone([("E6",1),("G6",1),("A6",1),("E6",1),("B6",2),(None,2)] * 2 + [(None, 2)], .11))
sound("sfx", "Phone ringtone, Hai calling (repeats)", True, "phone_ring")(lambda: phone([("D6",1),("E6",1),("G6",2),("B6",1),("A6",1),("G6",2),("E6",1),("G6",1),("A6",3),(None,7)], .13))
sound("sfx", "Phone message", name="phone_message")(lambda: phone([("B6",1),("E7",2)], .09))
sound("sfx", "Phone key", name="phone_key")(lambda: phone([("C7",1)], .05))
sound("sfx", "Phone battery low", name="phone_battery_low")(lambda: phone([("A6",1),("F6",1),("D6",2)], .11))
sound("sfx", "Call not answered: ringing tone (repeats)", True, "phone_no_answer")(lambda: filt(np.concatenate([(np.sin(2 * np.pi * 425 * T(1))) * env(SR, .01, .02) * .4, np.zeros(4 * SR)]), band(300, 3400)))
sound("sfx", "Snake game: eat", name="snake_eat")(lambda: phone([("G6",1),("C7",1)], .05))
sound("sfx", "Snake game: over", name="snake_over")(lambda: phone([("E6",1),("C6",1),("A5",3)], .12))
@sound("sfx", "Fan starts and spins up")
def fan_start(): d = 4; f = curve(d, [(0, 1), (3, 11), (4, 11)]); return np.concatenate([switch(), filt(noise(d), band(200, 1500, 1)) * .5 * curve(d, [(0, 0), (3, 1), (4, 1)]) * (1 + .5 * np.sin(2 * np.pi * np.cumsum(f) / SR)) + .1 * np.sin(2 * np.pi * 100 * T(d)) * curve(d, [(0, .3), (3, 1), (4, 1)])]) * np.append(np.ones(len(switch())), env(int(d * SR), .01, .6))
@sound("sfx", "Fan blade ticks when spun by hand")
def fan_blade():
    m = Mix(2.2); t = 0; g = .05
    while t < 2: m.add(wood(900, .05), t, .7 * (1 - t / 2.4)); t += g; g *= 1.13
    return m.b
sound("sfx", "Screwdriver turn", name="screw_turn")(lambda: creak(.5, 60, 130) * .7 + np.pad(metal(3100, .1) * .2, (0, int(.5 * SR) - int(.1 * SR))))
sound("sfx", "Bending steel wire", name="wire_bend")(lambda: filt(creak(.45, 90, 220), high(1200)) * 1.5)
sound("sfx", "Plug into the socket", name="plug_in")(lambda: np.concatenate([wood(700, .06), wood(420, .15)]))
@sound("sfx", "Power trips: pop, everything winds down")
def power_trip(): d = 1.8; m = Mix(d); m.add(filt(noise(.08), high(800)) * decay(.08, .01), 0, 1); m.add(metal(700, .3), .02, .5); m.add(harm(curve(1.6, [(0, 100), (1.6, 18)]), lambda q: 60 / q, 2000) * curve(1.6, [(0, 1), (1.6, 0)]), .05, .35); return m.b
@sound("sfx", "Fluorescent tube flickers and catches")
def tube_flicker():
    m = Mix(2.4); 
    for t, k in ((0, .06), (.35, .09), (.52, .05), (.95, .2)): m.add(tube(k) * env(int(k * SR), .002, .01), t, .8); m.add(metal(5200, .08), t, .5)
    m.add(tube(1.1) * env(int(1.1 * SR), .02, .5), 1.3, .5); m.add(metal(5200, .08), 1.3, .5); return m.b
sound("sfx", "Fluorescent tube goes off by itself", name="tube_off")(lambda: np.concatenate([tube(.12) * .6, metal(4800, .25) * .8]))
@sound("sfx", "Tap: air in the pipe, a cough, then water")
def tap_open():
    m = Mix(4); m.add(creak(.4, 50, 120), 0, .5)
    for t in (.6, .85, 1.0, 1.35): m.add(filt(noise(.15), band(200, 1200)) * env(int(.15 * SR), .02, .08), t, .8)
    w = filt(noise(2.4), band(700, 6500, 1)) * env(int(2.4 * SR), .15, .8); m.add(w, 1.6, .45)
    for _ in range(50): m.add(drip(), u(1.7, 3.6), u(.05, .25))
    return m.b
@sound("sfx", "Washing his face")
def splash():
    m = Mix(1.2)
    for t in (0, .42): m.add(filt(noise(.5), band(500, 5000, 1)) * env(int(.5 * SR), .04, .4), t, .5); [m.add(drip(), t + u(.05, .5), u(.1, .35)) for _ in range(16)]
    return m.b
@sound("sfx", "Noodle pot on the immersion coil (repeats)", True)
def boil():
    m = Mix(6, 1, True); m.b += loopnoise(6, band(300, 2500, 1), 1) * .03
    for _ in range(260): f = u(250, 900); m.add(np.sin(2 * np.pi * np.cumsum(f * curve(.05, [(0, 1), (.05, 1.7)])) / SR) * env(int(.05 * SR), .005, .03), u(0, 6), u(.05, .3))
    return m.b
sound("sfx", "Tin trunk opens", name="trunk_open")(lambda: np.concatenate([metal(900, .12), metal(620, .1), filt(creak(.7, 45, 110), high(700)) * 1.4, metal(260, .7) * 1.2]))
sound("sfx", "Tin trunk shuts", name="trunk_close")(lambda: metal(210, .8) + np.pad(wood(120, .4), (0, int(.8 * SR) - int(.4 * SR))))
sound("sfx", "Pick up an object", name="pick_up")(lambda: paper(.16, 40) * .6 + np.pad(wood(500, .06) * .3, (0, int(.16 * SR) - int(.06 * SR))))
sound("sfx", "Put down an object", name="put_down")(lambda: wood(230, .22))
sound("sfx", "Cloth: dressing, folding the blanket", name="cloth")(lambda: filt(noise(.7), band(300, 2600, 1)) * np.abs(filt(noise(.7), low(7))) * 25 * env(int(.7 * SR), .05, .2) * .3)
@sound("sfx", "Bag zip")
def zip_bag(): d = .65; ph = np.cumsum(curve(d, [(0, 60), (.5, 210), (d, 150)])) / SR; return filt(noise(d) * np.exp(-(ph % 1) * 5), band(1500, 8000, 1)) * env(int(d * SR), .03, .05) * .6
sound("sfx", "Envelope torn open", name="envelope_open")(lambda: np.concatenate([paper(.25, 40), filt(noise(.45), band(1800, 9000, 1)) * (.4 + .6 * np.abs(np.sin(np.cumsum(curve(.45, [(0, 200), (.45, 420)])) / SR * np.pi))) * env(int(.45 * SR), .03, .05) * .4, paper(.4, 40)]))
sound("sfx", "Letter unfolds", name="letter_unfold")(lambda: paper(.8, 55))
sound("sfx", "Newspaper unfolds", name="newspaper")(lambda: filt(paper(1.3, 70), band(500, 5500, 1)) * 1.5)
sound("sfx", "Notebook page", name="page")(lambda: paper(.35, 80))
@sound("sfx", "Broom strokes")
def sweep():
    m = Mix(1.7)
    for t in (0, .8): m.add(filt(noise(.6), band(900, 6500, 1)) * env(int(.6 * SR), .2, .3), t, .4)
    return m.b
@sound("sfx", "Chalk writes a character on the board")
def chalk():
    m = Mix(2.2); t = 0
    for _ in range(7): d = u(.12, .25); m.add(wood(1300, .04), t, .6); m.add(filt(noise(d), band(2200, 7000, 1)) * env(int(d * SR), .01, .04) * (1 + .5 * np.sin(2 * np.pi * 60 * T(d))), t + .01, .22); t += d + u(.05, .1)
    return m.b
sound("sfx", "Projector slide", name="projector_slide")(lambda: np.concatenate([switch(), filt(noise(.25), band(500, 3000)) * env(int(.25 * SR), .03, .1) * .2, wood(320, .2)]))
sound("sfx", "Tea glass put down", name="tea_glass")(lambda: clink() * 1.5 + np.pad(wood(260, .15), (0, int(.3 * SR) - int(.15 * SR))) * .5)
sound("sfx", "School drum, class begins", name="school_drum")(lambda: reverb(Mix(3.2).add(bigdrum(), 0).add(bigdrum(), .8).add(bigdrum(), 1.6, 1.1).b, 1.8, .4, 2500))
sound("sfx", "Money and ticket", name="ticket")(lambda: np.concatenate([paper(.3, 60), wood(300, .1), filt(noise(.12), band(1500, 7000)) * env(int(.12 * SR), .01, .02) * .4]))
sound("sfx", "Bus door", name="bus_door")(lambda: np.concatenate([filt(creak(.7, 40, 120), high(500)) * 1.3, metal(170, .9) * 1.4]))
@sound("sfx", "Bus engine starts")
def bus_start():
    m = Mix(5)
    for i in range(9): m.add(filt(noise(.12), band(150, 1200)) * env(int(.12 * SR), .02, .06), i * .14, .6)
    e = engine(3.6, 25, 1)[0] * curve(3.6, [(0, .3), (.3, 1.2), (1, .8), (3.6, .8)]); m.add(e * env(len(e), .05, 1), 1.35, .8); return m.b
def bushorn(d): return harm(np.full(int(d * SR), 311.), peaks([(900, 500, 1), (2100, 600, .5)], .15), 6000) + harm(np.full(int(d * SR), 392.), peaks([(900, 500, .8)], .1), 6000)
sound("sfx", "Bus horn", name="bus_horn")(lambda: sat(bushorn(.9) / 5, 1.5) * env(int(.9 * SR), .02, .08))
@sound("sfx", "The bus horn holds, sours, and becomes the wedding horn (into the film)")
def horn_morph():
    d = 6; h = sat(bushorn(d) / 5, 1.5) * .5 * curve(d, [(0, 1), (2, 1), (4.2, 0), (d, 0)]) * env(int(d * SR), .02, .05)
    f = curve(d, [(0, 311), (2, 311), (3.6, 293.7), (4.4, 587.3), (d, 587.3)]) * (1 + .013 * curve(d, [(0, 0), (3, 0), (4.5, 1), (d, 1)]) * np.sin(2 * np.pi * 5.7 * T(d)))
    k = sat(harm(f, KEN, jitter=.0012) / 4, 1.5) * .55 * curve(d, [(0, 0), (1.5, 0), (4, 1), (d, 1)]) * env(int(d * SR), .01, .03)
    return tape(reverb(h + k, 2, .35)[:, :int(d * SR)], .004)
def cluck(): d = u(.07, .16); f = u(420, 620); return harm(f * curve(d, [(0, .8), (d * .3, 1.25), (d, .7)]), peaks([(1000, 250, 1), (2300, 500, .6)], .05), 6000, .004) * env(int(d * SR), .008, .04) * .5
@sound("sfx", "Caged chickens, content (repeats until they go silent)", True)
def chickens():
    m = Mix(14, 2, True)
    for _ in range(11):
        t = u(0, 14); p = u(-.6, .6)
        for i in range(rng.integers(2, 6)): m.add(cluck(), t, u(.3, .9), p); t += u(.15, .4)
    for _ in range(14): m.add(filt(noise(.2), band(600, 3500)) * env(int(.2 * SR), .06, .1), u(0, 14), u(.03, .1), u(-.6, .6))
    return m.b
@sound("sfx", "A passenger hums the wedding tune, mouth closed")
def hum():
    m = Mix(11); b = .8
    for t, nn, k in tune("a"): 
        d = k * b * 1.02; f = note(nn) / 4 * (1 - .05 * np.exp(-T(d) / .06)) * (1 + .008 * np.sin(2 * np.pi * 4.8 * T(d))); m.add(harm(f, M_, 1500, .003) * env(len(f), .06, .1), t * b + .2, .6)
    m.add(filt(noise(6.6), band(200, 900, 1)) * .02, .2); return reverb(m.b, .5, .2, 1500)
sound("sfx", "A wooden door slams", name="door_slam")(lambda: reverb(Mix(.7).add(wood(95, .6), 0, 1.2).add(drum(62, .8, .5, .6), 0, 1.1).add(wood(300, .2), .06, .4).b, 1.2, .35, 2500))
sound("sfx", "A wooden door creaks", name="door_creak")(lambda: creak(2.0, 22, 85))
sound("sfx", "A sandal dropped by a running villager", name="sandal_drop")(lambda: np.concatenate([wood(210, .12) * .8, wood(260, .12) * .4]))
@sound("sfx", "A bowl breaks")
def bowl_break():
    m = Mix(1.3); m.add(filt(noise(.1), high(1200)) * decay(.1, .012), 0, 1)
    for i in range(34): f = u(1800, 8000); d = u(.05, .2); m.add(np.sin(2 * np.pi * f * T(d)) * decay(d, d / 4), abs(rng.normal(0, .22)) * (i > 6), u(.08, .35))
    return m.b
for _i in range(3):
    @sound("sfx", f"One villager screams, running past {_i + 1}", False, f"scream_{_i}")
    def _s(i=_i): return tape(reverb(filt(scream((1.3, 1.7, 1.0)[i], (520, 410, 330)[i], (1.6, 1.45, 1.7)[i]), band(300, 4200, 1)), 1.8, .5, 3000), .006, .006, 5000)
@sound("sfx", "A village screaming and running, no words (repeats)", True)
def crowd_panic():
    d = 18; m = Mix(d, 2, True)
    for _ in range(24): m.add(scream(u(.6, 1.9), u(260, 620), u(1.2, 1.7)), u(0, d), u(.08, .4), u(-1, 1))
    for _ in range(170): m.add(step("wet_dirt")[0], u(0, d), u(.05, .3), u(-1, 1))
    m.b += murmur(babble(d, 14), .05); return tape(reverb(shape(m.b, band(200, 3000, 1)), 2.4, .7, 2500, loop=True), .008, .008, 4500)
@sound("sfx", "Whisper at the ear, five breaths (caption: Dung co quay dau lai)")
def whisper():
    m = Mix(1.9); t = .1
    for v, d in ((820, .24), (560, .18), (1100, .28), (900, .24), (1250, .4)): m.add(filt(noise(d), peaks([(v, 160, 1), (v * 2.1, 260, .8), (5200, 1200, .5)], .01)) * env(int(d * SR), .04, .1), t, 1); t += d + .04
    return m.b
@sound("sfx", "Two yellow eyes open: a bowed scrape and a sub drop")
def eyes():
    d = 3; m = Mix(d, 2); m.add(harm(curve(d, [(0, 46), (.4, 40), (d, 30)]), lambda q: 60 / q, 300) * env(int(d * SR), .3, 1.5), 0, 1.0)
    for f, p in ((1244, -.7), (1318, .7), (1397, 0)): m.add(harm(f * curve(d, [(0, .97), (d, 1.03)]), lambda q: 900 / q, 7000, .006) * env(int(d * SR), 1.6, .15), 0, .13, p)
    return reverb(m.b, 2.5, .4)
@sound("sfx", "Claws: three scratches together, one apart")
def scratch():
    m = Mix(1.6)
    for t, g in ((0, 1), (.03, .8), (.055, .8), (.75, .6)): d = u(.45, .55) if t < .7 else .32; ph = np.cumsum(curve(d, [(0, 150), (d, 60)])) / SR; m.add(filt(noise(d) * (.3 + np.exp(-(ph % 1) * 6)), band(1400, 6000, 1)) * env(int(d * SR), .02, .15), t, .5 * g)
    return m.b
sound("sfx", "One drumbeat, very far away", name="far_drum")(lambda: reverb(filt(np.pad(drum(100, 1.2), (0, SR)), low(320)), 3.2, 1.3, 700, .06))
sound("sfx", "He wakes: sharp breath in, breath out", name="gasp")(lambda: np.concatenate([filt(noise(.45), peaks([(1300, 300, 1), (2700, 500, .7), (5000, 1500, .3)], 0)) * curve(.45, [(0, 0), (.33, 1), (.45, 0)]), np.zeros(int(.12 * SR)), filt(noise(.8), peaks([(750, 250, 1), (1500, 400, .5)], 0)) * env(int(.8 * SR), .08, .6) * .6]))
sound("sfx", "The cat in the print has moved (nearly nothing)", name="print_blink")(lambda: filt(np.concatenate([tube(.05), np.zeros(int(.4 * SR)), wood(140, .3) * .4]), low(1500)))
sound("sfx", "Task written in the notebook", name="ui_task")(lambda: filt(noise(.35), band(2500, 7500, 1)) * np.abs(np.sin(2 * np.pi * 9 * T(.35))) * env(int(.35 * SR), .01, .08) * .3)
sound("sfx", "Task crossed out", name="ui_task_done")(lambda: np.concatenate([filt(noise(.16), band(2500, 7500, 1)) * env(int(.16 * SR), .01, .04) * .4, pluck(note("D5"), .5, .6) * .5]))
sound("sfx", "Menu move", name="ui_move")(lambda: wood(620, .07) * .6)
sound("sfx", "Menu choose", name="ui_select")(lambda: Mix(.5).add(pluck(note("G4"), .4, .6)).add(wood(500, .06), 0, .4).b)

# ---------- render ----------
PEAK = {"music": .84, "ambience": .7, "sfx": .84}; RMS = {"music": -20., "ambience": -27., "sfx": -17.}
def render(name):
    global rng
    rng = np.random.default_rng(zlib.crc32(name.encode())); kind, loop, _, f = REG[name]
    x = np.atleast_2d(np.asarray(f(), float))
    if loop: x = shape(x, high(28))
    else: x = np.stack([filt(c, high(28)) for c in x]); k = min(256, x.shape[1] // 8); x[:, -k:] *= np.linspace(1, 0, k); x[:, :32] *= np.linspace(0, 1, 32)
    a = np.sqrt((x ** 2).mean(0)); w = np.sqrt((x[:, a > a.max() * .03] ** 2).mean())
    g = min(10 ** (RMS[kind] / 20) / w, 1e9); x = x * g; p = np.abs(x).max()
    if p > PEAK[kind]:                      # soft knee instead of turning the whole sound down
        k = PEAK[kind] * .6; over = np.abs(x) > k; x[over] = np.sign(x[over]) * (k + (PEAK[kind] - k) * np.tanh((np.abs(x[over]) - k) / (PEAK[kind] - k)))
    assert np.isfinite(x).all(), name
    path = os.path.join(OUT, kind, name + ".ogg"); os.makedirs(os.path.dirname(path), exist_ok=True)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(SR), "-ac", str(x.shape[0]), "-i", "-", "-c:a", "libvorbis", "-q:a", "5", path], input=x.T.astype("<f4").tobytes(), check=True)
    return f"{name} {x.shape[1] / SR:.1f}s"
def page():
    h = ['<!DOCTYPE html><meta charset="utf-8"><title>Prologue sounds</title><style>body{font:15px sans-serif;background:#16130f;color:#d9c9a8;max-width:900px;margin:30px auto;padding:0 16px}tr{border-bottom:1px solid #3a3022}td{padding:5px 8px}audio{height:30px;width:260px}h2{color:#d0523c}</style><h1>Đám cưới Làng Chuột: prologue sounds</h1>']
    for kind in ("music", "ambience", "sfx"):
        h.append(f"<h2>{kind}</h2><table>" + "".join(f'<tr><td>{n}</td><td>{html.escape(d)}</td><td><audio controls preload="none" {"loop" if l else ""} src="{kind}/{n}.ogg"></audio></td></tr>' for n, (k, l, d, _) in REG.items() if k == kind) + "</table>")
    open(os.path.join(OUT, "index.html"), "w", encoding="utf-8").write("\n".join(h))
if __name__ == "__main__":
    names = sys.argv[1:] or list(REG); order = {"music": 0, "ambience": 1, "sfx": 2}; names.sort(key=lambda n: order[REG[n][0]])
    with Pool(min(6, os.cpu_count() or 2)) as p:
        for r in p.imap_unordered(render, names): print(r, flush=True)
    page(); print(len(names), "sounds")
