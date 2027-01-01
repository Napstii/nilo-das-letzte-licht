"""Die Insel des Lichts: schwebender Fels, darauf ein Baum aus Kabeln mit lauter Gluehbirnen, ringsum ein zerbrochener Messingring.
blender -b --python lichtinsel.py -- insel ring brocken"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
import bmesh
from traum_teile import fein
from cyber_figuren import rb
from mathutils import noise as mn
FE = lambda: mat("o_fels", (.3, .26, .36), 0, .95); GO = lambda: mat("o_gold", (.86, .62, .2), 0, .9); BI = lambda: mat("o_birne", (1., .78, .42), 0, .35, 2.); KE = lambda: mat("o_kern", (1., .7, .3), 0, .35, 3.); KA = lambda: mat("o_kabel", (.2, .13, .11), 0, .5); KU = lambda: mat("o_kupfer", (.8, .42, .22), 1., .36); MS = lambda: mat("n_brass", (.8, .52, .2), 1., .3)
def fb(x, y, z, o=4): return sum(mn.noise(Vector((x, y, z)) * 2 ** i) / 2 ** i for i in range(o))
def oben(x, y):
    r = math.hypot(x, y); return 2.2 * fb(x * .06, y * .06, 3.) + 5.5 * math.exp(-(r / 9.5) ** 2) - .9 * max(0, r - 20) ** 1.25 * .12
def rand(a): return 27. + 4.2 * fb(C(a) * 1.3, S(a) * 1.3, 7.) + 1.4 * fb(C(a) * 4, S(a) * 4, 2.)
def fels(R, tief, seed=0., n=150, m=46, hoch=None, zack=1.):
    """Oberseite Wiese, Unterseite gestufter Fels, der nach unten spitz zulaeuft"""
    v = []; f = []; mi = []; ho = hoch or (lambda x, y: 0.); mo = 18
    Rn = lambda a: R(a + 0.)
    for j in range(mo + 1):
        for i in range(n): a = math.tau * i / n; r = Rn(a) * j / mo; x, y = r * C(a), r * S(a); v.append((x, y, ho(x, y)))
    for j in range(1, m + 1):
        t = j / m
        for i in range(n):
            a = math.tau * i / n; st = .05 * math.sin(t * 30 + 3 * fb(C(a), S(a), seed + 1)) * (1 - t); k = (1 - t) ** .62 * (1 + st) + .02; q = fb(C(a) * 2.2, S(a) * 2.2, t * 5 + seed, 5)
            r = Rn(a) * k * (1 + .22 * zack * q * min(1, t * 6)); x, y = r * C(a), r * S(a); z0 = ho(Rn(a) * C(a), Rn(a) * S(a)); v.append((x, y, z0 - tief * (t ** 1.05) * (1 + .18 * fb(C(a) * 1.5, S(a) * 1.5, seed + 4)) - .6 * min(1, t * 20)))
    for j in range(mo + m):
        for i in range(n): a, b = j * n + i, j * n + (i + 1) % n; f.append((a, a + n, b + n, b)); mi.append(0 if j < mo else 1)
    f.append(tuple(((mo + m) * n + i) for i in range(n))); mi.append(1); o = obj("fe", v, f, GO(), True); o.data.materials.append(FE())
    for p, k in zip(o.data.polygons, mi): p.material_index = k
    weld(o); return o
def birne(p, r, oben_=True):
    """Gluehbirne mit Messingfassung, haengt nach unten"""
    X = T(*p); g = lathe("bi", [(0, -2.05 * r)] + [(r * S(t), -1.05 * r - r * C(t)) for t in np.linspace(.25, 2.2, 10)] + [(.42 * r, -.25 * r), (.40 * r, 0)], BI(), 18); s = lathe("so", [(.44 * r, -.20 * r), (.50 * r, -.16 * r), (.44 * r, -.06 * r), (.50 * r, 0), (.44 * r, .10 * r), (.50 * r, .18 * r), (.30 * r, .34 * r), (0, .36 * r)], MS(), 16); return M(g, X), M(s, X)
def insel():
    r = np.random.default_rng(11); ps = [fels(rand, 42., 0., 190, 60, oben)]; gr = [[] for _ in range(6)]; kern = []
    # Kabelbaum: fuenf Straenge umeinander gedreht, oben faechern sie sich zu Aesten auf
    z0 = oben(0, 0) - 1.5; H = 24.
    for s in range(7):
        a0 = math.tau * s / 7; pt = [((2.6 * (1 - .62 * t) + .25) * C(a0 + t * 4.4) * (1.9 if t < .04 else 1.), (2.6 * (1 - .62 * t) + .25) * S(a0 + t * 4.4) * (1.9 if t < .04 else 1.), z0 + H * t) for t in np.linspace(0, 1, 22)]; ps.append(tube("st", pt, [1.05 * (1 - .45 * t) for t in np.linspace(0, 1, 22)], KA() if s % 3 else KU(), 12))
        # Wurzeln: Kabel laufen ueber die Wiese und haengen ueber den Rand
        a = a0 + .2; R = rand(a % math.tau); wz = [(q * C(a + .10 * math.sin(q * .3 + s)), q * S(a + .10 * math.sin(q * .3 + s))) for q in np.linspace(3.8, R - .2, 12)]; pz = [(x, y, oben(x, y) + .25) for x, y in wz]; x, y, z = pz[-1]; L = r.uniform(9, 20); pz += [((R + .9) * C(a), (R + .9) * S(a), z - .8), ((R + 1.3) * C(a), (R + 1.3) * S(a), z - 3.), ((R + 1.0) * C(a + .03), (R + 1.) * S(a + .03), z - L)]
        P, q = fein(pz, list(np.linspace(.85, .34, len(pz))), 3); ps.append(tube("wu", P, q, KA() if s % 3 else KU(), 10)); b, so = birne((P[-1][0], P[-1][1], P[-1][2]), 1.15); gr[s % 6].append(b); ps.append(so)
    top = Vector((0, 0, z0 + H))
    for s in range(15):
        a = math.tau * s / 15 * 2.0 + r.uniform(-.2, .2); rei = s % 3; L = (15, 11.5, 7.5)[rei] * r.uniform(.9, 1.1); up = (2.5, 6.5, 10.5)[rei]; st = z0 + H * (.80, .90, .99)[rei]; A = [(0, 0, st - 1.5), (L * .25 * C(a), L * .25 * S(a), st + up * .55), (L * .62 * C(a + .12), L * .62 * S(a + .12), st + up), (L * C(a + .2), L * S(a + .2), st + up * .72)]; P, q = fein(A, [.62, .48, .33, .16], 6); ps.append(tube("as", P, q, KA() if s % 4 else KU(), 10))
        for k in range(8):                                                                                             # Zweige mit Birnen
            t = .32 + .68 * k / 7; i = int(t * (len(P) - 1)); c = Vector(P[i]); w = a + (1 if k % 2 else -1) * r.uniform(.6, 1.3); l = r.uniform(1.6, 3.6) * (1.15 - .4 * t); e = c + Vector((l * C(w), l * S(w), r.uniform(-.4, 1.4))); d = e + Vector((.35 * C(w), .35 * S(w), -r.uniform(.8, 2.2)))
            if k == 7: e = c + Vector((.9 * C(a), .9 * S(a), .1)); d = e + Vector((0, 0, -1.2))
            Z, zq = fein([tuple(c), tuple(c.lerp(e, .6) + Vector((0, 0, .5))), tuple(e), tuple(d)], [.20, .15, .11, .09], 4); ps.append(tube("zw", Z, zq, KA(), 7)); b, so = birne(tuple(d), r.uniform(.72, 1.25)); gr[(s + k) % 6].append(b); ps.append(so)
    # Leuchtender Kern: Kristalle brechen unten aus dem Fels
    for i in range(34):
        a = r.uniform(0, math.tau); t = r.uniform(.25, .97); k = (1 - t) ** .62; R = rand(a) * k * .86; z = -42. * t ** 1.05; g = r.uniform(1.0, 2.5) * (1.1 - .4 * t); ne = Vector((C(a) * (1 - .6 * t), S(a) * (1 - .6 * t), -.35 - .9 * t)).normalized(); X = T(R * C(a), R * S(a), z) @ ne.to_track_quat("Z", "Y").to_matrix().to_4x4() @ Rz(r.uniform(0, 1)); kern.append(M(lathe("kr", [(0, -g), (g * .42, -g), (g * .48, g * 1.5), (0, g * 2.6)], KE(), 6), X)); kern[-1].data.shade_flat()
    for g in (14, 9): kern.append(M(lathe("sp", [(0, -2.), (1.4, -1.5), (1.1, 4), (0, g)], KE(), 6), T(0, 0, -40) @ Rx(PI) @ T(r.uniform(-.5, .5), 0, 0) @ Rx(.10 * (g - 11)))); kern[-1].data.shade_flat()
    # Laternenhaeuschen und kleine Leuchttuerme, halb verfallen; die Wege dazwischen aus Messing
    for i in range(9):
        a = math.tau * i / 9 + .35; q = (17.5, 21.5, 14.)[i % 3]; x, y = q * C(a), q * S(a); z = oben(x, y) - .3; h = (5.2, 3.6, 4.4)[i % 3]; X = T(x, y, z) @ Rx(r.uniform(-.06, .06)) @ Ry(r.uniform(-.06, .06)); w = mat("m_plaster") if i % 2 else mat("m_red")
        ps += [M(o, X) for o in (lathe("tu", [(0, 0), (1.25, 0), (1.3, .25), (1.05, .35), (.78, h), (1.15, h + .1), (1.15, h + .3), (0, h + .3)], w, 22), lathe("ba", [(1.0, h * .36), (1.06, h * .37), (1.0, h * .58), (.94, h * .58)], mat("m_red") if i % 2 else mat("m_plaster"), 22), lathe("da", [(0, h + 1.9), (1.05, h + 1.75), (.9, h + 2.0), (.35, h + 2.7), (0, h + 2.9)], KU(), 22))] + [M(tube("sä", [(.72 * C(b), .72 * S(b), h + .3), (.72 * C(b), .72 * S(b), h + 1.85)], .07, MS(), 7), X) for b in np.arange(5) * math.tau / 5]
        gr[i % 6].append(M(sphere("li", (0, 0, h + 1.05), (.52, .52, .66), BI(), 18, 12), X))
    # Goldene Wiese: Bueschel aus gebogenen Halmen, zum Rand hin hoeher
    hv = []; hf = []
    for _ in range(3400):
        a = r.uniform(0, math.tau); q = rand(a) * math.sqrt(r.uniform(.02, .985))
        if q < 4.5: continue
        x, y = q * C(a), q * S(a); z = oben(x, y) - .06; hh = r.uniform(.55, 1.15) * (1 + .5 * (q > 20))
        for k in range(6):
            w = r.uniform(0, math.tau); dx, dy = C(w), S(w); px, py = x + r.normal(0, .16), y + r.normal(0, .16); b = .075; lx, ly = r.uniform(.25, .6) * hh * dx, r.uniform(.25, .6) * hh * dy; n = len(hv)
            hv += [(px - dy * b, py + dx * b, z), (px + dy * b, py - dx * b, z), (px + lx * .35 + dy * b * .7, py + ly * .35 - dx * b * .7, z + hh * .6), (px + lx * .35 - dy * b * .7, py + ly * .35 + dx * b * .7, z + hh * .6), (px + lx, py + ly, z + hh)]; hf += [(n, n + 1, n + 2, n + 3), (n + 3, n + 2, n + 4)]
    ps.append(obj("halme", hv, hf, mat("o_halm", (.95, .7, .25), 0, .8), True))
    for i, g in enumerate(gr): o = join(g, "birnen%d" % i); o.name = "birnen%d" % i; gr[i] = o
    k = join(kern, "kern"); k.name = "kern"; fertig("lichtinsel", ps, False, gr + [k], 6., 12, None)
def ring():
    """Messingring um die Insel, an drei Stellen gebrochen. Jedes Stueck ist ein eigenes Teil"""
    teile = []; R = 43.; bi = []
    for i, (a0, a1, z, k) in enumerate(((.1, 1.75, 0, 0.), (1.95, 3.5, 1.2, .05), (3.75, 4.55, -2.2, -.10), (4.75, 6.05, .6, .03))):
        n = 44; aa = np.linspace(a0, a1, n); prof = [(-.9, -.55), (.9, -.55), (1.1, 0), (.9, .55), (-.9, .55), (-1.1, 0)]; v = []
        for j, a in enumerate(aa): g = 1. if 0 < j < n - 1 else .55; v += [((R + p * g) * C(a), (R + p * g) * S(a), q * g) for p, q in prof]
        f = [(j * 6 + q, j * 6 + (q + 1) % 6, j * 6 + 6 + (q + 1) % 6, j * 6 + 6 + q) for j in range(n - 1) for q in range(6)] + [(5, 4, 3, 2, 1, 0), tuple((n - 1) * 6 + q for q in range(6))]; o = obj("ri", v, f, MS(), False); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); ps = [o]; b = []
        for a in np.arange(a0 + .08, a1 - .05, .13): X = Rz(a) @ T(R, 0, 0); ps.append(M(lathe("fa", [(.42, .5), (.48, .55), (.42, .78), (0, .80)], KU(), 14), X)); b.append(M(sphere("bi", (0, 0, 1.15), (.42, .42, .50), BI(), 14, 10), X))
        X = T(0, 0, z) @ Rx(k); [M(q, X) for q in ps + b]; o = join(ps, "ring%d" % i); o.name = "ring%d" % i; bake_ao(o, (), 10, 2., ground=None); q = join(b, "licht%d" % i); q.name = "licht%d" % i; teile += [o, q]
    export("lichtinsel_ring", teile)
def brocken():
    for i, (R, t, s) in enumerate(((4.2, 7., 20.), (2.8, 4.4, 31.), (3.4, 6.2, 44.))):
        ra = lambda a: R * (1 + .30 * fb(C(a) * 1.4, S(a) * 1.4, s)); ps = [fels(ra, t, s, 60, 22, lambda x, y: .35 * fb(x * .4, y * .4, s), 1.3)]; X = T(0, 0, -.2); h = (3.2, 2.4, 2.8)[i]
        ps += [tube("ma", [(0, 0, 0), (.1, 0, h * .6), (.55, 0, h), (1.15, 0, h - .1)], [.20, .15, .12, .10], KA(), 9)]; b, so = birne((1.15, 0, h - .1), .62); b.name = "birnen0"; ps.append(so); fertig("lichtbrocken%d" % i, ps, False, [b], 2., 12, None)
haupt(globals())
