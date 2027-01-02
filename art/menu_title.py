"""The name of the game as one piece of brush writing: godot/art/ui/ten.png. The last stroke of "Chuột" runs on as a rat's tail.
Run: python art/menu_title.py"""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot")
INK, SON = (42, 27, 19), (156, 36, 24)
W, H = 1000, 560
rng = np.random.default_rng(7)
im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
def font(text, wide):
    s = 300
    while True:
        f = ImageFont.truetype(os.path.join(ROOT, "fonts", "ProtestRevolution.ttf"), s)
        b = f.getbbox(text)
        if b[2] - b[0] <= wide: return f, b
        s -= 2
d = ImageDraw.Draw(im)
f, b = font("Đám Cưới", 850)
x = 14 - b[0]
for k, room in [("Đám C", 2), ("ư", 20), ("ớ", 16), ("i", 0)]:         # the hooks of ư and ơ would grow into each other
    d.text((x, 4 - b[1]), k, font=f, fill=INK); x += f.getlength(k) + room
f, b = font("Làng Chuột", 940)
y0 = 232
d.text((14 - b[0], y0 - b[1]), "Làng Chuột", font=f, fill=SON)
# the tail: leaves the foot of the last t, turns under the word and ends in a curl
P = [(934, 348), (972, 384), (984, 446), (912, 492), (700, 484), (470, 462), (250, 500), (130, 536), (60, 520), (52, 484), (92, 470), (112, 494)]
def spline(p, n=90):
    q = [p[0]] + p + [p[-1]]; o = []
    for i in range(1, len(q) - 2):
        a, b_, c, e = (np.array(v, float) for v in q[i - 1:i + 3])
        for t in np.linspace(0, 1, n, endpoint=False): o.append(.5 * (2 * b_ + (c - a) * t + (2 * a - 5 * b_ + 4 * c - e) * t * t + (3 * b_ - a - 3 * c + e) * t ** 3))
    return np.array(o)
c = spline(P); t = np.gradient(c, axis=0); nrm = np.stack([-t[:, 1], t[:, 0]], 1) / np.maximum(np.linalg.norm(t, axis=1), 1e-6)[:, None]
s = np.linspace(0, 1, len(c)); wide = 13 * np.minimum(1, s * 9 + .45) * (1 - s) ** .75 + 1.6
mask = Image.new("L", (W * 2, H * 2), 0); m = ImageDraw.Draw(mask)
for h in np.linspace(-1, 1, 34):                                     # every hair of the brush runs dry at its own places
    wet = np.convolve(rng.random(len(c) + 60), np.ones(61) / 61, "valid"); gap = wet < (.5 - .085 * (1 - s) - .012 + .045 * abs(h)) * (s > .03)
    q = (c + nrm * (wide * h)[:, None]) * 2
    for i in range(len(q) - 1):
        if not gap[i]: m.line([tuple(q[i]), tuple(q[i + 1])], fill=255, width=3)
mask = mask.resize((W, H), Image.LANCZOS)
tail = Image.new("RGBA", (W, H), SON + (0,)); tail.putalpha(mask)
im = Image.alpha_composite(im, tail)
im.save(os.path.join(ROOT, "art", "ui", "ten.png"), optimize=True)
