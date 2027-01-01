"""Lageplan vom Schlummerland (gemeinsam fuer Blender, Bauskript und Karte). Jede Insel ist eine Decke, die auf Wolken liegt.
Koordinaten wie im Spiel: x nach Osten, z nach Sueden, y nach oben. Zonen: 0 Steppdecke, 1 Wollwiese, 2 Kinderzimmer, 3 Treppenhaus, 4 Mondwerft, 5 Albtraum, 6 Himmelbett"""
import math, os, json
import numpy as np
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
X0, X1, Z0, Z1 = -176., 184., -188., 156.
TAU = math.tau
# c = Mitte, r = Radius oder (halbe Breite, halbe Tiefe) mit ecke = Exponent; ter = Matratzen darauf: (x, z, rx, rz, Drehung, Hoehe, Exponent); hill = (x, z, Hoehe, Streuung)
ISL = {
    "ufer": dict(c=(0.0, 83.5), r=(47.6, 45.1), e=2.0, wob=0.075, seed=1, y=5.0, zone=0, dreh=0.3, ter=[(30.5, 71.3, 12.2, 9.8, 0.35, 7.0, 4.0), (34.2, 67.6, 6.8, 5.6, 0.35, 9.0, 4.0), (-30.5, 100.6, 11.0, 8.5, -0.4, 7.0, 4.0)], hill=[(-26.8, 68.9, 3.4, 11.0), (-10.0, 117.0, 0.9, 7.0)]),
    "nacht": dict(c=(-72.0, 121.0), r=(9.8, 9.0), e=2.0, wob=0.06, seed=2, y=7.0, zone=0, dreh=0.9, ter=[], hill=[]),
    "schaf": dict(c=(106.7, 39.4), r=(40.3, 37.8), e=2.0, wob=0.085, seed=3, y=9.0, zone=1, dreh=0.0, ter=[(121.3, 22.3, 13.4, 9.8, -0.3, 11.0, 3.5), (126.2, 17.4, 6.7, 5.5, -0.3, 13.0, 3.5)], hill=[(78.0, 24.0, 2.4, 8.0), (116.0, 61.0, 1.8, 8.5)]),
    "schaf2": dict(c=(165.0, 73.0), r=(11.0, 10.2), e=2.0, wob=0.07, seed=4, y=12.0, zone=1, dreh=0.0, ter=[], hill=[]),
    "kind": dict(c=(-109.0, 30.2), r=(42.7, 34.2), e=9.0, wob=0.0, seed=5, y=9.0, zone=2, dreh=0.0, ter=[], hill=[]),
    "treppe": dict(c=(0.0, -30.2), r=(32.9, 31.7), e=2.6, wob=0.02, seed=6, y=14.0, zone=3, dreh=0.785, ter=[(0.0, -35.1, 18.3, 15.9, 0.0, 15.2, 6.0), (0.0, -36.3, 14.0, 11.6, 0.0, 16.4, 6.0)], hill=[]),
    "mond": dict(c=(106.7, -71.9), r=(37.8, 34.2), e=2.2, wob=0.06, seed=7, y=18.0, zone=4, dreh=0.1, ter=[(116.5, -86.5, 13.4, 9.8, 0.2, 20.0, 4.0), (87.2, -57.3, 8.5, 7.3, -0.2, 19.6, 4.0)], hill=[]),
    "alb": dict(c=(-106.7, -76.6), r=(37.8, 35.4), e=2.3, wob=0.13, seed=8, y=12.0, zone=5, dreh=-0.2, ter=[(-121.3, -93.7, 12.2, 9.8, 0.5, 14.0, 5.0), (-87.2, -59.5, 7.3, 7.3, -0.3, 13.6, 5.0)], hill=[]),
    "bett": dict(c=(0.0, -129.9), r=(41.5, 40.3), e=2.2, wob=0.03, seed=9, y=26.0, zone=6, dreh=0.0, ter=[], hill=[]),
}
PATHS = {"ufer": [[(0.0, 139.6), (1.2, 122.5), (-3.7, 107.9), (0.0, 93.3), (2.4, 78.6), (0.0, 64.0), (0.0, 37.1)], [(0.0, 93.3), (17.1, 90.8), (34.2, 85.9), (48.8, 76.2)], [(0.0, 88.4), (-17.1, 83.5), (-34.2, 76.2), (-48.8, 66.4)]], "schaf": [[(62.8, 51.6), (79.9, 49.2), (96.9, 44.3), (114.0, 41.8), (133.5, 54.0), (148.2, 58.9)], [(106.7, 41.8), (106.7, 22.3), (104.3, 0.4)]], "mond": [[(104.3, -35.3), (104.3, -52.4), (106.7, -69.5), (101.8, -86.5), (79.9, -96.3)]], "bett": [[(0.0, -88.4), (0.0, -103.1)]], "alb": [[(-106.7, -40.0), (-104.3, -57.1), (-109.1, -74.2), (-101.8, -93.7), (-79.9, -105.9)]]}
# Kissenbruecken: Name -> ((Insel, (x, z)), (Insel, (x, z)), Pfostenfarbe, Stoffe oder None)
BRK = {"bruecke_kind": (("ufer", (-43.3, 69.5)), ("kind", (-67.8, 49.7)), "blau", None), "bruecke_schaf": (("ufer", (43.9, 77.4)), ("schaf", (70.1, 51.0)), "gruen", None), "bruecke_treppe": (("ufer", (0.0, 41.4)), ("treppe", (0.0, -0.2)), "rosa", ("lila_streif", "creme_blume", "rosa_satin")), "bruecke_mond": (("schaf", (104.3, 4.0)), ("mond", (104.3, -39.6)), "gelb", ("nacht_stern", "himmel_punkt", "grau_strick")), "bruecke_alb": (("kind", (-106.6, -2.5)), ("alb", (-106.7, -43.0)), "dunkel", ("lila_satin", "nacht", "grau_streif")), "bruecke_osten": (("treppe", (31.0, -37.5)), ("mond", (70.8, -62.1)), "gelb", ("blau_stern", "lila_satin", "himmel_karo")), "bruecke_westen": (("treppe", (-31.0, -37.5)), ("alb", (-70.6, -64.4)), "dunkel", ("grau_karo", "lila_streif", "nacht"))}
# Rodelbahn: Stuetzpunkte (x, z, y), einmal hinten um das Himmelbett herum, unter der Himmelstreppe und der Kissenbruecke zur Mondwerft durch bis auf die Schafweide
RODEL = [(29, -119, 27.3), (39, -130, 27.0), (51, -146, 25.8), (44, -168, 24.6), (18, -178, 23.5), (-12, -178, 22.5), (-39, -171, 21.5), (-54, -152, 20.4), (-51, -126, 19.3), (-56, -105, 18.2), (-43, -87, 16.9), (-21, -81, 15.6), (2, -78, 14.3), (27, -80.5, 13.0), (46, -73, 11.8), (54, -56, 11.0), (51, -37, 10.6), (57, -19, 10.4), (71, -9, 10.3), (83, -19, 10.2), (93, -13, 10.3), (94, 0.5, 11.0), (94.4, 10.5, 12.7)]
# Luecken in der Bahn (Meter von oben): nachts liegt dort ein Sternenstueck, bei Tag ein Sonnenstueck
RODEL_LUECKEN = [(150., 169., "nacht"), (222., 241., "nacht"), (252., 271., "tag"), (385., 404., "nacht")]
def rodel(n=6):
    """glatte Bahn: Liste (x, y, z), je Stuetzpunkt n Schritte"""
    P = [np.array((x, y, z), float) for x, z, y in RODEL]; P = [2 * P[0] - P[1]] + P + [2 * P[-1] - P[-2]]; o = []
    for i in range(1, len(P) - 2):
        a, b, c, d = P[i - 1:i + 3]
        for k in range(n): t = k / n; o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return o + [P[-2]]
def rodel_fein(schritt=1.5):
    """gleichmaessige Punkte mit Kurvenneigung: Liste (x, y, z, neigung), Laenge"""
    P = np.array(rodel(40)); d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); n = int(round(d[-1] / schritt)); s = np.linspace(0, d[-1], n + 1); Q = np.stack([np.interp(s, d, P[:, k]) for k in range(3)], 1); t = np.gradient(Q[:, [0, 2]], axis=0); w = np.unwrap(np.arctan2(t[:, 1], t[:, 0])); k = np.gradient(w) / (d[-1] / n); g = np.hanning(15); g /= g.sum(); k = np.convolve(np.pad(k, 7, mode="edge"), g, mode="valid")
    return [(x, y, z, max(-.46, min(.46, kr * 11.))) for (x, y, z), kr in zip(Q.tolist(), k.tolist())], float(d[-1])
PB = 1.05                                                       # halbe Breite der Satinbaender
def st(a, b, x): t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
_G = [np.random.default_rng(100 + i).random((64, 64)) for i in range(4)]
def vn(x, z, s, k=0):
    g = _G[k]; n = 64; u, v = np.asarray(x, float) / s + 7.3 * k, np.asarray(z, float) / s + 3.1 * k; i, j = np.floor(u).astype(int), np.floor(v).astype(int); f, h = u - i, v - j; f = f * f * (3 - 2 * f); h = h * h * (3 - 2 * h)
    a = lambda p, q: g[(i + p) % n, (j + q) % n]
    return (a(0, 0) * (1 - f) + a(1, 0) * f) * (1 - h) + (a(0, 1) * (1 - f) + a(1, 1) * f) * h
def super_(cx, cz, rx, rz, rot, e, n, wob=0., seed=0):
    """geschlossene Kurve gegen den Uhrzeigersinn (x, z), gleichmaessig verteilt"""
    a = np.linspace(0, TAU, 1441)[:-1]; c, s = np.cos(a), np.sin(a); R = (np.abs(c) ** e + np.abs(s) ** e) ** (-1 / e); rnd = np.random.default_rng(seed)
    if wob: R = R * (1 + sum(wob / k ** .8 * math.sin(p) * np.cos(k * a) + wob / k ** .8 * math.cos(p) * np.sin(k * a) for k, p in zip((2, 3, 4, 5, 7, 9), rnd.random(6) * TAU)))
    x, z = c * R * rx, s * R * rz; X, Z = cx + x * math.cos(rot) - z * math.sin(rot), cz + x * math.sin(rot) + z * math.cos(rot); P = np.stack([X, Z], 1)
    d = np.hypot(*(np.roll(P, -1, 0) - P).T); s_ = np.r_[0, np.cumsum(d)]; m = max(16, int(s_[-1] / n)); t = np.linspace(0, s_[-1], m + 1)[:-1]; Q = np.vstack([P, P[:1]]); return np.stack([np.interp(t, s_, Q[:, 0]), np.interp(t, s_, Q[:, 1])], 1)
def versetzt(P, o):
    """Kurve um o nach aussen verschoben"""
    t = np.roll(P, -1, 0) - np.roll(P, 1, 0); t /= np.linalg.norm(t, axis=1, keepdims=True); return P + np.stack([t[:, 1], -t[:, 0]], 1) * o
def abstand(P, x, z):
    """Abstand zum Rand, innen negativ"""
    x, z = np.atleast_1d(np.asarray(x, float)), np.atleast_1d(np.asarray(z, float)); best = np.full(x.shape, 1e9); inn = np.zeros(x.shape, bool)
    for (ax, az), (bx, bz) in zip(P, np.roll(P, -1, 0)):
        t = np.clip(((x - ax) * (bx - ax) + (z - az) * (bz - az)) / ((bx - ax) ** 2 + (bz - az) ** 2), 0, 1); best = np.minimum(best, (x - ax - t * (bx - ax)) ** 2 + (z - az - t * (bz - az)) ** 2)
        k = (az > z) != (bz > z); q = np.where(k, (bx - ax) * (z - az) / np.where(bz == az, 1e-9, bz - az) + ax, -1e9); inn ^= k & (x < q)
    d = np.sqrt(best); return np.where(inn, -d, d)
_R = {}
def rand(n, fein=.8):
    if (n, fein) not in _R: i = ISL[n]; _R[(n, fein)] = super_(*i["c"], *i["r"], 0., i["e"], fein, i["wob"], i["seed"])
    return _R[(n, fein)]
def terrassen(n, fein=.5): return [super_(x, z, rx, rz, rot, e, fein) for x, z, rx, rz, rot, h, e in ISL[n]["ter"]]
def bruecken_ende(n):
    """Beide Auflager einer Kissenbruecke: so weit auf die Inseln geschoben, dass Kissen und Pfosten ganz auf der Decke stehen. Liste zweier (x, y, z)"""
    (ia, a), (ib, b) = BRK[n][:2]; a, b = np.array(a), np.array(b); u = (b - a) / np.hypot(*(b - a)); r = np.array((-u[1], u[0])); o = []
    for i, p, v in ((ia, a, -u), (ib, b, u)):
        q = p - v * 9.
        while max(float(abstand(rand(i), *(q + r * s))[0]) for s in (-1.7, 0, 1.7)) > -.85: q = q + v * .1
        o.append((float(q[0]), float(hoehe(i, *q)[0]), float(q[1])))
    return o
RND = .60                                                       # Rundung der Matratzenkante
def rund(c): return np.where(c < -RND, 0., np.where(c < 0, RND * (1 - np.sqrt(np.clip(1 - ((c + RND) / RND) ** 2, 0, 1))), RND + np.clip(c / .25, 0, 1) * 9.))
def basis(n, x, z):
    i = ISL[n]; h = np.full(np.shape(x), i["y"]); amp = {0: .55, 1: .8, 4: .25}.get(i["zone"], 0.)
    h = h + (vn(x, z, 13, 0) - .5) * 2 * amp
    for a, b, q, s in i["hill"]: h = h + q * np.exp(-((x - a) ** 2 + (z - b) ** 2) / (2 * (s * .62) ** 2))
    return h
def hoehe(n, x, z, c=None):
    """Oberflaeche; c = Abstand zum Rand"""
    x, z = np.asarray(x, float), np.asarray(z, float); h = basis(n, x, z); c = abstand(rand(n), x, z) if c is None else c
    for (tx, tz, rx, rz, rot, th, e), P in zip(ISL[n]["ter"], terrassen(n)):
        d = abstand(P, x, z); o = th - rund(d); near = 1 - st(.2, 5., d); h = h + (np.minimum(h, th - 1.9) - h) * near * (d > 0); h = np.where(d < .26, np.maximum(h if th < 0 else np.minimum(h, 1e9), o), h)
    return h - np.where(c < -RND, 0, np.minimum(rund(c), 2.6))
def seg(x, z, pts):
    d = np.full(np.shape(x), 1e9)
    for (ax, az), (bx, bz) in zip(pts, pts[1:]): t = np.clip(((x - ax) * (bx - ax) + (z - az) * (bz - az)) / ((bx - ax) ** 2 + (bz - az) ** 2), 0, 1); d = np.minimum(d, np.hypot(x - ax - t * (bx - ax), z - az - t * (bz - az)))
    return d
def weich(pts, k=4):
    """Bandverlauf runden (Chaikin)"""
    for _ in range(k): pts = [pts[0]] + [q for a, b in zip(pts, pts[1:]) for q in ((a[0] * .75 + b[0] * .25, a[1] * .75 + b[1] * .25), (a[0] * .25 + b[0] * .75, a[1] * .25 + b[1] * .75))] + [pts[-1]]
    return pts
def band(n, x, z): return np.min([seg(x, z, weich(p)) for p in PATHS[n]], 0) if n in PATHS else np.full(np.shape(x), 99.)
def insel(x, z):
    """Auf welcher Insel liegt der Punkt?"""
    for n in ISL:
        i = ISL[n]
        if abs(x - i["c"][0]) < i["r"][0] * 1.3 and abs(z - i["c"][1]) < i["r"][1] * 1.3 and abstand(rand(n, 2.), x, z)[0] < 0: return n
    return None
def ballen():
    """Wolkenballen unter jeder Insel: [x, y, z, Radius, Drehung, Sorte]"""
    r = np.random.default_rng(5); out = []
    for n, i in ISL.items():
        P = rand(n, .8); y = i["y"]; klein = min(i["r"]) < 12; tief = min(y + 3., 15.) if not klein else min(y + 2, 7.)
        reihe = [(1.9, 1.7, 2.5), (3.6, 2.8, 3.2)] + [(d, 2.6 - (max(0, d - 6) ** 1.35) * (.75 if y > 8 else -.35), 4.1 + .10 * d) for d in np.arange(6.4, tief, 3.6)]
        if klein: reihe = [(1.7, .8, 1.7), (3.2, .9, 2.0)] + [(d, .6 - (d - 4) * 1.4, 2.0) for d in np.arange(4.8, tief, 1.8)]
        for d, o, R in reihe:
            Q = versetzt(P, o) if o > -min(i["r"]) * .7 else None
            if Q is None: continue
            L = np.hypot(*(np.roll(Q, -1, 0) - Q).T).sum(); m = max(5, int(L / (R * 1.5)))
            for k in range(m): q = Q[int((k + r.random() * .5) / m * len(Q)) % len(Q)]; s = R * r.uniform(.82, 1.22); out.append([q[0] + r.normal() * .35, y - d - s * .55 + r.normal() * .3, q[1] + r.normal() * .35, s, r.random() * TAU, int(r.integers(3))])
        # Boden der Insel, damit man von unten nicht hineinsieht
        if y > 8 or klein:
            for k in range(int(6 + min(i["r"]) * .9)): a = r.random() * TAU; q = math.sqrt(r.random()) * .72; s = r.uniform(4.5, 7.) if not klein else 2.6; out.append([i["c"][0] + math.cos(a) * i["r"][0] * q, y - (tief * .72 if not klein else 4.) - s * .4, i["c"][1] + math.sin(a) * i["r"][1] * q, s, r.random() * TAU, int(r.integers(3))])
    return out
if __name__ == "__main__":
    B = ballen(); json.dump({"ballen": [[round(float(v), 2) for v in b] for b in B]}, open(os.path.join(ROOT, "level", "traum.json"), "w")); print("Ballen", len(B))
