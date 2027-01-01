"""Plan of the valley of Làng Bồ Hóng, drawn to scale from one height function.
x = east, y = north, z = up, metres; origin = middle of the stone bridge, z 0 = bridge deck.
Run: python terrain_plan.py   -> plan_valley.png/.svg, plan_chapter1.png/.svg, sections.png/.svg, sight.png
height(x, y) can be reused as it is by a Blender script (numpy + scipy only)."""
import os
import numpy as np
from scipy import ndimage as nd
from scipy.interpolate import RegularGridInterpolator as RGI

HERE = os.path.dirname(os.path.abspath(__file__))
STEP = 2.0
X = np.arange(-720, 1000 + STEP, STEP); Y = np.arange(-640, 760 + STEP, STEP)
GX, GY = np.meshgrid(X, Y)

FLOOR = [(-292, -70), (-300, 60), (-262, 150), (-252, 262), (-236, 345), (-222, 398), (-150, 402), (-55, 424), (15, 425), (60, 330), (95, 235),
         (200, 205), (330, 170), (372, 60), (372, -80), (320, -170), (200, -215), (90, -200), (45, -245), (-10, -245), (-40, -150), (-150, -125), (-240, -115)]
STREAM = [(30, -420), (22, -330), (15, -240), (-6, -130), (5, -55), (0, 0), (-4, 60), (10, 140), (-8, 230), (-16, 330), (-22, 428)]
SADDLE = (640, -35)
ROUTE = [(640, -35), (600, -48), (562, -66), (530, -20), (496, 12), (458, -28), (424, -44), (392, -8), (365, 0), (292, 0), (292, 35), (188, 35), (188, 56),
         (80, 56), (76, 50), (76, 16), (66, 9), (50, 2), (34, -1), (18, 0), (4.6, 0), (-4.6, 0), (-22, 0)]
LANE = [(-22, 0), (-70, 3), (-130, -2), (-185, 4), (-222, 6)]
DITCH = [(22, -235), (48, -190), (66, -110), (70, -40), (71, 10), (71, 60), (66, 130), (40, 215), (0, 250)]
SHRINE_PATH = [(50, 2), (49, 16), (44, 30), (36, 41)]
CAVE_PATH = [(-140, 42), (-105, 95), (-62, 150), (-66, 235), (-80, 320), (-120, 372), (-204, 394)]
CATPITS = {'Đông': (60, 15), 'Bắc': (-138, 118), 'Tây': (-268, 22), 'Nam': (-128, -104)}
CROWS = [(92, -132), (130, 53), (212, -165), (214, 168), (345, -96), (348, 112)]
# limestone cones: x, y, height above bridge, base radius
CONES = [(-152, 272, 96, 74), (-395, 28, 128, 118), (-470, 205, 240, 195), (-345, 118, 82, 62), (-330, 372, 168, 140), (-160, 520, 214, 175), (20, 535, 178, 130), (-372, -88, 96, 80), (-480, -205, 214, 180),
         (215, 480, 196, 185), (-585, 120, 236, 200), (-560, -270, 214, 190), (-590, 430, 228, 200), (-330, 610, 224, 180), (130, 680, 220, 170), (400, 560, 190, 180)]
CAVE = (-212, 398)
PONOR = (-22, 428)
GRAVES = (262, -176)
FIELD_X = (74, 365)


def _inside(poly):
    from matplotlib.path import Path
    return Path(poly).contains_points(np.c_[GX.ravel(), GY.ravel()]).reshape(GX.shape)


def _line_dist(line, step=2.0):
    """distance to a polyline and position along it"""
    p = resample(line, step)
    m = np.ones(GX.shape, bool)
    ix = np.clip(((p[:, 0] - X[0]) / STEP).round().astype(int), 0, len(X) - 1)
    iy = np.clip(((p[:, 1] - Y[0]) / STEP).round().astype(int), 0, len(Y) - 1)
    m[iy, ix] = False
    return nd.distance_transform_edt(m) * STEP


def resample(line, step):
    p = np.array(line, float); d = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]
    s = np.arange(0, d[-1] + step, step).clip(0, d[-1])
    return np.c_[np.interp(s, d, p[:, 0]), np.interp(s, d, p[:, 1])]


def length(line):
    return float(np.hypot(*np.diff(np.array(line, float), axis=0).T).sum())


def _noise(sig, seed):
    n = nd.gaussian_filter(np.random.default_rng(seed).normal(size=GX.shape), sig / STEP)
    return n / n.std()


def smooth(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def build():
    ins = _inside(FLOOR)
    out = nd.distance_transform_edt(~ins) * STEP
    # valley floor
    village = 0.3 + 3.2 * np.clip((-15 - GX) / 245, 0, 1.2) - 0.004 * np.clip(GY - 60, 0, 400)
    f = np.clip((GX - FIELD_X[0]) / (FIELD_X[1] - FIELD_X[0]), 0, 1)
    fields = -1.7 + np.round(3.4 * f / 0.3) * 0.3                     # paddies in 0.3 m steps
    floor = np.where(GX < 0, village, np.where(GX > FIELD_X[0], fields, -1.7))
    floor = np.where((GX > 0) & (GX <= FIELD_X[0]), -1.7 + 2.7 * np.exp(-((GX - 33) / 13) ** 2) * np.exp(-((GY - 8) / 60) ** 2) + 1.7 * np.exp(-((GX - 6) / 9) ** 2) * np.exp(-(GY / 14) ** 2), floor)
    floor += 5.5 * np.exp(-(((GX - GRAVES[0]) / 34) ** 2 + ((GY - GRAVES[1]) / 24) ** 2))        # gò mả
    # east and south: rounded shale hills; west and north: limestone
    lime = np.clip(smooth(120, -40, GX - 0.55 * np.clip(GY - 100, 0, 400)) , 0, 1)
    lime = np.where(GY < -140, lime * smooth(-60, -170, GX), lime)
    sad = np.exp(-((GY - SADDLE[1]) / 105) ** 2)
    top = 158 - 98 * sad + 12 * _noise(70, 3)
    hill = top * (1 - np.exp(-(out / (235 + 95 * sad)) ** 1.25 * 1.25))
    n = _noise(8, 5) * 5 + _noise(24, 6) * 9
    cones = np.zeros(GX.shape) - 50
    for cx, cy, h, r in CONES:
        d = np.hypot(GX - cx, GY - cy) + n
        t = np.clip(1 - d / r, 0, 1)
        cones = np.maximum(cones, h * t ** 0.62 * (d < r))
    wall = 9 * smooth(0, 16, out) + (62 + 14 * _noise(60, 8)) * smooth(14, 40, out + n * .8)      # scree, then the wall
    rock = np.maximum(wall, cones)
    rock = np.where(ins, floor, rock)
    z = np.where(ins, floor, floor * np.exp(-out / 25) + lime * rock + (1 - lime) * hill)
    nt = CONES[0]                                                        # Núi Trọc stands free
    dnt = np.hypot(GX - nt[0], GY - nt[1])
    z = np.where(dnt < nt[3], np.maximum(z, nt[2] * np.clip(1 - (dnt + n * .6) / nt[3], 0, 1) ** 0.7), z)
    # terraces on the east slope
    ter = (GX > 365) & (GX < 585) & (np.abs(GY + 15) < 150)
    z = np.where(ter & ~ins, np.round(z / 1.2) * 1.2, z)
    # stream and ditch
    ds = _line_dist(STREAM); bed = -3.5 - 0.0055 * GY
    cut = bed + 0.3 + np.clip(ds - 3.2, 0, None) * np.where(np.abs(GY) < 20, 1.5, 0.75)
    z = np.where(GY < 426, np.minimum(z, cut), z)                       # the stream valley ends at the cliff of the sink cave
    z = np.where(ds < 3.2, bed, z)
    dd = _line_dist(DITCH)
    z = np.where((dd < 1.4) & (GX > 8), np.minimum(z, -2.6), z)
    # both ends of the bridge: earth ramps up to the deck (z 0)
    ap = np.exp(-(np.clip(np.abs(GX) - 5, 0, None) / 14) ** 2) * np.exp(-(np.clip(np.abs(GY) - 4, 0, None) / 6) ** 2) * (np.abs(GX) > 4.5)
    z = z * (1 - ap) + np.maximum(z, 0) * ap
    dc = np.hypot(GX - PONOR[0], GY - PONOR[1]); z = np.where(dc < 14, np.minimum(z, -8 + dc * .35), z)
    return z, dict(ins=ins, out=out, lime=lime, ds=ds, ter=ter)


Z, LAYER = build()
height = RGI((Y, X), Z, bounds_error=False, fill_value=0)


def z_at(x, y):
    return float(height((y, x)))


def report():
    print('tổng / total route m:', round(length(ROUTE)), 'lane', round(length(LANE)), 'cave path', round(length(CAVE_PATH)))
    names = [('saddle to foot of slope', 0, 8), ('field banks', 8, 13), ('along the ditch', 13, 15), ('gạo tree, slope, dứa gai', 15, 20), ('bridge', 20, 21), ('to the gate', 21, 22)]
    for n, a, b in names:
        l = length(ROUTE[a:b + 1]); print(f'  {n:28} {l:6.0f} m  {l / 1.6:5.0f} s at 1.6 m/s  z {z_at(*ROUTE[a]):.1f} -> {z_at(*ROUTE[b]):.1f}')
    fld = LAYER['ins'] & (GX > 74) & (np.hypot(GX - GRAVES[0], GY - GRAVES[1]) > 36)
    print('field ha', round(fld.sum() * STEP ** 2 / 1e4, 1), 'mẫu Bắc Bộ', round(fld.sum() * STEP ** 2 / 3600, 1))
    fz = LAYER['ins'] & (GX < -12) & (GY > 120); print('north paddies ha', round(fz.sum() * STEP ** 2 / 1e4, 1))
    ter = LAYER['ter'] & ~LAYER['ins'] & (Z < 48); print('terraces ha', round(ter.sum() * STEP ** 2 / 1e4, 1), 'steps', len(np.unique(Z[ter].round(1))))
    print('floor ha', round(LAYER['ins'].sum() * STEP ** 2 / 1e4, 1))
    for n, (ox, oy) in dict(bridge=(0, 0), field=(292, 18), dinh=(-222, 6), saddle=(640, -35)).items():
        z0 = z_at(ox, oy) + 1.6; r = np.arange(6, 1300, 3.); row = []
        for a in range(0, 360, 15):
            t = np.radians(a); xs = ox + r * np.sin(t); ys = oy + r * np.cos(t); v = height(np.c_[ys, xs]); ok = (xs > X[0]) & (xs < X[-1]) & (ys > Y[0]) & (ys < Y[-1])
            row.append(round(float(np.degrees(np.arctan((v[ok] - z0) / r[ok])).max())))
        print('skyline angle every 15 deg from north', n, row)


if __name__ == '__main__':
    report()
    import terrain_plan_draw
    terrain_plan_draw.main()
