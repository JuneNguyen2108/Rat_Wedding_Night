"""Draws the maps and cross-sections of terrain_plan.py."""
import os
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.colors import LightSource, LinearSegmentedColormap
from matplotlib.lines import Line2D
from matplotlib.patches import Rectangle, Patch
import matplotlib.patheffects as pe
import terrain_plan as T

plt.rcParams.update({'font.family': 'DejaVu Sans', 'font.size': 9, 'svg.fonttype': 'none'})
HALO = [pe.withStroke(linewidth=2.6, foreground='#f7f4ea')]
C = dict(rice='#c9ae4c', terr='#b79f55', village='#b39a78', lime='#9aa19a', shale='#7f9a68', water='#3e7f8c', path='#7a2f1d', ink='#22261f')


def base(ax, x0, x1, y0, y1, dz=10):
    Z, L = T.Z, T.LAYER
    img = np.zeros(Z.shape + (3,)); h = lambda c: np.array([int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)])
    img[:] = h(C['shale'])
    k = L['lime'][..., None]; img = img * (1 - k) + h(C['lime']) * k
    img[L['ter'] & (Z < 48)] = h(C['terr'])
    ins = L['ins']; img[ins] = h('#a9b583')
    fld = ins & (T.GX > T.FIELD_X[0]); img[fld] = h(C['rice'])
    img[ins & (T.GX < -12) & (T.GY > 118) & (T.GX > -98 + .1 * (T.GY - 118)) & (T.GY < 330)] = h(C['rice'])
    nt = np.hypot(T.GX + 152, T.GY - 272) < 72; img[nt] = h(C['lime'])
    img[ins & (T.GX < -16) & (np.abs(T.GY) < 92) & (T.GX > -262)] = h(C['village'])
    g = np.hypot(T.GX - T.GRAVES[0], T.GY - T.GRAVES[1]) < 34; img[g & ins] = h('#93a06a')
    sh = LightSource(315, 40).hillshade(Z, vert_exag=1.1, dx=T.STEP, dy=T.STEP)
    img = np.clip(img * (0.45 + 0.75 * sh[..., None]), 0, 1); img[L['ds'] < 3.4] = h(C['water'])
    ax.imshow(img, extent=[T.X[0], T.X[-1], T.Y[0], T.Y[-1]], origin='lower', interpolation='bilinear')
    cs = ax.contour(T.X, T.Y, np.where(ins, np.nan, Z), levels=np.arange(10, 260, dz), colors='#2c3328', linewidths=.35, alpha=.6)
    ax.contour(T.X, T.Y, np.where(ins, np.nan, Z), levels=np.arange(50, 260, 50), colors='#2c3328', linewidths=.9, alpha=.75)
    ax.plot(*np.array(T.DITCH).T, color=C['water'], lw=1.3)
    ax.set_xlim(x0, x1); ax.set_ylim(y0, y1); ax.set_aspect('equal'); ax.set_xlabel('metres east of the bridge'); ax.set_ylabel('metres north of the bridge')


def lab(ax, x, y, s, dx=0, dy=0, size=9, w='bold', c=None, ha='center'):
    kw = dict(fontsize=size, fontweight=w, color=c or C['ink'], ha=ha, va='center', path_effects=HALO, zorder=9)
    if dx or dy:
        ax.annotate(s, (x, y), (x + dx, y + dy), arrowprops=dict(arrowstyle='-', lw=.8, color=C['ink']), **kw)
    else:
        ax.text(x, y, s, **kw)


def scale(ax, x, y, l):
    for i in range(2):
        ax.add_patch(Rectangle((x + i * l / 2, y), l / 2, l * .035, fc='#22261f' if i == 0 else '#f7f4ea', ec='#22261f', lw=.8, zorder=9))
    ax.text(x + l + l * .05, y + l * .018, f'{l} m', va='center', path_effects=HALO, fontsize=9, zorder=9)
    ax.annotate('', (x + l * .1, y + l * .5), (x + l * .1, y + l * .14), arrowprops=dict(arrowstyle='->', lw=2), zorder=9); ax.text(x + l * .1, y + l * .58, 'N', ha='center', va='center', fontweight='bold', fontsize=11, path_effects=HALO, zorder=9)


def marks(ax, s=1.0):
    ax.plot(*np.array(T.ROUTE).T, color=C['path'], lw=2.4 * s, zorder=6)
    ax.plot(*np.array(T.LANE).T, color='#d8c7a2', lw=3.2 * s, zorder=5); ax.plot(*np.array(T.LANE).T, color=C['path'], lw=1.1 * s, ls=(0, (4, 2)), zorder=6)
    ax.plot(*np.array(T.CAVE_PATH).T, color='#3a2a5e', lw=1.6 * s, ls=(0, (3, 2)), zorder=6)
    ax.plot(*np.array(T.SHRINE_PATH).T, color='#3a2a5e', lw=1.2 * s, ls=(0, (2, 2)), zorder=6)
    ax.add_patch(Rectangle((-4.6, -1.6), 9.2, 3.2, fc='#efe9d8', ec='k', lw=1, zorder=7))
    ax.scatter(*np.array(T.CROWS).T, marker='P', s=55 * s, c='#c4161c', edgecolors='w', linewidths=.7, zorder=8)
    for n, p in T.CATPITS.items(): ax.scatter(*p, marker='X', s=60 * s, c='#111', edgecolors='w', linewidths=.8, zorder=8)
    ax.scatter(*T.CAVE, marker='^', s=95 * s, c='#111', edgecolors='w', zorder=8); ax.scatter(*T.PONOR, marker='v', s=85 * s, c=C['water'], edgecolors='k', zorder=8)
    ax.scatter(66, 9, s=95 * s, c='#5e7d3a', edgecolors='k', zorder=8); ax.scatter(36, 41, marker='s', s=45 * s, c='#a33a2a', edgecolors='w', zorder=8)
    rng = np.random.default_rng(4); a = rng.uniform(0, 6.28, 34); r = np.sqrt(rng.uniform(0, 1, 34))
    ax.scatter(T.GRAVES[0] + 26 * r * np.cos(a), T.GRAVES[1] + 18 * r * np.sin(a), s=5 * s, c='#4b3f33', zorder=7)


def save(f, n):
    f.savefig(os.path.join(T.HERE, n + '.png'), dpi=110, bbox_inches='tight', facecolor='#f7f4ea'); f.savefig(os.path.join(T.HERE, n + '.svg'), dpi=110, bbox_inches='tight', facecolor='#f7f4ea'); plt.close(f)


def valley():
    f, ax = plt.subplots(figsize=(15, 13)); base(ax, -640, 840, -480, 660); marks(ax, .8)
    lab(ax, 235, 95, 'CÁNH ĐỒNG  rice field, 11 ha', size=11); lab(ax, -140, 62, 'LÀNG BỒ HÓNG\n(village: other research)', size=9)
    lab(ax, 470, 70, 'RUỘNG BẬC THANG\nterraces, 4–5 ha', size=9); lab(ax, *T.SADDLE, 'Yên ngựa\nsaddle: the only way in', 85, 75)
    lab(ax, 0, 0, 'Cầu đá ba nhịp\n(0, 0, z 0)', -55, -165); lab(ax, 66, 9, 'Cây gạo', 40, -75); lab(ax, 36, 41, 'Miếu', -20, 55, size=9)
    lab(ax, -152, 272, 'NÚI TRỌC\n96 m'); lab(ax, *T.CAVE, 'Hang đá\n(cats)', -100, 40); lab(ax, *T.PONOR, 'Hang nước: the stream\ngoes underground', 125, 55)
    lab(ax, *T.GRAVES, 'Gò mả (graves)', 60, -62); lab(ax, -50, 205, 'Ruộng\nsau làng')
    lab(ax, 26, -375, 'Khe suối, luồng\n(stream ravine, bamboo)', 105, -40); lab(ax, -430, 190, 'VÁCH ĐÁ VÔI\nlimestone wall and cones', size=11); lab(ax, 60, 590, 'LIMESTONE CONES', size=10)
    lab(ax, 330, -275, 'ĐỒI ĐẤT  shale hills: keo, mỡ, chè, guột', size=10); lab(ax, 600, 290, 'ĐỒI ĐẤT  shale hills', size=10)
    lab(ax, 760, -75, '→ 6 km\nMường Khoang', size=9)
    for a, t in ((277, 'sunset 5 Sept\n18:11, 277°'), (111, 'moon comes up\n5 Sept, 111°')):
        r = np.radians(a); ax.annotate(t, (560 * np.sin(r) + (0 if a > 180 else 0), 560 * np.cos(r)), (400 * np.sin(r), 400 * np.cos(r)), ha='center', va='center', fontsize=8.5, color='#8a4a00' if a > 180 else '#25406e', path_effects=HALO, arrowprops=dict(arrowstyle='->', color='#8a4a00' if a > 180 else '#25406e', lw=1.6), zorder=9)
    for r in (60, 250, 450):
        th = np.linspace(0, 6.29, 200); ax.plot(r * np.cos(th), r * np.sin(th), color='#f7f4ea', lw=1, ls=':'); ax.text(r * .7071, -r * .7071, f'{r} m', color='#22261f', fontsize=8, path_effects=HALO)
    scale(ax, -610, -455, 200)
    ax.legend(handles=[Line2D([], [], color=C['path'], lw=2.4, label='way in, chapter 1 (840 m)'), Line2D([], [], color='#3a2a5e', lw=1.6, ls='--', label='back paths: cave (457 m), behind the shrine'),
                       Line2D([], [], marker='P', color='#c4161c', ls='', ms=8, label='6 scarecrows (bù nhìn)'), Line2D([], [], marker='X', color='#111', ls='', ms=8, label='4 cat pits (four corners)'),
                       Line2D([], [], color=C['water'], lw=2, label='stream, ditch (mương)'), Patch(fc=C['rice'], label='rice'), Patch(fc=C['lime'], label='limestone'), Patch(fc=C['shale'], label='shale hills')], loc='lower right', framealpha=.93, fontsize=8.5)
    ax.set_title('Thung lũng Làng Bồ Hóng: proposed plan, contours every 10 m, bold every 50 m', fontsize=13, fontweight='bold', loc='left'); save(f, 'plan_valley')


def chapter1():
    f, ax = plt.subplots(figsize=(19, 9.2)); base(ax, -275, 690, -220, 225, 5); marks(ax, 1.15)
    stops = [(640, -35, 'A  Saddle: first view.\nz 37 m', -10, 75), (530, -20, 'B  Switchbacks between\nterraces, 356 m', 30, -100), (292, 18, 'C  Field banks, 341 m.\nCount the scarecrows', 0, -75), (76, 33, 'D  Along the ditch, 41 m.\nNo fish', 72, 62),
             (66, 9, 'E  Cây gạo:\nnail, red paper', 52, -52), (49, 14, 'F  Dứa gai (hides\nthe village)', 10, 98), (0, 0, 'G  Bridge 9.2 m.\nFirst sight of the village', -10, -95), (-22, 0, 'H  Cổng làng', -34, 60), (-222, 6, 'Sân đình', -5, 62), (36, 41, 'Miếu', -42, 105)]
    for x, y, s, dx, dy in stops: lab(ax, x, y, s, dx, dy, size=9.5)
    lab(ax, *T.GRAVES, 'Gò mả', 45, 8)
    for n, p in T.CATPITS.items(): lab(ax, *p, f'pit {n}', 0, -13, size=7.5, w='normal')
    for i, p in enumerate(T.CROWS, 1): lab(ax, p[0] + 11, p[1] + 4, str(i), size=9, c='#c4161c')
    scale(ax, -262, -206, 50); ax.set_title('Chapter 1, the way in: 840 m from the saddle to the gate = 8 min 45 s at 1.6 m/s without stops', fontsize=13, fontweight='bold', loc='left'); save(f, 'plan_chapter1')


def section(ax, pts, title, marks_, ylim=(-20, 215)):
    p = T.resample(pts, 1.0); s = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]; z = T.height(p[:, ::-1])
    lime = T.RGI((T.Y, T.X), T.LAYER['lime'])(p[:, ::-1]) > .5; ax.fill_between(s, z, -30, where=lime, color='#aab0a8', lw=0); ax.fill_between(s, z, -30, where=~lime, color='#a8764f', lw=0)
    ax.plot(s, z, color=C['ink'], lw=1.4)
    for (x, y), t, up in marks_:
        i = np.argmin(np.hypot(p[:, 0] - x, p[:, 1] - y)); ax.annotate(t, (s[i], z[i]), (s[i], z[i] + up), ha='center', fontsize=8.5, arrowprops=dict(arrowstyle='-', lw=.8), path_effects=HALO)
    ax.set_xlim(s[0], s[-1]); ax.set_ylim(*ylim); ax.set_aspect('equal'); ax.grid(alpha=.25); ax.set_title(title, loc='left', fontweight='bold', fontsize=11); ax.set_ylabel('m above bridge'); ax.set_xlabel('m along the section (height and length at the same scale)')
    return s, z, p


def sections():
    f, ax = plt.subplots(2, 1, figsize=(19, 9.5))
    s, z, p = section(ax[0], [(-560, 20), (-222, 6), (0, 0), (66, 9), (365, 0), (640, -35), (820, -45)], '1  West to east: cliff, village, bridge, field, terraces, saddle',
                      [((-400, 13), 'limestone cone', 45), ((-222, 6), 'sân đình', 70), ((-22, 0), 'gate', 48), ((0, 0), 'bridge', 74), ((66, 9), 'cây gạo', 46), ((215, 5), 'rice field', 34), ((480, -14), 'terraces 1.2 m steps', 60), ((640, -35), 'saddle', 40)])
    i0 = np.argmin(np.abs(p[:, 0])); eye = z[i0] + 1.6
    for alt, t, c in ((30, 'sun 16:00', '#c77a00'), (16, 'sun 17:00', '#a85400')):
        r = 330; ax[0].plot([s[i0], s[i0] - r], [eye, eye + r * np.tan(np.radians(alt))], color=c, lw=1.3, ls='--'); ax[0].text(s[i0] - r - 4, eye + r * np.tan(np.radians(alt)), t, color=c, ha='right', va='center', fontsize=8.5, path_effects=HALO)
    r = 330; ax[0].plot([s[i0], s[i0] + r], [eye, eye + r * np.tan(np.radians(17.8))], color='#25406e', lw=1.3, ls='--'); ax[0].text(s[i0] + r + 4, eye + r * np.tan(np.radians(17.8)), 'moon 5 Sept 18:00 (behind the player)', color='#25406e', va='center', fontsize=8.5, path_effects=HALO)
    section(ax[1], [(-128, -330), (-128, -104), (-140, 42), (-110, 150), (-152, 272), (-205, 385), (-206, 420), (-170, 540), (-170, 640)], '2  South to north: south wall, village, back fields, Núi Trọc, cave gully, north cones',
            [((-140, 42), 'village lane side', 40), ((-110, 150), 'back fields', 52), ((-152, 272), 'Núi Trọc', 28), ((-205, 385), 'gully, cave mouth', 78), ((-170, 540), 'limestone cone', 14)], (-20, 235))
    f.tight_layout(); save(f, 'sections')


def sight():
    f, ax = plt.subplots(figsize=(12, 5.6)); d = np.geomspace(4, 700, 200); k = 360 / (2 * np.tan(np.radians(31)))
    for n, h, c in (('cliff 160 m', 160, '#6d756d'), ('gạo tree 27 m', 27, '#5e7d3a'), ('scarecrow 1.9 m', 1.9, '#c4161c'), ('rice 0.95 m', .95, '#a78a1f'), ('field bank 0.3 m', .3, '#7a4a2a'), ('rice leaf cluster 0.08 m', .08, '#8d8d55')):
        ax.plot(d, h * k / d, color=c, lw=2); j = np.argmin(np.abs(h * k / d - 2)) if h < 25 else -1; ax.text(d[-1] * 1.03, h * k / d[-1], n, color=c, va='center', fontsize=9.5)
    ax.axhline(2, color='k', lw=1, ls=':'); ax.text(4.1, 2.15, '2 pixels: lost in the dither', fontsize=9); ax.set_xscale('log'); ax.set_yscale('log'); ax.set_ylim(.03, 400); ax.set_xlim(4, 700)
    for a, b, t in ((4, 60, 'near'), (60, 250, 'middle'), (250, 700, 'far')): ax.axvspan(a, b, alpha=.08 if t == 'near' else .16 if t == 'middle' else .26, color='#54705e', lw=0); ax.text(np.sqrt(a * b), 290, t, ha='center', va='center', fontweight='bold')
    ax.set_xticks([5, 10, 20, 60, 100, 250, 500], [5, 10, 20, 60, 100, 250, 500]); ax.set_yticks([.1, 1, 10, 100], ['0.1', '1', '10', '100']); ax.set_xlabel('distance, m'); ax.set_ylabel('height on screen, pixels of 360'); ax.set_title('What a 360-line picture can still show (field of view 62°, as in player.gd)', loc='left', fontweight='bold'); ax.grid(alpha=.25)
    f.savefig(os.path.join(T.HERE, 'sight.png'), dpi=105, bbox_inches='tight', facecolor='#f7f4ea'); plt.close(f)


def main():
    valley(); chapter1(); sections(); sight()


if __name__ == '__main__':
    main()
