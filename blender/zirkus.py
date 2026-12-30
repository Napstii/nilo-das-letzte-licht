"""Modelle fuer Zirkus Absurdio: Gelaende, Zelt, Buden, Fahrgeschaefte, Geraete.  blender -b --python zirkus.py -- <gruppe...>"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from suess import *
import zirkus_common as zc
CC = {"rot": (.60, .055, .045), "creme": (.86, .76, .58), "blau": (.05, .16, .42), "violett": (.24, .07, .34), "tuerkis": (.03, .38, .40), "gelb": (.90, .56, .06), "schwarz": (.025, .022, .032), "pink": (.80, .16, .34), "gruen": (.10, .36, .13), "orange": (.84, .24, .035), "weiss": (.84, .82, .78), "nacht": (.03, .045, .14)}
def K(n): return mat("c_" + n, CC[n], 0, .35)                              # Lack auf Holz und Blech
def F_(n): return mat("f_" + n, CC[n], 0, .95)                             # Zeltstoff, leuchtet von innen
def L_(n="warm"): return mat("lampe_" + n, (1, .72, .34), 0, .2, 1.5)      # Gluehlampen, werden im Spiel geschaltet
GOLD = lambda: mat("m_gold", (1., .68, .16), 1, .2)
MESS = lambda: EM("brass")
HOLZ = lambda: mat("p_wood", (.70, .46, .25), 0, .5)
def ringpts(R, z, n=48, a0=0., a1=math.tau): return [(C(a) * R, S(a) * R, z) for a in np.linspace(a0, a1, n + 1)]
def birnen(pts, r=.07, col="warm", every=1):
    """Gluehlampen an Punkten, zu einem Netz zusammengefasst (bekommt ein eigenes Objekt)"""
    return [sphere("bi", p, (r, r, r * 1.15), L_(col[i % len(col)] if isinstance(col, (list, tuple)) else col), 8, 6) for i, p in enumerate(pts) if i % every == 0]
def kanten(o, k=.5):
    """Abplatzer daempfen: grosse glatte Flaechen sollen nicht ganz abgeschabt aussehen"""
    d = o.data.color_attributes["Color"].data; a = np.empty(len(d) * 4, np.float32); d.foreach_get("color", a); a[1::4] *= k; d.foreach_set("color", a)
_wear = wear
def wear(o): _wear(o); kanten(o)
def done(name, ps, col=False, ground=None, dist=.8, rays=24, extra=()): fertig(name, ps, None, col, ground, dist, rays, extra)
def fertig(name, ps, lampen=None, col=False, ground=None, dist=.8, rays=24, extra=(), wo=None):
    """Haupt-Netz mit Verdeckung, dazu optional ein Netz 'lampen' und weitere bewegliche Teile"""
    o = join(ps, name) if isinstance(ps, list) else ps; bake_ao(o, extra, ground=ground, dist=dist, rays=rays); wear(o); out = [o]
    for q in extra: bake_ao(q, [o], dist=dist, rays=rays); wear(q); out.append(q)
    if lampen: l = join(lampen, "lampen"); out.append(l)
    o.name = name + ("-col" if col else ""); export(name, out); [bpy.data.objects.remove(q) for q in out]
def stern(R, r, z, h, m, n=5, a0=PI / 2):
    v = [(C(a0 + PI * k / n) * (R if k % 2 == 0 else r), S(a0 + PI * k / n) * (R if k % 2 == 0 else r)) for k in range(2 * n)]; o = obj("st", [(x, y, z) for x, y in v] + [(x, y, z + h) for x, y in v], [list(range(2 * n))[::-1], list(range(2 * n, 4 * n))] + [[k, (k + 1) % (2 * n), (k + 1) % (2 * n) + 2 * n, k + 2 * n] for k in range(2 * n)], m, False); return o
def schrift(t, size, m, ex=.04, bev=.012, font="Londrina"):
    fnt = bpy.data.fonts.load(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "fonts", font + ".ttf"), check_existing=True)
    tc = bpy.data.curves.new("t", "FONT"); tc.body = t; tc.font = fnt; tc.size = size; tc.extrude = ex; tc.bevel_depth = 0.; tc.align_x = "CENTER"; tc.align_y = "CENTER"; tc.resolution_u = 2; tc.bevel_resolution = 0; q = bpy.data.objects.new("t", tc); bpy.context.collection.objects.link(q)
    me = bpy.data.meshes.new_from_object(q.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(q); q = bpy.data.objects.new("t", me); bpy.context.collection.objects.link(q)
    import bmesh; b = bmesh.new(); b.from_mesh(me); weg = [v for v in b.verts if abs(v.co.x) > .5 * len(t) * size + .1 or abs(v.co.y) > .75 * size or not math.isfinite(v.co.length)]; print("SCHRIFT", t, len(weg)); bmesh.ops.delete(b, geom=weg, context="VERTS"); b.to_mesh(me); b.free()      # der Fuellalgorithmus wirft bei manchen Buchstaben einzelne Punkte weit hinaus
    me.materials.clear(); me.materials.append(m); return at(q, (0, 0, 0), Euler((PI / 2, 0, 0)))
def streif(prof, n, mats, segs=6, warp=None, a0=0., a1=math.tau, dick=.0):
    """Drehkoerper aus n Stoffbahnen in wechselnden Farben; warp(a, r, z, u) verschiebt (u = 0..1 quer zur Bahn)"""
    N = n * segs; full = abs(a1 - a0 - math.tau) < 1e-6; v, f, mi = [], [], []; m = len(prof)
    for i in range(N + (0 if full else 1)):
        a = a0 + (a1 - a0) * i / N; u = (i % segs) / segs
        for r, z in prof:
            if warp: r, z = warp(a, r, z, u)
            v.append((C(a) * r, S(a) * r, z))
    cnt = N if full else N + 1
    for i in range(N):
        j = (i + 1) % cnt
        for k in range(m - 1): f.append([i * m + k, j * m + k, j * m + k + 1, i * m + k + 1]); mi.append((i // segs) % len(mats))
    o = obj("bahn", v, f, mats[0]); [o.data.materials.append(q) for q in mats[1:]]
    for p, q in zip(o.data.polygons, mi): p.material_index = q
    if dick: mod(o, "SOLIDIFY", thickness=dick, offset=0.)
    return o

# ================================================================ Gelaende
def terrain():
    cell = .8; xs = np.arange(zc.X0, zc.X1 + .01, cell); zs = np.arange(zc.Z0, zc.Z1 + .01, cell); X, Zz = np.meshgrid(xs, zs)
    e = .05; FN = [(zc.coast, (-.92, -.15)), (zc.kanal, (.8, .1))] + [(lambda x, z, q=q, r=r, k=k: zc.ring(x, z, q, r, k), (zc.RIM, zc.FOOT)) for k, (q, r, _) in enumerate(zc.PLAT)]
    best = np.full(X.shape, .46 * cell); DX, DZ = np.zeros_like(X), np.zeros_like(X)
    for fn, vals in FN:
        F = fn(X, Zz); gx = (fn(X + e, Zz) - F) / e; gz = (fn(X, Zz + e) - F) / e; g2 = np.maximum(gx * gx + gz * gz, .05)
        for v in vals: t = (v - F) / g2; dd = np.abs(v - F) / np.sqrt(g2); k = dd < best; best = np.where(k, dd, best); DX = np.where(k, t * gx, DX); DZ = np.where(k, t * gz, DZ)
    be = zc.beach(X, Zz); ra, _ = zc.rampe(X, Zz); DX *= (be < .5) & (ra < .05); DZ *= (be < .5) & (ra < .05); X = X + DX; Zz = Zz + DZ; H = zc.height(X, Zz); keep = zc.coast(X, Zz) < 3.0; keep |= (zc.beach(X, Zz) > 0) & (zc.coast(X, Zz) < 12)
    idx = -np.ones(X.shape, int); fs = []; cel = []
    quad = keep[:-1, :-1] & keep[1:, :-1] & keep[:-1, 1:] & keep[1:, 1:]; quad &= np.maximum.reduce([H[:-1, :-1], H[1:, :-1], H[:-1, 1:], H[1:, 1:]]) > -1.5
    used = np.zeros(X.shape, bool); used[:-1, :-1] |= quad; used[1:, :-1] |= quad; used[:-1, 1:] |= quad; used[1:, 1:] |= quad; idx[used] = np.arange(used.sum()); V = np.stack([X[used], -Zz[used], H[used]], -1)
    for j, i in zip(*np.nonzero(quad)):
        a, b, c, d = idx[j, i], idx[j, i + 1], idx[j + 1, i + 1], idx[j + 1, i]; h = lambda q: V[q][2]
        fs += [[a, d, c], [a, c, b]] if abs(h(a) - h(c)) < abs(h(b) - h(d)) else [[a, d, b], [d, c, b]]; k = (int(i * cell // 32), int(j * cell // 32)); cel += [k, k]
    o = obj("gel", V, fs, mat("m_zirkus", (.2, .3, .4), 0, .9)); print("TERRAIN", len(V), len(fs))
    sa, pa, ch = zc.masks(V[:, 0], -V[:, 1]); cx, cz, cr = zc.mitten(V[:, 0], -V[:, 1]); bake_ao(o, rays=20, dist=3.5)
    ca = o.data.color_attributes["Color"]; cols = np.empty(len(V) * 4, np.float32); ca.data.foreach_get("color", cols); cols = cols.reshape(-1, 4); cols[:, 1] = sa; cols[:, 2] = pa; cols[:, 3] = 1 - ch
    nor = np.empty(len(V) * 3, np.float32); o.data.vertices.foreach_get("normal", nor); nor = nor.reshape(-1, 3); parts = {}
    for f, k in zip(fs, cel): parts.setdefault(k, []).append(f)
    bpy.data.objects.remove(o); out = []
    for k, q in parts.items():
        q = np.array(q); u, inv = np.unique(q, return_inverse=True); c = obj(f"g_{k[0]}_{k[1]}-col", V[u], inv.reshape(-1, 3).tolist(), mat("m_zirkus")); at_ = c.data.color_attributes.new("Color", "BYTE_COLOR", "POINT"); at_.data.foreach_set("color", cols[u].ravel()); c.data.color_attributes.active_color = at_
        for nm, A, B_ in (("UVMap", cx, cz), ("UV2", cr, cr * 0)):
            l = c.data.uv_layers.new(name=nm); lv = np.empty(len(c.data.loops), np.int32); c.data.loops.foreach_get("vertex_index", lv); l.data.foreach_set("uv", np.stack([A[u][lv], B_[u][lv]], -1).astype(np.float32).ravel())
        c.data.normals_split_custom_set_from_vertices([tuple(n) for n in nor[u]]); out.append(c)
    export("gelaende_zirkus", out); [bpy.data.objects.remove(c) for c in out]

# ================================================================ Das grosse Zelt
ZR, ZH, ZS = 24.0, 7.0, 22.0                                                # Radius, Traufe, Spitze
def dach(r): t = max(0., min(1., (ZR + .6 - r) / (ZR + .6 - 1.4))); return ZH + (ZS - ZH) * t ** 1.32
def zelt():
    n = 32; prof = [(r, dach(r)) for r in [ZR + .6, ZR - .4] + list(np.linspace(ZR - 2, 1.4, 16))]; sag = lambda a, r, z, u: (r, z - .42 * S(PI * u) ** 2 * min(1, r / 14) * (1 - .5 * (r > ZR)))
    d = streif(prof, n, [F_("rot"), F_("creme")], 6, sag, dick=.16)
    # Wand: gefaltete Stoffbahnen, vorn offen
    o = .30; falt = lambda a, r, z, u: (r + .16 * S(u * math.tau * 2) * (1 - .5 * z / ZH), z)
    w = streif([(ZR, -.5), (ZR + .05, 1.5), (ZR + .02, 4), (ZR + .1, ZH + .1)], 28, [F_("creme"), F_("rot")], 8, falt, -PI / 2 + o, -PI / 2 + math.tau - o, .12)
    fertig_ = [d, w]
    # Zackenborte mit goldener Kante
    v, f, mi = [], [], []; m = n * 2
    for i in range(m):
        a0 = math.tau * i / m; q = 10
        base = len(v)
        for k in range(q + 1): a = a0 + math.tau / m * k / q; R = ZR + .72; v += [(C(a) * R, S(a) * R, ZH + .08), (C(a) * (R + .03), S(a) * (R + .03), ZH - .35 - 1.0 * S(PI * k / q) ** .7)]
        for k in range(q): f.append([base + 2 * k, base + 2 * k + 1, base + 2 * k + 3, base + 2 * k + 2]); mi.append(i % 2)
    b = obj("borte", v, f, F_("violett")); b.data.materials.append(F_("gelb"))
    for p, q in zip(b.data.polygons, mi): p.material_index = q
    mod(b, "SOLIDIFY", thickness=.07, offset=0.); fertig_.append(b)
    fertig_ += [torus("tr", (0, 0, ZH + .10), ZR + .74, .13, GOLD(), 128, 8), torus("sp", (0, 0, ZS - .1), 1.45, .20, GOLD(), 40, 10), lathe("kn", [(0, ZS - .3), (1.4, ZS - .2), (1.2, ZS + .5), (.5, ZS + 1.0), (.28, ZS + 1.6), (.5, ZS + 2.0), (.42, ZS + 2.5), (0, ZS + 2.7)], GOLD(), 28), tube("fm", [(0, 0, ZS + 2.6), (0, 0, ZS + 6.2)], [.10, .05], GOLD(), 8)]
    # Rippen und Lampen
    la = []; rip = [i for i in range(0, n, 2)]
    for i in rip:
        a = math.tau * i / n; pts = [(C(a) * r, S(a) * r, dach(r) + .10) for r in np.linspace(ZR + .5, 1.6, 26)]; fertig_.append(tube("rp", pts, .055, GOLD(), 5)); la += [(C(a) * r, S(a) * r, dach(r) + .24) for r in np.linspace(ZR - .4, 2.2, 15)]
    la += [(C(a) * (ZR + .90), S(a) * (ZR + .90), ZH + .12) for a in np.linspace(0, math.tau, 96, False)]
    # Portal: zwei Saeulen, geschwungener Giebel mit Schrift
    y = -ZR - .3
    for s in (-1, 1):
        x = s * 7.6; fertig_ += [lathe("sa", [(0, -.5), (1.15, -.5), (1.15, .5), (.95, .7), (.80, 1.0), (.74, 6.6), (.95, 6.9), (1.15, 7.2), (1.15, 7.7), (0, 7.8)], K("violett"), 24, (x, y, 0))]
        hel = [(x + C(q * .5) * .80, y + S(q * .5) * .80, 1.0 + 5.6 * q / 50) for q in range(51)]; fertig_.append(tube("hx", hel, .10, GOLD(), 6)); fertig_.append(sphere("ku", (x, y, 8.45), .72, K("rot"), 24, 16)); fertig_.append(torus("kr", (x, y, 7.85), .55, .14, GOLD(), 24, 8)); la += [(x + C(q) * 1.05, y + S(q) * 1.05, 7.45) for q in np.linspace(0, math.tau, 10, False)]
    gp = [(x, 7.4 + 3.6 * math.cos(x / 8.6 * PI / 2) ** .8 + .5 * math.cos(x / 8.6 * PI * 2.)) for x in np.linspace(-8.6, 8.6, 41)]; vv = [(x, y - .35, z) for x, z in gp] + [(x, y - .35, 6.9 + .9 * math.cos(x / 8.6 * PI / 2)) for x, _ in gp]; g = obj("gi", vv, [[i, i + 41, i + 42, i + 1] for i in range(40)], K("rot")); mod(g, "SOLIDIFY", thickness=.5, offset=0.); fertig_.append(g)
    fertig_ += [tube("gk", [(x, y - .62, z) for x, z in gp], .16, GOLD(), 8), tube("gk", [(x, y - .62, 6.9 + .9 * math.cos(x / 8.6 * PI / 2)) for x, _ in gp], .13, GOLD(), 8), at(schrift("MANEGE", 2.5, GOLD(), .10, .03), (0, y - .66, 9.25))]; la += [(x, y - .74, z + .06) for x, z in gp[::2]]
    fertig("zelt", fertig_, birnen(la, .13, ("warm", "warm", "rot", "warm", "gelb")), True, 0., 3.0, 14)
    # Innen: Manegenrand, Tribuenen, Masten, Trapeze
    ps = []; la = []
    for a0, a1 in ((-PI / 2 + .30, 3 * PI / 2 - .30),):
        for i, (r0, r1, h) in enumerate(((14.4, 16.2, .9), (16.2, 18.2, 1.9), (18.2, 20.2, 2.9), (20.2, 24.1, 3.9))):
            q = streif([(r0, -.3), (r0, h - .10), (r0 - .12, h - .06), (r0 - .12, h + .02), (r1, h + .02)][::-1], 24, [K("rot"), K("blau")] if i % 2 == 0 else [K("blau"), K("rot")], 4, None, a0, a1); ps.append(q)
        for s in (a0, a1): ps.append(obj("se", [(C(s) * 14.4, S(s) * 14.4, -.3), (C(s) * 24.1, S(s) * 24.1, -.3), (C(s) * 24.1, S(s) * 24.1, 3.92), (C(s) * 20.2, S(s) * 20.2, 3.92), (C(s) * 20.2, S(s) * 20.2, 2.92), (C(s) * 18.2, S(s) * 18.2, 2.92), (C(s) * 18.2, S(s) * 18.2, 1.92), (C(s) * 16.2, S(s) * 16.2, 1.92), (C(s) * 16.2, S(s) * 16.2, .92), (C(s) * 14.4, S(s) * 14.4, .92)], [list(range(10))], K("creme"), False))
    for q in ps[-2:]: mod(q, "SOLIDIFY", thickness=.12, offset=0.)
    c0, c1 = -PI / 2 + .24, 3 * PI / 2 - .24; k = streif([(12.0, -.2), (12.0, .50), (12.1, .62), (12.75, .62), (12.85, .50), (12.85, -.2)][::-1], 32, [K("rot"), K("creme")], 4, None, c0, c1); ps.append(k); [ps.append(tube("kt", ringpts(r, .63, 96, c0, c1), .07, GOLD(), 6)) for r in (12.05, 12.8)]
    la += [(C(a) * 12.42, S(a) * 12.42, .70) for a in np.linspace(c0 + .02, c1 - .02, 60)]
    for a in (PI / 4, 3 * PI / 4, -PI / 4, -3 * PI / 4):
        x, yy = C(a) * 13.6, S(a) * 13.6; H = dach(13.6) - .3; ps += [tube("ma", [(x, yy, -.2), (x, yy, H)], .26, K("violett"), 14), tube("mb", [(x + C(q * .4) * .29, yy + S(q * .4) * .29, H * q / 60) for q in range(61)], .06, GOLD(), 5), lathe("mf", [(0, 0), (.7, 0), (.7, .4), (.4, .7), (.26, .8)], GOLD(), 18, (x, yy, -.1))]
    ps += [torus("tr", (0, 0, 13.0), 5.2, .16, MESS(), 48, 8)] + [tube("ts", [(C(a) * 5.2, S(a) * 5.2, 13), (C(a) * 2.0, S(a) * 2.0, dach(2.0) - .4)], .05, MESS(), 5) for a in np.linspace(0, math.tau, 8, False)]; la += [(C(a) * 5.2, S(a) * 5.2, 12.78) for a in np.linspace(0, math.tau, 24, False)]
    fertig("zelt_innen", ps, birnen(la, .11), True, 0., 2.0, 16)
    # Vorhang vor dem Eingang: zwei Haelften, werden im Spiel zur Seite gezogen
    for s, nm in ((-1, "vorhang_l"), (1, "vorhang_r")):
        v = []; nx, nz = 60, 14
        for i in range(nx + 1):
            for j in range(nz + 1): u = i / nx; z = 6.9 * j / nz; v.append((s * (.0 + 7.3 * u), .28 * S(u * 11 * PI) * (.5 + .5 * (1 - j / nz)) + .05 * S(u * 37), z + .02 + (.10 * S(u * 11 * PI) if j == 0 else 0)))
        q = obj("v", v, [[i * (nz + 1) + j, (i + 1) * (nz + 1) + j, (i + 1) * (nz + 1) + j + 1, i * (nz + 1) + j + 1] for i in range(nx) for j in range(nz)], F_("rot")); mod(q, "SOLIDIFY", thickness=.10, offset=0.)
        fr = [tube("fr", [(s * 7.3 * i / 60, .28 * S(i / 60 * 11 * PI), .16) for i in range(61)], .10, GOLD(), 6), tube("fs", [(s * 7.3 * i / 60, .22 * S(i / 60 * 11 * PI), .75) for i in range(61)], .05, GOLD(), 6)]; fertig(nm, [q] + fr, None, False, 0., .8, 16)
# ================================================================ Buden, Wagen, Eingang
def markise(w, tief, h0, h1, y0, cols, n=9, zipf=.34, dick=.07):
    """gestreiftes Vordach: von (y0, h0) nach vorn unten (y0 - tief, h1), unten mit runden Zipfeln"""
    ps = []
    for i in range(n):
        x0, x1 = -w / 2 + w * i / n, -w / 2 + w * (i + 1) / n; v = []; q = 7
        for j in range(q + 1): t = j / q; y, z = y0 - tief * t, h0 + (h1 - h0) * t - .14 * S(PI * t); v += [(x0, y, z), (x1, y, z)]
        g = obj("mk", v, [[2 * j, 2 * j + 1, 2 * j + 3, 2 * j + 2] for j in range(q)], F_(cols[i % len(cols)])); mod(g, "SOLIDIFY", thickness=dick, offset=0.); ps.append(g)
        e = [((x0 + x1) / 2 + (x1 - x0) / 2 * C(a), y0 - tief - .01, h1 + .03 - zipf * S(a)) for a in np.linspace(0, PI, 11)]; g = obj("za", e, [list(range(11))], F_(cols[i % len(cols)])); mod(g, "SOLIDIFY", thickness=dick, offset=0.); ps.append(g)
    ps.append(tube("mk", [(-w / 2 - .05, y0 - tief - .02, h1 + .03), (w / 2 + .05, y0 - tief - .02, h1 + .03)], .05, GOLD(), 8)); return ps
def buden():
    # Kassenhaeuschen: achteckig, Spitzdach, Fenster mit Tresen
    def acht(prof, m, r0=PI / 8): o = lathe("a", prof, m, 8); o.data.transform(Matrix.Rotation(r0, 4, "Z")); o.data.shade_flat(); return o
    ps = [acht([(0, -.3), (1.75, -.3), (1.75, .35), (1.55, .45), (0, .45)], K("violett")), acht([(1.48, .4), (1.48, 1.15)], K("rot")), acht([(1.52, 1.15), (1.62, 1.18), (1.62, 1.30), (1.48, 1.34)], GOLD()), acht([(1.36, 2.55), (1.50, 2.6), (1.58, 2.95), (1.4, 3.0)], K("rot"))]
    for i in range(8): a = i * PI / 4 + PI / 8; ps.append(tube("s", line((C(a) * 1.42, S(a) * 1.42, 1.2), (C(a) * 1.42, S(a) * 1.42, 2.7), 3), .10, K("creme"), 10))
    for i in range(8):
        a = i * PI / 4 - PI / 2
        if i in (0,): continue
        g = box("w", (0, -1.33, 1.95), (1.08, .06, 1.4), K("creme" if i % 2 else "tuerkis"), .02); g.data.transform(Matrix.Rotation(a + PI / 2, 4, "Z")); ps.append(g)
    ps += [box("tr", (0, -1.55, 1.32), (1.35, .70, .10), HOLZ(), .04, 2), streif([(1.95, 2.72), (1.98, 2.86), (1.2, 3.55), (.55, 4.45), (.12, 5.3), (0, 5.35)], 8, [F_("rot"), F_("creme")], 5, lambda a, r, z, u: (r, z - .12 * S(PI * u) * min(1, r))), sphere("ku", (0, 0, 5.5), .26, GOLD(), 18, 12), tube("fa", [(0, 0, 5.6), (0, 0, 6.7)], .03, GOLD(), 6)]
    fl = obj("fl", [(0, 0, 6.65), (.75, .12, 6.42), (0, 0, 6.15)], [[0, 1, 2]], F_("gelb")); mod(fl, "SOLIDIFY", thickness=.03); ps += [fl, box("sc", (0, -1.72, 2.92), (1.75, .12, .56), K("blau"), .06, 2), at(schrift("KASSE", .52, K("gelb"), .03), (0, -1.80, 2.92)), box("dunkel", (0, -1.0, 1.95), (1.1, .5, 1.3), K("schwarz"), 0)]
    la = birnen([(C(a) * 1.98, S(a) * 1.98, 2.70) for a in np.linspace(0, math.tau, 24, False)], .06); fertig("kasse", ps, la, True, 0., .9)
    # Eingangsbogen: zwei Tuerme aus Trommeln, dazwischen der Schriftzug
    ps, la = [], []
    for s in (-1, 1):
        x = s * 5.4; z = -.3
        for r, h, c in ((1.45, 1.7, "rot"), (1.2, 1.5, "blau"), (1.0, 1.4, "violett")):
            ps += [lathe("t", [(0, z), (r, z), (r * 1.03, z + h / 2), (r, z + h), (0, z + h)], K(c), 28, (x, 0, 0)), torus("g", (x, 0, z + .10), r * 1.02, .10, GOLD(), 32, 8), torus("g", (x, 0, z + h - .10), r * 1.02, .10, GOLD(), 32, 8)]
            for k in range(8): a0, a1 = math.tau * k / 8, math.tau * (k + 1) / 8; am = (a0 + a1) / 2; ps.append(tube("sn", [(x + C(a0) * r * 1.04, S(a0) * r * 1.04, z + h - .18), (x + C(am) * r * 1.06, S(am) * r * 1.06, z + .18), (x + C(a1) * r * 1.04, S(a1) * r * 1.04, z + h - .18)], .035, K("creme"), 5))
            z += h
        ps += [streif([(1.35, z), (1.0, z + .55), (.35, z + 1.7), (0, z + 2.1)], 10, [F_("rot"), F_("creme")], 4), sphere("k", (x, 0, z + 2.2), .26, GOLD(), 16, 10)]; bpy.context.view_layer.update(); ps[-2].data.transform(Matrix.Translation((x, 0, 0))); la += [(x + C(a) * 1.38, S(a) * 1.38, z + .02) for a in np.linspace(0, math.tau, 12, False)]
    bo = lambda x, h: h + 1.5 * C(x / 5.4 * PI / 2); n = 40; xs = np.linspace(-5.0, 5.0, n + 1); g = obj("sb", [(x, 0, bo(x, 5.9)) for x in xs] + [(x, 0, bo(x, 3.9)) for x in xs], [[i, i + n + 1, i + n + 2, i + 1] for i in range(n)], K("nacht")); mod(g, "SOLIDIFY", thickness=.30, offset=0.); ps.append(g)
    for h, r in ((5.95, .13), (3.85, .13)): ps.append(tube("r", [(x, 0, bo(x, h)) for x in xs], r, GOLD(), 8))
    for q in (-1, 1): la += [(x, q * .20, bo(x, h)) for x in xs[1::2] for h in (5.7, 4.1)]
    for wort, zz, sz in (("ZIRKUS", .42, .78), ("ABSURDIO", -.38, 1.02)):
        W = len(wort) * sz * .60
        for q in (-1, 1):
            for i, ch in enumerate(wort): xx = -W / 2 + (i + .5) * W / len(wort); o = schrift(ch, sz, K("gelb"), .05, .02); w = -math.atan(1.5 * S(xx / 5.4 * PI / 2) * PI / 2 / 5.4); o.data.transform(Matrix.Translation((xx * -q if q > 0 else xx, q * .20, bo(xx, 4.9) + zz)) @ Matrix.Rotation(PI if q > 0 else 0, 4, "Z") @ Matrix.Rotation(-w, 4, "Y")); ps.append(o)
    # Clownsgesicht obendrauf
    c = Vector((0, 0, 8.55)); ps += [sphere("cg", c, (1.15, .55, 1.1), K("creme"), 36, 24), sphere("cn", c + Vector((0, -.62, -.05)), .27, K("rot"), 20, 14)] + [sphere("ca", c + Vector((s * .42, -.50, .30)), (.17, .08, .24), K("schwarz"), 18, 12) for s in (-1, 1)] + [sphere("ch", c + Vector((s * 1.15, .05, .35 + .1 * k)), (.55 - .1 * k, .45, .5), K("orange"), 18, 12) for s in (-1, 1) for k in (0, 1)] + [tube("cm", [(c.x + .7 * S(t), c.y - .56 * math.sqrt(max(.1, 1 - (.7 * S(t) / 1.15) ** 2)), c.z - .30 - .34 * C(t)) for t in np.linspace(-1.2, 1.2, 16)], .085, K("rot"), 8), lathe("cz", [(.75, 9.35), (.78, 9.42), (.50, 9.48), (.46, 10.3), (0, 10.34)], K("schwarz"), 28), lathe("cb", [(.51, 9.50), (.52, 9.72), (.49, 9.73)], K("gelb"), 28)]
    fertig("eingang", ps, birnen(la, .085, ("warm", "rot", "warm", "gelb")), True, 0., 1.2)
    # Zwei Jahrmarktbuden: Dosenwerfen und Popcorn
    for i, (c1, c2, wort) in enumerate((("rot", "gelb", "DOSEN"), ("tuerkis", "pink", "POPCORN"))):
        W = 4.6; ps = [box("rw", (0, 1.7, 1.55), (W, .14, 3.4), K(c1), .04), box("bo", (0, .4, .02), (W + .2, 2.9, .16), HOLZ(), .04)] + [box("sw", (s * (W / 2 - .06), .6, 1.55), (.14, 2.3, 3.4), K(c1), .04) for s in (-1, 1)] + [box("th", (0, -.72, .5), (W, .16, 1.0), K(c2), .04), box("pl", (0, -.80, 1.05), (W + .3, .62, .12), HOLZ(), .04, 2)]
        ps += [box("rt", (-W / 2 + .55 + j * .87, -.82, .5), (.62, .06, .68), K("creme" if j % 2 else c1), .03) for j in range(5)] + [tube("pf", [(s * W / 2, -.95, -.1), (s * W / 2, -.95, 3.2)], .09, GOLD(), 8) for s in (-1, 1)] + markise(W + .7, 2.9, 4.0, 3.05, 1.75, (c1, "creme"), 9)
        ps += [box("sc", (0, -1.0, 3.95), (W * .84, .16, .86), K("nacht"), .10, 3), at(schrift(wort, .82, K("gelb"), .04, .015), (0, -1.10, 3.95)), box("st", (0, -.4, 3.75), (W * .6, 1.2, .08), K(c1), .02)]
        if i == 0: ps += [box("re", (0, .62, 1.12), (W - .5, .92, .10), HOLZ(), .02, 2), box("rv", (0, .18, 1.03), (W - .5, .05, .22), K(c2), .02)] + [tube("rb", [(s * (W / 2 - .5), .62, .1), (s * (W / 2 - .5), .62, 1.08)], .08, GOLD(), 10) for s in (-1, 1)]
        else:
            r = random.Random(4); ps += [box("kst", (.9, .75, 1.55), (1.5, .9, 1.6), GOLD(), .05), box("gl", (.9, .27, 1.65), (1.2, .06, 1.1), mat("s_fenster", (1, .72, .3), 0, .3, .8), .03)] + [sphere("p", (.9 + r.uniform(-.55, .55), .24, 1.2 + r.random() ** 2 * .7), r.uniform(.07, .12), K("creme"), 7, 5) for _ in range(60)] + [streif([(.13, 1.12), (.20, 1.55)], 8, [K("rot"), K("creme")], 2) for _ in range(3)]
            for q, x in zip(ps[-3:], (-1.6, -1.1, -.6)): q.data.transform(Matrix.Translation((x, -.75, 0))); ps += [sphere("p", (x + r.uniform(-.15, .15), -.75 + r.uniform(-.15, .15), 1.58 + r.random() * .12), .075, K("creme"), 7, 5) for _ in range(14)]
        la = [(x, -1.10, 3.95 + s * .46) for s in (-1, 1) for x in np.linspace(-W * .40, W * .40, 13)] + [(s * W * .425, -1.10, z) for s in (-1, 1) for z in (3.7, 3.95, 4.2)]; fertig(f"bude{i}", ps, birnen(la, .06), True, 0., .9)
    # Zirkuswagen mit rundem Dach
    for i, (c1, c2, L) in enumerate((("rot", "gelb", 5.6), ("blau", "creme", 6.6), ("violett", "tuerkis", 4.8))):
        W = 2.5; ps = [box("ka", (0, 0, 1.95), (L, W, 2.1), K(c1), .08, 2), box("bo", (0, 0, .84), (L + .5, W + .3, .16), HOLZ(), .04)] + [box("li", (0, s * (W / 2 + .03), z), (L + .06, .06, .13), GOLD(), .02) for s in (-1, 1) for z in (1.02, 2.9)]
        n = 14; v = []
        for x in (-L / 2 - .35, L / 2 + .35):
            for q in range(n + 1): t = q / n * 2 - 1; v.append((x, t * (W / 2 + .30), 3.0 + .72 * math.cos(t * PI / 2) ** .7))
        g = obj("da", v, [[q, q + 1, q + n + 2, q + n + 1] for q in range(n)] + [list(range(n + 1)), list(range(n + 1, 2 * n + 2))[::-1]], K(c2)); mod(g, "SOLIDIFY", thickness=.10); ps.append(g)
        for q in range(7): x = -L / 2 + L * (q + .5) / 7; ps += [tube("dr", [(x, (t * 2 - 1) * (W / 2 + .30), 3.06 + .72 * math.cos((t * 2 - 1) * PI / 2) ** .7) for t in np.linspace(0.01, .99, 12)], .04, GOLD(), 5)]
        for s in (-1, 1):
            for x in (-L * .27, L * .27):
                ps += [box("fr", (x, s * (W / 2 + .02), 2.1), (1.05, .10, 1.0), GOLD(), .04), box("fe", (x, s * (W / 2 + .05), 2.1), (.82, .08, .78), mat("s_fenster"), .03), box("k1", (x, s * (W / 2 + .10), 2.1), (.06, .05, .8), GOLD(), 0), box("ld", (x - .78, s * (W / 2 + .06), 2.1), (.44, .06, 1.0), K(c2), .03), box("ld", (x + .78, s * (W / 2 + .06), 2.1), (.44, .06, 1.0), K(c2), .03)]
            for x in (-L * .32, L * .32):
                ps += [torus("ra", (x, s * (W / 2 + .12), .55), .50, .085, K("gelb"), 32, 8, Euler((PI / 2, 0, 0))), sphere("na", (x, s * (W / 2 + .16), .55), (.15, .10, .15), GOLD(), 14, 10)] + [tube("sp", [(x, s * (W / 2 + .12), .55), (x + C(a) * .5, s * (W / 2 + .12), .55 + S(a) * .5)], .035, K("rot"), 6) for a in np.linspace(0, math.tau, 10, False)]
        ps += [box("tu", (L / 2 + .03, 0, 1.85), (.08, .95, 1.8), K(c2), .04), sphere("tg", (L / 2 + .12, -.32, 1.85), .06, GOLD(), 10, 8)] + [box("tp", (L / 2 + .45 + .32 * q, 0, .66 - .24 * q), (.36, 1.1, .10), HOLZ(), .02) for q in range(3)] + [tube("de", [(-L / 2 - .2, 0, .7), (-L / 2 - 1.7, 0, .28)], .07, EM("iron"), 8)]
        fertig(f"wagen{i}", ps, birnen([(-L / 2 + L * q / 12, s * (W / 2 + .36), 2.97) for q in range(13) for s in (-1, 1)], .06), True, 0., .9)
    # Kostuemwagen: Laden mit Klappe, Kleiderstange und Nadelkissen
    L = 5.2; ps = [box("ka", (0, .9, 1.75), (L, 1.7, 2.5), K("tuerkis"), .08, 2), box("oe", (0, .02, 1.95), (3.5, .20, 1.55), K("schwarz"), .03), box("th", (0, -.22, 1.05), (4.0, .75, .13), HOLZ(), .04, 2), box("un", (0, .0, .50), (3.9, .2, .95), K("pink"), .04), box("bo", (0, .5, .02), (L + .3, 2.9, .10), HOLZ(), .03)] + markise(4.4, 1.7, 3.3, 2.75, .10, ("pink", "creme", "gelb", "creme"), 11, .26)
    ps += [box("hr", (0, .02, z), (3.7, .24, .14), GOLD(), .03) for z in (1.16, 2.76)] + [box("vr", (s * 1.80, .02, 1.95), (.14, .24, 1.7), GOLD(), .03) for s in (-1, 1)] + [box("sc", (0, -.15, 3.72), (3.4, .14, .82), K("nacht"), .10, 3), at(schrift("KOSTÜME", .74, K("gelb"), .04, .015), (0, -.24, 3.72)), box("sst", (0, .3, 3.3), (2.4, .5, .2), K("tuerkis"), .03)]
    ps += [tube("ks", [(-1.7, .30, 2.55), (1.7, .30, 2.55)], .03, MESS(), 8)]
    for q, c in enumerate(("rot", "gelb", "violett", "gruen", "blau")): x = -1.3 + q * .30; ps.append(at(obj("kl", [(-.05, 0, 0), (.05, 0, 0), (.17, .02, -.18), (.13, 0, -.55), (.20, 0, -.95), (-.20, 0, -.95), (-.13, 0, -.55), (-.17, .02, -.18)], [list(range(8))], F_(c)), (x, .30, 2.50), Euler((0, 0, 1.2)))); mod(ps[-1], "SOLIDIFY", thickness=.09, offset=0.)
    for s in (-1, 1):
        ps += [torus("ra", (s * 1.7, -.08, .42), .40, .07, K("gelb"), 28, 8, Euler((PI / 2, 0, 0)))] + [tube("sp", [(s * 1.7, -.08, .42), (s * 1.7 + C(a) * .4, -.08, .42 + S(a) * .4)], .03, K("rot"), 6) for a in np.linspace(0, math.tau, 8, False)]
    ps += [sphere("nk", (1.45, -.30, 1.24), (.20, .20, .15), F_("rot"), 18, 12)] + [tube("nd", [(1.45 + C(a) * .08, -.30 + S(a) * .08, 1.34), (1.45 + C(a) * .16, -.30 + S(a) * .16, 1.52)], .008, EM("tin"), 5) for a in (0, 1.3, 2.7, 4.4)] + [sphere("nc", (1.45 + C(a) * .16, -.30 + S(a) * .16, 1.53), .022, K(c), 8, 6) for a, c in ((0, "gelb"), (1.3, "blau"), (2.7, "weiss"), (4.4, "gruen"))]
    fertig("kostuemwagen", ps, birnen([(x, -.24, 3.72 + s * .44) for s in (-1, 1) for x in np.linspace(-1.6, 1.6, 12)], .055), True, 0., .9)

# ================================================================ Fahrgeschaefte
def fahrt():
    # Karussell: alles auf einer Drehscheibe, darueber ein Zeltdach. Dazu ein Pferd
    ps = [lathe("sb", [(0, 0), (5.5, 0), (5.6, .08), (5.6, .40), (5.45, .5), (0, .5)], K("violett"), 64), torus("rg", (0, 0, .46), 5.52, .07, GOLD(), 72, 8), lathe("ms", [(1.25, .5), (1.25, .9), (1.05, 1.0), (1.0, 4.4), (1.3, 4.6), (1.3, 5.0)], K("creme"), 12), streif([(6.0, 4.72), (6.02, 4.9), (4.6, 5.5), (2.4, 6.5), (.8, 7.6), (.25, 8.3), (0, 8.35)], 16, [F_("rot"), F_("gelb")], 6, lambda a, r, z, u: (r, z - .16 * S(PI * u) * min(1, r / 4)), dick=.08), lathe("de", [(1.2, 4.9), (5.9, 4.78)], K("nacht"), 48), sphere("sp", (0, 0, 8.5), .30, GOLD(), 18, 12)]
    ps[2].data.shade_flat(); la = [(C(a) * 6.08, S(a) * 6.08, 4.82) for a in np.linspace(0, math.tau, 40, False)]
    for i in range(12): a = math.tau * (i + .5) / 12; ps += [at(box("sg", (0, 0, 0), (.44, .03, 2.6), mat("t_tin", (.55, .54, .52), 1, .38), .01), (C(a) * 1.04, S(a) * 1.04, 2.7), Euler((0, 0, a + PI / 2)))]
    v, f, mi = [], [], []
    for i in range(32):
        a0 = math.tau * i / 32; base = len(v)
        for k in range(9): a = a0 + math.tau / 32 * k / 8; v += [(C(a) * 6.05, S(a) * 6.05, 4.85), (C(a) * 6.06, S(a) * 6.06, 4.45 - .42 * S(PI * k / 8) ** .7)]
        for k in range(8): f.append([base + 2 * k, base + 2 * k + 1, base + 2 * k + 3, base + 2 * k + 2]); mi.append(i % 2)
    b = obj("bo", v, f, F_("violett")); b.data.materials.append(F_("creme")); [setattr(p, "material_index", q) for p, q in zip(b.data.polygons, mi)]; mod(b, "SOLIDIFY", thickness=.05, offset=0.); ps.append(b)
    for i in range(6): a = math.tau * i / 6; ps.append(tube("st", [(C(a) * 3.8, S(a) * 3.8, .4), (C(a) * 3.8, S(a) * 3.8, 5.1)], .055, GOLD(), 8))
    fertig("karussell", ps, birnen(la, .085, ("warm", "rot")), False, None, 1.0)
    W = K("weiss"); P = [sphere("ko", (0, 0, 0), (.30, .62, .33), W, 28, 18), tube("ha", [(0, -.38, .10), (0, -.62, .42), (0, -.70, .74)], [.27, .20, .15], W, 14), sphere("kf", (0, -.86, .80), (.13, .27, .15), W, 20, 14, Euler((.45, 0, 0)))] + [lathe("oh", [(0, 0), (.05, 0), (0, .15)], W, 8, (s * .08, -.72, .92)) for s in (-1, 1)]
    P += [tube("be", [(s * .17, y, -.12), (s * .19, y + d * .25, -.48), (s * .17, y + d * .05 - .12, -.78)], [.12, .075, .055], W, 10) for s in (-1, 1) for y, d in ((-.40, -1), (.42, 1))] + [sphere("hu", (s * .17, y + d * .05 - .14, -.82), (.08, .10, .06), GOLD(), 12, 8) for s in (-1, 1) for y, d in ((-.40, -1), (.42, 1))]
    P += [tube("ma", [(0, -.74 + .03 * q, .98 - .125 * q) for q in range(6)], [.05, .10, .11, .11, .09, .04], K("gelb"), 8), tube("sw", [(0, .58, .12), (0, .82, .20), (0, .95, -.10), (0, .92, -.45)], [.06, .11, .10, .02], K("gelb"), 10), sphere("sa", (0, .02, .22), (.27, .30, .15), K("rot"), 20, 12), torus("sg", (0, .02, .02), .325, .035, K("blau"), 28, 8, Euler((PI / 2, 0, 0)))] + [sphere("au", (s * .10, -.92, .88), (.02, .035, .035), K("schwarz"), 10, 8) for s in (-1, 1)] + [tube("zu", [(s * .13, -1.0, .72), (s * .16, -.80, .72), (s * .22, -.45, .45)], .018, K("rot"), 6) for s in (-1, 1)]
    fertig("pferd", P, None, False, None, .4)
    # Riesenrad: Gestell, Kranz, Gondel. Die Achse zeigt nach vorn (y)
    R = 12.0; H = 15.2; ps = []
    for y in (-1.9, 1.9): ps += [tube("be", [(s * 6.2, y * 1.25, -.4), (0, y, H)], .28, K("rot"), 12) for s in (-1, 1)] + [tube("qu", [(-3.6, y * 1.16, 5.8), (3.6, y * 1.16, 5.8)], .14, K("creme"), 8), sphere("na", (0, y, H), (.95, .32, .95), GOLD(), 28, 16)]
    ps += [tube("ax", [(0, -2.1, H), (0, 2.1, H)], .30, EM("iron"), 14)] + [box("fu", (s * 6.2, y * 2.37, -.1), (1.5, 1.3, .8), K("violett"), .08, 2) for s in (-1, 1) for y in (-1, 1)]; fertig("radgestell", ps, None, True, 0., 1.)
    ps, la = [], []
    for y in (-1.55, 1.55):
        ps += [torus("kr", (0, y, 0), R, .16, K("gelb"), 96, 8, Euler((PI / 2, 0, 0))), torus("kr", (0, y, 0), R * .55, .10, K("tuerkis"), 64, 6, Euler((PI / 2, 0, 0)))]
        for i in range(8): a = math.tau * i / 8; ps.append(tube("sp", [(0, y * .9, 0), (C(a) * R, y, S(a) * R)], .11, K("creme"), 8)); la += [(C(a) * R * t, y * 1.12, S(a) * R * t) for t in np.linspace(.12, .94, 9)]
        la += [(C(a) * R, y * 1.13, S(a) * R) for a in np.linspace(0, math.tau, 64, False)]
    ps += [tube("qr", [(C(a) * R, -1.55, S(a) * R), (C(a) * R, 1.55, S(a) * R)], .09, EM("iron"), 8) for a in np.linspace(0, math.tau, 8, False)]; fertig("radkranz", ps, birnen(la, .12, ("warm", "gelb", "rot", "blau")), False, None, 1.)
    ps = [lathe("bo", [(0, -.34), (.8, -.34), (1.28, -.12), (1.42, .0), (1.42, .10), (1.30, .12), (1.28, .0), (0, 0)], K("rot"), 36), torus("ra", (0, 0, .10), 1.40, .07, GOLD(), 40, 8)] + [tube("bg", [(C(a) * 1.36, 0, .1 + S(a) * 2.5) for a in np.linspace(0, PI, 22)], .055, GOLD(), 8)] + [streif([(1.35, 2.35), (.8, 2.85), (.2, 3.15), (0, 3.2)], 10, [F_("creme"), F_("blau")], 4, dick=.05)] + [stern(.75, .32, .001, .012, K("gelb"))]; fertig("gondel", ps, None, False, None, .8)
    # Schiffschaukel: Gestell und Boot (Drehpunkt im Ursprung des Boots)
    H = 7.2; ps = [tube("be", [(s * 3.2, y, -.3), (0, y, H)], .17, K("blau"), 10) for s in (-1, 1) for y in (-1.7, 1.7)] + [tube("ax", [(0, -1.95, H), (0, 1.95, H)], .16, GOLD(), 12)] + [sphere("k", (0, y, H), .30, GOLD(), 16, 10) for y in (-1.95, 1.95)]; fertig("schaukelgestell", ps, None, True, 0., .8)
    v, f = [], []; nx, ny = 26, 10
    for i in range(nx + 1):
        t = i / nx * 2 - 1; b_ = 1.05 * (1 - abs(t) ** 2.6) + .10; up = .95 * abs(t) ** 2.2
        for j in range(ny + 1): u = j / ny * 2 - 1; v.append((t * 2.7, u * b_, -5.9 + up + .62 * abs(u) ** 2.4 - .62))
    g = obj("sc", v, [[i * (ny + 1) + j, (i + 1) * (ny + 1) + j, (i + 1) * (ny + 1) + j + 1, i * (ny + 1) + j + 1] for i in range(nx) for j in range(ny)], K("rot")); mod(g, "SOLIDIFY", thickness=.12, offset=0.)
    ps = [g, box("dk", (0, 0, -5.98), (3.6, 1.9, .12), HOLZ(), .03)] + [tube("rl", [(t * 2.7, u * (1.05 * (1 - abs(t) ** 2.6) + .10), -5.9 + .95 * abs(t) ** 2.2) for t in np.linspace(-1, 1, 24)], .06, GOLD(), 6) for u in (-1, 1)] + [tube("st", [(s * 1.7, y * .82, -5.75), (0, y * .95, 0)], .05, GOLD(), 8) for s in (-1, 1) for y in (-1, 1)]
    ps += [tube("dr", [(2.6, 0, -5.2), (3.0, 0, -4.6), (2.95, 0, -4.1), (3.3, 0, -3.9)], [.22, .17, .15, .10], K("gelb"), 12), sphere("dk", (3.15, 0, -3.95), (.34, .20, .20), K("gelb"), 18, 12), tube("ds", [(-2.6, 0, -5.2), (-3.1, 0, -4.5), (-2.9, 0, -4.0)], [.18, .10, .03], K("gelb"), 10)]; fertig("schaukelboot", ps, None, False, None, .8)
    # Hau den Lukas
    H = 9.0; ps = [box("br", (0, .10, H / 2), (1.1, .22, H), K("creme"), .05), box("rl", (-.62, .06, H / 2), (.16, .34, H + .2), K("rot"), .04), box("rr", (.62, .06, H / 2), (.16, .34, H + .2), K("rot"), .04), box("fu", (0, .3, .2), (2.2, 1.6, .5), K("violett"), .08, 2), torus("gl", (0, -.05, H + .55), .62, .10, GOLD(), 36, 10, Euler((PI / 2, 0, 0))), lathe("gk", [(0, 0), (.42, 0), (.46, .06), (.36, .30), (.16, .48), (0, .52)], GOLD(), 28, (0, 0, H + .30))] + [box("sk", (0, -.02, .9 + i * 1.0), (.8 if i % 2 == 0 else .5, .04, .07), K("schwarz"), 0) for i in range(8)]
    for i, c in enumerate(("blau", "tuerkis", "gruen", "gelb", "orange", "rot")): ps.append(box("fa", (0, -.015, 1.4 + i * 1.3), (1.02, .02, 1.26), K(c), 0))
    ps += [box("nut", (0, -.03, H / 2 + .2), (.16, .03, H - .8), K("schwarz"), 0)]; fertig("lukas", ps, birnen([(s * .62, -.16, z) for s in (-1, 1) for z in np.linspace(.8, H, 14)] + [(C(a) * .62, -.18, H + .55 + S(a) * .62) for a in np.linspace(0, PI, 7)], .07, ("warm", "rot")), True, 0., .9); fertig("lukaspuck", [box("p", (0, -.12, 0), (.70, .16, .26), K("rot"), .06, 3), torus("t", (0, -.20, 0), .10, .03, GOLD(), 18, 6, Euler((PI / 2, 0, 0)))], None, False, None, .3)

# ================================================================ Podeste, Trommeln, Ringe
def podest(R, h, c1, c2, r1=None, sterne=True, z0=0.):
    r1 = r1 or R * .86; ps = [lathe("p", [(0, z0), (R, z0), (R * 1.02, z0 + .05), (R * 1.0, z0 + .12), (r1 * 1.0, h - .14), (r1 * 1.04, h - .10), (r1 * 1.05, h - .03), (r1 * 1.0, h), (0, h)], K(c1), 40), torus("g0", (0, 0, z0 + .10), R * 1.0, .055, GOLD(), 48, 8), torus("g1", (0, 0, h - .07), r1 * 1.04, .06, GOLD(), 48, 8), lathe("d", [(0, h + .012), (r1 * .84, h + .012), (r1 * .85, h - .01)], K(c2), 40)]
    if sterne:
        n = max(5, int(R * 4)); H = h - z0
        for i in range(n):
            a = math.tau * i / n; rm = (R + r1) / 2 + .015; o = stern(min(.30 * H, .30), min(.12 * H, .12), -.02, .05, K("gelb")); tilt = math.atan2(R - r1, H); o.data.transform(Matrix.Translation((C(a) * rm, S(a) * rm, z0 + H * .48)) @ Matrix.Rotation(a, 4, "Z") @ Matrix.Rotation(PI / 2 - tilt, 4, "Y") @ Matrix.Rotation(PI / 2, 4, "Z")); ps.append(o)
    return ps
def geraete():
    done("podest0", podest(1.25, 1.0, "rot", "creme"), True, 0.); done("podest1", podest(1.6, 1.6, "blau", "gelb"), True, 0.); done("podest2", podest(2.3, 1.2, "violett", "creme"), True, 0.); done("podest3", podest(1.4, 2.6, "tuerkis", "creme"), True, 0.)
    done("scheibe", [at(q, (0, 0, -.46)) for q in podest(1.55, .46, "rot", "creme", 1.50, False)] + [stern(1.05, .45, .014, .014, K("gelb"))], True); done("scheibe_blau", [at(q, (0, 0, -.46)) for q in podest(1.55, .46, "blau", "creme", 1.50, False)] + [stern(1.05, .45, .014, .014, K("rot"))], True)
    done("balken", [box("b", (0, 0, -.14), (6.0, 1.0, .28), HOLZ(), .05, 2)] + [box("e", (s * 2.8, 0, -.14), (.22, 1.08, .34), GOLD(), .03) for s in (-1, 1)] + [box("s", (x, 0, .004), (.5, 1.0, .016), K("rot"), 0) for x in (-1.6, 0, 1.6)], True)
    # Trommel zum Huepfen: Fell schwingt (cap), Kessel fest (stem)
    for i, (c, fe) in enumerate((("rot", "creme"), ("blau", "creme"), ("gelb", "creme"), ("gruen", "creme"))):
        st_ = [lathe("k", [(0, 0), (1.12, 0), (1.18, .08), (1.18, .78), (1.12, .84), (0, .84)], K(c), 40), torus("r0", (0, 0, .07), 1.18, .065, GOLD(), 44, 8), torus("r1", (0, 0, .82), 1.18, .075, GOLD(), 44, 8)]
        for q in range(10): a0, a1 = math.tau * q / 10, math.tau * (q + 1) / 10; am = (a0 + a1) / 2; st_.append(tube("sn", [(C(a0) * 1.21, S(a0) * 1.21, .78), (C(am) * 1.21, S(am) * 1.21, .12), (C(a1) * 1.21, S(a1) * 1.21, .78)], .026, K("weiss"), 5))
        cp = [lathe("f", [(0, .90), (.95, .90), (1.10, .87), (1.15, .82)], mat("t_paper", (.9, .85, .7), 0, .9), 40), stern(.62, .27, .902, .010, K(c))]
        a, b = join(st_, "stem"), join(cp, "cap"); bake_ao(a, [b], ground=0.); wear(a); bake_ao(b); wear(b); export(f"trommel{i}", [a, b]); [bpy.data.objects.remove(x) for x in (a, b)]
    # Griffring: goldener Ring mit Stern, haengt am Ballon oder am Galgen. Ring in der Mitte des Ursprungs
    ring_ = lambda: [torus("r", (0, 0, 0), .46, .075, GOLD(), 40, 12, Euler((PI / 2, 0, 0)))] + [torus("rr", (0, 0, 0), .46, .085, K("rot"), 40, 12, Euler((PI / 2, 0, 0)))] and [torus("r", (0, 0, 0), .46, .080, GOLD(), 40, 12, Euler((PI / 2, 0, 0)))] + [tube("rb", [(C(a) * .46, 0, S(a) * .46) for a in np.linspace(a0, a0 + .55, 7)], .092, K("rot"), 10) for a0 in np.linspace(0, math.tau, 6, False)]
    for i, c in enumerate(("rot", "gelb", "blau", "pink")):
        B0 = mat("p_" + c, CC[c], 0, .1); o = lathe("ba", [(0, 1.70), (.10, 1.72), (.14, 1.80), (.34, 2.05), (.70, 2.60), (.86, 3.15), (.80, 3.65), (.52, 4.02), (.22, 4.14), (0, 4.16)], B0, 32); ps = ring_() + [o, lathe("kn", [(0, 1.58), (.12, 1.60), (.06, 1.70), (0, 1.72)], B0, 12), tube("fa", [(0, 0, .52), (.02, 0, 1.0), (0, 0, 1.62)], .018, mat("t_thread", (.9, .84, .7), 0, .9), 6), torus("oe", (0, 0, .54), .07, .02, GOLD(), 16, 6, Euler((PI / 2, 0, 0)))]
        done(f"ballonring{i}", ps, False, None, .4)
    done("galgenring", ring_() + [torus("oe", (0, 0, .54), .07, .02, GOLD(), 16, 6, Euler((PI / 2, 0, 0))), tube("se", [(0, 0, .56), (0, 0, 1.3)], .03, EM("iron"), 8), tube("ar", [(0, 0, 1.3), (0, .1, 1.55), (0, .5, 1.7), (0, 1.5, 1.7)], .09, K("violett"), 10), tube("ma", [(0, 1.5, -5.0), (0, 1.5, 1.7)], .13, K("violett"), 12), sphere("k", (0, 1.5, 1.85), .24, GOLD(), 16, 10), tube("sp", [(C(q * .45) * .155, 1.5 + S(q * .45) * .155, -4.9 + 6.5 * q / 80) for q in range(81)], .035, K("gelb"), 5)], False, None, .5)
    # Reifen zum Durchspringen, gleiche Masse wie das Donut-Tor
    R = 2.35; fl = []; r = random.Random(3)
    for i in range(22): a = math.tau * i / 22; h = r.uniform(.42, .70); f = lathe("fl", [(0, 0), (.13, .05), (.16, .16), (.10, h * .6), (.03, h * .9), (0, h)], mat("s_flamme", (1, .6, .2), 0, .5, 3), 8); fl.append(at(f, (C(a) * R, 0, 2.6 + S(a) * R), Euler((0, PI / 2 - a, 0))))
    p = [torus("r", (0, 0, 2.6), R, .11, EM("iron"), 56, 10, Euler((PI / 2, 0, 0))), torus("r2", (0, 0, 2.6), R - .13, .05, GOLD(), 56, 8, Euler((PI / 2, 0, 0)))]; fertig("feuerreifen", p, None, False, None, .4, 16, (join(fl, "flammen"),))
    # Seilmast mit Plattform, Sandsack am Tau
    done("seilmast", [tube("m", [(0, 0, -.4), (0, 0, 5.0)], .24, K("rot"), 16), tube("sp", [(C(q * .45) * .26, S(q * .45) * .26, 4.9 * q / 60) for q in range(61)], .05, K("creme"), 5), lathe("p", [(0, 4.72), (.4, 4.72), (1.25, 4.86), (1.30, 4.92), (1.30, 5.0), (0, 5.0)], K("violett"), 32), torus("g", (0, 0, 4.94), 1.30, .05, GOLD(), 40, 8), stern(.8, .35, 5.0, .012, K("gelb")), lathe("fu", [(0, -.3), (.9, -.3), (.9, .15), (.5, .35), (.26, .4)], GOLD(), 24)], True, 0.)
    sack = sphere("s", (0, 0, 0), (.58, .58, .78), F_("creme"), 28, 20); [setattr(v.co, "z", v.co.z * (1 if v.co.z < 0 else 1 + .25 * math.exp(-((v.co.x ** 2 + v.co.y ** 2) / .05)))) for v in sack.data.vertices]; displace(sack, .04, 2.5, 3); done("sandsack", [sack, torus("b", (0, 0, .72), .16, .06, EM("cloth"), 20, 8), stern(.34, .15, 0, .02, K("rot")) if False else tube("fl", [(-.2, -.57, -.1), (.2, -.57, .12)], .03, K("rot"), 6), tube("fl", [(-.2, -.57, .12), (.2, -.57, -.1)], .03, K("rot"), 6)], False, None, .4)
    # Ziehkiste auf Rollen mit Ring, Druckplatte, Zugquaste, Hebel
    ps = [box("k", (0, 0, .92), (1.7, 1.7, 1.5), HOLZ(), .05, 2)] + [box("l", (s * .80, q * .80, .92), (.22, .22, 1.56), K("rot"), .04) for s in (-1, 1) for q in (-1, 1)] + [box("l", (0, q * .84, z), (1.5, .12, .20), K("rot"), .03) for q in (-1, 1) for z in (.26, 1.58)] + [box("l", (q * .84, 0, z), (.12, 1.5, .20), K("rot"), .03) for q in (-1, 1) for z in (.26, 1.58)]
    for q in range(4): m = Matrix.Rotation(q * PI / 2, 4, "Z"); o = [stern(.42, .18, 0, .03, K("gelb"))]; o[0].data.transform(m @ Matrix.Translation((0, -.86, .95)) @ Matrix.Rotation(PI / 2, 4, "X")); ps += o
    ps += [sphere("ro", (s * .62, q * .62, .10), (.13, .13, .13), EM("iron"), 14, 10) for s in (-1, 1) for q in (-1, 1)]; done("ziehkiste", ps, False, 0.)
    a, b = lathe("base", [(0, 0), (1.45, 0), (1.5, .05), (1.45, .12), (1.25, .12), (1.22, .05), (0, .05)], K("nacht"), 44), join([lathe("sw", [(0, .04), (1.18, .04), (1.18, .22), (1.10, .26), (0, .26)], K("gelb"), 44), stern(.8, .35, .262, .012, K("rot"))], "sw"); bake_ao(a, [b], ground=0.); wear(a); bake_ao(b); wear(b); export("druckplatte", [a, b]); [bpy.data.objects.remove(x) for x in (a, b)]
    done("quaste", [sphere("kn", (0, 0, .42), .15, GOLD(), 16, 10), lathe("ko", [(0, .32), (.17, .30), (.20, .20), (.16, .14), (.17, .10)], K("rot"), 20), lathe("fr", [(.15, .12), (.20, -.05), (.24, -.42), (.20, -.46), (0, -.44)], F_("gelb"), 24), torus("rg", (0, 0, .68), .15, .035, GOLD(), 20, 8, Euler((PI / 2, 0, 0)))], False, None, .3)
    # Spiegel auf Drehfuss, Scheinwerfer, Discokugel
    sp = [box("sr", (0, 0, 1.75), (2.0, .16, 2.3), GOLD(), .07, 3), box("sg", (0, -.075, 1.75), (1.72, .05, 2.02), mat("c_spiegel", (.9, .9, .92), 1, .05), .02), box("rk", (0, .09, 1.75), (1.72, .05, 2.02), K("violett"), .02), stern(.55, .24, 0, .03, K("gelb")), sphere("k", (0, 0, 3.05), .20, K("rot"), 16, 10), tube("ga", [(0, 0, .3), (0, 0, .7)], .12, GOLD(), 12)]; sp[3].data.transform(Matrix.Translation((0, .13, 1.75)) @ Matrix.Rotation(-PI / 2, 4, "X")); sp[3].data.transform(Matrix.Translation((0, 0, 0)))
    a = join([at(q, (0, 0, -.45)) for q in podest(1.15, .45, "rot", "creme", 1.05, False)], "fuss"); [setattr(v.co, "z", v.co.z + .45) for v in a.data.vertices]; b = join(sp, "spiegel"); bake_ao(a, [b], ground=0.); wear(a); bake_ao(b, [a]); wear(b); export("spiegel", [a, b]); [bpy.data.objects.remove(x) for x in (a, b)]
    a = [lathe("fu", [(0, 0), (.9, 0), (.9, .10), (.3, .25), (.12, .4), (.10, 1.2), (0, 1.2)], EM("iron"), 24), tube("bg", [(-.62, 0, 1.55), (-.60, 0, 1.25), (0, 0, 1.10), (.60, 0, 1.25), (.62, 0, 1.55)], .05, EM("iron"), 8), at(lathe("sw", [(0, -.6), (.35, -.55), (.50, -.3), (.55, .45), (.62, .5), (.62, .6), (.52, .6)], K("schwarz"), 32), (0, 0, 1.55), Euler((PI / 2, 0, 0))), torus("r", (0, -.55, 1.55), .60, .05, GOLD(), 32, 8, Euler((PI / 2, 0, 0)))]; li = at(lathe("li", [(.52, .5), (.3, .54), (0, .55)], L_("warm"), 28), (0, 0, 1.55), Euler((PI / 2, 0, 0))); fertig("scheinwerfer", a, [li], False, 0., .5)
    v, f = [], []; n, m = 28, 16
    for j in range(m + 1): t = PI * j / m; v += [(C(math.tau * i / n) * S(t), S(math.tau * i / n) * S(t), C(t)) for i in range(n)]
    f = [[j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n] for j in range(m) for i in range(n)]; o = obj("disco", v, f, mat("c_spiegel"), False); weld(o); mod(o, "BEVEL", width=.012, segments=1); o.data.shade_flat(); done("discokugel", [o, lathe("ka", [(0, .96), (.22, .97), (.20, 1.12), (.06, 1.16), (.05, 1.5), (0, 1.5)], GOLD(), 16)], False, None, .3)
    # Lichtmast fuer die Lampenketten
    fertig("mast", [tube("m", [(0, 0, -.4), (0, 0, 5.4)], [.13, .09], K("violett"), 12), lathe("fu", [(0, -.2), (.42, -.2), (.42, .12), (.20, .30), (.14, .4)], GOLD(), 20), tube("sp", [(C(q * .5) * .135, S(q * .5) * .135, .4 + 4.6 * q / 60) for q in range(61)], .028, K("gelb"), 5), sphere("k", (0, 0, 5.5), .17, GOLD(), 14, 10), torus("r", (0, 0, 5.15), .15, .03, GOLD(), 18, 6)], None, False, 0., .5)
    fertig("laterne_mast", [tube("m", [(0, 0, -.3), (0, 0, 3.4)], [.11, .08], K("schwarz"), 12), lathe("fu", [(0, -.2), (.36, -.2), (.36, .1), (.14, .3)], GOLD(), 18)] + [tube("a", [(0, 0, 3.0), (s * .3, 0, 3.35), (s * .62, 0, 3.25), (s * .62, 0, 3.05)], .035, GOLD(), 8) for s in (-1, 1)] + [lathe("h", [(.10, 3.05), (.26, 2.92), (.24, 2.95), (0, 3.08)], K("rot"), 18, (s * .62, 0, 0)) for s in (-1, 1)] + [sphere("k", (0, 0, 3.5), .13, GOLD(), 14, 10)], [sphere("b", (s * .62, 0, 2.80), .19, L_("warm"), 16, 12) for s in (-1, 1)], False, 0., .5)

# ================================================================ Spielkarten, Kegel, Orgel, Tueren
def herz(s=1.): return [(16 * S(t) ** 3 * s / 17, (13 * C(t) - 5 * C(2 * t) - 2 * C(3 * t) - C(4 * t)) * s / 17) for t in np.linspace(0, math.tau, 36, False)]
def pik(s=1.): return [(-x, -y + .05 * s) for x, y in herz(s)][::1]
def karo(s=1.): return [(0, s), (.72 * s, 0), (0, -s), (-.72 * s, 0)]
def flach(pts, z, h, m): n = len(pts); a = sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n)); pts = pts if a > 0 else pts[::-1]; return obj("fl", [(x, y, z) for x, y in pts] + [(x, y, z + h) for x, y in pts], [list(range(n))[::-1], list(range(n, 2 * n))] + [[k, (k + 1) % n, (k + 1) % n + n, k + n] for k in range(n)], m, False)
def symbol(kind, s, z, m): return [flach(herz(s), z, .012, m)] if kind == "herz" else [flach(karo(s), z, .012, m)] if kind == "karo" else [flach(pik(s), z, .012, m), flach([(-.10 * s, -.3 * s), (.10 * s, -.3 * s), (.30 * s, -1.05 * s), (-.30 * s, -1.05 * s)], z, .012, m)] if kind == "pik" else [flach([(C(a) * .42 * s + dx * s, S(a) * .42 * s + dy * s) for a in np.linspace(0, math.tau, 20, False)], z, .012, m) for dx, dy in ((0, .42), (.44, -.18), (-.44, -.18))] + [flach([(-.10 * s, 0), (.10 * s, 0), (.30 * s, -1.05 * s), (-.30 * s, -1.05 * s)], z + .001, .012, m)]
def karte(w, h, d, kind, col, back="rot", rand="creme"):
    def rr(W, H, r, n=6): return [(sx * (W / 2 - r) + C(a) * r, sy * (H / 2 - r) + S(a) * r) for sx, sy, a0 in ((1, 1, 0), (-1, 1, PI / 2), (-1, -1, PI), (1, -1, 3 * PI / 2)) for a in np.linspace(a0, a0 + PI / 2, n)]
    ps = [flach(rr(w, h, .28), -d, d, K("weiss"))]; mod(ps[0], "BEVEL", width=.03, segments=2, limit_method="ANGLE")
    fr = rr(w * .90, h * .92, .20); ps.append(tube("ra", [(x, y, .004) for x, y in fr + fr[:1]], .022, K(col), 5)); ps += symbol(kind, w * .27, .001, K(col))
    for s in (-1, 1):
        for q in symbol(kind, w * .07, .001, K(col)): q.data.transform(Matrix.Rotation(0 if s > 0 else PI, 4, "Z") @ Matrix.Translation((-w * .36, h * .38, 0))); ps.append(q)
    b = flach(rr(w * .92, h * .94, .2), -d - .010, .010, K(back)); ps.append(b)
    for i in range(-3, 4):
        for j in range(-4, 5):
            x, y = i * w * .125 + (j % 2) * w * .0625, j * h * .10
            if abs(x) < w * .42: ps.append(flach([(x + a * .55, y + c * .55) for a, c in karo(w * .055)], -d - .020, .012, K(rand)))
    return ps
def karten():
    done("karte_rot", karte(3.0, 4.2, .16, "herz", "rot", "rot"), True); done("karte_schwarz", karte(3.0, 4.2, .16, "pik", "schwarz", "blau"), True); done("karte_karo", karte(3.0, 4.2, .16, "karo", "rot", "rot"), True); done("karte_kreuz", karte(3.0, 4.2, .16, "kreuz", "schwarz", "blau"), True)
    for i, (k, c) in enumerate((("herz", "rot"), ("pik", "schwarz"), ("karo", "gelb"), ("kreuz", "gruen"))): done(f"memo{i}", karte(1.9, 2.5, .14, k, c, "violett", "gelb"), False)
    # Kartenhaus: Winkel aus stehenden Karten und liegende Decken. Begehbar
    ps = []
    def steh(x, z, s, L=4.2, w=3.0): q = join(karte(w, L, .12, ("herz", "karo", "pik", "kreuz")[int(abs(x * 3 + z)) % 4], ("rot", "rot", "schwarz", "schwarz")[int(abs(x * 3 + z)) % 4], "blau" if s > 0 else "rot"), "k"); q.data.transform(Matrix.Translation((x, 0, z + L / 2 * C(.35))) @ Matrix.Rotation(s * .35, 4, "Y") @ Matrix.Rotation(PI / 2, 4, "Y") @ Matrix.Rotation(PI / 2, 4, "Z")); return q
    for z, xs in ((0, (-3.2, 0, 3.2)), (4.12, (-1.6, 1.6)), (8.24, (0,))):
        for x in xs: ps += [steh(x - .78, z, 1), steh(x + .78, z, -1)]
        if len(xs) > 1:
            for x in ((xs[0] + xs[1]) / 2,) + (((xs[1] + xs[2]) / 2,) if len(xs) > 2 else ()): q = join(karte(4.2, 3.0, .12, "karo", "rot", "rot"), "k"); q.data.transform(Matrix.Translation((x, 0, z + 4.10))); ps.append(q)
    done("kartenhaus", ps, True, 0., 1.4)
    # Kegel, Kegelkugel, Bahn
    pr = [(0, 0), (.20, 0), (.24, .04), (.33, .30), (.36, .52), (.30, .80), (.19, 1.02), (.165, 1.14), (.20, 1.28), (.215, 1.38), (.18, 1.50), (.09, 1.57), (0, 1.58)]; done("kegel", [lathe("k", pr, K("creme"), 32)] + [lathe("r", [(np.interp(z, [p[1] for p in pr], [p[0] for p in pr]) + .008, z) for z in np.linspace(a, b, 4)], K("rot"), 32) for a, b in ((.98, 1.05), (1.10, 1.17))], False, 0., .4)
    k = sphere("k", (0, 0, 0), .75, K("blau"), 48, 32); done("kegelkugel", [k] + [sphere("l", Vector(d).normalized() * .72, .10, K("schwarz"), 12, 8) for d in ((.1, -.5, 1), (-.25, -.4, 1), (-.05, -.8, 1))] + [torus("s", (0, 0, 0), .752, .035, K("gelb"), 56, 6), torus("s", (0, 0, 0), .752, .035, K("gelb"), 56, 6, Euler((PI / 2, 0, 0)))], False, None, .2)
    ps = [box("b", (0, y, -.10), (20, .44, .22), HOLZ(), .015) for y in np.linspace(-1.76, 1.76, 9)] + [box("r", (0, s * 2.45, .05), (20.4, .30, .62), K("violett"), .08, 2) for s in (-1, 1)] + [tube("g", [(-10.2, s * 2.45, .38), (10.2, s * 2.45, .38)], .06, GOLD(), 8) for s in (-1, 1)] + [box("w", (10.4, 0, 1.0), (.30, 5.4, 2.6), K("rot"), .08, 2)] + [flach([(-6.5 + a * 1.0, y + b * .3) for a, b in ((0, -1), (1, 0), (0, 1))], .012, .010, K("rot")) for y in (-1.2, 0, 1.2)]; fertig("kegelbahn", ps, birnen([(10.2, y, 2.35) for y in np.linspace(-2.4, 2.4, 11)] + [(x, s * 2.45, .48) for s in (-1, 1) for x in np.linspace(-9.8, 9.8, 15)], .06, ("warm", "rot")), True, None, .8)
    # Dose
    ds = [lathe("d", [(0, 0), (.27, 0), (.29, .03), (.28, .06), (.28, .66), (.29, .69), (.27, .72), (.25, .69), (0, .69)], mat("t_tin", (.55, .54, .52), 1, .38), 28), lathe("et", [(.283, .10), (.286, .11), (.286, .61), (.283, .62)], K("rot"), 28)]; g = [sphere("a", (s * .09, -.283, .44), (.035, .012, .05), K("schwarz"), 10, 8) for s in (-1, 1)] + [tube("m", [(.10 * S(t), -.287 * C(.35 * S(t)), .30 - .05 * C(t)) for t in np.linspace(-1.3, 1.3, 9)], .014, K("creme"), 6)]; done("dose", ds + g, False, 0., .3)
    # Kirmesorgel mit Pfeifen
    ps = [box("ko", (0, 0, 1.55), (3.6, 1.3, 2.5), K("rot"), .06, 2), box("so", (0, 0, .24), (4.0, 1.6, .24), K("blau"), .05, 2), box("ge", (0, 0, 2.86), (4.0, 1.55, .20), GOLD(), .05, 2), box("nk", (0, -.63, 1.45), (2.9, .10, 1.7), K("nacht"), .03)]
    for i in range(15): t = i - 7; h = 1.5 - .11 * abs(t); x = t * .185; ps += [tube("pf", [(x, -.74, .72), (x, -.74, .72 + h)], .072, GOLD(), 12), box("ls", (x, -.812, .98), (.075, .02, .10), K("schwarz"), 0)]
    gp = [(x, 2.95 + 1.25 * max(0, C(x / 2.0 * PI / 2)) + .25 * max(0, C(x / 2.0 * PI * 1.5))) for x in np.linspace(-2, 2, 31)]; g = obj("gi", [(x, 0, z) for x, z in gp] + [(x, 0, 2.9) for x, _ in gp], [[i, i + 31, i + 32, i + 1] for i in range(30)], K("violett")); mod(g, "SOLIDIFY", thickness=.3, offset=0.); ps += [g, tube("gk", [(x, -.17, z) for x, z in gp], .08, GOLD(), 8), stern(.45, .19, 0, .05, K("gelb"))]; ps[-1].data.transform(Matrix.Translation((0, -.17, 3.65)) @ Matrix.Rotation(PI / 2, 4, "X"))
    for s in (-1, 1): ps += [lathe("sl", [(0, .3), (.22, .3), (.16, .45), (.14, 2.5), (.24, 2.75), (0, 2.8)], K("creme"), 16, (s * 1.78, -.72, 0)), torus("rd", (s * 1.3, .9, .42), .42, .07, K("gelb"), 28, 8, Euler((PI / 2, 0, 0)))]
    kb = [lathe("n", [(0, -.1), (.16, -.1), (.16, .1), (0, .1)], GOLD(), 16), tube("k", [(0, 0, 0), (0, 0, .15), (.45, 0, .15), (.45, 0, .5)], .045, EM("iron"), 8), sphere("g", (.45, 0, .5), .09, K("rot"), 12, 8)]; kb = join(kb, "kurbel"); kb.data.transform(Matrix.Rotation(PI / 2, 4, "Y")); kb.location = (1.95, 0, 1.6); fertig("orgel", ps, birnen([(x, -.26, z + .02) for x, z in gp[1::2]] + [(x, -.82, 2.86) for x in np.linspace(-1.9, 1.9, 14)], .065, ("warm", "gelb", "rot")), True, 0., .8, 24, (kb,))
    # Tuer im bunten Rahmen, Blatt einzeln. Drei Masken obendrauf
    ra = [tube("r", [(-1.25, 0, 0), (-1.25, 0, 2.3)] + [(-1.25 * C(a), 0, 2.3 + 1.1 * S(a)) for a in np.linspace(.1, PI - .1, 14)] + [(1.25, 0, 2.3), (1.25, 0, 0)], .20, GOLD(), 12), box("sw", (0, 0, .03), (2.9, .9, .10), K("violett"), .03)]; done("tuerrahmen", ra, False, 0.)
    n = 16; tp = [(-1.12, 0.05), (1.12, 0.05), (1.12, 2.3)] + [(1.12 * C(a), 2.3 + 1.0 * S(a)) for a in np.linspace(.1, PI - .1, n)] + [(-1.12, 2.3)]
    for i, c in enumerate(("rot", "blau", "gelb")):
        o = obj("t", [(x + 1.12, -.07, z) for x, z in tp] + [(x + 1.12, .07, z) for x, z in tp], [list(range(len(tp)))[::1], list(range(len(tp), 2 * len(tp)))[::-1]] + [[k, k + len(tp), (k + 1) % len(tp) + len(tp), (k + 1) % len(tp)] for k in range(len(tp))], K(c), False); ps = [o] + [box("l", (1.12, -.085, z), (2.1, .03, .10), GOLD(), .01) for z in (.4, 1.4, 2.4)] + [sphere("kn", (2.02, -.15, 1.3), .09, GOLD(), 14, 10)]
        ps += [flach([(1.12 + x, z) for x, z in (herz(.42), pik(.42), karo(.5))[i]], 0, .03, K("creme"))]; ps[-1].data.transform(Matrix.Translation((0, -.075, 1.9)) @ Matrix.Rotation(PI / 2, 4, "X")); done(f"tuer{i}", ps, False, None, .3)

# ================================================================ Pflanzen: Windraeder, Popcorn, Ballons, Fahnen
def pflanzen_():
    for i, (cs, h, R) in enumerate(((("rot", "creme"), 1.5, .55), (("gelb", "tuerkis"), 2.3, .75), (("pink", "blau"), 3.4, 1.05))):
        st_ = [tube("s", [(0, 0, -.3), (0, 0, h)], .035 + .012 * i, K("weiss"), 8)] + [obj("bl", [(0, 0, h * .35), (s * .18, .05, h * .45), (s * .42, 0, h * .40), (s * .20, -.05, h * .33)], [[0, 1, 2, 3]], K("gruen")) for s in (-1, 1)]; ro = []
        for k in range(6):
            a = math.tau * k / 6; P0 = lambda u, w: (u, w); v = [(0, 0, 0), (R, -.02, .02 * R), (R * .92, -.03, .55 * R), (R * .30, -.26 * R, .30 * R)]; o = obj("fl", v, [[0, 1, 2], [0, 2, 3]], K(cs[k % 2]), False); mod(o, "SOLIDIFY", thickness=.02); o.data.transform(Matrix.Rotation(-a, 4, "Y")); ro.append(o)
        ro.append(sphere("n", (0, -.10, 0), R * .14, GOLD(), 14, 10)); r_ = join(ro, "rad"); r_.location = (0, -.12, h); fertig(f"windrad{i}", st_, None, False, 0., .4, 16, (r_,))
    r = random.Random(7)
    for i, (w, h, n) in enumerate(((1.0, 1.5, 34), (1.7, 2.6, 46))):                # Popcorntueten als Buesche
        v = []; m = 8
        for z, q in ((0, .74), (h, 1.0)): v += [(sx * w / 2 * q, sy * w / 2 * q, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        ps = []
        for k in range(4):
            a, b = Vector(v[k]), Vector(v[(k + 1) % 4]); c, d = Vector(v[k + 4]), Vector(v[(k + 1) % 4 + 4])
            for q in range(6): u0, u1 = q / 6, (q + 1) / 6; ps.append(obj("t", [a.lerp(b, u0), a.lerp(b, u1), c.lerp(d, u1), (c.lerp(d, (u0 + u1) / 2) + Vector((0, 0, .10 * w))), c.lerp(d, u0)], [[0, 1, 2, 3, 4]], K("rot" if q % 2 == 0 else "creme"), False))
        for q in range(n): a = q * 2.4; rr = w * .46 * math.sqrt((q + .5) / n); z = h + .10 + (w * .38) * (1 - (rr / (w * .5)) ** 2) + r.uniform(-.05, .05); s = w * r.uniform(.09, .13); c = (C(a) * rr, S(a) * rr, z); ps += [sphere("p", Vector(c) + Vector((r.uniform(-1, 1), r.uniform(-1, 1), r.uniform(-.4, 1))) * s * .7, s * r.uniform(.6, .9), mat("p_" + ("creme" if u else "gelb"), CC["creme"], 0, .5), 6, 4) for u in range(3)]
        done(f"popcorn{i}", ps, True, 0., .5)
    for i, cs in enumerate((("rot", "gelb", "blau"), ("pink", "tuerkis", "gelb", "violett"), ("gruen", "orange", "blau", "rot", "gelb"))):    # Ballonstraeusse
        ps = [lathe("ge", [(0, 0), (.30, 0), (.34, .12), (.20, .30), (0, .32)], K("violett"), 20)]
        for k, c in enumerate(cs): a = k * 2.4 + i; x, y, z = C(a) * (.35 + .2 * k), S(a) * (.35 + .2 * k), 2.6 + .55 * k + .5 * i; m = mat("p_" + c, CC[c], 0, .1); o = lathe("b", [(0, 0), (.05, .02), (.24, .22), (.46, .62), (.50, .95), (.38, 1.25), (.16, 1.38), (0, 1.40)], m, 24); ps += [at(o, (x, y, z), Euler((S(a) * -.12, C(a) * .12, 0))), sphere("k", (x, y, z), .06, m, 8, 6), tube("f", [(0, 0, .3), (x * .4, y * .4, z * .55), (x, y, z)], .012, mat("t_thread", (.9, .84, .7), 0, .9), 5)]
        done(f"ballons{i}", ps, False, 0., .4)
    done("wimpel", [tube("m", [(0, 0, -.3), (0, 0, 4.4)], .055, K("weiss"), 10), sphere("k", (0, 0, 4.45), .11, GOLD(), 12, 8)], False, 0.); f_ = []
    for c, z in (("rot", 4.1),): v = [(x, .12 * S(x * 3.2) * (x / 1.6), z + s * .42 * (1 - x / 1.7)) for x in np.linspace(0, 1.6, 9) for s in (-1, 1)]; f_.append(obj("fa", v, [[2 * k, 2 * k + 2, 2 * k + 3, 2 * k + 1] for k in range(8)], F_(c)))
    mod(f_[0], "SOLIDIFY", thickness=.02, offset=0.); done("wimpel_tuch", f_, False, None, .3)
    # Halme: kleine Filzbueschel in Flickenfarben
    ps = []
    for k in range(9): a = k * 2.4; q = .05 * math.sqrt(k); l = r.uniform(.12, .24); d = Vector((C(a) * .4, S(a) * .4, 1)); ps.append(tube("h", [Vector((C(a) * q, S(a) * q, 0)), Vector((C(a) * q, S(a) * q, 0)) + d * l * .6, Vector((C(a) * q, S(a) * q, 0)) + d * l], [.016, .014, .004], mat("t_felt", (.2, .4, .4), 0, 1), 4, False))
    done("flaum", ps, False, 0., .2, 12)
    # Fernsicht: Zelte, Riesenkegel, Rad
    for i, (a, b) in enumerate((("rot", "creme"), ("blau", "gelb"), ("violett", "creme"))): o = [streif([(1.0, 0), (1.0, .42), (1.08, .44), (1.06, .50), (.62, .72), (.30, 1.05), (.05, 1.5), (0, 1.52)], 12, [F_(a), F_(b)], 4), sphere("k", (0, 0, 1.56), .05, GOLD(), 10, 8), tube("f", [(0, 0, 1.55), (0, 0, 1.85)], .012, GOLD(), 5)]; done(f"fernzelt{i}", o, False, 0., .4)

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
