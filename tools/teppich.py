"""Spielteppich fuers Kinderzimmer im Schlummerland: Strassen, Haeuser und ein Teich von oben, wie auf einem echten Strassenteppich (40 x 30 m im Spiel)"""
import os, math, random; from PIL import Image, ImageDraw, ImageFont, ImageFilter
O = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets"); K = 48; W, H = 40 * K, 30 * K; S = 2; r = random.Random(4)
im = Image.new("RGB", (W * S, H * S), (104, 148, 78)); d = ImageDraw.Draw(im); q = lambda *v: [x * K * S for x in v]
def feld(x0, y0, x1, y1, c, rad=.4): d.rounded_rectangle(q(x0, y0, x1, y1), rad * K * S, fill=c)
feld(0, 0, 40, 30, (62, 92, 150), 1.2); feld(.9, .9, 39.1, 29.1, (214, 176, 84), 1.0); feld(1.15, 1.15, 38.85, 28.85, (104, 148, 78), .9)
for _ in range(60): x, y, a = r.uniform(2, 38), r.uniform(2, 28), r.uniform(.5, 2.2); d.ellipse(q(x - a, y - a * .7, x + a, y + a * .7), fill=r.choice([(112, 157, 84), (98, 140, 72), (108, 152, 80)]))
W1 = [[(6, 6), (20, 6), (34, 6), (34, 15), (34, 24), (20, 24), (6, 24), (6, 15), (6, 6)], [(20, -3), (20, 6), (20, 10.6)], [(20, 19.4), (20, 24), (20, 33)], [(6, 15), (15.4, 15)], [(24.6, 15), (34, 15), (43, 15)]]
def zug(p, b, c):
    p = [(x * K * S, y * K * S) for x, y in p]; d.line(p, fill=c, width=int(b * K * S), joint="curve")
    for x, y in p: a = b * K * S / 2; d.ellipse((x - a, y - a, x + a, y + a), fill=c)
for p in W1: zug(p, 3.3, (222, 214, 196))
d.ellipse(q(14.9, 9.9, 25.1, 20.1), fill=(222, 214, 196))
for p in W1: zug(p, 2.8, (92, 94, 102))
d.ellipse(q(15.2, 10.2, 24.8, 19.8), fill=(92, 94, 102)); d.ellipse(q(17.6, 12.6, 22.4, 17.4), fill=(222, 214, 196)); d.ellipse(q(17.85, 12.85, 22.15, 17.15), fill=(120, 166, 88))
def strich(a, b):
    L = math.dist(a, b); n = int(L / 1.5)
    for i in range(n):
        t0, t1 = (i + .25) / n, (i + .72) / n; d.line([((a[0] + (b[0] - a[0]) * t) * K * S, (a[1] + (b[1] - a[1]) * t) * K * S) for t in (t0, t1)], fill=(238, 232, 214), width=int(.13 * K * S))
for p in W1:
    for a, b in zip(p, p[1:]): strich(a, b)
d.ellipse(q(17.6, 12.6, 22.4, 17.4), outline=(238, 232, 214), width=6)
for x, y, qu in ((12, 6, 0), (28, 24, 0), (6, 20, 1), (34, 10.4, 1), (20, 8.4, 1)):                      # Zebrastreifen
    d.rectangle(q(x - (.8 if qu == 0 else 1.4), y - (1.4 if qu == 0 else .8), x + (.8 if qu == 0 else 1.4), y + (1.4 if qu == 0 else .8)), fill=(92, 94, 102))
    for i in range(5): o = -1.12 + .56 * i; d.rectangle(q(x - .75, y + o - .15, x + .75, y + o + .15) if qu == 0 else q(x + o - .15, y - .75, x + o + .15, y + .75), fill=(240, 236, 222))
def baum(x, y, a): d.ellipse(q(x - a + .1, y - a + .14, x + a + .1, y + a + .14), fill=(70, 108, 54)); d.ellipse(q(x - a, y - a, x + a, y + a), fill=(66, 128, 66)); d.ellipse(q(x - a * .6, y - a * .7, x + a * .25, y + a * .1), fill=(92, 156, 84))
def haus(x, y, w, h, c, dach): d.rectangle(q(x + .14, y + .18, x + w + .14, y + h + .18), fill=(78, 112, 60)); d.rectangle(q(x, y, x + w, y + h), fill=c); d.polygon(q(x, y) + q(x + w, y) + q(x + w * .78, y + h / 2) + q(x + w * .22, y + h / 2), fill=dach); d.polygon(q(x, y + h) + q(x + w, y + h) + q(x + w * .78, y + h / 2) + q(x + w * .22, y + h / 2), fill=tuple(int(v * .80) for v in dach)); d.line(q(x + w * .22, y + h / 2, x + w * .78, y + h / 2), fill=(240, 230, 210), width=5)
R_, B_, G_ = (190, 70, 52), (74, 104, 160), (222, 170, 70)
for x, y, w, h, c in ((8.6, 8.4, 3.2, 2.6, R_), (12.4, 8.6, 2.2, 2.2, G_), (25.6, 8.2, 3.4, 2.8, B_), (29.6, 8.6, 2.2, 2.4, R_), (8.8, 18.6, 3.4, 2.8, B_), (25.8, 18.4, 2.6, 2.6, G_), (29.0, 18.6, 2.8, 2.8, R_), (2, 9, 2.0, 2.6, G_), (2, 18.4, 2, 2.6, R_), (36.2, 7.4, 2., 2.6, B_), (36.2, 19.6, 2., 2.6, G_), (9.4, 1.9, 3.2, 2., B_), (26.2, 1.9, 3., 2., G_), (10, 26.2, 3., 1.9, R_), (27.4, 26.2, 3.2, 1.9, B_)): haus(x, y, w, h, (230, 216, 188), c)
d.ellipse(q(10.4, 11.2, 14.0, 13.2), fill=(214, 196, 150)); d.ellipse(q(10.6, 11.35, 13.8, 13.05), fill=(94, 150, 196)); d.ellipse(q(11.4, 11.7, 12.6, 12.3), fill=(132, 184, 216)); [d.ellipse(q(x, y, x + .3, y + .22), fill=(240, 236, 220)) for x, y in ((12.7, 12.3), (13.0, 11.9))]
feld(12.5, 17.6, 14.5, 22.6, (92, 94, 102), .2); [d.line(q(12.6, 18.2 + .75 * i, 13.9, 18.2 + .75 * i), fill=(238, 232, 214), width=7) for i in range(5)]                                       # Parkplatz
for i, c in enumerate((R_, B_, G_)): d.rounded_rectangle(q(12.65, 18.32 + .75 * i, 13.75, 18.82 + .75 * i), 14, fill=c); d.rounded_rectangle(q(12.95, 18.38 + .75 * i, 13.45, 18.76 + .75 * i), 8, fill=(190, 214, 226))
for x, y in ((9, 12.2), (9.4, 17.6), (30.6, 12.6), (27.2, 17.6), (31.6, 17.5), (17.2, 3.6), (22.6, 3.4), (23, 26.6), (17, 26.8), (3, 13.2), (3.2, 16.6), (36.8, 11.8), (37, 18.2), (8.2, 3), (31.4, 3.1), (32, 27), (7.4, 27), (20, 15), (24.4, 8.2), (15.9, 8.6), (24.6, 21.4), (15.6, 21.6)): baum(x, y, r.uniform(.45, .8))
for a, c in ((0, (62, 92, 150)), (.9, (214, 176, 84))): d.rounded_rectangle(q(a, a, 40 - a, 30 - a), (1.2 - a * .2) * K * S, outline=c, width=int((.92 if a == 0 else .25) * K * S))
f = ImageFont.truetype(os.path.join(O, "fonts", "LilitaOne.ttf"), int(.9 * K * S)); d.text(q(13.5, 21.9), "P", font=f, fill=(238, 232, 214), anchor="mm"); im = im.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(.6)); im.save(os.path.join(O, "textures", "teppich.png")); print(im.size)
