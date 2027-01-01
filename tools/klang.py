"""Geraeusche aus echten Aufnahmen (alle CC0, siehe tools/aufnahmen/QUELLEN.txt) und gesampelten Instrumenten.
Aufruf: python3 tools/klang.py [name ...]     AUFN=<Ordner> holt fehlende Rohaufnahmen von dort nach tools/aufnahmen.
Jede Fassung wird so laut wie ihre Vorgaengerin (LAUT), damit die Mischung im Spiel stehen bleibt."""
import os, sys, json, glob, subprocess, tempfile, numpy as np
from multiprocessing import Pool
from scipy.signal import butter, sosfilt, fftconvolve
SR = 44100
HIER = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HIER, "..", "assets", "audio"); ROH = os.path.join(HIER, "aufnahmen"); LAUT = json.load(open(os.path.join(HIER, "aufnahmen", "laut.json"))) if os.path.exists(os.path.join(HIER, "aufnahmen", "laut.json")) else {}
SF = os.environ.get("SF2", "/usr/share/sounds/sf2/MuseScore_General_Full.sf2")
PACK = {"imp": "kenney_impactsounds/Audio", "rpg": "kenney_rpgaudio/Audio", "karte": "kenney_casinoaudio/Audio", "a": "100-CC0-SFX", "b": "100-cc0-sfx-2", "holz": "100-CC0-wood-metal-SFX", "tier": "80-CC0-creature-SFX", "tier2": "80-CC0-creature-sfx-2", "r": "80-CC0-RPG-SFX", "bruch": "75-cc0-breaking-falling-hit-sfx",
        "nass": "40-cc0-water-splash-slime-sfx", "floete": "bb - Slide Whistle (Aug 2021)", "swish": "Micro Pack - Organic Wooshes", "loop": "30-cc0-sfx-loops", "mech": "bb - Smol Mechanisms (May 2021)", "kiste": "bb - Toolbox Rummaging (Sept 2021)", "flasche": "bb - Bottle Plops (Apr 2021)", "pille": "bb - Pill Bottles (Jun 2021)",
        "dose": "Micro Pack - Small Can", "stuhl": "Micro Pack - Chairmat", "laden": "BB_Retail Therapy Sample Pack", "strom": "Micro Pack - NazdyNate - Electromagnetic Sounds", "melone": "Micro Pack - CaptSubtle - Melon", "klatsch": "BB_2HTC Samples Vol 4*/Drums", "knall": "../sound-cc0", "orch": "VSCO", "m": "Meta"}
rng = np.random.default_rng(9)
def T(d): return np.arange(int(d * SR)) / SR
def filt(x, f, kind="low", o=2): return sosfilt(butter(o, f, kind, fs=SR, output="sos"), x, axis=0)
def mix(*xs):
    n = max(len(x) for x in xs); o = np.zeros(n)
    for x in xs: o[:len(x)] += x
    return o
def dly(x, s): return np.concatenate([np.zeros(int(s * SR)), x])
def _lies(f): return np.frombuffer(subprocess.run(["ffmpeg", "-loglevel", "error", "-i", f, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout, np.float32).astype(float)
_da = {}
def roh(p, n):
    k = p + "/" + n
    if k in _da: return _da[k]
    f = os.path.join(ROH, p + "__" + n.replace(" ", "_").replace("#", "s") + ".ogg")
    if not os.path.exists(f):
        w = os.environ["AUFN"]; q = glob.glob(w + "/vsco/**/" + glob.escape(n) + ".wav", recursive=True) if p == "orch" else glob.glob(w + "/meta/corpora/oculus-audio-pack/ogg/" + n + ".ogg") if p == "m" else [x for x in glob.glob(w + "/frei/sounds/lavender-cc0-sounds/" + PACK[p] + "/*") if os.path.splitext(os.path.basename(x))[0] == n or (p == "klatsch" and n in x)]
        assert q, k; g = ["-t", "6"] if p in ("strom", "loop", "stuhl", "orch", "m") else []; subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", q[0], *g, "-ac", "1", "-ar", str(SR), "-c:a", "libvorbis", "-q:a", "6", f], check=True)
    x = _lies(f); x = filt(x, 25, "high", 1) if len(x) > 50 else x; _da[k] = x / max(np.abs(x).max(), 1e-9); return _da[k]
def einsaetze(x, th=.22):
    """Wo in der Aufnahme wieder etwas anschlaegt (Sekunden)"""
    h = 220; e = np.array([np.abs(x[i:i + h]).max() for i in range(0, len(x), h)]); o = []; letzt = -99
    for i in range(len(e)):
        v = e[max(0, i - 6):i].min() if i else 0
        if e[i] > th and e[i] > 2.3 * (v + .015) and i - letzt > 9: o.append(max(0, i * h - 90)); letzt = i
    return o or [0]
def dreh(x, r):
    """andere Tonhoehe durch schnelleres Abspielen; r Zahl oder (von, bis)"""
    if np.isscalar(r): pos = np.arange(0, len(x) - 1, r)
    else: n = int(len(x) / ((r[0] + r[1]) / 2)); pos = np.cumsum(np.linspace(r[0], r[1], n)); pos = pos[pos < len(x) - 1]
    if np.max(r) > 1.15: x = filt(x, min(SR / 2.1 / np.max(r), 20000), o=4)
    return np.interp(pos, np.arange(len(x)), x)
def q(p, n, d=None, r=1., g=1., t=0., ab=0, e=None, lo=None, hi=None, an=.0006, aus=.25):
    """Ausschnitt einer Aufnahme: ab = Sekunde oder e = Nummer des Anschlags, d Laenge, r Tempo, g Pegel, t Beginn, lo/hi Klangfarbe, aus = Anteil Ausblenden"""
    x = roh(p, n)
    if e is not None: o = einsaetze(x); i = o[min(e, len(o) - 1)]
    elif ab: i = int(ab * SR)
    else: w = np.where(np.abs(x) > .04)[0]; i = max(0, w[0] - 60)
    x = x[i:] if d is None else x[i:i + int(d * SR)]; x = x / max(np.abs(x).max(), 1e-9); x = dreh(x, r)
    if lo: x = filt(x, lo, "high")
    if hi: x = filt(x, hi)
    k = max(8, int(an * SR)); k = min(k, len(x) // 2); x[:k] *= np.linspace(0, 1, k); k = max(16, int(aus * len(x))); x[-k:] *= np.cos(np.linspace(0, np.pi / 2, k)) ** 1.5
    return dly(x / max(np.abs(x).max(), 1e-9) * g, t)
def spiel(prog, noten, g=1., bank=0, aus=1.2, bieg=None):
    """Noten (t, Dauer, MIDI, Anschlag) auf einem gesampelten Instrument; bieg = [(t, Halbtoene)]"""
    import mido; from scipy.io import wavfile
    tr = mido.MidiTrack(); mf = mido.MidiFile(ticks_per_beat=960); mf.tracks.append(tr); ch = 9 if bank == 128 else 0; ev = [(0, 0, mido.Message("program_change", channel=ch, program=prog))] + [(0, 0, mido.Message("control_change", channel=ch, control=c, value=v)) for c, v in ((101, 0), (100, 0), (6, 12), (91, 0), (93, 0), (7, 110))]
    for t, d, m, v in noten: ev += [(t + .1, 2, mido.Message("note_on", channel=ch, note=m, velocity=v)), (t + .1 + d, 1, mido.Message("note_off", channel=ch, note=m))]
    for t, h in bieg or []: ev.append((t + .1, 1, mido.Message("pitchwheel", channel=ch, pitch=int(np.clip(h / 12 * 8191, -8191, 8191)))))
    ev.sort(key=lambda z: (z[0], z[1])); jetzt = 0
    for t, _, m in ev: k = round(t * 1920); m.time = k - jetzt; jetzt = k; tr.append(m)
    tr.append(mido.Message("control_change", channel=ch, control=91, value=0, time=int(aus * 1920)))
    with tempfile.TemporaryDirectory() as D: mf.save(D + "/x.mid"); subprocess.run(["fluidsynth", "-ni", "-q", "-R", "0", "-C", "0", "-g", "0.6", "-r", str(SR), "-O", "float", "-T", "wav", "-F", D + "/x.wav", SF, D + "/x.mid"], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); _, x = wavfile.read(D + "/x.wav")
    x = x.astype(float).mean(1)[int(.1 * SR):]; L = int((max(t + d for t, d, _, _ in noten) + aus) * SR); x = x[:L]; k = min(len(x), int(.3 * aus * SR)); x[-k:] *= np.linspace(1, 0, k); return x / max(np.abs(x).max(), 1e-9) * g
def raum(x, sec=.7, wet=.12, dark=4500, seed=3):
    """kleiner Raum: fruehe Reflexionen und weicher Nachhall, stereo"""
    r = np.random.default_rng(seed); t = T(sec); ir = r.standard_normal((len(t), 2)) * np.exp(-t * 6.9 / sec)[:, None]; ir = filt(filt(ir, dark), 220, "high", 1)
    for d, g in ((.007, .9), (.013, .7), (.019, .5), (.029, .35)): i = int(d * SR); ir[i, 0] += g * 8; ir[int(i * 1.17), 1] += g * 8
    ir /= np.sqrt((ir ** 2).sum(0)); st = np.stack([x, x], 1) if x.ndim == 1 else x; w = np.stack([fftconvolve(st[:, c], ir[:, c]) for c in (0, 1)], 1); w[:len(st)] += st / wet; return w * wet
def pegel(x):
    """lauteste 60 ms, grob gehoerbewertet (dB)"""
    x = x if x.ndim == 1 else x.mean(1); y = filt(x, 120, "high"); y = y + .6 * filt(y, 1600, "high", 1); w = int(.06 * SR); y = np.pad(y, (0, w)); p = np.convolve(y ** 2, np.ones(w) / w, "valid")[::200]; return 10 * np.log10(p.max() + 1e-12)
def save(name, x, schleife=0, qual=5, dazu=0., wie=None):
    if schleife: n = int(schleife * SR); k = len(x) - n; assert k > 0, name; f = np.linspace(0, 1, k); f = f if x.ndim == 1 else f[:, None]; y = x[:n].copy(); y[:k] = y[:k] * np.sqrt(f) + x[n:n + k] * np.sqrt(1 - f); x = y
    ziel = LAUT.get(wie or name.rstrip("23456789").rstrip("_"), LAUT.get(name, -18.)) + dazu; x = x * 10 ** ((ziel - pegel(x)) / 20); s = np.abs(x).max()
    if s > .8: x = np.where(np.abs(x) > .6, np.sign(x) * (.6 + .36 * np.tanh((np.abs(x) - .6) / .36)), x)      # Spitzen weich abfangen statt leiser machen
    if not schleife:
        leise = np.where((np.abs(x) if x.ndim == 1 else np.abs(x).max(1)) > 6e-4)[0]; x = x[:leise[-1] + 1]; k = min(600, len(x) // 4); f = np.linspace(1, 0, k); x[-k:] *= f if x.ndim == 1 else f[:, None]
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", str(1 if x.ndim == 1 else 2), "-i", "-", "-c:a", "libvorbis", "-q:a", str(qual), os.path.join(OUT, name + ".ogg")], input=(np.clip(x, -1, 1) * 32767).astype("<i2").tobytes(), check=True)
def reihe(name, f, n=3, **k):
    """n Fassungen desselben Geraeuschs, das Spiel wechselt zwischen ihnen"""
    for i in range(n): save(name + ("" if i == 0 else f"_{i + 1}"), f(i), **k)
BOING = "TOONBoing_BounceCartoony_OS_0"
GLOCK, CEL, DOSE_, VIB, HARFE, PIZZ, STREICH, TROMP, POS, DAEMPF, OBOE, PICC, BLOCK, PAN = 9, 8, 10, 11, 46, 45, 49, 56, 57, 59, 68, 72, 74, 75

# ---------------------------------------------------------------- Nilo
def schritte():
    for i in range(3):
        save(f"step_grass{i}", mix(q("imp", f"footstep_grass_00{i}", r=1.12), q("rpg", f"cloth{i + 1}", .12, 1.3, .18)))
        save(f"step_stone{i}", mix(q("imp", f"footstep_concrete_00{i}", r=1.18), q("imp", f"impactMetal_light_00{i}", .08, 1.2, .10)))
        save(f"step_wood{i}", mix(q("imp", f"footstep_wood_00{i}", r=1.15), q("imp", f"impactWood_light_00{i}", .10, 1.0, .25)))
        save(f"step_sand{i}", mix(q("imp", f"footstep_snow_00{i}", r=1.25, lo=300), q("imp", f"footstep_carpet_00{[0, 1, 3][i]}", r=1.1, g=.5)))
        save(f"step_stoff{i}", mix(q("imp", f"footstep_carpet_00{[0, 1, 3][i]}", r=1.15), q("rpg", f"cloth{i + 1}", .16, [1.15, 1.3, 1.05][i], .45, .01), q("imp", "impactSoft_medium_00%d" % i, .12, .9, .22)), wie="step_grass0")
        save(f"step_keks{i}", mix(q("imp", f"footstep_wood_00{i + 1}", r=1.3, g=.6), q("tier", "eat_01", .07, 1.1, .55, e=i), q("bruch", "bfh1_wood_breaking_02", r=1.2 + .15 * i, g=.25)))
        save(f"step_guss{i}", mix(q("imp", f"footstep_carpet_00{[1, 3, 0][i]}", r=.95), q("nass", ["slime_16", "slime_04", "slime_08"][i], .13, 1.2, .35, .01)))
def springen():
    boing = lambda n, r, g: q("m", BOING + str(n), .40, r, g)
    reihe("jump", lambda i: mix(q("m", f"SWSH_Swoosh_OS_0{1 + i}", r=1.15, g=.6), q("rpg", f"cloth{i + 1}", .16, 1.25, .45), boing(1 + i % 2, 1.25 + .06 * i, .40), q("imp", f"impactSoft_medium_00{i}", .10, 1.5, .5)))
    reihe("jump2", lambda i: mix(q("m", f"SWSH_Swoosh_OS_0{4 + i}", r=1.2, g=.65), boing(1 + i % 2, 1.5 + .06 * i, .45), q("rpg", f"cloth{i + 2}", .16, 1.4, .4), q("imp", f"impactSoft_medium_00{i + 1}", .10, 1.7, .45)))
    save("jump3", mix(q("swish", "Swish 5", r=.62, g=.7), boing(3, 1.6, .45), q("floete", ["Quick Rise 2"][0], .50, 1.15, .42, .02), q("imp", "impactSoft_medium_003", .10, 1.7, .4), spiel(GLOCK, [(.10, .1, 86, 70), (.17, .1, 90, 74)], .18)))
    reihe("land", lambda i: mix(q("imp", f"impactSoft_heavy_00{i}", .25, 1.15), q("imp", f"footstep_wood_00{i}", r=.85, g=.45), q("rpg", "metalClick", .08, 1.5 + .1 * i, .14, .012)))
    reihe("dash", lambda i: mix(q("m", f"WHSH_WhooshMedium_OS_0{1 + i}", r=.55, g=.9), q("m", f"SWSH_Swoosh_OS_0{2 + i}", r=.8, g=.6, t=.04), q("rpg", f"cloth{i + 2}", .3, .95, .5), q("r", "spell_fire_07", .30, 1.2, .35)), qual=5)
    save("throw", mix(q("swish", "Classic Swish 1", r=.45, g=.9), q("r", "spell_fire_07", .42, 1.1, .7, .02)))
    save("whoosh", mix(q("b", "sfx100v2_air_02", .9, .55, .8, an=.35, aus=.6), q("m", "WHSH_WhooshMedium_OS_03", r=.22, g=.9, t=.1)))
    save("pound_start", mix(q("floete", "Fast Drop", .55, 1.5, .5), q("swish", "Swish 5", r=.8, g=.7)))
    reihe("pound_hit", lambda i: raum(mix(q("imp", f"impactPunch_heavy_00{i}", r=.75), q("imp", f"impactWood_heavy_00{i}", r=.7, g=.6), q("a", "slam_03", r=.8, g=.6), q("laden", "Beefy Thud 1", .3, .9, .9, hi=400)), .5, .10), n=2)
    reihe("stomp", lambda i: mix(q("imp", f"impactPunch_medium_00{i}", r=.95), q("imp", f"impactPlank_medium_00{i}", r=1.1, g=.4), q("m", BOING + str(1 + i), .35, 1.1 + .06 * i, .45, .03)))
    save("bounce", mix(q("m", BOING + "4", r=1.05, g=1.), q("floete", "Quick Rise", .45, 1.0, .22, .02), q("imp", "impactSoft_medium_002", .12, 1.2, .5)))
    save("spring", mix(q("m", BOING + "3", r=.85, g=1.), q("a", "spring_02", .8, .85, .35), q("floete", "Quick Rise", .6, .85, .35, .03), q("imp", "impactMetal_light_002", .1, 1., .3)))
    reihe("hurt", lambda i: mix(q("tier", f"hurt_0{[3, 4, 5][i]}", r=1.5, g=.75), q("imp", f"impactGlass_light_00{i}", .25, 1., .5), q("imp", f"impactTin_medium_00{i}", .25, 1.1, .5)), n=3)
    save("nilo_happy", mix(q("tier", "cute_04", r=1.25, g=.9), spiel(GLOCK, [(.02, .1, 86, 60), (.10, .1, 91, 66)], .10)))
    save("nilo_sad", mix(q("tier", "cute_03", r=.98, g=.9)))
    save("shake", mix(*[q("rpg", f"cloth{1 + k % 4}", .09, 1.3 + .1 * (k % 3), .8, k * .085) for k in range(6)], *[q("rpg", "metalClick", .05, 1.6, .15, .02 + k * .17) for k in range(3)]))
    fl = roh("r", "spell_fire_05"); a = roh("b", "sfx100v2_air_01"); L = int(2.6 * SR); x = np.zeros(L); w = a[4000:4000 + int(1.1 * SR)]                  # Schweben: Gasflamme, mehrere Stuecke ueberblendet
    for k, (o, r) in enumerate(((0, .72), (.62, .66), (1.18, .75), (1.72, .69))): s = dreh(w, r); s = s[:int(1.0 * SR)] * np.sin(np.pi * np.arange(int(1.0 * SR)) / int(1.0 * SR)); i = int(o * SR); e = min(L, i + len(s)); x[i:e] += s[:e - i]
    fk = dreh(fl[int(.15 * SR):int(.8 * SR)], .6); fk = np.tile(np.concatenate([fk, fk[::-1]]), 3)[:L]; x = filt(x, [180, 3600], "band") + .30 * filt(fk, 1400) * (1 + .15 * np.sin(2 * np.pi * 11 * T(2.6)))[:L]; save("hover", x[int(.3 * SR):int(2.3 * SR)], 1.5)
    save("flameout", mix(q("r", "spell_fire_06", .7, .8, .8), q("tier", "breath", .5, .9, .5), q("b", "sfx100v2_air_03", r=.7, g=.4)))
    save("funke", mix(q("r", "spell_fire_07", .4, 1.4, .6), spiel(CEL, [(.02 + i * .07, .1, m, 70) for i, m in enumerate((88, 93, 91, 95))], .5)))
def finden():
    """Knoepfe, Lichter, Laternen: Glockenspiel, Celesta, Harfe"""
    save("coin", mix(q("karte", "chipsCollide1", r=1.0, g=.40), q("r", "item_coins_01", .12, 1.3, .30), spiel(GLOCK, [(0, .2, 88, 84), (.055, .3, 93, 92)], .8, aus=.6)))
    save("shard", raum(mix(spiel(HARFE, [(i * .085, 1.4, m, 80 + 3 * i) for i, m in enumerate((74, 78, 81, 86, 90, 93, 98))], .8), spiel(GLOCK, [(.51, .8, 98, 60)], .3), spiel(STREICH, [(.25, 1.3, 74, 70), (.25, 1.3, 81, 70)], .45), q("orch", "BellTree_Stroke2_v1_Sum", 1.6, 1., .22, .1)), 1.6, .18))
    save("checkpoint", raum(mix(q("r", "spell_fire_02", .5, 1.0, .35), spiel(HARFE, [(0, 1., 74, 84), (.12, 1., 81, 84), (.24, 1.2, 86, 92)], .8), spiel(GLOCK, [(.24, .6, 98, 56)], .22), q("orch", "Triangle6-HitM_v1_rr1_Sum", .9, 1., .15, .24)), 1.1, .15))
    save("switch", mix(q("a", "switch_02", g=.9), q("rpg", "metalLatch", .2, 1.1, .6, .03), spiel(VIB, [(.05, .2, 69, 80), (.13, .4, 76, 84)], .45, aus=.7)))
    save("appear", raum(mix(spiel(CEL, [(i * .05, .4, 81 + s, 70) for i, s in enumerate((0, 4, 7, 9, 12))], .8), q("orch", "BellTree_Stroke1_v1_Sum", .8, 1.2, .25)), .9, .15))
    save("bereit", mix(spiel(GLOCK, [(0, .1, 86, 80), (.07, .3, 91, 88)], .8, aus=.6), q("rpg", "metalClick", .05, 1.3, .25)))
    save("licht", raum(mix(spiel(HARFE, [(i * .10, 1.4, m, 84) for i, m in enumerate((67, 71, 74, 79))], .6), spiel(CEL, [(.52, 1.6, m, 84) for m in (79, 83, 86, 91)], .45), spiel(STREICH, [(.50, 1.5, m, 84) for m in (55, 62, 67, 71, 74)], .5), spiel(60, [(.52, .9, m, 84) for m in (55, 62, 67)], .35), q("orch", "BellTree_Stroke3_v1_Sum", 1.6, 1., .16, .45), q("orch", "susp_hit_softmall_mf" if False else "susp_hit_softmall_mp", 1.4, 1., .18, .5)), 1.7, .18))
    save("light_on", raum(mix(q("a", "switch_01", r=.7, g=.5), q("a", "metal_09", r=.7, g=.35), q("b", "sfx100v2_air_02", .9, .6, .25, .1, an=.5, aus=.5), spiel(STREICH, [(.45, 2.1, m, 78) for m in (62, 69, 74, 78, 81)], .7), spiel(HARFE, [(1.45 + .07 * i, 1.2, 86 + s, 80) for i, s in enumerate((0, 2, 4, 7, 9, 12))], .45), q("orch", "BellTree_Stroke4_v1_Sum", 1.8, 1., .18, 1.5)), 1.8, .2))
    save("kauf", raum(mix(q("kiste", "Close Drawer 1", .35, 1.2, .5, e=1), q("rpg", "handleCoins", .5, 1., .7, .10), spiel(GLOCK, [(.12, .5, 91, 80), (.20, .7, 96, 90)], .5)), .6, .10))
def bedienung():
    save("ui", mix(q("mech", "Click Button 1", .05, .9, .7), spiel(CEL, [(0, .08, 84, 70), (.04, .12, 91, 74)], .5, aus=.4)))
    save("blip", mix(spiel(12, [(0, .04, 72, 64)], .8, aus=.09), q("rpg", "metalClick", .02, 2.0, .06)))
    save("blip2", mix(q("mech", "Click Button 2", .03, 1.1, .5), spiel(12, [(0, .04, 64, 70)], .4, aus=.09), q("a", "metal_02", .06, 1.3, .35)))
    save("karte", mix(q("rpg", "bookOpen", .5, 1.1, .8), q("rpg", "bookFlip2", .3, 1.1, .5, .15), q("a", "paper_02", .5, 1.1, .7, .08), q("rpg", "bookPlace1", .2, 1.1, .5, .34)))
    save("ratchet", mix(*[q("mech", "Ratchet Muted 4", .035, 1. + .03 * i, .55 + .08 * i, .042 * i, e=2 + i) for i in range(6)], q("rpg", "metalLatch", .15, 1.2, .5, .25)))
    save("tick", mix(q("pille", "Cap Click 2", .05, 1.1, .9), q("mech", "Click Button 3", .03, .9, .5, .055)))
    save("alert", mix(q("tier", "ooh", r=1.45, g=.8), q("a", "spring_04", .15, 1.4, .3)))
def kaputt():
    reihe("crate", lambda i: mix(q("holz", ["wood_breaking_01", "wood_breaking_02", "wood_breaking_01"][i], r=[1., 1., 1.18][i]), q("bruch", ["bfh1_wood_breaking_03", "bfh1_wood_breaking_04", "bfh1_wood_breaking_03"][i], r=.95, g=.6, t=.03), q("holz", f"wood_falling_0{[5, 6, 4][i]}", r=1.05, g=.45, t=.12)))
    reihe("keks", lambda i: mix(q("tier", "eat_01", .20, .85 + .08 * i, .8, e=0), q("tier", "eat_04", r=.85, g=.6, t=.05), q("bruch", ["bfh1_wood_breaking_02", "bfh1_wood_breaking_03", "bfh1_wood_breaking_01"][i], r=.9, g=.6), q("bruch", "bfh1_rock_falling_01", .35, 1.3, .3, .08)))
    save("splash", raum(mix(q("nass", "splash_12", r=.85), q("nass", "splash_04", r=.9, g=.7, t=.04), q("nass", "bubble_01", r=1., g=.4, t=.35)), .5, .10))
    save("brause", mix(q("loop", "water_boiling", .9, 1.7, .55, an=.12, aus=.5, lo=700), q("flasche", "Plop - Viscous 3", 1.0, 1., .5, an=.05, aus=.5), q("nass", "bubble_01", r=1.5, g=.35, t=.15)))
    save("knall", raum(mix(q("knall", "cracker1", g=1.), q("imp", "impactPunch_heavy_002", r=.8, g=.6), q("rpg", "clothBelt2", .3, 1.2, .3, .08), *[q("karte", f"cardSlide{1 + k % 8}", .10, 1.2, .16, .12 + .05 * k) for k in range(7)]), .9, .15))
    save("gelee", mix(q("m", BOING + "2", r=(.75, 1.05), g=.9), q("nass", "slime_16", r=.8, g=.7), q("melone", "Slap the Melon 2", .15, .8, .5, hi=2500)))
    save("roar", raum(mix(q("m", "CREAHmn_OgreEffort_OS_01", r=.62, g=1.), q("m", "CREAHmn_GiantHurt_OS_01", 1.2, 1.1, .6, .10), q("loop", "rolling", .9, .55, .22, hi=900)), 1.1, .16))
    reihe("slam", lambda i: raum(mix(q("imp", f"impactPunch_heavy_00{i + 1}", r=.55), q("imp", f"impactWood_heavy_00{i}", r=.55, g=.8), q("holz", "metal_slam_01", r=.7, g=.45), q("orch", "BDrumNewhit_v7_rr1_Sum", .8, .9, .9)), 1.1, .15), n=2)
def n0l1():
    save("servo", mix(q("m", "MOTRSrvo_Servo_OS_02", .42, 1.1, .9, ab=5.0, an=.02, aus=.15), q("mech", "Click Button 4", .04, 1., .4), q("mech", "Click Button 2", .04, 1.1, .4, .37)))
    save("krabbel", mix(q("rpg", "metalClick", .05, 1.5), q("a", "metal_02", .05, 1.5, .5), q("rpg", "metalClick", .05, 1.3, .7, .055)))
    save("klopf", mix(q("a", "metal_04", .3, 1.5, .8), q("imp", "impactGlass_medium_001", .2, .9, .4), q("imp", "impactGeneric_light_001", .1, 1.1, .5)))
    save("klammer", raum(mix(q("rpg", "metalLatch", r=.85), q("imp", "impactMetal_medium_001", .3, 1., .5), *[q("mech", "Ratchet Muted 1", .04, 1.1 + .1 * k, .6, .09 + .055 * k) for k in range(3)], q("imp", "impactPunch_medium_002", .2, 1., .6)), .4, .08))
    save("kurzschluss", mix(q("strom", "NazdyNate -Computer Tower 1", .22, 1., 1., ab=.4, lo=900, aus=.6), q("strom", "NazdyNate - Cell Phone 1", .12, 1.2, .5, .02, ab=2.0, lo=500), q("mech", "Click Button 1", .04, .8, .7)))
    save("n0l1_an", raum(mix(q("a", "machine_01", .5, (.4, 1.2), .35, an=.1, hi=4000), q("rpg", "metalLatch", .15, 1.1, .5), spiel(12, [(.42 + i * .11, .1, m, 84) for i, m in enumerate((67, 74, 71, 79))], .8, aus=.5), *[q("mech", "Click Button 2", .03, 1.2, .25, .42 + i * .11) for i in range(4)]), .5, .10))
    reihe("plopp", lambda i: mix(q("pille", f"Bottle Pop {1 + i % 2}", .10, 1. + .1 * i, 1.), q("a", "plop_01", r=.8 + .08 * i, g=.7), q("flasche", "Plop - Airy 1", .12, 1.1, .5, hi=5000)))
    reihe("klatsch", lambda i: mix(q("melone", f"Slap the Melon {i + 1}", .16, 1.2, .9), q("nass", ["slime_04", "slime_08", "slime_07"][i], .2, 1.1, .5, .01), q("imp", f"impactSoft_medium_00{i}", .1, 1.2, .5)))
    save("dehn", mix(q("holz", "wood_squeak_02", r=.55, g=.7), q("laden", "Squeaky Rustling", .55, .8, .6, ab=.15), q("m", "WOODFric_CreaksCreepy_OS_01", .55, 1.2, .5, ab=.9)))
    save("nachschub", mix(q("pille", "Cap Click 1", .06, 1.2), q("mech", "Click Button 3", .03, 1.2, .5, .035)))
    reihe("scheibe", lambda i: raum(mix(q("imp", f"impactPlank_medium_00{i}", .2, 1.2, .8), q("b", "sfx100v2_metal_hit_01", .35, 1.3 + .1 * i, .6), spiel(GLOCK, [(0, .3, 88, 90)], .35, aus=.5)), .5, .10), n=2)
    save("wechsel", mix(q("mech", "Spring Loaded Plastic 4", .12, 1.2, .8), q("rpg", "metalLatch", .14, 1.4, .6, .06)))
    save("aufsatz", raum(mix(q("imp", "impactMetal_medium_002", .25, 1.1, .7), q("rpg", "metalLatch", .2, 1.1, .8, .07), spiel(GLOCK, [(.09, .3, 83, 74)], .3, aus=.5)), .4, .08))
    save("leer", mix(q("mech", "Click Button 1", .04, .7, .9), q("mech", "Click Button 4", .04, .6, .6, .07), q("tier", "breath", .16, 1.4, .25, .02, lo=1500)))
# ---------------------------------------------------------------- Zirkus
def zirkus():
    save("hand_raus", mix(q("mech", "Spring Loaded Plastic 5", .2, 1.1, .5, e=1), q("m", BOING + "1", .3, (1.1, 1.6), .6), q("m", "SWSH_Swoosh_OS_05", r=1., g=.8)))
    reihe("hand_klatsch", lambda i: raum(mix(q("klatsch", ["Goofy Clap", "Lil Clap", "Snappy Clap"][i], .16), q("melone", f"Slap the Melon {i + 1}", .12, 1.4, .6), q("laden", f"Plastic Thump {[9, 10, 3][i]}", .12, 1.3, .5)), .3, .08))
    save("hand_zug", mix(q("m", "WHSH_WhooshMedium_OS_02", r=.5, g=.8), q("mech", "Ratchet Muted 3", .35, 1.3, .5), q("rpg", "beltHandle1", .35, 1.2, .5)))
    reihe("dose", lambda i: mix(q("imp", f"impactTin_medium_00{i}", r=1. + .06 * i), q("dose", ["Small Can - Dent 1", "Small Can - Flick", "Small Crushed Can - Flick Tab 2"][i], r=.9, g=.7), q("dose", "Small Crushed Can - Clatter", .30, .9 + .1 * i, .35, .06)), n=4 - 1)
    save("becken", q("orch", "crash_hit_ff_tight", 1.5, 1., aus=.6))
    save("glocke", raum(mix(q("knall", "bell1", 1.9, 1., .8), q("imp", "impactBell_heavy_001", 1.6, 1.9, .5)), .9, .12))
    save("ente", mix(q("m", "BIRDFowl_Duck_OS_01", .30, 1.25, .9, e=2), q("laden", "Crinkle Wheeze", .2, 1.4, .25)))
    reihe("kegel", lambda i: raum(mix(q("imp", f"impactWood_heavy_00{i}", r=1.2), q("imp", f"impactWood_medium_00{i}", r=1.1, g=.7, t=.03), q("imp", f"impactPlank_medium_00{i + 1}", r=1.15, g=.5, t=.08), q("holz", f"wood_falling_0{[1, 2, 5][i]}", r=1.1, g=.4, t=.12)), .6, .12))
    save("kiste", mix(q("m", "WOODFric_LargeWoodMetalDrag_OS_01", .55, 1., .9, ab=.5, an=.02, aus=.3), q("stuhl", "Chair Roll 1", .5, .9, .5, ab=1.2), q("imp", "impactWood_medium_002", .2, .8, .6, .42)))
    save("rutsch", mix(q("karte", "cardShove3", .55, .8, .7, e=1), q("rpg", "cloth3", .5, .8, .7), q("laden", "Smooth Texture 5", .5, 1., .5, ab=.8)))
    k = roh("loop", "rolling"); k = np.concatenate([k, k[::-1], k]); k = k[:int(2.1 * SR)]; f = np.clip(T(1.7) / .06, 0, 1) * np.clip((1.7 - T(1.7)) / .8, 0, 1); save("kugel_rollt", mix(dreh(k, (.85, .62))[:len(f)] * f[:len(dreh(k, (.85, .62)))], q("laden", "Rolling Bin of Plastic 2", 1.6, .8, .3, hi=1500), q("imp", "impactPunch_medium_001", .2, .8, .8)))
    save("lukas", mix(q("imp", "impactWood_heavy_003", .2, .9, .9), q("floete", "Fast Rise", .75, 1., .6, .02), *[q("mech", "Ratchet Muted 5", .03, 1.1, .3, .06 * i ** .9, e=3) for i in range(1, 11)]))
    save("pfeif", q("floete", "Fast Drop 2", .72, 1.05))
    save("orgelton", raum(mix(spiel(PICC, [(0, .5, 79, 90)], .5, aus=.15), spiel(73, [(0, .5, 67, 100)], .8, aus=.15), spiel(BLOCK, [(0, .5, 67, 96)], .7, aus=.15), spiel(BLOCK, [(0, .5, 74, 80)], .3, aus=.15)), .7, .12))
    save("daneben", raum(spiel(DAEMPF, [(0, .28, 58, 104), (.30, .28, 57, 100), (.60, .80, 55, 110)], aus=.2, bieg=[(0, 0), (.58, 0)] + [(.62 + .02 * k, .35 * np.sin(k * .75) - max(0, k - 24) * .10) for k in range(39)]), .7, .12))
    save("dizzy", raum(mix(q("floete", "Wobble Fall", 1.5, 1.15, .6), spiel(CEL, [(.10 + i * .19, .15, 96 + [0, 4, 7, 4][i % 4], 66) for i in range(6)], .30), q("m", BOING + "1", .4, 1.2, .25)), .7, .12))
    save("lach", raum(mix(q("m", "VOXLaff_EvilLaugh_OS_02", 2.2, 1.12, .9), q("m", BOING + "3", .5, 1.1, .16)), .6, .12))
    save("seil", mix(q("rpg", "beltHandle2", .4, .9, .8), q("rpg", "creak2", .45, 1.1, .7, .05), q("imp", "impactWood_light_002", .1, .9, .4, .08)))
    save("tuer", raum(mix(q("rpg", "creak3", .5, 1.1, .7), q("m", "DOORWood_FrontDoorClose_OS_01", .34, 1., 1., .40), q("rpg", "metalLatch", .12, 1., .4, .46)), .4, .10))
    save("vorhang", raum(mix(*[q("rpg", f"cloth{1 + i % 4}", .4, .6 + .05 * (i % 3), .8, i * .26) for i in range(7)], *[q("rpg", "metalClick", .04, 1.7 + .2 * np.sin(i * 2.1), .13, .12 + i * .085) for i in range(20)], q("m", "CLOTHFlp_FlagFlapping_LOOP_01", 2.1, .8, .8, ab=.6, an=.2, aus=.4)), .7, .12))
    save("trommel", raum(mix(q("orch", "BDrumNewhit_v7_rr2_Sum", .6, 1.35, .9), q("orch", "Conga-HitN_v3_rr1_Sum", .4, .8, .8), q("m", BOING + "2", .35, 1.1, .30, .01)), .4, .10))
    r = np.random.default_rng(88); kl = [q("klatsch", n, .12, 1., 1.) for n in ("Goofy Clap", "Lil Clap", "Snappy Clap", "The Smallest Clap", "Clappp", "Clapper")] + [q("melone", "Slap the Melon 3", .08, 1.3)]; n = int(4.4 * SR); app = np.zeros((n, 2))      # Applaus: 34 Leute, jeder klatscht in seinem Takt
    for _ in range(34):
        h = dreh(kl[r.integers(len(kl))], r.uniform(.85, 1.35)); h = filt(h, r.uniform(2600, 7000)); w = r.uniform(.08, .92); g = r.uniform(.2, 1) ** 1.3; o = r.uniform(0, .5); dt = r.uniform(.19, .29); ende = r.uniform(2.6, 4.1)
        while o < ende: i = int(o * SR); v = g * r.uniform(.7, 1) * min(1, (ende - o) / .8 + .25); s = h[:n - i] * v; app[i:i + len(s), 0] += s * (1 - w); app[i:i + len(s), 1] += s * w; o += dt * r.uniform(.92, 1.09)
    for t, nm, rr, w in ((.5, "human_07", 1.1, .3), (1.3, "human_03", 1.2, .7), (2.0, "human_05", 1.05, .5)): h = q("tier2", nm, None, rr, .9); i = int(t * SR); app[i:i + len(h), 0] += h * (1 - w); app[i:i + len(h), 1] += h * w
    save("applaus", raum(app, .9, .16))
    save("wirbel", raum(q("orch", "Snare2-rollSN_v3_rr1_Sum", 2.6, 1., an=.3, aus=.04) * np.linspace(.35, 1, int(2.6 * SR))[:int(2.6 * SR)][:len(q("orch", "Snare2-rollSN_v3_rr1_Sum", 2.6, 1., an=.3, aus=.04))], .5, .10))
    reihe("klapper", lambda i: mix(q("karte", f"dieThrow{[1, 2, 1][i]}", .06, 1.1, .8), q("orch", "Claves1_Hit_v3_rr1_Sum", .08, .75 + .05 * i, .7), q("imp", f"impactPlate_light_00{i}", .08, 1.2, .4), q("orch", "Claves1_Hit_v3_rr2_Sum", .07, .7, .45, .07)))
# ---------------------------------------------------------------- Bin-Bin-Insel
def grob(x, halt=9, stufen=22):
    """wie aus einem alten Spielgeraet: Aufnahme grob abgetastet und gerundet"""
    y = np.repeat(x[::halt], halt)[:len(x)]; return filt(np.round(y * stufen) / stufen, 9000)
def cyber():
    for i in range(3):
        save(f"step_blech{i}", mix(q("imp", f"footstep_concrete_00{i}", r=1.25, g=.8), q("imp", f"impactMetal_light_00{i}", .14, .95, .42), q("imp", f"impactTin_medium_00{i}", .10, .8, .22)), wie="step_stone0")
        save(f"step_plastik{i}", mix(q("imp", f"footstep_wood_00{i}", r=1.35, g=.6), q("laden", f"Plastic Thump {[9, 10, 3][i]}", .09, 1.5, .8)), wie="step_stone0")
    r = np.random.default_rng(5); strom = lambda ab, d, rr=1.: q("strom", "NazdyNate -Computer Tower 1", d, rr, 1., ab=ab, lo=500, aus=.4)
    reihe("pixel", lambda i: raum(mix(grob(strom(.4 + .3 * i, .5, 1.1), 11, 9) * .5, *[dly(grob(q("mech", f"Click Button {1 + k % 4}", .05, 1.5 - .07 * k, .7 * .93 ** k), 7, 14), .02 + .032 * k ** 1.12) for k in range(13)], *[dly(grob(q("imp", "impactGlass_light_00%d" % (k % 3), .12, 1.3 - .09 * k, .4), 10, 10), .05 + .07 * k) for k in range(6)]), .4, .08), n=3, wie="crate")
    save("zeit_an", raum(mix(*[q("mech", f"Ratchet Muted {[1, 3, 4, 5][k % 4]}", .05, 1.5 - .11 * k, .9 - .06 * k, .02 + .035 * k ** 1.35) for k in range(9)], q("imp", "impactBell_heavy_001", 1.1, (1.35, .8), .5), q("orch", "BellTree_Stroke2_v1_Sum", 1.0, (1.1, .55), .5, .03), q("m", "WHSH_WhooshMedium_OS_02", None, (1., .4), .7)), .8, .14), wie="aufsatz")
    save("zeit_weiter", raum(mix(*[q("mech", f"Ratchet Muted {[1, 3, 4, 5][k % 4]}", .05, .8 + .1 * k, .5 + .05 * k, .30 - .30 * (1 - k / 8) ** .6) for k in range(9)], q("m", "WHSH_WhooshMedium_OS_01", None, (.7, 1.4), .6), q("imp", "impactBell_heavy_001", .4, 1.6, .3, .28)), .5, .10), wie="wechsel")
    save("tippen", mix(q("mech", "Click Button 3", .05, .75, .9), q("laden", "Plastic Thump 9", .12, 1.1, .8), q("mech", "Click Button 1", .04, .9, .5, .07)), wie="switch")
    save("abschuss", raum(mix(q("knall", "cracker1", .4, .8, .7), q("m", BOING + "3", .5, .8, .5), q("m", "WHSH_WhooshMedium_OS_03", None, .8, .8), grob(strom(.4, .3), 8, 12) * .4), .5, .10), wie="spring")
    save("presse", raum(mix(q("a", "slam_03", .5, .8, .9), q("imp", "impactMetal_medium_002", .5, .7, .7), q("imp", "impactPunch_heavy_001", .3, .8, .8)), .7, .12), wie="slam")
    save("laser", raum(mix(grob(strom(.5, .35, 1.3), 5, 16) * .8, q("imp", "impactGlass_light_001", .2, (1.8, .8), .4), q("swish", "Swish 3", None, 1.4, .6)), .4, .08), wie="throw")
    save("bahn", raum(mix(*[q("imp", f"impactMetal_medium_00{1 + k % 2}", .16, .75, .7, .19 * (k // 2) * 2 + .11 * (k % 2)) for k in range(6)], q("loop", "rolling", 1.3, .7, .5, hi=2500, an=.2, aus=.4)), .6, .12), wie="kegel")
    save("spiel_an", raum(mix(grob(spiel(80, [(i * .075, .07, m, 100) for i, m in enumerate((60, 64, 67, 72, 76, 79, 84, 88))], aus=.35), 3, 40), q("m", "WHSH_WhooshMedium_OS_01", None, (.6, 1.5), .6), q("rpg", "metalClick", .06, 1., .5)), .5, .08), wie="bereit")
    save("spiel_aus", raum(mix(grob(spiel(80, [(i * .11, .10, m, 100) for i, m in enumerate((72, 69, 66, 62, 57))], aus=.4), 3, 40), q("floete", "Fast Drop", .6, .9, .3)), .5, .08), wie="daneben")
    save("spiel_punkt", grob(spiel(80, [(0, .04, 84, 96), (.045, .05, 91, 96)], aus=.08), 2, 50), wie="tick", dazu=-2)
    save("spiel_reihe", raum(mix(grob(spiel(80, [(i * .05, .05, m, 100) for i, m in enumerate((72, 76, 79, 84, 88, 91))], aus=.3), 2, 50), *[q("imp", f"impactGlass_light_00{k % 3}", .1, 1.2 + .1 * k, .35, .04 * k) for k in range(5)]), .4, .08), wie="bereit")
    save("spiel_schuss", mix(grob(q("floete", "Quick Rise", .22, (2.2, .9), .8), 4, 20), q("mech", "Click Button 2", .04, 1.2, .6)), wie="throw", dazu=-3)
    lk = lambda i: raum(mix(grob(q("m", "VOXLaff_EvilLaugh_OS_02", 1.6, [1.75, 1.95, 1.6][i], .9, ab=[0.02, .3, .6][i]), 5, 26), q("m", BOING + str(1 + i), .4, 1.6, .2)), .4, .08)
    reihe("kopirr_lach", lk, n=3, wie="lach"); save("kopirr_autsch", raum(mix(grob(q("tier", "hurt_04", None, 1.5, .9), 5, 22), grob(q("imp", "impactGlass_medium_001", .4, .8, .6), 8, 12), q("m", BOING + "2", .5, 1.2, .4)), .5, .1), wie="roar"); save("kopirr_ruf", raum(grob(q("tier", "cute_04", None, .9, .9), 5, 26), .5, .1), wie="roar")
    save("firewall", raum(mix(*[dly(grob(q("imp", "impactGlass_light_00%d" % (k % 3), .16, 1.4 - .05 * k, .7), 6, 16), .06 * k) for k in range(16)], q("a", "machine_01", 1.2, (1.2, .3), .5, hi=3000), q("imp", "impactPunch_heavy_000", .4, .7, .8, 1.0)), .9, .15), wie="tuer", dazu=3)

def vokal(x, form, gut=7.):
    """Mundraum: Formanten (Hz, Pegel) aus einem Klang herausfiltern"""
    from scipy.signal import iirpeak, lfilter
    o = filt(x, 500) * .25
    for f, g in form: b, a = iirpeak(f, gut, SR); o = o + lfilter(b, a, x) * g
    return o / max(np.abs(o).max(), 1e-9)
def zittern(x, f, tiefe, an=.08): t = np.arange(len(x)) / SR; return x * (1 - tiefe * np.minimum(1, t / an) * (.5 + .5 * np.sin(2 * np.pi * f * t + .6 * np.sin(2 * np.pi * 1.7 * t))))
def maeh(i):
    """Blechdose mit Zungenstimme, wie sie in Stofftieren steckt: Oboe und Fagott durch ein Blechmaul, mit Zittern"""
    h = [60, 63, 57][i]; d = [.62, .5, .78][i]; x = mix(spiel(OBOE, [(0, d, h, 96)], .8, aus=.12, bieg=[(0, -1.6), (.06, 0), (d * .6, -.3), (d * .8, -1.2), (d, -2.4)]), spiel(70, [(0, d, h - 12, 100)], .5, aus=.12)); x = vokal(zittern(x, 8.5 + i, .62), [(760, 1.), (1750, .75), (2600, .35)], 5.)
    return raum(mix(x * .9, q("tier", "breath", .3, 1.6, .10, hi=3500, lo=300), q("rpg", "creak1", .10, 1.9, .10)), .35, .08)
def traum():
    """Schlummerland: Spieluhr, Gong, Wecker, Gaehnen, Schirm, Stoff"""
    save("spieluhr", raum(mix(spiel(10, [(0, 1.1, 79, 96)], .9, aus=1.), spiel(CEL, [(0, .5, 79, 54)], .25, aus=.8), q("mech", "Click Button 2", .02, 2.1, .07)), .9, .12), wie="bereit")
    save("gong", raum(mix(q("orch", "gong_hit_mf", 3.2, 1.12, .9, aus=.7), q("orch", "gong_smack_light1", .5, 1.3, .2), spiel(GLOCK, [(.02, 1.4, 79, 80), (.02, 1.4, 86, 60)], .28, aus=1.4)), 1.6, .16), wie="glocke")
    gl = lambda r, t, g: q("imp", "impactBell_heavy_001", .5, r, g, t, aus=.8)
    save("bell", raum(mix(gl(2.15, 0, .9), gl(2.58, .055, .6), q("mech", "Click Button 1", .03, 1.2, .25)), .5, .08), wie="glocke", dazu=-3)
    w = lambda i: raum(mix(*[gl((2.15, 2.58)[k % 2] * (1 + .02 * i), .030 + .044 * k, .75 * (1 - .012 * k)) for k in range(18)], *[q("mech", "Ratchet Muted 4", .03, 1.5, .18, .044 * k, e=k % 5) for k in range(18)]), .5, .07)
    reihe("wecker", w, n=3, wie="alert", dazu=-1)
    def g_(i):
        d = [1.25, 1.0, 1.5][i]; r = [1.0, 1.25, .82][i]; n = int(d * SR); t = np.arange(n) / SR; k = t / d; e = np.sin(np.pi * np.minimum(1, k * 1.05)) ** .7; h = 200 * r * (1 + .42 * np.sin(np.pi * np.minimum(1, k * 1.25)) - .30 * k); v = np.cumsum(h) / SR
        oo = roh("tier", "ooh"); o = np.where(np.abs(oo) > .1)[0]; kern = oo[o[0] + 1500:o[0] + 1500 + int(.22 * SR)]; kern = kern * np.hanning(len(kern)); hopp = len(kern) // 2; s = np.zeros(n + 2 * len(kern))
        for j in range(0, n, hopp // 2): y = dreh(kern, float(h[min(j, n - 1)] / 330)); s[j:j + len(y)] += y[:len(s) - j]
        s = vokal(filt(s[:n], 2400) * e, [(640, 1.), (1050, .7), (2400, .15)], 4.); luft = q("tier", "breath", d, .8, 1., hi=3200, lo=350); luft = np.pad(luft, (0, max(0, n - len(luft))))[:n] * e
        return raum(mix(s * .75, luft * .35, q("r", "spell_fire_05", .2, .5, .03)), .5, .10)
    reihe("gaehn", g_, n=3, wie="roar", dazu=-5)
    save("schirm_auf", raum(mix(q("mech", "Spring Loaded Plastic 4", .18, .9, .7), q("rpg", "cloth3", .35, .8, .9, .05), q("m", "SWSH_Swoosh_OS_03", None, .75, .6, .03), q("imp", "impactSoft_medium_001", .2, .8, .6, .12), spiel(CEL, [(.14, .9, 62, 70), (.19, .9, 69, 64), (.24, 1., 74, 60)], .30), q("orch", "BellTree_Stroke1_v1_Sum", .9, .8, .10, .2)), .9, .14), wie="aufsatz")
    save("schirm_zu", raum(mix(q("rpg", "cloth1", .3, 1.0, .9), q("m", "SWSH_Swoosh_OS_05", None, 1.1, .5), q("mech", "Spring Loaded Plastic 5", .15, 1.1, .7, .16), spiel(CEL, [(.05, .5, 69, 50), (.11, .6, 62, 50)], .2)), .5, .10), wie="wechsel")
    save("sternplatte", raum(mix(q("imp", "impactSoft_medium_002", .18, 1.1, .7), q("rpg", "cloth4", .16, 1.3, .5), spiel(10, [(.015, .7, 86, 70)], .35, aus=.6)), .5, .10), wie="plopp")
    reihe("wurf", lambda i: mix(q("m", f"SWSH_Swoosh_OS_0{i + 1}", None, 1.15 - .08 * i, .8), q("rpg", f"cloth{i + 1}", .22, 1.1, .7)), n=3, wie="throw")
    save("albtraum", raum(mix(filt(q("tier", "howl", 1.1, (1.25, 1.6), .7, an=.15, aus=.5), 2200), q("m", "WHSH_WhooshMedium_OS_02", None, (.5, .9), .6), spiel(44, [(0, .8, 50, 84), (0, .8, 51, 84)], .35, aus=.4)), 1.2, .25), wie="roar", dazu=-3)
    save("nadel", raum(mix(q("a", "metal_04", .7, 1.9, .5), q("imp", "impactGlass_light_001", .3, 1.5, .25), q("m", "SWSH_Swoosh_OS_04", None, .9, .7), spiel(GLOCK, [(.03, .6, 98, 60)], .2)), .7, .12), wie="aufsatz", dazu=-2)
    reihe("hoppla", lambda i: mix(q("m", BOING + str(1 + i), .30, [1.35, 1.5, 1.25][i], .55), q("imp", f"footstep_grass_00{i}", .16, 1.1, .6), q("rpg", f"cloth{i + 2}", .15, 1.3, .3)), n=3, wie="bounce", dazu=-5)
    save("sternschnuppe", raum(mix(q("m", "UIMisc_BelltreeDown_OS_01", 1.5, 1.3, .7, aus=.5), q("floete", "Fast Drop", .7, 1.5, .10, hi=3000), spiel(10, [(i * .07, .4, m, 70) for i, m in enumerate((98, 95, 91, 88, 86, 83, 79))], .35, aus=.7)), 1.1, .18), wie="appear", dazu=-3)
    reihe("maeh", maeh, n=3, wie="alert")
    alb()
def alb():
    """Albtraum-Ecke: Kreide, richtig und falsch in der Pruefung, knarrende Dielen"""
    kr = lambda t, e: mix(q("karte", f"cardSlide{1 + e % 7}", .10, 2.1, .8, t, hi=9000, lo=1400), q("imp", "impactPlate_light_00%d" % (e % 3), .03, 1.9, .45, t))
    save("kreide", raum(mix(*[kr(t, e) for e, t in enumerate((0, .13, .22, .38, .47, .60, .76, .85, 1.0))]), .3, .05), wie="tippen")
    save("richtig", raum(mix(spiel(10, [(0, .5, 79, 90), (.11, .9, 84, 100)], .8, aus=.9), q("orch", "Triangle6-HitM_v1_rr1_Sum", .6, 1.2, .2, .11)), .6, .10), wie="bereit")
    save("falsch", raum(mix(q("orch", "Claves1_Hit_v3_rr1_Sum", .1, .62, .7), q("floete", "Wobble Fall", .55, .9, .55, .04, hi=2600), q("orch", "BDrumNewhit_v7_rr1_Sum", .3, 1.1, .5, .05)), .5, .08), wie="hoppla")
    reihe("diele", lambda i: raum(mix(q("rpg", f"creak{i + 1}", .32, [1.5, 1.35, 1.6][i], .8, an=.02, aus=.1), q("imp", f"impactWood_light_00{i}", .07, .9, .5)), .3, .06), n=3, wie="crate", dazu=-4)
    daunela(); tisch(); rodel(); sand()
def sand():
    """Herr Koernchen kommt und geht im Sand: es rieselt, und oben drueber klimpert die Spieluhr nach oben"""
    def s_(i):
        n = int(1.1 * SR); t = np.arange(n) / SR; z = np.random.default_rng(60 + i); korn = z.standard_normal(n) * (z.random(n) < .05 + .30 * np.exp(-((t - .28) / .20) ** 2)); e = np.minimum(1, t / .10) * np.exp(-np.maximum(0, t - .30) * 4.2)
        riesel = filt(filt(korn * e, 2600, "high"), 9000) * .55
        return raum(mix(riesel, q("m", "SWSH_Swoosh_OS_0%d" % (3 + i % 2), None, .8, .45), q("rpg", "cloth3", .3, .7, .35), spiel(10, [(.06 + k * .055, .5, m + i, 62 + 4 * k) for k, m in enumerate((77, 81, 84, 89, 93))], .34, aus=.7)), .9, .14)
    reihe("sand", s_, n=2, wie="aufsatz", dazu=-3)
def tisch():
    """Auf den Baldachin: Gardinenringe sausen ueber die Stange, der Laeufer rollt sich aus und wieder ein"""
    rg = lambda t, a, k, r: mix(*[q("imp", f"impactMetal_light_00{i % 5}", .05, r * (1.5 + .11 * (i % 4)), a * (.5 + .5 * np.sin(np.pi * (i + .5) / k)), t + .034 * i) for i in range(k)])
    reihe("gardine", lambda i: raum(mix(rg(0, .22, 17 + 2 * i, [1., .94, 1.07][i]), q("rpg", f"metalLatch", .10, 1.5, .25, .62), q("m", "WHSH_WhooshMedium_OS_01", None, [.95, .9, 1.][i], .5), q("rpg", f"cloth{i + 1}", .35, .9, .5, .05)), .7, .10), n=3, wie="whoosh")
    save("laeufer_auf", raum(mix(*[q("imp", f"impactSoft_medium_00{i % 5}", .12, 1.15 - .05 * i, .35 + .06 * i, .085 * i) for i in range(8)], q("rpg", "cloth4", .6, .62, .9), q("m", "WHSH_WhooshMedium_OS_01", None, .8, .5, .05)), .5, .08), wie="slam", dazu=-3)
    save("laeufer_plumps", raum(mix(q("imp", "impactSoft_heavy_001", .35, .72, 1.), q("rpg", "cloth2", .35, .8, .7, .02), q("imp", "impactWood_heavy_000", .12, .8, .25)), .5, .08), wie="slam", dazu=-2)
    save("laeufer_zu", raum(mix(*[q("imp", f"impactSoft_medium_00{i % 5}", .10, .85 + .05 * i, .5 - .03 * i, .125 * i) for i in range(10)], q("rpg", "cloth3", .8, .55, .8), q("rpg", "cloth1", .5, .7, .6, .7)), .5, .08), wie="slam", dazu=-5)
def rodel():
    """Kissenrennen: das Kissen saust ueber Satin, Plumps an der Wand, Schwung durch den Ring, Landung im Kissenberg, Startglocke"""
    st = np.concatenate([q("rpg", f"cloth{1 + i % 4}", .55, .70 + .05 * i, 1., an=.10, aus=.18) for i in range(7)]); wi = filt(np.random.default_rng(4).normal(0, .25, int(2.9 * SR)), (260, 1500), "band"); n = int(2.4 * SR); ue = int(.25 * SR); x = .55 * st[:n + ue] / (np.abs(st).max() + 1e-6) + .55 * wi[:n + ue] * (1 + .25 * np.sin(2 * np.pi * np.arange(n + ue) / SR * 1.25)); k = np.linspace(0, 1, ue); x[:ue] = x[:ue] * np.sqrt(k) + x[n:n + ue] * np.sqrt(1 - k); save("rodeln", x[:n], 1.5)
    reihe("rodel_bums", lambda i: raum(mix(q("imp", f"impactSoft_medium_00{i}", .20, .80, 1.), q("rpg", f"cloth{i + 1}", .30, 1.1, .6, .01)), .4, .07), n=3, wie="slam", dazu=-5)
    save("rodel_ring", mix(q("m", "WHSH_WhooshMedium_OS_01", None, 1.35, .9), q("rpg", "cloth2", .25, 1.5, .4)), wie="whoosh")
    reihe("rodel_hopp", lambda i: mix(q("imp", f"impactSoft_medium_00{i + 2}", .12, 1.25, .6), q("m", "WHSH_WhooshMedium_OS_01", None, 1.55 - .1 * i, .5, .02), q("rpg", f"cloth{i + 3}", .25, 1.25, .5, .03)), n=2, wie="whoosh")
    save("rodel_plumps", raum(mix(q("imp", "impactSoft_heavy_000", .45, .62, 1.), q("imp", "impactSoft_heavy_002", .35, .78, .6, .05), q("rpg", "cloth1", .6, .62, .9, .02), q("rpg", "cloth4", .7, .8, .5, .22)), .6, .10), wie="slam")
def _stimme(d, hz, form, hell=2400, luft=.25, gut=4., q_=None):
    """Eine Stimme aus einer gesungenen Aufnahme, Ton fuer Ton neu zusammengesetzt; hz(k) = Tonhoehe, k laeuft von 0 bis 1"""
    n = int(d * SR); t = np.arange(n) / SR; k = t / d; oo = roh("tier", "ooh"); o = np.where(np.abs(oo) > .1)[0]; kern = oo[o[0] + 1500:o[0] + 1500 + int(.16 * SR)]; kern = kern * np.hanning(len(kern)); hopp = len(kern) // 4; s = np.zeros(n + 3 * len(kern)); h = hz(k)
    for j in range(0, n, hopp): y = dreh(kern, float(h[min(j, n - 1)] / 330)); s[j:j + len(y)] += y[:len(s) - j]
    e = np.minimum(1, k / .08) * np.minimum(1, (1 - k) / .16); s = vokal(filt(s[:n], hell) * e, form, gut); b = q("tier", "breath", d, .8, 1., hi=3200, lo=350); b = np.pad(b, (0, max(0, n - len(b))))[:n] * e; return s + b * luft
def daunela():
    """Koenigin Daunela: gaehnt, schimpft, holt aus, schnarcht; dazu Kissen, Bettdecke und Matratze"""
    A_ = [(700, 1.), (1150, .7), (2500, .2)]; E_ = [(520, 1.), (1700, .7), (2500, .3)]
    save("daunela_gaehn", raum(_stimme(2.1, lambda k: 150 * (1 + .75 * np.sin(np.pi * np.minimum(1, k * 1.45)) ** 1.3 - .25 * k), A_, 2200, .5), 1.1, .18), wie="roar", dazu=-4)
    save("daunela_wut", raum(mix(zittern(_stimme(.34, lambda k: 250 + 130 * k, E_, 3200, .2), 24, .45), dly(zittern(_stimme(.52, lambda k: 430 - 190 * k ** 1.5, A_, 3200, .25), 26, .5), .30), q("imp", "impactSoft_heavy_001", .3, .8, .5, .30)), .9, .16), wie="roar", dazu=-3)
    save("daunela_hau", raum(mix(_stimme(.42, lambda k: 210 + 160 * np.sin(np.pi * k) ** 1.2, A_, 2600, .35), q("rpg", "cloth2", .35, .7, .6, .05), q("m", "SWSH_Swoosh_OS_02", None, .6, .5, .10)), .6, .12), wie="throw", dazu=-1)
    save("daunela_autsch", raum(mix(_stimme(.62, lambda k: 520 - 250 * k + 26 * np.sin(k * 30), E_, 3400, .2), q("m", BOING + "3", .5, .7, .45), q("imp", "impactSoft_heavy_002", .3, .7, .9)), .9, .16), wie="roar", dazu=-3)
    n = int(2.2 * SR); t = np.arange(n) / SR; r = np.random.default_rng(5); sä = (np.maximum(0, np.sin(2 * np.pi * (27 * t - 2.2 * t * t))) ** 3) * np.exp(-((t - .62) / .34) ** 4); schn = vokal(filt(r.standard_normal(n), 1800) * sä, [(420, 1.), (980, .6), (1900, .25)], 3.); pf = np.exp(-((t - 1.62) / .30) ** 4); f = np.cumsum(880 - 260 * np.clip((t - 1.3) / .7, 0, 1)) / SR
    save("daunela_schnarch", raum(mix(schn * .9, np.sin(2 * np.pi * f) * pf * .10, filt(r.standard_normal(n), 2600) * pf * .05), .8, .14), wie="gaehn", dazu=-4)
    reihe("kissen", lambda i: raum(mix(q("imp", f"impactSoft_heavy_00{i}", .28, [.85, .78, .92][i], .9), q("rpg", f"cloth{i + 1}", .28, .9, .6, .01), q("m", f"SWSH_Swoosh_OS_0{i + 3}", None, 1.2, .25)), .4, .06), n=3, wie="land")
    save("decke", raum(mix(q("rpg", "cloth3", .5, .55, .9), q("rpg", "cloth4", .5, .6, .7, .18), q("m", "WHSH_WhooshMedium_OS_01", None, .55, .8), q("imp", "impactSoft_heavy_000", .3, .6, .6, .05)), .6, .10), wie="slam", dazu=-3)
    save("matratze", raum(mix(q("imp", "impactSoft_heavy_001", .35, .6, 1.), q("m", BOING + "2", .5, .55, .55, .02), q("rpg", "creak2", .3, .7, .4, .04), q("rpg", "cloth1", .3, .7, .5)), .6, .10), wie="slam", dazu=-2)
def aqua():
    """Aquarialand: Schwimmen, Blubberhupe, Muscheln, Gummi, Pumpen, Wasserorgel"""
    bl = lambda i, r, g, t, **k: q("nass", f"bubble_0{1 + i % 3}", None, r, g, t, **k); sp = lambda i, r, g, t, **k: q("nass", f"splash_{i:02d}", None, r, g, t, **k)
    save("delfin", raum(mix(sp(5, .95, .9, 0), sp(12, 1.3, .4, .05), q("m", "WHSH_WhooshMedium_OS_01", None, (1., 1.5), .6, .02), q("floete", "Quick Rise", .30, 1.25, .10, .03, hi=3200)), .5, .08), wie="jump3")
    reihe("stoss", lambda i: mix(filt(q("m", f"SWSH_Swoosh_OS_0{i + 1}", None, .62 + .05 * i, 1.), 2600), filt(sp((3, 6, 9)[i], .75, .8, .01), 3000), bl(i, 1.1, .45, .06), bl(i + 1, 1.5, .3, .13)), n=3, wie="dash")
    reihe("drehung", lambda i: mix(filt(q("m", f"SWSH_Swoosh_OS_0{i + 4}", None, .8, .9), 3400), filt(q("m", f"SWSH_Swoosh_OS_0{i + 2}", None, .9, .6, .14), 3400), *[bl(k, 1.2 + .2 * k, .3, .05 + .07 * k) for k in range(4)]), n=2, wie="throw")
    reihe("blubb", lambda i: mix(bl(i, (1.1, 1.35, .95)[i], .9, 0), bl(i + 1, (1.6, 1.2, 1.5)[i], .5, (.11, .16, .09)[i])), n=3, wie="plopp")
    reihe("schwimmzug", lambda i: filt(mix(sp((1, 2, 4)[i], .62, .8, 0, an=.03), q("m", f"SWSH_Swoosh_OS_0{i + 1}", None, .5, .5, 0, an=.03)), 1500), n=3, wie="rutsch")
    def hupe_(i):      # Ballhupe: gestopftes Blech im tiefen Register, Gummi quetscht vorher, Luft zischt danach
        f = (55, 56, 54)[i]; a = spiel(DAEMPF, [(.02, .16, f, 118), (.24, .24, f - 3, 122)], .8, aus=.12); b = spiel(66, [(.02, .16, f, 110), (.24, .24, f - 3, 116)], .55, aus=.12); x = np.tanh(2.2 * mix(a, b)); x = filt(filt(x, 3600), 260, "high")
        return raum(mix(vokal(x, [(700, 1.), (1250, .8), (2600, .25)], 3.) * .9, x * .35, q("rpg", "cloth2", .10, 1.5, .25), *[bl(k, 1. + .17 * k, .34, .10 + .09 * k) for k in range(5)]), .5, .10)
    reihe("hupe", hupe_, n=3, wie="ente", dazu=-1)
    sh = lambda n, r, g, t, d=.3: q("imp", n, d, r, g, t)
    save("muschel_auf", raum(mix(q("rpg", "creak1", .34, 1.15, .7), sh("impactPlate_medium_001", .62, .5, .02), bl(0, 1., .6, .12), bl(2, 1.4, .5, .22), spiel(HARFE, [(.16, .6, 74, 70), (.22, .8, 81, 74)], .25, aus=.6)), .7, .14), wie="tuer", dazu=4)
    save("muschel_zu", raum(mix(sh("impactPlate_heavy_001", .62, 1., 0), sh("impactWood_heavy_001", .5, .7, .01), bl(1, .9, .5, .05)), .6, .10), wie="crate")
    save("qualle", raum(mix(spiel(VIB, [(0, .5, 69, 80), (.07, .7, 76, 84), (.14, .9, 81, 76)], .6, aus=1.), bl(2, 1.3, .35, .02)), 1.0, .20), wie="bereit", dazu=-3)
    save("anemone", mix(filt(sp(8, 1.5, .8, 0), 3600), q("imp", "impactSoft_medium_003", .16, 1.3, .7), bl(0, 1.7, .4, .05)), wie="gelee", dazu=-4)
    save("brennt", raum(mix(q("nass", "splash_10", .25, 1.9, .5, lo=900), q("a", "metal_04", .2, 2.6, .18), spiel(PIZZ, [(0, .2, 62, 110), (.03, .2, 61, 110)], .6, aus=.3)), .4, .08), wie="hurt", dazu=-3)
    reihe("perle", lambda i: raum(mix(sh("impactGlass_light_00%d" % i, 1.3 + .1 * i, .4, 0, .2), spiel(CEL, [(.005, .5, 84 + 2 * i, 88)], .6, aus=.7)), .7, .14), n=3, wie="coin", dazu=-2)
    save("plustern", mix(q("rpg", "cloth3", .4, 1.4, .3), vokal(filt(rng.standard_normal(int(.42 * SR)) * np.linspace(.2, 1, int(.42 * SR)) ** 2, 2600), [(500, 1.), (1100, .6)], 3.) * .5, filt(q("m", BOING + "2", .45, (.7, 1.5), .8, .02), 3000)), wie="gelee", dazu=-3)
    save("knarz", raum(mix(filt(q("rpg", "creak1", 1.1, .62, 1.), 2400), filt(q("rpg", "creak3", 1.0, .55, .6, .25), 2000), bl(1, .7, .4, .1)), .9, .14), wie="muschel_auf", dazu=-2)
    save("truhe_zu", raum(mix(sh("impactWood_heavy_001", .42, 1., 0, .8), sh("impactPlate_heavy_001", .38, .5, .01, .9), bl(2, .6, .7, .06), bl(0, .8, .5, .18)), 1.0, .2), wie="muschel_zu", dazu=3)
    save("atem_ein", raum(mix(filt(rng.standard_normal(int(2.1 * SR)) * .5, 900) * np.interp(np.linspace(0, 2.1, int(2.1 * SR)), [0, .9, 2.1], [0, 1, 0]), bl(0, .45, .25, .5), bl(1, .4, .25, 1.1)), 2.3, .12), wie="muschel_auf", dazu=-2)
    save("atem_aus", raum(mix(filt(rng.standard_normal(int(2.9 * SR)) * .5, 1400) * np.interp(np.linspace(0, 2.9, int(2.9 * SR)), [0, .15, 2.9], [0, 1, 0]), *[bl(k, .42 + .1 * (k % 4), .8, .12 + k * .22) for k in range(11)]), 3.1, .14), wie="muschel_zu", dazu=0)
    reihe("quietsch", lambda i: raum(mix(q("holz", "wood_squeak_0%d" % (1 + i % 2), .42, 1.75 + .22 * i, .9, hi=6500, lo=420), bl(i, .4, .25, .08)), .45, .10), n=3, wie="muschel_auf", dazu=-3)
    reihe("rascheln", lambda i: raum(mix(*[filt(q("imp", f"footstep_grass_00{(i + k) % 4}", .05 + k * .09, .62 + .07 * k, .8 - .12 * k), 2600) for k in range(5)], q("rpg", f"cloth{i + 1}", .10, .8, .5), bl(i, .9, .4, .04)), .5, .12), n=3, wie="anemone", dazu=2)
    reihe("gummi", lambda i: raum(mix(filt(q("m", BOING + str(1 + i), .30, (1.0, 1.15, .9)[i], .7), 3200), sh("impactSoft_heavy_00%d" % i, .9, .9, 0, .25)), .3, .05), n=3, wie="bounce", dazu=-3)
    save("einlochen", raum(mix(sh("impactWood_medium_002", .8, .8, 0), *[sh("impactWood_light_00%d" % (k % 3), .9 - .05 * k, .5 - .08 * k, .10 + .09 * k, .14) for k in range(5)], spiel(GLOCK, [(.34, .5, 84, 80), (.44, .7, 91, 84)], .35, aus=.8)), .6, .10), wie="bereit")
    save("schnapp", mix(sh("impactPlank_medium_001", 1.35, .9, .03, .14), q("mech", "Ratchet Muted 4", .05, 1.4, .5), q("rpg", "metalClick", .10, .9, .5, .03)), wie="klammer")
    save("ventil", raum(mix(q("rpg", "metalLatch", .3, .7, .7), q("rpg", "creak3", .5, .8, .5, .05), q("nass", "loop_water_02", .8, .7, .5, .12, an=.15, hi=2400)), .7, .14), wie="switch", dazu=-2)
    save("flut", raum(mix(q("nass", "loop_water_01", 2.6, .62, 1., an=.5, aus=.45, hi=2200), q("nass", "loop_bubbles_02", 2.4, .8, .6, .1, an=.4, aus=.4, hi=3000)), .9, .15), wie="rutsch", dazu=4)
    save("sog", raum(mix(filt(q("m", "WHSH_WhooshMedium_OS_02", None, (.5, .8), 1.), 1800), q("nass", "loop_bubbles_1", .9, 1.3, .6, .1, an=.1, hi=3600)), .6, .12), wie="whoosh", dazu=1)
    save("wirft_zurueck", raum(mix(spiel(GLOCK, [(0, .8, 88, 110), (.0, .8, 95, 90)], .55, aus=1.), sh("impactBell_heavy_000", 1.5, .5, 0, .6), filt(q("m", "SWSH_Swoosh_OS_02", None, 1.2, .6, .02), 5000)), .9, .18), wie="bereit", dazu=3)
    save("zisch", mix(q("nass", "loop_bubbles_1", 1.1, 1.9, .9, an=.02, aus=.5), filt(rng.standard_normal(int(.9 * SR)) * np.exp(-T(.9) * 4), 1500, "high") * .18), wie="brause", dazu=-3)
    save("magnet", raum(mix(sh("impactMetal_heavy_001", .7, 1., 0, .4), sh("impactPlate_heavy_002", .8, .6, .01, .3), sh("impactGlass_heavy_001", .7, .3, .01, .3)), .6, .1), wie="slam", dazu=-2)
    save("zahnrad", mix(*[sh("impactWood_medium_00%d" % (k % 4), 1.1, .6 if k % 3 else .9, .11 * k, .1) for k in range(6)], q("mech", "Ratchet Muted 4", .5, .6, .3)), wie="ratchet", dazu=1)
    # Die Wasserorgel: gesampelte Pfeifenorgel, unten Luftblasen; zwoelf Toene C4..H4, das Spiel stimmt sie um
    for i, nm in enumerate(("tief", "mitte", "hoch")): save("wasserorgel_" + nm, raum(mix(spiel(19, [(0, .55, 48 + 12 * i, 104), (0, .55, 55 + 12 * i, 84), (0, .55, 60 + 12 * i, 90)], .8, aus=.7), bl(i, .8 + .25 * i, .22, 0), filt(q("nass", "loop_bubbles_1", .6, .9 + .2 * i, .22, 0, an=.05), 2600)), 1.5, .22), wie="orgelton")
    save("taucherglocke", raum(mix(sh("impactBell_heavy_002", .5, 1., 0, 1.2), spiel(14, [(0, 2.2, 55, 90)], .5, aus=1.8)), 1.8, .24), wie="glocke")
def unter():
    """Unter Wasser: dumpfes Rauschen, ferne Pumpe, ab und zu steigen Blasen auf. Ohne hoerbare Naht"""
    n = int(25 * SR); w = roh("nass", "loop_water_03"); w = np.tile(w, 1 + n // len(w))[:n]; a = filt(filt(np.interp(np.arange(0, n * .45, .45)[:n], np.arange(n), w), 420, o=3), 50, "high"); b = filt(np.interp(np.arange(0, n * .6, .6)[:n], np.arange(n), np.roll(w, n // 3)), 420, o=3); st = np.stack([a / np.abs(a).max(), b / np.abs(b).max()], 1) * .5
    r = np.random.default_rng(8); t = r.uniform(.3, 1.)
    while t < 23.5:
        i = r.integers(3); g = r.uniform(.05, .22); p = r.uniform(.15, .85)
        for k in range(r.integers(2, 6)): h = q("nass", f"bubble_0{1 + (i + k) % 3}", None, r.uniform(.9, 1.7), g * r.uniform(.5, 1), hi=3000); j = int((t + k * r.uniform(.07, .16)) * SR); m = min(len(h), n - j); st[j:j + m, 0] += h[:m] * (1 - p); st[j:j + m, 1] += h[:m] * p
        t += r.uniform(.8, 2.6)
    save("amb_unter", st, 22, 3, wie="amb_sea", dazu=-1)
def okt():
    """Oktavia und ihre Wasserorgel: gesampelte Kirchenorgel, Tuba, Blasen; die Arme klatschen wie nasses Gummi"""
    sh = lambda n, r, g, t=0, aus=.3: q("imp", n, None, r, g, t, aus=aus); bl = lambda i, r=1., g=.5, t=0: q("nass", f"bubble_0{1 + i % 3}", None, r, g, t); rausch = lambda d, f, kind="low": filt(rng.standard_normal(int(d * SR)) * .5, f, kind)
    save("okt_ton", raum(mix(spiel(19, [(0, .55, 74, 104), (0, .55, 86, 66)], .75, aus=.5), spiel(114, [(0, .5, 74, 112)], .8, aus=.8), bl(1, 1.5, .18, 0)), 1.0, .18), wie="bereit", dazu=3)
    save("horn_luft", raum(mix(rausch(.55, 1500) * np.interp(np.linspace(0, .55, int(.55 * SR)), [0, .40, .55], [0, 1, .2]) * 1.2, filt(q("rpg", "creak1", .45, .8, .5), 1800), bl(0, .6, .35, .2)), .7, .14), wie="whoosh", dazu=-3)
    save("horn_ton", raum(mix(spiel(58, [(0, .7, 62, 116), (0, .7, 50, 100)], .9, aus=.4), spiel(19, [(0, .7, 62, 100), (0, .7, 69, 80)], .5, aus=.5), filt(q("nass", "loop_bubbles_1", .7, 1.1, .4, .05, an=.05), 2600)), 1.1, .2), wie="tusch" if os.path.exists("assets/audio/tusch.ogg") else "glocke", dazu=-2)
    save("horn_zu", raum(mix(filt(q("m", BOING + "1", .4, (.9, .45), 1.), 2400), spiel(58, [(0.04, .35, 50, 110), (.04, .35, 51, 100)], .8, aus=.2), sh("impactPlate_heavy_001", .5, .8, 0, .5), bl(0, .5, .6, .15), bl(2, .7, .5, .28)), .9, .16), wie="slam", dazu=-2)
    save("horn_frei", raum(mix(q("rpg", "cloth3", .05, .7, .4), filt(q("m", BOING + "2", .35, (.6, 1.6), .7), 3000), spiel(58, [(.18, .5, 57, 112)], .8, aus=.3), *[bl(k, .6 + .15 * k, .5, .1 + .07 * k) for k in range(5)]), .9, .16), wie="bounce", dazu=1)
    save("ton_frueh", raum(mix(spiel(58, [(0, .14, 46, 100), (0, .14, 47, 96)], .8, aus=.12), filt(q("m", BOING + "3", .2, .8, .4), 2200)), .4, .08), wie="leer", dazu=3)
    save("ton_zurueck", raum(mix(spiel(114, [(0, .5, 74, 120), (.05, .5, 81, 116), (.10, .9, 86, 118)], .9, aus=1.), spiel(19, [(0, .5, 62, 104), (0, .5, 69, 90)], .35, aus=.4), sh("impactBell_heavy_000", 1.2, .5, 0, .8), filt(q("m", "SWSH_Swoosh_OS_02", None, (.8, 1.5), .8, .02), 5000), bl(1, 1.2, .4, .05)), 1.0, .2), wie="bereit", dazu=5)
    reihe("pfeifen", lambda i: raum(mix(*[spiel(19, [(k * .06, .28, 62 + [0, 3, 7, 10, 12][(k + i) % 5] + 12 * (k > 2), 92)], .55, aus=.3) for k in range(5)], filt(q("nass", "loop_bubbles_1", .6, 1.5, .3, .05, an=.05), 4000)), .9, .18), n=3, wie="glocke", dazu=-3)
    save("strudel", raum(mix(q("nass", "loop_water_01", 3.2, (.5, .75), 1., an=.8, aus=.8, hi=1800), q("nass", "loop_bubbles_02", 3.0, (.6, 1.0), .7, .2, an=.6, aus=.6, hi=2600), rausch(3.2, 260) * np.sin(np.linspace(0, np.pi, int(3.2 * SR))) * 1.5), 1.0, .16), wie="rutsch", dazu=5)
    save("orgel_aus", raum(mix(spiel(19, [(0, 1.5, 50, 110), (0, 1.5, 57, 100), (0, 1.5, 62, 100), (0, 1.5, 65, 96)], 1., aus=.5, bieg=[(0, 0), (.3, 0), (1.6, -1.)]), rausch(1.9, 1100) * np.interp(np.linspace(0, 1.9, int(1.9 * SR)), [0, .3, 1.2, 1.9], [0, .9, .6, 0]), *[bl(k, .45 + .06 * k, .5, .9 + .11 * k) for k in range(7)]), 1.4, .2), wie="slam", dazu=2)
    cl = lambda lo, n, d, t=0, v=112: spiel(19, [(t, d, lo + k, v) for k in range(n)], .8, aus=.5)
    save("oktavia_autsch", raum(mix(cl(66, 7, .5), cl(48, 5, .35, .12), filt(q("m", BOING + "2", .5, (1.3, .6), .8), 3000), sh("impactSoft_heavy_001", .7, .9, 0, .3), *[bl(k, .8 + .1 * k, .5, .1 + .06 * k) for k in range(6)]), 1.1, .2), wie="slam", dazu=1)
    save("oktavia_wut", raum(mix(cl(38, 4, 1.2, 0, 118), cl(50, 4, 1.0, .22, 114), cl(62, 5, .8, .44, 118), sh("impactWood_heavy_001", .42, 1., .44, .7), rausch(1.3, 200) * 1.6 * np.linspace(.2, 1, int(1.3 * SR))), 1.6, .24), wie="slam", dazu=2)
    save("rohr_blubbern", raum(mix(q("nass", "loop_bubbles_02", 1.2, (.55, .95), 1., an=.25, aus=.3, hi=2200), *[bl(k, .40 + .05 * k, .6, .10 * k) for k in range(9)], sh("impactPlate_heavy_002", .5, .3, .3, .4)), .8, .16), wie="anemone", dazu=4)
    reihe("arm_raus", lambda i: raum(mix(filt(q("m", BOING + str(1 + i), .6, (.45, .9), .9), 1800), q("nass", "loop_water_02", .7, .7, .8, an=.05, aus=.4, hi=2400), bl(i, .5, .6, .1), bl(i + 1, .6, .5, .25)), .7, .14), n=3, wie="whoosh", dazu=2)
    reihe("arm_hol", lambda i: raum(mix(filt(q("m", "WHSH_WhooshMedium_OS_02", None, (.5, .9), 1.), 1500), filt(q("rpg", "creak3", .6, .5 + .08 * i, .5, .05), 1600)), .6, .12), n=3, wie="whoosh", dazu=0)
    reihe("arm_schlag", lambda i: raum(mix(sh("impactSoft_heavy_00%d" % i, .55, 1.2, 0, .5), sh("impactPunch_heavy_00%d" % i, .6, .9, .005, .4), rausch(.5, 320) * np.exp(-T(.5) * 9) * 1.8, bl(i, .5, .7, .06), bl(i + 2, .8, .5, .14)), .8, .16), n=3, wie="slam", dazu=0)
    reihe("arm_autsch", lambda i: raum(mix(filt(q("m", BOING + str(3 - i), .5, (1.5, .8), 1.), 3400), sh("impactSoft_heavy_001", .9, .8, 0, .25), bl(i, 1.1, .5, .06)), .5, .10), n=3, wie="bounce", dazu=2)
    save("pumpen", raum(mix(*[sh("impactPlate_heavy_00%d" % (k % 3), .5, .8 * (1 - .07 * k), sum(.42 * .80 ** j for j in range(k)), .12) for k in range(9)], rausch(3.4, 220) * np.interp(np.linspace(0, 3.4, int(3.4 * SR)), [0, 1.6, 2.6, 3.4], [0, 1.6, 1.2, 0]), q("nass", "loop_water_01", 3.2, (.5, .9), .9, .3, an=1.2, aus=.9, hi=2400), q("nass", "loop_bubbles_02", 2.8, (.6, 1.1), .9, .6, an=.8, aus=.7, hi=3200)), 1.2, .16), wie="rutsch", dazu=6)
    save("schief", raum(mix(spiel(19, [(0, .3, 61, 112), (0, .3, 62, 108), (0, .3, 67, 90)], .9, aus=.2), spiel(114, [(0, .3, 73, 100), (0.02, .3, 74, 100)], .6, aus=.4)), .6, .12), wie="leer", dazu=5)
def rak():
    """Der Leuchtturm verraet sich: er brummt, klappt Flossen aus, startet, hustet und faellt wieder hin. In Miras Kueche klirrt dabei das Geschirr"""
    sh = lambda n, r, g, t=0, aus=.3: q("imp", n, None, r, g, t, aus=aus); N = lambda d: int(d * SR); rausch = lambda d, f, kind="low": filt(rng.standard_normal(N(d)) * .5, f, kind); huell = lambda d, x, y: np.interp(np.linspace(0, d, N(d)), x, y)
    tassen = lambda n, d, g, seed, t=0: mix(*[sh("impactGlass_light_00%d" % k, r_, g * v, t + a, .25) for r0 in [np.random.default_rng(seed)] for k, r_, v, a in zip(r0.integers(0, 5, n), r0.uniform(.8, 1.5, n), r0.uniform(.3, 1., n), np.sort(r0.uniform(0, d, n)))])
    save("turm_brumm", raum(mix(rausch(6, 95) * huell(6, [0, 2, 5, 6], [0, 2.6, 3.2, 0]), spiel(19, [(0, 5.4, 26, 96), (.4, 5.0, 33, 84), (1.6, 3.8, 38, 70)], .9, aus=.5), tassen(26, 4.6, .16, 3, .8)), 1.2, .2), wie="roar", dazu=-4)
    reihe("turm_klappe", lambda i: raum(mix(q("rpg", "creak%d" % (1 + i), .5, .55, .8), sh("impactPlate_heavy_00%d" % i, .5, 1., .34, .6), sh("impactMetal_heavy_00%d" % i, .6, .6, .36, .6), rausch(.5, 2600, "high") * huell(.5, [0, .05, .5], [0, .5, 0]), rausch(.9, 200) * huell(.9, [0, .36, .40, .9], [0, .3, 2.4, 0])), .9, .2), n=3, wie="slam", dazu=-1)
    sc = mix(rausch(8.5, 130) * huell(8.5, [0, .25, 1.2, 7.5, 8.5], [0, 3.6, 2.8, 3.4, 0]), filt(rausch(8.5, 900), 180, "high") * huell(8.5, [0, .2, 1.4, 7.5, 8.5], [0, 1.6, .9, 1.2, 0]), rausch(8.5, 5200, "high") * huell(8.5, [0, .15, 1.0, 8.5], [0, .30, .10, 0]), *[spiel(11, [(.15 + k * .13, .3, (74, 78, 81, 86, 90, 93)[(k * 5 + k // 6) % 6], 52 + (k * 7) % 18)], .14, aus=.5) for k in range(56)])
    save("triebwerk", raum(sc, 1.4, .2), wie="roar", dazu=1)
    puff = lambda t, g, d=.30: mix(dly(rausch(d, 420) * huell(d, [0, .02, d], [0, 3.4 * g, 0]), t), dly(rausch(d, 1800, "high") * huell(d, [0, .03, d], [0, .34 * g, 0]), t), spiel(58, [(t, d * .7, 34, int(96 * g) + 18)], .5 * g, aus=.1))
    save("triebwerk_hust", raum(mix(puff(0, 1.), puff(.42, .8), puff(.72, .9), puff(1.5, .75), puff(1.78, .5), dly(spiel(58, [(0, .8, 36, 104)], .8, aus=.2, bieg=[(0, 0), (.15, 0), (.9, -7)]), 2.35), dly(rausch(1.1, 2400, "high") * huell(1.1, [0, .1, 1.1], [0, .30, 0]), 2.35)), .9, .18), wie="roar", dazu=-2)
    save("turm_rumms", raum(mix(sh("impactPlate_heavy_001", .34, 1.3, 0, .9), sh("impactMining_001", .4, 1.3, .01, .8), sh("impactWood_heavy_001", .45, 1.0, .02, .6), rausch(1.8, 105) * huell(1.8, [0, .01, 1.8], [0, 5.5, 0]), rausch(1.6, 700) * huell(1.6, [0, .05, 1.6], [0, .8, 0]), tassen(44, 1.5, .34, 7, .06), sh("impactGlass_medium_001", .9, .4, 1.75, .4), *[sh("impactGlass_light_001", 1.1 + .05 * k, .30 * .8 ** k, 1.95 + sum(.16 * .8 ** j for j in range(k)), .1) for k in range(8)]), 1.5, .2), wie="slam", dazu=4)
    save("steinwand", raum(mix(filt(rausch(2.6, 760), 160, "high") * huell(2.6, [0, .15, 2.2, 2.4, 2.6], [0, 2.2, 1.9, .4, 0]) * (1 + .5 * np.sin(np.cumsum(huell(2.6, [0, 2.6], [70, 48])) / SR * 2 * np.pi)), rausch(2.6, 110) * huell(2.6, [0, .2, 2.3, 2.6], [0, 2., 1.8, 0]), q("rpg", "creak2", 1.2, .45, .5, .4), sh("impactMining_002", .5, 1.1, 2.3, .6), sh("impactPlate_heavy_002", .4, .5, 2.32, .5)), 1.3, .24), wie="slam", dazu=-1)
    save("hebel", raum(mix(q("rpg", "creak3", 1.0, (.7, 1.0), .9), *[sh("impactMetal_light_00%d" % (k % 3), .9, .5, .12 * k, .06) for k in range(7)], sh("impactPlate_medium_001", .7, 1., .92, .4), sh("impactBell_heavy_001", .8, .28, .94, .9)), .9, .2), wie="switch", dazu=3)
    save("licht_welle", raum(mix(spiel(8, [(k * .085, 1.4, m, 74 + k * 2) for k, m in enumerate((62, 66, 69, 74, 76, 78, 81, 86, 88, 90, 93, 98))], .9, aus=1.6), spiel(46, [(k * .085 + .02, 1.6, m - 12, 70 + k * 2) for k, m in enumerate((62, 66, 69, 74, 76, 78, 81, 86, 88, 90, 93, 98))], .6, aus=1.6), spiel(92, [(.3, 2.0, m, 84) for m in (62, 69, 74, 78)], .5, aus=1.4), rausch(1.6, 5000, "high") * huell(1.6, [0, 1.0, 1.6], [0, .16, 0])), 2.4, .34), wie="light_on", dazu=1)
    save("flosse_faellt", raum(mix(q("rpg", "creak1", 1.2, (.6, .9), .9), sh("impactPlate_heavy_000", .5, 1.3, 1.25, .8), sh("impactPlate_medium_002", .55, .9, 1.27, .8), dly(rausch(.7, 160) * huell(.7, [0, .02, .7], [0, 3.2, 0]), 1.25), *[sh("impactPlate_light_00%d" % (k % 3), .6 + .05 * k, .6 * .7 ** k, 1.5 + sum(.17 * .78 ** j for j in range(k)), .2) for k in range(7)]), 1.0, .18), wie="slam", dazu=1)
    reihe("haemmern", lambda i: raum(mix(sh("impactMetal_medium_00%d" % i, 1.0 + .06 * i, 1., 0, .2), sh("impactWood_medium_00%d" % i, .8, .5, 0, .2)), .7, .16), n=3, wie="switch", dazu=1)
def _stereo(n, ab, d):
    f = os.path.join(ROH, "m__" + n + ".ogg")
    if not os.path.exists(f): subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", str(ab), "-i", os.environ["AUFN"] + "/meta/corpora/oculus-audio-pack/ogg/" + n + ".ogg", "-t", str(d), "-ar", str(SR), "-c:a", "libvorbis", "-q:a", "4", f], check=True)
    return filt(np.frombuffer(subprocess.run(["ffmpeg", "-loglevel", "error", "-i", f, "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout, np.float32).astype(float).reshape(-1, 2), 90, "high")
def kulisse():
    """Meer und Voegel, ohne hoerbare Naht"""
    x = _stereo("WATRWave_OceanWaves_LOOP_01", 0, 31); save("amb_sea", x[:int(30.5 * SR)], 27, 3)
    y = _stereo("WINDVege_LightWindTreesBirds_LOOP_01", 8, 31)[:int(30.5 * SR)]; r = np.random.default_rng(5); y = y / np.abs(y).max() * .6
    for t, n, g, w in ((3.5, 1, .5, .25), (12.5, 2, .45, .75), (21.5, 3, .5, .4)): h = q("m", f"AMBForst_ForestBirds_OS_0{n}", None, 1., g, an=.1); i = int(t * SR); y[i:i + len(h), 0] += h * (1 - w); y[i:i + len(h), 1] += h * w
    save("amb_birds", y, 27, 3)
TEILE = [traum, aqua, okt, rak, unter, cyber, kulisse, schritte, springen, finden, bedienung, kaputt, n0l1, zirkus]
def lauf(f): f(); return f.__name__
if __name__ == "__main__":
    nur = [globals()[n] for n in sys.argv[1:]]
    with Pool(4) as p: print(p.map(lauf, nur or TEILE, chunksize=1))
