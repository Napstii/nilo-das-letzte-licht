#!/usr/bin/env python3
"""Schneidet den leeren Rand der gerenderten Karten ab, passt karte.json an und legt die Bilder als WebP ab.
python3 blender/karte_ablage.py insel=bild.png suess=bild.png      (genau einmal je Rendering)"""
import json, os, sys
from PIL import Image
Z = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "welt"); f = os.path.join(Z, "karte.json"); d = json.load(open(f))
for a in sys.argv[1:]:
    n, p = a.split("="); i = Image.open(p).convert("RGBA"); W, H = i.size; b = i.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox(); x0, y0, x1, y1 = max(0, b[0] - 6), max(0, b[1] - 6), min(W, b[2] + 6), min(H, b[3] + 14); m = d[n]
    for k in range(3): m[k] = (m[k] * W - x0 * m[6 + k]) / (x1 - x0); m[3 + k] = (m[3 + k] * H - y0 * m[6 + k]) / (y1 - y0)
    d[n] = [round(v, 9) for v in m]; i = i.crop((x0, y0, x1, y1)); i.save(os.path.join(Z, f"karte_{n}.webp"), quality=90, method=6); print(n, i.size)
json.dump(d, open(f, "w"))
