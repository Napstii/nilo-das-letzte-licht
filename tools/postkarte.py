#!/usr/bin/env python3
"""Idas Postkarte: vorn ein Bild, das der Regen verwaschen hat, hinten ihre Schrift.  python3 tools/postkarte.py"""
import numpy as np, scipy.ndimage as ni
from PIL import Image, ImageDraw, ImageFont, ImageFilter
r = np.random.default_rng(4); W, H = 1024, 680; HAND = "assets/fonts/PatrickHand.ttf"; BIG = "assets/fonts/Londrina.ttf"
def rau(s, seed): q = ni.gaussian_filter(np.random.default_rng(seed).random((H // 4, W // 4)), s); q = (q - q.min()) / np.ptp(q); return ni.zoom(q, 4, order=1)
def papier():
    im = np.ones((H, W, 3)) * (238, 226, 198); im -= (rau(3, 1)[..., None] - .5) * 16; im -= (rau(18, 2)[..., None] - .4) * 26; return im + r.normal(0, 2.2, (H, W, 1))
def flecken(im, n, seed):
    q = np.random.default_rng(seed); yy, xx = np.mgrid[0:H, 0:W]
    for _ in range(n):                                  # Regentropfen lassen einen dunkleren Rand stehen
        x, y, d = q.uniform(0, W), q.uniform(0, H), q.uniform(18, 95); e = np.hypot(xx - x, (yy - y) * q.uniform(.9, 1.15)) + (rau(6, int(q.integers(999))) - .5) * d * .5; im = im - (np.exp(-((e - d) / 4.) ** 2) * 13)[..., None] + (np.clip(1 - e / d, 0, 1) * 7)[..., None]
    return im
def rand(im):                                           # abgestossene Ecken
    im = Image.fromarray(np.uint8(np.clip(im, 0, 255))); d = ImageDraw.Draw(im); e = Image.new("L", (W, H), 0); ImageDraw.Draw(e).rounded_rectangle((3, 3, W - 4, H - 4), 26, fill=255); e = e.filter(ImageFilter.GaussianBlur(1.2)); im.putalpha(e); return im
# Vorderseite: Farben sind verlaufen, nur Umrisse und ein heller Himmel sind geblieben
p = papier(); b = Image.new("RGB", (W, H), (150, 184, 196)); d = ImageDraw.Draw(b); d.rectangle((0, 0, W, 300), fill=(232, 206, 150)); d.ellipse((610, 70, 800, 260), fill=(250, 232, 180)); d.polygon([(0, 330), (170, 230), (330, 300), (480, 200), (700, 320), (W, 260), (W, H), (0, H)], fill=(120, 138, 150)); d.polygon([(0, 480), (260, 420), (560, 500), (W, 430), (W, H), (0, H)], fill=(156, 128, 104))
for x, h in ((300, 120), (352, 170), (410, 105), (455, 140)): d.rectangle((x, 420 - h, x + 38, 460), fill=(196, 106, 86))
q = np.array(b.filter(ImageFilter.GaussianBlur(30)), float); dy = (rau(14, 5) - .3) * 150; yy, xx = np.mgrid[0:H, 0:W]; q = np.stack([ni.map_coordinates(q[..., k], [np.clip(yy - dy, 0, H - 1), xx], order=1) for k in range(3)], -1); a = np.clip(.22 + .55 * rau(9, 6) + .18 * rau(3, 7), 0, .82); inn = Image.new("L", (W, H), 0); ImageDraw.Draw(inn).rectangle((40, 40, W - 41, H - 41), fill=255); a = a * np.array(inn.filter(ImageFilter.GaussianBlur(3)), float) / 255
v = p * (1 - a[..., None]) + q * a[..., None]; v = flecken(v, 13, 8); rand(v).save("assets/welt/postkarte_vorn.webp", quality=88)
# Rueckseite
h = Image.fromarray(np.uint8(np.clip(papier(), 0, 255))); d = ImageDraw.Draw(h); f = ImageFont.truetype(HAND, 62); t = (34, 48, 98); y = 78
for z in ("Liebe Mira,", "hier ist es noch viel", "schöner als auf dem", "Foto! Komm mich doch", "mal besuchen.", "", "Deine Ida"): d.text((58 + r.integers(-3, 4), y), z, font=f, fill=t); y += 74 if z else 40
d.line((606, 60, 606, 620), fill=(150, 132, 104), width=3); g = ImageFont.truetype(HAND, 58)
for i, z in enumerate(("Mira", "Leuchtturm")): d.text((650, 352 + 92 * i), z, font=g, fill=t); d.line((642, 418 + 92 * i, 972, 418 + 92 * i), fill=(170, 150, 120), width=2)
m = Image.new("RGBA", (190, 220), (0, 0, 0, 0)); e = ImageDraw.Draw(m); e.rectangle((8, 8, 182, 212), fill=(244, 238, 220)); [e.ellipse((x - 6, yy_ - 6, x + 6, yy_ + 6), fill=(0, 0, 0, 0)) for x in range(8, 184, 17) for yy_ in (8, 212)]; [e.ellipse((x - 6, yy_ - 6, x + 6, yy_ + 6), fill=(0, 0, 0, 0)) for yy_ in range(8, 214, 17) for x in (8, 182)]; e.rectangle((24, 26, 166, 194), fill=(170, 64, 62)); e.polygon([(95, 60), (140, 160), (50, 160)], fill=(244, 238, 220)); h.paste(m.rotate(-3, expand=True), (770, 62), m.rotate(-3, expand=True))
s = Image.new("RGBA", (W, H), (0, 0, 0, 0)); e = ImageDraw.Draw(s); [e.ellipse((690 - k, 90 - k, 850 + k, 250 + k), outline=(40, 40, 60, 130), width=5) for k in (0, -26)]; [e.arc((820, 100 + 28 * k, 1000, 140 + 28 * k), 190, 350, fill=(40, 40, 60, 120), width=5) for k in range(5)]; h.paste(s, (0, 0), s)
v = np.array(h, float); vb = np.array(h.filter(ImageFilter.GaussianBlur(5)), float); k = (np.clip((rau(12, 9) - .62) * 5, 0, 1))[..., None]; v = flecken(v * (1 - k * .8) + vb * k * .8, 9, 10); rand(v).save("assets/welt/postkarte_hinten.webp", quality=90)
