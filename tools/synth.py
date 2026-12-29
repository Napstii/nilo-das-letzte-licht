"""Synthetisiert die Geraeusche. Die Musik spielt eine Band aus Instrumentenaufnahmen: tools/band.py"""
import os, subprocess, tempfile, numpy as np
from multiprocessing import Pool
from scipy.signal import butter, sosfilt, fftconvolve
SR = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio")
rng = np.random.default_rng(1)
def T(d): return np.arange(int(d * SR)) / SR
def env(t, a=.004, d=.2): return np.minimum(t / a, 1) * np.exp(-np.maximum(t - a, 0) / d)
def filt(x, f, kind="low", o=2): return sosfilt(butter(o, f, kind, fs=SR, output="sos"), x, axis=0)
def noise(d): return rng.standard_normal(int(d * SR))
def sweep(f): return np.sin(2 * np.pi * np.cumsum(f) / SR)
def mix(*xs):
    n = max(len(x) for x in xs); o = np.zeros(n)
    for x in xs: o[:len(x)] += x
    return o
def dly(x, s): return np.concatenate([np.zeros(int(s * SR)), x])
def m2f(m): return 440 * 2 ** ((m - 69) / 12)
def reverb(x, sec=1.6, wet=.25, seed=3, dark=5200):
    r = np.random.default_rng(seed); t = T(sec); ir = r.standard_normal((len(t), 2)) * np.exp(-t * 6.9 / sec)[:, None]
    ir = filt(ir, dark); ir /= np.sqrt((ir ** 2).sum(0)); st = x if x.ndim == 2 else np.stack([x, x], 1)
    w = np.stack([fftconvolve(st[:, c], ir[:, c]) for c in (0, 1)], 1); w[:len(st)] += st / max(wet, 1e-6) ; return w * wet
def save(name, x, peak=.85, q=4, loop=0):
    if loop:                                        # Ausklang nahtlos in den Anfang falten
        n = int(loop * SR); y = x[:n].copy(); rest = x[n:2 * n]; y[:len(rest)] += rest; x = y
    x = x / max(np.abs(x).max(), 1e-9) * peak
    if not loop: k = min(400, len(x) // 4); f = np.linspace(1, 0, k); x[-k:] *= f if x.ndim == 1 else f[:, None]
    pcm = (x * 32767).astype("<i2").tobytes(); ch = 1 if x.ndim == 1 else 2
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", str(ch), "-i", "-", "-c:a", "libvorbis", "-q:a", str(q), os.path.join(OUT, name + ".ogg")], input=pcm, check=True)

# ---------- Instrumente ----------
def bell(m, d=1.6, b=1.0):
    t = T(d); f = m2f(m); return env(t, .002, d * .28) * (np.sin(2*np.pi*f*t + b * np.exp(-t*7) * np.sin(2*np.pi*f*3.5*t)) + .3 * np.sin(2*np.pi*f*4.01*t) * np.exp(-t*6))
def piano(m, d=2.2, v=1.):
    t = T(d); f = m2f(m); o = np.zeros_like(t)
    for k in range(1, 9):
        fk = f * k * np.sqrt(1 + .0004 * k * k)
        if fk > 12000: break
        o += np.sin(2*np.pi*fk*t + k) * v ** (k*.35) / k ** 1.35 * np.exp(-t * (1.1 + .55 * k) * (f/330) ** .5)
    return o * np.minimum(t / .004, 1) + .05 * filt(noise(d), 1800) * np.exp(-t * 60)
def marimba(m, d=.7):
    t = T(d); f = m2f(m); return env(t, .002, .13) * (np.sin(2*np.pi*f*t) + .35*np.sin(2*np.pi*f*3.93*t)*np.exp(-t*30) + .12*np.sin(2*np.pi*f*9.5*t)*np.exp(-t*60))
def pizz(m, d=.5):
    t = T(d); f = m2f(m); return filt(sum(np.sin(2*np.pi*f*k*t)/k for k in range(1, 9)) * env(t, .003, .09), 2600)
def strings(m, d, a=.35):
    t = T(d + .5); f = m2f(m); o = np.zeros_like(t); vib = 1 + .0028 * np.sin(2*np.pi*5.1*t) * np.clip(t-.3, 0, 1)
    for i, det in enumerate((-.0045, -.0016, .0019, .005)):
        ph = np.cumsum(f * (1 + det) * vib) / SR + i * .27; o += 2 * (ph % 1) - 1
    e = np.clip(t / a, 0, 1) * np.clip((d + .5 - t) / .5, 0, 1); return filt(o * e, min(900 + f * 2.2, 6000)) * .3
def flute(m, d):
    t = T(d + .12); f = m2f(m) * (1 + .005 * np.sin(2*np.pi*5.3*t) * np.clip((t - .15) * 3, 0, 1)); p = 2*np.pi*np.cumsum(f)/SR
    e = np.clip(t / .05, 0, 1) * np.clip((d + .12 - t) / .12, 0, 1)
    return e * (np.sin(p) + .28*np.sin(2*p) + .08*np.sin(3*p) + .05 * filt(noise(d + .12), [900, 5000], "band")[:len(t)])
def horn(m, d):
    t = T(d + .3); f = m2f(m); e = np.clip(t / .12, 0, 1) * np.clip((d + .3 - t) / .3, 0, 1)
    return filt(sum(np.sin(2*np.pi*f*k*t) / k ** 1.1 for k in range(1, 12)) * e, 700 + 1100 * .8)
def bass(m, d=.5):
    t = T(d); f = m2f(m); return env(t, .006, d * .5) * (np.sin(2*np.pi*f*t) + .4*np.sin(4*np.pi*f*t) + .15*np.sin(6*np.pi*f*t))
def kick(): t = T(.28); return sweep(48 + 90 * np.exp(-t * 38)) * env(t, .002, .09)
def shaker(): return filt(noise(.08), 6500, "high") * env(T(.08), .012, .018)
def snap(): return filt(noise(.16), [1400, 4200], "band") * env(T(.16), .001, .03)
def tom(m): t = T(.5); return sweep(m2f(m) * (1 + .5 * np.exp(-t * 25))) * env(t, .002, .14) + .1 * filt(noise(.5), 900) * env(t, .002, .05)

# ---------- Leitmotiv, gespielt von band.py ----------
PROG = "D A Bm G D A G A Bm F#m G D Em Bm G A".split()
# Leitmotiv "Leuchte mir heim": (Beat, Dauer, MIDI)
MEL = [(0,1.5,74),(1.5,.5,76),(2,2,78), (4,1.5,76),(5.5,.5,74),(6,2,73), (8,1,74),(9,1,78),(10,1.5,81),(11.5,.5,79), (12,3,79),
       (16,1.5,78),(17.5,.5,79),(18,2,81), (20,1,76),(21,1,78),(22,2,79), (24,1.5,78),(25.5,.5,76),(26,1,74),(27,1,71), (28,3.5,73),
       (32,1,78),(33,.5,81),(33.5,.5,83),(34,2,83), (36,1.5,81),(37.5,.5,78),(38,2,76), (40,1,79),(41,1,81),(42,1,83),(43,1,86), (44,3,81),
       (48,1.5,79),(49.5,.5,78),(50,2,76), (52,1.5,78),(53.5,.5,76),(54,2,74), (56,1,71),(57,1,74),(58,1,76),(59,1,78), (60,3.5,76)]

# ---------- Effekte ----------
def sfx():
    for i in range(3):
        d = .11; t = T(d); n = noise(d)
        save(f"step_grass{i}", filt(n, [500 + 120*i, 3200], "band") * env(t, .012, .025) + .5 * sweep(90 - 200*t) * env(t, .003, .02), .32)
        save(f"step_stone{i}", filt(noise(d), [1300 + 250*i, 5200], "band") * env(t, .001, .011) + .8 * np.sin(2*np.pi*(240 + 25*i)*t) * env(t, .001, .018), .32)
        save(f"step_wood{i}", filt(noise(d), 1500) * env(t, .001, .012) + np.sin(2*np.pi*(165 + 20*i)*t) * env(t, .001, .03), .36)
    for k, (nm, f0, f1, d) in enumerate((("jump", 300, 640, .2), ("jump2", 380, 860, .23), ("jump3", 450, 1250, .32))):
        t = T(d); s = sweep(f0 + (f1 - f0) * (t / d) ** .6) ; x = (s + .3 * np.sign(s) * .4) * env(t, .008, d * .38) + .25 * filt(noise(d), [900, 4000], "band") * env(t, .02, .05)
        if k == 2: x = mix(x, dly(bell(86, .5) * .35, .06), dly(bell(90, .5) * .3, .12))
        save(nm, x, .45)
    t = T(.2); save("land", filt(noise(.2), 900) * env(t, .003, .035) + .8 * sweep(130 * np.exp(-t*12) + 40) * env(t, .002, .05), .5)
    t = T(1.0); h = filt(noise(2.0), [350, 2400], "band"); h = h[:SR] * np.linspace(0, 1, SR) ** .5 + h[SR:2*SR] * np.linspace(1, 0, SR) ** .5
    save("hover", h * (1 + .3 * np.sin(2*np.pi*24*t)) + .25 * np.sin(2*np.pi*220*t) + .15 * np.sin(2*np.pi*330*t), .4, 4, 1.0)
    t = T(.42); save("throw", filt(noise(.42), [700, 5000], "band") * env(t, .05, .09) + .5 * sweep(500 + 900 * t / .42 + 60*np.sin(2*np.pi*18*t)) * env(t, .03, .13), .5)
    t = T(.35); save("bounce", mix(sweep(260 + 700 * t / .35 + 40 * np.sin(2*np.pi*14*t)) * env(t, .004, .12), bell(79, .6) * .4), .55)
    t = T(.6); save("spring", mix(sweep(140 + 520 * (t / .6) ** .5 * (1 + .10 * np.sin(2*np.pi*17*t))) * env(t, .004, .2), .3 * filt(noise(.1), 1500) * env(T(.1), .002, .02)), .6)
    t = T(.28); save("pound_start", sweep(900 - 400 * t / .28 + 200 * np.sin(2*np.pi*9*t)) * env(t, .02, .12), .4)
    t = T(.7); save("pound_hit", reverb(sweep(38 + 110 * np.exp(-t*22)) * env(t, .002, .16) + .5 * filt(noise(.7), 1700) * env(t, .002, .06), .8, .2)[:, 0], .85)
    save("coin", mix(bell(88, .5, .5), dly(bell(93, .7, .5), .055)), .42)
    save("shard", reverb(mix(*[dly(bell(m, 1.6, .7), i * .085) for i, m in enumerate((74, 78, 81, 86, 90, 93, 98))], dly(strings(74, 1.2) * .7, .3), dly(strings(81, 1.2) * .7, .3)), 2.2, .35), .75)
    t = T(.4); save("hurt", (sweep(620 - 380 * t / .4 + 50 * np.sin(2*np.pi*22*t))) * env(t, .005, .14) + .3 * filt(noise(.4), 2200) * env(t, .002, .04), .55)
    t = T(.35); save("stomp", mix(sweep(420 * np.exp(-t * 9) + 60) * env(t, .002, .09), filt(noise(.35), [250, 1400], "band") * env(t, .002, .07), dly(sweep(300 + 900 * T(.12) / .12) * env(T(.12), .003, .04) * .5, .07)), .7)
    t = T(.25); save("alert", sweep(240 + 260 * (t > .09)) * env(t, .01, .12) , .4)
    x = mix(*[dly(filt(noise(.17), [300 + 400*i, 2500 + 500*i], "band") * env(T(.17), .001, .03) * (1 - .18*i), .02*i*i) for i in range(4)])
    save("crate", x, .65)
    save("checkpoint", reverb(mix(bell(74, 1.), dly(bell(81, 1.), .12), dly(bell(86, 1.4), .24)), 1.4, .3), .55)
    save("switch", mix(bell(69, .6, 2.), dly(bell(76, .8, 1.5), .08)), .55)
    save("appear", reverb(mix(*[dly(bell(81 + s, .7, .4) * .5, i * .05) for i, s in enumerate((0, 4, 7, 9, 12))]), 1.2, .3), .4)
    save("ui", mix(bell(84, .18, .3), dly(bell(91, .25, .3), .04)), .35)
    t = T(.05); save("blip", np.sin(2*np.pi*520*t) * env(t, .004, .014), .22)
    t = T(.9); save("splash", filt(noise(.9), [300, 5200], "band") * env(t, .01, .2) + .5 * sweep(300 * np.exp(-t*5) + 60) * env(t, .004, .1), .6)
    t = T(.35); save("dash", filt(noise(.35), [500, 6000], "band") * env(t, .03, .09) + .3 * sweep(300 + 500 * t) * env(t, .02, .1), .45)
    t = T(1.3); r = sweep(75 + 50 * np.sin(np.pi * t / 1.3) + 9 * np.sin(2*np.pi*27*t)); save("roar", reverb(filt(np.tanh(3 * r) + .5 * filt(noise(1.3), 800), 1300) * np.sin(np.pi * t / 1.3) ** .6, 1.6, .25), .85)
    t = T(1.2); save("slam", reverb(np.tanh(2.5 * sweep(30 + 95 * np.exp(-t*16)) * env(t, .002, .28)) + .6 * filt(noise(1.2), 1200) * env(t, .002, .12), 1.6, .25), .95)
    t = T(2.6); save("light_on", reverb(mix(sweep(60 + 40*t) * np.clip(t/1.5, 0, 1) * np.exp(-np.maximum(t-1.6, 0)*3) * .5, *[dly(strings(m, 2.2, .8) * .8, .5) for m in (62, 69, 74, 78, 81)], *[dly(bell(86 + s, 2.), 1.5 + .07*i) * .35 for i, s in enumerate((0, 4, 7, 12, 16))]), 3, .4), .85)
    t = T(1.1); save("whoosh", filt(noise(1.1), [250, 2200], "band") * np.sin(np.pi * t / 1.1) ** 2, .45)
    save("funke", mix(*[dly(bell(m, .25, .5) * .7, i * .07) for i, m in enumerate((88, 93, 91, 95))]), .35)
    save("nilo_happy", mix(*[dly(sweep(np.linspace(a, b, int(.12*SR))) * env(T(.12), .01, .06), i * .12) for i, (a, b) in enumerate(((520, 700), (650, 880), (800, 1150)))]), .35)
    save("nilo_sad", mix(*[dly(sweep(np.linspace(a, b, int(.28*SR))) * env(T(.28), .03, .13), i * .27) for i, (a, b) in enumerate(((560, 480), (470, 350)))]), .32)
def sfx2():
    """Feder, Schluessel, Flamme aus, Abschuetteln"""
    cl = lambda f, a=1.: (filt(noise(.05), [1800, 7000], "band") * env(T(.05), .0006, .004) * .9 + sweep(f * (1 + .2 * np.exp(-T(.05) * 200))) * env(T(.05), .0006, .010) + .35 * np.sin(2*np.pi*f*2.76*T(.05)) * env(T(.05), .0006, .016)) * a
    save("ratchet", reverb(mix(*[dly(cl(620 + 55*i, .55 + .11*i), .034*i) for i in range(6)], dly(bell(66, .3, 2.2) * .22, .19)), .5, .10), .55)
    save("tick", mix(cl(980, .9), dly(cl(720, .55), .055)), .42)
    t = T(1.1); save("flameout", reverb(filt(noise(1.1), [200, 1500], "band") * env(t, .02, .20) * .9 + sweep(340 * np.exp(-t * 2.6) + 60) * env(t, .02, .30) * .5, 1.2, .25), .5)
    x = [dly(filt(noise(.09), [900, 5200], "band") * env(T(.09), .008, .022), .085*i) for i in range(6)]; save("shake", mix(*x), .4)
def amb():
    D = 16; t = T(D * 2); w = np.zeros((len(t), 2))
    for c in (0, 1):
        n = rng.standard_normal(len(t)); g = lambda p, ph: .5 + .5 * np.sin(2*np.pi*t/p + ph + c*.6)
        w[:, c] = filt(n, 520) * (.35 + .9 * g(8, 0) ** 3) * 1.3 + filt(n, [900, 4200], "band") * (.05 + .35 * g(8, -1.) ** 5 + .18 * g(5.333, 2.) ** 4)
    f = np.linspace(0, 1, D * SR)[:, None]; y = w[:D*SR] * np.sqrt(f) + w[D*SR:] * np.sqrt(1 - f)
    save("amb_sea", y, .5, 3, D)
    x = np.zeros((D * SR + SR, 2)); r = np.random.default_rng(4)
    for _ in range(9):                              # Moewen & kleine Voegel
        s = r.uniform(0, D - 1.5); p = r.uniform(-.8, .8); gull = r.random() < .35; o = []
        for k in range(r.integers(2, 6)):
            d = .32 if gull else .09; tt = T(d); f0 = r.uniform(1050, 1250) if gull else r.uniform(2900, 4300)
            y1 = sweep(f0 * (1 + (.25 if gull else .18) * np.sin(np.pi * tt / d))) * np.sin(np.pi * tt / d) * (.5 if gull else .28); o.append(dly(y1, k * d * 1.35))
        y1 = mix(*o); i = int(s * SR); e = min(len(x), i + len(y1)); x[i:e, 0] += y1[:e-i] * (1 - p) / 2; x[i:e, 1] += y1[:e-i] * (1 + p) / 2
    save("amb_birds", reverb(x, 1.8, .35), .28, 3, D)
def sfx3():
    """Suessigkeiten, Licht, Karte, Schritte"""
    r = np.random.default_rng(12)
    def crunch(d, n, lo, hi, g=1.):                 # viele kleine Brueche
        x = np.zeros(int(d * SR))
        for _ in range(n): l = r.uniform(.004, .018); y = filt(r.standard_normal(int(.03 * SR)), [r.uniform(lo, lo * 1.6), r.uniform(hi * .6, hi)], "band") * env(T(.03), .0005, l / 3); i = int(r.beta(1.2, 2.6) * (len(x) - len(y))); x[i:i + len(y)] += y * r.uniform(.3, 1)
        return x * g
    for i in range(3):
        save(f"step_keks{i}", crunch(.13, 9, 900, 5200) + .5 * np.sin(2*np.pi*(200 + 20*i)*T(.13)) * env(T(.13), .001, .016), .34)
        save(f"step_sand{i}", crunch(.16, 34, 2200, 9000, .7) + .35 * filt(noise(.16), 900) * env(T(.16), .01, .03), .28)
        save(f"step_guss{i}", filt(noise(.15), 700) * env(T(.15), .012, .03) + .6 * sweep(150 + 260 * T(.15) / .15 + 20*i) * env(T(.15), .02, .03), .30)
    save("keks", mix(crunch(.45, 46, 500, 5200), .5 * filt(noise(.3), 700) * env(T(.3), .002, .05)), .62)
    t = T(.9); save("brause", mix(filt(noise(.9), [2600, 9000], "band") * np.sin(np.pi * t / .9) ** 1.5 * .5, *[dly(sweep(r.uniform(700, 1500) * (1 + 2.5 * T(.05) / .05)) * env(T(.05), .004, .012) * .4, r.uniform(0, .8)) for _ in range(22)]), .42)
    cl = filt(noise(.06), [1500, 6500], "band") * env(T(.06), .0005, .005) + .8 * np.sin(2*np.pi*1150*T(.06)) * env(T(.06), .0005, .009) + .5 * np.sin(2*np.pi*2870*T(.06)) * env(T(.06), .0005, .006); save("klapper", mix(cl, dly(cl * .55, .07)), .5)
    t = T(1.1); save("knall", reverb(mix(np.tanh(3 * sweep(60 + 260 * np.exp(-t*30)) * env(t, .001, .10)) + filt(noise(1.1), [400, 7000], "band") * env(t, .0008, .07) * 1.2, dly(crunch(.7, 60, 3000, 11000, .25), .06)), 1.2, .22), .85)
    save("licht", reverb(mix(*[dly(bell(m, 1.5, .7), i * .10) for i, m in enumerate((67, 71, 74, 79))], *[dly(bell(m, 2.2, .8) * .9, .52) for m in (71, 74, 79, 83)], *[dly(strings(m, 1.6, .08) * .8, .52) for m in (55, 62, 67, 71, 74)], dly(horn(67, .9) * .35, .52), *[dly(bell(91 + q, .8, .4) * .25, .75 + i * .07) for i, q in enumerate((0, 4, 7, 12))]), 2.0, .3), .8)
    pap = lambda d, f: filt(noise(d), [f, 9000], "band") * env(T(d), .02, d * .22) * (.6 + .4 * np.sign(np.sin(2*np.pi*31*T(d)))); save("karte", mix(pap(.22, 1500), dly(pap(.26, 1900) * .8, .13), dly(filt(noise(.08), 800) * env(T(.08), .002, .02), .30)), .42)
    t = T(.55); save("gelee", sweep(180 + 330 * (t / .55) ** .7 * (1 + .22 * np.sin(2*np.pi*11*t) * np.exp(-t * 4))) * env(t, .008, .2) + .35 * filt(noise(.55), 900) * env(t, .004, .03), .58)
def n0l1():
    """N0L1: Motoren, Greifer, Einschalten, Stimme, Kugelspucker, Aufsaetze"""
    sq = lambda f: np.tanh(4 * sweep(f)); r = np.random.default_rng(60)
    t = T(.42); f = 210 + 260 * np.sin(np.pi * np.clip(t / .42, 0, 1)) ** .7; save("servo", (.35 * filt(sq(f), [250, 2600], "band") + .25 * sweep(f * 3.02) + .10 * filt(noise(.42), [1800, 6000], "band")) * np.clip(t / .03, 0, 1) * np.clip((.42 - t) / .06, 0, 1), .34)
    tk = lambda f, d=.05: filt(noise(d), [1200, 6000], "band") * env(T(d), .0005, .005) + .8 * np.sin(2*np.pi*f*T(d)) * env(T(d), .0005, .012); save("krabbel", mix(tk(820), dly(tk(640) * .7, .055)), .38)
    save("klopf", mix(np.sin(2*np.pi*310*T(.3)) * env(T(.3), .0008, .05), .6 * np.sin(2*np.pi*787*T(.3)) * env(T(.3), .0008, .035), .35 * np.sin(2*np.pi*1460*T(.3)) * env(T(.3), .0008, .02), .5 * filt(noise(.05), 2600) * env(T(.05), .0005, .006)), .5)
    save("klammer", reverb(mix(np.tanh(2 * sweep(70 + 160 * np.exp(-T(.5) * 40))) * env(T(.5), .001, .07), tk(520, .08) * 1.2, dly(tk(700, .08), .09), dly(tk(880, .08), .15), dly(tk(1050, .08) * 1.1, .20), .4 * np.sin(2*np.pi*1210*T(.5)) * env(T(.5), .001, .08)), .7, .14), .8)
    t = T(.26); z = np.zeros(len(t)); z[r.integers(0, len(t), 70)] = r.uniform(-1, 1, 70); save("kurzschluss", filt(z, [900, 9000], "band") * 6 * env(t, .001, .09) + .35 * sq(118 + 30 * np.sign(np.sin(2*np.pi*23*t))) * env(t, .001, .05) * (np.sin(2*np.pi*31*t) > 0), .42)
    save("n0l1_an", reverb(mix(.5 * sweep(60 + 380 * (T(.7) / .7) ** 2) * env(T(.7), .25, .25), *[dly(filt(sq(np.full(len(T(.13)), m2f(m))), 3200) * env(T(.13), .004, .05) * .5, .42 + i * .11) for i, m in enumerate((67, 74, 71, 79))]), .8, .16), .42)
    t = T(.07); save("blip2", (filt(sq(np.full(len(t), 330.)), [300, 2400], "band") + .4 * np.sin(2*np.pi*990*t)) * env(t, .003, .018), .20)
    save("plopp", mix(np.sin(2*np.pi*np.cumsum(260 + 620 * (1 - np.exp(-T(.13) * 60)))/SR) * env(T(.13), .0008, .022), .5 * np.tanh(3 * sweep(150 + 180 * np.exp(-T(.10) * 50))) * env(T(.10), .0006, .020), .35 * filt(noise(.06), [900, 5000], "band") * env(T(.06), .0005, .007)), .5)
    save("klatsch", mix(.9 * filt(noise(.12), [300, 2400], "band") * env(T(.12), .0008, .018), .7 * sweep(420 * np.exp(-T(.12) * 14) + 90) * env(T(.12), .0008, .028), dly(filt(noise(.07), [500, 3500], "band") * env(T(.07), .004, .012) * .45, .045)), .5)
    t = T(.55); f = 170 + 210 * (t / .55) ** 1.4 + 9 * np.sin(2*np.pi*23*t); save("dehn", filt(np.tanh(2.2 * sweep(f)) * (.55 + .45 * np.sign(np.sin(2*np.pi*np.cumsum(38 + 60 * t)/SR))), [250, 2600], "band") * np.clip(t / .04, 0, 1) * np.clip((.55 - t) / .08, 0, 1), .40)
    save("nachschub", mix(tk(980, .05), dly(tk(1240, .05) * .6, .035)), .3); save("scheibe", reverb(mix(tk(520, .08) * 1.2, *[a * np.sin(2*np.pi*f*T(.6)) * env(T(.6), .0008, d) for f, a, d in ((1318, .5, .16), (2637, .22, .09), (3521, .16, .06))]), .7, .14), .55)
    save("bereit", mix(bell(86, .4, .4) * .7, dly(bell(91, .6, .5), .07)), .34); save("wechsel", mix(tk(560, .07), dly(tk(900, .07), .06), .4 * filt(noise(.16), [900, 4000], "band") * env(T(.16), .05, .03)), .42)
    save("aufsatz", reverb(mix(tk(420, .09) * 1.2, .7 * np.sin(2*np.pi*190*T(.2)) * env(T(.2), .001, .04), dly(tk(1100, .08), .07), dly(bell(83, .5, 1.) * .25, .08)), .5, .12), .6); save("leer", mix(tk(300, .05), dly(tk(240, .05) * .6, .07), .25 * filt(noise(.18), [2500, 8000], "band") * env(T(.18), .01, .04)), .34)
def ton(m, d, wah=None, seed=0):
    """gestopfte Posaune: Saegezahn durch ein wanderndes Filter"""
    t = T(d); f = m2f(m) * (1 + .006 * np.sin(2*np.pi*5.5*t) * np.clip(t * 4, 0, 1)); f = f * (1 - .05 * np.clip((t - d * .7) / d, 0, 1)); x = sum(np.sin(2*np.pi*k*np.cumsum(f)/SR) / k for k in range(1, 14)); e = np.clip(t / .035, 0, 1) * np.clip((d - t) / .10, 0, 1)
    w = .5 + .5 * np.sin(2*np.pi*(wah or 2.5)*t - 1.2); return (filt(x, 700) * (1 - w) + filt(x, [500, 2300], "band") * w) * e
def holz(f, d=.12): t = T(d); return (np.sin(2*np.pi*f*t) + .5 * np.sin(2*np.pi*f*2.71*t) * np.exp(-t*50) + .25 * np.sin(2*np.pi*f*5.1*t) * np.exp(-t*90)) * env(t, .0008, .024) + .35 * filt(rng.standard_normal(len(t)), [900, 5200], "band") * env(t, .0005, .006)
def blech(f, d=.5, k=.10): t = T(d); return sum(a * np.sin(2*np.pi*f*q*t + q) * np.exp(-t * (1 + q * .8) / k) for q, a in ((1, .7), (1.53, .5), (2.31, .45), (3.17, .35), (4.63, .25), (6.2, .15))) * np.minimum(t / .001, 1)
def feder(f0, f1, d, tief=26, k=.18): t = T(d); f = f0 + (f1 - f0) * (t / d); return np.sin(2*np.pi*np.cumsum(f * (1 + .22 * np.sin(2*np.pi*tief*t) * np.exp(-t / k)))/SR) * env(t, .002, k) + .35 * np.sin(2*np.pi*np.cumsum(f * 2.76 * (1 + .1 * np.sin(2*np.pi*tief*t)))/SR) * env(t, .001, k * .5)
def tk_(f, d=.05): return filt(rng.standard_normal(int(d * SR)), [1200, 6000], "band") * env(T(d), .0005, .005) + .8 * np.sin(2*np.pi*f*T(d)) * env(T(d), .0005, .012)
def zirkus():
    """Zirkus Absurdio: Klatschhand, Buden, Kasimir, Vorhang, Publikum"""
    r = np.random.default_rng(88)
    save("hand_raus", mix(.8 * feder(300, 760, .34, 34, .12), .5 * holz(420), .45 * filt(noise(.22), [700, 5000], "band") * env(T(.22), .06, .05)), .42)
    save("hand_klatsch", reverb(mix(filt(noise(.10), [700, 5200], "band") * env(T(.10), .0006, .012), .9 * filt(noise(.09), [350, 1400], "band") * env(T(.09), .0006, .018), dly(filt(noise(.05), [1200, 6000], "band") * env(T(.05), .0005, .008) * .5, .011)), .35, .12), .62)
    t = T(.42); save("hand_zug", mix(.8 * filt(noise(.42), [300, 3200], "band") * np.sin(np.pi * t / .42) ** 1.6, .5 * feder(620, 260, .40, 40, .22)), .42)
    save("dose", reverb(mix(blech(930, .4, .07), .6 * blech(1390, .3, .05), .8 * holz(300, .06), dly(blech(1080, .25, .04) * .5, .085)), .4, .10), .5)
    save("becken", reverb(mix(filt(noise(1.3), 3200, "high") * env(T(1.3), .001, .30), .5 * filt(noise(1.3), [2200, 7000], "band") * env(T(1.3), .001, .16), .35 * blech(610, 1.2, .5)), .6, .12), .42)
    save("glocke", reverb(mix(*[a * np.sin(2*np.pi*f*T(2.6)) * env(T(2.6), .001, d) for f, a, d in ((784, .7, .9), (1568, .55, .7), (2093, .35, .5), (2489, .30, .4), (3322, .22, .25), (4190, .12, .15))], .5 * holz(900, .05)), 1.2, .16), .62)
    q = lambda d, a, b: (lambda t: np.tanh(3 * np.sin(2*np.pi*np.cumsum(a + (b - a) * np.sin(np.pi * np.clip(t / d, 0, 1)) ** .6)/SR)) * np.clip(t / .012, 0, 1) * np.clip((d - t) / .03, 0, 1))(T(d))
    save("ente", filt(mix(q(.13, 620, 1180), dly(q(.19, 560, 1010) * .85, .16)), [600, 5200], "band"), .36)
    save("kegel", reverb(mix(holz(690, .2), dly(holz(570, .2) * .7, .03), dly(holz(810, .15) * .5, .075), dly(holz(500, .15) * .35, .14)), .45, .12), .6)
    t = T(.5); z = np.repeat(r.uniform(.3, 1, 60), len(t) // 60 + 1)[:len(t)]; save("kiste", mix(filt(noise(.5) * z, [120, 900], "band") * np.sin(np.pi * t / .5) ** .7, .20 * filt(noise(.5) * z, [1500, 4200], "band") * np.sin(np.pi * t / .5), dly(.5 * holz(150, .2), .38)), .55)
    save("rutsch", filt(noise(.6), [500, 3000], "band") * np.sin(np.pi * np.clip(T(.6) / .6, 0, 1)) ** .8, .3)
    t = T(1.7); rum = filt(noise(1.7), [45, 260], "band") * (.7 + .3 * np.sin(2*np.pi*np.cumsum(11 - 3 * t)/SR)) + .25 * filt(noise(1.7), [400, 1300], "band") * (.6 + .4 * np.sin(2*np.pi*np.cumsum(22 - 6 * t)/SR)); save("kugel_rollt", rum * np.clip(t / .05, 0, 1) * np.clip((1.7 - t) / .7, 0, 1), .55)
    t = T(.75); save("lukas", mix(sweep(420 + 1500 * (t / .75) ** 1.4 + 14 * np.sin(2*np.pi*13*t)) * np.clip(t / .03, 0, 1) * np.clip((.75 - t) / .10, 0, 1), .10 * filt(noise(.75), [1500, 6000], "band") * np.sin(np.pi * t / .75), *[dly(.28 * holz(700 + 60 * i, .05), .06 * i ** .9) for i in range(10)]), .34)
    save("pfeif", sweep(1900 - 1350 * (T(.7) / .7) + 20 * np.sin(2*np.pi*9*T(.7))) * np.clip(T(.7) / .03, 0, 1) * np.clip((.7 - T(.7)) / .12, 0, 1), .22)
    pf = lambda m, d: (lambda t: (np.sin(2*np.pi*m2f(m)*t) + .42 * np.sin(4*np.pi*m2f(m)*t + .4) + .20 * np.sin(6*np.pi*m2f(m)*t) + .35 * np.sin(2*np.pi*m2f(m + 12.06)*t) + .07 * filt(noise(d), [1200, 6000], "band")) * np.clip(t / .012, 0, 1) * np.clip((d - t) / .10, 0, 1) * (1 + .10 * np.sin(2*np.pi*6.4*t)))(T(d))
    save("orgelton", reverb(pf(67, .52), .7, .15), .5)
    save("daneben", reverb(mix(ton(58, .30, 3.2), dly(ton(57, .30, 3.2), .30), dly(ton(55, .75, 2.6), .60)), .7, .13), .4)
    t = T(1.5); save("dizzy", reverb(mix(.6 * sweep(900 + 260 * np.sin(2*np.pi*3.1*t) - 160 * t) * env(t, .08, .7), .35 * sweep(1350 + 300 * np.sin(2*np.pi*3.1*t + 2) - 200 * t) * env(t, .08, .6), *[dly(.16 * bell(96 + [0, 4, 7, 4][i % 4], .3, .4), .12 + i * .19) for i in range(6)]), .9, .18), .32)
    def ha(f, d):
        """eine Silbe Lachen: Zungenton durch zwei Vokalfilter, davor ein Hauch"""
        t = T(d); g = f * (1 + .10 * np.exp(-t * 22) - .16 * t / d); x = np.sign(np.sin(2*np.pi*np.cumsum(g)/SR)) * .5 + sum(np.sin(2*np.pi*k*np.cumsum(g)/SR) / k for k in range(1, 18)); y = filt(x, [560, 980], "band") * 1.0 + filt(x, [1150, 1650], "band") * .8 + filt(x, [2400, 3300], "band") * .35; y *= np.clip((t - .035) / .02, 0, 1) * np.clip((d - t) / .06, 0, 1)
        return y + .5 * filt(rng.standard_normal(len(t)), [900, 3800], "band") * env(t, .012, .022)
    save("lach", reverb(mix(*[dly(ha(f, d) * a, o) for f, d, o, a in ((205, .17, 0, 1), (232, .15, .19, .9), (262, .15, .36, 1), (247, .15, .53, .9), (220, .15, .70, .85), (196, .28, .87, .9))]), .7, .13), .5)
    t = T(.55); save("seil", mix(.8 * filt(noise(.55) * (np.sin(2*np.pi*np.cumsum(46 - 26 * t)/SR) > .2), [380, 2200], "band") * env(t, .03, .16), .7 * holz(210, .16), dly(.6 * holz(330, .12), .09)), .45)
    t = T(.55); save("tuer", reverb(mix(.45 * filt(np.tanh(3 * sweep(230 + 170 * (t / .55) + 22 * np.sin(2*np.pi*17*t))), [350, 2400], "band") * np.sin(np.pi * t / .55), dly(1.0 * holz(118, .25), .40), dly(.6 * filt(noise(.12), 700) * env(T(.12), .001, .03), .40)), .5, .12), .5)
    t = T(2.2); save("vorhang", reverb(mix(.9 * filt(noise(2.2), [250, 2600], "band") * np.sin(np.pi * np.clip(t / 2.2, 0, 1)) ** .8 * (.75 + .25 * np.sin(2*np.pi*3.5*t)), *[dly(.16 * blech(2100 + r.uniform(-300, 500), .12, .02), .12 + i * .085 + r.uniform(-.02, .02)) for i in range(20)]), .8, .14), .42)
    t = T(.5); save("trommel", reverb(mix(sweep(150 * (1 + .55 * np.exp(-t * 24))) * env(t, .001, .12), .5 * sweep(262 * (1 + .4 * np.exp(-t * 30))) * env(t, .001, .06), .5 * filt(noise(.06), [250, 3000], "band") * env(T(.06), .0005, .008), .35 * feder(240, 520, .4, 18, .10)), .4, .12), .6)
    save("kauf", reverb(mix(tk_(520), dly(tk_(760) * .7, .05), dly(bell(91, .9, .8) * .6, .11), dly(bell(96, 1.1, .8) * .7, .19), *[dly(.18 * blech(2300 + 170 * i, .15, .03), .24 + .035 * i) for i in range(5)]), .7, .13), .45)
    n = int(4.2 * SR); app = np.zeros((n, 2))                                    # viele kleine Haende, dazu Pfiffe
    for i in range(900):
        o = int(r.uniform(0, 1) ** 1.05 * (n - 3000)); d = T(.05); k = filt(r.standard_normal(len(d)), [r.uniform(700, 1500), r.uniform(2500, 5200)], "band") * env(d, .0005, r.uniform(.006, .014)) * r.uniform(.25, 1); w = r.uniform(.1, .9); app[o:o+len(k), 0] += k * (1 - w); app[o:o+len(k), 1] += k * w
    e = np.clip(T(4.2) / .35, 0, 1) * np.clip((4.2 - T(4.2)) / 1.6, 0, 1); app *= e[:, None]
    for o, f in ((.6, 1500), (1.7, 1750), (2.4, 1350)): d = T(.5); w = sweep(f + 700 * np.sin(np.pi * d / .5)) * np.clip(d / .04, 0, 1) * np.clip((.5 - d) / .1, 0, 1) * .10; app[int(o*SR):int(o*SR)+len(w)] += w[:, None] * np.array([.6, .4])
    save("applaus", reverb(app, .9, .16), .55, 5)
    n = int(2.6 * SR); wi = np.zeros(n); o = 0.
    while o < 2.45: k = T(.12); a = .35 + .65 * (o / 2.45) ** 1.5; x = (filt(noise(.12), [180, 5200], "band") * env(k, .0008, .028) + .5 * np.sin(2*np.pi*196*k) * env(k, .001, .022)) * a * r.uniform(.8, 1); i = int(o * SR); wi[i:i+len(x)] += x[:n - i]; o += r.uniform(.030, .036)
    save("wirbel", reverb(wi, .5, .12), .5)
def run(f): f(); return f.__name__
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    import sys; nur = [globals()[n] for n in sys.argv[1:]]
    with Pool(4) as p: print(p.map(run, nur or [sfx, sfx2, amb, sfx3, n0l1, zirkus], chunksize=1))
