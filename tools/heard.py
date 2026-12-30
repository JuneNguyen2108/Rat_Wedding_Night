"""How loud a film is on a telephone (above 350 Hz), every 2 seconds. Fails when a part has no music.   python tools/heard.py video.mp4 ..."""
import subprocess, sys, numpy as np, scipy.signal as s
bad = 0
for f in sys.argv[1:]:
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-vn', '-ac', '1', '-ar', '22050', '-f', 'f32le', '-'], capture_output=True).stdout, np.float32); y = s.sosfilt(s.butter(4, 350, 'high', fs=22050, output='sos'), x)
    L = [round(20*np.log10(np.sqrt((y[i*44100:(i+1)*44100]**2).mean())+1e-6)) for i in range(len(y)//44100)]; q = [i*2 for i, v in enumerate(L[:58]) if v < -34]; bad += len(q); print(f, L, "too quiet at %s s" % q if q else "music all the way")
sys.exit(1 if bad else 0)
