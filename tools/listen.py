"""What is in each recording, in numbers (nobody can listen here).  python tools/listen.py id id ..."""
import sys, os, numpy as np, soundfile as sf
S = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/sound_src/"
for i in sys.argv[1:]:
    if not os.path.exists(S+i+".wav"): print(i, "missing"); continue
    x, sr = sf.read(S+i+".wav", always_2d=True); ch = x.shape[1]; x = x.mean(1); n = sr//50; m = len(x)//n
    if m < 2: print(i, "tiny"); continue
    e = 20*np.log10(np.sqrt((x[:m*n].reshape(m, n)**2).mean(1))+1e-6); f = np.fft.rfftfreq(4096, 1/sr); w = np.array([np.abs(np.fft.rfft(x[k:k+4096]*np.hanning(4096)))**2 for k in range(0, max(1, len(x)-4096), max(4096, len(x)//200))]).mean(0) if len(x) > 4096 else np.ones(2049)
    c = (w*f).sum()/w.sum(); b = [10*np.log10(w[(f>=a)&(f<z)].sum()/w.sum()+1e-9) for a, z in ((20,150),(150,600),(600,2400),(2400,8000),(8000,20000))]
    fl = np.percentile(e, 10); bar = "".join(" .:-=+*#%@"[int(np.clip((v+66)/6, 0, 9))] for v in [e[int(k*m/48):max(int((k+1)*m/48), int(k*m/48)+1)].max() for k in range(48)])
    print(f"{i:>7} {len(x)/sr:5.1f}s {ch}ch peak{20*np.log10(abs(x).max()+1e-6):4.0f} floor{fl:4.0f} mid{np.median(e):4.0f} cen{c:6.0f} bands " + " ".join(f"{v:4.0f}" for v in b) + " |" + bar + "|")
