"""Synthetisiert saemtliche Soundeffekte und die komplette Musik (keine Fremd-Samples)."""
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
def suess():
    """Suesses Paradies: Spieldosen-Swing in G, Klarinette und Spielzeugklavier, zweite Ebene mit Zupfbass und Besen"""
    a, b = Track(118, 128), Track(118, 128); sw = lambda k: np.floor(k) + (.64 if k % 1 else 0)
    CG = {"G": [43, 55, 59, 62, 64], "Em": [40, 52, 55, 59, 62], "Am": [45, 57, 60, 64, 67], "D7": [38, 54, 57, 60, 62], "C": [48, 52, 55, 60, 64], "Cm": [48, 51, 55, 60, 63], "B7": [47, 51, 57, 59, 63], "A7": [45, 55, 57, 61, 64]}
    P = "G G Em Em Am D7 G D7 G G Em Em Am D7 G G C Cm G Em A7 A7 D7 D7 G B7 Em C Am D7 G D7".split()
    M = [(0,1,79),(1,.5,78),(1.5,.5,79),(2,1,83),(3,1,79), (4,.5,76),(4.5,.5,78),(5,1.5,79),(7,1,74), (8,1,76),(9,.5,75),(9.5,.5,76),(10,1,79),(11,1,76), (12,3,71),
         (16,1,72),(17,1,76),(18,1,79),(19,1,81), (20,.5,78),(20.5,.5,79),(21,1,78),(22,1,76),(23,1,74), (24,1.5,79),(25.5,.5,83),(26,2,86), (28,1,84),(29,.5,81),(29.5,.5,78),(30,2,74),
         (32,1,79),(33,.5,78),(33.5,.5,79),(34,1,83),(35,1,79), (36,.5,76),(36.5,.5,78),(37,1.5,79),(39,1,83), (40,1,88),(41,.5,86),(41.5,.5,83),(42,1,79),(43,1,76), (44,3,79),
         (48,1,81),(49,1,79),(50,1,76),(51,1,72), (52,1,78),(53,.5,81),(53.5,.5,84),(54,2,81), (56,1,79),(57,.5,83),(57.5,.5,81),(58,3,79),
         (64,2,76),(66,1,79),(67,1,84), (68,2,75),(70,1,79),(71,1,84), (72,2,83),(74,1,79),(75,1,74), (76,3,76), (80,1,73),(81,1,76),(82,1,79),(83,1,81), (84,1.5,79),(85.5,.5,76),(86,2,73), (88,1,74),(89,1,78),(90,1,81),(91,1,84), (92,3,81),
         (96,1,83),(97,.5,81),(97.5,.5,79),(98,2,83), (100,1,81),(101,.5,78),(101.5,.5,75),(102,2,71), (104,1,76),(105,1,79),(106,1,83),(107,1,79), (108,2,84),(110,2,88), (112,1,86),(113,.5,84),(113.5,.5,81),(114,1,79),(115,1,76), (116,1,78),(117,.5,81),(117.5,.5,79),(118,1,78),(119,1,74), (120,3,79)]
    toy = lambda m, d=.9: bell(m, d, .35) * .7 + .5 * marimba(m, d)
    def klar(m, d): t = T(d + .1); f = m2f(m) * (1 + .004 * np.sin(2*np.pi*5*t) * np.clip((t - .2) * 3, 0, 1)); q = 2*np.pi*np.cumsum(f)/SR; e = np.clip(t / .03, 0, 1) * np.clip((d + .1 - t) / .1, 0, 1); return e * (np.sin(q) + .42*np.sin(3*q) + .20*np.sin(5*q) + .07*np.sin(7*q)) * .7
    for i, c in enumerate(P):
        n = CG[c]; o = i * 4
        for m in n[1:4]: a.add(o, strings(m, 3.8 * a.b, .5), .10, (m % 5 - 2) * .3)
        for k in (0, 1, 2, 3): a.add(o + k, toy(n[1 + (k * 2 + i) % 4] + 12, .7), .16, -.35)
        for k in (1.5, 3.5): a.add(o + sw(k), toy(n[2 + int(k) % 3] + 24, .5), .08, .45)
        w = [n[0], n[1] if n[1] - n[0] < 13 else n[0] + 7, n[0] + 7, n[0] + (4 if c not in ("Em", "Am", "Cm") else 3)]
        for k in range(4): m = w[k]; m = m if m > 38 else m + 12; b.add(o + k, pizz(m, .5), .50, -.05); b.add(o + k, bass(m, .32), .31)
        for k in (1, 3):
            b.add(o + k, snap(), .42, .15)
            for m in n[2:5]: b.add(o + k, pizz(m + 12, .22), .17, .35)
        for k in np.arange(0, 4, .5): b.add(o + sw(k), shaker(), .30 if k % 1 == 0 else .20, -.4)
        for k in (0, 2): b.add(o + k, kick(), .5)
    for t, d, m in M:
        q = sw(t % 4) + 4 * (t // 4); a.add(q, toy(m, 1.3), .27, .12)
        if t >= 32: a.add(q, klar(m - 12, d * a.b * .85), .13, -.15)
        if t < 64 or t >= 96: b.add(q, marimba(m, .6), .24, .2)
        else: b.add(q, klar(m, d * a.b * .8), .12, .25)
    s0 = max(np.abs(a.x).max(), np.abs(b.x).max()); save("mus_suess_a", reverb(a.x, 1.7, .26), .55, 4, a.len); save("mus_suess_b", reverb(b.x, .9, .12), .55, 4, b.len)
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
