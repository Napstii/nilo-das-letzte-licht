#!/usr/bin/env python3
"""Malt Miras Seekarte fuers Ladebild (Papier fuer karte_see.py).  python3 blender/karte_see_papier.py ziel.png [zirkus]
Ohne Zirkus ist dort nur ein Fleck im Nebel; mit "zirkus" hat Mira ihn eingezeichnet."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import scipy.ndimage as ni
from PIL import Image, ImageDraw
import karte_papier as kp
S = 13; HX, HY = 100, 52
kp.S, kp.W, kp.H = S, 2 * HX * S, 2 * HY * S; W, H = kp.W, kp.H; INK, RED, rnd, rng, mix = kp.INK, kp.RED, kp.rnd, kp.rng, kp.mix
HEIM, SUESS, NEBEL = (-62, 15), (58, -10), (-10, -29)                # Mitte der Inseln, y nach unten
WEG = [(-45, 22), (-24, 32), (2, 25), (16, 6), (30, 6), (38, 9)]     # dieselben Punkte stehen in scripts/ladebild.gd
def P(x, y): return ((x + HX) * S, (y + HY) * S)
def blob(cx, cy, rx, ry, seed): return lambda X, Y: np.hypot((X - cx) / rx, (Y - cy) / ry) - 1 - .09 * np.sin(3 * np.arctan2(Y - cy, X - cx) + seed) - .06 * np.sin(5 * np.arctan2(Y - cy, X - cx) + seed * 2.3)
WEG2 = [[(-45, 22), (-30, 18), (-22, 4), (-16, -6), (-9, -14)], [(38, 9), (26, 8), (12, 0), (2, -8), (-5, -13)]]   # zum Zirkus: von zu Hause, vom Suessen Paradies
WOLKE = (10, 34)
WEG3 = [[(-45, 22), (-37, 31), (-24, 36), (-10, 35)], [(38, 9), (36, 17), (31, 23), (24, 27)], [(-5, -13), (-3, -2), (3, 10), (7, 22)]]   # zur Bin-Bin-Insel: von zu Hause, vom Suessen Paradies, vom Zirkus
def main(out, zirkus=False, cyber=False):
    n1, n2, n3 = kp.fractal(H, W, 3, 6, 31), kp.fractal(H, W, 14, 5, 32), kp.fractal(H, W, 60, 4, 33); fine = ni.gaussian_filter(rng.random((H, W)), .7); yy, xx = np.mgrid[0:H, 0:W]; X, Y = xx / S - HX, yy / S - HY
    im = np.ones((H, W, 3), np.float32) * (228, 207, 166); im = mix(im, (198, 165, 114), np.clip((n1 - .42) * 2.2, 0, 1) * .52); im *= (1 + (n3 - .5) * .10 + (fine - .5) * .10)[..., None]
    ink, red = kp.Ink(), kp.Ink(); alle = np.full((H, W), 1e9)
    for (cx, cy), r, q, a, b in ((HEIM, (17, 11.5), 1., (108, 156, 158), (62, 110, 120)), (SUESS, (24, 17), 2.4, (214, 120, 126), (178, 68, 86))) + (((NEBEL, (17, 11), 3.1, (96, 160, 168), (44, 100, 122)),) if zirkus else ()):
        d = blob(cx, cy, *r, q)(X, Y) * min(r) * S; alle = np.minimum(alle, d); dn = d + (n2 - .5) * 80 + (n1 - .5) * 150
        im = mix(im, a, np.clip(1 - dn / 300, 0, 1) ** .8 * .70 * (.75 + .5 * n2)); im = mix(im, b, np.clip(1 - dn / 90, 0, 1) * .42)
        for e, k in ((16, 150), (34, 100), (58, 62)): im = mix(im, INK, np.exp(-((d - e - (n2 - .5) * 10) / 1.2) ** 2) * (n3 > .40) * k / 255)
    if cyber:                                                        # die dicke Wolke hat Mira mit dem Lineal gemalt: lauter Kaestchen
        q_ = int(1.6 * S); j, i = yy // q_, xx // q_; u = ((i + .5) * q_ / S - HX - WOLKE[0]) / 21, ((j + .5) * q_ / S - HY - WOLKE[1]) / 12.5; d = np.maximum(np.abs(u[0]), np.abs(u[1])) * .5 + np.hypot(*u) * .5 - 1; zu = np.random.default_rng(8).random((H // q_ + 1, W // q_ + 1))[j, i]
        im = mix(im, (150, 156, 204), (zu > d * 1.7 + .30) * .62); im = mix(im, (112, 98, 178), (zu > d * 2.6 + 1.0) * .45); alle = np.minimum(alle, d * 11 * S); kx, ky = (xx % q_ < 2) | (yy % q_ < 2), None; im = mix(im, INK, kx * (zu > d * 1.7 + .30) * (n3 > .45) * .28)
    # Der Fleck im Nebel: ausgewischte Kreide, drumherum nur angefangene Striche
    if not zirkus: d = blob(*NEBEL, 15, 8, .7)(X, Y) * 8 * S + (n2 - .5) * 120; im = mix(im, (150, 146, 142), np.clip(1 - d / 170, 0, 1) ** 1.3 * .62 * (.6 + .8 * n1)); im = mix(im, (236, 228, 208), np.clip((n2 - .5) * 5, 0, 1) * np.clip(1 - d / 120, 0, 1) * .6)
    k = 0; frei = lambda x, y: alle[int(y), int(x)] > 85 and all(math.hypot(x - P(*q)[0], y - P(*q)[1]) > 60 for q in kp.smooth(WEG, 10) + (sum([kp.smooth(q_, 10) for q_ in WEG2], []) if zirkus else []) + (sum([kp.smooth(q_, 10) for q_ in WEG3], []) if cyber else [])) and not (P(-100, -52)[0] < x < P(-42, 0)[0] and y < P(0, -24)[1]) and math.hypot((x - P(*NEBEL)[0]) / 2, y - P(*NEBEL)[1]) > 120
    for _ in range(4000):
        x, y = rnd.uniform(60, W - 60), rnd.uniform(60, H - 60)
        if k > 95 or not frei(x, y): continue
        k += 1; w = rnd.uniform(14, 26); [ink.line([(x + r * 12 - 8 + w * (t / 8 - 1), y + r * 10 - 6 * abs(math.sin(t / 8 * math.pi))) for t in range(17)], 1.4, .5, a=115) for r in range(rnd.choice((1, 2, 2, 3)))]
    for i in range(0 if zirkus else 7): a = rnd.uniform(0, 6.3); cx, cy = P(*NEBEL); ink.line([(cx + (210 + 12 * math.sin(3 * t)) * math.cos(t), cy + 112 * math.sin(t)) for t in np.linspace(a, a + rnd.uniform(.25, .7), 24)], 1.5, 1.0, a=120)
    # Schrift
    lab = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    def write(t, x, y, f, s, col=INK, rot=0., sp=0, a=238):
        f_ = kp.font(f, s); w = f_.getlength(t) + 60 + sp * len(t); hh = int(s * 1.8); l = Image.new("RGBA", (int(w), hh), (0, 0, 0, 0)); dd = ImageDraw.Draw(l); cx = 30; r2 = np.random.default_rng(len(t))
        for ch in t: dd.text((cx, hh * .70 + r2.uniform(-1, 1) * s * .014), ch, font=f_, fill=col + (a,), anchor="ls"); cx += f_.getlength(ch) + sp
        l = l.rotate(rot, Image.BICUBIC, True); x, y = P(x, y); lab.alpha_composite(l, (int(x - l.width / 2), int(y - l.height / 2)))
    write("Meine Seekarte", -58, -40, "Londrina", 116, (60, 44, 40), 1.4, 3); write("gezeichnet von Mira", -58, -33, "PatrickHand", 44, (92, 72, 62), 1.2)
    write("Miras Inseln", -62, 38, "Londrina", 70, INK, -1); write("Süßes Paradies", 60, 22, "Londrina", 76, INK, 1); (write("Zirkus Absurdio", -40, -12, "Londrina", 70, INK, -1), write("mit Riesenrad", -40, -7, "PatrickHand", 42, RED, -2)) if zirkus else write("wie heißt die noch?", NEBEL[0], NEBEL[1] + 14, "PatrickHand", 40, RED, -2)
    write("hier gibt es Kuchen", 27, -38, "PatrickHand", 42, RED, 3); p = kp.smooth([P(37, -36), P(41, -33), P(44, -27)]); red.line(p, 2.2, .6); x, y = p[-1]; a = math.atan2(y - p[-8][1], x - p[-8][0]); [red.line([(x, y), (x - 20 * math.cos(a + s), y - 20 * math.sin(a + s))], 2.2, .3) for s in (.5, -.5)]
    if cyber: write("Bin-Bin-Insel", 49, 37, "Londrina", 70, INK, 1); write("ganz oben in der Wolke", 49, 42.5, "PatrickHand", 40, RED, 1)
    else: write("hohe Wellen", 6, 38, "PatrickHand", 40, RED, -3)
    cx, cy = P(84, 38)                                              # Windrose: ein Knopf
    for r, w in ((74, 3.0), (64, 1.5), (30, 1.5)): ink.line([(cx + r * math.cos(t), cy + r * math.sin(t)) for t in np.linspace(0, math.tau, 120)], w, .8)
    for a in range(4):
        t = a * math.pi / 2 - math.pi / 2; r = 122 if a == 0 else 100; ink.line([(cx + 78 * math.cos(t - .2), cy + 78 * math.sin(t - .2)), (cx + r * math.cos(t), cy + r * math.sin(t)), (cx + 78 * math.cos(t + .2), cy + 78 * math.sin(t + .2))], 2.4, .6); u = t + math.pi / 4; ink.line([(cx + 13 * math.cos(u) + 6 * math.cos(v), cy + 13 * math.sin(u) + 6 * math.sin(v)) for v in np.linspace(0, math.tau, 14)], 2, .2)
    write("N", 84, 38 - 11.4, "Londrina", 50)
    im = mix(im, INK, ink.arr() * (.80 + .4 * (n3 - .5))); im = mix(im, RED, red.arr() * .92); A = np.asarray(lab).astype(np.float32); im = im + (A[..., :3] - im) * (A[..., 3:] / 255 * np.clip(.88 + (n3 - .5) * .7, 0, 1)[..., None])
    for ax, cc in ((xx, W / 2), (yy, H / 2)): e = ax - cc + (n1 - .5) * 16; im *= (1 - .13 * np.exp(-((e - 3) / 5.) ** 2) + .10 * np.exp(-((e + 4) / 4.) ** 2))[..., None]; im = mix(im, (240, 226, 192), np.exp(-(e / 1.6) ** 2) * (n3 > .52) * .5)
    r = np.hypot(xx - P(30, 0)[0], yy - P(0, 40)[1]) + (n2 - .5) * 9; im = im if cyber else mix(im, (112, 66, 36), (np.exp(-((r - 118) / 5.) ** 2) * .42 + np.exp(-((r - 110) / 12.) ** 2) * .13) * np.clip((n1 - .25) * 2.4, 0, 1))
    ed = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy)); im = mix(im, (138, 96, 54), np.clip(1 - (ed + (n2 - .5) * 90) / 120, 0, 1) ** 2 * .6); al = np.clip((ed + (n3 - .5) * 26 + (n2 - .5) * 22 - 11) * .8, 0, 1)
    Image.fromarray(np.dstack([np.clip(im, 0, 255), al * 255]).astype(np.uint8), "RGBA").save(out); print("PAPIER", W, H)
if __name__ == "__main__": main(sys.argv[1], "zirkus" in sys.argv[2:], "cyber" in sys.argv[2:])
