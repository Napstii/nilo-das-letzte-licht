"""Aquarialand: Kiesboden und Becken (Glas, Rahmen, Rand, Lampenbalken).  blender -b --python aqua.py -- boden becken"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_stoff import *
import aqua_common as ac
BX, BZ, RAND = ac.BX, ac.BZ, ac.RAND

def boden():
    """Kies: Dreiecksgitter, an den Loechern zum Bodenfilter ausgeschnitten. Farbe: r = Verdeckung, g = Zufall, b = Weg (0,5 = Rand), a = Hoehe der Umgebung"""
    c = 1.0; xs = np.arange(-BX - 1, BX + 1.01, c); zs = np.arange(-BZ - 1, BZ + 1.01, c); X, Z = np.meshgrid(xs, zs); H = ac.hoehe(X, Z); w = np.clip(.5 - (ac.weg(X, Z) - 1.7) * .25, 0, 1); n = len(xs)
    k = np.zeros_like(H)
    import itertools
    for dx, dz in itertools.product((-4, -2, 0, 2, 4), repeat=2): k += np.roll(np.roll(H, dx, 1), dz, 0) / 25.
    ao = np.clip(.97 - .16 * np.clip(k - H, -1, 3), .45, 1.); hx = np.gradient(H, axis=1) / c; hz = np.gradient(H, axis=0) / c; out = []
    for cx in range(-BX.__int__() - 1, int(BX) + 1, 34):
        for cz in range(-int(BZ) - 1, int(BZ) + 1, 34):
            i0, j0 = cx + int(BX) + 1, cz + int(BZ) + 1; i1, j1 = min(n - 1, i0 + 34), min(len(zs) - 1, j0 + 34)
            if i1 <= i0 or j1 <= j0: continue
            ii, jj = np.meshgrid(np.arange(i0, i1 + 1), np.arange(j0, j1 + 1)); m = i1 - i0 + 1; V = np.stack([X[jj, ii], -Z[jj, ii], H[jj, ii]], -1).reshape(-1, 3); fs = []
            for j in range(j1 - j0):
                for i in range(m - 1):
                    a = j * m + i; q = (a, a + m, a + m + 1, a + 1); mx, mz = X[j0 + j, i0 + i] + .5, Z[j0 + j, i0 + i] + .5
                    if any(math.hypot(mx - lx, mz - lz) < r + .35 for lx, lz, r in ac.LOCH): continue
                    fs += [(q[0], q[1], q[2]), (q[0], q[2], q[3])] if abs(H[j0 + j, i0 + i] - H[j0 + j + 1, i0 + i + 1]) < abs(H[j0 + j + 1, i0 + i] - H[j0 + j, i0 + i + 1]) else [(q[0], q[1], q[3]), (q[1], q[2], q[3])]
            o = obj(f"kies_{i0}_{j0}-col", V, fs, mat("m_aqua")); col = np.stack([ao[jj, ii], np.zeros_like(ao[jj, ii]) + .5, w[jj, ii], np.ones_like(ao[jj, ii])], -1).reshape(-1, 4).astype(np.float32)
            at = o.data.color_attributes.new("Color", "FLOAT_COLOR", "POINT"); at.data.foreach_set("color", col.ravel()); o.data.color_attributes.active_color = at
            N = np.stack([-hx[jj, ii], hz[jj, ii], np.ones_like(hx[jj, ii])], -1).reshape(-1, 3); N /= np.linalg.norm(N, axis=1, keepdims=True); o.data.normals_split_custom_set_from_vertices([tuple(v) for v in N]); out.append(o)
    export("gelaende_aqua", out)

def platte_(n, x0, x1, y0, y1, z0, z1, m, b=0., s=2):
    """Quader in Spielkoordinaten (x, Hoehe, z)"""
    return box(n, ((x0 + x1) / 2, -(z0 + z1) / 2, (y0 + y1) / 2), (x1 - x0, z1 - z0, y1 - y0), m, b, s)
def becken():
    D_ = ac.DICK; gl = mat("a_scheibe"); ra = mat("a_rahmen"); si = mat("a_silikon"); al = mat("a_alu")
    # Glas: nur die Innen- und Aussenflaechen, die Kollision ist ein schlichter Quader
    glas = []
    for n, a in (("s", (-BX, BX, BZ, BZ + D_)), ("o", (BX, BX + D_, -BZ, BZ)), ("w", (-BX - D_, -BX, -BZ, BZ))):
        x0, x1, z0, z1 = a; p = platte_("glas_" + n, x0 + .02, x1 - .02, 2.0, RAND - 1.5, z0 + .02, z1 - .02, gl); glas.append(p); c = platte_("wand_" + n + "-colonly", x0 - (3 if n == "w" else 0), x1 + (3 if n == "o" else 0), -4, RAND + 30, z0, z1 + (3 if n == "s" else 0), gl); glas.append(c)
    export("becken_glas", glas)
    # Rahmen unten (aussen) und oben (mit begehbarer Kante), Silikon in den Ecken, Querstreben
    ps = []; A, B = BX + D_, BZ + D_
    for s in (-1, 1):
        ps.append(platte_("ru%d" % s, -A - 1.6, A + 1.6, -5., 2.6, *( (B - .2, B + 1.6) if s > 0 else (-B - 1.6, -B + .2)), ra, .35, 3)); ps.append(platte_("rl%d" % s, -A - .5, A + .5, 2.5, 3.4, *((B - .2, B + .6) if s > 0 else (-B - .6, -B + .2)), ra, .25, 2))
        ps.append(platte_("so%d" % s, *((A - .2, A + 1.6) if s > 0 else (-A - 1.6, -A + .2)), -5., 2.6, -B, B, ra, .35, 3)); ps.append(platte_("sl%d" % s, *((A - .2, A + .6) if s > 0 else (-A - .6, -A + .2)), 2.5, 3.4, -B, B, ra, .25, 2))
        for t in (-1, 1): ps.append(tube("si%d%d" % (s, t), [(s * (BX - .05), -t * (BZ - .05), .4), (s * (BX - .05), -t * (BZ - .05), RAND - 1.4)], [.55, .55], si, 10))
    for s in (-1, 1): ps.append(platte_("eck%d" % s, *((BX - .25, A + .5) if s > 0 else (-A - .5, -BX + .25)), 1.0, RAND - 1.5, -B - .5, -BZ + .12, si, .12, 2))      # Nordecken: dahinter haengt nur das Poster
    teil_ = []
    for s in (-1, 1):
        teil_.append(platte_("rim_a%d" % s, -A - 1.2, A + 1.2, RAND - 2.2, RAND, *((BZ - 2.6, B + 1.2) if s > 0 else (-B - 1.2, -BZ + 2.6)), ra, .28, 3)); teil_.append(platte_("rim_b%d" % s, *((BX - 2.6, A + 1.2) if s > 0 else (-A - 1.2, -BX + 2.6)), RAND - 2.2, RAND - .002, -BZ + 2.5, BZ - 2.5, ra, .28, 3))
        ps.append(platte_("rn%d" % s, -A - 1.35, A + 1.35, RAND - 2.9, RAND - 2.1, *((B - .1, B + 1.35) if s > 0 else (-B - 1.35, -B + .1)), ra, .2, 2)); ps.append(platte_("rm%d" % s, *((A - .1, A + 1.35) if s > 0 else (-A - 1.35, -A + .1)), RAND - 2.9, RAND - 2.1, -B, B, ra, .2, 2))
    ps += teil_; [bake_ao(p, rays=14, dist=3.) for p in ps]; kol = []
    for p in teil_: q = p.copy(); q.data = p.data.copy(); bpy.context.scene.collection.objects.link(q); q.name = p.name + "-colonly"; kol.append(q)
    R = join(ps, "rahmen"); export("becken_rahmen", [R] + kol)
def balken():
    """Lampenbalken: ein Abschnitt von 29,4 m (7 davon ergeben die ganze Laenge), zwei Leuchtroehren unten in einer weissen Wanne"""
    reset(); L = 29.4; ra = mat("a_rahmen"); al = mat("a_alu"); we = mat("a_weiss"); ps = []
    w = [(-7.0, 2.6), (-7.0, 1.2), (-6.4, .3), (-5.2, 0), (-5.0, .35), (-4.0, 2.0), (4.0, 2.0), (5.0, .35), (5.2, 0), (6.4, .3), (7.0, 1.2), (7.0, 2.6), (6.3, 3.4), (-6.3, 3.4)]; n = len(w); v = [(x, y, z) for x in (-L / 2, L / 2) for y, z in w]; f = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]; o = obj("wanne", v, f, ra, False); ps.append(o)
    o = obj("spiegel", [(x, y, z) for x in (-L / 2, L / 2) for y, z in ((-4.95, .36), (-3.96, 1.96), (3.96, 1.96), (4.95, .36))], [(0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3)], al, False); ps.append(o)
    for y in (-2.1, 2.1):
        ps.append(tube("r", [(-L / 2 + 1.5, y, 1.05), (L / 2 - 1.5, y, 1.05)], [.62, .62], mat("a_roehre"), 18))
        for s in (-1, 1): ps += [tube("k", [(s * (L / 2 - 1.55), y, 1.05), (s * (L / 2 - .75), y, 1.05)], [.72, .72], al, 18), box("h", (s * (L / 2 - .55), y, 1.3), (.7, 1.9, 1.5), we, .12, 2)]
    for s in (-1, 1): ps.append(box("st", (s * (L / 2 - .2), 0, 1.72), (.5, 14.1, 3.44), ra, .12, 2))
    for i in range(12):                                            # Luftschlitze oben
        x = -L / 2 + 3.2 + i * 2.1; ps.append(box("s", (x, 0, 3.46), (.9, 7.4, .10), ra, .04, 1)); ps.append(box("sd", (x + 1.05, 0, 3.415), (.55, 7.2, .03), mat("a_schwarz"), .005, 1))
    for s in (-1, 1):
        for x in (-12, 0, 12): ps += [lathe("sb", [(0, 0), (.34, 0), (.34, .12), (.22, .22), (0, .24)], al, 14, (x, s * 5.6, 3.38))]
    fertig("lampenbalken", ps, [box("lampenbalken-colonly", (0, 0, 1.72), (L, 14, 3.44), ra, 0, 1)], rays=14, dist=3.)
    # Bein: steht auf dem Rand, traegt das Ende des Balkens
    reset(); ra = mat("a_rahmen"); al = mat("a_alu"); ps = []
    for y in (-5.2, 5.2): ps += [tube("b", [(0, y, 0), (0, y, 9.2)], [.62, .62], al, 20), lathe("f", [(0, 0), (1.5, 0), (1.5, .22), (1.1, .45), (.75, .55), (.7, 1.2), (0, 1.2)], ra, 24, (0, y, 0)), lathe("o", [(0, 0), (.95, 0), (.95, .8), (0, .8)], ra, 20, (0, y, 8.5))]
    ps += [tube("q", [(0, -5.2, 3.0), (0, 5.2, 3.0)], [.30, .30], al, 14), tube("q2", [(0, -5.2, 3.0), (0, 5.2, 8.0)], [.22, .22], al, 12), tube("q3", [(0, 5.2, 3.0), (0, -5.2, 8.0)], [.22, .22], al, 12)]
    fertig("lampenbein", ps, [cyl_("lampenbein_a-colonly", 0, -5.2, .7, 0, 9.2), cyl_("lampenbein_b-colonly", 0, 5.2, .7, 0, 9.2)], rays=14, dist=2.)
def cyl_(n, x, y, r, z0, z1, seg=12): return lathe(n, [(0, z0), (r, z0), (r, z1), (0, z1)], mat("a_rahmen"), seg, (x, y, 0))
def rueckwand():
    """Poster hinter der Nordscheibe, mit Loch fuer das Filtertor und einer Ecke, die sich loest"""
    reset(); nx, nz = 100, 24; H = RAND - 2.5; D_ = ac.DICK; V, U, F = [], [], []
    for j in range(nz + 1):
        for i in range(nx + 1):
            u, v = i / nx, j / nz; x, z = (-BX + u * 2 * BX) * 1.055, .5 + v * (H - .5); e = max(0, (x - 84) / 16 + (z - 34) / 11 - .55); y = BZ + D_ + .12 + .05 * S(x * .8) * S(z * .5)
            if e > 0: a = e * 2.1; z -= e * 3.2; x -= e * 2.0; y += 2.0 * (1 - C(min(a, 2.6)))
            V.append((x, y, z)); U.append((u, v))
    for j in range(nz):
        for i in range(nx):
            x = (-BX + (i + .5) * 2 * BX / nx) * 1.055; z = .5 + (j + .5) * (H - .5) / nz
            if math.hypot(x + 10, z - 11) < 7.2: continue
            a = j * (nx + 1) + i; F.append((a, a + 1, a + nx + 2, a + nx + 1))
    o = obj("poster", V, F, mat("a_poster")); l = o.data.uv_layers.new(name="UVMap")
    for p in o.data.loops: l.data[p.index].uv = U[p.vertex_index]
    ps = [o, platte_("brett", -BX - D_ - 1, -18, -3, RAND - 2, -BZ - D_ - 1.2, -BZ - D_ - .6, mat("a_nacht"), .1, 1), platte_("brett2", -2, BX + D_ + 1, -3, RAND - 2, -BZ - D_ - 1.2, -BZ - D_ - .6, mat("a_nacht"), .1, 1), platte_("brett3", -19, -1, 18.5, RAND - 2, -BZ - D_ - 1.2, -BZ - D_ - .6, mat("a_nacht"), .1, 1)]; ho = [("n_l", -BX - D_, -18, 0, RAND), ("n_r", -2, BX + D_, 0, RAND), ("n_o", -18, -2, 19, RAND), ("n_u", -18, -2, -4, 3.2)]
    for n, x0, x1, y0, y1 in ho: ps.append(platte_("wand_%s-colonly" % n, x0, x1, y0, y1, -BZ - D_ - 3, -BZ, mat("a_scheibe")))
    gl = obj("glas_n", [(-BX, BZ + .02, 2), (BX, BZ + .02, 2), (BX, BZ + .02, RAND - 2), (-BX, BZ + .02, RAND - 2), *[(-10 + 7.1 * C(a), BZ + .02, 11 + 7.1 * S(a)) for a in np.linspace(0, math.tau, 24, endpoint=False)]], [], mat("a_scheibe")); bpy.data.objects.remove(gl)
    export("becken_rueckwand", ps)

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
