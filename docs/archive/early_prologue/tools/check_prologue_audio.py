"""Measures every file in prologue_audio/: decodes, clipping, silence, loudness, loop seams, tuning, film timing.
    python tools/check_prologue_audio.py [spectrogram.png]"""
import os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import prologue_audio as A
SR = A.SR; bad = []
def load(n):
    k = A.REG[n][0]; ch = int(subprocess.run(["ffprobe","-v","error","-show_entries","stream=channels","-of","csv=p=0",f"{A.OUT}/{k}/{n}.ogg"],capture_output=True,text=True).stdout)
    r = subprocess.run(["ffmpeg","-loglevel","error","-i",f"{A.OUT}/{k}/{n}.ogg","-f","f32le","-"],capture_output=True).stdout
    return n, np.frombuffer(r, "<f4").reshape(-1, ch).T
def ok(c, msg):
    if not c: bad.append(msg); print("FAIL", msg)
def db(x): return 20 * np.log10(np.sqrt((x ** 2).mean()) + 1e-9)
with ThreadPoolExecutor(6) as ex: S = dict(ex.map(load, A.REG))
rows = {}
for n, x in S.items():
    kind, loop = A.REG[n][:2]; p = np.abs(x).max(); rows.setdefault(kind, []).append((n, p, db(x)))
    ok(np.isfinite(x).all() and p > .05, f"{n}: silent or broken (peak {p:.3f})"); ok(p < .99, f"{n}: clips ({p:.2f})"); ok(abs(x.mean()) < .01, f"{n}: DC")
    if loop:                                        # the step across the seam must look like any other step
        d = np.abs(np.diff(x, axis=1)); ok(np.abs(x[:, 0] - x[:, -1]).max() <= max(np.percentile(d, 99.9), .004) * 1.5, f"{n}: click at loop seam")
        # music may end on a rest and restart on a note, so only ambience must stay level
        if kind == "ambience": j = abs(db(x[:, :SR // 4]) - db(x[:, -SR // 4:])); ok(j < 14, f"{n}: level jump at seam {j:.1f} dB")
for k, r in rows.items():
    v = np.array([q[2] for q in r]); lo, hi = min(r, key=lambda q: q[2]), max(r, key=lambda q: q[2]); print(f"{k}: {len(r)} files, loudness {v.min():.1f} ({lo[0]}) .. {v.max():.1f} ({hi[0]}) dB, highest peak {max(q[1] for q in r):.2f}")
L = {S[n].shape[1] for n in ("wedding_drum", "wedding_horn", "wedding_gong", "wedding_far")}; ok(len(L) == 1, f"band stems differ in length {L}")
def pitch(x, f):                                    # strongest harmonic series near f, in cents
    X = np.abs(np.fft.rfft(x * np.hanning(len(x)), SR * 4)); c = np.arange(-120, 121, 5)
    return c[np.argmax([sum(X[int(f * 2 ** (q / 1200) * h * 4)] for h in range(1, 6)) for q in c])]
off = [pitch(S["wedding_horn"][0][int((t * A.BEAT + .15) * SR):int((t * A.BEAT + b * A.BEAT * .9) * SR)], A.note(nn)) for t, nn, b in A.tune() if b >= 1]
print("horn tuning, cents: worst", max(map(abs, off)), "median", np.median(off)); ok(max(map(abs, off)) <= 40, "horn out of tune")
f = S["intro_film"]; print("film length", f.shape[1] / SR); ok(abs(f.shape[1] / SR - 60) < .05, "film length")
lv = [db(f[:, int(t * SR):int((t + 1) * SR)]) for t in range(60)]; print("film dB per second:", " ".join(f"{v:.0f}" for v in lv))
ok(np.mean(lv[42:46]) - np.mean(lv[47:51]) > 20, "film does not stop at 46 s"); ok(lv[52] - lv[50] > 15, "no title hit at 52 s"); ok(np.mean(lv[40:46]) > np.mean(lv[12:18]) + 3, "film does not build")
for c in (6, 12, 18, 25, 32, 39): j = lv[c] - lv[c - 1]; ok(j < 6, f"startling jump at film cut {c} s: {j:.1f} dB")
if len(sys.argv) > 1:
    import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    names = ["wedding_horn","wedding_drum","wedding_gong","intro_film","day_theme","nightmare_bed","unease","dorm_night","schoolyard","bus_drive","scream_0","crowd_panic","chickens","horn_morph","whisper","scratch","door_creak","phone_ring"]
    fig, ax = plt.subplots(6, 3, figsize=(17, 19))
    for a, n in zip(ax.flat, names): a.specgram(S[n][0][:SR * 60] + 1e-6 * np.random.randn(min(S[n].shape[1], SR * 60)), NFFT=2048, Fs=SR, noverlap=1024 if S[n].shape[1] < 20 * SR else 0, vmin=-130, vmax=-40, cmap="magma"); a.set_ylim(0, 9000); a.set_title(n)
    fig.tight_layout(); fig.savefig(sys.argv[1], dpi=60)
print("ALL OK" if not bad else f"{len(bad)} problems"); sys.exit(bool(bad))
