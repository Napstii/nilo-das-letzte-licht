"""Synthetisiert saemtliche Soundeffekte und die komplette Musik (keine Fremd-Samples)."""
import os, subprocess, tempfile, numpy as np
from multiprocessing import Pool
from scipy.signal import butter, sosfilt, lfilter, fftconvolve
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

# ---------- Musik ----------
CH = {"D": [50, 57, 62, 66, 69], "A": [49, 57, 61, 64, 69], "Bm": [47, 54, 59, 62, 66], "G": [43, 55, 59, 62, 67], "F#m": [42, 54, 57, 61, 66], "Em": [40, 52, 55, 59, 64], "E": [40, 52, 56, 59, 64]}
PROG = "D A Bm G D A G A Bm F#m G D Em Bm G A".split()
# Leitmotiv "Leuchte mir heim": (Beat, Dauer, MIDI)
MEL = [(0,1.5,74),(1.5,.5,76),(2,2,78), (4,1.5,76),(5.5,.5,74),(6,2,73), (8,1,74),(9,1,78),(10,1.5,81),(11.5,.5,79), (12,3,79),
       (16,1.5,78),(17.5,.5,79),(18,2,81), (20,1,76),(21,1,78),(22,2,79), (24,1.5,78),(25.5,.5,76),(26,1,74),(27,1,71), (28,3.5,73),
       (32,1,78),(33,.5,81),(33.5,.5,83),(34,2,83), (36,1.5,81),(37.5,.5,78),(38,2,76), (40,1,79),(41,1,81),(42,1,83),(43,1,86), (44,3,81),
       (48,1.5,79),(49.5,.5,78),(50,2,76), (52,1.5,78),(53.5,.5,76),(54,2,74), (56,1,71),(57,1,74),(58,1,76),(59,1,78), (60,3.5,76)]
class Track:
    def __init__(s, bpm, beats, tail=3): s.b = 60 / bpm; s.len = beats * s.b; s.x = np.zeros((int((s.len + tail) * SR), 2)); s.r = np.random.default_rng(9)
    def add(s, beat, y, g=1., pan=0.):
        i = max(0, int((beat * s.b + s.r.normal(0, .003)) * SR)); e = min(len(s.x), i + len(y))
        s.x[i:e, 0] += y[:e - i] * g * np.cos((pan + 1) * np.pi / 4); s.x[i:e, 1] += y[:e - i] * g * np.sin((pan + 1) * np.pi / 4)
def world():
    a, b = Track(108, 128), Track(108, 128)
    for rep in range(2):
        for i, c in enumerate(PROG):
            o = rep * 64 + i * 4; n = CH[c]
            for m in n[1:4]: a.add(o, strings(m, 4 * a.b), .20, (m % 5 - 2) * .25)
            for k, idx in enumerate((1, 3, 2, 4, 3, 2, 4, 3)): a.add(o + k * .5, piano(n[idx] + 12, 1.1, .7), .17, -.25)
            for k in (0, 1.5, 2.5): b.add(o + k, bass(n[0] if n[0] > 40 else n[0] + 12, .55), .62)
            for k in np.arange(0, 4, .5): b.add(o + k, marimba(n[1 + int(k * 2 + i) % 4] + 12, .6), .30 if k % 1 else .2, .4)
            for k in (1, 3): b.add(o + k, snap(), .5, .1)
            for k in (0, 2, 2.75): b.add(o + k, kick(), .75)
            for k in np.arange(0, 4, .25): b.add(o + k, shaker(), .34 if (k * 2) % 2 == 1 else .16, -.4)
            for k in (.5, 1.5, 2.5, 3.5): b.add(o + k, pizz(n[2 + int(k) % 3], .4), .22, -.3)
        for t, d, m in MEL:
            if rep == 0: a.add(t, flute(m, d * a.b * .95), .26, .15); a.add(t, bell(m + 12, 1.2, .6), .06, .3)
            else:
                a.add(64 + t, bell(m, 1.6), .20, .2); a.add(64 + t, strings(m, d * a.b, .1), .22, -.1)
                b.add(64 + t, marimba(m, .7), .30, .1); b.add(64 + t, flute(m - 12, d * a.b * .9), .12, -.2)
    s = max(np.abs(a.x).max(), np.abs(b.x).max())
    save("mus_world_a", reverb(a.x, 2.2, .3), .55, 4, a.len); save("mus_world_b", reverb(b.x, 1.0, .14), .55, 4, b.len)
def title():
    a = Track(68, 64, 5)
    for i, c in enumerate(PROG):
        n = CH[c]
        for k, idx in enumerate((0, 1, 2, 3, 4, 3, 2, 1)): a.add(i * 4 + k * .5, piano(n[idx], 2.6, .55), .22, -.2)
        for m in n[1:4]: a.add(i * 4, strings(m, 4 * a.b, 1.0), .13 + .06 * (i > 7), (m % 5 - 2) * .3)
    for t, d, m in MEL:
        a.add(t, piano(m, 3., .8), .42, .1)
        if t >= 32: a.add(t, strings(m, d * a.b, .25), .2, .2)
    save("mus_title", reverb(a.x, 3.2, .4), .7, 4, a.len)
def memory():
    a = Track(72, 32, 5)
    for i, c in enumerate(PROG[:8]):
        n = CH[c]
        for m in n[1:4]: a.add(i * 4, strings(m, 4 * a.b, 1.2), .10, (m % 5 - 2) * .3)
        for k in range(4): a.add(i * 4 + k, bell(n[1 + k % 4] + 12, 2, .4), .10, -.3)
    for t, d, m in MEL:
        if t < 32: a.add(t, bell(m + 12, 2.6, .8), .30, .15)
    save("mus_memory", reverb(a.x, 3.4, .42), .6, 4, a.len)
def finale():
    a = Track(80, 64, 6)
    for i, c in enumerate(PROG):
        n = CH[c]; o = i * 4; g = .6 + .4 * min(i / 8, 1)
        for m in n[1:]: a.add(o, strings(m, 4 * a.b, .25), .19 * g, (m % 5 - 2) * .35)
        a.add(o, strings(n[0], 4 * a.b, .2), .3 * g); a.add(o, tom(n[0]), .8 * g); a.add(o + 2.5, tom(n[0]), .4 * g)
        for k, idx in enumerate((1, 2, 3, 4) * 2): a.add(o + k * .5, piano(n[idx] + 12, 1.6, .8), .16, .3)
        for k in np.arange(0, 4, .5): a.add(o + k, bell(n[1 + int(k * 2) % 4] + 24, .8, .4), .035, -.5)
    for t, d, m in MEL:
        a.add(t, horn(m - 12, d * a.b), .20, -.2); a.add(t, strings(m, d * a.b, .08), .34, .1); a.add(t, piano(m, 2.5, 1), .24)
        if t >= 32: a.add(t, strings(m + 12, d * a.b, .1), .2, .3); a.add(t, flute(m, d * a.b), .12, -.4)
    save("mus_finale", reverb(a.x, 2.8, .34), .8, 4, a.len)
def boss():
    a = Track(144, 64); pr = "Bm Bm G A Bm Bm Em F#m Bm Bm G A Em G F#m F#m".split()
    for i, c in enumerate(pr):
        n = CH[c]; o = i * 4
        for k in np.arange(0, 4, .5): a.add(o + k, bass(n[0] if n[0] > 41 else n[0] + 12, .22), .6); a.add(o + k, pizz(n[1 + int(k * 2) % 3], .3), .35, .3)
        for k in (0, .75, 1.5, 2.5, 3): a.add(o + k, tom(38 + (k == 3) * 5), .8)
        for k in (1, 3): a.add(o + k, snap(), .8)
        for k in np.arange(0, 4, .25): a.add(o + k, shaker(), .3, -.3)
        for m in n[1:4]: a.add(o, strings(m, 3.6 * a.b, .04), .14, (m % 5 - 2) * .3)
    for r in (0, 32):
        for t, d, m in [(0,1,66),(1,.5,71),(1.5,.5,73),(2,1.5,74),(3.5,.5,73),(4,2,71),(6,2,66),(8,1,67),(9,1,71),(10,1.5,74),(11.5,.5,76),(12,3,73),(16,1,66),(17,.5,71),(17.5,.5,73),(18,1.5,74),(19.5,.5,76),(20,2,78),(22,2,74),(24,1.5,76),(25.5,.5,74),(26,2,71),(28,3,70)]:
            a.add(r + t, horn(m - 12, d * a.b), .28, -.1)
            if r: a.add(r + t, strings(m, d * a.b, .03), .25, .2)
    save("mus_boss", reverb(a.x, 1.2, .18), .7, 4, a.len)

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
# Spielzeugkapelle fuers Suesse Paradies
def uke(m, d=.8, seed=0):
    """Gezupfte Nylonsaite (Karplus-Strong), Verzoegerung mit Nachkommastelle, damit sie stimmt"""
    f = m2f(m); L = SR / f - .5; n = int(L); fr = L - n; r = np.random.default_rng(seed + m); x = np.zeros(int(d * SR)); x[:n] = filt(r.uniform(-1, 1, n), 4200); g = .5 ** (1 / (f * .30))
    a = np.zeros(n + 3); a[0] = 1; w = np.convolve([1 - fr, fr], [.5, .5]); a[n:n + 3] -= g * w; y = lfilter([1.], a, x); return filt(y, 140, "high") * np.clip((d - T(d)) / .05, 0, 1)
FORM = {"a": ((950, 170, 1.), (1500, 200, .62), (3300, 320, .34), (4300, 420, .20)), "u": ((420, 110, 1.), (950, 150, .42), (3000, 320, .12), (4100, 420, .07)), "n": ((330, 100, .8), (1300, 300, .10), (2900, 400, .05), (4000, 500, .03))}
def kinder(m, d, vok="a", kinder_=5, seed=0, rutsch=1.2):
    """Kleiner Kinderchor: Obertoene unter Formanten. Jede Silbe beginnt mit n/l und rutscht von unten auf den Ton"""
    r = np.random.default_rng(seed * 131 + m); n = int((d + .16) * SR); out = np.zeros(n + 2000)
    for q in range(kinder_):
        t = np.arange(n) / SR; ce = .03 + (q - (kinder_ - 1) / 2) * .055; sp = r.uniform(.94, 1.10); vib = .12 * np.sin(2*np.pi*r.uniform(5, 6.2)*t + r.uniform(0, 6)) * np.clip((t - .22) * 4, 0, 1)
        f = m2f(m + ce + vib - rutsch * np.exp(-t / .035) + .05 * filt(r.standard_normal(n), 6) / .02); ph = 2*np.pi*np.cumsum(f) / SR; o = np.zeros(n); u = np.clip((t - .035) / .045, 0, 1)
        for k in range(1, 15):
            fk = m2f(m) * k
            if fk > 7000: break
            ga, gn = (sum(g / (1 + ((fk - F * sp) / B) ** 2) for F, B, g in FORM[v]) + .02 for v in (vok, "n")); o += np.sin(k * ph + k * k) * (ga * u + gn * (1 - u)) / k ** .55
        o += .05 * filt(r.standard_normal(n), [2500, 7000], "band") * u; e = np.clip(t / .02, 0, 1) * np.clip((d + .16 - t) / .13, 0, 1) * (.8 + .2 * np.exp(-t * 5)); i = int(r.uniform(0, .022) * SR); out[i:i + n] += o * e * r.uniform(.8, 1.1)
    return out / kinder_
def pfiff(m, d, hoch=1.5):
    t = T(d + .07); f = m2f(m - hoch * np.exp(-t / .03) + .16 * np.sin(2*np.pi*6*t) * np.clip((t - .16) * 5, 0, 1)); p = 2*np.pi*np.cumsum(f) / SR
    return np.clip(t / .025, 0, 1) * np.clip((d + .07 - t) / .06, 0, 1) * (np.sin(p) + .06 * np.sin(2 * p) + .05 * filt(noise(d + .07), [1800, 7000], "band")[:len(t)])
def kazoo(m, d):
    t = T(d + .06); f = m2f(m - .8 * np.exp(-t / .04) + .14 * np.sin(2*np.pi*5.6*t) * np.clip((t - .15) * 5, 0, 1)); p = 2*np.pi*np.cumsum(f) / SR; x = np.tanh(3.5 * (np.sin(p) + .4 * np.sin(2 * p + .6))) * (1 + .25 * np.sin(p * .5))
    return filt(filt(x, 380, "high"), 3000) * np.clip(t / .02, 0, 1) * np.clip((d + .06 - t) / .05, 0, 1) * .6
def tuba(m, d=.34):
    t = T(d + .08); f = m2f(m) * (1 + .02 * np.exp(-t / .02)); p = 2*np.pi*np.cumsum(f) / SR; h = np.exp(-t * 5); return sum(np.sin(k * p) / k ** (1.0 + .8 * (1 - h)) for k in range(1, 9)) * np.clip(t / .018, 0, 1) * np.clip((d + .08 - t) / .09, 0, 1) * .6
def klatsch(seed=0):
    """Vier Paar Haende, nicht ganz gleichzeitig"""
    r = np.random.default_rng(seed + 50); x = np.zeros(int(.26 * SR))
    for i in range(7): f = r.uniform(900, 1700); y = filt(r.standard_normal(int(.12 * SR)), [f, f * 2.6], "band") * env(T(.12), .0006, r.uniform(.012, .022)); j = int(r.uniform(0, .020) * SR); x[j:j + len(y)] += y * r.uniform(.6, 1)
    return x * .55
def flutsch(a, b, d): t = T(d); return pfiff_roh(a + (b - a) * (t / d) ** 1.3 + .25 * np.sin(2*np.pi*7*t), t, d)
def pfiff_roh(m, t, d): p = 2*np.pi*np.cumsum(m2f(m)) / SR; return (np.sin(p) + .12 * np.sin(3 * p)) * np.clip(t / .02, 0, 1) * np.clip((d - t) / .04, 0, 1)

# Der Ohrwurm: Kinderruf (5 5 3 6 5 3), dann ein Juchzer nach oben und zweimal klatschen. (Beat, Dauer, MIDI, Silbe)
RUF = [(0,.5,74,"a"),(.5,.5,74,"a"),(1,1,71,"a"),(2,1,76,"a"),(3,.5,74,"a"),(3.5,.5,71,"a"), (4,1,79,"u"),(5,1.4,83,"u"),
       (8,.5,76,"a"),(8.5,.5,76,"a"),(9,1,72,"a"),(10,1,78,"a"),(11,.5,76,"a"),(11.5,.5,72,"a"), (12,1,81,"u"),(13,1.4,84,"u"),
       (16,.5,74,"a"),(16.5,.5,74,"a"),(17,1,71,"a"),(18,1,76,"a"),(19,.5,74,"a"),(19.5,.5,71,"a"), (20,.5,79,"a"),(20.5,.5,81,"a"),(21,1,83,"a"),(22,.5,84,"a"),(22.5,.5,83,"a"),(23,1,81,"a"),
       (24,1,86,"a"),(25,.5,83,"a"),(25.5,.5,79,"a"),(26,1,81,"a"),(27,1,78,"a"), (28,1.6,79,"a")]
KLATSCH = (7, 7.5, 15, 15.5, 30, 30.5, 31)
def suess():
    """Suesses Paradies: Freude ueber was Suesses. Form: Ruf, Ruf mit Chor, Huepfen, Ruf, Heimlich naschen, Ruf mit allen"""
    a, b = Track(132, 192), Track(132, 192); sw = lambda q: np.floor(q) + (.62 if q % 1 == .5 else q % 1)
    CG = {"G": [43, 55, 59, 62, 67], "C": [48, 55, 60, 64, 67], "Am": [45, 57, 60, 64, 69], "D7": [50, 57, 60, 62, 66], "C#o": [49, 55, 58, 64, 67], "E7": [52, 56, 59, 62, 68], "A7": [45, 55, 61, 64, 67], "Em": [52, 55, 59, 64, 67], "B7": [47, 57, 59, 63, 66], "G/D": [50, 55, 59, 62, 67]}
    R_ = "G G Am D7 G C G/D G".split(); H_ = "C C#o G/D E7 A7 A7 D7 D7".split(); N_ = "Em B7 Em B7 C G A7 D7".split()
    # Huepfen: greift das Leitmotiv "Leuchte mir heim" auf (lang, kurz, lang), eine Quarte tiefer und vergnuegt
    HUE = [(0,1.5,72),(1.5,.5,74),(2,2,76), (4,1.5,79),(5.5,.5,76),(6,2,73), (8,1.5,74),(9.5,.5,76),(10,2,79), (12,1.5,83),(13.5,.5,80),(14,2,76),
           (16,.5,81),(16.5,.5,81),(17,1,79),(18,1,76),(19,1,73), (20,.5,81),(20.5,.5,81),(21,1,79),(22,1,76),(23,1,79), (24,.5,74),(24.5,.5,76),(25,.5,78),(25.5,.5,79),(26,.5,81),(26.5,.5,83),(27,.5,84),(27.5,.5,85), (28,1.5,86)]
    NAS = [(0,.3,64),(1,.3,63),(2,.3,64),(3,.3,67), (4,.3,66),(5,.3,63),(6,.7,59), (8,.3,64),(9,.3,63),(10,.3,64),(11,.3,71), (12,.3,69),(13,.3,66),(14,.7,63),
           (16,.4,64),(16.5,.4,67),(17,.8,72),(18.5,.8,72), (20,.4,62),(20.5,.4,67),(21,.8,71),(22.5,.8,71), (24,.4,61),(24.5,.4,64),(25,.4,67),(25.5,.4,69),(26,.9,73),(27,.9,76)]
    toy = lambda m, d=.9: bell(m, d, .35) * .55 + .6 * marimba(m, d)
    for teil, (art, P) in enumerate((("ruf1", R_), ("ruf2", R_), ("hue", H_), ("ruf3", R_), ("nasch", N_), ("ruf4", R_))):
        O = teil * 32; heim = art == "nasch"
        for i, c in enumerate(P):
            n = CG[c]; o = O + i * 4; halt = art in ("hue", "nasch") and i == 7                                     # vor dem Ruf kurz die Luft anhalten
            if not heim:                                                                                            # Ukulele schrammelt
                for k, g in ((0, .9), (1, .7), (1.5, .55), (2.5, .75), (3, .65), (3.5, .5)):
                    if halt and k > 0: continue
                    for j, m in enumerate(n[1:5] if k % 1 == 0 else n[4:0:-1]): a.add(o + sw(k) + j * .022, uke(m + 12, .55, i), .15 * g, -.38 + j * .04)
            elif not halt:
                for k in (1, 3):
                    for m in n[2:5]: a.add(o + k, pizz(m + 12, .22), .13, .3)
            if not halt:
                for k in (0, 2): m = n[0] if k == 0 else (n[0] - 5 if n[0] >= 48 else n[0] + 7); b.add(o + k, tuba(m), .40 if not heim else .24); b.add(o + k, bass(m, .3), .22); b.add(o + k, kick(), .42); a.add(o + k, pizz(m if m > 42 else m + 12, .4), .26)
                for k in (1, 3): b.add(o + k, filt(noise(.12), [1500, 7000], "band") * env(T(.12), .001, .03), .20 if not heim else .08, .1)
                for k in np.arange(0, 4, .5): b.add(o + sw(k), shaker(), .22 if k % 1 == 0 else .32, -.45)
                if not heim:
                    for k, idx in enumerate((1, 3, 2, 4, 3, 4, 2, 3)): b.add(o + sw(k * .5), marimba(n[idx] + 12, .4), .13 if k % 2 else .17, .5)
            if art == "ruf4" and i % 2 == 0:
                for m in n[1:4]: a.add(o, strings(m + 12, 7.6 * a.b, .25), .05, (m % 5 - 2) * .3)
        S_ = lambda t: O + sw(t % 4) + 4 * (t // 4)
        if art.startswith("ruf"):
            for j, (t, d, m, v) in enumerate(RUF):
                q = S_(t); L = d * a.b; a.add(q, toy(m + 12, 1.0), .15, .22); a.add(q, toy(m, .9), .20, .15)
                if art != "ruf1": a.add(q, kinder(m - 12, L * .86, v, 6, j, 2.6 if v == "u" else 1.2), .62 if art == "ruf4" else .52, -.08)
                if art in ("ruf1", "ruf4"): a.add(q, pfiff(m + 12, L * .85), .085, -.3)
                if art in ("ruf3", "ruf4"): b.add(q, kazoo(m - 12, L * .82), .15, .35)
                b.add(q, marimba(m + 12, .4), .16, .25)
                if v == "u": b.add(q, bell(m + 12, 1.2, .5), .10, -.4)
            for j, t in enumerate(KLATSCH): a.add(S_(t), klatsch(j), .62, -.15 + .3 * (j % 2)); b.add(S_(t), klatsch(j + 9), .50, .2)
            if art == "ruf4":                                                                                       # Gegenstimme: laeuft dem Ruf hinterher
                for t, d, m in ((6,1,79),(14,1,81),(14.5,.5,78)): a.add(S_(t), pfiff(m + 12, d * a.b * .7), .06, .5)
        elif art == "hue":
            for j, (t, d, m) in enumerate(HUE):
                q = S_(t); L = d * a.b; a.add(q, pfiff(m + 12, L * .9), .11, -.2); a.add(q, toy(m, 1.1), .20, .2); b.add(q, marimba(m + 12, .5), .16, .3)
                if j < 12: a.add(q, kinder(m - 12, L * .9, "u", 5, j + 40, .8), .42, .1)
                if j >= 21: b.add(q, tom(50 + j - 21), .14, -.2)
        else:
            for j, (t, d, m) in enumerate(NAS):
                q = S_(t); a.add(q, pizz(m, .3), .42, -.1); a.add(q, pizz(m + 12, .25), .16, .2); a.add(q, toy(m + 24, .5), .07, .4)
                if t >= 16: a.add(q, kinder(m, d * a.b * .9, "u", 4, j + 80, .6), .34, 0)
                else: b.add(q, kazoo(m, d * a.b * .8), .12, .3)
            for t in (3.5, 7, 7.5, 11.5, 15, 15.5): a.add(S_(t), snap(), .26, .35)
        if art in ("hue", "nasch"): a.add(O + 28 + (0 if art == "nasch" else 1), flutsch(74, 98, 1.5 * a.b), .10, .1); [a.add(S_(t), klatsch(int(t * 2)), .62, 0) for t in (30, 30.5, 31)]
    s0 = max(np.abs(a.x).max(), np.abs(b.x).max()); save("mus_suess_a", reverb(np.tanh(a.x / s0 * 2.0) * s0, 1.3, .20), .55, 4, a.len); save("mus_suess_b", reverb(np.tanh(b.x / s0 * 1.6) * s0, .8, .11), .36, 4, b.len)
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
def run(f): f(); return f.__name__
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    import sys; nur = [globals()[n] for n in sys.argv[1:]]
    with Pool(4) as p: print(p.map(run, nur or [world, finale, title, sfx, sfx2, amb, boss, memory, suess, sfx3], chunksize=1))
