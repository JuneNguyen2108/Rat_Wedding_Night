# Procedural tileable textures (numpy) written to godot/assets/textures/*.png. Run inside Blender.
import sys, importlib
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import numpy as np
import bpy
import common
importlib.reload(common)
from common import TEX_DIR

S = 512


def _interp(g, h, w):
    """Smooth, tileable upsampling of a small random grid g to (h, w)."""
    n = g.shape[0]
    ys = np.arange(h) / h * n
    xs = np.arange(w) / w * n
    y0 = np.floor(ys).astype(int) % n
    x0 = np.floor(xs).astype(int) % n
    y1, x1 = (y0 + 1) % n, (x0 + 1) % n
    fy = ys - np.floor(ys)
    fx = xs - np.floor(xs)
    fy = (fy * fy * (3 - 2 * fy))[:, None]
    fx = (fx * fx * (3 - 2 * fx))[None, :]
    a, b = g[np.ix_(y0, x0)], g[np.ix_(y0, x1)]
    c, d = g[np.ix_(y1, x0)], g[np.ix_(y1, x1)]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def fbm(h=S, w=S, octaves=5, base=3, seed=0, persistence=0.55):
    rng = np.random.RandomState(seed)
    out = np.zeros((h, w))
    amp, tot = 1.0, 0.0
    for o in range(octaves):
        cells = base * 2 ** o
        out += amp * _interp(rng.rand(cells, cells), h, w)
        tot += amp
        amp *= persistence
    return out / tot


def save(name, rgb):
    """rgb: float array (h, w, 3) in 0..1 (sRGB)."""
    rgb = np.clip(rgb, 0, 1)
    h, w, _ = rgb.shape
    px = np.ones((h, w, 4), dtype=np.float32)
    px[..., :3] = rgb
    img = bpy.data.images.get(name) or bpy.data.images.new(name, w, h, alpha=False)
    if img.size[0] != w or img.size[1] != h:
        img.scale(w, h)
    img.pixels.foreach_set(px[::-1].ravel())      # image rows run bottom -> top
    img.filepath_raw = f"{TEX_DIR}/{name}"
    img.file_format = "PNG"
    img.save()
    img.colorspace_settings.name = "sRGB"
    return f"{TEX_DIR}/{name}"


def col(r, g, b):
    return np.array([r, g, b], dtype=float) / 255.0


def floor_tile():
    """Gạch bát: 2 x 2 red clay tiles (each 30 cm) with grout and wear."""
    n, t = 2, S // 2
    img = np.zeros((S, S, 3))
    rng = np.random.RandomState(7)
    mott = fbm(S, S, 6, 6, 3)
    grain = fbm(S, S, 3, 60, 4)
    for ty in range(n):
        for tx in range(n):
            base = col(150, 66, 44) * (0.82 + 0.3 * rng.rand())
            base = base * np.array([1.0, 0.95 + 0.1 * rng.rand(), 0.95 + 0.1 * rng.rand()])
            y0, x0 = ty * t, tx * t
            tile = np.tile(base, (t, t, 1))
            m = 0.75 + 0.5 * mott[y0:y0 + t, x0:x0 + t, None]
            tile = tile * m * (0.92 + 0.16 * grain[y0:y0 + t, x0:x0 + t, None])
            # edge wear + darker rim
            yy, xx = np.mgrid[0:t, 0:t]
            e = np.minimum(np.minimum(yy, t - 1 - yy), np.minimum(xx, t - 1 - xx))
            tile *= (0.65 + 0.35 * np.clip(e / 18.0, 0, 1))[..., None]
            img[y0:y0 + t, x0:x0 + t] = tile
    gr = 5
    grout = col(54, 46, 40) * (0.8 + 0.4 * grain[..., None])
    for k in range(n):
        for s in range(-gr, gr + 1):
            img[(k * t + s) % S, :] = grout[(k * t + s) % S, :]
            img[:, (k * t + s) % S] = grout[:, (k * t + s) % S]
    return save("floor_tile.png", img)


def plaster():
    """Old lime-washed plaster: warm off-white, stains and fine cracks. 1.5 m repeat."""
    base = col(204, 190, 160)
    m = fbm(S, S, 6, 3, 11)
    stain = fbm(S, S, 4, 2, 12)
    img = base[None, None, :] * (0.78 + 0.4 * m[..., None])
    img *= (1.0 - 0.38 * np.clip((stain - 0.52) * 3.2, 0, 1))[..., None] * np.array([1, 0.97, 0.9])[None, None, :]
    img *= (0.95 + 0.1 * fbm(S, S, 3, 80, 13))[..., None]
    rng = np.random.RandomState(5)
    for _ in range(7):       # hairline cracks
        x, y = rng.randint(0, S), rng.randint(0, S)
        for _ in range(rng.randint(40, 110)):
            x = (x + rng.randint(-2, 3)) % S
            y = (y + rng.randint(0, 3)) % S
            img[y, x] *= 0.45
    return save("plaster.png", img)


def wood(name="wood_planks.png", base=(104, 62, 38), planks=6, seed=21):
    """Vertical planks with grain. 1 m x 1 m repeat."""
    rng = np.random.RandomState(seed)
    img = np.zeros((S, S, 3))
    pw = S // planks
    warp = fbm(S, S, 4, 4, seed + 1)
    yy = np.arange(S)[:, None]
    xx = np.arange(S)[None, :]
    for p in range(planks):
        x0 = p * pw
        tone = 0.72 + 0.5 * rng.rand()
        local = np.arange(pw)[None, :]
        phase = rng.rand() * 20
        g = np.sin((local * 0.55 + warp[:, x0:x0 + pw] * 14 + phase) * 1.8 + yy * 0.012)
        g2 = fbm(S, pw, 3, 24, seed + 10 + p)
        shade = (0.78 + 0.22 * g) * (0.85 + 0.3 * g2) * tone
        plank = col(*base)[None, None, :] * shade[..., None]
        edge = np.minimum(local, pw - 1 - local)
        plank *= (0.5 + 0.5 * np.clip(edge / 3.0, 0, 1))[..., None]      # dark seams
        img[:, x0:x0 + pw] = plank
    # a few knots
    for _ in range(4):
        cx, cy, r = rng.randint(0, S), rng.randint(0, S), rng.randint(8, 16)
        d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
        img *= (1 - 0.35 * np.clip(1 - d / r, 0, 1))[..., None]
    return save(name, img)


def roof_tile():
    """Âm dương roof: alternating convex / concave clay tile columns, stepped rows, moss and soot. 0.8 m repeat."""
    cols, rows = 8, 4
    cw, rh = S // cols, S // rows
    img = np.zeros((S, S, 3))
    xx = np.arange(S)[None, :]
    yy = np.arange(S)[:, None]
    wear = fbm(S, S, 5, 4, 31)
    moss = fbm(S, S, 5, 3, 32)
    for c in range(cols):
        x0 = c * cw
        u = (np.arange(cw)[None, :] + 0.5) / cw
        prof = np.sin(u * np.pi)                       # 0..1 across a tile column
        convex = (c % 2 == 0)
        shade = (0.55 + 0.5 * prof) if convex else (1.05 - 0.55 * prof)
        shade = np.tile(shade, (S, 1))
        img[:, x0:x0 + cw] = col(158, 82, 56)[None, None, :] * shade[..., None]
    for r in range(rows):                               # row joints: each course overlaps the one below
        yr = (np.arange(rh)[:, None] + 0.5) / rh
        ramp = 0.62 + 0.38 * yr
        img[r * rh:(r + 1) * rh] *= ramp[..., None]
        img[r * rh: r * rh + 3] *= 0.4
    img *= (0.7 + 0.5 * wear)[..., None]
    mm = np.clip((moss - 0.55) * 4, 0, 1)[..., None]
    img = img * (1 - 0.55 * mm) + col(70, 88, 42)[None, None, :] * (0.55 * mm) * (0.6 + 0.4 * wear[..., None])
    img *= (0.88 + 0.12 * fbm(S, S, 2, 90, 33))[..., None]
    return save("roof_tile.png", img)


def brick():
    """Old red brick with lime mortar. 1.2 m x 0.6 m style repeat (tile = 1.2)."""
    bh, bw = S // 12, S // 5
    img = np.zeros((S, S, 3))
    rng = np.random.RandomState(41)
    mott = fbm(S, S, 5, 8, 42)
    img[:] = col(180, 168, 140)
    for r in range(12):
        off = (bw // 2) if r % 2 else 0
        for c in range(-1, 6):
            x0, y0 = c * bw + off, r * bh
            tone = 0.62 + 0.5 * rng.rand()
            b = col(150, 66, 42) * tone * np.array([1, 0.9 + 0.2 * rng.rand(), 0.9 + 0.2 * rng.rand()])
            for y in range(y0 + 2, min(y0 + bh - 2, S)):
                xs = [(x % S) for x in range(x0 + 2, x0 + bw - 2)]
                img[y, xs] = b * (0.8 + 0.4 * mott[y, xs, None])
    return save("brick.png", img)


def mat_weave():
    """Woven straw sleeping mat (chiếu). 0.8 m repeat."""
    img = np.zeros((S, S, 3))
    cell = S // 24
    rng = np.random.RandomState(51)
    tone = fbm(S, S, 4, 10, 52)
    yy, xx = np.mgrid[0:S, 0:S]
    cy, cx = yy // cell, xx // cell
    horiz = ((cy + cx) % 2 == 0)
    fy, fx = (yy % cell) / cell, (xx % cell) / cell
    stripe = np.where(horiz, np.sin(fy * np.pi), np.sin(fx * np.pi))
    base = col(196, 170, 104)
    img = base[None, None, :] * (0.55 + 0.5 * stripe[..., None]) * (0.8 + 0.4 * tone[..., None])
    img *= (0.9 + 0.2 * rng.rand(S, S))[..., None] * 0.5 + 0.5
    return save("straw_mat.png", img)


def portrait(tag, female=False, seed=70):
    """Old sepia studio portrait (270 x 370 px)."""
    w, h = 270, 370
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    rng = np.random.RandomState(seed)
    bg = 0.30 + 0.22 * (1 - np.hypot((xx - w / 2) / w, (yy - h / 2) / h) * 1.6)
    img = np.stack([bg * 0.85, bg * 0.7, bg * 0.5], -1)

    def ell(cx, cy, rx, ry):                              # crisp-edged ellipse mask
        d = np.hypot((xx - cx) / rx, (yy - cy) / ry)
        return np.clip((1.0 - d) * 9.0, 0, 1)

    body = ell(w / 2, h * 1.05, w * 0.55, h * 0.36)
    neck = ell(w / 2, h * 0.64, 22, 44)
    head = ell(w / 2, h * 0.44, 50 if not female else 45, 64)
    hair = ell(w / 2, h * 0.36, 55 if not female else 59, 44) * (yy < h * 0.37)
    cloth = np.array([0.07, 0.05, 0.04]) if not female else np.array([0.12, 0.08, 0.06])
    skin = np.array([0.86, 0.68, 0.5])
    def paint(img, mask, color):
        return img * (1 - mask[..., None]) + np.asarray(color) * mask[..., None]
    img = paint(img, body, cloth)
    img = paint(img, neck, skin * 0.8)
    shade = 0.78 + 0.22 * (1 - np.abs(xx - w / 2) / 62)
    img = paint(img, head, skin[None, None, :] * shade[..., None] if False else skin * 0.95)
    img = img * (1 - head[..., None] * (1 - shade[..., None]) * 0.6)
    img = paint(img, hair, (0.04, 0.03, 0.025))
    if female:                                              # hair bun
        img = paint(img, ell(w / 2, h * 0.24, 26, 22), (0.04, 0.03, 0.025))
    for ex in (-17, 17):                                    # eyes
        img = img * (1 - ell(w / 2 + ex, h * 0.44, 8, 3.5)[..., None] * 0.85)
    img = img * (1 - ell(w / 2, h * 0.31 + 0, 14, 2.5)[..., None] * 0.0)
    img = img * (1 - ell(w / 2, h * 0.52, 12, 3)[..., None] * 0.55)      # mouth
    img = img * (1 - ell(w / 2, h * 0.485, 4, 8)[..., None] * 0.18)      # nose shadow
    grain = np.random.RandomState(seed + 1).rand(h, w)[..., None]
    stain = fbm(h, w, 4, 3, seed + 2)[..., None]
    img = img * (0.85 + 0.3 * stain) * (0.93 + 0.14 * grain)
    img *= 1 - 0.55 * np.clip(np.hypot((xx - w / 2) / (w * 0.75), (yy - h / 2) / (h * 0.75)) - 0.55, 0, 1)[..., None]
    return save(f"portrait_{tag}.png", img)


def dirt_grass():
    """Packed earth with sparse grass patches, pebbles and fine speckle. 2 m repeat."""
    earth = col(112, 88, 64)
    m = fbm(S, S, 6, 4, 81)
    img = earth[None, None, :] * (0.7 + 0.5 * m[..., None])
    patch = fbm(S, S, 4, 3, 82)
    g = np.clip((patch - 0.56) * 6, 0, 1)[..., None]
    grass = col(66, 92, 46)[None, None, :] * (0.65 + 0.6 * fbm(S, S, 5, 40, 83)[..., None])
    img = img * (1 - 0.8 * g) + grass * (0.8 * g)
    rng = np.random.RandomState(84)
    for _ in range(260):                                   # pebbles and dark grit
        x, y, r = rng.randint(0, S), rng.randint(0, S), rng.randint(1, 3)
        tone = 0.45 + 0.7 * rng.rand()
        yy, xx = np.ogrid[:S, :S]
        d = (((xx - x + S // 2) % S - S // 2) ** 2 + ((yy - y + S // 2) % S - S // 2) ** 2)
        img[d <= r * r] = col(150, 138, 120) * tone
    img *= (0.9 + 0.2 * rng.rand(S, S))[..., None]
    return save("dirt_grass.png", img)


def thatch():
    """Straw thatch: many near-vertical golden strands with dark gaps. 0.8 m repeat."""
    rng = np.random.RandomState(91)
    img = np.zeros((S, S, 3)) + col(70, 54, 28)
    tone = fbm(S, S, 4, 6, 92)
    for _ in range(2600):
        x = rng.randint(0, S)
        y = rng.randint(0, S)
        ln = rng.randint(50, 160)
        ang = np.radians(90 + rng.randn() * 9)
        c = col(205, 172, 98) * (0.55 + 0.6 * rng.rand())
        for t in range(ln):
            xx = int(x + np.cos(ang) * t) % S
            yy = int(y + np.sin(ang) * t) % S
            img[yy, xx] = c
            img[yy, (xx + 1) % S] = c * 0.8
    img *= (0.7 + 0.5 * tone)[..., None]
    return save("thatch.png", img)


def fur():
    """Grayscale cat fur with soft tabby stripes (tinted per cat in Blender)."""
    n = fbm(S, S, 5, 3, 101)
    fine = fbm(S, S, 3, 40, 102)
    wob = fbm(S, S, 3, 4, 103)
    xx = np.tile(np.arange(S, dtype=float), (S, 1))
    stripes = 0.5 + 0.5 * np.sin((xx / S * 14 + wob * 3.0) * np.pi)
    g = 0.62 + 0.28 * (n - 0.5) + 0.12 * (fine - 0.5) - 0.22 * (stripes > 0.7) * (0.5 + n)
    g = np.clip(g, 0.15, 1.0)
    return save("fur.png", np.stack([g, g, g], -1))


def make_all():
    out = [floor_tile(), plaster(), wood(), wood("wood_dark.png", (70, 40, 24), 5, 61), roof_tile(), brick(), mat_weave(),
           portrait("a", False, 70), portrait("b", True, 80), dirt_grass(), thatch(), fur()]
    return out
