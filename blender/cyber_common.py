"""Lageplan der Bin-Bin-Insel (gemeinsam fuer Blender, Texturen und Karte). Alles liegt auf einem Raster von 2 m, spaetere Rechtecke ueberschreiben fruehere.
Zonen: 0 Platine, 1 Stadtstrasse, 2 Ladebucht (Blech), 3 Datenbank (Bodenplatten), 4 Tastenfeld, 5 Luefterpark"""
import numpy as np, random
C = 2.0; X0, X1, Z0, Z1 = -160, 172, -132, 124
NX, NZ = int((X1 - X0) / C), int((Z1 - Z0) / C)
SEE_Y = .9; LEER, SEE = -99., -50.
LAND = [                                             # x0, z0, x1, z1, Hoehe, Zone
    # Die Eins
    (-134, 62, -50, 92, 3, 2), (-104, 92, -80, 98, 3, 2), (-140, 70, -134, 84, 3, 2), (-50, 68, -46, 82, 3, 2),
    (-110, 20, -74, 62, 4, 3), (-110, -30, -74, 20, 8, 3), (-110, -92, -74, -30, 12, 3), (-134, -84, -110, -56, 12, 3), (-146, -72, -134, -48, 9, 3), (-134, -56, -122, -50, 9, 3),
    # Die Null
    (-14, -96, 18, 96, 4, 0), (-14, -96, 134, -62, 6, 0), (102, -62, 134, 96, 5, 5), (-14, 62, 102, 96, 4, 4),
    (134, -30, 138, 20, 5, 5), (30, 96, 70, 100, 4, 4), (20, -100, 80, -96, 6, 0), (-18, 50, -14, 80, 4, 0), (-18, -84, -14, -66, 4, 0), (-14, -96, 14, -66, 6, 0),
    (22, -92, 48, -74, 9, 0), (30, -92, 42, -82, 12, 0), (86, -94, 100, -76, 10, 0),
    (114, -60, 134, -30, 9, 5), (122, -56, 134, -40, 14, 5), (114, 30, 134, 56, 9, 5),
    # Weg ueber den See, im Zickzack
    (-74, 36, -52, 42, 4, 0), (-58, 22, -52, 42, 4, 0), (-58, 22, -32, 28, 4, 0), (-38, 22, -32, 42, 4, 0), (-38, 36, -14, 42, 4, 0),
    # Seeinsel, Klotz im Westen
    (-54, -26, -34, -8, 3, 0), (-50, -22, -40, -14, 5, 0),
    # Electri*CITY
    (30, -50, 90, 50, 5, 1), (54, 50, 66, 52, 5, 1),
    # Eilande
    (-150, 102, -134, 116, 4, 0), (-146, 106, -138, 112, 6, 0), (148, -12, 164, 4, 9, 5), (52, -126, 68, -112, 9, 0)]
WASSER = [(-14, -8, 18, 8), (18, -62, 102, 62), (-74, -58, -14, 52), (-78, -46, -74, -34), (-66, 52, -30, 58), (-54, -66, -22, -58), (-74, 6, -70, 20)]
SCHNITT = [(-74, -58, -66, -52), (-66, -58, -60, -56), (-22, -58, -14, -54), (-20, 46, -14, 52), (-74, 46, -66, 52), (-34, 48, -26, 52)]      # Ecken aus dem See
RAMPEN = [                                           # x0, z0, x1, z1, Hoehe Anfang, Hoehe Ende, Richtung (x+, x-, z+, z-), Zone
    (-96, 62, -88, 66, 3, 4, "z-", 3), (-96, 20, -88, 32, 4, 8, "z-", 3), (-108, -30, -100, -18, 8, 12, "z-", 3), (-134, -64, -128, -50, 9, 12, "z-", 3),
    (18, 16, 30, 24, 4, 5, "x+", 1), (36, -62, 44, -50, 6, 5, "z+", 1), (56, 52, 64, 62, 5, 4, "z+", 1), (90, -24, 102, -16, 5, 5, "x+", 1),
    (4, -66, 12, -58, 6, 4, "z+", 0), (48, -88, 58, -80, 9, 6, "x+", 0), (78, -90, 86, -82, 6, 10, "x+", 0), (104, -66, 112, -60, 6, 5, "z+", 5), (118, -30, 126, -18, 9, 5, "z+", 5), (106, 36, 114, 44, 5, 9, "x+", 5), (94, 70, 102, 80, 4, 5, "x+", 4), (0, -8, 8, 8, 4, 4, "z+", 0)]
def _idx(a, b, o): return int(round((a - o) / C)), int(round((b - o) / C))
def karte():
    """Hoehen und Zonen je Zelle [z][x]"""
    H = np.full((NZ, NX), LEER); Z = np.zeros((NZ, NX), int)
    def male(r, h, z=None):
        a, b = _idx(r[0], r[2], X0); c, d = _idx(r[1], r[3], Z0); H[c:d, a:b] = h
        if z is not None: Z[c:d, a:b] = z
    for r in LAND[:4 + 6]: male(r, r[4], r[5])
    for r in LAND[10:24]: male(r, r[4], r[5])
    for r in WASSER[:2]: male(r, SEE)
    a, b = _idx(-78, -14, X0); c, d = _idx(-66, 58, Z0)
    for r in WASSER[2:]:
        i0, i1 = _idx(r[0], r[2], X0); j0, j1 = _idx(r[1], r[3], Z0); q = H[j0:j1, i0:i1]; q[q == LEER] = SEE; H[j0:j1, i0:i1] = q
    for r in SCHNITT: male(r, LEER)
    for r in LAND[24:]: male(r, r[4], r[5])
    # ausgefranste Kueste: ganze Stuecke fehlen oder stehen vor, wie grobe Pixel
    rnd = random.Random(12); G = H.copy(); frei = lambda x, z: not any(r[0] - 4 < x < r[2] + 4 and r[1] - 4 < z < r[3] + 4 for r in RAMPEN) and not (x < -134 and z > 100) and not x > 146 and not z < -110 and not (-106 < x < -78 and z > 86)
    for n in range(9000):
        i, j = rnd.randrange(3, NX - 6), rnd.randrange(3, NZ - 6); l, t = rnd.choice((2, 2, 3, 4, 5)), rnd.choice((1, 1, 2)); quer = rnd.random() < .5; w, h = (l, t) if quer else (t, l)
        nb = [G[j2, i2] for j2 in range(j, j + h) for i2 in range(i, i + w)]
        if any(q != LEER for q in nb) or not frei(X0 + i * C, Z0 + j * C): continue
        for o in ((0, -1), (0, h), (-1, 0), (w, 0)):
            rand = [G[j + (o[1] if o[1] else k), i + k] if o[0] == 0 else G[j + k, i + o[0]] for k in range(w if o[0] == 0 else h)]
            if min(rand) > 0 and rnd.random() < .5: H[j:j + h, i:i + w] = min(rand) - rnd.choice((0, 0, 1, 2)); Z[j:j + h, i:i + w] = Z[j + o[1] if o[1] else j, i + o[0] if o[0] else i]; break
    return H, Z
_K = None
def hoehe(x, z):
    global _K
    if _K is None: _K = karte()
    for r in RAMPEN:
        if r[0] <= x <= r[2] and r[1] <= z <= r[3]:
            t = {"x+": (x - r[0]) / (r[2] - r[0]), "x-": (r[2] - x) / (r[2] - r[0]), "z+": (z - r[1]) / (r[3] - r[1]), "z-": (r[3] - z) / (r[3] - r[1])}[r[6]]; return r[4] + (r[5] - r[4]) * t
    i, j = int((x - X0) // C), int((z - Z0) // C); return _K[0][j, i] if 0 <= i < NX and 0 <= j < NZ else LEER
if __name__ == "__main__":
    import sys
    from PIL import Image
    H, Z = karte(); im = np.zeros((NZ, NX, 3), np.uint8); pal = np.array([(30, 120, 90), (90, 90, 120), (150, 130, 70), (70, 110, 170), (150, 80, 140), (150, 150, 150)])
    im[H > 0] = (pal[Z[H > 0]] * (.55 + H[H > 0] / 24)[:, None]).clip(0, 255); im[H == SEE] = (255, 0, 200)
    for r in RAMPEN: a, b = _idx(r[0], r[2], X0); c, d = _idx(r[1], r[3], Z0); im[c:d, a:b] = (255, 220, 60)
    Image.fromarray(im).resize((NX * 6, NZ * 6), 0).save(sys.argv[1])
