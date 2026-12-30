"""Textures of the village lane, school, station, bus, film and papers.   python art/textures_places.py [sheet.png]"""
import sys; sys.argv, A = [sys.argv[0]], sys.argv[1:]
from textures import *; import textures as T
T.DONE.clear(); K = (38, 34, 30); RED = (168, 34, 28); SRC = ROOT + "/art/src/"
def pf(s): return ImageFont.truetype(F + "PlaywriteVN.ttf", s)
def han(s): return ImageFont.truetype("C:/Windows/Fonts/simsun.ttc", s)
def rgb(s): return tuple(int(v) for v in hx(s))
def sheet_of(w, h, c): return page(w, h, c)
# ---------- village lane ----------
def lane():
    w = 256; a = fill(w, w, "4a3a28"); a = tint(a, fbm(w, w, 4, 6), "2c2118", 1.1); a = tint(a, fbm(w, w, 24, 3) - .5, "6d5940", 1); xx = np.arange(w)[None] * np.ones((w, 1))
    for c in (74, 182): a = tint(a, np.exp(-((xx - c + 6*np.sin(np.arange(w)[:, None]*2*np.pi/w)) / 15) ** 2), "1f1812", .75)            # cart ruts
    p = fbm(w, w, 5, 4); a = tint(a, np.clip((p - .60) * 14, 0, 1), "1a2226", .9); a = tint(a, np.clip((p - .66) * 20, 0, 1), "3a4a52", .5)      # water lying in them
    i = img(a); d = ImageDraw.Draw(i)
    for _ in range(130): x, y, r = rng.integers(0, w), rng.integers(0, w), rng.integers(1, 5); d.ellipse((x, y, x+r+1, y+r), fill=rgb(rng.choice(["7a6a50", "5a4c3a", "8d7d62", "33291e"])))
    for _ in range(40): x, y = rng.integers(0, w, 2); d.line((x, y, x+rng.integers(-9, 9), y+rng.integers(-5, 5)), fill=rgb(rng.choice(["a08a4e", "7a6a38"])))
    save("mud", grain(arr(i), 6))
    w = 256; i = Image.new("RGB", (w, w), rgb("3c2a1e")); d = ImageDraw.Draw(i)                        # laterite blocks, moss
    for r in range(8):
        x = -(r % 2) * 32
        while x < w: q = 64; c = hx(rng.choice(["8a4e30", "7a452c", "955a38", "6d3d28"])) * rng.uniform(.8, 1.1); [d.rectangle((x+o+2, r*32+2, x+o+q-2, r*32+30), fill=tuple(int(v) for v in np.clip(c, 0, 255))) for o in (0, w, -w)]; x += q
    a = arr(i); a = tint(a, fbm(w, w, 34, 2) > .62, "3a2418", .8); a = tint(a, np.clip((fbm(w, w, 4, 5) - .5) * 3, 0, 1), "3f4c26", .75); save("laterite", grain(a, 8))
    i = Image.new("RGB", (w, w), rgb("5e5646")); d = ImageDraw.Draw(i)                                 # old thin bricks under fallen plaster
    for r in range(21):
        for c in range(-1, 6): x = c*48 + (r % 2)*24; q = hx(rng.choice(["8a4a36", "7c4030", "965642", "6a3a2c"])) * rng.uniform(.8, 1.1); d.rectangle((x+1, r*12+1, x+46, r*12+11), fill=tuple(int(v) for v in np.clip(q, 0, 255)))
    a = arr(i); m = fbm(w, w, 3, 5) < .56; pl = tint(fill(w, w, "9b9478"), fbm(w, w, 4, 5), "5d5a48", 1.1); a = np.where(m[..., None], pl, a); e = m & ~np.roll(m, 1, 0); a[e] *= .55; yy = np.arange(w)[:, None] / w * np.ones((1, w)); a = tint(a, np.clip(yy - .55, 0, 1) * 2 * fbm(w, w, 6, 4) * 1.6, "2b3420", 1); a = tint(a, np.clip((fbm(w, w, 5, 5) - .55) * 4, 0, 1), "3a4628", .6); save("village_wall", grain(a, 5))
    i = Image.new("RGB", (128, 128), rgb("2a1c16")); d = ImageDraw.Draw(i)                              # small curved tiles
    for r in range(9):
        for c in range(-1, 9): x = c*16 + (r % 2)*8; q = hx(rng.choice(["7a4634", "6a3c2e", "8a5440", "58362a"])) * rng.uniform(.75, 1.1); f = tuple(int(v) for v in np.clip(q, 0, 255)); d.rectangle((x, r*16-6, x+14, r*16+8), fill=f); d.pieslice((x, r*16, x+14, r*16+15), 0, 180, fill=f)
    a = arr(i); save("roof_tile", grain(tint(a, np.clip((fbm(128, 128, 4, 4) - .5) * 3, 0, 1), "3c4430", .8), 7))
    a = fill(128, 128, "5c4a2c"); a *= (.72 + .5 * vn(128, 128, 48, 5))[..., None]; save("thatch", grain(tint(a, fbm(128, 128, 4) - .45, "2a2418", 1.2), 9))
    wood("door_old", "4e3826", "20150e", 5, .7); cloth("red_cloth", "8e1f1a"); a = fill(128, 128, "a3231b"); a *= (.86 + .18 * np.sin(np.arange(128) * np.pi / 8))[:, None, None] ; save("lantern", grain(tint(a, fbm(128, 128, 4) - .5, "d8662c", .8), 5))
    i, d = page(128, 128, "a02018"); g = rgb("d9b04a"); f = han(92); d.text((64, 62), "囍", font=f, fill=g, anchor="mm"); d.rectangle((3, 3, 124, 124), outline=g, width=2); save("hy_gold", grain(arr(i), 5))
    i, d = page(96, 256, "9a2018"); [d.text((48, 40+k*58), c, font=han(46), fill=rgb("1c1410"), anchor="mm") for k, c in enumerate("迎婚大吉")]; save("couplet", aged(arr(i), .5, "3a1410"))
# ---------- school ----------
def school():
    w, h = 512, 332; H = 3.4; ppm = h / H; yy = np.arange(h)[:, None] * np.ones((1, w)); a = fill(w, h, "d8b45c"); a = tint(a, fbm(w, h, 2, 5), "e2c67a", .8); a = tint(a, fbm(w, h, 6, 5) - .45, "a8843c", .8); y0 = int(h - 1.0*ppm); a = tint(a, yy > y0, "8a5a34", .85); a[y0-3:y0] *= .7
    for _ in range(22): x = rng.integers(0, w); L = rng.integers(30, 220); a = tint(a, np.exp(-((np.arange(w) - x) / rng.uniform(2, 8)) ** 2)[None] * np.clip(1 - yy / L, 0, 1) * fbm(w, h, 14, 3), "4d4630", .8)
    a = tint(a, np.clip((yy/h - .88) * 8, 0, 1) * fbm(w, h, 9, 3), "4a4a30", 1.2); a[:10] = a[:10]*.2 + hx("d9d2bc")*.8; save("school_wall", grain(a, 4))
    a = fill(w, h, "d9d3b8"); a = tint(a, fbm(w, h, 2, 5), "c4bb98", .8); a = tint(a, yy > y0, "7d9184", .95); a[y0-3:y0] *= .7; a = tint(a, np.clip((fbm(w, h, 5, 5) - .52) * 3, 0, 1), "8f8564", .5); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(40): x, y = rng.integers(0, w-20), rng.integers(y0-20, h-8); d.line((x, y, x+rng.integers(4, 24), y+rng.integers(-2, 3)), fill=(120, 116, 98))
    save("class_wall", grain(arr(i), 4))
    a = fill(512, 192, "2c4238"); a = tint(a, fbm(512, 192, 3, 5, .5), "4a6054", .9); a = tint(a, vn(512, 192, 4, 40) - .5, "62766a", .7); i = img(a); d = ImageDraw.Draw(i); c = (206, 208, 196)       # board, last week's class still showing through
    d.text((18, 10), "Thứ Hai, ngày 4 tháng 9 năm 2006", font=pf(12), fill=(178, 184, 172)); d.text((18, 38), "Nghi lễ vòng đời", font=pf(22), fill=c); d.line((18, 78, 205, 79), fill=c, width=2); [d.text((24, 92+k*22), t, font=pf(10), fill=(176, 182, 170)) for k, t in enumerate(["1. Sinh", "2. Trưởng thành", "3. Cưới", "4. Tang"])]; save("school_board", grain(arr(i), 5))
    i, d = page(512, 64, "a02820"); ctext(d, 256, 10, "THI ĐUA DẠY TỐT - HỌC TỐT", font(30), rgb("f0d060")); save("banner", grain(arr(i) * (1 + .1*np.sin(np.arange(512)/14))[None, :, None], 5))
    i, d = page(256, 96, "2c4c7c"); w_ = (232, 226, 206); ctext(d, 128, 6, "BỘ VĂN HÓA - THÔNG TIN", font(10), w_); ctext(d, 128, 24, "TRƯỜNG ĐẠI HỌC", font(20), w_); ctext(d, 128, 50, "VĂN HÓA HÀ THÀNH", font(22), w_); d.rectangle((3, 3, 252, 92), outline=w_, width=2); save("school_sign", aged(arr(i), .35, "1c2838"))
    i, d = page(128, 96, "b3261e"); s = [(64+30*np.cos(-np.pi/2+k*np.pi/5)*(1 if k % 2 == 0 else .4), 48+30*np.sin(-np.pi/2+k*np.pi/5)*(1 if k % 2 == 0 else .4)) for k in range(10)]; d.polygon(s, fill=(236, 196, 60)); save("flag", grain(arr(i), 6))
    i, d = page(256, 192, "6f8f74"); 
    for k, (x, y, q, r, t) in enumerate(((10, 12, 70, 88, "THÔNG BÁO"), (90, 8, 72, 58, "LỊCH HỌC BÙ"), (172, 14, 74, 90, "CLB VĂN NGHỆ"), (94, 76, 66, 96, "THI LẠI"), (12, 112, 70, 66, "TÌM TRỌ"), (174, 116, 70, 62, "MẤT THẺ SV"))): d.rectangle((x+2, y+2, x+q+2, y+r+2), fill=(66, 86, 70)); d.rectangle((x, y, x+q, y+r), fill=rgb(["e6dcc0", "dcd6c4", "e8c9a8", "d8dccc", "ecd884", "e6dcc0"][k])); ctext(d, x+q/2, y+5, t, font(9), RED if k % 2 else K); lines(d, x+6, y+22, q-12, (r-28)//6, 6)
    save("notice_board", grain(arr(i), 4))
    i, d = page(128, 128, "d8cfae"); d.rectangle((0, 0, 127, 127), outline=(120, 60, 30), width=5); ctext(d, 64, 16, "TRÀ ĐÁ", font(24), RED); ctext(d, 64, 48, "Trà nóng 500đ", font(12), K); ctext(d, 64, 66, "Kẹo lạc 500đ", font(12), K); ctext(d, 64, 84, "Nhân trần 1000đ", font(12), K); ctext(d, 64, 104, "KHÔNG BÁN CHỊU", font(11), RED); save("tea_sign", aged(arr(i)))
    a = fill(128, 128, "7a5230"); a = tint(a, fbm(128, 128, 2, 5, 14) - .3, "4a2e18", 1.2); i = img(a); d = ImageDraw.Draw(i); [d.text((rng.integers(4, 80), rng.integers(4, 112)), t, font=font(9, "Regular"), fill=(44, 28, 18)) for t in ("K50", "chán", "A + H", "đói", "2005", "ngủ")]; save("desk_top", grain(arr(i), 5))
    for n, cs, k, r in (("flame_leaves", ["4a7a3a", "3a6430", "5a8a44", "2e5428"], 420, (2, 6)), ("flame_flowers", ["c8321e", "e04a24", "a82418", "d86030"], 130, (2, 6))):
        i = Image.new("RGBA", (128, 128), (60, 90, 45, 0) if n[-1] == "s" and "l" in n[6:7] else (170, 40, 24, 0)); d = ImageDraw.Draw(i)
        for _ in range(k): a_ = rng.uniform(0, 6.28); q = 58*rng.uniform(0, 1)**.6; x, y = 64+q*np.cos(a_), 64+q*np.sin(a_); w_, h_ = rng.integers(*r), rng.integers(*r); d.ellipse((x-w_, y-h_/2, x+w_, y+h_/2), fill=(*rgb(rng.choice(cs)), 255))
        save(n, arr(i.convert("RGB")), np.asarray(i)[..., 3] / 255)
# ---------- slides ----------
def slides():
    def base(t, n): i, d = page(256, 192, "e9e4cf"); ctext(d, 128, 6, t, font(13), K); d.text((236, 176), str(n), font=font(10), fill=K); return i, d
    def man(d, x, y, h, c, hat=None, hold=None, bow=0):                       # a small printed figure
        r = h*.1; d.polygon((x-r*1.5, y, x+r*1.5, y, x+r*.9+bow, y-h*.72, x-r*.9+bow, y-h*.72), fill=c, outline=K); d.ellipse((x-r+bow*1.5, y-h, x+r+bow*1.5, y-h+2*r), fill=(222, 188, 150), outline=K)
        if hat == "khan": d.ellipse((x-r*1.25+bow*1.5, y-h-r*.4, x+r*1.25+bow*1.5, y-h+r*.7), fill=(40, 40, 60))
        if hat == "veil": d.polygon((x-r*1.7, y-h*.5, x+r*1.7, y-h*.5, x+r*.8, y-h-r*.5, x-r*.8, y-h-r*.5), fill=(180, 40, 36), outline=K)
        if hold: d.ellipse((x+r*1.2, y-h*.55, x+r*3, y-h*.42), fill=(176, 44, 38), outline=K)
    i, d = base("Người Kinh: trầu cau, rước dâu", 1); d.rectangle((14, 60, 84, 150), fill=(120, 60, 34), outline=K); d.rectangle((26, 74, 72, 100), fill=(190, 44, 36), outline=K); d.rectangle((22, 110, 76, 118), fill=(214, 170, 70), outline=K); [d.line((40+k*9, 110, 41+k*9, 92), fill=RED, width=2) for k in range(3)]; [man(d, 112+k*32, 156, 76, c, h, k % 2 == 0) for k, (c, h) in enumerate((((60, 80, 130), "khan"), ((176, 50, 60), "veil"), ((70, 110, 80), "khan"), ((120, 80, 120), None)))]; d.line((10, 157, 246, 157), fill=K, width=2); save("slide0", grain(arr(i), 3))
    i, d = base("Người Dao: thầy trừ tà trên đường", 2); d.polygon((0, 150, 60, 60, 110, 118, 160, 48, 256, 150), fill=(150, 160, 140)); d.line((0, 158, 256, 150), fill=K, width=2); man(d, 70, 156, 74, (30, 30, 40), "khan"); d.line((80, 112, 104, 84), fill=(90, 90, 100), width=4); man(d, 160, 154, 70, (170, 40, 44), "veil")
    for k in range(5): x, y = 196+k*9, 138-k*7; d.ellipse((x-7, y-10, x+7, y+16), fill=(196, 192, 176), outline=(130, 126, 116)); d.ellipse((x-4, y-5, x-1, y-1), fill=K); d.ellipse((x+2, y-5, x+5, y-1), fill=K)
    save("slide1", grain(arr(i), 3))
    i, d = base("Người H'Mông: bài hát \"Xin mở cửa\"", 3); d.polygon((110, 66, 180, 34, 250, 66), fill=(120, 90, 60), outline=K); d.rectangle((120, 66, 240, 156), fill=(170, 130, 86), outline=K); d.rectangle((160, 88, 200, 156), fill=(84, 54, 34), outline=K); d.line((180, 88, 180, 156), fill=K, width=2); man(d, 78, 156, 80, (40, 50, 90), "khan"); man(d, 40, 156, 72, (150, 50, 70), None); [d.text((92+k*11, 84-k*9), "♪", font=ImageFont.truetype("C:/Windows/Fonts/seguisym.ttf", 16), fill=K) for k in range(3)]; ctext(d, 128, 166, "Khi ra về, không ai quay đầu nhìn lại.", font(11), RED); save("slide2", grain(arr(i), 3))
    i, d = base("Minh hôn 冥婚", 4) if False else page(256, 192, "e9e4cf"); ctext(d, 118, 6, "Minh hôn", font(15), K); d.text((158, 5), "冥婚", font=han(18), fill=K); [d.rectangle((x, 60, x+44, 132), fill=(96, 52, 30), outline=K) for x in (60, 152)]; [d.text((x+22, 96), c, font=han(26), fill=rgb("d9b04a"), anchor="mm") for x, c in ((60, "郎"), (152, "婦"))]; d.line((104, 96, 152, 96), fill=RED, width=3); d.ellipse((118, 86, 138, 106), fill=RED); [(d.rectangle((x, 122, x+6, 146), fill=(232, 226, 210), outline=K), d.polygon((x, 122, x+3, 110, x+6, 122), fill=(230, 150, 50))) for x in (30, 220)]; d.rectangle((16, 146, 240, 154), fill=(120, 60, 34), outline=K); ctext(d, 128, 164, "Cô dâu, chú rể, hoặc cả hai, đã chết", font(11), K); save("slide3", grain(arr(i), 3))
    for k in (0, 1):
        p = Image.open(SRC + f"print{k}.png").convert("RGB"); q = p.resize((512, 384), Image.LANCZOS); a = arr(q); j = np.roll(a, (1, 2), (0, 1)); lum = a.mean(-1, keepdims=True); a = np.where(lum < 60, a, j*.5 + a*.5); m = fbm(512, 384, 40, 3); a = tint(a, (m > .66) * (lum[..., 0] > 60), "dcc188", .6); a = aged(a, .35); save(("print", "print_stare")[k], a)
        i, d = page(256, 192, "e9e4cf"); ctext(d, 128, 3, "Tranh Đông Hồ: Đám cưới chuột", font(14), K); i.paste(img(a).resize((224, 164), Image.LANCZOS), (16, 24)); save(("slide4", "slide5")[k], arr(i))
# ---------- the lesson: what she writes on the board, and the book on his desk ----------
LESSON = [
 ("1. Người Kinh", ["trầu cau", "rước dâu", "gia tiên"], "NGƯỜI KINH", "112", ["Lễ cưới mở đầu bằng", "miếng trầu, quả cau.", "Nhà trai rước dâu về,", "cô dâu chú rể thắp", "hương trước bàn thờ", "gia tiên để báo với", "tổ tiên."], "trầu cau + gia tiên!!"),
 ("2. Người Dao", ["thầy cúng", "trừ tà", "trên đường"], "NGƯỜI DAO", "113", ["Trên đường đưa dâu,", "ma có thể bám theo", "cô dâu. Trước khi cô", "dâu bước vào nhà,", "thầy cúng làm lễ", "trừ tà."], "đi đường đừng ngoái lại?"),
 ("3. Người H'Mông", ["ông mối", "bài \"Xin mở cửa\"", "không quay đầu"], "NGƯỜI H'MÔNG", "114", ["Nhà gái đóng cửa thì", "ông mối phải hát bài", "\"Xin mở cửa\".", "Khi ra về, không ai", "được quay đầu", "nhìn lại."], "xem Chuyện của Pao!"),
 ("4. Minh hôn", ["Trung Quốc", "cô dâu, chú rể", "đã chết"], "MINH HÔN", "115", ["Đám cưới mà cô dâu,", "chú rể, hoặc cả hai,", "đã chết.", "Người ta gọi tên hai", "người trước bài vị."], "ai gọi?")]
def lesson():                      # reads finished pictures, so it can run alone: python art/textures_places.py lesson
    base = Image.open(f"{OUT}/school_board.png").convert("RGB").crop((290, 0, 512, 139)).resize((256, 160), Image.LANCZOS); c = (214, 216, 204); dim = (178, 184, 172); red = (120, 40, 34)
    for k in range(5):
        i = base.copy(); d = ImageDraw.Draw(i); d.text((10, 6), "Thứ Hai, ngày 4 tháng 9 năm 2006", font=pf(11), fill=dim); d.text((10, 24), "Nghi lễ vòng đời", font=pf(15), fill=dim); d.line((10, 53, 128, 54), fill=dim)
        if k < 4:
            t, w, *_ = LESSON[k]; d.text((10, 54), t, font=pf(18), fill=(236, 218, 140)); [d.text((22, 88+n*21), "- "+x, font=pf(12), fill=c) for n, x in enumerate(w)]
        else: d.text((10, 56), "Đám cưới chuột", font=pf(18), fill=(236, 218, 140)); d.text((22, 98), "- con mèo?", font=pf(14), fill=c)
        save(f"lesson{k}", grain(arr(i), 3))
    P = "eee7d0"; ink = (44, 40, 38)
    def side(left): i, d = page(176, 240, P); [d.line(((175-x if left else x), 0, (175-x if left else x), 240), fill=tuple(int(v*(.62+.045*x)) for v in rgb(P))) for x in range(8)]; return i, d
    i, d = side(True); ctext(d, 84, 60, "NGHI LỄ", font(22), red); ctext(d, 84, 88, "VÒNG ĐỜI", font(22), red); ctext(d, 84, 124, "Giáo trình", font(12), ink); ctext(d, 84, 210, "Hà Nội, 2004", font(10), ink); save("book0l", grain(arr(i), 3))
    i, d = side(False); ctext(d, 92, 14, "CHƯƠNG BA", font(12), ink); ctext(d, 92, 34, "CƯỚI", font(26), red); [d.text((18, 84+n*22), t, font=font(11), fill=ink) for n, t in enumerate(["Người Kinh ....... 112", "Người Dao ........ 113", "Người H'Mông ... 114", "Minh hôn ........... 115"])]; d.text((22, 200), "Sách của Dũng, K45", font=pf(12), fill=(50, 70, 150)); save("book0r", grain(arr(i), 3))
    for k, (_, _, head, no, text, pen) in enumerate(LESSON):
        i, d = side(True); pic = Image.open(f"{OUT}/slide{k}.png").convert("RGB").crop((8, 30, 248, 160)).resize((152, 82), Image.LANCZOS); g = arr(pic).mean(-1, keepdims=True); pic = img(arr(pic)*.45+g*np.array([1.0, .93, .80])*.55)
        ctext(d, 84, 12, head, font(15), red); i.paste(pic, (8, 48)); d.rectangle((8, 48, 160, 130), outline=ink); ctext(d, 84, 136, f"Hình {k+7}", font(10), ink); lines(d, 14, 162, 140, 9, 7, (150, 142, 124)); d.text((10, 224), no, font=font(10), fill=ink); save(f"book{k+1}l", grain(arr(i), 3))
        i, d = side(False); [d.text((16, 16+n*22), t, font=font(13), fill=ink) for n, t in enumerate(text)]; d.text((18, 190), pen, font=pf(13), fill=(50, 70, 150)); d.line((18, 222, 120, 221), fill=(50, 70, 150)); save(f"book{k+1}r", grain(arr(i), 3))
# ---------- paper that matters ----------
def papers():
    ink = (34, 40, 92); w, h = 256, 352; a = fill(w, h, "e2d6b4"); i = img(a); d = ImageDraw.Draw(i)
    for y in range(40, h-10, 22): d.line((0, y, w, y), fill=(178, 186, 190))
    d.line((30, 0, 30, h), fill=(206, 140, 130))
    def line(t, x, y, s=13, c=ink):                                          # one letter at a time, never quite level
        f = pf(s)
        for ch in t: d.text((x, y + rng.normal(0, .5)), ch, font=f, fill=c); x += d.textlength(ch, font=f) + rng.normal(0, .2)
    d.arc((30, 24, 58, 56), 250, 95, fill=ink, width=3); d.arc((22, 34, 58, 62), 20, 150, fill=ink, width=3); d.line((38, 26, 34, 52), fill=ink, width=3)      # her D: a sickle laid down
    line("ũng ơi về nhà.", 60, 34); line("Về trước rằm.", 38, 78); line("Về trước khi quá muộn.", 38, 100); line("Đừng vào làng sau khi trời tối.", 38, 144, 11); line("Nếu nghe tiếng kèn trống", 38, 188, 12); line("thì cứ đi,", 38, 210, 12); line("đừng quay đầu lại.", 38, 232, 12); line("Mẹ.", 178, 276, 14); line("Mang theo cái gì của ông nội.", 40, 318, 10, (140, 136, 146)); d.line((0, 176, w, 177), fill=(190, 176, 142)); d.line((0, 175, w, 175), fill=(236, 226, 198)); a = aged(arr(i), .45); a = tint(a, np.exp(-(((np.mgrid[:h, :w][1]-214)/30)**2 + ((np.mgrid[:h, :w][0]-210)/22)**2)) * fbm(w, h, 8, 3) * 1.5, "7a6034", .7); save("p_letter", a)
    a = fill(256, 160, "d9c698"); i = img(a); d = ImageDraw.Draw(i); k = 0
    for y in range(0, 160, 10): d.line((0, y, 256, y+3), fill=(206, 186, 138))
    f = pf(10); d.text((84, 84), "Gửi: Tạ Văn Dũng", font=f, fill=ink); d.text((84, 104), "Phòng 204, nhà B4", font=f, fill=ink); d.text((84, 124), "KTX Hà Thành, Hà Nội", font=f, fill=ink); d.text((14, 12), "Mẹ", font=f, fill=ink)
    m = Image.new("L", (256, 160), 0); q = ImageDraw.Draw(m); [q.ellipse((196+r*2.1, 12+r*1.6, 240-r*2.1, 58-r*1.6), outline=255 if r % 2 == 0 else 0, width=1) for r in range(11)]; ov = np.asarray(m, float)/255; ov *= (fbm(256, 160, 20, 3) > .4); a = arr(i); a = tint(a, ov, "9c241c", .95)     # no stamp: a red oval with the lines of a thumb
    i = img(a); d = ImageDraw.Draw(i); d.ellipse((132, 14, 184, 62), outline=(84, 80, 92), width=2); d.text((139, 26), "MƯỜNG", font=font(9), fill=(96, 92, 100)); d.text((137, 38), "KHOANG", font=font(9), fill=(96, 92, 100)); a = arr(i); a = tint(a, np.exp(-(((np.mgrid[:160, :256][1]-160)/20)**2 + ((np.mgrid[:160, :256][0]-52)/9)**2)), "b8a478", .9); save("p_envelope", aged(a, .4))
    a = fill(256, 160, "d2be8e"); i = img(a); d = ImageDraw.Draw(i); d.line((0, 0, 128, 86, 255, 0), fill=(150, 130, 90), width=2); d.line((0, 159, 104, 72), fill=(178, 158, 112)); d.line((255, 159, 152, 72), fill=(178, 158, 112))
    for x in (196, 206, 216, 238): d.line((x, 6, x-9, 58), fill=(70, 46, 28), width=3); d.line((x+1, 7, x-7, 57), fill=(232, 220, 180))        # three together, one apart
    save("p_envelope_back", aged(arr(i), .45))
    i, d = page(256, 300, "c9bf9f"); ctext(d, 128, 3, "TIN HÀ THÀNH", font(24), (120, 24, 20)); ctext(d, 128, 32, "Thứ Hai, 4 tháng 9 năm 2006 - 1.500 đồng", font(8), K); d.line((6, 45, 250, 45), fill=K, width=2); [ctext(d, 128, 50+k*20, t, font(16), K) for k, t in enumerate(["PHÁT HIỆN MỘT LÀNG", "KHÔNG CÒN NGƯỜI", "Ở HUYỆN MƯỜNG KH"])]
    d.rectangle((10, 116, 122, 190), fill=(96, 94, 84)); d.polygon((10, 190, 10, 150, 50, 128, 84, 146, 122, 130, 122, 190), fill=(54, 54, 48)); [(d.polygon((x-10, 176, x, 164, x+10, 176), fill=(26, 26, 24)), d.rectangle((x-7, 176, x+7, 184), fill=(34, 34, 30))) for x in (34, 60, 92)]
    f = font(8, "Medium"); [d.text((130, 116+k*10), t, font=f, fill=K) for k, t in enumerate(["Người đi rừng cho biết", "nhà cửa còn nguyên, cơm", "còn trên mâm, nhưng", "không gặp một ai.", "Ban đêm nghe có tiếng", "kèn trống như đám cưới."])]; [d.text((10, 196+k*10), t, font=f, fill=K) for k, t in enumerate(["Đoàn kiểm tra chưa vào được do", "đường sạt. Tên làng là B"])]; lines(d, 10, 224, 236, 12, 6)
    xx = np.arange(256)[None]; yy = np.arange(300)[:, None]; e = 214 + 9*np.sin(np.arange(300)/9.0) + np.cumsum(rng.normal(0, 1.5, 300))*.6 - 80*np.exp(-((np.arange(300)-206)/12.0)**2) ; e[:46] += 60; m = xx < e[:, None]; a = aged(arr(i), .55); a = tint(a, np.exp(-np.abs(xx - e[:, None])/2.0), "efe6cc", .9); save("p_torn", a, m)
    i, d = page(192, 96, "d8c9a4"); ctext(d, 96, 5, "BẾN XE PHÍA TÂY", font(12), K); ctext(d, 96, 22, "VÉ XE KHÁCH", font(18), RED); d.text((10, 48), "Tuyến: Hà Nội - Mường Khoang", font=font(9), fill=K); d.text((10, 60), "Khởi hành: 9 giờ 30   Ghế: 28", font=font(9), fill=K); d.text((10, 72), "Giá: 65.000 đ", font=font(9), fill=K); d.text((118, 78), "No 0004444", font=font(9), fill=RED); d.line((150, 0, 150, 6), fill=K); save("p_ticket", aged(arr(i), .4))
    i, d = page(192, 256, "8e1c18"); g = rgb("d6a83c"); d.text((96, 100), "囍", font=han(120), fill=g, anchor="mm"); [d.line((x, 40+k*4, x-34, 232-k*5), fill=(28, 10, 8), width=6) for k, x in enumerate((84, 108, 132, 176))]; [d.line((x+4, 42+k*4, x-29, 230-k*5), fill=(226, 206, 170), width=1) for k, x in enumerate((84, 108, 132, 176))]; save("p_slash", aged(arr(i), .4, "2a0c0a"))
    i, d = page(192, 256, "d9cfb0"); ctext(d, 96, 12, "Tao với Tuấn ra quán nét.", pf(11), ink) if False else [d.text((14, 22+k*26), t, font=pf(12), fill=ink) for k, t in enumerate(["Dũng,", "Tao với Tuấn ra quán nét.", "Mì còn 1 gói, đừng ăn.", "Có thư của mày,", "không biết ai để.", "           Long"])]; save("p_longnote", aged(arr(i), .4))
    i, d = page(192, 256, "e0d6b6"); ctext(d, 96, 8, "SỔ TRỰC NHÀ B4", font(15), RED); [d.line((8, y, 184, y), fill=(130, 120, 100)) for y in range(34, 250, 18)]; [d.text((12, 36+k*18), t, font=pf(8), fill=ink) for k, t in enumerate(["2/9  Nghỉ lễ. Vắng.", "3/9  204 ồn 2 giờ sáng", "3/9  Mất 1 bóng đèn", "4/9  Bưu tá: không đến", "4/9  204: không ai gửi gì", "4/9  Có mèo ở cầu thang"])]; save("p_logbook", aged(arr(i), .4))
    i, d = page(256, 160, "d9c8a0"); [d.rectangle((x, 12, x+108, 146), fill=rgb(c), outline=(90, 70, 50)) for x, c in ((14, "b9a67c"), (134, "b9a67c"))]; 
    for cx, c, s in ((40, "5a6a7a", 1.0), (66, "8a4a40", .92), (92, "9a8a5a", .62), (106, "7a8a6a", .5)): d.ellipse((cx-9*s, 60+44*(1-s), cx+9*s, 82+30*(1-s)), fill=rgb("caa07a")); d.polygon((cx-15*s, 146, cx+15*s, 146, cx+11*s, 80+34*(1-s), cx-11*s, 80+34*(1-s)), fill=rgb(c))
    save("p_photo2", aged(arr(i), .4))
    i, d = page(160, 100, "e4dec8"); d.rectangle((0, 0, 159, 20), fill=RED); ctext(d, 80, 3, "THẺ SINH VIÊN", font(11), (240, 220, 150)); [d.text((60, 30+k*15), t, font=font(9), fill=K) for k, t in enumerate(["Tạ Văn Dũng", "Sinh: 1984", "Lớp: VH-K44", "Mã: 0408"])]; i.paste(Image.open(f"{OUT}/face_dung.png").convert("RGB").crop((14, 6, 114, 126)).resize((42, 54)), (9, 30)); save("p_card", aged(arr(i), .3))
    a = fill(128, 128, "8c8a82"); yy, xx = np.mgrid[:128, :128]/128; a = tint(a, (np.abs(xx-.5) < .47) & (np.abs(yy-.5) < .47), "2c2e30", 1); i = img(a); d = ImageDraw.Draw(i); d.ellipse((18, 18, 110, 110), fill=(226, 222, 206), outline=(180, 160, 90), width=4); [d.line((64+40*np.cos(k*.5236), 64+40*np.sin(k*.5236), 64+34*np.cos(k*.5236), 64+34*np.sin(k*.5236)), fill=K, width=3) for k in range(12)]; d.line((64, 64, 44, 46), fill=K, width=4); d.line((64, 64, 90, 44), fill=K, width=3); d.line((64, 64, 62, 96), fill=RED, width=1); save("p_watch", grain(arr(i), 4))
# ---------- station and bus ----------
def station():
    w = 256; a = fill(w, w, "5c5a54"); a = tint(a, fbm(w, w, 4, 6), "44423e", 1); a = tint(a, fbm(w, w, 40, 2) - .5, "8a867a", 1); i = img(a); d = ImageDraw.Draw(i)
    a = arr(i); a = tint(a, np.clip(fbm(w, w, 5, 3)*4 - 2.45, 0, 1)*.55, "33322f", 1); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(4):
        x, y = rng.integers(0, w, 2)
        for _ in range(26): nx, ny = x+rng.integers(-3, 9), y+rng.integers(-5, 7); d.line((x, y, nx, ny), fill=(38, 36, 34)); x, y = nx, ny
    save("asphalt", grain(arr(i), 6))
    a = fill(64, 64, "5d676a"); save("puddle", grain(tint(a, fbm(64, 64, 3, 3), "8d989a", 1), 3))
    i, d = page(512, 256, "1e3a34"); y = (232, 206, 96); wh = (224, 222, 206); ctext(d, 256, 6, "BẾN XE PHÍA TÂY - GIỜ XE CHẠY", font(22), y)
    [d.text((x, 40), t, font=font(13), fill=wh) for x, t in ((16, "TUYẾN"), (250, "GIỜ"), (340, "CỬA"), (410, "GHI CHÚ"))]; d.line((10, 58, 502, 58), fill=wh)
    for k, (a_, b, c, e) in enumerate((("Hòa Bình", "7:00  8:00  9:00", "1", "Hàng giờ"), ("Sơn La", "6:30  9:00", "2", "Còn ghế"), ("Lai Châu", "5:30", "2", "Đã chạy"), ("Mộc Châu", "8:15  10:15", "3", "Còn ghế"), ("Mường Khoang", "9:30", "4", "CHUYẾN CUỐI"), ("Phú Thọ", "7:45  9:45", "5", "Hàng giờ"), ("Yên Bái", "8:30", "5", "Hoãn"))): q = 66+k*26; c_ = y if k == 4 else wh; [d.text((x, q), t, font=font(15, "Medium"), fill=c_) for x, t in ((16, a_), (222, b), (348, c), (400, e))]
    save("depart_board", grain(arr(i), 5))
    i, d = page(256, 256, "d8c79c")                                             # signs, 2 x 4 cells of 128 x 64
    for k, (t, s, c, b) in enumerate((("BÁN VÉ", 26, "f0e4c0", "9c2a22"), ("CỬA 4", 28, "f0d060", "2a4a6a"), ("BÁNH MÌ", 24, "b02a20", "e8d060"), ("MUA BÁN|ĐỒNG HỒ", 18, "f0e8d0", "20405a"), ("WC", 34, "f0e8d0", "3a6a4a"), ("GỬI XE", 24, "f0e8d0", "5a3a20"), ("NƯỚC MÍA", 21, "2a5a30", "d8dca0"), ("CẤM|HÚT THUỐC", 16, "b02a20", "e6e0cc"))):
        x, y_ = k % 2*128, k//2*64; d.rectangle((x+1, y_+1, x+126, y_+62), fill=rgb(b), outline=rgb(c)); L = t.split("|"); [ctext(d, x+64, y_+32-len(L)*s*.62+j_*s*1.2, u, font(s), rgb(c)) for j_, u in enumerate(L)]
    save("signs", grain(tint(arr(i), fbm(256, 256, 5, 4) - .5, "6a5030", .8), 4))
    for n, (body, stripe, dest) in enumerate((("d8d0b8", "2a5a8a", "HÀ NỘI - MƯỜNG KHOANG"), ("c8b060", "8a2a22", "HÀ NỘI - SƠN LA"), ("9ab0a0", "d8d8c8", "HÀ NỘI - HÒA BÌNH"))):
        a = fill(512, 128, body); a = tint(a, fbm(512, 128, 3, 5), "a09a80", .5); i = img(a); d = ImageDraw.Draw(i); d.rectangle((0, 62, 512, 84), fill=rgb(stripe)); d.rectangle((0, 88, 512, 91), fill=rgb(stripe)); ctext(d, 200, 62, dest, font(17), rgb("f0e8d0") if n != 2 else K); a = arr(i); yy = np.arange(128)[:, None]/128*np.ones((1, 512)); a = tint(a, np.clip(yy - .6, 0, 1)*2.4*fbm(512, 128, 8, 4), "4a3a28", 1.3); a = tint(a, fbm(512, 128, 9, 4) > .72, "6a4026", .8); i = img(a); d = ImageDraw.Draw(i); d.rectangle((60, 62, 340, 84), fill=rgb(stripe)); ctext(d, 200, 62, dest, font(17), rgb("f0e8d0") if n != 2 else K); save(f"bus_side{n}", grain(arr(i), 4))
        i, d = page(256, 128, body); d.rectangle((0, 74, 256, 92), fill=rgb(stripe)); d.rectangle((70, 4, 186, 24), fill=(30, 28, 26)); ctext(d, 128, 5, dest.split(" - ")[1], font(13), (240, 190, 70)); [d.ellipse((x-15, 92, x+15, 122), fill=(214, 206, 170), outline=(60, 60, 56), width=3) for x in (30, 226)]; d.rectangle((74, 98, 182, 118), fill=(44, 42, 40)); [d.line((76, y_, 180, y_), fill=(96, 94, 88)) for y_ in range(101, 118, 4)]; d.rectangle((100, 80, 156, 92), fill=(226, 222, 206), outline=K); ctext(d, 128, 78, ("29H-0444", "29H-2816", "28H-1190")[n], font(10), K); a = arr(i); save(f"bus_front{n}", grain(tint(a, fbm(256, 128, 4, 5) - .45, "5a4630", .9), 4))
    a = fill(128, 128, "5a3034"); yy, xx = np.mgrid[:128, :128]; a = tint(a, ((xx+yy) % 32 < 4) | ((xx-yy) % 32 < 4), "a07a4a", .6); save("bus_seat", grain(tint(a, fbm(128, 128, 4) - .4, "2a1a18", 1), 7))
    a = fill(128, 128, "4a4c46"); a[::8] *= .7; save("bus_floor", grain(tint(a, fbm(128, 128, 4, 5) - .4, "2c241a", 1.3), 6)); a = fill(256, 128, "b8b49c"); a = tint(a, fbm(256, 128, 3, 5) - .3, "8a8468", 1); a[:, ::64] *= .6; a[:, 1::64] *= 1.1; save("bus_panel", grain(a, 5)); a = fill(128, 128, "c2b088"); a = tint(a, fbm(128, 128, 5, 3, 3) - .4, "8c7a54", .9); save("bus_curtain", grain(a * (1 + .14*np.sin(np.arange(128)/5.0))[None, :, None], 6))
    i, d = page(128, 128, "d8d0b8"); d.rectangle((6, 6, 121, 58), fill=rgb("9c2a22")); ctext(d, 64, 12, "KHÔNG THÒ ĐẦU", font(12), rgb("f0e4c0")); ctext(d, 64, 32, "RA NGOÀI", font(14), rgb("f0e4c0")); ctext(d, 64, 68, "Thượng lộ", font(16), RED); ctext(d, 64, 90, "bình an", font(16), RED); save("bus_sticker", grain(arr(i), 5))
    d_ = {"scene_city": ("b9bdb8", "8c8a80", 0), "scene_fields": ("c4c8be", "7a8a50", 1), "scene_hills": ("bcc4c0", "5a6c4c", 2), "scene_forest": ("9aa39c", "303c2c", 3)}
    for n, (sky, g, k) in d_.items():
        w, h = 512, 128; yy = np.arange(h)[:, None]/h*np.ones((1, w)); a = fill(w, h, sky); a = tint(a, yy, "dcdccc", .5); x = np.arange(w)*2*np.pi/w; i = None
        if k:
            for q, (base, amp, c, m) in enumerate(((.62, .20, .35, 2), (.74, .14, .65, 3), (.86, .08, 1.0, 5))):
                r = base - amp*(.35*np.sin(m*x+q)+.3*np.sin(m*2*x+q*2)+.2*np.sin(m*5*x+1)+.15)*(1.5 if k > 1 else .5); a = tint(a, yy > r[None], g, c)
            if k == 1: a = tint(a, (yy > .88), "a8a04a", .9); a = tint(a, (yy > .88) & ((np.arange(w)[None] % 40) < 2), "5a5a30", .9)
            if k == 3: t = .25 + .2*vn(w, h, 60, 2)[0] + .16*vn(w, h, 23, 2)[1]; a = tint(a, yy > t[None], "1f2a20", .95); a = tint(a, (np.arange(w)[None] % 23 < 3) & (yy > .3), "3a3a2c", .8)
        else:
            i = img(a); d = ImageDraw.Draw(i); x_ = 0
            while x_ < w:
                b = int(rng.integers(18, 42)); q = int(rng.integers(30, 92)); c = tuple(int(v) for v in hx(rng.choice(["c8b080", "b8bcae", "a89070", "9ab0b0", "c8a898"]))); d.rectangle((x_, h-q, x_+b, h), fill=c, outline=(110, 104, 92)); [d.rectangle((x_+4+u_*9, h-q+5+v*13, x_+8+u_*9, h-q+12+v*13), fill=(74, 78, 78)) for u_ in range((b-4)//9) for v in range(q//13)]; x_ += b
            a = arr(i)
        save(n, grain(a, 4))
# ---------- film ----------
def film():
    a = fill(256, 256, "a88a5c"); a = tint(a, fbm(256, 256, 5, 6), "7a6040", 1); a = tint(a, fbm(256, 256, 60, 2) - .5, "d0b484", 1); save("sand", grain(a, 10)); a = fill(128, 128, "6a4a2c"); a *= (.7 + .6*vn(128, 128, 40, 8))[..., None]; yy = np.arange(128)[:, None]*np.ones((1, 128)); a = tint(a, (np.sin(yy/9.0 + 2*vn(128, 128, 4, 4)) > .55), "2a1c12", .85); save("fur", grain(a, 9)); a = fill(128, 128, "e6e2d4"); a = tint(a, fbm(128, 128, 40, 2) - .4, "b8b09a", 1); save("rice", grain(a, 9)); a = fill(128, 128, "9a8a5a"); a *= (.7+.5*vn(128, 128, 60, 4))[..., None]; save("straw", grain(a, 9)); a = fill(256, 256, "3c4a34"); a = tint(a, fbm(256, 256, 6, 6), "26301f", 1.2); a = tint(a, fbm(256, 256, 30, 3) - .5, "6a7650", 1); save("jungle", grain(a, 8))
    yy, xx = np.mgrid[:128, :64]; r = np.abs(xx-32); m = r < (yy-4)*.24*(.75+.35*((yy//13) % 2)) ; m &= rng.random((128, 64)) > .12; a = tint(fill(64, 128, "2f3d2c"), fbm(64, 128, 10, 3), "18221a", 1.2); save("pine", grain(a, 8), m | ((r < 2) & (yy > 8)))
    m = np.zeros((128, 128)); i = Image.new("L", (128, 128), 0); d = ImageDraw.Draw(i)
    for k in range(70): a_ = rng.uniform(-2.7, -.44); L = rng.uniform(30, 62); x, y = 64+rng.normal(0, 4), 126; d.line((x, y, x+np.cos(a_)*L*.6, y+np.sin(a_)*L, x+np.cos(a_)*L*1.1, y+np.sin(a_)*L*1.1+8), fill=255, width=3)
    save("grass", grain(tint(fill(128, 128, "7a7a3c"), fbm(128, 128, 8, 3), "3a4a24", 1.1), 9), np.asarray(i, float)/255)
# ---------- faces: 2 x 2 = open, shut, speaking, staring ----------
def face(n, skin="c8976a", age=0, woman=False, brow="241a14", brows=1.0, beard=0, glasses=False, eye=1.0, lip=None, blush=0, mole=False, wide=1.0):
    S = 384; W = Image.new("RGB", (256, 256)); g = np.random.default_rng(abs(hash(n)) % 999 if False else sum(map(ord, n)))
    X = lambda x: (x+.08)/.16*S; Y = lambda z: (1-z/.25)*S; sk = hx(skin); dk = lambda k: tuple(int(v) for v in np.clip(sk*k, 0, 255))
    yy, xx = np.mgrid[:S, :S]; xm = xx/S*.16-.08; zm = (1-yy/S)*.25
    def blob(a, x, z, rx, rz, c, k): return tint(a, np.exp(-(((xm-x)/rx)**2 + ((zm-z)/rz)**2)), c, k)
    lip = lip or ("b0564c" if woman else "a0634c"); d1 = "%02x%02x%02x" % dk(.55); d2 = "%02x%02x%02x" % dk(.72)
    for st in range(4):
        a = np.ones((S, S, 3))*sk; a = tint(a, np.clip((np.abs(xm)-.045)/.03, 0, 1), d1, .75); a = blob(a, 0, .19, .05, .03, "f0d0a8", .35); a = blob(a, 0, .112, .008, .025, "f0d0a8", .4)
        for s in (-1, 1): a = blob(a, s*.031, .143, .021, .013, d1, .6); a = blob(a, s*.046, .105, .017, .014, "c8705a" if woman or blush else "e0b088", .45 + blush); a = blob(a, s*.012, .115, .004, .022, d2, .6)
        a = blob(a, 0, .083, .015, .006, d1, .75); a = blob(a, 0, .048, .018, .005, d1, .55); a = blob(a, 0, .003, .06, .014, d1, .7); a = blob(a, 0, .03, .017, .012, "f0d0a8", .25)
        if beard: m = np.clip(1-np.abs(xm)/.06, 0, 1)*np.clip((.075-zm)/.03, 0, 1); a = tint(a, m*(g.random((S, S)) < .55), "3a3230", beard)
        if st == 3: a = a*.4 + a.mean(-1, keepdims=True)*np.array([.56, .60, .56]); [None for _ in ()]; a = blob(blob(a, -.031, .135, .02, .017, "1c1a18", .85), .031, .135, .02, .017, "1c1a18", .85)
        i = img(a); d = ImageDraw.Draw(i); q = S/128
        def arc(x0, z0, x1, z1, bend, c, w): P = [(X(x0+(x1-x0)*t), Y(z0+(z1-z0)*t+bend*4*t*(1-t))) for t in np.linspace(0, 1, 9)]; d.line(P, fill=c, width=int(w*q), joint="curve")
        for s in (-1, 1):
            ex, ez, ew, eh = s*.031*wide, .135, .0135, (.0052 if not woman else .0062)*eye; bz = .157 + (.004 if st == 3 else 0)
            arc(ex-s*.013, bz-.002, ex+s*.016, bz-.001, .004*(1.4 if woman else 1), rgb(brow) if age < 3 else (150, 146, 138), (2.2 if woman else 3.4)*brows)
            if st == 1: arc(ex-.0135, ez-.001, ex+.0135, ez-.001, -.004, rgb("2a1c14"), 2); arc(ex-.012, ez+.004, ex+.012, ez+.004, .003, dk(.6), 1)
            else:
                if st == 3: eh = .0098; ew = .0135
                P = [(X(ex+ew*np.cos(t)), Y(ez+eh*np.sin(t)*(1 if np.sin(t) > 0 else .75))) for t in np.linspace(0, 2*np.pi, 22)]; d.polygon(P, fill=(232, 226, 212) if st != 3 else (218, 220, 206)); r = .0058 if st != 3 else .0026
                d.ellipse((X(ex-r), Y(ez+r*1.35), X(ex+r), Y(ez-r*1.35)), fill=(34, 22, 16)); 
                if st != 3: d.ellipse((X(ex+.0012), Y(ez+.0042), X(ex+.0032), Y(ez+.0014)), fill=(240, 236, 226)); d.line(P[1:11], fill=rgb("1c120c"), width=int((2.2 if woman else 1.6)*q)); arc(ex-.012, ez+eh+.0035, ex+.013, ez+eh+.0025, .002, dk(.62), 1)
                else: d.line(P+[P[0]], fill=(24, 18, 16), width=int(1.5*q))
            if age: arc(ex-.012, ez-.013, ex+.012, ez-.011, -.003, dk(.66), 1+age*.3)
            if age > 1: arc(s*.017, .088, s*.031, .055, 0, dk(.62), 1.4); [arc(s*.047, ez+.002-k*.004, s*.057, ez+.005-k*.007, 0, dk(.68), 1) for k in range(age)]
            d.ellipse((X(s*.0075-.0028), Y(.0925), X(s*.0075+.0028), Y(.0885)), fill=dk(.4)); arc(s*.012, .092, s*.0135, .103, 0, dk(.6), 1.3)
        if age > 1: [arc(-.03+k*.004, .185+k*.009, .03-k*.004, .185+k*.009, .003, dk(.74), 1.2) for k in range(age)]
        mw = .021 if woman else .024; L = rgb(lip) if st != 3 else (96, 70, 66)
        if st == 2: d.ellipse((X(-mw*.75), Y(.0755), X(mw*.75), Y(.0545)), fill=(52, 20, 18)); d.rectangle((X(-mw*.5), Y(.0735), X(mw*.5), Y(.0695)), fill=(222, 214, 196)); arc(-mw*.75, .066, mw*.75, .066, .0125, L, 2.6); arc(-mw*.75, .065, mw*.75, .065, -.0125, L, 3)
        else: b = -.0035 if st == 0 else 0; m_ = mw*(1.25 if st == 3 else 1); arc(-m_*.8, .0675, m_*.8, .0675, .003, L, 2.6 if not woman else 3.2); arc(-m_*.7, .0625, m_*.7, .0625, -.003, L, 3 if not woman else 3.8); arc(-m_, .065, m_, .065, b, dk(.32), 1.6)
        if mole: d.ellipse((X(.03), Y(.074), X(.033), Y(.0705)), fill=dk(.3))
        if glasses: [d.rounded_rectangle((X(s*.031-.021), Y(.152), X(s*.031+.021), Y(.119)), int(5*q), outline=(34, 30, 30), width=int(1.8*q)) for s in (-1, 1)]; d.line((X(-.01), Y(.139), X(.01), Y(.139)), fill=(34, 30, 30), width=int(2*q)); [d.line((X(s*.052), Y(.14), X(s*.08), Y(.143)), fill=(34, 30, 30), width=int(1.8*q)) for s in (-1, 1)]
        W.paste(i.resize((128, 128), Image.LANCZOS), (st % 2*128, st//2*128))
    a = arr(W); save("face_"+n, grain(a * (.94+.12*fbm(256, 256, 10, 3))[..., None], 4))
def faces():
    face("dung", "c0906a", 0, brows=1.1); face("long", "cc9c70", 0, blush=.15, wide=1.06, brows=.9); face("tuan", "bd8a60", 0, beard=.3); face("hanh", "deb690", 0, True, blush=.15); face("thom", "b98a62", 3, True, brows=.7, mole=True); face("van", "d8ae88", 1, True, glasses=True, lip="a84440"); face("guard", "b0805a", 3, beard=.35, brows=1.2); face("seller", "d0a078", 1, True, lip="a83a3a"); face("watch", "b8885e", 2, glasses=True, beard=.3); face("bread", "b27e54", 1, True); face("driver", "a87650", 2, beard=.6, brows=1.3); face("hen", "b48258", 2, True)
    for k, (s, ag, w, gl, be) in enumerate((("d2a57c", 0, 1, 0, 0), ("c4946a", 0, 0, 1, 0), ("cda078", 0, 1, 1, 0), ("b98860", 0, 0, 0, .3), ("d6ac86", 0, 1, 0, 0), ("c69a70", 0, 0, 0, 0), ("ae7c54", 2, 0, 0, .5), ("bd8e66", 2, 1, 0, 0), ("a87850", 3, 0, 0, .6), ("c0946e", 1, 0, 0, .2))): face(f"p{k}", s, ag, bool(w), glasses=bool(gl), beard=be, wide=1+.03*(k % 3), brows=.9+.1*(k % 4), eye=.9+.1*(k % 3))
    a = fill(128, 128, "8f7a62"); yy, xx = np.mgrid[:128, :128]/64-1; a = tint(a, np.exp(-((xx/.7)**2+((yy)/.4)**2)), "5a4a3c", .8); a = tint(a, fbm(128, 128, 3, 3, 3), "b0987a", .8); a = np.asarray(img(a).filter(ImageFilter.GaussianBlur(5)), float); save("face_blur", grain(a, 5))         # villagers of the dream: a face you cannot catch
# ---------- clothes: u goes round the body, the middle of the picture is the front ----------
def top(n, c, collar=None, open_=None, buttons=0, trim=None, pat=None, c2="ffffff", zip_=False, badge=False, pocket=False, strap=None, dirt=.25):
    w = 128; a = fill(w, w, c); yy, xx = np.mgrid[:w, :w]
    if pat == "stripe": a = tint(a, yy % 16 < 6, c2)
    if pat == "vstripe": a = tint(a, xx % 12 < 3, c2)
    if pat == "check": a = tint(a, xx % 20 < 8, c2, .5); a = tint(a, yy % 20 < 8, c2, .5)
    i = img(a); d = ImageDraw.Draw(i); o = rgb(open_ or "c8976a")
    if pat == "flower": [(d.ellipse((x-3, y-3, x+3, y+3), fill=rgb(c2)), d.point((x, y), fill=(230, 190, 70))) for x, y in g_pts]
    if trim: d.rectangle((0, 116, w, w), fill=rgb(trim))
    if open_: d.polygon((54, 0, 74, 0, 64, 22), fill=o)
    if collar: d.polygon((49, 0, 56, 0, 61, 9, 54, 15, 45, 5), fill=rgb(collar), outline=tuple(int(v*.6) for v in rgb(collar))); d.polygon((79, 0, 72, 0, 67, 9, 74, 15, 83, 5), fill=rgb(collar), outline=tuple(int(v*.6) for v in rgb(collar))); d.rectangle((0, 0, 45, 4), fill=rgb(collar)); d.rectangle((83, 0, w, 4), fill=rgb(collar))
    if buttons or zip_: d.line((64, 20, 64, 127), fill=tuple(int(v*.62) for v in rgb(c)), width=2)
    [d.ellipse((62, 28+k*(92//max(1, buttons)), 66, 32+k*(92//max(1, buttons))), fill=(222, 214, 190) if sum(rgb(c)) < 380 else (110, 100, 90)) for k in range(buttons)]
    if zip_: [d.point((64+(y % 2), y), fill=(200, 196, 180)) for y in range(20, 126, 2)]
    if badge: d.ellipse((76, 34, 90, 48), fill=(190, 140, 60), outline=RED); d.ellipse((81, 39, 85, 43), fill=(240, 210, 120))
    if pocket: d.rectangle((74, 38, 90, 56), outline=tuple(int(v*.65) for v in rgb(c))); d.line((74, 43, 90, 43), fill=tuple(int(v*.65) for v in rgb(c)))
    if strap: d.line((44, 0, 92, 127), fill=rgb(strap), width=6); d.line((20, 0, 0, 40), fill=rgb(strap), width=6)
    a = arr(i)*(1+.2*(fbm(w, w, 4, 3, .6)-.5)*2)[..., None]; a = tint(a, np.clip(fbm(w, w, 5, 4)-.45, 0, 1), "2a2018", dirt*3); save("top_"+n, grain(a, 5))
g_pts = [(int(x), int(y)) for x, y in np.random.default_rng(4).integers(4, 124, (34, 2))]
def clothes():
    top("polo", "e9e6dc", "b2201e", "c0906a", 2, "b2201e", badge=True, dirt=.1); top("jacket", "96302c", "e0dcd0", None, 0, "e0dcd0", zip_=True, badge=True); top("tank", "d6d2c2", None, "cc9c70", 0, None, dirt=.4); top("hanh", "e9e6dc", "b2201e", "deb690", 2, "b2201e", badge=True, strap="6a4428", dirt=.1); top("baba", "6d4a5e", None, "b98a62", 5, None, "flower", "c8a0a8"); top("van", "4a5a7a", "d8d4c8", "d8ae88", 4, None, dirt=.1); top("guard", "6a7454", "5a6446", "b0805a", 5, None, pocket=True); top("seller", "7a9aa8", "d8dcd8", "d0a078", 5, None, "vstripe", "a0b8c0"); top("vest", "4a4a3c", None, "c8c4b0", 0, None, pocket=True); top("bread", "9a5a3a", None, "b27e54", 5, None, "check", "c89a6a"); top("driver", "5a6a80", "4a5a70", "a87650", 5, None, pocket=True); top("hen", "3a3028", None, "b48258", 5, None)
    for k, (c, col, b, p, c2) in enumerate((("8aa0b0", "d8d8d0", 4, None, "ffffff"), ("a04a3c", "7a3028", 4, "check", "d8b890"), ("c8c0a8", None, 5, "vstripe", "8a9a7a"), ("3c4a5a", "2c3848", 5, None, "fff"), ("7a5a3a", None, 5, None, "ffffff"), ("5a6a4a", "4a5a3a", 5, None, "ffffff"))): top(f"m{k}", c, col, "c0906a", b, None, p, c2 if len(c2) == 6 else "ffffff")
    top("wed_red", "8c1c18", "c89a3c", None, 5, "c89a3c"); top("wed_blue", "243250", "1c2840", None, 5, None); top("rags", "5a4a38", None, "8f7a62", 0, None, dirt=.6)
if __name__ == "__main__":
    if A[:1] == ["lesson"]: lesson(); print(T.DONE); sys.exit()
    faces(); lane(); school(); slides(); lesson(); papers(); station(); film(); clothes()
    if A:
        L = [n for n in T.DONE if not A[1:] or any(n.startswith(p) for p in A[1:])]; s = Image.new("RGB", (8*260, (len(L)+7)//8*260), (60, 60, 70)); [s.paste(Image.open(f"{OUT}/{n}.png").convert("RGB").resize((256, 256), Image.NEAREST), (k%8*260, k//8*260)) for k, n in enumerate(L)]; s.save(A[0])
    print(len(T.DONE), "textures")
