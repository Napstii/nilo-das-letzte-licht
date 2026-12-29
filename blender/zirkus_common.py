"""Gelaende von Zirkus Absurdio: Rechenvorschrift fuer Blender (Mesh), Kuestenkarte, Bodenarten und die gemalte Karte.
Koordinaten wie im Spiel: x nach Osten, z nach Sueden. Hoehen in Metern, das Meer liegt bei 0. In der Mitte steht das grosse Zelt auf einem Podest."""
import os
import numpy as np
from suess_common import vn, st, seg_dist
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
X0, X1, Z0, Z1 = -128., 128., -136., 120.
KANAL = [(60, -146), (66, -112), (72, -86), (76, -66), (88, -48), (112, -36), (146, -32)]; KW = 6.4
LAND = [(0, 56, 46), (0, -16, 54), (-80, 24, 37), (80, 24, 36), (-72, -62, 41), (58, -62, 34), (100, -84, 25), (0, -94, 38), (44, 24, 17), (-42, 22, 17)]
ISLES = [(-108, 86, 8, 3.6), (110, 86, 8, 5.0), (-30, -146 + 12, 0.1, 0)][:2]
ZELT = (0, -18); RAD = (-82, 26); SPIEGEL = (80, 24); WAGEN = (0, -94); PLATZ = (0, 50); KARTEN = (-72, -62)
# Podeste: Mitte, Radius, Hoehe
PLAT = [((0, -18), 33, 8.0), ((-72, -62), 27, 7.0), ((-75, -66), 18.5, 12.0), ((-78, -69), 10.5, 17.0), ((52, -58), 12.5, 9.0), ((98, -82), 13.5, 15.0), ((80, 24), 24, 5.6), ((-82, 26), 21, 4.6)]
# Rampen: von (x, z, y) nach (x, z, y), halbe Breite
RAMP = [((0, 30, 3.2), (0, 12, 8.0), 3.4), ((0, -66, 4.0), (0, -48, 8.0), 2.8), ((-40, -38, 3.4), (-55, -49.5, 7.0), 2.6), ((49, 28, 3.2), (60, 26.6, 5.6), 2.8), ((-55, 30, 3.2), (-64, 28.6, 4.6), 3.0)]
PATHS = [[(0, 98), (0, 84), (0, 66), (0, 50), (0, 34), (0, 12), (0, 4)], [(0, 46), (-22, 42), (-42, 33), (-58, 29.5), (-72, 28)], [(0, 46), (24, 40), (42, 30), (54, 27.4), (66, 26)],
         [(-22, 42), (-34, 20), (-40, -6), (-40, -38), (-55, -49.5), (-62, -54)], [(24, 40), (38, 18), (42, -8), (40, -34), (36, -44)], [(-40, -38), (-30, -62), (-14, -78), (0, -80), (16, -78), (30, -62), (40, -34)], [(0, -80), (0, -66), (0, -48), (0, -42)], [(0, -80), (0, -96)]]
RIM, FOOT = -.30, .34
def coast(x, z):
    """< 0 = Land"""
    d = np.full(np.shape(x), 1e9); k = 15.
    for cx, cz, r in LAND:
        e = np.hypot(x - cx, z - cz) - r; h = np.clip(.5 + .5 * (e - d) / k, 0, 1); d = np.where(d > 1e8, e, e * (1 - h) + d * h - k * h * (1 - h))
    d = d + (vn(x + 40, z - 11, 17, 1) - .5) * 7
    for cx, cz, r, _ in ISLES: d = np.minimum(d, np.hypot(x - cx, z - cz) - r + (vn(x, z, 4, 3) - .5) * 1.2)
    return d
def kanal(x, z): return seg_dist(x + (vn(x, z, 15, 4) - .5) * 5, z + (vn(x, z, 15, 5) - .5) * 5, KANAL) - KW
def beach(x, z): return st(68, 83, z) * (1 - st(46, 60, np.abs(x)))
def ring(x, z, c, r, k=1): return np.hypot(x - c[0], z - c[1]) - r + (vn(x, z, 10, k % 6) - .5) * 1.5
def rampe(x, z):
    """(Naehe 0..1, Hoehe) der staerksten Rampe"""
    w, y = np.zeros(np.shape(x)), np.zeros(np.shape(x))
    for (ax, az, ay), (bx, bz, by), hb in RAMP:
        dx, dz = bx - ax, bz - az; L = np.hypot(dx, dz); t = ((x - ax) * dx + (z - az) * dz) / L / L; q = np.abs((x - ax) * dz - (z - az) * dx) / L
        k = (1 - st(hb, hb + .55, q)) * st(-.14, 0, t) * (1 - st(1., 1.12, t)); y = np.where(k > w, ay + (by - ay) * st(0, 1, t) * .35 + (by - ay) * np.clip(t, 0, 1) * .65, y); w = np.maximum(w, k)
    return w, y
def height(x, z):
    x, z = np.asarray(x, float), np.asarray(z, float); c = coast(x, z); b = beach(x, z)
    h = 3.3 + (vn(x, z, 28, 0) - .5) * 1.3 + (vn(x, z, 10, 3) - .5) * .3
    flat = lambda q, r0, r1, y, h: h + (y - h) * (1 - st(r0, r1, np.hypot(x - q[0], z - q[1])))
    h += 1.8 * np.exp(-((x + 46) ** 2 + (z - 8) ** 2) / 110) + 1.5 * np.exp(-((x - 46) ** 2 + (z + 14) ** 2) / 120) + 1.4 * np.exp(-((x + 24) ** 2 + (z + 104) ** 2) / 90)
    h = flat(PLATZ, 23, 33, 3.2, h); h = flat(WAGEN, 24, 33, 4.0, h); h = flat(RAD, 24, 31, 3.2, h); h = flat(SPIEGEL, 27, 34, 3.2, h); h = flat((52, -58), 15, 22, 3.6, h); h = flat((98, -82), 15, 22, 3.6, h)
    for cx, cz, r, y in ISLES: h = flat((cx, cz), r + 3, r + 8, y, h)
    for k, (q, r, y) in enumerate(PLAT): e = ring(x, z, q, r, k); h = np.where(e < FOOT, np.maximum(h, h + (y - h) * (1 - np.clip((e - RIM) / (FOOT - RIM), 0, 1))), h)
    w, y = rampe(x, z); h = h + (y - h) * w
    d = kanal(x, z); h = np.where(d < 1, h + (-2.0 - h) * (1 - np.clip((d - .1) / .7, 0, 1)), h)
    edge = np.clip((c + .9) / .75, 0, 1); cliff = h + (-2.4 - h) * edge - np.clip(c, 0, 9) * .25
    sandy = np.minimum(h, .12 - c * .115 + (vn(x, z, 8, 4) - .5) * .35 * np.clip(-c / 6, 0, 1)); sandy = np.where(c > 0, .12 - c * .30, sandy)
    return cliff + (sandy - cliff) * b
def masks(x, z):
    """Konfettisand, Saegemehlweg, roter Teppich"""
    c = coast(x, z); b = beach(x, z); n = vn(x, z, 5, 3)
    sand = st(.35, .65, b + (n - .5) * .5) * st(-24, -17, c + (n - .5) * 6)
    for cx, cz, r, _ in ISLES[:1]: sand = np.maximum(sand, 1 - st(r - 3.5, r - 2, np.hypot(x - cx, z - cz)))
    d = np.min([seg_dist(x, z, p) for p in PATHS], 0); path = 1 - st(1.5, 2.3, d + (n - .5) * .9); path = np.maximum(path, 1 - st(15.5, 17, np.hypot(x - PLATZ[0], z - PLATZ[1]) + (n - .5) * 1.6)); path = np.maximum(path, 1 - st(9.0, 10.5, np.hypot((x - WAGEN[0]) * .62, z - WAGEN[1]) + (n - .5) * 2))
    path = np.maximum(path, 1 - st(23.4, 24.4, np.hypot(x - ZELT[0], z - ZELT[1]))); tep = (1 - st(1.9, 2.4, np.abs(x))) * st(4, 6, z) * (1 - st(75, 77, z))
    return sand * (1 - tep), path * (kanal(x, z) > .6), tep
def mitten(x, z):
    """Welcher Rundung folgt eine Klippe? (Mitte x, z, Radius) fuer die Stoffstreifen"""
    e = np.stack([np.abs(np.hypot(x - q[0], z - q[1]) - r) for q, r, _ in PLAT] + [np.abs(np.hypot(x - a, z - b) - r) + 1.5 for a, b, r in LAND] + [np.abs(np.hypot(x - a, z - b) - r) for a, b, r, _ in ISLES]); k = np.argmin(e, 0)
    T = np.array([(q[0], q[1], r) for q, r, _ in PLAT] + [tuple(q) for q in LAND] + [(a, b, r) for a, b, r, _ in ISLES], float); return T[k, 0], T[k, 1], T[k, 2]
