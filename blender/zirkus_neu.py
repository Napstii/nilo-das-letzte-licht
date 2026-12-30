"""Neue Aufbauten im Zirkus: Spiegelbuehne, Farbenrad, Drehturm, Kegelbahn mit Rinnen, dazu Requisiten.  blender -b --python zirkus_neu.py -- <gruppe...>"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zirkus import *
def M(o, m): o.data.transform(m); return o
def T(x, y, z): return Matrix.Translation((x, y, z))
def Rx(a): return Matrix.Rotation(a, 4, "X")
def Ry(a): return Matrix.Rotation(a, 4, "Y")
def Rz(a): return Matrix.Rotation(a, 4, "Z")
def bogenplatte(n, w, h, y, d, m, seg=22):
    """stehende Platte mit rundem Abschluss, Breite w, gerade bis h"""
    r = w / 2; pts = [(-r, 0), (r, 0), (r, h)] + [(C(a) * r, h + S(a) * r) for a in np.linspace(0, PI, seg)[1:-1]] + [(-r, h)]; k = len(pts)
    return obj(n, [(x, y - d / 2, z) for x, z in pts] + [(x, y + d / 2, z) for x, z in pts], [list(range(k)), list(range(k, 2 * k))[::-1]] + [[i, i + k, (i + 1) % k + k, (i + 1) % k] for i in range(k)], m, False)
def bogenrand(n, w, h, y, r, m, z0=0., seg=30): q = w / 2; return tube(n, [(-q, y, z0), (-q, y, h)] + [(-C(a) * q, y, h + S(a) * q) for a in np.linspace(0, PI, seg)[1:-1]] + [(q, y, h), (q, y, z0)], r, m, 10)
ZEICHEN = ("herz", "pik", "karo", "kreuz", "stern", "kreis"); ZF = ("rot", "blau", "gelb", "gruen", "violett", "weiss")
def zeichen(i, s, z, m, h=.014):
    k = ZEICHEN[i]
    if k == "stern": return [stern(s * 1.05, s * .46, z, h, m)]
    if k == "kreis": return [lathe("kr", [(s * .55, z), (s * .55, z + h), (s * .98, z + h), (s * .98, z)], m, 40)]
    return symbol(k, s * .95, z, m)

# ================================================================ Spiegelgarten
def spiegel():
    for farbe in ("rot", "blau", "gelb", "violett"):
        c = K(farbe)
        # Drehteller: Stufe aus Holz, Messingring, Pfeile zeigen, wie herum er sich dreht
        fu = [lathe("t", [(0, 0), (1.18, 0), (1.20, .04), (1.18, .16), (1.12, .20), (0, .20)], K("nacht"), 56), torus("tr", (0, 0, .20), 1.13, .04, GOLD(), 64, 8), lathe("t2", [(0, .20), (.62, .20), (.62, .30), (.56, .34), (0, .34)], c, 40)]
        for q in range(3):
            a0 = math.tau * q / 3 + .3; pts = [(C(a) * r, S(a) * r) for r, aa in ((.80, np.linspace(a0, a0 + 1.1, 12)), (1.0, np.linspace(a0 + 1.1, a0, 12))) for a in aa]; fu.append(flach(pts, .198, .012, K("creme"))); e = a0 + 1.1; fu.append(flach([(C(e) * .70, S(e) * .70), (C(e + .34) * .90, S(e + .34) * .90), (C(e) * 1.10, S(e) * 1.10)], .198, .012, K("creme")))
        fu += [sphere("nb", (C(a) * 1.19, S(a) * 1.19, .10), .035, GOLD(), 8, 6) for a in np.linspace(0, math.tau, 18, False)]
        # Spiegel: vorn blank, hinten Bretter mit Querleisten. Zwei Saeulen halten ihn
        b = [bogenplatte("gl", 1.62, 1.72, -.085, .03, mat("c_spiegel", (.9, .9, .92), 1, .05), 30), bogenplatte("rw", 1.80, 1.74, .0, .14, HOLZ()), bogenrand("ra", 1.80, 1.74, -.03, .115, c), bogenrand("rg", 1.60, 1.74, -.115, .035, GOLD(), .06), box("un", (0, -.02, .06), (2.02, .26, .16), c, .04, 2)]
        b += [box("br", (x, .075, 1.12 + .30 * (1 - abs(x) / .8)), (.30, .03, 2.1 + .55 * (1 - abs(x) / .8) - .1), mat("p_wood", (.70, .46, .25), 0, .5), .012) for x in (-.62, -.31, 0, .31, .62)] + [box("ql", (0, .115, z), (1.62, .06, .17), c, .02) for z in (.45, 1.85)] + [M(box("qd", (0, 0, 0), (1.95, .05, .15), c, .02), T(0, .112, 1.15) @ Ry(.72))] + [M(sphere("sc", (0, 0, 0), (.028, .02, .028), GOLD(), 8, 6), T(x, .15, z)) for x in (-.66, 0, .66) for z in (.45, 1.85)]
        b += [M(q, T(0, 0, .52)) for q in ()]; b = [M(q, T(0, 0, .52)) for q in b]
        for s in (-1, 1): b += [lathe("sa", [(0, .34), (.17, .34), (.17, .42), (.09, .50), (.075, .9), (.11, 1.4), (.075, 1.9), (.09, 2.35), (.15, 2.42), (.15, 2.50), (0, 2.52)], c, 20, (s * 1.06, 0, 0)), sphere("kn", (s * 1.06, 0, 2.62), .13, GOLD(), 16, 12), torus("ri", (s * 1.06, 0, 1.4), .105, .025, GOLD(), 18, 6), tube("bo", [(s * .90, 0, 1.55), (s * 1.06, 0, 1.55)], .05, GOLD(), 10)]
        b += [box("st", (0, 0, .39), (2.3, .34, .12), c, .04, 2)] + [M(o, T(0, -.12, 3.28) @ Rx(PI / 2)) for o in [stern(.30, .13, 0, .07, K("gelb" if farbe != "gelb" else "rot"))]] + [tube("gr", [(-.26, .16, 1.62), (-.26, .30, 1.62), (.26, .30, 1.62), (.26, .16, 1.62)], .04, GOLD(), 8)]
        a, q = join(fu, "fuss"), join(b, "spiegel"); bake_ao(a, [q], ground=0.); wear(a); bake_ao(q, [a], dist=.6); wear(q); export("spiegel_" + farbe, [a, q]); [bpy.data.objects.remove(x) for x in (a, q)]
def buehne():
    # Holzbuehne mit eingelegten Messingbahnen: 5 Spalten zu 5 m, 3 Reihen zu 4,5 m
    W, D, h = 26.4, 13.2, .34; ps = [box("kr", (0, 0, h / 2 - .35), (W, D, h + .7 - .04), K("violett"), .06, 2)]; r = random.Random(5); n = 24; hz = [mat("p_wood", (.70, .46, .25), 0, .5)]
    for i in range(n):
        y = -D / 2 + .3 + (D - .6) * (i + .5) / n; x = -W / 2 + .3
        while x < W / 2 - .3 - .01: L = min(r.uniform(3.2, 5.4), W / 2 - .3 - x); L = L if W / 2 - .3 - x - L > 1.2 or W / 2 - .3 - x - L < .01 else W / 2 - .3 - x; ps.append(box("pl", (x + L / 2, y, h - .02), (L - .025, (D - .6) / n - .025, .05), hz[0], .010, 1)); x += L
    for x in (-10, -5, 0, 5, 10): ps.append(box("ln", (x, 0, h + .006), (.09, 9.0, .010), GOLD(), 0))
    for y in (-4.5, 0, 4.5): ps.append(box("ln", (0, y, h + .0065), (24.0, .09, .010), GOLD(), 0))
    ps += [box("ra", (0, s * (D / 2 - .10), h + .02), (W + .1, .26, .10), K("rot"), .03, 2) for s in (-1, 1)] + [box("ra", (s * (W / 2 - .10), 0, h + .02), (.26, D + .1, .10), K("rot"), .03, 2) for s in (-1, 1)] + [tube("gk", [(-W / 2, s * (D / 2 + .01), .12), (W / 2, s * (D / 2 + .01), .12)], .05, GOLD(), 8) for s in (-1, 1)] + [tube("gk", [(s * (W / 2 + .01), -D / 2, .12), (s * (W / 2 + .01), D / 2, .12)], .05, GOLD(), 8) for s in (-1, 1)]
    for sx in (-1, 1):
        for sy in (-1, 1): ps += [lathe("ek", [(0, -.4), (.34, -.4), (.34, h + .1), (.26, h + .18), (.20, h + .75), (.28, h + .82), (0, h + .86)], K("violett"), 20, (sx * (W / 2 - .1), sy * (D / 2 - .1), 0)), sphere("ek", (sx * (W / 2 - .1), sy * (D / 2 - .1), h + 1.03), .20, GOLD(), 18, 12)]
    for s in (-1, 1): ps += [box("tr", (0, s * (D / 2 + .32), .02), (3.2, .62, .30), HOLZ(), .03, 2), box("tr", (0, s * (D / 2 + .34), .175), (3.1, .50, .012), K("rot"), 0)]
    fertig("spiegelbuehne", ps, birnen([(x, s * (D / 2 - .02), h + .02) for s in (-1, 1) for x in np.linspace(-12.6, 12.6, 25)] + [(s * (W / 2 - .02), y, h + .02) for s in (-1, 1) for y in np.linspace(-6, 6, 13)], .065, ("warm", "gelb")), True, 0., .8, 16)
    # Wandschirm: laesst keinen Strahl durch
    ps = []
    for i, (x, w) in enumerate(((-.93, .42), (0, -.42), (.93, .42))):
        q = [box("fl", (0, 0, 1.45), (.98, .05, 2.5), F_("violett"), .01)] + [box("ra", (s * .49, 0, 1.45), (.08, .10, 2.74), HOLZ(), .02, 2) for s in (-1, 1)] + [box("ra", (0, 0, z), (1.0, .10, .09), HOLZ(), .02, 2) for z in (.16, 1.0, 2.78)] + [M(k, T(0, s * .03, 1.95) @ Rx(PI / 2)) for s in (-1, 1) for k in [stern(.30, .13, -.008, .016, GOLD())]] + [sphere("mo", (0, s * .035, .58), (.20, .012, .20), GOLD(), 24, 8) for s in (-1, 1)] + [sphere("fu", (s * .46, 0, .05), .065, GOLD(), 10, 8) for s in (-1, 1)] + [sphere("kn", (s * .49, 0, 2.88), .075, GOLD(), 12, 8) for s in (-1, 1)]
        ps += [M(o, T(x, 0, 0) @ Rz(w)) for o in q]
    done("wandschirm", ps, True, 0., .6)
    # Staender fuer die Discokugel (Mitte der Kugel bei 1,75; Mast rechts daneben)
    ps = [lathe("fu", [(0, 0), (.85, 0), (.88, .05), (.85, .14), (.50, .22), (.20, .42), (.13, .60)], K("nacht"), 32, (1.75, 0, 0)), torus("fr", (1.75, 0, .14), .85, .04, GOLD(), 40, 8), tube("ma", [(1.75, 0, .3), (1.75, 0, 2.7), (1.72, 0, 3.15), (1.50, 0, 3.55), (1.10, 0, 3.78), (.60, 0, 3.82), (.18, 0, 3.72), (0, 0, 3.50)], .085, K("rot"), 14), torus("oe", (0, 0, 3.36), .13, .03, GOLD(), 20, 8, Euler((PI / 2, 0, 0))), tube("sp", [(1.75 + C(q * .5) * .10, S(q * .5) * .10, .55 + 2.1 * q / 40) for q in range(41)], .025, K("gelb"), 5)] + [tube("st", [(1.75, 0, 2.2), (1.35, 0, 2.7), (1.12, 0, 3.72)], .035, GOLD(), 8)]
    done("kugelstaender", ps, True, 0., .6)

# ================================================================ Farbenrad
def farbenrad():
    R0, R1, H = 1.62, 6.4, .42; dw = math.tau / 6; sp = .035
    for i in range(6):
        c = K(ZF[i]); a0, a1 = -dw / 2, dw / 2; k = 16; e0 = sp / R0; e1 = sp / R1
        def rand(ri, ra, s=1.): return [(C(a) * ri, S(a) * ri) for a in np.linspace(a0 + sp * s / ri, a1 - sp * s / ri, 6)] + [(C(a) * ra, S(a) * ra) for a in np.linspace(a1 - sp * s / ra, a0 + sp * s / ra, k)]
        ps = [flach(rand(R0, R1), -H, H - .03, HOLZ()), flach(rand(R0 + .10, R1 - .14, 4.0), -.03, .035, c)]; mod(ps[0], "BEVEL", width=.03, segments=2, limit_method="ANGLE")
        ps += [tube("gk", [(C(a) * R1, S(a) * R1, -.05) for a in np.linspace(a0 + e1, a1 - e1, 18)], .05, GOLD(), 8), tube("gk", [(C(a) * R1, S(a) * R1, -H + .06) for a in np.linspace(a0 + e1, a1 - e1, 18)], .04, GOLD(), 8)]
        for q in zeichen(i, 1.05, .006, K("creme" if ZF[i] not in ("gelb", "weiss") else "nacht"), .010): ps.append(M(q, Matrix.Translation((4.35, 0, 0)) @ Rz(-PI / 2)))
        ps += [sphere("ng", (C(a) * r, S(a) * r, .004), .045, GOLD(), 8, 6) for r in (R0 + .22, R1 - .28) for a in (a0 + .42 / r, a1 - .42 / r)] + [tube("st", [(R0 + .1, y, -H - .10), (R1 - .4, y * 2.4, -H - .10)], .08, EM("iron"), 8) for y in (-.45, .45)]
        done(f"farbfeld{i}", ps, True, None, .4)
        # Wuerfel, der oben auf der Saeule die Farbe zeigt
        ps = [box("w", (0, 0, 0), (1.66, 1.66, 1.66), K("creme"), .10, 3)]
        for q in range(4): m = Rz(q * PI / 2); ps += [M(o, m @ T(0, -.835, 0) @ Rx(PI / 2)) for o in [box("fl", (0, 0, 0), (1.42, 1.42, .03), c, .04)] + zeichen(i, .52, .012, K("creme" if ZF[i] not in ("gelb", "weiss") else "nacht"), .03)]
        ps += [tube("k", [(sx * .80, sy * .80, -.74), (sx * .80, sy * .80, .74)], .055, GOLD(), 8) for sx in (-1, 1) for sy in (-1, 1)] + [sphere("e", (sx * .80, sy * .80, sz * .80), .10, GOLD(), 12, 8) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]; done(f"farbwuerfel{i}", ps, False, None, .4)
    # Saeule in der Mitte: Trommel zum Draufhauen, Mast, darueber der Schirm
    ps = [lathe("tr", [(0, -.5), (1.42, -.5), (1.50, -.42), (1.52, 1.10), (1.42, 1.20), (0, 1.20)], K("rot"), 44), torus("r", (0, 0, 1.12), 1.50, .09, GOLD(), 56, 10), torus("r", (0, 0, .02), 1.50, .09, GOLD(), 56, 10)]
    for q in range(10): a0, a1 = math.tau * q / 10, math.tau * (q + 1) / 10; am = (a0 + a1) / 2; ps.append(tube("sn", [(C(a) * 1.545, S(a) * 1.545, z) for a, z in ((a0, 1.04), (am, .10), (a1, 1.04))], .032, K("creme"), 6))
    ps += [lathe("ke", [(1.40, 1.20), (1.10, 1.36), (.42, 1.62), (.20, 1.95), (.15, 2.4), (.14, 3.2)], K("creme"), 36), streif([(1.12, 1.355), (.44, 1.61), (.22, 1.95)][::-1], 12, [K("violett"), K("gelb")], 3), torus("rk", (0, 0, 3.05), .22, .05, GOLD(), 24, 8), lathe("te", [(0, 3.12), (.62, 3.18), (.66, 3.26), (.60, 3.32), (0, 3.34)], K("violett"), 32), lathe("dt", [(0, 5.28), (.62, 5.30), (.66, 5.36), (.62, 5.42), (0, 5.42)], K("violett"), 32), tube("mi", [(0, 0, 3.2), (0, 0, 5.4)], .10, GOLD(), 10)]
    ps += [streif([(2.1, 5.62), (2.08, 5.74), (1.3, 6.15), (.55, 6.75), (.1, 7.35), (0, 7.4)], 12, [F_("rot"), F_("creme")], 5, lambda a, r, z, u: (r, z - .10 * S(PI * u) * min(1, r)), dick=.05), sphere("sk", (0, 0, 7.5), .20, GOLD(), 16, 12), lathe("ds", [(0, 5.42), (.20, 5.44), (.16, 5.8), (0, 6.6)], GOLD(), 16)]
    fertig("farbsaeule", ps, birnen([(C(a) * 2.14, S(a) * 2.14, 5.62) for a in np.linspace(0, math.tau, 24, False)], .065, ("warm", "rot", "warm", "gelb")), False, None, .8)
    # Unterbau: Kranz aus Balken mit Netz, damit man weich landet
    ps = []
    for i in range(12): a = math.tau * (i + .5) / 12; x, y = C(a) * 6.7, S(a) * 6.7; ps += [lathe("pf", [(0, -.6), (.22, -.6), (.22, .1), (.14, .2), (.13, 1.5), (.22, 1.6), (.22, 1.7), (0, 1.75)], K("violett"), 16, (x, y, 0)), sphere("k", (x, y, 1.85), .15, GOLD(), 14, 10)]
    ps += [torus("ho", (0, 0, 1.45), 6.7, .09, GOLD(), 96, 8), torus("hu", (0, 0, .55), 6.7, .06, K("rot"), 96, 6), lathe("sm", [(0, .16), (3.0, .15), (5.4, .12), (6.4, .02), (6.5, -.10)], mat("t_paper", (.9, .85, .7), 0, .9), 48)]
    done("farbkranz", ps, True, None, .8)

# ================================================================ Drehturm
def turm():
    # Fuss
    ps = [lathe("f", [(0, -.5), (2.5, -.5), (2.55, .0), (2.45, .35), (2.0, .50), (1.9, .85), (1.55, 1.0), (0, 1.0)], K("violett"), 48), torus("g", (0, 0, .36), 2.44, .07, GOLD(), 64, 8), torus("g", (0, 0, .92), 1.78, .07, GOLD(), 56, 8)]
    for q in range(12): a = math.tau * q / 12; ps.append(M(stern(.17, .075, 0, .03, K("gelb")), Rz(a) @ T(1.98, 0, .68) @ Ry(PI / 2 - .28) @ Rz(PI / 2)))
    fertig("turmfuss", ps, birnen([(C(a) * 2.50, S(a) * 2.50, .15) for a in np.linspace(0, math.tau, 24, False)], .075, ("warm", "blau")), True, 0., .8)
    # Saeulenstueck, 2,2 m hoch, Streifen laufen von Stueck zu Stueck weiter
    H = 2.2; n, m = 48, 16; v = [(C(math.tau * (i / n - j / m / 3)) * .85, S(math.tau * (i / n - j / m / 3)) * .85, H * j / m) for j in range(m + 1) for i in range(n)]; f, mi = [], []
    for j in range(m):
        for i in range(n): f.append([j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i]); mi.append((i // 8) % 2)
    o = obj("s", v, f, K("rot")); o.data.materials.append(K("creme")); [setattr(p, "material_index", q) for p, q in zip(o.data.polygons, mi)]
    done("turmsaeule", [o, torus("r", (0, 0, 0), .88, .09, GOLD(), 44, 10), torus("r", (0, 0, H), .88, .09, GOLD(), 44, 10)], False, None, .5)
    # Arm mit Brett: Nabe, Traeger, rundes Trittbrett bei 3,9 m
    for i, (c, d) in enumerate((("blau", "gelb"), ("gelb", "rot"), ("tuerkis", "creme"))):
        ps = [lathe("n", [(.86, -.42), (1.12, -.42), (1.16, -.36), (1.16, -.02), (1.12, .04), (.86, .04)], K(c), 40), torus("ng", (0, 0, -.19), 1.17, .05, GOLD(), 44, 8)] + [tube("tr", [(1.1, y, -.22), (3.9, y * .8, -.22)], .075, GOLD(), 10) for y in (-.42, .42)] + [tube("st", [(.95, 0, -1.15), (2.0, 0, -.70), (3.0, 0, -.28)], .06, EM("iron"), 8)] + [tube("qu", [(x, -.42, -.22), (x + .5, .42, -.22)], .04, EM("iron"), 6) for x in (1.4, 2.0, 2.6)]
        ps += [M(q, T(3.9, 0, -.30)) for q in [lathe("p", [(0, 0), (1.10, 0), (1.22, .05), (1.24, .20), (1.18, .28), (0, .28)], K(c), 40), torus("pr", (0, 0, .24), 1.19, .05, GOLD(), 44, 8), lathe("d", [(0, .292), (1.04, .292), (1.05, .28)], K(d), 40), stern(.74, .32, .294, .010, K(c))]]; done(f"turmarm{i}", ps, False, None, .5)
    # Ausleger mit Boxhandschuh, fegt ueber die Bretter
    ps = [lathe("n", [(.86, -.16), (1.05, -.16), (1.08, 0), (1.05, .16), (.86, .16)], K("schwarz"), 36), tube("a", [(1.0, 0, 0), (2.9, 0, 0)], .09, GOLD(), 10)] + [torus("fd", (1.2 + .13 * q, 0, 0), .17, .03, EM("iron"), 18, 6, Euler((0, PI / 2, 0))) for q in range(11)]
    ps += [sphere("h", (3.55, 0, 0), (.62, .46, .50), K("rot"), 30, 22), sphere("d", (3.40, -.36, .18), (.36, .20, .20), K("rot"), 20, 14, Euler((0, .2, .25))), lathe("m", [(.36, 0), (.42, .06), (.42, .36), (.36, .42)], K("creme"), 28)]; M(ps[-1], T(2.66, 0, 0) @ Ry(PI / 2)); ps += [torus("mr", (2.88, 0, 0), .425, .035, K("rot"), 28, 6, Euler((0, PI / 2, 0))), tube("na", [(3.2 + .1 * q, -.47 + .012 * (q - 4) ** 2, -.12) for q in range(9)], .014, K("creme"), 5)]; done("turmhandschuh", ps, False, None, .4)
    # Krone: Plattform mit Zeltdach-Kragen
    ps = [lathe("k", [(0, -.5), (.9, -.5), (1.3, -.36), (1.9, -.12), (1.96, 0), (1.90, .06), (0, .06)], K("violett"), 48), torus("g", (0, 0, .02), 1.94, .07, GOLD(), 56, 8), lathe("d", [(0, .072), (1.72, .072), (1.74, .05)], K("creme"), 44), stern(1.25, .54, .074, .010, K("rot"))]
    v, f, mi = [], [], []
    for i in range(16):
        b0 = len(v); a0 = math.tau * i / 16
        for k in range(7): a = a0 + math.tau / 16 * k / 6; v += [(C(a) * 1.97, S(a) * 1.97, -.02), (C(a) * 2.0, S(a) * 2.0, -.18 - .34 * S(PI * k / 6) ** .7)]
        for k in range(6): f.append([b0 + 2 * k, b0 + 2 * k + 1, b0 + 2 * k + 3, b0 + 2 * k + 2]); mi.append(i % 2)
    b = obj("bo", v, f, F_("rot")); b.data.materials.append(F_("gelb")); [setattr(p, "material_index", q) for p, q in zip(b.data.polygons, mi)]; mod(b, "SOLIDIFY", thickness=.04, offset=0.); fertig("turmkrone", ps + [b], birnen([(C(a) * 2.02, S(a) * 2.02, .02) for a in np.linspace(0, math.tau, 20, False)], .07, ("warm", "blau")), True, None, .6)

# ================================================================ Kegelbahn mit Rinnen
def bahn():
    L0, L1, B, G, U = -10., 10., 1.95, .92, .52; ps = [box("b", ((L0 + L1) / 2, y, -.06), (L1 - L0, .315, .12), HOLZ(), .008, 1) for y in np.linspace(-B + .1625, B - .1625, 12)]
    ps += [box("un", (0, 0, -.42), (20.3, 2 * (B + G) + .3, .22), K("nacht"), .02)] + [box("wa", (0, s * (B + .02), -.27), (20, .05, .40), HOLZ(), .01) for s in (-1, 1)]
    for s in (-1, 1):
        pr = [(s * (B + .04 + G / 2 - C(a) * G / 2), -.02 - S(a) * .30) for a in np.linspace(0, PI, 13)]; v = [(x, y, z) for x in (L0, L1) for y, z in pr]; o = obj("ri", v, [[i, i + 1, i + 14, i + 13] for i in range(12)], EM("brass")); mod(o, "SOLIDIFY", thickness=.03, offset=0.); ps.append(o)
        ps += [box("rl", (0, s * (B + G + .16), .02), (20.4, .24, .74), K("violett"), .07, 2), tube("gl", [(-10.2, s * (B + G + .16), .42), (10.2, s * (B + G + .16), .42)], .055, GOLD(), 8)]
    # Rampe zum Drauflaufen, Pfeile zum Zielen, Tor am Ende mit Vorhang
    W = 2 * (B + G) + .3; r = obj("ra", [(-13.0, -W / 2, -.62), (-13.0, W / 2, -.62), (-10.1, W / 2, 0), (-10.1, -W / 2, 0), (-10.1, -W / 2, -.62), (-10.1, W / 2, -.62)], [[0, 3, 2, 1], [0, 1, 5, 4], [2, 3, 4, 5], [0, 4, 3], [1, 2, 5]], HOLZ(), False); ps += [r] + [box("rk", (-11.5 + q * .0, s * (W / 2), -.27), (.01, .01, .01), GOLD(), 0) for s in () for q in (0,)] + [M(box("rs", (0, 0, 0), (2.98, .10, .08), K("rot"), .02), T(-11.55, s * W / 2, -.28) @ Ry(-math.atan2(.62, 2.9))) for s in (-1, 1)] + [M(box("rq", (0, 0, 0), (.09, W - .3, .05), K("rot"), .02), T(-12.6 + q * .75, 0, -.62 + (.4 + q * .75) * .62 / 2.9 + .01)) for q in range(4)]
    ps += [flach([(-5.6 - abs(y) * .5 + a, y + b_ * .16) for a, b_ in ((-.5, -1), (.25, 0), (-.5, 1))], .001, .008, K("rot")) for y in (-1.3, -.65, 0, .65, 1.3)] + [flach([(x + C(a) * .07, y + S(a) * .07) for a in np.linspace(0, math.tau, 12, False)], .001, .007, K("nacht")) for x in (-8.6, -8.0) for y in (-1.3, -.65, 0, .65, 1.3)] + [box("fl", (-4.0, 0, .003), (.10, 2 * B, .008), K("schwarz"), 0)]
    ps += [box("pf", (8.9, s * (B + G + .20), 1.55), (.42, .42, 3.5), K("rot"), .06, 2) for s in (-1, 1)] + [sphere("pk", (8.9, s * (B + G + .20), 3.52), .30, GOLD(), 18, 12) for s in (-1, 1)] + [box("ks", (8.9, 0, 3.0), (.34, W - .1, .80), K("nacht"), .08, 2), M(schrift("Alle Zehne", .66, K("gelb"), .04, .012, "Lobster"), T(8.70, 0, 3.0) @ Rz(-PI / 2)), box("rw", (10.35, 0, .75), (.22, W, 2.9), K("rot"), .06, 2)] + [box("sw", (9.6, s * (B + G + .20), .75), (1.5, .16, 2.9), K("rot"), .05, 2) for s in (-1, 1)]
    v = []; nx, nz = 70, 4
    for i in range(nx + 1):
        for j in range(nz + 1): y = -W / 2 + .2 + (W - .4) * i / nx; v.append((9.05 + .07 * S(i * 1.35), y, 1.72 + .92 * j / nz))
    ps.append(obj("vo", v, [[i * (nz + 1) + j, (i + 1) * (nz + 1) + j, (i + 1) * (nz + 1) + j + 1, i * (nz + 1) + j + 1] for i in range(nx) for j in range(nz)], F_("creme"))); mod(ps[-1], "SOLIDIFY", thickness=.03)
    fertig("kegelbahn", ps, birnen([(8.68, y, z) for z in (2.62, 3.38) for y in np.linspace(-2.5, 2.5, 13)] + [(x, s * (B + G + .02), .32) for s in (-1, 1) for x in np.linspace(-9.6, 7.8, 14)], .06, ("warm", "rot")), True, None, .8, 18)
    k = sphere("k", (0, 0, 0), .56, K("blau"), 48, 32); done("kegelkugel", [k] + [sphere("l", Vector(d).normalized() * .535, .078, K("schwarz"), 12, 8) for d in ((.1, -.5, 1), (-.25, -.4, 1), (-.05, -.8, 1))] + [torus("s", (0, 0, 0), .562, .026, K("gelb"), 56, 6), torus("s", (0, 0, 0), .562, .026, K("gelb"), 56, 6, Euler((PI / 2, 0, 0)))], False, None, .2)
    # Stehauf-Clown auf einer Schiene: rutscht quer ueber die Bahn und haelt Kugeln auf
    kp = lathe("ba", [(0, .04), (.30, .08), (.50, .24), (.56, .50), (.50, .78), (.34, 1.02), (.22, 1.10)], K("gelb"), 36); ps = [kp] + [torus("gu", (0, 0, .50), .565, .035, K("rot"), 40, 8)] + [sphere("kn", (0, -C(a) * .56, .50 + S(a) * .52), .055, K("rot"), 12, 8) for a in (.45, .85)] + [streif([(.20, 1.06), (.46, 1.10), (.50, 1.16), (.18, 1.20)], 14, [F_("rot"), F_("creme")], 4, lambda a, r, z, u: (r, z + .05 * S(u * math.tau)))]
    ps += [sphere("ko", (0, 0, 1.46), (.34, .32, .34), K("creme"), 32, 22), sphere("na", (0, -.35, 1.44), .085, K("rot"), 16, 12)] + [sphere("hr", (s * .34, .04, 1.50 + .10 * q), (.15 - .02 * q, .14, .13), K("orange"), 14, 10) for s in (-1, 1) for q in (0, 1)] + [sphere("au", (s * .125, -.285, 1.55), (.04, .02, .06), K("schwarz"), 12, 8) for s in (-1, 1)] + [tube("ab", [(s * .125 - .06, -.275, 1.66), (s * .125, -.275, 1.70), (s * .125 + .06, -.272, 1.66)], .014, K("schwarz"), 5) for s in (-1, 1)] + [tube("mu", [(.17 * S(t), -.30 + .06 * S(t) ** 2, 1.33 - .075 * C(t)) for t in np.linspace(-1.3, 1.3, 12)], .022, K("rot"), 6), lathe("hu", [(.25, 1.74), (.16, 1.98), (.02, 2.30), (0, 2.31)], K("violett"), 24), sphere("bo", (0, 0, 2.34), .075, K("gelb"), 12, 8)] + [tube("ar", [(s * .46, -.06, .86), (s * .66, -.12, .80), (s * .74, -.18, .98)], [.09, .075, .06], K("gelb"), 10) for s in (-1, 1)] + [sphere("ha", (s * .76, -.20, 1.05), .10, K("weiss"), 14, 10) for s in (-1, 1)]
    done("stehauf", ps, False, None, .5); done("stehaufschiene", [box("s", (0, 0, .015), (.34, 4.3, .03), EM("iron"), .008), box("n", (0, 0, .032), (.10, 4.2, .006), K("schwarz"), 0)] + [box("e", (0, s * 2.12, .06), (.44, .10, .14), GOLD(), .02) for s in (-1, 1)], False, None, .2)

# ================================================================ Karten, Startgong, Einstieg
def spielzeug():
    done("memo4", [q for q in karte(1.9, 2.5, .14, "karo", "blau", "violett", "gelb") if True][:2] + zeichen(4, .58, .001, K("blau"), .012) + rueck("violett", "gelb"), False); done("memo5", karte(1.9, 2.5, .14, "karo", "orange", "violett", "gelb")[:2] + zeichen(5, .56, .001, K("orange"), .012) + rueck("violett", "gelb"), False)
    # Gong im Rahmen; das Fell heisst sw und federt beim Schlag
    a = [lathe("fu", [(0, 0), (.30, 0), (.30, .10), (.12, .22), (.09, .4)], K("violett"), 20, (s * 1.0, 0, 0)) for s in (-1, 1)] + [tube("pf", [(s * 1.0, 0, .2), (s * 1.0, 0, 2.55)], .09, K("rot"), 12) for s in (-1, 1)] + [tube("ob", [(-1.25, 0, 2.62), (-.6, 0, 2.52), (0, 0, 2.50), (.6, 0, 2.52), (1.25, 0, 2.62)], .10, K("rot"), 12), box("qu", (0, 0, .28), (2.0, .16, .12), K("rot"), .03)] + [sphere("kn", (s * 1.28, 0, 2.64), .13, GOLD(), 14, 10) for s in (-1, 1)]
    b = [M(q, T(0, 0, 1.42) @ Rx(PI / 2)) for q in [lathe("g", [(0, .10), (.18, .10), (.24, .05), (.62, .03), (.74, 0), (.78, -.10), (.74, -.12), (.70, -.02), (.6, 0), (0, 0)], EM("brass"), 48), torus("gr", (0, 0, .035), .50, .015, GOLD(), 48, 6)]] + [tube("se", [(s * .42, 0, 2.06), (s * .42, 0, 2.50)], .025, K("creme"), 6) for s in (-1, 1)]
    p, q = join(a, "stem"), join(b, "sw"); bake_ao(p, [q], ground=0.); wear(p); bake_ao(q, [p]); wear(q); export("startgong", [p, q]); [bpy.data.objects.remove(x) for x in (p, q)]
    # Einstieg am Riesenrad: Steg mit Stufen und Kordel
    W, D, H = 5.6, 1.9, .52; ps = [box("ko", (0, 0, H / 2 - .2), (W, D, H + .3), K("violett"), .05, 2)] + [box("br", (-W / 2 + .14 + i * (W - .28) / 19, 0, H + .01), ((W - .28) / 19 - .02, D + .04, .06), HOLZ(), .01) for i in range(20)] + [box("st", (s * (W / 2 + .30), 0, .10), (.62, D - .3, .32), HOLZ(), .03, 2) for s in (-1, 1)] + [tube("gk", [(-W / 2, -D / 2 - .02, H - .1), (W / 2, -D / 2 - .02, H - .1)], .045, GOLD(), 8)]
    for x in (-2.6, -1.1, 1.1, 2.6): ps += [lathe("ps", [(0, H), (.16, H + .03), (.15, H + .07), (.045, H + .12), (.04, H + .92), (.08, H + .95), (.085, H + 1.02), (0, H + 1.08)], GOLD(), 16, (x, -D / 2 + .16, 0))]
    for a, b in ((-2.6, -1.1), (1.1, 2.6)): ps.append(tube("ko", [(a + (b - a) * t, -D / 2 + .16, H + .90 - .26 * S(PI * t)) for t in np.linspace(0, 1, 14)], .045, K("rot"), 8))
    fertig("radsteg", ps, birnen([(x, -D / 2 - .03, H - .28) for x in np.linspace(-2.5, 2.5, 13)], .06, ("warm", "rot")), True, 0., .7)
def rueck(back, rand, w=1.9, h=2.5, d=.14):
    ps = [flach([(sx * (w * .46 - .2) + C(a) * .2, sy * (h * .47 - .2) + S(a) * .2) for sx, sy, a0 in ((1, 1, 0), (-1, 1, PI / 2), (-1, -1, PI), (1, -1, 3 * PI / 2)) for a in np.linspace(a0, a0 + PI / 2, 6)], -d - .010, .010, K(back))]
    for i in range(-3, 4):
        for j in range(-4, 5):
            x, y = i * w * .125 + (j % 2) * w * .0625, j * h * .10
            if abs(x) < w * .42: ps.append(flach([(x + a * .55, y + c * .55) for a, c in karo(w * .055)], -d - .020, .012, K(rand)))
    return ps

# ================================================================ Requisiten, die herumstehen
def koffer_(w, d, h, c, k, z, gurt=True):
    ps = [box("k", (0, 0, z + h / 2), (w, d, h), K(c), .07, 3), box("s", (0, 0, z + h * .62), (w + .02, d + .02, .035), K("schwarz"), .005)] + [box("e", (sx * (w / 2 - .06), sy * (d / 2 - .06), z + zz), (.20, .20, .18), HOLZ(), .04, 2) for sx in (-1, 1) for sy in (-1, 1) for zz in (.09, h - .09)]
    ps += [tube("g", [(-.18, -d / 2 - .01, z + h * .42), (-.18, -d / 2 - .10, z + h * .42), (.18, -d / 2 - .10, z + h * .42), (.18, -d / 2 - .01, z + h * .42)], .032, HOLZ(), 8)] + [box("v", (s * w * .30, -d / 2 - .015, z + h * .62), (.12, .05, .16), GOLD(), .015) for s in (-1, 1)]
    if gurt: ps += [box("b", (s * w * .30, 0, z + h / 2), (.12, d + .03, h + .03), K(k), .02) for s in (-1, 1)]
    return ps
def requisiten():
    r = random.Random(8)
    # Kofferstapel (1,95 hoch, begehbar) und grosse Reisetruhe (1,0 hoch)
    ps = koffer_(1.9, 1.25, .75, "rot", "creme", 0) + [M(q, Rz(.16)) for q in koffer_(1.62, 1.10, .62, "tuerkis", "gelb", .75)] + [M(q, Rz(-.12)) for q in koffer_(1.45, 1.05, .58, "gelb", "violett", 1.37, False)]
    ps += [M(o, T(-.35, -.64, .30) @ Rx(PI / 2)) for o in [lathe("a", [(0, 0), (.17, 0), (.17, .012), (0, .012)], K("creme"), 24), stern(.12, .05, .012, .006, K("blau"))]] + [M(box("a", (0, 0, 0), (.34, .22, .012), K("weiss"), .01), T(.32, -.565, .98) @ Rz(.16) @ Rx(PI / 2) @ Rz(.2))]; done("koffer0", ps, True, 0., .7)
    ps = [box("k", (0, 0, .40), (2.1, 1.35, .72), K("blau"), .05, 2)] + [M(lathe("d", [(0, -1.05), (.675, -1.05), (.675, 1.05), (0, 1.05)], K("blau"), 36, (0, 0, 0), PI), T(0, 0, .76) @ Rz(PI / 2) @ Rx(PI / 2))]; ps[1].data.transform(Matrix.Diagonal((1, 1, .36, 1)) @ T(0, 0, 0)); ps[1].data.transform(T(0, 0, .76 * (1 - .36)))
    ps += [box("bl", (x, 0, .42), (.13, 1.39, .78), HOLZ(), .02) for x in (-.85, 0, .85)] + [tube("bd", [(x, C(a) * .69, .76 + S(a) * .255) for a in np.linspace(0, PI, 16)], .06, HOLZ(), 6) for x in (-.85, 0, .85)] + [box("ln", (0, 0, .76), (2.14, 1.40, .07), GOLD(), .02), box("sl", (0, -.70, .70), (.26, .06, .30), GOLD(), .03, 2)] + [torus("gr", (s * 1.08, 0, .52), .14, .03, GOLD(), 20, 8, Euler((0, PI / 2, 0))) for s in (-1, 1)] + [M(stern(.2, .09, 0, .02, K("gelb")), T(s * .43, -.685, .40) @ Rx(PI / 2)) for s in (-1, 1)]; done("koffer1", ps, True, 0., .7)
    # Trommelturm, 2,6 hoch
    ps = []; z = 0.
    for R, h, c in ((1.30, 1.05, "blau"), (1.05, .85, "rot"), (.85, .70, "gruen")):
        ps += [lathe("t", [(0, z), (R, z), (R, z + h), (0, z + h)], K(c), 40), torus("g", (0, 0, z + .08), R, .065, GOLD(), 44, 8), torus("g", (0, 0, z + h - .07), R, .065, GOLD(), 44, 8), lathe("fe", [(0, z + h + .012), (R * .93, z + h + .010), (R * .96, z + h - .02)], mat("t_paper", (.9, .85, .7), 0, .9), 40)]
        for q in range(9): a0, a1 = math.tau * q / 9, math.tau * (q + 1) / 9; am = (a0 + a1) / 2; ps.append(tube("sn", [(C(a) * R * 1.02, S(a) * R * 1.02, zz) for a, zz in ((a0, z + h - .12), (am, z + .12), (a1, z + h - .12))], .024, K("creme"), 5))
        z += h
    done("trommelturm", ps, True, 0., .7)
    # Elefant aus Holz auf einem Podest, Gelenke mit Messingnaegeln
    E_ = K("tuerkis"); z = .75; ps = podest(1.35, .75, "rot", "creme", 1.2) + [sphere("kp", (0, .20, z + 1.62), (.78, .98, .76), E_, 40, 28), sphere("ko", (0, -.98, z + 2.06), (.56, .54, .58), E_, 36, 26)]
    ps += [tube("ru", [(0, -1.42, z + 1.98), (0, -1.72, z + 1.72), (0, -1.88, z + 1.90), (0, -1.96, z + 2.35), (0, -1.86, z + 2.72)], [.23, .19, .16, .13, .12], E_, 18), sphere("rs", (0, -1.86, z + 2.74), (.13, .12, .06), K("pink"), 14, 8)] + [torus("rr", (0, y, zz), rr, .012, K("nacht"), 20, 5, Euler((ang, 0, 0))) for y, zz, rr, ang in ((-1.60, z + 1.82, .195, .85), (-1.86, z + 1.86, .163, .2), (-1.94, z + 2.2, .143, -.05))]
    for s in (-1, 1):
        o = sphere("oh", (0, 0, 0), (.50, .07, .56), E_, 28, 18); ps.append(M(o, T(s * .74, -.82, z + 2.14) @ Rz(s * .55))); o = sphere("oi", (0, 0, 0), (.37, .05, .42), K("pink"), 24, 14); ps.append(M(o, T(s * .75, -.865, z + 2.12) @ Rz(s * .55)))
        ps += [tube("sz", [(s * .22, -1.38, z + 1.80), (s * .30, -1.62, z + 1.62), (s * .30, -1.82, z + 1.70)], [.075, .06, .02], K("weiss"), 12), sphere("au", (s * .24, -1.44, z + 2.24), (.06, .04, .08), K("schwarz"), 14, 10), sphere("ag", (s * .225, -1.475, z + 2.27), .018, K("weiss"), 8, 6)]
        for y in (-.42, .72): ps += [lathe("be", [(0, z), (.33, z), (.34, z + .10), (.28, z + .22), (.27, z + 1.1), (.30, z + 1.4), (0, z + 1.45)], E_, 26, (s * .42, y, 0)), torus("bf", (s * .42, y, z + .10), .335, .03, GOLD(), 26, 6)] + [sphere("ze", (s * .42 + d, y - .30 + abs(d) * .25, z + .09), (.07, .05, .08), K("creme"), 10, 8) for d in (-.15, 0, .15)]
        ps.append(sphere("ng", (s * .78, .72, z + 1.28), .07, GOLD(), 12, 8))
    ps += [tube("sw", [(0, 1.15, z + 1.72), (0, 1.38, z + 1.40), (0, 1.42, z + 1.05)], [.06, .04, .035], E_, 8), sphere("qs", (0, 1.42, z + .96), (.08, .08, .14), K("gelb"), 12, 8)]
    # Decke auf dem Ruecken, Hut
    n, m = 20, 16; v = [(C(a) * .80, .20 + y, z + 1.62 + S(a) * .785 * math.sqrt(max(.05, 1 - (y / 1.02) ** 2)) + .015) for y in np.linspace(-.48, .48, m + 1) for a in np.linspace(.18, PI - .18, n + 1)]; o = obj("de", v, [[j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i] for j in range(m) for i in range(n)], F_("rot")); mod(o, "SOLIDIFY", thickness=.05, offset=1.); ps.append(o); ps += [tube("dk", [v[j * (n + 1) + i] for i in range(n + 1)], .035, GOLD(), 6) for j in (0, m)] + [tube("dk", [v[j * (n + 1) + i] for j in range(m + 1)], .035, GOLD(), 6) for i in (0, n)]
    ps += [lathe("hu", [(0, 0), (.30, 0), (.32, .03), (.20, .05), (.19, .30), (0, .31)], K("violett"), 26), torus("hb", (0, 0, .09), .195, .025, GOLD(), 26, 6)]; [M(q, T(0, -.92, z + 2.60) @ Rx(.12)) for q in ps[-2:]]; done("elefant", ps, False, 0., 1.0)
    # Seeloewe balanciert einen Ball
    z = .9; N_ = K("nacht"); ps = podest(1.05, .9, "blau", "gelb", .92) + [tube("ko", [(0, .95, z + .14), (0, .60, z + .28), (0, .10, z + .46), (0, -.28, z + .92), (0, -.36, z + 1.36), (0, -.42, z + 1.66)], [.10, .26, .42, .38, .27, .23], N_, 24), sphere("kf", (0, -.50, z + 1.74), (.26, .32, .25), N_, 26, 18), sphere("sn", (0, -.78, z + 1.80), (.16, .16, .13), N_, 20, 14), sphere("ns", (0, -.92, z + 1.86), .05, K("schwarz"), 12, 8), sphere("bu", (0, -.36, z + .80), (.29, .28, .46), K("creme"), 22, 16)]
    ps += [M(sphere("fl", (0, 0, 0), (.40, .20, .055), N_, 20, 12), T(s * .55, -.22, z + .16) @ Rz(s * -.5) @ Ry(s * .35)) for s in (-1, 1)] + [M(sphere("sf", (0, 0, 0), (.16, .34, .045), N_, 18, 10), T(s * .16, 1.16, z + .12) @ Rz(s * -.45)) for s in (-1, 1)] + [sphere("au", (s * .15, -.70, z + 1.90), (.035, .03, .045), K("weiss"), 10, 8) for s in (-1, 1)] + [sphere("ap", (s * .155, -.725, z + 1.90), (.02, .018, .028), K("schwarz"), 8, 6) for s in (-1, 1)] + [tube("ba", [(s * .08, -.88, z + 1.77), (s * .30, -.94, z + 1.72 + d)], .008, K("creme"), 4) for s in (-1, 1) for d in (-.06, .02, .10)]
    ps += [torus("kr", (0, -.37, z + 1.30), .285, .05, K("rot"), 26, 8)] + [streif([(0, -.40)] + [(S(t) * .40, -C(t) * .40) for t in np.linspace(.15, PI - .15, 12)] + [(0, .40)], 6, [K("rot"), K("creme"), K("gelb"), K("creme"), K("tuerkis"), K("creme")], 5)]; M(ps[-1], T(0, -.90, z + 2.32)); done("seeloewe", ps, False, 0., .8)
    # Hanteln: eine grosse Stange mit Kugeln auf Boecken
    ps = [tube("st", [(-1.5, 0, 1.02), (1.5, 0, 1.02)], .07, EM("iron"), 12)] + [sphere("ku", (s * 1.28, 0, 1.02), .52, K("schwarz"), 32, 22) for s in (-1, 1)] + [torus("kr", (s * (1.28 - .47), 0, 1.02), .17, .05, GOLD(), 20, 8, Euler((0, PI / 2, 0))) for s in (-1, 1)] + [tube("bk", [(x, s * .42, 0), (x, 0, .98), (x, s * .10, 1.12)], .06, K("rot"), 10) for x in (-.55, .55) for s in (-1, 1)] + [tube("bq", [(x, -.28, .34), (x, .28, .34)], .04, K("rot"), 8) for x in (-.55, .55)] + [M(schrift("500", .30, K("creme"), .012, 0, "BowlbyOneSC"), T(s * 1.28, -.515, 1.02)) for s in (-1, 1)] + [M(schrift("500", .30, K("creme"), .012, 0, "BowlbyOneSC"), T(s * 1.28, .515, 1.02) @ Rz(PI)) for s in (-1, 1)]; done("hantel", ps, False, 0., .6)
    # Zauberhut mit Hase und Stab
    ps = [lathe("hu", [(0, .02), (1.02, .02), (1.08, .10), (1.18, 1.42), (1.24, 1.50), (1.66, 1.56), (1.74, 1.64), (1.62, 1.70), (1.18, 1.62), (1.08, 1.50), (.98, .5), (0, .45)], K("schwarz"), 56), lathe("ba", [(1.105, .30), (1.13, .32), (1.165, .72), (1.14, .74)], K("rot"), 56), lathe("fu", [(1.10, 1.44), (0, 1.40)], F_("rot"), 40)]
    ps += [sphere("hk", (.1, 0, 1.86), (.38, .34, .36), K("weiss"), 28, 20), sphere("hb", (.1, .05, 1.42), (.46, .40, .40), K("weiss"), 24, 16)] + [tube("ho", [(.1 + s * .14, .02, 2.10), (.1 + s * .19, .05, 2.45), (.1 + s * (.22 if s < 0 else .42), .05, 2.78 if s < 0 else 2.62)], [.09, .115, .05], K("weiss"), 12) for s in (-1, 1)] + [tube("hi", [(.1 + s * .15, -.06, 2.18), (.1 + s * .19, -.045, 2.42)], .045, K("pink"), 8) for s in (-1, 1)] + [sphere("na", (.1, -.34, 1.86), (.05, .035, .035), K("pink"), 10, 8)] + [sphere("au", (.1 + s * .14, -.29, 1.96), (.04, .03, .055), K("schwarz"), 12, 8) for s in (-1, 1)] + [sphere("ba", (.1 + s * .10, -.30, 1.78), (.11, .07, .085), K("weiss"), 14, 10) for s in (-1, 1)] + [box("zh", (.1, -.355, 1.69), (.10, .025, .10), K("creme"), .01)] + [sphere("pf", (.1 + s * .42, -.42 + .1 * (s > 0), 1.64), (.13, .17, .10), K("weiss"), 16, 12) for s in (-1, 1)]
    ps += [tube("zs", [(1.05, -.80, 0.05), (.95, -1.30, .10), (.55, -2.3, .10)][1:], .06, K("schwarz"), 12), tube("zw", [(.55, -2.3, .10), (.47, -2.5, .10)], .063, K("weiss"), 12), tube("zw", [(.95, -1.30, .10), (1.03, -1.10, .10)], .063, K("weiss"), 12)]; done("zylinder", ps, False, 0., .8)
    # Zuckerwattewagen
    ps = [box("ka", (0, 0, .95), (2.3, 1.15, .95), K("pink"), .08, 3), box("bo", (0, 0, .46), (2.45, 1.25, .08), HOLZ(), .02), box("th", (0, -.05, 1.46), (2.5, 1.35, .09), HOLZ(), .03, 2)]
    for s in (-1, 1): ps += [M(q, T(-.72, s * .68, .44) @ Rx(PI / 2)) for q in [torus("ra", (0, 0, 0), .42, .05, K("creme"), 36, 8), lathe("nb", [(0, -.07), (.10, -.07), (.10, .07), (0, .07)], GOLD(), 16)] + [tube("sp", [(C(a) * .08, S(a) * .08, 0), (C(a) * .42, S(a) * .42, 0)], .025, K("creme"), 6) for a in np.linspace(0, math.tau, 10, False)]] + [tube("st", [(s * 1.1, .50, 1.45), (s * 1.1, .50, 2.75)], .045, GOLD(), 8), tube("st", [(s * 1.1, -.50, 1.45), (s * 1.1, -.50, 2.75)], .045, GOLD(), 8)]
    ps += [tube("be", [(1.0, s * .42, .45), (1.0, s * .42, .02)], .05, HOLZ(), 8) for s in (-1, 1)] + [tube("gr", [(1.15, -.45, .95), (1.65, -.45, 1.12), (1.65, .45, 1.12), (1.15, .45, .95)], .04, HOLZ(), 8), lathe("ke", [(0, 1.50), (.18, 1.50), (.52, 1.62), (.56, 1.82), (.53, 1.82), (.48, 1.66), (.1, 1.60), (.06, 1.78), (0, 1.80)], EM("brass"), 36, (-.45, 0, 0))]
    for x, y, zz, c in ((-.45, .0, 2.02, "pink"), (.45, -.25, 2.05, "pink"), (.85, .12, 2.0, "weiss"), (.35, .28, 2.08, "tuerkis")):
        w = sphere("wa", (x, y, zz), (.27, .27, .34), F_(c), 24, 18); displace(w, .10, 6., int(x * 10) + 20); ps += [w, tube("wh", [(x, y, 1.48), (x, y, zz - .2)], .02, HOLZ(), 6)]
    dach_ = [streif([(1.62, 0), (1.60, .08), (.9, .42), (.16, .72), (0, .74)], 12, [F_("pink"), F_("creme")], 4, lambda a, rr, zz, u: (rr, zz - .06 * S(PI * u) * min(1, rr)), dick=.04), sphere("dk", (0, 0, .80), .10, GOLD(), 14, 10)]; [M(q, T(0, 0, 2.74) @ Matrix.Diagonal((1, .66, 1, 1))) for q in dach_]; ps += dach_ + [M(q, T(-.02, -.60, .98)) for q in [box("sc", (0, 0, 0), (1.7, .05, .44), K("creme"), .03, 2), M(schrift("Zuckerwatte", .30, K("rot"), .015, 0, "Pacifico"), T(0, -.03, 0))]]; done("zuckerwatte", ps, False, 0., .7)
    # Plakatwand
    ps = [box("wa", (0, 0, 1.55), (3.0, .10, 1.95), HOLZ(), .03, 2)] + [box("pf", (s * 1.32, .10, 1.2), (.15, .15, 2.8), HOLZ(), .03, 2) for s in (-1, 1)] + [tube("sz", [(s * 1.32, .16, 1.5), (s * 1.32, .95, 0)], .055, HOLZ(), 8) for s in (-1, 1)] + [box("ra", (0, -.06, z), (3.1, .08, .11), K("rot"), .02) for z in (.58, 2.52)]
    for x, c, c2, t, sy, fo, gr in ((-.98, "gelb", "rot", "Heute!", 4, "Lobster", .28), (0, "rot", "creme", "MUTIG", 0, "Rye", .21), (.98, "blau", "gelb", "Lustig", 5, "CaveatBrush", .30)): ps += [box("pl", (x, -.066, 1.56), (.86, .012, 1.62), K(c), .004), M(schrift(t, gr, K(c2), .006, 0, fo), T(x, -.078, 2.16))] + [M(q, T(x, -.073, 1.52) @ Rx(PI / 2)) for q in zeichen(sy, .32, 0, K(c2), .010)] + [box("ls", (x, -.075, zz), (w, .006, .035), K(c2), 0) for zz, w in ((.98, .62), (.90, .5), (.82, .56))]
    done("plakat", ps, False, 0., .5)
    # Bank, Einrad, Keulen
    ps = [box("si", (0, y, .52), (2.3, .15, .06), K("rot" if i % 2 else "creme"), .015, 2) for i, y in enumerate((-.26, -.09, .08))] + [box("le", (0, .24 + .05 * i, .78 + i * .18), (2.3, .05, .14), K("rot" if i % 2 else "creme"), .015, 2) for i in range(3)] + [tube("fu", [(s * .95, -.32, 0), (s * .95, -.30, .44), (s * .95, .15, .47), (s * .95, .24, .60), (s * .95, .38, 1.24)], .05, EM("iron"), 10) for s in (-1, 1)] + [tube("fh", [(s * .95, .15, .47), (s * .95, .32, 0)], .05, EM("iron"), 10) for s in (-1, 1)] + [tube("al", [(s * .95, .30, .92), (s * .95, -.05, .94), (s * .95, -.32, .84), (s * .95, -.30, .48)], .035, GOLD(), 8) for s in (-1, 1)]; done("bank", ps, False, 0., .5)
    ps = [torus("re", (0, 0, .62), .56, .06, K("schwarz"), 44, 10, Euler((0, PI / 2, 0))), torus("fe", (0, 0, .62), .49, .03, GOLD(), 44, 8, Euler((0, PI / 2, 0)))] + [tube("sp", [(0, 0, .62), (0, C(a) * .49, .62 + S(a) * .49)], .012, GOLD(), 5) for a in np.linspace(0, math.tau, 14, False)] + [M(lathe("nb", [(0, -.10), (.07, -.10), (.07, .10), (0, .10)], K("rot"), 14), T(0, 0, .62) @ Ry(PI / 2))] + [tube("ga", [(s * .13, 0, .62), (s * .13, 0, 1.22), (0, 0, 1.34)], .035, K("rot"), 8) for s in (-1, 1)] + [tube("ss", [(0, 0, 1.30), (0, 0, 1.82)], .035, GOLD(), 8), sphere("sa", (0, .02, 1.88), (.13, .27, .07), K("schwarz"), 18, 10)] + [tube("pe", [(s * .10, 0, .62), (s * .20, -.02, .62), (s * .20, -.02 - s * .14, .62 - s * .16), (s * .36, -.02 - s * .14, .62 - s * .16)], .022, EM("iron"), 6) for s in (-1, 1)] + [box("pd", (s * .32, -.02 - s * .14, .62 - s * .16), (.14, .16, .04), K("schwarz"), .01) for s in (-1, 1)] + [tube("sd", [(.05, .1, 1.0), (.55, .42, .0)], .03, EM("iron"), 6), lathe("fp", [(0, 0), (.42, 0), (.42, .03), (0, .04)], HOLZ(), 20)]; done("einrad", ps, False, 0., .4)
    kl = [(0, 0), (.05, 0), (.075, .03), (.055, .08), (.05, .5), (.085, .75), (.16, 1.05), (.165, 1.25), (.10, 1.44), (.05, 1.48), (0, 1.48)]; ps = [lathe("kb", [(0, 0), (.42, 0), (.46, .06), (.40, .52), (.44, .58), (.36, .60), (.34, .20), (0, .20)], K("violett"), 28), torus("kg", (0, 0, .56), .42, .035, GOLD(), 30, 8)]
    for i, (c, a) in enumerate((("rot", .3), ("gelb", 2.4), ("tuerkis", 4.5))):
        q = [lathe("k", kl, K(c), 24), lathe("w", [(.094, .78), (.128, .90), (.126, .91)], K("creme"), 24), lathe("w", [(.166, 1.10), (.172, 1.15), (.170, 1.22), (.160, 1.25)], K("creme"), 24)]; ps += [M(o, Rz(a) @ T(.14, 0, .20) @ Ry(.26)) for o in q]
    done("keulen", ps, False, 0., .4)

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
