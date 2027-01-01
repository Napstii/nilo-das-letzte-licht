"""Die Musik des Spiels, gespielt mit Instrumentenaufnahmen aus dem SoundFont MuseScore_General (MIT):
  apt-get install fluidsynth musescore-general-soundfont-lossless; pip install mido numpy scipy
Aufruf: python3 tools/band.py [insel suess kampf titel erinnerung finale zirkus kasimir cyber kopirr spiel_ tusch traum daunela aqua oktavia meister konzert lichtinsel rakete]   -> assets/audio/mus_*.ogg
insel und suess haben zwei Ebenen: _a klingt immer, _b kommt dazu, wenn Nilo laeuft; zirkus, cyber und traum haben eine dritte (_c, die Kapelle, das Orchester), die mit den Lichtern dazukommt"""
import os, subprocess, sys, tempfile, itertools, random, warnings, numpy as np, mido
from multiprocessing.pool import ThreadPool
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, fftconvolve, resample_poly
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
    if MIX[sp][0] == "chip": return chip(sp)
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
# ================================================================ Bin-Bin-Insel: 8-Bit trifft Orchester
# Die Chip-Stimmen sind keine Aufnahmen, sondern das, was in alten Spielgeraeten wirklich steckt: Rechteck mit festem Tastverhaeltnis, Dreieck in 16 Stufen, Rauschen; Lautstaerke in 16 Stufen, 60 mal je Sekunde gestellt
def chip(sp):
    art = MIX[sp][1]; O = 4; R = SR * O; n = int((BEATS * 60 / BPM + 3) * SR); x = np.zeros(n * O); r = np.random.default_rng(3); rausch = r.integers(0, 2, 1 << 17) * 2. - 1
    for t, d, m, v, z in sorted(SPUR[sp]):
        i = int(swing(t) * 60 / BPM * R); L = max(.03, d * 60 / BPM - .006); k = np.arange(int(L * R)); s = k / R; bild = np.floor(s * 60) / 60
        if art == "schlag":
            fall, takt = {36: (.11, 0), 38: (.13, 9000), 42: (.035, 26000), 46: (.12, 26000), 49: (.55, 15000), 40: (.05, 14000)}[m]; k = np.arange(int(fall * 2.2 * R)); s = k / R; e = np.exp(-np.floor(s * 60) / 60 / fall * 2.2)
            w = np.sin(2 * np.pi * (45 * s + 150 * .035 * (1 - np.exp(-s / .035)))) * 1.5 if m == 36 else rausch[(s * takt).astype(int) % len(rausch)]
        else:
            f = 440 * 2 ** ((m - 69) / 12); vib = np.where(s > .22, 9 * np.sin(2 * np.pi * 5.6 * (s - .22)), 0) if art != "dreieck" else 0
            if z == "s": vib = vib - 120 * np.maximum(0, 1 - bild / .06)
            ph = np.cumsum(f * 2 ** (vib / 1200) / R) if np.ndim(vib) else s * f; p = ph % 1
            if art == "dreieck": w = np.round((np.abs(p * 4 - 2) - 1) * 7.5) / 7.5; e = 1. + 0 * s
            else: w = np.where(p < art, 1., -1.) - (2 * art - 1); e = .5 + .5 * np.exp(-bild / .10) if d > .4 else np.exp(-bild / .16)
        e = np.round(np.minimum(e, (L - s) / .012 if art != "schlag" else 1).clip(0) * 15) / 15 * (v / 100) ** 1.4; w = w * e; j = min(len(w), len(x) - i); x[i:i + j] += w[:j]
    x = sosfilt(butter(2, 11000, fs=SR, output="sos"), resample_poly(x, 1, O)); return np.stack([x, x], 1)
AK.update({"Bdim": (11, [11, 2, 5]), "Bbm": (10, [10, 1, 5]), "F7": (5, [5, 9, 0, 3]), "Eb": (3, [3, 7, 10]), "C#m": (1, [1, 4, 8])})
# "Bin-Bin-IN-sel": zweimal derselbe Ton, dann springt es. Refrain "E-lec-tri-CI-ty": drei Stufen hoch und stehen bleiben
BIN = [(0,.7,76),(.75,.7,76),(1.5,.9,83),(2.5,.45,81),(3,.45,79),(3.5,.45,78), (4,1.4,79),(5.5,.45,76),(6,1.8,72), (8,.7,74),(8.75,.7,74),(9.5,.9,83),(10.5,.45,81),(11,.45,79),(11.5,.45,81), (12,2.3,78),(14.5,.45,74),(15,.45,76),(15.5,.45,78),
       (16,.7,76),(16.75,.7,76),(17.5,.9,83),(18.5,.45,84),(19,.45,83),(19.5,.45,79)]
BIN1 = BIN + [(20,.9,84),(21,.45,83),(21.5,.45,79),(22,1.8,76), (24,.7,81),(24.75,.7,83),(25.5,.9,84),(26.5,.45,83),(27,.45,81),(27.5,.45,79), (28,1.4,78),(29.5,.45,81),(30,1.8,83)]
BIN2 = BIN + [(20,.9,84),(21,.45,83),(21.5,.45,81),(22,1.8,88), (24,.7,87),(24.75,.7,83),(25.5,.9,81),(26.5,.45,83),(27,.45,81),(27.5,.45,78), (28,.7,76),(28.75,.7,76),(29.5,1.9,88)]
CITY = [(0,.45,79),(.5,.45,81),(1,.45,83),(1.5,1.4,86),(3,.9,83), (4,1.9,81),(6,.45,78),(6.5,.45,79),(7,.9,81), (8,.45,79),(8.5,.45,81),(9,.45,83),(9.5,1.4,88),(11,.9,86), (12,1.4,84),(13.5,.45,83),(14,1.8,79),
        (16,.45,79),(16.5,.45,81),(17,.45,83),(17.5,1.4,86),(19,.9,91), (20,1.4,90),(21.5,.45,88),(22,.9,86),(23,.9,81), (24,.9,84),(25,.45,83),(25.5,.9,84),(26.5,.45,86),(27,.9,88), (28,1.4,86),(29.5,.45,84),(30,.45,83),(30.5,.45,81),(31,.9,78)]
def flirren(sp, lo, hi, v, von=0, bis=999, form=(0, 1, 2, 3)):                 # Akkorde als schnelle Einzeltoene, weil der Chip nur eine Stimme hat
    for t, d, c in CH:
        if von <= t < bis: q = leiter(c, lo, hi); [note(sp, t + k * .25, .22, q[form[k % len(form)] % len(q)], v + (12 if k % 4 == 0 else 0)) for k in range(int(d * 4))]
def cyber():
    A1_ = "Em C G D Em C Am B7".split(); A2_ = "Em C G D Em Am B7 Em".split(); R_ = "G D Em C G D C D".split(); r = random.Random(16); LIED = [(t, d, m + 5) for t, d, m in MEL if t < 32]
    neu(122, 160, A1_ + A2_ + R_ + R_ + R_[:6] + ["C", "B7"], hall=(1.9, 1.6), hin={"puls": ("chip", .25, "a", -1., -.10, .22, 0, 180), "echo": ("chip", .125, "a", -10., .45, .34, 0, 250), "arp": ("chip", .5, "a", -13., -.40, .24, 0, 260), "drei": ("chip", "dreieck", "a", -9., 0, .05, 0, 40), "flaeche": (0, 49, "a", -8., .05, .42, -110, 130), "celesta": (0, 8, "a", -10., .32, .36, 0, 250), "vibrafon": (0, 11, "a", -7., .24, .3, 0, 150),
        "bass": (0, 33, "b", -4., 0, .05, -8, 38), "schlag": ("chip", "schlag", "b", -9., .0, .10, 0, 40), "trommel": (128, 16, "b", -4., -.04, .16, 0, 38), "stacc": (0, 48, "b", -7.5, -.30, .26, -20, 160), "marimba": (0, 12, "b", -10., .36, .2, 0, 150), "zupf": (0, 45, "b", -8.5, .28, .24, 0, 120),
        "geigen": (20, 48, "c", 0., -.14, .32, -50, 180), "horn": (0, 60, "c", -4., .30, .34, -85, 100), "trompete": (0, 56, "c", -2.5, .12, .28, -4, 180), "posaunen": (0, 57, "c", -7., -.34, .24, -38, 80), "celli": (0, 48, "c", -7., .26, .28, -75, 60), "pauke": (0, 47, "c", -7., 0, .32, 0, 40), "becken": (128, 48, "c", -11., 0, .28, 0, 150), "floete": (0, 73, "c", -7., .2, .3, -40, 250), "glocken": (0, 9, "c", -14., -.32, .34, 0, 500)})
    teile = ((0, BIN1), (32, BIN2), (64, CITY), (128, CITY[:-6] + [(28,.9,87),(29,.45,83),(29.5,.45,81),(30,.45,78),(30.5,.45,81),(31,.9,83)]))
    # Ebene 1: ein Spielgeraet summt in der Nacht vor sich hin
    for o, m in teile: singt("puls", m, 92, 0, o); singt("echo", m, 78, 0, o + .75)
    singt("puls", LIED, 88, 0, 96); singt("echo", LIED, 74, 12, 96.75); [note("celesta", 96 + t, 1.2, m + 12, 66) for t, d, m in LIED if t % 1 == 0]
    flirren("arp", 64, 86, 66, 0, 64, (0, 1, 2, 3, 2, 1)); flirren("arp", 67, 91, 72, 64, 96); flirren("arp", 60, 79, 56, 96, 128, (0, 2, 1, 3)); flirren("arp", 67, 91, 72, 128)
    liegend("flaeche", 55, 71, lambda t: 58 if t < 64 else 68)
    for i, (t, d, c) in enumerate(CH):
        g = gt(c, 40); [note("drei", t + k, l_, g + a, 92) for k, l_, a in ((0, 1.4, 0), (1.5, .4, 12), (2, .9, 7), (3, .4, 0), (3.5, .4, 12))]
        q = lage(c, 62, 78, 3, (64, 67, 71)); [note("vibrafon", t + k, 1.2, m, 62) for k in ((.5, 2.5) if i % 2 else (.5,)) for m in q]
    # Ebene 2: die Stadt faehrt los
    for i, (t, d, c) in enumerate(CH):
        g = gt(c, 28); ruhig = 24 <= i < 28; nx = gt(CH[(i + 1) % 40][2], 28)
        for k in np.arange(0, 4, .5): note("bass", t + k, .42 if k % 1 else .36, g + (12 if k % 1 and g < 38 else 0) if k < 3.5 else (nx + (2 if nx < g else -2) if nx != g else g + 7), 100 if k % 2 == 0 else 80)
        for k, n_, v in ((0, 36, 108), (2.5, 36, 92), (1, 38, 98), (3, 38, 102), (3.75, 38, 48)) if not ruhig else ((0, 36, 100), (2, 36, 90)): note("trommel", t + k, .3, n_, v + r.randint(-3, 3))
        for k in range(16): note("schlag", t + k * .25, .1, 46 if k % 8 == 6 else 42, (84 if k % 4 == 2 else 52) + r.randint(-3, 3))
        if not ruhig: [note("schlag", t + k, .2, 38, 70) for k in (1, 3)]
        if i % 8 == 7: [note("trommel", t + 2 + k * .25, .2, n_, 74 + k * 5) for k, n_ in enumerate((38, 38, 50, 50, 47, 47, 43, 43))]
        if i % 8 == 0: note("trommel", t, 3, 49, 88)
        l = leiter(c, 64, 84); [note("stacc", t + k * .5, .3, l[(0, 2, 1, 2, 3, 2, 1, 2)[k] % len(l)] - (12 if ruhig else 0), 92 if k in (0, 3, 6) else 72) for k in range(8)]
        [note("marimba", t + k, .3, l[(1, 2, 3)[j]], 84) for j, k in enumerate((.75, 1.5, 2.25))]; [note("zupf", t + k, .3, m, 84) for k in (.75, 1.5, 3) for m in lage(c, 55, 70, 3, (59, 62, 67))]
    # Ebene 3: das Orchester
    singt("horn", BIN1, 100, -12, 0); singt("celli", BIN1, 88, -12, 0, 16); singt("trompete", BIN1, 92, 0, 0, 24)
    singt("geigen", BIN2, 100, 0, 32); singt("horn", BIN2, 96, -12, 32); singt("trompete", BIN2, 98, 0, 32, 16)
    singt("geigen", CITY, 106, 0, 64); singt("geigen", CITY, 90, 12, 64, 16); singt("trompete", CITY, 100, 0, 64); singt("celli", CITY, 92, -12, 64)
    singt("horn", LIED, 108, -12, 96); singt("geigen", LIED, 100, 0, 96, 8); singt("floete", LIED, 88, 0, 96); singt("celli", LIED, 84, -12, 96, 16); [note("floete", 96 + a + j * .25, .22, m, 84) for a, ms in ((3, (91, 95, 98, 95)), (19, (91, 95, 98, 103))) for j, m in enumerate(ms)]
    E_ = teile[3][1]; singt("geigen", E_, 110, 0, 128); singt("geigen", E_, 96, 12, 128); singt("trompete", E_, 106, 0, 128); singt("celli", E_, 92, -12, 128); singt("horn", LIED, 100, -12, 128, 0, 24); singt("glocken", E_, 78, 12, 128)          # Nilos Lied geht im letzten Refrain unten mit
    for o in (0, 32): [note("posaunen", o + a + k, .35, m, 100) for a in (6, 14) for k in (0, .75, 1.5) for m in lage(akk(o + a), 50, 64, 3, (52, 55, 59))]
    liegend("posaunen", 48, 64, 80, 64, 96); liegend("posaunen", 48, 64, 86, 128); liegend("horn", 55, 69, 74, 64, 96)
    for i, (t, d, c) in enumerate(CH):
        g = gt(c, 40)
        if i % 2 == 0 or i >= 16: note("pauke", t, .8, g, 96); note("pauke", t + 1.5, .4, g, 74)
        if i % 8 == 7: [note("pauke", t + 2 + k * .25, .2, g, 62 + k * 6) for k in range(8)]
        if i % 8 == 0: note("becken", t, 4, 49, 98)
    return ("horn", "trompete", "posaunen", "bass"), "cyber", -15.
# Kopirr: er pfeift vier Toene und ein anderer macht sie ihm sofort nach, dann noch einer, dann alle durcheinander
FRECH = [(0,.45,81),(.5,.45,81),(1,.45,84),(1.5,.45,81),(2,.7,87),(2.75,.45,86),(3.25,.6,84)]
def kopirr():
    r = random.Random(10); V = "Am Am Am Am F F E7 E7".split(); LIED = [(t, d, m - 2) for t, d, m in MEL if t < 28] + [(28, 1.4, 76), (29.5, .45, 78), (30, 1.8, 80)]
    neu(150, 192, "Am Am Am Am Am Am E7 E7".split() + V + V + "Am Bb7 Am Bb7 Dm Dm E7 E7".split() + "C G Am F C G F E7".split() + "Bbm Bbm Bbm Bbm F# F# F7 E7".replace("F# F#", "F#m F#m").split(), sanft=False, hall=(1.2, 1.3), hin={"puls": ("chip", .25, "a", 0., -.18, .14, 0, 200), "kopie": ("chip", .125, "a", -2., .42, .2, 0, 250), "arp": ("chip", .5, "a", -12., .30, .16, 0, 260), "drei": ("chip", "dreieck", "a", -7., 0, .04, 0, 38), "schlag": ("chip", "schlag", "a", -9., 0, .08, 0, 40),
        "daempfer": (0, 59, "a", -1., .30, .22, -12, 200), "klarinette": (0, 71, "a", -2., -.36, .22, -8, 160), "geigen": (0, 48, "a", -2., -.14, .24, -50, 160), "stacc": (0, 48, "a", -8., -.28, .2, -20, 160), "celli": (0, 48, "a", -8., .20, .18, -75, 70), "horn": (0, 60, "a", -3., -.24, .28, -85, 90), "trompete": (0, 56, "a", 0., .10, .26, -4, 180), "bass": (0, 33, "a", -5., 0, .04, -8, 38), "trommel": (128, 16, "a", -4.5, -.04, .16, 0, 40), "blech": (0, 61, "a", -7., .22, .28, -70, 120), "xylofon": (0, 13, "a", -5., .34, .2, 0, 300)})
    NACH = [(16,.7,81),(16.75,.7,84),(17.5,.45,84),(18,.45,86),(18.5,.45,84),(19,.9,81), (20,.7,84),(20.75,.7,81),(21.5,.45,81),(22,.45,84),(22.5,.45,81),(23,.9,77), (24,.45,76),(24.5,.45,80),(25,.45,83),(25.5,.45,80),(26,.45,83),(26.5,.45,86),(27,.9,89), (28,.45,88),(28.5,.45,86),(29,.45,83),(29.5,.45,80),(30,1.4,76)]
    ZWEI = [(8,.45,81),(8.5,.45,81),(9,.45,84),(9.5,.45,81),(10,.7,88),(10.75,.45,87),(11.25,.6,86), (12,.45,84),(12.5,.45,86),(13,.45,84),(13.5,.45,81),(14,.45,79),(14.5,.45,81),(15,.8,81)]; GANZ = FRECH + [(4,.45,84),(4.5,.45,81),(5,.45,79),(5.5,1.8,81)] + ZWEI + NACH
    for i, (t, d, c) in enumerate(CH):
        teil, k8 = divmod(i, 8); g = gt(c, 33); leise = teil == 3; halb = teil == 0 and i < 4; loch = k8 == 7 and teil in (1, 2, 4)
        if not halb:
            for k in np.arange(0, 4, .5):
                if loch and k >= 3: continue
                note("bass", t + k, .36, g + (12 if k in (1.5, 3.5) and g < 40 else 0), 100 if k % 2 == 0 else 80)
                if not leise: note("celli", t + k, .3, g + 12, 92 if k in (0, 1.5, 3) else 66)
        [note("drei", t + k, .4, g + a, 96) for k, a in ((0, 12), (1.5, 12), (2, 19), (3, 12))]
        if not leise and not halb:
            for k, n_, v in ((0, 36, 112), (1, 38, 102), (1.5, 36, 84), (2.5, 36, 96), (3, 38, 106), (3.75, 38, 56)): (note("trommel", t + k, .2, n_, v + r.randint(-3, 3)) if not (loch and k >= 3) else 0)
        for k in range(16): (note("schlag", t + k * .25, .1, 46 if k % 8 == 6 else 42, 80 if k % 4 == 2 else 50) if not (loch and k >= 12) else 0)
        if k8 == 0 and not leise and i: note("trommel", t, 3, 49, 106)
        if loch: [note("puls", t + 3 + k * .125, .1, 93 - k * 3, 92) for k in range(8)]                                     # er haengt sich kurz auf
        if teil in (1, 2, 5): l = leiter(c, 64, 84); [note("stacc", t + k * .5, .28, l[(0, 1, 2, 1, 3, 2, 1, 2)[k] % len(l)], 92 if k % 3 == 0 else 72) for k in range(6 if loch else 8)]
    flirren("arp", 64, 88, 66, 32, 96, (0, 2, 1, 3)); flirren("arp", 64, 88, 72, 128, 192, (0, 1, 2, 3))
    # Er pfeift, die Kopien kommen einen Takt spaeter, es werden immer mehr
    for o, wer in ((0, (("puls", 0, 104),)), (4, (("daempfer", -12, 98),)), (8, (("puls", 0, 104), ("klarinette", -12, 88))), (12, (("kopie", 0, 96), ("daempfer", -12, 98))), (16, (("puls", 0, 106), ("xylofon", 12, 90))), (20, (("kopie", 12, 88), ("daempfer", 0, 100), ("klarinette", -12, 92)))):
        for sp, tr, v in wer: singt(sp, FRECH, v, tr, o)
    for k in range(16): m = (76, 80, 83, 86)[k % 4] + 12 * (k // 8); note("puls", 24 + k * .25, .2, m, 84 + k); note("klarinette", 28 + k * .25, .22, m - 12, 80 + k); note("trommel", 28 + k * .25, .15, 38, 52 + k * 4)
    note("blech", 24, .4, 64, 100); [note("blech", 28, .4, m, 104) for m in (56, 59, 62, 64)]
    for sp, v, tr in (("puls", 104, 0), ("trompete", 102, 0), ("klarinette", 90, -12)): singt(sp, GANZ, v, tr, 32)
    singt("kopie", [q for q in FRECH + ZWEI], 88, 12, 32.5)
    for sp, v, tr in (("puls", 104, 12), ("trompete", 108, 0), ("geigen", 106, 12), ("horn", 104, -12), ("xylofon", 94, 12)): singt(sp, GANZ, v, tr, 64)
    liegend("blech", 53, 69, 88, 64, 92)
    # Er versteckt sich zwischen seinen Kopien: kichern links und rechts
    KICHER = [(0,.22,81),(.25,.22,84),(.5,.22,81),(.75,.22,84),(1,.4,87)]
    for a, sp, tr in ((0, "puls", 0), (2, "kopie", 0), (4, "klarinette", 1), (6, "xylofon", 13), (8, "kopie", 0), (9.5, "puls", 0), (11, "daempfer", 0), (12.5, "klarinette", 1), (14, "xylofon", 13), (16, "puls", 5), (17, "kopie", 5), (18, "klarinette", 5), (19, "daempfer", 5), (20, "puls", 5), (21, "kopie", 5), (22, "klarinette", 5), (23, "daempfer", 5)): singt(sp, KICHER, 96, tr, 96 + a)
    for k in range(32): [note(sp, 120 + k * .25, .22, (64, 68, 71, 74, 76, 74, 71, 68)[k % 8] + 12 * (k // 16) - h, 70 + k) for sp, h in (("stacc", 0), ("puls", 0), ("celli", 12))]; note("trommel", 120 + k * .25, .1, 38, 40 + k * 2)
    # Nilos Lied haelt dagegen, das Gekicher kommt nur noch in den Pausen
    singt("geigen", LIED, 106, 12, 128); singt("horn", LIED, 108, -12, 128); singt("trompete", LIED, 98, 0, 128); liegend("blech", 53, 69, 84, 128, 158); [singt("kopie", KICHER, 84, tr, 128 + a) for a, tr in ((6.5, 0), (14.5, -4), (22.5, 0))]
    # Einen halben Ton hoeher, alle auf einmal, und mit einem Rutsch zurueck
    H = [(t, d, m + 1) for t, d, m in GANZ if t < 16] + [(16,.7,81),(16.75,.7,85),(17.5,.45,85),(18,.45,87),(18.5,.45,85),(19,.9,81), (20,.7,85),(20.75,.7,81),(21.5,.45,81),(22,.45,85),(22.5,.45,81),(23,.9,78), (24,.45,77),(24.5,.45,81),(25,.45,84),(25.5,.45,81),(26,.45,84),(26.5,.45,87),(27,.9,89), (28,.45,88),(28.5,.45,86),(29,.45,83),(29.5,.45,80),(30,.45,76),(30.5,.45,80),(31,.8,83)]
    for sp, v, tr in (("puls", 104, 12), ("trompete", 112, 0), ("geigen", 108, 12), ("horn", 106, -12), ("daempfer", 98, 0), ("xylofon", 98, 12)): singt(sp, H, v, tr, 160)
    liegend("blech", 53, 69, 92, 160, 190)
    return ("horn", "trompete", "bass", "klarinette", "daempfer"), "kopirr", -14.8
def spiel_():
    """Spielhalle: nur der Chip, zwei Rechtecke, Dreieck und Rauschen, mehr hatte so ein Geraet nicht"""
    A_ = "C Am F G C Am F G7".split(); B_ = "F G Em Am F G C C".split(); C_ = "Am Am F F Dm Dm G G".split()
    neu(158, 128, A_ + B_ + A_ + C_, sanft=False, hall=(.5, .5), hin={"puls": ("chip", .25, "a", 0., -.12, .06, 0, 150), "zweite": ("chip", .5, "a", -6., .28, .06, 0, 200), "drei": ("chip", "dreieck", "a", -4., 0, .02, 0, 40), "schlag": ("chip", "schlag", "a", -6., 0, .04, 0, 40)})
    HOP = [(0,.4,79),(.5,.4,76),(1,.4,79),(1.5,.7,84),(2.5,.4,83),(3,.4,84),(3.5,.9,81), (5,.4,76),(5.5,.4,81),(6,.4,79),(6.5,.4,76),(7,.9,72), (8,.4,81),(8.5,.4,77),(9,.4,81),(9.5,.7,86),(10.5,.4,84),(11,.4,86),(11.5,.9,83), (13,.4,79),(13.5,.4,81),(14,.4,83),(14.5,.4,86),(15,.9,83)]
    HOP1 = HOP + [(16 + t, d, m) for t, d, m in HOP if t < 8] + [(24,.4,81),(24.5,.4,84),(25,.4,81),(25.5,.7,89),(26.5,.4,88),(27,.4,86),(27.5,.9,84), (29,.4,83),(29.5,.4,84),(30,.4,86),(30.5,.4,83),(31,.9,79)]
    LAUF = [(0,.9,84),(1,.4,81),(1.5,.4,84),(2,.9,89),(3,.4,88),(3.5,.9,86), (5,.4,83),(5.5,.4,86),(6,.9,91),(7,.4,89),(7.5,.4,86), (8,.9,88),(9,.4,83),(9.5,.4,88),(10,.9,91),(11,.4,88),(11.5,.9,84), (13,.4,81),(13.5,.4,84),(14,1.8,88), (16,.9,89),(17,.4,84),(17.5,.4,89),(18,.9,93),(19,.4,91),(19.5,.9,91), (21,.4,86),(21.5,.4,89),(22,.4,88),(22.5,.4,86),(23,.9,83), (24,.4,84),(24.5,.4,79),(25,.4,76),(25.5,.4,79),(26,.4,84),(26.5,.4,79),(27,.4,88),(27.5,.4,84), (28,.4,91),(28.5,.2,91),(28.75,.2,91),(29,.4,91),(29.5,.4,88),(30,1.4,84)]
    HATZ = [(k * .5 + o, .4, m + tr) for o, tr in ((0, 0), (4, 0)) for k, m in enumerate((81, 81, 76, 81, 84, 83, 81, 76))] + [(8 + k * .5 + o, .4, m) for o in (0, 4) for k, m in enumerate((81, 81, 77, 81, 86, 84, 81, 77))] + [(16 + k * .5 + o, .4, m) for o in (0, 4) for k, m in enumerate((81, 81, 77, 81, 89, 88, 86, 81))] + [(24 + k * .25, .2, m) for k, m in enumerate([79, 83, 86, 91] * 4)] + [(28 + k * .5, .4, m) for k, m in enumerate((91, 89, 86, 83, 86, 83, 81, 83))]
    for o, m in ((0, HOP1), (32, LAUF), (64, HOP1), (96, HATZ)): singt("puls", m, 98, 0, o)
    for i, (t, d, c) in enumerate(CH):
        g = gt(c, 41); q = leiter(c, 60, 78); teil = i // 8
        for k in range(16): note("zweite", t + k * .25, .2, q[(0, 1, 2, 3)[k % 4] % len(q)], 84 if k % 4 == 0 else 64) if teil in (1, 3) else (note("zweite", t + k * .25, .3, q[1 + (k // 2) % 2], 80) if k in (2, 3, 6, 10, 11, 14) else 0)
        for k in range(8): note("drei", t + k * .5, .36, g + (12 if k % 2 else 0) - (5 if k in (4, 5) and teil != 3 and g > 45 else 0), 100)
        for k, n_, v in ((0, 36, 100), (.5, 42, 70), (1, 38, 92), (1.5, 42, 70), (2, 36, 96), (2.5, 36, 84), (3, 38, 96), (3.5, 42, 74)): note("schlag", t + k, .2, n_, v)
        if i % 8 == 7: [note("schlag", t + 3 + k * .25, .1, 38, 70 + k * 8) for k in range(4)]
    return (), "spiel", -16.5
def tusch():
    neu(120, 16, "G7 C C C".split(), sanft=False, hall=(1.8, 1.6))
    for k in range(16): note("trommel", k * .25, .2, 38, 60 + k * 4)
    for t, d, ms in ((4, .45, (67, 72, 76)), (4.5, .2, (67, 72, 76)), (4.75, .2, (67, 72, 76)), (5, .45, (72, 76, 79)), (5.5, .45, (67, 72, 76)), (6, 2.6, (72, 76, 84))): [(note("trompete", t, d, m, 112), note("horn", t, d, m - 12, 104), note("posaunen", t, d, m - 24 if m < 74 else m - 12, 100)) for m in ms]
    for t in (4, 5, 6): note("pauke", t, .8, 48, 108); note("trommel", t, .4, 36, 110)
    note("becken", 6, 4, 49, 116); note("tuba", 6, 2.6, 36, 104); [note("glocken", 6 + k * .125, .5, m, 84) for k, m in enumerate((84, 88, 91, 96, 100, 103))]
    return ("trompete", "tuba"), "tusch", -14.
def suess(): rhythmus(); trommeln(); bearbeitung(); return ("bass", "altsax"), "suess", -15.
# ================================================================ Schlummerland: Spieluhr trifft Schwung
# Das Schlaflied gaehnt: jede Zeile holt mit einem grossen Sprung Luft und sinkt dann in kleinen Schritten zurueck ins Kissen
GAEHN = [(0,.5,72),(.5,1.45,81),(2,.5,79),(2.5,.5,77),(3,.95,74), (4,1.9,72), (8,.5,74),(8.5,1.45,82),(10,.5,81),(10.5,.5,79),(11,.95,76), (12,1.9,74), (16,.5,76),(16.5,1.45,84),(18,.5,82),(18.5,.5,81),(19,.95,79), (20,.5,74),(20.5,.5,78),(21,.95,81),(22,.95,78),(23,.95,74)]
HALB = GAEHN + [(24,.5,79),(24.5,.5,82),(25,.95,81),(26,.5,79),(26.5,.5,77),(27,.95,74), (28,2.9,79)]
SCHLUSS = GAEHN + [(24,.5,79),(24.5,.5,77),(25,.95,74),(26,.5,70),(26.5,.5,72),(27,.95,74), (28,2.9,77)]
SCHIEF = [(0,1.45,74),(1.5,.5,73),(2,.95,69),(3,.95,65), (4,.5,64),(4.5,1.45,70),(6,1.9,69), (8,1.45,74),(9.5,.5,76),(10,.95,77),(11,.95,74), (12,.5,73),(12.5,1.45,79),(14,1.9,76), (16,1.45,82),(17.5,.5,81),(18,.95,77),(19,.95,74), (20,1.45,80),(21.5,.5,79),(22,.95,76),(23,.95,71), (24,.5,74),(24.5,.5,70),(25,.95,67),(26,1.9,70), (28,.5,67),(28.5,.5,70),(29,.5,72),(29.5,.5,76),(30,1.4,79)]
def traum():
    global SW
    AK.update({"F6": (5, [5, 9, 0, 2]), "Dm7": (2, [2, 5, 9, 0]), "Gm7": (7, [7, 10, 2, 5]), "C9": (0, [4, 7, 10, 2]), "Bb6": (10, [10, 2, 5, 7]), "Bbm6": (10, [10, 1, 5, 7]), "F#o": (6, [6, 9, 0, 3]), "D7b": (2, [6, 9, 0, 3]), "A7b": (9, [1, 4, 7, 10]), "E7b": (4, [8, 11, 2, 5])})
    A1_ = "F6 F#o Gm7 C9 Am7 D7b Gm7 C9".split(); A2_ = "F6 F#o Gm7 C9 Am7 D7b Gm7 F6".split(); S_ = "Dm7 A7b Dm7 A7b Bb6 E7b Gm7 C9".split(); L_ = "F6 C9 Dm7 Bb6 F6 C9 Bb6 C9".split(); r = random.Random(33)
    neu(118, 192, A1_ + A2_ + S_ + A2_ + L_ + A2_, hall=(2.0, 1.7), hin={"spieldose": (0, 10, "a", 0., .08, .38, 0, 200), "celesta": (0, 8, "a", -7.5, -.34, .36, 0, 250), "harfe": (0, 46, "a", -8., .38, .34, 0, 80), "zupf": (0, 45, "a", -7.5, -.25, .26, 0, 80), "flaeche": (20, 48, "a", -11., .05, .42, -110, 130), "glas": (0, 92, "a", -15., -.1, .4, -60, 200),
        "bass": (0, 32, "b", -2.5, 0, .05, -12, 38), "besen": (128, 40, "b", -4., .05, .14, 0, 50), "jazzgitarre": (0, 26, "b", -8.5, -.36, .16, 0, 110), "vibrafon": (0, 11, "b", -6.5, .30, .28, 0, 150), "klarinette": (0, 71, "b", -4., -.20, .26, -8, 160),
        "daempfer": (0, 59, "c", -1., .12, .28, -12, 200), "altsax": (0, 65, "c", -4., -.28, .24, -6, 140), "posaunen": (0, 57, "c", -5., .34, .26, -38, 80), "geigen": (20, 48, "c", -4., -.12, .36, -50, 180), "klavier": (0, 0, "c", -7.5, .24, .22, 0, 80), "schlagzeug": (128, 32, "c", -8., 0, .14, 0, 60), "glocken": (0, 9, "c", -13., -.32, .36, 0, 500)}); SW = .625
    teile = ((0, HALB), (32, SCHLUSS), (64, SCHIEF), (96, SCHLUSS), (160, SCHLUSS)); LIED = [(t, d, m + 3) for t, d, m in MEL if t < 28] + [(28, 3.4, 76)]
    # Ebene 1: Spieluhr, tickende Celesta, darunter zupft es
    for o, m in teile: singt("spieldose", m, 86, 12, o)
    singt("spieldose", LIED, 84, 12, 128)
    for i, (t, d, c) in enumerate(CH):
        schief = 16 <= i < 24; g = gt(c, 38); q = lage(c, 62, 77, 3, (64, 69, 72)); u = g + 7 if g < 44 else g - 5
        if c in ("F#o", "D7b", "A7b", "E7b"): u = g + 6 if g < 45 else g - 6
        for k, m, v in ((0, g, 88), (2, u, 76)): note("zupf", t + k, .8, m, v)
        for k in range(4): note("celesta", t + k, .35, q[2] + 12 if k % 2 == 0 else q[1], 66 if k % 2 == 0 else 54)                     # tick, tack
        if i % 2 == 1 and not schief: [note("harfe", t + 1 + j * .5, 1.6, m, 62 + j * 3) for j, m in enumerate(leiter(c, 60, 88)[:6])]
        if schief: w = 84 - (i % 4); [note("glas", t + k * .5, .9, w - 2 * k if i % 2 else w - 14 + 2 * k, 70) for k in range(8)]           # Ganztonleiter: hier stimmt etwas nicht
    liegend("flaeche", 53, 70, lambda t: 62 if 64 <= t < 96 else 52)
    # Ebene 2: Besen, Kontrabass, Gitarre; die Klarinette geht eine Oktave tiefer mit
    bass = []
    for i, (t, d, c) in enumerate(CH):
        g, p = AK[c]; nx = AK[CH[(i + 1) % 48][2]][0]; nah = bass[-1] if bass else 38; f = lambda pc, n_: min((m for m in range(29, 50) if m % 12 == pc % 12), key=lambda m: abs(m - n_) + (4 if m > 46 else 0)); schief = 16 <= i < 24; a = f(g, nah)
        if schief: lauf_ = [(0, 1.6, a, 96), (2, .9, f(p[2], a), 82), (3, .9, a, 72)]                                # im schiefen Teil schleicht er nur
        else: b_ = f(p[1], a); c_ = f(p[2] if i % 2 else g, b_ + 3); e_ = f(nx, c_); lauf_ = [(0, .95, a, 98), (1, .95, b_, 84), (2, .95, c_, 90), (3, .95, e_ + (1 if c_ > e_ else -1), 84)]
        for k, l_, m, v in lauf_: note("bass", t + k, l_, m, v + r.randint(-3, 3)); bass.append(m)
        if not schief and i % 2 and r.random() < .7: note("bass", t + 2.5, .4, lauf_[2][2], 64)
        for k in range(4): note("besen", t + k, .5, 38, (48 if k % 2 == 0 else 76) - (14 if schief else 0)); note("besen", t + k, .2, 44 if k % 2 else 36, 62 if k % 2 else 56)
        for k in (1.5, 3.5): note("besen", t + k, .3, 38, 42)
        if i % 8 == 7: [note("besen", t + 2 + k, .25, 38, v) for k, v in ((0, 64), (.33, 54), (.66, 60), (1, 74), (1.33, 62), (1.66, 84))]
        q = lage(c, 55, 70, 3, (58, 62, 65))
        for k, v in ((1, 72), (2.5, 62)) if i % 2 == 0 else ((.5, 62), (3, 74)): [note("jazzgitarre", t + k + j * .012, .4, m, v) for j, m in enumerate(q)]
        if not schief and i % 4 in (1, 3): l = leiter(c, 70, 89); [note("vibrafon", t + 2 + k, 1.1, l[j], 78 + 3 * j) for k, j in ((0, 0), (.5, 1), (1, 2), (1.5, 3))]
        if schief: [note("vibrafon", t, 3.6, m + 12, 66) for m in q]
    singt("klarinette", HALB, 84, 0, 0); singt("klarinette", SCHLUSS, 84, 0, 32); singt("klarinette", SCHIEF, 96, -12, 64); singt("klarinette", SCHLUSS, 82, -12, 96); singt("klarinette", LIED, 88, -12, 128); singt("klarinette", SCHLUSS, 84, -12, 160)
    # Ebene 3: die Nachtkapelle. Gedaempfte Trompete, Saxofon; die Posaune gaehnt in jede Luecke
    singt("daempfer", HALB, 98, 0, 0); singt("altsax", SCHLUSS, 98, -12, 32); singt("daempfer", SCHLUSS, 90, 0, 32, 16); singt("altsax", SCHIEF, 90, -12, 64); singt("daempfer", SCHLUSS, 104, 0, 96); singt("altsax", SCHLUSS, 92, -12, 96)
    singt("geigen", LIED, 102, 0, 128); singt("geigen", LIED, 84, 12, 128, 16); singt("altsax", LIED, 92, -12, 128); singt("daempfer", SCHLUSS, 106, 0, 160); singt("geigen", SCHLUSS, 96, 12, 160); singt("altsax", SCHLUSS, 94, -12, 160)
    for o in (0, 32, 96, 160): note("posaunen", o + 5.5, 2.1, 57, 92, "f"); note("posaunen", o + 13.5, 2.1, 58, 92, "f"); [note("posaunen", o + 29.5, 2.2, m, 88, "f") for m in (53, 57, 62)]
    for i, (t, d, c) in enumerate(CH):
        schief = 16 <= i < 24; q = lage(c, 55, 70, 3, (58, 62, 65)); hoch_ = lage(c, 67, 82, 3, (70, 74, 77))
        if schief: [note("geigen", t, 3.9, m, 62 + i % 8 * 3) for m in hoch_]
        elif i % 4 == 1 or i % 8 == 7: [note("klavier", t + k, .35, m, 78) for k in (1.5, 2.5) for m in hoch_]
        if i >= 32 and not schief: [note("posaunen", t + k, .9 if k == 0 else .35, m, 78) for k in (0, 2.5) for m in q] if i % 8 not in (1, 3, 7) else 0
        if not schief:
            for k in (0, 1, 1.5, 2, 3, 3.5): note("schlagzeug", t + k, .8, 51, 78 if k % 1 == 0 else 56)
            for k in (1, 3): note("schlagzeug", t + k, .2, 37, 66)
            if i % 8 == 0: note("schlagzeug", t, 3, 49, 82)
    for o in (32, 96, 160): [note("glocken", o + a + j * .5, 1., m, 78) for a, ms in ((6, (84, 87, 90)), (30, (89, 93, 96))) for j, m in enumerate(ms)]
    [note("glocken", 128 + t, 1.4, m + 12, 72) for t, d, m in LIED if d >= 1.5]
    return ("klarinette", "altsax", "daempfer", "posaunen", "bass"), "traum", -15.
# Koenigin Daunela: ein Hofwalzer, aber sie stampft auf jede Eins und Zwei mit dem Fuss auf und will NICHT ins Bett; danach wird gequengelt
STAMPF = [(0,.8,79),(1,.8,79),(2,.45,74),(2.5,.45,78), (3,.8,79),(4,.8,79),(5,.45,74),(5.5,.45,78), (6,.45,79),(6.5,.45,81),(7,.9,82),(8,.9,86), (9,.45,84),(9.5,.45,82),(10,1.8,81),
          (12,.8,84),(13,.8,84),(14,.45,79),(14.5,.45,83), (15,.8,84),(16,.8,84),(17,.45,79),(17.5,.45,83), (18,.45,84),(18.5,.45,86),(19,.9,87),(20,.9,91), (21,.45,90),(21.5,.45,87),(22,1.8,86)]
QUENGEL = [(24,.95,91),(25,.95,90),(26,.95,89), (27,.95,88),(28,.95,87),(29,.95,86), (30,.95,87),(31,.95,86),(32,.95,84), (33,.95,82),(34,.95,81),(35,.95,79), (36,.45,84),(36.5,.45,82),(37,.45,79),(37.5,.45,75),(38,.9,72), (39,.45,78),(39.5,.45,81),(40,.45,84),(40.5,.45,87),(41,.9,90)]
def daunela():
    global CH
    AK.update({"Gm": (7, [7, 10, 2]), "Cm": (0, [0, 3, 7]), "Eb": (3, [3, 7, 10]), "Fm7": (5, [5, 8, 0, 3]), "Bb7": (10, [10, 2, 5, 8]), "G#m": (8, [8, 11, 3]), "C#m": (1, [1, 4, 8]), "D#7": (3, [3, 7, 10, 1]), "Eb7": (3, [3, 7, 10, 1]), "Ab": (8, [8, 0, 3]), "C#7": (1, [1, 5, 8, 11])}); r = random.Random(41)
    A_ = "Gm Gm Gm D7 Cm Cm Cm D7 Gm C7 Cm Gm Cm D7 Gm D7".split(); A2 = A_[:14] + ["Gm", "Gm"]; W_ = "Eb Eb Fm7 Bb7 Eb Ab Fm7 Bb7 Eb Eb Ab Fm7 D7 D7 D#7 D#7".split(); H_ = [{"Gm": "G#m", "D7": "D#7", "Cm": "C#m", "C7": "C#7"}[c] for c in A_[:14]] + ["G#m", "D7"]
    neu(184, 192, ["Gm"] * 48, sanft=False, hall=(1.5, 1.5), hin={"cembalo": (0, 6, "a", -4.5, -.28, .22, 0, 150), "geigen": (0, 48, "a", -1.5, -.14, .26, -50, 160), "celli": (0, 48, "a", -7., .22, .2, -75, 70), "horn": (0, 60, "a", -3., -.26, .3, -85, 90), "trompete": (0, 56, "a", 0., .12, .28, -4, 180), "posaunen": (0, 57, "a", -3., .32, .24, -38, 70), "blech": (0, 61, "a", -6., .20, .3, -70, 120), "spieldose": (0, 10, "a", -2., .1, .36, 0, 250), "celesta": (0, 8, "a", -8., -.3, .34, 0, 250), "trommel": (128, 48, "a", -5., -.06, .22, 0, 45), "taiko": (0, 116, "a", -3., 0, .26, 0, 35), "floete": (0, 72, "a", -7., .3, .28, -30, 300), "becken": (128, 48, "a", -10., 0, .3, 0, 150), "flaeche": (20, 48, "a", -9., .05, .4, -110, 130)})
    CH = [(i * 3, 3, c) for i, c in enumerate(A_ + A2 + W_ + H_)]
    ENDE = [(42,.8,79),(43,.8,79),(45,.8,86),(46,.8,86)]; ENDE2 = [(42,.45,79),(42.5,.45,82),(43,.45,86),(43.5,.45,91),(44,.9,94), (45,.8,91),(46,.8,91)]; G1 = STAMPF + QUENGEL + ENDE; G2 = STAMPF + QUENGEL + ENDE2
    for i, (t, d, c) in enumerate(CH):
        teil, k16 = divmod(i, 16); g = gt(c, 33); q = lage(c, 57, 72, 3, (62, 67, 70)); wiege = teil == 2; stur = k16 < 8 or k16 > 13; u = g + 7 if g < 40 else g - 5
        if wiege:
            if k16 < 12: note("celli", t, 2.7, g + 12, 62); [note("celesta", t + k, .5, m + 12, 58) for k in (1, 2) for m in q]
            continue
        note("tuba", t, .7, g, 108); note("tuba", t + 1, .6, g if stur else u, 100 if stur else 80); (note("tuba", t + 2, .5, u, 76) if not stur else 0)
        if stur: [note(sp, t + k, .4, n_, v) for k in (0, 1) for sp, n_, v in (("taiko", 48, 112), ("trommel", 36, 112), ("trommel", 38, 96))]; [note("blech", t + k, .35, m, 100) for k in (0, 1) for m in q]                 # STAMPF STAMPF
        else: note("trommel", t, .4, 36, 104); [note("trommel", t + k, .2, 38, 78) for k in (1, 2)]; [note("blech", t + k, .3, m, 78) for k in (1, 2) for m in q]
        for k in range(6): note("celli", t + k * .5, .3, g + 12, 88 if k in (0, 2) else 66)
        l = leiter(c, 74, 96); [note("cembalo", t + k * .5, .4, l[(0, 1, 2, 3, 2, 1)[k] % len(l)], 92 if k == 0 else 74) for k in range(6)]
        if k16 in (0, 8): note("becken", t, 3, 49, 108)
        if k16 in (7, 13): [note("trommel", t + 1 + k * .25, .2, 38, 64 + k * 7) for k in range(8)]
    for sp, v, tr in (("geigen", 106, 0), ("trompete", 98, 0), ("horn", 100, -12)): singt(sp, STAMPF, v, tr, 0)
    for sp, v, tr in (("geigen", 108, 0), ("klarinette", 96, -12), ("posaunen", 90, -24)): singt(sp, QUENGEL + ENDE, v, tr, 0)
    for sp, v, tr in (("geigen", 110, 0), ("trompete", 106, 0), ("horn", 106, -12), ("posaunen", 96, -24), ("floete", 90, 12)): singt(sp, STAMPF, v, tr, 48)
    for sp, v, tr in (("geigen", 110, 0), ("trompete", 96, -12), ("klarinette", 98, 0), ("posaunen", 96, -24)): singt(sp, QUENGEL + ENDE2, v, tr, 48)
    # Jemand dreht die Spieluhr auf: beinahe schlaeft sie ein
    W = [(0,1,70),(1,1.9,79),(3,.95,77),(4,.95,75),(5,.95,72), (6,1,72),(7,1.9,80),(9,.95,79),(10,.95,77),(11,.95,74), (12,1,74),(13,1.9,82),(15,.95,80),(16,.95,79),(17,.95,75), (18,.95,77),(19,.95,74),(20,.95,70), (21,2.8,74), (24,1,70),(25,1.9,79),(27,.95,77),(28,.95,75),(29,.95,72), (30,1,72),(31,1.9,80),(33,2.8,77)]
    singt("spieldose", W, 90, 12, 96); singt("geigen", [q_ for q_ in W if q_[0] >= 12], 62, 0, 96); liegend("flaeche", 55, 72, 56, 96, 132); note("posaunen", 101, 2.6, 58, 80, "f"); note("posaunen", 113, 2.6, 60, 76, "f"); note("posaunen", 125, 2.8, 58, 72, "f")
    for k in range(24): m = (74, 78, 81, 84)[k % 4] if k < 12 else (75, 79, 82, 85)[k % 4]; note("geigen", 132 + k * .5, .4, m + (12 if k >= 18 else 0), 62 + k * 2); note("celli", 132 + k * .5, .3, (50 if k < 12 else 51), 60 + k * 2); note("trommel", 132 + k * .5, .2, 38, 34 + k * 3)       # Moment. Sie ist NICHT muede!
    [note(sp, 138 + k, .4, m, 108) for k in (0, 1, 3, 4) for sp, ms in (("blech", (55, 58, 61)), ("posaunen", (51,)), ("taiko", (48,))) for m in ms]
    H = [(t, d, m + 1) for t, d, m in STAMPF + QUENGEL] + [(42,.45,80),(42.5,.45,83),(43,.45,87),(43.5,.45,92),(44,.9,95), (45,.45,90),(45.5,.45,87),(46,.45,84),(46.5,.45,81),(47,.9,78)]
    for sp, v, tr in (("geigen", 114, 0), ("trompete", 110, 0), ("horn", 108, -12), ("posaunen", 102, -24), ("floete", 94, 12), ("klarinette", 96, -12)): singt(sp, [q_ for q_ in H if q_[2] + tr <= 103], v, tr, 144)
    return ("horn", "trompete", "klarinette", "posaunen"), "daunela", -14.8
STEEL = [(0,.7,74),(.75,.7,78),(1.5,.5,81),(2,.45,83),(2.5,.9,81),(3.5,.5,78), (4,.7,79),(4.75,.7,83),(5.5,.5,86),(6,.45,88),(6.5,1.4,86), (8,.7,85),(8.75,.7,83),(9.5,.5,81),(10,.45,79),(10.5,.9,76),(11.5,.5,79), (12,1.4,78),(13.5,.5,81),(14,1.5,78),
         (16,.7,74),(16.75,.7,78),(17.5,.5,81),(18,.45,83),(18.5,.9,81),(19.5,.5,78), (20,.7,79),(20.75,.7,83),(21.5,.5,86),(22,.45,88),(22.5,.9,90),(23.5,.5,88), (24,.7,86),(24.75,.7,85),(25.5,.5,83),(26,.45,81),(26.5,.9,79),(27.5,.5,76), (28,2.4,74)]
SURF = [(0,1.4,71),(1.5,.45,73),(2,.9,74),(3,.9,78), (4,2.4,76),(6.5,.45,74),(7,.9,73), (8,1.4,71),(9.5,.45,69),(10,.9,71),(11,.9,74), (12,3.2,67), (16,1.4,64),(17.5,.45,66),(18,.9,67),(19,.9,71), (20,1.4,74),(21.5,.45,73),(22,.9,71),(23,.9,67), (24,1.4,69),(25.5,.45,71),(26,.9,73),(27,.9,76), (28,.7,79),(28.75,.7,76),(29.5,.5,73),(30,1.6,69)]
def surfschlag(t, k, wucht=1.):                                                # Schlagzeug wie am Strand: Snare auf 2, der Doppelschlag auf 2und, Ride
    for q, n_, v in ((0, 36, 100), (1.5, 36, 66), (2, 36, 92), (2.5, 36, 74), (1, 38, 96), (3, 38, 100), (3.5, 38, 58)): note("schlagzeug", t + q, .3, n_, int(v * wucht))
    for q in range(8): note("schlagzeug", t + q * .5, .2, 51 if k else 42, int((74 if q % 2 == 0 else 56) * wucht))
def aqua():
    """Aquarialand: Steeldrums und Surfgitarre. Ebene 1 schwebt (Steeldrums, Glas, Harfe), Ebene 2 schwimmt los (Bass, Trommeln, Ukulele), Ebene 3 kommt mit dem klaren Wasser (Surfgitarre, Orgel, Trompeten)"""
    AK.update({"Em7": (4, [4, 7, 11, 2]), "Gmaj": (7, [7, 11, 2, 6]), "A7s": (9, [9, 1, 4, 7]), "D6": (2, [2, 6, 9, 11])}); r = random.Random(71)
    A_ = "D6 Gmaj A7s D6 D6 Gmaj A7s D6".split(); B_ = "Bm A G G Em7 Em7 A7s A7s".split(); C_ = "D A Bm G D A G A".split()
    neu(126, 192, A_ + A_ + B_ + A_ + C_ + A_, sanft=False, hall=(1.9, 1.6), hin={"steel": (0, 114, "a", 0., .06, .34, 0, 180), "glas": (0, 92, "a", -14., -.2, .45, -60, 200), "harfe": (0, 46, "a", -8.5, .38, .36, 0, 90), "flaeche": (20, 48, "a", -12., .05, .42, -110, 130), "marimba": (0, 12, "a", -8., -.34, .24, 0, 120),
        "bass": (0, 33, "b", -2.5, 0, .05, -8, 38), "schlagzeug": (128, 0, "b", -3.5, 0, .14, 0, 45), "congas": (128, 0, "b", -5., .28, .18, 0, 110), "ukulele": (8, 24, "b", -6.5, .36, .16, 0, 180), "steel2": (0, 114, "b", -6., -.30, .28, 0, 180), "schellen": (128, 0, "b", -11., .42, .18, 0, 400),
        "surf": (0, 27, "c", -1.5, -.10, .46, 0, 130), "orgel": (0, 16, "c", -9., .26, .22, -10, 130), "trompete": (0, 56, "c", -5., .18, .30, -4, 180), "altsax": (0, 65, "c", -6., -.28, .24, -6, 140), "posaunen": (0, 57, "c", -8., .34, .24, -38, 80)})
    LIED = [(t, d, m) for t, d, m in MEL if t < 28] + [(28, 3.4, 73)]
    for o, v in ((0, 88), (32, 90), (96, 92), (160, 94)): singt("steel", STEEL, v, 0, o)
    singt("steel", LIED, 86, 12, 128); singt("steel", [(t, d, m + 12) for t, d, m in SURF if d > .8], 62, 0, 64)
    for o in (32, 96, 160): singt("steel2", [(t, d, block(m, akk(o + t), 1)[1]) for t, d, m in STEEL], 80, 0, o)
    for i, (t, d, c) in enumerate(CH):
        teil = i // 8; g = gt(c, 38); u = g + 7 if g < 44 else g - 5; q = lage(c, 62, 76, 3, (64, 69, 73)); l = leiter(c, 62, 90)
        if i % 2 == 1: [note("harfe", t + 2 + j * .25, 1.4, m, 58 + j * 3) for j, m in enumerate(l[:7])]
        if teil in (0, 2, 4): [note("glas", t + k, 1.8, l[(3, 5, 4, 6)[k // 2 + i % 2 * 2] % len(l)], 62) for k in (0, 2)]
        for k in range(8): note("marimba", t + k * .5, .4, l[(0, 2, 1, 3, 2, 1, 3, 2)[k]] - 12 if teil != 4 else l[(0, 1, 2, 3, 4, 3, 2, 1)[k]], (74 if k in (0, 3, 6) else 54) + r.randint(-4, 4))
        nx = gt(CH[(i + 1) % 48][2], 38); ueb = nx + (2 if nx < g else -2) if nx != g else u                                                                 # Calypso-Bass: 3 + 3 + 2
        for k, d_, m, v in ((0, 1.2, g, 100), (1.5, 1.2, u, 84), (3, .45, g + 12 if g < 41 else u, 90), (3.5, .45, ueb, 74)): note("bass", t + k, d_, m - 12 if m > 47 else m, v)
        if teil != 4 or i % 8 > 3: surfschlag(t, teil in (2, 5), .92 if teil in (0, 4) else 1.)
        if i % 8 == 0: note("schlagzeug", t, 3, 49, 88)
        if i % 8 == 7: [note("schlagzeug", t + 2 + k * .25, .2, n_, 74 + k * 5) for k, n_ in enumerate((38, 38, 50, 50, 47, 47, 43, 43))]
        for k, n_, v in ((0, 63, 78), (.5, 62, 46), (1, 62, 50), (1.5, 63, 82), (2, 64, 70), (2.5, 62, 48), (3, 63, 84), (3.5, 64, 74)): note("congas", t + k, .3, n_, v + r.randint(-4, 4))
        for k in range(8): note("schellen", t + k * .5, .2, 70, 70 if k % 2 else 48)
        for k, v in ((.5, 78), (1.5, 84), (2.5, 74), (3, 62), (3.5, 82)): [note("ukulele", t + k + j * .015, .28, m, v + r.randint(-4, 4)) for j, m in enumerate(q)]
        if teil in (1, 3, 5): [note("orgel", t + k, .22, m, 84) for k in (1, 3) for m in q]
        if teil == 2: [note("orgel", t, 3.9, m, 62) for m in q]
    liegend("flaeche", 54, 71, lambda t: 52 if t < 128 else 62)
    # Surfgitarre: im Mittelteil allein vorn, mit angeschlagenen Sechzehnteln auf den langen Toenen; sonst antwortet sie den Steeldrums
    for t, d, m in SURF:
        if d >= 1.4: [note("surf", 64 + t + k * .25, .23, m, (104 if k % 2 == 0 else 84)) for k in range(int(d * 4))]
        else: note("surf", 64 + t, d, m, 104, "s" if d >= .9 else "")
    for o in (32, 160):
        for t, d, m in ((6.5,.45,62),(7,.45,64),(7.5,.45,66), (14.5,.45,69),(15,.45,66),(15.5,.45,62), (22.5,.45,67),(23,.45,69),(23.5,.45,71), (29.5,.45,62),(30,.45,66),(30.5,.45,69),(31,.9,74)): note("surf", o + t, d, m, 100)
    for t, d, c in CH[32:40]: [note("surf", t + k * .5, .9, leiter(c, 54, 74)[(0, 2, 3, 2, 4, 3, 2, 1)[k]], 78) for k in range(8)]
    for o in (96, 160):
        for t, d in ((1.5, .4), (2.5, .9), (5.5, .4), (6.5, 1.2), (9.5, .4), (10.5, .9), (12, .7), (13.5, .4), (14, 1.2), (17.5, .4), (18.5, .9), (21.5, .4), (22.5, .9), (24, .5), (24.75, .5), (25.5, .9), (28, 1.8)): h = lage(akk(o + t), 62, 78, 3, (66, 69, 74)); note("trompete", o + t, d, h[2], 92); note("altsax", o + t, d, h[1], 86); note("posaunen", o + t, d, h[0] - 12, 84)
    for o in (128,): singt("altsax", [(t, d, m - 12) for t, d, m in LIED], 80, 0, o, 16)
    return ("surf", "altsax", "bass", "trompete"), "aqua", -15.2
TOCC = [(0,.45,74),(.5,.45,74),(1,.45,77),(1.5,.45,74),(2,.95,81),(3,.45,80),(3.5,.45,79), (4,.45,77),(4.5,.45,76),(5,.45,77),(5.5,.45,79),(6,1.8,74), (8,.45,79),(8.5,.45,79),(9,.45,82),(9.5,.45,79),(10,.95,86),(11,.45,85),(11.5,.45,84), (12,.45,82),(12.5,.45,81),(13,.45,79),(13.5,.45,77),(14,1.8,76),
        (16,.7,82),(16.75,.7,81),(17.5,.45,79),(18,1.8,77), (20,.7,84),(20.75,.7,82),(21.5,.45,81),(22,1.8,79), (24,.45,81),(24.5,.45,79),(25,.45,77),(25.5,.45,76),(26,.45,73),(26.5,.45,76),(27,.45,79),(27.5,.45,82), (28,1.4,81),(29.5,.45,79),(30,.45,77),(30.5,.45,76),(31,.9,73)]
def oktavia():
    """Oktavias Orgel: eine Toccata, die an den Strand will. 120 Schlaege, damit alles im Saal darauf passt. Dm, 32 Takte"""
    AK.update({"Dm": (2, [2, 5, 9]), "Gm": (7, [7, 10, 2]), "Bb": (10, [10, 2, 5]), "Cj": (0, [0, 4, 7]), "A7": (9, [1, 4, 7, 9]), "Eb": (3, [3, 7, 10]), "Fj": (5, [5, 9, 0])}); r = random.Random(81)
    A_ = "Dm Dm Gm A7 Bb Cj A7 A7".split(); B_ = "Dm Eb Dm Eb Gm Gm A7 A7".split(); C_ = "Bb Fj Gm Dm Bb Cj A7 A7".split()
    neu(120, 128, A_ + B_ + C_ + A_, sanft=False, hall=(2.3, 1.8), hin={"orgel": (0, 19, "a", 0., 0., .30, -25, 90), "orgel2": (0, 19, "a", -5.5, -.25, .32, -25, 120), "pedal": (0, 19, "a", -5., 0., .20, -25, 38), "rock": (0, 18, "a", -7., .30, .16, -6, 140), "surf": (0, 27, "a", -2.5, -.22, .44, 0, 130), "surf2": (0, 28, "a", -7., .36, .24, 0, 110),
        "bass": (0, 34, "a", -4., 0, .05, -8, 38), "schlagzeug": (128, 16, "a", -3., 0, .16, 0, 45), "taiko": (0, 116, "a", -6., .2, .28, 0, 40), "steel": (0, 114, "a", -3., .22, .32, 0, 180), "posaunen": (0, 57, "a", -7., .32, .26, -38, 70), "trompete": (0, 56, "a", -6., .16, .28, -4, 180), "becken": (128, 48, "a", -10., 0, .3, 0, 150)})
    for o, v in ((0, 104), (96, 110)):
        singt("orgel", TOCC, v, 0, o); singt("orgel2", TOCC, v - 8, -12, o); singt("rock", [(t, d, block(m, akk(o + t), 1)[1]) for t, d, m in TOCC if d > .6], 84, 0, o)
    singt("trompete", [q for q in TOCC if q[1] > .6], 96, 0, 96); singt("posaunen", TOCC, 88, -24, 96)
    for i, (t, d, c) in enumerate(CH):
        teil = i // 8; g = gt(c, 33); q = lage(c, 57, 72, 3, (62, 65, 69)); l = leiter(c, 50, 88)
        note("pedal", t, 3.8 if teil != 2 else 3.4, g, 84)
        for k in range(8): note("bass", t + k * .5, .42, g + (12 if k in (3, 6) else (7 if k == 7 else 0)), 102 if k % 2 == 0 else 80)
        if teil == 2: [note("schlagzeug", t + k, .3, n_, v) for k, n_, v in ((0, 36, 100), (2, 36, 88), (2.5, 36, 70), (1, 37, 78), (3, 37, 84))]; [note("schlagzeug", t + k * .5, .2, 42, 70 if k % 2 == 0 else 50) for k in range(8)]
        else: surfschlag(t, teil == 1, 1.05)
        if i % 4 == 0: note("becken", t, 3, 49, 100); note("taiko", t, 1, 45, 104)
        if i % 8 == 7: [note("taiko", t + 2 + k * .25, .3, 48 - k // 2, 76 + k * 5) for k in range(8)]; [note("schlagzeug", t + 2 + k * .25, .2, n_, 80 + k * 5) for k, n_ in enumerate((38, 38, 38, 50, 50, 47, 43, 43))]
        if teil in (0, 3): [note("surf2", t + k, .3, m, 92) for k in (1, 2.5, 3) for m in q]
        if teil == 1:                                                        # Surfgitarre reitet, die Orgel wirft Akkorde ein
            T = [(0, 62), (1, 65), (2, 69), (3, 68)] if c == "Dm" else ([(0, 63), (1, 67), (2, 70), (3, 67)] if c == "Eb" else ([(0, 67), (1, 70), (2, 74), (3, 70)] if c == "Gm" else ([(0, 69), (1, 73), (2, 76), (3, 79)] if i % 2 == 0 else [(0, 81), (1, 79), (2, 76), (3, 73)])))
            for k, m in T: [note("surf", t + k + j * .25, .23, m, 108 if j == 0 else 84 + 6 * (j % 2 == 0)) for j in range(4)]
            [note("orgel", t + k, .4, m + 12, 100) for k in (1.5, 3.5) for m in q]; [note("steel", t + k * .5, .45, leiter(c, 74, 96)[(0, 2, 1, 3, 2, 4, 3, 1)[k]], 78) for k in range(8)] if i % 2 else 0
        if teil == 2: [note("orgel", t, 3.7, m + 12, 78) for m in q]; [note("orgel2", t + k * .25, .24, l[(3, 4, 5, 6, 7, 6, 5, 4)[k % 8] % len(l)] + 12, 76) for k in range(16)]
    # Mittelteil: die Steeldrums spielen Miras Lied in Moll, als haetten die Kinder geuebt
    singt("steel", [(t, d, {78: 77, 73: 72, 83: 82, 71: 70}.get(m, m)) for t, d, m in [(0,1.5,74),(1.5,.5,76),(2,2,77),(4,1.5,76),(5.5,.5,74),(6,2,72),(8,1,74),(9,1,79),(10,1.5,82),(11.5,.5,81),(12,3,81),(16,1.5,82),(17.5,.5,81),(18,2,77),(20,1,76),(21,1,79),(22,2,84),(24,1,81),(25,1,79),(26,1,76),(27,1,73),(28,3,76)]], 100, 12, 64)
    for k in range(16): note("orgel", 92 + k * .25, .24, (57, 61, 64, 67, 69, 73, 76, 79)[k % 8] + (12 if k > 7 else 0), 92 + k)
    return ("surf", "trompete", "posaunen", "bass"), "oktavia", -14.6
def meister():
    """Begleitung fuer Oktavias Meisterstueck: ein Takt Vorzaehler, sechzehn Takte Leuchte mir heim, ein Schlusstakt. Die Melodie fehlt, die spielt man selbst"""
    r = random.Random(91); neu(108, 76, ["D"] + PROG + ["D", "D"], hall=(2.2, 1.7), hin={"orgel": (0, 19, "a", -6., 0, .34, -25, 110), "pedal": (0, 19, "a", -7., 0, .22, -25, 38), "steel": (0, 114, "a", -6., .34, .34, 0, 180), "surf": (0, 27, "a", -7., -.34, .36, 0, 130), "schlag": (128, 0, "a", -4., 0, .2, 0, 120)})
    for k in range(4): note("schlag", k, .2, 76, 104 if k == 0 else 84)
    for i, (t, d, c) in enumerate(CH):
        if i == 0: continue
        g = gt(c, 33); note("pedal", t, 3.9, g, 78); note("bass", t, 1.4, g, 92); note("bass", t + 1.5, .5, g, 70); note("bass", t + 2, 1.4, g + 7 if g < 41 else g - 5, 84); ende = i >= 17
        if ende: continue
        q = leiter(c, 62, 90); z_ = i >= 9
        for k in range(8): note("steel", t + k * .5, .5, q[(0, 2, 1, 3, 2, 3, 1, 2)[k]], 66 + 8 * (k in (0, 3, 6)) + r.randint(-3, 3))
        for k in (.5, 1.5, 2.5, 3.5): [note("surf", t + k, .25, m, 70) for m in lage(c, 57, 71, 3, (61, 64, 69))]
        for k, n_, v in ((0, 36, 88), (2, 36, 80), (1, 38, 74), (3, 38, 80)) if i >= 5 else ((0, 36, 76), (2, 37, 62)): note("besen", t + k, .3, n_, v)
        for k in range(8): note("besen", t + k * .5, .2, 42, (58 if k % 2 == 0 else 44) + (8 if z_ else 0))
        if i in (4, 8, 12, 16): [note("besen", t + 3 + k * .25, .2, n_, 70 + k * 6) for k, n_ in enumerate((38, 50, 47, 43))]
    liegend("orgel", 55, 71, lambda t: 62 if t < 36 else 74, 4, 72); liegend("geigen", 60, 76, 66, 36, 72); [note(sp, 68, 5, m, v) for sp, v in (("orgel", 88), ("geigen", 84)) for m in (62, 66, 69, 74, 78)]
    return ("geigen", "bass"), "meister", -16.
def konzert():
    """Das Konzert, wenn die Pumpen wieder laufen: Steeldrums, Surfgitarre und Oktavias Orgel zusammen, einmal durch Miras Lied und dann der Strand. 126 Schlaege, zweiunddreissig Takte"""
    AK.update({"D6": (2, [2, 6, 9, 11]), "Gmaj": (7, [7, 11, 2, 6]), "A7s": (9, [9, 1, 4, 7])}); r = random.Random(95); A_ = "D6 Gmaj A7s D6 D6 Gmaj A7s D6".split()
    neu(126, 128, "D A Bm G D A G A".split() + "Bm F#m G D Em Bm G A".split() + A_ + A_, sanft=False, hall=(2.2, 1.8), hin={"steel": (0, 114, "a", 0., .10, .32, 0, 180), "steel2": (0, 114, "a", -6., -.3, .3, 0, 180), "orgel": (0, 19, "a", -4., 0, .30, -25, 100), "surf": (0, 27, "a", -3., -.2, .44, 0, 130), "bass": (0, 33, "a", -3.5, 0, .05, -8, 38), "schlagzeug": (128, 0, "a", -4., 0, .16, 0, 45), "congas": (128, 0, "a", -6.5, .3, .18, 0, 110), "ukulele": (8, 24, "a", -8., .38, .16, 0, 180), "trompete": (0, 56, "a", -3., .18, .28, -4, 180), "posaunen": (0, 57, "a", -7., .32, .24, -38, 80), "becken": (128, 48, "a", -11., 0, .3, 0, 150)})
    singt("steel", MEL, 92, 12); singt("geigen", MEL, 96, 0, 0, 32); singt("trompete", MEL, 96, 0, 0, 32); singt("steel", STEEL, 98, 0, 64); singt("steel", STEEL, 100, 0, 96); singt("trompete", STEEL, 92, 0, 96)
    singt("steel2", [(t, d, block(m, akk(64 + t), 1)[1]) for t, d, m in STEEL], 84, 0, 64); singt("steel2", [(t, d, block(m, akk(96 + t), 1)[1]) for t, d, m in STEEL], 84, 0, 96); liegend("orgel", 55, 72, 78); liegend("posaunen", 48, 62, 78, 32)
    for i, (t, d, c) in enumerate(CH):
        g = gt(c, 38); u = g + 7 if g < 44 else g - 5; q = lage(c, 62, 76, 3, (64, 69, 73))
        for k, d_, m, v in ((0, 1.2, g, 100), (1.5, 1.2, u, 84), (3, .45, g, 90), (3.5, .45, u, 74)): note("bass", t + k, d_, m - 12 if m > 47 else m, v)
        if i >= 4: surfschlag(t, i % 16 > 7, 1.)
        if i % 8 == 0: note("becken", t, 3, 49, 104)
        if i % 8 == 7: [note("schlagzeug", t + 2 + k * .25, .2, n_, 78 + k * 5) for k, n_ in enumerate((38, 38, 50, 50, 47, 47, 43, 43))]
        for k, n_, v in ((0, 63, 78), (1, 62, 50), (1.5, 63, 82), (2, 64, 70), (3, 63, 84), (3.5, 64, 74)): note("congas", t + k, .3, n_, v + r.randint(-4, 4))
        for k, v in ((.5, 78), (1.5, 84), (2.5, 74), (3.5, 82)): [note("ukulele", t + k + j * .015, .28, m, v) for j, m in enumerate(q)]
        [note("surf", t + k * .25, .23, leiter(c, 57, 76)[(0, 0, 1, 1, 2, 2, 1, 1)[k % 8]], 92 if k % 2 == 0 else 74) for k in range(16)] if i >= 24 else [note("surf", t + k, .4, m, 84) for k in (1, 2.5, 3) for m in q]
    return ("surf", "trompete", "bass", "geigen"), "konzert", -14.8
def lichtinsel():
    """Der Strahl steigt auf und weckt die Insel: erst nur Glas und Harfe, dann das volle Orchester mit Miras Lied, danach bleibt eine einzelne Celesta uebrig. 69 Schlaege, zwanzig Takte"""
    AK.update({"Dadd": (2, [2, 4, 6, 9]), "Gmaj": (7, [7, 11, 2, 6]), "Gm6": (7, [7, 10, 2, 4])}); st = lambda t: 50 + min(t, 8) * 2 if t < 8 else 92 if t < 40 else 58; r = random.Random(4)
    neu(69, 80, ["Dadd", "Gmaj"] + PROG[:8] + "D Gmaj Bm Gm6 D Gmaj Em A Dadd Dadd".split(), hall=(3.2, 2.4), hin={"glas": (0, 92, "a", -9., -.1, .46, -60, 200), "geigen": (20, 48, "a", 0., -.15, .40, -50, 180), "horn": (0, 60, "a", -1.5, -.28, .40, -85, 90), "celesta": (0, 8, "a", -1., -.12, .44, 0, 250), "floete": (0, 73, "a", -2., .14, .36, -40, 220), "flaeche": (0, 49, "a", -7., .05, .42, -140, 130), "harfe": (0, 46, "a", -5., .30, .38, 0, 80), "celli": (0, 48, "a", -6., .25, .34, -75, 60)})
    liegend("glas", 62, 81, 74, 0, 8); liegend("glas", 62, 81, 52, 40); liegend("flaeche", 55, 74, st); [note("celesta", t, 2.5, m, v) for t, m, v in ((0, 81, 72), (1.5, 86, 66), (3, 88, 70), (4, 90, 72), (5, 93, 68), (6, 95, 74), (7, 98, 78))]
    # die Lampen gehen an: Harfe hinauf, Becken, Hoerner und Geigen
    for k in range(16): note("harfe", 6 + k / 8, 2.5, (62, 64, 66, 69, 71, 74, 76, 78, 81, 83, 86, 88, 90, 93, 95, 98)[k], 64 + k * 3)
    for k in range(12): note("becken", 7 + k / 12, .2, 51, 30 + k * 6); note("pauke", 7 + k / 12, .12, 45, 44 + k * 5)
    note("becken", 8, 5, 49, 104); note("becken", 24, 5, 49, 88); M32 = [q for q in MEL if q[0] < 32]
    singt("horn", M32, 96, -12, 8); singt("geigen", M32, 100, 12, 8); singt("trompete", [q for q in M32 if q[0] >= 16], 84, 0, 8); singt("floete", [q for q in M32 if q[0] >= 16], 90, 12, 8); singt("glocken", [q for q in M32 if q[1] >= 1], 70, 24, 8)
    zerlegt("harfe", 50, 86, (0, 2, 4, 6, 8, 6, 4, 2), lambda t: 82, lang=3, von=8, bis=40)
    for t, d, c in CH:
        g = gt(c, 38); note("celli", t, 3.95, g + (12 if g < 43 else 0), st(t))
        if 8 <= t < 40: note("tiefbass", t, 3.95, g - 12 if g > 42 else g, 92); note("tuba", t, 3.8, g, 80); note("pauke", t, 1.5, g, 92); note("pauke", t + 3, .8, g, 70)
    # danach ganz leise und einsam weiter; jede zweite Zeile bleibt unvollstaendig, wie die Lampen da oben
    singt("celesta", [q for q in M32 if q[0] < 14], 76, 12, 40); singt("celesta", [q for q in M32 if 16 <= q[0] < 27], 68, 12, 40); singt("floete", [q for q in M32 if q[0] < 6], 66, 0, 64); zerlegt("harfe", 55, 76, (0, 2, 4, 5), 54, lang=4, von=40, bis=72, schritt=1)
    return ("horn", "celli"), "lichtinsel", -15.6
def rakete():
    """Start: erst stampft es nur, dann reisst Miras Lied den ganzen Turm in die Hoehe. 140 Schlaege, zwanzig Takte"""
    AK.update({"Dsus": (2, [2, 7, 9]), "C/D": (2, [0, 4, 7]), "Gm/D": (2, [7, 10, 2])}); r = random.Random(12)
    neu(140, 80, "D C/D Gm/D Dsus".split() + PROG, sanft=False, hall=(2.0, 1.6), hin={"geigen": (20, 48, "a", -1., -.18, .30, -50, 180), "stakkato": (0, 48, "a", -3., .22, .22, -60, 120), "trompete": (0, 56, "a", 0., .12, .30, -4, 180), "horn": (0, 60, "a", -1., -.26, .36, -85, 90), "posaunen": (0, 57, "a", -3., .30, .26, -38, 70), "glocken": (0, 9, "a", -9., -.30, .34, 0, 500), "tuba": (0, 58, "a", -7., .05, .2, -45, 42), "bass": (0, 32, "a", -6., 0, .06, -12, 42), "taiko": (0, 116, "a", -8., .0, .28, 0, 42), "pauke": (0, 47, "a", -8., .0, .34, 0, 45), "trommel": (128, 48, "a", -4., -.06, .2, 0, 50), "schlagzeug": (128, 0, "a", -6., 0, .12, 0, 40)})
    for i, (t, d, c) in enumerate(CH):
        vor = i < 4; g = 38 if vor else gt(c, 36); q = leiter(c, 57, 76); st = 70 + i * 9 if vor else 98
        for k in range(8): note("stakkato", t + k * .5, .24, g + (12 if k % 4 in (0, 3) else 0) + 12, st + (10 if k % 4 == 0 else 0)); note("bass", t + k * .5, .4, g if k % 4 != 3 else g + 12 if g < 42 else g, st - 4)
        for k in range(16 if vor else 8): note("trommel", t + k * (.25 if vor else .5), .1, 38, int(34 + i * 12 + k * 1.2 if vor else (92 if k % 4 == 2 else 62)) + r.randint(-4, 4))
        note("tuba", t, 1.4, g - 12 if g > 42 else g, st); note("tuba", t + 2, 1.2, g - 12 if g > 42 else g, st - 10)
        for k in (0, 2) if vor else (0, 1.5, 2, 3): note("taiko", t + k, .5, 48 if k % 2 == 0 else 43, st + 6)
        note("pauke", t, .9, g, st)
        if vor: [note("horn", t, 3.9, m, 58 + i * 14) for m in lage(c, 52, 69, 3, (57, 62, 66))]; [note("geigen", t + k * .25, .22, m, 52 + i * 12 + k) for k in range(16) for m in (74 + (k % 2) * (2 if i < 3 else 4),)]
        else: [note("glocken", t + k * .5, .8, q[(0, 2, 4, 2, 5, 4, 2, 4)[k] % len(q)] + 24, 62) for k in range(8)]; [note("posaunen", t + k, .5, m, 92) for k in (0, 1.5, 3) for m in lage(c, 48, 64, 3, (50, 57, 62))]; [note("schlagzeug", t + k * .5, .1, 42, 66 if k % 2 else 82) for k in range(8)]; note("schlagzeug", t, .2, 36, 104); note("schlagzeug", t + 2, .2, 36, 92); note("schlagzeug", t + 1, .2, 38, 96); note("schlagzeug", t + 3, .2, 38, 100)
        if i in (4, 8, 12, 16): note("becken", t, 5, 49, 108)
    for k in range(16): note("geigen", 14 + k / 8, .2, 62 + k * 2 if k < 12 else 86 + (k - 12), 70 + k * 3)
    singt("trompete", MEL, 104, 0, 16); singt("horn", MEL, 104, -12, 16); singt("geigen", MEL, 100, 12, 16); singt("xylofon", [q for q in MEL if q[0] >= 32], 80, 24, 16)
    return ("trompete", "horn", "tuba"), "rakete", -13.8
LEISER = ("suess", "world", "zirkus", "cyber", "traum", "aqua")                 # mehrere Ebenen
def spiele(fn):
    einzeln, name, pegel = fn(); [nachstimmen(q) for q in einzeln if q in SPUR]; st = spuren(); m = mische(st); m = {k: v for k, v in m.items() if np.ndim(v)}
    g = 10 ** ((pegel - laut(sum(m.values()))) / 20); ln = BEATS * 60 / BPM                              # beide Ebenen gleich verstaerkt, damit das Verhaeltnis stimmt
    for k in m: x = .62 * np.tanh(m[k] * g / .62); save(f"mus_{name}_{k}" if name in LEISER else f"mus_{name}", x, np.abs(x).max(), 4, ln)
    return st
if __name__ == "__main__":
    was = [q for q in sys.argv[1:] if "=" not in q] or ["insel", "suess", "kampf", "titel", "erinnerung", "finale", "zirkus", "kasimir", "cyber", "kopirr", "spiel_", "tusch", "traum", "daunela", "aqua", "oktavia", "meister", "konzert", "lichtinsel", "rakete"]; ab = [q[7:] for q in sys.argv if q.startswith("spuren=")]
    if len(was) > 1: sys.exit(max(p.wait() for p in [subprocess.Popen([sys.executable, __file__, q]) for q in was]))     # jedes Stueck fuer sich, nebeneinander
    st = spiele(globals()[was[0]])
    if ab: np.savez(ab[0], **{k: v.astype(np.float32) for k, v in st.items()})
