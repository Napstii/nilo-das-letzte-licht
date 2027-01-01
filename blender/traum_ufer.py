"""Schlummerland, Kissenufer und Schafweide: Laden, Kampfbett, Sandmannkiste, Zaehlbude, Wegweiser.  blender -b --python traum_ufer.py -- laden kampf kiste ...   Vorn = -y"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_stoff import *
import traum_teile as tt
NATUR = lambda: lack("natur")
def brett(c, s, m, b=.035): return q_((c[0], c[1], c[2] - s[2] / 2), s, m, b)      # q_ misst z von unten, hier zaehlt die Mitte
def schild(t, w, h, p, farbe="blau", tinte="creme", font="Pacifico", gr=None, yaw=0.):
    """Holzschild mit runden Ecken, Rahmen und erhabener Schrift, schaut nach -y"""
    ps = [obj("sb", [(x, y_, z) for y_ in (-.05, .05) for x, z in umriss(w, h, 7., 40)], [list(range(40)), list(range(40, 80))[::-1]] + [(i, i + 40, (i + 1) % 40 + 40, (i + 1) % 40) for i in range(40)], lack(farbe))]; mod(ps[0], "BEVEL", width=.02, segments=2, limit_method="ANGLE")
    ps.append(ring_([(x, -.055, z) for x, z in umriss(w - .10, h - .10, 7., 40)], .018, lack("gelb"), 5)); o = schrift(t, gr or h * .52, lack(tinte), .018, .004, font); ps.append(M(o, T(0, -.06, 0))); [M(q, T(*p) @ Rz(yaw)) for q in ps]; return ps
def rolle(p, r, l, m, yaw=0.):
    """aufgerollte Decke mit Band"""
    sp = [((.03 + r * a / 22.) * C(a), (.03 + r * a / 22.) * S(a)) for a in np.linspace(0, 22, 90)]; o = netzgitter(89, 2, lambda u, v: (l * (v - .5), sp[min(89, round(u * 89))][0], sp[min(89, round(u * 89))][1] + r), m); mod(o, "SOLIDIFY", thickness=.022, offset=0.)
    k = [M(torus("bd", (0, 0, 0), r + .025, .018, D("rosa_satin"), 28, 6), T(s * l * .28, 0, r) @ Ry(PI / 2)) for s in (-1, 1)]; ps = [o, sphere("in", (0, 0, r), (l * .485, r * .96, r * .96), m, 20, 14)] + k; [M(q, T(*p) @ Rz(yaw)) for q in ps]; return ps
def laden():
    ps = []; B, TI, HO = 5.0, 3.0, 4.05
    for x in (-B / 2, B / 2):
        for y_ in (-TI / 2, TI / 2): ps += pfosten_((x, y_, 0), HO + (.25 if y_ > 0 else 0), .15, lack("blau"), BR())
    ps += [brett((0, TI / 2, 1.9), (B, .10, 3.3), D("holzgelb")), brett((-B / 2, .10, 1.55), (.10, TI - .4, 2.5), D("holzgelb")), brett((B / 2, .10, 1.55), (.10, TI - .4, 2.5), D("holzgelb")), brett((0, 0, .14), (B - .1, TI - .1, .28), NATUR())]
    ps += [tube("ri", [(x, TI / 2 - .06, .3), (x, TI / 2 - .06, 3.5)], .014, D("holzdunkel"), 6) for x in np.arange(-2., 2.1, .5)]
    # Theke: Bettkasten mit Schubladen, darauf eine duenne Matratze
    ps.append(brett((.0, -TI / 2 + .18, .60), (B - .25, .62, .80), lack("blau")))
    for i in range(4): x = -1.75 + i * 1.166; ps += [brett((x, -TI / 2 - .145, .58), (1.04, .05, .56), lack("gelb")), M(knauf((0, 0, 0), .055, BR())[0], T(x, -TI / 2 - .17, .60) @ Rx(PI / 2))]
    ps += matratze((0, -TI / 2 + .17, 1.0), B - .16, .82, .16, D("rosa_streif"), D("creme"), D("rosa_satin"), None, 9., .05, 60, .02)
    # Regal: Kissen, Deckenrollen, Naehgarn
    for z in (1.25, 2.15, 3.02): ps += [brett((0, TI / 2 - .38, z), (B - .3, .62, .07), lack("blau"))]
    F = ("mint_karo", "gelb_punkt", "rosa_blume", "himmel_streif", "lila_stern", "koralle_punkt")
    for i in range(4): ps += kissen((-1.75 + i * 1.12, TI / 2 - .40, 1.29 + .02), .94, .56, .40, D(F[i]), D("creme"), i, .8, 10) + (kissen((-1.75 + i * 1.12, TI / 2 - .40, 1.62), .86, .52, .34, D(F[(i + 3) % 6]), D("creme"), i + 9, .8, 10) if i != 2 else [])
    for i in range(5): ps += rolle((-1.9 + i * .95, TI / 2 - .38, 2.19), .19 + .02 * (i % 2), .80, D(F[(i * 2 + 1) % 6]), PI / 2 * 0)
    for i in range(6): ps += [M(q, T(-1.9 + i * .74, TI / 2 - .38, 3.055)) for q in garn_(("koralle", "blau", "gelb", "mint", "lila", "rosa")[i], .17, .44)]
    # Obergeschoss: eine richtige Matratze mit Kissen, davor die Leiter
    ps += [brett((0, 0, HO - .55), (B + .1, TI + .1, .12), lack("blau"))] + matratze((0, 0, HO - .49), B - .25, TI - .25, .42, D("creme_blume"), D("drillich"), D("blau"), None, 9., .10, 60, .04)
    ps += kissen((-1.35, .35, HO - .08), 1.7, 1.35, .60, D("lila_stern"), D("gold_satin"), 4, 1., 14) + kissen((.55, .45, HO - .08), 1.6, 1.25, .56, D("mint_punkt"), D("creme"), 5, 1., 14, Rz(.2)) + kissen((-.45, .3, HO + .42), 1.4, 1.1, .50, D("koralle_karo"), D("creme"), 6, 1., 12, Rz(-.25))
    for x in (1.72, 2.22): ps.append(tube("le", [(x, -TI / 2 - .20, 1.18), (x, -TI / 2 - .02, HO + .20)], .045, lack("rot"), 8))
    for i in range(6): z = 1.45 + i * .46; ps.append(tube("sp", [(1.72, -TI / 2 - .20 + (z - 1.18) * .06, z), (2.22, -TI / 2 - .20 + (z - 1.18) * .06, z)], .034, lack("gelb"), 8))
    # Vordach aus einer Steppdecke, Troddeln, Ladenschild
    FF = lambda u, v: ((2 * u - 1) * (B / 2 + .15) - .0, -TI / 2 + .04 - v * 1.25, HO - .72 - v * .62 - .10 * S(PI * u) * v - .05 * abs(S(u * PI * 4)) * v)
    ps.append(tuch(FF, 40, 8, D("koralle_streif"), .07)); ps += [q for i in range(9) for q in quaste((lambda p: (p[0], p[1], p[2] - .03))(FF(i / 8, 1.)), .22, D("gelb_satin"), .055)]
    for s in (-1, 1): ps.append(tube("st", [(s * (B / 2 - .05), -TI / 2, HO - 1.35), (s * (B / 2 - .05), -TI / 2 - 1.20, HO - 1.38)], .04, BR(), 8))
    ps += schild("Bettwaren Plumeau", 3.9, .74, (0, -TI / 2 - .10, HO + .52), "blau", "creme", "Pacifico", .46); ps += [tube("sk", [(s * 1.6, -TI / 2 - .02, HO + .0), (s * 1.6, -TI / 2 - .06, HO + .40)], .035, BR(), 8) for s in (-1, 1)]
    ps += [tube("la", [(0, -.4, HO - .62), (0, -.4, HO - 1.0)], .015, D("holzdunkel"), 6), lathe("sc", [(.07, .22), (.30, 0), (.28, 0), (.05, .20)], D("gelb_karo"), 22, (0, -.4, HO - 1.22)), sphere("bi", (0, -.4, HO - 1.18), .10, D("leucht"), 14, 10)]
    fertig("laden_traum", ps, True, (), 1.6, 14, 0.)
    # Matte aus Haekelringen, Korb mit Flicken, Muetzenstaender
    reset(); ps = [torus("mr", (0, 0, .03), r, .062, D(c), 40, 6) for r, c in ((.06, "gelb_strick"), (.17, "koralle_strick"), (.28, "creme_strick"), (.39, "blau_strick"), (.50, "creme_strick"), (.61, "koralle_strick"), (.72, "gelb_strick"), (.83, "blau_strick"), (.94, "creme_strick"))]; [M(q, Matrix.Scale(.62, 4, (0, 0, 1))) for q in ps]; fertig("matte_traum", ps, False)
    reset(); ps = [lathe("ko", [(0, 0), (.20, 0), (.24, .20), (.27, .30), (.24, .30), (.21, .20), (.18, .03), (0, .03)], NATUR(), 24)]; ps += [torus("fl", (0, 0, z), .205 + z * .20, .020, D("holzgelb"), 26, 6) for z in (.05, .11, .17, .23)]; r = random.Random(3)
    for i in range(8): a = i * 2.4; q = .10 if i < 5 else .03; o = tuch(lambda u, v: ((u - .5) * .22, (v - .5) * .22, .02 * S(u * 5) * C(v * 4)), 4, 4, D(F[i % 6]), .012); M(o, T(C(a) * q, S(a) * q, .27 + .02 * i) @ Rz(a) @ Rx(r.uniform(-.7, .7)) @ Ry(r.uniform(-.5, .5))); ps.append(o)
    ps += [M(q, T(.10, -.12, .33) @ Rx(.9)) for q in garn_("blau", .05, .13)]; fertig("flickenkorb", ps, False)
    reset(); ps = [lathe("ms", [(0, 0), (.20, 0), (.21, .025), (.12, .05), (.035, .08), (.03, .30), (.10, .33), (.13, .40), (.10, .47), (0, .50)], lack("gelb"), 24)]; fertig("muetzenstaender", ps, False)
def garn_(c, r, h):
    ps = [lathe("gu", [(0, 0), (r, 0), (r, h * .10), (r * .75, h * .16), (r * .75, h * .84), (r, h * .90), (r, h), (0, h)], NATUR(), 18)]; n = max(4, int(h * .68 / .045)); return ps + [torus("fa", (0, 0, h * .18 + (i + .5) * h * .64 / n), r * .74, h * .36 / n, D(c + "_satin"), 18, 6) for i in range(n)]
def kampf():
    """Breites Bett fuer die Kissenschlacht: 17 x 12 m, niedrig genug zum Hinaufspringen; hinten Barrikaden aus Kissen"""
    W, L = 17.0, 12.0; ps = matratze((0, 0, .62), W - .5, L - .5, .95, D("himmel_streif"), D("drillich"), D("blau"), BR(), 9., .18, 120, .05, 1.7)
    ps += [brett((0, s * (L / 2 - .10), .52), (W, .26, .74), lack("rot")) for s in (-1, 1)] + [brett((s * (W / 2 - .10), 0, .52), (.26, L, .74), lack("rot")) for s in (-1, 1)]
    for x in (-W / 2 + .1, W / 2 - .1):
        for y_ in (-L / 2 + .1, L / 2 - .1): ps += pfosten_((x, y_, 0), 2.6 if y_ < 0 else 4.4, .24, lack("rot"), BR())
    # Kopfteil mit Staeben und Mond
    ps += [tube("kq", [(-W / 2 + .1, L / 2 - .1, z), (W / 2 - .1, L / 2 - .1, z)], .12, lack("rot"), 12) for z in (2.0, 3.9)]; ps += [lathe("ks", [(0, 0), (.07, 0), (.10, .5), (.06, .95), (.10, 1.4), (.07, 1.9), (0, 1.9)], lack("gelb"), 12, (x, L / 2 - .1, 2.0)) for x in np.linspace(-W / 2 + .9, W / 2 - .9, 16)]
    # Tagesdecke am Fussende, in Falten heruntergeschoben
    ps.append(tuch(lambda u, v: ((2 * u - 1) * (W / 2 - .18), -L / 2 + .25 + v * 1.55, 1.60 + .13 * abs(S(v * PI * 2.5)) * (1 - .4 * abs(S(u * 9))) + .03 * S(u * 31)), 60, 12, D("lila_stern"), .06))
    fertig("kampfbett", ps, True, (), 2.2, 12, 0.)
    reset(); ps = []; r = random.Random(6)
    for i, (x, z, w, c) in enumerate(((-1.0, 0, 1.9, "rosa_blume"), (.95, 0, 1.9, "mint_karo"), (0, .72, 1.7, "gelb_punkt"))): ps += kissen((x, 0, z), w, 1.15, .84, D(c), D("creme"), i, 1., 14, Rz(r.uniform(-.12, .12)))
    fertig("barrikade", ps, True)
    reset(); ps = [M(o, T(0, 0, .42) @ Ry(PI / 2)) for o in [lathe("nr", [(0, -7.6), (.30, -7.6), (.40, -7.45), (.42, -7.2)] + [(.42 + .02 * S(z * 7), z) for z in np.linspace(-7, 7, 40)] + [(.42, 7.2), (.40, 7.45), (.30, 7.6), (0, 7.6)], D("koralle_streif"), 26)] + [torus("nk", (0, 0, z), .40, .04, D("gold_satin"), 26, 6) for z in (-7.42, -3.6, 0, 3.6, 7.42)]]; [ps.extend([M(q, T(s * 7.62, 0, .42) @ Ry(s * PI / 2) @ T(0, 0, .28)) for q in quaste((0, 0, 0), .30, D("gold_satin"), .10)]) for s in (-1, 1)]; fertig("nackenrolle", ps, True)
    reset(); ps = kissen((0, 0, 0), 2.3, 2.3, .62, D("lila_streif"), D("gold_satin"), 2, .7, 16); sw = [lathe("kn", [(0, 0), (.62, 0), (.68, .06), (.66, .16), (.56, .22), (.50, .17), (0, .15)], lack("rot"), 30, (0, 0, .50))] + [lathe("lo", [(0, .155), (.07, .155), (.07, .16), (0, .16)], D("schatten"), 10, (x, y_, .52)) for x in (-.15, .15) for y_ in (-.15, .15)] + [tube("fd", [(-.15, -.15, .70), (0, 0, .73), (.15, .15, .70)], .028, D("creme"), 6), tube("fd", [(-.15, .15, .70), (0, 0, .73), (.15, -.15, .70)], .028, D("creme"), 6)]
    fertig("kissenknopf", ps, False, [join(sw, "sw")])
def kiste():
    """Reisekiste des Sandmanns, offen, mit Sand und einer Mulde fuer den Schirm"""
    ps = [brett((0, 0, .10), (2.1, 1.3, .16), D("holzblau"))]; ps += [brett((0, s * .60, .52), (2.1, .12, .74), D("holzblau")) for s in (-1, 1)] + [brett((s * .99, 0, .52), (.12, 1.3, .74), D("holzblau")) for s in (-1, 1)]
    ps += [brett((x, -.665, .52), (.13, .03, .80), BR(), .01) for x in (-.72, .72)] + [brett((0, -.68, .78), (.30, .05, .22), BR(), .02)]; ps += [sphere("ni", (x, -.69, z), .028, BR(), 8, 6) for x in (-.72, .72) for z in (.22, .52, .82)]
    ps.append(netzgitter(20, 12, lambda u, v: ((2 * u - 1) * .94, (2 * v - 1) * .55, .66 + .12 * S(u * 5 + 1) * S(v * 4) + .10 * math.exp(-((u - .8) ** 2 + (v - .5) ** 2) * 30)), D("sand")))
    q = [brett((0, 0, .06), (2.1, .12, 1.3), D("holzblau"))] + [obj("dw", [(x, (.62 * C(a) - .0), .62 * S(a) * .55) for a in np.linspace(0, PI, 12) for x in (-1.05, 1.05)], [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(11)], D("holzblau"))]
    bpy.data.objects.remove(q[0]); mod(q[1], "SOLIDIFY", thickness=.10, offset=0.); q = [q[1]] + [obj("ds", [(s * 1.03, .62 * C(a), .62 * S(a) * .55) for a in np.linspace(0, PI, 12)], [list(range(12)) if s > 0 else list(range(12))[::-1]], D("holzblau")) for s in (-1, 1)] + [tube("db", [(x, .66 * C(a), .66 * S(a) * .55) for a in np.linspace(0, PI, 12)], .045, BR(), 6) for x in (-.72, .72)]
    [M(o, T(0, .66, .90) @ Rx(-1.95) @ T(0, -.62, 0)) for o in q]; ps += q + [tube("hf", [(s * .5, .67, .84), (s * .5, .72, .93)], .04, BR(), 8) for s in (-1, 1)]
    o = schrift("Körnchen", .30, lack("gelb"), .012, .003, "CaveatBrush"); ps.append(M(o, T(0, -.675, .36))); ps += [M(tt_sack(.34, .55), T(1.45, -.2, 0)), M(tt_sack(.28, .44), T(1.52, .45, 0) @ Rz(1.))]
    fertig("sandkiste", ps, True)
def tt_sack(r, h):
    o = lathe("sk", [(0, 0), (r * .9, .02), (r * 1.08, h * .28), (r * .98, h * .62), (r * .42, h * .86), (r * .30, h * .92), (r * .50, h * 1.08), (r * .40, h * 1.06), (0, h * .96)], D("drillich"), 26); displace(o, .03, 2.6, 5); k = torus("sb", (0, 0, h * .90), r * .34, .025, D("koralle"), 20, 6); return join([o, k], "sack")
def wegweiser():
    """Schilder an einem Bettpfosten, jedes mit eigener Hand bemalt"""
    for name, L in (("wegweiser_ufer", (("Schafweide", "gruen", -1, 2.62), ("Kinderzimmer", "rot", 1, 2.16), ("Treppenhaus", "blau", -1, 1.70))), ("wegweiser_haus", (("Mondwerft", "blau", -1, 2.62), ("nicht hingehen", "dunkel", 1, 2.16), ("Kissenufer", "rosa", 1, 1.70)))):
        reset(); ps = pfosten_((0, 0, 0), 3.1, .14, lack("gelb"), BR())
        for i, (t, c, s, z) in enumerate(L):
            b = 2.15; pf = [(-.30, -.19), (b - .28, -.19), (b, 0), (b - .28, .19), (-.30, .19)]; o = obj("wp", [(x * s, y_, zz) for y_ in (-.045, .045) for x, zz in pf], [[0, 1, 2, 3, 4] if s > 0 else [4, 3, 2, 1, 0], [9, 8, 7, 6, 5] if s > 0 else [5, 6, 7, 8, 9]] + [((k, k + 5, (k + 1) % 5 + 5, (k + 1) % 5) if s > 0 else (k, (k + 1) % 5, (k + 1) % 5 + 5, k + 5)) for k in range(5)], lack(c)); mod(o, "BEVEL", width=.02, segments=2, limit_method="ANGLE"); q = [o]
            f = schrift(t, .29 if len(t) < 12 else .25, lack("creme" if c != "creme" else "dunkel"), .012, .003, "CaveatBrush"); q.append(M(f, T(s * .86, -.055, 0))); q += [sphere("sn", (s * x, -.05, 0), .03, BR(), 8, 6) for x in (-.18,)]; [M(k, T(0, -.16, z) @ Rz((-.22, .16, .05)[i]) @ Ry((.03, -.04, .02)[i])) for k in q]; ps += q
        fertig(name, ps, True)
def bude():
    """Zaehlbude der Schafweide: Podest mit Pult, grosser Rechenschieber, Zaehltafel; der Zaun mit der Luecke, ueber die sie springen"""
    ps = [brett((0, 0, .30), (4.4, 3.4, .60), D("holzgruen")), brett((0, 0, .63), (4.6, 3.6, .08), NATUR())] + [brett((0, -1.95 - .32 * i, (.46 - .22 * i) / 2), (1.7, .34, .46 - .22 * i), NATUR()) for i in range(2)]
    for x in (-2.05, 2.05): ps += pfosten_((x, 1.45, .64), 3.0, .13, lack("gruen"), BR())
    ps += [tube("rs", [(-2.05, 1.45, z), (2.05, 1.45, z)], .030, BR(), 8) for z in (1.7, 2.2, 2.7, 3.2)]; r = random.Random(2)
    for j, z in enumerate((1.7, 2.2, 2.7, 3.2)):
        n = 10; k = (4, 7, 2, 9)[j]
        for i in range(n): x = -1.80 + i * .26 if i < k else 1.80 - (n - 1 - i) * .26; ps.append(lathe("pe", [(.03, -.11), (.13, -.10), (.19, 0), (.13, .10), (.03, .11)], lack(("rot", "gelb", "blau", "rosa")[j]), 16)); M(ps[-1], T(x, 1.45, z) @ Ry(PI / 2))
    ps += [brett((0, .10, 1.10), (1.5, .55, .95), lack("gruen")), M(brett((0, 0, 0), (1.7, .72, .08), NATUR()), T(0, .05, 1.62) @ Rx(.32))]; ps += [M(brett((0, 0, .06), (1.1, .52, .03), D("papier"), .005), T(0, .05, 1.62) @ Rx(.32))]
    for i in range(5): ps.append(M(tube("tl", [(-.42 + i * .20, -.13, .085), (-.42 + i * .20 + (.02 if i < 4 else -.72), .13, .085)], .011, D("holzdunkel"), 5), T(0, .05, 1.62) @ Rx(.32)))
    ps += schild("Schafe zählen", 2.9, .62, (0, 1.40, 3.72), "gruen", "creme", "CaveatBrush", .46); ps += tt_glocke((1.75, -1.2, .67)); fertig("zaehlbude", ps, True)
    reset(); ps = []
    for x in (-3.0, -1.0, 1.0, 3.0): ps.append(lathe("zs", [(0, 0), (.13, 0), (.14, 1.5), (.09, 1.6), (.19, 1.72), (.15, 1.90), (0, 1.96)], lack(("rosa", "blau", "gelb", "gruen")[int((x + 3) / 2)]), 16, (x, 0, 0)))
    ps += [brett((0, 0, z), (6.2, .09, .22), D("weisslack"), .03) for z in (.55, 1.12)]; fertig("sprungzaun", ps, True)
def tafel():
    """kleine Schiefertafel, die ein Schaf um den Hals traegt"""
    ps = [brett((0, 0, .27), (.62, .03, .44), D("schatten"), .004)] + [brett((0, 0, z), (.74, .06, .07), NATUR(), .012) for z in (.05, .49)] + [brett((s * .335, 0, .27), (.07, .06, .50), NATUR(), .012) for s in (-1, 1)]
    ps += [tube("ba", [(s * .30, 0, .51), (s * .24, .10, .66), (s * .14, .30, .80)], .013, D("rosa_satin"), 6) for s in (-1, 1)] + [sphere("ni", (s * .335, -.032, z), .014, BR(), 8, 6) for s in (-1, 1) for z in (.05, .49)]; fertig("zahltafel", ps, False)
def tt_glocke(p):
    x, y_, z = p; return [lathe("gp", [(0, 0), (.16, 0), (.14, .05), (.035, .08), (.03, 1.0), (0, 1.0)], BR(), 16, p), tube("ga", [(x, y_, z + 1.0), (x, y_, z + 1.12), (x - .18, y_, z + 1.16), (x - .30, y_, z + 1.06)], .022, BR(), 8), lathe("gl", [(.02, .02), (.06, 0), (.10, -.10), (.17, -.20), (.16, -.20), (.05, -.02)], BR(), 20, (x - .30, y_, z + 1.05)), sphere("gk", (x - .30, y_, z + .84), .035, BR(), 8, 6)]
def klammern():
    """Waescheklammern aus Holz, sitzen ueber der Leine (Leine laeuft durch den Ursprung, quer = x)"""
    for i, c in enumerate(("natur", "rot", "blau")):
        reset(); ps = [M(brett((0, s * .035, -.02), (.10, .045, .44), lack(c), .012), Rx(s * -.05)) for s in (-1, 1)] + [torus("fe", (0, 0, .06), .062, .010, D("messing") if False else BR(), 14, 6, None)]; M(ps[-1], T(0, 0, .06) @ Ry(PI / 2) @ T(0, 0, -.06)); fertig("klammer%d" % i, ps, False)
def kleid():
    """Laden: lange Schlafmuetze, der Zipfel haengt an fuenf Knochen; Mantel aus Flicken fuer die Bemalung"""
    pf = [(0, -.012, 1.085), (0, -.008, 1.15), (0, .010, 1.23), (0, .055, 1.305), (0, .135, 1.350), (0, .235, 1.335), (0, .325, 1.270), (0, .390, 1.180), (0, .430, 1.080), (0, .452, .975), (0, .462, .870)]; ra = [.252, .246, .222, .182, .142, .116, .098, .084, .072, .062, .052]
    P = np.array(pf); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]
    def CS_(d, V):
        V = np.array(V, float); m = np.gradient(V, d, axis=0)
        def f(t): i = int(np.clip(np.searchsorted(d, t) - 1, 0, len(d) - 2)); h = d[i + 1] - d[i]; u = (t - d[i]) / h; return V[i] * (2 * u ** 3 - 3 * u * u + 1) + V[i + 1] * (3 * u * u - 2 * u ** 3) + m[i] * h * (u ** 3 - 2 * u * u + u) + m[i + 1] * h * (u ** 3 - u * u)
        return f
    c, r_ = CS_(d, P), CS_(d, ra); tt_ = np.linspace(0, d[-1], 44); pts = [tuple(c(t)) for t in tt_]; rr = [float(r_(t)) * (1 + .018 * S(t * 60)) for t in tt_]
    o = schlauch(pts, rr, D("blau_streif"), 36); at = o.data.attributes.new("station", "FLOAT", "POINT")          # wie weit unten am Zipfel der Ring sitzt: die Knochen ziehen nur, was wirklich dazugehoert
    for i, v in enumerate(at.data): v.value = (len(pts) - 1 if i == len(pts) * 36 + 1 else 0 if i == len(pts) * 36 else i // 36) * d[-1] / (len(pts) - 1)
    mod(o, "SOLIDIFY", thickness=.010, offset=-1.); band = lathe("bd", [(.242, -.045), (.268, -.050), (.290, -.030), (.297, .005), (.290, .040), (.268, .058), (.244, .052)], D("creme_strick"), 48, (0, -.012, 1.090)); mz = join([o, band], "muetze")
    B = sphere("bo", (0, .464, .800), .078, D("gelb_strick"), 20, 14); displace(B, .014, 60., 3); q = random.Random(4); fs = [B]
    for j in range(150): y_ = 1 - 2 * (j + .5) / 150; a = j * 2.39996; w = math.sqrt(1 - y_ * y_); e = Vector((C(a) * w, S(a) * w, y_)); m = Vector((0, .464, .800)); fs.append(tube("f", [tuple(m + e * .058), tuple(m + e * .078 * q.uniform(1.06, 1.24))], [.013, .005], D("gelb_strick"), 5))
    B = join(fs, "bommel"); o = join([mz, B], "schlafmuetze"); bake_ao(o, rays=14, dist=.12); wear(o)
    kn = [4, 5, 6, 7, 8, 9, 10]; bo_ = {"fest": ((0, 0, 1.0), (0, 0, 1.1), None)}
    for i in range(6): bo_["z%d" % i] = (pf[kn[i]], pf[kn[i + 1]] if i < 5 else (0, .464, .800), "fest" if i == 0 else "z%d" % (i - 1))
    st_ = [x.value for x in o.data.attributes["station"].data]; lauf_ = iter(range(len(st_))); dk = [float(d[k]) for k in kn]
    def gew(co):
        s = st_[next(lauf_)]
        if co.z < .92 and co.y > .36 and s == 0: return {"z5": 1.}                                     # Bommel
        if s <= dk[0] - .05: return {"fest": 1.}
        if s < dk[0]: k = (s - dk[0] + .05) / .05 * .5; return {"fest": 1. - k, "z0": k}
        i = max(j for j in range(6) if dk[j] <= s + 1e-6); f = (s - dk[i]) / (dk[i + 1] - dk[i]); g_ = max(0., f - .5) if i < 5 else 0.; v = max(0., .5 - f); W_ = {"z%d" % i: 1. - g_ - v}
        if g_ > 0: W_["z%d" % (i + 1)] = g_
        if v > 0: W_["z%d" % (i - 1) if i else "fest"] = W_.get("z%d" % (i - 1) if i else "fest", 0) + v
        return W_
    weight(o, gew); r = rig("ZipfelRig", bo_); bind(o, r); export("schlafmuetze", [r, o], False)
    reset(); R = lambda z: np.interp(z, [.32, .345, .43, .52, .60, .648, .67], [.228, .222, .208, .192, .174, .160, .150]); ps = []; F = ("rosa_blume", "mint_karo", "gelb_punkt", "himmel_streif", "koralle_punkt", "creme_stern", "blau_punkt", "gelb_karo", "lila_stern"); N = 9
    for k, (z0, z1) in enumerate(((.338, .432), (.432, .524), (.524, .612))):
        for i in range(N):
            a0 = math.tau * i / N + (.35 if k % 2 else 0); a1 = a0 + math.tau / N
            def fl(u, v, a0=a0, a1=a1, z0=z0, z1=z1): a = a0 + (a1 - a0) * u; z = z0 + (z1 - z0) * v; b = .0065 + .0125 * (16 * u * (1 - u) * v * (1 - v)) ** .5; return (C(a) * (R(z) + b), S(a) * (R(z) + b), z)
            ps.append(tuch(fl, 9, 6, D(F[(i * 2 + k * 5) % 9]), .004))
            for j in range(5): a = a0 + .012; z = z0 + (z1 - z0) * (j + .3) / 5; ps.append(tube("st", [(C(a + e * .05) * (R(z) + .010), S(a + e * .05) * (R(z) + .010), z + abs(e) * .006) for e in (-1, 0, 1)], .0022, D("creme"), 4))
    for z in (.432, .524): ps.append(torus("nr", (0, 0, z), float(R(z)) + .0075, .0035, D("creme_satin"), 54, 5))
    ps += [torus("sa", (0, 0, .334), .234, .012, D("koralle_satin"), 54, 8), torus("kr", (0, 0, .640), .168, .022, D("creme_strick"), 44, 8)]
    for z, c in ((.578, "rot"), (.478, "gelb"), (.385, "blau")):
        kk = [lathe("kn", [(0, 0), (.026, 0), (.029, .005), (.025, .010), (.020, .007), (0, .006)], lack(c), 20)] + [sphere("lo", (x, y_, .0075), .0035, D("schatten"), 6, 5) for x in (-.007, .007) for y_ in (-.007, .007)]; [M(q, T(0, -float(R(z)) - .020, z) @ Rx(PI / 2)) for q in kk]; ps += kk
    o = join(ps, "flickenmantel"); bake_ao(o, rays=14, dist=.10); wear(o); export("flickenmantel", [o])
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
