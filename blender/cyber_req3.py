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
    for i in range(1, 6): z = i * 5.; ps += [neon([(-5.28, -5.6, z), (-5.28, 5.28, z), (5.28, 5.28, z), (5.28, -5.6, z)], "tuerkis" if i % 2 else "orange", .05)] + [M(schrift(str(i), 1.6, NE("gelb"), .03), T(s * 5.27, -1.5, z + 1.4) @ Rz(s * PI / 2 * -1)) for s in (-1, 1)]
    ps += [q_((0, 4.4, H_ - .4), (12., 3.2, .7), Y("dunkel"), .06), q_((0, 4.4, H_ + .3), (11.4, 2.6, .06), Y("grau"), 0), q_((0, -6., H_ - .6), (12.4, .5, 1.6), Y("violett"), .08), M(schrift("AUF ZU", 1.2, NE("pink"), .04), T(0, -6.28, H_ + .1))] + [q_((s * 4.6, 5.0, H_ + .3), (1.4, 1.4, 1.2), Y("grau"), .08) for s in (-1, 1)]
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
    ein("kabelmast", [lathe("m", [(0, 0), (.9, 0), (.9, .25), (.45, .5), (.32, 3.4), (.55, 3.6), (.55, 4.1), (0, 4.2)], Y("orange"), 24)] + [torus("t", (0, 0, z), .36, .06, NE("tuerkis"), 24, 6) for z in (1.2, 1.8, 2.4)], True)
    ein("pressbett", [q_((0, 0, -.5), (5.4, 5.0, .5), Y("dunkel"), .08), q_((0, 0, -.02), (3.7, 3.7, .04), Y("hell"), 0), rahmen(2.72, 2.52, -.25, "orange", .05), q_((0, 0, -1.6), (2.2, 2.2, 1.1), Y("schwarz"), .10)] + [obj("w", [(s * 1.98 - .12, y, .012), (s * 1.98 + .12, y, .012), (s * 1.98 + .12, y + .3, .012), (s * 1.98 - .12, y + .3, .012)], [[0, 1, 2, 3]], Y("gelb"), False) for s in (-1, 1) for y in np.arange(-1.8, 1.7, .6)], True, ground=None)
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
PV = (("..#.....#..", "...#...#...", "..#######..", ".##o###o##.", "###########", "#.#######.#", "#.#.....#.#", "...##.##..."),
      ("....###....", "..#######..", ".#########.", "##oo###oo##", "###########", "...##.##...", "..##.#.##..", "##.......##"),
      ("...#####...", ".#########.", "##o#####o##", "###########", ".#.#.#.#.#.", ".#.#.#.#.#.", "#..#...#..#", "..........."))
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
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
