"""Die Musik des Spiels, gespielt mit Instrumentenaufnahmen aus dem SoundFont MuseScore_General (MIT):
  apt-get install fluidsynth musescore-general-soundfont-lossless; pip install mido numpy scipy
Aufruf: python3 tools/band.py [insel suess kampf titel erinnerung finale zirkus kasimir tusch]   -> assets/audio/mus_*.ogg
insel und suess haben zwei Ebenen: _a klingt immer, _b kommt dazu, wenn Nilo laeuft; zirkus hat eine dritte (_c, die Kapelle), die mit den Lichtern dazukommt"""
import os, subprocess, sys, tempfile, itertools, random, warnings, numpy as np, mido
from multiprocessing.pool import ThreadPool
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, fftconvolve
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import SR, save, MEL, PROG
warnings.filterwarnings("ignore", category=wavfile.WavFileWarning)
SF = os.environ.get("SF2", "/usr/share/sounds/sf2/MuseScore_General_Full.sf2")
BPM, BEATS, SW, TPB = 168, 256, .635, 960
SPUR = {}                                            # Spur -> [(Beat, Dauer, Ton, Anschlag, Zier)]   Zier: s = angeschliffen, f = faellt ab
def note(sp, t, d, m, v=88, z=""): SPUR.setdefault(sp, []).append((t, d, m, v, z))
def swing(t): f = t % 1; return t - f + (SW if abs(f - .5) < .01 else f)

# ---------------------------------------------------------------- Harmonie
AK = {"G6": (7, "11 2 4 7"), "G7": (7, "11 2 5 9"), "G/D": (2, "11 2 4 7"), "E7": (4, "8 11 2 4"), "Am7": (9, "0 4 7 9"), "D9": (2, "6 9 0 4"), "D7": (2, "6 9 0 2"), "C6": (0, "4 7 9 0"), "C7": (0, "4 7 10 2"), "C#o": (1, "1 4 7 10"), "A7": (9, "1 4 7 9"), "B7": (11, "3 6 9 11"), "Bm7": (11, "2 6 9 11")}
AK.update({"D": (2, "2 6 9"), "A": (9, "9 1 4"), "Bm": (11, "11 2 6"), "G": (7, "7 11 2"), "F#m": (6, "6 9 1"), "Em": (4, "4 7 11"), "F#7": (6, "10 1 4 6"), "C": (0, "0 4 7"), "A#o": (10, "10 1 4 7")})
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
    alle = sorted(SPUR[sp], key=lambda q: (q[0], q[2])); naechst = {}
    for i in range(len(alle) - 1, -1, -1):                                 # gleicher Ton noch einmal: der alte hoert vorher auf
        t, d, m, v, z = alle[i]
        if m in naechst and naechst[m] - t > .05: d = min(d, naechst[m] - t)
        naechst[m] = t; alle[i] = (t, d, m, v, z)
    for t, d, m, v, z in alle:
        key = round(t, 3); dt = versatz.setdefault(key, r.gauss(0, .003 if eng else .006)); a = vorl + swing(t) * 60 / BPM + dt + verz / 1000 + (0 if eng else abs(r.gauss(0, .003))); e = vorl + swing(t + d) * 60 / BPM + dt + verz / 1000 - .008
        a = max(a, belegt.get(m, 0) + .004); e = max(e, a + .05); belegt[m] = e
        ev += [(tk(a), 3, mido.Message("note_on", channel=ch, note=m, velocity=max(1, min(127, v + r.randint(-3, 3))))), (tk(e), 2, mido.Message("note_off", channel=ch, note=m))]
        c0 = EINZELN.get(sp, {}).get(m, 0) / 1200 * 8191
        if sp in EINZELN: ev.append((tk(a - .002), 2, mido.Message("pitchwheel", channel=ch, pitch=int(c0))))
        if z == "s": ev += [(tk(a - .001 + k * .009), 2, mido.Message("pitchwheel", channel=ch, pitch=int(c0 - 8191 * 1.3 / 12 * (1 - k / 8) ** 1.5))) for k in range(9)]
        if z == "f": ev += [(tk(e - .20 + k * .011), 2, mido.Message("pitchwheel", channel=ch, pitch=int(max(-8191, c0 - 8191 * 6 / 12 * (k / 18) ** 1.8)))) for k in range(19)] + [(tk(e + .16), 2, mido.Message("pitchwheel", channel=ch, pitch=0))]
        if d > 1.1 and ch == 0 and sp not in ("vibrafon", "glocken", "bass", "klavier"): L = e - a; ev += [(tk(a + L * k / 14), 2, mido.Message("control_change", channel=ch, control=11, value=int(94 + 33 * np.sin(np.pi * (k / 14) ** .8) if SANFT else 127 - 34 * np.sin(np.pi * min(1, k / 14 * 1.05))))) for k in range(15)] + [(tk(a + L * k / 14), 2, mido.Message("control_change", channel=ch, control=1, value=int(55 * max(0, k / 14 - .35)))) for k in range(15)] + [(tk(e), 2, mido.Message("control_change", channel=ch, control=1, value=0)), (tk(e), 2, mido.Message("control_change", channel=ch, control=11, value=127))]
    ev.sort(key=lambda q: (q[0], q[1])); jetzt = 0; tr.append(mido.MetaMessage("set_tempo", tempo=round(60e6 / BPM)))
    for t, _, ms in ev: ms.time = t - jetzt; jetzt = t; tr.append(ms)
    with tempfile.TemporaryDirectory() as D:
        mf.save(D + "/x.mid"); subprocess.run(["fluidsynth", "-ni", "-q", "-R", "0", "-C", "0", "-g", "0.5", "-r", str(SR), "-O", "float", "-T", "wav", "-F", D + "/x.wav", SF, D + "/x.mid"], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); _, x = wavfile.read(D + "/x.wav")
    n = int((BEATS * 60 / BPM + 3) * SR); vn = int(vorl * SR); x = x.astype(float); auf = x[:vn].copy(); x = x[vn:][:n]; x = np.pad(x, ((0, n - len(x)), (0, 0)))
    j = int(BEATS * 60 / BPM * SR); x[j - vn:j] += auf; return x                     # was vor der Eins ansetzt, gehoert ans Ende der Schleife
def laut(x):
    """Empfundene Lautheit der Stellen, an denen wirklich gespielt wird (dB)"""
    y = sosfilt(butter(2, 90, "high", fs=SR, output="sos"), x, axis=0); y = y + .55 * sosfilt(butter(1, 1600, "high", fs=SR, output="sos"), y, axis=0); w = int(.3 * SR); p = (y ** 2).sum(1); p = p[:len(p) // w * w].reshape(-1, w).mean(1); p = p[p > p.max() * .02]; return 10 * np.log10(p.mean() + 1e-12)
RAUM, HALL = 1.15, 1.5
def raum(x):
    sec = RAUM
    if np.ndim(x) == 0: return 0
    r = np.random.default_rng(6); n = int(sec * SR); t = np.arange(n) / SR; ir = r.standard_normal((n, 2)) * np.exp(-t * 6.9 / sec)[:, None]; ir = sosfilt(butter(1, 4200, fs=SR, output="sos"), ir, axis=0); ir = sosfilt(butter(1, 250, "high", fs=SR, output="sos"), ir, axis=0); ir[:int(.004 * SR)] *= 0
    for d, g in ((.011, .9), (.017, .7), (.023, .6), (.031, .45), (.041, .35)): i = int(d * SR); ir[i, 0] += g * 14; ir[int(i * 1.13), 1] += g * 14
    ir /= np.sqrt((ir ** 2).sum(0)); v = int(.014 * SR); return np.stack([np.concatenate([np.zeros(v), fftconvolve(x[:, c], ir[:, c])])[:len(x)] for c in (0, 1)], 1)
def kleber(x, th, ratio=2.2):                                                  # sanfter Summenkompressor
    if np.ndim(x) == 0: return x
    e = np.sqrt(sosfilt(butter(1, 9, fs=SR, output="sos"), (x ** 2).mean(1)).clip(1e-9)); g = np.minimum(1, (e / th) ** (1 / ratio - 1)); return x * g[:, None]
SANFT = False
def spuren():
    with ThreadPool(4) as p: return dict(zip(SPUR, p.map(klang, SPUR)))
def mische(st, nur=None):
    out = {}
    for eb in "abc":
        tro = 0; hal = 0
        for sp, (_, _, e, db, pan, hall, _, hp) in MIX.items():
            if e != eb or nur and sp not in nur: continue
            if sp not in st: continue
            x = sosfilt(butter(2, hp, "high", fs=SR, output="sos"), st[sp], axis=0); x = x * 10 ** ((db - 24 - laut(x)) / 20); m = x.mean(1); s = (x[:, 0] - x[:, 1]) / 2 * .6; w = np.pi / 4 * (pan + 1); x = np.stack([(m + s) * np.cos(w), (m - s) * np.sin(w)], 1) * 1.414; tro = tro + x; hal = hal + x * hall
        out[eb] = kleber(tro + raum(hal) * HALL, .085)
    return out

# ================================================================ Miras Inseln: "Leuchte mir heim" (Melodie und Akkorde aus synth.py), Kampf
BANK = {"floete": (0, 73, "a", 0., .05, .30, -40, 220), "oboe": (0, 68, "a", -3., -.15, .30, -85, 220), "klarinette": (0, 71, "a", -5., -.28, .28, -8, 160), "geigen": (20, 48, "a", -.5, -.12, .34, -50, 180), "flaeche": (0, 49, "a", -9., .05, .36, -110, 130), "celli": (0, 48, "a", -8., .25, .30, -75, 60),
        "gitarre": (0, 24, "a", -6.5, -.34, .18, 0, 100), "klavier": (0, 0, "a", -7., .26, .22, 0, 60), "melklavier": (0, 0, "a", 0., .04, .30, 0, 80), "harfe": (0, 46, "a", -8., .38, .32, 0, 80), "glocken": (0, 9, "a", -12., .32, .34, 0, 500), "spieldose": (0, 10, "a", 0., .08, .36, 0, 200), "celesta": (0, 8, "a", -7., -.30, .34, 0, 250), "tiefbass": (0, 32, "a", -9., 0, .08, -12, 38),
        "bass": (0, 32, "b", -4., 0, .06, -12, 38), "ukulele": (8, 24, "b", -7.5, .36, .16, 0, 180), "marimba": (0, 12, "b", -7.5, .24, .18, 0, 120), "zupf": (0, 45, "b", -6.5, -.36, .24, 0, 120), "horn": (0, 60, "b", -7., -.24, .36, -85, 100), "besen": (128, 40, "b", -5., .05, .14, 0, 50), "schellen": (128, 0, "b", -10., .40, .20, 0, 400), "akkordeon": (0, 21, "b", -8., -.18, .20, -50, 200),
        "pauke": (0, 47, "a", -5., .0, .34, 0, 40), "blech": (0, 61, "a", -5., .22, .32, -70, 120), "trompete": (0, 56, "a", -3., .18, .32, -4, 180), "posaunen": (0, 57, "a", -3., .30, .26, -38, 70), "tuba": (0, 58, "a", -6., .05, .20, -45, 38), "xylofon": (0, 13, "a", -3., .30, .22, 0, 250), "becken": (128, 48, "a", -9., 0, .30, 0, 150), "trommel": (128, 48, "a", -4., -.06, .24, 0, 50), "taiko": (0, 116, "a", -4., .0, .28, 0, 35), "kastagnetten": (8, 115, "a", -9., -.40, .18, 0, 400)}
def neu(bpm, beats, akkorde, sanft=True, hall=(1.8, 1.6), hin=None):
    """Leeres Blatt fuer ein neues Stueck: gerade Achtel, ein Akkord je Takt"""
    global BPM, BEATS, SW, SANFT, RAUM, HALL, SPUR, CH, MIX
    BPM, BEATS, SW, SANFT, (RAUM, HALL), SPUR = bpm, beats, .5, sanft, hall, {}; EINZELN.clear(); CH = [(i * 4, 4, c) for i, c in enumerate(akkorde)]; MIX = {**BANK, **(hin or {})}
def singt(sp, mel, v=88, tr=0, o=0, von=0, bis=999, bogen=10):
    """Melodie in Boegen von acht Schlaegen, betonte Eins, gebunden"""
    for t, d, m in mel:
        if von <= t < bis: note(sp, o + t, d * 1.0, m + tr, int(v + bogen * np.sin(np.pi * (t % 8) / 8) + (4 if t % 4 == 0 else 0) - (4 if d <= .5 else 0)))
def liegend(sp, lo, hi, v, von=0, bis=999, n=3):
    vor = tuple(np.linspace(lo + 2, hi - 2, n))
    for t, d, c in CH:
        vor = lage(c, lo, hi, n, vor)
        if von <= t < bis: [note(sp, t, d * .99, m, v(t) if callable(v) else v) for m in vor]
def gt(c, lo): g = AK[c][0]; return next(m for m in range(lo, lo + 12) if m % 12 == g)       # Grundton ab lo
def leiter(c, lo, hi): return [m for m in range(lo, hi + 1) if m % 12 in AK[c][1]]
def zerlegt(sp, lo, hi, folge, v, tr=0, lang=2.2, von=0, bis=999, schritt=.5):
    r = random.Random(sp)
    for t, d, c in CH:
        if von <= t < bis: q = leiter(c, lo, hi); [note(sp, t + k * schritt, min(lang, 4 - k * schritt), q[min(j, len(q) - 1)] + tr, (v(t) if callable(v) else v) + (8 if k == 0 else 0) - 5 * (k % 2) + r.randint(-4, 4)) for k, j in enumerate(folge)]
def insel():
    neu(108, 128, PROG * 2, hall=(1.7, 1.5)); r = random.Random(3)
    # Ebene 1: Gitarre zupft, Floete erzaehlt; beim zweiten Mal singen Geigen, die Oboe geht mit
    zerlegt("gitarre", 54, 76, (0, 2, 1, 3, 2, 1, 3, 2), 78); [note("tiefbass", t, 1.9, gt(c, 33), 76) for t, d, c in CH]; [note("tiefbass", t + 2, 1.8, gt(c, 33) + (7 if gt(c, 33) < 40 else -5), 66) for t, d, c in CH]
    liegend("flaeche", 55, 71, lambda t: 58 if t < 64 else 70); singt("floete", MEL, 90); singt("glocken", [q for q in MEL if q[1] >= 1.5], 62, 12)
    singt("geigen", MEL, 92, 0, 64); singt("oboe", MEL, 80, 0, 64); singt("celli", MEL, 76, -12, 64, 32); [note("celesta", 64 + t, 1.4, m + 12, 66) for t, d, m in MEL if t % 1 == 0]
    zerlegt("klavier", 62, 81, (0, 1, 2, 3, 4, 3, 2, 1), 60, lang=1.2, von=64)
    for t, d, m in ((3, 1, 81), (7, 1, 76), (11.5, .5, 74), (15, 1, 74), (19.5, .5, 74), (23, 1, 71), (31, .5, 76), (31.5, .5, 74)): note("klarinette", t, d, m, 74); note("klarinette", 32 + t, d, m, 74)      # Nachsaetze, wo die Melodie Luft holt
    # Ebene 2: es geht los
    for i, (t, d, c) in enumerate(CH):
        g = gt(c, 33); q5 = g + 7 if g < 41 else g - 5; nx = gt(CH[(i + 1) % 32][2], 33); zwei = t >= 64
        for k, d_, m, v in ((0, 1.3, g, 96), (1.5, .45, g, 78), (2, .9, q5, 88), (3, .45, g + 12 if g < 38 else q5, 74), (3.5, .45, nx + (2 if nx < g else -2) if nx != g else q5, 78)): note("bass", t + k, d_, m, v)
        u = lage(c, 62, 76, 3, (66, 69, 74))
        for k, v in ((0, 70), (1, 84), (1.5, 58), (2.5, 66), (3, 86), (3.5, 60)): [note("ukulele", t + k + j * .018, .45, m, v + r.randint(-4, 4)) for j, m in enumerate(u if k % 1 == 0 else u[::-1])]
        l = leiter(c, 66, 88)
        for k in range(8): note("marimba", t + k * .5, .4, l[(0, 2, 1, 3, 2, 4, 3, 1)[k]], (82 if k % 2 == 0 else 66) + r.randint(-4, 4))
        for k in (.5, 1.5, 2.5, 3.5): note("zupf", t + k, .3, lage(c, 57, 72, 3, (59, 64, 69))[int(k) % 3], 76)
        for k, n_, v in ((0, 36, 92), (2, 36, 84), (2.75, 36, 58), (1, 38, 82), (3, 38, 86), (1.75, 38, 34), (3.75, 38, 36)): note("besen", t + k, .3, n_, v + r.randint(-3, 3))
        for k in range(8): note("besen", t + k * .5, .2, 42, (52 if k % 2 == 0 else 66) + r.randint(-5, 5))
        for k in np.arange(0, 4, .5): note("schellen", t + k, .2, 70, 74 if k % 1 else 54); (note("schellen", t + k, .2, 54, 70) if zwei and k in (1, 3) else 0)
        if i % 8 == 7: [note("besen", t + 2 + k * .5, .3, n_, v) for k, n_, v in ((0, 38, 72), (1, 50, 80), (2, 47, 86), (3, 43, 92))]
        if i % 8 == 0: note("besen", t, 2, 49, 74)
    liegend("horn", 54, 69, 74, 64); liegend("akkordeon", 60, 74, 62, 32, 64); liegend("akkordeon", 60, 74, 62, 96)
    return ("floete", "oboe", "klarinette", "geigen", "celli", "bass", "tiefbass"), "world", -15.
def titel():
    neu(68, 64, PROG, hall=(2.8, 2.0), hin={"flaeche": (0, 49, "a", -9., .05, .4, -140, 130), "klavier": (0, 0, "a", -6., .02, .30, 0, 50), "melklavier": (0, 0, "a", 0., .02, .32, 0, 80), "geigen": (20, 48, "a", -4., -.12, .36, -50, 180), "floete": (0, 73, "a", -7., .15, .36, -40, 220)})
    for t, d, c in CH:                                                       # Klavier allein, mit Pedal
        g = gt(c, 38); w = [g] + leiter(c, g + 6, 72)[:5]
        for k, j in enumerate((0, 1, 2, 3, 4, 3, 2, 1)): note("klavier", t + k * .5, 4 - k * .5, w[min(j, len(w) - 1)], 60 + (8 if k == 0 else 0) - 4 * (k % 2) + (6 if t >= 32 else 0))
    singt("melklavier", MEL, 80, bogen=12); liegend("flaeche", 55, 71, lambda t: 44 + int(t / 3)); singt("geigen", MEL, 70, 0, 0, 32); singt("celli", [(32,4,59),(36,4,57),(40,4,59),(44,4,62),(48,4,55),(52,4,54),(56,4,55),(60,3.8,57)], 74); singt("floete", [(60,1,81),(61,1,79),(62,1.8,76)], 60)
    return ("floete", "geigen", "celli"), "title", -15.6
def erinnerung():
    neu(72, 32, PROG[:8], hall=(3.0, 2.2), hin={"flaeche": (0, 49, "a", -8., .05, .4, -140, 130), "harfe": (0, 46, "a", -9., -.25, .36, 0, 80)}); M8 = [q for q in MEL if q[0] < 32]
    singt("spieldose", M8, 84, 12); singt("spieldose", [q for q in M8 if q[1] >= 1.5], 56); liegend("flaeche", 54, 70, 52); zerlegt("harfe", 50, 74, (0, 2, 4, 5), 62, lang=4, schritt=1); singt("celli", [(0,4,54),(4,4,52),(8,4,54),(12,4,55),(16,4,57),(20,4,55),(24,4,55),(28,3.8,52)], 58)
    return ("celli",), "memory", -16.2
def finale():
    neu(80, 64, PROG, hall=(2.4, 1.8), hin={"geigen": (20, 48, "a", 0., -.15, .34, -50, 180), "horn": (0, 60, "a", -2., -.28, .38, -85, 90), "blech": (0, 61, "a", -5., .25, .34, -70, 110), "klavier": (0, 0, "a", -8., .30, .28, 0, 100), "floete": (0, 73, "a", -4.5, .12, .32, -40, 220)}); st = lambda t: int(66 + min(t, 40) * .75)
    singt("horn", MEL, 84, -12); singt("geigen", MEL, 92); singt("geigen", MEL, 84, 12, 0, 32); singt("celli", MEL, 88, -12, 0, 32); singt("floete", MEL, 90, 12, 0, 16, 32); singt("floete", MEL, 84, 0, 0, 32); singt("trompete", MEL, 88, 0, 0, 32)
    liegend("flaeche", 55, 72, st); liegend("blech", 50, 66, lambda t: st(t) - 4, 16); zerlegt("harfe", 50, 86, (0, 2, 4, 6, 8, 6, 4, 2), st, lang=2.5); zerlegt("klavier", 62, 86, (0, 1, 2, 3, 0, 1, 2, 3), lambda t: st(t) - 8, lang=1.5); zerlegt("glocken", 86, 105, (0, 1, 2, 3, 2, 1, 3, 2), lambda t: st(t) - 20, von=32)
    for t, d, c in CH: g = gt(c, 40); note("tuba", t, 3.9, g - 12 if g > 45 else g, st(t)); note("tiefbass", t, 3.9, gt(c, 33), st(t)); note("pauke", t, 1.5, g, st(t) + 6); note("pauke", t + 2.5, 1, g, st(t) - 12)
    for t in (15, 31, 47, 63): [note("pauke", t + k / 8, .12, gt("A", 40), 58 + k * 6) for k in range(8)]
    for t in (0, 16, 32, 48): note("becken", t, 4, 49, 78 + t // 2)
    for t in range(32, 64): [note("trommel", t + k, .2, 38, v) for k, v in ((0, 58 if t % 2 == 0 else 74), (.5, 44), (.75, 48))]
    return ("horn", "trompete", "tuba", "tiefbass"), "finale", -14.6
# Beisser-Motiv: ein Haenseln vom Schulhof in Moll, zwei Takte lang, danach klappern die Zaehne dreimal
HAK = [(0,.85,78),(1,.45,78),(1.5,.45,74),(2,.85,79),(3,.85,78),(4,1.4,74)]
ZANK = HAK + [(8,.85,78),(9,.45,78),(9.5,.45,74),(10,.85,83),(11,.85,82),(12,1.4,78), (16,.85,83),(17,.45,83),(17.5,.45,79),(18,.85,84),(19,.85,83),(20,1.4,79), (24,.85,78),(25,.45,78),(25.5,.45,74),(26,.85,73),(27,.85,70)]
def kampf():
    AK.update({"Cm": (0, [0, 3, 7]), "Fm": (5, [5, 8, 0])}); r = random.Random(7); T_ = "Bm Bm Bm F#7 Em Em F#7 Bm".split()
    # Motiv, Motiv gross, Nilos Lied dagegen, er lauert, Motiv einen Halbton hoeher; G7 rutscht ueber F#7 zurueck an den Anfang
    neu(148, 160, T_ + T_ + "D A Bm G D A G F#7".split() + "Bm Bm Em Em F#7 G7 G7 G7".split() + "Cm Cm Cm G7 Fm Fm G7 F#7".split(), sanft=False, hall=(1.2, 1.3), hin={"geigen": (0, 48, "a", -2., -.15, .24, -50, 160), "celli": (0, 48, "a", -7., .20, .18, -75, 70), "zupf": (0, 45, "a", -9., -.34, .2, 0, 120), "horn": (0, 60, "a", -1., -.24, .28, -85, 90), "trompete": (0, 56, "a", 0., .10, .28, -4, 180), "bass": (0, 33, "a", -5., 0, .05, -8, 38), "trommel": (128, 48, "a", -6., -.06, .22, 0, 50), "blech": (0, 61, "a", -8., .22, .30, -70, 120), "klack": (128, 0, "a", -3., .12, .20, 0, 300)})
    for i, (t, d, c) in enumerate(CH):
        teil, k8 = divmod(i, 8); g = gt(c, 35); q = lage(c, 57, 72, 3, (59, 62, 66)); lauert = teil == 3; stopp = i == 31; gross = teil in (1, 4)
        if stopp: continue
        for k in (0, 2) if lauert else (0, 1, 2, 3): note("tuba", t + k, .6, g + (7 if k % 2 and g < 40 else -5 if k % 2 else 0), 98 if k == 0 else 82)                     # Hm-ta: unten der Schritt, oben gezupft
        for k in (.5, 1.5, 2.5, 3.5): [note("zupf", t + k, .3, m, 80) for m in q]
        if not lauert:
            for k in np.arange(0, 4, .5): note("bass", t + k, .38, g + (12 if k == 1.5 and g < 40 else 0), 98 if k % 2 == 0 else 78); (note("celli", t + k, .3, g + 12, 92 if k in (0, 1.5, 3) else 70) if teil else 0)
            for k, v in ((0, 56), (1, 100), (1.75, 50), (2, 54), (2.5, 50), (3, 104), (3.5, 56), (3.75, 60)): note("trommel", t + k, .2, 38, v + r.randint(-4, 4))
            note("trommel", t, .4, 36, 104); note("trommel", t + 2, .4, 36, 94)
            for k in (0, 1.5, 3) if gross else (0, 2.5): note("taiko", t + k, .5, 48 + (5 if k == 3 else 0), 106 if k == 0 else 86)
        if teil != 2 and k8 in (1, 3, 5): [note("klack", t + 2 + k, .2, m, v) for k, m, v in ((0, 77, 108), (.5, 76, 100), (1, 76, 118))]; [note("kastagnetten", t + 2 + k, .15, 60, 104) for k in (0, .5, 1)]
        if teil == 2 and k8 in (3, 7): [note("klack", t + k, .2, 76 if k > 2 else 77, 104) for k in (2, 2.5, 3)]
        if k8 == 0 and not lauert: note("becken", t, 3, 49, 106)
        if k8 == 7 and teil < 3 or i == 30: [note("trommel", t + 2 + k * .25, .15, 38, 62 + k * 7) for k in range(8)]; [note("pauke", t + 2 + k * .25, .2, 42 if i < 30 else 43, 62 + k * 7) for k in range(8)]
    ZU = [(28,.85,71), (29.5,.4,78), (30,1.4,83)]                         # Schluss: drei Schlaege, die man mitstampfen kann
    for o, st in ((0, (("trompete", 104, 0), ("posaunen", 96, -12), ("horn", 96, -12))), (32, (("trompete", 106, 0), ("geigen", 104, 12), ("horn", 104, 0), ("posaunen", 96, -12)))):
        for sp, v, tr in st: singt(sp, ZANK + ZU, v, tr, o)
    [note("xylofon", 32 + t, d, m + 12, 96) for t, d, m in ZANK + ZU]
    for o in (0, 32): [note("blech", o + 28 + k, .35, m, 104) for k in (0, 1.5, 2) for m in (54, 59, 62)]
    liegend("blech", 54, 69, 84, 32, 60)
    # Nilos Lied haelt dagegen, das Motiv stichelt in den Pausen
    L = [q for q in MEL if q[0] < 28] + [(28, 2, 73)]; singt("geigen", L, 104, 12, 64); singt("horn", L, 106, 0, 64); singt("trompete", L, 90, 0, 64); singt("celli", L, 84, -12, 64); liegend("blech", 54, 69, 78, 64, 96)
    [note("xylofon", 64 + o + t, .4, m, 96) for o in (13,) for t, m in ((0, 83), (.5, 79), (1, 84), (2, 83))]
    # Er lauert: Motiv leise und tief, das Xylofon aefft es nach, immer enger, dann nur noch Zaehne
    for o, tr in ((96, 0), (104, 5)): singt("klarinette", HAK, 92, tr - 12, o); singt("posaunen", HAK, 74, tr - 24, o); [note("xylofon", o + 5 + t, .3, m + tr, 92) for t, m in ((0, 86), (.5, 86), (1, 91), (2, 90))]
    for o, tr, v in ((112, 4, 92), (116, 5, 100)): [singt(sp, [(0,.85,78),(1,.45,78),(1.5,.45,74),(2,.85,79),(3,.85,78)], v - w, tr - 12 * h, o) for sp, h, w in (("klarinette", 0, 0), ("posaunen", 1, 6), ("horn", 1, 4))]
    for k, m in enumerate((67, 71, 74, 77, 79, 83, 86, 89)): [note(sp, 120 + k * .5, .4, m - h, 88 + k * 4) for sp, h in (("geigen", 0), ("trompete", 12), ("horn", 12), ("posaunen", 24))]
    [note(sp, 124, .4, m, 116) for sp, ms in (("blech", (55, 59, 62, 65)), ("tuba", (43,)), ("pauke", (43,)), ("bass", (43,))) for m in ms]; [(note("klack", 125 + k, .2, m, 118), note("kastagnetten", 125 + k, .15, 60, 112)) for k, m in ((0, 77), (.5, 76), (1, 77), (1.5, 76), (2, 76))]
    # Einen Halbton hoeher, alle zusammen, und ueber Fis zurueck
    RAUS = [(28,.45,82),(28.5,.45,78),(29,.45,76),(29.5,.45,73),(30,.45,70),(30.5,.45,73),(31,.85,76)]
    for sp, v, tr in (("trompete", 110, 0), ("geigen", 108, 12), ("horn", 106, 0), ("posaunen", 100, -12)): singt(sp, ZANK, v, tr + 1, 128); singt(sp, RAUS, v, tr, 128)
    [note("xylofon", 128 + t, d, m + 13, 98) for t, d, m in ZANK]; liegend("blech", 54, 69, 90, 128, 160)
    return ("bass", "tuba", "klarinette", "trompete"), "boss", -14.8
# ================================================================ Zirkus Absurdio
AK.update({"Am": (9, [9, 0, 4]), "Dm": (2, [2, 5, 9]), "F": (5, [5, 9, 0]), "Gm": (7, [7, 10, 2]), "Ebm": (3, [3, 6, 10]), "Abm": (8, [8, 11, 3]), "Bb7": (10, [10, 2, 5, 8])})
# "Zir-kus Ab-sur-di-o": drei kleine Schritte hoch, einer bleibt stehen, dann purzelt es herunter
RUF = [(0,.45,76),(.5,.45,77),(1,.45,78),(1.5,1.4,79),(3,.45,76),(3.5,1.9,72), (8,.45,74),(8.5,.45,75),(9,.45,76),(9.5,1.4,77),(11,.45,74),(11.5,1.9,71)]
MANEGE = RUF + [(16,.45,76),(16.5,.45,77),(17,.45,78),(17.5,.9,79),(18.5,.45,84),(19,.9,83), (20,.9,82),(21,.9,81),(22,1.6,76), (24,.45,78),(24.5,.45,81),(25,.45,78),(25.5,.9,74),(26.5,.45,78),(27,.9,81), (28,.9,79),(29,.45,83),(29.5,.45,81),(30,.45,79),(30.5,.45,77),(31,.9,74)]
MANEGE2 = RUF + [(16,.9,81),(17,.45,81),(17.5,.45,80),(18,.9,81),(19,.9,84), (20,.9,79),(21,.45,79),(21.5,.45,78),(22,.9,79),(23,.9,76), (24,.45,74),(24.5,.45,76),(25,.45,77),(25.5,.45,79),(26,.45,81),(26.5,.45,83),(27,.9,86), (28,1.4,84),(30,.8,72)]
KETTE = [(0,1.4,81),(1.5,.45,83),(2,.9,84),(3,.9,81), (4,1.4,80),(5.5,.45,81),(6,1.8,83), (8,1.4,84),(9.5,.45,86),(10,.9,88),(11,.9,84), (12,1.4,85),(13.5,.45,83),(14,1.8,81), (16,.9,86),(17,.45,84),(17.5,.45,83),(18,.9,81),(19,.9,77), (20,.9,76),(21,.45,81),(21.5,.45,84),(22,1.8,88), (24,.45,87),(24.5,.45,88),(25,.45,87),(25.5,.9,83),(26.5,.45,81),(27,.9,78), (28,.9,79),(29,.45,77),(29.5,.45,74),(30,.9,71),(31,.9,67)]
def zirkus():
    M1 = "C C G7 G7 C A7 D7 G7".split(); M2 = "C C G7 G7 F C G7 C".split(); K = "Am E7 Am A7 Dm Am B7 G7".split(); L = "C G Am F C G F G7".split(); r = random.Random(12)
    neu(132, 160, M1 + M2 + K + L + M2, hall=(1.6, 1.5), hin={"spieldose": (0, 10, "a", 0., .08, .34, 0, 200), "celesta": (0, 8, "a", -9., -.30, .34, 0, 250), "zupf": (0, 45, "a", -8., -.25, .26, 0, 90), "flaeche": (0, 49, "a", -14., .05, .4, -110, 130), "tuba": (0, 58, "b", -3., .05, .14, -45, 38), "akkordeon": (0, 21, "b", -5., -.30, .18, -40, 180), "xylofon": (0, 13, "b", -8., .32, .2, 0, 300), "trommel": (128, 48, "b", -7., -.06, .2, 0, 50), "schellen": (128, 0, "b", -12., .40, .18, 0, 400),
        "orgel": (0, 82, "c", -3., .20, .24, -10, 220), "trompete": (0, 56, "c", 0., .10, .26, -4, 180), "klarinette": (0, 71, "c", -3., -.25, .24, -8, 160), "posaunen": (0, 57, "c", -5., -.38, .22, -38, 80), "horn": (0, 60, "c", -5., .34, .30, -85, 100), "floete": (0, 72, "c", -6., .28, .28, -30, 300), "becken": (128, 48, "c", -10., 0, .26, 0, 150), "gross": (128, 48, "c", -5., 0, .2, 0, 36)})
    teile = ((0, MANEGE), (32, MANEGE2), (64, KETTE), (128, MANEGE2)); LIED = [(t, d, m - 2) for t, d, m in MEL if t < 32]
    # Ebene 1: eine Spieluhr, die allein weiterspielt, seit alle weg sind
    for o, m in teile: singt("spieldose", m, 82, 0 if o == 64 else 12, o)
    singt("spieldose", LIED, 84, 12, 96)
    for t, d, c in CH:
        g = gt(c, 38); q = lage(c, 60, 74, 3, (64, 67, 72)); note("zupf", t, .9, g, 84); note("zupf", t + 2, .9, g + 7 if g < 44 else g - 5, 72); [note("celesta", t + k, .5, m, 62) for k in (1, 3) for m in q]
    liegend("flaeche", 55, 70, 50, 64, 128)
    # Ebene 2: Hm-ta fuer unterwegs
    for i, (t, d, c) in enumerate(CH):
        g = gt(c, 33); q5 = g + 7 if g < 40 else g - 5; u = lage(c, 60, 74, 3, (64, 67, 72)); ruhig = 16 <= i < 24
        for k, m, v in ((0, g, 98), (2, q5, 88)): note("tuba", t + k, .8, m, v)
        if i % 4 == 3: [note("tuba", t + 3 + k * .5, .4, m, 84) for k, m in enumerate((gt(CH[(i + 1) % 40][2], 33) - 2, gt(CH[(i + 1) % 40][2], 33) - 1))]
        for k in ((1, 3) if ruhig else (.5, 1.5, 2.5, 3.5)): [note("akkordeon", t + k, .30, m, 76 + r.randint(-4, 4)) for m in u]
        l = leiter(c, 72, 94); [note("xylofon", t + k * .5, .3, l[(0, 1, 2, 1, 3, 2, 1, 2)[k] % len(l)], 82 if k % 2 == 0 else 66) for k in range(8) if k not in (0, 4)] if not ruhig else 0
        for k, n_, v in ((0, 36, 96), (2, 36, 88), (.5, 38, 60), (1, 38, 88), (1.5, 38, 62), (2.5, 38, 60), (3, 38, 92), (3.5, 38, 64), (3.75, 38, 48)): note("trommel", t + k, .2, n_, v + r.randint(-3, 3))
        for k in np.arange(0, 4, .5): note("schellen", t + k, .2, 54, 78 if k % 1 else 50)
        if i % 8 == 7: [note("trommel", t + 2 + k * .25, .2, 38, 66 + k * 5) for k in range(8)]
    # Ebene 3: die Kapelle
    for o, m in teile:
        if o == 64: singt("klarinette", m, 98, 0, o); singt("klarinette", m, 80, -12, o); singt("orgel", m, 80, 0, o, 16); continue
        singt("trompete", m, 104, 0, o); singt("orgel", m, 88, 12 if o else 0, o); singt("klarinette", m, 84, 0, o)
        for a in (0, 8): c0 = CH[(o + a) // 4][2]; [note("posaunen", o + a + 5.5 + k, d, n_, 98, z) for k, d, n_, z in ((0, .4, 55, ""), (.5, .4, 54, ""), (1, 1.2, 52 if a == 0 else 53, "s"))]          # die Posaunen lachen hinterher
        zu = [(5.5, 88), (6, 91), (6.5, 88), (7, 84), (13.5, 86), (14, 89), (14.5, 86), (15, 83)]; [note("floete", o + t, .4, n_, 84) for t, n_ in zu]
    singt("horn", LIED, 104, 0, 96); singt("trompete", LIED, 92, 0, 96, 16); singt("orgel", LIED, 82, 12, 96); [note("floete", 96 + t + j * .5, .4, m, 78) for t, ms in ((3, (84, 88)), (7, (83, 86)), (15, (81, 84)), (19, (88, 91)), (23, (86, 83)), (30, (83, 86, 89, 91))) for j, m in enumerate(ms)]
    liegend("horn", 53, 69, 78, 0, 64); liegend("horn", 53, 69, 78, 128); liegend("posaunen", 48, 64, 78, 64, 128)
    for t, d, c in CH: note("gross", t, .5, 36, 104); note("gross", t + 2, .5, 36, 90); (note("becken", t, 2, 49, 96) if t % 32 == 0 else 0); [note("becken", t + k, .3, 42, 58) for k in (1, 3)]
    for o in (0, 32, 128): [note("becken", o + k, .5, 55, 88) for k in (1.5, 9.5)]
    return ("tuba", "klarinette", "trompete", "posaunen", "horn"), "zirkus", -15.
# Kasimir: jemand dreht hastig an der Kurbel, oben bleibt es haengen und rutscht in Halbtoenen herunter
KURBEL = [(0,.45,74),(.5,.45,77),(1,.45,74),(1.5,.45,77),(2,.9,81),(3,.9,80), (4,.45,79),(4.5,.45,78),(5,.45,77),(5.5,.45,74),(6,1.6,69)]
def kasimir():
    r = random.Random(21); A_ = "Dm Dm Dm Dm Gm Gm A7 A7".split(); R3 = [(q[0] + 16, q[1], q[2] + 5) for q in KURBEL]
    neu(156, 160, A_ + A_ + "Dm A#o Dm A#o Gm A7 A7 A7".split() + "Dm Dm A7 A7 Gm Gm A7 A7".split() + "Ebm Ebm Ebm Ebm Abm Abm Bb7 A7".split(), sanft=False, hall=(1.2, 1.3), hin={"geigen": (0, 48, "a", -3., -.15, .24, -50, 160), "celli": (0, 48, "a", -8., .20, .18, -75, 70), "zupf": (0, 45, "a", -8., -.34, .2, 0, 120), "horn": (0, 60, "a", -2., -.24, .28, -85, 90), "trompete": (0, 56, "a", 0., .10, .26, -4, 180), "orgel": (0, 82, "a", -2.5, .26, .24, -10, 220), "spieldose": (0, 10, "a", -1., .10, .30, 0, 250), "trommel": (128, 48, "a", -5., -.06, .2, 0, 50), "blech": (0, 61, "a", -8., .22, .28, -70, 120), "klack": (128, 0, "a", -4., .14, .2, 0, 300)})
    ENDE = [(24,.45,81),(24.5,.45,85),(25,.45,81),(25.5,.45,85),(26,.9,88),(27,.9,87), (28,.45,86),(28.5,.45,85),(29,.45,82),(29.5,.45,79),(30,.8,81)]; GANZ = KURBEL + [(8 + t, d, m) for t, d, m in KURBEL] + R3 + ENDE
    HOHN = [(0,.45,77),(.5,.45,79),(1,.45,80),(1.5,1.4,81),(3,.45,77),(3.5,1.9,74), (8,.45,76),(8.5,.45,77),(9,.45,78),(9.5,1.4,79),(11,.45,76),(11.5,1.9,73), (16,.45,79),(16.5,.45,81),(17,.45,82),(17.5,1.4,86),(19,.45,82),(19.5,1.9,79), (24,.45,82),(24.5,.45,81),(25,.45,80),(25.5,1.4,81),(27,.45,85),(27.5,1.2,88),(29,.45,87),(29.5,.45,88),(30,.8,81)]
    for i, (t, d, c) in enumerate(CH):
        teil, k8 = divmod(i, 8); g = gt(c, 33); q = lage(c, 57, 72, 3, (62, 65, 69)); leise = teil == 2; ende = k8 == 7 and teil in (0, 1, 3, 4)
        for k in range(4):                                                    # Galopp: Hm-ta in doppeltem Tempo
            if ende and k == 3: continue
            note("tuba", t + k, .4, g if k % 2 == 0 else (g + 7 if g < 40 else g - 5), (100 if k == 0 else 84) - (24 if leise else 0)); [note("zupf", t + k + .5, .25, m, 84 - (14 if leise else 0)) for m in q]
            if not leise: note("trommel", t + k, .2, 36, 100 if k % 2 == 0 else 84); note("trommel", t + k + .5, .2, 38, 90 + r.randint(-4, 4)); (note("trommel", t + k + .75, .1, 38, 54) if k % 2 else 0)
        if teil in (1, 4): [note("celli", t + k * .5, .3, g + 12 + (12 if k % 4 == 3 and g < 40 else 0), 92 if k % 2 == 0 else 74) for k in range(6 if ende else 8)]
        if k8 == 0 and not leise: note("becken", t, 3, 49, 108)
        if ende: [note("klack", t + 3, .3, m, 118) for m in (58, 76)]; note("becken", t + 3, .4, 55, 104)                    # hoppla: Loch im Takt, nur die Ratsche schnarrt
        if leise: [note("klack", t + k * .5, .1, 75 if k % 2 else 76, 60 + k8 * 6) for k in range(8)]; [note("trommel", t + k * .25, .1, 38, 30 + k8 * 9 + k) for k in range(16)] if k8 > 3 else 0
    for o, st in ((0, (("trompete", 104, 0), ("orgel", 92, 12), ("posaunen", 92, -12))), (32, (("trompete", 106, 0), ("geigen", 104, 12), ("horn", 102, 0), ("orgel", 90, 12), ("posaunen", 96, -12)))):
        for sp, v, tr in st: singt(sp, GANZ, v, tr, o)
    [note("xylofon", 32 + t, d, m + 12, 98) for t, d, m in GANZ]; liegend("blech", 53, 69, 84, 32, 60); [note("posaunen", o + 7, .8, 57, 100, "f") for o in (0, 8, 32, 40)]
    # Die Kiste ist zu: Spieluhr, immer enger, dann springt der Deckel auf
    singt("spieldose", KURBEL, 98, 12, 64); singt("spieldose", KURBEL, 98, 12, 72); singt("klarinette", KURBEL, 74, -12, 72); singt("spieldose", R3, 100, 12, 64); singt("klarinette", R3, 82, -12, 64)
    for k in range(12): m = 69 + k; note("spieldose", 88 + k * .5, .45, m + 12, 96); note("geigen", 88 + k * .5, .5, m, 70 + k * 3); note("posaunen", 88 + k * .5, .5, m - 12, 66 + k * 3)
    [note(sp, 94, .5, m, 118) for sp, ms in (("blech", (57, 61, 64, 67)), ("trompete", (81,)), ("tuba", (33,)), ("pauke", (45,))) for m in ms]; [note("klack", 95, .3, m, 120) for m in (58, 71)]
    # Er verhoehnt das Zirkuslied, danach alle zusammen einen halben Ton hoeher
    for sp, v, tr in (("orgel", 100, 0), ("trompete", 98, 0), ("klarinette", 92, 0), ("posaunen", 94, -12), ("xylofon", 92, 12)): singt(sp, HOHN, v, tr, 96)
    liegend("horn", 53, 69, 84, 96, 124); [note("floete", 96 + t + j * .5, .4, m, 92) for t, ms in ((5.5, (86, 89, 93)), (13.5, (85, 88, 91)), (21.5, (86, 91, 94))) for j, m in enumerate(ms)]
    H = [(t, d, m + 1) for t, d, m in GANZ if t < 24] + [(24,.45,82),(24.5,.45,86),(25,.45,82),(25.5,.45,86),(26,.9,89),(27,.9,88), (28,.45,85),(28.5,.45,82),(29,.45,79),(29.5,.45,76),(30,.8,73)]
    for sp, v, tr in (("trompete", 110, 0), ("geigen", 108, 12), ("horn", 106, 0), ("orgel", 94, 12), ("posaunen", 100, -12), ("xylofon", 100, 12)): singt(sp, H, v, tr, 128)
    liegend("blech", 53, 69, 92, 128, 158)
    return ("tuba", "klarinette", "trompete", "posaunen", "horn"), "boss2", -14.8
def tusch():
    neu(120, 16, "G7 C C C".split(), sanft=False, hall=(1.8, 1.6))
    for k in range(16): note("trommel", k * .25, .2, 38, 60 + k * 4)
    for t, d, ms in ((4, .45, (67, 72, 76)), (4.5, .2, (67, 72, 76)), (4.75, .2, (67, 72, 76)), (5, .45, (72, 76, 79)), (5.5, .45, (67, 72, 76)), (6, 2.6, (72, 76, 84))): [(note("trompete", t, d, m, 112), note("horn", t, d, m - 12, 104), note("posaunen", t, d, m - 24 if m < 74 else m - 12, 100)) for m in ms]
    for t in (4, 5, 6): note("pauke", t, .8, 48, 108); note("trommel", t, .4, 36, 110)
    note("becken", 6, 4, 49, 116); note("tuba", 6, 2.6, 36, 104); [note("glocken", 6 + k * .125, .5, m, 84) for k, m in enumerate((84, 88, 91, 96, 100, 103))]
    return ("trompete", "tuba"), "tusch", -14.
def suess(): rhythmus(); trommeln(); bearbeitung(); return ("bass", "altsax"), "suess", -15.
LEISER = ("suess", "world", "zirkus")                 # mehrere Ebenen
def spiele(fn):
    einzeln, name, pegel = fn(); [nachstimmen(q) for q in einzeln if q in SPUR]; st = spuren(); m = mische(st); m = {k: v for k, v in m.items() if np.ndim(v)}
    g = 10 ** ((pegel - laut(sum(m.values()))) / 20); ln = BEATS * 60 / BPM                              # beide Ebenen gleich verstaerkt, damit das Verhaeltnis stimmt
    for k in m: x = .62 * np.tanh(m[k] * g / .62); save(f"mus_{name}_{k}" if name in LEISER else f"mus_{name}", x, np.abs(x).max(), 4, ln)
    return st
if __name__ == "__main__":
    was = [q for q in sys.argv[1:] if "=" not in q] or ["insel", "suess", "kampf", "titel", "erinnerung", "finale", "zirkus", "kasimir", "tusch"]; ab = [q[7:] for q in sys.argv if q.startswith("spuren=")]
    if len(was) > 1: sys.exit(max(p.wait() for p in [subprocess.Popen([sys.executable, __file__, q]) for q in was]))     # jedes Stueck fuer sich, nebeneinander
    st = spiele(globals()[was[0]])
    if ab: np.savez(ab[0], **{k: v.astype(np.float32) for k, v in st.items()})
