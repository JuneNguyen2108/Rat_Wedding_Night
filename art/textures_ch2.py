"""Textures of Chapter 2: the letters in the tin, grandfather's hand, the tent, the scratches.   python art/textures_ch2.py [sheet.jpg]"""
import sys; sys.argv, A = [sys.argv[0]], sys.argv[1:]
from textures import *; import textures as T
from textures_places import pf, han, rgb
T.DONE.clear(); INK = (34, 40, 92); RED = (160, 32, 28)
def wrap(d, text, f, w):
    out = []
    for par in text.split("\n"):
        l = ""
        for q in par.split(" "):
            if d.textlength((l + " " + q).strip(), font=f) > w: out.append(l); l = q
            else: l = (l + " " + q).strip()
        out.append(l)
    return out
def exercise(w=256, h=352, c="e2d6b4"):
    i = img(fill(w, h, c)); d = ImageDraw.Draw(i)
    for y in range(40, h-10, 22): d.line((0, y, w, y), fill=(178, 186, 190))
    d.line((30, 0, 30, h), fill=(206, 140, 130)); return i, d
def hand(d, text, x, y, s, w, c=INK, step=22, jit=.5):
    f = pf(s); last = (x, y)
    for l in wrap(d, text, f, w):
        q = x
        for ch in l: d.text((q, y + rng.normal(0, jit)), ch, font=f, fill=c); q += d.textlength(ch, font=f) + rng.normal(0, .2)
        last = (q, y); y += step
    return last
def letters():
    def page_(n, date, text, s=11, k=.4):
        i, d = exercise(); hand(d, date, 150, 12, 10, 100); e = hand(d, text, 36, 38, s, 212); return i, d, e
    i, d, e = page_("", "20 tháng 6", "Dũng, mẹ viết thư này mà không biết có gửi được không. Làng mình có chuyện. Cái Thắm nó sắp sinh mà mẹ không dám cho nó ra khỏi cửa. Mẹ chỉ muốn nói với con một câu là nếu con đọc được thì con"); save("p_l20", aged(arr(i), .45))
    i, d, e = page_("", "23 tháng 6", "Hôm qua nhà ông Chánh Hợi có việc. Đêm trước mèo ngồi kín bờ tường, không con nào kêu. Bố con đi họp làng về ngồi uống một mình đến sáng. Mẹ hỏi thì bố con bảo \"chúng nó đòi\". Mẹ hỏi chúng nó là ai thì bố con"); save("p_l23", aged(arr(i), .5))
    i, d, e = page_("", "5 tháng 7", "Mẹ đã lên gác xép lấy cái hòm của ông nội. Bố con đánh mẹ. Bố con chưa bao giờ đánh mẹ. Bố con vừa đánh vừa khóc, bố con bảo \"bà để nó yên, nó đi rồi\".\nTrong hòm có quyển sổ. Mẹ không đọc được, toàn chữ nho."); save("p_l05", aged(arr(i), .5))
    i, d, e = page_("", "9 tháng 7", "Cái Thắm sinh rồi. Con trai. Mẹ chưa dám đặt tên. Ở làng mình trẻ con chưa đặt tên là chưa tính nhân khẩu. Mẹ để thế là có ý của mẹ.\nDũng ơi về nhà. Về mà cũng đừng về."); save("p_l09", aged(arr(i), .45))
    i, d, e = page_("", "12 tháng 7", "Ai qua cầu đá rồi cũng thấy mình lại đứng ở cổng. Nhà mình chỉ còn mẹ với"); a = aged(arr(i), .5); yy, xx = np.mgrid[:352, :256]                      # the last word runs into a long smear, and the smear into a hand
    m = np.exp(-((yy-e[1]-10-(xx-e[0])*.42)/(5+np.clip(xx-e[0], 0, 200)*.06))**2) * (xx > e[0]) * (.55+.6*fbm(256, 352, 9, 3)); a = tint(a, m, "5a2a18", .95)
    p = np.zeros((352, 256))
    for q, (cx, cy, rx, ry) in enumerate(((222, 176, 20, 22), (205, 212, 6, 22), (218, 220, 6, 26), (231, 218, 6, 25), (243, 208, 5, 20))): p = np.maximum(p, np.exp(-np.maximum(0, ((xx-cx)/rx)**2+((yy-cy)/ry)**2-.6)*5))
    save("p_l12", tint(a, p*(.4+.9*fbm(256, 352, 14, 3)), "5a2a18", .85))
    i, d = exercise(); T_ = [("Dũng ơi về nhà.", 38, 34, 13), ("Về trước rằm.", 38, 78, 13), ("Về trước khi quá muộn.", 38, 100, 13), ("Đừng vào làng sau khi trời tối.", 38, 144, 11), ("Nếu nghe tiếng kèn trống", 38, 188, 12), ("thì cứ đi,", 38, 210, 12), ("đừng quay đầu lại.", 38, 232, 12), ("Mẹ.", 178, 276, 14)]
    [hand(d, t, x, y, s, 230, jit=1.1) for t, x, y, s in T_]; save("p_l14", aged(arr(i), .45))
    i, d = page(256, 300, "cdbb8c"); [d.line((x, 16, x, 160), fill=(150, 60, 44)) for x in range(20, 250, 30)]                                        # the ledger: columns of names, and the last page in his own words
    for k in range(7): d.text((26+30*k, 20), "\n".join("謝氏丁甲名貢斑灰墨絨乙丙戊己庚辛"[(k*3+q) % 16] for q in range(6)), font=han(19), fill=(30, 26, 24), spacing=3)
    d.line((8, 168, 248, 168), fill=(110, 80, 50)); hand(d, "Kỳ thứ tư là rằm tháng Bảy năm Bính. Khảm bất hiếu, Khảm đã đổi chữ, Khảm xin đứng ra, nhưng Khảm chết trước mất rồi.", 14, 174, 10, 230, (36, 30, 30), 19, .9); hand(d, "Sổ thiếu một tên thì lễ hụt, thừa một tên thì lễ hỏng.", 14, 256, 9, 232, (128, 34, 26), 17, .4); save("p_ledger", aged(arr(i), .5))
def backs():
    def board():
        a = fill(256, 320, "9a8258"); a = tint(a, fbm(256, 320, 4, 5), "6c5636", 1); a = tint(a, fbm(256, 320, 40, 2)-.5, "bca474", 1.2); i = img(a); d = ImageDraw.Draw(i); d.rectangle((0, 0, 255, 319), outline=rgb("3a2616"), width=12); [d.ellipse((x-3, y-3, x+3, y+3), fill=rgb("2a2420")) for x in (20, 235) for y in (22, 297)]; return i, d
    i, d = board(); y = hand(d, "Mướp ơi tao sai.", 28, 24, 13, 210, (22, 18, 18), 22, 1.4)[1]; y = hand(d, "Cá chép không phải mày ăn. Cá chép là tao bán, lấy thuốc cho bố con thằng Tỉnh. Tao chặt chân mày để làng tin là có kẻ ăn.", 28, y+24, 10, 206, (22, 18, 18), 18, 1.2)[1]
    y = hand(d, "Bốn con kia tao chôn ở bốn góc.\nĐông là Vằn. Tây là Tro.\nNam là Mực. Bắc là Nhung.", 28, y+24, 11, 206, (22, 18, 18), 20, 1.2)[1]; hand(d, "Nó cần cái tên, không cần cái mạng. Tao không dám.", 28, y+26, 10, 206, (22, 18, 18), 18, 1.4); save("p_back_ong", grain(arr(i), 4))
    i, d = board(); save("p_back_ba", grain(arr(i), 4))
    for n, face, shirt in (("p_id_bo", "man", "dcdccf"), ("p_id_me", "woman", "b8c0b4")):
        i, d = page(144, 192, "a8a89c"); cx = 72; d.polygon((14, 192, 26, 146, 56, 132, 88, 132, 118, 146, 130, 192), fill=rgb(shirt)); d.rectangle((60, 116, 84, 140), fill=rgb("a89c88")); d.ellipse((42, 42, 102, 126), fill=rgb("bcb09c"))
        if face == "man": d.pieslice((40, 34, 104, 96), 180, 360, fill=rgb("1c1a18")); d.line((62, 38, 58, 62), fill=rgb("8c8474"), width=2)
        else: d.pieslice((38, 34, 106, 104), 170, 370, fill=rgb("1e1b19")); d.ellipse((52, 58, 92, 126), fill=rgb("bcb09c")); d.rectangle((38, 66, 47, 104), fill=rgb("1e1b19")); d.rectangle((97, 66, 106, 104), fill=rgb("1e1b19"))
        for s in (-1, 1): d.ellipse((cx+s*15-6, 78, cx+s*15+6, 85), fill=rgb("e0dccc")); d.ellipse((cx+s*15-3, 78, cx+s*15+3, 85), fill=rgb("1a1816")); d.line((cx+s*15-8, 73, cx+s*15+8, 71+s), fill=rgb("2a2622"), width=2)
        d.line((72, 84, 69, 100, 75, 101), fill=rgb("8c8070"), width=2); d.line((60, 111, 84, 111), fill=rgb("5a4a42"), width=2); d.line((97, 80, 103, 77), fill=rgb("847868")) if face == "man" else None
        g = np.asarray(i.convert("L").filter(ImageFilter.GaussianBlur(.6)), float)[..., None]/255*np.array([238, 226, 200.]); i = img(g); d = ImageDraw.Draw(i); d.rectangle((0, 0, 143, 191), outline=(232, 226, 208), width=6); d.rectangle((92, 142, 134, 184), fill=RED); d.text((113, 163), "貢", font=han(34), fill=(20, 14, 14), anchor="mm"); save(n, aged(arr(i), .25))
def marks():
    a = fill(96, 96, "a8261e"); a = tint(a, fbm(96, 96, 6, 4), "6c1410", .9); i = img(a); d = ImageDraw.Draw(i); d.text((48, 48), "封", font=han(66), fill=(18, 12, 12), anchor="mm"); d.line((52, 78, 55, 95), fill=(18, 12, 12), width=3); save("p_seal", grain(arr(i), 5))
    i, d = page(192, 96, "b02a20"); d.rectangle((4, 4, 187, 91), outline=rgb("d8a840"), width=2); d.text((96, 48), "DŨNG", font=font(46), fill=(20, 12, 12), anchor="mm"); save("p_myname", aged(arr(i), .2, "3a0c0a"))
    # sets of four: three side by side and one apart, all running to the right (towards the altar)
    m = Image.new("L", (256, 256), 0); d = ImageDraw.Draw(m)
    for _ in range(30):
        x, y, L, q = rng.integers(4, 200), rng.integers(8, 240), rng.integers(34, 74), rng.uniform(-.25, .25)
        for k, (o, l) in enumerate(((0, 1), (6, 1.1), (12, .95), (21, .6))): d.line((x+k*2, y+o, x+k*2+L*l, y+o+L*l*q), fill=255, width=2 if k != 1 else 3)
    a = fill(256, 256, "0c0805"); b = np.asarray(m, float)/255; a = tint(a, np.roll(b, -1, 0)*(1-b), "b8976a", 1); save("scratch", a, np.maximum(b, np.roll(b, -1, 0)))
    m = Image.new("L", (64, 64), 0); d = ImageDraw.Draw(m); d.ellipse((3, 5, 60, 58), fill=255); yy, xx = np.mgrid[:64, :64]; r = np.hypot((xx-31.5)/28, (yy-31.5)/26); a = fill(64, 64, "f0d048"); a = tint(a, np.clip(r*1.2-.45, 0, 1), "a08a18", 1); a = tint(a, np.exp(-((r-.42)/.10)**2)*.6, "c8e060", 1); w = 6.0*np.sqrt(np.clip(1-((yy-31.5)/25)**2, 0, 1)); a = tint(a, (np.abs(xx-31.5) < w)*1., "050402", 1); save("back_cateye", a, np.asarray(m, float)/255)
def tent():
    w, h = 512, 256; yy, xx = np.mgrid[:h, :w]; fold = .5+.5*np.sin(xx*.19+1.6*np.sin(xx*.05)+yy*.012)
    a = fill(w, h, "c8281a"); a = tint(a, fold, "7c100c", .55); a = tint(a, fbm(w, h, 5, 4)-.4, "5a0c0a", .7); a = tint(a, np.clip(yy/h-.72, 0, 1)*3, "4a0a08", .8); a = tint(a, np.exp(-((yy-90)/60.)**2)*.5, "ff6a34", .6)
    save("back_red", a)                                                               # an outer wall, lit from inside, nobody on it
    m = Image.new("L", (w, h), 0); d = ImageDraw.Draw(m)
    for k, x in enumerate(range(26, w, 47)):                                           # the same wall with a feast on it: heads, a raised cup, one who stands and is too tall
        y = 150+int(rng.integers(-6, 8)); s = 13+int(rng.integers(0, 3)); d.ellipse((x-s, y-s-4, x+s, y+s), fill=255); d.polygon((x-24, 256, x-20, y+24, x-8, y+12, x+8, y+12, x+20, y+24, x+24, 256), fill=255)
        if k % 3 == 1: d.line((x+18, y+34, x+30, y+8, x+26, y-18), fill=255, width=8); d.rectangle((x+20, y-30, x+32, y-17), fill=255)
        if k % 4 == 2: [d.polygon((x+e*5, y-s, x+e*15, y-s+4, x+e*13, y-s-17), fill=255) for e in (-1, 1)]
    save("back_feast", tint(a, np.asarray(m.filter(ImageFilter.GaussianBlur(2.2)), float)/255, "140404", .88))
    i, d = page(256, 128, "a8201a"); d.rectangle((5, 5, 250, 122), outline=rgb("d8a840"), width=3); [d.text((72+k*112, 60), t, font=han(92), fill=(16, 10, 10), anchor="mm") for k, t in enumerate("迎婚")]; [d.line((x, 100, x+rng.integers(-1, 2), 100+L), fill=(16, 10, 10), width=3) for x, L in ((52, 20), (96, 26), (164, 16), (206, 25))]; save("p_nghenh_wet", grain(arr(i), 5))
    a = fill(128, 128, "c8a040"); a = tint(a, fbm(128, 128, 9, 4), "8a5c1c", .8); a = tint(a, fbm(128, 128, 30, 2)-.5, "e8cc78", 1.3); save("chicken_skin", grain(a, 6))
    a = fill(64, 64, "d8c8a8"); a = tint(a, fbm(64, 64, 16, 2)-.42, "a83a20", 1.8); save("xoi", grain(a, 8))
    a = fill(128, 128, "18100e"); a = tint(a, fbm(128, 128, 20, 3), "2c2320", 1); save("cat_black", grain(a, 4))
def chalk():                                                                          # the maze: a line of chalk on trodden earth, and a hand full of chalk on red cloth
    yy, xx = np.mgrid[:32, :128]; n = fbm(128, 32, 24, 2); e = np.exp(-((yy-15.5-2.2*np.sin(xx*.09))/7.5)**2); save("p_chalkline", tint(fill(128, 32, "e8e6da"), fbm(128, 32, 20, 2)-.4, "a8a698", 1.2), (e*(.55+n) > .52).astype(float))
    m = Image.new("L", (64, 64), 0); d = ImageDraw.Draw(m); d.ellipse((20, 30, 44, 56), fill=255); [d.line((x0, 36, x1, y1), fill=255, width=6) for x0, x1, y1 in ((23, 15, 16), (29, 26, 7), (35, 37, 6), (41, 48, 13))]; d.line((22, 48, 8, 36), fill=255, width=6)
    for k in range(4): d.line((24+6*k, 52, 24+6*k+int(rng.integers(-3, 3)), 63), fill=200, width=2)
    save("p_chalkhand", fill(64, 64, "ece9dc"), (np.asarray(m, float)/255*(.35+fbm(64, 64, 16, 2)) > .42).astype(float))
def shade():                                                                          # the lane: two long shadows on the ground, feet at the bottom edge. One is his
    for name, ears in (("p_shade_man", 0), ("p_shade_rat", 1)):
        m = Image.new("L", (128, 256), 0); d = ImageDraw.Draw(m)
        # seen along the ground everything far off is squeezed: so the head is drawn three times as long as it is
        d.polygon((44, 255, 56, 255, 61, 190, 67, 190, 72, 255, 84, 255, 90, 128, 38, 128), fill=255); d.polygon((38, 128, 90, 128, 76, 104, 52, 104), fill=255); d.ellipse((48, 30 if not ears else 44, 80, 112), fill=255)
        d.line((41, 130, 32, 196), fill=255, width=9); d.line((87, 130, 96, 196), fill=255, width=9)
        if ears: [d.ellipse((64+e*21-13, 2, 64+e*21+13, 66), fill=255) for e in (-1, 1)]; d.polygon((66, 58, 86, 70, 120, 104, 84, 108), fill=255); d.line((96, 196, 120, 120), fill=255, width=8); d.line((82, 214, 104, 236, 122, 230), fill=255, width=4)
        a = np.asarray(m.filter(ImageFilter.GaussianBlur(1.6)), float)/255; yy = np.mgrid[:256, :128][0]; save(name, fill(128, 256, "000000"), a*(.35+.65*yy/255))
letters(); backs(); marks(); tent(); chalk(); shade(); print(len(T.DONE), "textures of Chapter 2")
if A:
    S = Image.new("RGB", (6*200, (len(T.DONE)+5)//6*250), (90, 90, 90))
    for k, n in enumerate(T.DONE): q = Image.open(f"{OUT}/{n}.png").convert("RGBA"); q.thumbnail((196, 246)); S.paste(q, (k % 6*200, k//6*250), q)
    S.save(A[0], quality=88)
