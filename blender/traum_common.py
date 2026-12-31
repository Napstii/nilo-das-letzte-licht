"""Lageplan vom Schlummerland (gemeinsam fuer Blender, Bauskript und Karte). Jede Insel ist eine Decke, die auf Wolken liegt.
Koordinaten wie im Spiel: x nach Osten, z nach Sueden, y nach oben. Zonen: 0 Steppdecke, 1 Wollwiese, 2 Kinderzimmer, 3 Treppenhaus, 4 Mondwerft, 5 Albtraum, 6 Himmelbett"""
import math, os, json
import numpy as np
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
X0, X1, Z0, Z1 = -148., 156., -156., 136.
TAU = math.tau
# c = Mitte, r = Radius oder (halbe Breite, halbe Tiefe) mit ecke = Exponent; ter = Matratzen darauf: (x, z, rx, rz, Drehung, Hoehe, Exponent); hill = (x, z, Hoehe, Streuung)
ISL = {
    "ufer": dict(c=(0, 72), r=(39, 37), e=2.0, wob=.075, seed=1, y=5., zone=0, dreh=.30,
                 ter=[(25, 62, 10, 8, .35, 7.0, 4.), (28, 59, 5.6, 4.6, .35, 9.0, 4.), (-25, 86, 9, 7, -.4, 7.0, 4.)], hill=[(-22, 60, 3.4, 9.), (6, 98, .9, 8.), (12, 84, 1.0, 6.), (-6, 48, 1.4, 8.)]),
    "nacht": dict(c=(-62, 104), r=(8, 7.4), e=2.0, wob=.06, seed=2, y=7., zone=0, dreh=.9, ter=[], hill=[]),
    "schaf": dict(c=(92, 34), r=(33, 31), e=2.0, wob=.085, seed=3, y=9., zone=1, dreh=0., ter=[(104, 20, 11, 8, -.3, 11.0, 3.5), (108, 16, 5.5, 4.5, -.3, 13.0, 3.5)], hill=[(74, 26, 2.2, 8.), (96, 50, 1.8, 8.), (84, 40, .8, 6.)]),
    "schaf2": dict(c=(142, 62), r=(9, 8.4), e=2.0, wob=.07, seed=4, y=12., zone=1, dreh=0., ter=[], hill=[]),
    "kind": dict(c=(-94, 26), r=(35, 28), e=9.0, wob=0., seed=5, y=9., zone=2, dreh=0., ter=[], hill=[]),
    "treppe": dict(c=(0, -26), r=(27, 26), e=2.6, wob=.02, seed=6, y=14., zone=3, dreh=.785, ter=[(0, -30, 15, 13, 0., 15.2, 6.), (0, -31, 11.5, 9.5, 0., 16.4, 6.)], hill=[]),
    "mond": dict(c=(92, -62), r=(31, 28), e=2.2, wob=.06, seed=7, y=18., zone=4, dreh=.1, ter=[(100, -74, 11, 8, .2, 20.0, 4.), (76, -50, 7, 6, -.2, 19.6, 4.)], hill=[]),
    "alb": dict(c=(-92, -66), r=(31, 29), e=2.3, wob=.13, seed=8, y=12., zone=5, dreh=-.2, ter=[(-104, -80, 10, 8, .5, 14.0, 5.), (-76, -52, 6, 6, -.3, 13.6, 5.)], hill=[]),
    "bett": dict(c=(0, -112), r=(34, 33), e=2.2, wob=.03, seed=9, y=26., zone=6, dreh=0., ter=[], hill=[]),
}
PATHS = {"ufer": [[(0, 118), (1, 104), (-3, 92), (0, 80), (2, 68), (0, 56), (0, 34)], [(0, 80), (14, 78), (28, 74), (40, 66)], [(0, 76), (-14, 72), (-28, 66), (-40, 58)]],
         "schaf": [[(56, 44), (70, 42), (84, 38), (98, 36), (114, 46), (126, 50)], [(92, 36), (92, 20), (90, 2)]],
         "mond": [[(90, -32), (90, -46), (92, -60), (88, -74), (70, -82)]], "bett": [[(0, -78), (0, -90)]], "alb": [[(-92, -36), (-90, -50), (-94, -64), (-88, -80), (-70, -90)]]}
# Kissenbruecken: Name -> ((Insel, (x, z)), (Insel, (x, z)), Pfostenfarbe, Stoffe oder None)
BRK = {"bruecke_kind": (("ufer", (-35.5, 60.5)), ("kind", (-60.2, 42)), "blau", None), "bruecke_schaf": (("ufer", (36.0, 67.0)), ("schaf", (62.0, 43.5)), "gruen", None), "bruecke_treppe": (("ufer", (0, 37.5)), ("treppe", (0, -1.4)), "rosa", ("lila_streif", "creme_blume", "rosa_satin")),
       "bruecke_mond": (("schaf", (90, 5.0)), ("mond", (90, -35.5)), "gelb", ("nacht_stern", "himmel_punkt", "grau_strick")), "bruecke_alb": (("kind", (-92, -.8)), ("alb", (-92, -38.5)), "dunkel", ("lila_satin", "nacht", "grau_streif")),
       "bruecke_osten": (("treppe", (25.4, -32)), ("mond", (62.6, -54)), "gelb", ("blau_stern", "lila_satin", "himmel_karo")), "bruecke_westen": (("treppe", (-25.4, -32)), ("alb", (-62.4, -56)), "dunkel", ("grau_karo", "lila_streif", "nacht"))}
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
