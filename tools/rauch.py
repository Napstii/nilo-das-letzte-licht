#!/usr/bin/env python3
"""Malt die zwei Rauchbilder: p_puff (kleines Woelkchen, einfarbig) und p_rauch (dicke Qualmwolke mit Licht von oben).   python3 tools/rauch.py"""
import os
import numpy as np, scipy.ndimage as ni
from PIL import Image
Z = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "textures")
def rauschen(n, seed, beta=2.2, ab=2):
    r = np.random.default_rng(seed); f = np.hypot(np.fft.fftfreq(n)[:, None], np.fft.fftfreq(n)[None]) * n; a = np.where(f >= ab, np.maximum(f, 1.) ** -beta, 0) ** .5; q = np.fft.ifft2(np.fft.fft2(r.normal(size=(n, n))) * a).real; return (q - q.mean()) / q.std()
def kugeln(n, liste):
    """Hoehenfeld aus lauter Kugeln, dazu die Deckung am Rand"""
    y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1; h = np.full((n, n), -1.)
    for cx, cy, r, z in liste: q = r * r - (x - cx) ** 2 - (y - cy) ** 2; h = np.maximum(h, np.where(q > 0, z + np.sqrt(np.maximum(q, 0)), -1.))
    return h
def puff(n=256):
    r = np.random.default_rng(3); L = [(0, 0, .62)] + [(.44 * np.cos(a) * r.uniform(.9, 1.1), .44 * np.sin(a) * r.uniform(.9, 1.1), r.uniform(.34, .48)) for a in np.linspace(0, 2 * np.pi, 7, endpoint=False) + r.normal(0, .15, 7)]; y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1; a = np.zeros((n, n))
    for cx, cy, k in L: a = np.maximum(a, np.clip((k - np.hypot(x - cx, y - cy)) / .36, 0, 1))
    a = a * a * (3 - 2 * a); a = ni.gaussian_filter(a, 9); Image.fromarray((np.dstack([np.ones((n, n, 3)), np.clip(a, 0, 1)]) * 255).astype(np.uint8)).save(os.path.join(Z, "p_puff.png"))
def rauch(n=512):
    r = np.random.default_rng(11); L = []
    for k in range(150): a, d = r.uniform(0, 2 * np.pi), .66 * r.random() ** .52; s = r.uniform(.10, .21) * (1.2 - d * .6); L.append((d * np.cos(a), d * np.sin(a), s, .34 * (1 - (d / .75) ** 2)))
    u, v = ni.gaussian_filter(rauschen(n, 1), 5), ni.gaussian_filter(rauschen(n, 2), 5); y, x = np.mgrid[0:n, 0:n].astype(float); h = ni.map_coordinates(kugeln(n, L), [y + v * 9, x + u * 9], order=1, mode="nearest"); voll = h > -.9; h0 = np.where(voll, h, 0); h1 = ni.gaussian_filter(h0, 7); gy, gx = np.gradient(h1 * n / 2)
    licht = np.clip((gy * .80 + gx * -.30 + .62) / np.sqrt(1 + gx ** 2 + gy ** 2), 0, 1.2); tief = ni.gaussian_filter(h0, 22) - h1; ton = .60 + .40 * licht - .35 * np.clip(tief, 0, .5); ton = ni.gaussian_filter(ton, 1.6); yy = (y / n); ton *= 1.06 - .22 * yy
    d = np.hypot(x / (n - 1) * 2 - 1, y / (n - 1) * 2 - 1); a = ni.gaussian_filter(voll.astype(float), 13) ** 1.5 * np.clip((.90 - d) / .48, 0, 1); a *= np.clip(.93 + .12 * ni.gaussian_filter(rauschen(n, 5, 3.2), 7), 0, 1)
    ton = np.clip(ton / np.percentile(ton[a > .6], 97), 0, 1); rgb = np.dstack([ton, ton ** .97, ton ** .92]); Image.fromarray((np.dstack([rgb, np.clip(a, 0, 1)]) * 255).astype(np.uint8)).save(os.path.join(Z, "p_rauch.png"))
if __name__ == "__main__": puff(); rauch(); print("RAUCH")
