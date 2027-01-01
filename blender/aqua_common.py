"""Lageplan vom Aquarialand (gemeinsam fuer Blender, Bauskript und Karte): ein riesiges Aquarium mitten im Meer.
Koordinaten wie im Spiel: x nach Osten, z nach Sueden, y nach oben. Becken innen x -100..100, z -80..80, Wasserspiegel y 40, Rand y 47"""
import math, os, json
import numpy as np
from traum_common import st, vn
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BX, BZ = 100., 80.; WASSER = 40.; RAND = 47.; MEER = -1.; DICK = 3.
TAU = math.tau
# ebene Plaetze: x, z, Radius, Hoehe, Uebergang
FLACH = [(2, 26, 21, 4.0, 12), (32, 44, 9, 4.6, 7), (-33, 50, 6, 5.4, 7), (-62, -12, 30, 7.0, 12), (58, -50, 20, 3.4, 14), (22, -60, 9, 3.6, 8), (-10, -66, 13, 4.0, 10), (6, -14, 9, 5.0, 8), (56, 62, 9, 3.2, 8), (-78, 62, 5.5, 5.0, 6), (-50, 70, 5.5, 5.0, 5), (84, 30, 8, 3.6, 8), (70, -4, 9, 5.0, 8)]
# Muschelgasse: eine Rinne im Kies, Stuetzpunkte (x, z), Tiefe
GASSE = [(-20, 40), (-34, 31), (-50, 34), (-64, 42), (-82, 40)]
# Loecher im Boden fuer die Rohre zum Bodenfilter unter dem Kies: x, z, Radius
LOCH = [(-78, 62, 2.3), (-50, 70, 2.3)]
WEGE = [[(2, 52), (1, 40), (2, 26), (4, 10), (4, 0)], [(2, 26), (-14, 20), (-28, 10), (-40, 0)], [(2, 26), (20, 36), (32, 44), (46, 54), (56, 62)], [(4, 0), (-4, -28), (-9, -50), (-10, -76)], [(4, 0), (24, -14), (40, -34), (52, -44)], [(20, 36), (40, 24), (60, 16), (70, -2)], [(2, 26), (-12, 38), (-24, 46), (-33, 50)]]
def _naechst(P, x, z):
    b = np.full(np.shape(x), 1e9); s = np.zeros(np.shape(x)); L = 0.
    for (ax, az), (bx, bz) in zip(P, P[1:]):
        l = math.hypot(bx - ax, bz - az); t = np.clip(((x - ax) * (bx - ax) + (z - az) * (bz - az)) / l ** 2, 0, 1); d = np.hypot(x - ax - t * (bx - ax), z - az - t * (bz - az)); s = np.where(d < b, L + t * l, s); b = np.minimum(b, d); L += l
    return b, s
def glatt_(P, n=8):
    P = [np.array(p, float) for p in P]; P = [2 * P[0] - P[1]] + P + [2 * P[-1] - P[-2]]; o = []
    for i in range(1, len(P) - 2):
        a, b, c, d = P[i - 1:i + 3]
        for k in range(n): t = k / n; o.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return o + [tuple(P[-2])]
def weg(x, z):
    """Abstand zum hellen Weg aus Glasnuggets"""
    b = np.full(np.shape(x), 1e9)
    for w in WEGE: b = np.minimum(b, _naechst(glatt_(w, 6), x, z)[0])
    return b
def hoehe(x, z):
    x, z = np.asarray(x, float), np.asarray(z, float)
    h = 3.4 + 3.4 * (vn(x, z, 44, 0) - .5) + 1.5 * (vn(x, z, 17, 1) - .5) + .35 * (vn(x, z, 5, 2) - .5)
    h += 4.2 * st(62, 79, np.abs(z)) * (.55 + .9 * vn(x, z, 30, 3)) + 4.2 * st(80, 99, np.abs(x)) * (.55 + .9 * vn(x, z, 30, 1))      # am Glas ist der Kies hochgeschoben
    b, _ = _naechst(glatt_(GASSE), x, z); h += 1.6 * st(13, 7, b); h = h * (1 - st(6.4, 3.2, b)) + 2.2 * st(6.4, 3.2, b)
    for fx, fz, r, y, u in FLACH: k = st(r + u, r, np.hypot(x - fx, z - fz)); h = h * (1 - k) + y * k
    return np.maximum(h, .6)
