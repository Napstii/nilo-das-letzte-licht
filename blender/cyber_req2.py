"""Bauteilwald, Luefterpark, Tastenfeld, Ladebucht, Glitch-Ecksee, Spielhallen-Teile.  blender -b --python cyber_req2.py -- <gruppe...>"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cyber_req import *
def bein(x, y, h, r=.09): return tube("be", [(x, y, -.4), (x, y, h)], r, Y("alu"), 8)
# ================================================================ Bauteilwald
def wald():
    RC = {"rot": "rot", "gelb": "gelb", "violett": "violett", "schwarz": "schwarz", "gold": "goldkontakt", "blau": "blau", "gruen": "gruen", "orange": "orange"}
    for i, (l, h, cs) in enumerate(((4.2, 2.0, ("rot", "violett", "gelb", "gold")), (6.0, 3.6, ("gruen", "blau", "orange", "gold")), (3.4, 1.1, ("gelb", "schwarz", "rot", "gold")))):       # Widerstand: Bruecke, oben begehbar
        r = .62 + .06 * i; prof = [(0, -l / 2), (r * .55, -l / 2), (r * .98, -l / 2 + .15), (r * 1.10, -l / 2 + .4), (r * 1.10, -l / 2 + .9), (r * .92, -l / 2 + 1.25), (r * .92, l / 2 - 1.25), (r * 1.10, l / 2 - .9), (r * 1.10, l / 2 - .4), (r * .98, l / 2 - .15), (r * .55, l / 2), (0, l / 2)]
        ps = [M(lathe("k", prof, Y("creme" if i != 1 else "tuerkis"), 24), Ry(PI / 2))]; bx = [-l / 2 + .65, -l * .14, l * .06, l / 2 - .65]
        for x, c in zip(bx, cs): e = abs(x) > l / 2 - 1.; ps.append(M(lathe("b", [(r * (1.115 if e else .935), x - .12), (r * (1.125 if e else .945), x - .1), (r * (1.125 if e else .945), x + .1), (r * (1.115 if e else .935), x + .12)], Y(RC[c]), 24), Ry(PI / 2)))
        ps = [M(q, T(0, 0, h)) for q in ps] + [tube("dr", [(s * (l / 2 - .1), 0, h), (s * (l / 2 + .55), 0, h), (s * (l / 2 + .9), 0, h - .15), (s * (l / 2 + 1.0), 0, h - .5), (s * (l / 2 + 1.0), 0, -.4)], .10, Y("alu"), 9) for s in (-1, 1)] + [lathe("lp", [(0, 0), (.42, 0), (.28, .12), (.12, .30), (0, .32)], Y("alu"), 14, (s * (l / 2 + 1.0), 0, 0)) for s in (-1, 1)]; ein("widerstand%d" % i, ps, True)
    for i, (c, h, r) in enumerate((("rot", 4.6, .95), ("gruen", 6.2, 1.15), ("gelb", 3.4, .75), ("blau", 5.4, 1.0))):       # Leuchtdioden als Baeume
        ps = [bein(-r * .4, 0, h - .1, .08), bein(r * .4, 0, h - .1, .08)] + [lathe("lp", [(0, 0), (.36, 0), (.22, .12), (.10, .26), (0, .28)], Y("alu"), 12, (s * r * .4, 0, 0)) for s in (-1, 1)] + [lathe("ra", [(0, h - .12), (r * 1.18, h - .12), (r * 1.18, h + .18), (r, h + .22)], NE(c), 28), lathe("ku", [(r, h + .15), (r, h + 1.0 * r), (r * .93, h + 1.45 * r), (r * .70, h + 1.80 * r), (r * .38, h + 1.98 * r), (0, h + 2.02 * r)], NE(c), 28)]
        ein("led_baum%d" % i, ps, True, rays=8)
    for i, (r, h, c) in enumerate(((1.0, 2.2, "blau"), (1.5, 3.2, "tief"), (.7, 1.3, "gruen"))):             # kleine Kondensatoren zum Draufspringen
        ps = [lathe("k", [(0, 0), (r, 0), (r * 1.02, .08), (r * 1.02, .22), (r * .93, .30), (r, .40), (r, h - .12), (r * .93, h)], Y(c), 30), lathe("d", [(r * .93, h - .01), (r * .88, h + .02), (0, h + .02)], Y("alu"), 30), q_((0, 0, h + .015), (r * 1.5, .06, .015), Y("dunkel"), 0), q_((0, 0, h + .015), (.06, r * 1.5, .015), Y("dunkel"), 0)]
        v = [(C(a) * r * 1.012, S(a) * r * 1.012, z) for z in (.42, h - .14) for a in np.linspace(-2.0, -1.4, 6)]; ps.append(obj("s", v, [[k, k + 1, k + 7, k + 6] for k in range(5)], Y("creme"))); ein("elko_klein%d" % i, ps, True)
    # Spule: Ferritring mit Kupferdraht, steht hochkant wie ein Tor
    R_, r = 2.6, .55; ps = [torus("f", (0, 0, 0), R_, r, Y("grau"), 48, 16)]
    for k in range(34):
        a = math.tau * k / 40 - 1.0; c = Vector((C(a) * R_, S(a) * R_, 0)); e = Vector((C(a), S(a), 0)); ps.append(tube("dr", [c + e * C(b) * (r + .07) + Vector((0, 0, S(b) * (r + .07))) for b in np.linspace(0, math.tau, 13)], .085, Y("kupfer"), 6))
    ps = [M(q, T(0, 0, R_ + .3) @ Rx(PI / 2)) for q in ps] + [q_((0, 0, 0), (3., 1.8, .5), Y("schwarz"), .08)]; ein("spule", ps, True, rays=8)
    for i, (w, d, h, n) in enumerate(((4.4, 2.4, 1.0, 7), (7., 4., 1.6, 9), (2.4, 2.4, .7, 4), (9., 9., 2.2, 10))): ein("chip%d" % i, chip((0, 0, 0), w, d, h, n) + [q_((0, 0, h), (w * .55, d * .07, .012), Y("grau"), 0), q_((-w * .08, -d * .16, h), (w * .4, d * .07, .012), Y("grau"), 0)], True)
    ein("transistor", [bein(x, 0, 2.2, .10) for x in (-.7, 0, .7)] + [q_((0, 0, 2.1), (2.4, 1.0, 2.0), Y("schwarz"), .12), q_((0, .42, 2.1), (2.6, .22, 3.4), Y("alu"), .05), lathe("lo", [(0, 0), (.3, 0), (.3, .24), (0, .24)], Y("schwarz"), 18)], True)
    ein("quarz", [q_((0, 0, .25), (2.4, 1.1, 1.6), Y("alu"), .22), q_((0, 0, .1), (2.7, 1.3, .22), Y("alu"), .06), bein(-.7, 0, .2), bein(.7, 0, .2)], True)
    ein("stiftleiste", [q_((0, 0, 0), (4.8, .8, .8), Y("schwarz"), .06)] + [q_((-2.1 + .6 * k, 0, .7), (.2, .2, 1.5), Y("goldkontakt"), .05) for k in range(8)], True)
    for i, (w, c) in enumerate(((1.0, "schwarz"), (.7, "creme"), (1.4, "schwarz"))): ein("smd%d" % i, [q_((0, 0, 0), (w, w * .55, w * .42), Y(c), .04)] + [q_((s * w * .42, 0, 0), (w * .24, w * .58, w * .44), Y("alu"), .03) for s in (-1, 1)], True)
    # Leitungskacheln: Platte plus leuchtende Bahn als eigenes Netz "bahn"
    for n, pts in (("gerade", [[(0, -1.45), (0, 1.45)]]), ("ecke", [[(0, -1.45), (0, -.35), (.35, 0), (1.45, 0)]]), ("tee", [[(-1.45, 0), (1.45, 0)], [(0, 0), (0, -1.45)]])):
        pl = [q_((0, 0, 0), (2.9, 2.9, .35), Y("platine"), .06), q_((0, 0, .33), (2.6, 2.6, .03), Y("tief"), 0)] + [lathe("sc", [(0, .34), (.14, .34), (.14, .39), (0, .40)], Y("goldkontakt"), 12, (sx * 1.2, sy * 1.2, 0)) for sx in (-1, 1) for sy in (-1, 1)]; ba = [tube("ba", [(x, y, .40) for x, y in p], .17, NE("gruen"), 8) for p in pts] + [sphere("m", (0, 0, .40), .30, NE("gruen"), 14, 8)]
        a, b = join(pl, "platte"), join(ba, "bahn"); bake_ao(a, []); wear(a); bake_ao(b, []); export("leitung_" + n, [a, b]); [bpy.data.objects.remove(x) for x in (a, b)]
    ein("akku", [q_((0, 0, 0), (2.4, 1.6, 2.6), Y("schwarz"), .10), q_((0, 0, 1.7), (2.44, 1.64, .7), Y("gelb"), .05)] + [lathe("p", [(0, 2.6), (.26, 2.6), (.26, 2.85), (0, 2.86)], Y("goldkontakt" if s > 0 else "alu"), 16, (s * .7, 0, 0)) for s in (-1, 1)] + [M(schrift("+", 1.0, Y("weiss"), .02), T(.7, -.82, 1.2)), M(schrift("-", 1.0, Y("weiss"), .02), T(-.7, -.82, 1.2))], True)
    he = join([tube("h", [(0, 0, 0), (0, 0, 1.5)], .10, Y("alu"), 10), sphere("k", (0, 0, 1.6), .26, NE("rot"), 16, 12)], "hebel"); he.location = (0, 0, .7); so = join([q_((0, 0, 0), (1.4, 1.0, .7), Y("schwarz"), .08), q_((0, 0, .68), (.3, .8, .05), Y("dunkel"), 0), rahmen(.71, .51, .5, "tuerkis", .03)], "sockel"); bake_ao(so, [], ground=0.); wear(so); bake_ao(he, []); wear(he); export("hebel", [so, he]); [bpy.data.objects.remove(x) for x in (so, he)]
    for i, (t, c) in enumerate((("UND", "tuerkis"), ("ODER", "gelb"), ("NICHT", "pink"))): ein("logik%d" % i, chip((0, 0, 0), 3.4, 2.2, 1.0, 5, "tief") + [M(schrift(t, (.92, .74, .60)[i], NE(c), .02, 0, "Audiowide"), T(0, 0, 1.01) @ Rx(-PI / 2)), rahmen(1.72, 1.12, .9, c, .035)], True)
    la = join([lathe("g", [(.35, .7), (.75, 1.2), (.95, 1.75), (.85, 2.35), (.45, 2.7), (0, 2.8)], mat("lampe_gelb", (1, .7, .2), 0, .1, 1.), 24)], "lampen"); so = join([lathe("s", [(0, 0), (.8, 0), (.8, .2), (.5, .4), (.42, .75), (0, .75)], Y("goldkontakt"), 24)], "sockel"); bake_ao(so, [], ground=0.); wear(so); export("grosse_lampe", [so, la]); [bpy.data.objects.remove(x) for x in (so, la)]
# ================================================================ Luefterpark
def fluegel(r0, r1, n, b, kipp, m, dick=.10, z=0.):
    ps = []
    for i in range(n):
        v = []; K = 7
        for k in range(K + 1):
            t = k / K; r = r0 + (r1 - r0) * t; w = b * (.55 + .45 * math.sin(PI * min(1, t * .8 + .15))); a = kipp * (1 - .45 * t); sw = .30 * t * t * b
            for s in (-1, 1): v += [(r, sw + s * w / 2 * C(a), z + s * w / 2 * S(a) + dick / 2), (r, sw + s * w / 2 * C(a), z + s * w / 2 * S(a) - dick / 2)]
        f = [q for k in range(K) for q in ([4 * k, 4 * k + 4, 4 * k + 6, 4 * k + 2], [4 * k + 1, 4 * k + 3, 4 * k + 7, 4 * k + 5], [4 * k, 4 * k + 1, 4 * k + 5, 4 * k + 4], [4 * k + 2, 4 * k + 6, 4 * k + 7, 4 * k + 3])] + [[0, 2, 3, 1], [4 * K, 4 * K + 1, 4 * K + 3, 4 * K + 2]]; ps.append(M(obj("fl", v, f, m, False), Rz(math.tau * i / n)))
    return ps
def wind():
    for i, (g, c) in enumerate(((6., "tuerkis"), (4., "orange"), (9., "violett"))):                          # Gehaeuseluefter, blaest nach oben
        r = g * .46; h = 1.0; e = []
        for s in range(4):                                                             # Rahmen aus vier Ecken mit rundem Ausschnitt
            a0 = s * PI / 2; pts = [(C(a) * r, S(a) * r) for a in np.linspace(a0, a0 + PI / 2, 9)]; ec = (g / 2 * (1 if s in (0, 3) else -1), g / 2 * (1 if s in (0, 1) else -1)); m1 = (g / 2 * round(C(a0)), g / 2 * round(S(a0))); m2 = (g / 2 * round(C(a0 + PI / 2)), g / 2 * round(S(a0 + PI / 2))); poly = pts + [m2, ec, m1]; n = len(poly)
            e.append(obj("ra", [(x, y, 0) for x, y in poly] + [(x, y, h) for x, y in poly], [list(range(n))[::-1], list(range(n, 2 * n))] + [[k, (k + 1) % n, (k + 1) % n + n, k + n] for k in range(n)], Y("schwarz"), False))
        e += [torus("t", (0, 0, h + .01), r + .05, .05, NE(c), 48, 6), rahmen(g / 2 + .02, g / 2 + .02, .5, c, .04)] + [lathe("s", [(0, h), (.16, h), (.16, h + .06), (0, h + .08)], Y("alu"), 12, (sx * g * .43, sy * g * .43, 0)) for sx in (-1, 1) for sy in (-1, 1)] + [q_((0, 0, .02), (g * .95, .25, .12), Y("dunkel"), .02), q_((0, 0, .02), (.25, g * .95, .12), Y("dunkel"), .02)]
        e += [torus("gi", (0, 0, h - .06), r * q, .03, Y("alu"), 40, 5) for q in (.3, .55, .8)] + [streben([(-C(a) * r, -S(a) * r, h - .06), (C(a) * r, S(a) * r, h - .06)], .035, Y("alu"), 5) for a in (PI / 4, 3 * PI / 4)]
        ro = join([lathe("n", [(0, .25), (r * .26, .25), (r * .26, .65), (r * .22, .74), (0, .76)], Y(c), 24)] + fluegel(r * .2, r * .93, 7, r * .55, .62, Y("grau" if i != 1 else "hell"), .05, .48), "rotor"); ge = join(e, "gehaeuse"); bake_ao(ge, [ro], ground=0.); wear(ge); bake_ao(ro, []); wear(ro); ge.name = "gehaeuse-col"; export("luefter%d" % i, [ge, ro]); [bpy.data.objects.remove(x) for x in (ge, ro)]
    # Grosser Rotor zum Mitfahren (6 m Blaetter, liegend), Nabe begehbar
    ro = [lathe("n", [(0, -.5), (1.5, -.5), (1.7, -.3), (1.7, .2), (1.55, .30), (0, .30)], Y("violett"), 32), torus("t", (0, 0, .0), 1.72, .06, NE("pink"), 36, 6)]
    for i in range(4): M_ = Rz(i * PI / 2); ro += [M(q, M_) for q in (q_((4.6, 0, -.1), (6.4, 1.9, .30), Y("weiss"), .08), q_((7.52, 0, -.12), (.6, 1.94, .34), Y("rot"), .05), neon([(1.8, -.97, .05), (7.7, -.97, .05)], "tuerkis", .04), neon([(1.8, .97, .05), (7.7, .97, .05)], "tuerkis", .04))]
    ein("rotor_gross", ro, False, ground=None)
    ein("windsaeule", [q_((0, 0, -30.), (1.4, 1.4, 30.), Y("grau"), .10), q_((0, 0, -.9), (2.2, 2.2, .6), Y("dunkel"), .08), rahmen(.72, .72, -2., "tuerkis", .05), rahmen(.72, .72, -2.5, "tuerkis", .05)], True, ground=None)
    ein("windplatte", [q_((0, 0, -.45), (3.4, 3.4, .45), Y("alu"), .10), q_((0, 0, -.02), (2.9, 2.9, .04), Y("tief"), 0), rahmen(1.72, 1.72, -.22, "tuerkis", .05), q_((0, 0, -1.2), (1.6, 1.6, .8), Y("dunkel"), .10), neon([(-.8, -.8, .03), (.8, .8, .03)], "tuerkis", .02), neon([(-.8, .8, .03), (.8, -.8, .03)], "tuerkis", .02)], True, ground=None)
    ein("neonring", [torus("t", (0, 0, 0), 1.5, .11, NE("orange"), 48, 10), torus("t2", (0, 0, 0), 1.70, .05, Y("alu"), 48, 6)], False, ground=None); M_ = None
    ein("heizrohr", [tube("r", [(0, 0, 0), (0, 0, 3.4), (.3, 0, 4.0), (1., 0, 4.3), (5., 0, 4.3), (5.7, 0, 4.0), (6., 0, 3.4), (6., 0, 0)], .34, Y("kupfer"), 14)] + [torus("m", (x, 0, z), .37, .07, Y("alu"), 18, 6) for x in (0, 6.) for z in (.4, 3.2)], True)
    ein("windsack", [streben([(0, 0, 0), (0, 0, 3.4)], .06, Y("weiss"), 8)], False)
# ================================================================ Tastenfeld
def tasten():
    def kappe(b, t, c, h=.9): prof = [(b / 2, t / 2, 0), (b / 2 - .05, t / 2 - .05, .12), (b / 2 - .28, t / 2 - .26, h - .12), (b / 2 - .38, t / 2 - .36, h)]; v = [(sx * x, sy * y, z) for x, y, z in prof for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; return obj("ka", v, [[4 * k + j, 4 * k + (j + 1) % 4, 4 * k + 4 + (j + 1) % 4, 4 * k + 4 + j] for k in range(3) for j in range(4)] + [[12, 13, 14, 15], [3, 2, 1, 0]], Y(c), False)
    for n, b, c in (("taste", 3.3, "weiss"), ("taste_dunkel", 3.3, "tief"), ("taste_breit", 10.5, "weiss"), ("taste_mittel", 5.1, "pink")): o = kappe(b, 3.3, c); mod(o, "BEVEL", width=.10, segments=2); o2 = rahmen(b / 2 - .06, 1.60, .10, "violett" if c != "pink" else "pink", .035); ein(n, [o, o2], False, ground=None)
    for ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ": n = {"Ä": "AE", "Ö": "OE", "Ü": "UE"}.get(ch, ch); ein("buchst_" + n, [M(schrift(ch, 1.55, Y("tief"), .012, 0, "Audiowide"), T(0, 0, 0) @ Rx(-PI / 2))], False, ground=None)
    ein("buchst_ESC", [M(schrift("Esc", 1.0, Y("weiss"), .012, 0, "Audiowide"), Rx(-PI / 2))], False, ground=None); ein("buchst_ENTER", [M(schrift("Enter", 1.15, Y("weiss"), .012, 0, "Audiowide"), Rx(-PI / 2))], False, ground=None)
    a, s = schirm(16., 8., (0, 0, 7.2), 0, .04, dick=.7, art="schirm_breit"); aus("monitor", a + [q_((0, 1.0, 0), (9., 5., .5), Y("dunkel"), .12), q_((0, .9, .4), (2.4, .7, 3.4), Y("dunkel"), .12), neon([(-8.2, -.12, 3.0), (8.2, -.12, 3.0)], "violett", .07)], [s], True)
    ps = [lathe("mb", [(0, 0), (2.4, 0), (2.7, .4), (2.6, 1.2), (2.0, 2.0), (1.0, 2.5), (0, 2.6)], Y("weiss"), 36)]; [M(q, Matrix.Diagonal((1., 1.7, 1., 1.))) for q in ps]; ps += [q_((0, -2.2, 1.55), (.55, 1.5, .75), Y("schwarz"), .2), tube("ka", [(0, -4.4, .5), (.4, -6., .4), (2., -8., .3), (1.4, -10.5, .3), (-1.2, -12., .3)], .16, Y("schwarz"), 8), neon([(C(a) * 2.72, S(a) * 2.72 * 1.7, .45) for a in np.linspace(0, math.tau, 40)], "pink", .05)]; ein("riesenmaus", ps, True)
    ein("ziffertaste", [M(kappe(2.6, 2.6, "hell", .5), Matrix())], False, ground=None)
# ================================================================ Ladebucht
def bucht():
    for i, (c, ne) in enumerate((("rot", "gelb"), ("blau", "tuerkis"), ("gelb", "orange"))):
        b, t, h = 6., 2.6, 2.6; ps = [q_((0, 0, .1), (b - .15, t - .15, h - .2), Y(c), .03)] + [q_((sx * (b / 2 - .11), sy * (t / 2 - .11), 0), (.22, .22, h), Y(c), .03) for sx in (-1, 1) for sy in (-1, 1)] + [q_((0, sy * (t / 2 - .08), z), (b, .16, .18), Y(c), .03) for sy in (-1, 1) for z in (0, h - .18)] + [q_((sx * (b / 2 - .08), 0, z), (.16, t, .18), Y(c), .03) for sx in (-1, 1) for z in (0, h - .18)]
        ps += [q_((-b / 2 + .45 + .42 * k, s * (t / 2 - .06), .2), (.2, .10, h - .4), Y(c), .03) for k in range(13) for s in (-1, 1)] + [q_((b / 2 - .02, s * .4, .3), (.08, .06, 2.), Y("alu"), .01) for s in (-1, 1)] + [neon([(-b / 2 + .1, -t / 2 - .02, h - .09), (b / 2 - .1, -t / 2 - .02, h - .09)], ne, .03)]; ein("container%d" % i, ps, True)
    # Kran: Turm mit Ausleger nach -y; Haken haengen als eigene Pendel im Spiel
    H_ = 15.; ps = [q_((0, 0, 0), (4., 4., .8), Y("dunkel"), .10)]
    for sx in (-1, 1):
        for sy in (-1, 1): ps.append(q_((sx * 1.2, sy * 1.2, .7), (.28, .28, H_), Y("gelb"), .04))
    for z in np.arange(.9, H_ - 1.5, 2.4):
        for s in (-1, 1): ps += [streben([(-1.2, s * 1.2, z), (1.2, s * 1.2, z + 2.4)], .08, Y("gelb"), 6), streben([(s * 1.2, 1.2, z), (s * 1.2, -1.2, z + 2.4)], .08, Y("gelb"), 6)]
    ps += [q_((0, 0, H_ + .5), (3.4, 3.4, .4), Y("dunkel"), .06), q_((0, -8., H_ + .9), (1.6, 24., .5), Y("gelb"), .06), q_((0, 5.4, H_ - .3), (2.4, 2., 1.6), Y("grau"), .10), q_((1.7, -1.0, H_ - 1.7), (1.8, 2.2, 2.2), Y("gelb"), .12), q_((1.7, -1.6, H_ - 1.0), (1.5, 1.2, 1.1), FA("c"), 0), neon([(-.82, 3.5, H_ + 1.1), (-.82, -19.8, H_ + 1.1)], "orange", .05), neon([(.82, 3.5, H_ + 1.1), (.82, -19.8, H_ + 1.1)], "orange", .05), sphere("w", (0, -19.6, H_ + 1.7), .2, NE("rot"), 12, 8)]; ein("kran", ps, True, rays=8)
    ein("haengekiste", [q_((0, 0, -1.6), (2.8, 2.8, 1.6), Y("orange"), .06)] + [w for z in (-1.6, -.2) for w in ring4(2.92, 2.92, .24, 0, 0, z, "dunkel", .24)] + [neon([(s * 1.47, -1.0, -.8), (s * 1.47, 1.0, -.8)], "gelb", .04) for s in (-1, 1)], False, ground=None)
    ein("haken", [lathe("b", [(0, 0), (.24, 0), (.24, .5), (.10, .65), (0, .65)], Y("dunkel"), 14), M(torus("h", (0, 0, -.25), .26, .07, Y("alu"), 16, 8), Matrix())], False, ground=None)
    # Foerderband 8 m, Laufrichtung -y (im Spiel +z); Gurt als eigenes Netz fuer den Lauf-Shader
    g = obj("gurt", [(x, y, z) for y, z in ((-4., 0.), (4., 0.), (4.12, -.3), (4., -.6), (-4., -.6), (-4.12, -.3)) for x in (-1.5, 1.5)], [[0, 1, 3, 2], [2, 3, 5, 4], [4, 5, 7, 6], [6, 7, 9, 8], [8, 9, 11, 10], [10, 11, 1, 0]], mat("y_gurt", (.03, .03, .035), 0, .7), False, [(x, v) for v in (0, 8., 8.4, 8.8, 16.8, 17.2) for x in (0, 1)]); ge = join([q_((s * 1.68, 0, -.62), (.36, 8.3, .85), Y("grau"), .05) for s in (-1, 1)] + [neon([(s * 1.68, -4.1, .25), (s * 1.68, 4.1, .25)], "orange", .035) for s in (-1, 1)], "gestell"); bake_ao(ge, []); wear(ge); ca = g.data.color_attributes.new("Color", "BYTE_COLOR", "POINT"); ca.data.foreach_set("color", [1.] * 48); export("foerderband", [ge, g]); [bpy.data.objects.remove(x) for x in (ge, g)]
    for i, (b, c) in enumerate(((1.3, "braun"), (1.0, "creme"), (1.6, "braun"))): ein("paket%d" % i, [q_((0, 0, -b / 2), (b, b, b), Y(c), .04), q_((0, 0, -b / 2 - .005), (b * .22, b + .02, b + .01), Y("gelb"), 0), q_((b * .28, -b / 2 - .005, -b * .1), (b * .28, .02, b * .22), Y("weiss"), 0)], False, ground=None)
    ein("palette", [q_((0, -.9 + .45 * k, .22), (2.4, .32, .08), Y("braun"), .02) for k in range(5)] + [q_((x, 0, 0), (.2, 2.1, .24), Y("braun"), .02) for x in (-1., 0, 1.)], True)
    ps = [q_((0, .3, .35), (1.5, 2.4, .9), Y("orange"), .10), q_((0, .7, 1.2), (1.2, 1.0, .25), Y("schwarz"), .06), q_((0, 1.25, 1.2), (1.2, .2, .9), Y("schwarz"), .06), q_((0, 1.35, .5), (1.6, .5, 1.0), Y("dunkel"), .10)] + [streben([(sx * .7, -.6, 1.2), (sx * .7, -.4, 2.7), (sx * .7, 1.3, 2.7), (sx * .7, 1.5, 1.4)], .06, Y("schwarz"), 7) for sx in (-1, 1)] + [q_((0, .4, 2.68), (1.6, 1.9, .08), Y("schwarz"), .02)] + [q_((sx * .45, -1.05, .1), (.14, .12, 3.4), Y("dunkel"), .02) for sx in (-1, 1)] + [q_((sx * .45, -1.9, .1), (.20, 1.7, .08), Y("alu"), .02) for sx in (-1, 1)] + [q_((0, -1.12, .5), (1.4, .08, .8), Y("dunkel"), .02)] + [M(lathe("r", [(0, -.14), (.32, -.14), (.36, -.08), (.36, .08), (.32, .14), (0, .14)], GUM(), 18), T(sx * .78, y, .36) @ Ry(PI / 2)) for sx in (-1, 1) for y in (-.5, 1.2)] + [sphere("w", (0, 1.2, 2.85), .12, NE("orange"), 10, 8)]; ein("gabelstapler", ps, True)
    ein("anleger", [q_((0, 0, -.5), (6., 8., .5), Y("dunkel"), .06), q_((-2.8, 0, 0), (.3, 8., .06), Y("gelb"), 0), q_((2.8, 0, 0), (.3, 8., .06), Y("gelb"), 0), neon([(-3.04, -4., -.2), (-3.04, 4., -.2)], "orange", .05), neon([(3.04, -4., -.2), (3.04, 4., -.2)], "orange", .05)] + [lathe("p", [(0, 0), (.3, 0), (.3, .35), (.42, .45), (.42, .6), (0, .65)], Y("gelb"), 16, (s * 2.4, -3.4, 0)) for s in (-1, 1)], True, ground=None)
# ================================================================ Glitch-Ecksee und Sprungplatten
def see():
    for n, z, c in (("platte_eins", "1", "tuerkis"), ("platte_null", "0", "pink")): ein(n, [q_((0, 0, -.4), (2.8, 2.8, .4), Y("schwarz"), .05), M(schrift(z, 1.9, NE(c), .02, 0, "PressStart2P"), T(0, 0, .01) @ Rx(-PI / 2)), rahmen(1.28, 1.28, .01, c, .045)], False, ground=None)
    ein("floss", [q_((x * 1.02, y * 1.02, -.5), (.98, .98, .5 + .06 * ((x * 3 + y * 5) % 3)), Y(("tuerkis", "blau", "violett")[(x + 2 * y) % 3]), .05) for x in range(-2, 3) for y in range(-2, 3)] + [rahmen(2.6, 2.6, -.2, "gelb", .06)], False, ground=None)
    ein("floss_pfeil", [flach([(-.35, .5), (.35, 0), (-.35, -.5), (-.1, 0)], 0, .05, NE("gelb"))], False, ground=None)
    ein("glitchwuerfel", [q_((0, 0, -1.3), (2.6, 2.6, 1.3), mat("glitch_fest", (.4, .1, .5), 0, .3, 1.), .05)], False, ground=None); ein("saegeblock", [q_((0, 0, 0), (1.8, 1.8, 1.8), mat("glitch_boese", (1., .1, .1), 0, .3, 1.), .05)] + [obj("z", [(-.3, 0, 0), (.3, 0, 0), (.3, .6, 0), (-.3, .6, 0), (0, .3, .55)], [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]], Y("rot"), False)][:1], False, ground=None)

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
