"""Futterinsel und Kiesgarten.  blender -b --python aqua_kies.py -- insel dose hochsitz toepfe kokos muschel sardinen rennen brunnen steine pflanzen korallen ...
Vorn = -y, 1 Einheit = 1 m. Alles ist Aquariumdeko, nur viel zu gross"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
from traum_ufer import brett, schild
from traum_teile import fein
def schneide(o, *ks):
    """Loch hinein: k = Koerper, der abgezogen wird"""
    for k in ks: mod(o, "BOOLEAN", object=k, operation="DIFFERENCE", solver="EXACT"); apply(o); bpy.data.objects.remove(k)
    return o
def zyl(c, r, l, d="y", segs=40, m=None):
    """Zylinder mit Mitte c, Achse d"""
    o = lathe("zy", [(0, -l / 2), (r, -l / 2), (r, l / 2), (0, l / 2)], m or A_("ton"), segs); return M(o, T(*c) @ {"y": Rx(PI / 2), "x": Ry(PI / 2), "z": Matrix()}[d])
def torloch(x, z0, b, h, tief=6., y=-3., segs=18):
    """Rundbogen-Ausschnitt nach vorn: Breite b, Scheitel h ueber z0"""
    r = b / 2; P = [(-r, 0), (r, 0)] + [(r * C(a), h - r + r * S(a)) for a in np.linspace(0, PI, segs)]; n = len(P); v = [(x + p, y - tief / 2, z0 + q) for p, q in P] + [(x + p, y + tief / 2, z0 + q) for p, q in P]
    return obj("tl", v, [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)], A_("ton"), False)
def stiel(a, b, br=.9, d=.16, m=None):
    """Eisstiel von a nach b (Mitte), runde Enden"""
    a, b = Vector(a), Vector(b); l = (b - a).length; n = 9; P = [(l / 2 - br / 2 + br / 2 * C(t), br / 2 * S(t)) for t in np.linspace(-PI / 2, PI / 2, n)] + [(-l / 2 + br / 2 + br / 2 * C(t), br / 2 * S(t)) for t in np.linspace(PI / 2, 3 * PI / 2, n)]; k = len(P); q = lambda s, z: [(x - s * x / l * .06, y * (1 - s * .09), z) for x, y in P]
    v = q(1, -d / 2) + q(0, -d / 2 + .03) + q(0, d / 2 - .03) + q(1, d / 2); f = [tuple(range(k))[::-1], tuple(range(3 * k, 4 * k))] + [(j * k + i, j * k + (i + 1) % k, (j + 1) * k + (i + 1) % k, (j + 1) * k + i) for j in range(3) for i in range(k)]
    return M(obj("es", v, f, m or D("natur"), False), Matrix.Translation((a + b) / 2) @ (b - a).to_track_quat("X", "Z").to_matrix().to_4x4())
# ---------------------------------------------------------------- Futterinsel
def insel():
    """Korkscheibe, 26 m breit, schwimmt; 0 = Wasserspiegel. Steg aus Eisstielen nach Norden ins Wasser"""
    N = 128; R = lambda a: 13. + .55 * S(a * 3 + .6) + .30 * S(a * 7 + 2) + .12 * S(a * 17); K_ = A_("kork"); BA = Q_("braun"); r_ = random.Random(3); v, f = [], []
    pr = [(.0, .62), (.25, .64), (.5, .60), (.72, .63), (.86, .60), (.94, .56), (.985, .42), (1.0, .18), (1.0, -.35), (.985, -.72), (.93, -.95), (.5, -1.05), (0, -1.05)]
    for j, (q, z) in enumerate(pr):
        for i in range(N): a = math.tau * i / N; k = 0 if j < 5 or j > 9 else .10 * S(a * 41 + S(a * 9) * 2); rr = q * R(a) + k; v.append((C(a) * rr, S(a) * rr, z + (.05 * noise.noise(Vector((C(a) * rr * .35, S(a) * rr * .35, 2))) if j < 5 else 0)))
    f = [(j * N + i, (j + 1) * N + i, (j + 1) * N + (i + 1) % N, j * N + (i + 1) % N) for j in range(len(pr) - 1) for i in range(N)]; ps = [obj("kork", v, f, K_)]
    for i in range(66):                                                      # Rindenplatten am Rand
        a = math.tau * (i + r_.uniform(-.2, .2)) / 66; h = r_.uniform(1.0, 1.6); w = r_.uniform(1.4, 2.0); q = R(a) + r_.uniform(-.06, .10); b = box("ri", (0, 0, 0), (w, .30, h), A_("rinde"), .12, 3); displace(b, .09, 2.2, i); M(b, T(C(a) * q, S(a) * q, -.28 + r_.uniform(-.10, .10)) @ Rz(a + PI / 2) @ Ry(r_.uniform(-.08, .08))); ps.append(b)
    for q, w in ((.32, .05), (.55, .07), (.78, .06)): ps.append(ring_([(C(a) * R(a) * q * (1 + .03 * S(a * 5 + q * 9)), S(a) * R(a) * q * (1 + .03 * S(a * 5 + q * 9)), .625) for a in np.linspace(0, math.tau, 90)[:-1]], w, BA, 5))      # Jahresringe
    for i in range(7): x = (i - 3) * 1.02; ps.append(stiel((x, 9.6, .78 - .0), (x * 1.0, 18.6 - abs(i - 3) * .28, -1.05), .96, .18, D("natur")))
    for y, z in ((10.6, .74), (14.2, .01), (17.3, -.66)): ps.append(stiel((-3.7, y, z - .06), (3.7, y, z - .06), .7, .16, D("natur")))
    for s in (-1, 1): ps += [tube("po", [(s * 3.9, 10.2, .3), (s * 3.9, 10.2, 1.75)], .13, D("natur"), 12), sphere("pk", (s * 3.9, 10.2, 1.82), (.20, .20, .17), Q_("rot"), 16, 10), tube("sl", fein([(s * 3.9, 10.2, 1.6), (s * 3.95, 13.4, .72), (s * 3.9, 16.6, .62)], [.05, .05, .05], 6)[0], .05, D("creme"), 8), tube("p2", [(s * 3.9, 16.6, -.6), (s * 3.9, 16.6, .72)], .10, D("natur"), 12), sphere("pk", (s * 3.9, 16.6, .78), (.15, .15, .13), Q_("rot"), 14, 9)]
    # Anleger im Sueden: zwei Korken als Poller
    for s in (-1, 1): ps += [lathe("po", [(0, .5), (.46, .5), (.40, .62), (.36, 1.25), (.42, 1.40), (.42, 1.52), (.34, 1.58), (0, 1.58)], K_, 24, (s * 2.6 + 6.0, -10.0, 0)), torus("sl", (s * 2.6 + 6.0, -10.0, .86), .42, .055, D("creme"), 26, 8)]
    fertig("futterinsel", ps, True, (), 2.2, 18, None)
def dose():
    """Fischfutterdose als Haeuschen vom Bademeister; h 5.6, r 2.3. Tuer vorn"""
    R, H = 2.3, 5.1; G = A_("gelb"); B = A_("blau"); W_ = A_("weiss"); ps = [lathe("do", [(0, 0), (R - .06, 0), (R, .06), (R, .28), (R - .05, .34), (R - .05, H - .30), (R, H - .24), (R, H), (0, H)], B, 72), lathe("ba", [(R - .045, .70), (R - .02, .72), (R - .02, 4.28), (R - .045, 4.30)], W_, 72), lathe("st", [(R - .018, .95), (R - .008, .96), (R - .008, 1.20), (R - .018, 1.21)], A_("orange"), 72), lathe("st", [(R - .018, 3.92), (R - .008, 3.93), (R - .008, 4.06), (R - .018, 4.07)], A_("orange"), 72)]
    ps.append(lathe("de", [(0, H + .52), (1.5, H + .52), (1.7, H + .60), (R - .05, H + .60), (R + .08, H + .50), (R + .10, H + .38), (R + .10, H - .16), (R + .02, H - .18)], G, 72)); ps += [box("rf", (C(a) * (R + .11), S(a) * (R + .11), H + .10), (.05, .07, .44), G, .02, 1, Euler((0, 0, a))) for a in np.linspace(0, math.tau, 49)[:-1]]
    def rund(t, gr, z, a0, font, m, r=R + .004, kipp=0.):
        q = schrift(t, gr, m, .012, 0, font); [setattr(v, "co", Vector((S(v.co.x / r + a0) * (r - v.co.y), -C(v.co.x / r + a0) * (r - v.co.y), z + v.co.z + kipp * v.co.x))) for v in q.data.vertices]; return q
    ps += [rund("FLOCKI", 1.18, 2.95, 1.35, "LilitaOne", A_("rot")), rund("FLOCKI", 1.18, 2.95, -1.75, "LilitaOne", A_("rot")), rund("Flocken für", .40, 2.00, 1.35, "Lobster", B), rund("hungrige Fische", .40, 1.55, 1.35, "Lobster", B), rund("hungrige Fische", .46, 1.75, -1.75, "Lobster", B), rund("250 g", .30, 4.52, 1.35, "Londrina", W_)]
    # Tuer, Bullauge, Vordach, Trittstufe
    y = -R; to = box("tu", (0, y + .02, 1.28), (1.30, .16, 2.30), A_("orange"), .06, 3); ps += [to, q_((0, y - .07, .0), (1.9, .5, .16), D("natur"), .04), M(torus("gl", (0, 0, 0), .34, .07, A_("messing"), 28, 9), T(0, y - .08, 1.78) @ Rx(PI / 2)), M(lathe("gs", [(0, 0), (.32, 0), (.24, .05), (0, .08)], A_("glas_tuerkis"), 24), T(0, y - .07, 1.78) @ Rx(PI / 2)), sphere("kn", (.46, y - .13, 1.12), .08, A_("messing"), 14, 10)]
    ps += [tube("ra", [(-.74, y - .03, .15), (-.74, y - .03, 2.36), (-.60, y - .03, 2.52), (.60, y - .03, 2.52), (.74, y - .03, 2.36), (.74, y - .03, .15)], .09, A_("gelb"), 10)]
    fertig("futterdose", ps, True, (), 1.4, 18, 0.)
def hochsitz():
    """Bademeisterstuhl, Sitz auf 3.3 m, mit Sonnenschirm, Rettungsring und Regeltafel"""
    W_ = A_("weiss"); R_ = A_("rot"); ps = []; Z = 3.2
    for sx in (-1, 1):
        for y0, y1 in ((-1.35, -.62), (1.25, .60)): ps.append(tube("be", [(sx * 1.15, y0, 0), (sx * .78, y1, Z)], .095, W_, 12)); ps.append(lathe("fu", [(0, 0), (.16, 0), (.17, .10), (.12, .16)], Q_("schwarz"), 16, (sx * 1.15, y0, 0)))
        ps += [tube("st", [(sx * 1.03, -1.10, 1.0), (sx * 1.03, 1.02, 1.0)], .06, W_, 9), tube("kr", [(sx * 1.13, -1.28, .25), (sx * .86, .78, 2.6)], .045, W_, 8), tube("le", [(sx * .74, .58, Z + .1), (sx * .74, .80, Z + 1.45)], .07, W_, 10), tube("ar", [(sx * .80, .62, Z + .58), (sx * .80, -.62, Z + .58), (sx * .80, -.66, Z + .05)], .06, W_, 10)]
    for i in range(6): k = i / 6; z = .48 + i * .46; ps.append(tube("sp", [(-1.11 + .37 * z / Z, -1.35 + .73 * z / Z, z), (1.11 - .37 * z / Z, -1.35 + .73 * z / Z, z)], .055, R_ if i % 2 else W_, 9))
    for i in range(4): ps.append(q_((0, -.50 + i * .36, Z), (1.66, .32, .09), W_, .03))
    for i in range(4): ps.append(M(q_((0, 0, 0), (1.42, .07, .26), R_ if i % 2 else W_, .03), T(0, .66 + i * .05, Z + .32 + i * .30) @ Rx(-.16)))
    # Rettungsring an der Seite
    X = T(1.13, -.1, 1.75) @ Ry(PI / 2); ps.append(M(torus("rr", (0, 0, 0), .48, .15, W_, 40, 14), X)); [ps.append(M(tube("rb", [(C(a + t) * .48, S(a + t) * .48, 0) for t in np.linspace(-.28, .28, 7)], .158, R_, 14, False), X)) for a in np.arange(4) * PI / 2 + PI / 4]; ps.append(M(tube("rs", [(C(a) * .68 * (1 + .05 * S(a * 4)), S(a) * .68 * (1 + .05 * S(a * 4)), .02) for a in np.linspace(0, math.tau, 41)], .022, D("creme"), 6, False), X))
    # Schirm
    def sch(u, v): a = u * math.tau; k = a * 8 / math.tau % 1; r = 2.1 * v * (1 - .07 * 4 * k * (1 - k) * v); return (C(a) * r + .15, S(a) * r + .9, Z + 3.35 - .85 * v ** 1.8 - .04)
    ps += [tube("ss", [(.15, .92, Z - .2), (.15, .9, Z + 3.42)], .055, D("natur"), 10), sphere("sk", (.15, .9, Z + 3.44), .11, R_, 14, 10)]
    for i in range(8): ps.append(netzgitter(6, 10, lambda a, b, i=i: sch((i + a) / 8, .02 + .98 * b), R_ if i % 2 else W_))
    for q in ps[-8:]: mod(q, "SOLIDIFY", thickness=.03)
    ps += [tube("sr", [Vector(sch(i / 8, t)) + Vector((0, 0, -.05)) for t in np.linspace(.03, 1, 8)], .022, W_, 6) for i in range(8)]
    fertig("hochsitz", ps, True, (), 1.2, 16, 0.)
def regeltafel():
    ps = [tube("pf", [(s * 1.05, 0, 0), (s * 1.05, 0, 2.75)], .085, D("natur"), 11) for s in (-1, 1)] + [sphere("pk", (s * 1.05, 0, 2.80), .13, Q_("rot"), 14, 10) for s in (-1, 1)] + [q_((0, -.09, .62), (2.5, .10, 2.0), A_("weiss"), .05), q_((0, -.15, 2.18), (2.36, .03, .34), A_("blau"), .03)]
    F = lambda t, gr, x, z, m, font="Londrina": M(schrift(t, gr, m, .006, 0, font), T(x, -.172, z)); ps += [F("BADEREGELN", .36, 0, 2.35, A_("weiss"), "Bungee")]
    for i, t in enumerate(("1. Nicht rennen", "2. Nicht spritzen", "3. Nicht hupen", "4. Nicht nass werden")): q = schrift(t, .245, A_("nacht"), .005, 0, "PatrickHand"); b = [v.co.x for v in q.data.vertices]; M(q, T(-1.05 - min(b), -.145, 1.94 - i * .30)); ps.append(q)
    ps.append(tube("dr", [(-.82, -.150, .985), (-.1, -.150, 1.03), (.98, -.150, 1.015)], .018, A_("rot"), 6)); fertig("regeltafel", ps, True, (), .8, 16, 0.)
# ---------------------------------------------------------------- Tontopf-Dorf
def topfwand(Ro, Ru, h, d=.22, rand=.55, m=None, N=72, boden=True):
    """Blumentopf, richtig herum (Oeffnung oben); Rand als Wulst"""
    k = lambda z: Ru + (Ro - Ru) * z / h
    pr = [(0, 0), (Ru - .08, 0), (Ru, .08), (k(h - rand) , h - rand - .04), (Ro + .14, h - rand + .02), (Ro + .20, h - .08), (Ro + .14, h), (Ro - .04, h), (Ro - .10, h - .08), (Ro - d, h - rand), (Ru - d, d), (0, d)]; pr = [tuple(Vector(a).lerp(Vector(b), i / n)) for a, b in zip(pr, pr[1:]) for n in (max(1, round((Vector(b) - Vector(a)).length / .28)),) for i in range(n)] + [pr[-1]]; return lathe("tp", pr, m or A_("ton"), N)
def tuer_t(x, y, z, b=1.25, h=2.1, farbe="blau", yaw=0.):
    """Brettertuer mit Rundbogen, aus einem Eisstiel-Rahmen"""
    r = b / 2; X = T(x, y, z) @ Rz(yaw); ps = []; n = 5
    for i in range(n): u = -r + b * (i + .5) / n; t = h - r + math.sqrt(max(0, r * r - u * u)) ; ps.append(q_((u, 0, 0), (b / n - .025, .10, t), A_(farbe), .02))
    ps += [q_((0, -.07, zz), (b * .9, .05, .14), A_(farbe), .02) for zz in (.42, 1.35)] + [tube("ra", [(-r - .05, -.02, 0), (-r - .05, -.02, h - r)] + [(-(r + .05) * C(a), -.02, h - r + (r + .05) * S(a)) for a in np.linspace(.15, PI - .15, 12)] + [(r + .05, -.02, h - r), (r + .05, -.02, 0)], .085, D("natur"), 9), M(torus("kl", (0, 0, 0), .075, .018, A_("messing"), 16, 6), T(r * .58, -.10, h * .46) @ Rx(PI / 2))]
    return [M(o, X) for o in ps]
def fenster_t(x, y, z, r=.42, yaw=0., farbe="mint", hell=True):
    """rundes Fenster, innen brennt Licht"""
    X = T(x, y, z) @ Rz(yaw) @ Rx(PI / 2); return [M(o, X) for o in (torus("fr", (0, 0, 0), r, .085, A_(farbe), 30, 9), lathe("fg", [(0, .02), (r, .02), (0, .05)], mat("lampe_gelb", (1, .75, .35), 0, .2, 1.2) if hell else A_("glas_tuerkis"), 26), box("fk", (0, 0, .05), (r * 1.95, .05, .05), A_(farbe), .015, 1), box("fk", (0, 0, .05), (.05, r * 1.95, .05), A_(farbe), .015, 1))]
def nuggets(n, r0, r1, seed, farben=("glas_tuerkis", "glas_gruen", "glas_orange", "weiss", "himmel"), a0=0., a1=math.tau, z=0., gr=(.20, .42)):
    """Kranz aus Glasnuggets und Kieseln um einen Topf"""
    q = random.Random(seed); o = []
    for i in range(n): a = a0 + (a1 - a0) * (i + q.uniform(-.25, .25)) / n; r = q.uniform(r0, r1); s = q.uniform(*gr); b = sphere("nu", (0, 0, 0), (s, s * q.uniform(.75, 1.), s * .55), A_(farben[i % len(farben)]), 12, 8); M(b, T(C(a) * r, S(a) * r, z + s * .28) @ Rz(q.uniform(0, 3)) @ Ry(q.uniform(-.3, .3))); o.append(b)
    return o
def riss(pts, r=.018): return tube("rs", pts, r, A_("braun"), 5)
def toepfe():
    # 0: umgedrehter Topf, aus dem Abflussloch raucht es
    h = 4.5; o = topfwand(3.1, 2.15, h); M(o, T(0, 0, h) @ Rx(PI)); R = lambda z: 3.1 - .95 * z / h; schneide(o, torloch(0, .0, 1.34, 2.25, 3., -3.1), zyl((2.55, -1.0, 2.0), .46, 2.2, "x"), zyl((-2.55, -1.0, 2.0), .46, 2.2, "x")); ps = [o]
    ps += tuer_t(0, -R(1.0) - .02, .02, 1.26, 2.16, "blau") + fenster_t(2.66, -1.0, 2.0, .46, PI / 2 - .36) + fenster_t(-2.66, -1.0, 2.0, .46, -PI / 2 + .36) + fenster_t(0, -R(3.35) - .05, 3.35, .38)
    ps += [lathe("sc", [(.62, h - .03), (.64, h + .05), (.48, h + .10), (.46, h + .95), (.56, h + 1.02), (.56, h + 1.16), (.40, h + 1.18), (.38, h + .2)], A_("kupfer"), 30), q_((0, -3.5, 0), (1.9, 1.0, .14), D("natur"), .04)] + nuggets(26, 3.45, 3.75, 1, a0=-PI / 2 + .42, a1=1.5 * PI - .42); ps.append(torus("bn", (0, 0, 2.95), R(2.95) + .01, .05, A_("weiss"), 72, 6)); ps.append(torus("bn", (0, 0, 2.75), R(2.75) + .01, .03, A_("tuerkis"), 72, 6))
    fertig("topfhaus0", ps, True, (), 1.6, 18, 0.)
    # 1: liegender Topf, halb im Kies, vorn offen mit Veranda
    h = 5.4; o = topfwand(2.75, 1.9, h, .24, .6); M(o, T(0, 2.2, 1.75) @ Rx(PI / 2 - .10)); ps = [o]; z = .58
    ps += [q_((0, -.3 - i * .46, z - .12), (4.3 if i < 7 else 4.6, .42, .12), D("natur"), .03) for i in range(-3, 9)] + [tube("pf", [(s * 2.05, -3.9, -.2), (s * 2.05, -3.9, 3.35)], .09, D("natur"), 11) for s in (-1, 1)]
    ps += [tube("bl", [(-2.3, -3.9, 3.35), (2.3, -3.9, 3.35)], .10, D("natur"), 11)] + [tube("gl", [(s * 2.05, -3.9, z + .85), (s * 1.0, -3.9, z + .85)], .055, D("natur"), 9) for s in (-1, 1)] + [tube("gs", [(s * x, -3.9, z), (s * x, -3.9, z + .85)], .04, D("natur"), 8) for s in (-1, 1) for x in (1.0, 1.35, 1.7)]
    def mark(u, v): x = -2.5 + 5.0 * u; return (x, -3.95 + 1.35 * v, 3.45 + .95 * v - .10 * S(u * PI * 10) * (1 - v) * .4)
    ps += [(lambda q: (mod(q, "SOLIDIFY", thickness=.03), q)[1])(netzgitter(4, 6, lambda u, v, i=i: mark((i + u) / 10, v), Q_("rot" if i % 2 else "creme"))) for i in range(10)]
    ps += [M(lathe("li", [(.0, .0), (.16, .02), (.20, .18), (.14, .34), (.05, .38), (0, .38)], mat("lampe_gelb", (1, .75, .35), 0, .2, 1.2), 18), T(0, -2.0, 3.28)), tube("lk", [(0, -2.0, 3.66), (0, -2.0, 4.1)], .02, A_("schwarz"), 6)]
    ps += [lathe("ti", [(0, 0), (.42, 0), (.40, .08), (.09, .14), (.09, .66), (.66, .70), (.70, .76), (.66, .82), (0, .82)], A_("mint"), 28, (.95, -.6, z)), lathe("ta", [(0, 0), (.12, 0), (.14, .16), (.11, .16), (.10, .04), (0, .04)], A_("rosa"), 16, (.85, -.72, z + .82)), M(torus("th", (0, 0, 0), .06, .018, A_("rosa"), 14, 6), T(1.0, -.72, z + .90) @ Rx(PI / 2))] + nuggets(18, 3.0, 3.5, 2, a0=.3, a1=PI - .3, z=.0)
    fertig("topfhaus1", ps, True, (), 1.6, 18, 0.)
    # 2: Rathaus: drei Toepfe uebereinander, oben eine Armbanduhr
    ps = []; z = 0.
    for Ro, Ru, hh in ((3.5, 2.7, 3.6), (2.75, 2.1, 3.1), (2.1, 1.5, 2.6)):
        o = topfwand(Ro, Ru, hh, .24, .5); M(o, T(0, 0, z + hh) @ Rx(PI))
        if z == 0: schneide(o, torloch(0, 0, 1.9, 2.72, 3., -3.4))
        ps.append(o); z += hh - .02
    ps += tuer_t(0, -3.40, .02, 1.82, 2.62, "rot") + [box("mi", (0, -3.47, 1.32), (.07, .05, 2.5), A_("schwarz"), .01, 1), M(torus("k2", (0, 0, 0), .075, .018, A_("messing"), 16, 6), T(-.16, -3.50, 1.2) @ Rx(PI / 2)), M(torus("k2", (0, 0, 0), .075, .018, A_("messing"), 16, 6), T(.16, -3.50, 1.2) @ Rx(PI / 2))] + [q_((0, -3.75, 0), (3.2, 1.3, .16), D("natur"), .04), q_((0, -4.1, -.02), (3.8, 1.3, .08), D("natur"), .03)]
    for s in (-1, 1): ps += fenster_t(s * 1.85, -2.42, 1.9, .40, s * .66) + fenster_t(s * 1.12, -2.28, 5.0, .36, s * .46, "gelb"); ps += [lathe("sb", [(.0, .0), (.30, 0), (.34, .30), (.26, .30), (.24, .1), (0, .1)], A_("ton"), 20, (s * 1.9, -3.75, .16)), sphere("sp", (s * 1.9, -3.75, .70), (.36, .36, .34), Q_("gras"), 16, 12)]
    X = T(0, -1.98, 7.85) @ Rx(PI / 2); ps += [M(lathe("uh", [(0, 0), (1.0, 0), (1.05, .05), (1.05, .28), (.96, .36), (.90, .34)], A_("messing"), 48), X), M(lathe("uz", [(0, .30), (.92, .30), (0, .31)], A_("weiss"), 48), X), box("z1", (0, -2.32, 8.10), (.07, .03, .52), A_("nacht"), .01, 1), M(box("z2", (0, 0, .33), (.06, .03, .70), A_("nacht"), .01, 1), T(0, -2.335, 7.85) @ Ry(1.9)), sphere("zk", (0, -2.35, 7.85), .07, A_("rot"), 12, 8)] + [M(box("zs", (0, 0, .78), (.05 if i % 3 else .09, .02, .14), A_("nacht"), .01, 1), T(0, -2.305, 7.85) @ Ry(PI / 6 * i)) for i in range(12)]
    ps += [M(box("ub", (0, 0, s * 1.55), (.95, .10, 1.2), Q_("braun"), .04, 2), T(0, -1.86 + (.10 if s > 0 else -.22), 7.85) @ Rx(.18 if s > 0 else .24)) for s in (-1, 1)]
    ps += [lathe("dh", [(1.56, z - .03), (1.72, z + .05), (1.1, z + .62), (.45, z + 1.25), (.12, z + 1.6), (0, z + 1.65)], Q_("koralle"), 40), tube("fm", [(0, 0, z + 1.5), (0, 0, z + 3.1)], .045, A_("messing"), 9), sphere("fk", (0, 0, z + 3.15), .10, A_("messing"), 12, 8)]
    f = netzgitter(12, 4, lambda u, v: (.05 + 1.5 * u, .12 * S(u * 6) * u, z + 2.35 + .62 * v * (1 - .12 * u) + .05 * S(u * 5)), A_("tuerkis")); mod(f, "SOLIDIFY", thickness=.02); ps.append(f); ps.append(schild("RATHAUS", 2.6, .62, (0, -3.35, 3.35), "blau", "creme", "Rye", .40)); ps += nuggets(28, 3.85, 4.2, 3, a0=-PI / 2 + .55, a1=1.5 * PI - .55)
    fertig("rathaus", [p for q in ps for p in (q if isinstance(q, list) else [q])], True, (), 2., 18, 0.)
    # 3: zerbrochener Topf: Scherben als Treppe, Haelfte steht noch
    h = 3.9; o = topfwand(2.6, 1.8, h); M(o, T(0, 0, h) @ Rx(PI)); sc = box("sn", (2.9, -1.2, 3.5), (5.0, 6.5, 4.2), A_("ton"), 0); displace(sc, .01, 1., 1); M(sc, T(2.9, -1.2, 3.5) @ Ry(.62) @ Rz(.2) @ T(-2.9, 1.2, -3.5)); schneide(o, sc, torloch(-.9, 0, 1.2, 2.0, 2.4, -2.5)); ps = [o]
    ps += tuer_t(-.9, -2.26, .02, 1.12, 1.94, "gruen", -.36) + fenster_t(-2.34, .2, 1.9, .38, -PI / 2, "gelb")
    for x, y, zz, a, b_, r in ((2.9, -1.4, .10, .2, .18, 1.25), (3.3, .9, .12, 1.9, -.2, 1.0), (1.4, -2.95, .06, 3.9, .1, .8)):
        n = 7; P = [(r * (.72 + .36 * ((i * 37) % 10) / 10) * C(math.tau * i / n), r * (.72 + .36 * ((i * 53) % 10) / 10) * S(math.tau * i / n)) for i in range(n)]; v = [(px, py, .10 * (px * px + py * py) / r * -.5 + s * .18) for s in (0, 1) for px, py in P]; q = obj("sb", v, [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)], A_("ton"), False); ps.append(M(q, T(x, y, zz) @ Rz(a) @ Ry(b_)))
    ps += nuggets(16, 2.95, 3.2, 4, a0=.2, a1=PI + .6); fertig("topfhaus2", ps, True, (), 1.5, 18, 0.)
def kokos():
    """halbe Kokosnuss mit Loch, Fasern stehen ab"""
    R = 2.9; o = lathe("ko", [(R, 0), (R * .985, .7), (R * .90, 1.5), (R * .70, 2.25), (R * .40, 2.72), (0, 2.88), (0, 2.66), (R * .38, 2.50), (R * .64, 2.05), (R * .83, 1.35), (R * .91, .65), (R * .925, 0), (R, 0)], A_("kokos"), 96); weld(o, .001); displace(o, .05, 3., 2); schneide(o, torloch(0, -.3, 1.9, 2.0, 3., -2.8)); ps = [o]; r = random.Random(7)
    for i in range(420):
        a = r.uniform(0, math.tau); e = math.asin(r.uniform(.04, .97)); n = Vector((C(a) * C(e), S(a) * C(e), S(e))); p = Vector((n.x * R, n.y * R, n.z * 2.88)); t = Vector((-S(a), C(a), 0)) * r.uniform(-1, 1) + Vector((0, 0, 1)).cross(n).cross(n) * r.uniform(-1, 1)
        if abs(p.x) < 1.15 and p.y < 0 and p.z < 1.9: continue
        t.normalize(); l = r.uniform(.25, .6); ps.append(tube("fa", [p - n * .03, p + t * l * .5 + n * .05, p + t * l + n * r.uniform(-.02, .10)], [.018, .014, .005], A_("braun") if i % 3 else D("natur"), 4))
    ps += [torus("rw", (0, 0, .02), R * .96, .07, A_("creme"), 60, 7), q_((0, -3.2, 0), (1.9, 1.1, .10), D("natur"), .03)]; ps += [M(sphere("bw", (0, 0, 0), .22, mat("lampe_gelb", (1, .75, .35), 0, .2, 1.2), 14, 10), T(0, -.6, 2.1)), tube("bk", [(0, -.6, 2.3), (0, -.6, 2.75)], .02, A_("schwarz"), 5)] + nuggets(14, 3.2, 3.6, 8, a0=-.9, a1=PI + .9)
    fertig("kokoshaus", ps, True, (), 1.4, 18, 0.)
# ---------------------------------------------------------------- Muscheln, Dose, Rennen
def muschel():
    """Riesenmuschel, 3.6 m breit. Scharnier hinten im Ursprung (y = 0), offen nach vorn. Netze: unten (fest), oben (klappt um x)"""
    W_, TI, N, J = 1.8, 3.0, 90, 14
    def schale(s, m, dick):
        """s = +1 Deckel, -1 Wanne: sieben Rippen, gewellter Rand"""
        def p(u, v, innen=0.):
            a = (u - .5) * 2.; rip = C(a * 7 * PI); rr = v * (1 + .075 * rip * v ** 2); x = W_ * S(a * 1.38) * rr * (1 if v else 0); y = -TI * (.5 + .5 * C(a * 1.75)) * rr * .98 - .0
            h = .95 * (1 - (v ** 2.2)) * S(min(1, v * 3.2) * PI / 2) * (1 - .55 * abs(a) ** 2.5) + .10 * rip * v * (1 - v * .35) + .10 * (1 - v)
            return (x * (1 - innen * .05), y * (1 - innen * .05), s * (h - innen * dick + .02) + .55 - (.0 if s > 0 else 0))
        v, f = [], []
        for q in (0, 1):
            for j in range(J + 1):
                for i in range(N + 1): v.append(p(i / N, j / J, q))
        K = (N + 1); M_ = (J + 1) * K
        for j in range(J):
            for i in range(N): a = j * K + i; f += [(a, a + 1, a + K + 1, a + K) if s < 0 else (a, a + K, a + K + 1, a + 1), (M_ + a, M_ + a + K, M_ + a + K + 1, M_ + a + 1) if s < 0 else (M_ + a, M_ + a + 1, M_ + a + K + 1, M_ + a + K)]
        f += [(J * K + i, J * K + i + 1, M_ + J * K + i + 1, M_ + J * K + i) if s < 0 else (J * K + i, M_ + J * K + i, M_ + J * K + i + 1, J * K + i + 1) for i in range(N)]
        o = obj("sc", v, f, m); return o, p
    for nr, (c1, c2) in enumerate((("rosa", "pink"), ("tuerkis", "blau"), ("lila", "pink"))):
        reset(); lo, p = schale(-1, A_(c1), .16); ps = [lo, lathe("so", [(0, 0), (1.15, 0), (1.05, .10), (.75, .22), (0, .22)], A_("weiss"), 30, (0, -1.35, -.36))]
        def lip(u, v): q = Vector(p(u, .62 + .36 * v, 1.)); a = (u - .5) * 2; return (q.x, q.y, .50 + .16 * S(a * 21) * S(PI * min(1, v * 1.1)) * .8 - .30 * (1 - v) + .05)
        g = netzgitter(120, 6, lip, Q_(c2)); mod(g, "SOLIDIFY", thickness=.07); ps.append(g); ps += [sphere("ki", (0, -1.35, .02), (1.02, .92, .34), Q_("koralle"), 32, 18), sphere("mu", (0, -1.38, .34), (.46, .42, .12), Q_(c2), 24, 12)]
        e = join(ps, "unten"); bake_ao(e, dist=1., rays=20); wear(e); e.name = "unten"
        hi, p = schale(1, A_(c1), .16); qs = [hi, M(lathe("sa", [(0, 0), (.16, 0), (.17, .05), (.13, .07), (0, .07)], Q_("weiss"), 20), T(0, -1.4, 1.40))]; d = join(qs, "oben"); bake_ao(d, dist=1., rays=20); wear(d); d.name = "oben"; [setattr(v.co, "z", v.co.z - .55) for v in d.data.vertices]; d.location = (0, 0, .55); export("riesenmuschel%d" % nr, [e, d])
    reset(); o = sphere("pe", (0, 0, 0), .30, A_("perle"), 28, 18); bake_ao(o, rays=6, dist=.1); wear(o); export("perle", [o])
def sardinen():
    """Oelsardinendose, 8 m lang, Deckel halb aufgerollt; Oeffnung oben, vorn das Etikett.  Dazu die Sardine als Blechfisch mit Gelenk"""
    L_, B_, H = 8.4, 5.2, 2.3; U = lambda o, z: [(x, y, z) for x, y in umriss(L_, B_, 4.2, 72, o)]; n = 72; BL_ = A_("alu"); v = U(0, 0) + U(.06, .05) + U(0, .14) + U(0, H - .16) + U(.10, H - .08) + U(.10, H) + U(-.12, H) + U(-.12, .16); f = [tuple(range(n))[::-1], tuple(range(7 * n, 8 * n))] + [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(7) for i in range(n)]; ps = [obj("do", v, f, BL_)]
    v = U(.012, .32) + U(.012, H - .34); ps.append(obj("et", v, [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)], A_("gelb"))); v = U(.018, .40) + U(.018, .62); ps.append(obj("es", v, [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)], A_("rot")))
    for s in (-1, 1): q = schrift("ÖLSARDINEN", .92, A_("blau"), .012, 0, "Rye"); ps.append(M(q, T(0, -B_ / 2 - .03, 1.18))) if s < 0 else ps.append(M(q, Rz(PI) @ T(0, -B_ / 2 - .03, 1.18)))
    # Deckel: liegt hinten noch dran und rollt sich auf
    x0 = 1.5; W_ = 4.5; k = 36; P = [(L_ / 2 - .5 - i * .28, H + .02) for i in range(9)]; cx, cz = P[-1][0] - .0, H + .62; P += [(cx - (.60 - .012 * i) * S(i * .30), cz - (.60 - .012 * i) * C(i * .30)) for i in range(1, 30)]; m_ = len(P)
    d = obj("dk", [(x, y, z) for y in (-W_ / 2, W_ / 2) for x, z in P], [(i, i + 1, m_ + i + 1, m_ + i) for i in range(m_ - 1)], BL_); mod(d, "SOLIDIFY", thickness=.05); ps.append(d)
    ps += [tube("ks", [(cx - .1, -W_ / 2 - .5, cz), (cx - .1, W_ / 2 + .5, cz)], .11, A_("messing"), 12), tube("kg", [(cx - .1, W_ / 2 + .5, cz), (cx - .5, W_ / 2 + .9, cz + .5), (cx - .1, W_ / 2 + 1.0, cz + 1.05), (cx + .3, W_ / 2 + .9, cz + .5), (cx - .1, W_ / 2 + .5, cz)], .11, A_("messing"), 12), q_((0, 0, .17), (L_ - .5, B_ - .5, .05), Q_("gelb"), .02)]
    fertig("sardinendose", ps, True, (), 1.8, 18, 0.)
    for nr, fa in enumerate(("blau", "tuerkis")):
        reset(); pr = lambda t: .30 * S(PI * min(1, t * 1.05) ** .72) ** .8 + .015; n = 26; m = 18; v = []
        for j in range(n + 1): t = j / n; r = pr(t); v += [(C(a) * r * .55, -.95 + 1.9 * t, S(a) * r * 1.05) for a in np.linspace(0, math.tau, m + 1)[:-1]]
        def farb(j, i): a = math.tau * (i + .5) / m; return 0 if S(a) > .35 else 1
        o = obj("ko", v, [tuple(range(m))[::-1], tuple(range(n * m, (n + 1) * m))] + [(j * m + i, j * m + (i + 1) % m, (j + 1) * m + (i + 1) % m, (j + 1) * m + i) for j in range(n) for i in range(m)], A_(fa)); o.data.materials.append(A_("silber")); [setattr(p_, "material_index", 1) for p_ in o.data.polygons if S(math.atan2(p_.center.z / 1.05, p_.center.x / .55)) < .30]
        ko = [o] + [sphere("au", (s * .135, -.66, .07), (.045, .10, .10), A_("weiss"), 16, 12) for s in (-1, 1)] + [sphere("pu", (s * .168, -.68, .07), (.020, .055, .055), A_("schwarz"), 12, 8) for s in (-1, 1)] + [tube("mu", [(-.06, -.90, -.06), (0, -.945, -.04), (.06, -.90, -.06)], .018, A_("rot"), 6), torus("kr", (0, -.42, 0), .262, .016, A_(fa), 22, 6, Euler((PI / 2, 0, 0)))]
        fl = lambda P, m_: (lambda q: (mod(q, "SOLIDIFY", thickness=.025, offset=0), q)[1])(obj("fl", P, [tuple(range(len(P)))], m_, False)); ko += [fl([(0, -.25, .26), (0, .02, .52), (0, .32, .44), (0, .38, .24)], A_(fa)), fl([(0, .10, -.28), (0, .30, -.46), (0, .42, -.24)], A_(fa))] + [M(fl([(0, 0, 0), (s * .26, .22, -.10), (s * .10, .26, -.05)], A_("silber")), T(s * .14, -.28, -.10)) for s in (-1, 1)]
        for i in range(5): ko.append(tube("sl", [(s * (.17 - .010 * i) , -.25 + i * .17 + .05 * abs(z_), z_ * .16 + .02) for s in (1,) for z_ in (-1, 0, 1)], .008, A_("blau"), 4)); ko.append(tube("sl", [(-(.17 - .010 * i), -.25 + i * .17 + .05 * abs(z_), z_ * .16 + .02) for z_ in (-1, 0, 1)], .008, A_("blau"), 4))
        a = join(ko, "koerper"); bake_ao(a, dist=.4, rays=18); wear(a); a.name = "koerper"; sw = join([fl([(0, 0, .06), (0, .26, .36), (0, .46, .42), (0, .34, .0), (0, .46, -.42), (0, .26, -.36), (0, 0, -.06)], A_(fa)), lathe("gk", [(0, -.10), (.045, -.10), (.045, .10), (0, .10)], A_("messing"), 12)], "schwanz"); bake_ao(sw, dist=.3, rays=10); wear(sw); sw.name = "schwanz"; sw.location = (0, .90, 0); export("sardine%d" % nr, [a, sw])
def rennen():
    """Startbogen aus Schwimmnudeln, Rennring (Tauchring mit Pfeilen), Siegerpodest"""
    def karo(x0, x1, z0, z1, nx, nz, y): return [q_((x0 + (x1 - x0) * (i + .5) / nx, y, z0 + (z1 - z0) * j / nz), ((x1 - x0) / nx, .05, (z1 - z0) / nz), A_("schwarz" if (i + j) % 2 else "weiss"), 0) for i in range(nx) for j in range(nz)]
    Q = [(-5.2, 0, z) for z in np.linspace(0, 4.4, 16)] + [(-5.2 * C(a), 0, 4.6 + 2.6 * S(a)) for a in np.linspace(0, PI, 44)] + [(5.2, 0, z) for z in np.linspace(4.4, 0, 16)]; ps = []
    L = [0]; [L.append(L[-1] + (Vector(b) - Vector(a)).length) for a, b in zip(Q, Q[1:])]
    k = 0; a = 0
    while a < len(Q) - 1:
        e = a + 1
        while e < len(Q) - 1 and L[e] - L[a] < 1.35: e += 1
        ps.append(tube("nu", Q[a:e + 1], .36, Q_("rot" if k % 2 else "weiss"), 18)); a = e; k += 1
    ps += karo(-4.3, 4.3, 4.35, 5.65, 14, 2, -.02) + [q_((0, 0, 4.28), (8.7, .12, .09), A_("gelb"), .02), q_((0, 0, 5.64), (8.7, .12, .09), A_("gelb"), .02), M(schrift("START", .95, A_("gelb"), .05, 0, "Bungee"), T(0, -.10, 5.02)), M(schrift("ZIEL", .95, A_("gelb"), .05, 0, "Bungee"), Rz(PI) @ T(0, -.10, 5.02))]
    ps += [q_((0, -.045, 4.60), (4.6, .06, .84), A_("rot"), .04), q_((0, .045, 4.60), (4.6, .06, .84), A_("rot"), .04)] + [lathe("ge", [(0, 0), (.95, 0), (.98, .10), (.90, .40), (.42, .52), (0, .52)], A_("gelb"), 32, (s * 5.2, 0, 0)) for s in (-1, 1)]; fertig("startbogen", ps, True, (), 1.5, 16, 0.)
    reset(); R = 2.7; ps = [tube("ri", [(C(a) * R, 0, S(a) * R) for a in np.linspace(i * PI / 6 + .0, (i + 1) * PI / 6, 7)], .17, Q_("gelb" if i % 2 else "blau"), 14, False) for i in range(12)]; o = join(ps, "ring"); bake_ao(o, dist=.5, rays=12); wear(o); o.name = "ring"
    ge = [M(obj("pf", [(-.34, 0, -.30), (.12, 0, 0), (-.34, 0, .30), (-.16, 0, 0)], [(0, 1, 3), (1, 2, 3)], mat("neon_tuerkis", (0, .7, 1), 0, .2, 2.), False), T(C(a) * R, -.22, S(a) * R) @ Ry(-a - PI / 2) @ T(0, 0, 0)) for a in np.arange(12) * PI / 6 + PI / 12]; [mod(q, "SOLIDIFY", thickness=.05) for q in ge]; g = join(ge, "neon_pfeile"); ca = g.data.color_attributes.new("Color", "BYTE_COLOR", "POINT"); ca.data.foreach_set("color", [1.] * len(g.data.vertices) * 4); export("rennring", [o, g])
def brunnen():
    """Steigrohr vom Bodenfilter: dickes Rohr mit Gitterrand, schaut aus dem Kies"""
    ps = [lathe("ro", [(2.55, -2.2), (2.55, 1.35), (2.75, 1.40), (2.80, 1.55), (2.75, 1.70), (2.35, 1.70), (2.28, 1.60), (2.28, -2.2)], A_("gruen"), 56)] + [torus("rr", (0, 0, z), 2.57, .07, A_("gruen"), 56, 8) for z in (.15, .55, .95)]
    ps += [lathe("sb", [(0, 0), (.10, 0), (.10, .06), (.06, .10), (0, .10)], A_("alu"), 6, (C(a) * 2.55, S(a) * 2.55, 1.69)) for a in np.arange(10) * math.tau / 10]; ps += nuggets(24, 2.95, 3.4, 11, z=-.02); fertig("brunnenrohr", ps, True, (), 1.5, 16, None)
# ---------------------------------------------------------------- Steine, Korallen, Pflanzen
def steine():
    r = random.Random(5)
    for i, (n, g) in enumerate(((3, 1.0), (5, .75), (2, 1.5), (7, .5))):      # Kieselhaufen
        reset(); ps = []
        for k in range(n): a = k * 2.4 + i; d = g * (0 if k == 0 else 1.25 + .15 * k); s = g * r.uniform(.6, 1.1); o = sphere("st", (0, 0, 0), (s, s * r.uniform(.72, 1.), s * r.uniform(.5, .7)), A_(("grau", "creme", "himmel", "tuerkis", "rosa", "weiss", "lila")[(k + i * 2) % 7]), 22, 14); displace(o, s * .07, 1.1 / s, k + i * 9); M(o, T(C(a) * d, S(a) * d, s * .30) @ Rz(r.uniform(0, 6)) @ Ry(r.uniform(-.2, .2))); ps.append(o)
        fertig("kiesel%d" % i, ps, True, (), 1.2, 14, 0.)
    for i, c in enumerate(("glas_tuerkis", "glas_gruen", "glas_orange")):      # grosse Glasnuggets
        reset(); ps = []
        for k in range(3): a = k * 2.1 + i * .7; d = 0 if k == 0 else 1.5; s = (1.15, .8, .6)[k]; o = lathe("nu", [(0, 0), (s * .8, 0), (s, s * .12), (s * .97, s * .26), (s * .75, s * .46), (s * .4, s * .57), (0, s * .6)], A_(c), 30); displace(o, .03, 1.2, k); ps.append(M(o, T(C(a) * d, S(a) * d, .0)))
        fertig("nugget%d" % i, ps, True, (), 1., 12, 0.)
    reset()                                                                  # Felsbogen aus Giessharz
    P, q = fein([(-4.4, 0, -.6), (-4.0, .2, 2.6), (-2.3, 0, 5.2), (.4, -.2, 5.9), (2.8, .1, 4.5), (3.9, 0, 2.0), (4.2, .2, -.6)], [1.7, 1.45, 1.10, .95, 1.10, 1.35, 1.8], 5); o = tube("fe", P, q, A_("fels"), 26); displace(o, .55, .55, 3); displace(o, .18, 1.6, 8); ps = [o]
    fertig("felsbogen", ps, True, (), 2.5, 16, 0.)
    for i in range(2):                                                       # Wurzelholz
        reset(); ps = []
        for k in range(5 + i): a = k * math.tau / (5 + i) + i; l = r.uniform(2.2, 4.2); h = r.uniform(.6, 2.6); P, q = fein([(0, 0, .5 + .2 * k % 1), (C(a) * l * .35, S(a) * l * .35, .7 + h * .5), (C(a + .3) * l * .75, S(a + .3) * l * .75, h), (C(a + .1) * l, S(a + .1) * l, h * (1.25 if k % 2 else .2))], [.62, .42, .26, .07], 5); o = tube("wu", P, q, A_("rinde"), 14); displace(o, .12, 1.1, k); ps.append(o)
        o = sphere("kn", (0, 0, .4), (1.0, .9, .8), A_("rinde"), 24, 16); displace(o, .25, .9, 4 + i); ps.append(o); fertig("wurzel%d" % i, ps, True, (), 1.6, 14, 0.)
    reset(); ps = []                                                         # Amphore, halb im Kies
    ps = [M(o, T(0, 0, .55) @ Rx(1.15) @ Rz(.5)) for o in (topf_amphore())]; fertig("amphore", ps, True, (), 1.2, 16, 0.)
def topf_amphore(): return [lathe("am", [(0, -1.9), (.22, -1.88), (.30, -1.6), (.72, -.9), (1.02, 0), (.98, .7), (.62, 1.3), (.34, 1.65), (.32, 2.1), (.50, 2.3), (.52, 2.42), (.40, 2.44), (.24, 2.2), (.24, 1.7), (.5, 1.25), (.84, .6), (.88, 0), (0, -1.2)], A_("ton"), 48), torus("ab", (0, 0, .35), 1.02, .05, A_("blau"), 48, 7), torus("ab", (0, 0, .15), 1.03, .03, A_("blau"), 48, 6)] + [tube("ah", fein([(s * .34, 0, 2.05), (s * .95, 0, 1.95), (s * 1.02, 0, 1.3), (s * .80, 0, 1.02)], [.09, .10, .10, .08], 5)[0], .095, A_("ton"), 11) for s in (-1, 1)]
def korallen():
    """Plastikkorallen mit Steckfuss, wie auf dem Poster an der Rueckwand"""
    r = random.Random(21)
    def fuss(R): return lathe("fu", [(0, 0), (R, 0), (R * 1.03, .06), (R * .9, .16), (R * .35, .22), (0, .24)], A_("grau"), 26)
    for i, c in enumerate(("koralle", "pink", "orange")):                    # Astkoralle
        reset(); ps = [fuss(.9)]
        def ast(p, d, l, q, t):
            e = p + d * l; m = (p + e) / 2 + Vector((r.uniform(-1, 1), r.uniform(-1, 1), 0)) * l * .10; P, s = fein([p, m, e], [q, q * .86, q * .70], 4); ps.append(tube("as", P, s, Q_(c), 9)); ps.append(sphere("ku", e, q * .80, Q_("creme") if t == 0 else Q_(c), 9, 6))
            if t: [ast(e, (d + Vector((C(a + t), S(a + t) * .55, .28)) * .62).normalized(), l * r.uniform(.68, .86), q * .68, t - 1) for a in np.arange(3 if t > 1 else 2) * 2.2 + r.uniform(0, 3)]
        for k in range(3): a = k * 2.1 + i; ast(Vector((C(a) * .25, S(a) * .2, .1)), Vector((C(a) * .35, S(a) * .25, 1)).normalized(), 1.15 + .2 * i, .17, 3)
        fertig("koralle%d" % i, ps, False, (), 1., 12, 0.)
    for i, c in enumerate(("lila", "gelb")):                                 # Faecherkoralle: Netz aus Adern
        reset(); ps = [fuss(.7)]; n = 9
        for k in range(n): a = -1.05 + 2.1 * k / (n - 1); h = 3.4 * (1 - .18 * abs(a)); P = [(S(a * t ** .8) * h * t, .10 * S(t * 4 + k), .1 + C(a * t ** .8) * h * t) for t in np.linspace(0, 1, 12)]; ps.append(tube("fa", P, list(np.linspace(.09, .025, 12)), Q_(c), 7))
        for t in np.linspace(.22, .97, 11): ps.append(tube("fq", [(S(a * t ** .8) * 3.4 * (1 - .18 * abs(a)) * t, .10 * S(t * 4 + (a + 1.05) / 2.1 * 8), .1 + C(a * t ** .8) * 3.4 * (1 - .18 * abs(a)) * t + .05 * S(a * 14)) for a in np.linspace(-1.05, 1.05, 26)], .030, Q_(c), 5))
        fertig("faecher%d" % i, ps, False, (), .8, 10, 0.)
    for i, c in enumerate(("gras", "rosa")):                                 # Hirnkoralle
        reset(); o = sphere("hi", (0, 0, .35), (1.7, 1.5, 1.15), Q_(c), 72, 48)
        for v in o.data.vertices: q = v.co; w = noise.noise(q * 1.6 + Vector((i * 7, 0, 0))) * 9; d = .075 * S(w * 2.2); n_ = (q - Vector((0, 0, .35))).normalized(); q += n_ * d; q.z = max(q.z, -.05)
        fertig("hirn%d" % i, [o], True, (), .25, 20, 0.)
    for i, c in enumerate(("blau", "orange", "lila")):                       # Roehrenschwamm
        reset(); ps = [fuss(1.)]
        for k in range(6): a = k * 1.05 + i; d = 0 if k == 0 else .62; h = r.uniform(1.1, 2.6) * (1.25 if k == 0 else 1); q = r.uniform(.26, .40); o = lathe("ro", [(q * .7, 0), (q * .85, h * .3), (q * 1.0, h * .7), (q * 1.12, h * .96), (q * 1.1, h), (q * .88, h), (q * .72, h * .9), (q * .6, h * .4), (0, h * .38)], Q_(c), 20); displace(o, .04, 2., k); ps.append(M(o, T(C(a) * d, S(a) * d, .1) @ Rz(a) @ Ry(.16 if k else 0)))
        fertig("roehrenschwamm%d" % i, ps, False, (), .9, 14, 0.)
    reset(); P = []                                                          # Seestern
    for j, z in enumerate((0, .14, .24)):
        for k in range(40): a = math.tau * k / 40; w = (.5 + .5 * C(a * 5)) ** 1.5; q = (.36 + 1.1 * w) * (1, .93, .55)[j]; P.append((C(a) * q, S(a) * q, z + .06 * (1 - w) * (j == 2)))
    o = obj("se", P + [(0, 0, .36)], [tuple(range(40))[::-1]] + [(j * 40 + k, j * 40 + (k + 1) % 40, (j + 1) * 40 + (k + 1) % 40, (j + 1) * 40 + k) for j in (0, 1) for k in range(40)] + [(80 + k, 80 + (k + 1) % 40, 120) for k in range(40)], Q_("orange")); ps = [o] + [sphere("no", (C(a) * d, S(a) * d, .34 - .16 * d), .05, Q_("creme"), 8, 6) for a in np.arange(5) * math.tau / 5 for d in (.35, .6, .85, 1.08)]; fertig("seestern", ps, False, (), .5, 12, 0.)
TA = lambda n: mat("tang_" + n, (.1, .5, .2), 0, .4)
def pflanzen():
    """Plastikpflanzen: Steckfuss, Blaetter mit Mittelrippe. Das Wiegen macht der Shader (tang_*)"""
    r = random.Random(8)
    def fuss(R=.55): return lathe("fu", [(0, -.05), (R, -.05), (R, .08), (R * .8, .16), (.16, .20), (.12, .34), (0, .36)], A_("grau"), 20)
    def blatt(p0, a, l, b, biegung, m, n=10, welle=.0, spitz=.8, steil=1.35, dick=.02):
        """Blatt von p0 in Richtung a, Laenge l, Breite b"""
        v = []; q = Vector(p0); w = steil; ds = l / n; d = Vector((C(a), S(a), 0)); s = Vector((-S(a), C(a), 0)); P = []
        for j in range(n + 1): t = j / n; br = b * (S(PI * min(1, .08 + .92 * t) ** spitz) ** .75) * .5 + .012; W_ = welle * S(t * 17) * b; P.append((q.copy(), br, W_)); q += (d * C(w) + Vector((0, 0, 1)) * S(w)) * ds; w -= biegung / n
        for c, br, W_ in P: v += [c - s * br + Vector((0, 0, W_ + br * .22)), c - s * br * .5 + Vector((0, 0, br * .04)), c, c + s * br * .5 + Vector((0, 0, br * .04)), c + s * br + Vector((0, 0, -W_ + br * .22))]
        o = obj("bl", v, [(j * 5 + i, j * 5 + i + 1, (j + 1) * 5 + i + 1, (j + 1) * 5 + i) for j in range(n) for i in range(4)], m); mod(o, "SOLIDIFY", thickness=dick, offset=0); return [o, tube("ri", [c + Vector((0, 0, .012)) for c, _, _ in P], list(np.linspace(.035, .008, n + 1)), m, 5)]
    def fe(name, ps, **k): fertig(name, [p for q in ps for p in (q if isinstance(q, list) else [q])], False, (), 1.2, 10, 0.); reset()
    for i, c in enumerate(("gras", "gruen", "mint")):      # Vallisnerie: lange Baender
        reset(); fe("vallis%d" % i, [fuss()] + [blatt((C(a) * .12, S(a) * .12, .15), a, r.uniform(2.6, 5.2), r.uniform(.16, .24), r.uniform(.3, 1.1), TA(c), 11, 0, .5, 1.48) for a in (k * 2.4 for k in range(13))])
    for i, c in enumerate(("gruen", "rot", "gelb")):       # Schwertpflanze: breite Blaetter
        fe("schwert%d" % i, [fuss(.62)] + [blatt((C(a) * .16, S(a) * .16, .15), a, r.uniform(1.8, 3.0) * (1.25 - k * .035), r.uniform(.62, .85), r.uniform(.9, 1.5), TA(c), 9, .05, .9, 1.38 - .03 * k) for k, a in enumerate(j * 2.4 for j in range(12))])
    for i, c in enumerate(("lila", "orange")):             # Stielpflanze mit runden Blaettern
        ps = [fuss(.7)]
        for k in range(6):
            a = k * 1.05; h = r.uniform(2.4, 4.4); x, y = C(a) * .36, S(a) * .36; ps.append(tube("st", [(x, y, .1), (x * 1.3, y * 1.3, h * .5), (x * 1.1, y * 1.5, h)], .045, TA("gruen"), 6))
            for j in range(int(h / .42)): z = .5 + j * .42; u = z / h; cx, cy = x * (1 + .3 * S(u * PI)), y * (1 + .5 * u); [ps.append(blatt((cx, cy, z), a + j * 1.57 + s * PI, .62 * (1.1 - .45 * u), .42 * (1.1 - .4 * u), .5, TA(c), 4, 0, .8, .45)) for s in (0, 1)]
        fe("stiel%d" % i, ps)
    for i, c in enumerate(("gruen", "gras")):              # Nadelkraut: Quirle
        ps = [fuss(.6)]
        for k in range(5):
            a = k * 1.26; h = r.uniform(2.6, 4.2); x, y = C(a) * .34, S(a) * .34; ps.append(tube("st", [(x, y, .1), (x * 1.5, y * 1.5, h)], .04, TA("gruen"), 6))
            for j in range(int(h / .30)):
                z = .4 + j * .30; u = z / h; q = .56 * (1.05 - .6 * u); [ps.append(tube("na", [(x * (1 + .5 * u), y * (1 + .5 * u), z), (x * (1 + .5 * u) + C(b) * q * .6, y * (1 + .5 * u) + S(b) * q * .6, z + .05), (x * (1 + .5 * u) + C(b) * q, y * (1 + .5 * u) + S(b) * q, z + .17)], [.022, .020, .006], TA(c), 4)) for b in np.arange(7) * math.tau / 7 + j * .4]
        fe("nadel_kraut%d" % i, ps)
    for i, h in enumerate((11., 16., 22.)):                # Riesentang: Stiel, lange gewellte Blaetter, Luftblasen am Ansatz
        ps = [fuss(.9)]; ps.append(tube("st", [(.22 * S(z * .5), .18 * C(z * .43), z) for z in np.linspace(.1, h, 24)], list(np.linspace(.13, .05, 24)), TA("braun"), 8))
        for j in range(int(h / .55)):
            z = .9 + j * .55; a = j * 2.4 + i; x, y = .22 * S(z * .5), .18 * C(z * .43); ps.append(sphere("bl", (x + C(a) * .22, y + S(a) * .22, z + .08), (.13, .13, .17), TA("gelb"), 10, 7)); ps.append(blatt((x + C(a) * .28, y + S(a) * .28, z + .12), a, r.uniform(2.6, 4.0), r.uniform(.70, 1.0), r.uniform(.6, 1.4), TA("gruen" if j % 3 else "gras"), 9, .11, .6, .95))
        fe("riesentang%d" % i, ps)
# ---------------------------------------------------------------- Laden im U-Boot, alte Truhe, Vulkan, Gaenge
def uboot():
    """Gelbes Spielzeug-U-Boot, vorn aufgeklappt: Perlas Laden. Boden innen bei z .30, Tresen vorn bei y -1.6"""
    GE, RO, W_, S_, MS = A_("gelb"), A_("rot"), A_("weiss"), A_("schwarz"), A_("messing"); L_ = 5.2; R = 2.25; H = 2.45
    pr = []; n = 40
    for i in range(n + 1): u = i / n; x = -L_ + 2 * L_ * u; k = (1 - abs(2 * u - 1) ** 3.2) ** (1 / 2.3); pr.append((max(.001, R * k), x))
    ru = lathe("ru", pr, GE, 72); M(ru, T(0, 0, H) @ Ry(PI / 2)); mod(ru, "SOLIDIFY", thickness=.12, offset=-1); apply(ru); ru.data.materials.append(W_)
    lu = box("lu", (0, -2.2, 2.55), (4.5, 2.4, 2.15), GE, .32, 6); apply(lu); schneide(ru, lu); ps = [ru]
    # Rand der Luke, Naht, Nieten
    F = [(x, -math.sqrt(max(0, R * R - (z - H) ** 2)) - .0, z) for x, z in umriss_xz(4.5, 2.15, .32, 2.55)]; ps.append(ring_(F, .085, RO, 9)); ps.append(M(torus("na", (0, 0, 0), R * .985, .05, GE, 64, 7), T(-3.05, 0, H) @ Ry(PI / 2))); ps.append(M(torus("na", (0, 0, 0), R * .985, .05, GE, 64, 7), T(3.05, 0, H) @ Ry(PI / 2)))
    ps += [sphere("ni", (sx * 3.05, R * 1.01 * C(a), H + R * 1.01 * S(a)), .06, MS, 10, 7) for sx in (-1, 1) for a in np.arange(18) * math.tau / 18]
    for sx in (-1, 1):                                                       # Bullaugen an den Seiten
        for y_ in (-1, 1): X = T(sx * 3.75, y_ * 1.92, H + .25) @ Rz(-sx * y_ * .18) @ Rx(-y_ * PI / 2); ps += [M(torus("bo", (0, 0, 0), .40, .085, MS, 30, 9), X), M(lathe("bg", [(0, .03), (.38, .0), (0, .035)], A_("glas_tuerkis"), 24), X)]
    # Turm mit Sehrohr, Luke
    ps += [lathe("tu", [(.95, H + R - .30), (.90, H + R + .55), (.84, H + R + .62), (0, H + R + .64)], GE, 40), torus("tr", (0, 0, H + R + .54), .90, .06, RO, 40, 8), torus("tr", (0, 0, H + R - .02), .96, .05, RO, 40, 8), lathe("lk", [(0, H + R + .62), (.52, H + R + .62), (.50, H + R + .74), (0, H + R + .80)], RO, 30), torus("lg", (0, 0, H + R + .86), .16, .03, MS, 18, 7)]
    P, q = fein([(.55, .25, H + R + .60), (.55, .25, H + R + 1.9), (.55, .12, H + R + 2.18), (.55, -.25, H + R + 2.22)], [.10] * 4, 6); ps += [tube("se", P, q, MS, 14), M(lathe("sl", [(0, .0), (.13, 0), (.14, .10), (.09, .12), (0, .09)], A_("glas_tuerkis"), 18), T(.55, -.25, H + R + 2.22) @ Rx(PI / 2))]
    # Heck: Ruderflossen, Schraube; Kiel und Staender
    for a in (0, PI / 2, PI, 3 * PI / 2): fl = obj("fl", [(3.9, 0, .9), (4.9, 0, .55), (5.55, 0, 1.75), (4.85, 0, 1.75), (3.95, 0, 1.55)], [(0, 1, 2, 3, 4)], RO, False); mod(fl, "SOLIDIFY", thickness=.12, offset=0); mod(fl, "BEVEL", width=.04, segments=3); ps.append(M(fl, T(0, 0, H) @ Rx(a)))
    ps += [M(lathe("we", [(0, 0), (.16, 0), (.16, .5), (.24, .55), (.20, .85), (0, .95)], MS, 20), T(5.15, 0, H) @ Ry(PI / 2))]
    for a in np.arange(3) * math.tau / 3: b = sphere("bl", (0, 0, 0), (.06, .26, .55), MS, 18, 12); ps.append(M(b, T(5.82, 0, H) @ Rx(a) @ T(0, 0, .58) @ Rz(.55)))
    for x in (-2.4, 2.4): ps += [brett((x, 0, .13), (.55, 3.4, .26), D("holzdunkel")), *[M(brett((0, 0, .45), (.5, .28, 1.0), D("holzdunkel")), T(x, s * 1.45, .05) @ Rx(s * .55)) for s in (-1, 1)]]
    # innen: Boden, Tresen, Regale mit Ware
    ps += [q_((0, .15, .30), (6.4, 2.5, .10), A_("braun"), .02)] + [brett((x, .15, .42), (.74, 2.45, .05), D("natur")) for x in np.arange(-2.6, 2.7, .77)]
    ps += [brett((-.6, .02, .80), (1.5, 1.3, .72), D("holzdunkel")), q_((-.6, .02, 1.16), (1.6, 1.4, .06), A_("koralle"), .025)]      # Podest, damit Perla ueber den Tresen schaut
    ps += [brett((0, -1.42, 1.02), (4.3, .62, 1.16), A_("tuerkis")), brett((0, -1.50, 1.66), (4.6, .86, .12), D("natur"))] + [M(lathe("mu", [(0, .0), (.17, .0), (.20, .03), (.12, .07), (0, .08)], A_("creme"), 22), T(x, -1.74, 1.05) @ Rx(PI / 2)) for x in (-1.6, -.8, 0, .8, 1.6)] + [torus("ta", (x, -1.77, 1.05), .24, .025, MS, 24, 6, Euler((PI / 2, 0, 0))) for x in (-1.6, -.8, 0, .8, 1.6)]
    for z in (1.55, 2.45, 3.30): w = 4.6 if z < 3 else 3.8; y1 = math.sqrt(R * R - (z - H) ** 2) - .12; ps.append(q_((0, y1 - .34, z), (w, .62, .07), D("natur"), .015)); r = random.Random(int(z * 10)); xs = np.linspace(-w / 2 + .3, w / 2 - .3, 8 if z < 3 else 6); [ps.extend(ware(r.randrange(5), (x, y1 - .36, z + .07), r.choice(("rosa", "tuerkis", "orange", "gelb", "mint", "lila")), r)) for x in xs]
    ps += schild("PERLAS MUSCHELBAR", 4.4, .66, (0, -1.93, H + 1.66), "blau", "creme", "Lobster", .42); ps += [tube("sh", [(x, -1.90, H + z), (x, -math.sqrt(R * R - z * z) + .03, H + z)], .035, MS, 7) for x in (-1.9, 1.9) for z in (1.50, 1.82)]
    ps += [tube("la", [(0, -.3, H + R - .1), (0, -.3, H + 1.55)], .015, S_, 6), lathe("sc", [(.07, .22), (.30, 0), (.28, 0), (.05, .20)], A_("tuerkis"), 22, (0, -.3, H + 1.35)), sphere("bi", (0, -.3, H + 1.40), .10, D("leucht"), 14, 10)]
    fertig("uboot", [p_ for p_ in ps if p_], True, (), 1.6, 14, 0.)
    reset(); ps = [torus("mr", (0, 0, .03), r, .062, Q_(c), 40, 6) for r, c in ((.06, "gelb"), (.17, "koralle"), (.28, "creme"), (.39, "blau"), (.50, "creme"), (.61, "koralle"), (.72, "gelb"), (.83, "blau"), (.94, "creme"))]; [M(q, Matrix.Scale(.62, 4, (0, 0, 1))) for q in ps]; fertig("matte_aqua", ps, False)
    reset(); MS = A_("messing"); ps = [lathe("ei", [(0, 0), (.19, 0), (.235, .36), (.25, .37), (.25, .39), (.225, .39), (.18, .04), (0, .04)], A_("blau"), 28), tube("eb", fein([(-.24, 0, .36), (-.20, -.12, .52), (.20, -.12, .52), (.24, 0, .36)], [.01] * 4, 5)[0], .011, MS, 6), lathe("sf", [(0, .33), (.222, .33), (0, .335)], A_("perle"), 24)] + [M(lathe("sp", [(0, 0), (.055, .004), (.05, .012), (0, .02)], A_(("tuerkis", "himmel", "mint", "rosa")[i % 4]), 14), T(C(i * 2.4) * .032 * math.sqrt(i), S(i * 2.4) * .032 * math.sqrt(i), .345 + .002 * (i % 5)) @ Rx(.35 * S(i)) @ Ry(.35 * C(i * 3))) for i in range(38)]; fertig("schuppeneimer", ps, False)
    reset(); ps = [lathe("hs", [(0, 0), (.24, 0), (.25, .03), (.14, .06), (.05, .10), (.045, .22), (.12, .26), (.15, .32), (.10, .36), (0, .37)], A_("koralle"), 26)]; fertig("helmstaender", ps, False)
def lampen():
    """Kajuetenlampen: Messingfassung, Glas im Gitter. Sitzen mit dem Ruecken (y = 0) an der Wand"""
    for n, f in (("warm", "birne"), ("blau", "tuerkis"), ("gruen", "gruen")):
        reset(); MS = A_("messing"); J = Rx(PI / 2); ps = [M(lathe("fu", [(0, 0), (.30, 0), (.31, .03), (.30, .07), (.22, .10), (.21, .15), (0, .15)], MS, 30), J), M(lathe("gl", [(.17, .14), (.185, .22), (.17, .34), (.12, .43), (.05, .47), (0, .475)], mat("neon_" + f, (1, .8, .5), 0, .4, 1.5), 24), J), M(torus("ri", (0, 0, .25), .215, .014, MS, 28, 7), J), M(torus("ri", (0, 0, .17), .215, .018, MS, 28, 7), J)]
        for i in range(4): a = i * PI / 4; ps.append(M(tube("gi", [(C(a) * .215 * s, S(a) * .215 * s, z) for s, z in ((1, .15), (1, .28), (.93, .38), (.70, .47), (.35, .515), (0, .525), (-.35, .515), (-.70, .47), (-.93, .38), (-1, .28), (-1, .15))], .012, MS, 7), J))
        ps += [M(lathe("sr", [(0, .08), (.030, .078), (.032, .066), (0, .066)], A_("grau"), 9), T(C(a) * .255, 0, S(a) * .255) @ J) for a in np.arange(4) * PI / 2 + .6]
        fertig("lampe_" + n, ps, False)
def umriss_xz(b, h, r, cz): return [(sx * (b / 2 - r) + r * C(a), cz + sz * (h / 2 - r) + r * S(a)) for sx, sz, a0 in ((1, 1, 0), (-1, 1, PI / 2), (-1, -1, PI), (1, -1, 1.5 * PI)) for a in np.linspace(a0, a0 + PI / 2, 8)]
def ware(art, c, f, r):
    """kleine Dinge fuers Regal"""
    x, y, z = c
    if art == 0: return [lathe("gl", [(0, 0), (.15, 0), (.18, .05), (.18, .32), (.13, .38), (.13, .44), (0, .44)], A_("glas_klar"), 20, c), lathe("de", [(.14, .42), (.15, .43), (.15, .50), (0, .52)], A_("messing"), 20, c)] + [sphere("pe", (x + C(i * 2.4) * .09, y + S(i * 2.4) * .09, z + .05 + .035 * (i // 4)), .045, A_("perle"), 10, 7) for i in range(18)]
    if art == 1: return [M(muschelschale(.24, f), T(x, y + .05, z + .16) @ Rx(PI / 2 - .25))]
    if art == 2: P, q = fein([(0, 0, .0), (.02, 0, .16), (.10, 0, .30), (.02, 0, .40), (-.05, 0, .36)], [.12, .11, .09, .05, .02], 5); o = tube("sh", P, q, A_(f), 16); return [M(o, T(*c))]
    if art == 3: return [lathe("do", [(0, 0), (.17, 0), (.18, .02), (.18, .30), (.17, .32), (0, .32)], A_("alu"), 24, c), lathe("et", [(.184, .05), (.184, .27)], A_(f), 24, c)]
    return [M(torus("ri", (0, 0, 0), .15, .05, Q_(f), 24, 9), T(x, y, z + .19) @ Rx(PI / 2 - .2))]
def muschelschale(R, f):
    N, J = 40, 8; v = []
    for j in range(J + 1):
        for i in range(N + 1): a = (i / N - .5) * 2; r = j / J; rip = C(a * 7 * PI); v.append((R * S(a * 1.35) * r * (1 + .05 * rip * r), R * (1.0 * C(a * 1.35)) * r * (1 + .05 * rip * r) - R * .5, R * (.42 * (1 - r ** 2) + .05 * rip * r)))
    K = N + 1; o = obj("ms", v, [(j * K + i, j * K + i + 1, (j + 1) * K + i + 1, (j + 1) * K + i) for j in range(J) for i in range(N)], A_(f)); mod(o, "SOLIDIFY", thickness=R * .08); return o
def truhe_alt():
    """Kleine alte Truhe, halb eingesunken: hier liegt die Blubberhupe. Deckel dreht um die Hinterkante"""
    H_ = A_("rinde"); MS = A_("messing"); B, TI, HO = 3.2, 2.0, 1.25; ps = []
    for i in range(4): z = .02 + i * .31; ps += [brett((0, -TI / 2, z + .15), (B, .14, .30), H_), brett((0, TI / 2, z + .15), (B, .14, .30), H_), brett((-B / 2 + .07, 0, z + .15), (.14, TI - .2, .30), H_), brett((B / 2 - .07, 0, z + .15), (.14, TI - .2, .30), H_)]
    ps += [brett((0, 0, .08), (B - .2, TI - .1, .12), H_)]
    for x in (-B / 2 + .28, 0, B / 2 - .28): ps += [rb((x, -TI / 2 - .085, .02), (.20, .04, HO), MS, .012), rb((x, TI / 2 + .085, .02), (.20, .04, HO), MS, .012)] + [sphere("ni", (x, -TI / 2 - .11, z), .035, MS, 10, 7) for z in (.18, .62, 1.08)]
    ps += [rb((0, -TI / 2 - .12, .78), (.44, .06, .48), MS, .03), lathe("sl", [(0, 0), (.06, 0), (.06, .02), (0, .03)], A_("schwarz"), 14)]; M(ps[-1], T(0, -TI / 2 - .15, 1.05) @ Rx(PI / 2)); ps += [torus("gr", (s * (B / 2 + .10), 0, .72), .20, .035, MS, 24, 8, Euler((0, PI / 2, 0))) for s in (-1, 1)]; r = random.Random(4)
    for i in range(60): a = r.uniform(0, 6.3); d = math.sqrt(r.random()); m_ = lathe("mz", [(0, 0), (.12, 0), (.125, .01), (.12, .03), (0, .03)], MS, 16); ps.append(M(m_, T(C(a) * d * 1.25, S(a) * d * .72, .55 + .16 * (1 - d) + r.uniform(0, .05)) @ Rx(r.uniform(-.5, .5)) @ Ry(r.uniform(-.5, .5))))
    ps.append(M(sphere("ha", (0, 0, 0), (1.35, .82, .5), MS, 24, 12), T(0, 0, .28))); e = join(ps, "unten"); bake_ao(e, dist=.9, rays=18); wear(e); e.name = "unten"
    qs = []; n = 9
    for i in range(n): a = PI * (i + .5) / n; qs.append(M(brett((0, 0, 0), (B + .04, TI * PI / 2 / n + .03, .12), H_), T(0, -TI / 2 + TI / 2 * C(a) , TI / 2 * S(a) * .72) @ Rx(PI / 2 - a)))
    for x in (-B / 2 + .28, 0, B / 2 - .28): qs.append(tube("bd", [(x, -TI / 2 + (TI / 2 + .07) * C(a), (TI / 2 * .72 + .07) * S(a)) for a in np.linspace(0, PI, 15)], .05, MS, 6)); M(qs[-1], Matrix())
    for s in (-1, 1): N_ = 14; qs.append(obj("st", [(s * (B / 2 - .04), -TI / 2, 0)] + [(s * (B / 2 - .04), -TI / 2 + TI / 2 * C(a), TI / 2 * .72 * S(a)) for a in np.linspace(0, PI, N_)], [(0, i + 1, i + 2) if s > 0 else (0, i + 2, i + 1) for i in range(N_ - 1)], H_, False)); mod(qs[-1], "SOLIDIFY", thickness=.10, offset=0)
    d = join(qs, "deckel"); bake_ao(d, dist=.7, rays=16); wear(d); d.name = "deckel"; d.location = (0, TI / 2, HO + .02); export("truhe_alt", [e, d])
def vulkan():
    """Plastikvulkan: oben sprudelt die Luft aus dem Krater"""
    o = lathe("vu", [(8.6, -1.2), (7.6, 0), (6.1, 1.6), (4.8, 3.4), (3.6, 5.4), (2.7, 7.2), (2.35, 8.2), (2.1, 8.5), (1.75, 8.35), (1.55, 7.6), (1.45, 6.4), (0, 6.2)], A_("fels"), 96); displace(o, .9, .32, 3); displace(o, .28, 1.1, 7); ps = [o]; r = random.Random(9)
    for k in range(7):                                                      # Lava aus rotem Glanzplastik, laeuft in Zungen herunter
        a = k * math.tau / 7 + r.uniform(-.2, .2); l = r.uniform(3.2, 7.0); P = []; W_ = []
        for i in range(14): t = i / 13; z = 8.45 - t * l; rr = np.interp(z, (-1.2, 0, 1.6, 3.4, 5.4, 7.2, 8.2, 8.5), (8.6, 7.6, 6.1, 4.8, 3.6, 2.7, 2.35, 2.0)); w = a + .22 * S(t * 5 + k); P.append((C(w) * (rr + .05), S(w) * (rr + .05), z)); W_.append((.46 + .25 * S(t * 7 + k) * .6) * (1 - .35 * t) + (.22 if i > 11 else 0))
        ps.append(tube("la", P, W_, A_("orange" if k % 2 else "rot"), 12))
    ps.append(torus("lk", (0, 0, 8.42), 1.95, .34, A_("rot"), 48, 12)); ps += [M(lathe("du", [(0, 0), (.24, 0), (.20, .12), (.08, .14), (0, .10)], A_("schwarz"), 14), T(C(a) * .8, S(a) * .8, 6.25)) for a in np.arange(5) * math.tau / 5]; fertig("vulkan", ps, True, (), 2.6, 16, 0.)
    reset(); ps = [lathe("ls", [(0, 0), (.50, 0), (.55, .06), (.55, .55), (.48, .66), (0, .68)], A_("schwamm_blau"), 34), lathe("lf", [(0, 0), (.62, 0), (.64, .05), (.58, .12), (.5, .12)], A_("weiss"), 34)]; P, q = fein([(.5, 0, .25), (1.0, .1, .22), (1.5, -.3, .10), (2.3, -.1, .05), (3.0, .3, -.35)], [.06] * 5, 6); ps.append(tube("sl", P, q, A_("glas_klar"), 9)); fertig("luftstein", ps, True, (), .6, 14, 0.)
def stollen(zellen, s, mw, mb, md, offen=(), rippe=None, n=5, stoer=0., rb_=.22):
    """Gaenge aus Wuerfelzellen, von innen gesehen. s = (x, y, z) Zellmass; offen = ((zelle, richtung), …) ohne Wand. Rippen an den Zellgrenzen"""
    Z = set(zellen); O = {(tuple(a), tuple(b)) for a, b in offen}; D6 = ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)); V, F_, MI = {}, [], []; vl = []
    def vi(p):
        k = tuple(round(q, 4) for q in p)
        if k not in V: V[k] = len(vl); vl.append(p)
        return V[k]
    for c in sorted(Z):
        m0 = Vector((c[0] * s[0], c[1] * s[1], c[2] * s[2]))
        for d in D6:
            if (c[0] + d[0], c[1] + d[1], c[2] + d[2]) in Z or (c, d) in O: continue
            dv = Vector(d); a = Vector((d[1], d[2], d[0])); b = dv.cross(a); hs = Vector((s[0] / 2, s[1] / 2, s[2] / 2)); f = lambda u, w: m0 + Vector([(dv[i] + a[i] * u + b[i] * w) * hs[i] for i in range(3)])
            for i in range(n):
                for j in range(n): q = [vi(f(-1 + 2 * (i + x) / n, -1 + 2 * (j + y) / n)) for x, y in ((0, 0), (1, 0), (1, 1), (0, 1))]; F_.append(tuple(q[::-1])); MI.append(1 if d[2] < 0 else (2 if d[2] > 0 else 0))
    o = obj("go", vl, F_, mw, not stoer == 0); o.data.materials.append(mb); o.data.materials.append(md); [setattr(p, "material_index", MI[i]) for i, p in enumerate(o.data.polygons)]; ps = [o]
    if stoer: displace(o, stoer, .55, 5); displace(o, stoer * .4, 1.7, 9)
    if rippe:
        for c in sorted(Z):
            for d in ((1, 0, 0), (0, 1, 0), (0, 0, 1)):
                e = (c[0] + d[0], c[1] + d[1], c[2] + d[2])
                if e not in Z: continue
                k = [i for i in range(3) if d[i]][0]; u, w = [i for i in range(3) if i != k]; m0 = Vector((c[0] * s[0], c[1] * s[1], c[2] * s[2])); m0[k] += s[k] / 2
                for sg, x, y in ((1, u, w), (-1, u, w), (1, w, u), (-1, w, u)): z_ = m0.copy(); z_[x] += sg * (s[x] / 2 - rb_ / 2); g = [0, 0, 0]; g[k] = rb_ * 1.5; g[x] = rb_; g[y] = s[y]; ps.append(box("ri", z_, g, rippe, .04, 2))
    return ps
KIES5 = [(0, 0, 0), (0, 0, 1), (1, 0, 0), (1, 1, 0), (1, 2, 0), (2, 2, 0), (3, 2, 0), (-1, 0, 0), (-1, -1, 0), (6, -1, 0), (6, -1, 1), (6, 0, 0), (6, 1, 0), (5, 1, 0), (5, 2, 0), (4, 2, 0), (7, 0, 0), (3, 1, 0), (3, 1, -1), (3, 0, -1), (4, 0, -1), (4, 1, -1), (4, -1, -1), (3, -1, -1), (2, 0, -1), (2, -1, -1)]
def bodenfilter():
    """Gaenge unter dem Kies (kies5). Zelle (0, 0, 0) liegt unter dem ersten Steigrohr; Zellmass 5 x 5 x 4.6; oben offen in den Rohren"""
    s = (5., 5., 4.6); ps = stollen(KIES5, s, A_("gruen"), A_("grau"), A_("gras"), [((0, 0, 1), (0, 0, 1)), ((6, -1, 1), (0, 0, 1))], A_("gruen"))
    Z = set(KIES5)
    for c in KIES5:                                                          # Schlitzplatten unter der Decke, dazwischen sieht man den Kies
        if (c[0], c[1], c[2] + 1) in Z or c[2] == 1: continue
        x, y, z = c[0] * 5., c[1] * 5., c[2] * 4.6 + 2.3; ps += [q_((x + i * .62 - 1.86, y, z - .12), (.22, 4.5, .10), A_("gruen"), .03) for i in range(7)] + [q_((x, y + j * 1.5, z - .16), (4.5, .18, .06), A_("gruen"), .02) for j in (-1, 0, 1)]
    r = random.Random(2)
    for c in KIES5:                                                          # Kiesel, die durchgerutscht sind
        if (c[0], c[1], c[2] - 1) in Z: continue
        for i in range(5): a = r.uniform(0, 6.3); g = r.uniform(.12, .30); q = sphere("ks", (0, 0, 0), (g, g * .85, g * .62), A_(r.choice(("grau", "creme", "himmel", "rosa", "tuerkis"))), 14, 9); ps.append(M(q, T(c[0] * 5 + C(a) * r.uniform(1.2, 2.2), c[1] * 5 + S(a) * r.uniform(1.2, 2.2), c[2] * 4.6 - 2.3 + g * .4) @ Rz(a)))
    fertig("bodenfilter", ps, True, (), 2.2, 16, None)
if __name__ == "__main__": haupt(globals())
