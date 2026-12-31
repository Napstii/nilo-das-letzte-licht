"""Wolken fuers Schlummerland: Panorama mit Wolkentuermen am Horizont (R = Deckung, G = Licht der Sonne, B = Helligkeit von oben) und kachelbare Wolkenoberflaeche (RG = Neigung, B = Hoehe, A = Tiefe).  python3 tools/himmel_traum.py [pano] [flaeche]"""
import os, sys, math; os.environ.setdefault("OMP_NUM_THREADS", "1")
import numpy as np, scipy.ndimage as ni; from PIL import Image; from multiprocessing import Pool
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "textures")
SUN = np.array([-.55, .50, .55]); SUN /= np.linalg.norm(SUN); N = 96; W, H = 3072, 768; V0, V1 = -4., 78.     # Hoehenwinkel unten und oben
_v = None
def vol():
    global _v
    if _v is None:
        r = np.random.default_rng(21); f = np.fft.fftn(r.standard_normal((N, N, N))); k = np.sqrt(sum(np.square(g) for g in np.meshgrid(*[np.fft.fftfreq(N) * N] * 3, indexing="ij"))); k[0, 0, 0] = 1
        q = np.fft.ifftn(f * np.where(k < 2, 0, k ** -1.9)).real; q = (q - q.mean()) / q.std(); a = np.fft.ifftn(np.fft.fftn(r.standard_normal((N, N, N))) * np.where(k < 3, 0, k ** -2.3)).real; a = 1 - np.abs(a / a.std()) * .9
        _v = [np.pad(b.astype(np.float32), ((0, 1),) * 3, mode="wrap") for b in (q, a)]
    return _v
def smp(b, x, y, z, s): return ni.map_coordinates(vol()[b], np.stack([(x / s * N) % N, (y / s * N) % N, (z / s * N) % N]), order=1, mode="nearest")
def dichte(x, y, z):
    r = np.hypot(x, z); gross = smp(0, x, 0 * x + 90, z, 2600.); H_ = 14 + 190 * np.tanh(np.clip(gross * .62 + .16, 0, 2) ** 1.1 * 1.5) * np.clip((r - 260) / 420, 0, 1)          # Hoehe der Wolkentuerme
    bl = smp(1, x, y * 1.05, z, 900.) * .66 + smp(1, x, y, z, 380.) * .27 + smp(1, x, y, z, 170.) * .10; d = np.clip((H_ - y) / 48., -9, 1.2) + bl * 1.25 - .80 - np.clip(-(H_ - y) / 34, 0, 9) * .8
    hoch = np.clip(1 - np.abs(y - 560) / 40, 0, 1); f = smp(0, x * .7, 0 * x, z * 1.4, 2100.) * .5 + smp(0, x, y * 3, z, 520.) * .28; return np.clip(d * 1.6, 0, 1) + np.clip(f - .55, 0, 1) * hoch * .10
def zeilen(rows):
    el = np.radians(V0 + (V1 - V0) * (1 - (np.array(rows) + .5) / H)); a = ((np.arange(W) + .5) / W - .5) * math.tau; E, A = np.meshgrid(el, a, indexing="ij"); dx, dy, dz = np.cos(E) * np.sin(A), np.sin(E), np.cos(E) * np.cos(A); n = E.size; dx, dy, dz = dx.ravel(), dy.ravel(), dz.ravel()
    T = np.ones(n); L = np.zeros(n); B = np.zeros(n); mu = dx * SUN[0] + dy * SUN[1] + dz * SUN[2]; ph = .7 + .9 * np.clip(mu, 0, 1) ** 6; r = np.random.default_rng(rows[0]); t = 200 + r.random(n) * 16
    for i in range(110):
        st = 13 + t * .010; x, y, z = dx * t, 12 + dy * t, dz * t; k = np.nonzero((T > .02) & (y < 640) & (y > -40) & ((y < 330) | (y > 515)))[0]
        if len(k): 
            de = dichte(x[k], y[k], z[k]); q = np.nonzero(de > .004)[0]
            if len(q):
                m = k[q]; sh = sum(dichte(x[m] + SUN[0] * s, y[m] + SUN[1] * s, z[m] + SUN[2] * s) * w for s, w in ((12, .5), (34, .9), (85, 1.5))); li = np.exp(-sh * 1.25) * .82 + .18 * np.exp(-sh * .3); al = 1 - np.exp(-de[q] * st[m] * .062); L[m] += T[m] * al * li * ph[m]; B[m] += T[m] * al * np.clip(.30 + y[m] / 260., .25, 1.0) * (.55 + .45 * np.exp(-de[q] * 1.4)); T[m] *= 1 - al
        t = t + st * np.where((y > 330) & (y < 500) & (dy > .3), 2.2, 1.0)
    return rows, np.stack([1 - T, L, B], 1).reshape(len(rows), W, 3)
def pano(p):
    im = np.zeros((H, W, 3)); 
    for r, c in p.imap_unordered(zeilen, [list(range(i, min(i + 8, H))) for i in range(0, H, 8)]): im[r] = c
    im = ni.gaussian_filter(im, (1.0, 1.0, 0), mode=("nearest", "wrap", "nearest")); im[..., 1] /= 1.35; Image.fromarray((np.clip(im, 0, 1) ** (1 / 2.2) * 255).astype(np.uint8)).save(os.path.join(OUT, "wolken_pano.png")); print("pano", im.max((0, 1)), im.mean((0, 1)))
def flaeche(_=None):
    S = 1024; r = np.random.default_rng(8); yy, xx = np.mgrid[0:S, 0:S] / S
    def kuppeln(n, r0, r1):
        h = np.zeros((S, S)); 
        for _ in range(n):
            cx, cy, R = r.random(), r.random(), r.uniform(r0, r1); k = int(R * S) + 2; ix = (np.arange(-k, k + 1) + int(cx * S)) % S; iy = (np.arange(-k, k + 1) + int(cy * S)) % S; g = np.arange(-k, k + 1) / S; d2 = (g[:, None] ** 2 + g[None] ** 2) / R ** 2; q = np.sqrt(np.clip(1 - d2, 0, 1)) * R * r.uniform(.8, 1.15); t = np.ix_(iy, ix); h[t] = np.maximum(h[t], q)
        return h
    a = kuppeln(90, .075, .15); a = ni.gaussian_filter(a, 5, mode="wrap"); b = ni.gaussian_filter(kuppeln(620, .022, .052), 2.0, mode="wrap"); c = ni.gaussian_filter(kuppeln(4200, .007, .019), 1.1, mode="wrap"); h = a * 1.0 + b * .62 + c * .42; h = (h - h.min()) / np.ptp(h)
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * S / 2; gz = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * S / 2; k = .055; ao = np.clip(.5 + (h - ni.gaussian_filter(h, 26, mode="wrap")) * 2.6, 0, 1); print("neigung", np.abs(gx * k).mean(), np.abs(gx * k).max())
    Image.fromarray((np.stack([np.clip(.5 - gx * k * .5, 0, 1), np.clip(.5 - gz * k * .5, 0, 1), h, ao], 2) * 255).astype(np.uint8), "RGBA").save(os.path.join(OUT, "wolken_n.png"))
if __name__ == "__main__":
    w = sys.argv[1:] or ["pano", "flaeche"]; vol()
    if "flaeche" in w: flaeche()
    if "pano" in w:
        with Pool(4) as p: pano(p)
