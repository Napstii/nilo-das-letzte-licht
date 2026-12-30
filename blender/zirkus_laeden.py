"""Kostuemwagen, Popcornbude mit Maschine, Popcornbecher, Schneiderpuppe, Hutstaender.  blender -b --python zirkus_laeden.py -- <gruppe...>
Alles hohl und begehbar gebaut: Wer hineinschaut, sieht einen eingerichteten Raum und keine schwarze Platte."""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zirkus_neu import *
PO, PB, KO = lambda: mat("popcorn", (.93, .86, .66), 0, .9), lambda: mat("popcorn_b", (.95, .72, .28), 0, .8), lambda: mat("popcorn_k", (.42, .20, .06), 0, .5)
def runde(x, z, b, h, y, d, m, r=.10, seg=6):
    """stehende Platte mit runden Ecken"""
    pts = []
    for cx, cz, a0 in ((x + b / 2 - r, z + h / 2 - r, 0), (x - b / 2 + r, z + h / 2 - r, PI / 2), (x - b / 2 + r, z - h / 2 + r, PI), (x + b / 2 - r, z - h / 2 + r, 1.5 * PI)): pts += [(cx + C(a0 + PI / 2 * k / seg) * r, cz + S(a0 + PI / 2 * k / seg) * r) for k in range(seg + 1)]
    n = len(pts); return obj("pl", [(a, y - d / 2, c) for a, c in pts] + [(a, y + d / 2, c) for a, c in pts], [list(range(n))[::-1], list(range(n, 2 * n))] + [[i, (i + 1) % n, (i + 1) % n + n, i + n] for i in range(n)], m, False)
def leiste(x, z, b, h, y, r, m, e=.08): return tube("le", [(x - b / 2 + e, y, z - h / 2), (x + b / 2 - e, y, z - h / 2), (x + b / 2, y, z - h / 2 + e), (x + b / 2, y, z + h / 2 - e), (x + b / 2 - e, y, z + h / 2), (x - b / 2 + e, y, z + h / 2), (x - b / 2, y, z + h / 2 - e), (x - b / 2, y, z - h / 2 + e), (x - b / 2 + e, y, z - h / 2)], r, m, 7)
def korn(c, s, r, f=(7, 5)):
    """ein aufgeplatztes Maiskorn: Mitte, vier bis fuenf ungleiche Blaetter, unten die braune Schale"""
    c = Vector(c); M_ = Euler((r.uniform(0, 6), r.uniform(0, 6), r.uniform(0, 6))).to_matrix(); ps = [sphere("k", c, s * .48, PB(), *f)]; n = r.choice((4, 5, 5) if f[0] > 5 else (3, 4))
    for i in range(n):
        a = math.tau * i / n + r.uniform(-.3, .3); h = r.uniform(-.35, .55); d = M_ @ Vector((C(a) * .52, S(a) * .52, h * .8)); q = s * r.uniform(.36, .56); ps.append(sphere("b", c + d * s, (q, q * r.uniform(.72, .95), q * r.uniform(.72, .95)), PO(), *f, Euler((r.uniform(0, 3), r.uniform(0, 3), 0))))
    if r.random() < .5: ps.append(sphere("sc", c + M_ @ Vector((0, 0, -.55)) * s, (s * .20, s * .20, s * .12), KO(), 6, 4))
    return ps
def tuete(w, h, k, seed, haufen=.34, label=True, dicht=.155):
    """Streifenkarton: vier leicht gewoelbte Waende mit gewelltem Rand, innen hell, randvoll mit Popcorn"""
    r = random.Random(seed); ps = []; n = 8; D = Vector((0, 0, 0)); ecke = [Vector((sx, sy, 0)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; seg = 6
    def wand(q, u, t):
        """q = Seite, u = 0..1 quer, t = 0..1 hoch"""
        b = (.72 + .28 * t) * w / 2; a, c = ecke[q], ecke[(q + 1) % 4]; p = a.lerp(c, u) * b; nor = (a + c) / 2; return Vector((p.x, p.y, t * h)) + nor * .035 * w * 4 * u * (1 - u) * S(PI * min(1., t * 1.1)) * .5
    for q in range(4):
        for i in range(n):
            v = []; m_ = K("rot") if i % 2 == 0 else K("creme")
            for t in (0, .33, .66, 1.):
                for j in range(seg + 1): u = (i + j / seg) / n; p = wand(q, u, t); p.z += (.060 * w * S(PI * j / seg)) if t == 1. else 0.; v.append(p)
            o = obj("t", v, [[a * (seg + 1) + j, a * (seg + 1) + j + 1, (a + 1) * (seg + 1) + j + 1, (a + 1) * (seg + 1) + j] for a in range(3) for j in range(seg)], m_); ps.append(o)
    ha = join(ps, "h"); weld(ha, 1e-4); mod(ha, "SOLIDIFY", thickness=.022 * w, offset=-1.); ps = [ha]; ps.append(box("bo", (0, 0, .02), (w * .70, w * .70, .03), K("creme"), 0))
    ps.append(box("fu", (0, 0, h * .90), (w * .94, w * .94, .06 * w), PB(), .02 * w))                                      # Boden der Fuellung, man sieht nirgends hindurch
    if label and k:                                                                                                         # ovales Etikett vorn und hinten
        for s in (1, -1):
            X = Rz(0 if s > 0 else PI) @ T(0, -w / 2 * (.72 + .28 * .52) - .030 * w, h * .52) @ Rx(-math.atan(.14 * w / h)); E = [(C(a) * .40 * w, S(a) * .25 * w) for a in np.linspace(0, math.tau, 40, False)]; m_ = len(E)
            ps.append(M(obj("et", [(x, 0, z) for x, z in E] + [(x, -.016 * w, z) for x, z in E], [list(range(m_)), list(range(m_, 2 * m_))[::-1]] + [[i, i + m_, (i + 1) % m_ + m_, (i + 1) % m_] for i in range(m_)], K("creme"), False), X)); ps.append(M(tube("er", [(C(a) * .37 * w, -.018 * w, S(a) * .22 * w) for a in np.linspace(0, math.tau, 41)], .010 * w, K("rot"), 6), X)); ps.append(M(schrift("Popcorn", .185 * w, K("rot"), .010 * w, 0, "Lobster"), X @ T(0, -.022 * w, .0)))
    g = dicht * w; m = int(.98 * w / g); s = g * .66
    for i in range(m + 1):                                                                                                  # dicht gepackt, auch in den Ecken, in der Mitte ein Berg
        for j in range(m + 1):
            x, y = (i / m - .5) * .83 * w, (j / m - .5) * .83 * w; b = max(0., 1 - (x * x + y * y) / (.30 * w * w)); ps += korn((x + r.uniform(-.25, .25) * g, y + r.uniform(-.25, .25) * g, h * .945 + haufen * w * b + r.uniform(-.15, .25) * g), s * r.uniform(.85, 1.2), r)
            if b > .35 and (i + j) % 2 == 0: ps += korn((x + r.uniform(-.5, .5) * g, y + r.uniform(-.5, .5) * g, h * .945 + haufen * w * b - g * .8), s, r)
    return ps, r, s
def becher():
    for i, (w, h, d) in enumerate(((1.0, 1.45, .175), (1.7, 2.5, .155))):
        ps, r, s = tuete(w, h, 1, 7 + i, dicht=d)
        for q in range(4 + 2 * i): a = r.uniform(0, 6.28); e = w * r.uniform(.62, .95); ps += korn((C(a) * e, S(a) * e, s * .5), s * .95, r)      # danebengefallen
        done(f"popcorn{i}", ps, True, 0., .35, 16)

def huelle(c1, c2, tafel, W=4.6):
    """offene Jahrmarktbude: Bretterwand innen, Tresen mit Fuellungen, Messingsaeulen, Vordach"""
    ps = [box("bo", (0, .4, .02), (W + .2, 2.9, .16), HOLZ(), .04), box("rw", (0, 1.70, 1.55), (W, .10, 3.1), K(c1), .02)] + [box("sw", (s * (W / 2 - .05), .52, 1.55), (.10, 2.40, 3.1), K(c1), .02) for s in (-1, 1)] + [box("de", (0, .5, 3.08), (W, 2.4, .08), K("creme"), .01)]
    ps += [box("ta", (-W / 2 + .19 + q * .2505, 1.635, 2.02), (.2505, .03, 1.95), K("creme" if q % 2 else tafel), .012) for q in range(18)] + [box("tl", (0, 1.62, 1.03), (W - .22, .06, .10), GOLD(), .02), box("so", (0, 1.63, .55), (W - .22, .05, .90), K(c2), .01)]      # Rueckwand mit Brettern
    ps += [box("th", (0, -.72, .5), (W, .14, .96), K(c2), .03), box("pl", (0, -.74, 1.05), (W + .3, .74, .12), HOLZ(), .04, 3)]
    ps += [x for j in range(5) for x in (runde(-W / 2 + .55 + j * .87, .50, .66, .66, -.805, .03, K("creme" if j % 2 else c1), .10), leiste(-W / 2 + .55 + j * .87, .50, .54, .54, -.825, .014, GOLD(), .07))]
    ps += [x for s in (-1, 1) for x in (lathe("pf", [(.13, -.1), (.13, .12), (.09, .16), (.07, .30), (.085, 1.0), (.10, 1.06), (.065, 1.14), (.06, 2.6), (.09, 2.72), (.10, 2.80), (.06, 2.86), (.05, 3.0)], GOLD(), 18, (s * W / 2, -.95, 0)),)] + markise(W + .7, 2.9, 4.0, 3.05, 1.75, (c1, "creme"), 9)
    return ps
def tafel_(wort, c1, gr, font, W=4.6): return [runde(0, 3.95, W * .84, .92, -1.0, .14, K("nacht"), .20), leiste(0, 3.95, W * .80, .78, -1.085, .022, GOLD(), .16), at(schrift(wort, gr, K("gelb"), .045, 0, font), (0, -1.10, 3.97)), box("st", (0, -.4, 3.75), (W * .6, 1.2, .08), K(c1), .02)]
def birnen_(W=4.6): return [(x, -1.10, 3.95 + s * .50) for s in (-1, 1) for x in np.linspace(-W * .36, W * .36, 13)] + [(s * W * .425, -1.10, z) for s in (-1, 1) for z in (3.72, 3.95, 4.18)] + [(x, -.35, 2.98) for x in np.linspace(-1.9, 1.9, 7)]
def bude0():
    """Dosenwerfen: hinten das Regal fuer die Dosen, darunter Preise, an der Wand die Zielscheibe"""
    W = 4.6; ps = huelle("rot", "gelb", "tuerkis") + tafel_("Dosenwerfen", "rot", .57, "Rye")
    ps += [box("re", (0, .62, 1.12), (W - .5, .92, .10), HOLZ(), .02, 2), box("rv", (0, .18, 1.03), (W - .5, .05, .22), K("gelb"), .02)] + [tube("rb", [(s * (W / 2 - .5), .62, .1), (s * (W / 2 - .5), .62, 1.08)], .08, GOLD(), 10) for s in (-1, 1)]
    ps += [M(at(zs, (0, 0, 0)), T(0, 1.60, 2.30) @ Rx(PI / 2)) for zs in [lathe("z%d" % k, [(0, .0), (r_, .0), (r_, .02 + .012 * k), (0, .02 + .012 * k)], K(c), 36) for k, (r_, c) in enumerate(((.52, "rot"), (.40, "weiss"), (.27, "rot"), (.13, "gelb")))]]
    for k, (x, c) in enumerate(((-1.8, "pink"), (-1.35, "tuerkis"), (1.35, "gelb"), (1.8, "violett"))): ps += [sphere("tk", (x, 1.42, 2.30), (.15, .13, .15), F_(c), 16, 12), sphere("tb", (x, 1.42, 2.06), (.17, .14, .19), F_(c), 16, 12)] + [sphere("to", (x + s * .11, 1.42, 2.43), .055, F_(c), 10, 8) for s in (-1, 1)] + [sphere("tf", (x + s * .12, 1.34, 1.92), (.06, .09, .06), F_(c), 10, 8) for s in (-1, 1)] + [sphere("ta", (x + s * .055, 1.295, 2.33), .018, K("schwarz"), 8, 6) for s in (-1, 1)] + [sphere("ts", (x, 1.29, 2.27), (.055, .03, .042), F_("creme"), 10, 8), tube("th", [(x, 1.42, 2.44), (x, 1.62, 2.62)], .010, EM("tin"), 5)]      # Stoffbaeren als Preise
    fertig("bude0", ps, birnen(birnen_(), .06), True, 0., .45)
def bude1():
    r = random.Random(4); W = 4.6; ps = huelle("tuerkis", "pink", "gelb") + tafel_("Popcorn", "tuerkis", .86, "Lobster")
    # ---------------- die Maschine: Kasten aus rotem Blech mit Messingkanten, Scheiben rundum, Kessel haengt unter dem Deckel, unten ein Berg Popcorn
    X, Y0 = 1.10, .62; B, D, Z = 1.46, 1.00, 1.00; ps += [box("un", (X, Y0, .55), (B + .10, D + .10, .90), K("rot"), .05, 3), runde(X, .55, 1.10, .56, Y0 - D / 2 - .06, .03, K("creme"), .10), at(schrift("FRISCH", .22, K("rot"), .012, 0, "Rye"), (X, Y0 - D / 2 - .085, .66)), at(schrift("& heiß", .22, K("rot"), .012, 0, "Lobster"), (X, Y0 - D / 2 - .085, .42)), box("sf", (X, Y0, Z + .03), (B + .06, D + .06, .08), MESS(), .02)]
    H = 1.30; e = [(X + sx * (B / 2 - .03), Y0 + sy * (D / 2 - .03)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    ps += [box("ec", (x, y, Z + H / 2 + .05), (.07, .07, H), K("rot"), .012) for x, y in e] + [box("dk", (X, Y0, Z + H + .09), (B + .10, D + .10, .12), K("rot"), .03, 3), box("dm", (X, Y0, Z + H + .17), (B + .16, D + .16, .05), MESS(), .015)]
    ps += [obj("dw", [(X + sx * (B / 2 + .05) * k, Y0 + sy * (D / 2 + .05) * k, Z + H + z) for k, z in ((1., .19), (.86, .30), (.52, .37)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [[4 * a + b, 4 * a + (b + 1) % 4, 4 * a + 4 + (b + 1) % 4, 4 * a + 4 + b] for a in range(2) for b in range(4)] + [[8, 9, 10, 11]], K("rot"), False), sphere("kn", (X, Y0, Z + H + .42), .06, MESS(), 14, 10)]
    gl = mat("glas_klar", (.9, .95, 1.), 0, .05); ps += [box("gv", (X, Y0 - D / 2 + .03, Z + H / 2 + .06), (B - .12, .012, H - .04), gl, 0), box("gl", (X - B / 2 + .03, Y0, Z + H / 2 + .06), (.012, D - .12, H - .04), gl, 0), box("gr", (X + B / 2 - .03, Y0, Z + H / 2 + .06), (.012, D - .12, H - .04), gl, 0), box("gh", (X, Y0 + D / 2 - .03, Z + H / 2 + .06), (B - .12, .02, H - .04), K("creme"), 0)]
    KZ = Z + .86; ps += [tube("ks", [(X - .52, Y0, KZ + .10), (X + .52, Y0, KZ + .10)], .022, MESS(), 8)] + [tube("kh", [(X + s * .34, Y0, KZ + .10), (X + s * .34, Y0, Z + H + .05)], .016, MESS(), 8) for s in (-1, 1)]
    ke = [lathe("ke", [(0, -.17), (.20, -.16), (.255, -.08), (.26, .10), (.285, .115), (.285, .135), (.24, .135), (.235, -.06), (0, -.10)], EM("tin"), 30), lathe("kd", [(.27, .14), (.20, .21), (.05, .235), (0, .235)], MESS(), 28), sphere("kg", (0, 0, .255), .032, K("schwarz"), 10, 8)] + [torus("ko", (s * .28, 0, .05), .045, .012, MESS(), 14, 6, Euler((PI / 2, 0, 0))) for s in (-1, 1)]
    KX = T(X, Y0, KZ) @ Ry(.42); ps += [M(q, KX) for q in ke]
    for q in range(9): t = q / 8; ps += korn((X + .27 + .10 * t + r.uniform(-.05, .05), Y0 + r.uniform(-.10, .10), KZ + .02 - .42 * t ** 1.4), .050, r, (5, 4))                   # was gerade herausfaellt
    ps.append(box("fu", (X, Y0, Z + .12), (B - .14, D - .14, .10), PB(), .02)); nx, ny = 9, 5
    for a in range(nx + 1):
        for b in range(ny + 1):
            x, y = (a / nx - .5) * (B - .24), (b / ny - .5) * (D - .24); q = .34 * math.exp(-((x - .20) ** 2 / .16 + y * y / .20)) ; ps += korn((X + x + r.uniform(-.02, .02), Y0 + y + r.uniform(-.02, .02), Z + .19 + q + r.uniform(-.015, .02)), .080 * r.uniform(.9, 1.15), r, (5, 4))
    ps += [M(q, T(X - .42, Y0 - .18, Z + .32) @ Rz(.5) @ Rx(.5)) for q in (lathe("sg", [(0, 0), (.018, 0), (.018, .20), (0, .20)], HOLZ(), 10), M(lathe("sl", [(.075, 0), (.085, .16), (.078, .16), (.068, .01), (0, .01)], EM("tin"), 18), T(0, 0, -.17)))]           # Schaufel steckt im Popcorn
    # Tueten auf dem Tresen, gestapelte leere daneben, Salzstreuer
    for x, k in ((-1.75, 0), (-1.33, 1), (-.93, 2)): q, _, _ = tuete(.26, .36, 0, 20 + k, .30, False, .25); ps += [M(o, T(x, -.76 + .05 * (k % 2), 1.11) @ Rz(.25 * (k - 1))) for o in q]
    ps += [M(o, T(-1.72, .95, 1.10 + .045 * k)) for k in range(5) for o in [box("lt", (0, 0, 0), (.30, .30, .03), K("rot" if k % 2 else "creme"), .006)]] + [box("rg", (-1.2, 1.36, 1.02), (1.9, .50, .08), HOLZ(), .02, 2)] + [box("rf", (-1.2 + s * .80, 1.36, .55), (.08, .44, .90), HOLZ(), .02) for s in (-1, 1)]
    ps += [lathe("sa", [(0, 1.11), (.055, 1.11), (.06, 1.20), (.045, 1.26), (0, 1.26)], K("weiss"), 16, (-.45, -.80, 0)), lathe("sd", [(.050, 1.25), (.055, 1.29), (.03, 1.325), (0, 1.33)], EM("tin"), 16, (-.45, -.80, 0))]
    ps += [x for q in range(3) for x in (lathe("gs", [(0, 1.06), (.12, 1.06), (.13, 1.10), (.13, 1.36), (.10, 1.42), (.10, 1.44)], gl, 18, (-1.75 + q * .42, 1.38, 0)), lathe("gd", [(.115, 1.43), (.115, 1.49), (.03, 1.51), (0, 1.54)], K(("rot", "tuerkis", "gelb")[q]), 18, (-1.75 + q * .42, 1.38, 0)), lathe("gi", [(0, 1.075), (.11, 1.075), (.118, 1.11), (.118, 1.28 - .05 * q), (0, 1.31 - .05 * q)], (PB(), K("rot"), KO())[q], 16, (-1.75 + q * .42, 1.38, 0)))]
    fertig("bude1", ps, birnen(birnen_() + [(X + x, Y0 - .1, Z + H) for x in (-.4, .4)], .06), True, 0., .45)

def kasse():
    """Kassenhaeuschen: achteckig, Zeltdach, vorn ein Schalter mit Kartenrolle, Klingel und Kasse; das Schild haengt an zwei Ketten vor dem Dach"""
    acht = lambda prof, m: M(lathe("a", prof, m, 8), Rz(PI / 8)); R = 1.42
    ps = [acht([(0, -.3), (1.80, -.3), (1.80, .30), (1.72, .38), (0, .38)], K("violett")), acht([(1.83, .24), (1.86, .28), (1.83, .32)], GOLD()), acht([(1.44, .36), (1.44, 1.16)], K("rot")), acht([(1.36, 1.10), (1.36, .37), (0, .37)], HOLZ()), acht([(1.36, 1.14), (1.56, 1.16), (1.58, 1.24), (1.50, 1.29), (1.36, 1.29)], GOLD()), acht([(1.34, 2.58), (1.50, 2.58), (1.56, 2.78), (1.40, 2.92), (1.30, 2.92)], K("rot")), acht([(0, 2.84), (1.34, 2.84)], K("creme"))]
    for i in range(8):
        a = i * PI / 4 + PI / 8; ps.append(M(lathe("s", [(0, 1.2), (.11, 1.2), (.11, 1.32), (.075, 1.38), (.085, 1.9), (.07, 2.42), (.11, 2.50), (.11, 2.62), (0, 2.62)], K("creme"), 16), T(C(a) * 1.45, S(a) * 1.45, 0)))
        ps += [M(o, Rz(i * PI / 4)) for o in [runde(0, .76, .74, .46, -1.335, .03, K("violett" if i % 2 else "blau"), .08), leiste(0, .76, .62, .34, -1.36, .012, GOLD(), .06)]]
        if i: ps += [M(o, Rz(i * PI / 4)) for o in [box("w", (0, -1.33, 1.94), (1.06, .06, 1.34), K("creme" if i % 2 else "tuerkis"), .012), runde(0, 1.94, .74, 1.02, -1.365, .02, K("tuerkis" if i % 2 else "creme"), .10), leiste(0, 1.94, .64, .92, -1.382, .012, GOLD(), .08)]]
    # Schalterbrett, darauf Klingel, Kartenrolle und Schale fuer die Muenzen
    ps += [box("tr", (0, -1.52, 1.34), (1.30, .74, .09), HOLZ(), .035, 3)] + [M(tube("kn", [(0, 0, 0), (0, -.26, .30)], .035, GOLD(), 8), T(s * .45, -1.42, 1.0)) for s in (-1, 1)]
    ps += [lathe("kg", [(0, 0), (.11, 0), (.11, .02), (.10, .03), (.095, .06), (.07, .10), (.03, .12), (0, .122)], GOLD(), 28, (.42, -1.62, 1.385)), sphere("kk", (.42, -1.62, 1.52), .016, GOLD(), 10, 8), lathe("sc", [(0, .012), (.10, .014), (.13, .04), (.14, .04), (.11, 0), (0, 0)], EM("tin"), 28, (-.02, -1.66, 1.385))]
    ps += [M(lathe("mz", [(0, 0), (.032, 0), (.032, .008), (0, .008)], GOLD(), 16), T(-.02 + dx, -1.66 + dy, 1.40 + dz) @ Rx(q)) for dx, dy, dz, q in ((0, 0, 0, 0), (.035, .02, .007, .15), (-.03, .025, .005, -.12))]
    ps += [M(o, T(-.42, -1.56, 1.385)) for o in [M(lathe("ro", [(.03, 0), (.13, 0), (.13, .10), (.03, .10)], K("rosa" if "rosa" in CC else "pink"), 28), T(0, 0, .02)), lathe("rf", [(0, 0), (.15, 0), (.15, .016), (0, .018)], HOLZ(), 28), tube("rs", [(0, 0, 0), (0, 0, .16)], .016, GOLD(), 8)]]
    z_ = obj("ka", [p for x, y, h in ((-.42, -1.69, 1.44), (-.36, -1.75, 1.432), (-.30, -1.80, 1.415), (-.26, -1.86, 1.400), (-.24, -1.93, 1.394)) for p in ((x, y, h - .02 if h > 1.42 else h - .008), (x + .05, y + .045, h - .012 if h > 1.42 else h - .008))], [[2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2] for k in range(4)], K("pink"), False); mod(z_, "SOLIDIFY", thickness=.004, offset=0.); ps.append(z_)
    # Drinnen: Registrierkasse auf einem Schraenkchen, Hocker, Schluesselbrett
    ps += [box("sk", (.35, .72, .86), (1.0, .56, .98), HOLZ(), .03, 2), box("rk", (.35, .66, 1.52), (.62, .42, .34), K("violett"), .06, 3), box("rl", (.35, .43, 1.42), (.56, .06, .12), GOLD(), .02), M(box("rt", (0, 0, 0), (.54, .26, .05), GOLD(), .02), T(.35, .52, 1.70) @ Rx(-.5)), box("rg", (.35, .72, 1.86), (.50, .10, .22), GOLD(), .03, 2), box("rz", (.35, .665, 1.86), (.40, .02, .14), K("creme"), .008), M(schrift("3 T", .11, K("schwarz"), .004, 0, "CourierPrime"), T(.35, .652, 1.86))]
    ps += [M(lathe("ta", [(0, 0), (.022, 0), (.022, .02), (0, .026)], K("creme"), 12), T(.17 + .09 * i, .47 + .085 * j, 1.687 + .045 * j) @ Rx(-.5)) for i in range(5) for j in range(2)]
    ps += [lathe("ho", [(0, .92), (.24, .92), (.26, .97), (.24, 1.03), (0, 1.05)], F_("rot"), 28, (-.45, .25, 0)), tube("hs", [(-.45, .25, .38), (-.45, .25, .94)], .04, GOLD(), 10), lathe("hf", [(0, .38), (.22, .38), (.20, .41), (.05, .45), (0, .45)], GOLD(), 24, (-.45, .25, 0))]
    ps += [lathe("la", [(.02, .15), (.05, .14), (.19, .0), (.185, -.004), (.04, .125), (.02, .13)], K("tuerkis"), 28, (0, -.35, 2.52)), tube("lk", [(0, -.35, 2.66), (0, -.35, 2.84)], .010, K("schwarz"), 6)]
    # Zeltdach mit gebogtem Saum, Kugel und Faehnchen
    ps += [streif([(1.96, 2.60), (1.96, 2.78), (1.94, 2.86), (1.2, 3.55), (.55, 4.45), (.12, 5.3), (0, 5.35)], 8, [F_("rot"), F_("creme")], 5, lambda a, r, z, u: (r, (z - .10 * S(PI * u) if z < 2.7 else z - .10 * S(PI * u) * min(1, r))), dick=.03), torus("sr", (0, 0, 2.84), 1.965, .035, GOLD(), 48, 8), sphere("ku", (0, 0, 5.5), .26, GOLD(), 24, 16), tube("fa", [(0, 0, 5.6), (0, 0, 6.7)], .03, GOLD(), 8)]
    v = [(x, .07 * S(x * 7.5), z0 + (.25 * (1 - x / .8) + .02) * e) for x in np.linspace(.02, .8, 12) for z0, e in ((6.38, 1), (6.38, -1))]; fl = obj("fl", v, [[2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2] for k in range(11)], F_("gelb")); mod(fl, "SOLIDIFY", thickness=.02, offset=0.); ps.append(fl)
    # Schild: an zwei Auslegern vor dem Dach
    ps += [tube("al", [(s * .72, -1.60, 3.12), (s * .72, -2.18, 3.62)], .035, GOLD(), 8) for s in (-1, 1)] + [sphere("ak", (s * .72, -2.20, 3.64), .06, GOLD(), 12, 8) for s in (-1, 1)] + [tube("kt", [(s * .72, -2.20, 3.60), (s * .72, -2.20, 3.46)], .016, EM("tin"), 6) for s in (-1, 1)]
    ps += [M(o, T(0, -2.20, 0)) for o in [runde(0, 3.16, 1.86, .62, 0, .09, K("blau"), .16), leiste(0, 3.16, 1.74, .50, -.055, .018, GOLD(), .12), at(schrift("Kasse", .50, K("gelb"), .035, .008, "Rye"), (0, -.065, 3.16))]]
    la = birnen([(C(a) * 2.02, S(a) * 2.02, 2.72) for a in np.linspace(0, math.tau, 24, False) + PI / 24], .055) + birnen([(0, -.35, 2.53)], .07); fertig("kasse", ps, la, True, 0., .7)

def kostuem():
    """Kostuemwagen von Frau Flicken: hohler Wagen auf Raedern, drinnen Naehmaschine, Stoffballen, Kleiderstange und Lampe"""
    L = 5.2; HI = 1.75; W_ = K("tuerkis"); r = random.Random(3); ps = [box("bd", (0, .5, .02), (L + .3, 2.9, .10), HOLZ(), .03), box("bo", (0, .90, .56), (L, 1.72, .12), HOLZ(), .02)]
    # Waende einzeln, vorn mit grosser Oeffnung
    ps += [box("rw", (0, 1.72, 1.80), (L, .08, 2.42), W_, .02)] + [box("sw", (s * (L / 2 - .04), .90, 1.80), (.08, 1.72, 2.42), W_, .02) for s in (-1, 1)] + [box("vl", (s * 2.21, .06, 1.80), (.78, .10, 2.42), W_, .02) for s in (-1, 1)] + [box("vu", (0, .06, .82), (3.70, .10, .48), W_, .02), box("vo", (0, .06, 2.92), (3.70, .10, .20), W_, .02)]
    # Tapete innen: Bretter in zwei Farben, unten Holz
    ps += [box("ta", (-L / 2 + .20 + q * .2438, 1.665, 2.16), (.2438, .03, 1.66), K("creme" if q % 2 else "pink"), .010) for q in range(21)] + [box("tl", (0, 1.65, 1.32), (L - .2, .05, .07), GOLD(), .015), box("ts", (0, 1.66, .97), (L - .2, .04, .66), HOLZ(), .01)] + [box("ti", (s * (L / 2 - .095), .90, 1.80), (.02, 1.60, 2.36), K("creme"), 0) for s in (-1, 1)]
    # Dach: Tonne mit Rippen, innen helle Decke
    n = 18; v = []; b = 1.10
    for x in (-L / 2 - .22, L / 2 + .22):
        for q in range(n + 1): t = q / n * 2 - 1; v.append((x, .90 + t * b, 2.98 + .58 * math.cos(t * PI / 2) ** .8))
    g = obj("da", v, [[q, q + n + 1, q + n + 2, q + 1] for q in range(n)], K("violett")); mod(g, "SOLIDIFY", thickness=.07, offset=0.); ps += [g, box("de", (0, .90, 2.99), (L - .02, 1.66, .04), K("creme"), 0)]
    for s in (-1, 1): e = [(s * (L / 2 + .0), .90 + (q / n * 2 - 1) * (b - .03), 2.98 + .56 * math.cos((q / n * 2 - 1) * PI / 2) ** .8) for q in range(n + 1)]; ps += [obj("gi", e, [list(range(n + 1))], W_, False), runde(0, 0, .01, .01, 0, .01, W_, .004)][:1]; mod(ps[-1], "SOLIDIFY", thickness=.08, offset=0.)
    for q in range(8): x = -L / 2 - .12 + (L + .24) * q / 7; ps.append(tube("dr", [(x, .90 + (t * 2 - 1) * b, 3.025 + .58 * math.cos((t * 2 - 1) * PI / 2) ** .8) for t in np.linspace(.01, .99, 16)], .030, GOLD(), 6))
    # Aussen: Fuellungen mit Messingleisten, Seitenfenster mit Laeden, Raeder
    for s in (-1, 1): ps += [leiste(s * 2.23, 1.86, .50, 1.90, .000, .016, GOLD(), .07), runde(s * 2.23, 1.86, .36, 1.70, .005, .02, K("gelb"), .14), stern(.13, .055, 0, .02, K("pink"))]; M(ps[-1], T(s * 2.23, -.008, 1.90) @ Rx(PI / 2))
    ps += [box("un", (0, -.02, .80), (3.62, .05, .40), K("pink"), .02)] + [x for q in range(5) for x in (leiste(-1.44 + .72 * q, .80, .60, .29, -.05, .012, GOLD(), .05),)]
    ps += [box("hr", (0, .02, z), (3.74, .22, .12), GOLD(), .03, 3) for z in (1.08, 2.80)] + [box("vr", (s * 1.82, .02, 1.94), (.12, .22, 1.72), GOLD(), .03, 3) for s in (-1, 1)] + [box("th", (0, -.27, 1.135), (4.0, .80, .09), HOLZ(), .03, 3)] + [tube("kn", [(s * 1.55, .0, .72), (s * 1.55, -.28, .88), (s * 1.55, -.52, 1.08)], [.03, .04, .03], MESS(), 8) for s in (-1, 1)]
    for s in (-1, 1):
        ps += [torus("ra", (s * 1.95, -.18, .55), .40, .060, K("gelb"), 36, 10, Euler((PI / 2, 0, 0))), torus("rr", (s * 1.95, -.18, .55), .455, .022, EM("iron"), 36, 6, Euler((PI / 2, 0, 0))), M(lathe("na", [(0, -.10), (.05, -.10), (.085, -.06), (.09, .06), (0, .06)], GOLD(), 18), T(s * 1.95, -.18, .55) @ Rx(PI / 2) @ Ry(PI))] + [M(lathe("sp", [(.022, .06), (.030, .20), (.020, .28), (.028, .38)], K("rot"), 8), T(s * 1.95, -.18, .55) @ Ry(a)) for a in np.linspace(0, math.tau, 10, False)] + [tube("ac", [(s * 1.95, -.18, .55), (s * 1.95, .9, .55)], .045, EM("iron"), 8)]
        x = s * (L / 2 + .01); ps += [box("fr", (x, .90, 2.0), (.05, .86, .96), GOLD(), .02), box("fe", (x + s * .012, .90, 2.0), (.04, .72, .82), mat("s_fenster"), .01), box("k1", (x + s * .035, .90, 2.0), (.03, .04, .82), GOLD(), 0), box("k2", (x + s * .035, .90, 2.0), (.03, .72, .04), GOLD(), 0)] + [box("ld", (x + s * .02, .90 + d * .62, 2.0), (.05, .36, .96), K("pink"), .02) for d in (-1, 1)] + [box("lh", (x + s * .05, .90 + d * .62, 2.0), (.02, .20, .20), K("creme"), .02, 2, Euler((PI / 4, 0, 0))) for d in (-1, 1)]
    ps += markise(4.4, 1.5, 3.12, 2.78, -.02, ("pink", "creme", "gelb", "creme"), 11, .24)
    # Schild: gemalt, darueber eine grosse Schere aus Holz
    ps += [runde(0, 3.78, 3.5, .86, -.16, .12, K("nacht"), .30), leiste(0, 3.78, 3.32, .70, -.23, .022, GOLD(), .22), at(schrift("Kostüme", .74, K("gelb"), .035, 0, "Sancreek"), (0, -.24, 3.79))] + [tube("ha", [(s * 1.3, -.10, 3.5), (s * 1.3, .25, 3.30)], .035, MESS(), 8) for s in (-1, 1)]
    SX = T(0, -.14, 4.56) @ Ry(.0); [ps.append(M(q, SX @ Ry(s * .42))) for s in (-1, 1) for q in (obj("kl", [(x, y + s * .02, z) for y in (-.015, .015) for x, z in ((-.045, -.05), (.045, -.05), (.05, .20), (.0, .62))], [[3, 2, 1, 0], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]], EM("tin"), False), tube("st", [(0, s * .02, -.04), (s * .02, s * .02, -.14)], .035, K("rot"), 8), torus("gr", (s * .03, s * .02, -.24), .105, .032, K("rot"), 22, 8, Euler((PI / 2, 0, 0))))]; ps.append(M(lathe("ni", [(0, -.05), (.035, -.05), (.035, .05), (0, .05)], GOLD(), 12), SX @ Rx(PI / 2)))
    # ---------------- Drinnen: Kleiderstange mit richtigen Kostuemen
    ps += [tube("ks", [(-2.42, 1.42, 2.62), (.55, 1.42, 2.62)], .022, MESS(), 8)]
    for q, (c, d) in enumerate((("rot", "gelb"), ("blau", "weiss"), ("gruen", "orange"), ("violett", "gelb"), ("gelb", "rot"), ("pink", "tuerkis"), ("tuerkis", "creme"), ("orange", "blau"))): ps += [M(o, T(-2.25 + .37 * q, 1.42, 2.62) @ Rz(.95 + .12 * S(q * 2.1))) for o in kleid(c, d, q)]
    # Regal mit Stoffballen und Hutschachteln
    for z in (1.42, 1.88, 2.34): ps.append(box("rb", (1.62, 1.46, z), (1.56, .38, .045), HOLZ(), .012, 2))
    ps += [box("rs", (1.62 + s * .78, 1.46, 1.88), (.05, .38, 1.02), HOLZ(), .012) for s in (-1, 1)]
    for z, L_i in ((1.445, ("rot", "gelb", "tuerkis", "violett", "pink")), (1.905, ("blau", "orange", "creme", "gruen"))):
        for q, c in enumerate(L_i): R_ = r.uniform(.105, .135); x = .98 + .29 * q; ps += [M(lathe("ba", [(.03, -.16), (R_, -.16), (R_, .16), (.03, .16)], F_(c), 20), T(x, 1.44, z + R_ + .005) @ Rx(PI / 2)), M(lathe("bk", [(0, -.175), (.032, -.175), (.032, .175), (0, .175)], K("creme"), 10), T(x, 1.44, z + R_ + .005) @ Rx(PI / 2)), box("bz", (x + R_ - .012, 1.44, z + R_ * .5), (.018, .32, R_), F_(c), .004)]
    for x, c, d, h in ((1.15, "pink", "creme", .22), (1.62, "tuerkis", "gelb", .26), (2.08, "creme", "rot", .20)): ps += [lathe("hs", [(0, 2.365), (.18, 2.365), (.18, 2.365 + h), (0, 2.365 + h)], K(c), 26, (x, 1.44, 0)), lathe("hd", [(.19, 2.365 + h * .72), (.19, 2.365 + h + .02), (0, 2.365 + h + .025)], K(d), 26, (x, 1.44, 0)), tube("hb", [(x - .19, 1.44, 2.385 + h), (x, 1.44, 2.395 + h), (x + .19, 1.44, 2.385 + h)], .012, K("rot"), 6)]
    # Naehmaschine auf einem Tischchen, daneben Garnrollen
    ps += [box("nt", (1.62, 1.16, 1.12), (1.10, .56, .06), HOLZ(), .02, 2)] + [tube("nb", [(1.62 + s * .46, 1.16 + d * .20, .62), (1.62 + s * .40, 1.16, .86), (1.62 + s * .46, 1.16 + d * .20, 1.10)], .022, EM("iron"), 7) for s in (-1, 1) for d in (-1, 1)]
    ps += [box("np", (1.62, 1.14, 1.18), (.62, .24, .06), K("schwarz"), .02, 3), tube("na", [(1.84, 1.14, 1.20), (1.84, 1.14, 1.42), (1.78, 1.14, 1.49), (1.44, 1.14, 1.49), (1.38, 1.14, 1.46), (1.38, 1.14, 1.34)], [.062, .058, .060, .056, .056, .045], K("schwarz"), 12), tube("nn", [(1.38, 1.14, 1.36), (1.38, 1.14, 1.21)], .010, EM("tin"), 6), M(torus("nr", (0, 0, 0), .085, .016, MESS(), 22, 7), T(1.93, 1.14, 1.42) @ Ry(PI / 2)), M(lathe("nk", [(0, -.03), (.03, -.03), (.03, .03), (0, .03)], MESS(), 10), T(1.90, 1.14, 1.42) @ Ry(PI / 2)), box("ns", (1.40, 1.04, 1.215), (.34, .44, .012), F_("gelb"), .004)] + [M(leiste(1.61, 1.49, .26, .05, 1.08, .004, GOLD(), .02), Matrix())]
    for x, y, c in ((1.20, 1.10, "rot"), (1.12, 1.22, "blau"), (2.08, 1.02, "gelb")): ps += [lathe("gr", [(0, 1.15), (.038, 1.15), (.038, 1.165), (.024, 1.17), (.030, 1.20), (.024, 1.235), (.038, 1.24), (.038, 1.255), (0, 1.255)], HOLZ(), 14, (x, y, 0)), lathe("gf", [(.030, 1.172), (.036, 1.20), (.030, 1.233)], F_(c), 14, (x, y, 0))]
    # Tresen: Nadelkissen, Massband, Stoffmuster
    ps += [sphere("nk", (-1.66, -.36, 1.25), (.17, .17, .11), F_("rot"), 20, 14)] + [tube("nf", [(-1.66 + C(a) * .168, -.36 + S(a) * .168, 1.25), (-1.66 + C(a) * .10, -.36 + S(a) * .10, 1.345), (-1.66, -.36, 1.362)], .005, F_("gelb"), 4) for a in np.linspace(0, math.tau, 6, False)] + [x for a, l, c in ((0, .13, "gelb"), (1.3, .15, "blau"), (2.7, .12, "weiss"), (4.4, .14, "gruen")) for x in (tube("nd", [(-1.66 + C(a) * .06, -.36 + S(a) * .06, 1.34), (-1.66 + C(a) * .12, -.36 + S(a) * .12, 1.34 + l)], .005, EM("tin"), 5), sphere("nc", (-1.66 + C(a) * .12, -.36 + S(a) * .12, 1.34 + l), .017, K(c), 8, 6))]
    ps += massband([(-1.25 + .30 * t, -.50 + .10 * S(t * 7), 1.184 + .004 * abs(S(t * 9))) for t in np.linspace(0, 1, 30)] + [(-.94, -.60, 1.184), (-.94, -.672, 1.182), (-.94, -.684, 1.16), (-.94, -.684, .80)])
    # Haengelampe
    ps += [tube("lk", [(.10, .80, 2.98), (.10, .80, 2.72)], .012, K("schwarz"), 6), lathe("ls", [(.035, 2.73), (.06, 2.72), (.20, 2.58), (.215, 2.56), (.20, 2.565), (.05, 2.70), (0, 2.71)], K("rot"), 26, (.10, .80, 0))]
    fertig("kostuemwagen", ps, birnen([(x, -.24, 3.78 + s * .48) for s in (-1, 1) for x in np.linspace(-1.35, 1.35, 11) if s < 0 or abs(x) > .4] + [(s * 1.80, -.24, z) for s in (-1, 1) for z in (3.62, 3.94)] + [(.10, .80, 2.60)] + [(x, .16, 2.80) for x in np.linspace(-1.5, 1.5, 7)], .05), True, 0., .40)
def massband(pts, b=.028):
    """flaches gelbes Band mit Strichen; oben liegt es, ab der Kante haengt es"""
    P = [Vector(p) for p in pts]; v = []; ps = []
    for k, p in enumerate(P):
        t = (P[min(k + 1, len(P) - 1)] - P[max(k - 1, 0)]).normalized(); q = Vector((0, 0, 1)).cross(t); q = q.normalized() if q.length > .3 else Vector((1, 0, 0)); v += [p - q * b, p + q * b]
    g = obj("mb", v, [[2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2] for k in range(len(P) - 1)], K("gelb"), False); mod(g, "SOLIDIFY", thickness=.003, offset=0.); ps.append(g)
    for z in np.arange(.83, 1.15, .032): l = .040 if round((z - .83) / .032) % 5 == 0 else .022; ps.append(box("ms", (P[-1].x + b - l / 2, P[-1].y - .0025, z), (l, .002, .005), K("schwarz"), 0))
    return ps + [box("me", (P[-1].x, P[-1].y, .795), (.062, .008, .022), EM("tin"), .002)]
def kleid(c, d, q):
    """Kostuem auf dem Buegel, haengt an z = 0: Koerper mit Falten, Aermel, Kragen, Knoepfe"""
    ps = [tube("bu", [(0, 0, 0), (.03, 0, .035), (.0, 0, .06), (-.03, 0, .03)], .006, EM("tin"), 5), tube("bh", [(-.19, 0, -.11), (0, 0, -.03), (.19, 0, -.11)], .012, HOLZ(), 6)]; n = 28; v = []; pr = ((-.05, .05, .045), (-.10, .165, .06), (-.24, .150, .075), (-.42, .120, .070), (-.60, .170, .085), (-.92 - .05 * (q % 3), .215, .11))
    for z, a, b in pr:
        k = max(0, -z - .4) * 1.6; v += [(C(math.tau * i / n) * a * (1 + .10 * k * S(i * TAU7 / n)), S(math.tau * i / n) * b * (1 + .45 * k * S(i * TAU7 / n)), z) for i in range(n)]
    g = obj("kl", v, [[j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n] for j in range(len(pr) - 1) for i in range(n)], F_(c)); mod(g, "SOLIDIFY", thickness=.010); ps.append(g)
    ps += [tube("ae", [(s * .145, 0, -.115), (s * .215, .0, -.28), (s * .235, .01, -.46)], [.052, .050, .058], F_(c), 10) for s in (-1, 1)] + [torus("bd", (s * .235, .01, -.46), .056, .012, F_(d), 16, 6) for s in (-1, 1)] + [tube("ru", [(C(a) * (.070 + .012 * S(a * 8)), S(a) * .062, -.055 + .012 * C(a * 8)) for a in np.linspace(0, math.tau, 49)], .016, F_(d), 6)] + [sphere("kn", (0, -.076 - .010 * k, -.20 - .11 * k), .020, K(d), 10, 7) for k in range(3)]
    return ps
TAU7 = math.tau * 7
def puppe():
    """Schneiderpuppe in Nilos Groesse: daran haengt im Laden, was zur Bemalung gehoert"""
    P = [(0, .335), (.150, .335), (.205, .345), (.206, .36), (.200, .43), (.186, .52), (.168, .60), (.154, .648), (.138, .672), (.085, .700), (.066, .730), (0, .735)]; ps = [lathe("ko", P, F_("creme"), 40), lathe("kn", [(0, .73), (.050, .735), (.062, .755), (.040, .785), (.045, .815), (.028, .845), (0, .855)], HOLZ(), 22), lathe("fu", [(0, 0), (.150, 0), (.155, .022), (.120, .040), (.045, .060), (.030, .10), (.040, .17), (.026, .22), (.032, .30), (.045, .336), (0, .338)], HOLZ(), 26)]
    R_ = lambda z: float(np.interp(z, [p[1] for p in P[2:9]], [p[0] for p in P[2:9]])) + .001
    ps += [tube("na", [(C(a) * R_(z), S(a) * R_(z), z) for z in np.linspace(.35, .665, 8)], .003, K("rot"), 4) for a in (PI / 2, 0, PI, -PI / 2 + .62, -PI / 2 - .62)] + [tube("ta", [(C(a) * R_(.52), S(a) * R_(.52), .52) for a in np.linspace(0, math.tau, 41)], .003, K("rot"), 4)]
    done("schneiderpuppe", ps, False, 0., .15)
def staender():
    """Hutstaender: gedrechselter Fuss, oben ein gepolsterter Kopf"""
    ps = [lathe("fu", [(0, 0), (.20, 0), (.205, .025), (.15, .045), (.06, .06), (.035, .10), (.05, .13), (.032, .16), (.04, .185), (0, .186)], HOLZ(), 28), lathe("po", [(0, .18), (.10, .182), (.165, .20), (.19, .235), (.17, .29), (.10, .325), (0, .335)], F_("violett"), 28), torus("bo", (0, 0, .205), .168, .012, GOLD(), 28, 6)]
    done("hutstaender", ps, False, 0., .15)

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
