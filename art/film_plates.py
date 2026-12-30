"""Lettering of the opening film: an alphabet cut for this game, printed on plates. No font file is used.   python art/film_plates.py"""
import math, os, unicodedata, numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter as gf
W, H = 960, 720; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../godot/art/tex")
RED, BLACK, CREAM = (150, 26, 18), (26, 20, 18), (232, 214, 176)
def arc(cx, cy, rx, ry, a, b, n=18): return [(cx+rx*math.cos(math.radians(a+(b-a)*i/n)), cy+ry*math.sin(math.radians(a+(b-a)*i/n))) for i in range(n+1)]
# letters stand on y=1, reach y=0; x in the same unit; [advance, strokes]
G = {"A": [.80, [[(.04, 1), (.38, 0)], [(.38, 0), (.74, 1)], [(.16, .66), (.60, .66)]]], "B": [.70, [[(.10, 0), (.10, 1)], [(.10, .02)]+arc(.34, .24, .24, .22, -90, 90)+[(.10, .46)], [(.10, .46)]+arc(.36, .73, .27, .26, -90, 90)+[(.10, .99)]]],
 "C": [.76, [arc(.42, .5, .36, .49, -48, -312, 26)]], "D": [.80, [[(.10, 0), (.10, 1)], [(.10, .02)]+arc(.30, .5, .42, .48, -90, 90, 24)+[(.10, .98)]]], "E": [.64, [[(.10, 0), (.10, 1)], [(.10, .02), (.56, .02)], [(.10, .48), (.48, .48)], [(.10, .98), (.58, .98)]]],
 "F": [.62, [[(.10, 0), (.10, 1)], [(.10, .02), (.57, .02)], [(.10, .48), (.48, .48)]]], "G": [.80, [arc(.42, .5, .36, .49, -48, -330, 26), [(.72, 1), (.72, .56), (.46, .56)]]], "H": [.80, [[(.10, 0), (.10, 1)], [(.68, 0), (.68, 1)], [(.10, .49), (.68, .49)]]],
 "I": [.30, [[(.15, 0), (.15, 1)]]], "J": [.52, [[(.38, 0), (.38, .78)]+arc(.20, .78, .18, .21, 0, 140, 10)]], "K": [.74, [[(.10, 0), (.10, 1)], [(.64, 0), (.12, .56)], [(.28, .40), (.70, 1)]]], "L": [.60, [[(.10, 0), (.10, 1)], [(.10, .98), (.57, .98)]]],
 "M": [.98, [[(.10, 1), (.14, 0)], [(.14, 0), (.49, .78)], [(.49, .78), (.84, 0)], [(.84, 0), (.88, 1)]]], "N": [.82, [[(.10, 1), (.10, 0)], [(.10, 0), (.70, 1)], [(.70, 1), (.70, 0)]]], "O": [.86, [arc(.43, .5, .36, .49, -90, 270, 34)]],
 "P": [.68, [[(.10, 0), (.10, 1)], [(.10, .02)]+arc(.33, .27, .27, .25, -90, 90)+[(.10, .52)]]], "R": [.74, [[(.10, 0), (.10, 1)], [(.10, .02)]+arc(.33, .26, .27, .24, -90, 90)+[(.10, .50)], [(.32, .50), (.70, 1)]]], "S": [.66, [arc(.33, .26, .24, .24, -25, -270, 18)+arc(.33, .74, .26, .25, -90, 150, 18)]],
 "T": [.70, [[(.02, .02), (.66, .02)], [(.34, .02), (.34, 1)]]], "U": [.80, [[(.10, 0), (.10, .66)]+arc(.39, .66, .29, .33, 180, 0, 18)[1:]+[(.68, 0)]]], "V": [.76, [[(.04, 0), (.38, 1)], [(.38, 1), (.72, 0)]]], "W": [1.06, [[(.04, 0), (.28, 1)], [(.28, 1), (.53, .22)], [(.53, .22), (.78, 1)], [(.78, 1), (1.02, 0)]]],
 "X": [.74, [[(.05, 0), (.69, 1)], [(.68, 0), (.05, 1)]]], "Y": [.74, [[(.04, 0), (.37, .50)], [(.70, 0), (.37, .50)], [(.37, .50), (.37, 1)]]], ",": [.26, [[(.14, .92), (.05, 1.14)]]], "-": [.44, [[(.06, .55), (.38, .55)]]], " ": [.34, []], "Q": [.86, [arc(.43, .5, .36, .49, -90, 270, 34), [(.5, .75), (.82, 1.08)]]], "?": [.60, [arc(.28, .24, .22, .22, -170, 60, 14)+[(.28, .66)], [(.27, .93), (.29, .99)]]], ".": [.24, [[(.11, .93), (.13, .99)]]], ":": [.26, [[(.12, .36), (.14, .42)], [(.12, .93), (.14, .99)]]], "Z": [.70, [[(.06, .02), (.62, .02)], [(.62, .02), (.06, .98)], [(.06, .98), (.66, .98)]]]}
class Cut:
    """Draws at three times the size: a broad nib for the shape, then a knife for the edge."""
    def __init__(s, seed): s.i = Image.new("L", (W*3, H*3), 0); s.d = ImageDraw.Draw(s.i); s.g = np.random.default_rng(seed)
    def stroke(s, P, h, w, nib=22):
        a = math.radians(nib); nx, ny, tx, ty = math.cos(a)*w/2, -math.sin(a)*w/2, math.sin(a)*w*.17, math.cos(a)*w*.17
        Q = []
        for (x0, y0), (x1, y1) in zip(P, P[1:]): n = max(2, int(math.hypot(x1-x0, y1-y0)/6)); Q += [(x0+(x1-x0)*k/n, y0+(y1-y0)*k/n) for k in range(n)]
        Q.append(P[-1]); wob = s.g.normal(0, w*.012, len(Q)//9+3); L = len(Q)
        poly = lambda x, y, m: [(x-nx*m-tx, y-ny*m-ty), (x+nx*m-tx, y+ny*m-ty), (x+nx*m+tx, y+ny*m+ty), (x-nx*m+tx, y-ny*m+ty)]
        for k in range(L-1):
            e = min(k, L-1-k)/max(1, L*.18); m = 1.0+.20*max(0, 1-e)+wob[k//9]/w*3                    # a little wider at both ends: the wedge of the chisel
            A = poly(*Q[k], m)+poly(*Q[k+1], m); c = sorted(A, key=lambda p: math.atan2(p[1]-(Q[k][1]+Q[k+1][1])/2, p[0]-(Q[k][0]+Q[k+1][0])/2)); s.d.polygon(c, fill=255)
    def mark(s, m, cx, top, h, w):
        u = h; t = top-.10*u
        if m == "\u0301": s.stroke([(cx-.02*u, t), (cx+.15*u, t-.17*u)], h, w*.80)
        if m == "\u0300": s.stroke([(cx-.15*u, t-.17*u), (cx+.03*u, t)], h, w*.80)
        if m == "\u0309": s.stroke([(cx-.07*u, t-.16*u), (cx+.03*u, t-.20*u), (cx+.07*u, t-.12*u), (cx, t-.06*u), (cx, t+.01*u)], h, w*.55)
        if m == "\u0303": s.stroke([(cx-.17*u, t-.02*u), (cx-.08*u, t-.13*u), (cx+.05*u, t-.04*u), (cx+.16*u, t-.14*u)], h, w*.62)
        if m == "\u0302": s.stroke([(cx-.17*u, t), (cx, t-.15*u)], h, w*.62); s.stroke([(cx, t-.15*u), (cx+.17*u, t)], h, w*.62)
        if m == "\u0306": s.stroke([(cx-.15*u, t-.14*u), (cx-.08*u, t-.03*u), (cx+.08*u, t-.03*u), (cx+.15*u, t-.14*u)], h, w*.6)
        if m == "\u0323": y = top+h*1.17; s.d.polygon([(cx-.55*w, y), (cx, y-.5*w), (cx+.55*w, y), (cx, y+.5*w)], fill=255)
    def width(s, t, h, gap): return sum(G["D" if c in "Đ" else unicodedata.normalize("NFD", c)[0]][0]*h+gap for c in t)-gap
    def text(s, t, x, y, h, w, gap=0, tail=False):
        x0 = x; ends = []
        for c in unicodedata.normalize("NFC", t):
            bar = c == "Đ"; q = unicodedata.normalize("NFD", "D" if bar else c); adv, ST = G[q[0]]
            for P in ST:
                j = s.g.normal(0, h*.006, 2); s.stroke([(x+px*h+j[0], y+py*h+j[1]) for px, py in P], h, w)
            if bar: s.stroke([(x-.09*h, y+.50*h), (x+.33*h, y+.50*h)], h, w*.9)
            marks = [m for m in q[1:]]; cx = x+adv*h*.48
            if "\u031b" in marks: hx = x+adv*h*(.88 if q[0] == "U" else .84); s.stroke([(hx-.02*h, y+.10*h), (hx+.12*h, y+.02*h), (hx+.13*h, y-.13*h)], h, w*.62); marks.remove("\u031b")
            hat = [m for m in marks if m in "\u0302\u0306"]; tone = [m for m in marks if m not in "\u0302\u0306"]
            for m in hat: s.mark(m, cx, y, h, w)
            for m in tone: s.mark(m, cx+(.20*h if hat and m in "\u0301\u0309\u0303" else -.21*h if hat and m == "\u0300" else 0), y-(.10*h if hat and m != "\u0323" else 0), h, w*(.85 if hat else 1))
            ends.append((x, x+adv*h)); x += adv*h+gap
        return ends
    def knife(s, rough=1.0):
        """Edges as wood gives them; slips of the knife; ink that did not take."""
        a = np.asarray(s.i, float)/255; g = s.g; n = lambda r: (lambda z: z/z.std())(gf(g.normal(0, 1, (H, W)), r)); a = np.asarray(Image.fromarray((a*255).astype("uint8")).resize((W, H), Image.LANCZOS), float)/255
        a = gf(a, .9)+.075*rough*n(1.3)+.045*rough*n(3.5); m = np.clip((a-.5)*5+.5, 0, 1)
        grain = gf(g.normal(0, 1, (H, W)), (.7, 26)); grain /= grain.std(); dry = n(24)*.55+grain; m *= 1-np.clip((dry-2.05)*1.7, 0, .85)
        return m*(1-(g.random((H, W)) > .9965)*.8)
def block(seed, box, slope=.012):                                                                          # a printed solid with worn sides
    c = Cut(seed); x0, y0, x1, y1 = [v*3 for v in box]; g = c.g; n = 26
    P = [(x0+(x1-x0)*k/n, y0+g.normal(0, 5)) for k in range(n+1)]+[(x1+g.normal(0, 5), y0+(y1-y0)*k/9) for k in range(1, 9)]+[(x1-(x1-x0)*k/n, y1+g.normal(0, 5)) for k in range(n+1)]+[(x0+g.normal(0, 5), y1-(y1-y0)*k/9) for k in range(1, 9)]
    c.d.polygon(P, fill=255); return c.knife(1.3)
def plate(name, layers):
    rgb = np.zeros((H, W, 3)); al = np.zeros((H, W))
    for m, col in layers: rgb = rgb*(1-m[..., None])+np.array(col)*m[..., None]; al = al*(1-m)+m
    rgb = np.where(al[..., None] > .02, rgb/np.maximum(al, .02)[..., None], 0); Image.fromarray(np.dstack([np.clip(rgb, 0, 255), al*255]).astype("uint8"), "RGBA").save(f"{OUT}/plate_{name}.png")
def lines(seed, L, side="c"):
    """L = [(text, x, y, height, weight, gap)] in screen pixels; x is the left edge, the middle or the right edge."""
    c = Cut(seed)
    for t, x, y, h, w, gap in L:
        q = c.width(t, h*3, gap*3); c.text(t, x*3-(q/2 if side == "c" else q if side == "r" else 0), y*3, h*3, w*3, gap*3)
    return c.knife()
def credit(name, seed, box, role, who, side, col=RED, size=54, role_h=22):
    c = Cut(0); w = max([c.width(role, role_h, 5)]+[c.width(t, size, 5) for t in who])+76; h = 92+len(who)*(size+24)+16; x0 = {"l": box[0], "r": box[2]-w, "c": 480-w/2}[side]; box = (x0, box[1], x0+w, box[1]+h)
    x = {"l": box[0]+34, "r": box[2]-34, "c": (box[0]+box[2])/2}[side]
    m = lines(seed+1, [(role, x, box[1]+38, role_h, 4.4, 5), *[(t, x, box[1]+92+k*(size+24), size, 11, 5) for k, t in enumerate(who)]], side)
    plate(name, [(block(seed, box), col), (m, CREAM)])
# fourteen lines, seven couplets of luc bat (six syllables, then eight; the rhyme passes from line to line)
VERSE = [(["CHỈ HỒNG AI BUỘC VÀO TAY"], ["WHO TIED THIS RED THREAD ROUND YOUR WRIST?"], 0), (["MỘT ĐẦU Ở LẠI, ĐẦU NÀY GỌI CON"], ["ONE END STAYED HOME.", "THE OTHER IS CALLING YOU."], 0),
 (["ĐƯỜNG VỀ MẤY NÚI MẤY NON"], ["SO MANY MOUNTAINS ON THE WAY BACK"], 1), (["NGƯỜI CHỜ ĐÃ KHUẤT, ĐÈN CÒN THẮP LÊN"], ["THE ONES WHO WAITED ARE GONE.", "THE LAMP STILL BURNS."], 0),
 (["CỖ BÀY SÁU MÓN BÊN THỀM"], ["SIX GIFTS ARE LAID BESIDE THE DOOR:"], 0), (["CÁ, GÀ, HƯƠNG, LỌNG, KÈN ĐÊM, MỘT ĐÔI"], ["CARP, COCK, INCENSE, PARASOL,", "HORNS IN THE NIGHT, A PAIR OF SOULS"], 0),
 (["TRĂM ĐÔI ĐŨA DỰNG LÊN RỒI"], ["A HUNDRED PAIRS OF CHOPSTICKS STAND"], 1), (["MÀ NGHE BÁT LẠNH, CHẲNG LỜI KHÁCH THƯA"], ["THE BOWLS ARE COLD.", "NOT ONE GUEST ANSWERS."], 0),
 (["LÚA VÀNG CHẲNG GIÓ MÀ ĐƯA"], ["NO WIND, AND YET THE RICE IS MOVING"], 0), (["BỐN PHƯƠNG TÁM MẮT ĐÊM MƯA NGÓ VỀ"], ["FROM FOUR CORNERS, IN THE RAIN,", "EIGHT EYES LOOK HOME"], 0),
 (["RƯỚC DÂU TRỐNG GIỤC BỐN BỀ"], ["DRUMS ON EVERY SIDE", "COME TO FETCH THE BRIDE"], 0), (["BÓNG NGƯỜI ĐI TRƯỚC, ĐUÔI LÊ THEO NGƯỜI"], ["HUMAN SHADOWS WALK AHEAD.", "THE TAILS DRAG BEHIND."], 1),
 (["TRANH KIA AI KHUYẾT, AI CƯỜI"], ["IN THIS PICTURE,", "WHO SMILES? WHO IS MISSING?"], 0), (["CHỖ NÀY BỎ TRỐNG CHỜ NGƯỜI ĐỨNG XEM"], ["THIS PLACE WAS KEPT EMPTY", "FOR THE ONE WHO WATCHES"], 0)]
def verse(name, seed, L, top):
    """A strip of pale paper pasted over the print, the line cut in black, a red seal at its end."""
    h, w = 30, 6.6; c = Cut(0); full = max(c.width(t, h, 4) for t in L); H_ = 54+len(L)*56; y = 34 if top else 686-H_
    if full > 800: h *= 800/full; full = 800
    x0 = 480-full/2-46; m = lines(seed+1, [(t, 472, y+42+k*56, h, w, 4) for k, t in enumerate(L)], "c")
    seal = block(seed+9, (x0+full+58, y+H_-40, x0+full+80, y+H_-18))
    plate(name, [(block(seed, (x0, y, x0+full+92, y+H_)), (236, 220, 184)), (m, BLACK), (seal, RED)])
if __name__ == "__main__":
    for l, (by, wr) in {"vi": ("MỘT TRÒ CHƠI CỦA", "VIẾT VÀ ĐẠO DIỄN"), "en": ("A GAME BY", "WRITTEN AND DIRECTED BY")}.items():
        credit(f"by_{l}", 11, (48, 452, 640, 628), by, ["NGUYEN NGOC DUNG"], "l", RED, 46)
        credit(f"direct_{l}", 41, (170, 470, 790, 640), wr, ["NGUYEN NGOC DUNG"], "c", BLACK, 46)
    for k, (vi, en, top) in enumerate(VERSE):
        for l, L in (("vi", vi), ("en", en)): verse(f"verse{k+1:02d}_{l}", 60+k, L, top)
    c = Cut(7); K = c.text("CHUỘT", 480*3-c.width("CHUỘT", 214*3, 17*3)/2, 372*3, 214*3, 48*3, 17*3)
    q = c.width("ĐÁM CƯỚI LÀNG", 92*3, 5*3); c.text("ĐÁM CƯỚI LÀNG", (480*3)-q/2, 196*3, 92*3, 21*3, 5*3)
    x = K[4][0]+.34*214*3; y = 590*3; tail = [(x+k*7.2*3*.92, y+(26*math.sin(k*.17)-k*.55)*3) for k in range(0, 1)]                          # the last stroke runs out as a tail
    P = [(x, y-20)]+[(x-k*24, y+28*math.sin(min(1, k/7)*1.57)*3+math.sin(k*.21)*24) for k in range(1, 76)]
    for k in range(len(P)-1): c.stroke(P[k:k+2], 1, 42*3*max(.10, (1-k/76))**1.15, 60)
    s2 = lines(8, [("RAT VILLAGE WEDDING", 480, 664, 24, 5.2, 11)])
    plate("title", [(c.knife(1.25), (158, 22, 14)), (s2, BLACK)])
    t = Image.open(f"{OUT}/plate_title.png"); q = t.resize((int(W*.92), int(H*.92)), Image.LANCZOS); t = Image.new("RGBA", (W, H), (0, 0, 0, 0)); t.paste(q, ((W-q.width)//2, 40)); t.save(f"{OUT}/plate_title.png")      # air around it
    p = np.asarray(Image.open(f"{OUT}/print.png").convert("RGB"), float).copy(); g = np.random.default_rng(3); y0, y1, x0, x1 = 20, 179, 366, 500                       # the same print; the one who takes is not in it
    base = np.median(p[22:50, 130:350].reshape(-1, 3), 0); z = gf(g.normal(0, 1, p.shape[:2]), 9); z /= z.std(); fl = gf(g.normal(0, 1, p.shape[:2]), 2.5); fl = np.clip((fl/fl.std()-1.9)*2, 0, 1)[..., None]
    f_ = base+z[..., None]*5+g.normal(0, 5, p.shape[:2]+(1,)); f_ = f_*(1-fl*.6)+np.array([214, 190, 140])*fl*.6; p[y0:y1, x0:x1] = f_[y0:y1, x0:x1]; Image.fromarray(np.clip(p, 0, 255).astype("uint8")).save(f"{OUT}/print_empty.png")
    N = [f"verse{k+1:02d}_vi" for k in range(14)]+["by_vi", "direct_vi", "title", "verse02_en", "verse06_en", "verse13_en"]; s = Image.new("RGB", (4*480, 5*360), (120, 60, 50))
    for k, n in enumerate(N): p = Image.open(f"{OUT}/plate_{n}.png").resize((480, 360), Image.LANCZOS); s.paste(p, (k % 4*480, k//4*360), p)
    s.save("shots/tmp/plates.jpg", quality=90)
