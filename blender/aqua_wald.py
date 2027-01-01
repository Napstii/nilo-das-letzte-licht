"""Aquarialand, Plastikwald: dunkler Tangtunnel, Stroemungsrutsche, Anemonengrotte, Billardtisch. Masse x/y/z in Metern, y = -z im Spiel.
   Tunnel, Rutsche und Grotte liegen schon an ihrem Platz (Ursprung = Weltmitte)"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
from aqua_burg import stueck, schneide
from aqua_wege import *
import aqua_wege as wg
from mathutils.bvhtree import BVHTree
TA = lambda n: mat("tang_" + n, (.1, .5, .2), 0, .4)
B_ = lambda p: Vector((p[0], -p[2], p[1]))
def kugelschlauch(P, r, name="sl", r1=None, schritt=1.1):
    """viele Kugeln entlang einer Linie"""
    f = wg.fein(P, schritt); n = len(f); ps = []
    for i, p in enumerate(f): o = sphere(name, B_(p), (r if r1 is None else r + (r1 - r) * i / (n - 1),) * 3, Q_("gruen"), 20, 12); ps.append(o)
    return ps
def verschmolzen(ps, voxel, m, glatt=.9):
    o = join(ps, "vs"); o.data.materials.clear(); o.data.materials.append(m); mod(o, "REMESH", mode="VOXEL", voxel_size=voxel); mod(o, "SMOOTH", factor=.5, iterations=8); mod(o, "DECIMATE", ratio=glatt); return o
def hohl(wege, r, dick, voxel, mi, ma, seed, kammer=(), amp_a=.55, amp_i=.22, offen=(), red=.5, raus=None):
    """Hohler Gang entlang mehrerer Linien. offen: Linien, die das Innere nach draussen verlaengern. kammer: (Ort, Radius)"""
    a = []; i = []
    for P in wege: a += kugelschlauch(P, r + dick); i += kugelschlauch(P, r)
    for p, q in kammer: a.append(sphere("ka", B_(p), (q + dick,) * 3, ma, 24, 16)); i.append(sphere("ki", B_(p), (q,) * 3, mi, 24, 16))
    for P in offen: i += kugelschlauch(P, r)
    if raus: a += kugelschlauch(raus[:-1], 2.1 + dick); i += kugelschlauch(raus, 2.1)      # enger Ausgang, endet offen
    A = verschmolzen(a, voxel, ma, red); displace(A, amp_a, .22, seed); I = verschmolzen(i, voxel, mi, red); displace(I, amp_i, .35, seed + 3); schneide(A, I); [setattr(p, "use_smooth", True) for p in A.data.polygons]; return A
def sieb(o, innen, n, seed):
    """zufaellige Punkte auf der Flaeche: (Ort, Normale)"""
    r = random.Random(seed); P = [p for p in o.data.polygons if p.material_index == innen]; w = [p.area for p in P]; z = []
    for p in r.choices(P, w, k=n): V = [o.data.vertices[i].co for i in p.vertices]; u, v = r.random(), r.random(); (u, v) = (1 - u, 1 - v) if u + v > 1 else (u, v); z.append((V[0] + (V[1] - V[0]) * u + (V[2] - V[0]) * v, p.normal.copy()))
    return z
def klingen(punkte, l, b, farben, seed, haengt=0., steil=.6):
    """Blaetter aus der Flaeche heraus, doppelseitig, jedes acht Flaechen. Ein Netz je Farbe"""
    r = random.Random(seed); N = {c: ([], []) for c in farben}
    for o, n in punkte:
        c = r.choice(farben); v, f = N[c]; z = Vector((0, 0, 1)); t = n.cross(z); t = t.normalized() if t.length > .1 else Vector((1, 0, 0)); u = t.cross(n).normalized(); w = r.uniform(-1.1, 1.1); q = (u * C(w) + t * S(w)); s = n.cross(q).normalized(); L = l * r.uniform(.6, 1.35); B = b * r.uniform(.7, 1.25); p = o - n * .12; d = (n * steil + q * (1 - steil)).normalized(); k = len(v); m = 4
        for j in range(m + 1):
            x = j / m; br = B * (S(PI * min(1., .12 + .88 * x) ** .8) * .5 + .02); v += [p - s * br + n * br * .25, p + Vector(), p + s * br + n * br * .25]; p = p + d * (L / m); d = (d + q * .24 - n * .10 - z * haengt).normalized()
        for j in range(m):
            for i in (0, 1): a = k + j * 3 + i; f += [(a, a + 1, a + 4, a + 3)]
    R = []
    for c, (v, f) in N.items():
        if not f: continue
        o = obj("kl", v, f, c); mod(o, "SOLIDIFY", thickness=.03, offset=0, use_rim=False); R.append(o)
    return R
def verteilt(name, ps, K, dist=1.4, rays=10):
    """in Stuecke schneiden, damit nicht immer alles gezeichnet wird"""
    o = join(ps, name); bake_ao(o, rays=rays, dist=dist); wear(o); export(name, [o] + K)
def tunnel():
    vor = [tuple(2 * a - b for a, b in zip(TANG[0], TANG[1]))]; vor = [tuple(a + (b - a) * 1.0 for a, b in zip(TANG[0], vor[0])), TANG[0]]
    o = hohl([TANG, TANG_A, TANG_B], 3.1, .75, .60, A_("tangwand"), A_("tangwand"), 5, [(TANG[-1], 5.0), (TANG_A[-1], 3.6), (TANG_B[-1], 3.6), (TANG[7], 3.9)], .7, .30, [vor], .36, TANG_E)
    I = BVHTree.FromPolygons([B_(p) for p in wg.fein(TANG, 1.)], [(0, 1, 2)]); Lp = [B_(p) for W in (TANG, TANG_A, TANG_B) for p in wg.fein(W, .8)]
    def innen(p, n): q = min(Lp, key=lambda l: (l - p).length_squared); return n.dot(q - p) > 0
    P = sieb(o, 0, 2800, 7); i_ = [q for q in P if innen(*q)][:760]; a_ = [q for q in P if not innen(*q)][:1250]
    kol = o.copy(); kol.data = o.data.copy(); bpy.context.collection.objects.link(kol); mod(kol, "DECIMATE", ratio=.35); kol.name = "tunnel-colonly"
    b = klingen(a_, 2.3, .62, (TA_("gruen"), TA_("gras"), TA_("mint")), 3, .05, .55) + klingen(i_, .95, .50, (TA_("gruen"), TA_("gras")), 4, .10, .30)
    verteilt("tangtunnel", [o] + b, [kol])
def TA_(n): return Q_({"gruen": "gruen", "gras": "gras", "mint": "mint"}[n])
def grotte():
    d = [a - b for a, b in zip(GROTTE[0], GROTTE[1])]; l = math.sqrt(sum(x * x for x in d)); vor = [tuple(a + x / l * 5 for a, x in zip(GROTTE[0], d)), GROTTE[0]]
    o = hohl([GROTTE], 3.5, 1.5, .55, A_("fels"), A_("fels"), 11, [(GROTTE[-1], 5.2)], 1.5, .45, [vor], .5, GROTTE_E); sitze(o); kol = o.copy(); kol.data = o.data.copy(); bpy.context.collection.objects.link(kol); mod(kol, "DECIMATE", ratio=.4); kol.name = "grotte-colonly"
    r = random.Random(2); ps = [o]                                             # Stuetzfelsen bis in den Kies und Korallenkrusten aussen
    for k in (2, 3, 4, 5, 6): x, y, z = GROTTE[k]; s = ico((x, -z, 0), 1, A_("fels")); M(s, T(-x, z, 0)); M(s, Matrix.Diagonal((3.2, 3.0, y * .62 + 1.5, 1))); displace(s, .9, .3, k); M(s, T(x, -z, y * .30)); ps.append(s); q = s.copy(); q.data = s.data.copy(); bpy.context.collection.objects.link(q); q.name = "st%d-colonly" % k; kol = join([kol, q], "grotte-colonly")
    for p, n in sieb(o, 0, 260, 4):
        if n.z < .25: continue
        c = r.choice(("rosa", "koralle", "gelb", "lila", "tuerkis")); g = r.uniform(.22, .62); ps.append(M(sphere("kr", (0, 0, 0), (g, g, g * .5), Q_(c), 12, 7), T(*p) @ n.to_track_quat("Z", "Y").to_matrix().to_4x4()))
    verteilt("grotte", ps, [kol], 2.0)
def sitze(o):
    """Plaetze fuer die Anemonen: von der Mitte des Gangs nach aussen bis zum Fels. Schreibt tools/aqua_anemonen.json (Spielkoordinaten)"""
    B = BVHTree.FromPolygons([v.co for v in o.data.vertices], [tuple(p.vertices) for p in o.data.polygons]); f = [B_(p) for p in wg.fein(GROTTE, .5)]; L = [0.]; r = random.Random(4); R = []
    for a, b in zip(f, f[1:]): L.append(L[-1] + (b - a).length)
    for g, (s, ringe) in enumerate(((10.5, 1), (20.0, 1), (28.5, 2), (39.0, 1), (46.5, 2))):
        for k in range(ringe):
            i = min(range(len(f)), key=lambda q: abs(L[q] - s - k * 2.6)); d, sd, u = rahmen(f, i)
            for j in range(6):
                a = math.tau * (j + .5 * k) / 6 + r.uniform(-.12, .12); v = sd * C(a) + u * S(a); h = B.ray_cast(f[i], v)
                if h[0] is None: continue
                p = h[0]; R.append({"g": g, "p": [round(x, 3) for x in (p.x, p.z, -p.y)], "n": [round(x, 3) for x in (-v.x, -v.z, v.y)], "d": round((p - f[i]).length, 2)})
    import json; json.dump(R, open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools", "aqua_anemonen.json"), "w")); print("SITZE", len(R), sorted(set(q["d"] for q in R))[::6])
def vorhang():
    """ein Blatt vom Tangvorhang: Ansatz im Ursprung, zeigt nach oben (+z), breite Seite nach -y. Und die Knospe, die anzeigt, wie viel Licht fehlt"""
    n, m = 9, 4; v = []
    for j in range(n + 1):
        t = j / n; b = 1.05 * (S(PI * min(1, .10 + .90 * t) ** .7) ** .8) + .03
        for i in range(m + 1): x = (i / m - .5) * 2; v.append((x * b, .30 * t * t * 1.2 - .16 * x * x * b + .05 * S(t * 9 + x), 3.55 * t))
    o = obj("bl", v, [(j * (m + 1) + i, j * (m + 1) + i + 1, (j + 1) * (m + 1) + i + 1, (j + 1) * (m + 1) + i) for j in range(n) for i in range(m)], Q_("gras")); mod(o, "SOLIDIFY", thickness=.07, offset=0); mod(o, "SUBSURF", levels=1, render_levels=1)
    ri = tube("ri", [(0, .36 * t * t - .05, 3.5 * t) for t in np.linspace(0, .97, 9)], list(np.linspace(.11, .03, 9)), Q_("mint"), 8); q = join([o, ri], "blatt"); bake_ao(q, rays=12, dist=.6); wear(q); export("tangblatt", [q]); reset()
    st = tube("st", [(0, 0, -.5), (0, -.05, .1), (0, -.22, .34)], .07, Q_("gruen"), 10); kb = [M(sphere("kb", (0, 0, 0), (.17, .07, .30), Q_("gras"), 12, 8), T(0, -.28, .42) @ Rz(math.tau * i / 5) @ T(0, -.20, .05) @ Rx(.35)) for i in range(5)]; k = join([st] + kb, "knospe"); bake_ao(k, rays=12, dist=.4); wear(k)
    export("tangknospe", [k, sphere("licht", (0, -.28, .58), (.20, .20, .24), Q_("gelb"), 18, 12)])
def drehkreuz():
    """steht in der Rutsche: Stiel von unten bis zur Mitte, davor dreht sich ein Kreuz aus drei gepolsterten Armen um die y-Achse. Ursprung: Mitte der Rutsche"""
    fx = [tube("st", [(0, .42, -2.95), (0, .42, 0)], .16, A_("weiss"), 14), lathe("sf", [(0, 0), (.62, 0), (.55, .16), (.26, .30), (.20, .55), (0, .55)], A_("nacht"), 22, (0, .42, -2.86)), M(lathe("ax", [(0, -.25), (.24, -.25), (.24, .52), (0, .52)], A_("nacht"), 20), Rx(PI / 2)), tube("st2-colonly", [(0, .42, -2.95), (0, .42, .1)], .2, A_("weiss"), 8)]
    st = join(fx[:3], "stiel"); ar = [M(lathe("na", [(0, -.34), (.34, -.34), (.46, -.18), (.46, .18), (.34, .34), (0, .34)], A_("gelb"), 26), Rx(PI / 2))]
    for i in range(3):
        X = Ry(math.tau * i / 3); ar += [M(tube("ro", [(0, 0, .3), (0, 0, 2.35)], .10, A_("weiss"), 10), X)]
        for k in range(5): z = .62 + k * .40; ar.append(M(lathe("po", [(0, -.20), (.18, -.20), (.27, -.12), (.27, .12), (.18, .20), (0, .20)], Q_("orange" if k % 2 == 0 else "weiss"), 18, (0, 0, z)), X))
        ar.append(M(sphere("ku", (0, 0, 2.38), .20, Q_("rot"), 16, 10), X))
    ar = join(ar, "kreuz"); [(bake_ao(o, rays=14, dist=.6), wear(o)) for o in (st, ar)]; export("drehkreuz", [st, ar, fx[3]])
def ico(c, r, m, n=3): bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=n, radius=r, location=c); o = bpy.context.object; bpy.ops.object.transform_apply(location=True); o.data.materials.append(m); [setattr(p, "use_smooth", True) for p in o.data.polygons]; return o
def rahmen(P, i):
    d = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized(); s = d.cross(Vector((0, 0, 1))).normalized(); return d, s, s.cross(d).normalized()
def rutsche():
    """halboffene Wasserrutsche aus bunten Schalen mit Ringen, auf Stuetzen"""
    P = [B_(p) for p in wg.fein(RUTSCHE, 1.0)]; n = len(P); R = 2.85; F = ("orange", "gelb", "tuerkis", "pink"); ps = []; m = 18; a0, a1 = -PI * 1.03, PI * .03; je = 13; kv = []; kf = []
    for s0 in range(0, n - 1, je):                                             # Schalen: je Abschnitt eine Farbe, am Stoss ein Wulst
        s1 = min(s0 + je, n - 1); v = []; f = []
        for i in range(s0, s1 + 1):
            d, s, u = rahmen(P, i)
            for rr in (R, R + .16): v += [P[i] + (s * C(a) + u * S(a)) * rr for a in np.linspace(a0, a1, m + 1)]
        w = 2 * (m + 1)
        for j in range(s1 - s0):
            for i in range(m): a = j * w + i; f += [(a, a + 1, a + w + 1, a + w), (a + m + 1, a + w + m + 1, a + w + m + 2, a + m + 2)]
            f += [(j * w, j * w + w, j * w + w + m + 1, j * w + m + 1), (j * w + m, j * w + 2 * m + 1, j * w + w + 2 * m + 1, j * w + w + m)]
        o = obj("sh", v, f, Q_(F[(s0 // je) % 4])); ps.append(o)
        for i in (s0, s1) if s1 == n - 1 else (s0,): d, s, u = rahmen(P, i); ps.append(tube("wu", [P[i] + (s * C(a) + u * S(a)) * (R + .12) for a in np.linspace(a0, a1, 26)], .17, A_("weiss"), 8))
        for sg in (0, 1):                                                      # Handlauf oben an beiden Kanten
            q = []
            for i in range(s0, s1 + 1): d, s, u = rahmen(P, i); a = (a0, a1)[sg]; q.append(P[i] + (s * C(a) + u * S(a)) * (R + .08))
            ps.append(tube("hl", q, .13, A_("weiss"), 8))
    for i in range(3, n - 2, 6):                                                # Reifen oben herum
        d, s, u = rahmen(P, i); ps.append(tube("bu", [P[i] + (s * C(a) + u * S(a)) * (R + .08) for a in np.linspace(a1, a0 + math.tau, 20)], .075, A_("weiss"), 8))
    import aqua_common as ac                                                    # Stuetzen: senkrecht bis in den Kies, nur wo darunter keine andere Bahn liegt
    letzte = -99; L = 0.
    for i in range(6, n - 4):
        L += (P[i] - P[i - 1]).length; frei = all(abs(j - i) < 8 or q.z > P[i].z or (Vector((q.x - P[i].x, q.y - P[i].y))).length > R + 1.1 for j, q in enumerate(P))
        if L - letzte < 15 or not frei or abs(rahmen(P, i)[0].z) > .5: continue
        x, y, z = P[i]; h = float(ac.hoehe(x, -y)); letzte = L; zo = z - R - .10
        ps += [tube("st", [(x, y, h - .6), (x, y, zo - .5)], .30, A_("weiss"), 16), lathe("sf", [(0, -.4), (1.15, -.4), (1.15, .18), (.95, .42), (.42, .55), (.34, .9), (0, .9)], A_("nacht"), 26, (x, y, h)), lathe("sm", [(.30, -.25), (.44, -.25), (.44, .25), (.30, .25)], A_("gelb"), 18, (x, y, (h + zo) / 2))]; d, s, u = rahmen(P, i)
        ps.append(tube("ga", [P[i] + (s * C(a) + u * S(a)) * (R + .32) for a in np.linspace(-PI * .86, -PI * .14, 18)], .17, A_("nacht"), 10)); ps.append(tube("gb", [(x, y, zo - .6), P[i] - u * (R + .3)], .24, A_("nacht"), 12)); q = tube("s%d-colonly" % i, [(x, y, h - .6), (x, y, zo)], .32, A_("weiss"), 8); ps.append(None); K_.append(q)
    ps = [p for p in ps if p]; v = []; f = []                                   # Kollision: nur die Schale, zweiseitig
    for i in range(0, n, 2):
        d, s, u = rahmen(P, i); v += [P[i] + (s * C(a) + u * S(a)) * rr for rr in (R + .02, R + .18) for a in np.linspace(a0, a1, 9)]
    k = len(v) // 18
    for j in range(k - 1):
        for i in range(8): a = j * 18 + i; f += [(a, a + 1, a + 19, a + 18), (a + 9, a + 27, a + 28, a + 10)]
    kol = obj("schale-colonly", v, f, A_("weiss"), False); verteilt("rutsche", ps, [kol] + K_, 1.6, 12)
K_ = []
def billard():
    """Spielzeug-Billardtisch: 20 x 11 m Tuch, sechs Loecher mit Netzen, Banden, Kugeln rollen in der Ebene 1,15 ueber dem Tuch. Ursprung: Mitte des Tuchs"""
    W, H = 10., 5.5; LO = [(-W, -H), (0, -H - .25), (W, -H), (-W, H), (0, H + .25), (W, H)]; ho = D("holzrosa"); tu = A_("tuch")
    pl = box("pl", (0, 0, -.45), (2 * W + 1.2, 2 * H + 1.2, .9), tu, .02, 1); [schneide(pl, lathe("lo", [(0, -2), (1.42, -2), (1.42, 2), (0, 2)], A_("schwarz"), 32, (x, y, 0))) for x, y in LO]; ps = [pl]
    ra = []                                                                      # Holzrahmen ringsum mit Loechern an den Ecken
    for s in (-1, 1): ra += [box("rx", (0, s * (H + 1.25), -.1), (2 * W + 4.0, 1.5, 2.1), ho, .22, 4), box("ry", (s * (W + 1.25), 0, -.1), (1.5, 2 * H + 1.2, 2.1), ho, .22, 4)]
    R_ = []
    for o in ra:
        for x, y in LO: schneide(o, lathe("lo", [(0, -3), (1.50, -3), (1.50, 3), (0, 3)], A_("schwarz"), 32, (x, y, 0)))
        R_.append(o)
    ps += R_
    for x, y in LO: ps += [torus("lr", (x, y, .98), 1.52, .10, A_("messing"), 36, 8), lathe("lt", [(1.50, .92), (1.50, -1.3), (1.40, -1.3), (1.40, .92)], A_("schwarz"), 32, (x, y, 0))]; ps += [tube("nz", [(x + C(a) * 1.45, y + S(a) * 1.45, -1.2), (x + C(a + .5) * 1.30, y + S(a + .5) * 1.30, -2.0), (x + C(a + 1.0) * .75, y + S(a + 1.0) * .75, -2.9)], .035, A_("weiss"), 5) for a in np.arange(14) * math.tau / 14] + [tube("nz", [(x + C(a) * 1.45, y + S(a) * 1.45, -1.2), (x + C(a - .5) * 1.30, y + S(a - .5) * 1.30, -2.0), (x + C(a - 1.0) * .75, y + S(a - 1.0) * .75, -2.9)], .035, A_("weiss"), 5) for a in np.arange(14) * math.tau / 14] + [torus("nu", (x, y, -2.9), .75, .07, A_("messing"), 24, 6)]
    def bande(x0, x1, y, dr): q = [(x0, 0, .25), (x1, 0, .25), (x1 - .55, -.62, .72), (x0 + .55, -.62, .72), (x0, 0, .95), (x1, 0, .95)]; o = obj("ba", q, [(0, 1, 2, 3), (3, 2, 5, 4), (0, 3, 4), (1, 5, 2), (0, 4, 5, 1)], Q_("gruen"), False); mod(o, "BEVEL", width=.07, segments=2); return M(o, Rz(dr) @ T(0, y, 0))
    ps += [bande(1.75, W - 1.55, H + .55, 0), bande(-W + 1.55, -1.75, H + .55, 0), bande(1.75, W - 1.55, H + .55, PI), bande(-W + 1.55, -1.75, H + .55, PI), bande(-H + 1.55, H - 1.55, W + .55, PI / 2), bande(-H + 1.55, H - 1.55, W + .55, -PI / 2)]
    for x in (-7.5, -5, -2.5, 2.5, 5, 7.5): ps += [M(obj("di", [(0, -.16, 0), (.10, 0, 0), (0, .16, 0), (-.10, 0, 0)], [(0, 1, 2, 3)], A_("weiss"), False), T(x, s * (H + 1.35), .965)) for s in (-1, 1)]
    for x in (-1, 1):                                                             # gedrechselte Beine bis in den Kies
        for y in (-1, 1): ps.append(lathe("be", [(0, -5.2), (.62, -5.2), (.66, -4.9), (.40, -4.6), (.36, -3.9), (.60, -3.3), (.70, -2.6), (.52, -2.1), (.66, -1.7), (.78, -1.0), (0, -1.0)], ho, 28, (x * (W - 1.9), y * (H - 1.3), 0)))
    ps += [M(schrift("KUGELFISCH-BILLARD", 1.35, A_("weiss"), .03, 0, "Lobster"), Rz(q) @ T(0, -H - 2.02, -.15)) for q in (0, PI)]; K = [box("pl-colonly", (0, 0, -.45), (2 * W + 3.8, 2 * H + 3.8, .9), ho, 0, 1)] + [box("r%d-colonly" % i, c, s, ho, 0, 1) for i, (c, s) in enumerate([((0, H + 1.25, .0), (2 * W + 4, 1.5, 1.95)), ((0, -H - 1.25, .0), (2 * W + 4, 1.5, 1.95)), ((W + 1.25, 0, .0), (1.5, 2 * H + 1.2, 1.95)), ((-W - 1.25, 0, 0), (1.5, 2 * H + 1.2, 1.95))])]
    fertig("billardtisch", ps, K, (), 1.6, 14, None)
def anemonenkranz():
    """leichte Anemone fuer die Grotte: dicke Arme, wenige Flaechen. fuss bleibt, arme zieht sich ein"""
    for nr, (c1, c2, c3) in enumerate((("lila", "pink", "gelb"), ("koralle", "orange", "creme"))):
        reset(); r = random.Random(nr); fu = lathe("fu", [(1.05, -.5), (1.15, 0), (1.05, .18), (.80, .36), (.78, .62), (.92, .80), (.84, .92), (0, .88)], Q_(c1), 20); ps = []
        for k, (d, h, w, z) in enumerate(((.25, 2.25, .25, 5), (.55, 1.95, .75, 9), (.80, 1.45, 1.15, 12))):
            for i in range(z): a = math.tau * i / z + k * .3; h_ = h * r.uniform(.88, 1.1); P, q = fein_([(C(a) * d, S(a) * d, 0), (C(a) * (d + w * .3), S(a) * (d + w * .3), h_ * .55), (C(a + .15) * (d + w * .75), S(a + .15) * (d + w * .75), h_ * .9), (C(a + .25) * (d + w), S(a + .25) * (d + w), h_)], [.15, .12, .095, .085], 2); ps += [tube("te", P, q, Q_(c2), 7), sphere("ku", P[-1], .135, Q_(c3), 7, 4)]
        from aqua_tiere import teil_
        export("anemone_g%d" % nr, [teil_("fuss", [fu], dist=.6), teil_("arme", ps, (0, 0, .85), .4, 8)])
def fein_(*a):
    from traum_teile import fein as f; return f(*a)
if __name__ == "__main__": haupt(globals())
