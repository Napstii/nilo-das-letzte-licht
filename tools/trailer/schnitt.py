"""Schneidet den Trailer: Bilder aus dreh.sh, Schrift, Logo, Geraeusche und Musik.   python3 tools/trailer/schnitt.py <ordner mit den Einstellungen> <musik.wav> <ziel.mp4>  [PRUEF=1: kleine Fassung mit Standbildern statt fehlender Einstellungen]"""
import os, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import zeiten as z
HIER = os.path.dirname(os.path.abspath(__file__)); WURZEL = os.path.join(HIER, "../.."); FPS, SR = 30, 48000; B, H, RAND = 1920, 816, 132
quelle, musik, ziel = sys.argv[1:4]; T, D = z.T, z.TD
PAPIER, TINTE, GOLD = (237, 227, 201), (33, 31, 36), (255, 199, 107)

# ---------------------------------------------------------------- Schnittliste: Einstellung und wo sie anfaengt
def folge(ab, schlag, teile):
    r = []
    for n, k in teile: r.append((ab, n)); ab += k * schlag
    return r
A = z.A_TAKT * 4
LISTE = [(0, "i01"), (z.A0 + A, "i02"), (z.A0 + 2 * A, "i03"), (z.A0 + 3 * A, "i04"), (z.AUFZIEHEN, "i05")]
LISTE += folge(z.B0, T, [("i06", 4), ("i07", 4), ("i08", 4), ("s01", 4)]) + folge(z.C1, T, [("s02", 6), ("s03", 4), ("s04", 4), ("s05", 2)])
LISTE += folge(z.C2, T, [("z01", 6), ("z02", 4), ("z03", 4), ("z04", 2)]) + folge(z.C3, T, [("c01", 6), ("c02", 4), ("c03", 4), ("c04", 2)]) + [(z.R0, "c05")]
LISTE += folge(z.D0, D, [("s06", 4), ("i10", 2), ("s07", 2), ("z05", 4), ("c06", 2), ("i11", 2), ("c07", 4), ("z06", 2), ("s08", 2), ("i12", 4), ("z07", 2), ("c08", 2)])
LISTE += [(z.STILLE, None), (z.E1, "i13"), (z.E1 + 4 * z.TE1, "i14"), (z.E2, "i15"), (z.E2 + 12 * z.TE, "i16"), (z.E2 + 20 * z.TE, "i17"), (z.SCHLUSS, "i18")]
N = round(z.ENDE * FPS); AN = [round(t * FPS) for t, _ in LISTE] + [N]
# Auf- und Abblenden: Zeit und Helligkeit
HELL = [(0, 0), (.5, 0), (2.2, 1), (z.AUFZIEHEN - .45, 1), (z.AUFZIEHEN - .02, 0), (z.AUFZIEHEN + .5, 1), (z.STILLE, 1), (z.STILLE + .001, 0), (z.E1, 0), (z.E1 + 1.1, 1), (z.ENDE - 1.3, 1), (z.ENDE - .15, 0), (z.ENDE, 0)]

# ---------------------------------------------------------------- Schrift
def font(n, g): return ImageFont.truetype(os.path.join(WURZEL, "assets/fonts", n + ".ttf"), g)
def schrift(t, f, farbe, rand=0, schatten=10, sperr=0):
    """Text als Bild mit Alpha: weicher Schatten, darunter Tintenrand wie im Spiel"""
    S = 2; f = f.font_variant(size=f.size * S); br = [f.getlength(q) + sperr * S for q in t] if sperr else None; w = int(sum(br) if sperr else f.getlength(t)) + 160 * S; h = int(f.size * 1.5) + 80 * S
    def male(fuell, r):
        m = Image.new("L", (w, h)); d = ImageDraw.Draw(m); x = 80 * S; y = 40 * S
        if not sperr: d.text((x, y), t, fuell, f, stroke_width=r)
        else:
            for q, l in zip(t, br): d.text((x, y), q, fuell, f, stroke_width=r); x += l
        return m
    kern = male(255, 0); aussen = male(255, rand * S) if rand else kern; sch = aussen.filter(ImageFilter.GaussianBlur(schatten * S))
    a = np.asarray(kern, float) / 255; o = np.asarray(aussen, float) / 255; s = np.clip(np.asarray(sch, float) / 255 * 1.15, 0, 1) * .55
    unter = np.maximum(o * .9, s) if rand else s; al = a + unter * (1 - a); rgb = (np.array(farbe) * a[..., None] + np.array(TINTE) * (unter * (1 - a))[..., None]) / np.maximum(al, 1e-4)[..., None]
    im = Image.fromarray(np.dstack([rgb, al * 255]).clip(0, 255).astype(np.uint8), "RGBA").resize((w // S, h // S), Image.LANCZOS); return np.asarray(im, np.float32)
def setze(bild, t, x, y, k=1.0, mitte=True, zeile=None):
    """zeile: 0..1 je Spalte sichtbar (Wischer), k: Deckkraft"""
    h, w = t.shape[:2]; x = int(round(x - (w / 2 if mitte else 80))); y = int(round(y - h / 2)); x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + w, B), min(y + h, H); q = t[y0 - y:y1 - y, x0 - x:x1 - x]; a = q[..., 3:] / 255 * k
    if zeile is not None: a = a * zeile[None, x0 - x:x1 - x, None]
    bild[y0:y1, x0:x1] = bild[y0:y1, x0:x1] * (1 - a) + q[..., :3] * a
def glatt(t, a, b): k = np.clip((t - a) / (b - a), 0, 1); return k * k * (3 - 2 * k)
HAND = font("PatrickHand", 50)
SAETZE = [(z.A0 + .9, z.A0 + A - .25, "Jeden Abend macht Mira die Lampe im Leuchtturm an."), (z.A0 + A + .35, z.A0 + 2 * A - .2, "Den kleinen Nilo hat sie selbst gebaut."), (z.A0 + 2 * A + .35, z.A0 + 3 * A - .2, "Vorgestern ist sie mit dem Boot rausgefahren."), (z.A0 + 3 * A + 2.35, z.AUFZIEHEN - .35, "Heute Nacht ist die Lampe ausgegangen.")]
SAETZE = [(a, e, schrift(t, HAND, PAPIER, 0, 9), B * (.35 if i == 3 else .5)) for i, (a, e, t) in enumerate(SAETZE)]      # beim letzten steht der Turm rechts
LOGO, UNTER, JAHR = schrift("NILO", font("Londrina", 250), PAPIER, 11, 16), schrift("Das letzte Licht", font("PatrickHand", 82), GOLD, 5, 12), schrift("2027", font("Londrina", 118), PAPIER, 6, 12, sperr=16)
LX = 1270
def texte(b, t):
    for a, e, im, x in SAETZE:
        if a < t < e: setze(b, im, x, H - 92, min(glatt(t, a, a + .45), 1 - glatt(t, e - .35, e)))
    t -= z.SCHLUSS
    if t < 0: return
    def wisch(im, a, d): x = np.linspace(0, 1, im.shape[1]); return np.clip((glatt(t, a, a + d) * 1.35 - x) / .35, 0, 1)      # das Licht zieht einmal darueber
    setze(b, LOGO, LX, 250, 1, True, wisch(LOGO, .15, .9)); setze(b, UNTER, LX, 415, 1, True, wisch(UNTER, .55, .9)); setze(b, JAHR, LX, 566, glatt(t, 1.85, 2.75))

# ---------------------------------------------------------------- Bild
def leser(n, k):
    f = os.path.join(quelle, n + ".mp4")
    if not os.path.exists(f):
        print("fehlt:", n); yield from (np.full((H, B, 3), 40, np.uint8) for _ in range(k)); return
    p = subprocess.Popen(["ffmpeg", "-loglevel", "quiet", "-i", f, "-vf", f"scale={B}:{H}:flags=lanczos", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE); letzt = None
    for i in range(k):
        r = p.stdout.read(B * H * 3)
        if len(r) == B * H * 3: letzt = np.frombuffer(r, np.uint8).reshape(H, B, 3)
        elif i < k: print("zu kurz:", n, i, "von", k)
        yield letzt
    p.kill(); p.wait()
# Farbe: etwas mehr Tiefe, sonst nichts. Als Tabelle, damit es schnell geht
_x = np.arange(256) / 255; KURVE = {q: ((_x + s * np.sin(2 * np.pi * (_x - m)) * -.5 * _x * (1 - _x) * 4) * 255).clip(0, 255).astype(np.float32) for q, s, m in (("tag", .035, 0), ("nacht", .07, 0))}
NACHT = {"i04", "i05", "i13", "i14", "i15", "i16", "i17", "i18"}
def szene_bild(roh, n):
    b = KURVE["nacht" if n in NACHT else "tag"][roh]; g = b @ np.array([.2126, .7152, .0722], np.float32); return g[..., None] + (b - g[..., None]) * 1.05
def film(ziel_v, nur=None):
    aus = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{B}x{H}", "-r", str(FPS), "-i", "-", "-vf", f"pad={B}:{H + 2 * RAND}:0:{RAND}:black,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p", "-c:v", "libx264", "-preset", "medium", "-crf", "16", "-profile:v", "high", "-g", "60",
        "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-threads", "2", ziel_v], stdin=subprocess.PIPE)
    for (t0, n), a, e in zip(LISTE, AN, AN[1:]):
        if nur and not (nur[0] <= a < nur[1]): continue
        q = leser(n, e - a) if n else None
        for i in range(a, e):
            t = i / FPS; b = szene_bild(next(q), n) if n else np.zeros((H, B, 3), np.float32); h = np.interp(t, *zip(*HELL))
            if n == "i18": b = b * (1 - .28 * glatt(t, z.SCHLUSS, z.SCHLUSS + 1.2) * GRUND)
            if t < z.AUFZIEHEN or t >= z.SCHLUSS: b = b * h if t < z.SCHLUSS else b; texte(b, t); b = b if t < z.SCHLUSS else b * h
            elif h < 1: b = b * h
            aus.stdin.write(b.clip(0, 255).astype(np.uint8).tobytes())
    aus.stdin.close(); aus.wait()
_u, _v = np.meshgrid(np.arange(B), np.arange(H)); GRUND = np.exp(-(((_u - LX) / 620.) ** 2 + ((_v - 380) / 330.) ** 2))[..., None].astype(np.float32)       # hinter dem Logo etwas ruhiger

# ---------------------------------------------------------------- Ton
_klang = {}
def klang(f):
    if f not in _klang: r = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", os.path.join(WURZEL, "assets/audio", f), "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"], capture_output=True).stdout; _klang[f] = np.frombuffer(r, np.float32).reshape(-1, 2)
    return _klang[f]
def dazu(x, f, t, db, hoehe=1.0):
    k = klang(f); n = int(len(k) / hoehe); idx = np.arange(n) * hoehe; k = np.stack([np.interp(idx, np.arange(len(k)), k[:, c]) for c in (0, 1)], 1); a = int(t * SR)
    if a < 0: k = k[-a:]; a = 0
    k = k[:max(0, len(x) - a)]; x[a:a + len(k)] += k * 10 ** (db / 20)
def ton(ziel_a):
    ges = int(N / FPS * SR); mus = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", musik, "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"], capture_output=True).stdout; mus = np.frombuffer(mus, np.float32).reshape(-1, 2); m = np.zeros((ges, 2)); n = min(ges, len(mus)); m[:n] = mus[:n]
    x = np.zeros((ges, 2)); zahl = 0
    for (t0, s), a, e in zip(LISTE, AN, AN[1:]):
        if not s or not os.path.exists(os.path.join(quelle, s + ".ton")): continue
        t0 = a / FPS; dauer = (e - a) / FPS; teil = np.zeros((ges, 2)); grund = -5 if t0 < z.B0 or t0 >= z.E1 else -8 if t0 < z.D0 else -9; j = 0
        for zl in open(os.path.join(quelle, s + ".ton")):
            t, f, db, h = zl.split(); t, db, h = float(t), float(db), float(h)
            if t > dauer or f in ("tick.ogg",) and t0 > z.B0 or f.startswith(("coin", "blip", "spiel_punkt", "checkpoint")): continue      # was selbst Toene spielt, wuerde sich mit der Musik beissen
            dazu(teil, f, t0 + t, db + grund - (6 if f.startswith("step_") else 4 if f.startswith("coin") else 0), h); j += 1
        a1, b1 = int(t0 * SR), min(ges, int((t0 + dauer) * SR)); aus = np.ones(ges); f = min(int(.35 * SR), ges - b1); aus[b1:b1 + f] = np.linspace(1, 0, f) ** 2; aus[b1 + f:] = 0; x += teil * aus[:, None]; zahl += j      # Nachhall kurz ueber den Schnitt ziehen
    ab = {n: t for t, n in LISTE}
    for n, dt, f, db, h in (("i15", 0, "light_on.ogg", -6, 1), ("s05", 0, "roar.ogg", -9, 1.35), ("z04", 0, "lach.ogg", -8, 1), ("z04", 0, "spring.ogg", -10, .7), ("i05", .3, "ratchet.ogg", -10, 1)): dazu(x, f, ab[n] + dt, db, h)
    see = klang("amb_sea.ogg"); see = np.tile(see, (ges // len(see) + 1, 1))[:ges]; tt = np.arange(ges) / SR; x += see * 10 ** (np.interp(tt, [0, .3, 2.5, z.AUFZIEHEN, z.B0 + 1, z.B0 + 3, z.E1 - .2, z.E1 + 1, z.E2, z.E2 + 2, z.SCHLUSS + 2, z.ENDE - .3], [-60, -34, -15, -15, -22, -60, -60, -14, -16, -24, -18, -40]) / 20)[:, None]
    y = m + x; r = lambda q: 20 * np.log10(np.sqrt((q ** 2).mean()) + 1e-9); print("Geraeusche", zahl, "Musik %.1f dB, Geraeusche %.1f dB" % (r(m), r(x)), "Spitze %.2f" % np.abs(y).max())
    # Spitzen weich begrenzen: Vorausschau von 5 ms
    from scipy.ndimage import maximum_filter1d, uniform_filter1d
    sp = maximum_filter1d(np.abs(y).max(1), int(.010 * SR)); g = np.minimum(1, .80 / np.maximum(sp, 1e-6)); g = uniform_filter1d(g, int(.010 * SR)); y = (y * g[:, None]).clip(-.86, .86)
    from scipy.io import wavfile; wavfile.write(ziel_a, SR, y.astype(np.float32))

if __name__ == "__main__":
    ton(ziel + ".wav")
    if os.environ.get("NUR") == "ton": sys.exit()
    # in vier Teilen zugleich, an Schnitten getrennt
    from multiprocessing import Process; M = int(os.environ.get("TEILE", 4)); gr = [min(AN, key=lambda q: abs(q - N * i / M)) for i in range(M)] + [N]; ps = [Process(target=film, args=(f"{ziel}.{i}.mp4", (gr[i], gr[i + 1]))) for i in range(M)]
    [p.start() for p in ps]; [p.join() for p in ps]
    open(ziel + ".txt", "w").write("".join(f"file '{os.path.abspath(ziel)}.{i}.mp4'\n" for i in range(M)))
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", ziel + ".txt", "-i", ziel + ".wav", "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "320k", "-movflags", "+faststart", "-metadata", "title=Nilo – Das letzte Licht (Trailer)", ziel], check=True)
    [os.remove(f"{ziel}.{i}.mp4") for i in range(M)]; os.remove(ziel + ".txt"); os.remove(ziel + ".wav"); print("fertig", ziel, N, "Bilder")
