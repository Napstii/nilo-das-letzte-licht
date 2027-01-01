"""Stellt die Spielmodelle als Miniaturen auf das laminierte Formular von Aquarialand.
blender -b --python karte_aqua.py -- papier.png level.json ziel.png [breite] [samples]"""
import json, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from karte_welten import *
A = sys.argv[sys.argv.index("--") + 1:]; WID = int(A[3]) if len(A) > 3 else 960; SMP = int(A[4]) if len(A) > 4 else 16; HX, HY = 192, 152
def hgt(X, Y):                                                       # laminiert und einmal gerollt gewesen: zwei Ecken stehen hoch
    e = max(0., (abs(X) / HX) ** 2 + (abs(Y) / HY) ** 2 - 1.55); return .2 + 26. * e ** 2 * (1. if X * Y < 0 else .35) + .5 * max(0., noise.noise(V((X * .009, Y * .011, 2))))
def B(x, z, up=0.): X, Y = x, -(z + 54); return V((X, Y, hgt(X, Y) + up))
reset(); blatt(HX, HY, hgt, A[0], 192, 152, None, 1., .62, .12, 0.)
SC = {"boat": 2.2, "rathaus": 1.3, "topfhaus0": 1.25, "topfhaus1": 1.25, "topfhaus2": 1.25, "kokoshaus": 1.35, "truhe_alt": 2., "sardinendose": 1.3, "vulkan": 1.2, "startbogen": 1.3, "futterdose": 1.05, "hochsitz": 1.15, "pumpe": 1.35, "patrone": 1.3, "pumpenpult": 1.5, "billardtisch": 1.2}
BURG = {"burg_sued": .62, "burg_ost": .52, "burg_nord": .62, "burg_west": .62, "hauptturm": .46, "torhaus": .56, "zahnturm": .48, "glockenwand": .55, "flutbau": .55}
mini("futterinsel", B(0, 60, 1.4), 0, flach(1., 1.))
for e in json.load(open(A[1])):
    x, y, z = e["p"]; f = e["f"][:-4]; n = e["n"]
    if n.startswith("Laterne"): mini("lantern", B(x, z), 0, 2.2)
    elif f in BURG: mini(f, B(x, z), e["r"], flach(1., BURG[f]))
    elif f in SC: mini(f, B(x, z, 2.6 if f in ("futterdose", "hochsitz") else .2), e["r"], SC[f] * e["k"])
mini("schatztruhe", B(22, -60), 0, .9); mini("truhendeckel", B(22, -64.5, 6.3), 0, .9); mini("taucher", B(58, -50), 0, flach(1.12, .78)); mini("wels", B(77, -66, 1.6), -70, 1.9); mini("oktavia", B(-10, -166, .2), 0, 2.1)
import random; r = random.Random(7)
for k in range(64):
    x, z = r.uniform(22, 90), r.uniform(-17, 6)
    if abs(x - 69) < 13 and abs(z + 4) < 8 or (x < 30 and z < -8): continue
    s_ = r.uniform(.8, 1.15); mini("riesentang%d" % r.randint(0, 2), B(x, z), r.uniform(0, 360), flach(s_ * 1.1, s_ * .62))
for x, z in ((-20, -20), (-26, -34), (-88, 30), (-30, 60), (30, 62), (72, 44), (88, 58), (-14, -48), (30, 48), (-70, -62), (-92, 66), (44, 30), (92, -34), (14, -36), (-44, -64)): mini("koralle%d" % r.randint(0, 2), B(x + r.uniform(-2, 2), z + r.uniform(-2, 2)), r.uniform(0, 360), r.uniform(1.6, 2.3))
for x, z in ((-46, 40), (-62, 43), (-76, 39)): mini("riesenmuschel%d" % r.randint(0, 2), B(x, z), r.uniform(0, 360), 1.5)
print("TEILE", len(cache)); import karte_spiel; karte_spiel.fertig(B, HX, HY, ((-95, 75), (95, 75), (-95, -75), (95, -75)), A[2], "aqua", WID, SMP)
