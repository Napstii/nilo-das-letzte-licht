#!/usr/bin/env python3
"""Legt die Spielanzeige ueber die gerenderte Karte.  python3 karte_rahmen.py bild.png ordner_mit_symbolen ziel.png"""
import os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import layout_common as lc
PAPER = (237, 227, 201); INK = (33, 31, 36); GOLD = (255, 199, 107)
src, ico, out = sys.argv[1:]; im = Image.open(src).convert("RGBA"); W, H = im.size; u = W / 2560
F = lambda n, s: ImageFont.truetype(os.path.join(lc.ROOT, "assets", "fonts", n + ".ttf"), round(s * u))
def dark():                                                          # unten etwas abdunkeln, damit die Leiste lesbar bleibt
    m = Image.new("L", (1, H)); [m.putpixel((0, y), int(205 * max(0, min(1, (y / H - .885) / .075)) ** 1.3)) for y in range(H)]; im.paste(Image.new("RGBA", (W, H), (22, 15, 13, 255)), (0, 0), m.resize((W, H)))
def text(x, y, t, f, col=PAPER, o=6):
    ImageDraw.Draw(im).text((x, y), t, font=f, fill=col, anchor="lm", stroke_width=round(o * u), stroke_fill=INK); return x + f.getlength(t)
def pic(p, x, y, s, shade=False):
    a = Image.open(p).convert("RGBA"); a = a.crop(a.getbbox()); a.thumbnail((round(s * u),) * 2, Image.LANCZOS)
    if shade: a = Image.composite(Image.new("RGBA", a.size, (96, 82, 72, 255)), Image.new("RGBA", a.size, (0, 0, 0, 0)), a.getchannel("A"))
    im.alpha_composite(a, (round(x - a.width / 2), round(y - a.height / 2))); return a.width
def disc(x, y, r, fill, line, w):
    k = 4; n = round(r * 2 * u) + 8; d = Image.new("RGBA", (n * k, n * k), (0, 0, 0, 0)); ImageDraw.Draw(d).ellipse([8, 8, n * k - 8, n * k - 8], fill=fill, outline=line, width=round(w * u * k)); im.alpha_composite(d.resize((n, n), Image.LANCZOS), (round(x - n / 2), round(y - n / 2)))
dark(); y = 1376 * u
# links: Knoepfe und Fundstuecke
pic(os.path.join(ico, "coin.png"), 92 * u, y, 66); text(140 * u, y, "43 / 71", F("Londrina", 54))
for k in range(5):
    x = (405 + k * 104) * u; got = k < 2; disc(x, y, 45, PAPER if got else (52, 42, 38), INK if got else (120, 104, 90), 5); pic(os.path.join(ico, f"item{k + 1}.png"), x, y, 64, not got)
# rechts: Bedienung
f = F("PatrickHand", 46); x = 1130 * u
for p, t in (("ls", "Umschauen"), ("rs", "Näher ran"), ("ps_x", "Notizen aus"), ("ps_b", "Zurück")):
    pic(os.path.join(lc.ROOT, "assets", "ui", "pads", p + ".png"), x + 34 * u, y, 68); x = text(x + 82 * u, y, t, f) + 46 * u
# Zettel an Nilo
f = F("PatrickHand", 50); k = 3; w, h = round(250 * u), round(80 * u); z = Image.new("RGBA", (w * k, h * k), (0, 0, 0, 0)); d = ImageDraw.Draw(z)
d.polygon([(34 * u * k, 6), (w * k - 5, 0), (w * k, h * k - 9), (30 * u * k, h * k), (0, h * k * .52)], fill=PAPER); d.text((w * k * .55, h * k * .5), "Du bist hier", font=ImageFont.truetype(f.path, f.size * k), fill=INK, anchor="mm")
z = z.resize((w, h), Image.LANCZOS).rotate(4, Image.BICUBIC, True); p = (round(1580 * u), round(735 * u)); sh = Image.new("RGBA", im.size, (0, 0, 0, 0)); sh.paste((20, 14, 12, 150), (p[0] + round(7 * u), p[1] + round(11 * u)), z.getchannel("A")); im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(8 * u))); im.alpha_composite(z, p)
im.convert("RGB").save(out); print("KARTE", im.size)
