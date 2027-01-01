#!/usr/bin/env python3
"""Zeichnet aus den Aufnahmen von tools/minikarte.gd die Minimap: python3 blender/minikarte.py aufnahmeordner welt...  -> assets/welt/mini_<welt>.webp und mini.json
Land in ruhigen Farben, Haeuser und Plattformen mit Tuschekante und Schlagschatten, Wasser und Abgrund dunkel und still. 5 Bildpunkte je Meter, Norden oben."""
import glob, json, os, sys
import numpy as np, scipy.ndimage as ni
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S = 5; TINTE = np.array((34, 28, 40), np.float32)
GRUND = {"insel": (38, 78, 104), "suess": (202, 116, 142), "zirkus": (38, 78, 104), "cyber": (58, 56, 104), "traum": (86, 74, 132), "aqua": (40, 84, 110)}
# Boden je Art: Mischfarbe und wie stark sie die Aufnahme beruhigt
ART = {"insel": {1: ((124, 164, 74), .72), 2: ((226, 200, 146), .7), 3: ((222, 186, 128), .8)}, "suess": {1: ((132, 172, 84), .72), 2: ((234, 206, 148), .7), 3: ((228, 190, 134), .75), 4: ((122, 80, 54), .55), 5: ((240, 214, 206), .3)},
       "zirkus": {1: ((112, 132, 122), .80), 2: ((228, 198, 140), .7), 3: ((222, 182, 116), .75)}, "cyber": {6: ((86, 156, 112), .72), 7: ((140, 134, 158), .70), 8: ((158, 142, 122), .72), 9: ((124, 146, 178), .72), 10: ((176, 118, 156), .70), 11: ((130, 160, 172), .72), 12: ((58, 104, 166), .75)}, "traum": {1: ((150, 162, 198), .42), 2: ((196, 178, 206), .40), 3: ((206, 170, 178), .5)}, "aqua": {2: ((96, 168, 170), .80), 3: ((214, 222, 204), .74)}}
mix = lambda a, b, k: a + (np.asarray(b, np.float32) - a) * (k[..., None] if isinstance(k, np.ndarray) else k)
def lies(o, w):
    f = open(f"{o}/{w}_hoehe.bin", "rb"); n = f.read(12); b, d = int(n[:6]), int(n[6:]); x0, z0 = np.frombuffer(f.read(8), np.float32); r = np.frombuffer(f.read(), np.uint8).reshape(d, b * 5)
    return r[:, :b * 4].copy().view(np.float32).reshape(d, b), r[:, b * 4:].copy(), float(x0), float(z0)
def main(o, w):
    h, art, x0, z0 = lies(o, w); d, b = h.shape; B, H = round(b * .25 * S), round(d * .25 * S); k = 4 / S
    t = {tuple(map(int, a[:-4].split("_")[-2:])): a for a in glob.glob(f"{o}/{w}_farbe_*.png")}; nx, nz = max(i for i, _ in t) + 1, max(j for _, j in t) + 1; g = Image.new("RGB", (nx * 1000, nz * 1000))
    for (i, j), a in t.items(): g.paste(Image.open(a).convert("RGB"), (i * 1000, j * 1000))
    im = np.asarray(g.resize((nx * 100 * S, nz * 100 * S), Image.BOX).crop((0, 0, B, H))).astype(np.float32); im = np.stack([ni.median_filter(im[..., c], 3) for c in range(3)], -1)
    yy, xx = np.mgrid[0:H, 0:B]; jj, ii = np.minimum((yy * k).astype(int), d - 1), np.minimum((xx * k).astype(int), b - 1); hh = h[jj, ii]; aa = art[jj, ii]
    tief = {"insel": .12, "suess": .12, "zirkus": .12, "cyber": -40, "traum": 2.0, "aqua": -9.0}[w]; land = hh > tief; magenta = (im[..., 0] > 235) & (im[..., 1] < 40) & (im[..., 2] > 235)
    if w in ("cyber", "aqua"): land &= ~ni.binary_dilation(magenta, iterations=1)
    land = ni.binary_opening(ni.median_filter(land, 3), iterations=1)
    boden = np.zeros_like(h); src = np.where((art > 0) & (h > -90), h, np.nan); boden = ni.percentile_filter(np.where(np.isnan(src), 999, src), 25, size=9); ueber = np.where(boden < 900, h - boden, np.where(h > -90, 5, 0)); steht = ni.median_filter((ueber > .55).astype(np.uint8), 3)[jj, ii] > 0; steht &= land
    # Boden beruhigen: Farbe je Art, dazu eine Ahnung von der Hoehe
    out = im.copy(); hell = np.array(im).mean(-1); klein = np.stack([ni.uniform_filter(im[..., c], 9) for c in range(3)], -1)
    for a, (f, s) in ART[w].items(): echt = klein[..., 1] > klein[..., 0] + 6 if w == "suess" and a == 1 else True; m = ni.gaussian_filter(((aa == a) & ~steht & echt).astype(np.float32), 1.6); out = mix(out, mix(klein, f, s), m)
    stufe = np.clip((hh - 2) / 22, 0, 1); out = np.where((land & ~steht)[..., None], out * (.93 + .20 * stufe[..., None]), out)
    # Gebaeude: kraeftiger und etwas heller, damit sie vom Boden wegkommen
    dach = out.mean(-1, keepdims=True); dach = np.clip((dach + (out - dach) * 1.15) * .90 + 30, 0, 255); out = np.where(steht[..., None], dach, out)
    # Schlagschatten nach Suedosten: jeder hoehere Punkt verdunkelt, was tiefer liegt
    hz = np.where(land, np.maximum(hh, -6.0), tief - 2.0 if w != "cyber" else -6.0); breit = ni.grey_opening(hz, size=(7, 7)); sch = np.zeros((H, B), np.float32)      # Duennes wirft keinen Schatten, sonst wird es unruhig
    for e in range(1, 9): q = np.roll(np.roll(breit, e, 0), int(e * .7), 1); sch = np.maximum(sch, np.clip((q - hz) / 1.2 - e * .55 / 1.2, 0, 1))
    sch = ni.gaussian_filter(sch, .7); grund = np.ones_like(out) * np.array(GRUND[w], np.float32); ufer = ni.gaussian_filter(land.astype(np.float32), 7); r = np.random.default_rng(3); welle = ni.gaussian_filter(r.random((H, B)), 14); welle = (welle - welle.mean()) / welle.std()
    grund = mix(grund, (255, 255, 255), np.clip(ufer * .62, 0, .34) if w not in ("cyber", "traum") else np.clip(ufer * .5, 0, .2)) * (1 + .035 * welle[..., None])
    # Schokofluss und Glitch-Ecksee sind kein Meer: eigene Farbe
    if w == "suess": nass = ni.binary_opening(ni.median_filter((~land & (im.sum(-1) < 190)).astype(np.uint8), 7) > 0, iterations=2); farbe = (112, 70, 46)
    elif w == "cyber": nass = ni.binary_opening(~land & ~magenta, iterations=3); farbe = (46, 94, 160)
    else: nass = np.zeros_like(land); farbe = (0, 0, 0)
    nw = ni.gaussian_filter(nass.astype(np.float32), .8); grund = mix(grund, np.array(farbe, np.float32) * (1 + .03 * welle[..., None]), nw)
    wk = ni.gaussian_filter(land.astype(np.float32), .7); out = grund * (1 - wk[..., None]) + out * wk[..., None]; out *= (1 - .42 * sch)[..., None]
    # Tusche: Uferlinie und jede Stufe, an der man nicht einfach weiterlaeuft
    gl = np.where(land, hz, hz); hoch = ni.maximum_filter(gl, 3) - ni.minimum_filter(gl, 3); kante = np.clip((hoch - .75) / .5, 0, 1) * (hz >= ni.maximum_filter(gl, 3) - .35); rand = land & ~ni.binary_erosion(land, iterations=2); strich = np.maximum(ni.gaussian_filter(kante.astype(np.float32), .55) * 1.15, ni.gaussian_filter(rand.astype(np.float32), .6) * 1.1); out = mix(out, TINTE, np.clip(strich, 0, 1) * .80)
    korn = ni.gaussian_filter(r.random((H, B)), .8); out *= (1 + (korn - .5) * .10)[..., None]
    y, x = np.nonzero(ni.binary_opening(land, iterations=2)); a0, a1, c0, c1 = max(0, x.min() - 60), min(B, x.max() + 60), max(0, y.min() - 60), min(H, y.max() + 60); out = np.clip(out[c0:c1, a0:a1], 0, 255).astype(np.uint8); Image.fromarray(out).save(f"{ROOT}/assets/welt/mini_{w}.webp", quality=90, method=6)
    print("MINI", w, out.shape); return [round(x0 + a0 / S, 2), round(z0 + c0 / S, 2), out.shape[1] / S, out.shape[0] / S]
if __name__ == "__main__":
    p = f"{ROOT}/assets/welt/mini.json"; j = json.load(open(p)) if os.path.exists(p) else {}
    for w in sys.argv[2:]: j[w] = main(sys.argv[1], w)
    json.dump(j, open(p, "w"))
