"""Chapter 4: burnt rice, the torn sheet about cats on the wall of the smith.   python art/textures_ch4.py"""
import sys; sys.argv = [sys.argv[0]]
from textures import *; import textures as T
T.DONE.clear()
a = fill(64, 64, "9a6a34"); a = tint(a, fbm(64, 64, 9, 3), "4a2a12", 1.0); a = tint(a, np.clip(fbm(64, 64, 16, 2)-.5, 0, 1)*3, "e0c48c", .9); save("crust", grain(a, 8))
i = img(tint(fill(192, 256, "cfc4a0"), fbm(256, 192, 6, 4), "8a7a58", .7) if False else tint(fill(192, 256, "cfc4a0"), fbm(192, 256, 6, 4), "8a7a58", .7)); d = ImageDraw.Draw(i); W_, H_ = i.size
F = lambda n: ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", n)
for y, t, n, c in ((14, "CẤM SĂN BẮT", 25, "#8a1c12"), (42, "GIẾT MÈO", 34, "#8a1c12"), (200, "Nuôi mèo diệt chuột", 17, "#2a2620"), (222, "bảo vệ mùa màng", 17, "#2a2620")): w = d.textlength(t, font=F(n)); d.text(((W_-w)/2, y), t, font=F(n), fill=c)
d.ellipse((66, 128, 126, 192), fill="#2a2620"); d.ellipse((76, 92, 116, 132), fill="#2a2620"); d.polygon([(78, 104), (80, 80), (94, 96)], fill="#2a2620"); d.polygon([(114, 104), (112, 80), (98, 96)], fill="#2a2620"); [d.ellipse((x-4, 106, x+4, 112), fill="#d8c040") for x in (88, 104)]; d.arc((116, 130, 152, 190), 200, 90, fill="#2a2620", width=7)
d.polygon([(W_, H_), (W_, 150), (150, 190), (128, 214), (90, 232), (96, H_)], fill="#4a4438"); d.polygon([(0, 0), (34, 0), (18, 16), (0, 30)], fill="#4a4438"); save("poster_cat", grain(arr(i), 9)); print(T.DONE)
def cavestone():                                            # limestone in a cave: blotches, cracks, chips, no direction, so it can lie on a floor and a ceiling
    a = fill(256, 256, "7b7a74"); a = tint(a, fbm(256, 256, 4, 5), "55554f", 1.3); c = np.abs(fbm(256, 256, 6, 5) - .5); a = tint(a, np.clip(.030 - c, 0, 1)*30, "2b2a28", 1.0)
    a = tint(a, np.clip(fbm(256, 256, 9, 4) - .58, 0, 1)*6, "a5a294", .8); a = tint(a, np.clip(fbm(256, 256, 22, 3) - .60, 0, 1)*6, "3c3b38", .9); save("cavestone", grain(a, 8))
cavestone()
