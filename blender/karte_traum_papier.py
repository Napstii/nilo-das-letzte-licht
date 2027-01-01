#!/usr/bin/env python3
"""Naeht die Karte vom Schlummerland: eine Steppdecke mit aufgenaehten Inseln und gestickter Schrift (Stoff fuer karte_traum.py).
python3 blender/karte_traum_papier.py ziel.png      Norden oben, Umrisse und Hoehen aus traum_common; daneben liegt ziel_hoch.png mit der Fadenhoehe."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, scipy.ndimage as ni
from PIL import Image, ImageDraw
import karte_papier as kp, traum_common as tc
S = 8; XL, ZT = -186, -196; BR, HO = 380, 364; W, H = BR * S, HO * S; kp.S, kp.W, kp.H = S, W, H; rng = np.random.default_rng(12); mix = kp.mix
def P(x, z): return ((x - XL) * S, (z - ZT) * S)
def maske(pts): m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).polygon([P(*p) for p in pts], fill=255); return np.asarray(m) > 127
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); X, Z = xx / S + XL, yy / S + ZT
WEB = (.5 + .5 * np.sin(xx * 2.2)) * (.5 + .5 * np.sin(yy * 2.2 + np.pi * ((xx // 3) % 2)))
def muster(art, g, a, k=1., dreh=0.):
    """Stoff: Grundfarbe g, Musterfarbe a, k = Groesse"""
    u, v = (X * math.cos(dreh) + Z * math.sin(dreh)) / k, (-X * math.sin(dreh) + Z * math.cos(dreh)) / k; f = np.ones((H, W, 3), np.float32) * np.array(g, np.float32); q = np.zeros((H, W), np.float32)
    if art == "punkt": fu, fv = (u + .5 * (np.floor(v) % 2)) % 1 - .5, v % 1 - .5; q = np.clip((.24 - np.hypot(fu, fv)) * 14, 0, 1)
    elif art == "karo": q = ((u % 1) < .5).astype(np.float32) * .5 + ((v % 1) < .5).astype(np.float32) * .5
    elif art == "streif": q = ((u % 1) < .5).astype(np.float32)
    elif art == "schotten": q = ((u % 1) < .34) * .45 + ((v % 1) < .34) * .45 + (np.abs(u % 1 - .66) < .035) * .4 + (np.abs(v % 1 - .66) < .035) * .4
    elif art in ("stern", "blume"):
        fu, fv = (u + .5 * (np.floor(v) % 2)) % 1 - .5, v % 1 - .5; w = np.arctan2(fv, fu) + np.floor(u) * 1.3; r = np.hypot(fu, fv)
        q = np.clip(((.13 + .10 * np.cos(5 * w)) - r) * 16, 0, 1) if art == "stern" else np.clip(((.17 + .06 * np.cos(5 * w)) - r) * 16, 0, 1) * (r > .05)
    return mix(f, a, q * (.9 if art != "karo" else .7))
class Faden:
    """Sammelt Stiche: Farbe, Deckung und Hoehe"""
    def __init__(s): s.b = Image.new("RGBA", (W, H), (0, 0, 0, 0)); s.h = Image.new("L", (W, H), 0); s.d = ImageDraw.Draw(s.b); s.e = ImageDraw.Draw(s.h)
    def stich(s, x0, y0, x1, y1, c, w=5):
        k = rng.uniform(.88, 1.1); c_ = tuple(int(min(255, q * k)) for q in c); dx, dy = x1 - x0, y1 - y0; l = math.hypot(dx, dy) or 1; ox, oy = dy / l * w * .28, -dx / l * w * .28
        s.d.line((x0 + 2, y0 + 3, x1 + 2, y1 + 3), fill=(20, 14, 40, 120), width=w + 1); s.d.line((x0, y0, x1, y1), fill=(*c_, 255), width=w); s.d.line((x0 + ox, y0 + oy, x1 + ox, y1 + oy), fill=(*(min(255, int(q * 1.18 + 14)) for q in c_), 255), width=max(1, w // 3)); s.e.line((x0, y0, x1, y1), fill=255, width=w)
def laufe(pts, schritt):
    """Gleichmaessige Punkte auf einem Linienzug (Bildpunkte)"""
    q = np.array(pts, float); d = np.concatenate([[0], np.cumsum(np.hypot(*(np.diff(q, axis=0)).T))]); n = max(2, int(d[-1] / schritt)); s = np.linspace(0, d[-1], n); return np.stack([np.interp(s, d, q[:, 0]), np.interp(s, d, q[:, 1])], -1)
def main(out):
    n1, n2, n3 = kp.fractal(H, W, 4, 5, 61), kp.fractal(H, W, 16, 4, 62), kp.fractal(H, W, 70, 3, 63); hoch = np.zeros((H, W), np.float32); F = Faden()
    # Grund: Flicken zu 31 Metern in Nachtblau und Violett, dazwischen Steppnaehte
    C = 31.; gx, gz = np.floor((X - XL) / C).astype(int), np.floor((Z - ZT) / C).astype(int); im = np.zeros((H, W, 3), np.float32); arten = [("punkt", 3.4), ("stern", 5.2), ("karo", 4.2), ("uni", 1.), ("streif", 2.6), ("schotten", 8.), ("stern", 7.4), ("uni", 1.)]
    grund = [((52, 58, 112), (92, 102, 164)), ((70, 58, 118), (120, 104, 172)), ((44, 64, 118), (86, 116, 176)), ((82, 66, 122), (136, 112, 172)), ((58, 72, 130), (196, 190, 150))]; fach = {}
    wahl = np.array([[(i * 3 + j * 5 + (i * j) % 3) % 8 for i in range(14)] for j in range(14)]); farb = np.array([[(i + j * 2 + (i * j) % 4) % 5 for i in range(14)] for j in range(14)])
    for a in range(8):
        for c in range(5):
            m = (wahl[gz, gx] == a) & (farb[gz, gx] == c)
            if m.any(): t = muster(arten[a][0], *grund[c], arten[a][1], .785 if a in (2, 5) else 0.); im[m] = t[m]
    naht = np.minimum(np.minimum((X - XL) % C, C - (X - XL) % C), np.minimum((Z - ZT) % C, C - (Z - ZT) % C)); hoch += np.clip(naht / 9., 0, 1) ** .5 * .55; im *= (.62 + .42 * np.clip(naht / 5., 0, 1) ** .5)[..., None]
    for i in range(1, int(BR / C) + 1):
        for z in np.arange(1, HO, 2.5): x = i * C * S; F.stich(x + 7, z * S, x + 7, (z + 1.5) * S, (206, 206, 232), 4)
    for j in range(1, int(HO / C) + 1):
        for x in np.arange(1, BR, 2.5): y = j * C * S; F.stich(x * S, y + 7, (x + 1.5) * S, y + 7, (206, 206, 232), 4)
    def auflegen():                                                  # alle bisherigen Stiche festnaehen, was danach kommt, liegt darueber
        nonlocal im, hoch, F
        k = np.asarray(F.b.getchannel("A")).astype(np.float32)[..., None] / 255.; im = im * (1 - k) + np.asarray(F.b.convert("RGB")).astype(np.float32) * k; hoch = np.where(np.asarray(F.h) > 127, hoch + .5, hoch).astype(np.float32); F = Faden()
    auflegen()
    # Wolken aus hellem Fleece unter jeder Insel: lauter Bogen am Rand
    wm = Image.new("L", (W, H), 0); wd = ImageDraw.Draw(wm)
    for n in tc.ISL:
        q = tc.versetzt(tc.rand(n, .8), -3.2); L = laufe([P(*p) for p in list(q) + [q[0]]], 7.2 * S)
        wd.polygon([P(*p) for p in q], fill=255)
        for x, y in L[:-1]: r = rng.uniform(4.6, 6.4) * S; wd.ellipse((x - r, y - r, x + r, y + r), fill=255)
    wm = np.asarray(wm) > 127; wr = ni.distance_transform_edt(wm); aus = ni.distance_transform_edt(~wm); im *= (1 - .5 * np.exp(-aus / 16.) * ~wm)[..., None]; fl = np.ones((H, W, 3), np.float32) * (214, 220, 240) * (.90 + .16 * n3 + .05 * (rng.random((H, W)) - .5))[..., None]; fl *= (.72 + .28 * np.clip(wr / 20., 0, 1) ** .6)[..., None]
    im = np.where(wm[..., None], fl, im); hoch = np.where(wm, .7 + .35 * np.clip(wr / 26., 0, 1) ** .5 + .1 * n3, hoch)
    # Inseln: je Gegend ein Stoff
    ST = {0: ("blume", (238, 220, 206), (222, 128, 138), 4.6, .3), 1: ("punkt", (150, 200, 156), (236, 244, 224), 3.0, 0.), 2: ("karo", (244, 204, 112), (232, 150, 92), 5.0, 0.), 3: ("streif", (196, 176, 220), (236, 226, 240), 3.2, .785), 4: ("stern", (86, 108, 178), (250, 220, 120), 5.4, 0.), 5: ("schotten", (136, 122, 156), (92, 78, 118), 7.5, .2), 6: ("punkt", (232, 150, 172), (252, 226, 160), 3.6, 0.)}
    FD = {0: (196, 86, 104), 1: (74, 132, 92), 2: (200, 98, 52), 3: (122, 92, 170), 4: (250, 214, 110), 5: (226, 214, 236), 6: (255, 240, 220)}; TD = {0: ("punkt", (246, 186, 178), (255, 240, 232), 2.6), 1: ("karo", (120, 178, 130), (188, 222, 170), 4.), 3: ("punkt", (164, 138, 204), (236, 226, 240), 2.4), 4: ("punkt", (116, 138, 204), (240, 236, 220), 3.), 5: ("punkt", (110, 96, 136), (170, 154, 190), 2.8)}
    def aufnaehen(pts, stoff, faden, dicke=.55, steg=1.25, lang=1.15):
        nonlocal im, hoch
        m = maske(pts); b = [int(v) for v in (*P(min(p[0] for p in pts), min(p[1] for p in pts)), *P(max(p[0] for p in pts), max(p[1] for p in pts)))]; s = np.s_[max(0, b[1] - 60):b[3] + 60, max(0, b[0] - 60):b[2] + 60]; mm = m[s]; i = ni.distance_transform_edt(mm); a = ni.distance_transform_edt(~mm)
        im[s] *= (1 - .42 * np.exp(-np.maximum(a - 1, 0) / 10.) * ~mm)[..., None]; t = stoff[s] * (.80 + .22 * np.clip(i / 16., 0, 1) ** .6)[..., None] * (1 + .09 * (WEB[s] - .5) + .10 * (n2[s] - .5))[..., None]; im[s] = np.where(mm[..., None], t, im[s]); hoch[s] = np.where(mm, hoch[s] * 0 + 1.05 + dicke * np.clip(i / 18., 0, 1) ** .5 + .06 * n2[s], hoch[s])
        q = [P(*p) for p in list(pts) + [pts[0]]]; L = laufe(q, steg * S); c = np.mean(L, 0); N = np.roll(L, -1, 0) - np.roll(L, 1, 0); N = np.stack([-N[:, 1], N[:, 0]], -1); N /= np.maximum(np.hypot(*N.T), 1e-6)[:, None]
        if np.mean(np.sum(N * (c - L), 1)) < 0: N = -N
        for (x, y), (u, v) in zip(L, N): F.stich(x - u * 2, y - v * 2, x + u * lang * S, y + v * lang * S, faden, 5)                     # Festonstich
    for n, i in tc.ISL.items():
        z = i["zone"]; a = ST[z]; aufnaehen(tc.rand(n, .8), muster(*a), FD[z])
        for P_ in tc.terrassen(n): aufnaehen(P_, muster(*TD.get(z, TD[0])), FD[z], .8, 1.2, .9)
    # Rodelbahn: blaues Satinband, darunter bleibt alles liegen
    r = [(a, c) for a, b, c in tc.rodel(10)]; rl = laufe([P(*p) for p in r], 2.); band = Image.new("L", (W, H), 0); ImageDraw.Draw(band).line([tuple(p) for p in rl], fill=255, width=int(3.6 * S), joint="curve"); bm = np.asarray(band) > 127; bi = ni.distance_transform_edt(bm); ba = ni.distance_transform_edt(~bm); im *= (1 - .45 * np.exp(-ba / 9.) * ~bm)[..., None]
    gl = .5 + .5 * np.sin(bi / 14. * 3.1 + 1.0 + n1 * 2); im = np.where(bm[..., None], np.array((132, 190, 232), np.float32) * (.74 + .42 * gl)[..., None], im); hoch = np.where(bm, 1.75 + .25 * np.clip(bi / 8, 0, 1), hoch)
    for k in range(0, len(rl) - 6, 11):
        u = rl[min(k + 6, len(rl) - 1)] - rl[k]; l = np.hypot(*u) or 1; v = np.array((-u[1], u[0])) / l
        for s_ in (-1, 1): e = rl[k] + v * s_ * 1.35 * S; F.stich(*e, *(e + u / l * 9), (248, 250, 255), 4)
    # Wege: schmales Satinband mit Steppstich
    for n, lst in tc.PATHS.items():
        for p in lst:
            q = laufe([P(*t) for t in tc.weich(p)], 2.); b_ = Image.new("L", (W, H), 0); ImageDraw.Draw(b_).line([tuple(t) for t in q], fill=255, width=int(2.5 * S), joint="curve"); m = (np.asarray(b_) > 127) & maske(tc.rand(n, .8)); d = ni.distance_transform_edt(m); c = {"ufer": (246, 236, 214), "schaf": (240, 226, 178), "mond": (236, 226, 190), "bett": (250, 226, 150), "alb": (190, 176, 204)}[n]; im = np.where(m[..., None], np.array(c, np.float32) * (.80 + .22 * np.clip(d / 8, 0, 1))[..., None], im); hoch = np.where(m, 1.8, hoch)
            for k in range(4, len(q) - 6, 13):
                if m[min(H - 1, int(q[k][1])), min(W - 1, int(q[k][0]))]: F.stich(*q[k], *q[min(k + 5, len(q) - 1)], (170, 130, 120), 4)
    # Himmelstreppe: goldene Sprossen vom Treppenhaus hinauf zum Bett
    for k in range(13):
        z = -62. - k * 2.15; (x0, y0), (x1, y1) = P(-3.2 + .05 * k, z), P(3.2 - .05 * k, z); q = np.array([(x0, y0 - 7), (x1, y0 - 7), (x1, y0 + 7), (x0, y0 + 7)]); m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).polygon([tuple(t) for t in q], fill=255); s_ = np.s_[int(y0) - 30:int(y0) + 30, int(x0) - 30:int(x1) + 30]; b_ = np.asarray(m)[s_] > 127; a_ = ni.distance_transform_edt(~b_); i_ = ni.distance_transform_edt(b_)
        im[s_] *= (1 - .45 * np.exp(-a_ / 6.) * ~b_)[..., None]; im[s_] = np.where(b_[..., None], np.array((250, 206, 96), np.float32) * (.80 + .25 * np.clip(i_ / 5., 0, 1))[..., None], im[s_]); hoch[s_] = np.where(b_, 1.9, hoch[s_])
    # Kissenbruecken: kleine Flicken in einer Reihe
    fb = [(238, 176, 190), (250, 224, 150), (168, 206, 232), (190, 224, 176), (214, 190, 236), (250, 240, 226)]; k0 = 0
    for n in tc.BRK:
        (ax, _, az), (bx, _, bz) = tc.bruecken_ende(n); L = math.hypot(bx - ax, bz - az); ux, uz = (bx - ax) / L, (bz - az) / L; m = max(3, int(L / 4.1))
        for i in range(m + 1):
            t = i / m; cx, cz = ax + ux * L * t, az + uz * L * t; w = 1.85; r = rng.normal(0, .07); ca, sa = math.cos(r), math.sin(r); e = [((a * ca - b * sa), (a * sa + b * ca)) for a, b in ((-w, -w), (w, -w), (w, w), (-w, w))]; q = [(cx + a * ux - b * uz, cz + a * uz + b * ux) for a, b in e]; c = fb[(i + k0) % 6]; aufnaehen(q, np.ones((H, W, 3), np.float32) * np.array(c, np.float32), tuple(int(v * .62) for v in c), 1., .95, .42)
        k0 += 2
    # Schrift: Plattstich, schraege Faeden in der Buchstabenform, aussen ein dunkler Umriss
    def sticke(t, x, z, gr, c, font="LilitaOne", rot=0., rand=(40, 30, 74), sp=3):
        nonlocal im, hoch
        fo = kp.font(font, gr); w = int(sum(fo.getlength(a) + sp for a in t)) + 80; h = int(gr * 1.7); m = Image.new("L", (w, h), 0); d = ImageDraw.Draw(m); cx = 40
        for a in t: d.text((cx, h * .70), a, font=fo, fill=255, anchor="ls"); cx += fo.getlength(a) + sp
        m = np.asarray(m.rotate(rot, Image.BICUBIC, True)) / 255.; h, w = m.shape; x0, y0 = int(P(x, z)[0] - w / 2), int(P(x, z)[1] - h / 2); s = np.s_[y0:y0 + h, x0:x0 + w]; f = m > .5; a = ni.distance_transform_edt(~f); i = ni.distance_transform_edt(f); yy_, xx_ = np.mgrid[0:h, 0:w]; fd = .5 + .5 * np.sin((xx_ * .55 + yy_) * 1.25 + 2.2 * ni.gaussian_filter(rng.random((h, w)), 5) * 4)
        u = np.clip((7.5 - a) * .8, 0, 1) * ~f; im[s] = mix(im[s], rand, np.clip(u + .0, 0, 1) * (.82 + .18 * (fd > .4))); k = (.72 + .30 * fd) * (.84 + .20 * np.clip(i / 7., 0, 1)); im[s] = im[s] * (1 - m[..., None]) + np.array(c, np.float32) * k[..., None] * m[..., None]; hoch[s] = np.maximum(hoch[s], (1.9 + .7 * np.clip(i / 8, 0, 1) + .25 * fd) * f + 1.6 * (u > .5))
    def schild(x0, z0, x1, z1, c, faden):
        q = [(x0 + 3, z0), (x1 - 3, z0), (x1, z0 + 3), (x1, z1 - 3), (x1 - 3, z1), (x0 + 3, z1), (x0, z1 - 3), (x0, z0 + 3)]; aufnaehen(q, np.ones((H, W, 3), np.float32) * np.array(c, np.float32) * (.96 + .08 * WEB)[..., None], faden, .7, 1.6, 1.3)
    schild(-180, -190, -62, -154, (244, 234, 214), (196, 86, 104)); auflegen(); sticke("Schlummerland", -121, -175.5, 112, (186, 72, 100), "LilitaOne", 0., (84, 40, 70), 4); sticke("genäht von Lotte und Lina", -121, -160.5, 62, (92, 76, 140), "CaveatBrush", 0., (226, 214, 196), 1)
    weiss = (252, 246, 232); gelb = (255, 222, 124)
    for t, x, z, g, r in (("Kissenufer", -3, 120.5, 82, 0), ("Schafweide", 112, 74, 82, 0), ("Kinderzimmer", -109, 59.5, 78, 0), ("Treppenhaus", 0, -5.5, 70, 0), ("Mondwerft", 112, -45.5, 78, 0), ("Albtraum-Ecke", -109, -47.5, 74, 0), ("Himmelbett", 0, -97.0, 80, 0)): sticke(t, x, z, g, weiss, "LilitaOne", r)
    for t, x, z, g, r in (("Boot", -24, 143, 62, 4), ("nur nachts!", -72, 138, 58, 3), ("Nicht wecken!", 166, 92, 56, -2), ("Rodelbahn", -73, -128, 58, 64), ("Festhalten!", 73, -30, 52, 0), ("pssst ...", 66, -112, 58, -4)): sticke(t, x, z, g, gelb, "CaveatBrush", r, (40, 30, 74), 1)
    # Windrose: ein Knopf mit vier Loechern
    cx, cy = P(160, 134); r = np.hypot(xx - cx, yy - cy); q = 9.5 * S; im *= (1 - .5 * np.exp(-np.maximum(r - q, 0) / 12) * (r > q))[..., None]; b = r < q; kn = np.array((226, 92, 88), np.float32) * (.80 + .25 * np.clip((q - r) / 10, 0, 1) - .16 * (np.abs(r - q * .76) < 5) + .10 * np.clip(-(xx - cx + yy - cy) / q, -1, 1))[..., None]; lo = np.zeros_like(b)
    for a in (-1, 1):
        for c in (-1, 1): lo |= np.hypot(xx - cx - a * q * .24, yy - cy - c * q * .24) < q * .11
    im = np.where(b[..., None], np.where(lo[..., None], (50, 20, 40), kn), im); hoch = np.where(b, np.where(lo, .6, 2.6 + .3 * np.clip((q - r) / 9, 0, 1)), hoch)
    for a in (-1, 1): F.stich(cx - q * .24, cy - a * q * .24, cx + q * .24, cy + a * q * .24, (250, 236, 210), 9)
    sticke("N", 160, 119.5, 92, weiss); im = np.clip(im, 0, 255)
    # Faeden obenauf, dann die eingefasste Kante
    auflegen()
    ed = np.minimum(np.minimum(xx, W - 1 - xx), np.minimum(yy, H - 1 - yy)) + (n1 - .5) * 6; rd = ed < 5.5 * S; sch = .5 + .5 * np.sin((xx + yy) / 16.); ef = np.array((206, 84, 112), np.float32) * (.80 + .14 * (sch > .5) + .22 * np.sin(np.clip(ed / (5.5 * S), 0, 1) * math.pi))[..., None]; im *= (1 - .45 * np.exp(-np.maximum(ed - 5.5 * S, 0) / 9) * ~rd)[..., None]; im = np.where(rd[..., None], ef, im); hoch = np.where(rd, 1.0 + 1.1 * np.sin(np.clip(ed / (5.5 * S), 0, 1) * math.pi), hoch)
    im *= (1 + .07 * (WEB - .5) + .05 * (rng.random((H, W)) - .5))[..., None]; al = np.clip((ed - 2) * .8, 0, 1)
    Image.fromarray(np.dstack([np.clip(im, 0, 255), al * 255]).astype(np.uint8), "RGBA").save(out); h = ni.gaussian_filter(hoch, 1.2); Image.fromarray(np.clip(h / 3.6 * 255, 0, 255).astype(np.uint8)).save(out[:-4] + "_hoch.png"); print("DECKE", W, H, float(hoch.max()))
if __name__ == "__main__": main(sys.argv[1])
