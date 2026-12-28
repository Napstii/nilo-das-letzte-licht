#!/usr/bin/env python3
"""Sucht ungueltige Bildpunkte (NaN): fast schwarzer Fleck, direkt umgeben von ausgebranntem Weiss.  tools/pixel.py bild.png ..."""
import sys
import numpy as np
from PIL import Image
bad = 0
for p in sys.argv[1:]:
    a = np.asarray(Image.open(p).convert("L")).astype(float); h, w = a.shape; k = 14; hits = []
    for y, x in zip(*np.where(a < 40)):
        if y < h * .1 or y > h * .88: continue
        n = [a[y, x + d] for d in range(-k, k + 1) if 0 <= x + d < w]
        m = [a[y + d, x] for d in range(-k, k + 1) if 0 <= y + d < h]
        if max(n) > 225 and max(m) > 225 and np.mean(n) > 110 and np.mean(m) > 110: hits.append((int(x), int(y)))
    if hits: bad += 1; print("PIXEL", p, len(hits), hits[0])
print("PIXEL bilder mit fehlern:", bad, "von", len(sys.argv) - 1)
