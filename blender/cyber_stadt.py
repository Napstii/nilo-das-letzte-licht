"""Electri*CITY: Haeuser aus Bauteilen.  blender -b --python cyber_stadt.py -- <gruppe...>"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cyber_teile import *

# ---------------------------------------------------------------- Kondensatoren: runde Haeuser, Dach aus Alu mit Kreuzkerbe
def elko():
    for i, (h, c, ne) in enumerate(((12., "blau", "tuerkis"), (17., "violett", "pink"))):
        r = 4.5; F0 = lambda z0, z1: lathe("w", [(r - .2, z0), (r - .2, z1)], FA("rund"), 48)
        ps = [lathe("so", [(0, 0), (r + .35, 0), (r + .4, .1), (r + .4, .7), (r + .2, .9), (0, .9)], Y("schwarz"), 48), F0(.9, h - 1.2)]
        ps += [lathe("ma", [(r - .21, z), (r + .02, z), (r + .08, z + .08), (r + .08, z + .92), (r + .02, z + 1.), (r - .21, z + 1.)], Y(c), 48) for z in np.arange(4, h - 2, 5.)] + [torus("ne", (0, 0, z + .5), r + .09, .05, NE(ne), 64, 6) for z in np.arange(4, h - 2, 5.)]
        ps += [lathe("ho", [(r - .2, h - 1.4), (r + .10, h - 1.35), (r + .16, h - 1.2), (r + .16, h - .2), (r + .05, h + .05), (r - .15, h + .22), (r - .42, h + .22), (r - .55, h + .02), (r - .55, h), (0, h)], Y("alu"), 48)]
        ps += [q_((0, 0, h - .005), (6.6, .14, .02), Y("schwarz"), 0), q_((0, 0, h - .005), (.14, 6.6, .02), Y("schwarz"), 0)]
        a0 = 1.15                                                                   # der helle Streifen mit den Minuszeichen
        v = [(C(a) * (r + .10), S(a) * (r + .10), z) for z in (1., h - 1.5) for a in np.linspace(a0, a0 + .75, 9)]; ps.append(obj("st", v, [[k, k + 1, k + 10, k + 9] for k in range(8)], Y("creme")))
        for z in np.arange(2.4, h - 2.2, 2.2): v = [(C(a) * (r + .125), S(a) * (r + .125), zz) for zz in (z, z + .28) for a in np.linspace(a0 + .16, a0 + .59, 7)]; ps.append(obj("mi", v, [[k, k + 1, k + 8, k + 7] for k in range(6)], Y("schwarz")))
        ps += tuer(0, -r + .02, 0, 1.8, 2.5, ne); sp, s = schirm(2.6, 2.6, (0, -r - .28, 5.6 if i else 6.3)); aus("haus_elko%d" % i, ps + sp, [s])
# ---------------------------------------------------------------- Speicherriegel als Hochhaeuser
def ram():
    for i, (hs, cs) in enumerate((((10., 14., 18.), ("platine", "tief", "platine")), ((22., 27.), ("violett", "tief")))):
        ps, sc = [], []; r = random.Random(3 + i)
        for k, h in enumerate(hs):
            y = (k - (len(hs) - 1) / 2) * 4.2; b = 13.; ps += [q_((0, y, 0), (b, 1.3, h - .03), Y(cs[k]), .08), q_((0, y, 0), (b + .8, 2.6, 1.5), Y("schwarz"), .12)] + [q_((s * (b / 2 + .55), y, .2), (.7, 1.7, 3.2), Y("weiss"), .10) for s in (-1, 1)]
            ps += [q_((-b / 2 + .35 + j * .5, y + s * .66, 1.5), (.30, .05, 1.0), Y("goldkontakt"), 0) for j in range(25) if j != 10 for s in (-1, 1)]
            z = 3.2
            while z < h - 2.2:                                                      # Speicherbausteine sind Stockwerke mit Fenstern
                for j in range(4):
                    x = -b / 2 + 1.75 + j * 3.17
                    for s in (-1, 1): ps += [q_((x, y + s * 1.0, z), (2.7, .8, 1.9), FA("e"), .05), q_((x, y + s * 1.0, z + 1.88), (2.72, .82, .08), Y("dunkel"), .02)]
                    if r.random() < .5: ps += [q_((x + 1.5, y - .72, z + .3 + .3 * q), (.12, .10, .12), LED(), 0) for q in range(4)]
                z += 2.7
            ps += [neon([(-b / 2, y - .68, h - .5), (b / 2, y - .68, h - .5)], ("gruen", "tuerkis", "violett")[(k + i) % 3], .05), neon([(-b / 2, y + .68, h - .5), (b / 2, y + .68, h - .5)], ("gruen", "tuerkis", "violett")[(k + i) % 3], .05)]
            ps += [q_((0, y, h - .06), (b - .2, 2.6, .16), Y("dunkel"), .04)]        # Laufsteg auf der Oberkante
        ps += tuer(0, -4.2 * (len(hs) - 1) / 2 - 1.34, 0, 2., 2.2, "gruen"); aus("haus_ram%d" % i, ps, sc)
# ---------------------------------------------------------------- Chipstapel: drei Bausteine uebereinander, jeder kleiner
def stapelhaus():
    ps = []; z = 0
    for k, (b, h, fa, ne) in enumerate(((16.5, 6., "e", "gruen"), (12., 5., "e", "orange"), (7.5, 5., "e", "gruen"))):
        ps += [q_((0, 0, z + .5), (b, b, h - .8), FA(fa), 0), q_((0, 0, z + h - .6), (b + .3, b + .3, .6), Y("schwarz"), .12), q_((0, 0, z + .3), (b + .3, b + .3, .9), Y("schwarz"), .12), rahmen(b / 2 + .17, b / 2 + .17, z + h - .3, ne, .05)]
        n = int(b / 1.5)
        for s in range(4):
            for i in range(n): u = (i - (n - 1) / 2) * 1.45; ps += [M(q, Rz(s * PI / 2)) for q in (q_((u, -b / 2 - .28, z + h * .45), (.5, .75, .14), Y("goldkontakt"), .02), q_((u, -b / 2 - .62, z), (.5, .14, h * .45 + .1), Y("goldkontakt"), .02), q_((u, -b / 2 - .85, z), (.5, .5, .10), Y("goldkontakt"), .02))]
        z += h
    ps += tuer(0, -8.2, 0, 2.4, 2.8, "gruen") + dachkram(-3.2, 3.2, -3.2, 3.2, z, 4, 4, [(-3.2, -3.2, 0.2, .4)]) + [lathe("kn", [(0, 0), (.42, 0), (.42, .03), (0, .03)], Y("weiss"), 20, (-2.6, -2.6, z))]
    sp, s = schirm(4.4, 4.4, (0, -6.35, 8.4)); aus("haus_chip", ps + sp, [s])
# ---------------------------------------------------------------- Kuehlkoerper
def kuehler():
    b = 12.; ps = turm(b, b, 7., "a", neon_="tuerkis", sims=99, bruest=.1) + [q_((0, 0, 7.), (b + .2, b + .2, .9), Y("alu"), .10)]
    ps += [q_(((i - 6) * .92, 0, 7.8), (.26, b - .2, 5.2 + (0. if i % 2 else .8)), Y("alu"), .03) for i in range(13)]
    ps += [tube("hp", [(s * 4.6, -b / 2 - .35, 1.), (s * 4.6, -b / 2 - .35, 9.8), (s * 4.2, -b / 2 - .35, 10.4), (s * 2., -b / 2 - .35, 10.4), (s * 1.5, -b / 2 - .35, 9.9), (s * 1.5, -b / 2 - .35, 7.4)], .24, Y("kupfer"), 12) for s in (-1, 1)] + tuer(0, -b / 2, 0, 2.4, 2.6, "orange")
    aus("haus_kuehler", ps, [])
# ---------------------------------------------------------------- Wolkenkratzer
def turm_a():
    ps = turm(12, 12, 24, "a", neon_="tuerkis") + turm(9, 9, 12, "a", z=24, neon_="tuerkis") + turm(4.5, 6, 6, "c", z=36, neon_="pink", sims=99)
    for s in range(4):
        for u in (-3., 3.): ps += [M(q, Rz(s * PI / 2)) for q in (q_((u, -6.18, 2.5), (.30, .36, 21.5), Y("dunkel"), .04), neon([(u, -6.40, 3), (u, -6.40, 23.6)], "violett", .06))]
    ps += antenne((0, 0, 42), 7.) + [sphere("kl", (0, 0, 42.2), .7, Y("alu"), 16, 10)] + dachkram(-5.6, 5.6, -5.6, 5.6, 24, 8, 3, [(-4.6, -4.6, 4.6, 4.6)]) + tuer(0, -6, 0, 2.6, 2.8, "tuerkis")
    a, s1 = schirm(5.4, 5.4, (0, -6.45, 13.)); b, s2 = schirm(5.4, 5.4, (6.45, 0, 17.), PI / 2); aus("haus_turm0", ps + a + b, [s1, s2])
def turm_b():
    ps = turm(9, 12, 30, "b", neon_="pink", ecke="violett") + turm(6, 9, 20, "b", x=7.4, y=1.5, neon_="pink", ecke="violett") + dachkram(-4.2, 4.2, -5.6, 5.6, 30, 11, 6) + tuer(0, -6, 0, 2.2, 2.6, "pink")
    for z in np.arange(6, 28, 4): ps += [q_((-4.9, -1.5, z), (1.3, 4.4, .18), Y("dunkel"), .04), streben([(-5.5, -3.6, z + .1), (-5.5, -3.6, z + 1.), (-5.5, .6, z + 1.), (-5.5, .6, z + .1)], .04, Y("alu"), 6), streben([(-5.5, -3.6, z + .55), (-5.5, .6, z + .55)], .03, Y("alu"), 5), q_((-5.1, -2.6, z + .18), (.5, .5, .4), Y("orange"), .08), sphere("pf", (-5.1, -2.6, z + .8), .36, Y("gruen"), 8, 6)]
    sp = [q_((-4.75, 3.8, 9), (.6, 2.2, 14), Y("schwarz"), .06)]; bu = [M(schrift(ch, 1.9, NE("pink"), .05, 0, "Bungee"), T(-5.12, 3.8, 21.4 - 2.2 * i) @ Rz(-PI / 2)) for i, ch in enumerate("HOTEL")]
    a, s1 = schirm(4.6, 4.6, (0, -6.4, 22.)); aus("haus_turm1", ps + sp + bu + a, [s1])
def turm_c():
    """runder Doppelturm mit Bruecke"""
    ps = []
    for x, h, ne in ((-3.6, 38., "violett"), (3.6, 30., "tuerkis")):
        r = 3.; ps += [lathe("w", [(r, 0), (r, h)], FA("f"), 40, (x, 0, 0)), lathe("d", [(r + .1, h - .6), (r + .3, h - .4), (r + .3, h + .3), (r + .05, h + .3), (r + .02, h), (0, h)], Y("dunkel"), 40, (x, 0, 0)), torus("n", (x, 0, h - .05), r + .31, .05, NE(ne), 48, 6)]
        ps += [lathe("s", [(r - .05, z), (r + .22, z + .05), (r + .22, z + .35), (r - .05, z + .4)], Y("dunkel"), 40, (x, 0, 0)) for z in np.arange(8, h - 2, 8)] + [neon([(x + C(a) * (r + .12 + .0), S(a) * (r + .12), z) for z in (1, h - 1) for _ in (0,)], ne, .05) for a in (PI / 4, 3 * PI / 4, 5 * PI / 4, 7 * PI / 4)]
    ps += [q_((0, 0, 20), (4.4, 2.6, 3.), FA("c"), 0), q_((0, 0, 19.8), (4.6, 2.9, .3), Y("dunkel"), .04), q_((0, 0, 22.9), (4.6, 2.9, .3), Y("dunkel"), .04)] + tuer(-3.6, -3., 0, 1.8, 2.6, "violett") + antenne((-3.6, 0, 38), 5., "pink") + schuessel((3.6, 0, 30), 1.4, .6); aus("haus_turm2", ps, [])
def stecker():
    """USB-Stecker, der hochkant in der Stadt steckt"""
    b, t, h = 12., 6., 20.; ps = [q_((0, 0, 0), (b + 2, t + 2, 5.), Y("weiss"), .5), q_((0, 0, 5), (b + .6, t + .6, .5), Y("grau"), .08), q_((0, 0, 5.4), (b, t, h - 5.4), Y("alu"), .22), rahmen(b / 2 + 1.03, t / 2 + 1.03, 3.6, "blau", .06), q_((0, 0, h - .03), (b - 1., t - 1., .06), Y("schwarz"), 0), q_((0, 1.2, h - .5), (b - 1.4, 1.6, .75), Y("blau"), .05)]
    for s in (-1, 1):
        for x in (-2.8, 2.8): ps += [q_((x, s * (t / 2 + .0), 14.), (2.6, .12, 2.6), Y("schwarz"), .03), q_((x, s * (t / 2 + .04), 14.2), (2.2, .10, 2.2), NE("orange"), .02)]
        ps += [q_((x, s * (t / 2 + .02), 7.), (.9, .10, 5.), FA("e"), 0) for x in (-4.5, -1.5, 1.5, 4.5)]
    ps += tuer(0, -t / 2 - 1., 0, 2.2, 2.6, "blau"); aus("haus_stecker", ps, [])
# ---------------------------------------------------------------- Ladenzeile
def laeden():
    for i, (c, ne, w, fo, gr) in enumerate((("violett", "gelb", "Strom-Imbiss", "Pacifico", .98), ("tief", "pink", "Kabelsalat", "Lobster", 1.15), ("platine", "gruen", "PIXEL & CO", "PressStart2P", .66))):
        ps = [q_((0, 0, 0), (12, 6, 5.6), Y(c), .10), q_((0, 0, 5.4), (12.4, 6.4, .45), Y("dunkel"), .06), rahmen(6.22, 3.22, 5.62, ne, .05), q_((0, -.0, 5.84), (11.6, 5.6, .04), Y("grau"), 0)]
        ps += [q_((-3.2, -3.02, .7), (4.6, .10, 2.6), Y("schwarz"), .03), q_((-3.2, -3.05, .8), (4.4, .08, 2.4), FA("c"), 0), q_((3.4, -3.02, .7), (4.2, .10, 2.6), Y("schwarz"), .03), q_((3.4, -3.05, .8), (4.0, .08, 2.4), FA("c"), 0)] + tuer(.2, -3., 0, 1.5, 2.5, ne)
        for s in range(9):                                                          # Markise
            for x0 in (-5.6, 1.4): x = x0 + s * .5; ps.append(obj("mk", [(x, -3.0, 4.2), (x + .5, -3.0, 4.2), (x + .5, -4.3, 3.6), (x, -4.3, 3.6), (x, -4.32, 3.35), (x + .5, -4.32, 3.35)], [[0, 3, 2, 1], [3, 4, 5, 2]], Y("weiss" if s % 2 else ("orange", "pink", "tuerkis")[i]), False))
        [mod(o, "SOLIDIFY", thickness=.03) for o in ps if o.name.startswith("mk")]
        ps += [q_((0, -3.25, 4.4), (8.6, .3, 1.15), Y("schwarz"), .05), M(schrift(w, gr, NE(ne), .05, 0, fo), T(0, -3.45, 4.97)), neon([(-4.2, -3.43, 4.46), (4.2, -3.43, 4.46), (4.2, -3.43, 5.48), (-4.2, -3.43, 5.48), (-4.2, -3.43, 4.46)], ne, .035)] + dachkram(-5.4, 5.4, -2.6, 2.6, 5.86, 20 + i, 3); aus("laden_%d" % i, ps, [])
# ---------------------------------------------------------------- Spielhalle: begehbar, auf dem Dach ein riesiger Steuerknueppel
def spielhalle():
    B_, T_, H_ = 20., 24., 9.; w = .6; ps = [q_((0, T_ / 2 - w / 2, 0), (B_, w, H_), FA("b"), 0), q_((0, 0, H_ - .5), (B_ + .5, T_ + .5, .9), Y("violett"), .10)] + [q_((s * (B_ / 2 - w / 2), 0, 0), (w, T_, H_), FA("b"), 0) for s in (-1, 1)] + [q_((s * 7.23, -T_ / 2 + w / 2, 0), (5.7, w + .08, H_), Y("violett"), .05) for s in (-1, 1)] + [q_((0, -T_ / 2 + w / 2, 5.4), (9.2, w, H_ - 5.4), Y("violett"), .05)]
    ps += [q_((0, .0, -.02), (B_ - 1.2, T_ - .2, .05), Y("tief"), 0)]; n = 9
    for i in range(n):                                                              # Boden aus Leuchtfliesen
        for j in range(11): x, y = (i - 4) * 2.05, (j - 5) * 2.05; ps.append(q_((x, y, .02), (1.9, 1.9, .05), Y(("schwarz", "tief")[(i + j) % 2]), .02)); (i + j) % 4 == 0 and ps.append(rahmen(.80, .80, .072, ("pink", "tuerkis", "gelb")[(i + 2 * j) % 3], .022, x, y))
    ps += [neon([(s * (B_ / 2 - .7), -T_ / 2 + 1, z), (s * (B_ / 2 - .7), T_ / 2 - .8, z)], c, .06) for s in (-1, 1) for z, c in ((6.6, "pink"), (7.0, "tuerkis"), (.35, "violett"))] + [neon([(-B_ / 2 + 1, T_ / 2 - .7, z), (B_ / 2 - 1, T_ / 2 - .7, z)], c, .06) for z, c in ((6.6, "pink"), (7.0, "tuerkis"), (.35, "violett"))]
    # Vordach mit Lauflicht und Schrift
    y = -T_ / 2; ps += [q_((0, y - 1.1, 5.4), (13., 2.6, 1.0), Y("schwarz"), .12), q_((0, y - 2.2, 6.3), (15., .7, 3.4), Y("schwarz"), .16)] + [M(schrift("SPIELHALLE", 1.75, NE("pink"), .08, 0, "PressStart2P"), T(0, y - 2.62, 8.05)), neon([(-7.2, y - 2.6, 6.5), (7.2, y - 2.6, 6.5), (7.2, y - 2.6, 9.5), (-7.2, y - 2.6, 9.5), (-7.2, y - 2.6, 6.5)], "tuerkis", .07)]
    la = [sphere("b", (x, y - 2.44, 5.9), .13, L_("gelb" if k % 2 else "warm"), 8, 6) for k, x in enumerate(np.linspace(-6.2, 6.2, 22))]
    ps += [neon([(s * 4.9, y - .05, 0), (s * 4.9, y - .05, 5.4)], "tuerkis", .08) for s in (-1, 1)]
    a, s1 = schirm(4., 4., (-7.2, y - .12, 3.6)); b, s2 = schirm(4., 4., (7.2, y - .12, 3.6))
    # Steuerknueppel und Knoepfe auf dem Dach
    ps += [lathe("st", [(0, 0), (3.6, 0), (3.6, .3), (3.0, .8), (1.4, 1.2), (.9, 1.5), (0, 1.5)], Y("schwarz"), 40, (-4.5, 2., H_ + .4)), tube("st2", [(-4.5, 2., H_ + 1.6), (-3.7, 1.7, H_ + 6.2)], .42, Y("alu"), 16), sphere("ku", (-3.55, 1.65, H_ + 7.2), 1.7, Y("rot"), 32, 20)]
    for x, yy, c in ((3.4, -2., "gelb"), (6.8, .6, "tuerkis"), (3.6, 4.4, "gruen")): ps += [lathe("kr", [(0, 0), (1.5, 0), (1.5, .35), (1.3, .45), (0, .45)], Y("schwarz"), 32, (x, yy, H_ + .4)), lathe("kn", [(0, .4), (1.18, .4), (1.18, .95), (1.05, 1.10), (0, 1.14)], Y(c), 32, (x, yy, H_ + .4)), torus("kn", (x, yy, H_ + .86), 1.42, .05, NE(c if c != "tuerkis" else "tuerkis"), 32, 6)]
    aus("haus_spielhalle", ps + a + b, [s1, s2], lampen=la)
def automat():
    """Spielautomat, 3,2 m hoch; davor ein Tritt"""
    prof = [(-.55, 0), (.75, 0), (.75, 3.2), (-.45, 3.2), (-.72, 2.95), (-.62, 2.55), (-.10, 2.40), (.06, 1.55), (-.35, 1.35), (-.85, 1.18), (-.85, 1.0), (-.55, .85)]
    for i, (c, ne) in enumerate((("blau", "gelb"), ("violett", "tuerkis"), ("rot", "orange"), ("gruen", "pink"))):
        ps = []
        for s in (-1, 1): o = obj("sw", [(s * 1.0, y, z) for y, z in prof] + [(s * .90, y, z) for y, z in prof], [list(range(12)) if s < 0 else list(range(12))[::-1], list(range(12, 24))[::-1] if s < 0 else list(range(12, 24))] + [[k, (k + 1) % 12, (k + 1) % 12 + 12, k + 12][::1 if s > 0 else -1] for k in range(12)], Y(c), False); ps.append(o); ps.append(neon([(s * 1.0, y - .012, z) for y, z in prof[2:12]], ne, .028))
        ps += [obj("in", [(x, y, z) for x in (-.9, .9) for y, z in prof], [[k, (k + 1) % 12, (k + 1) % 12 + 12, k + 12] for k in range(12)], Y("schwarz"), False), q_((0, -1.2, 0), (2.0, 1.2, .22), Y("schwarz"), .05), rahmen(.95, .55, .23, ne, .03, 0, -1.2)]
        ps += [tube("j", [(-.45, -.55, 1.26), (-.45, -.58, 1.55)], .03, Y("alu"), 8), sphere("jk", (-.45, -.58, 1.60), .09, Y("rot"), 14, 10)] + [lathe("bk", [(0, 0), (.075, 0), (.075, .05), (0, .06)], Y(q), 14, (.1 + .2 * k, -.60 + .06 * (k % 2), 1.27)) for k, q in enumerate(("gelb", "tuerkis", "weiss"))] + [q_((s * .25, -.58, .35), (.22, .06, .30), Y("dunkel"), .02) for s in (-1, 1)] + [q_((s * .25, -.62, .5), (.03, .03, .12), NE("rot"), 0) for s in (-1, 1)]
        a, s1 = schirm(1.60, .80, (0, -.03 + .0, 1.98), 0, -.19, dick=.04, art="schirm_breit"); b, s2 = schirm(1.68, .42, (0, -.70, 2.75), 0, .22, dick=.04, art="schirm_druck"); aus("automat%d" % i, ps + a[1:] + b[1:], [s1, s2], dist=.5)

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
