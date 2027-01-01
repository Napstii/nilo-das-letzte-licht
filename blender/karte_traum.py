"""Stellt die Spielmodelle als Miniaturen auf die gesteppte Decke vom Schlummerland.
blender -b --python karte_traum.py -- papier.png level.json ziel.png [breite] [samples]      (daneben muss papier_hoch.png liegen)"""
import json, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from karte_welten import *
import traum_common as tc
A = sys.argv[sys.argv.index("--") + 1:]; WID = int(A[3]) if len(A) > 3 else 960; SMP = int(A[4]) if len(A) > 4 else 16; HX, HY = 190, 182
def hgt(X, Y):                                                       # Steppdecke: weiche Kissen zu 31 Metern, ein paar Falten
    u, v = ((X + HX) % 31.) / 31., ((HY - Y) % 31.) / 31.; k = (S(u * math.pi) * S(v * math.pi)) ** .5; return .2 + 1.7 * k + 1.6 * max(0., noise.noise(V((X * .011, Y * .013, 4))))
def B(x, z, up=0.): X, Y = x - 4, -(z + 14); return V((X, Y, hgt(X, Y) + up))
reset(); blatt(HX, HY, hgt, A[0], 380, 364, A[0][:-4] + "_hoch.png", 2.2, .92, .12)
SC = {"boat": 2.4, "traumhaus0": 1.25, "traumhaus1": 1.25, "traumhaus2": 1.25, "bettbank": 1.5, "wegweiser_ufer": 1.8, "erbsenturm": flach(1.15, .8), "knopfstapel": 1.7, "garnrolle0": 1.5, "garnrolle1": 1.5, "garnrolle2": 1.5, "kissen0": 1.5, "kissen1": 1.5, "kissen2": 1.5, "kissen3": 1.5, "kissen4": 1.5, "nadelkissen": 1.6, "wollknaeuel0": 1.9, "wollknaeuel1": 1.9, "wollknaeuel2": 1.9, "wollzaun": 1.25, "sandkiste": 1.2,
      "kindwand0": flach(1., .62), "kindwand1": flach(1., .62), "klotz_blau": 1.35, "klotz_gelb": 1.35, "klotz_gruen": 1.35, "klotz_rot": 1.35, "klotzturm0": 1.5, "klotzturm1": 1.5, "klotzturm2": 1.5, "spielkiste": 1.5, "klotzbruecke": 1.3, "stapelringe": 2., "stoffball": 2., "buntstift0": 1.5, "buntstift1": 1.5, "buntstift2": 1.5, "treppenturm0": flach(1., .72), "treppenturm1": flach(1., .72), "flur_kommode": 1.5, "flur_stuhl": 1.5, "flur_schirme": 1.8,
      "mondturm0": flach(1.15, .78), "mondturm1": flach(1.15, .78), "mondgeruest0": 1.35, "mondgeruest1": 1.35, "mondwerkbank": 1.6, "sternkiste": 1.6, "mondfernrohr": 2., "mondleine": 1.3, "garderobe": 1.5, "lflur_kommode": 1.5, "pantoffel": 1.4, "altesocke": 1.5, "buchstapel": 1.6, "wollmaus": 1.8, "blechauto": 1.5, "teppichrolle": 1.3, "nachttisch": flach(1., .8), "bettvorleger": 1., "pantoffel0": 1.1, "pantoffel1": 1.1, "rodeltor": 1.3, "landekissen": 1.2, "paravent": 1., "kissenberg": 1.1, "waermflasche": 1.4, "hocker": 1.3, "buegelsteg": 1.2}
for e in json.load(open(A[1])):
    x, y, z = e["p"]; f = e["f"][:-4]; n = e["n"]; i = tc.insel(x, z)
    if n.startswith("Laterne"): mini("lantern", B(x, z), 0, 2.2)
    elif f in SC:
        k = SC[f]; g = float(tc.hoehe(i, x, z)[0]) if i else y; up = max(0., y - g)
        if up < (12 if f.startswith(("garnrolle", "klotz")) else 2.5): mini(f, B(x, z, .6 + up * (k if isinstance(k, float) else 1.)), e["r"], (k @ Matrix.Scale(e["k"], 4)) if isinstance(k, Matrix) else k * e["k"])
    elif f == "himmelbett": h = flach(1.02, .62); mini("himmelbett", B(x, z, .6), e["r"], h); mini("koenigsdecke", B(x, z, .6 + 8.2 * .62), e["r"], h); mini("baldachin", B(x, z, .6 + 24. * .62), e["r"], h)
# Dicker Mond ueber der Werft, schlafende Schafe auf der Weide, Kuscheltier im Kinderzimmer
import random; r = random.Random(4)
for x, z, w, s_ in ((92, 56, 30, 4.2), (101, 62, 200, 4.), (117, 32, -40, 4.2), (128, 49, 110, 3.8), (84, 28, 60, 4.), (112, 50, 160, 3.6)): mini("schaf", B(x, z, .7), w, s_, ohne=("brille", "schleife", "muetze"))
mini("schaf_schwarz" if os.path.exists(os.path.join(MODELS, "schaf_schwarz.glb")) else "schaf", B(165, 72, .7), 30, 5.5)
mini("albbett", B(-112, -70, .6), 20, flach(.72, .55))
for n_, c in (("ufer", 16), ("schaf", 14), ("alb", 5), ("mond", 4)):
    i = tc.ISL[n_]; k = 0
    while k < c:
        x, z = i["c"][0] + r.uniform(-1, 1) * i["r"][0] * .86, i["c"][1] + r.uniform(-1, 1) * i["r"][1] * .86
        if tc.abstand(tc.rand(n_, 2.), x, z)[0] > -4 or tc.band(n_, x, z) < 3.6 or z > i["c"][1] + i["r"][1] * .62: continue
        mini("bommelbusch", B(x, z, .5), r.uniform(0, 360), r.uniform(1.9, 2.7)); k += 1
print("TEILE", len(cache)); import karte_spiel; karte_spiel.fertig(B, HX, HY, ((-120, 110), (120, 110), (-120, -130), (120, -130)), A[2], "traum", WID, SMP)
