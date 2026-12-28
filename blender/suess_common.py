"""Gelaende vom Suessen Paradies: eine Rechenvorschrift fuer Blender (Mesh), Kuestenkarte, Bodenarten und die gemalte Karte.
Koordinaten wie im Spiel: x nach Osten, z nach Sueden. Hoehen in Metern, Meer und Schokofluss liegen bei 0."""
import math, os
import numpy as np
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
X0, X1, Z0, Z1 = -128., 128., -136., 120.           # Weltausschnitt 256 x 256 m
RIVER = [(-62, -40), (-50, -26), (-36, -16), (-18, -10), (0, -5), (20, -8), (40, -12), (60, -8), (82, 4), (104, 12), (134, 16)]
RW = 5.2                                            # halbe Flussbreite
LAND = [(0, -14, 70), (0, 62, 40), (-74, 32, 33), (76, 42, 33), (-80, -64, 38), (80, -54, 33), (0, -84, 42)]
ISLES = [(-102, 98, 9, 3.4), (104, 98, 8, 5.0), (44, -120, 8, 6.0), (-118, -8, 7, 4.6)]    # kleine Eilande: x, z, Radius, Hoehe
TORTE = (0, -78); TORTE_Y = 5.0; VULKAN = (-80, -64); DORF = (0, 38); GELEE = (76, 42); WERK = (80, -54); WALD = (-74, 32)
VTER = [(31, 9.5), (22.5, 15.5), (14, 21.5)]                        # Schokoberg: Radius, Hoehe der Stufen
GTER = [((74, 44), 24, 6.2), ((80, 40), 14.5, 10.4), ((84, 36), 7.5, 15.0)]
PATHS = [[(0, 96), (2, 80), (-3, 66), (0, 52), (0, 38), (3, 20), (0, 5), (0, -14), (-2, -34), (0, -44)], [(0, 38), (-20, 40), (-40, 34), (-62, 36), (-76, 30)], [(0, 40), (22, 46), (40, 40), (52, 42)],
         [(0, -14), (-22, -30), (-44, -46), (-52, -56)], [(0, -16), (24, -30), (46, -42), (60, -50), (76, -54)], [(-62, 36), (-66, 10), (-56, -4)], [(52, 34), (56, 16), (52, 4)]]
def st(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def _grid(seed, n=64): return np.random.default_rng(seed).random((n, n))
_G = [_grid(i) for i in range(6)]
def vn(x, z, s, k=0):
    """weiches Wertrauschen 0..1"""
    g = _G[k]; n = g.shape[0]; u, v = x / s + 7.3 * k, z / s + 3.1 * k; i, j = np.floor(u).astype(int), np.floor(v).astype(int); f, h = u - i, v - j; f = f * f * (3 - 2 * f); h = h * h * (3 - 2 * h)
    a = lambda p, q: g[(i + p) % n, (j + q) % n]
    return (a(0, 0) * (1 - f) + a(1, 0) * f) * (1 - h) + (a(0, 1) * (1 - f) + a(1, 1) * f) * h
def seg_dist(x, z, pts):
    d = np.full(np.shape(x), 1e9)
    for (ax, az), (bx, bz) in zip(pts, pts[1:]):
        t = np.clip(((x - ax) * (bx - ax) + (z - az) * (bz - az)) / ((bx - ax) ** 2 + (bz - az) ** 2), 0, 1); d = np.minimum(d, np.hypot(x - ax - t * (bx - ax), z - az - t * (bz - az)))
    return d
def coast(x, z):
    """< 0 = Land"""
    d = np.full(np.shape(x), 1e9); k = 16.
    for cx, cz, r in LAND:
        e = np.hypot(x - cx, z - cz) - r; h = np.clip(.5 + .5 * (e - d) / k, 0, 1); d = np.where(d > 1e8, e, e * (1 - h) + d * h - k * h * (1 - h))
    d = d + (vn(x, z, 15, 1) - .5) * 9 + (vn(x, z, 5.5, 2) - .5) * 2.4
    for cx, cz, r, _ in ISLES: d = np.minimum(d, np.hypot(x - cx, z - cz) - r + (vn(x, z, 4, 3) - .5) * 2.2)
    return d
def river(x, z): return seg_dist(x + (vn(x, z, 13, 4) - .5) * 5, z + (vn(x, z, 13, 5) - .5) * 5, RIVER) - RW + (vn(x, z, 4, 2) - .5) * 1.2
def beach(x, z): return st(66, 82, z) * (1 - st(48, 62, np.abs(x)))
def ring(x, z, c, r, k=1): return np.hypot(x - c[0], z - c[1]) - r + (vn(x, z, 7, k) - .5) * 3.2
RIM, FOOT = -.35, .45                                                # Oberkante und Fuss einer Klippe, Abstand quer zur Kante
def fields(x, z):
    """Kanten: (Abstandsfeld, Hoehe unten, Hoehe oben). Entlang dieser Linien liegen spaeter Eckpunkte"""
    return [river(x, z) * -1] + [ring(x, z, VULKAN, r, k) for k, (r, _) in enumerate(VTER)] + [ring(x, z, c, r, k + 2) for k, (c, r, _) in enumerate(GTER)]
def height(x, z):
    x, z = np.asarray(x, float), np.asarray(z, float); c = coast(x, z); b = beach(x, z)
    h = 3.0 + (vn(x, z, 26, 0) - .5) * 1.5 + (vn(x, z, 9, 3) - .5) * .35
    flat = lambda q, r0, r1, y, h: h + (y - h) * (1 - st(r0, r1, np.hypot(x - q[0], z - q[1])))
    h += 3.4 * np.exp(-((x + 80) ** 2 + (z - 40) ** 2) / 260) + 2.2 * np.exp(-((x + 60) ** 2 + (z - 20) ** 2) / 120) + 1.6 * np.exp(-((x - 34) ** 2 + (z - 18) ** 2) / 200) + 1.8 * np.exp(-((x + 30) ** 2 + (z - 14) ** 2) / 160)
    h = flat(DORF, 17, 27, 3.2, h); h = flat(TORTE, 34, 46, TORTE_Y, h); h = flat(WERK, 20, 30, 4.2, h); h = flat(VULKAN, 34, 46, 4.0, h); h = flat(GELEE, 26, 36, 3.4, h)
    for cx, cz, r, y in ISLES: h = flat((cx, cz), r + 3, r + 8, y, h)
    for k, (r, y) in enumerate(VTER): e = ring(x, z, VULKAN, r, k); h = np.where(e < FOOT, np.maximum(h, h + (y + (vn(x, z, 6, 1) - .5) * .4 - h) * (1 - np.clip((e - RIM) / (FOOT - RIM), 0, 1))), h)
    cr = np.hypot(x - VULKAN[0], z - VULKAN[1]); h = np.where(cr < 8.2, h - 5.0 * (1 - st(6.6, 8.2, cr)), h)                       # Krater
    for k, (q, r, y) in enumerate(GTER): e = ring(x, z, q, r, k + 2); h = np.where(e < FOOT, np.maximum(h, h + (y - h) * (1 - np.clip((e - RIM) / (FOOT - RIM), 0, 1))), h)
    d = river(x, z); bank = 1.5 + 1.2 * vn(x, z, 11, 2); near = 1 - st(1.5, 11, d); h = h + (np.minimum(h, bank) - h) * near * .8; h = np.where(d < 1, h + (-1.6 - h) * (1 - np.clip((d - .1) / .8, 0, 1)), h)
    edge = np.clip((c + .9) / .8, 0, 1); cliff = h + (-2.4 - h) * edge - np.clip(c, 0, 9) * .25
    sandy = np.minimum(h, .12 - c * .115 + (vn(x, z, 8, 4) - .5) * .35 * np.clip(-c / 6, 0, 1)); sandy = np.where(c > 0, .12 - c * .30, sandy)
    return cliff + (sandy - cliff) * b
def masks(x, z):
    """Sand (brauner Zucker), Weg (Keks), Schokolade"""
    c = coast(x, z); b = beach(x, z); n = vn(x, z, 5, 3)
    sand = st(.35, .65, b + (n - .5) * .5) * st(-24, -17, c + (n - .5) * 6)
    for cx, cz, r, _ in ISLES[:1]: sand = np.maximum(sand, 1 - st(r - 3.5, r - 2, np.hypot(x - cx, z - cz)))
    d = np.min([seg_dist(x, z, p) for p in PATHS], 0); path = 1 - st(1.15, 1.9, d + (n - .5) * 1.1); path = np.maximum(path, 1 - st(12.5, 14, np.hypot(x - DORF[0], z - DORF[1]) + (n - .5) * 2)); path = path * (river(x, z) > .6)
    v = np.hypot(x - VULKAN[0], z - VULKAN[1]); sch = 1 - st(33, 38, v + (n - .5) * 6); sch = np.maximum(sch, 1 - st(.8, 2.4, river(x, z) + (n - .5) * 1.6))
    return sand * (1 - sch), path, sch
