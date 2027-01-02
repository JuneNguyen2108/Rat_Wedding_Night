"""How long is a scene nearly mute? The loudness in LUFS leaves quiet stretches out, so it did not show that most challenges had no music (2026-12-31 to 2027-01-02).
  python -X utf8 tools/quiet.py shots/tmp/mix_c2_tent.wav shots/tmp/mix_c2_maze.wav      (after tools/mix.sh; videos work too)
The last column is the share of time in which, above 300 Hz (what a telephone can play), nothing lies under the single noises. Aim: under 12 %. One file alone is also shown in steps of 4 s."""
import subprocess,sys,glob,os,numpy as np
from concurrent.futures import ThreadPoolExecutor
SR=16000
def load(f):
    return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f,'-ac','1','-ar',str(SR),'-f','f32le','-'],capture_output=True).stdout,np.float32)
def an(f):
    x=load(f); n=SR//2; m=len(x)//n
    full=[];hi=[];bed=[]
    w=np.hanning(1024)
    for i in range(m):
        s=x[i*n:(i+1)*n]
        full.append(10*np.log10(np.mean(s**2)+1e-10))
        fr=np.lib.stride_tricks.sliding_window_view(s,1024)[::512]*w
        P=np.abs(np.fft.rfft(fr,axis=1))**2; k=int(300/SR*1024)
        h=P[:,k:].sum(1)/(1024*384)*2
        hi.append(10*np.log10(h.mean()+1e-10)); bed.append(10*np.log10(np.percentile(h,20)+1e-10)) # what stays between transients
    return os.path.basename(f)[:-4],np.array(full),np.array(hi),np.array(bed)
fs=sys.argv[1:]
with ThreadPoolExecutor(8) as e: R=list(e.map(an,fs))
print("scene                   full  >300Hz  bed>300  %time bed<-50")
for n,f,h,b in R: print(f"{n:22s} {np.median(f):6.1f} {np.median(h):6.1f} {np.median(b):6.1f}  {100*np.mean(b<-50):4.0f}%")
if len(R)==1:
    n,f,h,b=R[0]
    for i in range(0,len(f),8): print(i/2, 'full %.0f hi %.0f bed %.0f'%(f[i:i+8].mean(),h[i:i+8].mean(),b[i:i+8].mean()))
