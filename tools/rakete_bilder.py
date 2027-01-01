#!/usr/bin/env python3
"""Bilder fuer den Steuerraum und Miras Zeichenbrett: Bauplan, Sternkarte, Gemaelde der Insel (aus einem Bild im Spiel, wie mit dem Pinsel gemalt).
python3 tools/rakete_bilder.py [bild_der_insel.png]"""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); Z = "assets/textures/"; r = np.random.default_rng(4)
def F(n, g): return ImageFont.truetype("assets/fonts/" + n, g)
HAND = "PatrickHand.ttf"
def rau(w, h, k, seed=1): q = np.random.default_rng(seed).random((max(2, h // k), max(2, w // k))); return np.asarray(Image.fromarray((q * 255).astype("uint8")).resize((w, h), Image.BICUBIC), float) / 255
def zitter(d, pts, f, b=3, zu=False, a=1.6):
    """Linie wie mit der Hand gezogen"""
    if zu: pts = pts + [pts[0]]
    q = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]): n = max(2, int(math.hypot(x1 - x0, y1 - y0) / 16)); q += [(x0 + (x1 - x0) * i / n + r.normal(0, a * .5), y0 + (y1 - y0) * i / n + r.normal(0, a * .5)) for i in range(n)]
    d.line(q + [pts[-1]], fill=f, width=b, joint="curve")
def pfeil(d, a, b, f): zitter(d, [a, b], f, 2); w = math.atan2(b[1] - a[1], b[0] - a[0]); [d.line([b, (b[0] - 14 * math.cos(w + s), b[1] - 14 * math.sin(w + s))], fill=f, width=2) for s in (-.5, .5)]
def bauplan():
    W, H = 1280, 820; im = Image.new("RGB", (W, H), (24, 62, 118)); d = ImageDraw.Draw(im, "RGBA"); w = (232, 240, 248, 235); g = (255, 226, 130, 240)
    for x in range(0, W, 41): d.line([(x, 0), (x, H)], fill=(255, 255, 255, 34 if x % 205 else 62), width=1)
    for y in range(0, H, 41): d.line([(0, y), (W, y)], fill=(255, 255, 255, 34 if y % 205 else 62), width=1)
    zitter(d, [(26, 26), (W - 26, 26), (W - 26, H - 26), (26, H - 26)], w, 3, True)
    X, Y = 590, 632; k = 17.3; P = lambda a, b: (X + a * k, Y - b * k)
    zitter(d, [P(-4, 0), P(-2.8, 23), P(2.8, 23), P(4, 0)], w, 4, True)                                                  # Turm
    for a, b in ((5, 9.6), (14.2, 18.8)): zitter(d, [P(-4 + .055 * a, a), P(4 - .055 * a, a)], w, 3); zitter(d, [P(-4 + .055 * b, b), P(4 - .055 * b, b)], w, 3); [d.line([P(q, a + .15), P(q + (b - a) * .28, b - .15)], fill=(232, 240, 248, 78), width=2) for q in np.arange(-3.7 + .055 * b, 3.75 - .055 * b - (b - a) * .28, .55)]
    zitter(d, [P(-4.5, 23), P(4.5, 23), P(4.5, 24.2), P(-4.5, 24.2)], w, 3, True); zitter(d, [P(-2, 24.2), P(-2, 28.5), P(2, 28.5), P(2, 24.2)], w, 3); zitter(d, [P(-2.6, 28.5), P(0, 33), P(2.6, 28.5)], w, 4, True)
    for s in (-1, 1): zitter(d, [P(s * 3.5, 9.6), P(s * 4.9, 8.4), P(s * 6.3, 4), P(s * 7, .6), P(s * 6.3, .6), P(s * 5, 2.5), P(s * 3.9, 2.4)], w if s < 0 else g, 4)
    zitter(d, [P(-1, 0), P(-.7, -1.2), P(-2, -4)], w, 4); zitter(d, [P(1, 0), P(.7, -1.2), P(2, -4)], w, 4); zitter(d, [P(-2, -4), P(2, -4)], w, 3)
    for s in (-1, 1): zitter(d, [P(s * 2.7, 0), P(s * 2.6, -.7), P(s * 2.2, -2.3), P(s * 3.9, -2.3), P(s * 3.3, -.7), P(s * 3.2, 0)], w, 3)
    for a in range(5): zitter(d, [P(-1.1 + a * .55, -4.4), P(-1.6 + a * .8, -6.5 + abs(a - 2) * .6)], g, 3)
    zitter(d, [P(-.8, .2), P(-.8, 3), P(.8, 3), P(.8, .2)], w, 3)
    f = F(HAND, 34); t = F(HAND, 27); d.text((60, 46), "Unser Turm, von der Seite", font=F(HAND, 46), fill=w)
    zitter(d, [P(-1.9, 10.4), P(-1.9, 13.4), P(1.9, 13.4), P(1.9, 10.4)], g, 3, True); zitter(d, [P(-1.9, 10.9), P(-.9, 11.1), P(.2, 10.8), P(1.9, 11.0)], g, 2)
    for (x, y), q, a, b, c in (((70, 440), "3 Flossen\nsind dran", (208, 470), P(-6.0, 4.6), w), ((880, 480), "die hier ist\nabgefallen", (872, 512), P(6.3, 4.2), g), ((905, 150), "meine Küche,\nVorsicht mit den\nTassen!", (892, 200), P(3.1, 20.5), w), ((880, 640), "Triebwerk\n(hustet noch)", (872, 680), P(2.2, -3), w), ((70, 250), "Tank: leer!\nFährt mit Licht.\nBraucht ganz\nviel davon.", (270, 320), P(-2.1, 12.2), g), ((70, 640), "erst Tür zumachen,\nDANN starten!", (318, 660), P(-1.0, 1.6), w)): d.multiline_text((x, y), q, font=t, fill=c, spacing=4); pfeil(d, a, b, c)
    zitter(d, [(952, 300), (1232, 300), (1232, 388), (952, 388)], w, 2, True); d.text((978, 306), "Gewicht: schwer", font=t, fill=w); d.text((978, 344), "mit Bommel: sehr schwer", font=t, fill=w)
    v = np.asarray(im, float); v *= (.90 + .2 * rau(W, H, 60, 3))[..., None]; v += r.normal(0, 3, (H, W, 1))
    for x in (W // 3, 2 * W // 3): v[:, x - 2:x + 1] *= 1.10; v[:, x + 1:x + 4] *= .88
    v[H // 2 - 1:H // 2 + 1] *= 1.10; v[H // 2 + 1:H // 2 + 4] *= .88; im = Image.fromarray(np.clip(v, 0, 255).astype("uint8")); d = ImageDraw.Draw(im, "RGBA"); d.ellipse([1050, 640, 1190, 780], outline=(70, 40, 20, 70), width=9); im.save(Z + "bauplan.png")
def sternkarte():
    W, H = 1280, 876; yy, xx = np.mgrid[0:H, 0:W]; q = np.stack([16 + 14 * rau(W, H, 160, 5), 24 + 22 * rau(W, H, 160, 6), 56 + 34 * rau(W, H, 160, 7)], -1); im = Image.fromarray(q.astype("uint8")); d = ImageDraw.Draw(im, "RGBA"); g = (238, 200, 116, 255); bl = (238, 200, 116, 90)
    for R in (150, 270, 400, 540): d.ellipse([W / 2 - R, H / 2 - R * .98, W / 2 + R, H / 2 + R * .98], outline=bl, width=2)
    for a in range(0, 180, 15): c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); d.line([(W / 2 - 800 * c, H / 2 - 800 * s), (W / 2 + 800 * c, H / 2 + 800 * s)], fill=(238, 200, 116, 46), width=1)
    def st(x, y, k, f=g): d.polygon([(x + (k if i % 2 == 0 else k * .36) * math.sin(math.pi * i / 4), y - (k if i % 2 == 0 else k * .36) * math.cos(math.pi * i / 4)) for i in range(8)], fill=f)
    for _ in range(420): x, y, k = r.uniform(0, W), r.uniform(0, H), r.uniform(.6, 2.4); d.ellipse([x - k, y - k, x + k, y + k], fill=(255, 240, 205, int(r.uniform(90, 230))))
    t = F(HAND, 27)
    for n, (ox, oy), p, e in (("Der Kreisel", (170, 170), [(0, -70), (46, -20), (0, 60), (-46, -20), (0, -70), (0, -104)], 0), ("Die Ente", (1010, 240), [(-70, 20), (-20, 46), (50, 30), (66, -14), (20, -6), (4, -48), (-24, -52), (-38, -30), (-20, -4), (-70, 20)], 0), ("Der Schlüssel", (205, 650), [(-60, 0), (-30, -26), (0, 0), (-30, 26), (-60, 0), (0, 0), (80, 0), (80, 26), (56, 0)], 0), ("Der große Handschuh", (1040, 650), [(-36, 60), (-44, 0), (-60, -40), (-34, -28), (-24, -74), (-6, -30), (14, -78), (22, -28), (46, -58), (40, 10), (30, 60), (-36, 60)], 0)):
        q = [(ox + x * 1.15, oy + y * 1.15) for x, y in p]; d.line(q, fill=(238, 200, 116, 150), width=2); [st(x, y, 11) for x, y in q]; d.text((ox - 60, oy + 92), n, font=t, fill=g)
    # Kurs vom Leuchtturm hinauf zur Insel
    a, b = (640, 790), (640, 150); P = [(a[0] + 46 * math.sin(k * 5.2) * (1 - k), a[1] + (b[1] - a[1]) * k) for k in np.linspace(.07, .86, 60)]; [d.ellipse([x - 3.4, y - 3.4, x + 3.4, y + 3.4], fill=(255, 128, 92, 255)) for x, y in P[::2]]
    d.polygon([(626, 800), (631, 742), (649, 742), (654, 800)], fill=(232, 224, 206, 255)); d.rectangle([629, 764, 651, 780], fill=(190, 46, 32, 255)); d.polygon([(628, 742), (640, 722), (652, 742)], fill=(190, 46, 32, 255)); d.text((672, 752), "hier sind wir", font=t, fill=g)
    for k in range(16): w = math.tau * k / 16; d.line([(640 + 62 * math.cos(w), 112 + 62 * math.sin(w)), (640 + (92 if k % 2 else 78) * math.cos(w), 112 + (92 if k % 2 else 78) * math.sin(w))], fill=g, width=3)
    d.polygon([(590, 112), (690, 112), (668, 132), (640, 164), (612, 132)], fill=(120, 96, 142, 255)); d.ellipse([598, 98, 682, 124], fill=(222, 166, 62, 255)); d.line([(640, 108), (640, 78)], fill=(96, 54, 40, 255), width=6); [d.ellipse([640 + x - 6, 72 + y - 6, 640 + x + 6, 72 + y + 6], fill=(255, 226, 142, 255)) for x, y in ((-26, 8), (-14, -4), (0, -8), (14, -4), (26, 8), (-8, 8), (9, 9))]
    d.text((742, 66), "Insel des Lichts", font=F(HAND, 48), fill=(255, 228, 160, 255)); d.text((744, 120), "immer geradeaus nach oben", font=t, fill=g); d.rectangle([14, 14, W - 15, H - 15], outline=g, width=3); d.rectangle([24, 24, W - 25, H - 25], outline=bl, width=1)
    v = np.asarray(im, float); v *= (.82 + .36 * rau(W, H, 90, 9))[..., None]; v += r.normal(0, 2.5, (H, W, 1)); Image.fromarray(np.clip(v, 0, 255).astype("uint8")).save(Z + "sternkarte.png")
def inselbild(q=None):
    """Oelbild: viele kurze Pinselstriche in den Farben der Vorlage, erst grob, dann fein"""
    W, H = 1100, 770
    if q: v = Image.open(q).convert("RGB"); w, h = v.size; k = W / H; v = v.crop((int((w - h * k) / 2), 0, int((w + h * k) / 2), h)).resize((W, H), Image.LANCZOS) if w / h > k else v.resize((W, H))
    else: v = Image.fromarray(np.stack([np.full((H, W), c, "uint8") for c in (40, 44, 90)], -1))
    a = np.asarray(v.filter(ImageFilter.GaussianBlur(3)), float); im = Image.new("RGB", (W, H), (52, 44, 66)); d = ImageDraw.Draw(im); gr = a.mean(-1); gy, gx = np.gradient(np.asarray(Image.fromarray(gr.astype("uint8")).filter(ImageFilter.GaussianBlur(5)), float))
    for L, B, n in ((60, 20, 2600), (34, 11, 7000), (18, 6, 15000), (10, 3, 16000)):
        for _ in range(n):
            x, y = int(r.integers(W)), int(r.integers(H)); w = math.atan2(gx[y, x], -gy[y, x]) if math.hypot(gx[y, x], gy[y, x]) > .5 else .35 + .4 * math.sin(x * .006) + r.normal(0, .25)
            if B < 7 and math.hypot(gx[y, x], gy[y, x]) < 1.2 and gr[y, x] < 120: continue
            c = np.clip(a[y, x] * r.uniform(.90, 1.12) + r.normal(0, 7, 3), 0, 255); l = L * r.uniform(.6, 1.2) / 2; d.line([(x - l * math.cos(w), y - l * math.sin(w)), (x + l * math.cos(w), y + l * math.sin(w))], fill=tuple(int(z) for z in c), width=B)
    v = np.asarray(im.filter(ImageFilter.GaussianBlur(.6)), float); e = np.asarray(im.convert("L").filter(ImageFilter.EMBOSS), float) - 128; v = (v + e[..., None] * .30) * (.95 + .1 * rau(W, H, 3, 2))[..., None]; v[..., 0] *= 1.06; v[..., 2] *= .92; Image.fromarray(np.clip(v, 0, 255).astype("uint8")).save(Z + "inselbild.png")
bauplan(); sternkarte(); inselbild(sys.argv[1] if len(sys.argv) > 1 else None)
