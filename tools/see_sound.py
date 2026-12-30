"""Pictures of sounds (spectrogram + loudness), because the builder cannot listen.   python tools/see_sound.py out.png name name ..."""
import sys, os, subprocess
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); L = []
for n in sys.argv[2:]:
    f = R+f"/godot/audio/{n}.ogg"; o = sys.argv[1]+f".{len(L)}.png"; subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f, "-lavfi", "aformat=channel_layouts=mono,showspectrumpic=s=900x200:legend=0:scale=log:fscale=log:drange=90", o]); L.append((n, o))
from PIL import Image, ImageDraw
im = [Image.open(o).convert("RGB") for _, o in L]; W = Image.new("RGB", (1820, 215*((len(im)+1)//2)))
for k, i in enumerate(im): W.paste(i.resize((900, 200)), (k%2*910, k//2*215+14)); ImageDraw.Draw(W).text((k%2*910, k//2*215), L[k][0], fill="white")
W.save(sys.argv[1]); [os.remove(o) for _, o in L]
