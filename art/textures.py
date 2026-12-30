"""Draws every texture of the dorm room (128 to 256 px, nothing downloaded).   python art/textures.py [sheet.png]"""
import os, sys, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT = ROOT + "/godot/art/tex"; F = ROOT + "/godot/fonts/"
rng = np.random.default_rng(7); DONE = []
def font(s, k="SemiBold"): return ImageFont.truetype(F + (f"BeVietnamPro-{k}.ttf" if k != "serif" else "CormorantGaramond.ttf"), s)
def vn(w, h, cx, cy):                      # tiling value noise 0..1
    g = rng.random((cy, cx)); y = np.arange(h) / h * cy; x = np.arange(w) / w * cx; yi, xi = y.astype(int), x.astype(int)
    fy, fx = (y - yi)[:, None], (x - xi)[None]; fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    a = lambda j, i: g[(yi + j) % cy][:, (xi + i) % cx]
    return (a(0,0)*(1-fx)+a(0,1)*fx)*(1-fy)+(a(1,0)*(1-fx)+a(1,1)*fx)*fy
def fbm(w, h, c=4, o=4, ax=1.0): return sum(vn(w, h, max(1, int(c * 2**i * ax)), max(1, c * 2**i)) * .5**i for i in range(o)) / sum(.5**i for i in range(o))
def hx(s): return np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], float)
def fill(w, h, c): return np.ones((h, w, 3)) * hx(c)
def tint(a, m, c, k=1.0): m = np.clip(m * k, 0, 1)[..., None]; return a * (1 - m) + hx(c) * m
def grain(a, s=7): return a + rng.normal(0, s, a.shape[:2])[..., None]
def img(a): return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))
def arr(i): return np.asarray(i.convert("RGB"), float)
def save(n, a, alpha=None):
    B = np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]) / 16 - .5
    if isinstance(a, Image.Image): a = arr(a)
    h, w = a.shape[:2]; assert max(h, w) <= 512, n
    a = np.clip(np.round((a + np.tile(B, (h//4+1, w//4+1))[:h, :w, None] * 8) / 8) * 8, 0, 255).astype("uint8")   # 15-bit colour, dithered
    i = Image.fromarray(a)
    if alpha is not None: i.putalpha(Image.fromarray((np.asarray(alpha) > .5).astype("uint8") * 255))
    i.save(f"{OUT}/{n}.png"); DONE.append(n)
def aged(a, k=.5, c="6b5230"):             # yellowed, spotted paper
    h, w = a.shape[:2]; a = tint(a, (fbm(w, h, 3) - .42) * 1.6, c, k); e = np.minimum.outer(np.minimum(np.arange(h), np.arange(h)[::-1]), np.minimum(np.arange(w), np.arange(w)[::-1]))
    return grain(tint(a, np.exp(-e / 5.0), "5a4424", k * .8), 4)
# ---------- surfaces ----------
def wall(n, top="cfc096", low="6f8570", hi="ddd3b4", waist=1.15, mould=.6, notes=True, brick=.86):
    """5 m of real old lime wall: many thin coats, damp from the floor, rain from above, hands and beds in between."""
    w, h = 512, 332; H = 3.25; ppm = h / H; yy = np.arange(h)[:, None] * np.ones((1, w)); u_ = yy / h
    a = fill(w, h, top); a = tint(a, fbm(w, h, 2, 5), hi, .8); a = tint(a, fbm(w, h, 5, 5) - .4, "a58f62", .9); a = tint(a, vn(w, h, 5, 90) - .55, "bfae84", .7)   # brush strokes
    if waist:
        y0 = int(h - waist * ppm); g = fill(w, h, low); g = tint(g, fbm(w, h, 3, 5), "53665a", .8); g = tint(g, fbm(w, h, 9, 3) - .5, "93a291", 1.1); m = np.clip((yy + (fbm(w, h, 24, 2) - .5) * 4 - y0) / 1.5, 0, 1)[..., None]; a = a * (1 - m) + g * m; a[y0-2:y0] = a[y0-2:y0] * .75
        a = tint(a, np.exp(-((yy - (y0 - 26)) / 26) ** 2) * fbm(w, h, 7, 4), "8d7b56", .55)                                                             # grease at shoulder height
    p = fbm(w, h, 5, 6) + np.clip(u_ - .55, 0, 1) * .22; e = fbm(w, h, 40, 2) * .03                                                                   # flakes: fine edges, a lit lip and a thin shadow
    for lim, c in ((.70, "d9d2bf"), (.755, "aaa08a"), (brick, "93604a")):
        m = (p + e > lim); a = tint(a, m * (.72 + .28 * fbm(w, h, 20, 3)), c); lip = m & ~np.roll(m, 1, 0); sh = m & ~np.roll(m, -1, 0); a[lip] *= .62; a[sh] *= 1.12
    a = tint(a, np.clip((u_ - .84) * 6, 0, 1) * (.35 + fbm(w, h, 8, 4)), "4b4535", .95)                                                                 # rising damp
    for _ in range(int(26 * mould) + 4):
        x = rng.integers(0, w); L = rng.integers(20, 190); sw = rng.uniform(1.5, 7); a = tint(a, np.exp(-((np.arange(w) - x) / sw) ** 2)[None] * np.clip(1 - yy / L, 0, 1) ** 1.5 * (.4 + fbm(w, h, 16, 3)), rng.choice(["4a432f", "5d5236", "3b3a2c"]), .5 * mould + .2)
    a = tint(a, np.clip(1 - yy / 30, 0, 1) * fbm(w, h, 10, 4) * 1.5, "35352a", mould); a = tint(a, (fbm(w, h, 50, 2) > .72) * np.clip(.5 - u_, 0, 1), "2f3026", mould * 1.4)
    i = img(a); d = ImageDraw.Draw(i)
    for _ in range(6):                                                                                                                                 # hair cracks
        x, y = rng.integers(0, w), rng.integers(0, h // 2); dx = rng.uniform(-1.5, 1.5)
        for _ in range(rng.integers(14, 50)): nx, ny = x + dx + rng.normal(0, 2), y + rng.integers(1, 6); d.line((x, y, nx, ny), fill=(112, 98, 74)); x, y = nx, ny
    y1 = int(h - (waist or .3) * ppm)
    for _ in range(46):
        x, y = rng.integers(4, w-10), rng.integers(70, y1)
        if rng.random() < .35: q = rng.integers(5, 13); d.rectangle((x, y, x+q, y+3), fill=(206, 196, 164))
        else: d.point((x, y), fill=(52, 42, 30)); d.line((x, y+1, x, y + rng.integers(2, 9)), fill=(150, 126, 86))
    for _ in range(50): x, y = rng.integers(0, w-20), rng.integers(y1+6, h-8); d.line((x, y, x + rng.integers(4, 26), y + rng.integers(-2, 3)), fill=tuple(int(v) for v in np.array(i.getpixel((int(x), int(y)))) * .8))
    if notes:
        for t in rng.permutation(["K47 đã ở đây", "Nhớ nhà quá", "T + H", "Trả tao 5 nghìn!", "còn 41 ngày", "Đói!!!", "HN 2003", "Sáng dậy đi!", "Quyết tâm qua môn Triết"])[:3]: d.text((rng.integers(6, w-130), rng.integers(110, y1-14)), str(t), font=font(9, "Regular"), fill=(128, 108, 78))
    save(n, grain(arr(i), 4))
def wood(n, base, dark, planks=4, wear=.5, w=256, h=256, paint=None):
    a = fill(w, h, base); gr = fbm(w, h, 2, 5, 18); a = tint(a, gr - .3, dark, 1.3); pw = w // planks
    for i in range(planks):
        a[:, i*pw:(i+1)*pw] = np.roll(a[:, i*pw:(i+1)*pw], rng.integers(h), 0) * rng.uniform(.82, 1.1); a[:, i*pw] *= .35; a[:, i*pw+1] *= 1.12
        for y in (6, h//2): 
            x = i*pw + pw//2; a[y:y+2, x:x+2] = 40
    if paint: m = (fbm(w, h, 9, 4) < .5 + (1 - wear) * .3)[..., None]; a = np.where(m, tint(fill(w, h, paint), fbm(w, h, 5), "202018", .35), a)
    save(n, grain(tint(a, fbm(w, h, 5, 4) - .5, "2a1c10", wear), 6))
def metal(n, c, rust=.66, w=128, h=128):
    a = tint(fill(w, h, c), fbm(w, h, 4), "2a2d29", .4); a = tint(a, fbm(w, h, 12, 3) - .55, "c8c4b4", .5); p = fbm(w, h, 12, 4); a[(p > rust-.02) & (p <= rust)] *= 1.15; a = tint(a, (p > rust) * (.6 + .4 * fbm(w, h, 20, 2)), "6a4530"); a = tint(a, p > rust + .06, "432a1c"); save(n, grain(a, 5))
def plain(n, c, d="201810", k=.35, w=128, h=128, g=6): save(n, grain(tint(fill(w, h, c), fbm(w, h, 4, 4), d, k), g))
def tiles(n, px, cols, grout, wear="4a4132", k=.7, broken=.1, pattern=None, stain=None, w=256):
    q = w // px; i = Image.new("RGB", (w, w)); d = ImageDraw.Draw(i)
    for ty in range(q):
        for tx in range(q):
            x, y = tx*px, ty*px; v = rng.uniform(.88, 1.06); c = tuple(int(np.clip(z * v, 0, 255)) for z in hx(cols[(tx + ty) % len(cols)])); d.rectangle((x, y, x+px-1, y+px-1), fill=c)
            if pattern:
                f = tuple(int(z * v) for z in hx(pattern)); r = px * .42
                for cx, cy in ((x, y), (x+px, y), (x, y+px), (x+px, y+px)): d.arc((cx-r, cy-r, cx+r, cy+r), 0, 360, fill=f, width=max(2, px//12))
                m = px / 2; d.polygon((x+m, y+m-px*.2, x+m+px*.2, y+m, x+m, y+m+px*.2, x+m-px*.2, y+m), outline=f)
            d.line((x, y, x+px-1, y), fill=tuple(int(z) for z in hx(grout))); d.line((x, y, x, y+px-1), fill=tuple(int(z) for z in hx(grout)))
            if rng.random() < broken: e = [(x+rng.integers(0, px), y), (x+rng.integers(2, px-2), y+rng.integers(2, px-2)), (x+rng.integers(0, px), y+px-1)]; d.line(e, fill=tuple(int(z*.7) for z in hx(grout)))
            elif rng.random() < broken * .5: o = rng.integers(0, 2); d.polygon((x+o*px, y, x+o*px+(px//3)*(1-2*o), y, x+o*px, y+px//3), fill=tuple(int(z*.8) for z in hx(grout)))
    a = arr(i); a = tint(a, fbm(w, w, 3, 6) - .3, wear, k * 1.3); a = tint(a, (fbm(w, w, 14, 3) - .5), "b9ab8c", .5)
    if stain: a = tint(a, (fbm(w, w, 5, 5) - .5) * 2, stain, .9)
    save(n, grain(a, 4))
def mat_sedge():
    a = fill(256, 256, "c4a862"); a *= (1 + .10 * np.sin(np.arange(256) * np.pi / 1.5))[:, None, None]; yy, xx = np.mgrid[:256, :256]
    red = ((np.abs(xx - 24) < 4) | (np.abs(xx - 232) < 4) | (np.abs(xx-36) < 1) | (np.abs(xx-220) < 1)); dm = (np.abs((xx-128)) + np.abs((yy % 64) - 32)); red |= (dm < 26) & (dm > 20) | (dm < 9); a = tint(a, red * (.6 + .4 * fbm(256, 256, 20, 2)), "8e2f24", .85)
    save("mat_sedge", grain(tint(a, fbm(256, 256, 4) - .5, "5a4422", 1.2), 7))
def cloth(n, c, kind="plain", c2="ffffff", c3="d04040"):
    w = 128; a = fill(w, w, c); yy, xx = np.mgrid[:w, :w]
    if kind == "stripe": a = tint(a, (xx % 16 < 5), c2); a = tint(a, (xx % 32 == 10), c3)
    if kind == "check": a = tint(a, (xx % 32 < 12), c2, .5); a = tint(a, (yy % 32 < 12), c2, .5); a = tint(a, (xx % 32 == 22) | (yy % 32 == 22), c3, .7)
    i = img(a); d = ImageDraw.Draw(i)
    if kind == "flower":
        for k in range(18):
            x, y = (k % 4) * 32 + (k // 4 % 2) * 16 + rng.integers(-3, 4), (k // 4) * 26 + 8; r = rng.integers(5, 8)
            for ox in (-w, 0, w):
                for q in range(5): px, py = x + ox + r * np.cos(q * 1.257), y + r * np.sin(q * 1.257); d.ellipse((px-4, py-4, px+4, py+4), fill=tuple(int(v) for v in hx(c3 if k % 3 else c2)))
                d.ellipse((x+ox-3, y-3, x+ox+3, y+3), fill=(230, 190, 70)); d.line((x+ox+r+3, y+4, x+ox+r+9, y+9), fill=(60, 100, 60), width=3)
    a = arr(i) * (1 + .22 * (fbm(w, w, 4, 3, .6) - .5) * 2)[..., None]; a *= (1 + .05 * ((xx + yy) % 2 * 2 - 1))[..., None]; save(n, grain(a, 5))
def net():
    yy, xx = np.mgrid[:64, :64]; al = ((xx % 4 == 0) | (yy % 4 == 0)) & (rng.random((64, 64)) > .06); save("net", grain(fill(64, 64, "b9c6b4"), 10), al)
def glass(): a = tint(fill(128, 128, "b8c2a4"), fbm(128, 128, 3), "7c8a6c", .8); save("glass", grain(a, 5))
# ---------- printed things ----------
def page(w, h, c): i = Image.new("RGB", (w, h), tuple(int(v) for v in hx(c))); return i, ImageDraw.Draw(i)
def lines(d, x, y, w, n, gap=5, c=(70, 62, 52)):
    for k in range(n): d.line((x, y + k*gap, x + int(w * rng.uniform(.6, 1)), y + k*gap), fill=c)
def ctext(d, cx, y, t, f, c): d.text((cx - d.textlength(t, font=f) / 2, y), t, font=f, fill=c)
def rules():
    i, d = page(192, 256, "e4d9b8"); r = (150, 30, 24); k = (40, 34, 30); d.rectangle((4, 4, 187, 251), outline=r, width=2); ctext(d, 96, 9, "KÝ TÚC XÁ HÀ THÀNH", font(10), k); ctext(d, 96, 24, "NỘI QUY", font(24), r)
    for n, t in enumerate(["Không đun nấu trong phòng.", "Không câu móc điện.", "Tắt đèn trước 23 giờ.", "Không nuôi chó, mèo.", "Không tiếp khách sau 21 giờ.", "Không gây ồn ào ban đêm.", "Giữ gìn vệ sinh chung.", "Ai vi phạm lau cầu thang", "một tuần."]): d.text((13, 60 + n * 18), (f"{n+1}. " if n < 8 else "    ") + t, font=font(11, "Medium"), fill=k)
    d.text((112, 229), "Ban quản lý", font=font(10), fill=k); d.ellipse((96, 214, 134, 252), outline=(190, 50, 40), width=2); save("p_rules", aged(arr(i)))
def calendar():
    i, d = page(192, 256, "ece4cc"); r = (184, 32, 28); k = (36, 34, 40)
    d.rectangle((0, 0, 191, 92), fill=(74, 110, 92)); d.polygon((0, 92, 50, 34, 92, 70, 134, 22, 191, 84, 191, 92), fill=(46, 78, 66)); d.ellipse((140, 10, 166, 36), fill=(240, 206, 120)); d.rectangle((0, 78, 191, 92), fill=(150, 140, 74))
    for x in range(6, 190, 11): d.line((x, 91, x+3, 80), fill=(210, 190, 90), width=2)
    ctext(d, 96, 96, "THÁNG 9 - 2006", font(17), r); ctext(d, 96, 117, "Bính Tuất, tháng Bảy nhuận", font(9, "Medium"), k)
    for c, t in enumerate(["T2", "T3", "T4", "T5", "T6", "T7", "CN"]): ctext(d, 19 + c*26, 131, t, font(10), r if c == 6 else k)
    for s in range(1, 31):                     # 1 Sept 2006 is a Friday, the 9th day of the leap seventh month
        q = s + 3; c, l = q % 7, q // 7; x, y = 19 + c*26, 145 + l*21; lu = s + 8 if s <= 21 else s - 21; ctext(d, x, y, str(s), font(12), r if c == 6 or s == 2 else k); d.text((x+4, y+11), str(lu), font=font(7, "Medium"), fill=(120, 90, 60))
        if s < 4: d.line((x-7, y+3, x+8, y+15), fill=(60, 70, 150), width=1)
        if s == 7: d.ellipse((x-12, y-1, x+13, y+20), outline=(30, 40, 150), width=2)
    save("p_calendar", aged(arr(i), .35))
def newspaper(n):
    i, d = page(256, 256, "cfc6a8"); k = (38, 36, 34); f = font(22); ctext(d, 128, 4, ["TIN HÀ THÀNH", "THỂ THAO MỚI", "NHỊP PHỐ", "ĐỌC CUỐI TUẦN"][n], f, (130, 26, 22) if n % 2 else k); d.line((6, 34, 250, 34), fill=k, width=2); y = 40
    heads = ["Giá thịt lợn tăng nhẹ", "Đội bóng nhà lại hòa", "Mưa lớn trên diện rộng", "Khai trường năm học mới", "Chợ đêm mở lại", "Bí quyết nấu phở", "Tìm mèo lạc, hậu tạ", "Tàu Thống Nhất trễ giờ"]
    for r in range(3):
        for c in range(2): 
            x = 8 + c*124; ctext(d, x+58, y, heads[(n*3 + r*2 + c) % 8], font(9), k)
            if (r + c + n) % 3 == 0: d.rectangle((x, y+15, x+112, y+48), fill=(120, 116, 104)); d.polygon((x, y+48, x+30, y+24, x+60, y+40, x+90, y+20, x+112, y+48), fill=(70, 68, 62)); lines(d, x, y+53, 112, 3, 4)
            else: lines(d, x, y+15, 54, 12, 4); lines(d, x+58, y+15, 54, 12, 4)
        y += 71
    save(f"p_news{n}", aged(arr(i), .6))
def posters():
    i, d = page(192, 256, "2f5e8c"); d.rectangle((0, 170, 191, 255), fill=(66, 122, 54)); d.rectangle((0, 120, 191, 170), fill=(40, 44, 66)); [d.point((rng.integers(0, 192), rng.integers(122, 168)), fill=tuple(int(v) for v in rng.integers(120, 255, 3))) for _ in range(900)]
    d.rectangle((78, 104, 114, 164), fill=(196, 34, 30)); d.ellipse((84, 76, 108, 104), fill=(196, 146, 106)); d.pieslice((82, 72, 110, 98), 180, 360, fill=(26, 20, 18)); d.line((80, 110, 44, 78), fill=(196, 146, 106), width=9); d.line((112, 110, 150, 82), fill=(196, 146, 106), width=9); d.rectangle((80, 164, 112, 188), fill=(240, 240, 236)); d.line((87, 188, 82, 232), fill=(196, 146, 106), width=10); d.line((105, 188, 118, 230), fill=(196, 146, 106), width=10); d.ellipse((126, 216, 150, 240), fill=(236, 236, 230), outline=(20, 20, 20)); ctext(d, 97, 120, "9", font(26), (250, 220, 70)); ctext(d, 96, 8, "VÀO!!!", font(38), (250, 214, 60)); save("p_football", aged(arr(i), .3))
    i, d = page(192, 256, "b8324a"); [d.pieslice((-60, -10, 252, 302), a, a+11, fill=(214, 84, 84)) for a in range(0, 360, 22)]; d.ellipse((48, 52, 144, 168), fill=(24, 18, 22)); d.ellipse((64, 70, 128, 152), fill=(232, 190, 158)); d.pieslice((58, 60, 134, 124), 180, 360, fill=(24, 18, 22)); [d.ellipse((x, 104, x+9, 110), fill=(24, 18, 22)) for x in (78, 105)]; d.arc((84, 118, 108, 138), 20, 160, fill=(150, 30, 40), width=3); d.rectangle((44, 166, 148, 210), fill=(238, 206, 90)); d.line((146, 186, 116, 146), fill=(40, 40, 44), width=7); d.ellipse((104, 132, 122, 150), fill=(110, 110, 116)); ctext(d, 96, 8, "MỸ HẰNG", font(28), (255, 240, 200)); ctext(d, 96, 214, "Tình ca mùa thu", font(16), (255, 240, 200)); ctext(d, 96, 235, "Băng cassette tập 4", font(10, "Medium"), (250, 220, 190)); save("p_singer", aged(arr(i), .3))
    i, d = page(256, 192, "c9d8d2"); d.rectangle((3, 3, 252, 188), outline=(60, 70, 80)); ctext(d, 128, 6, "BẢN ĐỒ LỄ HỘI MIỀN BẮC", font(12), (150, 30, 26)); pts = [(40, 40), (90, 26), (150, 34), (200, 50), (226, 90), (190, 110), (168, 140), (150, 180), (110, 176), (120, 140), (80, 120), (46, 90)]; d.polygon(pts, fill=(196, 188, 126), outline=(90, 80, 50))
    for q in range(12): a, b = pts[q], pts[(q*5+3) % 12]; d.line((*a, *b), fill=(150, 150, 110))
    for q in range(16): x, y = rng.integers(70, 190), rng.integers(48, 130); d.ellipse((x-2, y-2, x+2, y+2), fill=(170, 40, 34)); d.line((x+4, y, x+18, y), fill=(60, 50, 40))
    d.ellipse((60, 52, 82, 74), outline=(40, 50, 160), width=2); d.text((84, 54), "?", font=font(14), fill=(40, 50, 160)); save("p_map", aged(arr(i), .4))
def small_papers():
    i, d = page(128, 128, "e8dfc4"); [d.line((0, y, 127, y), fill=(150, 170, 200)) for y in range(14, 128, 9)]; d.line((16, 0, 16, 127), fill=(200, 90, 90)); [d.text((20, 6 + n*18), t, font=font(10, "Regular"), fill=(34, 44, 130)) for n, t in enumerate(["Lịch trực phòng", "T2 Long", "T3 Dũng", "T4 Tuấn (ngủ)", "T5 Dũng", "T6 Long", "T7 Dũng ???"])]; save("p_duty", aged(arr(i), .3))
    i, d = page(128, 128, "e6d8a8"); ctext(d, 64, 8, "BẢNG NỢ", font(18), (150, 30, 26)); [d.text((8, 38 + n*20), t, font=font(11, "Regular"), fill=(40, 40, 60)) for n, t in enumerate(["Tuấn: 15.000đ", "Long: 7.000đ", "Dũng: 2 gói mì", "Tuấn: thêm 20.000đ"])]; save("p_debt", aged(arr(i), .3))
    i, d = page(128, 128, "f0ead8"); d.rectangle((6, 6, 121, 100), fill=(120, 112, 92)); d.rectangle((6, 72, 121, 100), fill=(84, 78, 62)); d.polygon((20, 46, 64, 22, 108, 46), fill=(92, 52, 38)); d.rectangle((28, 46, 100, 74), fill=(150, 124, 84))
    for x, h, c in ((44, 40, (90, 40, 50)), (66, 24, (200, 200, 190)), (82, 30, (60, 80, 110))): d.rectangle((x-5, 92-h+8, x+5, 92), fill=c); d.ellipse((x-4, 92-h, x+4, 92-h+9), fill=(206, 164, 124))
    d.line((26, 6, 26, 100), fill=(230, 224, 206), width=2); d.rectangle((6, 6, 24, 100), fill=(196, 186, 162)); save("p_family", aged(arr(i), .45))
    i, d = page(128, 160, "b3222a"); [ctext(d, 64, 10 + n*48, t, font(26), (240, 200, 80)) for n, t in enumerate(["GIẤY", "KHEN", "2004"])]; d.rectangle((3, 3, 124, 156), outline=(240, 200, 80), width=2); save("p_merit", aged(arr(i), .25))
    i, d = page(128, 160, "e8e0c8"); [d.text((8, 6 + n*15), t, font=font(9, "Medium"), fill=(40, 40, 60)) for n, t in enumerate(["THỜI KHÓA BIỂU", "T2  Nghi lễ vòng đời", "      7h30  P.204", "T3  Lịch sử VN", "T4  Hán Nôm 2", "T5  Bảo tàng học", "T6  Thực địa", "", "Đề cương: HẠN 15/9"])]; d.line((8, 141, 112, 141), fill=(190, 40, 30), width=2); save("p_timetable", aged(arr(i), .3))
    i, d = page(128, 64, "d8c08a"); d.rectangle((0, 0, 127, 63), outline=(140, 110, 60)); d.text((8, 10), "Dũng ơi,", font=font(12), fill=(50, 40, 60)); d.text((8, 30), "tối ra quán net nhé", font=font(9, "Regular"), fill=(50, 40, 60)); save("p_note", aged(arr(i), .3))
def books():                                # atlas: 8 spines above, 4 covers below
    i = Image.new("RGB", (256, 256)); d = ImageDraw.Draw(i); cs = ["7a2a24", "2c4a6a", "c2a050", "3f6a4a", "6a4a78", "c8bfa4", "a85a2c", "26323a"]
    for n, (c, t) in enumerate(zip(cs, ["Việt Nam phong tục", "Hán Nôm cơ sở", "Lễ hội cổ truyền", "Tín ngưỡng dân gian", "Kinh Dịch", "Truyện Kiều", "Tranh Đông Hồ", "Từ điển Hán Việt"])):
        x = n*32; d.rectangle((x, 0, x+31, 127), fill=tuple(int(v) for v in hx(c))); lt = (236, 220, 170) if n not in (2, 5) else (60, 40, 26); d.rectangle((x, 6, x+31, 9), fill=lt); d.rectangle((x, 118, x+31, 121), fill=lt); s = Image.new("L", (106, 18), 0); ImageDraw.Draw(s).text((3, 1), t, font=font(10), fill=255); s = s.rotate(-90, expand=True); i.paste(Image.new("RGB", s.size, lt), (x+7, 11), s)
    for n, (c, t1, t2) in enumerate([("7a2a24", "NGHI LỄ", "VÒNG ĐỜI"), ("2c4a6a", "HÁN NÔM", "CƠ SỞ"), ("3f6a4a", "VỞ", "Tạ Văn Dũng"), ("c2a050", "TRUYỆN", "CƯỜI")]):
        x = n*64; d.rectangle((x, 128, x+63, 255), fill=tuple(int(v) for v in hx(c))); d.rectangle((x+4, 132, x+59, 251), outline=(236, 220, 170)); ctext(d, x+32, 146, t1, font(12), (240, 226, 180)); ctext(d, x+32, 162, t2, font(9 if len(t2) > 8 else 11), (240, 226, 180)); d.ellipse((x+18, 190, x+46, 218), outline=(240, 226, 180), width=2); d.ellipse((x+26, 198, x+38, 210), fill=(240, 226, 180))
    save("books", aged(arr(i), .35)); i, d = page(64, 64, "ddd2b0"); [d.line((0, y, 63, y), fill=(178, 164, 130)) for y in range(0, 64, 3)]; save("pages", grain(arr(i), 6))
def labels():                               # atlas 4 x 4 of small printed things, 64 px each
    i = Image.new("RGB", (256, 256), (200, 190, 160)); d = ImageDraw.Draw(i)
    def cell(n, c): x, y = n % 4 * 64, n // 4 * 64; d.rectangle((x, y, x+63, y+63), fill=tuple(int(v) for v in hx(c))); return x, y
    W = (250, 240, 214)
    x, y = cell(0, "c8342a"); ctext(d, x+32, y+4, "MÌ TÔM", font(13), (252, 220, 80)); ctext(d, x+32, y+20, "Cua Vàng", font(10), W); d.ellipse((x+12, y+36, x+52, y+60), fill=(240, 200, 100)); [d.arc((x+16+k*4, y+38, x+34+k*4, y+56), 0, 300, fill=(190, 120, 40)) for k in range(4)]
    x, y = cell(1, "2c6a44"); ctext(d, x+32, y+8, "TRÀ", font(20), (250, 220, 120)); ctext(d, x+32, y+38, "Thái Nguyên", font(8), W)
    x, y = cell(2, "7a3414"); ctext(d, x+32, y+8, "NƯỚC", font(12), W); ctext(d, x+32, y+24, "MẮM", font(16), (250, 210, 90)); ctext(d, x+32, y+46, "loại ngon", font(8), W)
    x, y = cell(3, "c03020"); ctext(d, x+32, y+8, "TƯƠNG", font(13), W); ctext(d, x+32, y+26, "ỚT", font(20), (250, 220, 90))
    x, y = cell(4, "e4e0d4"); d.ellipse((x+3, y+3, x+60, y+60), fill=(236, 232, 214), outline=(40, 40, 44), width=3); [d.line((x+32+22*np.cos(q*.5236), y+32+22*np.sin(q*.5236), x+32+26*np.cos(q*.5236), y+32+26*np.sin(q*.5236)), fill=(30, 30, 30), width=2) for q in range(12)]; d.line((x+32, y+32, x+34, y+48), fill=(20, 20, 20), width=3); d.line((x+32, y+32, x+46, y+17), fill=(20, 20, 20), width=2)
    x, y = cell(5, "3a5a9a"); ctext(d, x+32, y+6, "Kem", font(13), W); ctext(d, x+32, y+22, "Răng Trắng", font(9), W); d.arc((x+14, y+30, x+50, y+56), 10, 170, fill=W, width=4)
    x, y = cell(6, "d8d0bc"); d.rectangle((x+4, y+4, x+59, y+16), fill=(60, 60, 64)); [d.ellipse((x+6+k*14, y+24, x+16+k*14, y+34), fill=(40, 40, 44)) for k in range(4)]; d.rectangle((x+6, y+42, x+58, y+56), fill=(120, 116, 104)); [d.line((x+8, y+44+k*3, x+56, y+44+k*3), fill=(50, 50, 50)) for k in range(4)]
    x, y = cell(7, "b98d5a"); ctext(d, x+32, y+10, "HÀNG", font(13), (80, 50, 26)); ctext(d, x+32, y+26, "DỄ VỠ", font(14), (150, 30, 24)); d.line((x+30, y, x+30, y+63), fill=(200, 180, 130), width=3)
    x, y = cell(8, "e6e6e0"); d.rectangle((x+5, y+5, x+58, y+58), outline=(150, 150, 144)); [(d.ellipse((x+18+k*18, y+22, x+24+k*18, y+28), fill=(30, 30, 30)), d.ellipse((x+18+k*18, y+36, x+24+k*18, y+42), fill=(30, 30, 30))) for k in range(2)]
    x, y = cell(9, "26282c"); d.rectangle((x+8, y+6, x+55, y+30), fill=(134, 160, 104)); d.text((x+18, y+10), "6:10", font=font(11), fill=(30, 40, 24)); [d.rectangle((x+8+k%3*17, y+34+k//3*8, x+21+k%3*17, y+39+k//3*8), fill=(170, 170, 164)) for k in range(9)]
    x, y = cell(10, "f0ece0"); d.rectangle((x, y, x+63, y+12), fill=(180, 34, 30)); d.text((x+4, y+1), "THẺ SV", font=font(8), fill=W); d.rectangle((x+4, y+18, x+24, y+44), fill=(120, 150, 180)); d.ellipse((x+9, y+22, x+19, y+34), fill=(206, 164, 124)); d.text((x+27, y+18), "Tạ Văn", font=font(8), fill=(30, 30, 40)); d.text((x+27, y+28), "Dũng", font=font(8), fill=(30, 30, 40)); lines(d, x+5, y+50, 50, 2)
    x, y = cell(11, "b41e24"); ctext(d, x+32, y+8, "BÁNH", font(13), (250, 220, 90)); ctext(d, x+32, y+26, "QUY BƠ", font(13), (250, 220, 90)); d.rectangle((x+8, y+48, x+56, y+58), fill=(240, 200, 120))
    x, y = cell(12, "f2f0ea"); ctext(d, x+32, y+2, "帥", ImageFont.truetype("C:/Windows/Fonts/simsun.ttc", 1) if False else font(1), W); d.ellipse((x+4, y+4, x+59, y+59), outline=(180, 34, 30), width=3); d.line((x+20, y+32, x+44, y+32), fill=(180, 34, 30), width=4); d.line((x+32, y+18, x+32, y+48), fill=(180, 34, 30), width=4)
    x, y = cell(13, "d8b070"); [d.line((x+8+k*6, y+6, x+8+k*6, y+57), fill=(60, 40, 24)) for k in range(9)]; [d.line((x+8, y+6+k*6, x+56, y+6+k*6), fill=(60, 40, 24)) for k in range(4)]; [d.line((x+8, y+33+k*6, x+56, y+33+k*6), fill=(60, 40, 24)) for k in range(5)]
    x, y = cell(14, "3a3a40"); d.ellipse((x+6, y+6, x+57, y+57), fill=(90, 90, 96)); d.ellipse((x+22, y+22, x+41, y+41), fill=(50, 50, 54)); [d.arc((x+10+k*4, y+10+k*4, x+53-k*4, y+53-k*4), 0, 360, fill=(60, 60, 64)) for k in range(4)]
    x, y = cell(15, "3f6a9a"); ctext(d, x+32, y+6, "BỘT GIẶT", font(11), W); ctext(d, x+32, y+24, "Sáng", font(18), (250, 226, 90)); d.ellipse((x+20, y+48, x+28, y+56), fill=W); d.ellipse((x+34, y+50, x+40, y+56), fill=W)
    save("labels", grain(tint(arr(i), fbm(256, 256, 5) - .5, "4a3a20", .9), 5))
def backdrops():
    w, h = 256, 128; yy = np.arange(h)[:, None] / h * np.ones((1, w)); a = fill(w, h, "f0d8a0") * (1 - yy[..., None]*.0); a = tint(a, 1 - yy*1.3, "b9c4b4", .8); i = img(a); d = ImageDraw.Draw(i)
    for x in range(-5, 256, 27):
        t = rng.integers(40, 74); c = rng.choice(["b09468", "a08660", "8f7c5e", "b7a27c", "9a6e50"]); d.rectangle((x, t, x+26, 127), fill=tuple(int(v) for v in hx(c))); d.rectangle((x, t, x+26, t+3), fill=(110, 78, 56))
        for wy in range(t+9, 122, 15):
            for wx in (x+4, x+15): d.rectangle((wx, wy, wx+6, wy+8), fill=(62, 60, 52) if rng.random() < .7 else (92, 110, 100)); d.line((wx, wy+9, wx+6, wy+9), fill=(190, 170, 130))
        if rng.random() < .6: d.rectangle((x+7, t-9, x+16, t), fill=(150, 156, 156)); d.line((x+20, t, x+20, t-17), fill=(60, 56, 50)); d.line((x+16, t-15, x+24, t-15), fill=(60, 56, 50))
    for _ in range(420):                     # a tree close to the window
        x, y = 200 + rng.normal(0, 26), 58 + rng.normal(0, 22); r = rng.integers(2, 6); c = hx(rng.choice(["3c5230", "4c6638", "5f7a40", "2e4028"])); d.ellipse((x-r, y-r*.7, x+r, y+r*.7), fill=tuple(int(v) for v in c))
    for k in range(3): d.line([(q, 24+k*7 + int(9*np.sin(q/256*np.pi))) for q in range(0, 257, 16)], fill=(44, 40, 36))
    save("back_city", grain(arr(i), 4))
    i, d = page(256, 128, "c9ad74"); 
    for f in range(3):
        y = f*43; d.rectangle((0, y, 255, y+42), fill=(188, 158, 98)); d.rectangle((0, y+30, 255, y+42), fill=(150, 126, 82)); d.rectangle((0, y, 255, y+3), fill=(100, 82, 56))
        for x in range(0, 256, 32): d.rectangle((x+4, y+8, x+13, y+30), fill=(66, 84, 64)); d.rectangle((x+17, y+10, x+28, y+23), fill=(56, 52, 42)); d.rectangle((x, y, x+2, y+42), fill=(134, 110, 70)); d.line((x+4, y+27, x+30, y+27), fill=(90, 90, 84))
        for _ in range(15): x = rng.integers(3, 246); c = tuple(int(v) for v in hx(rng.choice(["d8d4c8", "b83a34", "3a5a8a", "6a8a5a", "caa24a"]))); d.rectangle((x, y+22, x+rng.integers(5, 9), y+22+rng.integers(6, 11)), fill=c)
    save("back_dorm", grain(tint(arr(i), fbm(256, 128, 6) - .4, "4c3e26", 1), 5))
def more():
    # facade: ochre lime with black mould under every ledge (as on the real blocks)
    wall("facade", "b8965a", hi="c8ab74", waist=0, mould=2.2, notes=False, brick=.9); plain("black_water", "26302b", "10150f", .8); wall("gallery", "d5cbb0", "7d8f80", "e2dccb", 1.0, .8); wall("wash_wall", "c4c0a8", "7d8f80", "d2cfbe", 0, 1.4, False)
    tiles("floor", 32, ["b5a88c"], "6f6551", pattern="8a6353", k=.85); tiles("tile_plain", 32, ["bdb49c", "b6ac93"], "7b715c", k=.8, broken=.16); tiles("tile_wet", 16, ["9c8f7a", "8b7f6b", "a59a85"], "4c4538", k=.9, stain="3a4032"); tiles("tile_white", 32, ["d6d6c8"], "8a7f62", "8a7a4c", .55, .12, stain="93814e")
    a = tint(fill(256, 256, "8f8a7a"), fbm(256, 256, 3, 6), "6a6555", 1); a = tint(a, fbm(256, 256, 9, 4) - .5, "3f4434", 1.4); i = img(a); d = ImageDraw.Draw(i); [d.line(((k*128, 0), (k*128, 255)), fill=(66, 62, 50), width=2) or d.line(((0, k*128), (255, k*128)), fill=(66, 62, 50), width=2) for k in range(2)]; save("yard", grain(arr(i), 6))
    a = tint(fill(256, 256, "a19a88"), fbm(256, 256, 4, 5), "7b7462", 1); m = rng.random((256, 256)); a[m > .93] = hx("5a5448"); a[m < .05] = hx("d0c8b4"); save("granito", grain(tint(a, fbm(256, 256, 3, 4) - .45, "3f392c", 1), 4))
    yy, xx = np.mgrid[:64, :64]; c = np.hypot(xx - 32, yy - 32); q = np.minimum.reduce([np.hypot(xx - X, yy - Y) for X in (0, 64) for Y in (0, 64)]); al = (xx < 5) | (xx > 58) | (yy < 5) | (yy > 58) | ((c > 11) & (c < 16)) | ((q > 24) & (q < 29)); save("vent", grain(tint(fill(64, 64, "b9ae90"), fbm(64, 64, 3, 3), "6d6650", .9) * np.where(yy % 64 < 3, .7, 1)[..., None], 6), al)
    i = Image.new("RGBA", (256, 256), (60, 80, 44, 0)); d = ImageDraw.Draw(i)                    # leaves of the bang tree: broad, on layered twigs
    for _ in range(300):
        x, y = rng.normal(128, 52), rng.normal(128, 40); r = rng.uniform(7, 14); t = rng.uniform(0, 6.3); c = hx(rng.choice(["4d6237", "5f7541", "3a4d2c", "75854a", "8a6a3a" if rng.random() < .3 else "566b3c"])); P = [(x + r*np.cos(t+k)*(1 if k % 3.14 < 1.6 else .5), y + r*np.sin(t+k)*.6) for k in np.arange(0, 6.2, .8)]; d.polygon(P, fill=tuple(int(v) for v in c) + (255,))
    save("leaves", arr(i), np.asarray(i)[..., 3] / 255); a = tint(fill(128, 128, "6d6150"), vn(128, 128, 14, 4), "3a3228", 1); save("bark", grain(tint(a, fbm(128, 128, 5) - .5, "8f927c", 1), 7))
    i = Image.new("RGB", (256, 256), (40, 66, 88)); d = ImageDraw.Draw(i)                        # enamel plates, 4 x 4
    for k, t in enumerate(["201", "202", "203", "204", "101", "102", "103", "104", "301", "302", "303", "304", "B4", "WC", "BẢO VỆ", "TẦNG 4"]): x, y = k%4*64, k//4*64; d.rectangle((x+2, y+14, x+61, y+49), fill=(38, 62, 92) if k != 13 else (120, 40, 34), outline=(206, 204, 190)); ctext(d, x+32, y+(18 if len(t) < 4 else 24), t, font(20 if len(t) < 4 else 12), (222, 220, 206))
    save("plates", aged(arr(i), .3))
    i, d = page(256, 192, "5c6b52"); d.rectangle((0, 0, 255, 191), outline=(90, 60, 36), width=7); ctext(d, 128, 9, "BẢNG TIN KTX NHÀ B4", font(13), (224, 214, 180))
    for k, (t, x, y, w, h) in enumerate((("LỊCH CẮT NƯỚC", 12, 32, 76, 70), ("Thu tiền điện", 96, 30, 64, 54), ("Tìm người ở ghép", 168, 34, 72, 60), ("BÓNG ĐÁ B4 - B5", 14, 110, 84, 66), ("Nhặt được thẻ SV", 106, 94, 66, 76), ("Giữ yên lặng sau 23h", 180, 104, 62, 74))): d.rectangle((x, y, x+w, y+h), fill=tuple(int(v) for v in hx(["e2dcc8", "d9cfa6", "dcd6cc", "c9d3cf", "e6dfc2", "d8c4b4"][k]))); d.text((x+3, y+4), t, font=font(7, "Medium"), fill=(60, 30, 26)); lines(d, x+4, y+18, w-10, (h-20)//5)
    save("p_board", aged(arr(i), .25))
    i, d = page(128, 128, "a8322a"); g = (206, 164, 74)                                          # double happiness, drawn stroke by stroke
    for ox in (14, 68):
        for y, a_, b_ in ((22, 2, 44), (34, 8, 38), (46, 6, 40), (60, 6, 40), (74, 0, 46), (88, 8, 38), (106, 8, 38)): d.line((ox+a_, y, ox+b_, y), fill=g, width=4)
        d.line((ox+23, 12, ox+23, 34), fill=g, width=4)
        for y0, y1 in ((46, 60), (88, 106)): d.line((ox+8, y0, ox+8, y1), fill=g, width=4); d.line((ox+38, y0, ox+38, y1), fill=g, width=4)
        d.line((ox+14, 62, ox+18, 72), fill=g, width=4); d.line((ox+32, 62, ox+28, 72), fill=g, width=4)
    save("p_hy", aged(arr(i), .7)); i, d = page(128, 96, "1c2422"); [d.line((0, y, 127, y), fill=(34, 44, 42)) for y in range(0, 96, 2)]; d.ellipse((20, 10, 60, 40), fill=(52, 64, 60)); save("tv", grain(arr(i), 6))
    i, d = page(128, 64, "e6e0cc"); [(d.rectangle((k*16+1, 4, k*16+14, 58), fill=(236, 232, 218), outline=(120, 110, 90)), d.text((k*16+3, 6), t, font=font(8), fill=(160, 40, 34) if k % 2 else (30, 30, 34))) for k, t in enumerate(["A", "K", "7", "9", "10", "Q", "2", "3"])]; save("cards", aged(arr(i), .3))
    a = fill(256, 192, "c09d5c"); a = tint(a, fbm(256, 192, 4, 5), "a08247", 1); yy = np.arange(192)[:, None] * np.ones((1, 256)); a = tint(a, np.exp(-(yy % 64) / 9.0) * fbm(256, 192, 12, 3), "2f2c20", 1.3); i = img(a); d = ImageDraw.Draw(i)       # block across the yard: three floors, two bays
    for f in range(3):
        y = f*64; d.rectangle((0, y, 255, y+3), fill=(150, 144, 124)); d.rectangle((0, y+40, 255, y+42), fill=(160, 152, 130))
        for x in range(0, 256, 64):
            d.rectangle((x+9, y+10, x+59, y+39), fill=(58, 52, 40)); d.rectangle((x+13, y+15, x+23, y+39), fill=(74, 54, 38)); d.rectangle((x+30, y+18, x+46, y+32), fill=(44, 46, 40)); d.line((x+9, y+16, x+59, y+17), fill=(120, 116, 104)); q = x+11
            while q < x+55:
                z = rng.integers(3, 8)
                if rng.random() < .8: d.rectangle((q, y+17, q+z-1, y+17+rng.integers(8, 18)), fill=tuple(int(v*.8) for v in hx(rng.choice(["d8d4c8", "8a3a34", "3a4a68", "2c2c30", "7a8a6a", "b8a070", "c8c4bc"]))))
                q += z
    save("back_block", grain(arr(i), 5)); plain("coal", "3a3632", "14120f", 1); plain("soot", "2a2621", "120f0c", 1); plain("terracotta", "96583c", "4a3024", .7); plain("tin_roof", "8d9089", "5a4836", .9)
def decals():
    for n in range(3):
        f = fbm(128, 128, 3, 5); yy, xx = np.mgrid[:128, :128] / 64 - 1; r = np.hypot(xx, yy); m = (f + (1 - r) * .5) > .74 ; save(f"stain{n}", grain(fill(128, 128, ["3a2c1c", "2c3020", "4a3420"][n]), 6), m & (rng.random((128, 128)) > .35))
def shirt():                                 # white polo: red collar, sleeve edges, bronze-drum badge
    i, d = page(128, 128, "e9e6dc"); r = (178, 32, 30); d.rectangle((44, 0, 84, 9), fill=r); d.line((64, 8, 64, 34), fill=(180, 176, 166), width=2); [d.ellipse((62, y, 66, y+4), fill=(120, 116, 110)) for y in (15, 25)]; d.rectangle((0, 40, 4, 62), fill=r); d.rectangle((123, 40, 127, 62), fill=r)
    d.ellipse((80, 26, 98, 44), fill=(190, 140, 60), outline=r); d.ellipse((86, 32, 92, 38), fill=(240, 210, 120)); [d.line((89, 35, 89+8*np.cos(k*.785), 35+8*np.sin(k*.785)), fill=(240, 210, 120)) for k in range(8)]
    save("polo", grain(arr(i) * (1 + .16 * (fbm(128, 128, 3, 3, 2) - .5) * 2)[..., None], 4))
if __name__ == "__main__":
    for n in ("wall_l", "wall_r", "wall_b", "wall_f"): wall(n)
    a = tint(fill(256, 256, "bfb9a4"), fbm(256, 256, 3, 6), "a39a80", 1); p = fbm(256, 256, 3, 6); a = tint(a, np.clip((p - .5) * 5, 0, 1), "7a7058", .55); a = tint(a, p > .68, "8e8873", .9); a[(p > .674) & (p < .68)] *= .7; save("ceiling", grain(a, 4)); more()
    mat_sedge(); net(); glass(); decals(); shirt(); wood("wood", "8a6036", "4a2e18"); wood("wood_dark", "5a3a22", "2a180e", 3, .4); wood("wood_green", "8a6a42", "4a3420", 4, .5, paint="4c6e58"); wood("wood_pale", "b08a56", "7a5a34", 6, .3)
    metal("iron_green", "5a7a66"); metal("iron_blue", "3f6484", .6); metal("tin", "8c8c80", .66); metal("rust", "7a5030", .5); metal("steel", "a4a69c", .75); plain("concrete", "8c8470", k=.7)
    for n, c in dict(black="24221f", white="d4cfbd", red="9c3a30", blue="3d5f86", teal="4a837c", green="4c7352", yellow="bd9a4c", pink="b87a7c", orange="b06a3c", brown="6a4428", skin="c39468", hair="1a1512", cream="d8c9a0", grey="7c7a72").items(): plain("c_" + n, c, k=.45)
    cloth("blanket_flower", "94404a", "flower", "f0d8c0", "e88a94"); cloth("blanket_green", "4f6a4c", "check", "7a8f64", "c8b060"); cloth("blanket_army", "55603c"); cloth("pillow_stripe", "c9c4b0", "stripe", "7a96a8", "a85048"); cloth("pillow_flower", "d8cdb0", "flower", "6a90b0", "c86a70")
    cloth("shirt_check", "3f5f88", "check", "c8d0d4", "a83a34"); cloth("shirt_blue", "7f9cb8"); cloth("shirt_white", "ddd8ca"); cloth("trousers", "2a2c34"); cloth("towel_pink", "d08a90", "stripe", "e8c8c4", "b84a5a"); cloth("towel_blue", "7aa0b0", "stripe", "c8d8d8", "3a6a8a"); cloth("curtain", "a8794a", "flower", "d8b070", "7a3a2c"); cloth("jacket", "8f302e")
    rules(); calendar(); posters(); small_papers(); books(); labels(); backdrops(); [newspaper(n) for n in range(4)]
    if len(sys.argv) > 1:
        s = Image.new("RGB", (10*132, (len(DONE)+9)//10*132)); [s.paste(Image.open(f"{OUT}/{n}.png").convert("RGB").resize((128, 128)), (k%10*132, k//10*132)) for k, n in enumerate(DONE)]; s.save(sys.argv[1])
    print(len(DONE), "textures")
