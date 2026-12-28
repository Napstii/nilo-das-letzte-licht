#!/usr/bin/env python3
"""Malt Miras Inselkarte (Papier fuer karte.py) aus den echten Leveldaten.  python3 blender/karte_papier.py ziel.png
Norden (-z) liegt rechts, damit die lange Inselkette ins Querformat passt."""
import json, math, os, random, sys
import numpy as np
import scipy.ndimage as ni
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import layout_common as lc
S = 16                                      # Pixel je Meter
Z0, X0, W, H = 26, -52, 196 * S, 120 * S    # linker Rand (z), oberer Rand (x)
INK = (52, 40, 38); RED = (158, 44, 28)
rnd = random.Random(5); rng = np.random.default_rng(5)
def P(x, z): return ((Z0 - z) * S, (x - X0) * S)
def fractal(h, w, base, octs=5, seed=1):
    r = np.random.default_rng(seed); o = np.zeros((h, w)); a = 1; t = 0
    for k in range(octs):
        n = max(2, int(base * 2 ** k)); g = r.random((n + 3, int(n * w / h) + 4)); o += a * ni.zoom(g, (h / (g.shape[0] - 3) , w / (g.shape[1] - 3)), order=3, grid_mode=False)[:h, :w]; t += a; a *= .5
    return o / t
def poly(isl, below=0., n=420):
    r = lc.outline(isl); return [P(isl["x"] + isl["rx"] * r(a) * lc.side_scale(isl, below) * math.cos(a), isl["z"] + isl["rz"] * r(a) * lc.side_scale(isl, below) * math.sin(a)) for a in (math.tau * k / n for k in range(n))]
def mask(ps):
    m = Image.new("L", (W, H), 0); [ImageDraw.Draw(m).polygon(p, fill=255) for p in ps]; return np.asarray(m).astype(np.float32) / 255
def mix(a, b, k): return a + (np.asarray(b, np.float32) - a) * k[..., None]
def font(n, s): return ImageFont.truetype(os.path.join(lc.ROOT, "assets", "fonts", n + ".ttf"), int(s))

class Ink:                                  # Tuschestrich: doppelt aufgeloest, wackelig, wechselnd dick
    def __init__(s): s.im = Image.new("L", (W * 2, H * 2), 0); s.d = ImageDraw.Draw(s.im)
    def line(s, p, w=3., wob=1.2, gap=0., a=235):
        q = []; ph = rnd.random() * 99
        for (x0, y0), (x1, y1) in zip(p, p[1:]):
            n = max(1, int(math.hypot(x1 - x0, y1 - y0) / 1.1))
            for k in range(n): t = k / n; q.append((x0 + (x1 - x0) * t, y0 + (y1 - y0) * t))
        q.append(p[-1]); on = True
        for i, (x, y) in enumerate(q):
            if gap and rnd.random() < gap / 4: on = not on
            if not on: continue
            u = i * .036 + ph; X = (x + wob * math.sin(u) + wob * .6 * math.sin(u * 2.7 + 1)) * 2; Y = (y + wob * math.cos(u * 1.13) + wob * .6 * math.sin(u * 2.1)) * 2; r = w * (1 + .32 * math.sin(u * .7 + 2) + .12 * rnd.random()); s.d.ellipse([X - r, Y - r, X + r, Y + r], fill=a)
    def arr(s): return np.asarray(s.im.resize((W, H), Image.LANCZOS)).astype(np.float32) / 255
def smooth(pts, n=24):
    o = []; q = [pts[0]] + list(pts) + [pts[-1]]
    for i in range(1, len(q) - 2):
        a, b, c, d = q[i - 1:i + 3]
        for k in range(n): t = k / n; o.append(tuple(.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t * t + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t ** 3) for j in (0, 1)))
    return o + [pts[-1]]

def main(out):
    L = lc.load(); I = {i["name"]: i for i in L["islands"]}; big = [i for i in L["islands"] if i["name"] != "huegel"]
    n1, n2, n3 = fractal(H, W, 3, 6, 1), fractal(H, W, 14, 5, 2), fractal(H, W, 60, 4, 3); fine = ni.gaussian_filter(rng.random((H, W)), .7)
    im = np.ones((H, W, 3), np.float32) * (226, 205, 163); im = mix(im, (196, 163, 112), np.clip((n1 - .42) * 2.2, 0, 1) * .55); im *= (1 + (n3 - .5) * .10 + (fine - .5) * .10)[..., None]
    # Meer: Aquarell, an der Kueste satt, nach aussen auslaufend, mit Farbraendern
    cliff = {i["name"]: (0 if i["sand"] > .5 else min(i["y"], 15) * .30 + .6) * S for i in L["islands"]}
    tops = {i["name"]: poly(i, .4) for i in L["islands"]}
    def hull(n): p = tops[n]; c = cliff[n]; return [[(x, y + c * k / 12) for x, y in p] for k in range(13)]
    land = mask([q for i in big for q in hull(i["name"])]); d = ni.distance_transform_edt(land < .5); dn = d + (n2 - .5) * 90 + (n1 - .5) * 160
    k = np.clip(1 - dn / 330, 0, 1) ** .8; im = mix(im, (112, 158, 158), k * .62 * (.75 + .5 * n2)); im = mix(im, (70, 118, 126), np.clip(1 - dn / 110, 0, 1) * .40)
    im = mix(im, (84, 128, 132), np.exp(-((dn - 318) / 9.) ** 2) * .13); im = mix(im, (236, 222, 188), np.clip(1 - d / 9, 0, 1) * .55)
    ink = Ink()
    for q, a in ((22, 150), (44, 100), (74, 62)): b = np.exp(-((d - q - (n2 - .5) * 10) / 1.25) ** 2) * (n3 > .40 - .0); im = mix(im, INK, b * a / 255)
    # Inseln: Klippe nach unten gezogen, darauf die gewaschene Flaeche
    for n in ["strand", "wiese", "huegel", "muehle", "nadel", "ruinen", "knopf", "turm"]:
        i = I[n]; p = tops[n]; top = mask([p]); al = mask(hull(n)); c = cliff[n]
        if c:
            e = np.clip(al - top, 0, 1); im = mix(im, (150, 124, 98), e * .88); im = mix(im, (92, 72, 66), e * np.clip((n2 - .35) * 1.5, 0, 1) * .6)
            m = len(p); 
            for j in range(0, m, 3):
                x, y = p[j]; x2, y2 = p[(j + 6) % m]
                if x2 < x and rnd.random() < .85: h = c * rnd.uniform(.35, .98); ink.line([(x, y + 3), (x + rnd.uniform(-3, 3), y + h)], rnd.uniform(1.3, 2.4), .8, a=170)
            lo = [(x, y + c) for (x, y), (x2, _) in zip(p, p[1:] + p[:1]) if x2 < x + .5 and y > i["x"] * S - X0 * S]; lo.sort(key=lambda q: -q[0]); ink.line(lo, 3.0, .8)
            for e in (lo[0], lo[-1]): ink.line([e, (e[0], e[1] - c)], 2.8, .8)
        inside = ni.distance_transform_edt(top > .5); base = (214, 184, 124) if i["sand"] > .5 else (150, 164, 92); im = mix(im, base, top * .86)
        dark = (182, 148, 92) if i["sand"] > .5 else (104, 128, 66); im = mix(im, dark, top * np.clip(1 - (inside + (n2 - .5) * 50) / 46, 0, 1) * .55); im = mix(im, (206, 196, 122) if i["sand"] < .5 else (232, 208, 152), top * np.clip((n1 - .45) * 3, 0, 1) * .5); im *= (1 + (n3 - .5) * .16 * top)[..., None]
        if n == "strand":                   # Grasfleck auf dem Strand
            g = mask([[P(i["x"] + 8.5 * math.cos(a) * (1 + .12 * math.sin(3 * a)), i["z"] - .5 + 7 * math.sin(a) * (1 + .1 * math.sin(5 * a + 1))) for a in np.linspace(0, math.tau, 90)]]); im = mix(im, (150, 164, 92), ni.gaussian_filter(g, 5) * .75 * (.7 + .6 * n2))
        ink.line(p + p[:1], 3.4, 1.5)
        for _ in range(int(i["rx"] * i["rz"] * (.32 if i["sand"] < .5 else .10))):      # Grasbueschel
            a = rnd.random() * math.tau; q = math.sqrt(rnd.random()) * .84; x, y = P(i["x"] + i["rx"] * q * math.cos(a), i["z"] + i["rz"] * q * math.sin(a))
            for s in (-5, 0, 5): ink.line([(x + s * .4, y), (x + s, y - rnd.uniform(6, 11))], 1.1, .3, a=140)
    # Trampelpfade
    pth = Image.new("L", (W, H), 0); dp = ImageDraw.Draw(pth)
    for q in L["paths"]: c = smooth([P(x, z) for x, z in q]); [dp.ellipse([x - 13, y - 13, x + 13, y + 13], fill=255) for x, y in c]
    pm = ni.gaussian_filter(np.asarray(pth).astype(np.float32) / 255, 3) * np.clip(.4 + n2, 0, 1); im = mix(im, (216, 186, 132), pm * .85)
    # Wellen und Moewen
    free = lambda x, y, r=70: 60 < x < W - 60 and 60 < y < H - 60 and d[int(y), int(x)] > r
    boxes = [(80, 70, 1230, 420), (2330, 1370, 3050, 1860), (760, 1440, 1330, 1830), (1220, 640, 1790, 800), (170, 1110, 1010, 1300), (1440, 320, 1800, 460), (1640, 1580, 2160, 1800), (2390, 250, 3050, 360), (2390, 1200, 2840, 1330)]
    k = 0
    while k < 120:
        x, y = rnd.uniform(60, W - 60), rnd.uniform(60, H - 60)
        if not free(x, y, 100) or any(a - 40 < x < c + 40 and b - 30 < y < e + 30 for a, b, c, e in boxes): continue
        k += 1; w = rnd.uniform(16, 30)
        for r in range(rnd.choice((1, 2, 2, 3))): ox = r * 13 - 8; ink.line([(x + ox + w * (t / 8 - 1), y + r * 11 - 7 * abs(math.sin(t / 8 * math.pi))) for t in range(17)], 1.5, .5, a=120)
    for x, y, s in ((1520, 230, 1.), (1620, 190, .7), (2200, 1330, 1.), (640, 1150, .8), (700, 1190, .6)):
        for q in (-1, 1): ink.line([(x + q * s * t * 5, y - s * (22 * math.sin(t / 8 * 2.4))) for t in range(9)], 2.2, .4)
    # Bleistift-Route: was noch kommt
    lab = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    def write(t, x, y, f, s, col=INK, rot=0., sp=0, anchor="mm", a=235):
        f_ = font(f, s); b = f_.getbbox(t, anchor="ls"); w = b[2] + 40 + sp * len(t); h = int(s * 1.7); l = Image.new("RGBA", (int(w), h), (0, 0, 0, 0)); dd = ImageDraw.Draw(l); cx = 20
        for ch in t: dd.text((cx, h * .72 + rnd.uniform(-1, 1) * s * .014), ch, font=f_, fill=col + (a,), anchor="ls"); cx += f_.getlength(ch) + sp
        l = l.rotate(rot, Image.BICUBIC, True); lab.alpha_composite(l, (int(x - l.width / 2), int(y - l.height / 2)))
    # Titel und Schriften
    write("Miras Inseln", 655, 205, "Londrina", 196, (60, 44, 40), 1.2, 5)
    write("abgelaufen und aufgemalt, Maßstab ungefähr", 650, 345, "PatrickHand", 52, (92, 72, 62), 1.0)
    ink.line([(130, 298), (400, 292), (800, 288), (1180, 278)], 2.6, 1.8)
    for t, x, y, s, r in (("Strand", 352, 1168, 84, 2), ("Wiese", 850, 1248, 84, -2), ("Mühle", 905, 1500, 84, 3), ("Nadel", 1690, 1752, 76, -3), ("Alte Mauern", 1945, 1632, 84, 2), ("Knopfinsel", 1625, 395, 80, 3), ("Leuchtturm", 2610, 1262, 92, -1)): write(t, x, y, "Londrina", s, INK, r, 2)
    note = lambda t, x, y, r=0, s=50: write(t, x, y, "PatrickHand", s, RED, r)
    note("Bommel. Schläft meistens.", 2720, 305, 2)
    note("Klingel nicht ölen,", 1500, 700, -3); note("sonst hört man sie nicht", 1505, 750, -3)
    note("Stift bitte liegen lassen!", 1060, 1790, -2); note("Boot", 200, 520, -5, 54)
    red = Ink()
    def arrow(p, w=2.4):
        c = smooth(p); red.line(c, w, .6); x, y = c[-1]; a = math.atan2(y - c[-8][1], x - c[-8][0]); [red.line([(x, y), (x - 22 * math.cos(a + s), y - 22 * math.sin(a + s))], w, .3) for s in (.5, -.5)]
    arrow([(2560, 340), (2500, 430), (2510, 560)]); arrow([(1705, 790), (1790, 812), (1852, 900)]); arrow([(1300, 1765), (1370, 1690), (1420, 1605)]); arrow([(205, 552), (215, 590), (250, 640)])
    # Der Weg, mit Bleistift vorgezeichnet
    way = [(0, 9), (1, 2), (0, -8), (0, -19), (-2, -27), (6, -31), (15, -39), (31.5, -44.6), (37, -50), (44, -57), (50, -65), (48.2, -68.4), (36.3, -80.5), (24, -84), (12, -88), (5, -92), (-19, -94), (-26, -97), (-22, -102), (-8, -121), (-5, -130), (-4, -138)]
    c = smooth([P(x, z) for x, z in way], 40); run = 0; seg = []
    for a, b in zip(c, c[1:]):
        run += math.hypot(b[0] - a[0], b[1] - a[1]); seg.append(a)
        if run > 26: 
            ink.line(seg[:max(2, int(len(seg) * .62))], 3.2, .6, a=225); seg = []; run = 0
    # Windrose: ein Mantelknopf. Norden zeigt nach rechts
    cx, cy = 2700, 1600
    for r, w in ((150, 3.4), (138, 1.6), (92, 2.2)): ink.line([(cx + r * math.cos(t), cy + r * math.sin(t)) for t in np.linspace(0, math.tau, 90)], w, 1.2)
    for a in range(4): t = a * math.pi / 2 + math.pi / 4; ink.line([(cx + 34 * math.cos(t) + 13 * math.cos(u), cy + 34 * math.sin(t) + 13 * math.sin(u)) for u in np.linspace(0, math.tau, 24)], 2.6, .4)
    for a in range(4):
        t = a * math.pi / 2; r = 232 if a == 0 else 196; q = [(cx + 150 * math.cos(t + s * .16), cy + 150 * math.sin(t + s * .16)) for s in (-1, 1)]; tip = (cx + r * math.cos(t), cy + r * math.sin(t)); ink.line([q[0], tip, q[1]], 2.8, .8)
        if a == 0: [ink.line([(q[0][0] + (tip[0] - q[0][0]) * k, q[0][1] + (tip[1] - q[0][1]) * k), (q[1][0] + (tip[0] - q[1][0]) * k, q[1][1] + (tip[1] - q[1][1]) * k)], 2.4, .4) for k in np.linspace(0, .92, 12)]
    for t, a, r in (("N", 0, 275), ("O", 1, 236), ("S", 2, 236), ("W", 3, 236)): write(t, cx + r * math.cos(a * math.pi / 2), cy + r * math.sin(a * math.pi / 2), "Londrina", 74 if t == "N" else 54)
    im = mix(im, INK, ink.arr() * (.80 + .4 * (n3 - .5))); im = mix(im, RED, red.arr() * .92)
    A = np.asarray(lab).astype(np.float32); im = im + (A[..., :3] - im) * (A[..., 3:] / 255 * np.clip(.86 + (n3 - .5) * .7, 0, 1)[..., None])
    # Gebrauchsspuren: Falten, Teerand, dunkler Rand
    yy, xx = np.mgrid[0:H, 0:W]
    for ax, c in ((xx, W / 3), (xx, W * 2 / 3), (yy, H / 2)): e = ax - c + (n1 - .5) * 16; im *= (1 - .13 * np.exp(-((e - 3) / 5.) ** 2) + .10 * np.exp(-((e + 4) / 4.) ** 2))[..., None]; im = mix(im, (240, 226, 192), np.exp(-(e / 1.6) ** 2) * (n3 > .52) * .5)
    r = np.hypot(xx - 1180, yy - 1700) + (n2 - .5) * 9; im = mix(im, (120, 78, 40), (np.exp(-((r - 150) / 5.) ** 2) * .42 + np.exp(-((r - 141) / 12.) ** 2) * .14) * np.clip((n1 - .25) * 2.4, 0, 1))
    ed = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy)) + (n2 - .5) * 90; im = mix(im, (138, 96, 54), np.clip(1 - ed / 120, 0, 1) ** 2 * .6)
    tear = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy)) + (n3 - .5) * 26 + (n2 - .5) * 22 - 11; al = np.clip(tear * .8, 0, 1)
    o = np.dstack([np.clip(im, 0, 255), al * 255]).astype(np.uint8); Image.fromarray(o, "RGBA").save(out); print("PAPIER", W, H)
if __name__ == "__main__": main(sys.argv[1])
