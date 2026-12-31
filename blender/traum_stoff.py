"""Weiche Sachen fuers Schlummerland: Kissen, Matratzen, Decken, Kordeln.  Wird von traum_teile.py und traum_figuren.py benutzt"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cyber_teile import *
from cyber_figuren import rb
def D(n): return mat("d_" + n, (.6, .5, .6), 0, .9)
def lack(n): return D("holz" + n)
BR = lambda: mat("m_brass", (.8, .55, .2), 1, .3)
def se(a, e): c, s = C(a), S(a); r = (abs(c) ** e + abs(s) ** e) ** (-1 / e); return c * r, s * r
def netzgitter(n, m, fn, mt, zu=False):
    v = [fn(i / n, j / m) for j in range(m + 1) for i in range(n + 1)]; f = [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(m) for i in range(n)]; return obj("gi", v, f, mt)
def kissen(c, w, d, h, m, kordel=None, seed=0, falten=1., n=18, M_=None, zipfel=.10):
    """pralles Kissen: Mitte c unten, Zipfel an den Ecken, Falten laufen vom Rand herein"""
    r = random.Random(seed); ph = [r.uniform(0, 6.28) for _ in range(6)]
    def rand_(u, v): return (w / 2 * u * (1 - zipfel * (1 - v * v) * abs(u) ** 2.2), d / 2 * v * (1 - zipfel * (1 - u * u) * abs(v) ** 2.2))
    def punkt(u, v, s):
        x, y = rand_(u, v); p = max(0., (1 - abs(u) ** 3.2)) * max(0., (1 - abs(v) ** 3.2)); z = h / 2 * p ** .42; ra = min(1 - abs(u), 1 - abs(v)); k = math.exp(-ra * 7) * (1 - math.exp(-ra * 26)); a = (v if 1 - abs(u) < 1 - abs(v) else u)
        z += falten * h * .10 * k * S(a * 17 + ph[0] + 2 * S(a * 5 + ph[1])) + h * .03 * noise.noise(Vector((u * 2.1 + seed, v * 2.1, s))); return (x, y, h / 2 + s * z)
    k = lambda i: math.copysign(1 - (1 - abs(2 * i / n - 1)) ** 1.35, 2 * i / n - 1); ps = []
    v = []; idx = {}; f = []
    for s in (1, -1):
        for j in range(n + 1):
            for i in range(n + 1):
                rnd = i in (0, n) or j in (0, n); key = (i, j, 1 if rnd else s)
                if key not in idx: idx[key] = len(v); v.append(punkt(k(i), k(j), 0 if rnd else s))
        for j in range(n):
            for i in range(n): q = [idx[(a, b, 1 if a in (0, n) or b in (0, n) else s)] for a, b in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))]; f.append(q if s > 0 else q[::-1])
    o = obj("ki", v, f, m); ps.append(o)
    if kordel:
        e = [k(i) for i in range(n)]; pt = [rand_(u, -1) for u in e] + [rand_(1, u) for u in e] + [rand_(-u, 1) for u in e] + [rand_(-1, -u) for u in e]; ps.append(ring_([(x, y, h / 2) for x, y in pt], min(.045, h * .10), kordel))
    A = T(*c) @ (M_ or Matrix()); [M(q, A) for q in ps]; return ps
def ring_(pts, r, m, segs=6):
    """geschlossene Kordel"""
    n = len(pts); P = [Vector(p) for p in pts]; v, f = [], []
    for i in range(n):
        t = (P[(i + 1) % n] - P[i - 1]).normalized(); a = t.cross(Vector((0, 0, 1))); a = a.normalized() if a.length > 1e-4 else Vector((1, 0, 0)); b = t.cross(a)
        for j in range(segs): w = math.tau * j / segs; v.append(P[i] + a * C(w) * r + b * S(w) * r)
    for i in range(n):
        for j in range(segs): f.append((i * segs + j, ((i + 1) % n) * segs + j, ((i + 1) % n) * segs + (j + 1) % segs, i * segs + (j + 1) % segs))
    return obj("ko", v, f, m)
def umriss(w, d, e=5., n=64, o=0.): return [((w / 2 + o) * se(math.tau * i / n, e)[0], (d / 2 + o) * se(math.tau * i / n, e)[1]) for i in range(n)]
def matratze(c, w, d, h, m, seite=None, kordel=None, knopf=None, e=6., rnd=.16, n=56, bauch=.06, raster=1.1):
    """Matratze mit gewoelbter Oberseite, Kordeln oben und unten, geknoepften Mulden"""
    ps = []; prof = [(-rnd * 1.0, 0.), (-rnd * .3, rnd * .3), (0., rnd), (bauch, h / 2), (0., h - rnd), (-rnd * .3, h - rnd * .3), (-rnd, h)]; v = []; f = []
    for o, z in prof: v += [(x, y, z) for x, y in umriss(w, d, e, n, o)]
    for k in range(len(prof) - 1): f += [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for i in range(n)]
    u_ = math.pi * (w + d) / 2 * 1.12; ps.append(uv_fest(obj("ms", v, f, seite or m), lambda i: (i % n / n * u_, prof[i // n][1], u_)))
    nx, ny = max(6, int(w / .28)), max(6, int(d / .28)); kx, ky = max(1, round(w / raster)), max(1, round(d / raster))
    def oben(u, t, unten=False):
        a, b = 2 * u - 1, 2 * t - 1; k = (abs(a) ** e + abs(b) ** e) ** (1 / e) if (a or b) else 0; mx = max(abs(a), abs(b)); q = mx / k if k > 1e-9 else 1; x, y = a * q * (w / 2 - rnd), b * q * (d / 2 - rnd)
        if unten: return (x, -y, 0)
        gx, gy = (u * kx) % 1 - .5, (t * ky) % 1 - .5; mu = math.exp(-(gx * gx + gy * gy) * 26) * min(1, (1 - mx) * 6); return (x, y, h + .05 * (1 - mx ** 4) * min(1, w) - .10 * mu)
    ps.append(netzgitter(nx, ny, oben, m)); ps.append(netzgitter(4, 4, lambda u, t: oben(u, t, True), seite or m))
    if knopf:
        for i in range(kx):
            for j in range(ky): x, y, z = oben((i + .5) / kx, (j + .5) / ky); ps.append(lathe("kn", [(0, -.01), (.055, -.01), (.06, .015), (.045, .035), (0, .04)], knopf, 10, (x, y, z)))
    if kordel: ps += [ring_([(x, y, z) for x, y in umriss(w, d, e, n, -rnd * .42)], .035, kordel) for z in (rnd * .30, h - rnd * .30)]
    [M(q, T(*c)) for q in ps]; return ps
def tuch(fn, n, m, mt, dick=.03):
    """duenner Stoff mit zwei Seiten; fn(u, v) -> Punkt"""
    o = netzgitter(n, m, fn, mt); mod(o, "SOLIDIFY", thickness=dick, offset=0.); return o
def schlauch(pts, rad, m, segs=24, quer=True):
    """Schlauch, dessen Muster ringsum laeuft (Muetzen, Struempfe); quer: Streifen als Ringe"""
    o = tube('su', pts, rad, m, segs); n = len(pts); L = [0]; [L.append(L[-1] + (Vector(b) - Vector(a)).length) for a, b in zip(pts, pts[1:])]; ro = sum(rad) / n * math.tau if isinstance(rad, (list, tuple)) else rad * math.tau
    def uv(i):
        if i >= n * segs: return (L[-1] if i > n * segs else 0, 0, 0) if quer else (0, L[-1] if i > n * segs else 0, ro)
        k, j = i // segs, i % segs; return (L[k], j / segs * ro, 0) if quer else (j / segs * ro, L[k], ro)
    return uv_fest(o, uv)
def bommel(c, r, m, seed=0): o = sphere("bo", c, r, m, *((16, 12) if r > .3 else (9, 6))); displace(o, r * .16, 5. / r * .16, seed); return o
def quaste(p, l, m, r=.05): x, y, z = p; return [sphere("qk", (x, y, z), r, m, 10, 8), lathe("qf", [(r * .5, 0), (r * 1.25, -l * .5), (r * 1.4, -l), (0, -l * .94)], m, 12, (x, y, z - r * .4)), torus("qr", (x, y, z - r * .8), r * .62, r * .16, BR(), 12, 6)]
def knauf(p, r, m): return [lathe("kf", [(0, 0), (r * .75, 0), (r * .8, r * .25), (r * .45, r * .5), (r * .5, r * .8), (r, r * 1.5), (r * .92, r * 2.1), (r * .4, r * 2.55), (0, r * 2.6)], m, 18, p)]
def pfosten_(p, h, r, m, kn=None):
    """gedrechselter Bettpfosten"""
    pr = [(0, 0), (r * 1.25, 0), (r * 1.25, h * .06), (r * .9, h * .08), (r * 1.1, h * .11), (r * .72, h * .15), (r * .95, h * .32), (r * 1.05, h * .42), (r * .70, h * .60), (r * .62, h * .74), (r * 1.0, h * .78), (r * .75, h * .81), (r * 1.15, h * .85), (r * 1.15, h * .97), (r * .8, h), (0, h)]
    return [lathe("pf", pr, m, 20, p)] + (knauf((p[0], p[1], p[2] + h - .01), r * .95, kn) if kn else [])
def fertig(name, ps, col=True, extra=(), dist=1.4, rays=14, ground=0.):
    aus(name, ps, (), col, ground, dist, rays, extra)
