"""Musik fuers Suesse Paradies: kleine Big Band, Swing in G.
Noten stehen hier, die Instrumente kommen aus dem SoundFont MuseScore_General (MIT):
  apt-get install fluidsynth musescore-general-soundfont-lossless; pip install mido numpy scipy
Aufruf: python3 tools/band.py            -> assets/audio/mus_suess_a.ogg (steht) und _b.ogg (laeuft)"""
import os, subprocess, sys, tempfile, itertools, random, warnings, numpy as np, mido
from multiprocessing.pool import ThreadPool
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, fftconvolve
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import SR, save
warnings.filterwarnings("ignore", category=wavfile.WavFileWarning)
SF = os.environ.get("SF2", "/usr/share/sounds/sf2/MuseScore_General_Full.sf2")
BPM, BEATS, SW, TPB = 168, 256, .635, 960
SPUR = {}                                            # Spur -> [(Beat, Dauer, Ton, Anschlag, Zier)]   Zier: s = angeschliffen, f = faellt ab
def note(sp, t, d, m, v=88, z=""): SPUR.setdefault(sp, []).append((t, d, m, v, z))
def swing(t): f = t % 1; return t - f + (SW if abs(f - .5) < .01 else f)

# ---------------------------------------------------------------- Harmonie
AK = {"G6": (7, "11 2 4 7"), "G7": (7, "11 2 5 9"), "G/D": (2, "11 2 4 7"), "E7": (4, "8 11 2 4"), "Am7": (9, "0 4 7 9"), "D9": (2, "6 9 0 4"), "D7": (2, "6 9 0 2"), "C6": (0, "4 7 9 0"), "C7": (0, "4 7 10 2"), "C#o": (1, "1 4 7 10"), "A7": (9, "1 4 7 9"), "B7": (11, "3 6 9 11"), "Bm7": (11, "2 6 9 11")}
AK = {k: (r, [int(q) for q in p.split()]) for k, (r, p) in AK.items()}
A1 = "G6 E7 Am7 D9 G6 C6|C#o G/D|E7 A7|D7"; A2 = "G6 E7 Am7 D9 G6 C6|C#o A7|D7 G6"; BR = "B7 B7 E7 E7 A7 A7 D9 D7"; SO = "G6 G6 C7 C#o G/D E7 A7 D7"; SH = "G7 G7 C7 C#o G/D E7 A7 D7"
FORM = [A1, A2, BR, A2, SO, SO, SH, A2]              # acht Teile zu acht Takten
CH = []                                               # (Beat, Dauer, Akkord)
for i, t in enumerate(" ".join(FORM).split()): w = t.split("|"); CH += [(i * 4 + j * 4 / len(w), 4 / len(w), c) for j, c in enumerate(w)]
def akk(t): return [c for c in CH if c[0] <= t + 1e-6][-1][2]
def block(m, c, n):                                   # Satz: n Toene unter der Melodie, enge Lage ohne Sekundreibung oben
    o = [m]; q = m - 3
    while len(o) < n + 1:
        if q % 12 in AK[c][1] and o[-1] - q >= 2: o.append(q)
        q -= 1
    return o
def lage(c, lo, hi, n, vor):                          # Begleitakkord mit kleinster Bewegung
    k = [m for m in range(lo, hi + 1) if m % 12 in AK[c][1]]; w = [x for x in itertools.combinations(k, n) if len({m % 12 for m in x}) == n and min(np.diff(x)) >= 2]
    return min(w, key=lambda x: sum(abs(a - b) for a, b in zip(x, vor)) + .01 * abs(np.mean(x) - (lo + hi) / 2))

# ---------------------------------------------------------------- Melodien   (Beat, Dauer, Ton[, Zier])
THEMA = [(0,.5,74),(.5,.5,76),(1,.45,79),(2,.5,74),(2.5,.5,76),(3,.45,79),(3.5,1.6,83,"s"), (5.5,.5,81),(6,.9,80),(7,.4,76),
         (8,.5,76),(8.5,.5,78),(9,.45,81),(10,.5,76),(10.5,.5,78),(11,.45,81),(11.5,1.6,84,"s"), (13.5,.5,83),(14,.9,81),(15,.4,78),
         (16,.5,74),(16.5,.5,76),(17,.45,79),(18,.5,74),(18.5,.5,76),(19,.45,79),(19.5,1.7,86,"s"), (21.5,.5,84),(22,.9,82),(23,.4,79)]
ENDE1 = [(24,.9,83),(25,.5,79),(25.5,.5,74),(26,.5,76),(26.5,.5,80),(27,.8,83), (28,.5,81),(28.5,.5,83),(29,.45,85),(30,.5,84),(30.5,.5,81),(31,.45,78)]
ENDE2 = [(24,.5,83),(24.5,.5,81),(25,.5,79),(25.5,.5,76),(26,.5,78),(26.5,.5,81),(27,.5,74),(27.5,1.2,79,"s"), (29.5,.5,76),(30,.4,79),(30.5,.7,79,"f")]
BRUECKE = [(0,1.4,75),(1.5,.5,78),(2,2,81), (4,1.4,83),(5.5,.5,81),(6,1.8,78), (8,1.4,76),(9.5,.5,80),(10,2,83), (12,1.4,86),(13.5,.5,83),(14,1.8,80),
           (16,1.4,85),(17.5,.5,83),(18,.9,81),(19,.9,79), (20,.5,76),(20.5,.5,79),(21,.5,81),(21.5,.5,85),(22,1.9,88), (24,3.2,86)]
VIB = [[79,83,86,88,86,83,79,76],[74,76,79,82,83,79,76,74],[72,76,79,82,84,82,79,76],[73,76,79,82,85,82,79,76],[74,79,83,86,91,88,86,83],[80,83,86,88,86,83,80,76],[81,85,88,91,88,85,81,79],[78,81,84,87,86]]
TRP = [(.5,.5,74),(1,.4,77),(1.5,1.2,79,"s"),(3,.4,82),(3.5,1,79),(5.5,.5,77),(6,.4,79),(6.5,1.2,74), (16.5,.5,79),(17,.5,82),(17.5,.5,83),(18,.4,86),(18.5,1.2,88,"s"),(20,.5,86),(20.5,.5,83),(21,.5,80),(21.5,.5,76),(22,1.4,80)]
KLA = [(8.5,.5,84),(9,.5,82),(9.5,.5,79),(10,.5,76),(10.5,.5,79),(11,.5,82),(11.5,1.2,84,"s"),(13,.5,88),(13.5,.5,87),(14,1.5,85)]
RIFF = [(24,.5,81),(24.5,.5,81),(25,.4,85),(25.5,1.2,88,"s"),(27,.5,85),(27.5,.5,81),(28,.5,84),(28.5,.5,84),(29,.4,81),(29.5,1.2,78,"s")]
SAX = [(4,.5,67),(4.5,.5,70),(5,.5,71),(5.5,.5,74),(6,.5,76),(6.5,.5,74),(7,.4,71), (12,.5,67),(12.5,.5,70),(13,.5,73),(13.5,.5,76),(14,.5,79),(14.5,.5,76),(15,.4,73), (20,.5,68),(20.5,.5,71),(21,.5,74),(21.5,.5,76),(22,.5,80),(22.5,.5,76),(23,.4,74)]
def spiel(sp, o, mel, v=88, tr=0, satz=0, von=1, kurz=1.):
    """satz: so viele Stimmen unter der Melodie; von=1 laesst die Melodie selbst weg"""
    for q in mel:
        t, d, m = q[:3]; z = q[3] if len(q) > 3 else ""; ak = v + (9 if d > 1 else 0) + (5 if t % 1 == .5 else 0) + (-6 if d == .5 and t % 1 == 0 else 0)
        for x in (block(m, akk(o + t), satz)[von:] if satz else [m]): note(sp, o + t, d * kurz, x + tr, ak, z)

# ---------------------------------------------------------------- Rhythmusgruppe
def rhythmus():
    r = random.Random(4); vg = (55, 59, 64); vk = (59, 64, 67, 71); bass = []
    for i, (t, d, c) in enumerate(CH):                                    # Kontrabass geht; letzter Ton fuehrt in den naechsten Grundton
        g, p = AK[c]; nx = AK[CH[(i + 1) % len(CH)][2]][0]; f = lambda pc, nah: min((m for m in range(28, 51) if m % 12 == pc), key=lambda m: abs(m - nah) + (3 if m > 47 else 0)); vor = bass[-1] if bass else 40
        a = f(g, vor); w = [a]
        if d == 4:
            z = f(nx, a + r.choice((-4, 5))); k = sorted({m for m in range(28, 51) if m % 12 in p + [g] and m != a}, key=lambda m: abs(m - (a + (z - a) * .4)) + r.random()); w += [k[0]]; k2 = [m for m in k if m != w[1]]; w += [min(k2, key=lambda m: abs(m - (w[1] + z) / 2) + r.random() * 2)]; w += [z + (1 if w[2] > z else -1)]
        else: z = f(nx, a); w += [z + (1 if a >= z else -1)] if z != a else [f(p[1], a)]
        bass += w
        for j, m in enumerate(w): note("bass", t + j, .92, m, 92 + 6 * (j % 2) + r.randint(-4, 4))
    for t in range(BEATS):
        teil, pos = divmod(t, 32); c = akk(t); stop = teil == 4 and pos < 16 and pos % 4 > 0 or teil in (1, 3, 7) and pos >= 30
        vg = lage(c, 52, 66, 3, vg)
        if not stop:
            for j, m in enumerate(vg): note("gitarre", t + j * .012, .42 if t % 2 == 0 else .34, m, 62 + 14 * (t % 2) + r.randint(-4, 4))
    for tk in range(BEATS // 4):                                          # Klavier wirft Akkorde ein
        teil, i = divmod(tk, 8); muster = r.choice(((1.5, 3.5), (.5, 2), (1.5,), (0, 2.5), (2.5, 3.5)))
        if teil == 4 and i < 4: muster = (0,)
        if teil in (1, 3, 7) and i == 7: muster = (1.5, 2, 2.5)
        for x in muster:
            t = tk * 4 + x; vk = lage(akk(t + (.5 if x == 3.5 else 0)), 58, 74, 4, vk)
            for m in vk: note("klavier", t, .35, m, 70 + r.randint(-6, 6))
def trommeln():
    r = random.Random(8); K, S_, SS, HH, RI, CR, HO, BELL = 36, 38, 37, 44, 51, 49, 42, 53
    for tk in range(BEATS // 4):
        teil, i = divmod(tk, 8); o = tk * 4; hit = teil == 4 and i < 4; letzt = i == 7; tag = teil in (1, 3, 7) and letzt
        # Besen: immer dabei
        if not hit:
            for k in range(4): note("besen", o + k, .5, S_, 58 + 20 * (k % 2)); note("besen", o + k, .2, HH if k % 2 else K, 66 if k % 2 else 52)
            for k in (1.5, 3.5): note("besen", o + k, .3, S_, 44)
        else: note("besen", o, .4, S_, 92); note("besen", o, .4, K, 90)
        # Laufen: Jazzbesteck
        if hit: note("schlagzeug", o, 1, K, 100); note("schlagzeug", o, 1, S_, 88); [note("schlagzeug", o + k, .2, HH, 72) for k in (1, 3)]; continue
        laut = teil in (3, 6, 7); be = CR if i == 0 else RI
        for k in (0, 1, 1.5, 2, 3, 3.5):
            if tag and k >= 1.5: continue
            note("schlagzeug", o + k, .8, be if k == 0 else RI, (96 if k == 0 and i == 0 else 78 if k % 1 == 0 else 60) + (8 if laut else 0) + r.randint(-4, 4))
        for k in (1, 3): note("schlagzeug", o + k, .2, HH, 84); (note("schlagzeug", o + k, .2, S_, 84 if laut else 58) if not tag else 0)
        for k in (0, 2): note("schlagzeug", o + k, .3, K, 74 if laut else 62)
        for k in ((1.5, 2.5) if r.random() < .5 else (3.5,)) if not letzt else (): note("schlagzeug", o + k, .2, S_, r.randint(36, 52))
        if tag: [note("schlagzeug", o + k, .3, q, v) for k, q, v in ((1.5, S_, 104), (1.5, K, 100), (2, S_, 108), (2, K, 104), (2.5, CR, 112), (2.5, K, 110), (3, 50, 84), (3.33, 47, 88), (3.66, 43, 94))]
        elif letzt: [note("schlagzeug", o + k, .2, q, v) for k, q, v in ((2, S_, 84), (2.33, S_, 76), (2.66, 50, 88), (3, 47, 92), (3.33, 45, 92), (3.66, 43, 100))]
        for k in np.arange(0, 4, .5): (note("schellen", o + k, .2, 54, (72 if k % 2 == 1 else 48 if k % 1 else 40)) if laut and not tag else 0)

# ---------------------------------------------------------------- Bearbeitung
def stich(o, wo, v=100, z="", d=.38):                                        # Blaeser schlagen zu: Trompeten und Posaunen im Akkord
    c = akk(o + wo); hoch = lage(c, 67, 82, 3, (71, 76, 79)); tief = lage(c, 52, 66, 3, (55, 59, 64))
    for m in hoch: note("trompeten", o + wo, d, m, v, z)
    for m in tief: note("posaunen", o + wo, d, m, v - 4, z)
def schluss(o): [stich(o, 28 + k, 104 + int(k), "f" if k == 2.5 else "", .7 if k == 2.5 else .3) for k in (1.5, 2, 2.5)]
def flaeche(sp, o, von, takte, lo, hi, v):
    vor = ((lo + hi) // 2 - 4, (lo + hi) // 2, (lo + hi) // 2 + 4)
    for t, d, c in CH:
        if o + von * 4 <= t < o + (von + takte) * 4: vor = lage(c, lo, hi, 3, vor); [note(sp, t, d * .97, m, v) for m in vor]
def bearbeitung():
    # 1 Vorstellung: Klarinette, Glockenspiel tupft mit
    o = 0; spiel("klarinette", o, THEMA + ENDE1, 92); spiel("glocken", o, [q for q in THEMA + ENDE1 if q[1] < .5 or q[1] > 1], 70, 12); spiel("vibrafon", o, THEMA + ENDE1, 48, 0, 2)
    for x in (4.5, 5, 12.5, 13, 20.5, 21): stich(o, x, 84, "", .28)
    flaeche("saxofone", o, 6, 2, 55, 70, 70)
    # 2 Trompete mit Daempfer und Altsaxofon, Posaunen antworten
    o = 32; spiel("daempfer", o, THEMA + ENDE2, 96); spiel("altsax", o, THEMA + ENDE2, 86, -12); spiel("klarinette", o, [(4.5,.5,86),(5,.5,83),(12.5,.5,88),(13,.4,84),(20.5,.5,91),(21,.4,88)], 80)
    spiel("saxofone", o, THEMA + ENDE2, 78, 0, 3); [note("posaunen", o + a + t, d, m, 92, z) for a, ts in ((0, ((4.5,.4,52,""),(5,.8,56,"s"))), (8, ((4.5,.4,54,""),(5,.8,57,"s"))), (16, ((4.5,.4,55,""),(5,.8,60,"s")))) for t, d, m, z in ts]; schluss(o)
    # 3 Bruecke: Streicher singen das Leitmotiv, Hoerner darunter, Klarinette huscht
    o = 64; spiel("streicher", o, BRUECKE, 92); spiel("streicher", o, BRUECKE, 84, -12); spiel("floete", o, BRUECKE, 80); flaeche("hoerner", o, 0, 8, 53, 69, 74)
    for t, ms in ((2.5, (87, 90, 93)), (6.5, (90, 87, 83)), (10.5, (83, 86, 88)), (14.5, (86, 83, 80)), (18.5, (85, 88, 91))): spiel("klarinette", o, [(t + j * .5, .45, m) for j, m in enumerate(ms)], 72)
    flaeche("saxofone", o, 4, 4, 55, 70, 80); [stich(o, x, 92 + i * 5, "", .3) for i, x in enumerate((25.5, 26.5, 28, 28.5, 29.5))]; spiel("klarinette", o, [(30 + j / 3, .3, m) for j, m in enumerate((78, 79, 81, 82, 84, 85))], 92)
    # 4 Alle Blaeser
    o = 96; spiel("altsax", o, THEMA + ENDE2, 98, -12); spiel("trompete", o, THEMA + ENDE2, 100); spiel("glocken", o, THEMA, 62, 12); spiel("trompeten", o, THEMA + ENDE2, 94, 0, 2); spiel("saxofone", o, THEMA + ENDE2, 90, -12, 3, 0)
    [stich(o, x, 96, "", .3) for x in (4.5, 5, 12.5, 13, 20.5, 21)]; schluss(o)
    # 5 Vibrafon allein, Band setzt nur die Eins
    o = 128
    for i, ms in enumerate(VIB):
        for j, m in enumerate(ms): note("vibrafon", o + i * 4 + j * .5, .5 if j < len(ms) - 1 or i < 7 else 1.5, m, 96 + 8 * (j == 4) - 5 * (j % 2)); (note("xylofon", o + i * 4 + j * .5, .3, m + 12, 74) if i >= 4 else 0)
        if i < 4: stich(o, i * 4, 90, "", .3)
        else: stich(o, i * 4 + 1.5, 84, "", .3); stich(o, i * 4 + 3, 88, "", .3)
    flaeche("streicher", o, 4, 4, 60, 76, 58)
    # 6 Trompete und Klarinette foppen sich
    o = 160; spiel("daempfer", o, TRP, 104); spiel("klarinette", o, KLA, 104); spiel("daempfer", o, RIFF, 104); spiel("klarinette", o, RIFF, 98); spiel("saxofone", o, RIFF, 88, 0, 3); spiel("trompeten", o, RIFF, 88, 0, 2)
    flaeche("saxofone", o, 0, 6, 55, 70, 62); [note("posaunen", o + t, .35, m, 88) for t, m in ((8, 52), (8.5, 55), (13.5, 55), (15, 52))]
    # 7 Ausruf: Blech wirft, Saxofone fangen
    o = 192
    for i in (0, 2, 4): [stich(o, i * 4 + k, 104 + i, z, d) for k, d, z in ((0, .4, ""), (1.5, .4, ""), (2.5, .35, ""), (3, .9, "f"))]
    spiel("saxofone", o, SAX, 104, 0, 3, 0); spiel("altsax", o, SAX, 92); spiel("klarinette", o, SAX, 84, 12); spiel("klarinette", o, [(k + .5 * j, .45, m) for k, ms in ((0, (79, 83, 86, 89)), (8, (82, 84, 88, 91)), (16, (83, 86, 88, 91))) for j, m in enumerate(ms)], 86); [stich(o, 24 + k, 96 + int(k) * 2, "", .3) for k in (0, 1.5, 3, 4, 5.5, 6, 6.5, 7)]; spiel("altsax", o, [(24 + j * .5, .5, m) for j, m in enumerate((73, 76, 79, 81, 79, 76, 73, 76, 78, 81, 84, 86, 87, 86, 84, 81))], 96)
    # 8 Noch einmal alle, Floete und Klarinette tirilieren darueber
    o = 224; spiel("altsax", o, THEMA + ENDE2, 100, -12); spiel("trompete", o, THEMA + ENDE2, 104); spiel("klarinette", o, THEMA + ENDE2, 90); spiel("trompeten", o, THEMA + ENDE2, 98, 0, 2); spiel("saxofone", o, THEMA + ENDE2, 94, -12, 3, 0); spiel("glocken", o, THEMA + ENDE2, 72, 12); spiel("streicher", o, THEMA + ENDE2, 78)
    for t, ms in ((4, (95, 91, 88, 86)), (12, (96, 93, 90, 88)), (20, (98, 96, 91, 88))): spiel("floete", o, [(t + j * .5, .45, m) for j, m in enumerate(ms)], 92)
    [stich(o, x, 102, "", .3) for x in (4.5, 5, 12.5, 13, 20.5, 21)]; schluss(o)

# ---------------------------------------------------------------- Spuren: Bank, Programm, Ebene, Lautheit (dB zur Melodie), Lage links/rechts, Hall, Verzug ms, Hochpass
MIX = {"bass": (0, 32, "a", -3., 0, .06, -12, 38), "gitarre": (0, 26, "a", -9., -.40, .12, 0, 160), "klavier": (0, 0, "a", -8.5, .30, .16, 3, 130), "besen": (128, 40, "a", -8., .05, .12, 0, 60),
       "klarinette": (0, 71, "a", 0., -.12, .24, -8, 160), "daempfer": (0, 59, "a", 0., .12, .22, -12, 200), "altsax": (0, 65, "a", -2.5, -.22, .20, -26, 130), "trompete": (0, 56, "a", -.5, .16, .24, -4, 180), "streicher": (0, 48, "a", -2., -.05, .32, -62, 180), "floete": (0, 73, "a", -5., .25, .28, -24, 250),
       "vibrafon": (0, 11, "a", -.5, .22, .22, 4, 150), "glocken": (0, 9, "a", -11., -.30, .28, 4, 500), "xylofon": (0, 13, "a", -10., .34, .2, 4, 400), "hoerner": (0, 60, "a", -8., -.32, .34, -45, 120),
       "schlagzeug": (128, 32, "b", -1., .04, .14, 0, 35), "schellen": (128, 0, "b", -13., .42, .18, 2, 500), "trompeten": (0, 56, "b", -1.5, .36, .24, 0, 180), "posaunen": (0, 57, "b", -2.5, -.40, .22, -38, 90), "saxofone": (0, 66, "b", -4., -.20, .18, -18, 110)}
CENT = {"posaunen": 6, "trompete": -2, "hoerner": 8}      # Aufnahmen, die etwas daneben liegen
EINZELN = {}                                          # einstimmige Spuren: jeder Ton fuer sich nachgestimmt
def nachstimmen(sp):
    """Jeden vorkommenden Ton einzeln spielen, messen und merken, um wie viel Cent er daneben liegt"""
    tn = sorted({q[2] for q in SPUR[sp]}); SPUR["_" + sp] = [(i * 3, 1.5, m, 92, "") for i, m in enumerate(tn)]; MIX["_" + sp] = MIX[sp]; x = klang("_" + sp).mean(1); del MIX["_" + sp], SPUR["_" + sp]; o = {}
    for i, m in enumerate(tn):
        j = int(i * 3 * 60 / BPM * SR) + 2500; g = x[j:j + 18000]; X = np.abs(np.fft.rfft(g * np.hanning(len(g)), 2 ** 18)); f = np.fft.rfftfreq(2 ** 18, 1 / SR); c = []
        for k in (1, 2, 3): h = 440 * 2 ** ((m - 69) / 12) * k; w = (f > h * .975) & (f < h * 1.025); c.append((X[w].max(), 1200 * np.log2(f[w][X[w].argmax()] / h)))
        o[m] = -max(c)[1]
    EINZELN[sp] = o
def klang(sp):
    """Spur als MIDI schreiben und mit FluidSynth trocken rendern"""
    bank, prog, _, _, _, _, verz, _ = MIX[sp]; r = random.Random(sp); tr = mido.MidiTrack(); mf = mido.MidiFile(ticks_per_beat=TPB); mf.tracks.append(tr); ev = []; ch = 9 if bank == 128 else 0; tk = lambda s_: max(0, round(s_ * BPM / 60 * TPB)); vorl = .25
    ev += [(0, 0, mido.Message("control_change", channel=ch, control=c, value=v)) for c, v in ((101, 0), (100, 0), (6, 12), (101, 0), (100, 1), (6, 64 + int(np.floor(CENT.get(sp, 0) * .64))), (38, int(CENT.get(sp, 0) * .64 % 1 * 128)), (101, 127), (100, 127), (7, 100), (11, 127), (91, 0), (93, 0))]; ev.append((0, 1, mido.Message("program_change", channel=ch, program=prog))); versatz = {}
    eng = sp in ("bass", "gitarre", "besen", "schlagzeug"); belegt = {}
    for t, d, m, v, z in sorted(SPUR[sp], key=lambda q: (q[0], q[2])):
        key = round(t, 3); dt = versatz.setdefault(key, r.gauss(0, .003 if eng else .006)); a = vorl + swing(t) * 60 / BPM + dt + verz / 1000 + (0 if eng else abs(r.gauss(0, .003))); e = vorl + swing(t + d) * 60 / BPM + dt + verz / 1000 - .008
        a = max(a, belegt.get(m, 0) + .004); e = max(e, a + .05); belegt[m] = e
        ev += [(tk(a), 3, mido.Message("note_on", channel=ch, note=m, velocity=max(1, min(127, v + r.randint(-3, 3))))), (tk(e), 2, mido.Message("note_off", channel=ch, note=m))]
        c0 = EINZELN.get(sp, {}).get(m, 0) / 1200 * 8191
        if sp in EINZELN: ev.append((tk(a - .002), 2, mido.Message("pitchwheel", channel=ch, pitch=int(c0))))
        if z == "s": ev += [(tk(a - .001 + k * .009), 2, mido.Message("pitchwheel", channel=ch, pitch=int(c0 - 8191 * 1.3 / 12 * (1 - k / 8) ** 1.5))) for k in range(9)]
        if z == "f": ev += [(tk(e - .20 + k * .011), 2, mido.Message("pitchwheel", channel=ch, pitch=int(max(-8191, c0 - 8191 * 6 / 12 * (k / 18) ** 1.8)))) for k in range(19)] + [(tk(e + .16), 2, mido.Message("pitchwheel", channel=ch, pitch=0))]
        if d > 1.1 and ch == 0 and sp not in ("vibrafon", "glocken", "bass", "klavier"): L = e - a; ev += [(tk(a + L * k / 14), 2, mido.Message("control_change", channel=ch, control=11, value=int(127 - 34 * np.sin(np.pi * min(1, k / 14 * 1.05)) ** 1.0))) for k in range(15)] + [(tk(a + L * k / 14), 2, mido.Message("control_change", channel=ch, control=1, value=int(55 * max(0, k / 14 - .35)))) for k in range(15)] + [(tk(e), 2, mido.Message("control_change", channel=ch, control=1, value=0)), (tk(e), 2, mido.Message("control_change", channel=ch, control=11, value=127))]
    ev.sort(key=lambda q: (q[0], q[1])); jetzt = 0; tr.append(mido.MetaMessage("set_tempo", tempo=round(60e6 / BPM)))
    for t, _, ms in ev: ms.time = t - jetzt; jetzt = t; tr.append(ms)
    with tempfile.TemporaryDirectory() as D:
        mf.save(D + "/x.mid"); subprocess.run(["fluidsynth", "-ni", "-q", "-R", "0", "-C", "0", "-g", "0.5", "-r", str(SR), "-O", "float", "-T", "wav", "-F", D + "/x.wav", SF, D + "/x.mid"], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); _, x = wavfile.read(D + "/x.wav")
    n = int((BEATS * 60 / BPM + 3) * SR); vn = int(vorl * SR); x = x.astype(float); auf = x[:vn].copy(); x = x[vn:][:n]; x = np.pad(x, ((0, n - len(x)), (0, 0)))
    j = int(BEATS * 60 / BPM * SR); x[j - vn:j] += auf; return x                     # was vor der Eins ansetzt, gehoert ans Ende der Schleife
def laut(x):
    """Empfundene Lautheit der Stellen, an denen wirklich gespielt wird (dB)"""
    y = sosfilt(butter(2, 90, "high", fs=SR, output="sos"), x, axis=0); y = y + .55 * sosfilt(butter(1, 1600, "high", fs=SR, output="sos"), y, axis=0); w = int(.3 * SR); p = (y ** 2).sum(1); p = p[:len(p) // w * w].reshape(-1, w).mean(1); p = p[p > p.max() * .02]; return 10 * np.log10(p.mean() + 1e-12)
def raum(x, sec=1.15):
    r = np.random.default_rng(6); n = int(sec * SR); t = np.arange(n) / SR; ir = r.standard_normal((n, 2)) * np.exp(-t * 6.9 / sec)[:, None]; ir = sosfilt(butter(1, 4200, fs=SR, output="sos"), ir, axis=0); ir = sosfilt(butter(1, 250, "high", fs=SR, output="sos"), ir, axis=0); ir[:int(.004 * SR)] *= 0
    for d, g in ((.011, .9), (.017, .7), (.023, .6), (.031, .45), (.041, .35)): i = int(d * SR); ir[i, 0] += g * 14; ir[int(i * 1.13), 1] += g * 14
    ir /= np.sqrt((ir ** 2).sum(0)); v = int(.014 * SR); return np.stack([np.concatenate([np.zeros(v), fftconvolve(x[:, c], ir[:, c])])[:len(x)] for c in (0, 1)], 1)
def kleber(x, th, ratio=2.2):                                                  # sanfter Summenkompressor
    e = np.sqrt(sosfilt(butter(1, 9, fs=SR, output="sos"), (x ** 2).mean(1)).clip(1e-9)); g = np.minimum(1, (e / th) ** (1 / ratio - 1)); return x * g[:, None]
LAUT = -15.
def spuren():
    rhythmus(); trommeln(); bearbeitung(); [nachstimmen(q) for q in ("bass", "altsax")]
    with ThreadPool(4) as p: return dict(zip(MIX, p.map(klang, MIX)))
def mische(st, nur=None):
    out = {}
    for eb in "ab":
        tro = 0; hal = 0
        for sp, (_, _, e, db, pan, hall, _, hp) in MIX.items():
            if e != eb or nur and sp not in nur: continue
            x = sosfilt(butter(2, hp, "high", fs=SR, output="sos"), st[sp], axis=0); x = x * 10 ** ((db - 24 - laut(x)) / 20); m = x.mean(1); s = (x[:, 0] - x[:, 1]) / 2 * .6; w = np.pi / 4 * (pan + 1); x = np.stack([(m + s) * np.cos(w), (m - s) * np.sin(w)], 1) * 1.414; tro = tro + x; hal = hal + x * hall
        out[eb] = kleber(tro + raum(hal) * 1.5, .085)
    return out
if __name__ == "__main__":
    st = spuren(); m = mische(st); ln = BEATS * 60 / BPM; g = 10 ** ((LAUT - laut(m["a"] + m["b"])) / 20)                       # beide Ebenen gleich verstaerkt, damit das Verhaeltnis stimmt
    for k in "ab": x = .62 * np.tanh(m[k] * g / .62); save("mus_suess_" + k, x, np.abs(x).max(), 4, ln)
    if len(sys.argv) > 1: np.savez(sys.argv[1], **{k: v.astype(np.float32) for k, v in st.items()})
