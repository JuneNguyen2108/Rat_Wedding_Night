"""Hide, cloth and eyes of the rats and the cat (art/beasts.py).   python art/textures_beasts.py"""
import sys; sys.argv = [sys.argv[0]]
from textures import *; import textures as T
T.DONE.clear()
def hair(n, base, light, dark, w=256, k=1.0, L=(7, 20)):                   # short strokes that lie over each other, like a pelt seen from near
    i = img(tint(fill(w, w, base), fbm(w, w, 5, 4), dark, .8)); d = ImageDraw.Draw(i); a, b, c = hx(base), hx(light), hx(dark)
    for q in range(int(5200*k)):
        x, y = rng.uniform(0, w, 2); l = rng.uniform(*L); s = 2.2*np.sin(x*.05)+1.6*np.cos(y*.06); t = rng.random(); col = a*(1-t)+(b if q % 3 else c)*t
        for ox in (-w, 0, w):
            for oy in (-w, 0, w):
                if -30 < x+ox < w+30 and -30 < y+oy < w+30: d.line((x+ox, y+oy, x+ox+s, y+oy+l), fill=tuple(int(v) for v in col), width=1)
    save(n, grain(arr(i), 6))
hair("pelt_cat", "5c5654", "a39a92", "1e1a1a"); hair("pelt_rat", "7a6a58", "b8a488", "3a2e26", k=.9, L=(5, 13))
a = fill(128, 128, "b98a7c"); a = tint(a, fbm(128, 128, 6, 4), "7c4a44", .9); a = tint(a, np.clip(fbm(128, 128, 24, 3)-.55, 0, 1)*3, "4a2826", 1); yy = np.arange(128)[:, None]*np.ones((1, 128)); a = tint(a, (np.sin(yy*.9+3*fbm(128, 128, 4, 2)) > .82)*.35, "5a302c", 1); save("hide_bare", grain(a, 7))      # skin without hair: rings, scabs
a = fill(64, 64, "5a1512"); a = tint(a, fbm(64, 64, 6, 3), "1c0404", 1.1); a = tint(a, np.clip(fbm(64, 64, 20, 2)-.6, 0, 1)*3, "b04a40", 1); save("maw", grain(a, 6))
a = fill(64, 64, "d8c890"); yy, xx = np.mgrid[:64, :64]; a = tint(a, np.clip(1-yy/64*1.6, 0, 1), "6a4a1c", .9); a = tint(a, fbm(64, 64, 9, 3)-.45, "4a3414", 1.2); save("fang", grain(a, 6))
def eye(n, iris, rim, slit, glow):
    w = 128; yy, xx = np.mgrid[:w, :w]; X, Y = (xx-63.5)/60, (yy-63.5)/60; r = np.hypot(X, Y); an = np.arctan2(Y, X); a = fill(w, w, iris); a = tint(a, .5+.5*np.sin(an*34+4*fbm(w, w, 6, 2)), rim, .45); a = tint(a, np.clip(r*1.5-.75, 0, 1), rim, 1); a = tint(a, np.exp(-((r-.42)/.10)**2), glow, .5)
    if slit: a = tint(a, (np.abs(X) < .15*np.sqrt(np.clip(1-(Y/.86)**2, 0, 1))+.01)*(np.abs(Y) < .87), "020101", 1)
    a = tint(a, np.clip((r-.90)*12, 0, 1), "0a0504", 1); a = tint(a, np.exp(-(((X+.3)/.10)**2+((Y+.34)/.14)**2)), "fffbe0", .9); save(n, a)
eye("back_eye", "f2c634", "8a5a08", True, "fff08a"); eye("eye_blind", "9aa09a", "4a4a44", False, "c8ccc0")
yy, xx = np.mgrid[:128, :128]
X = [xx*.6+np.sin(yy*.07)*3, (xx-yy)*.5]; a = tint(eval("fill(128, 128, 'c42a1a')"), .5+.5*np.sin(xx*.42), "7a120c", .4); save("robe_red", grain(tint(a, fbm(128, 128, 5, 4)-.4, "4a0c08", 1.0), 7))
def robe(n, c, dark, gold):                                                # old wedding silk: round woven signs, a worn hem
    i = img(tint(fill(256, 256, c), fbm(256, 256, 6, 4), dark, .75)); d = ImageDraw.Draw(i); g = tuple(int(v) for v in hx(gold))
    for k in range(16):
        x, y = (k % 4)*64+32+(32 if k//4 % 2 else 0), (k//4)*64+32
        for ox in (0, -256): d.ellipse((x+ox-17, y-17, x+ox+17, y+17), outline=g, width=2); d.ellipse((x+ox-11, y-11, x+ox+11, y+11), outline=g, width=1); [d.line((x+ox-7, y+e, x+ox+7, y+e), fill=g, width=2) for e in (-5, 0, 5)]; d.line((x+ox, y-9, x+ox, y+9), fill=g, width=2)
    a = arr(i); a = tint(a, fbm(256, 256, 26, 2)-.5, dark, 1.4); save(n, grain(a, 6))
robe("robe_red", "b02418", "4c0a08", "c8942c"); robe("robe_blue", "24506a", "0c1e2c", "8a9a6a"); robe("robe_green", "3c5c34", "141e10", "a88a34")
hair("pelt_white", "d8d2c6", "fbf7ee", "a49a8c", k=.8); hair("pelt_muop", "8a7c66", "c4b596", "4a3e30")       # last, so that the older hides keep their chance numbers
print(T.DONE)
