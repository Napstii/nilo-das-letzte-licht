"""Modelle fuer das Suesse Paradies: Gelaende, Torte, Gebaeck, Haeuser, Lebkuchenleute, Klappergebiss.  blender -b --python suess.py -- <gruppe...>"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
import numpy as np, suess_common as sc
from env import big_button, M as EM
S, C, PI = math.sin, math.cos, math.pi
COL = {"rosa": (.86, .42, .50), "himbeer": (.62, .05, .13), "minze": (.42, .74, .60), "zitrone": (.93, .72, .16), "blau": (.30, .56, .80), "sahne": (.93, .88, .78), "karamell": (.58, .28, .07), "schoko": (.13, .055, .025), "milch": (.30, .14, .06), "lakritz": (.03, .025, .035), "flieder": (.62, .48, .80), "orange": (.92, .42, .08)}
def Z(n): return mat("z_" + n, COL[n], 0, .2)                    # Bonbon, Guss, Schokolade
def G(n): return mat("g_" + n, COL[n], 0, .3)                    # Gelee, mit Zucker bestreut
TEIG = {"keks": (.72, .48, .24), "lebkuchen": (.42, .20, .09), "biskuit": (.88, .68, .38), "waffel": (.80, .52, .22), "kakao": (.20, .10, .05)}
def B(n): return mat("b_" + n, TEIG[n], 0, .85)
def done(name, ps, col=False, ground=None, dist=.8, rays=24, extra=()):
    o = join(ps, name) if isinstance(ps, list) else ps
    bake_ao(o, extra, ground=ground, dist=dist, rays=rays); wear(o); o.name = name + ("-col" if col else ""); export(name, [o, *extra]); [bpy.data.objects.remove(q) for q in (o, *extra)]
def at(o, p, r=None, s=1.): o.data.transform(Matrix.Translation(p) @ (r.to_matrix().to_4x4() if r else Matrix()) @ Matrix.Scale(s, 4)); return o
def seeds(n, fn, sz=.05, seed=1, mats=("rosa", "minze", "zitrone", "blau", "sahne", "orange"), ln=2.6):
    """Streusel: fn(r1, r2) -> (Punkt, Normale)"""
    r = random.Random(seed); o = []
    for i in range(n):
        p, nn = fn(r.random(), r.random()); nn = Vector(nn).normalized(); t = nn.orthogonal().normalized(); t = Quaternion(nn, r.random() * math.tau) @ t; c = Vector(p) + nn * sz * .5; o.append(tube("st", [c - t * sz * ln / 2, c, c + t * sz * ln / 2], sz * .55, Z(mats[i % len(mats)]), 5))
    return o
def spiral(R, r, turns, mats, z=0., seg=8, thick=1.):
    """aufgerollte Zuckerstraenge"""
    ps = []; k = len(mats); pitch = R / turns
    for j, m in enumerate(mats):
        n = int(turns * 30); pts = []
        for i in range(n + 1): a = i / n * turns * math.tau; q = .015 + pitch * (a / math.tau) * .99; b = a + j * math.tau / k; pts.append((C(b) * q, S(b) * q, z))
        t = tube("sp", pts, [pitch / k * .60 * min(1, .5 + i / 14) * (1 if i < n - 6 else max(.25, (n - i) / 6)) for i in range(n + 1)], Z(m), seg); ps.append(t)
    return ps
def rope(pts, r, mats, twist=5., seg=16, per=2):
    """gerade oder gebogene Zuckerstange mit gedrehten Streifen (Kanten folgen dem Streifen)"""
    pts = [Vector(p) for p in pts]; n = len(pts); v, f, mi = [], [], []; up = None; L = 0
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized(); L += (p - pts[i - 1]).length if i else 0
        if up is None: up = t.orthogonal().normalized()
        up = (up - t * up.dot(t)).normalized(); s = t.cross(up)
        for k in range(seg): a = math.tau * k / seg + L * twist; v.append(p + (up * C(a) + s * S(a)) * r)
    for i in range(n - 1):
        for k in range(seg): q = (k + 1) % seg; f.append([i * seg + k, i * seg + q, (i + 1) * seg + q, (i + 1) * seg + k]); mi.append((k * per * len(mats) // seg) % len(mats))
    f += [list(range(seg))[::-1], [(n - 1) * seg + k for k in range(seg)]]; mi += [0, 0]
    o = obj("rope", v, f, Z(mats[0])); [o.data.materials.append(Z(m)) for m in mats[1:]]
    for p, m in zip(o.data.polygons, mi): p.material_index = m
    return o
def line(a, b, n): a, b = Vector(a), Vector(b); return [a.lerp(b, i / n) for i in range(n + 1)]
def cane(h, r, hook=.9, mats=("sahne", "himbeer"), tw=None):
    p = line((0, 0, -.3), (0, 0, h - hook), max(6, int(h * 4))) + [(hook * (1 - C(a)), 0, h - hook + hook * S(a)) for a in [PI * k / 14 for k in range(1, 15)]] + [(2 * hook, 0, h - hook - .25 * k) for k in range(1, 3)]; return rope(p, r, mats, tw or .9 / r)
def drip(R, z, low, seed, m, amp=1., n=160, top=.18, wob=0., freq=5.):
    """Zuckerguss: Deckel mit weicher Kante, die in Nasen herunterlaeuft"""
    v, f = [(0, 0, z + top)], []; W = lambda a: 1 + wob * noise.noise(Vector((C(a) * 2, S(a) * 2, seed)))
    prof = [(.35, top), (.7, top * .98), (.90, top * .85), (.965, top * .55), (1.0, 0.)]; nr = len(prof) + 7
    for k in range(n):
        a = math.tau * k / n; w = noise.noise(Vector((C(a) * freq, S(a) * freq, seed * 3.1))) + .5 * noise.noise(Vector((C(a) * freq * 2.7, S(a) * freq * 2.7, seed))); L = low * (.45 + amp * max(0, .35 + w) ** 1.4); R1 = R * W(a)
        for q, h in prof: v.append((C(a) * R1 * q, S(a) * R1 * q, z + h))
        th = .06 + R * .004
        for q, dr in ((.12, 1.), (.35, .95), (.6, 1.), (.82, 1.25), (.94, 1.1), (1., .55), (.99, -.4)): v.append((C(a) * (R1 + th * dr), S(a) * (R1 + th * dr), z - L * q))
    for k in range(n):
        q = (k + 1) % n; f.append([0, 1 + k * nr, 1 + q * nr]); [f.append([1 + k * nr + j, 1 + k * nr + j + 1, 1 + q * nr + j + 1, 1 + q * nr + j]) for j in range(nr - 1)]
    return obj("guss", v, f, m)
def cakewall(R, h, seed, layers, n=160, wob=0.):
    """Tortenrand aus Boeden und Cremeschichten"""
    W = lambda a: 1 + wob * noise.noise(Vector((C(a) * 2, S(a) * 2, seed))); ps = []; z = 0; tot = sum(l[1] for l in layers)
    for j, (m, w, bulge) in enumerate(layers):
        t = h * w / tot; v, f = [], []; pr = [(-.05, 0), (bulge * .8, .15), (bulge, .5), (bulge * .8, .85), (-.05, 1)]
        for k in range(n):
            a = math.tau * k / n; d = noise.noise(Vector((C(a) * R * .8, S(a) * R * .8, seed + j * 5))) * .10
            for q, u in pr: r = R * W(a) + q + d * (.4 + u * .4); v.append((C(a) * r, S(a) * r, z + t * u))
        for k in range(n): q = (k + 1) % n; [f.append([k * 5 + i, q * 5 + i, q * 5 + i + 1, k * 5 + i + 1]) for i in range(4)]
        ps.append(obj("ly", v, f, m)); z += t
    return ps

# ================================================================ Gelaende
def terrain():
    cell = .8; xs = np.arange(sc.X0, sc.X1 + .01, cell); zs = np.arange(sc.Z0, sc.Z1 + .01, cell); X, Zz = np.meshgrid(xs, zs); nz, nx = X.shape
    e = .05; FN = [(sc.coast, (-.92, -.08)), (sc.river, (.92, .08))] + [(lambda x, z, r=r, k=k: sc.ring(x, z, sc.VULKAN, r, k), (sc.RIM, sc.FOOT)) for k, (r, _) in enumerate(sc.VTER)] + [(lambda x, z, q=q, r=r, k=k: sc.ring(x, z, q, r, k + 2), (sc.RIM, sc.FOOT)) for k, (q, r, _) in enumerate(sc.GTER)]
    best = np.full(X.shape, .46 * cell); DX, DZ = np.zeros_like(X), np.zeros_like(X)
    for fn, vals in FN:                                             # Eckpunkte auf die Kanten ziehen: saubere Klippen statt Treppchen
        F = fn(X, Zz); gx = (fn(X + e, Zz) - F) / e; gz = (fn(X, Zz + e) - F) / e; g2 = np.maximum(gx * gx + gz * gz, .05)
        for v in vals: t = (v - F) / g2; dd = np.abs(v - F) / np.sqrt(g2); k = dd < best; best = np.where(k, dd, best); DX = np.where(k, t * gx, DX); DZ = np.where(k, t * gz, DZ)
    be = sc.beach(X, Zz); DX *= (be < .5); DZ *= (be < .5); X = X + DX; Zz = Zz + DZ; H = sc.height(X, Zz); keep = sc.coast(X, Zz) < 3.0; keep |= (sc.beach(X, Zz) > 0) & (sc.coast(X, Zz) < 12)
    idx = -np.ones(X.shape, int); fs = []; cel = []
    quad = keep[:-1, :-1] & keep[1:, :-1] & keep[:-1, 1:] & keep[1:, 1:]; quad &= np.maximum.reduce([H[:-1, :-1], H[1:, :-1], H[:-1, 1:], H[1:, 1:]]) > -1.5
    used = np.zeros(X.shape, bool); used[:-1, :-1] |= quad; used[1:, :-1] |= quad; used[:-1, 1:] |= quad; used[1:, 1:] |= quad; idx[used] = np.arange(used.sum()); V = np.stack([X[used], -Zz[used], H[used]], -1)
    for j, i in zip(*np.nonzero(quad)):
        a, b, c, d = idx[j, i], idx[j, i + 1], idx[j + 1, i + 1], idx[j + 1, i]; h = lambda q: V[q][2]
        fs += [[a, d, c], [a, c, b]] if abs(h(a) - h(c)) < abs(h(b) - h(d)) else [[a, d, b], [d, c, b]]; k = (int(i * cell // 32), int(j * cell // 32)); cel += [k, k]
    o = obj("gel", V, fs, mat("m_suess", (.4, .6, .35), 0, .9)); print("TERRAIN", len(V), len(fs))
    sa, pa, ch = sc.masks(V[:, 0], -V[:, 1]); bake_ao(o, rays=20, dist=3.5)
    ca = o.data.color_attributes["Color"]; cols = np.empty(len(V) * 4, np.float32); ca.data.foreach_get("color", cols); cols = cols.reshape(-1, 4); cols[:, 1] = sa; cols[:, 2] = pa; cols[:, 3] = 1 - ch
    nor = np.empty(len(V) * 3, np.float32); o.data.vertices.foreach_get("normal", nor); nor = nor.reshape(-1, 3); parts = {}
    for f, k in zip(fs, cel): parts.setdefault(k, []).append(f)
    bpy.data.objects.remove(o); out = []
    for k, q in parts.items():
        q = np.array(q); u, inv = np.unique(q, return_inverse=True); c = obj(f"g_{k[0]}_{k[1]}-col", V[u], inv.reshape(-1, 3).tolist(), mat("m_suess")); at_ = c.data.color_attributes.new("Color", "BYTE_COLOR", "POINT"); at_.data.foreach_set("color", cols[u].ravel()); c.data.color_attributes.active_color = at_
        c.data.normals_split_custom_set_from_vertices([tuple(n) for n in nor[u]]); out.append(c)
    export("gelaende", out); np.savez_compressed(os.path.join(sc.ROOT, "build", "gelaende.npz"), H=H.astype(np.float32)); [bpy.data.objects.remove(c) for c in out]

# ================================================================ Torte
TIER = [(31, 7.0), (23.5, 7.0), (16.5, 7.5), (10.8, 7.5)]
def torte():
    rec = [[(B("biskuit"), 2.2, .0), (Z("sahne"), .7, .14), (B("biskuit"), 2., .0), (Z("himbeer"), .5, .10), (B("biskuit"), 2., 0)], [(B("kakao"), 2.2, 0), (Z("rosa"), .8, .14), (B("kakao"), 2.2, 0), (Z("sahne"), .6, .12), (B("kakao"), 1.8, 0)], [(B("biskuit"), 2., 0), (Z("minze"), .7, .14), (B("kakao"), 2., 0), (Z("minze"), .7, .14), (B("biskuit"), 2., 0)], [(B("kakao"), 2.2, 0), (Z("sahne"), .8, .14), (B("kakao"), 2.2, 0), (Z("sahne"), .8, .14), (B("kakao"), 2.2, 0)]]
    gus = ["rosa", "sahne", "rosa", "sahne"]
    for i, (R, h) in enumerate(TIER):
        ps = cakewall(R, h + (.6 if i == 0 else .1), i + 1, rec[i], int(R * 8), .03); [at(p, (0, 0, -.6 if i == 0 else -.1)) for p in ps]; ps.append(drip(R + .10, h, 2.2, i + 1, Z(gus[i]), 1.2, int(R * 10), .20, .03, R * .28))
        done(f"torte{i}", ps, True, 0. if i == 0 else None, 2.2, 20)
    # Garnitur: Sahnetupfer, Kirsche, Kerze, Erdbeere
    v, f = [], []; n, m = 60, 26
    for j in range(m):
        t = j / (m - 1); r = (1.0 - .92 * t ** 1.15) * (1 + .10 * S(t * 26)); 
        for k in range(n): a = math.tau * k / n + t * 2.6; q = r * (1 + .13 * S(a * 7)); v.append((C(a) * q + .10 * S(t * 3), S(a) * q, 1.55 * t ** .9 - .02))
    for j in range(m - 1):
        for k in range(n): f.append([j * n + k, j * n + (k + 1) % n, (j + 1) * n + (k + 1) % n, (j + 1) * n + k])
    f.append([(m - 1) * n + k for k in range(n)]); done("sahne", obj("s", v, f, Z("sahne")), False, 0.)
    c = sphere("c", (0, 0, .92), (1., 1., .92), Z("himbeer"), 40, 28)
    for q in c.data.vertices: r = math.hypot(q.co.x, q.co.y); q.co.z -= .24 * math.exp(-(r / .26) ** 2) * (q.co.z > 1.2)
    done("kirsche", [c, tube("st", [(0, 0, 1.6), (.10, .02, 2.2), (.42, .05, 2.8), (.62, .06, 3.0)], [.05, .045, .05, .09], B("kakao"), 10)], False, 0.)
    st_ = rope(line((0, 0, 0), (0, 0, 6), 40), .42, ("sahne", "blau"), .8, 24); fl = lathe("flamme", [(0, 6.35), (.16, 6.42), (.24, 6.62), (.17, 6.95), (.06, 7.25), (0, 7.4)], mat("s_flamme", (1, .6, .2), 0, .5, 3), 20)
    done("kerze", [st_, lathe("wx", [(.43, 5.7), (.50, 5.9), (.47, 6.03), (0, 6.08)], Z("sahne"), 28), tube("do", [(0, 0, 6.0), (.03, 0, 6.4)], .035, Z("lakritz"), 8)], False, 0., extra=(fl,))
    e = lathe("e", [(0, 0), (.22, .05), (.62, .45), (.86, .95), (.88, 1.3), (.70, 1.58), (.3, 1.7), (0, 1.68)], Z("himbeer"), 40); r = random.Random(3); sd = []
    for i in range(70): t = r.uniform(.1, .92); a = i * 2.4; z = .1 + 1.45 * t; q = .22 + .66 * math.sin(min(t * 1.25, 1) * PI / 2) * (1 if t < .75 else 1 - (t - .75) * 1.2); sd.append(sphere("sd", (C(a) * q * .985, S(a) * q * .985, z), (.028, .028, .045), Z("zitrone"), 6, 4))
    lf = [at(obj("lf", [(0, 0, 0), (.16, .25, .06), (0, .62, -.04), (-.16, .25, .06), (0, .28, .02)], [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]], Z("minze")), (0, 0, 1.70), Euler((0, 0, a * math.tau / 7))) for a in range(7)]; [mod(q, "SOLIDIFY", thickness=.03) for q in lf]; done("erdbeere", [e] + sd + lf, False, 0.)

# ================================================================ Gebaeck: Plattformen
def cookie(R, h, m, seed=1, chips=0, wob=.03):
    o = lathe("k", [(0, h), (R * .45, h * 1.02), (R * .80, h * .95), (R * .94, h * .74), (R, h * .42), (R * .95, h * .12), (R * .86, 0), (0, 0)], m, 56); s = Vector((seed * 5, 1, 2))
    for v in o.data.vertices: a = math.atan2(v.co.y, v.co.x); k = 1 + wob * noise.noise(Vector((C(a) * 1.8, S(a) * 1.8, seed))); v.co.x *= k; v.co.y *= k; v.co.z += noise.noise(v.co * 2.2 + s) * .05 * R * (v.co.z > h * .5)
    r = random.Random(seed); ps = [o]
    for i in range(chips): a = i * 2.4 + r.random() * .4; q = R * .84 * math.sqrt((i + .5) / chips); ps.append(at(sphere("c", (0, 0, 0), (.13 * R ** .5, .11 * R ** .5, .10 * R ** .5), Z("schoko"), 10, 7), (C(a) * q, S(a) * q, h * (1.0 if q < R * .7 else .92)), Euler((r.uniform(-.4, .4), r.uniform(-.4, .4), r.random() * 6))))
    return ps
def gebaeck():
    done("keks", [at(p, (0, 0, -.42)) for p in cookie(1.7, .42, B("keks"), 1, 17)], True)
    done("keks_gross", [at(p, (0, 0, -.55)) for p in cookie(3.4, .55, B("keks"), 4, 34)], True)
    # Butterkeks mit Zaehnchen
    n = 64; pts = []; W, H_ = 1.7, 1.25
    for k in range(4):
        for i in range(13 if k % 2 == 0 else 10): m = 13 if k % 2 == 0 else 10; t = i / m; c = [(-W, -H_), (W, -H_), (W, H_), (-W, H_)]; a, b = c[k], c[(k + 1) % 4]; nx, ny = [(0, -1), (1, 0), (0, 1), (-1, 0)][k]; [pts.append((a[0] + (b[0] - a[0]) * (t + u / m) + nx * w, a[1] + (b[1] - a[1]) * (t + u / m) + ny * w)) for u, w in ((.0, 0.), (.25, .09), (.5, .12), (.75, .09))]
    n = len(pts); v = [(x, y, z) for z in (-.30, 0) for x, y in pts]; o = obj("bk", v, [[i, (i + 1) % n, (i + 1) % n + n, i + n] for i in range(n)] + [list(range(n))[::-1], [n + i for i in range(n)]], B("keks")); mod(o, "BEVEL", width=.05, segments=2, limit_method="ANGLE"); o.data.shade_flat()
    done("butterkeks", [o] + [lathe("d", [(0, .004), (.045, .006), (.05, -.03)], B("lebkuchen"), 8, (x * .56, y * .5, .0)) for x in (-2, -1, 0, 1, 2) for y in (-1.5, -.5, .5, 1.5)], True)
    # Waffelplatte und Waffelbruecke
    def waffle(w, d, h, m):
        ps = [box("b", (0, 0, -h * .55), (w, d, h * .7), m, .05)]; nx, ny = max(2, round(w / .75)), max(2, round(d / .75))
        ps += [box("r", (-w / 2 + w * i / nx, 0, -h * .5), (.16, d + .06, h), m, .045, 2) for i in range(nx + 1)] + [box("r", (0, -d / 2 + d * i / ny, -h * .5), (w + .06, .16, h * .98), m, .045, 2) for i in range(ny + 1)]; return ps
    done("waffel", waffle(3., 3., .42, B("waffel")), True); done("waffelsteg", waffle(4.4, 3., .36, B("waffel")), True); done("waffelwand", [at(p, (0, .2, 3.2), Euler((PI / 2, 0, 0))) for p in waffle(4.5, 6.6, .44, B("waffel"))], True, 0., 1.)
    # Schokolade: Tafel, Stufe, Wuerfel
    def riegel(nx, ny, m, h=.55):
        ps = [box("b", (0, 0, -h * .7), (nx * 1.06, ny * 1.06, h * .6), Z(m), .05)]
        for i in range(nx):
            for j in range(ny):
                x, y = (i - (nx - 1) / 2) * 1.04, (j - (ny - 1) / 2) * 1.04; ps.append(at(obj("s", [(sx * w, sy * w, z) for z, w in ((-h * .5, .5), (-.05, .40), (0, .36)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [[k * 4 + q, k * 4 + (q + 1) % 4, k * 4 + 4 + (q + 1) % 4, k * 4 + 4 + q] for k in range(2) for q in range(4)] + [[8, 9, 10, 11]], Z(m), False), (x, y, 0)))
        return ps
    done("riegel", riegel(4, 2, "milch"), True); done("riegel3", riegel(3, 3, "schoko"), True)
    c = box("w", (0, 0, 1), (2, 2, 2), Z("milch"), .13, 3); ps = [c] + [box("n", (0, 0, 1), (1.3, 2.05, 1.3), Z("schoko"), .05, 2), box("n", (0, 0, 1), (2.05, 1.3, 1.3), Z("schoko"), .05, 2)]; done("schokowuerfel", ps, True, 0.)
    # Makrone, Marshmallow, Doppelkeks
    for i, (a, b) in enumerate((("rosa", "sahne"), ("minze", "schoko"), ("flieder", "sahne"))):
        up = lathe("u", [(0, 1.18), (.7, 1.15), (1.15, 1.0), (1.36, .78), (1.38, .70)], Z(a), 48); ft = lathe("f", [(1.38, .70), (1.45, .66), (1.42, .60), (1.30, .58)], B("biskuit"), 48); 
        for v in ft.data.vertices: a_ = math.atan2(v.co.y, v.co.x); v.co *= 1 + .02 * noise.noise(Vector((C(a_) * 9, S(a_) * 9, 1)))
        lw = lathe("l", [(1.30, .40), (1.42, .38), (1.44, .32), (1.36, .28), (1.30, .16), (1.1, .02), (.7, 0), (0, 0)], Z(a), 48); cr = lathe("c", [(1.0, .38), (1.33, .42), (1.37, .5), (1.33, .58), (1., .6)], Z(b), 48); done(f"makrone{i}", [at(p, (0, 0, -1.18)) for p in (up, ft, lw, cr)], True)
    for i, m in enumerate(("sahne", "rosa", "minze")): o = lathe("m", [(0, 0), (.80, 0), (.94, .05), (1.0, .18), (1.02, .7), (1., 1.22), (.94, 1.35), (.80, 1.4), (0, 1.4)], mat("w_" + m, COL[m], 0, .9), 44); done(f"marsh{i}", o, True, 0.)
    # Donuts: Ring liegend (Plattform) und Tor stehend
    def donut(R, r, g, seed, n=54):
        o = torus("d", (0, 0, 0), R, r, B("biskuit"), n, 22); gl = torus("g", (0, 0, 0), R, r * 1.05, Z(g), n, 22); import bmesh; bm = bmesh.new(); bm.from_mesh(gl.data)
        low = lambda a: -.05 * r + r * .42 * noise.noise(Vector((C(a) * 3.2, S(a) * 3.2, seed)))
        dl = [f for f in bm.faces if f.calc_center_median().z < low(math.atan2(f.calc_center_median().y, f.calc_center_median().x))]; bmesh.ops.delete(bm, geom=dl, context="FACES"); bm.to_mesh(gl.data); bm.free(); mod(gl, "SOLIDIFY", thickness=.05, offset=1.); mod(gl, "SUBSURF", levels=1)
        def P(u, w): a = u * math.tau; b = PI / 2 + (w - .5) * 2.0; q = R + r * 1.07 * C(b); return (C(a) * q, S(a) * q, r * 1.09 * S(b)), (C(a) * C(b), S(a) * C(b), S(b))
        return [o, gl] + seeds(int(46 * R * r / 1.6), P, .05 * r ** .5, seed)
    done("donut", donut(1.75, .85, "rosa", 1), True); done("donut2", donut(1.75, .85, "schoko", 3), True); done("donuttor", [at(p, (0, 0, 2.6), Euler((PI / 2, 0, 0))) for p in donut(2.7, .95, "minze", 5)], True, 0., 1.5)
    # Brezel als Bogen, Lakritzwand, Zuckerwuerfel
    br = [(1.0 * C(t) * 0, 0, 0) for t in (0,)]; q = []
    for i in range(90): t = i / 89 * math.tau; q.append((3.0 * S(t) * (1 - .28 * C(2 * t)) + .5 * S(3 * t), .18 * S(2 * t), 3.0 - 2.7 * C(t) * (1 - .15 * S(t) ** 2)))
    done("brezel", [tube("b", q, .46, B("lebkuchen"), 16)] + [box("s", (x + .1, y - .42, z + .1), (.13, .13, .13), Z("sahne"), .02, 1, Euler((i, i * 2, 0))) for i, (x, y, z) in enumerate(q[2:88:5])], True, 0., 1.)
    k = [box("w", (0, 0, 3.6), (4.2, .85, 7.8), Z("lakritz"), .10, 3)] + [box("r", (0, s * .44, z), (3.7, .10, .30), Z("lakritz"), .05, 2) for s in (-1, 1) for z in np.arange(.6, 7.3, .62)]; done("lakritzwand", k, True, 0., 1.)
    for n, w in (("zucker", 1),): o = [box("z", (0, 0, .75), (1.5, 1.5, 1.5), mat("w_zucker", (.92, .90, .88), 0, .9), .07, 3)]; done(n, o, True, 0.)
    r = random.Random(4)
    # Gewoelbe zum Durchrutschen: Doppelkeks auf Kante
    done("tunnel", [box("s", (x, 0, .9), (1.0, 2.2, 2.2), B("lebkuchen"), .12, 3) for x in (-1.8, 1.8)] + [box("t", (0, 0, 2.05), (4.9, 2.3, 2.1), B("lebkuchen"), .14, 3), box("g", (0, 0, 3.12), (5.1, 2.5, .22), Z("sahne"), .09, 3)] + [tube("z", [(-2.3 + .46 * i, -1.19, 2.6 + (.16 if i % 2 else -.16)) for i in range(11)], .05, Z("sahne"), 8)], True, 0.)

# ================================================================ Pflanzen aus Zucker
def pflanzen():
    for i, (m, h, R) in enumerate(((("himbeer", "sahne"), 4.4, 1.35), (("blau", "sahne", "zitrone"), 5.8, 1.7), (("minze", "rosa"), 3.2, 1.05), (("orange", "zitrone", "sahne"), 7.2, 2.1))):
        ps = [at(p, (0, 0, h), Euler((PI / 2, 0, 0))) for p in spiral(R, .2, 3.2 if R > 1.2 else 2.6, m)]; ps.append(rope(line((0, 0, -.4), (0, 0, h - R * .93), int(h * 3)), .10 + R * .03, ("sahne", "sahne"), 0., 10)); done(f"lutscher{i}", ps, False, 0.)
    for i, m in enumerate(("himbeer", "zitrone", "blau")): ps = [sphere("k", (0, 0, 2.5), .78, Z(m), 32, 22), torus("r", (0, 0, 2.5), .79, .07, Z("sahne"), 36, 8), tube("s", [(0, 0, -.3), (0, 0, 2.0)], .075, Z("sahne"), 10)]; done(f"kugelstiel{i}", ps, False, 0.)
    done("stange", cane(3.6, .19, .62), False, 0.); done("stange_gross", cane(8.5, .46, 1.5, ("sahne", "himbeer")), True, 0.); done("stange_gruen", cane(3.0, .16, .5, ("sahne", "minze")), False, 0.)
    from env import leafblobs
    # Zuckerwatte: Papiertuete und flauschige Wolke
    for i, (bl, m) in enumerate((([((0, 0, 3.5), 1.35), ((.95, .3, 3.1), .85), ((-.9, -.2, 3.2), .95), ((.1, -.7, 3.0), .8), ((-.1, .1, 4.4), .95)], "w_watte1"), ([((0, 0, 4.7), 1.6), ((1.2, -.2, 4.3), 1.05), ((-1.1, .4, 4.2), 1.1), ((.2, .9, 4.3), .95), ((.1, 0, 5.8), 1.15), ((-.5, -.9, 4.2), .9)], "w_watte2"))):
        core = [sphere("c", c, r * 1.10, mat(m, (.9, .6, .7), 0, 1), 40, 28) for c, r in bl]; [(displace(q, .30, .9, k), displace(q, .10, 2.6, k + 9)) for k, q in enumerate(core)]; top = bl[0][0][2]; sh = lathe("t", [(.05, -.2), (.13, .4), (.42, top - .6), (.44, top - .55), (0, top - .5)], Z("sahne"), 20); wr = tube("w", [(C(q * .5) * (.07 + .36 * q / 40 * .95), S(q * .5) * (.07 + .36 * q / 40 * .95), .1 + (top - .9) * q / 40) for q in range(41)], .035, Z("rosa" if i == 0 else "blau"), 6)
        for q in core: mod(q, "DECIMATE", ratio=.5)
        e = join([sphere("c", c, r * 1.02, mat("w_watte1"), 12, 8) for c, r in bl] + [lathe("t", [(.13, .4), (.44, top - .55)], mat("w_watte1"), 8)], "schatten"); e.name = f"watte{i}_schatten"; export(f"watte{i}_schatten", [e]); bpy.data.objects.remove(e)
        o = join(core + [sh, wr], "watte"); bake_ao(o, ground=0., dist=1.2); wear(o); o.name = f"watte{i}"; export(f"watte{i}", [o]); bpy.data.objects.remove(o)
    cl = [((0, 0, 0), 1.5), ((1.5, .2, -.1), 1.1), ((-1.5, -.1, -.1), 1.15), ((.6, .9, .1), 1.0), ((-.6, -.8, .1), 1.0)]; core = [sphere("c", c, r * 1.10, mat("w_wolke"), 48, 32) for c, r in cl]; [(displace(q, .34, .9, k + 5), displace(q, .12, 2.6, k + 3)) for k, q in enumerate(core)]; o = join(core, "wolke"); bake_ao(o, dist=1.2); wear(o); o.name = "wolke"; export("wolke", [o]); bpy.data.objects.remove(o)
    # Geleefruechte und Sprunggelee
    for i, m in enumerate(("himbeer", "zitrone", "minze", "orange")): o = lathe("d", [(0, 0), (.52, 0), (.58, .06), (.56, .22), (.44, .55), (.30, .78), (.14, .86), (0, .88)], G(m), 32); done(f"drop{i}", o, False, 0.)
    n = 72; v, f = [], []; pr = [(1.30, 0), (1.36, .08), (1.26, .45), (1.10, .85), (.92, 1.02), (.55, 1.10), (.30, 1.02), (.18, .96), (0, .95)]
    for k in range(n): a = math.tau * k / n; [v.append((C(a) * r * (1 + .055 * S(a * 9) * min(1, r)), S(a) * r * (1 + .055 * S(a * 9) * min(1, r)), z)) for r, z in pr]
    m = len(pr)
    for k in range(n): f += [[k * m + i, ((k + 1) % n) * m + i, ((k + 1) % n) * m + i + 1, k * m + i + 1] for i in range(m - 1)]
    for i, c in enumerate(("minze", "himbeer", "zitrone")): o = obj("cap", v, f, mat("j_" + c, COL[c], 0, .15)); weld(o); bake_ao(o, ground=0., dist=.6); wear(o); st_ = lathe("stem", [(0, 0), (.30, 0), (.30, .03), (0, .03)], Z("sahne"), 12); bake_ao(st_); o.name = "cap"; st_.name = "stem"; export(f"gelee{i}", [st_, o]); [bpy.data.objects.remove(q) for q in (o, st_)]
    # Kandiskristalle
    r = random.Random(8); ps = []
    for i in range(11): a = i * 2.4; q = .16 * math.sqrt(i) * 1.5; h = r.uniform(.6, 1.7) * (1.2 - q * .5); k = lathe("k", [(0, -.2), (.20, -.2), (.22, h * .75), (.10, h), (0, h)], Z("blau" if i % 3 else "flieder"), 6); k.data.shade_flat(); ps.append(at(k, (C(a) * q, S(a) * q, 0), Euler((S(a) * q * -.6, C(a) * q * .6, a))))
    done("kandis", ps, False, 0.); done("streusel", seeds(1, lambda a, b: ((0, 0, 0), (0, 0, 1)), .16, 2, ("rosa",), 4.), False)
    ps = [at(p, (0, 0, .0)) for p in seeds(16, lambda a, b: ((C(a * math.tau) * b * .8, S(a * math.tau) * b * .8, 0), (0, 0, 1)), .10, 5, ln=3.6)]; done("streuselhaufen", ps, False, 0.)

# ================================================================ Dorf
def dorf():
    for i, (w, d, h, g, k) in enumerate(((5.0, 4.4, 3.0, "sahne", "himbeer"), (4.2, 4.8, 3.6, "rosa", "blau"), (6.4, 5.0, 3.4, "sahne", "minze"))):
        T, W_ = B("lebkuchen"), Z(g); ps = [box("b", (0, 0, h / 2 - .1), (w, d, h + .2), T, .08, 2)]; rh = w * .62; y = d / 2
        ps.append(obj("gb", [(-w / 2, -y + .02, h), (w / 2, -y + .02, h), (0, -y + .02, h + rh * .93), (-w / 2, y - .02, h), (w / 2, y - .02, h), (0, y - .02, h + rh * .93)], [[0, 1, 2], [5, 4, 3], [0, 2, 5, 3], [1, 4, 5, 2]], T, False)); a = math.atan2(rh * .93, w / 2); L = math.hypot(w / 2, rh * .93) + .75
        for s in (-1, 1):
            q = Euler((0, -s * (-a), 0)); c = Vector((s * (w / 4 + .16), 0, h + rh * .46 + .10 - .08)); ps.append(box("r", c, (L, d + .9, .24), W_, .10, 3, q))
            for u in range(5):
                for v in range(int(d + .9) + 1): x = -L / 2 + (u + .5) * L / 5; p = c + q.to_matrix() @ Vector((x, -(d + .9) / 2 + .45 + v * (d) / int(d + .9), .14)); ps.append(sphere("dr", p, (.17, .17, .10), Z((k, "zitrone", "sahne")[(u + v) % 3]), 9, 6, q))
            ps += [sphere("ic", c + q.to_matrix() @ Vector((s * L / 2 * 1.0, yy, -.10)), (.12, .14, .26 + .16 * S(yy * 9)), W_, 8, 6) for yy in np.arange(-d / 2 - .3, d / 2 + .35, .36)]
        ps.append(rope(line((0, -y - .5, h + rh * .93 + .20), (0, y + .5, h + rh * .93 + .20), 24), .17, ("sahne", k), 4., 14)); front = -y
        ps += [box("dr", (-w * .16, front - .02, .95), (1.15, .16, 1.9), Z("schoko"), .06, 2), sphere("dt", (-w * .16, front - .02, 1.92), (.575, .08, .40), Z("schoko"), 24, 12), sphere("kn", (-w * .16 + .38, front - .15, .95), .08, Z("zitrone"), 12, 8), tube("fr", [(-w * .16 - .68, front - .08, .0), (-w * .16 - .68, front - .08, 1.9), (-w * .16 - .45, front - .08, 2.3), (-w * .16, front - .08, 2.45), (-w * .16 + .45, front - .08, 2.3), (-w * .16 + .68, front - .08, 1.9), (-w * .16 + .68, front - .08, 0)], .09, W_, 10)]
        def win(x, yy, z, rz=0.): o = [box("w", (0, 0, 0), (.95, .10, .95), mat("s_fenster", (1, .72, .3), 0, .3, .8), .05), tube("f", [(-.5, -.04, -.5), (.5, -.04, -.5), (.5, -.04, .5), (-.5, -.04, .5), (-.5, -.04, -.5)], .085, W_, 8), tube("f", [(0, -.05, -.5), (0, -.05, .5)], .05, W_, 8), tube("f", [(-.5, -.05, 0), (.5, -.05, 0)], .05, W_, 8), box("sb", (0, -.14, -.60), (1.2, .28, .12), Z(k), .05)]; [at(q, (x, yy, z), Euler((0, 0, rz))) for q in o]; return o
        ps += win(w * .26, front, 1.75) + win(0, front, h + rh * .28) + win(w / 2, 0, 1.75, PI / 2) + win(-w / 2, .4, 1.75, -PI / 2)
        for z in (.35,): ps.append(tube("z", [(-w / 2 + w * t / 22, front - .05, h - .18 + (.10 if t % 2 else -.10)) for t in range(23)], .055, W_, 8))
        for x in (-w / 2, w / 2): ps.append(rope(line((x, front, 0), (x, front, h), 14), .16, ("sahne", k), 5., 12))
        cx, cz = w * .27, h + rh * .66; ps += [box("ch", (cx, d * .22, cz), (.75, .75, 2.0), B("keks"), .06), box("cc", (cx, d * .22, cz + 1.0), (.95, .95, .22), W_, .08)]; done(f"haus{i}", ps, True, 0., 1.2)
    # Schokobrunnen auf dem Dorfplatz
    n = lambda r, z, m: lathe("sch", [(0, z - .16), (r * .55, z - .13), (r * .92, z), (r, z + .12), (r * .96, z + .16), (r * .86, z + .04), (0, z - .02)], m, 48)
    ps = [lathe("bk", [(0, 0), (2.9, 0), (3.0, .1), (3.0, .72), (2.9, .82), (2.7, .82), (2.6, .70), (2.6, .2), (0, .2)], B("lebkuchen"), 56), torus("gu", (0, 0, .82), 2.85, .15, Z("sahne"), 56, 10), lathe("st", [(.55, .1), (.34, .6), (.26, 1.7), (.22, 2.8), (.16, 3.9), (0, 4.0)], Z("sahne"), 24), n(1.7, 1.75, Z("rosa")), n(1.15, 2.85, Z("rosa")), n(.65, 3.75, Z("rosa"))]; ps += [sphere("d", (C(a) * 2.85, S(a) * 2.85, .95), (.16, .16, .11), Z(("himbeer", "zitrone", "minze")[k % 3]), 12, 8) for k, a in enumerate(np.linspace(0, math.tau, 18, False))]
    fl = [lathe("ch", [(0, 4.02), (.25, 4.02), (.62, 3.95), (.72, 3.8), (.74, 3.0), (.70, 2.9)], mat("s_fluss", COL["schoko"], 0, .2), 48), lathe("ch", [(.70, 2.98), (1.1, 3.06), (1.22, 2.95), (1.24, 1.9), (1.2, 1.8)], mat("s_fluss"), 48), lathe("ch", [(1.2, 1.88), (1.68, 1.96), (1.78, 1.85), (1.82, .6), (1.8, .5)], mat("s_fluss"), 48), lathe("ch", [(0, .55), (2.62, .55)], mat("s_fluss"), 48)]
    o = join(ps, "brunnen"); q = join(fl, "fluss"); bake_ao(o, [q], ground=0., dist=.9); wear(o); bake_ao(q, dist=.5); wear(q); o.name = "brunnen-col"; export("brunnen", [o, q]); [bpy.data.objects.remove(x) for x in (o, q)]
    # Wegweiser, Zaun, Laternen gibt es schon; Cupcake, Bonbon, Flasche, Eistuete
    cu = lathe("c", [(0, 0), (1.25, 0), (1.32, .06), (1.75, 1.55), (1.65, 1.62), (0, 1.6)], Z("blau"), 72)
    for v in cu.data.vertices: a = math.atan2(v.co.y, v.co.x); r = math.hypot(v.co.x, v.co.y); k = 1 + .025 * S(a * 24) * (r > 1); v.co.x *= k; v.co.y *= k
    top = []; [top.append(torus("t", (0, 0, z), r, q, Z("rosa"), 48, 14)) for z, r, q in ((1.75, 1.35, .48), (2.35, .95, .44), (2.9, .52, .40))]; top.append(sphere("tp", (0, 0, 3.2), (.45, .45, .5), Z("rosa"), 20, 14))
    def P(a, b): t = b * 1.15; z = 1.9 + t * 1.2; r = 1.78 - t * 1.15; return (C(a * math.tau) * r, S(a * math.tau) * r, z), (C(a * math.tau), S(a * math.tau), .8)
    done("cupcake", [cu] + top + seeds(44, P, .055, 6) + [sphere("ki", (0, 0, 3.85), .32, Z("himbeer"), 20, 14)], True, 0.)
    r_ = random.Random(2); bo = [sphere("b", (0, 0, 0), (.55, .40, .40), Z("orange"), 28, 18)] + [torus("s", (x, 0, 0), .40 * math.sqrt(1 - (x / .55) ** 2) + .005, .035, Z("sahne"), 28, 6, Euler((0, PI / 2, 0))) for x in (-.22, 0, .22)]
    for s in (-1, 1): w = lathe("w", [(.05, 0), (.10, .06), (.28, .34), (.36, .42)], Z("orange"), 40); [setattr(v.co, "z", v.co.z + .05 * S(math.atan2(v.co.y, v.co.x) * 9) * (v.co.z > .2)) for v in w.data.vertices]; mod(w, "SOLIDIFY", thickness=.02); bo.append(at(w, (s * .50, 0, 0), Euler((0, s * PI / 2, 0))))
    done("bonbon", bo); 
    fl = lathe("f", [(0, 0), (.72, 0), (.80, .08), (.80, 1.5), (.74, 1.75), (.80, 2.0), (.72, 2.35), (.40, 2.9), (.27, 3.2), (.26, 3.6), (.31, 3.62), (.31, 3.78), (.22, 3.8), (.20, 3.3), (0, 3.2)], Z("minze"), 40); et = lathe("e", [(.81, .55), (.815, .56), (.815, 1.35), (.81, 1.36)], B("keks"), 40); done("brauseflasche", [fl, et] + [torus("z", (0, 0, z), .82, .03, Z("himbeer"), 40, 6) for z in (.62, 1.29)], True, 0.)
    # Schalter: grosses Bonbon in Fassung
    b_ = lathe("base", [(0, 0), (1.15, 0), (1.18, .08), (1.12, .24), (.98, .26), (.95, .14), (0, .14)], Z("schoko"), 44); s_ = lathe("sw", [(0, .12), (.90, .12), (.92, .34), (.80, .52), (.45, .62), (0, .64)], Z("himbeer"), 40); sp = [tube("sp", [(.12 * C(k * PI / 3), .12 * S(k * PI / 3), .645), (.45 * C(k * PI / 3 + .3), .45 * S(k * PI / 3 + .3), .635), (.80 * C(k * PI / 3 + .6), .80 * S(k * PI / 3 + .6), .53)], .05, Z("sahne"), 8) for k in range(6)]
    s_ = join([s_] + sp, "sw"); bake_ao(b_, [s_], ground=0.); wear(b_); bake_ao(s_, [b_]); wear(s_); export("schalter", [b_, s_]); [bpy.data.objects.remove(x) for x in (b_, s_)]
    # Knallbonbon-Kanone: Rohr schwenkt, Huelle aus gestreiftem Papier
    rr = [lathe("r", [(0, -.2), (.70, -.2), (.78, 0), (.80, 1.8), (.86, 1.9), (.86, 2.05), (.72, 2.05), (.70, 0.), (0, 0)], Z("himbeer"), 44)] + [torus("rg", (0, 0, z), .81, .07, Z("zitrone"), 40, 8) for z in (.15, 1.0, 1.9)] + [sphere("st", (C(a) * .82, S(a) * .82, z), (.09, .09, .09), Z("sahne"), 8, 6) for a in np.linspace(0, math.tau, 10, False) for z in (.55, 1.45)]
    rr = join(rr, "rohr"); bs = join([box("a", (s * 1.0, 0, .55), (.22, .9, 1.5), B("lebkuchen"), .08) for s in (-1, 1)] + [lathe("d", [(0, -.25), (1.5, -.25), (1.5, -.02), (1.4, .05), (0, .05)], B("keks"), 44)], "fuss"); bake_ao(rr, dist=.6); wear(rr); bake_ao(bs, ground=-.2, dist=.6); wear(bs); rr.location = (0, 0, 1.0); export("knallkanone", [bs, rr]); [bpy.data.objects.remove(x) for x in (bs, rr)]
    # Jawbreaker, Eistuete (Fernsicht und Deko), Wegweiser aus Waffel
    o = sphere("k", (0, 0, 0), 1.0, Z("sahne"), 128, 90); cs = [Z("sahne"), Z("himbeer"), Z("blau"), Z("zitrone")]; [o.data.materials.append(m) for m in cs[1:]]
    for p in o.data.polygons: q = p.center; p.material_index = int((noise.noise(q * 1.3) + .12 * noise.noise(q * 5) + .55) * 5.) % 4
    done("murmelbonbon", o)
    ps = [lathe("t", [(0, 0), (.10, .02), (1.35, 3.6), (1.42, 3.62), (1.42, 3.95), (1.2, 3.95), (0, 3.7)], B("waffel"), 40), sphere("k", (0, 0, 4.4), 1.35, Z("rosa"), 36, 24), sphere("k", (.35, .1, 6.0), 1.15, Z("sahne"), 36, 24), sphere("k", (-.2, 0, 7.3), .9, Z("minze"), 32, 20)]; [displace(q, .10, 1.2, k) for k, q in enumerate(ps[1:])]; done("eistuete", ps, False, 0., 1.5)
    done("zaun", [cane(1.3, .075, .0001 + .20), at(cane(1.3, .075, .20), (1.0, 0, 0)), rope(line((-.5, .02, .55), (1.5, .02, .55), 12), .055, ("sahne", "minze"), 9., 10)], False, 0.)
    done("tisch", [cookie(1.1, .16, B("keks"), 7)[0]] and [at(cookie(1.1, .16, B("keks"), 7)[0], (0, 0, .75)), lathe("f", [(0, 0), (.5, 0), (.45, .08), (.12, .14), (.10, .76), (0, .76)], Z("sahne"), 20)] + [at(lathe("ta", [(0, 0), (.13, 0), (.19, .20), (.17, .20), (.12, .03), (0, .03)], Z("blau"), 20), (.35, -.2, .92))], True, 0.)

# ================================================================ Lichter, Kran
def licht():
    br = EM("brass"); gl = lathe("glas", [(0, -.36), (.10, -.35), (.15, -.26), (.26, -.08), (.31, .10), (.27, .27), (.15, .38), (0, .42)], mat("s_birne", (1, .82, .45), 0, .1, 2), 32); gl.data.transform(Matrix.Rotation(PI, 4, "X"))
    ps = [lathe("s", [(0, .74), (.05, .74), (.09, .70), (.13, .66)] + [(.15 + .012 * (i % 2), .64 - i * .035) for i in range(9)] + [(.16, .30), (.11, .28), (0, .28)], br, 28), torus("oe", (0, 0, .80), .07, .018, br, 20, 8, Euler((PI / 2, 0, 0)))]
    o = join(ps, "sockel"); bake_ao(o, dist=.2); wear(o); fa = tube("faden", [(-.10, 0, .24), (-.12, 0, .02), (-.06, 0, .10), (0, 0, -.02), (.06, 0, .10), (.12, 0, .02), (.10, 0, .24)], .014, mat("s_faden", (1, .9, .6), 0, .4, 6), 6); export("birnchen", [o, gl, fa]); [bpy.data.objects.remove(x) for x in (o, gl, fa)]
    # Eimerkran am Leuchtturm: Nilo steigt in den Eimer und wird zum Boot hinuntergelassen
    w, ir, b = EM("wood"), EM("iron"), EM("brass"); ps = [box("p", (0, 0, 1.9), (.34, .34, 4.2), w, .04), box("a", (0, -1.5, 3.8), (.26, 3.6, .28), w, .04), box("s", (0, -.75, 3.05), (.18, 2.0, .18), w, .03, 2, Euler((-.80, 0, 0))), box("f", (0, 0, .06), (1.3, 1.3, .22), w, .04), tube("wd", [(-.34, 0, 1.2), (.34, 0, 1.2)], .20, w, 20), tube("sl", [(0, 0, 1.4), (0, -.1, 3.9), (0, -3.1, 3.98)], .025, B("keks"), 6), torus("rl", (0, -3.1, 3.85), .16, .05, b, 24, 8, Euler((0, PI / 2, 0))), tube("kb", [(.40, 0, 1.2), (.40, .30, 1.2), (.62, .30, 1.2)], .03, ir, 8)]
    done("kran", ps, True, 0.); e = lathe("e", [(0, 0), (.62, 0), (.66, .04), (.84, 1.0), (.88, 1.02), (.88, 1.06), (.80, 1.06), (.60, .08), (0, .08)], EM("tin"), 40); ps = [e] + [torus("r", (0, 0, z), r, .02, ir, 40, 6) for z, r in ((.25, .705), (.8, .81))] + [tube("h", [(C(a) * .84, 0, 1.0 + S(a) * .95) for a in np.linspace(0, PI, 20)], .025, ir, 8), tube("sl", [(0, 0, 1.94), (0, 0, 3.7)], .025, B("keks"), 6)]; done("eimer", ps, False, None)
    ps = [box("p%d" % i, (0, -1.6 + i * .42, 0), (2.4, .38, .10), w, .02) for i in range(9)] + [tube("q", [(x, y, -2.6), (x, y, .55)], .11, w, 10) for x in (-1.1, 1.1) for y in (-1.6, 1.7)]; done("steg", ps, True)

# ================================================================ Figuren
def volk():
    """Lebkuchenleute: dicke, weiche Kekse mit Zuckerguss. Vier Backformen"""
    for vi, (g, k1, k2, tall) in enumerate((("sahne", "himbeer", "minze", 1.), ("rosa", "zitrone", "blau", 1.), ("sahne", "blau", "orange", .92), ("sahne", "orange", "blau", .92))):
        P = []; T, W_ = mat("l_teig", TEIG["lebkuchen"], 0, .9), mat("l_" + g, COL[g], 0, .3); L = lambda n: mat("l_" + n, COL[n], 0, .2)
        def add(o, w): weight(o, w); P.append(o); return o
        def pill(a, b, ra, rb, w, y=.62): a, b = Vector(a), Vector(b); n = 9; pts = [a.lerp(b, i / n) for i in range(n + 1)]; o = tube("p", [a - (b - a).normalized() * ra * .75] + pts + [b + (b - a).normalized() * rb * .85], [ra * .55] + [ra + (rb - ra) * i / n for i in range(n + 1)] + [rb * .5], T, 22); mod(o, "SUBSURF", levels=1); [setattr(v.co, "y", v.co.y * y) for v in o.data.vertices]; return add(o, w)
        add(sphere("bd", (0, 0, .62), (.40, .20, .44), T, 40, 26), "body"); hd = add(sphere("hd", (0, 0, 1.36), (.43, .21, .40), T, 44, 28), "head")
        for s, n in ((1, ".L"), (-1, ".R")): pill((s * .30, 0, .82), (s * .66, 0, .62), .15, .145, "arm" + n); pill((s * .19, 0, .36), (s * .24, 0, .13), .17, .165, "leg" + n)
        f = lambda x, z, c, rx, rz, d=.012: -.21 * math.sqrt(max(0., 1 - (x / rx) ** 2 - ((z - c) / rz) ** 2)) - d
        FY = lambda x, z: f(x, z, 1.36, .43, .40); BY = lambda x, z: -.20 * math.sqrt(max(0., 1 - (x / .40) ** 2 - ((z - .62) / .44) ** 2)) - .012
        for s, n in ((1, "eye.L"), (-1, "eye.R")): add(sphere("ey", (s * .15, FY(s * .15, 1.42), 1.42), (.048, .022, .060), L("lakritz"), 18, 12), n); add(sphere("eh", (s * .15 + .014, FY(s * .15, 1.44) - .020, 1.445), (.012, .006, .014), L("sahne"), 8, 6), n); add(tube("br", [(s * (.09 + .06 * i), FY(s * (.09 + .06 * i), 1.56 + .012 * (1 - (i - 1) ** 2)), 1.56 + .012 * (1 - (i - 1) ** 2)) for i in range(3)], [.012, .018, .012], W_, 8), "brow"); add(sphere("ck", (s * .27, FY(s * .27, 1.27), 1.27), (.055, .012, .042), L("rosa"), 14, 10), "head")
        add(tube("mo", [(.022 * i, FY(.022 * i, 1.235 + .0011 * i * i), 1.235 + .0011 * i * i) for i in range(-6, 7)], .016, W_, 8), "mouth"); add(sphere("ns", (0, FY(0, 1.33) - .012, 1.33), .032, L(k1), 14, 10), "head")
        for z, c in ((.80, k1), (.62, k2), (.45, k1)): add(sphere("bt", (0, BY(0, z) - .015, z), (.058, .030, .058), L(c), 18, 12), "body")
        wav = lambda pts, r, w: add(tube("ic", pts, r, W_, 8), w)
        for s, n in ((1, ".L"), (-1, ".R")):                                         # Zuckergussborten an Haenden und Fuessen
            c = Vector((s * .60, 0, .655)); d = Vector((s * .36, 0, -.20)).normalized(); u = Vector((-d.z, 0, d.x)); wav([c + u * .150 * C(a) + Vector((0, .098 * S(a), 0)) + d * .022 * S(a * 6) for a in np.linspace(0, math.tau, 40)], .017, "arm" + n); c = Vector((s * .23, 0, .16)); wav([c + Vector((.172 * C(a), .108 * S(a), .020 * S(a * 6))) for a in np.linspace(0, math.tau, 40)], .017, "leg" + n)
        if vi == 0:                                                                 # Baeckermuetze
            add(lathe("mu", [(0, 1.66), (.27, 1.66), (.27, 1.80), (.24, 1.84)], mat("l_sahne"), 28), "head"); m = add(sphere("mt", (0, 0, 1.93), (.36, .32, .17), L("sahne"), 28, 18), "head"); [setattr(v, "co", v.co * (1 + .035 * noise.noise(v.co * 6))) for v in m.data.vertices]
        elif vi == 1:                                                               # Dutt aus Sahne, Schuerze
            for i in range(3): add(torus("du", (0, .02, 1.74 + i * .075), .15 - .045 * i, .062, L("sahne"), 26, 10), "head")
            add(tube("sz", [(x, BY(x, .52 + .05 * abs(S(x * 16))) - .01, .52 + .05 * abs(S(x * 16)) - .06) for x in np.linspace(-.33, .33, 24)], .022, W_, 8), "body")
        elif vi == 3:                                                               # Kind: Propellermuetze aus zwei Fruchtgummis
            add(lathe("mu", [(.33, 1.62), (.35, 1.64), (.33, 1.74), (.24, 1.85), (.12, 1.91), (0, 1.925)], L("blau"), 30), "head"); add(tube("st", [(0, 0, 1.91), (0, 0, 2.02)], .018, W_, 8), "head")
            for s, k in ((1, "zitrone"), (-1, "himbeer")): add(sphere("pr", (s * .135, 0, 2.03 + s * .012), (.135, .055, .018), L(k), 16, 8), "head")
            add(sphere("kn", (0, 0, 2.045), .034, L("sahne"), 12, 8), "head")
        else:                                                                       # Schnurrbart, Tellermuetze aus einem Karamell
            for s in (1, -1): add(tube("sb", [(0, FY(0, 1.285) - .03, 1.285), (s * .09, FY(.09, 1.26) - .03, 1.262), (s * .18, FY(.18, 1.29) - .02, 1.30)], [.030, .034, .008], W_, 10), "head")
            add(lathe("mu", [(0, 1.70), (.30, 1.70), (.38, 1.74), (.36, 1.80), (.25, 1.83), (0, 1.84)], L("blau"), 30), "head")
        o = join(P, "Volk"); bake_ao(o, ground=0., dist=.5); wear(o)
        B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, .30), (0, 0, .85), "root"), "head": ((0, 0, .99), (0, 0, 1.4), "body"), "brow": ((0, -.2, 1.56), (0, -.2, 1.64), "head"), "mouth": ((0, -.21, 1.24), (0, -.21, 1.30), "head")}
        for s, n in ((1, ".L"), (-1, ".R")): B_.update({"arm" + n: ((s * .28, 0, .82), (s * .66, 0, .62), "body"), "leg" + n: ((s * .19, 0, .38), (s * .24, 0, .1), "root"), "eye" + n: ((s * .15, -.2, 1.42), (s * .15, -.2, 1.50), "head")})
        a = rig("VolkRig", B_); bind(o, a); T_ = lambda t: t * math.tau; bl = lambda t, t0: 1 - .92 * max(0, 1 - abs(t - t0) / .03); ey = lambda k: {"eye.L": {"s": (1, 1, k)}, "eye.R": {"s": (1, 1, k)}}
        action(a, "idle-loop", 2.4, lambda t: {"body": {"s": (1 + .015 * S(T_(t)), 1, 1 - .02 * S(T_(t))), "r": (0, 2.5 * S(T_(t)), 0)}, "head": {"r": (0, -3 * S(T_(t) - .5), 5 * S(T_(t)))}, "arm.L": {"r": (0, 5 * S(T_(t)), 0)}, "arm.R": {"r": (0, 5 * S(T_(t) + .6), 0)}, **ey(bl(t, .4) * bl(t, .85))})
        action(a, "talk-loop", 1.2, lambda t: {"body": {"r": (4 * S(T_(t)), 3 * S(T_(t)), 0), "l": (0, 0, .02 * abs(S(T_(t) * 2)))}, "head": {"r": (6 * S(T_(t) * 2), 5 * S(T_(t)), 6 * S(T_(t) + 1))}, "mouth": {"s": (1 - .3 * abs(S(T_(t) * 3)), 1, 1 + 1.8 * abs(S(T_(t) * 3)))}, "arm.L": {"r": (0, -35 + 18 * S(T_(t) * 2), 0)}, "arm.R": {"r": (0, 28 + 16 * S(T_(t) + 1), 0)}, "brow": {"l": (0, 0, .02 * S(T_(t)))}, **ey(bl(t, .7))})
        action(a, "wave-loop", .9, lambda t: {"arm.L": {"r": (0, -95 + 22 * S(T_(t) * 2), 0)}, "arm.R": {"r": (0, 12, 0)}, "body": {"r": (0, -5, 0), "l": (0, 0, .05 * abs(S(T_(t))))}, "head": {"r": (0, 6 * S(T_(t)), 0)}, "mouth": {"s": (1.3, 1, 1.5)}})
        action(a, "jubel-loop", .7, lambda t: {"root": {"l": (0, 0, .34 * abs(S(PI * t * 1.)) )}, "body": {"s": (1 + .08 * C(T_(t)), 1, 1 - .10 * C(T_(t)))}, "arm.L": {"r": (0, -120 + 16 * S(T_(t) * 2), 0)}, "arm.R": {"r": (0, 120 - 16 * S(T_(t) * 2), 0)}, "leg.L": {"r": (0, -14 * S(PI * t), 0)}, "leg.R": {"r": (0, 14 * S(PI * t), 0)}, "mouth": {"s": (1.4, 1, 2.2)}, "head": {"r": (-10, 6 * S(T_(t)), 0)}})
        action(a, "sorge-loop", 1.8, lambda t: {"body": {"r": (8, 0, 4 * S(T_(t)))}, "head": {"r": (10, 0, 14 * S(T_(t)))}, "arm.L": {"r": (0, -70, 30)}, "arm.R": {"r": (0, 70, -30)}, "brow": {"l": (0, 0, .028)}, "mouth": {"s": (.6, 1, 1.4)}, **ey(bl(t, .5))})
        action(a, "walk-loop", .62, lambda t: {"root": {"l": (0, 0, .05 * abs(S(T_(t)))), "r": (0, 8 * S(T_(t)), 0)}, "leg.L": {"r": (34 * S(T_(t)), 0, 0)}, "leg.R": {"r": (-34 * S(T_(t)), 0, 0)}, "arm.L": {"r": (-26 * S(T_(t)), 0, 0)}, "arm.R": {"r": (26 * S(T_(t)), 0, 0)}, "head": {"r": (0, -6 * S(T_(t)), 0)}}); set_pose(a, {})
        export(f"volk{vi}", [a, o], True); reset()
def beisser():
    """Klappergebiss zum Aufziehen: Zahnfleisch, Zaehne, Federaugen, Plattfuesse"""
    gum, tooth, tin, red, ink, gold, br = mat("l_himbeer", (.66, .10, .14), 0, .25), mat("l_zahn", (.90, .86, .74), 0, .2), EM("tin"), EM("bred"), mat("l_lakritz", COL["lakritz"], 0, .15), EM("gold"), EM("brass"); P = []
    def add(o, w): weight(o, w); P.append(o); return o
    arch = lambda t, r=1.: Vector((S(t) * .40 * r, -C(t) * .44 * r + .10, 0))                 # Hufeisen, offen nach hinten
    for up, w, z0, sg in ((True, "jaw", .60, 1), (False, "body", .34, -1)):
        v, f = [], []; n = 40; m = 14
        for i in range(n + 1):
            t = -2.35 + 4.7 * i / n; c = arch(t); d = Vector((S(t), -C(t), 0)); e = min(1, min(i, n - i) / 3 + .55)
            for j in range(m): a = math.tau * j / m; q = c + d * C(a) * .125 * e; v.append((q.x, q.y, z0 + sg * .09 + sg * (S(a) * .135 * e + .03 * (S(a) > 0)) + .012 * S(t * 11) * (S(a) < .2)))
        for i in range(n): f += [[i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j] for j in range(m)]
        f += [list(range(m))[::-1], [n * m + j for j in range(m)]]; g = obj("gum", v, f, gum); weld(g); add(g, w); add(sphere("pl", (0, .16, z0 + sg * .13), (.36, .36, .07), gum, 24, 12), w)
        for i in range(10):
            t = -2.02 + 4.04 * i / 9; c = arch(t, 1.02); wd = (.118 if 3 <= i <= 6 else .10); b = box("z", (0, 0, 0), (wd, .085, .165 if 2 < i < 7 else .145), tooth, .032, 3); b.data.transform(Matrix.Translation((c.x, c.y, z0 - sg * .055)) @ Euler((0, 0, t)).to_matrix().to_4x4()); add(b, w)
    add(box("hg", (0, .50, .47), (.34, .14, .34), tin, .05), "body"); add(tube("ac", [(-.24, .52, .47), (.24, .52, .47)], .045, br, 14), "body")
    add(tube("ks", [(0, .56, .40), (0, .78, .40)], .026, tin, 10), "key"); [add(torus("kw", (s * .09, .80, .40), .072, .020, tin, 22, 8, Euler((PI / 2, 0, 0))), "key") for s in (1, -1)]
    for s, n in ((1, ".L"), (-1, ".R")):
        add(tube("fe", [(s * .17 + .035 * C(q * .9), .02 + .035 * S(q * .9), .80 + .20 * q / 28) for q in range(29)], .010, tin, 6), "aug" + n); add(sphere("ey", (s * .17, .0, 1.12), .135, tooth, 26, 18), "aug" + n); add(sphere("pu", (s * .155, -.115, 1.12), (.058, .03, .066), ink, 18, 12), "pup" + n); add(sphere("ph", (s * .155 + .018, -.145, 1.15), (.014, .006, .016), tooth, 8, 6), "pup" + n)
        add(tube("bn", [(s * .20, .10, .26), (s * .22, .06, .10)], .045, tin, 10), "foot" + n); fu = sphere("fu", (s * .23, -.06, .055), (.15, .24, .075), red, 26, 14); [setattr(v.co, "z", max(v.co.z, 0.)) for v in fu.data.vertices]; add(fu, "foot" + n)
    o = join(P, "Beisser"); bake_ao(o, ground=0., dist=.4); wear(o); gz = box("goldzahn", (0, 0, 0), (.125, .095, .175), gold, .032, 3); gz.data.transform(Matrix.Translation((.10, -.345, .555))); bake_ao(gz, dist=.2); wear(gz); weight(gz, "jaw")
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, .1, .16), (0, .1, .5), "root"), "jaw": ((0, .52, .47), (0, -.3, .60), "body"), "key": ((0, .58, .40), (0, .8, .40), "body")}
    for s, n in ((1, ".L"), (-1, ".R")): B_.update({"aug" + n: ((s * .17, 0, .80), (s * .17, 0, 1.12), "jaw"), "pup" + n: ((s * .155, -.1, 1.12), (s * .155, -.2, 1.12), "aug" + n), "foot" + n: ((s * .2, .08, .22), (s * .23, -.1, .05), "root")})
    a = rig("BeisserRig", B_); bind(o, a); bind(gz, a); T_ = lambda t: t * math.tau; op = lambda k: {"jaw": {"r": (-k, 0, 0)}}
    def hop(t, chat): h = abs(S(PI * t * 2)); return {"root": {"l": (0, 0, .10 * h)}, "body": {"r": (4 * S(T_(t)), 6 * S(T_(t)), 0)}, **op(chat * abs(S(PI * t * 4))), "key": (0, 720 * t, 0), "foot.L": {"r": (30 * S(T_(t)), 0, 0), "l": (0, -.06 * S(T_(t)), 0)}, "foot.R": {"r": (-30 * S(T_(t)), 0, 0), "l": (0, .06 * S(T_(t)), 0)}, "aug.L": (6 * S(T_(t) * 2), 8 * S(T_(t)), 0), "aug.R": (6 * S(T_(t) * 2 + 1), 8 * S(T_(t) + .7), 0)}
    action(a, "idle-loop", 1.8, lambda t: {**op(5 + 5 * S(T_(t)) + 16 * max(0, 1 - abs(t - .62) / .05) + 16 * max(0, 1 - abs(t - .76) / .05)), "aug.L": (0, 5 * S(T_(t)), 0), "aug.R": (0, 5 * S(T_(t) + 1), 0), "pup.L": {"l": (.03 * S(T_(t)), 0, 0)}, "pup.R": {"l": (.03 * S(T_(t)), 0, 0)}, "key": (0, 90 * t * 4, 0)})
    action(a, "walk-loop", .8, lambda t: hop(t, 14)); action(a, "chase-loop", .42, lambda t: hop(t, 34)); action(a, "alert", .5, lambda t: {"root": {"l": (0, 0, .40 * S(PI * t))}, **op(46 * S(PI * min(1, t * 1.2))), "aug.L": {"s": (1, 1, 1 + .5 * S(PI * t))}, "aug.R": {"s": (1, 1, 1 + .5 * S(PI * t))}})
    action(a, "squash", .35, lambda t: {"body": {"s": (1 + .3 * ease(t * 5), 1 + .3 * ease(t * 5), 1 - .62 * ease(t * 5))}, "aug.L": {"r": (30 * ease(t * 4), 34 * ease(t * 4), 0)}, "aug.R": {"r": (30 * ease(t * 4), -34 * ease(t * 4), 0)}})
    action(a, "dizzy-loop", 1.2, lambda t: {"body": {"r": (6 * S(T_(t)), 7 * C(T_(t)), 0)}, **op(18 + 6 * S(T_(t) * 2)), "aug.L": (22 * C(T_(t)), 22 * S(T_(t)), 0), "aug.R": (-22 * C(T_(t)), -22 * S(T_(t)), 0), "pup.L": {"l": (.04 * C(T_(t)), 0, .04 * S(T_(t)))}, "pup.R": {"l": (-.04 * C(T_(t)), 0, .04 * S(T_(t)))}})
    action(a, "crouch", .6, lambda t: {"body": {"l": (0, .10 * ease(t * 1.5), 0), "r": (-8 * ease(t * 1.5), 2.5 * S(t * 80), 0)}, **op(42 * ease(t * 1.6)), "foot.L": {"r": (30 * S(t * 60) * ease(t * 2), 0, 0)}, "foot.R": {"r": (-30 * S(t * 60) * ease(t * 2), 0, 0)}, "key": (0, 1440 * t, 0)})
    action(a, "air-loop", .22, lambda t: {"body": {"r": (12, 0, 0)}, **op(40 * abs(S(PI * t))), "foot.L": {"r": (50 * S(T_(t)), 0, 0)}, "foot.R": {"r": (-50 * S(T_(t)), 0, 0)}, "aug.L": (-26, 6, 0), "aug.R": (-26, -6, 0)})
    action(a, "stuck-loop", .5, lambda t: {"body": {"r": (6 * S(T_(t)), 0, 9 * S(T_(t)))}, **op(30), "foot.L": {"r": (40 * S(T_(t) * 2), 0, 0)}, "foot.R": {"r": (-40 * S(T_(t) * 2), 0, 0)}, "aug.L": (14 * S(T_(t)), 0, 0), "aug.R": (14 * S(T_(t) + 1), 0, 0), "key": (0, 40 * S(T_(t)), 0)})
    action(a, "sad-loop", 2.6, lambda t: {**op(4 + 2 * S(T_(t))), "body": {"r": (6, 0, 3 * S(T_(t)))}, "aug.L": (26, 10, 0), "aug.R": (26, -10, 0), "pup.L": {"l": (0, 0, -.05)}, "pup.R": {"l": (0, 0, -.05)}})
    action(a, "happy-loop", .8, lambda t: {"root": {"l": (0, 0, .22 * abs(S(PI * t * 2)))}, **op(24 * abs(S(PI * t * 3))), "body": {"r": (0, 8 * S(T_(t)), 0)}, "aug.L": (0, 14 * S(T_(t)), 0), "aug.R": (0, 14 * S(T_(t) + .5), 0), "key": (0, 720 * t, 0)})
    # Kampf auf der Torte: Sog, Spucken, Zuschnappen, Kreiseln mit der Zuckerstange, Wutanfall
    zit = lambda t, k, f=60: k * S(t * f)
    action(a, "saug-loop", .5, lambda t: {"root": {"s": (1 + .03 * S(T_(t)), 1, 1 - .02 * S(T_(t)))}, "body": {"r": (-10 + 1.5 * S(T_(t) * 2), 0, 1.2 * S(T_(t) * 3))}, **op(42 + 3 * S(T_(t) * 2)), "aug.L": {"r": (54 + 5 * S(T_(t) * 3), 10, 0), "s": (1, 1, 1.45)}, "aug.R": {"r": (54 + 5 * S(T_(t) * 3 + 1), -10, 0), "s": (1, 1, 1.45)}, "key": (0, -720 * t, 0), "foot.L": {"r": (-14 + 5 * S(T_(t) * 4), 0, 0)}, "foot.R": {"r": (-14 - 5 * S(T_(t) * 4), 0, 0)}})
    def spu(t):
        k = ease(min(1, t / .42)) if t < .42 else 1 - ease(min(1, (t - .42) / .14)); q = S(PI * min(1, max(0, (t - .42) / .5)))
        return {"root": {"l": (0, 0, .10 * q)}, "body": {"r": (-22 * k + 16 * q, 0, 0), "s": (1 + .10 * k, 1 + .10 * k, 1 - .06 * k)}, **op(46 * q), "aug.L": (-16 * k + 26 * q, 0, 0), "aug.R": (-16 * k + 26 * q, 0, 0)}
    action(a, "spuck", .5, spu)
    action(a, "schnapp", .4, lambda t: {"root": {"l": (0, 0, .07 * S(PI * min(1, t * 2)))}, "body": {"r": (10 * S(PI * t), 0, 0)}, **op(60 * max(0, 1 - t * 5) + 9 * abs(S(PI * t * 3)) * (1 - t)), "aug.L": (24 * (1 - t) * C(t * 20), 0, 0), "aug.R": (24 * (1 - t) * C(t * 20 + .6), 0, 0)})
    action(a, "dreh-loop", .36, lambda t: {"root": {"l": (0, 0, -.02)}, "body": {"r": (24, 0, 4 * S(T_(t)))}, **op(13), "foot.L": {"r": (44 * S(T_(t)), 0, 0)}, "foot.R": {"r": (-44 * S(T_(t)), 0, 0)}, "aug.L": (-20, 26 + 5 * S(T_(t)), 0), "aug.R": (-20, 26 + 5 * S(T_(t) + 1), 0), "key": (0, 1440 * t, 0)})
    action(a, "wut", 1.0, lambda t: {"root": {"l": (0, 0, .16 * abs(S(PI * t * 4)) * (1 - t * .5))}, "body": {"r": (6 * S(T_(t) * 4), 0, 7 * S(T_(t) * 2))}, **op(38 * abs(S(PI * t * 8))), "aug.L": {"s": (1, 1, 1 + .35 * S(PI * t)), "r": (zit(t, 8), 0, 0)}, "aug.R": {"s": (1, 1, 1 + .35 * S(PI * t)), "r": (zit(t, 8, 71), 0, 0)}, "key": (0, 1440 * t, 0)})
    # In den Zuckerguss gebissen: die Zaehne stecken fest, hinten steht der Schluessel hoch
    action(a, "fest-loop", .6, lambda t: {"root": {"l": (0, 0, .02)}, "body": {"r": (27 + 3.5 * S(T_(t) * 2), 0, 7 * S(T_(t)))}, **op(20 + 2 * S(T_(t) * 2)), "aug.L": (-22 + 12 * S(T_(t) * 2), 10, 0), "aug.R": (-22 + 12 * S(T_(t) * 2 + .9), -10, 0), "key": (0, 26 * S(T_(t) * 2), 0), "foot.L": {"r": (36 * S(T_(t) * 2), 0, 0), "l": (0, -.05, .05 * abs(S(T_(t) * 2)))}, "foot.R": {"r": (-36 * S(T_(t) * 2), 0, 0), "l": (0, -.05, .05 * abs(C(T_(t) * 2)))}})
    # Kaugummi auf beiden Augen: er tappt umher und fuchtelt mit den Federn
    action(a, "blind-loop", .9, lambda t: {"root": {"l": (.05 * S(T_(t)), 0, .05 * abs(S(T_(t))))}, "body": {"r": (-7 + 4 * S(T_(t) * 2), 6 * S(T_(t)), 0)}, **op(16 + 13 * abs(S(T_(t)))), "aug.L": (20 * S(T_(t) * 2), 20 * S(T_(t)), 0), "aug.R": (20 * S(T_(t) * 2 + 1.3), 20 * S(T_(t) + .8), 0), "key": (0, 50 * S(T_(t)), 0), "foot.L": {"r": (24 * S(T_(t)), 0, 0), "l": (0, -.05 * S(T_(t)), .04 * max(0, S(T_(t))))}, "foot.R": {"r": (-24 * S(T_(t)), 0, 0), "l": (0, .05 * S(T_(t)), .04 * max(0, -S(T_(t))))}})
    # Umgefallen: liegt auf der Seite und strampelt. Danach platt, und wieder hoch
    lag = lambda k, sq=0.: {"root": {"r": (0, 86 * k, 0), "l": (-.42 * k, 0, .43 * k)}}
    def kipp(t):
        k = ease(min(1, t / .62)) ** 1.6; b = abs(S(PI * min(1, max(0, (t - .62) / .30)))) * (t > .62); q = lag(k); q["root"]["l"] = (-.42 * k, 0, .43 * k + .07 * b); q["root"]["r"] = (0, 86 * k - 9 * b - 9 * S(PI * min(1, t / .25)), 0)
        return {**q, **op(10 + 26 * k), "aug.L": (0, -34 * S(PI * t), 0), "aug.R": (0, -34 * S(PI * t), 0), "foot.L": {"r": (40 * S(t * 20), 0, 0)}, "foot.R": {"r": (-40 * S(t * 20), 0, 0)}}
    action(a, "kipp", .7, kipp)
    action(a, "liegt-loop", .8, lambda t: {**lag(1), "body": {"r": (3 * S(T_(t) * 2), 3 * S(T_(t)), 0)}, **op(34 + 5 * S(T_(t) * 2)), "aug.L": (18 * C(T_(t)), 14 * S(T_(t)), 0), "aug.R": (-18 * C(T_(t)), 14 * S(T_(t) + .8), 0), "pup.L": {"l": (.04 * C(T_(t)), 0, .04 * S(T_(t)))}, "pup.R": {"l": (-.04 * C(T_(t)), 0, .04 * S(T_(t)))}, "key": (0, 30 * S(T_(t)), 0), "foot.L": {"r": (46 * S(T_(t) * 2), 0, 0)}, "foot.R": {"r": (-46 * S(T_(t) * 2), 0, 0)}})
    def platt(t):
        if t < .55:
            k = ease(min(1, t / .10)) * (1 - .25 * S(PI * min(1, t / .5))); q = lag(1); q["root"]["s"] = (1 - .55 * k, 1 + .22 * k, 1 + .22 * k); q["root"]["l"] = (-.42, 0, .43 - .20 * k); return {**q, **op(50 * k), "aug.L": (24 * k, 0, 0), "aug.R": (-24 * k, 0, 0), "foot.L": {"r": (60 * k, 0, 0)}, "foot.R": {"r": (60 * k, 0, 0)}}
        u = (t - .55) / .45; k = 1 - ease(min(1, u / .7)); q = lag(k); h = .55 * S(PI * min(1, u / .8)); q["root"]["l"] = (-.42 * k, 0, .43 * k + h); sq = .16 * S(PI * min(1, max(0, (u - .8) / .2))); q["root"]["s"] = (1 + sq, 1 + sq, 1 - sq); return {**q, **op(30 * k + 20 * S(PI * u)), "aug.L": (0, 22 * S(PI * u), 0), "aug.R": (0, 22 * S(PI * u), 0)}
    action(a, "platt", 1.3, platt)
    set_pose(a, {})
    export("beisser", [a, o, gz], True)
    # ---- Scherben der Murmelbonbons: halbe Kugel, innen die Schichten
    sch = [Z("sahne"), Z("himbeer"), Z("zitrone"), Z("blau")]; v, f, mi = [], [], []; n, m = 28, 9
    for i in range(m + 1): th = PI / 2 * i / m; v += [(C(q) * S(th), S(q) * S(th), C(th)) for q in [math.tau * k / n for k in range(n)]]
    for r in (.80, .56, .30): v += [(C(q) * r, S(q) * r, .02 + .03 * S(q * 5 + r * 9)) for q in [math.tau * k / n for k in range(n)]]
    v.append((0, 0, .03))
    for i in range(m + 3):
        for k in range(n): f.append([i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k][::-1]); mi.append((int((noise.noise(Vector(v[i * n + k]) * 1.3) + .55) * 5.) % 4) if i < m else (i - m + 1) % 4)
    for k in range(n): f.append([(m + 3) * n + (k + 1) % n, (m + 3) * n + k, len(v) - 1]); mi.append(3)
    h = obj("scherbe", v, f, sch[0]); [h.data.materials.append(q) for q in sch[1:]]
    for p_, q in zip(h.data.polygons, mi): p_.material_index = q; p_.use_smooth = True
    h.data.transform(Matrix.Translation((0, 0, -.35))); done("murmelscherbe", [h], dist=.5)
    # ---- Kaugummi: Fladen ueber einem Auge (Augapfel im Ursprung, Halbmesser 1, vorn = -y) und Klumpen fuer den Schluessel
    KG = mat("r_kaugummi", (.95, .30, .46), 0, .22); fl = sphere("fl", (0, 0, 0), 1., KG, 48, 32)
    for v_ in fl.data.vertices:
        d = v_.co.normalized(); w = math.acos(max(-1, min(1, -d.y))); q = math.atan2(d.z, d.x); rand_ = 1.55 + .30 * S(q * 5 + .6) + .16 * S(q * 8) + .35 * max(0, -d.z) ** 2; k = max(0, min(1, (rand_ - w) / .5)); v_.co = d * (.93 + .27 * k ** .5 + .05 * k * noise.noise(d * 3.1))
    P2 = [fl] + [tube("tr", [(x, y, z), (x * 1.04, y * 1.04, z - l * .5), (x * 1.02, y * 1.02, z - l)], [.17 * d, .11 * d, .16 * d], KG, 12) for x, y, z, l, d in ((-.42, -.92, -.55, .85, 1.), (.20, -.98, -.62, 1.25, 1.15), (.62, -.72, -.50, .55, .8))]
    done("kaugummifladen", P2, dist=.5)
    kl = sphere("kl", (0, 0, 0), 1., KG, 48, 32); [setattr(v_, "co", v_.co * (1 + .20 * noise.noise(v_.co * 1.7 + Vector((3, 1, 0))) + .07 * noise.noise(v_.co * 4.2))) for v_ in kl.data.vertices]
    done("kaugummiklumpen", [kl] + [tube("tr", [(x, y, -.7), (x, y, -.7 - l * .5), (x, y, -.7 - l)], [.20, .10, .15], KG, 12) for x, y, l in ((-.35, .1, .7), (.3, -.2, 1.05))], dist=.5)
    # ---- Schweisserbrille fuer Runde zwei: je Auge ein Becher aus Blech mit Karamellglas
    br_ = [torus("rg", (0, -.62, 0), .86, .17, tin, 40, 12, Euler((PI / 2, 0, 0))), torus("rh", (0, -.18, 0), 1.03, .12, br, 40, 10, Euler((PI / 2, 0, 0))), sphere("gl", (0, -.62, 0), (.84, .42, .84), mat("l_karamell", (.42, .15, .03), 0, .08), 36, 20)] + [sphere("ni", (C(q) * 1.03, -.70, S(q) * 1.03), (.08, .06, .08), br, 10, 8) for q in np.linspace(.4, .4 + math.tau, 6, False)]
    br_.append(at(lathe("be", [(.86, 0), (1.03, .10), (1.10, .62), (1.02, .64), (.95, .12), (.82, .02)], tin, 40), (0, -.62, 0), Euler((-PI / 2, 0, 0)))); done("schutzbrille", br_, dist=.5)
    L = 7.2; p = [(-L, 0, 0)] + [(x, 0, 0) for x in [(-L + 2 * L * i / 56) for i in range(1, 57)]] + [(L + .62 * S(q), .62 * (1 - C(q)), 0) for q in [PI * i / 12 for i in range(1, 13)]] + [(L - .25, 1.24, 0)]
    st = rope(p, .21, ("sahne", "himbeer"), 4.2); done("beissstange", [st, sphere("e", (-L, 0, 0), (.21, .21, .21), Z("sahne"), 16, 10)], dist=.6)

# ================================================================ Kaufladen: Herr Suessholz, Hut und Guss
def kaufladen():
    fnt = bpy.data.fonts.load(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "fonts", "LilitaOne.ttf"))
    # Huetchen, in Nilos Koerpermassen gebaut: Krempe ist eine Lakritzschnecke, Krone gerippt, am Band steckt ein Konfekt
    lk = Z("lakritz"); tl = Matrix.Translation((0, 0, 1.17)) @ Euler((math.radians(-5), math.radians(9), 0)).to_matrix().to_4x4() @ Matrix.Translation((0, 0, -1.17)); P = []
    pts = []; n = 150
    for i in range(n + 1): a = i / n * math.tau * 3.6; r = .205 + .042 * a / math.tau; pts.append((C(a) * r, S(a) * r, 1.165 - .10 * (r - .2) + .030 * max(0, (r - .29) / .06) * abs(C(a))))
    P.append(tube("kr", pts, [.0245] * n + [.012], lk, 10)); P.append(lathe("bo", [(.30, 1.140), (.33, 1.150), (.20, 1.172), (.18, 1.168)], lk, 40))
    cr = lathe("cr", [(.188, 1.15), (.206, 1.17), (.208, 1.24), (.214, 1.34), (.210, 1.40), (.188, 1.445), (.140, 1.472), (.07, 1.482), (0, 1.478)], lk, 96)
    for v in cr.data.vertices: a = math.atan2(v.co.y, v.co.x); r = math.hypot(v.co.x, v.co.y); k = 1 + .030 * abs(S(a * 12)) * min(1, r / .15) - .03; v.co.x *= k; v.co.y *= k; v.co.z -= .030 * math.exp(-((v.co.x) / .05) ** 2) * (v.co.z > 1.44)
    P += [cr, lathe("ba", [(.206, 1.185), (.2165, 1.188), (.2185, 1.236), (.208, 1.240)], Z("rosa"), 64)]
    for j, c in enumerate(("sahne", "lakritz", "himbeer", "lakritz", "sahne")): P.append(at(box("kf", (0, 0, 0), (.082, .080, .0175), Z(c), .004, 2), (.150, -.190, 1.205 + j * .0175 - .012), Euler((.28, -.30, .66))))
    [p.data.transform(tl) for p in P]; done("huetchen", P, dist=.2)
    # Schokoguss: weisse Schokolade laeuft ueber die Schultern der Keksdose
    R = lambda z: np.interp(z, [.32, .345, .43, .52, .60, .648, .67], [.228, .222, .208, .192, .174, .160, .150]); v, f = [], []; n = 168; m = 17; rr = random.Random(4); na = [((k + rr.uniform(.15, .85)) * math.tau / 11, rr.uniform(.075, .125), rr.choice((.035, .055, .075, .105, .145))) for k in range(11)]
    def tief(a):                                                                    # runde Nasen statt Zacken
        t = .572 + .006 * S(a * 5)
        for a0, w_, L_ in na: d = abs((a - a0 + PI) % math.tau - PI) / w_; t = min(t, .572 - L_ * math.sqrt(1 - d * d)) if d < 1 else t
        return t
    for i in range(n):
        a = math.tau * i / n; low = sum(tief(a + q * .012) for q in (-2, -1, 0, 1, 2)) / 5
        for j in range(m): u = j / (m - 1); z = .668 + (low - .668) * u; th = .010 + .008 * math.exp(-((u - .90) / .09) ** 2) - .020 * max(0, (u - .94) / .06); r = R(z) + th; v.append((C(a) * r, S(a) * r, z))
    for i in range(n):
        for j in range(m - 1): k = (i + 1) % n; f.append([i * m + j, i * m + j + 1, k * m + j + 1, k * m + j])
    r_ = random.Random(9); st_ = []
    for i in range(34):
        a = i * 2.39996; z = r_.uniform(.585, .645); d = Vector((C(a), S(a), .25)).normalized(); o = sphere("s", (0, 0, 0), (.0055, .0055, .015), Z(("himbeer", "minze", "zitrone", "blau")[i % 4]), 7, 5); o.data.transform(Matrix.Translation((C(a) * (R(z) + .013), S(a) * (R(z) + .013), z)) @ (d.to_track_quat("X", "Z").to_matrix().to_4x4()) @ Matrix.Rotation(r_.uniform(0, PI), 4, "X")); st_.append(o)
    done("schokoguss", [obj("g", v, f, Z("sahne"))] + st_, dist=.12)
    # Farbtopf mit Pinsel
    v, f = [], []; ps = [lathe("t", [(0, 0), (.30, 0), (.32, .02), (.34, .56), (.36, .58), (.36, .61), (.325, .61), (.31, .50), (0, .50)], Z("minze"), 48), lathe("s", [(0, .555), (.29, .555), (.325, .55)], Z("milch"), 40), drip(.335, .60, .34, 5, Z("milch"), 1.1, 90, .035, .02, 3.)]
    ps[-1].data.transform(Matrix.Diagonal((1., 1., 1., 1))); ps += [lathe("lb", [(.336, .16), (.340, .162), (.346, .30), (.340, .302)], Z("sahne"), 40), tube("bg", [(C(a) * .37, S(a) * .06 - .02, .56 + .30 * S(a)) for a in np.linspace(0, PI, 16)], .012, Z("sahne"), 6)]
    ps += [at(o, (.10, -.05, .66), Euler((.25, 1.05, .5))) for o in (tube("st", [(0, 0, -.30), (0, 0, .10), (0, 0, .46)], [.030, .036, .022], B("keks"), 12), tube("bo", [(0, 0, -.30), (0, 0, -.42), (0, 0, -.52)], [.055, .075, .012], Z("milch"), 14), lathe("zw", [(.036, -.32), (.060, -.31), (.060, -.24), (.036, -.22)], Z("zitrone"), 18))]
    done("farbtopf", ps, False, 0., .4)
    # Bude
    ps = [box("th", (0, -.55, .50), (3.9, .80, 1.0), Z("schoko"), .05, 2), box("pl", (0, -.58, 1.05), (4.25, 1.05, .13), B("keks"), .05, 3), box("rw", (0, .95, 1.45), (4.0, .16, 2.9), B("lebkuchen"), .07, 3), box("bo", (0, .1, .03), (4.1, 2.1, .10), B("waffel"), .04, 2)]
    ps += [box("fe", (-1.62 + .54 * i, -.955, .28 + .44 * j), (.46, .07, .36), Z("milch"), .045, 3) for i in range(7) for j in range(2)] + [box("sw", (s * 1.92, .15, .5), (.12, 1.6, 1.0), B("lebkuchen"), .05, 2) for s in (-1, 1)]
    ps += [box("rg", (0, .72, z), (3.6, .40, .07), B("keks"), .03, 2) for z in (1.62, 2.22)] + [tube("zz", [(-2.05 + 4.1 * t / 40, -1.11, 1.02 + (.045 if t % 2 else -.045)) for t in range(41)], .035, Z("sahne"), 8)]
    for x in (-2.02, 2.02): ps += [rope(line((x, y, 0), (x, y, h), 30), .10, ("sahne", "himbeer"), 6., 14) for y, h in ((-1.02, 2.95), (.98, 3.42))]
    n = 11; W = 4.7; F = lambda t: (1.15 - 2.95 * t, 3.52 - .62 * t - .16 * S(PI * t))
    for i in range(n):
        x0, x1 = -W / 2 + W * i / n, -W / 2 + W * (i + 1) / n; v = []; q = 9
        for j in range(q + 1): y, z = F(j / q); v += [(x0, y, z), (x1, y, z)]
        g = obj("mk", v, [[2 * j, 2 * j + 1, 2 * j + 3, 2 * j + 2] for j in range(q)], Z("himbeer" if i % 2 == 0 else "sahne")); mod(g, "SOLIDIFY", thickness=.07, offset=0.); ps.append(g)
        y, z = F(1.); e = [((x0 + x1) / 2 + (x1 - x0) / 2 * C(a), y - .01, z + .02 - .30 * S(a)) for a in np.linspace(0, PI, 13)]; g = obj("za", e, [list(range(13))], Z("himbeer" if i % 2 == 0 else "sahne")); mod(g, "SOLIDIFY", thickness=.07, offset=0.); ps.append(g)
    ps += [box("sc", (0, -1.55, 3.42), (3.3, .14, .80), B("lebkuchen"), .09, 3), tube("sr", [(1.55 * abs(C(a)) ** .35 * (1 if C(a) > 0 else -1), -1.63, 3.42 + .31 * abs(S(a)) ** .35 * (1 if S(a) > 0 else -1)) for a in np.linspace(0, math.tau, 80)], .030, Z("sahne"), 8)] + [tube("sa", [(s * 1.2, -1.50, 3.1), (s * 1.2, -1.3, 2.86)], .05, Z("himbeer"), 8) for s in (-1, 1)]
    tc = bpy.data.curves.new("t", "FONT"); tc.body = "Süßholz"; tc.font = fnt; tc.size = .74; tc.extrude = .035; tc.bevel_depth = .006; tc.align_x = "CENTER"; tc.align_y = "CENTER"; tc.resolution_u = 4; to = bpy.data.objects.new("t", tc); bpy.context.collection.objects.link(to); dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(to.evaluated_get(dg)); bpy.data.objects.remove(to); to = bpy.data.objects.new("t", me); bpy.context.collection.objects.link(to); me.materials.clear(); me.materials.append(Z("sahne")); at(to, (0, -1.65, 3.42), Euler((PI / 2, 0, 0))); ps.append(to)
    # Ware im Regal: Bonbonglaeser, Schnecken, Kartons
    for i, (x, c) in enumerate(((-1.45, "zitrone"), (-.95, "blau"), (1.0, "himbeer"), (1.5, "minze"))): ps += [lathe("gl", [(0, 0), (.17, 0), (.18, .03), (.18, .32), (.13, .37), (.13, .40), (0, .40)], Z(c), 24, (x, .70, 1.655)), sphere("dk", (x, .70, 2.08), (.15, .15, .06), Z("lakritz"), 18, 10)]
    for i, x in enumerate((-1.3, -.7, .75, 1.35)): sp = [tube("ls", [(C(a) * (.03 + .026 * a), S(a) * (.03 + .026 * a), 0) for a in np.linspace(0, 5.2 * PI, 70)], .034, Z("lakritz"), 7), sphere("m", (0, 0, .01), (.06, .06, .05), Z(("rosa", "zitrone", "blau", "minze")[i]), 14, 8)]; ps += [at(o, (x, .66, 2.26 + .46), Euler((PI / 2 - .12, 0, i * 1.1))) for o in sp]
    done("kaufladen", ps, True, 0., 1.0)
    # Matte zum Draufstellen
    ps = [cookie(1.0, .10, B("waffel"), 3, 0, .01)[0], torus("r", (0, 0, .03), .93, .055, Z("himbeer"), 56, 10)]; hu = [(-.42, -.17), (.42, -.17), (.42, -.08), (.26, -.08), (.23, .30), (-.23, .30), (-.26, -.08), (-.42, -.08)]; g = obj("h", [(x, y, .092) for x, y in hu], [list(range(8))], B("kakao")); mod(g, "SOLIDIFY", thickness=.02, offset=1.); ps.append(g); ps.append(box("hb", (0, .0, .114), (.46, .07, .010), Z("rosa"), .004, 1))
    done("matte", ps, False, None, .3)

# ================================================================ Bruchstuecke und Waffelroellchen
def bruch():
    """Keks in neun Brocken (Voronoi mit schraegen, krümeligen Bruchflaechen). Jeder Brocken hat seinen Ursprung in der eigenen Mitte"""
    import bmesh
    g = join([at(p, (0, 0, -.42)) for p in cookie(1.7, .42, B("keks"), 1, 17)], "g"); bake_ao(g, dist=.8); wear(g); g.data.materials.append(B("biskuit")); mi = len(g.data.materials) - 1
    r = random.Random(12); k = [Vector((.12, -.08, 0))] + [Vector((C(a) * q, S(a) * q, 0)) for a, q in [(i * math.tau / 8 + r.uniform(-.22, .22), r.uniform(.88, 1.22)) for i in range(8)]]; ps = []
    for i, a in enumerate(k):
        me = g.data.copy(); bm = bmesh.new(); bm.from_mesh(me)
        for j, b in enumerate(k):
            if i == j: continue
            rr = random.Random(min(i, j) * 31 + max(i, j)); n = (b - a).normalized(); kipp = rr.uniform(-.38, .38) * (1 if i < j else -1); m = (a + b) / 2 - n * .004; no = (n + Vector((0, 0, kipp))).normalized()
            q = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=m + Vector((0, 0, -.2)), plane_no=no, clear_outer=True); e = [x for x in q["geom_cut"] if isinstance(x, bmesh.types.BMEdge)]
            if not e: continue
            fl = bmesh.ops.triangle_fill(bm, use_beauty=True, use_dissolve=False, edges=e)["geom"]; fl = [x for x in fl if isinstance(x, bmesh.types.BMFace)]
            if fl:
                sub = bmesh.ops.subdivide_edges(bm, edges=list({ed for x in fl for ed in x.edges if all(y in fl for y in ed.link_faces)}), cuts=2, use_grid_fill=True)["geom_inner"]
                for v in {x for x in sub if isinstance(x, bmesh.types.BMVert)}: v.co += no * noise.noise(v.co * 7) * .05
            uv = bm.loops.layers.uv.active; col = bm.loops.layers.float_color.active or bm.loops.layers.color.active
            for x in bm.faces:
                if x.normal.dot(no) > .9 and abs((x.calc_center_median() - m - Vector((0, 0, -.2))).dot(no)) < .06 and x.material_index != mi or x in fl:
                    x.material_index = mi; x.smooth = False
                    for l in x.loops: l[uv].uv = (l.vert.co.dot(no.orthogonal()) * .5, l.vert.co.z * .5)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(f"b{i}", me); bpy.context.scene.collection.objects.link(o)
        c = sum((v.co for v in me.vertices), Vector()) / max(1, len(me.vertices)); me.transform(Matrix.Translation(-c)); o.location = c; ps.append(o); print("BROCKEN", i, len(me.vertices), [round(x, 2) for x in c])
    vc = [q for q in ps]; bpy.data.objects.remove(g)
    for o in vc:
        ca = o.data.color_attributes.active_color
        if ca and ca.domain == "POINT":
            for v, d in zip(o.data.vertices, ca.data):
                if d.color[0] < .05: d.color = (.8, .1, 1, 1)
    export("keks_bruch", ps); [bpy.data.objects.remove(o) for o in ps]
    # Waffelroellchen: hier rollen die Murmelbonbons heraus und unten wieder hinein. Oeffnung nach vorn (-y), Mitte im Ursprung
    L = 3.4; w = lathe("w", [(1.20, 0), (1.27, -.05), (1.42, -.05), (1.46, .02), (1.46, L), (1.38, L + .06), (0, L + .06), (0, L - .02), (1.20, L - .02), (1.20, 0)], B("waffel"), 56)
    st = [tube("st", [(C(a + o) * 1.465, S(a + o) * 1.465, .25 + (L - .4) * a / 7.0) for a in np.linspace(0, 7.0, 120)], .055, Z("milch"), 8) for o in (0, PI)]
    gu = torus("gu", (0, 0, .02), 1.33, .17, Z("schoko"), 56, 14); fl = lathe("fl", [(1.19, L - .9), (0, L - .9)], Z("lakritz"), 40); inn = lathe("inn", [(1.19, .1), (1.185, L - .9)], B("kakao"), 48)
    for v in gu.data.vertices: a = math.atan2(v.co.y, v.co.x); v.co.z += max(0, noise.noise(Vector((C(a) * 3, S(a) * 3, 2)))) * .5 * (1 if v.co.z > .02 else 0)
    sd = seeds(34, lambda u, q: ((C(u * math.tau) * 1.40, S(u * math.tau) * 1.40, -.11 + .06 * q), (C(u * math.tau) * .4, S(u * math.tau) * .4, -1)), .05, 5)
    done("waffelrohr", [at(p, (0, 0, 0), Euler((-PI / 2, 0, 0))) for p in [w, gu, fl, inn] + st + sd], True, None, 1.6)
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
