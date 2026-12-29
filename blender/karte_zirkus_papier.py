#!/usr/bin/env python3
"""Malt Miras Karte vom Zirkus Absurdio (Papier fuer karte_zirkus.py).  python3 blender/karte_zirkus_papier.py ziel.png
Norden oben. Kuesten, Schlucht, Podeste und Wege kommen aus derselben Rechenvorschrift wie das Gelaende."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import scipy.ndimage as ni
from PIL import Image, ImageFont
import karte_papier as kp, zirkus_common as sc
S = 9; XL, ZT = -176, -148                                          # Pixel je Meter, linke obere Ecke
kp.S, kp.W, kp.H = S, 352 * S, 272 * S; W, H = kp.W, kp.H; INK, RED, rnd, rng, mix = kp.INK, kp.RED, kp.rnd, kp.rng, kp.mix
def P(x, z): return ((x - XL) * S, (z - ZT) * S)
def main(out):
    n1, n2, n3 = kp.fractal(H, W, 3, 6, 11), kp.fractal(H, W, 14, 5, 12), kp.fractal(H, W, 60, 4, 13); fine = ni.gaussian_filter(rng.random((H, W)), .7)
    im = np.ones((H, W, 3), np.float32) * (228, 207, 168); im = mix(im, (200, 168, 120), np.clip((n1 - .42) * 2.2, 0, 1) * .5); im *= (1 + (n3 - .5) * .10 + (fine - .5) * .10)[..., None]
    q = 3; gx, gz = np.meshgrid(XL + (np.arange(W // q) + .5) * q / S, ZT + (np.arange(H // q) + .5) * q / S); up = lambda a: ni.zoom(np.asarray(a, np.float32), (H / a.shape[0], W / a.shape[1]), order=1)
    c = up(sc.coast(gx, gz)); hh = sc.height(gx, gz); sand, path, sch = [up(a) for a in sc.masks(gx, gz)]; riv = up(sc.kanal(gx, gz)); h = up(hh); land = (c < 0).astype(np.float32); d = np.maximum(c, 0) * S; dry = land * (riv > 0)
    # Meer: Tuerkis als Aquarell, an der Kueste satt
    dn = d + (n2 - .5) * 90 + (n1 - .5) * 170; k = np.clip(1 - dn / 300, 0, 1) ** .8; im = mix(im, (88, 158, 164), k * .72 * (.75 + .5 * n2) * (1 - land)); im = mix(im, (38, 96, 118), np.clip(1 - dn / 95, 0, 1) * .46 * (1 - land)); im = mix(im, (110, 150, 150), np.exp(-((dn - 290) / 9.) ** 2) * .16 * (1 - land)); im = mix(im, (240, 224, 196), np.clip(1 - d / 8, 0, 1) * .55 * (1 - land))
    for e, a in ((20, 150), (40, 100), (68, 62)): im = mix(im, INK, np.exp(-((d - e - (n2 - .5) * 10) / 1.25) ** 2) * (n3 > .40) * a / 255 * (1 - land))
    # Land: Wiese, Konfettisand, Saegemehl, roter Teppich
    soft = lambda m, s=4: ni.gaussian_filter(m, s)
    im = mix(im, (134, 150, 78), land * .92); im = mix(im, (186, 178, 100), land * np.clip((n1 - .45) * 3, 0, 1) * .5); im = mix(im, (78, 104, 54), land * np.clip(1 - (-c * S + (n2 - .5) * 50) / 46, 0, 1) * .5)
    im = mix(im, (226, 182, 108), land * soft(sand) * .92); im = mix(im, (168, 44, 36), land * soft(sch, 3) * .88 * (.8 + .4 * n2)); im = mix(im, (222, 186, 124), dry * soft(path) * np.clip(.55 + n2 * .7, 0, 1) * .92)
    fl = np.clip(-riv * 2, 0, 1) * land; im = mix(im, (60, 122, 138), fl * .92); im = mix(im, (150, 190, 188), fl * np.exp(-((riv + 2.0 + (n2 - .5) * 3) / .22) ** 2) * .5)
    dzx = ni.gaussian_filter(np.gradient(h, axis=1), 3) * S; dzz = ni.gaussian_filter(np.gradient(h, axis=0), 3) * S; sh = np.clip((-dzx * .5 - dzz * .8) * .35, -.55, .32) * dry; im = np.where(sh[..., None] < 0, mix(im, (74, 52, 50), np.clip(-sh, 0, 1)), mix(im, (246, 236, 206), np.clip(sh, 0, 1))); im *= (1 + (n3 - .5) * .16 * land)[..., None]
    # Tusche: Kuestenlinie, Ufer, Klippenschraffur
    lin = lambda f, w: np.exp(-(f / w) ** 2); im = mix(im, INK, np.clip(lin(c * S + (n2 - .5) * 4, 2.6 + 1.4 * n1), 0, 1) * .92 * (n3 > .22)); im = mix(im, INK, lin(riv * S + (n1 - .5) * 6, 2.2) * land * .85 * (n3 > .28))
    ink = kp.Ink(); red = kp.Ink(); s0 = np.hypot(*np.gradient(ni.gaussian_filter(hh, 1.0), q / S)); gy, gx_ = np.gradient(ni.gaussian_filter(hh, 1.2), q / S)
    ok = np.argwhere((s0 > 1.25) & (hh > .5) & (sc.kanal(gx, gz) > 1.5)); rng.shuffle(ok)
    used = np.zeros(s0.shape, bool)
    for j, i in ok:
        if used[max(0, j - 2):j + 3, max(0, i - 2):i + 3].any(): continue
        used[j, i] = True; v = np.array([-gx_[j, i], -gy[j, i]]); v /= np.linalg.norm(v) + 1e-6; x, y = (i + .5) * q, (j + .5) * q; L = rnd.uniform(7, 15); ink.line([(x - v[0] * L * .4, y - v[1] * L * .4), (x + v[0] * L, y + v[1] * L)], rnd.uniform(1.1, 2.0), .5, a=175)
    at = lambda f, x, z: float(f(np.array([[x]]), np.array([[z]]))[0, 0])
    k = 0
    while k < 900:                                                   # Grasbueschel
        x, z = rnd.uniform(-128, 128), rnd.uniform(-130, 90); m = sc.masks(np.array([[x]]), np.array([[z]])); k += 1
        if at(sc.coast, x, z) > -3 or at(sc.kanal, x, z) < 1.5 or max(a[0, 0] for a in m) > .2: continue
        x, y = P(x, z); [ink.line([(x + s * .4, y), (x + s, y - rnd.uniform(6, 11))], 1.1, .3, a=130) for s in (-5, 0, 5)]
    boxes = [(0, 0, 1080, 520), (2560, 1800, W, H), (0, 1950, 760, H), (2430, 0, W, 520)]; k = 0; cd = c * S
    while k < 105:
        x, y = rnd.uniform(60, W - 60), rnd.uniform(60, H - 60)
        if cd[int(y), int(x)] < 95 or any(a < x < e and b < y < f for a, b, e, f in boxes): continue
        k += 1; w = rnd.uniform(16, 30); [ink.line([(x + r * 13 - 8 + w * (t / 8 - 1), y + r * 11 - 7 * abs(math.sin(t / 8 * math.pi))) for t in range(17)], 1.5, .5, a=115) for r in range(rnd.choice((1, 2, 2, 3)))]
    # Schrift
    lab = Image.new("RGBA", (W, H), (0, 0, 0, 0)); from PIL import ImageDraw
    def write(t, x, y, f, s, col=INK, rot=0., sp=0, halo=0, a=238):
        f_ = kp.font(f, s); w = f_.getlength(t) + 60 + sp * len(t); hh_ = int(s * 1.8); l = Image.new("RGBA", (int(w), hh_), (0, 0, 0, 0)); dd = ImageDraw.Draw(l)
        for pas in ((1, 0) if halo else (0,)):
            cx = 30; rnd2 = np.random.default_rng(len(t))
            for ch in t: p = (cx, hh_ * .70 + rnd2.uniform(-1, 1) * s * .014); dd.text(p, ch, font=f_, fill=(236, 220, 184, 150) if pas else col + (a,), anchor="ls", stroke_width=halo if pas else 0, stroke_fill=(236, 220, 184, 150)); cx += f_.getlength(ch) + sp
        l = l.rotate(rot, Image.BICUBIC, True); lab.alpha_composite(l, (int(x - l.width / 2), int(y - l.height / 2)))
    write("Zirkus Absurdio", 640, 190, "Londrina", 172, (60, 44, 40), 1.2, 4); write("gezeichnet von Mira", 610, 322, "PatrickHand", 50, (92, 72, 62), 1.0); ink.line([(120, 276), (400, 270), (760, 268), (1130, 256)], 2.6, 1.8)
    for t, x, z, s, r in (("Festplatz", 28, 72, 68, 3), ("Riesenrad", -88, 62, 70, 4), ("Spiegelgarten", 88, 58, 70, -3), ("Kartenberg", -80, -28, 72, -3), ("Wagenlager", 4, -122, 70, -2), ("Trapezschlucht", 88, -106, 68, 3), ("Das große Zelt", 0, 19.5, 62, 0)): write(t, *P(x, z), "Londrina", s, INK, r, 2, 7)
    note = lambda t, x, z, r=0, s=46: write(t, *P(x, z), "PatrickHand", s, RED, r, 0, 5)
    note("Boot", 21, 113, 2); note("hier gab es immer", -146, -20, 4, 42); note("Zuckerwatte", -146, -14.5, 4, 42); note("erste Reihe sitzen!", 142, -14, -3, 42); note("nicht runterschauen", 140, -56, 3, 42); note("Hier schlafen", 44, -137, 2, 42); note("die Clowns", 44, -131.5, 2, 42)
    def arrow(p, w=2.4):
        cc = kp.smooth([P(*u) for u in p]); red.line(cc, w, .6); x, y = cc[-1]; a = math.atan2(y - cc[-8][1], x - cc[-8][0]); [red.line([(x, y), (x - 22 * math.cos(a + s), y - 22 * math.sin(a + s))], w, .3) for s in (.5, -.5)]
    arrow([(-126, -10), (-100, 0), (-60, 14), (-30, 36)]); arrow([(118, -12), (90, -8), (60, -10), (38, -16)]); arrow([(126, -62), (112, -66), (84, -70)]); arrow([(36, -127), (31, -118), (21, -107)])
    # Windrose: ein Stern in der Manege. Norden zeigt nach oben
    cx, cy = P(142, 92)
    for r, w in ((118, 3.4), (106, 1.6)): ink.line([(cx + (r + 5 * math.cos(16 * t)) * math.cos(t), cy + (r + 5 * math.cos(16 * t)) * math.sin(t)) for t in np.linspace(0, math.tau, 200)], w, .8)
    st_ = [(cx + (86 if a % 2 == 0 else 36) * math.cos(a * math.pi / 5 - math.pi / 2), cy + (86 if a % 2 == 0 else 36) * math.sin(a * math.pi / 5 - math.pi / 2)) for a in range(11)]; ink.line(st_, 2.6, .5); [ink.line([(cx, cy), q_], 1.3, .4) for q_ in st_[:10]]
    for a in range(4):
        t = a * math.pi / 2 - math.pi / 2; r = 190 if a == 0 else 158; qv = [(cx + 122 * math.cos(t + s * .17), cy + 122 * math.sin(t + s * .17)) for s in (-1, 1)]; tip = (cx + r * math.cos(t), cy + r * math.sin(t)); ink.line([qv[0], tip, qv[1]], 2.8, .8)
    for t, a, r in (("N", -1, 226), ("O", 0, 190), ("S", 1, 192), ("W", 2, 192)): write(t, cx + r * math.cos(a * math.pi / 2), cy + r * math.sin(a * math.pi / 2), "Londrina", 66 if t == "N" else 48)
    im = mix(im, INK, ink.arr() * (.80 + .4 * (n3 - .5))); im = mix(im, RED, red.arr() * .92); A = np.asarray(lab).astype(np.float32); im = im + (A[..., :3] - im) * (A[..., 3:] / 255 * np.clip(.88 + (n3 - .5) * .7, 0, 1)[..., None])
    # Gebrauchsspuren
    yy, xx = np.mgrid[0:H, 0:W]
    for ax, cc in ((xx, W / 3), (xx, W * 2 / 3), (yy, H / 2)): e = ax - cc + (n1 - .5) * 16; im *= (1 - .13 * np.exp(-((e - 3) / 5.) ** 2) + .10 * np.exp(-((e + 4) / 4.) ** 2))[..., None]; im = mix(im, (240, 226, 192), np.exp(-(e / 1.6) ** 2) * (n3 > .52) * .5)
    r = np.hypot(xx - 420, yy - 2080) + (n2 - .5) * 9; im = mix(im, (150, 62, 60), (np.exp(-((r - 138) / 5.) ** 2) * .40 + np.exp(-((r - 130) / 12.) ** 2) * .13) * np.clip((n1 - .25) * 2.4, 0, 1))
    ed0 = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy)); im = mix(im, (138, 96, 54), np.clip(1 - (ed0 + (n2 - .5) * 90) / 120, 0, 1) ** 2 * .6); al = np.clip((ed0 + (n3 - .5) * 26 + (n2 - .5) * 22 - 11) * .8, 0, 1)
    Image.fromarray(np.dstack([np.clip(im, 0, 255), al * 255]).astype(np.uint8), "RGBA").save(out); print("PAPIER", W, H)
if __name__ == "__main__": main(sys.argv[1])
