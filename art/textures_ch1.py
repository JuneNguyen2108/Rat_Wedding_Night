"""Textures of Chapter 1: the Tạ house, the road, the field, the junction.   python art/textures_ch1.py [sheet.jpg]"""
import sys; sys.argv, A = [sys.argv[0]], sys.argv[1:]
from textures import *; import textures as T
from textures_places import pf, han, rgb
T.DONE.clear(); K = (38, 34, 30); RED = (160, 32, 28); W5, H5 = 512, 332                 # a wall picture shows 5 x 3.25 m
def run_down(a, n, c, k, lo=30, hi=200):                                             # rain and smoke that ran down a wall
    h, w = a.shape[:2]; yy = np.arange(h)[:, None] * np.ones((1, w))
    for _ in range(n): x = rng.integers(0, w); L = rng.integers(lo, hi); a = tint(a, np.exp(-((np.arange(w) - x) / rng.uniform(2, 9)) ** 2)[None] * np.clip(1 - yy / L, 0, 1) * fbm(w, h, 12, 3), c, k)
    return a
def house():
    yy = np.arange(H5)[:, None] / H5 * np.ones((1, W5))
    a = fill(W5, H5, "a89a76"); a = tint(a, fbm(W5, H5, 2, 5), "8d7c58", .9); a = tint(a, fbm(W5, H5, 9, 4) - .48, "c4b892", 1.2); a = tint(a, np.clip(.42 - yy, 0, 1) * 2.0 * (.4 + fbm(W5, H5, 3, 4)), "3a3024", 1)          # inside: old lime, black smoke under the roof
    m = fbm(W5, H5, 5, 5); a = np.where((m > .655)[..., None], tint(fill(W5, H5, "7c6442"), fbm(W5, H5, 20, 3) - .4, "5a4630", 1.2), a); e = (m > .655) & ~np.roll(m > .655, 2, 0); a[e] *= .6; a = tint(a, np.clip((yy - .86) * 7, 0, 1) * fbm(W5, H5, 9, 3), "4c3e2a", 1.3)
    i = img(a); d = ImageDraw.Draw(i)
    for _ in range(26):                                                               # cracks
        x, y = rng.integers(0, W5), rng.integers(60, H5); c = tuple(int(v) for v in np.asarray(i)[min(y, H5-1), x % W5] * .62)
        for _ in range(rng.integers(3, 9)): x2, y2 = x + rng.integers(-9, 10), y + rng.integers(3, 14); d.line((x, y, x2, y2), fill=c); x, y = x2, y2
    save("wall_lime", grain(run_down(arr(i), 14, "4d4028", .7), 5))
    a = fill(W5, H5, "8a7350"); a = tint(a, fbm(W5, H5, 3, 5), "6a5436", 1); a = tint(a, fbm(W5, H5, 40, 2) - .52, "b39a66", 1.6); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(520): x, y = rng.integers(0, W5), rng.integers(0, H5); q = rng.uniform(-.5, .5); L = rng.integers(3, 11); d.line((x, y, x + L*np.cos(q), y + L*np.sin(q)), fill=rgb(rng.choice(["b89c60", "5e4a2e", "a08850"])))   # chopped straw in the mud
    a = arr(i); a = tint(a, np.clip((yy - .78) * 5, 0, 1) * fbm(W5, H5, 8, 4) * 1.6, "3c3222", 1); a = tint(a, np.clip((yy - .9) * 9, 0, 1) * fbm(W5, H5, 14, 3), "48502c", 1); save("wall_mud", grain(run_down(a, 20, "463824", .8), 6))
    a = fill(256, 256, "6a563c"); a = tint(a, fbm(256, 256, 3, 5), "4c3b28", 1); a = tint(a, fbm(256, 256, 14, 3) - .5, "88704c", 1.1); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(60): x, y, r = rng.integers(0, 256), rng.integers(0, 256), rng.integers(1, 3); d.ellipse((x, y, x+r, y+r), fill=rgb(rng.choice(["8c7a58", "3c2e20", "9a8a68"])))
    for _ in range(9):
        x, y = rng.integers(0, 256, 2)
        for _ in range(7): x2, y2 = x + rng.integers(-14, 15), y + rng.integers(-14, 15); d.line((x, y, x2, y2), fill=rgb("3e3022")); x, y = x2, y2
    save("earth_floor", grain(arr(i), 5))
    a = fill(256, 256, "7c6848"); a = tint(a, fbm(256, 256, 4, 5), "5c4a32", 1); xx, y_ = np.meshgrid(np.arange(256), np.arange(256)); r = np.hypot(xx - 128, y_ - 300); a = tint(a, (np.sin(r / 2.6) > .2) * fbm(256, 256, 7, 3) * .9, "86744f", .35); save("swept_earth", grain(a, 5))   # arcs of a broom
    a = fill(128, 128, "8c7446"); i = img(a); d = ImageDraw.Draw(i)                       # split bamboo woven over and under
    for r in range(16):
        for c in range(8): up = (r + c) % 2; q = hx(rng.choice(["a98f5c", "9a8050", "b59b68", "86703f"])) * (1.0 if up else .72); d.rectangle((c*16, r*8, c*16+15, r*8+6), fill=tuple(int(v) for v in q))
    save("wattle", grain(tint(arr(i), fbm(128, 128, 3) - .45, "4a3a20", 1), 6))
    a = fill(128, 128, "e0d8c0"); a = tint(a, fbm(128, 128, 3), "b8aa86", .8); a *= (.9 + .1*np.sin(np.arange(128)*np.pi/8))[None, :, None]; save("nappy", grain(a, 5))
    a = fill(64, 64, "3a3424"); a = tint(a, fbm(64, 64, 8, 3), "8a8468", .9); a = tint(a, fbm(64, 64, 6, 3) - .5, "1c1a12", 2); save("old_food", grain(a, 8))
    a = fill(128, 128, "3b382c"); a = tint(a, fbm(128, 128, 3), "6e6238", .7); save("bronze", grain(a, 6))
    i, d = page(128, 128, "c8982c"); d.rectangle((6, 6, 121, 121), outline=RED, width=5); ctext(d, 64, 20, "BÁNH QUY", font(19), RED); ctext(d, 64, 46, "HƯƠNG SEN", font(16), rgb("5a2414")); [d.ellipse((64+24*np.cos(q)-9, 92+13*np.sin(q)-6, 64+24*np.cos(q)+9, 92+13*np.sin(q)+6), fill=rgb("d8705c")) for q in np.arange(0, 6.28, .79)]; a = arr(i); a = tint(a, np.clip((fbm(128, 128, 5, 4) - .54) * 6, 0, 1), "5a3018", .9); save("biscuit_tin", grain(a, 6))
def head_(d, cx, cy, s, skin, hair, kind):                                            # a small retouched studio portrait
    d.ellipse((cx-15*s, cy-19*s, cx+15*s, cy+19*s), fill=skin); d.ellipse((cx-19*s, cy-4*s, cx-13*s, cy+6*s), fill=skin); d.ellipse((cx+13*s, cy-4*s, cx+19*s, cy+6*s), fill=skin); dk = tuple(int(v*.45) for v in skin); md = tuple(int(v*.78) for v in skin)
    if kind == "man": d.pieslice((cx-16*s, cy-24*s, cx+16*s, cy+4*s), 180, 360, fill=hair); d.polygon([(cx-9*s, cy-12*s), (cx+9*s, cy-12*s), (cx+12*s, cy-4*s), (cx-12*s, cy-4*s)], fill=skin); d.line((cx-3*s, cy+15*s, cx-2*s, cy+25*s), fill=hair, width=int(2*s)); d.line((cx+2*s, cy+15*s, cx+1*s, cy+27*s), fill=hair, width=int(2*s))
    else: d.chord((cx-18*s, cy-25*s, cx+18*s, cy+9*s), 175, 365, fill=hair); d.polygon([(cx, cy-14*s), (cx+13*s, cy-3*s), (cx-13*s, cy-3*s)], fill=skin); d.arc((cx-19*s, cy-26*s, cx+19*s, cy+8*s), 180, 360, fill=tuple(int(v*.6) for v in hair), width=int(3*s))
    for e in (-1, 1): d.line((cx+e*4*s, cy-5*s, cx+e*11*s, cy-6*s), fill=dk, width=max(1, int(1.3*s))); d.ellipse((cx+e*7*s-3*s, cy-2*s, cx+e*7*s+3*s, cy+1.5*s), fill=(214, 208, 194)); d.ellipse((cx+e*7*s-1.6*s, cy-2*s, cx+e*7*s+1.6*s, cy+1.5*s), fill=(24, 22, 20)); d.arc((cx+e*7*s-4*s, cy+2*s, cx+e*7*s+4*s, cy+7*s), 20, 160, fill=md)
    d.line((cx, cy-1*s, cx+2.4*s, cy+6*s), fill=md, width=max(1, int(s))); d.line((cx-2*s, cy+7*s, cx+3*s, cy+7*s), fill=dk)
    if kind == "man": d.line((cx-5*s, cy+11.5*s, cx+5*s, cy+11.5*s), fill=dk, width=max(1, int(s)))
    else: d.arc((cx-7*s, cy+5*s, cx+7*s, cy+13*s), 20, 160, fill=dk, width=max(1, int(1.4*s))); d.line((cx-3*s, cy+12*s, cx+3*s, cy+12*s), fill=(60, 30, 30))
def portraits(L):                                                                     # gx: the eyes look aside
    # altar portraits as a village photographer made them: retouched, grey, straight at the lens. Painted large with soft light from the left, then shrunk.
    for n, kind, gx in L:
        W4, H4 = 512, 640; yy, xx = np.mgrid[0:H4, 0:W4].astype(float); g = 150 - 46*np.hypot((xx-256)/330, (yy-270)/420)
        def ball(cx, cy, rx, ry, c, soft=.10, flat=1.0):                                # an egg lit from the left and above
            global_ = None; u, v = (xx-cx)/rx, (yy-cy)/ry; r2 = u*u+v*v; z = np.sqrt(np.clip(1-r2, 0, 1)); L = np.clip(-.42*u-.40*v*flat+.80*z, 0, 1); m = np.clip((1-r2)/soft, 0, 1); return m, c*(.42+.62*L)
        def lay(m, c): nonlocal_g[0] = nonlocal_g[0]*(1-m) + c*m
        def blot(cx, cy, rx, ry, c, k=1.0): m = np.exp(-((xx-cx)/rx)**2-((yy-cy)/ry)**2)*k; lay(np.clip(m, 0, 1), c)
        def line(P, w, c, k=1.0): i_ = Image.new("L", (W4, H4), 0); ImageDraw.Draw(i_).line(P, fill=255, width=w, joint="curve"); lay(np.asarray(i_.filter(ImageFilter.GaussianBlur(w*.45)), float)/255*k, c)
        def poly(P, c, b=3): i_ = Image.new("L", (W4, H4), 0); ImageDraw.Draw(i_).polygon(P, fill=255); lay(np.asarray(i_.filter(ImageFilter.GaussianBlur(b)), float)/255, c)
        nonlocal_g = [g]; man = kind == "man"; cy = 205 if man else 235; k = 1.0 if man else 1.12; cloth = 44 if man else 62
        poly([(70, 640), (96, 420), (190, 345), (322, 345), (416, 420), (442, 640)] if man else [(40, 640), (90, 450), (196, 385), (316, 385), (422, 450), (472, 640)], cloth, 5); [blot(x, 520, 26, 150, cloth*1.35, .5) for x in (140, 372)]; lay(*ball(256, cy+118*k, 44*k, 66*k, 118))           # shoulders, neck
        poly([(214, 330), (256, 372), (298, 330), (306, 352), (258, 396), (206, 352)] if man else [(212, 372), (256, 420), (300, 372), (310, 392), (258, 446), (202, 392)], 172, 3); line([(256, 385 if man else 432), (252, 470), (300, 640)], 4, cloth*.45)
        [lay(*ball(256+e*76*k, cy+14, 13*k, 26*k, 128)) for e in (-1, 1)]; m, c = ball(256, cy, 78*k, 104*k, 188, .06); lay(m, c); m, c = ball(256, cy+52*k, 58*k, 56*k, 184, .3); lay(m*.85, c)                                                                    # ears, skull, jaw
        blot(256-44*k, cy+30*k, 24*k, 40*k, 120, .30); blot(256+46*k, cy+30*k, 24*k, 44*k, 84, .42)                              # hollow cheeks
        for e in (-1, 1):
            x = 256+e*32*k; blot(x, cy-2, 23*k, 13*k, 78, .55); line([(x-17*k, cy+4), (x-7*k, cy-3), (x+8*k, cy-3), (x+17*k, cy+4)], 5, 40, .85); blot(x, cy+4, 9*k, 6*k, 168, .6); blot(x+1+gx, cy+3+abs(gx)*.2, 6.5*k, 6.5*k, 18, 1.2); blot(x-2+gx, cy+1+abs(gx)*.2, 1.8, 1.8, 220, .9); line([(x-15*k, cy+13*k), (x, cy+18*k), (x+16*k, cy+13*k)], 4, 92, .5); line([(x-e*14*k, cy-22*k), (x+e*4*k, cy-28*k), (x+e*22*k, cy-20*k)], 7 if man else 4, 96 if man else 70, .7)
        line([(256+7*k, cy-8), (256+13*k, cy+36*k), (256+4*k, cy+44*k)], 7, 104, .55); blot(256-3, cy+24*k, 6*k, 26*k, 214, .45); [blot(256+e*9*k, cy+43*k, 5*k, 3.5*k, 58, .7) for e in (-1, 1)]; [line([(256+e*20*k, cy+40*k), (256+e*34*k, cy+68*k)], 4, 104, .5) for e in (-1, 1)]
        line([(256-24*k, cy+66*k), (256-8*k, cy+64*k), (256+8*k, cy+64*k), (256+24*k, cy+67*k)], 5, 58, .8); blot(256, cy+74*k, 18*k, 5*k, 150, .5); blot(256, cy+82*k, 18*k, 4*k, 96, .4)
        if man:                                                                         # turban, thin beard, hands on his knees; the right hand is three fingers short
            [lay(*ball(256, cy-64-q*13, 88-q*3, 26, 48+q*7, .2)) for q in range(4)]; [line([(256+a, cy+56+abs(a)*.1), (256+a*1.4, cy+62)], 3, 200, .6) for a in range(-20, 21, 5)]; [line([(256+a, cy+92), (256+a*.7+2, cy+140-abs(a)*1.1)], 3, 208, .5) for a in range(-16, 17, 3)]
            for x, f in ((150, 2), (362, 5)): lay(*ball(x, 566, 38, 32, 172)); [line([(x-28+q*14, 580), (x-31+q*15.5, 628)], 12, 158, .95) for q in range(f)]; [line([(x-21+q*14, 584), (x-23+q*15.5, 626)], 3, 70, .5) for q in range(f)]
        else:                                                                           # hair parted in the middle under a velvet roll, black-lacquered teeth not shown
            m, c = ball(256, cy-46, 96, 78, 46, .1); lay(m*(yy < cy-40+26*np.abs((xx-256)/80)**1.6), c); line([(256, cy-122), (256, cy-46)], 3, 120, .6); i_ = Image.new("L", (W4, H4), 0); ImageDraw.Draw(i_).arc((256-108, cy-142, 256+108, cy+70), 184, 356, fill=255, width=30); mm = np.asarray(i_.filter(ImageFilter.GaussianBlur(4)), float)/255; lay(mm, 34+26*np.clip(-(xx-256)/110, 0, 1)); [line([(256+e*52*k, cy-10), (256+e*66*k, cy-4), (256+e*72*k, cy+6)], 3, 100, .4) for e in (-1, 1)]
        g = nonlocal_g[0]; g = np.asarray(Image.fromarray(np.clip(g, 0, 255).astype("uint8")).resize((128, 160), Image.LANCZOS), float); e = np.minimum.outer(np.minimum(np.arange(160), np.arange(160)[::-1]), np.minimum(np.arange(128), np.arange(128)[::-1])); a = g[..., None]/255*np.array([232, 214, 180.]); a[e < 6] = (206, 194, 166); i = img(a)
        save(n, aged(arr(i), .22, "7a6440"))
def pictures():
    portraits((("pt_ong", "man", 0), ("pt_ba", "woman", 0)))
    i, d = page(160, 128, "8c9aa0"); d.rectangle((0, 78, 160, 128), fill=(108, 92, 70)); d.rectangle((20, 14, 140, 76), fill=RED); ctext(d, 80, 20, "囍", han(40), rgb("e0b84a"))
    d.polygon([(48, 128), (52, 74), (66, 66), (78, 74), (80, 128)], fill=(226, 208, 214)); head_(d, 65, 50, .72, (222, 178, 148), (34, 28, 26), "woman"); d.polygon([(82, 128), (84, 72), (97, 62), (112, 72), (116, 128)], fill=(56, 58, 70)); head_(d, 98, 46, .74, (204, 160, 128), (34, 28, 26), "man"); d.ellipse((60, 92, 82, 112), fill=(210, 60, 70)); save("p_wed", aged(arr(i), .4))
    i, d = page(128, 176, "efe6d0"); d.rectangle((0, 0, 127, 26), fill=RED); ctext(d, 64, 3, "2006", font(15), rgb("f0d080")); ctext(d, 64, 28, "THÁNG 8", font(13), (40, 70, 110)); ctext(d, 64, 40, "5", font(74), (40, 70, 110)); ctext(d, 64, 122, "THỨ BẢY", font(15), (40, 70, 110)); d.line((10, 143, 118, 143), fill=K); ctext(d, 64, 146, "12 tháng Bảy, Bính Tuất", font(9), K); ctext(d, 64, 159, "ngày Đinh Sửu"[:0], font(8), K); save("p_aug5", aged(arr(i), .3))
    i, d = page(160, 160, "ece2ca"); ctext(d, 80, 3, "THÁNG 8 / 2006", font(13), RED); [ctext(d, 14+c*22, 22, t, font(8), K) for c, t in enumerate(("T2", "T3", "T4", "T5", "T6", "T7", "CN"))]
    for q in range(1, 32): c, r = (q) % 7, (q) // 7; ctext(d, 14+c*22, 36+r*23, str(q), font(12), RED if c == 6 else K)
    c, r = 9 % 7, 9 // 7; d.ellipse((14+c*22-11, 34+r*23, 14+c*22+11, 34+r*23+20), outline=(30, 60, 150), width=2); d.arc((14+c*22-12, 33+r*23, 14+c*22+12, 35+r*23+20), 20, 300, fill=(30, 60, 150)); save("p_cal_tham", aged(arr(i), .35))
    i, d = page(160, 128, "e6dcc2"); w = (70, 66, 60)                                          # Tí's drawing: a white cat by the stove
    d.rectangle((92, 52, 146, 96), outline=(150, 60, 30), width=3); [d.line((104+q*9, 92, 100+q*10, 66-(q % 2)*8), fill=(230, 110, 30), width=3) for q in range(4)]; d.ellipse((24, 62, 76, 98), fill=(250, 248, 240), outline=w, width=2); d.ellipse((14, 42, 46, 72), fill=(250, 248, 240), outline=w, width=2); d.polygon([(17, 48), (18, 32), (28, 43)], fill=(250, 248, 240), outline=w); d.polygon([(34, 42), (43, 32), (44, 50)], fill=(250, 248, 240), outline=w); d.line((74, 78, 90, 56), fill=w, width=3); [d.ellipse((x, 53, x+4, 58), fill=(40, 120, 60)) for x in (22, 34)]; d.arc((24, 58, 36, 66), 0, 180, fill=w); [d.line((12, 62+q*3, 2, 60+q*5), fill=w) for q in (0, 1)]; [d.line((x, 96, x, 106), fill=w, width=2) for x in (32, 42, 58, 68)]; d.text((90, 98), "Bạn em", font=pf(10), fill=(40, 60, 150)); save("p_ti", aged(arr(i), .25))
    a = np.zeros((128, 64, 3)) + hx("1c120a"); al = np.zeros((128, 64)); xx, yy = np.meshgrid(np.arange(64), np.arange(128))    # as wide as a hand
    for k in range(4): x = 10+k*14.5; al = np.maximum(al, (np.abs(xx - x - 3*np.sin(yy/19+k)) < 2.6*np.sin(np.clip((yy-6-k*3)/112, 0, 1)*np.pi)**.6) * 1.0)
    save("claw_wide", a, al)
def paint(n, w, h, bg, f, age=.35): i, d = page(w, h, bg); f(d); save(n, aged(arr(i), age))
def outside():
    def dich(d): d.rectangle((3, 3, 188, 124), outline=RED, width=4); ctext(d, 96, 12, "VÙNG CÓ DỊCH", font(22), RED); ctext(d, 96, 46, "HẠN CHẾ QUA LẠI", font(17), K); ctext(d, 96, 76, "UBND XÃ MƯỜNG KHOANG", font(11), K); d.line((24, 98, 168, 98), fill=K)
    paint("b_dich", 192, 128, "e2dcc4", dich, .5)
    def sign(d): d.rectangle((3, 3, 252, 60), outline=(230, 226, 210), width=2); d.text((16, 12), "BỒ HÓNG", font=font(27), fill=(230, 226, 210)); d.text((184, 12), "6 km", font=font(24), fill=(230, 226, 210))
    paint("s_bohong", 256, 64, "2c4c7c", sign, .5); paint("s_huyen", 256, 64, "2c4c7c", lambda d: (d.rectangle((3, 3, 252, 60), outline=(230, 226, 210), width=2), d.text((16, 14), "HUYỆN LỴ", font=font(23), fill=(230, 226, 210)), d.text((178, 14), "21 km", font=font(20), fill=(230, 226, 210))), .4)
    def hall(d): ctext(d, 128, 4, "UBND XÃ MƯỜNG KHOANG", font(12), (240, 210, 90)); ctext(d, 128, 22, "NHÀ VĂN HÓA XÃ", font(23), (244, 220, 110)); d.rectangle((2, 2, 253, 61), outline=(240, 210, 90), width=2)
    paint("s_hall", 256, 64, "9a2a20", hall, .3)
    def tea(d): ctext(d, 64, 6, "NƯỚC CHÈ", font(22), RED); ctext(d, 64, 38, "THUỐC LÀO", font(16), K); ctext(d, 64, 60, "Kẹo lạc", pf(12), (40, 60, 120))
    paint("s_che", 128, 96, "d6cba4", tea, .5)
    def tuc(d): ctext(d, 80, 6, "THÔNG BÁO", font(17), RED); [d.text((10, 32+k*13), t, font=font(9, "Regular"), fill=K) for k, t in enumerate(("Thực hiện nếp sống văn hóa mới,", "BÀI TRỪ HỦ TỤC. Dỡ bỏ miếu cũ,", "lấy đất mở đường vào thôn.", "Phấn đấu LÀNG VĂN HÓA 2006."))]; d.text((78, 86), "Trưởng thôn", font=font(9), fill=K); d.text((78, 98), "Chánh Hợi", font=pf(10), fill=(40, 50, 130))
    paint("b_tuc", 160, 128, "dcd2b0", tuc, .8)
    def gate(d): [d.text((44+k*88, 32), t, font=f, fill=c, anchor="mm") for k, (t, f, c) in enumerate((("蒲", han(44), (108, 92, 70)), ("LÀNG", font(26), (128, 44, 34)), ("BỒ", font(26), (128, 44, 34)), ("烘", han(44), (150, 140, 116))))]
    paint("b_gate", 352, 64, "cfc6aa", gate, .8); paint("b_vanhoa", 160, 80, "3a5c90", lambda d: (ctext(d, 80, 8, "ĐĂNG KÝ XÂY DỰNG", font(11), (230, 226, 210)), ctext(d, 80, 28, "LÀNG VĂN HÓA", font(18), (240, 210, 90)), ctext(d, 80, 56, "2006", font(12), (230, 226, 210))), .5)
    i, d = page(96, 96, "8c1a18"); d.text((48, 48), "德", font=han(78), fill=(206, 158, 62), anchor="mm"); save("duc_gold", grain(arr(i), 6))
    i, d = page(96, 160, "a8241c"); [d.text((48, 42+k*70), c, font=han(62), fill=(46, 14, 12), anchor="mm") for k, c in enumerate("迎婚")]; a = arr(i); a = tint(a, fbm(96, 160, 3, 4) - .3, "d07860", .9); a = tint(a, fbm(96, 160, 5, 4) - .55, "6a1410", 2); i = img(a); d = ImageDraw.Draw(i)
    for x in (22, 33, 44, 70): d.line((x, 88, x+14, 150), fill=(226, 190, 160), width=2)                                          # three together, one apart
    al = np.ones((160, 96)); e = fbm(96, 160, 9, 3); al[:, :5] = e[:, :5] > .5; al[:, -5:] = e[:, -5:] > .5; al[-9:] = e[-9:] > .48; al[:26, 60:] = (np.add.outer(np.arange(26), -np.arange(36)) > -16); save("p_nghenh", arr(i), al)
    i = Image.new("RGBA", (128, 128), (150, 120, 40, 0)); d = ImageDraw.Draw(i)                 # ripe rice, bent over
    for _ in range(170):
        x = rng.uniform(-6, 134); h = rng.uniform(64, 118); b = rng.uniform(-16, 16); c = rng.choice(["b8983c", "a08430", "cbb050", "8c8434", "7a7a30"]); P = [(x + b*(t/6)**2, 128 - h*(t/6)) for t in range(7)]; d.line(P, fill=(*rgb(c), 255), width=1)
        ex, ey = P[-1]; s = 1 if b > 0 else -1; [d.ellipse((ex+s*q*2.0-1.5, ey+q*q*.42-1.5, ex+s*q*2.0+1.8, ey+q*q*.42+2), fill=(*rgb(rng.choice(["d8b450", "e4c468", "c09a3a"])), 255)) for q in range(8)]
    save("rice_card", arr(i.convert("RGB")) * (.86, .82, .80), np.asarray(i)[..., 3] / 255)
    a = fill(256, 256, "9c8038"); a = tint(a, fbm(256, 256, 5, 5), "75682e", 1); a = tint(a, vn(256, 256, 64, 64) - .4, "b89c50", 1.1); a = tint(a, fbm(256, 256, 3, 3) - .55, "6c6c2c", 2); a *= (.88 + .12*np.sin(np.arange(256)*np.pi/8))[:, None, None]; save("rice_top", grain(a, 9))
    a = fill(256, 256, "6e6a5e"); a = tint(a, fbm(256, 256, 3, 6), "3e4034", 1.2); a = tint(a, fbm(256, 256, 10, 4, .4) - .5, "a8a492", 1.4); a = tint(a, np.clip((fbm(256, 256, 4, 5) - .46) * 4, 0, 1), "34442a", 1.5); save("rock", grain(run_down(a, 26, "2e2c26", .9, 60, 250), 7))
    a = fill(256, 256, "744430"); a = tint(a, fbm(256, 256, 4, 5), "4a2a1c", 1); a = tint(a, fbm(256, 256, 16, 3) - .5, "966048", 1.2); save("red_mud", grain(a, 7))
    a = fill(256, 256, "525a36"); a = tint(a, fbm(256, 256, 5, 5), "363e24", 1); a = tint(a, vn(256, 256, 60, 60) - .45, "77744a", 1.0); save("turf", grain(a, 8))
    w, h = 512, 160; al = np.zeros((h, w)); xs = np.arange(w); top = np.full(w, 150.0)                 # limestone towers, seen far off
    for _ in range(26): c, r, H = rng.integers(0, w), rng.uniform(18, 52), rng.uniform(40, 140); dd = np.minimum(np.abs(xs - c), w - np.abs(xs - c)); top = np.minimum(top, h - H*np.clip(1 - (dd/r)**3.2, 0, 1))
    top += 5*vn(w, 1, 60, 1)[0]; yy = np.arange(h)[:, None]; al = yy > top[None]; a = fill(w, h, "6f7f78"); a = tint(a, fbm(w, h, 9, 4), "4c5c50", 1); a = tint(a, fbm(w, h, 30, 3, .5) - .5, "9aa49a", 1.3); a = tint(a, np.clip((yy - top[None]) / 120, 0, 1), "5c6c50", .8); save("karst", grain(a, 5), al)
    a = fill(128, 128, "525a44"); a = tint(a, fbm(128, 128, 4, 4), "414a38", 1); a = tint(a, fbm(128, 128, 14, 3, .4) - .56, "8a9684", .7); save("stream", grain(a, 5))
    a = fill(128, 128, "b41c16"); a = tint(a, fbm(128, 128, 3, 4), "8a120e", .8); a *= (.86 + .14*np.sin(np.arange(128)*np.pi/8 + 1.2*np.sin(np.arange(128)/20)))[None, :, None]; save("cloth_dieu", grain(a, 5))
    a = fill(256, 256, "6a625a"); a = tint(a, fbm(256, 256, 4, 5), "4a443c", 1); a = tint(a, fbm(256, 256, 24, 2) - .5, "8c8478", 1.2); a = tint(a, np.clip((fbm(256, 256, 3, 4) - .56) * 9, 0, 1), "3e4a52", .9); save("wet_road", grain(a, 6))
def land():
    yy, xx = np.mgrid[0:64, 0:64]; a = fill(64, 64, "4c6236"); a = tint(a, fbm(64, 64, 3, 4), "2f4224", 1); a = tint(a, np.exp(-((xx - 32) / 3.0) ** 2), "93a066", .9); a = tint(a, ((xx < 4) | (xx > 59)) * (yy % 6 < 3), "b0a878", .9); save("dua", grain(a, 6))
    a = fill(256, 256, "7a7468"); a = tint(a, fbm(256, 256, 3, 5), "4e4a42", 1); a = tint(a, fbm(256, 256, 40, 3, .5) - .5, "a8a290", 1.3); i = img(a); d = ImageDraw.Draw(i)       # old cotton tree: grey, knots, seams
    for _ in range(26): x, y, r = rng.integers(0, 256), rng.integers(0, 256), rng.integers(4, 10); d.ellipse((x-r, y-r*.7, x+r, y+r*.7), fill=rgb("5a544a"), outline=rgb("3a362e")); d.ellipse((x-r*.4, y-r*.35, x+r*.3, y+r*.2), fill=rgb("8e8878"))
    a = tint(arr(i), np.clip((fbm(256, 256, 4, 4) - .58) * 8, 0, 1), "566238", .8); save("gao_bark", grain(run_down(a, 12, "38342c", .7, 60, 250), 6))
    a = fill(256, 256, "8a7a60"); yy, xx = np.mgrid[0:256, 0:256]; a = tint(a, fbm(256, 256, 4, 5), "64543e", 1); u = xx / 256                                  # a commune road: two ruts, grass in the middle (u runs across)
    for c in (.27, .73): a = tint(a, np.exp(-((u - c) / .07) ** 2) * (.5 + fbm(256, 256, 9, 3)), "4e3e2c", .8)
    a = tint(a, np.exp(-((u - .5) / .07) ** 2) * (fbm(256, 256, 20, 3) > .5), "66703a", .8); a = tint(a, (np.minimum(u, 1-u) < .10) * (fbm(256, 256, 24, 3) > .42), "5c6a34", .9); a = tint(a, fbm(256, 256, 50, 2) - .56, "b4a484", 1.6); save("road_dirt", grain(a, 7))
    a = fill(128, 256, "7c6c50"); yy, xx = np.mgrid[0:256, 0:128]; u = xx / 128; a = tint(a, fbm(128, 256, 4, 5), "57492f", 1); a = tint(a, (np.minimum(u, 1-u) < .22) * (fbm(128, 256, 20, 3) > .40), "5c6a34", .95); a = tint(a, fbm(128, 256, 40, 2) - .55, "a4946c", 1.4); save("bank", grain(a, 7))
    a = np.zeros((128, 256, 3)) + hx("dcdcd4"); f = fbm(256, 128, 3, 5); save("sky_cloud", np.repeat((f / f.max() * 255)[..., None], 3, 2))
def junction():
    def flu(d): d.rectangle((0, 0, 159, 40), fill=(190, 40, 30)); ctext(d, 80, 4, "PHÒNG CHỐNG", font(14), (250, 236, 160)); ctext(d, 80, 20, "DỊCH CÚM GIA CẦM", font(14), (250, 236, 160)); d.ellipse((50, 62, 104, 112), fill=(226, 220, 200), outline=K); d.ellipse((92, 46, 118, 72), fill=(226, 220, 200), outline=K); d.polygon([(117, 56), (130, 60), (117, 64)], fill=(220, 150, 40)); d.polygon([(96, 48), (102, 38), (106, 46), (112, 40), (113, 50)], fill=RED); d.line((36, 118, 134, 44), fill=RED, width=6); [d.text((12, 124+k*14), t, font=font(9, "Regular"), fill=K) for k, t in enumerate(("Không ăn, không bán gà ốm chết.", "Báo ngay cho cán bộ thú y xã.", "Trạm thú y Mường Khoang, 2005"))]
    paint("p_flu", 160, 172, "e2dcc6", flu, .7)
    def card(d): d.rectangle((0, 0, 159, 107), outline=(30, 80, 150), width=6); ctext(d, 80, 12, "BÁN THẺ CÀO", font(19), (30, 80, 150)); ctext(d, 80, 38, "ĐIỆN THOẠI", font(15), (30, 80, 150)); ctext(d, 80, 62, "HÀ THÀNH", font(17), RED); ctext(d, 80, 86, "50.000đ - 100.000đ", font(10), K)
    paint("p_thecard", 160, 108, "dfe2da", card, .4)
    def num(d): ctext(d, 64, 8, "ĐT NHÀ VĂN HÓA", font(12), RED); ctext(d, 64, 28, "0 22 ... 6 17", pf(19), (40, 50, 130)); ctext(d, 64, 56, "gọi hộ: 500đ", pf(13), K); ctext(d, 64, 74, "(Bồ Hóng: chờ 30 phút)", pf(9), K)
    paint("p_hallnum", 128, 96, "e8e0c8", num, .45)
    def log(d): ctext(d, 72, 4, "SỔ GỌI NGƯỜI NGHE MÁY", font(9), RED); [(d.line((6, 22+k*12, 138, 22+k*12), fill=(150, 150, 170)), d.text((8, 12+k*12), "Bồ Hóng, không nhấc", font=pf(9), fill=(40, 50, 130))) for k in range(1, 13)]
    paint("p_calllog", 144, 180, "eee6cc", log, .4)
    paint("s_xa", 256, 64, "2c4c7c", lambda d: (d.rectangle((3, 3, 252, 60), outline=(230, 226, 210), width=2), d.text((14, 14), "MƯỜNG KHOANG", font=font(22), fill=(230, 226, 210)), d.text((208, 16), "0 km", font=font(16), fill=(230, 226, 210))), .4)
    def stone(d): d.rectangle((0, 0, 95, 40), fill=(176, 44, 34)); ctext(d, 48, 52, "HUYỆN", font(16), K); ctext(d, 48, 74, "LỴ", font(16), K); ctext(d, 48, 96, "21 km", font(18), K)
    paint("s_stone", 96, 128, "d8d4c6", stone, .6)
    i, d = page(128, 64, "d8a628"); ctext(d, 64, 6, "BƯU ĐIỆN", font(17), RED); ctext(d, 64, 32, "THƯ", font(20), RED); a = arr(i); i = img(a); d = ImageDraw.Draw(i); [d.line((14+k*7, 38, 11+k*7, 60), fill=(110, 60, 24), width=2) for k in range(3)]; d.line((112, 38, 116, 60), fill=(110, 60, 24), width=2); save("p_postbox", aged(arr(i), .6))
    w, h = 64, 160; u = np.arange(w)[None]/w*np.ones((h, 1)); v = np.arange(h)[:, None]/h*np.ones((1, w)); a = fill(w, h, "4c7a34"); a = tint(a, (np.sin((v*34+abs(u-.5)*9)*2*np.pi) > .6)*1.0, "3a6028", .8); a = tint(a, np.exp(-((u-.5)/.05)**2), "9ab060", 1); a = tint(a, fbm(w, h, 4, 4)-.5, "8a7a34", 1.6)
    edge = .5*np.sin(np.clip(v*1.04, 0, 1)*np.pi)**.45; al = (abs(u-.5) < edge) & ~((np.sin(v*41+2*np.floor(u*2)) > .93) & (abs(u-.5) > .12)); save("banana", a, al*1.0)
def lane():                                                                           # his own shoe in the mud, and inside it very many very small feet
    a = np.asarray(Image.open(f"{OUT}/mud.png").convert("RGB")).astype(float); g = a.mean(2, keepdims=True); w = np.clip((a[..., 2:3]-a[..., 0:1])/14, 0, 1); a = a*(1-w)+w*(g*.62+np.array([-3., 0, 4]))          # the same mud with dark water instead of blue
    save("mud_dark", np.clip(a, 0, 255))
    i = Image.new("L", (64, 128), 0); d = ImageDraw.Draw(i); d.ellipse((12, 4, 52, 72), fill=255); d.ellipse((17, 74, 47, 122), fill=255); d.rectangle((20, 50, 44, 96), fill=255); al = np.asarray(i) / 255.
    a = fill(64, 128, "15100b"); i = img(a); d = ImageDraw.Draw(i)
    for k in range(46):
        x, y = rng.integers(14, 51), rng.integers(8, 120); c = (150, 124, 92) if k % 3 else (186, 158, 120); d.rectangle((x, y, x+1, y+1), fill=c); [d.point((x+a_, y-2), fill=c) for a_ in (-1, 1, 3)]
    save("p_step", arr(i), al)
def night():                                                                          # what is different on this one night
    portraits((("pt_ba2", "woman", 11),))                                             # she looks past him
    W4, H4 = 512, 640; yy, xx = np.mgrid[0:H4, 0:W4].astype(float); g = 150 - 46*np.hypot((xx-256)/330, (yy-270)/420); i = img(np.repeat(g[..., None], 3, 2)); d = ImageDraw.Draw(i); q = lambda v: (v, v, v)      # the same photographer: Dũng in his school shirt
    d.polygon([(60, 640), (92, 470), (190, 412), (322, 412), (420, 470), (452, 640)], fill=q(196)); d.rectangle((212, 340, 300, 430), fill=q(104)); d.polygon([(206, 404), (256, 470), (222, 500), (184, 418)], fill=q(222)); d.polygon([(306, 404), (256, 470), (290, 500), (328, 418)], fill=q(206)); d.line((256, 480, 256, 640), fill=q(150), width=4)
    [d.ellipse(b, fill=q(v)) for b, v in (((134, 214, 172, 280), 118), ((340, 214, 378, 280), 92))]
    f = np.asarray(Image.open(f"{OUT}/face_dung.png").convert("L").crop((0, 0, 128, 128)).resize((330, 330), Image.BICUBIC), float); f = (f-f.mean())*1.15+150; u, v = np.meshgrid(np.linspace(-1, 1, 330), np.linspace(-1, 1, 330)); f = f*(1-.30*np.clip(u, 0, 1)-.16*np.clip(v, 0, 1))
    m = Image.new("L", (330, 330), 0); ImageDraw.Draw(m).ellipse((62, 4, 268, 316), fill=255); i.paste(img(np.repeat(f[..., None], 3, 2)), (91, 82), m.filter(ImageFilter.GaussianBlur(3)))
    k = Image.new("L", (W4, H4), 0); D = ImageDraw.Draw(k); D.pieslice((144, 56, 368, 330), 178, 362, fill=255); D.polygon([(170, 206), (182, 164), (236, 152), (300, 168), (330, 150), (342, 206), (342, 330), (170, 330)], fill=0); i.paste(Image.new("RGB", (W4, H4), q(30)), (0, 0), k.filter(ImageFilter.GaussianBlur(2)))
    g = np.asarray(i.convert("L").resize((128, 160), Image.LANCZOS), float); e = np.minimum.outer(np.minimum(np.arange(160), np.arange(160)[::-1]), np.minimum(np.arange(128), np.arange(128)[::-1])); a = g[..., None]/255*np.array([232, 214, 180.]); a[e < 6] = (206, 194, 166); save("pt_dung", aged(a, .12, "7a6440"))
    a = fill(128, 160, "14130f"); yy, xx = np.mgrid[0:160, 0:128]; a = tint(a, np.exp(-((xx-yy*.35-22)/9.)**2)*.5, "5c5a4c", .8); a = tint(a, np.exp(-(((xx-64)/26.)**2+((yy-74)/36.)**2)), "3a342a", .9); a = tint(a, np.exp(-(((xx-64)/50.)**2+((yy-160)/44.)**2)), "302b22", .9); save("frame_glass", grain(a, 3))      # an empty frame: somebody stands in the glass
    i, d = page(192, 256, "ece6d2"); [d.line((0, 14+k*8, 192, 14+k*8), fill=(196, 206, 222) if k % 3 else (150, 168, 206)) for k in range(31)]; [d.line((k*8, 0, k*8, 256), fill=(212, 218, 226)) for k in range(24)]; d.line((20, 0, 20, 256), fill=(206, 90, 90)); B = (42, 44, 128)
    d.text((24, 2), "Phạt chép 20 lần", font=pf(12), fill=(170, 40, 40))
    for k in range(5): x = 24+int(rng.integers(-1, 2)); d.text((x, 26+k*46), "Nó gọi bằng tiếng mẹ" if k < 4 else "Nó gọi bằng", font=pf(13), fill=B); (d.text((x, 48+k*46), "thì con không thưa.", font=pf(13), fill=B) if k < 4 else d.line((112, 226, 134, 233, 186, 252), fill=B, width=2))
    save("p_chep", aged(arr(i), .3))
    i, d = page(192, 256, "ece6d2"); [d.line((0, 14+k*8, 192, 14+k*8), fill=(196, 206, 222) if k % 3 else (150, 168, 206)) for k in range(31)]; [d.line((k*8, 0, k*8, 256), fill=(212, 218, 226)) for k in range(24)]; d.line((20, 0, 20, 256), fill=(206, 90, 90))      # the rule of the game, as Tí wrote it down
    d.text((27, 5), "LUẬT TRỐN TÌM", font=pf(11), fill=(170, 40, 40))
    for k, t in enumerate(("Nó nhai   thì đi.", "Nó im     thì đứng.", "Nó gọi bằng tiếng mẹ", "thì đừng thưa.")): d.text((26, 31+k*26), t, font=pf(12), fill=B)
    d.ellipse((40, 152, 78, 186), outline=B, width=2); d.ellipse((44, 138, 56, 154), outline=B, width=2); d.ellipse((64, 138, 76, 154), outline=B, width=2); d.line((60, 186, 56, 222), fill=B, width=2); d.line((60, 196, 40, 208), fill=B, width=2); d.line((60, 196, 82, 206), fill=B, width=2); d.line((56, 222, 46, 244), fill=B, width=2); d.line((56, 222, 70, 244), fill=B, width=2); d.arc((56, 210, 120, 250), 20, 180, fill=B, width=2); [d.ellipse((x, 164, x+5, 169), fill=(170, 40, 40)) for x in (49, 64)]; d.line((54, 178, 66, 178), fill=B, width=2)
    d.ellipse((134, 184, 152, 202), outline=B, width=2); d.line((143, 202, 143, 226), fill=B, width=2); d.line((143, 210, 132, 218), fill=B, width=2); d.line((143, 210, 154, 218), fill=B, width=2); d.line((143, 226, 136, 244), fill=B, width=2); d.line((143, 226, 150, 244), fill=B, width=2); d.text((128, 164), "em", font=pf(12), fill=B)
    save("p_rule", aged(arr(i), .3))
    i, d = page(160, 200, "e6dcc0")                                                   # Mum's note, in haste, on the back of a calendar leaf
    for k, t in enumerate(("Dũng,", "con về đến cổng thì", "QUAY ĐI NGAY.", "Khóa sau ảnh ông.", "Đừng ăn.", "Đừng thưa.", "       Mẹ")): d.text((10+int(rng.integers(-2, 3)), 10+k*26), t, font=pf(next(z for z in range(16 if k != 2 else 18, 6, -1) if d.textlength(t, font=pf(z)) < 138)), fill=(38, 40, 92) if k != 2 else (150, 30, 30))
    save("p_mumnote", aged(arr(i), .5))
if __name__ == "__main__":
    if A == ["night"]: night(); sys.exit()
    house(); pictures(); outside(); land(); lane(); junction(); night(); print("TEXTURES ch1", len(T.DONE))
    if A:
        S = Image.new("RGB", (6*200, 200*((len(T.DONE)+5)//6)), (90, 20, 90))
        for k, n in enumerate(T.DONE): i = Image.open(f"{OUT}/{n}.png").convert("RGBA"); i.thumbnail((192, 192), 0); S.paste(i, (k % 6*200, k//6*200), i)
        S.save(A[0])
