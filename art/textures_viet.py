"""The country round the village and the skins of its houses: plants cut out of cards, ground, water, old tiles, brick, doors.   python art/textures_viet.py [sheet.jpg]
Runs after textures_ch1.py and replaces a few of its pictures (rice, turf, road, rock, stream, tiles of the village)."""
import sys; sys.argv, A = [sys.argv[0]], sys.argv[1:]
from textures import *; import textures as T
from textures_places import pf, han, rgb
T.DONE.clear(); T.rng = np.random.default_rng(2006); rng = T.rng; pi = np.pi
def canvas(w, h, c="000000"): i = Image.new("RGBA", (w, h), (*rgb(c), 0)); return i, ImageDraw.Draw(i)
MUTE = {"grass_low": (.82, .95), "corn": (.8, .92), "cassava": (.8, .92), "greens": (.8, .92), "co_palm": (.8, .92), "areca_far": (.8, .92), "stubble": (.8, .95), "wall_vang": (.8, .95), "rice_card": (.62, .90), "rice_top": (.62, .92), "tuft": (.85, 1.02), "fern": (.8, .95), "bush": (.75, 1.0), "tree_far": (.75, 1.0), "bamboo_leaf": (.78, .98), "bamboo_far": (.75, 1.0), "canopy": (.75, .98), "reed": (.75, .92), "turf": (.85, .92), "road_dirt": (.8, .95), "bank": (.8, .95), "ngoi": (.7, .95), "brick_lane": (.68, .92), "da_ong": (.66, .88), "yard_brick": (.68, .92), "red_mud": (.8, .92)}   # colour, light: the north in September is hazy
save_ = save
def save(n, a, *r):
    if n in MUTE: c, v = MUTE[n]; g = (a * [.30, .59, .11]).sum(-1, keepdims=True); a = np.clip((g + (a - g) * c) * v, 0, 255)
    save_(n, a, *r)
def cutout(n, i, under, k=5): a = arr(i.convert("RGB")); al = np.asarray(i)[..., 3] / 255; a = np.where(al[..., None] > .5, a, hx(under)); save(n, grain(a, k), al)
def pick(*c): return rgb(rng.choice(c))
def blade(d, x, y, a, L, bend, w, c, dark=.72):                                       # one leaf: a bent sliver, darker below its middle rib
    P = [(x + np.cos(a)*L*t + bend*t*t*L*.5, y - np.sin(a)*L*t + abs(bend)*t**3*L*.35) for t in np.linspace(0, 1, 7)]; W = [w*np.sin(np.clip(.15 + t*.85, 0, 1)*pi)**.7 for t in np.linspace(0, 1, 7)]; nx, ny = np.sin(a), np.cos(a)
    U = [(p[0]-nx*q, p[1]-ny*q) for p, q in zip(P, W)]; V = [(p[0]+nx*q, p[1]+ny*q) for p, q in zip(P, W)]; d.polygon(U + V[::-1], fill=(*c, 255)); d.polygon(P + V[::-1], fill=(*[int(v*dark) for v in c], 255))
def plants():
    # ripe rice: one clump, thin at the sides, straw below, heavy heads that hang over
    i, d = canvas(128, 128)
    for _ in range(150): x = 64 + rng.normal(0, 13); a = pi/2 + rng.normal(0, .20); L = rng.uniform(54, 92); blade(d, x, 128, a, L, rng.normal(0, .35), 1.0, pick("6f7434", "7d7a38", "8c7f3c", "5d6a30", "95823e"))
    for _ in range(120):
        x = 64 + rng.normal(0, 15); s = np.sign(rng.normal()) or 1; h = rng.uniform(60, 104); k = rng.uniform(12, 34); P = [(x + s*k*t**2.2, 128 - h*np.sin(min(1.0, t*1.25)*pi/2) + max(0, t-.7)**1.4*70) for t in np.linspace(0, 1, 12)]; d.line(P[:8], fill=(*pick("a08a40", "8c8038", "b09848"), 255), width=1)
        for q in np.linspace(.60, 1, 11): px, py = x + s*k*q**2.2, 128 - h*np.sin(min(1.0, q*1.25)*pi/2) + max(0, q-.7)**1.4*70; r = rng.uniform(1.0, 1.9); d.ellipse((px-r, py-r, px+r, py+r*1.4), fill=(*pick("c9a24a", "d8b45c", "b78e3a", "e2c472", "a87f34"), 255))
    cutout("rice_card", i, "8c7a3a", 6)
    # the same field from above: heads of grain in every direction, green showing through
    a = tint(fill(256, 256, "a98c42"), fbm(256, 256, 4, 5), "8a7a3a", 1); a = tint(a, fbm(256, 256, 13, 3) - .52, "5f6a30", 2.2); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(2600): x, y = rng.uniform(0, 256, 2); q = rng.uniform(0, 2*pi); L = rng.uniform(3, 8); c = pick("c8a450", "b48e40", "d6b566", "927836", "9c8a44"); [d.line((x+ox, y+oy, x+ox+np.cos(q)*L, y+oy+np.sin(q)*L*.6), fill=c, width=1) for ox in (0, 256 if x < 9 else 0) for oy in (0,)]
    save("rice_top", grain(arr(i), 5))
    # grass of the banks, two tufts side by side: plain blades; and one with a few thin seed heads
    i, d = canvas(256, 128)
    for ox, seeds in ((64, 0), (192, 6)):
        for _ in range(135): a = pi/2 + rng.normal(0, .40); L = rng.uniform(30, 112) * (1 - .45*abs(a-pi/2)); blade(d, ox + rng.normal(0, 17), 129, a, L, rng.normal(0, .7), 1.35, pick("6d7a3a", "78823e", "59682f", "858548", "9a9354", "4f5e2c", "616e34"), .66)
        for _ in range(seeds): x = ox+rng.normal(0, 24); h = rng.uniform(84, 118); s_ = rng.normal(0, 12); d.line((ox+(x-ox)*.4, 128, x, 128-h*.6, x+s_, 128-h), fill=(*rgb("8f8552"), 255), width=1); [d.point((x+s_*q+e, 128-h*(.6+.4*q)), fill=(*rgb("ab9c68"), 255)) for q in np.linspace(.5, 1, 9) for e in (-1, 1)]
    cutout("tuft", i, "6a7238")
    # guot, the fern of poor hills
    i, d = canvas(128, 128)
    for k in range(13):
        a = pi/2 + (k-6)*.21 + rng.normal(0, .06); L = rng.uniform(68, 108); P = [(64 + np.cos(a)*L*t, 126 - np.sin(a)*L*t + 34*t*t) for t in np.linspace(0, 1, 15)]; c = pick("5a7034", "6b7f3c", "4a602c", "7e8a48"); d.line(P, fill=(*rgb("5a4426"), 255), width=1)
        for q, (x, y) in enumerate(P[2:]): l = 15*(1 - q/13)**.7; [d.polygon([(x, y-1), (x+e*l*np.sin(a)-2, y-l*.25), (x+e*l*.9, y+2), (x, y+2)], fill=(*c, 255)) for e in (-1, 1)]
    cutout("fern", i, "56692f")
    # a bush: small leaves in lumps, light above, dark below
    def lumps(d, cx, cy, rx, ry, n, cols, r=(2, 5)):
        for _ in range(n):
            t = rng.uniform(0, 2*pi); q = rng.uniform(0, 1)**.6; x, y = cx + rx*q*np.cos(t), cy + ry*q*np.sin(t); up = np.clip(.5 - (y-cy)/(2*ry) + .25*(cx-x)/rx, 0, 1); c = hx(cols[0])*(1-up) + hx(cols[1])*up + rng.normal(0, 7); s = rng.uniform(*r); d.ellipse((x-s, y-s*.65, x+s, y+s*.65), fill=(*[int(np.clip(v, 0, 255)) for v in c], 255))
    i, d = canvas(128, 96); [lumps(d, 64+34*np.sin(k*2.4), 66-14*abs(np.cos(k*2.4)), 25, 24, 260, ("27341c", "74823f"), (2, 4)) for k in range(9)]; cutout("bush", i, "40502a")
    # trees seen from a distance, two kinds in one picture: acacia of the hills, broad fruit tree of the gardens
    i, d = canvas(256, 256)
    for ox, tall in ((64, 1), (192, 0)):
        d.line((ox, 256, ox+2, 110), fill=(*rgb("4a4236"), 255), width=5); [d.line((ox, 190-20*k, ox+e*(18+6*k), 150-22*k), fill=(*rgb("443c30"), 255), width=2) for k in range(3) for e in (-1, 1)]
        L = [(ox+rng.normal(0, 9)+(18*np.sin(k*2.4) if tall else 34*np.sin(k*2.4)), 34+k*8.5 if tall else 96+30*np.cos(k*1.9)) for k in range(15)]
        for x, y in sorted(L, key=lambda q: -q[1]): lumps(d, x, y, 26 if tall else 25, 21, 210, ("1f2c1a", "6d7d44") if tall else ("223018", "7c8840"), (2, 5))
    cutout("tree_far", i, "38462a", 4)
    # bamboo: feathery drooping sprays (near) and a whole clump (far)
    def spray(d, x, y, a, L, n, w=1.9):
        d.line([(x + np.cos(a)*L*t, y - np.sin(a)*L*t + 26*t*t) for t in np.linspace(0, 1, 6)], fill=(*rgb("7c7a42"), 255), width=1)
        for q in np.linspace(.15, 1, n):
            px, py = x + np.cos(a)*L*q, y - np.sin(a)*L*q + 26*q*q
            for e in (-1, 1): blade(d, px, py, a + e*rng.uniform(.4, 1.0) - .55*np.cos(a), rng.uniform(16, 27), .3*np.cos(a), w, pick("6f8540", "7e9048", "5a7034", "8f9a52", "a69a54", "4c602e"))
    i, d = canvas(128, 128); [spray(d, 64+rng.normal(0, 6), 60, q, rng.uniform(38, 56), 10) for q in np.linspace(-.7, 3.8, 13)]; cutout("bamboo_leaf", i, "5f7238")
    i, d = canvas(256, 256)
    for k in range(22):
        x = 128 + (k-11)*5 + rng.normal(0, 4); lean = (k-10.5)*rng.uniform(4, 9); h = rng.uniform(170, 236); P = [(x + lean*t**2.4, 256 - h*np.sin(t*pi/2*.94)) for t in np.linspace(0, 1, 12)]; d.line(P, fill=(*pick("6c7a40", "8a8a4a", "5a6a36"), 255), width=2)
        for q in range(4, 12): [blade(d, P[q][0], P[q][1], rng.uniform(-1.0, 4.1), rng.uniform(13, 26), rng.uniform(-.6, .6), 2.0, pick("5d7236", "6f8540", "46582a", "7f8e48", "39492a")) for _ in range(13)]
    cutout("bamboo_far", i, "48592e", 4)
    # lau: reeds with pale plumes along water
    i, d = canvas(128, 256)
    for _ in range(80): blade(d, 64+rng.normal(0, 14), 258, pi/2+rng.normal(0, .3), rng.uniform(90, 190), rng.normal(0, .8), 1.8, pick("6d7840", "7f8548", "586530", "9a9456"))
    for _ in range(10):
        x = 64+rng.normal(0, 20); h = rng.uniform(176, 236); s = rng.normal(6, 10); d.line((64+(x-64)*.4, 256, x, 256-h*.7, x+s, 256-h), fill=(*rgb("9a8f5c"), 255), width=1)
        for q in np.linspace(.0, 1, 26): px, py = x+s*(.35+.65*q)+rng.normal(0, 1), 256-h*(.80+.2*q); l = 9*np.sin(q*pi*.85+.3); d.line((px, py, px+rng.uniform(.3, 1)*l, py+rng.uniform(1, 6)), fill=(*pick("cfc3a4", "b8a988", "ddd4ba"), 255), width=1); d.line((px, py, px-rng.uniform(.3, 1)*l*.7, py+rng.uniform(1, 6)), fill=(*pick("bdb090", "a89a78"), 255), width=1)
    cutout("reed", i, "6f7540")
    # leaves of big old trees: smaller and fuller than the city's tree
    i, d = canvas(256, 256)
    for _ in range(13):
        a = rng.uniform(0, 2*pi); P = [(128+np.cos(a)*112*t+10*np.sin(t*5+a), 128+np.sin(a)*92*t) for t in np.linspace(0, 1, 8)]; d.line(P, fill=(*rgb("4e4434"), 255), width=2)
    for _ in range(620):
        t = rng.uniform(0, 2*pi); q = rng.uniform(0, 1)**.55; x, y = 128+112*q*np.cos(t)*rng.uniform(.8, 1.05), 128+92*q*np.sin(t); b = rng.uniform(0, 2*pi); blade(d, x, y, b, rng.uniform(11, 19), 0, rng.uniform(2.6, 4.4), pick("546a34", "64783c", "435628", "78864a", "394a26", "8a8a48"), .8)
    cutout("canopy", i, "46582c")
def ground():
    a = tint(fill(256, 256, "77763f"), fbm(256, 256, 3, 5), "5f6834", 1.1); a = tint(a, fbm(256, 256, 7, 4) - .5, "8f8350", 1.8); a = tint(a, fbm(256, 256, 5, 4) - .60, "7a6544", 3); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(1500): x, y = rng.uniform(0, 256, 2); L = rng.uniform(2, 6); q = rng.uniform(-.7, .7); d.line((x, y, x+L*np.sin(q), y-L*np.cos(q)), fill=pick("8a8c4a", "545f2e", "9c955a", "6a7238", "4c562a"))
    save("turf", grain(arr(i), 4))
    # a road carters made: two ruts, stones, grass between; its edge is torn, so the grass comes in
    def torn(w, h, d0, k): u = np.arange(w)[None] / w * np.ones((h, 1)); e = np.minimum(u, 1-u); return u, e > d0 * (.25 + 1.5*fbm(w, h, k, 4)), e
    u, al, e = torn(256, 256, .10, 7); a = tint(fill(256, 256, "96805e"), fbm(256, 256, 4, 5), "6f5b40", 1)
    for c in (.28, .72): m = np.exp(-((u - c - .02*(vn(256, 256, 1, 4)-.5)) / .075)**2); a = tint(a, m*(.55 + .6*fbm(256, 256, 9, 3)), "5b4733", .85); a = tint(a, m*(fbm(256, 256, 6, 3) > .62), "4a4034", .7)
    a = tint(a, np.exp(-((u - .5)/.06)**2) * (fbm(256, 256, 18, 3) > .47), "737a40", .85); a = tint(a, (e < .15) * (fbm(256, 256, 14, 3) > .45), "5c6238", .9); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(170): x, y, r = rng.uniform(20, 236), rng.uniform(2, 250), rng.uniform(.8, 3.0); c = hx(rng.choice(["b0a184", "8a7a62", "c2b698", "6c5e4a"])); d.ellipse((x-r, y-r*.7+1, x+r, y+r*.7+1), fill=(66, 52, 38)); d.ellipse((x-r, y-r*.7, x+r, y+r*.7), fill=tuple(int(v) for v in c))
    save("road_dirt", grain(arr(i), 5), al)
    u, al, e = torn(128, 256, .16, 5); a = tint(fill(128, 256, "8d7a58"), fbm(128, 256, 4, 5), "66553a", 1); a = tint(a, (e < .27) * (fbm(128, 256, 12, 3) > .42), "5c6238", .95); a = tint(a, fbm(128, 256, 18, 3) - .55, "a8977082"[:6], 1.6); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(60): x, y, r = rng.uniform(26, 102), rng.uniform(2, 250), rng.uniform(.7, 2.0); d.ellipse((x-r, y-r*.6, x+r, y+r*.6), fill=pick("a89a7c", "75664c", "5a4a36"))
    save("bank", grain(arr(i), 5), al)
    # shale of the slide: ochre earth, clods, split stones
    a = tint(fill(256, 256, "8a6444"), fbm(256, 256, 3, 6), "5a3f2a", 1.1); a = tint(a, fbm(256, 256, 8, 4) - .5, "a88258", 1.6); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(150): x, y, r = rng.uniform(4, 252), rng.uniform(4, 252), rng.uniform(1.5, 7); P = [(x+r*np.cos(t)*rng.uniform(.6, 1), y+r*.7*np.sin(t)*rng.uniform(.6, 1)) for t in np.arange(0, 6.2, 1.0)]; d.polygon([(p+1, q+2) for p, q in P], fill=(58, 40, 28)); d.polygon(P, fill=pick("9c7850", "7c5a3e", "b09068", "8f8066"))
    save("red_mud", grain(arr(i), 5))
    # limestone: grey faces, black runs of water, ledges with green on them
    a = tint(fill(256, 256, "8d8b80"), fbm(256, 256, 3, 6), "66665c", 1.1); s = vn(256, 256, 34, 3)*.6 + vn(256, 256, 70, 4)*.4; a = tint(a, s - .52, "35362f", 3.0); a = tint(a, vn(256, 256, 26, 3) - .60, "c0bba8", 2.4); a = tint(a, vn(256, 256, 7, 17)*.35 + fbm(256, 256, 14, 4)*.65 - .56, "4f5b38", 5); save("rock", grain(a, 5))
    # slow water that has the evening in it
    a = tint(fill(128, 128, "55604e"), fbm(128, 128, 3, 4), "3b4638", 1); r = vn(128, 128, 5, 26)*.6 + vn(128, 128, 9, 50)*.4; a = tint(a, r - .54, "7d8778", 2.2); a = tint(a, vn(128, 128, 4, 22) - .62, "262e24", 4); save("stream", grain(a, 3))
def houses():
    # ngói ta: small scales of burnt clay, brown to black, moss where rain stays; three old ones are missing
    def tiles_(n, cols, moss, black):
        w = 256; i = Image.new("RGB", (w, w), (24, 20, 16)); d = ImageDraw.Draw(i); s, t = 16, 13
        for r in range(-1, w//t + 2):
            for c in range(-1, w//s + 1):
                k = hx(cols[int(rng.integers(len(cols)))]) * rng.uniform(.80, 1.10); x = c*s + (s/2 if r % 2 else 0) + rng.normal(0, .7); y = w - (r+1)*t + rng.normal(0, .8); q = tuple(int(v) for v in k); dk = tuple(int(v*.42) for v in k); lt = tuple(int(min(255, v*1.22)) for v in k)
                for ox in (0, w if x < s else 0): d.polygon([(x+ox, y-6), (x+ox+s-1, y-6), (x+ox+s-1, y+t-4), (x+ox+s*.72, y+t), (x+ox+s*.28, y+t), (x+ox, y+t-4)], fill=q); d.line([(x+ox, y+t-4), (x+ox+s*.28, y+t), (x+ox+s*.72, y+t), (x+ox+s-1, y+t-4)], fill=dk, width=2); d.line([(x+ox+s-1, y-2), (x+ox+s-1, y+t-4)], fill=dk); d.line([(x+ox+2, y+t-5), (x+ox+s*.3, y+t-2)], fill=lt)
        a = arr(i); a = tint(a, fbm(w, w, 4, 5) - .50, moss, 2.6); a = tint(a, fbm(w, w, 3, 5) - .52, black, 2.4); save(n, grain(a, 5))
    tiles_("ngoi", ["6e4c38", "7c5640", "5e4536", "86604a", "544238", "745848", "8c6a50"], "5c6138", "2a2622")
    # laid brick, on edge in a zigzag, as in the lanes of the delta villages; worn hollow in the middle
    w = 256; n = 8; q = w // n; i = Image.new("RGB", (w, w), (58, 46, 36)); d = ImageDraw.Draw(i)
    for y in range(-2, 2*n+2):
        for x in range(-2, 2*n+2):
            c = tuple(int(v) for v in hx(rng.choice(["8c5a44", "7c5040", "966650", "6e4a3c", "a07458", "845c4a"])) * rng.uniform(.82, 1.08)); h_ = q // 2; X, Y = x*h_, y*h_
            if (x - y) % 4 == 0: d.rectangle((X+1, Y+1, X+2*h_-2, Y+h_-2), fill=c); d.line((X+1, Y+h_-2, X+2*h_-2, Y+h_-2), fill=tuple(int(v*.6) for v in c))
            elif (x - y) % 4 == 3: d.rectangle((X+1, Y+1-h_*0, X+h_-2, Y+2*h_-2), fill=c); d.line((X+h_-2, Y+1, X+h_-2, Y+2*h_-2), fill=tuple(int(v*.6) for v in c))
    a = tint(arr(i), fbm(w, w, 5, 5) - .45, "4e4434", 2.2); a = tint(a, fbm(w, w, 9, 3) - .60, "56603a", 3); save("brick_lane", grain(a, 5))
    # đá ong: big rough blocks of iron clay, honeycombed, mortar long gone
    i = Image.new("RGB", (256, 256), (62, 44, 30)); d = ImageDraw.Draw(i)
    for r in range(8):
        x = -int(rng.integers(0, 40)) if r % 2 else 0; x0 = x
        while x < 256: b = int(rng.integers(44, 74)); c = hx(rng.choice(["9a6c40", "a87a4a", "8a5e38", "b48856", "7c5434"])) * rng.uniform(.9, 1.05); d.rounded_rectangle((x+1, r*32+1, x+b-2, r*32+30), 4, fill=tuple(int(v) for v in c)); d.line((x+4, r*32+2, x+b-6, r*32+2), fill=tuple(int(min(255, v*1.18)) for v in c)); d.line((x+4, r*32+30, x+b-5, r*32+30), fill=tuple(int(v*.55) for v in c), width=2); x += b
    for _ in range(1300): x, y, r = rng.uniform(0, 256), rng.uniform(0, 256), rng.uniform(.6, 2.3); d.ellipse((x-r, y-r*.7, x+r, y+r*.7), fill=pick("5c3c24", "6e4a2c", "4a3020", "c09462"))
    a = tint(arr(i), fbm(256, 256, 4, 5) - .5, "4c4630", 2.0); save("da_ong", grain(a, 6))
    # lime over earth on a wall that has seen forty rains: yellow, grey, green foot
    yy = np.arange(256)[:, None] / 256 * np.ones((1, 256)); a = tint(fill(256, 256, "b7a47a"), fbm(256, 256, 3, 6), "93825c", 1.2); a = tint(a, fbm(256, 256, 8, 4) - .5, "cdbd94", 1.8); m = fbm(256, 256, 4, 5) + .15*yy; hole = m > .66; a = np.where(hole[..., None], tint(fill(256, 256, "7a5c3c"), fbm(256, 256, 22, 3) - .4, "9c7a4e", 1.4), a); a[hole & ~np.roll(hole, 2, 0)] *= .55
    for _ in range(26): x = rng.integers(0, 256); L = rng.uniform(.2, .8); a = tint(a, np.exp(-((np.arange(256)-x)/rng.uniform(2, 9))**2)[None] * np.clip(1-yy/L, 0, 1) * fbm(256, 256, 12, 3), "3c3626", .95)
    a = tint(a, np.clip((yy-.70)*3.6, 0, 1)*fbm(256, 256, 6, 4)*1.5, "46482c", 1); a = tint(a, np.clip((yy-.92)*12, 0, 1), "2e2c20", .7); save("wall_old", grain(a, 5))
    # a door board of jackfruit wood: grain, nails, hands, the grey of weather below
    def board(n, base, dark, light):
        a = fill(128, 256, base); g = vn(128, 256, 30, 3)*.5 + vn(128, 256, 60, 5)*.3 + fbm(128, 256, 4, 3)*.2; a = tint(a, g - .42, dark, 2.2); a = tint(a, vn(128, 256, 44, 3) - .62, light, 2.4); i = img(a); d = ImageDraw.Draw(i)
        for _ in range(3): x, y = rng.uniform(16, 112), rng.uniform(30, 226); [d.ellipse((x-r, y-r*1.9, x+r, y+r*1.9), outline=rgb(dark)) for r in (2, 4, 6)]
        for _ in range(7): x, y = rng.uniform(4, 124), rng.uniform(0, 200); d.line((x, y, x+rng.normal(0, 1.5), y+rng.uniform(20, 70)), fill=rgb(dark))
        yy = np.arange(256)[:, None]/256; a = tint(arr(i), np.clip((yy-.72)*3, 0, 1)*fbm(128, 256, 6, 3)*1.4, "77705e", .8); save(n, grain(a, 4))
    board("door_board", "6b4a30", "32221a", "8c6844"); board("post_wood", "6e5a44", "3a2e24", "94826a")
    # split bamboo woven two over two under, fine enough to read as a tray and not as a chess board
    i = Image.new("RGB", (128, 128), (52, 40, 24)); d = ImageDraw.Draw(i)
    for r in range(16):
        for c in range(16):
            up = ((r + c) % 4) < 2; k = tuple(int(v) for v in hx(rng.choice(["a4875a", "96794c", "b0946a", "8a6e46"])) * (1.0 if up else .80)); X, Y = c*8, r*8
            if up: d.rectangle((X, Y+1, X+7, Y+6), fill=k); d.line((X, Y+6, X+7, Y+6), fill=tuple(int(v*.7) for v in k))
            else: d.rectangle((X+1, Y, X+6, Y+7), fill=k); d.line((X+6, Y, X+6, Y+7), fill=tuple(int(v*.7) for v in k))
    save("wattle", grain(tint(arr(i), fbm(128, 128, 3) - .45, "5a4426", 1), 4))
    a = fill(128, 128, "8c7a4c"); u = np.arange(128); a = a * (.80 + .30*np.abs(np.sin(u*pi/16)))[None, :, None]; a = tint(a, fbm(128, 128, 3, 4) - .4, "5c5a34", 1.5); yy = np.arange(128); a[(yy % 42) < 2] *= .55; a[(yy % 42) == 3] *= 1.18; save("bamboo_stem", grain(a, 5))
    # swept yard with old square tiles showing through the earth
    a = tint(fill(256, 256, "86704e"), fbm(256, 256, 4, 5), "5e4c34", 1.1); a = tint(a, fbm(256, 256, 30, 2) - .55, "a48e68", 1.5); g = ((np.arange(256) % 64) < 2)[None] | ((np.arange(256) % 64) < 2)[:, None]; m = fbm(256, 256, 3, 4); br = tint(fill(256, 256, "8a5f48"), fbm(256, 256, 8, 4), "6a4a3a", 1); br[g] *= .5; a = np.where((m > .47)[..., None], br, a); a = tint(a, fbm(256, 256, 7, 4) - .56, "4f5434", 2.2); save("yard_brick", grain(a, 5))
    yy, xx = np.mgrid[0:128, 0:128]; r = fbm(128, 128, 5, 3)*.25 + np.hypot(xx-64, yy-64)/64; a = tint(fill(128, 128, "0c0b08"), fbm(128, 128, 8), "1a160e", 1); save("stain_soot", a, r < .95)
def poor():
    """What a poor midland village of 2006 is made of: broken brick, clay on bamboo, palm leaf, fibro, trodden earth; and what is grown there."""
    def shard(d, x, y, r, c, ox=0):                                                     # a piece of a broken brick: four to six corners, one edge still straight
        n = int(rng.integers(4, 7)); t = rng.uniform(0, 6.28); A_ = np.sort(rng.uniform(0, 2*pi, n)); A_ = np.linspace(0, 2*pi, n, endpoint=False) + rng.uniform(-.35, .35, n); q = rng.uniform(.55, 1.0); P = [(x+ox+r*np.cos(a)*np.cos(t)-r*q*np.sin(a)*np.sin(t), y+r*np.cos(a)*np.sin(t)+r*q*np.sin(a)*np.cos(t)) for a in A_]
        d.polygon([(a+1, b+2) for a, b in P], fill=tuple(int(v*.42) for v in c)); d.polygon(P, fill=tuple(int(v) for v in c)); d.line(P[:3], fill=tuple(int(min(255, v*1.18)) for v in c))
    RED = ["8a5642", "7c4e3c", "946450", "6c4738", "9c705a", "80604e", "8c7462"]
    # trodden earth: pale where feet go, a skin of dust, hair cracks, a splinter of brick here and there
    a = tint(fill(256, 256, "8b7452"), fbm(256, 256, 3, 6), "6d5839", 1.1); a = tint(a, fbm(256, 256, 7, 5) - .50, "a99470", 2.0); a = tint(a, fbm(256, 256, 5, 5) - .60, "5d5a36", 2.2); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(12):
        x, y = rng.uniform(20, 236, 2); q = rng.uniform(0, 6.28)
        for _ in range(int(rng.integers(5, 13))): X, Y = x+np.cos(q)*5, y+np.sin(q)*5; d.line((x, y, X, Y), fill=(88, 70, 46)); x, y = X, Y; q += rng.normal(0, .55)
    for _ in range(34): shard(d, *rng.uniform(5, 250, 2), rng.uniform(1.2, 3.4), hx(rng.choice(RED))*.95)
    for _ in range(120): x, y = rng.uniform(0, 256, 2); d.point((x, y), fill=pick("b8a684", "5a4830", "9c8a68"))
    save("yard_earth", grain(arr(i), 5))
    # the floor of a rice plot and the side of a ditch: wet brown earth going green, no puddles
    a = tint(fill(256, 256, "57492f"), fbm(256, 256, 4, 6), "43412a", 1.2); a = tint(a, fbm(256, 256, 9, 5) - .5, "6c6a3c", 2.0); a = tint(a, fbm(256, 256, 40, 3) - .5, "7a6844", .8); save("paddy_mud", grain(a, 6))
    # broken brick pressed into that earth: a patch with a ragged edge, to be laid where the ground turns to mud
    i, d = canvas(256, 256, "6d5839"); yy, xx = np.mgrid[0:256, 0:256]; rr = np.hypot(xx-128, yy-128)/128 + (fbm(256, 256, 4, 5)-.5)*1.1; P = []
    for _ in range(9000):
        x, y = rng.uniform(6, 250, 2); r = rng.uniform(5.5, 13)
        if rr[int(y), int(x)] < .86 and all((x-a)**2+(y-b)**2 > (.80*(r+c))**2 for a, b, c in P): P.append((x, y, r))
    for x, y, r in P: shard(d, x, y, r, hx(rng.choice(RED)) * rng.uniform(.8, 1.06))
    im = i.convert("RGB"); al = np.asarray(i)[..., 3] > 128; earth = tint(fill(256, 256, "77613f"), fbm(256, 256, 6, 4), "5d4b30", 1); inside = (rr < .70) | al; a = np.where(al[..., None], arr(im), earth); a = tint(a, fbm(256, 256, 5, 5) - .50, "77623f", 2.6); a = tint(a, fbm(256, 256, 8, 4) - .60, "50572f", 2.4); save("stain_gachvo", grain(a, 5), inside)
    # the same as a floor that repeats: rubble rammed into the lane
    i = Image.new("RGB", (256, 256), (104, 84, 56)); d = ImageDraw.Draw(i); P = []
    for _ in range(9000):
        x, y = rng.uniform(0, 256, 2); r = rng.uniform(5, 13)
        if all(min(abs(x-a), 256-abs(x-a))**2+min(abs(y-b), 256-abs(y-b))**2 > (.84*(r+c))**2 for a, b, c in P): P.append((x, y, r))
    for x, y, r in P:
        c = hx(rng.choice(RED)) * rng.uniform(.8, 1.05); st = rng.bit_generator.state
        for ox in (-256, 0, 256):
            for oy in (-256, 0, 256): rng.bit_generator.state = st; shard(d, x+ox, y+oy, r, c)
    a = tint(arr(i), fbm(256, 256, 4, 5) - .44, "75603f", 3.4); a = tint(a, fbm(256, 256, 7, 4) - .58, "50572f", 2.4); save("gachvo_floor", grain(a, 5))
    # a wall of broken brick and lumps of laterite in mud, never plastered; courses that wander
    i = Image.new("RGB", (256, 256), (92, 74, 50)); d = ImageDraw.Draw(i); y = 0
    while y < 256:
        h = int(rng.integers(11, 19)); h = 256-y if 256-y < 24 else h; x = 0; w0 = int(rng.integers(0, 10))
        while x < 256:
            b = int(rng.choice([12, 17, 22, 30, 38])); b = min(b, 256-x); big = rng.random() < .13; c = hx(rng.choice(["9a6c40", "8a5e38", "a87a4a"]) if big else rng.choice(RED)) * rng.uniform(.8, 1.1); P = [(x+1+rng.uniform(0, 3), y+1+rng.uniform(0, 3)), (x+b-2-rng.uniform(0, 3), y+1+rng.uniform(0, 3)), (x+b-2-rng.uniform(0, 3), y+h-2-rng.uniform(0, 2)), (x+1+rng.uniform(0, 3), y+h-2-rng.uniform(0, 2))]; d.polygon(P, fill=tuple(int(v) for v in c)); d.line([P[0], P[1]], fill=tuple(int(min(255, v*1.2)) for v in c)); d.line([P[2], P[3]], fill=tuple(int(v*.5) for v in c)); x += b
        y += h
    a = tint(arr(i), fbm(256, 256, 4, 5) - .52, "8b7452", 3.2); a = tint(a, np.clip((np.arange(256)[:, None]/256-.80)*4, 0, 1)*fbm(256, 256, 6, 4)*1.6, "3f4427", 1); save("wall_gachvo", grain(a, 6))
    # vách đất: clay and straw on a lattice of split bamboo; it has fallen off low down and shows its ribs
    yy = np.arange(256)[:, None]/256*np.ones((1, 256)); a = tint(fill(256, 256, "94794f"), fbm(256, 256, 3, 6), "7a6340", 1.1); a = tint(a, fbm(256, 256, 9, 4) - .5, "ab9168", 1.8); i = img(a); d = ImageDraw.Draw(i)
    for _ in range(420): x, y = rng.uniform(0, 256, 2); q = rng.normal(0, .8); L = rng.uniform(4, 13); d.line((x, y, x+np.cos(q)*L, y+np.sin(q)*L), fill=pick("bfa670", "b09560", "6a5436", "d0b880"))
    for _ in range(10):
        x, y = rng.uniform(0, 256), rng.uniform(0, 150)
        for _ in range(int(rng.integers(8, 20))): X, Y = x+rng.normal(0, 3), y+rng.uniform(2, 7); d.line((x, y, X, Y), fill=(74, 58, 36)); x, y = X, Y
    a = arr(i); L_ = fill(256, 256, "2c2216"); u = np.arange(256); L_[:, (u % 22) < 8] = hx("8a7448"); L_[(u % 18) < 6] = hx("9c8452"); L_[(u % 18) == 6] = hx("3c2f1c"); m = fbm(256, 256, 4, 5) + .26*np.clip(yy-.35, 0, 1); hole = m > .70; a = np.where(hole[..., None], L_, a); lip = hole & ~np.roll(hole, 3, 0); a[lip] *= .5; a = tint(a, np.clip((yy-.86)*6, 0, 1)*fbm(256, 256, 7, 4)*1.7, "4c4129", 1); save("vach_dat", grain(a, 5))
    # lime wash of the eighties, yellow once, over cement: rain marks, green foot, a slogan long gone
    a = tint(fill(256, 256, "b89a5c"), fbm(256, 256, 3, 6), "a0854c", 1.1); a = tint(a, fbm(256, 256, 8, 4) - .5, "cbb27a", 1.8); m = fbm(256, 256, 5, 5) + .12*yy; h_ = m > .69; a = np.where(h_[..., None], tint(fill(256, 256, "8d867a"), fbm(256, 256, 22, 3) - .4, "a09a8a", 1.4), a); a[h_ & ~np.roll(h_, 2, 0)] *= .6
    for _ in range(30): x = rng.integers(0, 256); L = rng.uniform(.2, .9); a = tint(a, np.exp(-((np.arange(256)-x)/rng.uniform(2, 8))**2)[None]*np.clip(1-yy/L, 0, 1)*fbm(256, 256, 12, 3), "38342a", .95)
    a = tint(a, np.clip((yy-.72)*3.6, 0, 1)*fbm(256, 256, 6, 4)*1.7, "454a2e", 1); save("wall_vang", grain(a, 5))
    # lá cọ: fans of palm leaf laid like tiles, grey with age, hairy lower edges
    i = Image.new("RGB", (256, 256), (58, 50, 38)); d = ImageDraw.Draw(i)
    for r in range(-1, 11):
        for k in range(-1, 9):
            x = k*32+(16 if r % 2 else 0)+rng.normal(0, 3); y = r*26+rng.normal(0, 2)
            for q in np.linspace(-1, 1, 17):
                c = hx(rng.choice(["7d705a", "8a7c62", "6c6250", "94866a", "5e5444", "84704c"]))*rng.uniform(.8, 1.08); L = rng.uniform(34, 44)
                for ox in (-256, 0, 256): d.line((x+ox+q*6, y, x+ox+q*21, y+L), fill=tuple(int(v) for v in c), width=2)
            for ox in (-256, 0, 256): d.line((x+ox-18, y+2, x+ox+18, y+2), fill=(44, 38, 28), width=2)
    a = tint(arr(i), fbm(256, 256, 4, 5) - .52, "4c5232", 2.2); a = tint(a, fbm(256, 256, 3, 5) - .54, "332d24", 2.2); save("la_co", grain(a, 5))
    # fibro xi măng: grey waves, black mould in the valleys, one lap across the middle
    u = np.arange(256); a = fill(256, 256, "8b8a82")*(.74+.34*np.abs(np.sin(u*pi/21.33)))[None, :, None]; a = tint(a, fbm(256, 256, 3, 6) - .42, "4a4a42", 1.9); a = tint(a, fbm(256, 256, 6, 5) - .56, "5a5f42", 2.4); a[(np.arange(256) % 128) < 3] *= .5; a[((np.arange(256) % 128) >= 3) & ((np.arange(256) % 128) < 6)] *= 1.14; save("fibro", grain(a, 5))
    # tilled soil and stubble
    v = np.arange(256)[:, None]; a = tint(fill(256, 256, "6b5237"), fbm(256, 256, 8, 5), "4c3a26", 1.2); a = a*(.72+.36*np.abs(np.sin(v*pi/64)))[..., None]; a = tint(a, fbm(256, 256, 20, 3) - .56, "8d7352", 2); save("soil_rows", grain(a, 8))
    a = tint(fill(256, 256, "7d7048"), fbm(256, 256, 4, 5), "5f5334", 1.2); a = tint(a, fbm(256, 256, 6, 4) - .54, "66703a", 2.4); i = img(a); d = ImageDraw.Draw(i)
    for r in range(16):
        for k in range(16): x, y = k*16+8+rng.normal(0, 2), r*16+8+rng.normal(0, 2); d.ellipse((x-4, y-2, x+4, y+4), fill=pick("4c4028", "56492c")); [d.line((x+e, y+2, x+e*1.7+rng.normal(0, 1), y-4), fill=pick("b8a468", "a08c54", "cbb87c")) for e in range(-3, 4)]
    save("stubble", grain(arr(i), 5))
    # ---- cards ----
    i, d = canvas(128, 64)
    for _ in range(230): a = pi/2+rng.normal(0, .5); blade(d, 64+rng.normal(0, 27), 65, a, rng.uniform(12, 50)*(1-.4*abs(a-pi/2)), rng.normal(0, .7), 1.2, pick("6f8a3e", "7c9444", "5f7836", "8c9a4c", "9a9a58", "57702f"), .74)
    cutout("grass_low", i, "6f8240")
    i, d = canvas(128, 128)                                                              # ngô: a stem, long leaves that arch, tassel, a cob
    for x, h in ((38, 112), (66, 122), (94, 106)):
        d.line((x, 128, x+2, 128-h), fill=(*rgb("7c8446"), 255), width=3)
        for q in range(9): t = .10+.085*q; s = 1 if q % 2 else -1; L = rng.uniform(24, 36); [blade(d, x+1, 128-h*t-e, pi/2-s*.95, L, s*1.1, 2.6, pick("5c7a36", "6c8a3c", "7c8c44", "54702f", "9a8f52" if q < 3 else "66843a"), .7) for e in (0,)]
        for a in (-.5, -.2, .1, .4): d.line((x+2, 128-h, x+2+np.sin(a)*10, 128-h-10), fill=(*rgb("b8a262"), 255), width=1)
        d.ellipse((x+2, 128-h*.55, x+8, 128-h*.55+14), fill=(*rgb("a8a85a"), 255)); d.line((x+6, 128-h*.55, x+9, 128-h*.55-5), fill=(*rgb("7c4a2c"), 255), width=2)
    cutout("corn", i, "647c38")
    i, d = canvas(128, 128)                                                              # sắn: thin red stems, hands of leaves in flat layers
    for x, h in ((34, 92), (64, 112), (92, 98)):
        d.line((64+(x-64)*.5, 128, x, 128-h), fill=(*rgb("8a6248"), 255), width=2)
        for q in range(9):
            t = .38+.075*q; cx, cy = 64+(x-64)*(.5+.5*t)+rng.normal(0, 12), 128-h*t-rng.uniform(0, 8); d.line((64+(x-64)*(.5+.5*t), 128-h*t+6, cx, cy), fill=(*rgb("9c5a48"), 255), width=1); c = pick("4f7038", "5d8040", "6a8a46", "46642f")
            for a in np.linspace(-2.9, .0, 6): d.line((cx, cy, cx+np.cos(a)*13, cy+np.sin(a)*6+5), fill=c, width=3)
    cutout("cassava", i, "547238")
    i, d = canvas(128, 64)                                                               # a row of greens: su hào, rau cải, a yellow flower gone to seed
    for x in (18, 46, 74, 104):
        for _ in range(12): a = rng.uniform(.35, 2.8); L = rng.uniform(14, 30); c = pick("5f8446", "739850", "4f7440", "88a45c", "9aae6a"); X, Y = x+np.cos(a)*L, 62-np.sin(a)*L; d.line((x, 63, X, Y), fill=(*rgb("a8b888"), 255), width=2); r = rng.uniform(4, 7.5); d.ellipse((X-r, Y-r*.8, X+r, Y+r*.9), fill=c)
    cutout("greens", i, "5f8046")
    i, d = canvas(256, 256)                                                              # cọ: the fan palm of the midland hills
    d.line((128, 256, 126, 96), fill=(*rgb("6c6252"), 255), width=9); [d.line((123, y, 133, y), fill=(*rgb("4c4438"), 255)) for y in range(100, 256, 6)]
    for q in range(30):
        a = rng.uniform(-.5, pi+.5) if q > 7 else rng.uniform(pi+.2, 2*pi-.2); L = rng.uniform(16, 60); cx, cy = 126+np.cos(a)*L, 92-np.sin(a)*L*.85; d.line((126, 94, cx, cy), fill=(*rgb("6a7440"), 255), width=2); old = np.sin(a) < 0; c = pick("a08a58", "8c784c", "94824e") if old else pick("56743a", "64843f", "486430", "728c48")
        for b in np.linspace(-1.5, 1.5, 17): t = a+b; R_ = 32*(1-.12*abs(b)); X, Y = cx+np.cos(t)*R_, cy-np.sin(t)*R_*.8+abs(np.cos(t))*8; d.line((cx, cy, X, Y), fill=tuple(int(v*rng.uniform(.78, 1.1)) for v in c[:3])+(255,), width=3)
    cutout("co_palm", i, "56703a")
    i, d = canvas(128, 256); d.line((64, 256, 63, 64), fill=(*rgb("8c8878"), 255), width=4); d.line((63, 78, 63, 58), fill=(*rgb("6c8440"), 255), width=5)       # cau, from far off
    for a in np.linspace(-.35, pi+.35, 15):
        P = [(63+np.cos(a)*50*t, 58-np.sin(a)*42*t+44*t*t) for t in np.linspace(0, 1, 9)]; d.line(P, fill=(*rgb("6c8440"), 255), width=2)
        for x, y in P[1:]: c = pick("4c6a34", "5c7a3c", "6c8a46"); d.line((x, y, x+np.cos(a)*6-7, y+13), fill=c, width=4); d.line((x, y, x+np.cos(a)*6+7, y+12), fill=c, width=4)
    cutout("areca_far", i, "56703a")
if __name__ == "__main__":
    plants(); ground(); houses(); poor(); print("TEXTURES viet", len(T.DONE))
    if A:
        S = Image.new("RGB", (8*200, 200*((len(T.DONE)+7)//8)), (120, 60, 120))
        for k, n in enumerate(T.DONE): i = Image.open(f"{OUT}/{n}.png").convert("RGBA"); i.thumbnail((196, 196), 0); S.paste(i, (k % 8*200, k//8*200), i)
        S.save(A[0])
