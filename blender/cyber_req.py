"""Requisiten der Bin-Bin-Insel.  blender -b --python cyber_req.py -- <gruppe...>"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cyber_teile import *
def ein(name, ps, col=False, **k): aus(name, ps, [], col, **{"dist": .5, "rays": 14, **k})

# ================================================================ Strasse
def strasse():
    for i, c in enumerate(("pink", "tuerkis", "orange")):                          # Laterne: gebogener Arm mit Leuchtstab
        ein("strasse_laterne%d" % i, [lathe("f", [(0, 0), (.32, 0), (.32, .12), (.16, .35), (.11, .5), (0, .5)], Y("dunkel"), 8), tube("m", [(0, 0, .4), (0, 0, 4.0), (0, -.25, 4.6), (0, -.9, 4.95), (0, -1.9, 5.0)], [.10, .08, .07, .07, .06], Y("dunkel"), 8), q_((0, -1.35, 4.86), (.30, 1.5, .10), Y("schwarz"), .03), q_((0, -1.35, 4.82), (.16, 1.3, .06), NE(c), .02), rahmen(.12, .12, 1.2, c, .02), rahmen(.12, .12, 1.4, c, .02)], ground=0.)
    ein("bank_cyber", [q_((0, 0, .38), (2.2, .6, .10), Y("tief"), .03), q_((0, .32, .55), (2.2, .08, .5), Y("tief"), .03), neon([(-1.05, -.31, .43), (1.05, -.31, .43)], "tuerkis", .025)] + [q_((s * .85, 0, 0), (.12, .5, .40), Y("alu"), .03) for s in (-1, 1)], True)
    a, s = schirm(.9, .9, (0, -.44, 1.55), dick=.05); aus("getraenke", [q_((0, 0, 0), (1.3, .85, 2.3), Y("rot"), .08), q_((0, -.43, .35), (.9, .04, .3), Y("schwarz"), .02), rahmen(.60, .02, 2.18, "weiss", .03, 0, -.44), q_((.5, -.44, 1.0), (.12, .04, .5), Y("weiss"), .02)] + a, [s], True, dist=.5)
    for i, c in enumerate(("gelb", "pink", "tuerkis")):                            # Spielzeugautos mit Leuchtreifen
        prof = [(-1.15, .30), (-1.20, .55), (-1.05, .72), (-.55, .78), (-.25, 1.12), (.55, 1.14), (.95, .80), (1.20, .74), (1.25, .45), (1.18, .28)]; v = []
        for x, k in ((-.62, .92), (-.55, 1.), (.55, 1.), (.62, .92)): v += [(x, y, .30 + (z - .30) * k) for y, z in prof]
        n = len(prof); f = [[b * n + k, b * n + (k + 1) % n, (b + 1) * n + (k + 1) % n, (b + 1) * n + k][::-1] for b in range(3) for k in range(n)] + [list(range(n))[::1], [3 * n + k for k in range(n)][::-1]]
        ps = [obj("ka", v, f, Y(c), False), q_((0, -.42, .80), (.96, .34, .26), Y("schwarz"), .04), q_((0, .10, .83), (1.20, .62, .22), Y("schwarz"), .04), q_((0, 0, .26), (1.1, 2.3, .10), Y("schwarz"), .03), neon([(-.5, 1.23, .62), (.5, 1.23, .62)], "rot", .03), sphere("s1", (-.42, -1.18, .55), .10, NE("weiss"), 10, 8), sphere("s2", (.42, -1.18, .55), .10, NE("weiss"), 10, 8)]
        ps += [M(q, T(x, y, .24) @ Ry(PI / 2)) for x in (-.62, .62) for y in (-.72, .74) for q in (lathe("ra", [(0, -.10), (.20, -.10), (.24, -.06), (.24, .06), (.20, .10), (0, .10)], GUM(), 18), torus("rn", (0, 0, .10 if x > 0 else -.10), .15, .02, NE(c), 18, 6))]; ein("auto%d" % i, ps, True)
    r = random.Random(2)
    for i, (c, n, h) in enumerate((("tuerkis", 46, 4.2), ("pink", 60, 5.4), ("gruen", 30, 2.8))):       # Glasfaserbaum
        st_, ls = [q_((0, 0, 0), (1.1, 1.1, .5), Y("schwarz"), .06), rahmen(.56, .56, .42, c, .03), lathe("s", [(.20, .4), (.15, h * .35), (.11, h * .55), (0, h * .56)], Y("weiss"), 10)], []
        for k in range(n):
            a = k * 2.39996; e = .25 + .75 * math.sqrt(k / n); R_ = h * .42 * e; z = h * (.55 + .42 * (1 - e * e * .9)); p0 = Vector((C(a) * .06, S(a) * .06, h * .54)); p2 = Vector((C(a) * R_, S(a) * R_, z - .3 * e)); p1 = Vector((C(a) * R_ * .45, S(a) * R_ * .45, z + .25)); pts = [p0.lerp(p1, t).lerp(p1.lerp(p2, t), t) for t in (0, .33, .66, 1.)]
            st_.append(tube("fa", pts, .012, Y("weiss"), 3)); ls.append(sphere("sp", p2, r.uniform(.05, .10), NE(c if k % 5 else "weiss"), 6, 4))
        ein("glasfaser%d" % i, st_ + ls, True, rays=8)
    ein("schild_pfeil", [streben([(0, 0, 0), (0, 0, 2.2)], .06, Y("dunkel"), 8), M(obj("p", [(x, y, z) for y in (-.06, .06) for x, z in ((-.9, 0), (.45, 0), (.95, .4), (.45, .8), (-.9, .8))], [[0, 1, 2, 3, 4], [9, 8, 7, 6, 5]] + [[(k + 1) % 5, k, k + 5, (k + 1) % 5 + 5] for k in range(5)], Y("tief"), False), T(0, 0, 1.7)), neon([(-.84, -.08, 1.76), (.42, -.08, 1.76), (.86, -.08, 2.1), (.42, -.08, 2.44), (-.84, -.08, 2.44), (-.84, -.08, 1.76)], "tuerkis", .025)])
    ein("kabeltrommel", [M(q, T(0, 0, .95) @ Ry(PI / 2)) for q in [lathe("t", [(0, -.65), (.95, -.65), (.95, -.53), (.42, -.53), (.42, .53), (.95, .53), (.95, .65), (0, .65)], Y("orange"), 28)] + [torus("k", (0, 0, -.45 + .15 * k), .50 + .10 * j, .075, Y(("schwarz", "blau")[j % 2]), 26, 6) for j in range(3) for k in range(7)] + [lathe("m", [(0, .64), (.16, .64), (.16, .72), (0, .72)], Y("dunkel"), 14)]], True)
    a, s = schirm(8.4, 8.4, (0, 0, 6.6), dick=.4); ps = a + [q_((sx * 3., .35, 0), (.5, .5, 2.6), Y("dunkel"), .05) for sx in (-1, 1)] + [q_((0, .1, 2.2), (9.4, .9, .16), Y("dunkel"), .04), neon([(-4.4, -.10, 2.2), (4.4, -.10, 2.2), (4.4, -.10, 11.0), (-4.4, -.10, 11.0), (-4.4, -.10, 2.2)], "pink", .08)]; aus("tafel_gross", ps, [s], True)
    a, s = schirm(2.4, 2.4, (0, 0, 3.0), dick=.16); aus("tafel_klein", a + [streben([(0, .1, 0), (0, .1, 1.8)], .10, Y("dunkel"), 10), rahmen(1.28, .02, 1.70, "tuerkis", .03, 0, -.04)], [s], True)
    ein("poller", [lathe("p", [(0, 0), (.20, 0), (.20, .75), (.14, .85), (0, .87)], Y("schwarz"), 14), torus("n", (0, 0, .62), .205, .025, NE("orange"), 18, 6)], True)
    # Neonschilder fuer Hauswaende
    ein("neon_herz", [q_((0, .10, -.8), (2., .08, 1.7), Y("schwarz"), .04), neon([(x * .055, -.02, z * .055 + .02) for x, z in [(16 * S(a) ** 3, 13 * C(a) - 5 * C(2 * a) - 2 * C(3 * a) - C(4 * a)) for a in np.linspace(0, math.tau, 33)]], "pink", .05)])
    ein("neon_blitz", [neon([(.3, 0, 1.3), (-.45, 0, .1), (.05, 0, .1), (-.3, 0, -1.2), (.55, 0, .35), (.05, 0, .35), (.3, 0, 1.3)], "gelb", .06)])
    ein("neon_ringe", [M(torus("t", (0, 0, 0), r_, .05, NE(c), 40, 6), Rx(PI / 2)) for r_, c in ((1.2, "tuerkis"), (.85, "violett"), (.5, "pink"))])
# ================================================================ Hochbahn
def bahn():
    L = 8.; tr = lambda x0, x1: [q_((0, s * .75, .30), (x1 - x0, .16, .16), Y("alu"), .02) for s in (-1, 1)] + [q_((0, 0, -.35), (x1 - x0, 2.6, .60), Y("grau"), .05)]
    ps = tr(-L / 2, L / 2) + [q_((x, 0, .24), (.30, 2.3, .10), Y("schwarz"), .02) for x in np.arange(-3.5, 4, 1.)] + [neon([(-L / 2, s * 1.33, -.05), (L / 2, s * 1.33, -.05)], "violett", .06) for s in (-1, 1)]
    ein("bahn_gleis", ps, True, ground=None); ein("bahn_pfeiler", [q_((0, 0, -.95), (1.0, 3.0, .6), Y("dunkel"), .08), q_((0, 0, -20.), (.8, .8, 19.1), Y("dunkel"), .10), rahmen(.52, 1.52, -.65, "tuerkis", .04), rahmen(.41, .41, -3., "tuerkis", .03), rahmen(.41, .41, -3.4, "tuerkis", .03)], True, ground=None)
    R_ = 6.; ps = []                                                                 # Kurve 90 Grad: von +x-Richtung nach -y (Mitte des Bogens in (0, -R))
    for (r0, r1, z0, z1, m) in ((R_ - 1.3, R_ + 1.3, -.35, .25, Y("grau")), (R_ - .83, R_ - .67, .30, .46, Y("alu")), (R_ + .67, R_ + .83, .30, .46, Y("alu"))):
        v = []; n = 12
        for k in range(n + 1): a = PI / 2 * k / n; v += [(S(a) * r, -R_ + C(a) * r, z) for r, z in ((r0, z0), (r1, z0), (r1, z1), (r0, z1))]
        ps.append(obj("b", v, [[4 * k + j, 4 * k + 4 + j, 4 * k + 4 + (j + 1) % 4, 4 * k + (j + 1) % 4] for k in range(n) for j in range(4)] + [[3, 2, 1, 0], [4 * n, 4 * n + 1, 4 * n + 2, 4 * n + 3]], m, False))
    ps += [neon([(S(a) * r, -R_ + C(a) * r, -.05) for a in np.linspace(0, PI / 2, 14)], "violett", .06) for r in (R_ - 1.33, R_ + 1.33)] + [M(q_((0, 0, .24), (.30, 2.3, .10), Y("schwarz"), .02), T(S(a) * R_, -R_ + C(a) * R_, 0) @ Rz(-a)) for a in np.linspace(.08, PI / 2 - .08, 9)]
    ein("bahn_kurve", ps, True, ground=None)
    def wagen(kopf):
        b, l, h = 2.5, 9.2, 2.9; ps = [q_((0, 0, .45), (l, b, h - .45), Y("weiss"), .30), q_((0, 0, .55), (l + .04, b + .04, .35), Y("violett"), .06), q_((0, 0, h - .04), (l - .5, b - .3, .10), Y("grau"), .03)] + [q_((0, s * (b / 2 - .02), 1.35), (l - 1.2, .10, .95), FA("c"), .02) for s in (-1, 1)] + [neon([(-l / 2 + .3, s * (b / 2 + .03), 1.12), (l / 2 - .3, s * (b / 2 + .03), 1.12)], "tuerkis", .04) for s in (-1, 1)] + [neon([(-l / 2 + .3, s * (b / 2 + .0), h - .32), (l / 2 - .3, s * (b / 2 + .0), h - .32)], "pink", .04) for s in (-1, 1)]
        ps += [q_((x, 0, .05), (1.6, 1.9, .45), Y("schwarz"), .08) for x in (-2.8, 2.8)] + [q_((x, s * (b / 2 + .01), .75), (.05, .05, 1.7), Y("dunkel"), 0) for x in (-1.6, -.4, .4, 1.6) for s in (-1, 1)] + [q_((l / 2 + .2, 0, .5), (.45, .5, .3), Y("dunkel"), .05)]
        if kopf: ps += [obj("na", [(-l / 2 + .3, -b / 2 + .1, .5), (-l / 2 + .3, b / 2 - .1, .5), (-l / 2 + .3, b / 2 - .1, h - .1), (-l / 2 + .3, -b / 2 + .1, h - .1), (-l / 2 - 1.3, -b / 2 + .4, .5), (-l / 2 - 1.3, b / 2 - .4, .5), (-l / 2 - .7, b / 2 - .4, 1.6), (-l / 2 - .7, -b / 2 + .4, 1.6)], [[0, 4, 5, 1][::-1], [3, 2, 6, 7], [4, 7, 6, 5], [0, 3, 7, 4], [1, 5, 6, 2]], Y("violett"), False), q_((-l / 2 - .62, 0, 1.55), (.5, b - 1.1, .9), Y("schwarz"), .10)] + [sphere("li", (-l / 2 - 1.18, s * .6, .85), .16, NE("weiss"), 12, 8) for s in (-1, 1)]
        return ps
    ein("bahn_wagen", wagen(False), False, ground=None); ein("bahn_kopf", wagen(True), False, ground=None)
    ein("bahnsteig", [q_((0, 0, -.4), (12, 5, .7), Y("grau"), .06), q_((0, -2.3, .28), (12, .35, .05), Y("gelb"), 0), neon([(-6, -2.52, .1), (6, -2.52, .1)], "pink", .06)] + [q_((x, 1.6, .3), (.25, .25, 3.2), Y("dunkel"), .04) for x in (-5, 0, 5)] + [q_((0, .9, 3.45), (12.4, 3.4, .18), Y("violett"), .05), neon([(-6.1, -.82, 3.55), (6.1, -.82, 3.55)], "tuerkis", .05), q_((0, 2.1, .3), (8, .12, 1.8), GLAS(), 0)], True, ground=None)
    a, s = schirm(2.6, 1.3, (0, 0, .65), dick=.14, art="schirm_breit"); aus("bahn_schild", a + [q_((0, .1, 1.35), (3.2, .3, .16), Y("dunkel"), .03)], [s], False, None)
    ein("bahn_tunnel", [q_((0, s * 2.6, -.6), (14, .7, 7.2), Y("schwarz"), .08) for s in (-1, 1)] + [q_((0, 0, 6.2), (14, 5.9, .6), Y("schwarz"), .08)] + [neon([(x, -2.22, 0), (x, -2.22, 6.1), (x, 2.22, 6.1), (x, 2.22, 0)], c, .06) for x, c in ((-6.5, "pink"), (-3.2, "violett"), (0, "tuerkis"), (3.2, "violett"), (6.5, "pink"))]
        + [q_((x, s * 3.02, -.4), (.42, .22, 6.7), Y("grau"), .05) for s in (-1, 1) for x in (-6.6, -3.3, 0, 3.3, 6.6)] + [neon([(-6.9, s * 3.05, z), (6.9, s * 3.05, z)], c, .05) for s in (-1, 1) for z, c in ((6.35, "pink"), (-.2, "tuerkis"))]
        + [neon([(x - .9 + k * .9 - .3, s * 2.99, 2.2), (x - .9 + k * .9 + .15, s * 2.99, 2.9), (x - .9 + k * .9 - .3, s * 2.99, 3.6)], "gelb", .045) for s in (-1, 1) for x in (-4.95, -1.65, 1.65, 4.95) for k in range(3)], True, ground=None)
# ================================================================ Datenbank
def mulde(c):
    """Griffmulde: liegt flach in der Front, steht nicht vor"""
    return [q_((0, -2.045, .30), (1.0, .06, .34), Y(c), .02)] + [q_((x, -2.055, z), (b, .07, h), Y("goldkontakt"), .012) for x, z, b, h in ((0, .27, 1.10, .05), (0, .62, 1.10, .05), (-.53, .30, .05, .34), (.53, .30, .05, .34))]
def datenbank():
    r = random.Random(6)
    for i, (h, ne) in enumerate(((5.4, "blau"), (7.4, "tuerkis"), (3.4, "gruen"))):   # Serverschraenke
        b, t = 4., 1.6; ps = [q_((0, 0, 0), (b, t, h), Y("schwarz"), .06), q_((0, 0, h - .02), (b - .2, t - .2, .06), Y("grau"), .02), rahmen(b / 2 + .02, t / 2 + .02, h - .16, ne, .035), rahmen(b / 2 + .02, t / 2 + .02, .22, ne, .035)]
        for s in (-1, 1):
            z = .4
            while z < h - .55:
                e = r.choice((.22, .22, .44)); a = r.random()
                for x in (-1., 1.):
                    ps.append(q_((x, s * (t / 2 + .015), z), (1.86, .07, e - .035), Y("dunkel" if a < .7 else "tief"), .012))
                    for k in range(4 if a < .7 else 2): ps.append(q_((x - .8 + k * .11, s * (t / 2 + .055), z + e * .4), (.055, .03, .055), LED(), 0))
                    if a > .82: ps.append(neon([(x - .2, s * (t / 2 + .055), z + e * .5), (x + .85, s * (t / 2 + .055), z + e * .5)], ne, .014, 4))
                z += e
        ein("rack%d" % i, ps, True, rays=8)
    # Riesiges Karteiregal: Rahmen mit Faechern; Schubladen sind eigene Modelle (3 breit, 1,7 hoch)
    B_, H_ = 13.6, 17.; ps = [q_((0, 2.1, 0), (B_, .4, H_), Y("tief"), .05)] + [q_((x, .1, 0), (.4, 4.2, H_), Y("tief"), .05) for x in (-6.6, -3.3, 0, 3.3, 6.6)] + [q_((0, .1, z), (B_, 4.2, .3), Y("tief"), .04) for z in (0, 2.1, 4.2, 6.3, 8.4, 10.5, 12.6, 14.7, 16.8)] + [neon([(-6.8, -2.02, z + .15), (6.8, -2.02, z + .15)], "blau", .04) for z in (4.2, 8.4, 12.6, 16.8)]
    ein("karteiregal", ps, True); f = Y("weiss")
    ps = [q_((0, 0, 0), (2.8, 4.0, 1.66), f, .06), q_((0, -2.02, .15), (2.5, .10, 1.36), Y("hell"), .04), q_((0, -2.10, .95), (1.3, .08, .45), Y("creme"), .03), *mulde("schwarz"), q_((0, 0, 1.62), (2.5, 3.6, .08), Y("hell"), .02)] + [q_((-1.0 + .25 * k, -.1, 1.66), (.05, 3.3, .02), Y("creme"), 0) for k in range(9)]; ein("schublade", ps, False, ground=None)
    # Fach, das nie aufgeht: fuellt die Oeffnung buendig aus, damit sich niemand in das Fach stellen kann
    ein("schublade_zu", [q_((0, 0, 0), (2.92, 4.0, 1.82), Y("grau"), .03), q_((0, -1.99, .17), (2.5, .06, 1.46), Y("tief"), .02), q_((0, -2.02, 1.02), (1.3, .05, .45), Y("creme"), .02)] + mulde("schwarz"), False, ground=None)
    ein("presse", [q_((0, 0, 0), (3.6, 3.6, .5), Y("gelb"), .06), q_((0, 0, .48), (3.4, 3.4, 1.3), Y("dunkel"), .10), lathe("ko", [(.7, 1.7), (.7, 9.), (0, 9.)], Y("alu"), 20)] + [obj("st", [(x, -1.81, .02), (x + .3, -1.81, .02), (x + .6, -1.81, .48), (x + .3, -1.81, .48)], [[0, 1, 2, 3]], Y("schwarz"), False) for x in np.arange(-1.7, 1.3, .6)], False, ground=None)
    ein("presse_rahmen", [q_((s * 2.1, 0, 0), (.4, 1.2, 8.), Y("grau"), .06) for s in (-1, 1)] + [q_((0, 0, 7.6), (4.8, 1.8, 1.), Y("grau"), .10), neon([(-2.3, -.92, 8.1), (2.3, -.92, 8.1)], "rot", .06)], True)
    # Tresor mit Tastenfeld
    ps = [q_((0, 0, 0), (5., 3., 5.), Y("dunkel"), .20), q_((0, -1.45, .5), (4., .25, 4.), Y("grau"), .10)] + [torus("t", (0, 0, 0), .9, .09, Y("goldkontakt"), 32, 8)] + [tube("sp", [(0, 0, 0), (C(a) * .9, S(a) * .9, 0)], .06, Y("goldkontakt"), 8) for a in (0, math.tau / 3, 2 * math.tau / 3)]; ps[2:] = [M(q, T(0, -1.78, 2.5) @ Rx(PI / 2)) for q in ps[2:]]; tu = join([q_((0, 0, 0), (4., .3, 4.), Y("grau"), .10)] + ps[2:], "tuer"); M(tu, T(0, 0, 0))
    ein("tresor", [q_((s * 2.25, 0, 0), (.5, 3., 5.), Y("dunkel"), .10) for s in (-1, 1)] + [q_((0, 0, 4.5), (5., 3., .5), Y("dunkel"), .10), q_((0, 1.3, 0), (5., .4, 5.), Y("dunkel"), .10), q_((0, 0, 0), (5., 3., .3), Y("dunkel"), .08), neon([(-2.02, -1.52, .3), (-2.02, -1.52, 4.52), (2.02, -1.52, 4.52), (2.02, -1.52, .3)], "gelb", .05)], True)
    d = [q_((0, 0, .32), (3.95, .32, 4.15), Y("grau"), .08)] + [M(q, T(0, -.24, 2.4) @ Rx(PI / 2)) for q in [torus("t", (0, 0, .1), .9, .09, Y("goldkontakt"), 32, 8), lathe("na", [(0, 0), (.3, 0), (.3, .16), (0, .2)], Y("goldkontakt"), 18)] + [tube("sp", [(0, 0, .1), (C(a) * .9, S(a) * .9, .1)], .06, Y("goldkontakt"), 8) for a in (0, math.tau / 3, 2 * math.tau / 3)]]; ein("tresor_tuer", d, True, ground=None)
    ein("laser_pfosten", [q_((0, 0, 0), (.7, .7, .3), Y("gelb"), .05), q_((0, 0, .3), (.44, .44, 4.2), Y("schwarz"), .05), q_((0, 0, 4.4), (.6, .6, .25), Y("gelb"), .05), neon([(0, -.24, .5), (0, -.24, 4.3)], "rot", .03), neon([(0, .24, .5), (0, .24, 4.3)], "rot", .03)], True)
    ein("laser_schlitten", [q_((0, 0, -.2), (.6, .6, .4), Y("gelb"), .06), sphere("l", (0, 0, 0), .20, NE("rot"), 12, 8)], False, ground=None)
    ein("laser_nabe", [lathe("n", [(0, 0), (.8, 0), (.8, .2), (.5, .5), (.5, 1.0), (.62, 1.1), (.62, 1.5), (.3, 1.7), (0, 1.7)], Y("gelb"), 24), torus("t", (0, 0, 1.3), .63, .05, NE("rot"), 28, 6)], False)
    for i, (b, c) in enumerate((("A", "rot"), ("M", "gruen"), ("Z", "blau"))):
        ps = [q_((0, 0, 0), (1.9, 1.9, 1.9), Y(c), .10)] + [w for z in (0., 1.72) for w in ring4(1.98, 1.98, .20, 0, 0, z, "dunkel", .18)] + [M(schrift(b, 1.5, Y("weiss"), .03, 0, "CourierPrime"), Rz(k * PI / 2) @ T(0, -.97, .95)) for k in range(4)] + [M(schrift(b, 1.3, Y("weiss"), .02, 0, "CourierPrime"), T(0, 0, 1.91) @ Rx(-PI / 2))]; ein("kartei_%s" % b.lower(), ps, False)
        ps = [q_((0, 0, 0), (2.5, 2.5, .12), Y("schwarz"), .04), M(schrift(b, 1.6, NE(c), .02), T(0, 0, .12) @ Rx(-PI / 2)), rahmen(1.15, 1.15, .13, c, .04)]; ein("feld_%s" % b.lower(), ps, False)
    a, s = schirm(1.7, 1.7, (0, -.35, 2.2), 0, .12); aus("ziffernschirm", a + [q_((0, 0, 0), (1.0, .9, .25), Y("grau"), .05), q_((0, .0, .2), (.3, .3, 1.4), Y("dunkel"), .04)], [s], True)
    ein("steckkarte", [q_((0, 0, 0), (3.0, .3, .5), Y("schwarz"), .04), q_((0, 0, .4), (3.4, .14, 2.2), Y("platine"), .02)] + chip((0, 0, 0), .01, .01, .01, 1) + [q_((x, -.12, 1.2), (.7, .16, .7), Y("schwarz"), .03) for x in (-1., 0., 1.)] + [q_((-1.4 + .2 * k, -.08, .42), (.12, .03, .25), Y("goldkontakt"), 0) for k in range(15)], True)

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
