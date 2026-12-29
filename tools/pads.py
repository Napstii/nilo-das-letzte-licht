#!/usr/bin/env python3
"""Zeichnet die Controller-Symbole nach assets/ui/pads/ (eigene Zeichnungen, 128 px).  python3 tools/pads.py"""
import math, os
from PIL import Image, ImageDraw, ImageFont
os.chdir(os.path.dirname(os.path.abspath(__file__)) + "/.."); OUT = "assets/ui/pads"; os.makedirs(OUT, exist_ok=True)
N, S = 128, 4; Z = N * S
INK, EDGE, PAPER = (33, 31, 36), (74, 70, 78), (237, 227, 201)
def font(px): return ImageFont.truetype("assets/fonts/Londrina.ttf", int(px * S))
def new(): im = Image.new("RGBA", (Z, Z), (0, 0, 0, 0)); return im, ImageDraw.Draw(im)
def save(im, n): im.resize((N, N), Image.LANCZOS).save(f"{OUT}/{n}.png")
def c(v): return [x * S for x in v]
def knob(d, col=INK):                      # runder Knopf mit heller Fassung und Glanzkante
    d.ellipse(c([5, 5, 123, 123]), fill=PAPER); d.ellipse(c([10, 10, 118, 118]), fill=EDGE); d.ellipse(c([12, 15, 116, 118]), fill=col)
def text(d, t, px, col, y=0, x=0):
    f = font(px); b = d.textbbox((0, 0), t, font=f); d.text(((Z - b[2] - b[0]) / 2 + x * S, (Z - b[3] - b[1]) / 2 + y * S), t, font=f, fill=col)
def letter(n, t, col, base=INK): im, d = new(); knob(d, base); text(d, t, 84, col, 1); save(im, n)
def line(d, p, w, col, closed=False):
    p = [(x * S, y * S) for x, y in p]; q = p + [p[0]] if closed else p; d.line(q, fill=col, width=int(w * S))
    for x, y in p: r = w * S / 2; d.ellipse([x - r, y - r, x + r, y + r], fill=col)
def shoulder(n, t):                        # Schultertaste
    im, d = new(); d.rounded_rectangle(c([4, 28, 124, 102]), 26 * S, fill=PAPER); d.rounded_rectangle(c([9, 33, 119, 97]), 21 * S, fill=EDGE); d.rounded_rectangle(c([11, 37, 117, 97]), 20 * S, fill=INK); text(d, t, 56, PAPER, 2); save(im, n)
def trigger(n, t):                         # Trigger: oben rund, unten gerade
    im, d = new(); f = lambda a, b, r, c_: d.rounded_rectangle(c([*a, *b]), r * S, fill=c_, corners=(True, True, False, False)); g = lambda a, b, r, c_: (f(a, b, r, c_), d.rounded_rectangle(c([a[0], b[1] - 30, b[0], b[1]]), 12 * S, fill=c_))
    g((14, 10), (114, 118), 44, PAPER); g((19, 15), (109, 113), 39, EDGE); g((21, 20), (107, 113), 37, INK); text(d, t, 54, PAPER, 6); save(im, n)
def stick(n, t):                           # Stick von oben, mit Richtungspfeilen
    im, d = new(); d.ellipse(c([5, 5, 123, 123]), fill=PAPER); d.ellipse(c([10, 10, 118, 118]), fill=INK)
    for k in range(4):
        a = k * math.pi / 2; r = lambda x, y: ((64 + x * math.cos(a) - y * math.sin(a)) * S, (64 + x * math.sin(a) + y * math.cos(a)) * S); d.polygon([r(0, -50), r(-9, -40), r(9, -40)], fill=PAPER)
    d.ellipse(c([30, 30, 98, 98]), fill=EDGE); d.ellipse(c([34, 34, 94, 94]), fill=(52, 49, 56)); text(d, t, 50, PAPER, 1); save(im, n)
# Xbox: farbige Buchstaben
for n, t, col in [("a", "A", (126, 196, 84)), ("b", "B", (232, 88, 70)), ("x", "X", (92, 156, 232)), ("y", "Y", (246, 196, 66))]: letter("xbox_" + n, t, col)
# Nintendo: helle Buchstaben, nach Position benannt (unten = B, rechts = A, links = Y, oben = X)
for n, t in [("a", "B"), ("b", "A"), ("x", "Y"), ("y", "X")]: letter("nintendo_" + n, t, PAPER)
# PlayStation: Formen
W = 9.5
im, d = new(); knob(d); line(d, [(42, 43), (86, 87)], W, (134, 172, 236)); line(d, [(86, 43), (42, 87)], W, (134, 172, 236)); save(im, "ps_a")
im, d = new(); knob(d); d.ellipse(c([35, 36, 93, 94]), outline=(238, 104, 98), width=int(W * S)); save(im, "ps_b")
im, d = new(); knob(d); line(d, [(42, 43), (86, 43), (86, 87), (42, 87)], W, (230, 146, 196), True); save(im, "ps_x")
im, d = new(); knob(d); line(d, [(64, 34), (93, 82), (35, 82)], W, (96, 202, 168), True); save(im, "ps_y")
# Menuetasten
im, d = new(); knob(d); [line(d, [(42, y), (86, y)], 8, PAPER) for y in (48, 65, 82)]; save(im, "xbox_start")
im, d = new(); d.rounded_rectangle(c([32, 6, 96, 122]), 32 * S, fill=PAPER); d.rounded_rectangle(c([37, 11, 91, 117]), 27 * S, fill=INK); [line(d, [(53, y), (75, y)], 7, PAPER) for y in (48, 65, 82)]; save(im, "ps_start")
im, d = new(); knob(d); line(d, [(64, 39), (64, 91)], 12, PAPER); line(d, [(38, 65), (90, 65)], 12, PAPER); save(im, "nintendo_start")
# Kartentaste: Ansicht (Xbox), Create oder Touchpad (PlayStation), Minus (Nintendo)
im, d = new(); knob(d); d.rectangle(c([54, 40, 88, 74]), outline=PAPER, width=int(7 * S)); d.rectangle(c([38, 56, 72, 90]), fill=INK); d.rectangle(c([40, 58, 72, 90]), outline=PAPER, width=int(7 * S)); save(im, "xbox_map")
im, d = new(); d.rounded_rectangle(c([8, 30, 120, 98]), 14 * S, fill=PAPER); d.rounded_rectangle(c([13, 35, 115, 93]), 10 * S, fill=EDGE); d.rounded_rectangle(c([15, 39, 113, 93]), 9 * S, fill=INK); [d.ellipse(c([x - 7, 57, x + 7, 71]), fill=PAPER) for x in (48, 80)]; save(im, "ps_map")
im, d = new(); knob(d); line(d, [(38, 65), (90, 65)], 12, PAPER); save(im, "nintendo_map")
for k, r in [("xbox", "LB"), ("ps", "L1"), ("nintendo", "L")]: shoulder(k + "_lb", r)
for k, r in [("xbox", "RB"), ("ps", "R1"), ("nintendo", "R")]: shoulder(k + "_rb", r)
for k, l, r in [("xbox", "LT", "RT"), ("ps", "L2", "R2"), ("nintendo", "ZL", "ZR")]: trigger(k + "_zl", l); trigger(k + "_zr", r)
for n, t in [("ls", "L"), ("rs", "R")]: stick(n, t)
im, d = new(); knob(d, INK); text(d, "R3", 58, PAPER, 12); d.polygon(c([64 - 13, 16, 64 + 13, 16, 64, 33]), fill=PAPER); save(im, "r3")      # Stick eindruecken
im, d = new(); kreuz = [(46, 8), (82, 8), (82, 46), (120, 46), (120, 82), (82, 82), (82, 120), (46, 120), (46, 82), (8, 82), (8, 46), (46, 46)]      # Steuerkreuz
line(d, kreuz, 10, PAPER, True); d.polygon([(x * S, y * S) for x, y in kreuz], fill=INK); line(d, [(x + (4 if x < 64 else -4), y + (4 if y < 64 else -4)) for x, y in kreuz], 3, EDGE, True)
for k in range(4): a = k * math.pi / 2; r = lambda x, y: ((64 + x * math.cos(a) - y * math.sin(a)) * S, (64 + x * math.sin(a) + y * math.cos(a)) * S); d.polygon([r(0, -46), r(-9, -32), r(9, -32)], fill=PAPER if k % 2 else EDGE)
save(im, "dpad")
print("PADS", len(os.listdir(OUT)))
