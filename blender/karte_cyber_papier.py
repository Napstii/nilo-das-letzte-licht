#!/usr/bin/env python3
"""Druckt die Karte der Bin-Bin-Insel: Endlospapier aus Frau Registers Nadeldrucker (Papier fuer karte_cyber.py).
python3 blender/karte_cyber_papier.py ziel.png      Norden oben, Hoehen und Zonen aus cyber_common."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import scipy.ndimage as ni
from PIL import Image, ImageDraw
import karte_papier as kp, cyber_common as cc
S = 9; XL, ZT = -170, -140
kp.S, kp.W, kp.H = S, 352 * S, 272 * S; W, H = kp.W, kp.H; rnd, rng, mix = kp.rnd, kp.rng, kp.mix; TINTE, ROT = (38, 40, 62), (196, 40, 40)
def P(x, z): return ((x - XL) * S, (z - ZT) * S)
ZF = np.array([(112, 172, 128), (176, 166, 200), (222, 188, 118), (132, 164, 206), (222, 152, 182), (138, 200, 202)], np.float32)
def main(out):
    n1, n2, n3 = kp.fractal(H, W, 3, 6, 51), kp.fractal(H, W, 14, 5, 52), kp.fractal(H, W, 60, 4, 53); fine = ni.gaussian_filter(rng.random((H, W)), .7); yy, xx = np.mgrid[0:H, 0:W]
    im = np.ones((H, W, 3), np.float32) * (240, 236, 222); band = ((yy // (S * 8)) % 2 == 0).astype(np.float32); im = mix(im, (198, 222, 200), band * .75); im = mix(im, (206, 190, 150), np.clip((n1 - .5) * 2, 0, 1) * .35); im *= (1 + (n3 - .5) * .05 + (fine - .5) * .08)[..., None]
    # Zellen von 2 m auf Bildpunkte bringen; ausserhalb des Gelaendes ist Wolke
    K, Z = cc.karte(); r2 = np.random.default_rng(4); nz, nx = int(272 / 2), int(352 / 2); G = np.full((nz, nx), cc.LEER); Zo = np.zeros((nz, nx), int); ox, oz = int((cc.X0 - XL) / 2), int((cc.Z0 - ZT) / 2)
    j1, i1 = min(nz, oz + cc.NZ), min(nx, ox + cc.NX); G[max(oz, 0):j1, max(ox, 0):i1] = K[max(-oz, 0):j1 - oz, max(-ox, 0):i1 - ox]; Zo[max(oz, 0):j1, max(ox, 0):i1] = Z[max(-oz, 0):j1 - oz, max(-ox, 0):i1 - ox]
    for r in cc.RAMPEN:
        for j in range(nz):
            for i in range(nx):
                x, z = XL + i * 2 + 1, ZT + j * 2 + 1
                if r[0] <= x <= r[2] and r[1] <= z <= r[3]: G[j, i] = cc.hoehe(x, z)
    up = lambda a: np.repeat(np.repeat(np.asarray(a, np.float32), 2 * S, 0), 2 * S, 1)[:H, :W]
    fest = G > 0; see = G == cc.SEE; leer = ~fest & ~see; d = ni.distance_transform_edt(leer)
    # Datenwolke ringsum: Kaestchen, die nach aussen immer seltener werden
    zu = r2.random((nz, nx)); w1 = leer & (zu < np.clip(1.15 - d / 9, 0, 1)); w2 = leer & (r2.random((nz, nx)) < np.clip(.8 - d / 5, 0, 1)); im = mix(im, (150, 164, 214), up(w1) * .62); im = mix(im, (112, 98, 186), up(w2) * .45); w3 = leer & (r2.random((nz, nx)) < np.clip(.16 - d / 160, 0, .1)); im = mix(im, (214, 130, 190), up(w3) * .5)
    # Land nach Gegend, hoeher ist heller
    f = ZF[Zo] * (.80 + np.clip(G, 0, 14) / 34)[..., None]; fl = np.stack([up(f[..., q]) for q in range(3)], -1); a = up(fest); im = im * (1 - a[..., None]) + np.clip(fl, 0, 255) * (1 + (n3 - .5) * .10)[..., None] * a[..., None]
    # See: ruhiges Blau aus grossen Kaestchen, am Ufer etwas heller
    pal = np.array([(58, 104, 176), (68, 118, 190), (82, 136, 204), (126, 178, 224)], np.float32); w_ = ni.gaussian_filter(r2.random((nz, nx)), 3.0); w_ = (w_ - w_.min()) / (w_.max() - w_.min()); wahl = np.clip((w_ * 3 + (r2.random((nz, nx)) - .5) * .5).astype(int), 0, 2); wahl[ni.distance_transform_edt(see) < 1.5] = 3
    sf = np.repeat(np.repeat(pal[wahl], 2 * S, 0), 2 * S, 1)[:H, :W]; s_ = up(see); im = im * (1 - s_[..., None] * .92) + sf * s_[..., None] * .92
    # Nadeldruck: jede Zeile hat eine Spur Weiss zwischen den Nadeln
    druck = np.maximum(np.maximum(a, s_), up(w1)); im = mix(im, (250, 248, 240), druck * ((yy % 6) == 0) * .30); im = mix(im, (250, 248, 240), druck * (n2 > .70) * .10)
    lab = Image.new("RGBA", (W, H), (0, 0, 0, 0)); dr = ImageDraw.Draw(lab)
    # Kanten: Linie je Hoehensprung, nach Sueden und Osten ein Schattenband
    for j in range(1, nz - 1):
        for i in range(1, nx - 1):
            h = G[j, i]
            if h <= 0: continue
            x0, y0, x1, y1 = i * 2 * S, j * 2 * S, (i + 1) * 2 * S, (j + 1) * 2 * S
            for (dj, di), l in (((1, 0), (x0, y1, x1, y1)), ((-1, 0), (x0, y0, x1, y0)), ((0, 1), (x1, y0, x1, y1)), ((0, -1), (x0, y0, x0, y1))):
                q = max(G[j + dj, i + di], 0); s = h - q
                if s < .9: continue
                t = min(S * 1.6, 4 + s * 1.5)
                if dj == 1: dr.rectangle((x0, y1, x1, y1 + t), fill=(*TINTE, 120)); [dr.line((x0 + e, y1, x0 + e, y1 + t), fill=(*TINTE, 170), width=1) for e in range(0, 2 * S, 5)]
                if di == 1: dr.rectangle((x1, y0, x1 + t * .45, y1 + (t if G[j + 1, i] < h else 0)), fill=(*TINTE, 110))
                dr.line(l, fill=(*TINTE, 235), width=4 if q == 0 else 3)
    # Leiterbahnen auf dem gruenen Teil, Strassenraster in der Stadt
    r3 = kp.random.Random(5) if hasattr(kp, "random") else __import__("random").Random(5)
    for _ in range(520):
        i, j = r3.randrange(4, nx - 4), r3.randrange(4, nz - 4); zo = Zo[j, i]
        if not fest[j, i] or zo not in (0, 3, 5): continue
        p = [(i, j)]; di, dj = r3.choice(((1, 0), (0, 1), (-1, 0), (0, -1)))
        for _ in range(r3.randrange(4, 16)):
            if r3.random() < .22: di, dj = r3.choice(((dj, di), (-dj, -di)))
            a_, b_ = p[-1][0] + di, p[-1][1] + dj
            if not (0 < a_ < nx and 0 < b_ < nz) or G[b_, a_] != G[j, i] or Zo[b_, a_] != zo: break
            p.append((a_, b_))
        if len(p) < 4: continue
        q = [((a_ + .5) * 2 * S, (b_ + .5) * 2 * S) for a_, b_ in p]; c = {0: (62, 118, 84), 3: (78, 108, 164), 5: (76, 144, 148)}[zo]; dr.line(q, fill=(*c, 190), width=3); [dr.ellipse((x - 6, y - 6, x + 6, y + 6), fill=(*c, 230)) for x, y in (q[0], q[-1])]
    dr.rectangle((*P(55, -50), *P(65, 50)), fill=(120, 110, 150, 150)); [dr.rectangle((*P(59.4, z), *P(60.6, z + 3)), fill=(240, 226, 150, 220)) for z in range(-48, 48, 7)]; dr.rectangle((*P(30, 13), *P(55, 21)), fill=(120, 110, 150, 150)); dr.rectangle((*P(65, -23), *P(102, -16)), fill=(120, 110, 150, 150))
    # Schrift
    def pixel(t, x, z, hoch, k, col=TINTE):                          # Nadeldrucker: Buchstaben aus runden Punkten
        fo = kp.font("Londrina", hoch); b = int(fo.getlength(t)) + 4; m = Image.new("L", (b, int(hoch * 1.4)), 0); ImageDraw.Draw(m).text((2, 0), t, font=fo, fill=255); q = np.asarray(m) > 120; X, Y = P(x, z)
        for j, i in np.argwhere(q): dr.ellipse((X + i * k - k * .56, Y + j * k - k * .56, X + i * k + k * .56, Y + j * k + k * .56), fill=(*col, 235))
        return b * k
    def write(t, x, z, s, col=TINTE, rot=0., f_="Londrina", sp=2, halo=9):
        fo = kp.font(f_, s); w = fo.getlength(t) + 60 + sp * len(t); hh = int(s * 1.8); l = Image.new("RGBA", (int(w), hh), (0, 0, 0, 0)); dd = ImageDraw.Draw(l)
        for pas in ((1, 0) if halo else (0,)):
            cx = 30
            for ch in t: dd.text((cx, hh * .7), ch, font=fo, fill=(244, 240, 226, 205) if pas else col + (245,), anchor="ls", stroke_width=halo if pas else 0, stroke_fill=(244, 240, 226, 205)); cx += fo.getlength(ch) + sp
        l = l.rotate(rot, Image.BICUBIC, True); x, y = P(x, z); lab.alpha_composite(l, (int(x - l.width / 2), int(y - l.height / 2)))
    pixel("BIN-BIN-INSEL", -124, -131, 25, 7.4); write("ausgedruckt von Frau Register", -85, -104.5, 50, (80, 82, 110), 0, "PatrickHand", 1, 0)
    for t, x, z, s in (("Ladebucht", -111, 96.5, 68), ("Datenbank", -127, -20, 72), ("Glitch-Ecksee", -44, -37, 66), ("Bauteilwald", 6, -103, 72), ("Electri*CITY", 1, 30, 66), ("Lüfterpark", 149, 34, 70), ("Tastenfeld", 6, 103, 70)): write(t, x, z, s)
    note = lambda t, x, z, r=0, s=46: write(t, x, z, s, ROT, r, "PatrickHand", 0, 6)
    note("Boot", -72, 105, 2); note("bitte leise sein!", -132, 14, 3); note("nicht reinfallen,", -47, -78, 2); note("das kribbelt", -47, -72.5, 2); note("hier wohnt", 40, -121, -2, 44); note("Volta", 40, -115.6, -2, 44); note("Achtung, Zugluft", 152, 96, -2); note("hier wohnt Tippi", 6, 111.5, 1, 42)
    red = kp.Ink()
    def arrow(p, w=2.4):
        q = kp.smooth([P(*u) for u in p]); red.line(q, w, .6); x, y = q[-1]; a = math.atan2(y - q[-8][1], x - q[-8][0]); [red.line([(x, y), (x - 22 * math.cos(a + s), y - 22 * math.sin(a + s))], w, .3) for s in (.5, -.5)]
    arrow([(-47, -69), (-49, -62), (-50, -52)]); arrow([(31, -117), (24, -104), (16, -83)]); arrow([(-126, 18), (-118, 28), (-104, 36)]); arrow([(150, 91), (142, 84), (130, 76)])
    # Windrose: ein Chip mit Beinchen
    cx, cy = P(152, 116); q = 62; dr.rectangle((cx - q, cy - q, cx + q, cy + q), fill=(*TINTE, 235)); dr.ellipse((cx - q + 12, cy - q + 12, cx - q + 26, cy - q + 26), fill=(240, 236, 222, 255))
    for i in range(5):
        e = -44 + i * 22; [dr.rectangle(b, fill=(*TINTE, 235)) for b in ((cx + e - 5, cy - q - 20, cx + e + 5, cy - q), (cx + e - 5, cy + q, cx + e + 5, cy + q + 20), (cx - q - 20, cy + e - 5, cx - q, cy + e + 5), (cx + q, cy + e - 5, cx + q + 20, cy + e + 5))]
    fo = kp.font("Londrina", 74); dr.text((cx, cy), "N", font=fo, fill=(240, 236, 222, 255), anchor="mm"); dr.polygon([(cx - 22, cy - q - 30), (cx + 22, cy - q - 30), (cx, cy - q - 74)], fill=(*ROT, 235))
    A = np.asarray(lab).astype(np.float32); im = im + (A[..., :3] - im) * (A[..., 3:] / 255 * np.clip(.90 + (n3 - .5) * .6, 0, 1)[..., None]); im = mix(im, ROT, red.arr() * .92)
    # Lochrand, Perforation, Falz und angerissene Kanten
    rand = 11 * S; loch = np.ones((H, W), np.float32)
    for x in (rand, W - rand): im = mix(im, (120, 116, 110), (np.abs(xx - x) < 1.6) * ((yy // 9) % 2 == 0) * .8)
    for x in (int(5.2 * S), W - int(5.2 * S)):
        for z in range(4, 272, 8): r = np.hypot(xx[:, max(0, x - 40):x + 40] - x, yy[:, max(0, x - 40):x + 40] - z * S); loch[:, max(0, x - 40):x + 40] *= np.clip(r - 17, 0, 1); im[:, max(0, x - 40):x + 40] = mix(im[:, max(0, x - 40):x + 40], (150, 142, 124), np.exp(-((r - 19) / 3.) ** 2) * .6)
    for c_ in (H / 3, H * 2 / 3): e = yy - c_ + (n1 - .5) * 5; im *= (1 - .15 * np.exp(-((e - 3) / 5.) ** 2) + .09 * np.exp(-((e + 4) / 4.) ** 2))[..., None]; im = mix(im, (250, 248, 240), np.exp(-(e / 1.5) ** 2) * (n3 > .5) * .6)
    r = np.hypot(xx - P(-60, 0)[0], yy - P(0, 112)[1]) + (n2 - .5) * 9; im = mix(im, (128, 84, 48), (np.exp(-((r - 118) / 5.) ** 2) * .40 + np.exp(-((r - 110) / 12.) ** 2) * .12) * np.clip((n1 - .25) * 2.4, 0, 1))
    ed = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy)); im = mix(im, (176, 156, 112), np.clip(1 - (ed + (n2 - .5) * 60) / 90, 0, 1) ** 2 * .4); al = np.clip((np.minimum(np.minimum(xx, W - xx) - 4, np.minimum(yy, H - yy) - 6 - 5 * ((xx // 9) % 2) + (n3 - .5) * 8)) * .8, 0, 1) * loch
    Image.fromarray(np.dstack([np.clip(im, 0, 255), al * 255]).astype(np.uint8), "RGBA").save(out); print("PAPIER", W, H)
if __name__ == "__main__": main(sys.argv[1])
