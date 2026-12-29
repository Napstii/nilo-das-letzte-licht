"""Leitmotiv und Dateiausgabe fuer tools/band.py. Die Geraeusche mischt tools/klang.py aus Aufnahmen."""
import os, subprocess, numpy as np
SR = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio")
def save(name, x, peak=.85, q=4, loop=0):
    if loop:                                        # Ausklang nahtlos in den Anfang falten
        n = int(loop * SR); y = x[:n].copy(); rest = x[n:2 * n]; y[:len(rest)] += rest; x = y
    x = x / max(np.abs(x).max(), 1e-9) * peak
    if not loop: k = min(400, len(x) // 4); f = np.linspace(1, 0, k); x[-k:] *= f if x.ndim == 1 else f[:, None]
    pcm = (x * 32767).astype("<i2").tobytes(); ch = 1 if x.ndim == 1 else 2
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", str(ch), "-i", "-", "-c:a", "libvorbis", "-q:a", str(q), os.path.join(OUT, name + ".ogg")], input=pcm, check=True)

# ---------- Leitmotiv, gespielt von band.py ----------
PROG = "D A Bm G D A G A Bm F#m G D Em Bm G A".split()
# Leitmotiv "Leuchte mir heim": (Beat, Dauer, MIDI)
MEL = [(0,1.5,74),(1.5,.5,76),(2,2,78), (4,1.5,76),(5.5,.5,74),(6,2,73), (8,1,74),(9,1,78),(10,1.5,81),(11.5,.5,79), (12,3,79),
       (16,1.5,78),(17.5,.5,79),(18,2,81), (20,1,76),(21,1,78),(22,2,79), (24,1.5,78),(25.5,.5,76),(26,1,74),(27,1,71), (28,3.5,73),
       (32,1,78),(33,.5,81),(33.5,.5,83),(34,2,83), (36,1.5,81),(37.5,.5,78),(38,2,76), (40,1,79),(41,1,81),(42,1,83),(43,1,86), (44,3,81),
       (48,1.5,79),(49.5,.5,78),(50,2,76), (52,1.5,78),(53.5,.5,76),(54,2,74), (56,1,71),(57,1,74),(58,1,76),(59,1,78), (60,3.5,76)]
