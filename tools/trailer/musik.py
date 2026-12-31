"""Musik fuer den Trailer: Nilos Lied "Leuchte mir heim" (MEL in tools/synth.py) wandert durch alle Welten.
Spieldose, deren Feder ablaeuft - Aufbruch - Suessigkeiten - Zirkus in Moll - 8-Bit - ganzes Orchester - Spieldose - Schluss.
Aufruf: python3 tools/trailer/musik.py ziel.wav"""
import os, sys, random, numpy as np
H = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [H, os.path.join(H, "..")]
import band as b, zeiten as z
from synth import MEL, PROG, SR
from scipy.io import wavfile
from scipy.signal import butter, sosfilt
b.AK.update({"B7": (11, [3, 6, 9, 11]), "E": (4, [4, 8, 11]), "C#m": (1, [1, 4, 8]), "Gm": (7, [7, 10, 2]), "Asus": (9, [9, 2, 4]), "D/F#": (6, [2, 6, 9]), "Dadd": (2, [2, 4, 6, 9])})
r = random.Random(5); ALLE = {}; note = lambda *a: b.note(*a)
def teil(start, takt, akkorde, fn, tr=0, uhr=None):
    """Ein Abschnitt in eigenen Schlaegen; danach in Sekunden umgerechnet und ins grosse Blatt uebertragen"""
    b.SPUR = {}; b.CH = [(i * 4, 4, c) for i, c in enumerate(akkorde)]; fn(); uhr = uhr or (lambda t: t * takt)
    for sp, q in b.SPUR.items(): ALLE.setdefault(sp, []).extend((start + uhr(t), max(.05, uhr(t + d) - uhr(t)), m + (tr if b.MIX[sp][0] != 128 else 0), max(1, min(127, int(v))), y) for t, d, m, v, y in q)
def aus(von, bis): return [(t - von, d, m) for t, d, m in MEL if von <= t < bis]
def wechsel(sp, lo, hi, v, von=0, bis=99, form=(0, 1, 2, 1), schritt=.5, lang=.32, n=3):          # kurze Streicher: treibende Akkordtoene
    for t, d, c in b.CH:
        if von <= t < bis: q = b.leiter(c, lo, hi); [note(sp, t + k * schritt, lang, q[form[k % len(form)] % len(q)], (v(t + k * schritt) if callable(v) else v) + (14 if k * schritt % 2 == 0 else 5 if k * schritt % 1 == 0 else 0) + r.randint(-4, 4)) for k in range(int(d / schritt))]

b.neu(60, z.ENDE + 1, ["D"], sanft=True, hall=(2.5, 1.9), hin={
    "dose": (0, 10, "a", -2., .04, .42, 0, 200), "dose2": (0, 10, "a", -5., .10, .5, 0, 200), "uhr": (10, 115, "a", -21., -.25, .25, 0, 500), "solocello": (0, 42, "a", -7., .18, .45, -60, 60), "nebel": (0, 49, "a", -12., .0, .5, -140, 90), "tief": (50, 49, "a", -9., 0, .3, -120, 30), "zittern": (0, 44, "a", -10., -.1, .4, -40, 120),
    "klavier": (0, 0, "a", -7., .16, .28, 0, 50), "kurz": (0, 48, "a", -7.5, -.28, .26, -20, 140), "kurztief": (40, 48, "a", -6.5, .28, .22, -20, 55), "horn": (0, 60, "a", -2.5, -.24, .42, -85, 90), "geigen": (20, 48, "a", -1., -.16, .36, -50, 180), "holz": (0, 73, "a", -6., .22, .36, -40, 250), "bassz": (0, 32, "a", -8., 0, .08, -12, 38), "flaeche": (0, 49, "a", -9., .05, .38, -120, 130),
    "marimba": (0, 12, "a", -5., .28, .22, 0, 120), "vibrafon": (0, 11, "a", -2.5, -.10, .3, 0, 150), "zupf": (0, 45, "a", -6., -.30, .26, 0, 120), "celesta": (0, 8, "a", -6., .32, .36, 0, 250), "floete": (0, 73, "a", -3.5, .10, .32, -40, 240), "schellen": (128, 0, "a", -14., .4, .2, 0, 400), "besen": (128, 40, "a", -8., .05, .16, 0, 60), "klarinette": (0, 71, "a", -4., -.24, .28, -8, 160),
    "akkordeon": (0, 21, "a", -4.5, -.26, .24, -40, 180), "orgel": (0, 82, "a", -4., .16, .32, -10, 230), "xylofon": (0, 13, "a", -8., .34, .24, 0, 300), "tubaz": (0, 58, "a", -4.5, .05, .18, -45, 38), "posz": (0, 57, "a", -6., -.36, .26, -38, 80), "trommel": (128, 48, "a", -8., -.06, .24, 0, 50), "trompz": (0, 59, "a", -5., .22, .28, -12, 200),
    "puls": ("chip", .25, "a", -2., -.08, .24, 0, 180), "echo": ("chip", .125, "a", -11., .45, .36, 0, 250), "arp": ("chip", .5, "a", -13., -.40, .26, 0, 260), "schlag": ("chip", "schlag", "a", -11., 0, .12, 0, 40), "synbass": (0, 38, "a", -5., 0, .06, -5, 36), "beat": (128, 16, "a", -5., -.04, .18, 0, 38),
    "gh": (20, 48, "a", 1., -.18, .36, -50, 180), "gho": (25, 48, "a", -4., .10, .4, -50, 260), "ho": (0, 60, "a", -.5, -.26, .42, -85, 90), "tro": (0, 56, "a", -3., .16, .34, -4, 180), "po": (0, 57, "a", -4., .30, .30, -38, 70), "tu": (0, 58, "a", -6., .05, .24, -45, 34), "ce": (40, 48, "a", -5., .26, .30, -70, 60), "ost": (0, 48, "a", -6.5, -.30, .24, -20, 160), "osttief": (50, 48, "a", -6., .22, .2, -20, 45), "harfe": (0, 46, "a", -9., -.38, .36, 0, 80), "glocken": (0, 9, "a", -14., .32, .4, 0, 500), "blech": (0, 61, "a", -7., .22, .36, -70, 110),
    "pauke": (0, 47, "a", -5., 0, .36, 0, 36), "taiko": (0, 116, "a", -7., -.12, .34, 0, 32), "gross": (8, 116, "a", -5., 0, .42, 0, 26), "marsch": (128, 48, "a", -8., .10, .26, 0, 60), "becken": (128, 48, "a", -9., .12, .42, 0, 200), "sog": (0, 119, "a", -12., 0, .3, 0, 200), "schlussdose": (0, 10, "a", -7., .06, .5, 0, 250), "roehre": (0, 14, "a", -12., -.2, .5, 0, 120)})

# ---------------------------------------------------------------- A: Spieldose, die Feder laeuft ab
def uhr_a(t): return t * z.A_TAKT if t <= 12 else 12 * z.A_TAKT + (4 * 1.22) * ((t - 12) / 4) ** 1.18
def dunkel():
    for t, d, m in aus(0, 16): note("dose", t, max(d, 1.2), m + 12, 84 - (12 if t >= 11.5 else 0)); (note("dose", t, 2, m, 48) if t % 4 == 0 else 0)
    for t, q in ((0, (62, 69)), (2, (66,)), (4, (57, 64)), (6, (61,)), (8, (59, 66)), (10, (62,)), (12, (55, 62))): [note("dose", t, 2.5, m, 46) for m in q]
    for t in range(13): note("uhr", t, .2, 34, 62 if t % 2 else 48)
    for k, t in enumerate((13, 14, 15.1)): note("uhr", t, .2, 34, 40 - k * 9)
    b.liegend("nebel", 50, 66, lambda t: 44 + 2 * t)
    for t, d, m in ((4, 4, 57), (8, 2, 59), (10, 2, 62), (12, 4.6, 58)): note("solocello", t, d, m, 60 + t)      # letzter Takt: G-Moll, das Licht geht aus
    note("tief", 12, 5, 31, 62); note("gross", 13.6, 3, 40, 58)
teil(z.A0, 1, "D A Bm Gm".split(), dunkel, 0, uhr_a)

# ---------------------------------------------------------------- Aufziehen: Knacken im Bild, die Streicher spannen sich
def spannen():
    for k, m in enumerate((57, 57, 57, 57, 57, 57, 57)): note("kurztief", k * .5, .3, m - (0 if k % 2 else 12), 44 + k * 7)
    [note("zittern", 0, 3.55, m, 50) for m in (57, 62)]; [note("zittern", 1.8, 1.75, m, 70) for m in (64, 69)]; note("tief", 0, 3.5, 33, 50); note("becken", 2.0, 1.6, 59, 36); [note("pauke", 2.6 + k * .125, .12, 45, 34 + 8 * k) for k in range(8)]
    [note("dose", 1.9 + k * .27, .8, m, 60 + k * 5) for k, m in enumerate((81, 81, 81, 86, 86, 86))]
teil(z.AUFZIEHEN, 1, ["A"], spannen)

# ---------------------------------------------------------------- B: Aufbruch
def aufbruch():
    M = aus(16, 32); st = lambda t: 66 + 2 * t
    note("becken", 0, 3, 57, 74); note("gross", 0, 2, 40, 88); b.zerlegt("klavier", 62, 86, (0, 1, 2, 3, 2, 1, 3, 2), lambda t: 70 + t, lang=1.0)
    wechsel("kurz", 62, 79, st, form=(0, 2, 1, 2)); wechsel("kurztief", 45, 60, st, form=(0, 0, 1, 0, 0, 2, 0, 1))
    for t, d, m in M: note("klavier", t, d, m, 86); note("holz", t, d, m + 12, 78 if t >= 8 else 62)
    b.singt("horn", M, 88, -12); b.singt("geigen", M, 82, 0, 0, 8); b.liegend("flaeche", 54, 69, st)
    for i, (t, d, c) in enumerate(b.CH):
        g = b.gt(c, 38); note("bassz", t, 1.4, g, 92); note("bassz", t + 1.5, .4, g, 78); note("bassz", t + 2, 1.8, g, 86)
        for k, v in ((0, 92), (1.5, 62), (2, 78), (3, 70), (3.5, 66)): (note("taiko", t + k, .4, 48 if k else 43, v + 5 * i) if i else 0)
    [note("taiko", 14 + k * .25, .2, 48, 62 + 7 * k) for k in range(8)]; note("becken", 14, 2, 59, 62); b.zerlegt("harfe", 62, 90, (0, 1, 2, 3, 4, 5, 6, 7), 70, von=12, schritt=.5)
teil(z.B0, z.T, "D A G A".split(), aufbruch)

# ---------------------------------------------------------------- C1: Suesses Paradies. Nilos Lied wippt
def naschen():
    M = aus(0, 16); W = []                                                 # gleiche Toene, tanzend: jeder lange Ton wird aufgeteilt
    for t, d, m in M: W += [(t, .42, m), (t + 1, .3, m), (t + 1.5, .42, m)] if d >= 2 else [(t, min(d, .7), m)]
    note("becken", 0, 2, 57, 64); [note("vibrafon", t, d + .2, m + 12, 96) for t, d, m in W]; [note("marimba", t, d, m, 90) for t, d, m in W]; [note("celesta", t + .5, .4, m, 70) for t, _, c in b.CH for m in b.lage(c, 78, 92, 3, (81, 86, 90))]
    b.singt("floete", M, 92, 12, 0, 8); b.singt("klarinette", [(3, 1, 69), (7, .5, 69), (7.5, .5, 71), (11, 1, 78), (14, .5, 71), (14.5, .5, 74), (15, .9, 76)], 84)
    for i, (t, d, c) in enumerate(b.CH):
        g = b.gt(c, 38); u = b.lage(c, 60, 74, 3, (62, 66, 69)); [note("bassz", t + k, l, g + a, 98) for k, l, a in ((0, .8, 0), (1.5, .4, 7 if g < 43 else -5), (2, .8, 7 if g < 43 else -5), (3, .5, 0), (3.5, .4, 2))]
        for k in (.5, 1.5, 2.5, 3.5): [note("zupf", t + k, .3, m, 86) for m in u]
        for k in range(8): note("schellen", t + k * .5, .2, 70, 70 if k % 2 else 48)
        for k, n_, v in ((0, 36, 90), (1, 38, 84), (2, 36, 84), (2.5, 36, 60), (3, 38, 90)): note("besen", t + k, .3, n_, v)
        for k in range(8): note("besen", t + k * .5, .2, 42, 48 + 18 * (k % 2))
        l = b.leiter(c, 78, 98); [note("glocken", t + 2 + k * .25, .4, l[k % len(l)], 72) for k in range(8)] if i % 2 else 0
    b.liegend("flaeche", 57, 71, 62); [note("harfe", 15 + k * .125, .6, m, 74) for k, m in enumerate((69, 73, 76, 79, 81, 85, 88, 91))]
teil(z.C1, z.T, "D A Bm G".split(), naschen)

# ---------------------------------------------------------------- C2: Zirkus. Dieselbe Weise eine Terz tiefer in Moll, Hm-ta
def manege():
    M = [(0,1.4,71),(1.5,.45,73),(2,.9,74),(3,.45,78),(3.5,.45,74), (4,1.4,73),(5.5,.45,71),(6,1.8,70), (8,.9,71),(9,.9,74),(10,1.4,78),(11.5,.45,76), (12,1.9,76),(14,.45,79),(14.5,.45,78),(15,.45,76),(15.5,.45,73)]
    note("becken", 0, 2, 57, 78); [note("orgel", t, d, m + 12, 88) for t, d, m in M]; [note("akkordeon", t, d, m, 100) for t, d, m in M]; b.singt("klarinette", M, 88, 0); [note("xylofon", t, .3, m + 24, 84) for t, d, m in M]
    b.singt("trompz", M, 92, 0, 0, 8); [note("posz", t, d, m, 100, y) for t, d, m, y in ((6, .4, 58, ""), (6.5, .4, 57, ""), (7, .9, 54, "s"), (13, .9, 55, "f"))]
    for i, (t, d, c) in enumerate(b.CH):
        g = b.gt(c, 35); q5 = g + 7 if g < 40 else g - 5; u = b.lage(c, 60, 74, 3, (62, 66, 71))
        for k in range(4): note("tubaz", t + k, .5, g if k % 2 == 0 else q5, 100 - 8 * (k % 2)); [note("zupf", t + k + .5, .25, m, 88) for m in u]; note("trommel", t + k, .3, 36, 96 - 10 * (k % 2)); note("trommel", t + k + .5, .2, 38, 84); (note("trommel", t + k + .75, .1, 38, 54) if k % 2 else 0)
        note("trommel", t, 1, 49, 74) if i == 2 else 0
    b.liegend("zittern", 58, 72, 60); [note("trommel", 14 + k * .25, .2, 38, 66 + 6 * k) for k in range(8)]; [note("klarinette", 15 + k * .125, .12, m, 84) for k, m in enumerate((78, 79, 80, 81, 82, 83, 84, 85))]
teil(z.C2, z.T, "Bm F#7 G F#7".split(), manege)

# ---------------------------------------------------------------- C3: Bin-Bin-Insel. Der zweite Teil des Liedes aus dem Spielgeraet
def neon():
    M = aus(32, 48); note("becken", 0, 2, 57, 80); note("gross", 0, 1.5, 40, 100); b.singt("puls", M, 98); b.singt("echo", M, 80, 0, .75); b.flirren("arp", 67, 91, 76)
    b.singt("horn", M, 92, -12, 0, 8); b.singt("geigen", M, 92, 0, 0, 8); b.liegend("flaeche", 55, 71, 70)
    for i, (t, d, c) in enumerate(b.CH):
        g = b.gt(c, 31)
        for k in range(16): note("synbass", t + k * .25, .2, g + (12 if k % 4 == 2 and g < 40 else 0), 104 if k % 4 == 0 else 80)
        for k in range(4): note("beat", t + k, .3, 36, 112); (note("beat", t + k, .3, 38, 100) if k % 2 else 0)
        for k in range(16): note("schlag", t + k * .25, .1, 46 if k % 4 == 2 else 42, 88 if k % 4 == 2 else 54)
    wechsel("kurz", 62, 81, 84, 8, form=(0, 2, 1, 2, 3, 2, 1, 2), schritt=.25, lang=.2); [note("beat", 14 + k * .25, .2, n_, 80 + 5 * k) for k, n_ in enumerate((38, 38, 50, 50, 47, 47, 43, 43))]
teil(z.C3, z.T, "Bm F#m G D".split(), neon)

# ---------------------------------------------------------------- Anlauf auf H-Dur, danach alles in E
def anlauf():
    for k in range(16): m = (59, 63, 66, 69)[k // 4]; note("ost", k * .25, .2, m + 12, 60 + 3 * k); note("osttief", k * .25, .2, 47, 64 + 3 * k); note("marsch", k * .25, .2, 38, 46 + 4 * k)
    [note("zittern", 0, 3.4, m, 88) for m in (66, 71, 75)]; [note("taiko", k * .5, .3, 45, 72 + 6 * k) for k in range(7)]; note("becken", .5, 3, 59, 80); [note("po", 2 + k * .5, .45, m, 90 + 6 * k) for k, ms in enumerate(((59, 63), (59, 66), (63, 69))) for m in ms]; note("sog", 1.6, 2.2, 60, 90)
teil(z.R0, z.T, ["B7"], anlauf)

# ---------------------------------------------------------------- D: Sturm. Zweite Haelfte des Liedes, das ganze Orchester, und alle Welten spielen mit
def sturm():
    M = aus(32, 64); st = lambda t: 88 + int(t * .8)
    b.singt("gh", M, 112); b.singt("gho", M, 98, 12, 0, 8); b.singt("ho", M, 112, -12); b.singt("tro", [q for q in M if q[2] <= 81], 104, 0); b.singt("po", M, 94, -24, 0, 16); b.singt("ce", M, 92, -12)
    wechsel("ost", 62, 81, st, form=(0, 2, 1, 2, 3, 2, 1, 2), schritt=.25, lang=.2); wechsel("osttief", 38, 52, st, form=(0, 0, 0, 1, 0, 0, 0, 2), schritt=.5)
    b.liegend("blech", 54, 68, st); b.flirren("arp", 67, 91, 74, 0, 16); [note("xylofon", 16 + t, .3, m + 12, 90) for t, d, m in aus(48, 64)]; b.zerlegt("glocken", 84, 103, (0, 1, 2, 3, 2, 1, 3, 2), 74)
    for i, (t, d, c) in enumerate(b.CH):
        g = b.gt(c, 38); tief = g - 12; note("tu", t, 3.8, g - 12 if g > 43 else g, 104); [note("pauke", t + k, .5, g, v) for k, v in ((0, 112), (1.5, 88), (2, 100), (3.5, 90))]
        for k, v in ((0, 118), (.75, 84), (1.5, 100), (2, 110), (2.75, 84), (3, 96), (3.5, 100)): note("taiko", t + k, .4, 41 if k in (0, 2) else 47, v)
        for k in range(16): note("marsch", t + k * .25, .2, 38, (100 if k in (4, 12) else 74 if k % 4 == 0 else 50) + r.randint(-4, 4))
        note("gross", t, 1.5, 38, 116); (note("becken", t, 3, 49, 104) if i % 2 == 0 else 0); (note("becken", t, 2, 57, 92) if i % 2 else 0)
        if i % 4 == 3: [note("taiko", t + 2 + k * .25, .2, 50 - k, 90 + 4 * k) for k in range(8)]
    # letzter Schlag: alle zusammen, dann nichts mehr
    for sp, ms in (("po", (45, 52, 57)), ("tro", (69, 73, 76)), ("blech", (57, 61, 64, 69)), ("gh", (81, 85)), ("tu", (33,)), ("osttief", (33, 45)), ("ost", (69, 76))): [note(sp, 32, .5, m, 122) for m in ms]
    note("gross", 32, 3, 36, 127); note("taiko", 32, 1, 36, 124); note("pauke", 32, 1, 45, 120); note("becken", 32, 3, 49, 118)
teil(z.D0, z.TD, "Bm F#m G D Em Bm G A".split(), sturm, 2)

# ---------------------------------------------------------------- E1: Stille, die Spieldose faengt noch einmal an
def noch_einmal():
    for t, d, m in aus(0, 8): note("dose2", t, max(d, 1.4), m + 12, 82)
    for t, q in ((0, (62, 69)), (2, (66,)), (4, (57, 64)), (6, (61,))): [note("dose2", t, 2.5, m, 48) for m in q]
    b.liegend("nebel", 52, 66, lambda t: 42 + 4 * t); note("tief", 4, 4, 33, 60); note("becken", 5.6, 2.4, 59, 44); note("sog", 5.7, 2.3, 60, 60); [note("harfe", 7 + k * .125, 1, m, 50 + 5 * k) for k, m in enumerate((57, 61, 64, 67, 69, 73, 76, 81))]
teil(z.E1, z.TE1, "D A".split(), noch_einmal, 2)

# ---------------------------------------------------------------- E2: Die Lampe geht an
def licht():
    M = aus(0, 16) + [(16,1,71),(17,1,74),(18,1,76),(19,1,78), (20,2.4,79),(22.5,.5,78),(23,1,76)]; st = lambda t: 84 + int(min(t, 16))
    b.singt("gh", M, 108); b.singt("gho", M, 92, 12); b.singt("ho", M, 106, -12); b.singt("tro", M, 92, 0, 0, 8); b.singt("ce", M, 94, -12); b.singt("holz", M, 82, 12)
    b.liegend("flaeche", 55, 72, st); b.liegend("blech", 52, 68, st); b.zerlegt("harfe", 50, 88, (0, 2, 4, 6, 8, 6, 4, 2), st, lang=2.4); b.zerlegt("glocken", 84, 103, (0, 1, 2, 3, 2, 1, 3, 2), 66); wechsel("ost", 62, 79, 70, form=(0, 2, 1, 2))
    note("becken", 0, 4, 49, 112); note("gross", 0, 3, 38, 116); note("roehre", 0, 4, 62, 90); note("becken", 16, 4, 49, 88)
    for i, (t, d, c) in enumerate(b.CH):
        g = b.gt(c, 38); note("tu", t, 3.9, g - 12 if g > 43 else g, 98); note("tief", t, 3.9, b.gt(c, 28), 94); note("pauke", t, 1.6, g, 104); note("pauke", t + 2, 1, g, 78); note("taiko", t, 1, 41, 94); note("taiko", t + 2.5, .5, 45, 66); note("taiko", t + 3, .5, 45, 74)
    [note("pauke", 22 + k * .25, .2, 45, 58 + 7 * k) for k in range(8)]; note("becken", 21.5, 2.5, 59, 78)
teil(z.E2, z.TE, "D A Bm G G A".split(), licht, 2)
def schluss():
    for sp, ms, v in (("gh", (78, 86), 104), ("gho", (90,), 88), ("ho", (62, 66, 69), 100), ("tro", (74, 78), 90), ("ce", (50, 57), 96), ("flaeche", (62, 66, 69, 74), 88), ("blech", (54, 57, 62), 84), ("tu", (38,), 96), ("tief", (26, 38), 96)): [note(sp, 0, 3.0, m, v) for m in ms]
    note("becken", 0, 4, 49, 100); note("gross", 0, 3, 38, 112); note("pauke", 0, 2, 50, 108); note("roehre", 0, 4, 62, 84); [note("harfe", k * .09, 3, m, 84 - k) for k, m in enumerate((50, 57, 62, 66, 69, 74, 78, 81, 86, 90))]
    [note("schlussdose", t, 2.2, m, v) for t, m, v in ((1.9, 86, 80), (2.35, 88, 78), (2.9, 90, 84), (4.0, 98, 58))]                 # die ersten drei Toene des Liedes, ganz allein
teil(z.SCHLUSS, 1, ["D"], schluss, 2)

if __name__ == "__main__":
    b.SPUR = {k: v for k, v in ALLE.items()}; b.swing = lambda t: t
    from multiprocessing.pool import ThreadPool; import hashlib, tempfile
    LAGER = os.path.join(tempfile.gettempdir(), "nilo_trailer_spuren"); os.makedirs(LAGER, exist_ok=True); roh = b.klang          # Spuren, an denen sich nichts geaendert hat, nicht neu spielen
    def klang(sp):
        f = os.path.join(LAGER, hashlib.md5(repr((z.ENDE, sp, b.SPUR[sp], b.MIX[sp][:2], b.MIX[sp][6], b.EINZELN.get(sp), b.BEATS)).encode()).hexdigest() + ".npy")
        if not os.path.exists(f): np.save(f, roh(sp).astype(np.float32))
        return np.load(f).astype(float)
    b.klang = klang
    with ThreadPool(4) as p: p.map(b.nachstimmen, ("horn", "ho", "tro", "po", "tu", "tubaz", "posz", "bassz", "klarinette", "floete", "solocello", "holz"))
    st = b.spuren(); x = b.mische(st)["a"]
    # Bogen ueber das ganze Stueck: ganz leise anfangen, im Sturm am lautesten, danach fast still, und dann geht das Licht an
    P = [(0, -9), (z.A0 + 9, -7), (z.AUFZIEHEN - 1, -8), (z.B0 - .1, -5), (z.B0, -4), (z.C1 - .1, -2), (z.C1, -2.5), (z.C3 - .1, -1.5), (z.C3, -1), (z.D0 - .05, -.5), (z.D0, 1), (z.STILLE + .6, 1.5), (z.E1 - .05, 0), (z.E1, -7), (z.E2 - .1, -5), (z.E2, 1), (z.SCHLUSS, 1.5), (z.ENDE, 0)]
    x = x * 10 ** (np.interp(np.arange(len(x)) / SR, *zip(*P)) / 20)[:, None]; x = x * 10 ** ((-14.5 - b.laut(x)) / 20); x = .84 * np.tanh(x / .84)
    n = int(z.ENDE * SR); x = x[:n]; k = int(1.4 * SR); x[-k:] *= np.linspace(1, 0, k)[:, None] ** 1.5; wavfile.write(sys.argv[1], SR, x.astype(np.float32))
    if len(sys.argv) > 2:                                                      # Pruefung: welche Spuren tragen den Abschnitt?
        G = {k: sosfilt(butter(2, b.MIX[k][7], "high", fs=SR, output="sos"), v, axis=0) * 10 ** ((b.MIX[k][3] - 24 - b.laut(v)) / 20) for k, v in st.items() if k in b.MIX}
        for nm, a, e_ in (("A", z.A0, z.AUFZIEHEN), ("Aufziehen", z.AUFZIEHEN, z.B0), ("B", z.B0, z.C1), ("C1", z.C1, z.C2), ("C2", z.C2, z.C3), ("C3", z.C3, z.R0), ("R", z.R0, z.D0), ("D", z.D0, z.STILLE), ("E1", z.E1, z.E2), ("E2", z.E2, z.SCHLUSS), ("Schluss", z.SCHLUSS, z.ENDE)):
            q = sorted(((10 * np.log10((v[int(a * SR):int(e_ * SR)] ** 2).mean() + 1e-9), k) for k, v in G.items()), reverse=True); print("%-9s" % nm, " ".join("%s %.0f" % (k, d) for d, k in q if d > q[0][0] - 22))
    w = int(SR * .5); e = [10 * np.log10((x[i:i + w] ** 2).mean() + 1e-9) for i in range(0, n - w, w * 2)]; print(z.ENDE, " ".join("%.0f" % q for q in e))
