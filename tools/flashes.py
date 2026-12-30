"""Counts flashes in a video the way WCAG 2.3.1 does (10 % of brightness, a quarter of the picture, limit 3 a second).   python tools/flashes.py video.mp4"""
import subprocess, sys, numpy as np
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", sys.argv[1], "-vf", "scale=64:48,format=rgb24", "-r", "30", "-f", "rawvideo", "-"], capture_output=True).stdout
a = np.frombuffer(raw, np.uint8).reshape(-1, 48, 64, 3)/255; L = np.where(a <= .04045, a/12.92, ((a+.055)/1.055)**2.4) @ [.2126, .7152, .0722]
ref = L[0].copy(); d = np.zeros(ref.shape); ev = []
for f in L[1:]:
    up = (f-ref >= .10) & (np.minimum(f, ref) < .8); dn = (ref-f >= .10) & (np.minimum(f, ref) < .8); ev.append(((up & (d <= 0)) | (dn & (d >= 0))).mean() >= .25)
    d = np.where(up, 1, np.where(dn, -1, d)); ref = np.where(((d >= 0) & (f > ref)) | ((d <= 0) & (f < ref)) | up | dn, f, ref)
t = np.nonzero(ev)[0]/30; n = [((t >= q) & (t < q+1)).sum()/2 for q in t] or [0]
print(f"{sys.argv[1]}: {len(L)/30:.0f} s, worst second has {max(n):.1f} flashes (limit 3)" + (" at " + ", ".join(sorted({f'{q:.0f} s' for q, k in zip(t, n) if k > 3})) if max(n) > 3 else ", fine"))
