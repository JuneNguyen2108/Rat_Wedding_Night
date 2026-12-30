"""Textures of the two nightmares.   python art/textures_dream.py [sheet.png]"""
import sys; sys.argv, SHEET = [sys.argv[0]], sys.argv[1:]
from textures_places import *; import textures as T
from scipy.ndimage import gaussian_filter as gf, map_coordinates
T.DONE.clear()
def soft(n, a, al):                                   # picture with a real, soft alpha (stains that grow)
    i = img(np.clip(np.round(a/8)*8, 0, 255)); i.putalpha(Image.fromarray(np.clip(al*255, 0, 255).astype("uint8"))); i.save(f"{OUT}/{n}.png"); T.DONE.append(n)
def g2(xx, yy, x, y, rx, ry): return np.exp(-(((xx-x)/rx)**2+((yy-y)/ry)**2))
# ---------- people ----------
def people():
    face("mum", "bd8c66", 2, True, brows=.8, lip="9a5a4c"); face("nb", "b4835a", 2, True, brows=.9); top("mum", "5a3a2c", None, "bd8c66", 5, None, dirt=.35); top("nb", "56684e", None, "b4835a", 5, None, "check", "7c8a68"); top("kid", "b8452e", "e0d0a0", "c69a70", 3, None); top("kid2", "3e6a86", None, "d2a57c", 3, None, "stripe", "d8d0b8")
    face("groom", "b88c6c", 0, brows=1.0, lip="8e3a34"); f = arr(Image.open(f"{OUT}/face_groom.png")); s = f[:128, :128].copy(); S = 128                    # last cell: the smile that is too wide
    yy, xx = np.mgrid[:S, :S]; xm = xx/S*.16-.08; zm = (1-yy/S)*.25; s = s*.82 + np.array([10, 14, 12]); i = img(s).resize((512, 512), Image.LANCZOS); d = ImageDraw.Draw(i); X = lambda x: (x+.08)/.16*512; Y = lambda z: (1-z/.25)*512
    d.ellipse((X(-.034), Y(.084), X(.034), Y(.045)), fill=(150, 112, 86)); P = [(X(t*.047), Y(.063+.026*t*t)) for t in np.linspace(-1, 1, 15)]; Q = [(X(t*.047), Y(.047+.041*t*t)) for t in np.linspace(1, -1, 15)]; d.polygon(P+Q, fill=(30, 10, 10)); [d.polygon([(X(t*.047-.0026), Y(.062+.026*t*t)), (X(t*.047+.0026), Y(.062+.026*t*t)), (X(t*.045+.0022), Y(.053+.034*t*t)), (X(t*.045-.0022), Y(.053+.034*t*t))], fill=(224, 214, 190)) for t in np.linspace(-.82, .82, 11)]; d.line(P, fill=(92, 28, 26), width=7); d.line(Q, fill=(92, 28, 26), width=7)
    for q in (-1, 1): d.line([(X(q*.049), Y(.09)), (X(q*.054), Y(.105))], fill=(88, 58, 44), width=6); d.ellipse((X(q*.031-.012), Y(.144), X(q*.031+.012), Y(.128)), fill=(228, 222, 206)); d.ellipse((X(q*.031-.0062), Y(.1435), X(q*.031+.0062), Y(.1285)), fill=(12, 8, 8)); d.line([(X(q*.031-.014), Y(.137)), (X(q*.031-.006), Y(.1455)), (X(q*.031+.006), Y(.1455)), (X(q*.031+.014), Y(.137))], fill=(20, 12, 10), width=7)
    f[128:, 128:] = arr(i.resize((128, 128), Image.LANCZOS)); save("face_groom", f)
# ---------- the face that is not hers: 0.20 m wide, 0.34 m high, same numbers as the model in items.py ----------
def scare():
    w, h = 256, 384; yy, xx = np.mgrid[:h, :w]; x = xx/w*.20-.10; y = .17-yy/h*.34; a = fill(w, h, "a89a84"); a = tint(a, fbm(w, h, 5, 5)-.35, "8d8a72", 1.4); a = tint(a, fbm(w, h, 12, 4)-.5, "6e6656", 1.6)
    n = np.abs(fbm(w, h, 7, 5)-.5); a = tint(a, np.clip(.012-n, 0, 1)/.012*(fbm(w, h, 3, 2) > .45), "5e5468", .45)                                           # veins
    for s in (-1, 1):
        a = tint(a, g2(x, y, s*.036, .046, .030, .026), "1a1212", 1.35); a = tint(a, g2(x, y, s*.058, -.03, .016, .05), "3c3228", .8); a = tint(a, g2(x, y, s*.036, .012, .012, .03), "3a2a24", .55)
    a = tint(a, g2(x, y, 0, .10, .05, .022), "c8bda4", .5); a = tint(a, g2(x, y, 0, .02, .008, .035), "c4b8a0", .6); a = tint(a, g2(x, y, 0, -.075, .052, .070), "3a1614", 1.0); a = tint(a, np.clip((np.abs(x)-.066)/.03, 0, 1), "2a241e", .9)
    i = img(a).resize((w*3, h*3), Image.LANCZOS); d = ImageDraw.Draw(i); X = lambda v: (v+.10)/.20*w*3; Y = lambda v: (.17-v)/.34*h*3
    for s in (-1, 1): d.ellipse((X(s*.036-.021), Y(.062), X(s*.036+.021), Y(.030)), fill=(4, 3, 3)); d.ellipse((X(s*.036-.002), Y(.052), X(s*.036+.002), Y(.0485)), fill=(236, 232, 214)); [d.line([(X(s*.036-.022+k*.011), Y(.028-abs(k-2)*.0015)), (X(s*.036-.024+k*.012), Y(.012-(k % 2)*.012))], fill=(50, 34, 28), width=3) for k in range(5)]
    d.ellipse((X(-.007), Y(.0), X(-.001), Y(-.008)), fill=(20, 10, 10)); d.ellipse((X(.001), Y(.0), X(.007), Y(-.008)), fill=(20, 10, 10))
    M = lambda t, k=1.0: (.043*k*np.cos(t), -.078+.060*k*np.sin(t)); d.polygon([(X(M(t)[0]), Y(M(t)[1])) for t in np.linspace(0, 2*np.pi, 40)], fill=(10, 2, 3)); g = np.random.default_rng(3)
    for k, t in enumerate(np.linspace(.32, np.pi-.32, 11)):                                                                                                    # upper teeth; the two in the middle are too long
        cx, cy = M(t, .97); L = .034 if k in (5,) else (.030 if k in (4, 6) else .012+g.uniform(0, .005)); bw = .0052 if k in (4, 5, 6) else .0036; d.polygon([(X(cx-bw), Y(cy+.004)), (X(cx+bw), Y(cy+.004)), (X(cx*.94+bw*.6), Y(cy-L)), (X(cx*.94-bw*.6), Y(cy-L))], fill=(204-k*3 % 20, 188, 146), outline=(92, 70, 48))
    for t in np.linspace(np.pi+.35, 2*np.pi-.35, 10): cx, cy = M(t, .95); L = .010+g.uniform(0, .004); d.polygon([(X(cx-.0036), Y(cy-.004)), (X(cx+.0036), Y(cy-.004)), (X(cx*.96+.002), Y(cy+L)), (X(cx*.96-.002), Y(cy+L))], fill=(188, 172, 130), outline=(92, 70, 48))
    d.line([(X(M(t)[0]), Y(M(t)[1])) for t in np.linspace(0, 2*np.pi, 40)], fill=(86, 32, 30), width=9)
    for s in (-1, 1): d.line([(X(s*.043), Y(-.066)), (X(s*.060), Y(-.044)), (X(s*.072), Y(-.030))], fill=(74, 26, 24), width=8)                                  # corners torn towards the ears
    for k in range(5): t = [(X(v), Y(.078+k*.010+.004*np.sin(v*60+k)+g.normal(0, .0006))) for v in np.linspace(-.045+k*.004, .045-k*.004, 14)]; d.line(t, fill=(92, 80, 64), width=3)
    save("face_scare", grain(arr(i.resize((w, h), Image.LANCZOS)), 5))
def palm(ink=False):                                                                                                                                                 # held flat against the lens: three long scars, one short
    S = 768; i = Image.new("RGBA", (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(i); c = (150, 122, 98, 255); e = (70, 48, 38, 255)
    def fing(x0, y0, x1, y1, r0, r1): n = 40; [d.ellipse((x0+(x1-x0)*t-(r0+(r1-r0)*t), y0+(y1-y0)*t-(r0+(r1-r0)*t), x0+(x1-x0)*t+(r0+(r1-r0)*t), y0+(y1-y0)*t+(r0+(r1-r0)*t)), fill=c) for t in np.linspace(0, 1, n)]
    F_ = [(250, 400, 150, 90, 50, 36), (345, 380, 310, 30, 54, 38), (445, 380, 470, 40, 53, 37), (535, 410, 620, 120, 47, 33), (250, 600, 60, 410, 58, 40)]; [fing(*f) for f in F_]; d.rounded_rectangle((205, 350, 580, 768), 90, fill=c)
    a = arr(i.convert("RGB")); al = np.asarray(i.split()[3])/255.; yy, xx = np.mgrid[:S, :S]; ed = gf(al, 16); a = tint(a, np.clip((1-ed)*1.9, 0, 1), "3a261e"); a = tint(a, fbm(S, S, 6, 5)-.4, "7a5a46", 1.2); a = tint(a, g2(xx, yy, 390, 560, 120, 130), "b89478", .6)
    j = img(a); d = ImageDraw.Draw(j)
    for P in ([(230, 480), (380, 520), (560, 470)], [(250, 420), (400, 440), (540, 400)], [(300, 740), (330, 600), (250, 500)]): d.line(P, fill=(92, 62, 50), width=7, joint="curve")
    [d.line((f[0]+(f[2]-f[0])*t-30, f[1]+(f[3]-f[1])*t, f[0]+(f[2]-f[0])*t+30, f[1]+(f[3]-f[1])*t+4), fill=(96, 66, 52), width=6) for f in F_ for t in (.38, .7)]
    if ink: a = arr(j); s_ = np.clip(1.25-np.hypot((xx-312)/40, (yy-44)/62), 0, 1)+.8*np.clip(1-np.hypot((xx-322)/44, (yy-150)/90), 0, 1); a = tint(a, np.clip(s_*(1.1+fbm(S, S, 14, 8)-.5), 0, .92), "9a0f0c"); save("palm_ink", grain(arr(img(a).resize((256, 256), Image.LANCZOS)), 6), np.asarray(i.split()[3].resize((256, 256), Image.LANCZOS))/255.); return
    for k, (x, L) in enumerate(((292, 250), (360, 275), (430, 255), (500, 105))): P = [(x+26*t+5*np.sin(t*7+k), 440+L*t) for t in np.linspace(0, 1, 12)]; d.line(P, fill=(58, 14, 14), width=24, joint="curve"); d.line(P, fill=(168, 60, 48), width=9, joint="curve")
    save("palm", grain(arr(j.resize((256, 256), Image.LANCZOS)), 6), np.asarray(i.split()[3].resize((256, 256), Image.LANCZOS))/255.)
# ---------- a mask of paper and paste, as sold for the mid-autumn feast ----------
def mask():
    w = 256; yy, xx = np.mgrid[:w, :w]; x = xx/w*2-1; y = 1-yy/w*2; a = fill(w, w, "d8ccb0"); a = tint(a, fbm(w, w, 4, 5)-.4, "b09c78", 1.3); a = tint(a, np.abs(fbm(w, w, 6, 4)-.5) < .008, "7a6448", .7); [None]
    for s in (-1, 1): a = tint(a, g2(x, y, s*.55, -.18, .20, .17) > .5, "b8322a", .88); a = tint(a, g2(x, y, s*.36, .22, .20, .20), "3a2c24", .55)
    i = img(a).resize((768, 768), Image.LANCZOS); d = ImageDraw.Draw(i); P = lambda x, y: ((x+1)*384, (1-y)*384)
    for s in (-1, 1):
        c = P(s*.36, .22); d.ellipse((c[0]-52, c[1]-46, c[0]+52, c[1]+46), fill=(150, 34, 28)); d.ellipse((c[0]-38, c[1]-33, c[0]+38, c[1]+33), fill=(6, 5, 5)); d.line([P(s*.12, .52), P(s*.34, .62), P(s*.60, .54)], fill=(30, 22, 18), width=18, joint="curve"); [d.line([P(s*.16, -.30-k*.05), P(s*.46, -.26-k*.10), P(s*.80, -.22-k*.17)], fill=(28, 20, 16), width=6, joint="curve") for k in range(3)]
    c = P(0, -.26); d.ellipse((c[0]-40, c[1]-30, c[0]+40, c[1]+30), fill=(34, 22, 20)); d.line([P(-.34, -.56), P(0, -.50), P(.34, -.56)], fill=(40, 16, 14), width=12, joint="curve"); d.polygon([P(-.07, -.51), P(.07, -.51), P(.055, -.68), P(-.055, -.68)], fill=(232, 222, 192), outline=(40, 26, 20)); d.line([P(0, -.51), P(0, -.68)], fill=(40, 26, 20), width=5)
    [d.arc((P(0, .72)[0]-60-k*26, P(0, .72)[1]-30-k*14, P(0, .72)[0]+60+k*26, P(0, .72)[1]+30+k*14), 200, 340, fill=(176, 44, 34), width=9) for k in range(3)]; a = arr(i.resize((w, w), Image.LANCZOS)); a = tint(a, fbm(w, w, 9, 4)-.52, "5a4630", 2.2); save("rat_mask", grain(a, 6))
    a = fill(64, 64, "c8baa0"); a = tint(a, fbm(64, 64, 3, 4)-.4, "9a8664", 1.4); save("mask_back", grain(a, 6))
# ---------- things that come out of the walls ----------
def stains():
    for k in range(4):                                                                                                                                       # a face you only see the second time
        w = 192; yy, xx = np.mgrid[:w, :w]; x = xx/w*2-1; y = 1-yy/w*2; q = fbm(w, w, 4, 5); x2 = x+(q-.5)*.35; y2 = y+(fbm(w, w, 4, 5)-.5)*.35; r = np.random.default_rng(k+5); gap = [.16, .30, .22, .36][k]
        m = np.clip(1.25-(x2/.62)**2-(y2/.86)**2, 0, 1)*.55; hole = g2(x2, y2, -.26, .22, .15, .11+.03*k)+g2(x2, y2, .26, .24, .14, .10+.03*(3-k))+g2(x2, y2, 0, -.42, .17+.03*k, gap)+.5*g2(x2, y2, 0, -.05, .07, .10); m = np.clip(m*.65+hole*1.0, 0, 1); 
        for _ in range(9): cx = r.uniform(-.6, .6); m = np.maximum(m, np.exp(-((x-cx-(y*.05))/.02)**2)*np.clip((r.uniform(-.4, .3)-y)*1.4, 0, 1)*np.clip(1-np.abs(x)/.7, 0, 1)*.6)
        soft(f"stainface{k}", tint(fill(w, w, "1c1510"), q-.3, "33261a", 1.2), np.clip(m*1.15*(.7+.6*fbm(w, w, 16, 3)), 0, 1))
    w = 192; i = Image.new("L", (w*2, w*2), 0); ImageDraw.Draw(i).text((w, w), "囍", font=han(330), fill=255, anchor="mm"); m = np.asarray(i.resize((w, w), Image.LANCZOS), float)/255; m = np.clip(gf(m, 1.2)*1.6-.25+(fbm(w, w, 20, 3)-.5)*.6, 0, 1); d_ = np.zeros((w, w)); r = np.random.default_rng(2)
    for _ in range(26): x, y = r.integers(24, 168), r.integers(30, 160); L = r.integers(10, 60); s = m[y, x] > .5; d_[y:y+L, x:x+2] = np.maximum(d_[y:y+L, x:x+2], .85*s)
    soft("hy_red", tint(fill(w, w, "a01410"), fbm(w, w, 9, 3)-.4, "5a0a0a", 1.4), np.clip(np.maximum(m, d_), 0, 1))
    w, h = 512, 192; i = Image.new("L", (w*2, h*2), 0); d = ImageDraw.Draw(i); r = np.random.default_rng(6); x = -20                                          # who stands behind him, as the water sees them
    while x < w*2+40:
        H = r.integers(210, 300); q = r.integers(26, 38); y0 = h*2-H; d.ellipse((x-q*.62, y0, x+q*.62, y0+q*1.6), fill=255); d.polygon([(x-q*1.25, y0+q*2.2), (x-q*.4, y0+q*1.5), (x+q*.4, y0+q*1.5), (x+q*1.25, y0+q*2.2), (x+q*1.5, h*2), (x-q*1.5, h*2)], fill=255); k = r.integers(0, 4)
        if k == 0: d.polygon([(x-q*1.5, y0+q*.55), (x, y0-q*.6), (x+q*1.5, y0+q*.55)], fill=255)
        if k == 1: [d.ellipse((x+s*q*.75-q*.42, y0-q*.35, x+s*q*.75+q*.42, y0+q*.5), fill=255) for s in (-1, 1)]
        x += int(q*r.uniform(2.0, 3.1))
    m = np.asarray(i.resize((w, h), Image.LANCZOS), float)/255; soft("p_crowd", fill(w, h, "000000"), m)
# ---------- the guest book, prints on the floor, signs ----------
def book():
    try: from textures_places import pf
    except Exception: pass
    NM = "Lò Văn Pành|Hà Thị Mơ|Tòng Văn Ín|Cà Thị Xôm|Quàng Văn Bun|Lường Thị Piêng|Tạ Văn Khiết|Hoàng Thị Lả|Bạc Văn Ơn|Vì Thị Sương|Lò Thị Hặc|Đèo Văn Chựa|Cầm Thị Phóng|Tạ Thị Nhài|Hà Văn Tếnh|Lường Văn Sòm|Quàng Thị Én|Tòng Thị Thim|Cà Văn Hoan|Bạc Thị Loan|Vì Văn Pản|Lò Văn Yêu|Hoàng Văn Sính|Đèo Thị Bó|Cầm Văn Tại|Tạ Văn Lãm".split("|")
    for side in (0, 1):
        w, h = 256, 352; a = aged(fill(w, h, "dccba0"), .7, "7a5a34"); i = img(a); d = ImageDraw.Draw(i); r = np.random.default_rng(side+1); [d.line((14, 34+k*26, w-14, 34+k*26), fill=(170, 60, 48), width=1) for k in range(12)]; d.rectangle((9, 9, w-10, h-10), outline=(170, 60, 48), width=2)
        for k in range(11 if side == 0 else 8):
            f = ImageFont.truetype(F+"PlaywriteVN.ttf", 13); nme = NM[(k+side*13) % len(NM)]; b = Image.new("L", (240, 40), 0); q = ImageDraw.Draw(b); q.text((4+int(r.integers(0, 10)), 4), nme, font=f, fill=255, stroke_width=1 if r.random() < .5 else 0); b = b.rotate(r.uniform(-1.6, 1.6), resample=Image.BICUBIC); ink = (26, 20, 18) if r.random() < .7 else (92, 20, 18); i.paste(ink, (18, 14+k*26), b); i.paste(ink, (18, 14+k*26), b)
        save(f"guest_{'lr'[side]}", grain(arr(i), 4))
    w = 64; i = Image.new("L", (256, 256), 0); d = ImageDraw.Draw(i); d.ellipse((74, 118, 182, 214), fill=255); [d.ellipse((x-26, y-32, x+26, y+32), fill=255) for x, y in ((52, 92), (98, 52), (156, 52), (204, 92))]; m = np.asarray(i.resize((w, w), Image.LANCZOS), float)/255; soft("wetprint", fill(w, w, "0c1012"), m*.85)
    for n, t in (("sign_f2", "TẦNG 2"), ("sign_f3", "TẦNG 3")): i, d = page(128, 64, "2c4a7a"); d.rectangle((2, 2, 125, 61), outline=(220, 214, 196), width=2); ctext(d, 64, 16, t, font(24), (232, 226, 208)); save(n, aged(arr(i), .3))
    a = fill(128, 128, "a89878"); a = tint(a, fbm(128, 128, 3, 5)-.4, "6e5c40", 1.2); save("clay", grain(a, 6)); a = fill(64, 64, "ffb040"); yy, xx = np.mgrid[:64, :64]; a = tint(a, fbm(64, 64, 4, 3)-.3, "ff5a18", 1.6); save("ember", a)
    w, h = 64, 96; yy, xx = np.mgrid[:h, :w]; q = np.clip(1.15-(np.abs(xx-32)/(6+18*(yy/h)))**2, 0, 1)*np.clip(yy/10, 0, 1); a = tint(tint(fill(w, h, "ff8a20"), (yy/h-.35)*1.6, "ffe070"), 1-yy/30, "d83a10"); save("flame", a, q)
if __name__ == "__main__":
    people(); scare(); palm(); palm(True); mask(); stains(); book()
    if SHEET:
        L = T.DONE; s = Image.new("RGB", (6*260, (len(L)+5)//6*260), (96, 90, 80)); [(lambda q: s.paste(q.resize((256, 256), Image.NEAREST), (k%6*260, k//6*260), q.resize((256, 256), Image.NEAREST).split()[3]))(Image.open(f"{OUT}/{n}.png").convert("RGBA")) for k, n in enumerate(L)]; s.save(SHEET[0])
    print(len(T.DONE), "textures")
