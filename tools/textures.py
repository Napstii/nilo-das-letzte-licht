"""Prozedurale, nahtlos kachelnde PBR-Texturen + HDR-Himmel + Kuesten-SDF. Aufruf: textures.py [tex|sky|sdf]"""
import sys, os, math, numpy as np
from multiprocessing import Pool
from PIL import Image, ImageDraw, ImageFilter
from scipy.spatial import cKDTree
from scipy import ndimage as ni
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "blender"))
import layout_common as lc
OUT = os.path.join(lc.ROOT, "assets", "textures")
N = 512

def spec(n, beta, seed, lo=1, ax=1.0, ay=1.0):
    r = np.random.default_rng(seed)
    f = np.fft.fft2(r.standard_normal((n, n)))
    kx, ky = np.meshgrid(np.fft.fftfreq(n) * n * ax, np.fft.fftfreq(n) * n * ay)
    k = np.hypot(kx, ky); k[0, 0] = 1
    a = np.where(k < lo, 0, k ** (-beta / 2)); a[0, 0] = 0
    x = np.fft.ifft2(f * a).real
    return norm(x)
def norm(x):
    lo, hi = np.percentile(x, 0.5), np.percentile(x, 99.5)
    return np.clip((x - lo) / (hi - lo), 0, 1)
def worley(n, cnt, seed, ys=1.0):
    p = np.random.default_rng(seed).random((cnt, 2))
    p[:, 1] *= ys
    t = cKDTree(p, boxsize=[1.0, ys])
    g = np.stack(np.meshgrid((np.arange(n) + .5) / n, (np.arange(n) + .5) / n * ys), -1).reshape(-1, 2)
    d, i = t.query(g, k=2)
    return d[:, 0].reshape(n, n), d[:, 1].reshape(n, n), i[:, 0].reshape(n, n)
def nrm(h, s):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * s
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * s
    v = np.stack([-dx, dy, np.ones_like(h)], -1)
    v /= np.linalg.norm(v, axis=-1, keepdims=True)
    return v * .5 + .5
def ramp(x, stops):
    xs = [s[0] for s in stops]
    return np.stack([np.interp(x, xs, [s[1][c] for s in stops]) for c in range(3)], -1)
def save(name, a):
    Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(os.path.join(OUT, name + ".png"))

def t_grass():
    n1, n2 = spec(N, 1.6, 1, 2), spec(N, .6, 2, 20)
    # kurze Halm-Striche
    r = np.random.default_rng(3); im = Image.new("F", (N, N), 0); d = ImageDraw.Draw(im)
    for _ in range(9000):
        x, y, a, l = r.random() * N, r.random() * N, r.normal(-1.57, .7), r.uniform(5, 15)
        v = r.uniform(.25, 1)
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                X, Y = x + ox, y + oy
                if -20 < X < N + 20 and -20 < Y < N + 20:
                    d.line((X, Y, X + math.cos(a) * l, Y + math.sin(a) * l), fill=v, width=2)
    b = ni.gaussian_filter(np.array(im), .6, mode="wrap")
    v = np.clip(.45 * n1 + .15 * n2 + .45 * b, 0, 1)
    save("grass_a", ramp(v, [(0, (.10, .22, .05)), (.35, (.22, .42, .10)), (.7, (.42, .62, .17)), (1, (.66, .78, .30))]))
    save("grass_n", nrm(b * .7 + n1 * .8, 2.2))
def t_rock():
    warp = (spec(N, 2.2, 11, 1) - .5)
    f1, f2, cid = worley(N, 46, 12, 1.0)
    yy = np.arange(N) / N
    strata = .5 + .5 * np.sin((yy[:, None] * 9 + warp * 2.4) * math.tau)
    strata = strata ** 1.6
    crack = np.clip((f2 - f1) * 22, 0, 1)
    fine = spec(N, 1.5, 13, 3); mic = spec(N, .8, 14, 30)
    cell = np.random.default_rng(5).random(46)[cid]
    h = .45 * strata + .35 * fine + .25 * crack + .12 * cell + .08 * mic
    h = norm(h)
    c = ramp(np.clip(.55 * h + .3 * fine + .15 * cell, 0, 1), [(0, (.20, .15, .13)), (.3, (.42, .32, .26)), (.6, (.68, .55, .43)), (1, (.92, .82, .68))])
    c *= (.72 + .28 * crack)[..., None]
    save("rock_a", c); save("rock_n", nrm(h, 7))
def t_sand():
    rip = spec(N, 2.4, 21, 2, 1, 3); g = spec(N, .3, 22, 40); b = spec(N, 1.8, 23, 1)
    yy = np.arange(N) / N
    w = .5 + .5 * np.sin((yy[:, None] * 14 + rip * 2.2) * math.tau)
    save("sand_a", ramp(np.clip(.4 * b + .25 * w + .35 * g, 0, 1), [(0, (.68, .52, .35)), (.5, (.87, .74, .53)), (1, (.98, .90, .72))]))
    save("sand_n", nrm(w * .5 + g * .25 + b * .4, 3))
def t_wood():
    g = spec(N, 1.7, 31, 1, 1.0, .06) ; f = spec(N, .9, 32, 8, 1.0, .05)
    plank = (np.arange(N) // (N // 4)); xx = np.arange(N) % (N // 4)
    gap = np.clip(np.minimum(xx, N // 4 - xx) / 5., 0, 1)[None, :]
    tone = np.array([.0, .16, -.10, .07])[plank][None, :]
    v = np.clip(.55 * g + .45 * f + tone, 0, 1)
    save("wood_a", ramp(v, [(0, (.24, .13, .07)), (.45, (.50, .31, .17)), (1, (.78, .57, .35))]) * (.35 + .65 * gap)[..., None])
    save("wood_n", nrm(v * .5 + gap * 1.2, 4))
def t_brick():
    rows, cols = 6, 3; h = np.zeros((N, N)); c = np.zeros((N, N)); r = np.random.default_rng(41)
    wx, wy = (spec(N, 2, 42, 2) - .5) * 9, (spec(N, 2, 43, 2) - .5) * 9
    Y, X = np.mgrid[0:N, 0:N].astype(float); X = (X + wx) % N; Y = (Y + wy) % N
    ry = (Y / (N / rows)).astype(int) % rows; X2 = (X + (ry % 2) * N / cols / 2) % N
    cx = (X2 / (N / cols)).astype(int) % cols
    lx = X2 % (N / cols); ly = Y % (N / rows)
    e = np.minimum(np.minimum(lx, N / cols - lx), np.minimum(ly, N / rows - ly))
    m = np.clip((e - 2) / 9, 0, 1); m = m * m * (3 - 2 * m)
    tone = r.random((rows, cols))[ry, cx]; f = spec(N, 1.6, 44, 2); mic = spec(N, .8, 45, 25)
    v = np.clip(.35 * tone + .45 * f + .2 * mic, 0, 1)
    save("brick_a", ramp(v, [(0, (.45, .38, .31)), (.5, (.72, .64, .52)), (1, (.93, .87, .75))]) * (.45 + .55 * m)[..., None])
    save("brick_n", nrm(m * 1.1 + f * .35 + mic * .12, 5))
def t_misc():
    save("detail_n", nrm(spec(N, 1.5, 51, 4) * .6 + spec(N, .6, 52, 30) * .2, 3))
    save("noise", np.stack([spec(N, 2.0, 53, 2), spec(N, 1.2, 54, 5), 1 - norm(worley(N, 90, 55)[0])], -1))
    save("water_n", nrm(spec(N, 2.6, 56, 3) + .25 * spec(N, 1.8, 57, 12), 9))
    s = 256; y, x = np.mgrid[0:s, 0:s] / (s - 1) * 2 - 1; d = np.hypot(x, y); a = np.arctan2(y, x)
    def rgba(n, al): save(n, np.dstack([np.ones((s, s, 3)), np.clip(al, 0, 1)]))
    rgba("p_glow", np.clip(1 - d, 0, 1) ** 2.2)
    rgba("p_star", np.clip(1 - d, 0, 1) ** 3 + .9 * np.clip(1 - np.abs(x * y) * 60 - d, 0, 1))
    puff = np.clip(1 - d * (1.05 + .22 * np.sin(5 * a) + .12 * np.sin(9 * a + 1)), 0, 1)
    import rauch; rauch.main() if hasattr(rauch, "main") else None      # p_puff und p_rauch: runde Wattewolken, siehe tools/rauch.py
    rgba("p_blase", np.clip(.95 * np.exp(-((d - .80) / .085) ** 2) + .30 * (d < .82) + 1.1 * np.exp(-(((x + .34) ** 2 + (y + .38) ** 2) / .018)), 0, 1))
    rgba("p_ring", np.exp(-((d - .8) / .07) ** 2))
def t_leaf():
    S = 1024; r = np.random.default_rng(61); im = Image.new("RGBA", (S, S), (52, 92, 28, 0)); d = ImageDraw.Draw(im)
    for i in range(210):
        rad = S * .40 * math.sqrt(1 - i / 210) ; a = r.random() * math.tau; rad *= r.uniform(.55, 1)
        cx, cy = S / 2 + math.cos(a) * rad, S / 2 + math.sin(a) * rad
        an, L, W = a + r.normal(0, .6), r.uniform(75, 125), r.uniform(26, 40); t = i / 210
        base = np.array([70, 120, 34]) * (1 - t) + np.array([158, 192, 72]) * t; base = base * r.uniform(.82, 1.12)
        def pt(u, v): return (cx + math.cos(an) * u - math.sin(an) * v, cy + math.sin(an) * u + math.cos(an) * v)
        us = np.linspace(-L / 2, L / 2, 12); w = W / 2 * np.sin((us / L + .5) * math.pi) ** .8
        col = tuple(int(c) for c in np.clip(base, 0, 255)); dk = tuple(int(c * .8) for c in col)
        d.polygon([pt(u, v) for u, v in zip(us, w)] + [pt(u, 0) for u in us[::-1]], fill=col + (255,))
        d.polygon([pt(u, -v) for u, v in zip(us, w)] + [pt(u, 0) for u in us[::-1]], fill=dk + (255,))
    im.resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, "leaf.png"))
def t_krume():
    """Teig: Poren und Kruemel, fuer Kekse, Lebkuchen, Biskuit, Waffeln"""
    f1, f2, i1 = worley(N, 420, 71); g1, _, _ = worley(N, 2600, 72); n1, n2 = spec(N, 1.8, 73, 2), spec(N, .9, 74, 12); big = np.random.default_rng(75).random(420)[i1]
    por = np.clip(1 - f1 * 60 / (.5 + big), 0, 1) * (big > .55) + .5 * np.clip(1 - g1 * 105, 0, 1); h = .55 * n1 + .35 * n2 - .8 * por
    save("krume_a", np.repeat(np.clip(.62 + .34 * (n1 - .5) + .26 * (n2 - .5) - .34 * por, 0, 1)[..., None], 3, -1) * np.array([1., .985, .96])); save("krume_n", nrm(norm(h), 5))
def t_watte():
    """Zuckerwatte: feine, verwirbelte Faeden mit fransigem Rand"""
    S_ = 512; r = np.random.default_rng(81); im = Image.new("L", (S_, S_), 0); d = ImageDraw.Draw(im)
    for _ in range(1500):
        a = r.random() * math.tau; q = S_ * .36 * math.sqrt(r.random()); x, y = S_ / 2 + math.cos(a) * q, S_ / 2 + math.sin(a) * q; t = r.random() * math.tau; k = r.normal(0, .10); v = int(r.uniform(90, 255)); p = []
        for i in range(22): p.append((x, y)); x += math.cos(t) * 4; y += math.sin(t) * 4; t += k
        d.line(p, fill=v, width=2)
    m = np.asarray(im).astype(float) / 255; y, x = np.mgrid[0:S_, 0:S_] / S_ * 2 - 1; rr = np.hypot(x, y) + (spec(S_, 2., 82, 3) - .5) * .5; al = np.clip((.86 - rr) * 4, 0, 1) * np.clip(ni.gaussian_filter(m, 3) * 2.2 + (.55 - rr) * 2, 0, 1); c = .72 + .28 * ni.gaussian_filter(m, .8)
    save("watte", np.dstack([c, c, c, np.maximum(al, m * (rr < .95))]))
def suess():
    """Kueste, Schokofluss und Bodenarten vom Suessen Paradies"""
    import suess_common as sc
    S_ = 1024; z, x = np.mgrid[0:S_, 0:S_]; X = sc.X0 + (x + .5) * 256 / S_; Zz = sc.Z0 + (z + .5) * 256 / S_; H = sc.height(X, Zz); land = H > 0
    d = ni.distance_transform_edt(~land) * 256 / S_; ch = ni.gaussian_filter(np.clip(1 - (sc.river(X, Zz) - 1.5) / 3, 0, 1) * (1 - sc.st(94, 122, X)), 3)
    save("kueste_suess", np.dstack([np.clip(d / 24, 0, 1), ch, np.zeros_like(d)])); a, p, c = sc.masks(X, Zz); b = np.dstack([a, p, c])[::2, ::2]; save("boden_suess", b)
def zirkus():
    """Kueste von Zirkus Absurdio"""
    import zirkus_common as zc
    S_ = 1024; z, x = np.mgrid[0:S_, 0:S_]; X = zc.X0 + (x + .5) * 256 / S_; Zz = zc.Z0 + (z + .5) * 256 / S_; land = zc.height(X, Zz) > 0; d = ni.distance_transform_edt(~land) * 256 / S_; save("kueste_zirkus", np.dstack([np.clip(d / 24, 0, 1), np.zeros_like(d), np.zeros_like(d)]))
def cyber():
    """Bin-Bin-Insel: Leiterbahnen (r Bahn, g Loetpunkt, b Laufweg), Riffelblech, Bodenplatten, Zeichen"""
    S_ = 1024; G = 64; q = S_ // G; rnd = np.random.default_rng(5); belegt = np.zeros((G, G), bool); im = Image.new("L", (S_ * 2, S_ * 2), 0); ph = Image.new("L", (S_ * 2, S_ * 2), 0); pad = Image.new("L", (S_ * 2, S_ * 2), 0); d, dp, dd = ImageDraw.Draw(im), ImageDraw.Draw(ph), ImageDraw.Draw(pad); R = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)]
    def strich(D, a, b, f, w):                                       # auf dem Torus zeichnen: jede Linie in neun Kacheln
        for ox in (-G, 0, G):
            for oy in (-G, 0, G):
                p = [((v[0] + ox + .5) * q * 2, (v[1] + oy + .5) * q * 2) for v in (a, b)]
                if max(p[0][0], p[1][0]) < -99 or min(p[0][0], p[1][0]) > 2 * S_ + 99 or max(p[0][1], p[1][1]) < -99 or min(p[0][1], p[1][1]) > 2 * S_ + 99: continue
                if a == b: D.ellipse([p[0][0] - w, p[0][1] - w, p[0][0] + w, p[0][1] + w], fill=f)
                else: D.line(p, fill=f, width=w); [D.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=f) for x, y in p]
    def frei(x, y): return not belegt[y % G, x % G]
    chips = [(8, 8, 12, 9), (36, 30, 14, 14), (10, 42, 9, 13), (46, 6, 9, 9)]
    for x, y, w, h in chips: belegt[y:y + h, x:x + w] = True
    starts = []
    for x, y, w, h in chips:
        for k in range(1, w - 1): starts += [((x + k, y - 1), 6), ((x + k, y + h), 2)]
        for k in range(1, h - 1): starts += [((x - 1, y + k), 4), ((x + w, y + k), 0)]
    rnd.shuffle(starts); starts = [(tuple(a), int(r)) for a, r in starts] + [((int(rnd.integers(G)), int(rnd.integers(G))), int(rnd.integers(4)) * 2) for _ in range(500)]
    for n, (p, r) in enumerate(starts):
        if not frei(*p): continue
        weg = [p]; belegt[p[1] % G, p[0] % G] = True; seit = 0; L = int(rnd.integers(10, 46))
        for _ in range(L):
            o = [r] + ([(r + int(s)) % 8 for s in rnd.permutation([1, -1])] if seit > 2 else []); o = o if rnd.random() < .84 else o[1:] + o[:1]; ok = False
            for k in o:
                a = weg[-1]; b = (a[0] + R[k][0], a[1] + R[k][1])
                if frei(*b) and (k % 2 == 0 or frei(a[0] + R[k][0], a[1]) or frei(a[0], a[1] + R[k][1])): seit = 0 if k != r else seit + 1; r = k; weg.append(b); belegt[b[1] % G, b[0] % G] = True; ok = True; break
            if not ok: break
        if len(weg) < 4:
            continue
        dick = 5 if n % 5 else 11; f0 = int(rnd.integers(0, 200))
        for k in range(len(weg) - 1): strich(d, weg[k], weg[k + 1], 255, dick); strich(dp, weg[k], weg[k + 1], int((f0 + k * 6) % 250) + 5, dick + 14)
        for e in (weg[0], weg[-1]): strich(dd, e, e, 255, 11); strich(dd, e, e, 0, 4); strich(dp, e, e, f0, 14)
    for x, y, w, h in chips:                                         # Umrisse, wo ein Baustein sitzen koennte
        for a, b in (((x + .5, y + .5), (x + w - 1.5, y + .5)), ((x + w - 1.5, y + .5), (x + w - 1.5, y + h - 1.5)), ((x + w - 1.5, y + h - 1.5), (x + .5, y + h - 1.5)), ((x + .5, y + h - 1.5), (x + .5, y + .5))): strich(dd, a, b, 110, 4)
    save("platine", np.dstack([np.asarray(i.resize((S_, S_), k)).astype(float) / 255 for i, k in ((im, 1), (pad, 1), (ph, 0))]))
    S2 = 512; y, x = np.mgrid[0:S2, 0:S2] / S2 * 8; h = np.zeros((S2, S2))                  # Riffelblech: Traenen im Wechsel
    for i in range(8):
        for j in range(8):
            a = PI_4 if (i + j) % 2 else -PI_4; dx, dy = x - i - .5, y - j - .5; u, v = dx * math.cos(a) + dy * math.sin(a), -dx * math.sin(a) + dy * math.cos(a); h = np.maximum(h, np.clip(1 - np.maximum(np.abs(u) / .40, 0) ** 2 - (v / .10) ** 2, 0, 1) ** .5)
    save("riffel_n", nrm(h + .04 * spec(S2, 1.2, 91, 8), 5)); k = spec(S2, 1.4, 92, 6)
    # Zeichensatz fuer Datenregen und Bildschirme: 16 x 8 Felder aus 5x7-Punkten, dazu 0 und 1
    rz = np.random.default_rng(9); z = np.zeros((8 * 16, 16 * 16)); NULL_ = ["01110", "10001", "10011", "10101", "11001", "10001", "01110"]; EINS = ["00100", "01100", "00100", "00100", "00100", "00100", "01110"]
    for n in range(128):
        m = np.array([[int(c) for c in r] for r in (NULL_ if n % 2 == 0 else EINS)]) if n < 64 else np.repeat(rz.random((7, 5)) < .48, 1, 0); m = np.kron(m, np.ones((2, 2))); yy, xx = n // 16 * 16, n % 16 * 16; z[yy + 1:yy + 15, xx + 3:xx + 13] = m
    save("zeichen", np.dstack([np.kron(z, np.ones((2, 2)))] * 3))
    import cyber_common as cc
    H, _ = cc.karte(); land = np.kron(H > -60, np.ones((4, 4))) > 0; d = ni.distance_transform_edt(~land) * .5; save("kueste_cyber", np.dstack([np.clip(d / 24, 0, 1), np.kron(H == cc.SEE, np.ones((4, 4))), np.zeros_like(d)]))
PI_4 = math.pi / 4
def tex(f): f(); return f.__name__

# ---------- Himmel ----------
SUN = np.array([-.65, .60, .35]); SUN = SUN / np.linalg.norm(SUN)
_vol = None
def vol():
    global _vol
    if _vol is None:
        n = 96; r = np.random.default_rng(77); f = np.fft.fftn(r.standard_normal((n, n, n)))
        k = np.sqrt(sum(np.square(g) for g in np.meshgrid(*[np.fft.fftfreq(n) * n] * 3, indexing="ij"))); k[0, 0, 0] = 1
        _vol = np.fft.ifftn(f * np.where(k < 2, 0, k ** -1.95)).real; _vol = np.pad(((_vol - _vol.mean()) / _vol.std()).astype(np.float32), ((0, 1),) * 3, mode="wrap")
    return _vol
def smp(p, s):
    n = 96; q = (p / s * n) % n
    return ni.map_coordinates(vol(), q.reshape(-1, 3).T, order=1, mode="nearest").reshape(p.shape[:-1])
def dens(p):
    h = np.clip((p[..., 1] - 1.0) / 1.5, 0, 1)
    prof = np.clip(h * 7, 0, 1) * np.clip((1 - h) * 1.7, 0, 1)
    return np.clip(smp(p * [1, .9, 1], 15.) * .62 + smp(p, 4.1) * .20 - .62 - (1 - prof) * 1.4, 0, 1)
SKY_W = 3072
def sky_rows(rows):
    W, H = SKY_W, SKY_W // 2
    v = (np.array(rows) + .5) / H; u = (np.arange(W) + .5) / W
    th = v[:, None] * math.pi; ph = u[None, :] * math.tau
    d = np.stack([np.sin(th) * np.sin(ph) * -1, np.broadcast_to(np.cos(th), (len(rows), W)), np.sin(th) * np.cos(ph)], -1)
    d[..., 0] = -np.sin(th) * np.sin(ph); d[..., 2] = -np.sin(th) * np.cos(ph) * -1
    # Godot-Panorama: u = atan2(x,-z)/TAU + .5
    a = (u - .5) * math.tau; d[..., 0] = np.sin(th) * np.sin(a)[None, :]; d[..., 2] = -np.sin(th) * np.cos(a)[None, :]
    y = d[..., 1]; mu = np.clip(d @ SUN, -1, 1); e = np.clip(y, 0, 1)
    ze, mid, hz = np.array([.075, .20, .50]), np.array([.30, .52, .82]), np.array([.98, .80, .63])
    t1 = np.clip(e / .22, 0, 1)[..., None]; t2 = np.clip((e - .12) / .7, 0, 1)[..., None] ** .8
    c = hz * (1 - t1) ** 2 + mid * (1 - (1 - t1) ** 2); c = c * (1 - t2) + ze * t2
    c = c + np.array([1., .72, .42]) * (.32 * np.clip(mu, 0, 1)[..., None] ** 6 + .8 * np.clip(mu, 0, 1)[..., None] ** 90)
    if (y > .015).any():
        T = np.ones(y.shape); L = np.zeros(y.shape + (3,)); yy = np.maximum(y, .015)
        phase = .55 + 1.6 * np.clip(mu, 0, 1) ** 10
        steps = 48; dt = 1.5 / steps / yy; dt = np.minimum(dt, .36)
        jit = np.random.default_rng(rows[0]).random(y.shape)            # versetzte Startpunkte statt sichtbarer Schichten
        for i in range(steps):
            p = d * ((1.0 / yy) + (i + jit) * dt)[..., None]
            de = dens(p) * (y > .015)
            if de.max() <= 0: continue
            sh = sum(dens(p + SUN * s) * w for s, w in ((.12, .2), (.35, .35), (.8, .5)))
            li = np.exp(-sh * 7.5)
            h = np.clip((p[..., 1] - 1) / 1.5, 0, 1)[..., None]
            col = np.array([1.75, 1.42, 1.08]) * (li * phase)[..., None] * 1.25 + np.array([.42, .52, .74]) * (.45 + .55 * h)
            a_ = 1 - np.exp(-de * dt * 13)
            L += (T * a_)[..., None] * col; T *= 1 - a_
        fade = np.clip((y - .02) / .16, 0, 1)[..., None]
        c = c * (1 - fade * (1 - T[..., None])) + L * fade
    if (y < 0).any():
        g = np.clip(-y / .25, 0, 1)[..., None]; lo = hz * .85 * (1 - g) + np.array([.10, .30, .38]) * g
        c = np.where(y[..., None] < 0, lo, c)
    return rows, c.astype(np.float32)
def write_hdr(path, img):
    m = img.max(-1); e = np.ceil(np.log2(np.maximum(m, 1e-9))); s = np.ldexp(1.0, (8 - e).astype(int))
    px = np.zeros(img.shape[:2] + (4,), np.uint8); px[..., :3] = np.clip(img * s[..., None], 0, 255); px[..., 3] = e + 128
    with open(path, "wb") as f:
        f.write(b"#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y %d +X %d\n" % img.shape[:2])
        for row in px:                                      # RLE-Zeilen (literal)
            f.write(bytes([2, 2, img.shape[1] >> 8, img.shape[1] & 255]))
            for ch in range(4):
                for i in range(0, img.shape[1], 128): f.write(bytes([128]) + row[i:i + 128, ch].tobytes())
def sky(pool):
    vol(); H = SKY_W // 2
    img = np.zeros((H, SKY_W, 3), np.float32)
    for rows, c in pool.imap_unordered(sky_rows, [list(range(i, min(i + 16, H))) for i in range(0, H, 16)]): img[rows] = c
    img = ni.gaussian_filter(img, (.7, .7, 0), mode=("nearest", "wrap", "nearest")); write_hdr(os.path.join(OUT, "sky.hdr"), img)
    Image.fromarray((np.clip(img / (1 + img * .35), 0, 1) ** (1 / 2.2) * 255).astype(np.uint8)).resize((1024, 512)).save("/tmp/claude-0/s/401147757561/scratchpad/sky_prev.png")
def sdf():
    L = lc.load(); S = 1024; ext = 128.; cx, cz = 10., -66.       # Weltbereich 256 m
    z, x = np.mgrid[0:S, 0:S]; X = cx - ext + (x + .5) * 2 * ext / S; Z = cz - ext + (z + .5) * 2 * ext / S
    m = np.zeros((S, S), bool)
    for i in L["islands"]:
        r = lc.outline(i); t = np.linspace(0, math.tau, 721); rr = np.array([r(a) for a in t]) * lc.side_scale(i, i["y"])
        dx, dz = (X - i["x"]) / i["rx"], (Z - i["z"]) / i["rz"]
        if i["name"] == "huegel": continue
        m |= np.hypot(dx, dz) < np.interp(np.arctan2(dz, dx) % math.tau, t, rr)
    dist = ni.distance_transform_edt(~m) * 2 * ext / S
    save("shore", np.clip(dist / 24., 0, 1))
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); what = sys.argv[1:] or ["tex", "sdf", "suess", "zirkus", "cyber", "sky"]
    if "sky" in what: vol()
    with Pool(4) as p:
        if "tex" in what: print(p.map(tex, [t_grass, t_rock, t_sand, t_wood, t_brick, t_misc, t_leaf, t_krume, t_watte]))
        if "sdf" in what: sdf()
        if "suess" in what: print(p.map(tex, [t_krume, t_watte, suess]))
        if "zirkus" in what: print(p.map(tex, [zirkus]))
        if "cyber" in what: print(p.map(tex, [cyber]))
        if "sky" in what: sky(p)
