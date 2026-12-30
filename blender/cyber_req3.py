"""Serverturm, Fahrstuhlhaus, Kleinkram und Spielhallen-Teile.  blender -b --python cyber_req3.py -- <gruppe...>"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cyber_req2 import *
def zwei(name, a, b, na, nb, **k):
    """Modell aus zwei Netzen: fest und beweglich"""
    p, q = join(a, na), join(b, nb); bake_ao(p, [], **k); wear(p); bake_ao(q, [], dist=.4); wear(q); export(name, [p, q]); [bpy.data.objects.remove(x) for x in (p, q)]
# ---------------------------------------------------------------- Serverturm: gestapelte Einschuebe, oben die Arena (Dach bei z = 55)
def serverturm():
    r = random.Random(5); b = 17.; ps = []; NE_ = ("tuerkis", "gruen", "violett", "orange")
    ps += [q_((s * 6.6, 0, 0), (6.8, 20., 7.2), Y("schwarz"), .15) for s in (-1, 1)] + [q_((0, 3.2, 0), (6.6, 13.6, 7.2), Y("schwarz"), .0), q_((0, -6.8, 5.8), (6.6, 6.4, 1.4), Y("schwarz"), .06), q_((0, -7., 0), (6.6, 6., .06), Y("grau"), 0)]
    ps += [neon([(-3.25, -10.06, 0), (-3.25, -10.06, 5.75), (3.25, -10.06, 5.75), (3.25, -10.06, 0)], "rot", .10), neon([(-10.05, -10.05, 7.2), (10.05, -10.05, 7.2), (10.05, 10.05, 7.2), (-10.05, 10.05, 7.2), (-10.05, -10.05, 7.2)], "tuerkis", .09)]
    for s in (-1, 1): ps += [q_((s * 6.6, -10.05, .8 + 1.1 * k), (5.2, .16, .8), Y("dunkel"), .04) for k in range(5)] + [q_((s * 6.6 - 2.1 + .42 * j, -10.15, 1.1 + 1.1 * k), (.2, .06, .2), LED(), 0) for k in range(5) for j in range(6)]
    z = 7.2; k = 0
    while z < 50.:                                                                   # Einschub fuer Einschub, jeder etwas anders
        h = r.choice((2.2, 2.2, 3.3, 4.4)); h = min(h, 51.4 - z); w = b + (.5 if k % 3 == 0 else 0); ps += [q_((0, 0, z), (w, w, h - .22), Y(("schwarz", "dunkel", "tief")[k % 3]), .10), q_((0, 0, z + h - .3), (b - .6, b - .6, .4), Y("schwarz"), 0)]
        for s in range(4):
            q = []; art = (k + s) % 4; f = -w / 2 - .02
            if h > 3. and art in (0, 2): q += [q_((-w * .2 + j * 2.5, f, z + .4), (2.2, .10, h - 1.), FA("a"), .02) for j in range(4)] + [q_((-w * .36, f, z + .5), (2.2, .12, h - 1.2), Y("grau"), .04)]
            elif art == 1: q += [q_((-w * .42 + .5 * j, f, z + .35), (.26, .08, h - .9), Y("grau"), .02) for j in range(int(w * .55 / .5))] + [q_((w * .20 + .5 * j, f - .04, z + h * .45 + .4 * e), (.24, .08, .22), LED(), 0) for j in range(8) for e in range(-1, 1)]
            else: q += [q_((-w * .30 + 3.4 * j, f, z + .35), (3.0, .14, h - .95), Y("grau"), .05) for j in range(3)] + [q_((-w * .30 + 3.4 * j, f - .10, z + h * .32), (1.6, .08, .16), Y("alu"), .03) for j in range(3)] + [q_((-w * .30 + 3.4 * j + e * .34 - .9, f - .08, z + h * .62), (.2, .06, .18), LED(), 0) for j in range(3) for e in range(5)] + [q_((w * .38, f - .04, z + .4), (2.4, .06, h - 1.), Y("weiss"), .02)]
            if k % 2 == 0: q.append(neon([(-w / 2 + .1, f - .03, z + .08), (w / 2 - .1, f - .03, z + .08)], NE_[(k // 2) % 4], .06))
            ps += [M(x, Rz(s * PI / 2)) for x in q]
        z += h; k += 1
    for sx in (-1, 1):                                                               # Tragschienen an den Ecken, dicke Kabel hinten
        for sy in (-1, 1): ps += [q_((sx * 9.1, sy * 9.1, 7.), (1.3, 1.3, 46.), Y("alu"), .10)] + [q_((sx * 9.1, sy * 9.78, 8. + 1.4 * j), (.3, .06, .3), Y("schwarz"), .0) for j in range(31)]
    for j, c in enumerate(("orange", "tuerkis", "violett")): ps.append(tube("ka", [(-3. + 3 * j, 10., 0), (-3. + 3 * j, 9.7, 8), (-2.4 + 2.4 * j, 9.6, 20), (-3. + 3 * j, 9.7, 34), (-3. + 3 * j, 11., 50.)], .42, Y(c), 12))
    # Kragen unter dem Dach
    ps += [obj("kr", [(s * 9.7, t * 9.7, 48.6) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))] + [(s * 13.6, t * 13.6, 52.6) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [4, 5, 6, 7], [3, 2, 1, 0]], Y("schwarz"), False)] + [M(neon([(-13.4 + 3.35 * j, -13.45, 52.5), (-9.6 + 2.4 * j, -9.65, 48.6)], "violett", .07), Rz(s * PI / 2)) for s in range(4) for j in range(9)]
    ps += [q_((0, 0, 52.6), (28., 28., 2.2), Y("dunkel"), .14), q_((0, 18., 52.8), (14., 9., 2.), Y("dunkel"), .12), rahmen(14.03, 14.03, 53.7, "pink", .12)]
    for i in range(7):                                                               # Dach aus 49 Platten
        for j in range(7): ps.append(q_(((i - 3) * 3.92, (j - 3) * 3.92, 54.78), (3.80, 3.80, .22), Y(("tief", "grau")[(i + j) % 2]), .05))
    ps += [q_((x, 18.2, 54.78), (4.4, 8.2, .22), Y("tief"), .05) for x in (-4.6, 0, 4.6)] + [neon([(s * 7.05, 14.2, 54.9), (s * 7.05, 22.4, 54.9)], "tuerkis", .07) for s in (-1, 1)]
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)): ps += [q_((sx * 13.4, sy * 13.4, 54.6), (1.2, 1.2, 1.8), Y("schwarz"), .10), sphere("la", (sx * 13.4, sy * 13.4, 56.9), .5, NE("pink"), 16, 12)]
    a, s1 = schirm(9., 9., (0, -9.4, 16.)); c, s2 = schirm(9., 9., (9.4, 0, 27.), PI / 2); d, s3 = schirm(9., 9., (-9.4, 0, 27.), -PI / 2); aus("haus_serverturm", ps + a + c + d, [s1, s2, s3], rays=10, dist=2.)
    # Antennenmast fuer die Spitze, eigener Koerper: vier Stufenkraenze, dazwischen nur Gestaenge
    H_ = 34.; ps = [q_((0, 0, 0), (3.4, 3.4, .6), Y("schwarz"), .08)] + [tube("m", [(sx * 1.1, sy * 1.1, .4), (sx * .35, sy * .35, H_)], .13, Y("rot"), 8) for sx in (-1, 1) for sy in (-1, 1)]
    for k in range(14): t0, t1 = k / 14, (k + 1) / 14; g0, g1 = 1.1 - .75 * t0, 1.1 - .75 * t1; ps += [M(streben([(-g0, -g0, .4 + t0 * (H_ - .4)), (g1, -g1, .4 + t1 * (H_ - .4))], .05, Y("weiss"), 5), Rz(s * PI / 2)) for s in range(4)]
    ps += [sphere("ro", (0, 0, H_ + .5), .55, NE("rot"), 18, 12)] + [torus("rr", (0, 0, z), .9 - .02 * z, .06, NE("tuerkis"), 24, 6) for z in (8., 15., 22., 29.)] + schuessel((1.0, -.2, 11.), 1.5, .8) + schuessel((-1.0, .2, 18.5), 1.2, 3.6); ein("sendemast", ps, True, rays=8)
    ein("mastkorb", [q_((0, 0, -.35), (3.6, 3.6, .35), Y("alu"), .06), q_((0, 0, -.02), (3.1, 3.1, .04), Y("tief"), 0), rahmen(1.82, 1.82, -.18, "orange", .05)] + [streben([(sx * 1.6, sy * 1.6, -.3), (sx * .4, sy * .4, -2.2)], .07, Y("dunkel"), 6) for sx in (-1, 1) for sy in (-1, 1)], True, ground=None)
# ---------------------------------------------------------------- Fahrstuhlhaus: nach vorn offen, sechs Stockwerke
def lifthaus():
    H_ = 30.; ps = [q_((s * 5.7, 0, 0), (.6, 12., H_), FA("c"), 0) for s in (-1, 1)] + [q_((0, 5.7, 0), (10.8, .6, H_), FA("c"), 0), q_((0, 5.36, 0), (10.8, .10, H_), Y("dunkel"), 0)]
    ps += [q_((s * 5.36, 0, 0), (.10, 11.4, H_), Y("dunkel"), 0) for s in (-1, 1)] + [q_((s * 5.7, -6., 0), (.9, .6, H_), Y("violett"), .08) for s in (-1, 1)] + [neon([(s * 5.24, -6.32, 0), (s * 5.24, -6.32, H_)], "pink", .07) for s in (-1, 1)]
    for x in (-3., 3.): ps += [q_((x + e * 1.2, 5.2, 0), (.22, .22, H_), Y("alu"), .03) for e in (-1, 1)] + [tube("se", [(x, 5.15, 0), (x, 5.15, H_)], .06, Y("schwarz"), 6)]
    for i in range(1, 6): z = i * 5.; ps += [neon([(-5.28, -5.6, z), (-5.28, 5.28, z), (5.28, 5.28, z), (5.28, -5.6, z)], "tuerkis" if i % 2 else "orange", .05)] + [M(schrift(str(i), 1.5, NE("gelb"), .03, 0, "Wallpoet"), T(s * 5.27, -1.5, z + 1.4) @ Rz(s * PI / 2 * -1)) for s in (-1, 1)]
    ps += [q_((0, 4.42, H_ - .4), (12.1, 3.3, .7), Y("dunkel"), .06), q_((0, 4.4, H_ + .3), (11.4, 2.6, .06), Y("grau"), 0), q_((0, -6., H_ - .6), (12.4, .5, 1.6), Y("violett"), .08), M(schrift("AUFZUG", 1.1, NE("pink"), .04, 0, "Audiowide"), T(0, -6.28, H_ + .1))] + [q_((s * 4.6, 5.0, H_ + .3), (1.4, 1.4, 1.2), Y("grau"), .08) for s in (-1, 1)]
    ein("lifthaus", ps, True, rays=8, dist=1.6)
    ka = [q_((0, 0, -3.0), (3.0, 3.0, .3), Y("dunkel"), .05), q_((0, 0, -.35), (3.2, 3.2, .35), Y("gelb"), .06), q_((0, 0, -.03), (2.8, 2.8, .04), Y("dunkel"), 0), rahmen(1.62, 1.62, -.18, "gelb", .04), q_((0, 1.3, -2.8), (2.8, .1, 2.5), Y("hell"), .02)] + [q_((sx * 1.4, sy * 1.4, -2.8), (.16, .16, 2.5), Y("alu"), .03) for sx in (-1, 1) for sy in (-1, 1)] + [q_((s * 1.42, 0, -2.7), (.05, 2.6, 2.3), GLAS(), 0) for s in (-1, 1)] + [q_((0, 0, -.42), (1.6, 1.6, .06), NE("weiss"), 0)]; ein("kabine", ka, False, ground=None)
    ein("etage", [q_((0, 0, -.4), (3.4, 3.4, .4), Y("violett"), .06), q_((0, 0, -.02), (3., 3., .04), Y("dunkel"), 0), neon([(-1.72, -1.72, -.2), (1.72, -1.72, -.2)], "pink", .05)], True, ground=None)
# ---------------------------------------------------------------- Kleinkram
def klein():
    ein("gelaender", [streben([(-2, 0, 1.05), (2, 0, 1.05)], .07, Y("alu"), 8), streben([(-2, 0, .62), (2, 0, .62)], .04, Y("alu"), 6), neon([(-2, -.07, 1.0), (2, -.07, 1.0)], "tuerkis", .03)] + [q_((x, 0, 0), (.16, .16, 1.1), Y("dunkel"), .03) for x in (-1.92, 0, 1.92)], False)
    # Paketroboter: Karton auf Raedern, Bildschirmaugen, Antenne
    ko = [q_((0, 0, .35), (1.15, 1.35, 1.0), Y("braun"), .06), q_((0, 0, .34), (.26, 1.37, 1.02), Y("gelb"), 0), q_((0, -.69, .62), (.86, .06, .5), Y("schwarz"), .04), q_((.36, .69, .75), (.36, .02, .26), Y("weiss"), 0), q_((0, 0, .22), (1.0, 1.2, .16), Y("dunkel"), .04), tube("an", [(.38, .3, 1.3), (.38, .32, 1.9)], .025, Y("alu"), 6), sphere("ab", (.38, .32, 1.95), .08, NE("rot"), 10, 8)] + [q_((s * .20, -.73, .74), (.13, .03, .24), NE("gelb"), .02) for s in (-1, 1)] + [q_((s * .34, -.05, 1.35), (.5, 1.2, .04), Y("braun"), .01) for s in ()]
    ko += [M(q_((0, 0, 0), (.56, 1.2, .05), Y("braun"), .015), T(s * .58, 0, 1.33) @ Ry(s * -.75) @ T(s * .26, 0, 0)) for s in (-1, 1)]
    ra = [M(q, T(sx * .60, sy * .42, .24) @ Ry(PI / 2)) for sx in (-1, 1) for sy in (-1, 1) for q in (lathe("r", [(0, -.10), (.20, -.10), (.24, -.06), (.24, .06), (.20, .10), (0, .10)], GUM(), 18), lathe("n", [(0, -.105), (.11, -.105), (.11, .105), (0, .105)], Y("orange"), 12))]; zwei("paketbot", ko, ra, "koerper", "raeder", ground=0.)
    # Datenkaefer: USB-Stecker mit Beinchen
    k = [q_((0, .16, .10), (.52, .62, .30), Y("violett"), .09), q_((0, -.32, .15), (.36, .42, .16), Y("alu"), .02), q_((0, -.42, .19), (.26, .26, .06), Y("schwarz"), 0), neon([(0, .46, .41), (0, -.12, .41)], "gruen", .025)] + [sphere("a", (s * .13, -.13, .40), .075, Y("weiss"), 12, 8) for s in (-1, 1)] + [sphere("p", (s * .135, -.185, .415), .035, Y("schwarz"), 8, 6) for s in (-1, 1)] + [q_((s * .10, -.44, .311), (.06, .10, .012), Y("schwarz"), 0) for s in (-1, 1)]
    k += [tube("b", [(s * .24, y, .20), (s * .42, y - .02, .28), (s * .52, y - .03, .0)], .03, Y("dunkel"), 6) for s in (-1, 1) for y in (-.02, .18, .38)]; ein("datenkaefer", k, False, ground=0.)
    # Feuerwand vor dem Serverturm: Mauer aus Lichtziegeln
    zi = []
    for j in range(9):
        for i in range(-1, 6): x0, x1 = max(-3.2, -3.2 + 1.28 * i + (.64 if j % 2 else 0)), min(3.2, -3.2 + 1.28 * (i + 1) + (.64 if j % 2 else 0)); zi += [q_(((x0 + x1) / 2, 0, .06 + .63 * j), (x1 - x0 - .10, .24, .54), HO("orange" if (i + j) % 3 else "rot"), .04)] if x1 - x0 > .2 else []
    ein("feuerwand", zi, False, ground=None)
    # Zielscheibe: Bildschirm auf Stab, klappt um. Drehpunkt unten an der Scheibe
    so = [lathe("f", [(0, 0), (.42, 0), (.42, .10), (.14, .22), (.09, .5), (.09, .78), (0, .78)], Y("schwarz"), 20), torus("t", (0, 0, .10), .40, .03, NE("pink"), 28, 6)]; sc = [M(q, T(0, -.02, .5) @ Rx(PI / 2)) for q in [lathe("s", [(0, -.05), (.52, -.05), (.56, 0), (.52, .06), (0, .06)], Y("weiss"), 32), torus("r1", (0, 0, .06), .44, .045, NE("pink"), 36, 6), torus("r2", (0, 0, .06), .24, .04, NE("tuerkis"), 28, 6), lathe("m", [(0, .06), (.09, .06), (.08, .10), (0, .11)], NE("pink"), 16)]]
    a, b = join(so, "sockel"), join(sc, "scheibe"); b.location = (0, 0, .75); bake_ao(a, [], ground=0.); wear(a); bake_ao(b, [], dist=.4); wear(b); export("zielscheibe_neon", [a, b]); [bpy.data.objects.remove(x) for x in (a, b)]
    a = [lathe("f", [(0, 0), (1.05, 0), (1.05, .12), (.95, .24), (.84, .24), (.84, .10), (0, .10)], Y("schwarz"), 36), torus("t", (0, 0, .235), .90, .035, NE("gelb"), 44, 6)]; b = [lathe("k", [(0, .08), (.80, .08), (.80, .42), (.72, .50), (0, .52)], Y("rot"), 36), lathe("z", [(0, .521), (.20, .521), (.20, .53), (0, .53)], Y("weiss"), 24)]; zwei("schalter_neon", a, b, "sockel", "sw", ground=0.)
    # Stromkabel fuer den Kabeltanz: Arm 9 m, Mast in der Mitte
    ein("kabelarm", [tube("k", [(0, 0, .0)] + [(x, 0, .05 * math.sin(x * 2.2)) for x in np.arange(.6, 9.2, .4)], .13, Y("schwarz"), 9), tube("g", [(x, .0, .05 * math.sin(x * 2.2)) for x in np.arange(1., 9.2, .4)], .15, Y("gelb"), 7), lathe("s", [(0, 0), (.0, 0)], Y("gelb"), 4) if False else sphere("e", (9.2, 0, .05), .28, NE("tuerkis"), 14, 10)], False, ground=None)
    ein("pressbett", [q_((0, 0, -.5), (5.4, 5.0, .5), Y("dunkel"), .08), q_((0, 0, -.02), (3.7, 3.7, .04), Y("hell"), 0), rahmen(2.72, 2.52, -.25, "orange", .05), q_((0, 0, -1.6), (2.5, 2.5, 1.1), Y("schwarz"), .10)] + [obj("w", [(s * 1.98 - .12, y, .012), (s * 1.98 + .12, y, .012), (s * 1.98 + .12, y + .3, .012), (s * 1.98 - .12, y + .3, .012)], [[0, 1, 2, 3]], Y("gelb"), False) for s in (-1, 1) for y in np.arange(-1.8, 1.7, .6)], True, ground=None)
    ein("wegweiser", [q_((0, 0, 0), (.8, .8, .3), Y("dunkel"), .06), tube("m", [(0, 0, .2), (0, 0, 3.6)], .08, Y("alu"), 8)], True)
# ---------------------------------------------------------------- Spielhallen-Teile
def voxel(muster, g, farben, tief=1):
    """Pixelbild als Kloetzchen: jede Zeile ein String, Mitte bei x = 0, unten bei z = 0"""
    n = len(muster[0]); ps = []
    for j, z in enumerate(muster[::-1]):
        i = 0
        while i < n:
            c = z[i]
            if c == ".": i += 1; continue
            ps.append(q_(((i + .5 - n / 2) * g, 0, j * g), (g * .97, g * tief, g * .97), farben[c], g * .07)); i += 1
    return ps
# Eigene Pixelfiguren: Stachelkugel mit einem Auge, Stecker mit Kabelschwanz, Diskette auf Beinen
PV = (("#...###...#", ".#.#####.#.", "..#######..", "###ooo#####", "###o.oo###.", "..#ooo###..", ".#.#####.#.", "#...###...#"),
      ("...#...#...", "...#...#...", ".#########.", ".#oo###oo#.", ".#########.", "..#ooooo#..", "...#####...", ".....#.###."),
      ("#########..", "##ooooo###.", "##ooooo####", "###########", "#o##o#o##o#", "###########", ".#...#...#.", "##..##..##."))
def spiel():
    for i, (m, c) in enumerate(zip(PV, ("gruen", "pink", "orange"))): ein("pixelvirus%d" % i, voxel(m, .17, {"#": NE(c), "o": Y("schwarz")}, 1.4), False, ground=None)
    for i, c in enumerate(("tuerkis", "gelb", "violett", "gruen", "rot", "blau", "orange")): ein("klotz%d" % i, [q_((0, 0, -1.), (1.96, 1.96, 1.96), Y(c), .12)] + [M(q_((0, 0, .965), (1.35, 1.35, .04), Y(c), .02), m) for m in (Matrix(), Rx(PI / 2), Rx(-PI / 2), Ry(PI / 2), Ry(-PI / 2))], False, ground=None)
    ein("punkt", [q_((0, 0, -.14), (.28, .28, .28), NE("gelb"), .05)], False, ground=None); ein("punkt_gross", voxel((".###.", "#####", "#####", "#####", ".###."), .18, {"#": NE("pink")}, 3), False, ground=None)
    ein("platter", [M(q, Rx(PI / 2)) for q in (lathe("p", [(.22, -.22), (.95, -.22), (1.0, -.17), (1.0, .17), (.95, .22), (.22, .22), (.22, -.22)], Y("alu"), 40), lathe("n", [(0, -.26), (.24, -.26), (.24, .26), (0, .26)], Y("schwarz"), 18), torus("a", (0, 0, .22), .62, .025, NE("orange"), 36, 5), torus("b", (0, 0, -.22), .62, .025, NE("orange"), 36, 5), q_((.62, 0, -.24), (.30, .16, .48), Y("rot"), .03))], False, ground=None)
    # Traeger 4 m, Fachwerk; Oberseite bei z = 0
    ein("traeger", [q_((0, 0, -.14), (4.02, 3.2, .14), Y("rot"), .03), q_((0, 0, -.72), (4.02, 3.2, .12), Y("rot"), .03)] + [streben([(-2 + k, s * 1.5, -.62), (-1.5 + k, s * 1.5, -.12), (-1 + k, s * 1.5, -.62)], .06, Y("rot"), 6) for k in range(4) for s in (-1, 1)] + [neon([(-2, -1.62, -.07), (2, -1.62, -.07)], "pink", .03)], False, ground=None)
    ein("leiter_neon", [neon([(s * .55, 0, 0), (s * .55, 0, 2.)], "tuerkis", .06) for s in (-1, 1)] + [neon([(-.55, 0, .25 + .5 * k), (.55, 0, .25 + .5 * k)], "tuerkis", .045) for k in range(4)], False, ground=None)
    # Labyrinthwand: 2 m Kasten mit Leuchtkante oben
    ein("irrwand", [q_((0, 0, 0), (2., 2., 1.7), Y("tief"), 0), q_((0, 0, 1.7), (1.5, 1.5, .02), HO("blau"), 0)], False, ground=None)
    ein("spielrahmen", [q_((s * 5.4, 0, 0), (.8, 1.6, 9.), Y("violett"), .12) for s in (-1, 1)] + [q_((0, 0, 8.4), (11.6, 1.6, 2.2), Y("violett"), .16)], False, ground=None)
def laden():
    """Musikladen als Riesen-Kassettenrekorder, drehende Werbeschilder, Kopfhoerer und Pixelteile fuer Nilo, Kopirrs Automat, Miras Fernrohr"""
    la = []; ps = [q_((0, .1, 0), (6.4, 3.4, .22), Y("dunkel"), .05), rahmen(3.16, 1.66, .20, "pink", .035, 0, .1), q_((0, 1.35, .2), (3.6, .3, 3.5), Y("tief"), .06), q_((0, -.62, .2), (3.5, .8, .86), Y("schwarz"), .06), q_((0, -.62, 1.06), (3.7, .95, .09), Y("holz" if "holz" in YC else "braun"), .03), neon([(-1.7, -1.05, .30), (1.7, -1.05, .30)], "tuerkis", .03)]
    for s in (-1, 1):                                                                            # Lautsprechertuerme
        x = s * 2.42; ps += [q_((x, .1, .2), (1.45, 2.6, 3.7), Y("violett"), .14), q_((x, -1.22, .34), (1.25, .10, 3.4), Y("schwarz"), .10)]
        for z, r in ((1.15, .52), (2.35, .40), (3.20, .22)): ps += [M(p, T(x, -1.27, z) @ Rx(PI / 2)) for p in (lathe("w", [(r, -.02), (r, .07), (r * .90, .10), (r * .86, .04), (r * .5, -.05), (r * .34, .0), (r * .22, .04), (0, .055)], Y("schwarz"), 36), torus("r", (0, 0, .075), r * .97, .025, Y("alu"), 36, 8), lathe("k", [(r * .30, .012), (r * .24, .05), (0, .075)], Y("alu"), 24))]; la.append(M(torus("l", (0, 0, .03), r * .72, .022, NE("pink" if s < 0 else "tuerkis"), 36, 6), T(x, -1.27, z) @ Rx(PI / 2)))
        ps += [M(lathe("s", [(0, 0), (.05, 0), (.05, .03), (0, .04)], Y("alu"), 8), T(x + a * .54, -1.27, z) @ Rx(PI / 2)) for a in (-1, 1) for z in (.45, 3.62)]
    ps += [q_((0, .1, 3.9), (6.5, 2.7, 1.35), Y("violett"), .16), q_((0, -1.22, 4.0), (6.2, .12, 1.16), Y("alu"), .08), q_((-.95, -1.28, 4.10), (2.5, .10, .92), Y("schwarz"), .06), q_((-.95, -1.33, 4.20), (2.1, .05, .66), Y("creme"), .03), q_((-.95, -1.36, 4.32), (1.5, .04, .36), Y("orange"), .03)]
    for s in (-1, 1): ps += [M(p, T(-.95 + s * .45, -1.38, 4.50) @ Rx(PI / 2)) for p in [lathe("sp", [(.13, 0), (.13, .04), (.07, .05), (.07, 0)], Y("weiss"), 24)] + [M(q_((.095, 0, 0), (.05, .035, .05), Y("weiss"), 0), Rz(math.tau * i / 6)) for i in range(6)]]
    ps += [q_((.75 + .34 * i, -1.30, 4.12), (.28, .12, .30), Y(("rot", "hell", "hell", "hell", "gelb")[i]), .035) for i in range(5)] + [M(lathe("kn", [(0, .10), (.15, .10), (.17, .06), (.17, 0)], Y("schwarz"), 20), T(2.72, -1.28, 4.66) @ Rx(PI / 2)), q_((1.42, -1.29, 4.62), (1.7, .06, .34), Y("schwarz"), .03)] + [q_((.72 + .10 * i, -1.33, 4.65), (.07, .03, .06 + .20 * abs(math.sin(i * 1.7 + .4))), NE("gruen" if i < 11 else "rot"), 0) for i in range(15)]
    ps += [tube("gr", [(-2.9, .1, 5.2), (-2.9, .1, 5.95), (-2.6, .1, 6.2), (2.6, .1, 6.2), (2.9, .1, 5.95), (2.9, .1, 5.2)], .16, Y("alu"), 14), streben([(3.0, .8, 5.2), (4.1, .8, 8.0)], .05, Y("alu"), 8), sphere("ak", (4.1, .8, 8.03), .10, NE("rot"), 10, 8)]
    ps += [M(schrift("KLANGKISTE", .80, NE("gelb"), .05, 0, "Monoton"), T(0, -.10, 6.42)), q_((0, .05, 6.26), (4.9, .16, .10), Y("schwarz"), .02)]
    r = random.Random(4)
    for j in range(3):                                                                           # Regal mit Kassetten
        ps.append(q_((0, 1.10, 1.32 + .74 * j), (3.3, .42, .06), Y("hell"), .02)); x = -1.55
        while x < 1.5: b = r.uniform(.09, .15); h = r.uniform(.42, .52); ps.append(M(q_((0, 0, 0), (b * .92, .32, h), Y(r.choice(("pink", "tuerkis", "gelb", "creme", "rot", "blau", "gruen", "weiss"))), .012), T(x, 1.06, 1.38 + .74 * j) @ Ry(r.choice((0, 0, 0, .10))))); x += b + .012
    ps += [q_((-.75, .55, .22), (1.5, .95, .56), Y("schwarz"), .04)] + [q_((-.75 + s * .72, .55, .24), (.09, 1.0, .54), Y("alu"), .02) for s in (-1, 1)] + [q_((0, -.35, 3.82), (2.2, .26, .09), Y("alu"), .03), neon([(-.95, -.35, 3.80), (.95, -.35, 3.80)], "gelb", .045)]      # Podest fuer Herrn Rausch, Roehre an der Decke
    aus("musikladen", ps, [], lampen=la)
    # Werbeschild, das sich um seine Laengsachse dreht; Mitte im Ursprung
    a, s1 = schirm(4.1, 2.7, (0, -.10, 0), dick=.10); b, s2 = schirm(4.1, 2.7, (0, .10, 0), PI, dick=.10)
    aus("werbeschild", a + b + [q_((0, 0, -1.5), (4.5, .30, .12), Y("dunkel"), .03), q_((0, 0, 1.38), (4.5, .30, .12), Y("dunkel"), .03)] + [q_((s * 2.2, 0, -1.5), (.12, .30, 3.0), Y("dunkel"), .03) for s in (-1, 1)] + [M(lathe("ax", [(0, 0), (.16, 0), (.16, .5), (.10, .55), (0, .55)], Y("alu"), 14), T(s * 2.2, 0, 0) @ Ry(s * PI / 2)) for s in (-1, 1)] + [neon([(-2.18, y, -1.42), (2.18, y, -1.42), (2.18, y, 1.42), (-2.18, y, 1.42), (-2.18, y, -1.42)], c, .035) for y, c in ((-.17, "pink"), (.17, "tuerkis"))], [s1, s2], False, None)
    aus("schildmast", [q_((0, 0, -30), (.34, .34, 29.9), Y("dunkel"), .05), q_((0, 0, -.3), (.6, .6, .62), Y("schwarz"), .06), neon([(0, -.19, -8), (0, -.19, -.4)], "pink", .03)], [], False, None)
    # Kopfhoerer in Nilos Koerpermassen: Buegel ueber dem Dach der Laterne, Muscheln an den Seiten mit Leuchtringen
    hz = .945; R = .325; bo = [(math.cos(w) * R, .11 * math.sin(w), hz + .03 + math.sin(w) * (R + .02)) for w in np.linspace(.10, PI - .10, 40)]
    ps = [tube("b", bo, .026, Y("schwarz"), 12), tube("p", [(x * .945, y, hz + .03 + (z - hz - .03) * .945) for x, y, z in bo[9:31]], .030, Y("gummi"), 12), tube("n", [(x, y - .026, z + .006) for x, y, z in bo[4:36]], .0075, NE("tuerkis"), 6)]; ln = []
    for s in (-1, 1):
        K = T(s * .272, 0, hz) @ Ry(s * PI / 2); ps += [M(p, K) for p in (lathe("po", [(.055, -.015), (.105, -.018), (.128, .004), (.128, .030), (.108, .046)], Y("gummi"), 36), lathe("ka", [(.112, .040), (.120, .050), (.120, .082), (.100, .100), (.060, .106), (0, .106)], Y("weiss"), 40), torus("al", (0, 0, .083), .112, .010, Y("alu"), 40, 8))]
        ps.append(q_((s * .335, 0, hz + .055), (.05, .06, .11), Y("alu"), .012)); ln += [M(torus("lr", (0, 0, .103), .078, .010, NE("pink"), 40, 6), K), M(lathe("lp", [(.030, .106), (.026, .113), (0, .114)], NE("tuerkis"), 20), K)]
    aus("kopfhoerer", ps + ln, [], False, None, .12)
    # Staender dazu, in Ladengroesse: schwerer Fuss, Schwanenhals, oben eine gepolsterte Schiene genau unter dem Buegel
    k = 1.5; sb = [(math.cos(w) * R * .945 * k * .93, .11 * math.sin(w) * k, ((hz + .03 + math.sin(w) * (R + .02) * .945) - .80) * k + .21 - .085) for w in np.linspace(.95, PI - .95, 19)]; mx, my, mz = sb[9]
    aus("kopfhoererstand", [lathe("fu", [(0, 0), (.26, 0), (.27, .02), (.25, .05), (.06, .07), (.045, .10), (0, .10)], Y("schwarz"), 40), torus("fr", (0, 0, .045), .235, .010, Y("alu"), 40, 6), tube("ha", [(0, my * t * t * t, .08 + (mz - .10) * t) for t in np.linspace(0, 1, 16)], .028, Y("alu"), 14), tube("sa", sb, .040, Y("gummi"), 14)], [], False, None, .12)
    # Pixel-Bemalung: Herz auf der Brust, Pixelkragen und Pixelkante unten am Rock
    R_ = lambda z: float(np.interp(z, [.32, .345, .43, .52, .60, .648, .67], [.228, .222, .208, .192, .174, .160, .150])); ps = []; g = .026
    def px(a, z, c, tief=.018, k=.94): w = a; ps.append(M(q_((0, 0, -g * k / 2), (g * k, tief, g * k), c, .003), T(math.sin(w) * (R_(z) + .004), -math.cos(w) * (R_(z) + .004), z) @ Rz(w)))
    for j, l in enumerate((".##.##.", "#o#####", "#######", ".#####.", "..###..", "...#...")):
        for i, c in enumerate(l): z = .592 - j * g; px((i - 3) * g / R_(z), z, NE("pink") if c == "#" else Y("weiss")) if c != "." else None
    n = 48; r = random.Random(8)
    for i in range(n):
        w = math.tau * i / n
        for j in range(3):
            if j < r.choice((1, 2, 2, 3)): z = .358 + j * .027; px(w, z, Y(("tuerkis", "blau", "violett")[j]) if r.random() < .8 else NE("tuerkis"), .014, .97)
    n = 36
    for i in range(n): w = math.tau * i / n; z = .640; px(w, z, Y("gelb" if i % 2 else "schwarz"), .020, .97)
    aus("pixelteile", ps, [], False, None, .10)
    # Kopirrs eigener Automat
    pr = [(-.75, 0), (.85, 0), (.85, 3.0), (.55, 3.3), (-.55, 3.3), (-.80, 2.9), (-.30, 1.55), (-1.10, 1.25), (-1.05, 1.0), (-.75, .9)]
    def seite(x, d, m): return obj("se", [(x + e * d, y, z) for e in (-.5, .5) for y, z in pr], [list(range(10)), list(range(19, 9, -1))] + [[i, i + 10, (i + 1) % 10 + 10, (i + 1) % 10] for i in range(10)], m, False)
    a, s1 = schirm(1.7, 1.35, (0, -.34, 2.2), 0, -.28, "schwarz", .1); ps = [seite(s * 1.05, .14, mat("virus_a", (.30, .02, .62), 0, .4)) for s in (-1, 1)] + [q_((0, .10, .05), (2.0, 1.4, 1.1), Y("schwarz"), .03), q_((0, .35, 1.1), (2.0, .9, 2.1), Y("schwarz"), .03), M(q_((0, 0, 0), (2.0, .85, .10), Y("tief"), .02), T(0, -.72, 1.30) @ Rx(.36)), q_((0, -.02, 2.98), (2.24, 1.25, .62), mat("virus_b", (.75, .02, .45), 0, .4), .08)] + a
    ps += [M(schrift("KOPIRR", .30, NE("gelb"), .05, 0, "PressStart2P"), T(0, -.68, 3.12)), lathe("st", [(0, 0), (.09, 0), (.06, .05), (.03, .07), (.03, .24), (0, .24)], Y("alu"), 14, (-.55, -.78, 1.40)), sphere("ku", (-.55, -.78, 1.70), .095, Y("rot"), 16, 12)] + [lathe("kn", [(0, .06), (.075, .06), (.085, .03), (.085, 0)], NE(c), 16, (.15 + .26 * i, -.80 - .05 * (i % 2), 1.36)) for i, c in enumerate(("pink", "gelb", "tuerkis"))]
    for s in (-1, 1): ps += [q_((s * 1.13, y, z), (.04, .24, .24), NE("pink") if (i + j) % 3 else Y("gelb"), .01) for i, y in enumerate((-.45, -.19, .07, .33)) for j, z in enumerate((.35, .61, .87, 1.13)) if (i * 3 + j * 5) % 4 != 1]
    for x, h in ((-.75, .32), (0, .5), (.75, .32)): ps += [q_((x, .0, 3.58), (.34, .34, h), Y("gelb"), .03)]
    ps.append(q_((0, .0, 3.52), (1.9, .40, .16), Y("gelb"), .03)); aus("kopirr_automat", ps, [s1], True)
    # Fernrohr vom Dachboden: Messing, drei Auszuege, Holzstativ
    br, ho, st = mat("n_brass", (.8, .52, .2), 1., .3), mat("p_wood", (.7, .46, .25), 0, .42), mat("t_black", (.03, .03, .04), 0, .5); K = T(0, 0, 1.42) @ Rx(PI / 2 - .30)
    ps = [M(lathe("ro", [(.0, -.62), (.055, -.62), (.075, -.60), (.075, -.54), (.055, -.52), (.055, -.30), (.070, -.29), (.070, -.24), (.075, -.22), (.075, .10), (.092, .11), (.092, .17), (.096, .19), (.096, .72), (.115, .74), (.120, .80), (.120, .90), (.108, .90), (.104, .82), (0, .82)], br, 36), K), M(lathe("le", [(.0975, .22), (.100, .24), (.100, .66), (.0975, .68)], mat("p_navy", (.04, .085, .19), 0, .36), 36), K), sphere("ge", (0, 0, 1.36), .075, br, 18, 12), lathe("ko", [(0, 1.10), (.09, 1.10), (.12, 1.14), (.10, 1.24), (.05, 1.30), (0, 1.32)], br, 24)]
    for i in range(3): w = math.tau * i / 3 + PI / 2; e = (math.cos(w) * .52, math.sin(w) * .52, .02); o = (math.cos(w) * .07, math.sin(w) * .07, 1.18); ps += [tube("be", [o, e], .030, ho, 10), tube("mu", [tuple(o[k] + (e[k] - o[k]) * t for k in range(3)) for t in (.46, .54)], .040, br, 12), sphere("fu", e, .036, st, 10, 8)]
    aus("fernrohr", ps, [], False)
def griff():
    """Haltering fuer die Klatschhand: Leuchtring mit Gummigriffen, oben eine Klemme fuers Kabel. Mitte = Griffpunkt"""
    ps = [M(torus("t", (0, 0, 0), .46, .055, NE("orange"), 40, 12), Rx(PI / 2)), M(torus("t2", (0, 0, 0), .54, .035, Y("alu"), 40, 8), Rx(PI / 2))]
    for i in range(6): w = math.tau * (i + .5) / 6; ps.append(M(lathe("g", [(0, -.11), (.085, -.11), (.10, -.09), (.10, .09), (.085, .11), (0, .11)], Y("schwarz"), 14), T(math.cos(w) * .48, 0, math.sin(w) * .48) @ Ry(-w)))
    ps += [q_((0, 0, .54), (.24, .20, .20), Y("gelb"), .03), q_((0, 0, .72), (.12, .12, .16), Y("grau"), .02), M(torus("o", (0, 0, 0), .075, .026, Y("alu"), 18, 8), T(0, 0, .94) @ Rx(PI / 2))]
    aus("griffring", ps, [], False)
def platte():
    """Matte vor dem Musikladen: eine Schallplatte zum Draufstellen"""
    rillen = [(.40, .085)]
    for i in range(13): r = .42 + i * .039; rillen += [(r, .085), (r + .006, .079), (r + .030, .079), (r + .036, .085)]
    ps = [lathe("pl", [(0, 0), (.99, 0), (1.0, .02), (1.0, .075), (.985, .088), (.955, .088), (.94, .083)] + rillen[::-1] + [(0, .085)], Y("schwarz"), 56), lathe("et", [(.37, .084), (.37, .096), (.36, .099), (0, .099)], Y("orange"), 56), lathe("ei", [(.345, .099), (.345, .1035), (.30, .1035), (.30, .099)], Y("creme"), 56), lathe("lo", [(.035, .098), (.035, .106), (0, .106)], Y("schwarz"), 20), torus("ne", (0, 0, .045), 1.03, .022, NE("pink"), 72, 8)]
    # Hut auf dem Etikett, wie bei den anderen Laeden
    hu = [(-.20, -.12), (.20, -.12), (.20, -.075), (.12, -.075), (.105, .13), (-.105, .13), (-.12, -.075), (-.20, -.075)]; g = obj("hu", [(x, y, z) for z in (.099, .112) for x, y in hu], [list(range(8, 16))] + [[i, (i + 1) % 8, (i + 1) % 8 + 8, i + 8] for i in range(8)], Y("tief"), False); ps += [g, q_((0, -.045, .110), (.225, .035, .006), Y("creme"), .002)]
    aus("matte_platte", ps, [], False, None, .3)
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
