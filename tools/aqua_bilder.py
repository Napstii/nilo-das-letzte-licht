"""Texturen fuers Aquarialand: Lichtkringel (kaust.png, kachelbar) und das Rueckwandposter (poster_aqua.png).  python3 tools/aqua_bilder.py"""
import os, math
import numpy as np, scipy.ndimage as ni
from PIL import Image
O = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "textures")
def kaust(n=512, m=2048):
    """Wellen als Summe ganzer Schwingungen, Lichtstrahlen daran gebrochen und am Boden aufgesammelt: ergibt echte, kachelbare Lichtkringel"""
    r = np.random.default_rng(5); u = np.arange(m) / m; X, Y = np.meshgrid(u, u); gx = np.zeros((m, m)); gy = np.zeros((m, m))
    for _ in range(46):
        kx, ky = r.integers(-6, 7, 2); k = math.hypot(kx, ky)
        if k < 1.5 or k > 6.6: continue
        a = r.normal() / k ** 1.15; p = math.tau * (kx * X + ky * Y) + r.random() * math.tau; gx -= a * kx * np.sin(p); gy -= a * ky * np.sin(p)
    s = .040 / np.sqrt((gx ** 2 + gy ** 2).mean()); x = (X + gx * s) % 1; y = (Y + gy * s) % 1
    h = np.histogram2d(y.ravel(), x.ravel(), bins=n, range=((0, 1), (0, 1)))[0]; h = ni.gaussian_filter(h, 1.1, mode="wrap"); h /= h.mean(); h = np.clip((h - .55) / 3.6, 0, 1) ** .8
    Image.fromarray((h * 255).astype(np.uint8)).save(os.path.join(O, "kaust.png"))
if __name__ == "__main__": kaust()
def poster(W=3072, H=720):
    """Aquarium-Rueckwand aus dem Zubehoerladen: gemaltes Riff mit Sonnenstrahlen, ausgeblichen, mit Druckraster und Knickfalten"""
    from PIL import ImageDraw
    r = np.random.default_rng(11); S = 2; w, h = W * S // 2, H * S // 2; y = np.linspace(0, 1, h)[:, None]; x = np.linspace(0, 1, w)[None]
    k = lambda a, b, t: np.array(a) * (1 - t[..., None]) + np.array(b) * t[..., None]
    im = k((96, 206, 226), (10, 62, 120), np.clip(y ** .8 + 0 * x, 0, 1)); sx = (x - .62) / (y + .25); st = .5 + .5 * np.sin(sx * 26 + 2 * np.sin(sx * 9)); im += (st ** 3 * np.exp(-((x - .62) * 2.2) ** 2) * (1 - y) ** 1.3 * 60)[..., None] * np.array((1., 1., .8))
    im = Image.fromarray(np.clip(im, 0, 255).astype(np.uint8)); fa = [((38, 118, 160), (30, 104, 150)), ((24, 88, 138), (60, 110, 160)), ((16, 60, 104), (150, 70, 110))]
    def zweig(d, x, y, a, l, br, c):
        if br < 1.2 or l < 3: return
        ex, ey = x + math.cos(a) * l, y - math.sin(a) * l; d.line((x, y, ex, ey), fill=c, width=max(1, int(br))); d.ellipse((ex - br / 2, ey - br / 2, ex + br / 2, ey + br / 2), fill=c)
        for s in (-1, 1): zweig(d, ex, ey, a + s * r.uniform(.25, .6), l * r.uniform(.72, .88), br * .74, c)
    for e, (c0, c1) in enumerate(fa):
        d = ImageDraw.Draw(im); base = h * (.62 + .10 * e); xs = np.arange(0, w + 8, 8); ys = base - h * (.13 - .02 * e) * (np.sin(xs / w * (17 + e * 9) + e * 3) * .5 + np.sin(xs / w * (41 + 7 * e) + e) * .35 + np.sin(xs / w * 97 + e * 5) * .15) - (0 if e else h * .06); d.polygon([(0, h)] + list(zip(xs.tolist(), ys.tolist())) + [(w, h)], fill=c0)
        for _ in range(26 + 8 * e):
            px = r.random() * w; py = float(np.interp(px, xs, ys)) + 6; t = r.integers(0, 4); mis = lambda a, b, q: tuple(int(a[i] * (1 - q) + b[i] * q) for i in range(3)); kc = mis(c0, [(232, 104, 118), (244, 168, 72), (150, 92, 190), (120, 190, 120), (238, 214, 150)][r.integers(0, 5)], .28 + .30 * e)
            if t == 0: zweig(d, px, py, math.pi / 2, h * .055 * (1 + .3 * e), 15 + 5 * e, kc)
            elif t == 1:
                q = h * r.uniform(.03, .07) * (1 + .2 * e); d.pieslice((px - q, py - q, px + q, py + q), 180, 360, fill=kc)
                for i in range(5): d.arc((px - q * (.9 - i * .18), py - q * .95, px + q * (.9 - i * .18), py + q), 180, 360, fill=mis(kc, (20, 40, 80), .35), width=3)
            elif t == 2:
                for i in range(5): hh = h * r.uniform(.10, .26); pts = [(px + i * 9 + math.sin(j * .9 + i) * 9 * (j / 9), py - hh * j / 9) for j in range(10)]; d.line(pts, fill=mis(c0, (50, 150, 90), .5), width=9, joint="curve")
            else:
                for i in range(6): a = math.pi * (.15 + .14 * i); q = h * .05; d.line((px, py, px + math.cos(a) * q, py - math.sin(a) * q * 1.6), fill=kc, width=13); d.ellipse((px + math.cos(a) * q - 9, py - math.sin(a) * q * 1.6 - 9, px + math.cos(a) * q + 9, py - math.sin(a) * q * 1.6 + 9), fill=mis(kc, (255, 240, 200), .3))
    d = ImageDraw.Draw(im)
    for _ in range(9):
        cx, cy = r.random() * w, h * r.uniform(.16, .5); c = [(246, 190, 70), (240, 120, 90), (250, 232, 190)][r.integers(0, 3)]; m = r.choice([-1, 1])
        for _ in range(r.integers(3, 8)): fx, fy, q = cx + r.normal() * 70, cy + r.normal() * 34, r.uniform(9, 16); d.ellipse((fx - q * 1.5, fy - q * .7, fx + q * 1.5, fy + q * .7), fill=c); d.polygon([(fx - m * q * 1.2, fy), (fx - m * q * 2.3, fy - q * .8), (fx - m * q * 2.3, fy + q * .8)], fill=c); d.ellipse((fx + m * q * .8 - 2, fy - 4, fx + m * q * .8 + 2, fy), fill=(20, 30, 50))
    a = ni.gaussian_filter(np.asarray(im.resize((W, H), Image.LANCZOS)).astype(float), (1.1, 1.1, 0)); Y, X = np.mgrid[0:H, 0:W]; g = .5 + .25 * (np.sin(X * 1.05 + Y * 1.05) + np.sin(X * 1.05 - Y * 1.05)); a *= (.955 + .09 * g)[..., None]
    for fx in (W // 4, W // 2, 3 * W // 4): a *= (1 - .16 * np.exp(-((X - fx) / 2.4) ** 2) + .10 * np.exp(-((X - fx - 6) / 3.) ** 2))[..., None]
    a *= (1 - .14 * np.exp(-((Y - H // 2) / 2.4) ** 2))[..., None]; a = a * .84 + np.array((34, 38, 40)) * .9; Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(os.path.join(O, "poster_aqua.png"))
if __name__ == "__main__": poster()
