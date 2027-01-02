"""The menu's paper, prints, brush stroke and seal, cut like Đông Hồ woodblocks.   python art/menu_prints.py <folder of tools/menu_prints.gd>
Every chapter has two pictures: <n>_k (only the black key block) and <n>_c (all colours printed); the menu prints the colours when it is chosen."""
import sys, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
FIG, OUT = sys.argv[1], "godot/art/ui/"
INK, SON, HOE, CHAM, LA, DIEP, NAU = (38, 26, 20), (164, 38, 26), (222, 168, 52), (52, 82, 98), (84, 112, 66), (246, 238, 218), (150, 100, 62)
PAL = np.array([INK, SON, HOE, CHAM, LA, DIEP, NAU], float)
REF, TO = np.vstack([PAL, [(112, 92, 72), (92, 76, 60), (132, 112, 92), (150, 120, 105), (226, 176, 140)]]), np.array([0, 1, 2, 3, 4, 5, 6, 6, 6, 6, 6, 5])      # fur is brown, skin stays paper
W, H = 512, 768
rnd = random.Random(1906); rng = np.random.default_rng(1906)

def noise(w, h, n, seed=0):
    r = np.random.default_rng(seed); a = Image.fromarray((r.random((max(2, h // n + 2), max(2, w // n + 2))) * 255).astype("uint8"))
    return np.asarray(a.resize((w, h), Image.BICUBIC), float) / 255

class Print:
    """ink: the key block (0..1); col: the colour blocks with their own alpha."""
    def __init__(s): s.ink = Image.new("L", (W, H), 0); s.col = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    def wob(s, p, a=1.6, closed=True):
        o = []; n = len(p)
        for i in range(n if closed else n - 1):
            (x0, y0), (x1, y1) = p[i], p[(i + 1) % n]; k = max(1, int(math.hypot(x1 - x0, y1 - y0) / 11))
            for j in range(k): o.append((x0 + (x1 - x0) * j / k + rnd.uniform(-a, a), y0 + (y1 - y0) * j / k + rnd.uniform(-a, a)))
        return o if closed else o + [p[-1]]
    def block(s, p, c=None, w=5, a=1.6, hide=True):
        q = s.wob(p, a)
        if hide: ImageDraw.Draw(s.ink).polygon(q, fill=0)
        ImageDraw.Draw(s.col).polygon(q, fill=(c or DIEP) + (255,))
        if c == INK: ImageDraw.Draw(s.ink).polygon(q, fill=255)
        elif w: ImageDraw.Draw(s.ink).line(q + q[:2], fill=255, width=w, joint="curve")
    def line(s, p, w=4, a=1.2): ImageDraw.Draw(s.ink).line(s.wob(p, a, False), fill=255, width=w, joint="curve")
    def cut(s, p, w=3, a=1.0): ImageDraw.Draw(s.ink).line(s.wob(p, a, False), fill=0, width=w, joint="curve")
    def round(s, x, y, rx, ry, c, w=5, a=1.2):
        s.block([(x + rx * math.cos(t / 40 * math.tau), y + ry * math.sin(t / 40 * math.tau)) for t in range(40)], c, w, a)
    def figure(s, name, x, y, h, flip=False, swap={}):
        """A figure of the game cut in wood: few flat colours, black outline, folds as lines. (x, y): middle of its feet."""
        im = Image.open(f"{FIG}/fig_{name}.png").convert("RGBA"); im = im.crop(im.getbbox()); k = h / im.height
        im = im.resize((max(1, int(im.width * k)), int(h)), Image.LANCZOS)
        if flip: im = im.transpose(Image.FLIP_LEFT_RIGHT)
        im = _pad(im, 10)
        a = np.asarray(im, float); al = a[..., 3] > 110
        rgb = np.asarray(im.convert("RGB").filter(ImageFilter.GaussianBlur(1.6)), float)
        m = rgb.mean(-1, keepdims=True); f = np.clip(m + (rgb - m) * 1.5, 0, 255) * 1.12
        idx = TO[((f[:, :, None] - REF) ** 2).sum(-1).argmin(-1)].astype("uint8")
        for a_, b_ in swap.items(): idx[idx == a_] = b_
        idx = np.asarray(Image.fromarray(idx).filter(ImageFilter.ModeFilter(9)))
        idx = idx.copy()
        solid = idx == 0
        e = np.zeros(al.shape, bool)
        e[1:] |= idx[1:] != idx[:-1]; e[:, 1:] |= idx[:, 1:] != idx[:, :-1]
        L = np.asarray(im.convert("L").filter(ImageFilter.GaussianBlur(1.2)), float)
        g = np.hypot(np.gradient(L)[0], np.gradient(L)[1])
        fold = (g > np.percentile(g[al], 93)) & al
        A = Image.fromarray((al * 255).astype("uint8"))
        rim = np.asarray(A.filter(ImageFilter.MaxFilter(5))) > np.asarray(A.filter(ImageFilter.MinFilter(3)))
        ink = ((e & al) | (fold & ~solid) | solid & al) & ~(solid & fold) | rim
        ink = Image.fromarray((ink * 255).astype("uint8")).filter(ImageFilter.ModeFilter(3))
        ox, oy = int(x - im.width / 2), int(y - im.height + 10)
        big = A.filter(ImageFilter.MaxFilter(5))
        s.ink.paste(ink, (ox, oy), big)
        c = np.zeros(a.shape, "uint8"); c[..., :3] = PAL[idx]; c[..., 3] = 255
        s.col.paste(Image.fromarray(c, "RGBA"), (ox, oy), A)
    def face(s, x, y, k=1.0):
        """Two lids and a mouth: what the print cutters give everybody."""
        for i in (-1, 1): s.line([(x + i * 11 * k, y), (x + i * 4 * k, y + 1)], 3, 0.2); s.line([(x + i * 12 * k, y - 6 * k), (x + i * 4 * k, y - 7 * k)], 2, 0.2)
        s.line([(x + 1, y + 2), (x + 2, y + 9 * k), (x - 1, y + 10 * k)], 2, 0.2); s.line([(x - 4 * k, y + 16 * k), (x + 4 * k, y + 16 * k)], 3, 0.2)
    def save(s, n):
        m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).rectangle((31, 31, W - 31, H - 31), fill=255)
        s.ink = Image.composite(s.ink, Image.new("L", (W, H), 0), m); s.col = Image.composite(s.col, Image.new("RGBA", (W, H), (0, 0, 0, 0)), m)
        d = ImageDraw.Draw(s.ink)
        for r, w in ((16, 7), (30, 2)): d.line(s.wob([(r, r), (W - r, r), (W - r, H - r), (r, H - r)], 1.0) + [(r, r), (r + 20, r)], fill=255, width=w)
        k = np.asarray(s.ink.filter(ImageFilter.GaussianBlur(0.9)), float) / 255
        k = np.clip((k - 0.42) * 5, 0, 1) * np.clip(0.55 + 1.3 * noise(W, H, 3, 5), 0.0, 1) * np.where(rng.random((H, W)) > 0.985, 0.35, 1)       # wood leaves small gaps
        c = np.roll(np.asarray(s.col, float), (2, -3), (0, 1))                                          # the colour blocks never sit exactly
        ca = np.asarray(Image.fromarray(c[..., 3].astype("uint8")).filter(ImageFilter.GaussianBlur(0.8)), float) / 255
        ca *= np.clip(0.72 + 0.34 * noise(W, H, 5, 9) - 0.22 * (noise(W, H, 2, 3) > 0.72), 0, 1)
        for kind in "kc":
            pa = ca[..., None] * (1.0 if kind == "c" else 0.0); K = (k * (0.97 if kind == "c" else 0.86))[..., None]
            al = 1 - (1 - pa) * (1 - K); rgb = (np.array(INK) * K + c[..., :3] * pa * (1 - K)) / np.maximum(al, 1e-4)
            o = np.concatenate([rgb, al * 255], -1)
            Image.fromarray(np.clip(o, 0, 255).astype("uint8"), "RGBA").quantize(96, method=Image.Quantize.FASTOCTREE).save(OUT + f"tranh{n}_{kind}.png", optimize=True)
def _pad(im, n): o = Image.new("RGBA", (im.width + 2 * n, im.height + 2 * n), (0, 0, 0, 0)); o.paste(im, (n, n)); return o

def hills(p, y, h, c, n=5, seed=1):
    r = random.Random(seed); pts = []
    for i in range(n * 8 + 1):
        t = i / (n * 8); pts.append((26 + t * (W - 52), y - h * (0.35 + 0.65 * abs(math.sin(t * n * 1.55 + seed))) * (0.8 + 0.2 * r.random())))
    p.block(pts + [(W - 26, 620), (26, 620)], c, 4)
def cloud(p, x, y, s, c):
    """The curled cloud of the village prints."""
    pts = [(x - 62 * s, y)] + [(x + (-50 + i * 25) * s + 15 * s * math.cos(math.pi - t / 6 * math.pi), y - 10 * s - (14 if i % 2 else 22) * s * math.sin(t / 6 * math.pi)) for i in range(5) for t in range(7)] + [(x + 66 * s, y)]
    p.block(pts, c, 4, 0.8)
    for i in (-1, 1): p.line([(x + i * 24 * s + 11 * s * math.cos(t / 3) * (1 - t / 22), y - 12 * s + 9 * s * math.sin(t / 3) * (1 - t / 22)) for t in range(16)], 3, 0.4)
def water(p, y0, y1, c):
    p.block([(26, y0), (W - 26, y0), (W - 26, y1), (26, y1)], c, 0)
    for j, y in enumerate(range(int(y0), int(y1) + 24, 24)):
        for i in range(-1, 12):
            x = i * 48 + (24 if j % 2 else 0)
            for r in (22, 13): p.line([(min(W - 28, max(28, x + r * math.cos(math.pi + t / 9 * math.pi))), y + r * 0.9 * math.sin(math.pi + t / 9 * math.pi)) for t in range(10)], 3, 0.4)
def ground(p, y, c, tufts=9):
    p.block([(26, y), (W * 0.3, y - 8), (W * 0.7, y + 5), (W - 26, y - 4), (W - 26, H - 26), (26, H - 26)], c, 4)
    for i in range(tufts):
        x, v = rnd.uniform(50, W - 50), rnd.uniform(y + 24, H - 46)
        for k in (-7, 0, 7): p.line([(x, v), (x + k, v - rnd.uniform(9, 16))], 3, 0.3)

# ---------- opening: he sleeps in Hanoi, the procession passes over his head ----------
p = Print()
p.block([(26, 26), (W - 26, 26), (W - 26, 420), (26, 420)], HOE, 0)
cloud(p, 120, 96, 1.1, DIEP); cloud(p, 390, 80, 1.3, DIEP)
p.round(262, 120, 48, 48, SON)
for x, n in ((96, "ratserv"), (232, "ratred"), (376, "bride")): p.figure(n, x, 372, 200)
for x in (44, 168, 310, 452):
    p.line([(x, 372), (x, 196)], 5); p.block([(x - 15, 196), (x + 15, 196), (x + 11, 240), (x - 11, 240)], SON, 4)
p.block([(26, 378), (W - 26, 372), (W - 26, 400), (26, 404)], SON, 4)
p.block([(26, 404), (W - 26, 400), (W - 26, H - 26), (26, H - 26)], CHAM, 4)
for i in range(4): p.block([(52 + i * 106, 430), (136 + i * 106, 430), (136 + i * 106, 556), (52 + i * 106, 556)], HOE if i in (1, 2) else CHAM, 4); p.line([(94 + i * 106, 430), (94 + i * 106, 556)], 4); p.line([(52 + i * 106, 492), (136 + i * 106, 492)], 4)
p.block([(26, 660), (W - 26, 652), (W - 26, H - 26), (26, H - 26)], LA, 4)
p.figure("dung", 256, 742, 340); p.face(254, 434)
p.save(0)
# ---------- one: his mother before the gate of the village, the cotton tree, the letter ----------
p = Print()
hills(p, 330, 250, LA, 3, 2); hills(p, 400, 190, CHAM, 4, 5); cloud(p, 380, 96, 1.2, DIEP); cloud(p, 120, 70, 0.8, DIEP)
p.block([(58, 560), (74, 300), (56, 210), (76, 206), (92, 280), (116, 200), (132, 206), (104, 320), (108, 560)], NAU, 5)
for i in range(34):
    a, r = rnd.uniform(0, math.tau), rnd.uniform(0, 1) ** .5; p.round(96 + 78 * r * math.cos(a), 190 + 76 * r * math.sin(a), 11, 9, SON, 3, 0.8)
p.block([(150, 600), (150, 330), (196, 330), (196, 600)], DIEP, 5); p.block([(404, 600), (404, 330), (450, 330), (450, 600)], DIEP, 5)
p.block([(132, 336), (132, 286), (468, 286), (468, 336)], HOE, 5)
p.block([(112, 288), (150, 236), (450, 236), (490, 288), (470, 282), (130, 282)], NAU, 5)
for x in range(160, 450, 22): p.line([(x, 240), (x - (300 - x) * 0.10, 280)], 3, 0.4)
p.block([(208, 240), (224, 196), (378, 196), (394, 240)], NAU, 5)
p.block([(196, 600), (196, 420)] + [(300 - 104 * math.cos(t / 14 * math.pi), 420 - 78 * math.sin(t / 14 * math.pi)) for t in range(15)] + [(404, 600)], SON, 5)
ground(p, 596, HOE); p.figure("mum", 300, 690, 340, swap={1: 6, 2: 6}); p.face(298, 385)
p.block([(70, 642), (196, 628), (206, 704), (80, 718)], DIEP, 5); p.line([(72, 644), (142, 682), (196, 630)], 4); p.round(142, 680, 13, 13, SON, 3)
p.save(1)
# ---------- two: the tent with no one in it: the cat receives, the rats bow ----------
p = Print()
p.block([(26, 26), (W - 26, 26), (W - 26, 560), (26, 560)], SON, 0)
for i in range(7):
    x = 26 + i * 65.7; p.block([(x, 26), (x + 65.7, 26)] + [(x + 65.7 * (1 - t / 8), 120 + 34 * math.sin(t / 8 * math.pi)) for t in range(9)], DIEP if i % 2 else HOE, 4)
for x in (52, 460): p.block([(x - 9, 120), (x + 9, 120), (x + 9, 560), (x - 9, 560)], LA, 4)
p.round(262, 300, 148, 158, HOE, 5)
p.block([(112, 476), (400, 476), (420, 560), (92, 560)], LA, 5); p.line([(106, 502), (408, 502)], 4)
for x in range(122, 410, 32): p.line([(x, 506), (x - (256 - x) * .06, 556)], 3, .5)
p.figure("catsit", 262, 484, 300)
ground(p, 560, NAU, 4)
p.figure("ratblue", 128, 722, 180); p.figure("ratred", 386, 722, 180, True)
p.block([(226, 690), (286, 690), (276, 722), (236, 722)], DIEP, 4); p.round(256, 688, 31, 9, DIEP, 4)
p.save(2)
# ---------- three: Cộc under the full moon, the drains at his feet, the cat over him ----------
p = Print()
p.block([(26, 26), (W - 26, 26), (W - 26, 590), (26, 590)], CHAM, 0)
p.round(270, 262, 172, 172, HOE, 5); cloud(p, 96, 430, 1.0, DIEP); cloud(p, 420, 110, 1.0, DIEP)
p.block([(26, 190), (150, 176), (330, 196), (W - 26, 180), (W - 26, 214), (330, 226), (150, 208), (26, 222)], NAU, 5)
for x in range(44, 480, 26): p.line([(x, 184), (x + 4, 214)], 3, .6)
p.figure("catstalk", 262, 196, 124)
water(p, 590, H - 26, LA)
p.block([(70, 596), (96, 556), (200, 540), (350, 542), (430, 560), (452, 604), (380, 622), (140, 622)], NAU, 5)
p.figure("cocsit", 262, 574, 270)
p.save(3)

# ---------- paper, brush stroke, seal ----------
def paper(w, h, edge):
    y, x = np.mgrid[0:h, 0:w]; d = np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y)) + 9 * noise(w, h, 9, 1) + 5 * noise(w, h, 3, 2) - 9
    n = w - 128; big = np.asarray(Image.fromarray((np.tile(np.random.default_rng(3).random((4, 4)), (3, 3)) * 255).astype("uint8")).resize((n * 3, n * 3), Image.BICUBIC), float)[n:2 * n, n:2 * n] / 255      # the middle repeats without a seam
    t = np.array([226, 208, 168.]) + (big[..., None] - .5) * 14 + (rng.random((n, n, 1)) - .5) * 9
    im = Image.new("L", (n * 3, n * 3), 0); D = ImageDraw.Draw(im)
    for i in range(260):                                                       # fibres of the dó bark
        a, l, X, Y, v = rnd.uniform(0, math.tau), rnd.uniform(6, 30), rnd.uniform(0, n), rnd.uniform(0, n), rnd.randint(40, 120)
        for k in range(9): u, z = X + n * (k % 3), Y + n * (k // 3); D.line([(u, z), (u + l * math.cos(a), z + l * math.sin(a)), (u + l * 1.6 * math.cos(a + .5), z + l * 1.6 * math.sin(a + .5))], fill=v)
    t -= np.asarray(im.crop((n, n, 2 * n, 2 * n)), float)[..., None] * np.array([.10, .13, .18]); t += ((rng.random((n, n, 1)) > .994) * 22)       # shells in the paint shine
    base = t[(y - 64) % n, (x - 64) % n]
    base -= np.clip(1 - d / edge, 0, 1)[..., None] ** 2 * np.array([46, 58, 70.])                                             # brown with age at the rim
    return Image.fromarray(np.dstack([np.clip(base, 0, 255), np.clip(d * 90, 0, 255)]).astype("uint8"), "RGBA")
paper(512, 512, 46).save(OUT + "giay.png", optimize=True)
w, h = 512, 96; y, x = np.mgrid[0:h, 0:w]; hair = noise(w, h, 3, 21)[:, :1] * .6 + np.repeat(rng.random((h // 2, 1)), 2, 0) * .4          # every hair of the brush starts and stops by itself
l, r = 6 + 34 * hair, w - 8 - 62 * hair[::-1]; top, bot = 9 + 7 * noise(w, 1, 60, 4), h - 9 - 9 * noise(w, 1, 44, 6)
a = np.clip((x - l) / 3, 0, 1) * np.clip((r - x) / 7, 0, 1) * np.clip((y - top) / 2.5, 0, 1) * np.clip((bot - y) / 2.5, 0, 1)
a *= 1 - .55 * np.clip((x - w * .62) / (w * .36), 0, 1) * (hair > .55); a *= .88 + .12 * noise(w, h, 5, 8)
Image.fromarray(np.dstack([np.full((h, w), SON[i]) for i in range(3)] + [a * 255]).astype("uint8"), "RGBA").save(OUT + "net_co.png", optimize=True)
s = Image.new("L", (192, 192), 0); d = ImageDraw.Draw(s); q = Print(); d.polygon(q.wob([(12, 12), (180, 12), (180, 180), (12, 180)], 3), fill=255); d.rectangle((24, 24, 168, 168), outline=0, width=6)
f = Image.open(f"{FIG}/fig_cocsit.png").convert("RGBA"); f = f.crop(f.getbbox()); f = f.resize((124, int(124 * f.height / f.width))); s.paste(0, (34, 98 - f.height // 2), f.split()[3].point(lambda v: 255 if v > 110 else 0)); ImageDraw.Draw(s).ellipse((118, 74, 125, 81), fill=255)
k = np.asarray(s.filter(ImageFilter.GaussianBlur(1.2)), float) / 255; k = np.clip((k - .4) * 5, 0, 1) * np.clip(.35 + 1.5 * noise(192, 192, 5, 12), 0, 1)
Image.fromarray(np.dstack([np.full((192, 192), SON[i]) for i in range(3)] + [k * 255]).astype("uint8"), "RGBA").save(OUT + "trien.png", optimize=True)
# ---------- four: the white cat who had a name, before the black one; the lamps go out round them ----------
p = Print()
p.block([(26, 26), (W - 26, 26), (W - 26, 640), (26, 640)], SON, 0)
p.round(256, 330, 196, 268, NAU, 5)
p.figure("catsit", 256, 640, 540)
for i in range(13):
    a = math.pi * (1.16 - 1.32 * i / 12); x, y = 256 + 208 * math.cos(a), 330 - 276 * math.sin(a)
    if i < 8: p.round(x, y - 4, 17, 21, HOE, 4); p.round(x, y, 7, 11, DIEP, 2)
    else: p.round(x, y - 4, 17, 21, CHAM, 4)
ground(p, 636, HOE, 5)
p.figure("catwhite", 256, 712, 236)
p.block([(66, 672), (126, 672), (116, 706), (76, 706)], DIEP, 4); p.round(96, 670, 31, 9, DIEP, 4); p.round(96, 664, 16, 6, HOE, 3)
p.save(4)
