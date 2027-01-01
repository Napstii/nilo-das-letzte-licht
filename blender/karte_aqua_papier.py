#!/usr/bin/env python3
"""Druckt den Lageplan von Aquarialand: ein Formular aus Kurts Rathaus, auf dem Pips mit Wachsstiften herumgemalt hat (Papier fuer karte_aqua.py).
python3 blender/karte_aqua_papier.py ziel.png      Norden oben, Bodenhoehen und Wege aus aqua_common"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, scipy.ndimage as ni
from PIL import Image, ImageDraw
import karte_papier as kp, aqua_common as ac
S = 8; XL, ZT = -192, -206; BR, HO = 384, 304; W, H = BR * S, HO * S; kp.S, kp.W, kp.H = S, W, H; rng = np.random.default_rng(31); mix = kp.mix; TINTE = (30, 62, 104); ROT = (204, 44, 52)
def P(x, z): return ((x - XL) * S, (z - ZT) * S)
def main(out):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); X, Z = xx / S + XL, yy / S + ZT; n1, n2, n3 = kp.fractal(H, W, 3, 5, 71), kp.fractal(H, W, 14, 4, 72), kp.fractal(H, W, 70, 3, 73)
    im = np.ones((H, W, 3), np.float32) * (226, 238, 236); im = mix(im, (206, 214, 196), np.clip((n1 - .5) * 2, 0, 1) * .4)
    fein, grob = np.minimum(xx % (4 * S), yy % (4 * S)) < 1.2, np.minimum(xx % (20 * S), yy % (20 * S)) < 2.2; im = mix(im, (150, 196, 214), fein * .34 + grob * .30)
    # Meer rings um das Becken: gedruckte Wellen, nach aussen immer seltener
    d = np.maximum(np.maximum(np.abs(X) - 103, 0), np.maximum(np.abs(Z) - 83, 0)); bau = ((X > -84) & (X < 47) & (Z < -80) & (Z > -140)) | (np.hypot(X + 10, Z + 168) < 30); w = np.sin(Z * 2.1 + 1.1 * np.sin(X * .62)); im = mix(im, (104, 168, 206), np.clip((w - .82) * 7, 0, 1) * np.clip(1 - d / 30, 0, 1) * (d > 0) * ~bau * .8)
    # Becken: Kies mit Hoehenlinien und weichem Licht von Nordwesten
    x = np.linspace(-100, 100, 401); z = np.linspace(-80, 80, 321); xg, zg = np.meshgrid(x, z); h = ac.hoehe(xg, zg); weg = ac.weg(xg, zg); k = np.stack([(Z + 80) * 2, (X + 100) * 2]); inn = (np.abs(X) < 100) & (np.abs(Z) < 80)
    hh = ni.map_coordinates(h, k, order=1, mode="nearest"); we = ni.map_coordinates(weg, k, order=1, mode="nearest"); gz, gx = np.gradient(ni.gaussian_filter(hh, 5)); hell = np.clip(1 + (gx * .7 + gz) * 9, .78, 1.18)
    pal = np.array([(168, 196, 190), (206, 212, 184), (236, 222, 180), (250, 236, 200)], np.float32); t = np.clip((hh - 1) / 9, 0, .999) * 3; i0 = t.astype(int); sand = pal[i0] + (pal[np.minimum(i0 + 1, 3)] - pal[i0]) * (t - i0)[..., None]; sand *= hell[..., None] * (1 + .10 * (n2 - .5))[..., None]
    lin = np.abs((hh / 1.0) % 1 - .5); gh = np.hypot(gx, gz); lin = np.clip(1.4 - lin / np.maximum(gh, 1e-4) * .9, 0, 1); sand = mix(sand, (150, 124, 96), lin * .42)
    kies = ni.gaussian_filter(rng.random((H, W)), 1.3); kies = (kies - .5) / kies.std(); sand = mix(sand, (255, 255, 250), np.clip(kies - 1.9, 0, 1) * .6); sand = mix(sand, (136, 128, 120), np.clip(-kies - 2.0, 0, 1) * .5)
    nug = (we < 1.7) * np.clip((.42 - np.hypot((X * .9 + .5 * (np.floor(Z * .9) % 2)) % 1 - .5, (Z * .9) % 1 - .5)) * 9, 0, 1); sand = mix(sand, (250, 250, 240), (we < 1.9) * .55); fa = np.array([(88, 172, 196), (120, 196, 168), (108, 148, 210)], np.float32)[(np.floor(X * .9) * 7 + np.floor(Z * .9) * 3).astype(int) % 3]; sand = sand * (1 - nug[..., None] * .75) + fa * nug[..., None] * .75
    im = np.where(inn[..., None], sand, im)
    lab = Image.new("RGBA", (W, H), (0, 0, 0, 0)); dr = ImageDraw.Draw(lab)
    # Gegenden farbig angelegt, wie mit Buntstift auf dem Amt
    def flaeche(pts, c, sch):
        m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).polygon([P(*p) for p in ac.glatt_(pts + [pts[0]], 10)], fill=255); m = np.asarray(m) / 255.; s = .5 + .5 * np.sin((xx * math.cos(sch) + yy * math.sin(sch)) * .42 + n2 * 9); return ni.gaussian_filter(m, 2) * (.34 + .34 * s) * (.6 + .8 * n3), c, m
    for pts, c, a in (([(22, -20), (36, -24), (52, -22), (66, -22), (88, -22), (94, -6), (90, 8), (78, 11), (58, 10), (40, 11), (24, 6), (18, -8)], (72, 160, 96), .7), ([(-96, -36), (-70, -42), (-44, -36), (-30, -14), (-34, 14), (-52, 24), (-82, 22), (-96, 4)], (196, 120, 180), -.6), ([(-24, 12), (-8, 6), (14, 6), (26, 16), (28, 32), (12, 40), (-10, 40), (-24, 30)], (236, 140, 70), .4), ([(34, -68), (60, -72), (80, -62), (78, -40), (58, -32), (38, -42)], (80, 130, 190), 1.1)):
        q, c_, m = flaeche(pts, c, a); im = mix(im, c_, q); r = np.clip(1 - np.abs(ni.distance_transform_edt(m > .5) - 3) / 2.2, 0, 1); im = mix(im, c_, r * .7)
    # Glas: dicke Doppellinie mit Glanz
    for e, b, c, a in ((102.2, 2.2, (70, 142, 190), .85), (102.2, .7, (232, 248, 252), .9), (100.2, .45, (30, 62, 104), .95), (104.3, .45, (30, 62, 104), .95)):
        r = np.maximum(np.abs(X) - (e - 100), np.abs(Z) * 1. + 20 - (e - 100)); r = np.maximum(np.abs(X), np.abs(Z) + 20) - e; im = mix(im, c, np.clip((b / 2 - np.abs(r)) * S * .6, 0, 1) * a)
    # Filterwerk und Orgelsaal: Grundriss
    def zimmer(pts, c=(186, 202, 214)): q = [P(*p) for p in pts]; dr.polygon(q, fill=(*c, 255)); dr.line(q + [q[0]], fill=(*TINTE, 255), width=9, joint="curve"); dr.line(q + [q[0]], fill=(214, 226, 234, 255), width=3, joint="curve")
    zimmer([(-60, -84.5), (40, -84.5), (40, -134), (-60, -134)]); zimmer([(-79, -87), (-60, -87), (-60, -99), (-79, -99)], (206, 196, 170)); zimmer([(-15, -134), (-5, -134), (-5, -142), (-15, -142)], (206, 196, 170)); q = [(-10 + 26 * math.cos(a), -168 + 26 * math.sin(a)) for a in np.linspace(0, math.tau, 60, endpoint=False)]; zimmer(q, (212, 176, 190))
    for a in range(0, 360, 15): c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); dr.line((*P(-10 + 22 * c, -168 + 22 * s), *P(-10 + 24.6 * c, -168 + 24.6 * s)), fill=(*TINTE, 150), width=3)
    for z_ in (-96, -108, -121): dr.line((*P(-58, z_), *P(38, z_)), fill=(*TINTE, 46), width=3)
    dr.ellipse((*P(-15, -85), *P(-5, -75)), fill=(224, 168, 70, 255), outline=(*TINTE, 255), width=5); [dr.line((*P(-10, -80), *P(-10 + 4.7 * math.cos(a), -80 + 4.7 * math.sin(a))), fill=(*TINTE, 230), width=5) for a in np.linspace(0, math.tau, 8, endpoint=False)]
    # Futterinsel schwimmt oben: gestrichelt
    for i in range(40): a, b = math.tau * i / 40, math.tau * (i + .55) / 40; r = 15.; dr.line([P(0 + r * math.cos(a + (b - a) * t_), 60 + r * math.sin(a + (b - a) * t_)) for t_ in (0, .5, 1)], fill=(*TINTE, 230), width=5)
    dr.ellipse((*P(-14.3, 45.7), *P(14.3, 74.3)), fill=(244, 222, 160, 150))
    fo = lambda f, s: kp.font(f, s)
    def text(t, x, z, s, c=TINTE, f="CourierPrime", anker="ls", a=235): dr.text(P(x, z), t, font=fo(f, s), fill=(*c, a), anchor=anker)
    def name(t, x, z, s, rot=0., c=TINTE, f="Londrina", halo=(244, 248, 240), hb=9):
        q = fo(f, s); w = int(q.getlength(t)) + 60; l = Image.new("RGBA", (w, int(s * 1.7)), (0, 0, 0, 0)); d = ImageDraw.Draw(l); d.text((30, s * 1.15), t, font=q, fill=(*halo, 215), anchor="ls", stroke_width=hb, stroke_fill=(*halo, 215)); d.text((30, s * 1.15), t, font=q, fill=(*c, 250), anchor="ls"); l = l.rotate(rot, Image.BICUBIC, True); u, v = P(x, z); lab.alpha_composite(l, (int(u - l.width / 2), int(v - l.height / 2)))
    for t, x, z, s in (("Kiesgarten", 2, 39.5, 76), ("Plastikschloss", -64, 27, 74), ("Plastikwald", 62, 15.5, 76), ("Taucher und Truhe", 31, -75, 58), ("Muschelgasse", -58, 49.5, 58), ("Filterwerk", -10, -106, 80), ("Orgelsaal", -10, -148.5, 66), ("Futterinsel (schwimmt oben)", 0, 78.8, 50)): name(t, x, z, s)
    # Formularkopf links
    def kasten(x0, z0, x1, z1, fuell=(238, 246, 242, 235), b=6): dr.rectangle((*P(x0, z0), *P(x1, z1)), fill=fuell, outline=(*TINTE, 245), width=b)
    kasten(-184, -198, -66, -152); text("STADTVERWALTUNG KIESGARTEN", -179, -191, 42); dr.line((*P(-184, -188.5), *P(-66, -188.5)), fill=(*TINTE, 240), width=4); dr.text(P(-125, -171), "AQUARIALAND", font=fo("LilitaOne", 122), fill=(*TINTE, 245), anchor="mm"); text("Lageplan, Formular 14 b, in dreifacher Ausfertigung", -179, -156, 27)
    kasten(-184, -149, -94, -93, b=4); zeilen = (("Ausgestellt von:", "Kurt"), ("Länge:", "200 m"), ("Breite:", "160 m"), ("Tiefe:", "ja"), ("Wasser:", None))
    for i, (a, b) in enumerate(zeilen): z = -140.5 + i * 9; text(a, -179, z, 34); (text(b, -131, z, 34, (20, 40, 80)) if b else None); b and dr.line((*P(-131.5, z + 1.6), *P(-98, z + 1.6)), fill=(*TINTE, 120), width=2)
    for i, (t, an) in enumerate((("klar", False), ("trüb", True))):
        x = -147 + i * 27; dr.rectangle((*P(x, -108.8), *P(x + 5, -103.8)), outline=(*TINTE, 245), width=5, fill=(246, 250, 246, 255)); text(t, x + 7, -104.4, 38)
        if an: dr.line([P(x + .8, -107), P(x + 2.4, -104.6), P(x + 6.4, -111.4)], fill=(20, 40, 80, 255), width=9, joint="curve")
    text("Bitte nicht an die Scheibe klopfen.", -179, -96.6, 27)
    # Badeordnung rechts
    kasten(112, -198, 184, -128, b=4); text("BADEORDNUNG", 148, -189, 50, anker="ms"); dr.line((*P(112, -186), *P(184, -186)), fill=(*TINTE, 240), width=4)
    for i, t in enumerate(("1. Nicht rennen.", "2. Nicht vom Rand", "   springen.", "3. Nicht hupen.", "4. Nicht nass", "   werden.", "gez. Quack")): text(t, 117, -178 + i * 7.6, 36)
    dr.line((*P(116, -149.1), *P(158, -149.1)), fill=(*ROT, 210), width=7); dr.line((*P(116, -141.5), *P(151, -141.5)), fill=(*ROT, 210), width=7)
    A = np.asarray(lab).astype(np.float32); im = im + (A[..., :3] - im) * (A[..., 3:] / 255 * np.clip(.93 + (n3 - .5) * .35, 0, 1)[..., None])
    # Stempel
    st = Image.new("L", (900, 900), 0); d = ImageDraw.Draw(st); [d.ellipse((a, a, 900 - a, 900 - a), outline=255, width=b) for a, b in ((30, 20), (70, 7), (250, 7))]; f1, f2 = fo("BowlbyOneSC", 92), fo("CourierPrime", 74)
    def kreis(t, r, mitte, ft, um=False):
        ges = sum(ft.getlength(c) + 8 for c in t); w = mitte - ges / r / 2 * (1 if not um else -1)
        for c in t:
            b = (ft.getlength(c) + 8) / r; w += (b / 2) * (1 if not um else -1); l = Image.new("L", (200, 200), 0); ImageDraw.Draw(l).text((100, 100), c, font=ft, fill=255, anchor="mm"); l = l.rotate(-math.degrees(w) - 90 + (180 if um else 0), Image.BICUBIC); u, v = 450 + r * math.cos(w), 450 + r * math.sin(w); st.paste(255, (int(u - 100), int(v - 100)), l); w += (b / 2) * (1 if not um else -1)
    kreis("RATHAUS KIESGARTEN", 322, -math.pi / 2, fo("BowlbyOneSC", 54)); kreis("* Abt. Wasser *", 312, math.pi / 2, f2, True); d.rectangle((20, 372, 880, 528), fill=0); d.rectangle((26, 378, 874, 522), outline=255, width=12); d.text((450, 452), "GENEHMIGT", font=fo("BowlbyOneSC", 116), fill=255, anchor="mm")
    st = np.asarray(st.rotate(14, Image.BICUBIC).resize((int(52 * S), int(52 * S)), Image.LANCZOS)) / 255.; u, v = (int(q) for q in P(-176, -84)); s = np.s_[v:v + st.shape[0], u:u + st.shape[1]]; im[s] = mix(im[s], ROT, st * np.clip(1.25 - n3[s] * .9, 0, 1) * .82)
    # Wachsstift: Pips hat mitgemalt
    wachs = Image.new("RGBA", (W, H), (0, 0, 0, 0)); wd = ImageDraw.Draw(wachs)
    def strich(pts, c, w=11, zu=False):
        q = np.array([P(*p) for p in (ac.glatt_(pts + ([pts[0]] if zu else []), 12) if len(pts) > 2 else [tuple(np.array(pts[0]) + (np.array(pts[1]) - pts[0]) * t) for t in np.linspace(0, 1, 20)])]); q = q + rng.normal(0, 1.1, q.shape); wd.line([tuple(a) for a in q], fill=(*c, 255), width=w, joint="curve"); [wd.ellipse((a[0] - w / 2, a[1] - w / 2, a[0] + w / 2, a[1] + w / 2), fill=(*c, 255)) for a in q]
    def krake(x, z, g, c, auge=True):
        for i in range(8): a = -1.15 + i * 2.3 / 7; strich([(x + g * .55 * a, z + g * .25), (x + g * (.85 * a), z + g * .9), (x + g * (1.25 * a), z + g * (1.25 - .2 * abs(a))), (x + g * (1.25 * a + .18), z + g * (1.02 - .2 * abs(a)))], c, int(7 + g * .35))
        strich([(x - g * .75, z + g * .25), (x - g * .8, z - g * .5), (x, z - g * 1.05), (x + g * .8, z - g * .5), (x + g * .75, z + g * .25), (x, z + g * .5)], c, int(9 + g * .4), True)
        for i in range(9): t = -.7 + i * .17; strich([(x + g * t, z - g * .55 * math.sqrt(max(0, 1 - t * t)) - g * .25), (x + g * (t + .12), z + g * .32)], c, int(7 + g * .3))
        for e in (-.3, .3): strich([(x + g * (e - .13), z - g * .15), (x + g * e, z - g * .32), (x + g * (e + .13), z - g * .15), (x + g * e, z + g * .02)], (40, 34, 60), 10, True)
        strich([(x - g * .25, z + g * .18), (x, z + g * .32), (x + g * .25, z + g * .18)], (40, 34, 60), 9)
    krake(40, -176, 13, (226, 60, 132)); krake(68, -169, 6.5, (238, 120, 44))
    lb = Image.new("RGBA", (W, H), (0, 0, 0, 0)); ld = ImageDraw.Draw(lb)
    def krakel(t, x, z, s, c, rot=0.):
        q = fo("CaveatBrush", s); l = Image.new("RGBA", (int(q.getlength(t) * 1.15) + 60, int(s * 1.8)), (0, 0, 0, 0)); d = ImageDraw.Draw(l); u = 20
        for ch in t: k = fo("CaveatBrush", s * rng.uniform(.88, 1.14)); d.text((u, s * 1.2 + rng.normal(0, s * .05)), ch, font=k, fill=(*c, 255), anchor="ls"); u += k.getlength(ch) * 1.06
        l = l.rotate(rot, Image.BICUBIC, True); u, v = P(x, z); wachs.alpha_composite(l, (int(u - l.width / 2), int(v - l.height / 2)))
    krakel("meine Mama!", 45, -151, 76, (226, 60, 132), 3); krakel("ich", 78, -157, 66, (238, 120, 44), -6); strich([(21, -172), (16, -171), (11, -168)], (226, 60, 132), 10); strich([(15, -174.5), (11, -168), (17, -164.5)], (226, 60, 132), 10)
    krakel("hier wohnt Turbo", 142, 64, 64, (60, 140, 90), -3); strich([(108, 62), (97, 62.5), (84, 61)], (60, 140, 90), 9); strich([(90, 57.5), (84, 61), (90.5, 65)], (60, 140, 90), 9); krakel("der beißt nicht, der pennt nur", 150, -60, 46, (196, 100, 40), 2); strich([(113, -58.5), (98, -58), (82, -55)], (196, 100, 40), 9); strich([(88, -59), (82, -55), (88, -52)], (196, 100, 40), 9)
    krakel("Boot", 30, 88.5, 60, (60, 110, 190), 2); 
    a = np.asarray(wachs).astype(np.float32); korn = ni.gaussian_filter(rng.random((H, W)), 1.1); korn = (korn - .5) / korn.std(); k = np.clip(.92 + korn * .32, 0, 1) * a[..., 3] / 255; im = mix(im, a[..., :3], k * .9)
    # laminiert: runde Ecken, Glanz, Kalkraender, ein Wasserfleck
    ed = np.minimum(np.minimum(xx, W - 1 - xx), np.minimum(yy, H - 1 - yy)); R = 9 * S; cx, cy = np.maximum(R - np.minimum(xx, W - 1 - xx), 0), np.maximum(R - np.minimum(yy, H - 1 - yy), 0); ed = np.where((cx > 0) & (cy > 0), R - np.hypot(cx, cy), ed); al = np.clip(ed - 2, 0, 1)
    im = mix(im, (244, 250, 250), (ed < 3.2 * S) * .75); im = mix(im, (120, 150, 160), np.clip(1 - np.abs(ed - 3.2 * S) / 2, 0, 1) * .6)
    for u, v, r, k in ((-150, 52, 15, .30), (150, 6, 11, .26), (88, -96, 9, .22)): q = np.hypot(xx - P(u, 0)[0], yy - P(0, v)[1]) + (n2 - .5) * 16; im = mix(im, (252, 254, 252), np.exp(-((q - r * S) / 4.) ** 2) * k * 2 + (q < r * S) * k * .25)
    im = np.clip(im, 0, 255) * (1 + (rng.random((H, W)) - .5) * .03)[..., None]; Image.fromarray(np.dstack([np.clip(im, 0, 255), al * 255]).astype(np.uint8), "RGBA").save(out); print("FORMULAR", W, H)
if __name__ == "__main__": main(sys.argv[1])
