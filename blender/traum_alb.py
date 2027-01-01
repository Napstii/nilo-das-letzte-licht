"""Schlummerland, Albtraum-Ecke: Riesenbett, greifende Handschuhe, Nachtlicht, der lange Flur mit der schuechternen Tuer, Schultafel mit Kreidegesicht.  blender -b --python traum_alb.py -- bett hand ...     Vorn = -y"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_mond import *
from mathutils import Euler
DU = lambda: lack("pflaume")
BX, BY, BZ = 24.0, 15.0, 5.6               # Laenge (x), Breite, lichte Hoehe unter dem Bett; im Spiel genauso (scripts/ent/unterbett.gd)
def bein(x, y, h, r):
    """gedrechseltes Bettbein, unten eine Kugel"""
    return [lathe("bb", [(0, 0), (r * .75, 0), (r * 1.25, r * .5), (r * 1.3, r * .95), (r * .9, r * 1.5), (r * .62, r * 1.75), (r * .8, r * 2.1), (r * 1.02, h * .48), (r * .98, h * .62), (r * .60, h * .78), (r * .72, h * .82), (r * 1.12, h * .87), (r * 1.12, h * .98), (r, h), (0, h)], DU(), 28, (x, y, 0)),
            torus("bt", (x, y, r * 1.62), r * .76, .05, BR(), 28, 8), torus("bt", (x, y, h * .80), r * .70, .05, BR(), 28, 8)]
def bett():
    """Das Bett steht mit dem Kopfende bei -x. Man laeuft darunter hindurch; der Ueberwurf haengt ringsum herunter, am Fussende ist er hochgeschlagen"""
    X, Y = BX / 2, BY / 2; ps = []
    for sx in (-1, 1):
        for sy in (-1, 1): ps += bein(sx * (X - .9), sy * (Y - .9), BZ + .2, .70)
    ps += [q_((0, s * (Y - .45), BZ), (BX - .4, .55, 1.5), DU(), .10) for s in (-1, 1)] + [q_((s * (X - .45), 0, BZ), (.55, BY - .4, 1.5), DU(), .10) for s in (-1, 1)]
    ps += [q_((0, s * (Y - .16), BZ + .55), (BX - 1.4, .06, .30), lack("rosa"), .02) for s in (-1, 1)]
    # Lattenrost: von unten zu sehen, eine Latte ist gebrochen
    r = random.Random(4); n = 15
    for i in range(n):
        x = -X + 1.3 + (BX - 2.6) * i / (n - 1)
        if i == 9: ps += [M(q_((0, 0, 0), (.95, 7.0, .22), NATUR(), .04), T(x, -3.5, BZ + .55) @ Rx(-.055)), M(q_((0, 0, 0), (.95, 6.1, .22), NATUR(), .04), T(x, 3.75, BZ + .62) @ Rx(.05))]; continue
        ps.append(M(q_((0, 0, 0), (.95, BY - 1.2, .22), NATUR(), .04), T(x, 0, BZ + .72) @ Rz(r.uniform(-.012, .012))))
    ps += matratze((0, 0, BZ + 1.0), BX - 1.6, 13.6, 2.6, D("grau_streif"), D("grau_streif"), D("lila"), D("holzdunkel") , 8., .5, 84, .22, 2.6)
    # Kopfteil: hoch, schief, mit ausgesaegten Sternen und zwei Kugeln, die wie Augen aussehen
    def kopf(u, v): return None
    K = [(-Y, BZ - .2), (-Y, 13.0), (-Y + .9, 14.6), (-3.6, 14.9), (-1.9, 16.6), (.6, 17.3), (2.6, 16.2), (4.2, 14.4), (Y - .8, 13.7), (Y, 12.2), (Y, BZ - .2)]; P = weichk(K, 2); v = [(-X - d, y, z) for d in (0., .6) for y, z in P]; N = len(P)
    o = obj("kt", v, [tuple(range(N)), tuple(range(2 * N - 1, N - 1, -1))] + [(i, N + i, N + (i + 1) % N, (i + 1) % N) for i in range(N)], DU(), False); aussen(o); mod(o, "BEVEL", width=.08, segments=2, limit_method="ANGLE", angle_limit=.5); ps.append(o)
    ps.append(tube("kr", [(-X - .28, y, z) for y, z in P[1:-1]], .30, lack("rosa"), 12)); ps += [M(sternform(1.0 - .25 * abs(i), .44 - .11 * abs(i), .24, D("gold_satin")), T(-X + .06, .2 + i * 2.3, 13.2 - abs(i) * .6) @ Rz(PI / 2) @ Ry(.2 * i)) for i in (-1, 0, 1)]
    ps += [sphere("ku", (-X - .3, s * (Y - .1), 12.9 if s < 0 else 12.2), 1.05, lack("rosa"), 32, 22) for s in (-1, 1)]
    F = weichk([(-Y, BZ - .2), (-Y, 8.9), (-3.0, 9.7), (2.0, 9.4), (Y, 8.6), (Y, BZ - .2)], 2); N = len(F); o = obj("ft", [(X + d, y, z) for d in (0., .5) for y, z in F], [tuple(range(N)), tuple(range(2 * N - 1, N - 1, -1))] + [(i, N + i, N + (i + 1) % N, (i + 1) % N) for i in range(N)], DU(), False); aussen(o); mod(o, "BEVEL", width=.08, segments=2, limit_method="ANGLE", angle_limit=.5); ps.append(o); ps.append(tube("kr", [(X + .24, y, z) for y, z in F[1:-1]], .26, lack("rosa"), 12)); ps += [sphere("ku", (X + .25, s * (Y - .1), 8.9), .8, lack("rosa"), 28, 18) for s in (-1, 1)]
    # Fuellungen in Kopf- und Fussteil
    for y, b, h in ((-4.9, 3.6, 4.4), (0.2, 4.6, 5.4), (5.1, 3.2, 3.9)): ps += [q_((-X + .04, y, BZ + 3.0), (.12, b, h), lack("rosa"), .04), q_((-X + .07, y, BZ + 3.25), (.16, b - .5, h - .5), DU(), .05)]
    for y, b in ((-4.8, 3.8), (0., 4.6), (4.8, 3.8)): ps += [q_((X + .50, y, BZ + .45), (.10, b, 2.35), lack("rosa"), .04), q_((X + .53, y, BZ + .68), (.12, b - .46, 1.89), DU(), .05), M(sternform(.52, .23, .16, D("gold_satin")), T(X + .62, y, BZ + 1.62) @ Rz(PI / 2))]
    # Kissen und zerwuehlte Decke: darunter zeichnen sich zwei riesige Fuesse ab
    oben = BZ + 3.5
    ps += kissen((-X + 3.4, -3.3, oben), 4.6, 5.8, 2.0, D("creme_streif"), D("lila"), 2, 1.3, 18, Rz(.12) @ Ry(-.10)); ps += kissen((-X + 3.3, 3.2, oben), 4.4, 5.6, 1.9, D("lila_punkt"), D("creme"), 5, 1.3, 18, Rz(-.16) @ Ry(-.12))
    def decke(u, v):
        x = -3.2 + u * (X + 2.9); w = (v - .5) * 2; h = oben + .62; lang = 8.9; s = w * lang; rd = 6.75; y = max(-rd, min(rd, s)); ueber = max(0, abs(s) - rd)
        h += .30 * S(x * .9 + w * 3) * (1 - abs(w)) + .22 * noise.noise(Vector((x * .45, y * .45, 2.))) * 2
        for fy in (-2.2, 1.9): h += 2.0 * math.exp(-((x - 6.6) ** 2 / 1.9 + (y - fy) ** 2 / 1.7) ** 1.7) + .9 * math.exp(-((x - 2.6) ** 2 / 22 + (y - fy * .8) ** 2 / 1.5))
        z = h - ueber * 1.0; y2 = math.copysign(rd + .18 * min(1, ueber * 3) + .11 * S(x * 2.1) * min(1, ueber), w) if ueber > .0 else y; return (x, y2 if ueber > 0 else y, z)
    ps.append(tuch(decke, 46, 32, D("lila_karo"), .22)); ps.append(tuch(lambda u, v: (lambda p: (-3.2 - u * 1.7, p[1] * (1 - .01 * u), p[2] + .34 - .25 * u))(decke(0, v)), 4, 32, D("creme_satin"), .20))
    # Ueberwurf: haengt an drei Seiten als Vorhang herunter, unten ausgefranst
    def saum(s, a): return .06 + .05 * abs(S(a * .8 + 1.3)) + .03 * S(a * 2.9)       # reicht bis zum Boden, von der Seite kommt keiner drunter
    for s in (-1, 1): ps.append(tuch(lambda u, v, s=s: (-X + .05 + u * (BX - .55), s * (Y + .04 + .16 * S(u * BX * 1.9) * (.3 + .7 * v) + .10 * S(u * BX * .7)), BZ + .65 - v * (BZ + .65 - saum(s, u * BX + s * 2))), 84, 6, D("lila_stern"), .07))
    ps.append(tuch(lambda u, v: (-X + .3 + .10 * S(u * 30) * v, -Y - .12 + u * (BY + .24), BZ + .2 - v * (BZ + .15)), 48, 4, D("lila_stern"), .07))
    ps.append(tuch(lambda u, v: (X + .02 + .16 * S(u * 28) * (.3 + .7 * v), -Y + .5 + u * (BY - 1.0), BZ + .65 - v * (.9 + 2.6 * (abs(2 * u - 1) ** 3.0) + .25 * S(u * 22))), 54, 6, D("lila_stern"), .07))
    ps += [x for u in (.12, .88) for x in quaste((X + .15, -Y + .5 + u * (BY - 1.0), BZ - 1.1), .8, D("gold_satin"), .14)]
    col = [o for sx in (-1, 1) for sy in (-1, 1) for o in [lathe("cb", [(0, 0), (.9, 0), (.9, 1.1), (.72, 1.3), (.72, BZ + .2), (0, BZ + .2)], DU(), 12, (sx * (X - .9), sy * (Y - .9), 0))]]
    col += [q_((0, 0, BZ), (BX - .2, BY - .2, 3.5), DU(), 0), q_((-X - .3, 0, 0), (.7, BY, 14.0), DU(), 0), q_((X + .25, 0, BZ), (.6, BY, 3.4), DU(), 0)] + [q_((0, s * (Y + .05), 0), (BX - .6, .3, BZ + .6), DU(), 0) for s in (-1, 1)] + [q_((-X + 3.4, 0, BZ + 3.5), (4.4, 12.2, 1.7), DU(), 0)]
    ganz("albbett", ps, (), col, 3.5, 16, 0.)
def weichk(P, k=2):
    """Linienzug runden (Chaikin), Enden bleiben"""
    for _ in range(k): P = [P[0]] + [q for a, b in zip(P, P[1:]) for q in ((a[0] * .75 + b[0] * .25, a[1] * .75 + b[1] * .25), (a[0] * .25 + b[0] * .75, a[1] * .25 + b[1] * .75))] + [P[-1]]
    return P
# ---------------------------------------------------------------- Der lange Flur: Stuecke von 8 m Laenge laengs y, 6.4 m breit, 6.2 m hoch. Boden z = 0
LB, LL, LH = 6.4, 8.0, 6.2
def diele():
    """Ein Stueck Fussboden, 2 m lang, und eins mit abgebrochenen Enden fuer den Rand der Loecher"""
    for nm, ab in (("lflur_diele", 0), ("lflur_bruch", 1)):
        r = random.Random(7 + ab); ps = []; n = 8
        for i in range(n):
            x = -LB / 2 + LB * (i + .5) / n; l = 2.0 - (r.uniform(.15, .95) if ab else 0)
            b = q_((x, 1.0 - l / 2 if ab else 0, -.22), (LB / n - .035, l - .01, .22), D("dielen_alb"), .018); ps.append(b)
            if ab: ps += [M(obj("sp", [(-.34, 0, 0), (.34, 0, 0), (.30, 0, -.2), (-.30, 0, -.2), (-.12, -.30, -.05), (.20, -.22, -.14)], [(0, 1, 5, 4), (1, 2, 5), (2, 3, 4, 5), (3, 0, 4)], D("dielen_alb"), False), T(x, 1.0 - l, -.01) @ Matrix.Diagonal((1, r.uniform(.6, 1.5), 1, 1)))]
        ps += [q_((x, 0 if not ab else .6, -.52), (.26, 2.0 if not ab else .8, .30), D("holzdunkel"), .02) for x in (-2.3, 0, 2.3)]
        ganz(nm, ps, (), [q_((0, 0 if not ab else .55, -.5), (LB, 2.0 if not ab else .9, .5), DU(), 0)], ground=None, dist=.5)
def lflur():
    """Wandstuecke mit Vertaefelung, Tapete, schiefen Leisten; Laeufer in der Mitte ist ein eigenes Teil"""
    for nm, art in (("lflur_wand0", 0), ("lflur_wand1", 1)):
        ps = []
        for s in (-1, 1):
            x = s * LB / 2; ps += [q_((x + s * .10, 0, -.6), (.20, LL, LH + .9), D("flurtapete"), 0), q_((x - s * .03, 0, 0), (.10, LL, 1.55), DU(), .01), q_((x - s * .07, 0, 1.50), (.20, LL, .16), lack("rosa"), .04), q_((x - s * .07, 0, 0), (.18, LL, .26), lack("rosa"), .04), q_((x - s * .05, 0, LH - .42), (.24, LL, .30), lack("rosa"), .05)]
            ps += [q_((x - s * .085, -LL / 2 + 1.0 + i * 2.0, .36), (.05, 1.45, 1.02), lack("rosa"), .02) for i in range(4)] + [q_((x - s * .10, -LL / 2 + 1.0 + i * 2.0, .46), (.05, 1.25, .82), DU(), .02) for i in range(4)]
            # Pilaster an der Nahtstelle
            ps += [q_((x - s * .10, LL / 2, 0), (.34, .55, LH - .1), DU(), .05), q_((x - s * .14, LL / 2, LH - .95), (.44, .75, .30), lack("rosa"), .05), q_((x - s * .14, LL / 2, 0), (.44, .75, .42), lack("rosa"), .05)]
            # Bilder mit Augen und Wandlampen
            if art == 0: ps += bild_(s, x, -2.0, 3.35, 1.5, 1.9, s > 0); ps += leuchte_(s, x, 1.1)
            else: ps += bild_(s, x, 1.4, 3.3, 2.1, 1.5, s < 0); ps += leuchte_(s, x, -1.5)
        ps += [q_((0, 0, LH - .12), (LB + .4, LL, .25), D("flurdecke"), 0)] + [q_((0, -LL / 2 + 2 + i * 4, LH - .34), (LB, .34, .26), DU(), .04) for i in range(2)]
        ganz(nm, ps, (), [q_((s * (LB / 2 + .25), 0, -4), (.5, LL, LH + 4), DU(), 0) for s in (-1, 1)] + [q_((0, 0, LH - .2), (LB, LL, .5), DU(), 0)], ground=None, dist=1.2)
    ps = [q_((0, 0, .0), (2.6, LL, .035), D("rot_cord"), .01), q_((0, 0, .03), (2.2, LL, .012), D("gold_satin"), 0), q_((0, 0, .036), (2.08, LL, .012), D("rot_cord"), 0)] + [M(sternform(.34, .15, .03, D("gold_satin")), T(0, -3 + i * 2, .045) @ Rx(PI / 2)) for i in range(4)]; ganz("lflur_laeufer", ps, ground=None, fest=False, dist=.3)
def bild_(s, x, y, z, b, h, brille):
    """Ahnenbild: ein strenges Kissen, das einen ansieht. Haengt leicht schief"""
    c = "gelb" if brille else "rot"; ps = [q_((0, 0, -h / 2), (b, .06, h), D("gruen" if brille else "braun"), .01)] + [q_((u * b / 2, -.04, -h / 2 - .1), (.20, .16, h + .2), BR(), .05) for u in (-1, 1)] + [q_((0, -.04, v * h / 2 - .1), (b + .2, .16, .20), BR(), .05) for v in (-1, 1)]
    ps += kissen((0, -.10, -h * .34), b * .66, h * .60, .22, D("creme_streif" if brille else "rosa_punkt"), D(c), 3, 1., 10, Rx(PI / 2)); w = b * .15
    for u in (-1, 1): ps += [M(sphere("ba", (0, 0, 0), (.15, .07, .13), D("auge"), 14, 10), T(u * w, -.23, .05)), sphere("bp", (u * w, -.29, .04), (.065, .03, .07), D("iris"), 10, 8), M(brett((0, 0, 0), (.28, .05, .07), D("braun"), .02), T(u * w, -.25, .25) @ Ry(u * .35))]
    ps.append(tube("bm", [(-.16, -.24, -.24), (0, -.255, -.19), (.16, -.24, -.24)], .025, D("braun"), 6))
    A = T(x - s * .05, y, z) @ Rz(-s * PI / 2) @ Ry(.05 * s); [M(q, A) for q in ps]; return ps
def leuchte_(s, x, y):
    A = T(x - s * .02, y, 3.5) @ Rz(-s * PI / 2); ps = [M(lathe("lp", [(0, 0), (.20, 0), (.22, .05), (.10, .12), (0, .14)], BR(), 20), Rx(PI / 2)), tube("la", [(0, -.08, 0), (0, -.34, -.06), (0, -.46, .10), (0, -.46, .22)], .035, BR(), 8), lathe("ls", [(.14, .22), (.30, .70), (.28, .70), (.12, .22)], D("gelb_karo"), 20, (0, -.46, 0)), sphere("lb", (0, -.46, .40), .10, D("fenster"), 12, 8)]; [M(q, A) for q in ps]; return ps
def tuer():
    """Die schuechterne Tuer: laeuft auf zwei Hausschuhen, hat eine Briefschlitz-Schnute, einen Knauf als Nase und zwei runde Guckloecher als Augen. Kinder: blatt (Angel links), schuh0/1, lid (Augenlider), pup"""
    ps = []; B, H = 2.3, 4.3; rh = .55
    def rahmen(x, z, b, h, m): return q_((x, 0, z), (b, .62, h), m, .08)
    ps += [rahmen(s * (B / 2 + .22), rh, .44, H + .2, D("weisslack")) for s in (-1, 1)] + [rahmen(0, rh + H + .12, B + 1.1, .46, D("weisslack")), q_((0, 0, rh + H + .56), (B + 1.5, .80, .20), lack("rosa"), .06), q_((0, 0, rh - .10), (B + 1.0, .70, .16), lack("rosa"), .05)]
    ps += [q_((s * (B / 2 + .22), -.33, rh + .25), (.20, .05, H - .4), lack("rosa"), .02) for s in (-1, 1)] + [M(sternform(.34, .15, .16, D("gold_satin")), T(0, -.34, rh + H + .36))] + [q_((0, .22, rh), (B, .06, H + .1), D("nacht"), 0)]
    bl = [q_((B / 2, 0, 0), (B - .06, .20, H), lack("blau"), .05)]; bl += [q_((B / 2 + x, -.12, z), (.86, .06, h), lack("himmel_") if False else lack("blau"), .03) for x in (-.5, .5) for z, h in ((.25, 1.0),)] + [q_((B / 2 + x, -.15, z + .1), (.62, .06, h - .2), lack("creme"), .03) for x in (-.5, .5) for z, h in ((.25, 1.0),)]
    bl += [q_((B / 2, -.14, 1.55), (1.15, .10, .34), BR(), .05), q_((B / 2, -.19, 1.63), (.90, .05, .16), D("mund"), .02), lathe("kn", [(0, 0), (.16, 0), (.17, .05), (.07, .10), (.07, .20), (.20, .28), (.24, .40), (.18, .52), (0, .56)], BR(), 24)]; M(bl[-1], T(B / 2, -.10, 2.25) @ Rx(PI / 2))
    for s in (-1, 1): bl += [M(torus("gr", (0, 0, 0), .36, .07, BR(), 28, 10), T(B / 2 + s * .50, -.13, 3.15) @ Rx(PI / 2)), sphere("ga", (B / 2 + s * .50, -.08, 3.15), (.34, .14, .34), D("auge"), 24, 16), M(sphere("wa", (0, 0, 0), (.17, .05, .11), D("rosa"), 14, 10), T(B / 2 + s * .78, -.12, 2.40))]
    blatt = teil("blatt", bl, .6); blatt.matrix_world = T(-B / 2, -.05, rh); ex = [blatt]
    pu = teil("pup", [sphere("pu", (s * .50, 0, 0), (.15, .06, .17), D("iris"), 16, 12) for s in (-1, 1)] + [sphere("pg", (s * .50 - .05, -.05, .07), (.045, .02, .05), D("auge"), 8, 6) for s in (-1, 1)], .2); pu.parent = blatt; pu.matrix_parent_inverse = Matrix(); pu.matrix_basis = T(B / 2, -.19, 3.13)
    li = teil("lid", [tuch(lambda u, v, s=s: (s * .50 + (u - .5) * .74, -.15 - .03 * S(PI * u), .38 - v * .36 - .06 * abs(u - .5)), 8, 4, D("blau"), .05) for s in (-1, 1)], .2); li.parent = blatt; li.matrix_parent_inverse = Matrix(); li.matrix_basis = T(B / 2, -.05, 3.15)
    ex += [pu, li]
    for i, s in enumerate((-1, 1)):
        q = [sphere("sh", (0, -.22, .26), (.40, .70, .28), D("koralle_karo"), 24, 16), q_((0, -.20, 0), (.72, 1.30, .12), D("braun"), .05), bommel((0, -.74, .44), .17, D("creme"), i), torus("so", (0, .12, .44), .27, .09, D("creme_strick"), 22, 8), tube("be", [(0, .12, .44), (0, .10, .72)], .13, lack("blau"), 12)]; e = teil("schuh%d" % i, q, .4); e.matrix_world = T(s * .85, 0, 0); ex.append(e)
    ganz("fluchttuer", ps, ex, ground=None, fest=False, dist=.8)
def flurdinge():
    """Hindernisse im Flur: Garderobe, die zugreift, Standuhr mit weit schwingendem Pendel, Teppichrolle, Kommode"""
    # Garderobe: Stamm + Kinder arm0..3 (Aeste mit Handschuhen), dazu Hut und Mantel
    ps = [lathe("gs", [(0, 0), (.62, 0), (.66, .10), (.50, .20), (.20, .34), (.15, .9), (.20, 1.3), (.14, 2.6), (.19, 3.0), (.13, 3.7), (.20, 3.9), (.10, 4.1), (0, 4.2)], DU(), 24)] + [torus("gr", (0, 0, .16), .56, .05, BR(), 28, 8)]
    for s in (-1, 1): ps += [sphere("ga", (s * .12, -.15, 3.38), .115, D("auge"), 14, 10), sphere("gp", (s * .11, -.25, 3.36), .055, D("iris"), 10, 8)]
    ps += [lathe("hu", [(0, 4.55), (.30, 4.52), (.34, 4.10), (.62, 4.02), (.64, 3.97), (.30, 3.98), (0, 3.98)], D("nacht"), 28), torus("hb", (0, 0, 4.13), .335, .05, D("gold_satin"), 28, 8)]; ex = []
    for i in range(3):
        q = [tube("as", fein3([(0, 0, 0), (.55, 0, .10), (1.15, 0, .05), (1.55, 0, .30)], 5), [.085] * 8 + [.07] * 8, DU(), 10), torus("bu", (1.58, 0, .33), .13, .05, D("grau_strick"), 16, 8, Euler((0, .9, 0))), sphere("pa", (1.76, 0, .47), (.20, .12, .20), D("nacht"), 16, 12)]
        q += [tube("fi", [(1.84, y, .55), (2.0, y * 1.5, .66 - .05 * abs(y) * 10), (2.14, y * 1.5, .62 - .06 * abs(y) * 10)], [.055, .05, .04], D("nacht"), 8) for y in (-.10, 0, .10)] + [tube("da", [(1.74, -.10, .40), (1.86, -.20, .36), (1.98, -.20, .42)], [.055, .05, .04], D("nacht"), 8)]
        e = teil("arm%d" % i, q, .3); e.matrix_world = T(0, 0, 1.05 + i * .95) @ Rz(i * 2.1); ex.append(e)
    ganz("garderobe", ps, ex, [lathe("cb", [(0, 0), (.45, 0), (.25, .4), (.25, 4.0), (0, 4.0)], DU(), 10)], .9)
    # Standuhr: haengt an der Decke quer, das Pendel schwingt durch den Gang. Ursprung = Aufhaengung, Kind pendel
    ps = [q_((0, .1, -.9), (2.2, 1.0, 1.7), DU(), .10), q_((0, .1, .78), (2.6, 1.2, .22), lack("rosa"), .06), q_((0, .1, -1.08), (2.5, 1.15, .22), lack("rosa"), .06), M(lathe("zi", [(0, 0), (.70, 0), (.76, .08), (.66, .14), (0, .12)], BR(), 36), T(0, -.40, -.02) @ Rx(PI / 2)), M(lathe("zb", [(0, 0), (.64, 0), (0, .005)], D("creme"), 36), T(0, -.560, -.02) @ Rx(PI / 2))]
    ps += [M(brett((0, 0, .50), (.05, .03, .14), D("iris"), .005), T(0, -.575, -.02) @ Ry(math.tau * i / 12)) for i in range(12)] + [M(brett((0, 0, .16), (.07, .03, .40), D("iris"), .01), T(0, -.59, -.02) @ Ry(2.5)), M(brett((0, 0, .22), (.05, .03, .54), D("rot"), .01), T(0, -.605, -.02) @ Ry(-.35))]
    for s in (-1, 1): ps += [sphere("ua", (s * .24, -.56, .14), .13, D("auge"), 14, 10), sphere("up", (s * .20, -.67, .11), .06, D("iris"), 10, 8)]
    pe = teil("pendel", [q_((0, .1, -3.95), (.16, .10, 3.85), BR(), .03), M(lathe("ps", [(0, -.16), (.62, -.14), (.80, 0), (.62, .14), (0, .16)], BR(), 40), T(0, .1, -4.25) @ Rx(PI / 2)), M(sternform(.50, .22, .40, D("gold_satin")), T(0, .1, -4.25))], .5); ganz("pendeluhr", ps, [pe], ground=None, fest=False, dist=.8)
    # Teppichrolle, rollt den Gang entlang. Achse x, Ursprung = Mitte der Rolle
    v = []; f = []; n = 84; R0, R1 = .16, .78
    for i in range(n + 1): t = i / n; a = t * math.tau * 4.25; q = R0 + (R1 - R0) * t; v += [(-2.9, C(a) * q, S(a) * q), (2.9, C(a) * q, S(a) * q)]
    f = [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(n)]; o = obj("rl", v, f, D("rot_cord")); mod(o, "SOLIDIFY", thickness=.085, offset=0.); ps = [o]
    for s in (-1, 1): ps += [tube("rf", [(s * 2.9, C(a) * q, S(a) * q), (s * (3.08 + .04 * S(i * 3)), C(a) * q * 1.02, S(a) * q * 1.02)], .028, D("gold_satin"), 5) for i in range(40) for t in [i / 40] for a in [t * math.tau * 4.25] for q in [R0 + (R1 - R0) * t]]
    ps += [ring_([(s * 2.2, C(a) * (R1 + .04), S(a) * (R1 + .04)) for a in np.linspace(0, math.tau, 40, False)], .05, D("gold_satin")) for s in (-1, 1)]; ganz("teppichrolle", ps, ground=None, fest=False, dist=.3)
    ps = m_kommode("lila_" if False else "blau", False); [M(o, Matrix.Diagonal((1.15, 1.25, 1.0, 1))) for o in ps]; ganz("lflur_kommode", ps, ground=0.)
# ---------------------------------------------------------------- Pruefungstraum
def tafel():
    """Schultafel, 9 x 5 m, auf einem Gestell mit Rollen; das Gesicht und die Schrift malt das Spiel mit Kreide darauf. Vorderseite -y, Schreibflaeche x -4.2..4.2, z 2.2..7.0"""
    ps = [q_((0, 0, 1.9), (9.2, .22, 5.4), D("tafelgruen"), .02)] + [q_((0, 0, z), (9.9, .46, .40), lack("natur"), .06) for z in (1.62, 7.2)] + [q_((s * 4.75, 0, 1.62), (.40, .46, 5.98), lack("natur"), .06) for s in (-1, 1)]
    ps += [q_((0, -.42, 1.62), (8.6, .55, .10), lack("natur"), .03), q_((0, -.68, 1.66), (8.6, .06, .16), lack("natur"), .02)] + [M(lathe("kr", [(0, 0), (.06, 0), (.06, l), (0, l)], D(m), 10), T(x, -.45, 1.78) @ Ry(PI / 2) @ Rx(.1)) for x, l, m in ((-3.2, .5, "papier"), (-2.3, .34, "gelb"), (1.4, .44, "rosa"), (2.2, .28, "papier"))] + [q_((3.3, -.45, 1.72), (.62, .32, .22), D("blau_cord"), .06), q_((3.3, -.45, 1.92), (.62, .32, .08), lack("natur"), .03)]
    for s in (-1, 1): ps += [balken((s * 5.15, 0, .5), (s * 5.15, 0, 8.3), .36, lack("rot"), .05), balken((s * 5.15, -1.6, .42), (s * 5.15, 1.9, .42), .36, lack("rot"), .05), balken((s * 5.15, -1.1, .5), (s * 5.15, -.05, 2.2), .22, lack("rot"), .04), balken((s * 5.15, 1.3, .5), (s * 5.15, .05, 2.4), .22, lack("rot"), .04), sphere("kn", (s * 5.15, 0, 8.45), .26, BR(), 20, 14)] + [M(lathe("rd", [(0, -.10), (.20, -.10), (.24, 0), (.20, .10), (0, .10)], D("iris"), 20), T(s * 5.15, y, .24) @ Ry(PI / 2)) for y in (-1.45, 1.75)] + [M(lathe("bz", [(0, 0), (.20, 0), (.20, .22), (0, .22)], BR(), 18), T(s * 4.98, 0, z) @ Ry(s * PI / 2 * -1)) for z in (4.5,)]
    ps += [q_((0, .05, 8.0), (10.3, .24, .24), lack("rot"), .05)]; ganz("schultafel", ps, (), [q_((0, 0, 0), (10.6, .7, 8.4), DU(), 0), q_((0, -.3, 1.6), (8.6, .8, .25), DU(), 0)], 1.2)
def schulbank():
    """Schulbank mit Klappdeckel und Tintenfass, doppelt so gross wie Nilo; davor das Baenkchen"""
    ps = [M(q_((0, 0, 0), (2.9, 1.7, .14), lack("natur"), .04), T(0, -.25, 1.42) @ Rx(-.14)), q_((0, .72, 1.52), (2.9, .46, .14), lack("natur"), .04), q_((0, .2, 1.05), (2.6, 1.3, .40), lack("natur"), .03), lathe("ti", [(0, 0), (.17, 0), (.20, .04), (.17, .20), (.12, .24), (.14, .28), (.10, .28), (.09, .1), (0, .1)], D("blau"), 20, (1.05, .74, 1.64)), tube("fe", [(1.05, .74, 1.72), (1.12, .80, 2.2), (1.24, .86, 2.6)], [.02, .05, .01], D("creme"), 8)]
    ps += [M(tuch(lambda u, v: ((u - .5) * 1.1, (v - .5) * 1.15, .03 + .07 * S(u * PI) ** 2), 10, 4, D("papier"), .02), T(-.35, -.35, 1.56) @ Rx(-.14) @ Rz(.15))] + [M(brett((0, 0, 0), (.9, .05, .05), lack("gelb"), .01), T(.55, -.55, 1.56) @ Rx(-.14) @ Rz(.7))]
    for s in (-1, 1): ps += [tube("bf", fein3([(s * 1.25, .75, 1.3), (s * 1.25, .55, .7), (s * 1.25, .75, .06), (s * 1.25, -.2, .06), (s * 1.25, -2.1, .06), (s * 1.25, -2.0, .55), (s * 1.25, -2.0, .86)], 5), .065, lack("gruen"), 10), tube("bs", [(s * 1.25, .6, .8), (s * 1.25, -.7, 1.15)], .05, lack("gruen"), 8)]
    ps += [q_((0, -2.0, .84), (2.9, .95, .13), lack("natur"), .05), M(q_((0, 0, 0), (2.9, .10, .55), lack("natur"), .04), T(0, -2.50, 1.35) @ Rx(.12))] + [tube("bl", [(s * 1.25, -2.35, .9), (s * 1.25, -2.52, 1.85)], .05, lack("gruen"), 8) for s in (-1, 1)]
    ganz("schulbank", ps, (), [q_((0, .2, 1.05), (2.9, 1.5, .55), DU(), 0), q_((0, -2.0, .84), (2.9, .95, .13), DU(), 0), q_((0, -2.52, .9), (2.9, .14, 1.0), DU(), 0)], .9)
def antwort():
    """Antwortfelder: Stapel aus Schulheften auf einer Spiralfeder, oben der Buchstabe. Ursprung = Oberkante. Schwamm und Tintenwanne dazu"""
    for i, c in enumerate(("koralle", "blau", "gruen", "gelb")):
        ps = []; r = random.Random(i + 3); z = -.20
        for k in range(3):
            m = D(c) if k == 0 else D(("creme", c)[k % 2]); w = r.uniform(-.08, .08) if k else 0.; b = [q_((0, 0, z), (2.9, 2.9, .17), m, .05), q_((.05, 0, z + .03), (2.9, 2.78, .11), D("papier"), .01)]; [M(q, Rz(w)) for q in b]; ps += b; z -= .18
        t = text_("ABCD"[i], 1.9); M(t, T(0, 0, -.028)); ps.append(t); ps.append(ring_([(x, y, -.03) for x, y in umriss(2.45, 2.45, 8., 48)], .03, D("papier"), 6))
        pts = [(C(a) * .62, S(a) * .62, -.62 - 1.55 * a / (math.tau * 5)) for a in np.linspace(0, math.tau * 5, 100)]; ps += [tube("sf", pts, .075, BR(), 8), lathe("st", [(0, -.60), (.85, -.60), (.85, -.52), (0, -.52)], D("holzdunkel"), 26), lathe("st", [(0, -2.30), (.95, -2.30), (.95, -2.16), (0, -2.16)], D("holzdunkel"), 26)]
        ganz("antwort%d" % i, ps, ground=None, fest=False, dist=.5)
    ps = [q_((0, 0, -.35), (1.7, .95, .55), D("gelb_strick"), .20), q_((0, 0, .16), (1.72, .97, .22), lack("rot"), .06), tube("sg", [(-.5, 0, .38), (-.45, 0, .66), (.45, 0, .66), (.5, 0, .38)], .08, lack("natur"), 10)] + [sphere("sa", (s * .28, -.50, -.05), .14, D("auge"), 14, 10) for s in (-1, 1)] + [sphere("sp", (s * .26, -.62, -.06), .065, D("iris"), 10, 8) for s in (-1, 1)]; ganz("tafelschwamm", ps, ground=None, fest=False, dist=.4)
    # Wanne voll Tinte, rund, Halbmesser 8; die Tinte selbst macht das Spiel
    ps = [lathe("wa", [(7.55, .0), (8.35, .0), (8.45, .25), (8.40, .78), (8.22, .92), (7.85, .92), (7.66, .78), (7.55, .5)], lack("natur"), 72)] + [torus("wr", (0, 0, z), 8.44, .07, BR(), 72, 8) for z in (.28, .68)] + [M(q_((0, 0, 0), (.06, .30, .88), D("holzdunkel"), .01), Rz(math.tau * k / 24) @ T(8.42, 0, .02)) for k in range(24)]
    ganz("tintenwanne", ps, (), [lathe("cw", [(7.55, 0), (8.5, 0), (8.45, .92), (7.66, .92)], DU(), 40), lathe("cb", [(0, -.2), (7.7, -.2), (7.7, .25), (0, .25)], DU(), 40)], .7)
def text_(t, h, font="PatrickHand", m="papier", d=.03):
    """Buchstabe, liegt flach in der x-y-Ebene, oben = +y (weg vom Betrachter)"""
    c = bpy.data.curves.new("tx", "FONT"); c.body = t; c.font = bpy.data.fonts.load(os.path.join(os.path.dirname(MODELS), "fonts", font + ".ttf")); c.size = h; c.extrude = d / 2; c.align_x = "CENTER"; c.align_y = "CENTER"; c.resolution_u = 4; o = bpy.data.objects.new("tx", c); bpy.context.collection.objects.link(o); bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(o); bpy.data.objects.remove(o); q = bpy.data.objects.new("tx", me); bpy.context.collection.objects.link(q); q.data.materials.clear(); q.data.materials.append(D(m)); xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]; q.data.transform(T(-(max(xs) + min(xs)) / 2, -(max(ys) + min(ys)) / 2, 0)); return q
# ---------------------------------------------------------------- Unter dem Bett
def hand():
    """Ein Handschuh, der aus dem Dunkel greift: Arm als langer Ringelstrumpf, Finger als eigene Teile mit Drehpunkt an der Wurzel. Ursprung = Boden"""
    def figur(nm, st, hd):
        pts = [(0, .10 * S(z * 1.7), z - .35) for z in np.linspace(0, 2.35, 18)]; ps = [schlauch(pts, [.34 - .11 * (i / 17) ** .7 for i in range(18)], D(st), 20)]; zo = pts[-1]
        ps += [torus("bu", (0, zo[1], zo[2] + .02), .25, .085, D(hd + "_strick"), 24, 10)] + [torus("bu", (0, zo[1], zo[2] + .15), .26, .085, D(hd + "_strick"), 24, 10)]
        pa = sphere("pa", (0, zo[1], zo[2] + .55), (.36, .20, .42), D(hd), 24, 18); ps.append(pa); ps += [M(lathe("kn", [(0, 0), (.10, 0), (.11, .03), (.08, .05), (0, .045)], lack("gelb"), 16), T(0, zo[1] - .185, zo[2] + .50) @ Rx(PI / 2))]
        ps += [tube("ra", [(x, zo[1] + .19, zo[2] + .40), (x * 1.1, zo[1] + .17, zo[2] + .78)], .022, D("lila"), 6) for x in (-.14, 0, .14)]; ex = []
        for i, (x, l, w) in enumerate(((-.26, .44, .20), (-.09, .54, .06), (.09, .52, -.06), (.26, .42, -.20))):
            f = [tube("fi", [(0, 0, 0), (0, -.02, l * .5), (0, -.06, l)], [.105, .100, .085], D(hd), 12), sphere("fk", (0, -.06, l), .088, D(hd), 12, 8)]; M_ = T(x, zo[1], zo[2] + .88 - .10 * abs(x) / .26 * 1.3) @ Ry(-w); e = teil("f%d" % i, f, .3); e.matrix_world = M_; ex.append(e)
        d = [tube("da", [(0, 0, 0), (.10, -.03, .18), (.14, -.08, .34)], [.115, .11, .09], D(hd), 12), sphere("dk", (.14, -.08, .34), .092, D(hd), 12, 8)]; e = teil("daumen", d, .3); e.matrix_world = T(.30, zo[1] - .02, zo[2] + .42) @ Ry(.75); ex.append(e); ganz(nm, ps, ex, ground=None, fest=False, dist=.5)
    figur("schattenhand", "nacht_streif", "nacht")
def nachtlicht():
    """Bodos Nachtlicht: eine Blechlaterne mit ausgestanzten Sternen und Monden, die sich dreht. Kind 'trommel'"""
    ps = [lathe("fu", [(0, 0), (.95, 0), (1.0, .10), (.85, .22), (.42, .34), (.26, .60), (.22, 1.25), (.36, 1.40), (.62, 1.48), (0, 1.5)], lack("rot"), 40), torus("fr", (0, 0, .20), .90, .06, BR(), 40, 8), torus("fr", (0, 0, 1.47), .62, .05, BR(), 36, 8)]
    ps += [tube("st", [(0, 0, 1.4), (0, 0, 3.7)], .05, BR(), 10), sphere("bi", (0, 0, 2.2), .30, D("leucht"), 20, 14)] + []
    t = []; n = 36; H0, H1, R_ = 1.56, 3.05, .74; L = {(4, 1), (5, 1), (4, 2), (5, 2), (13, 1), (14, 1), (13, 2), (14, 2), (22, 1), (23, 1), (22, 2), (23, 2), (31, 1), (32, 1), (31, 2), (32, 2)}
    for j in range(4):                       # Blechtrommel, an vier Stellen offen; dort sitzen die Schablonen
        for i in range(n):
            if (i, j) in L: continue
            a, b = math.tau * i / n, math.tau * (i + 1) / n; z0, z1 = H0 + (H1 - H0) * j / 4, H0 + (H1 - H0) * (j + 1) / 4; t.append(obj("bl", [(C(w) * q, S(w) * q, z) for q in (R_, R_ - .05) for w, z in ((a, z0), (b, z0), (b, z1), (a, z1))], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], lack("blau"), False))
    for k, i in enumerate((5, 14, 23, 32)): w = math.tau * i / n; t.append(M(ring_([(C(q) * .27, 0, S(q) * .36) for q in np.linspace(0, math.tau, 24, False)], .05, BR()), T(C(w) * R_, S(w) * R_, (H0 + H1) / 2) @ Rz(w + PI / 2))); t.append(M(sternform(.20, .09, .05, D("leucht")), T(C(w) * (R_ - .06), S(w) * (R_ - .06), (H0 + H1) / 2) @ Rz(w + PI / 2)))
    t += [torus("tr", (0, 0, z), R_, .06, BR(), 40, 8) for z in (H0, H1)] + [lathe("dk", [(0, .55), (.10, .55), (.16, .40), (.42, .26), (.80, .0), (.72, -.02), (.3, .16), (0, .22)], lack("rot"), 36, (0, 0, H1)), lathe("lu", [(0, 0), (.14, 0), (.14, .14), (0, .18)], BR(), 16, (0, 0, H1 + .5)), tube("gr", [(C(w) * .78, 0, H1 + .02 + S(w) * 1.15) for w in np.linspace(0, PI, 17)], .05, lack("gelb"), 10)] + [sphere("gk", (s * .78, 0, H1 + .02), .11, BR(), 14, 10) for s in (-1, 1)]
    ganz("drehnachtlicht", ps, [teil("trommel", t, .5)], [lathe("cb", [(0, 0), (.95, 0), (.95, .3), (.75, 1.5), (.75, 3.3), (0, 3.5)], DU(), 12)], .9, 14)
def staub():
    """Was unter so einem Bett alles liegt: Wollmaeuse, ein verlorener Socken, ein Buchstapel, ein Blechauto, ein Apfelbutzen"""
    o = sphere("wm", (0, 0, .62), .62, D("grau_strick"), 30, 20); displace(o, .20, 2.6, 3); ps = [o]; r = random.Random(8)
    for i in range(46): a, h = r.random() * math.tau, r.uniform(-.7, 1.0); q = math.sqrt(max(0, 1 - h * h)); n = Vector((C(a) * q, S(a) * q, h)); b = Vector((r.gauss(0, 1), r.gauss(0, 1), r.gauss(0, 1))).normalized(); p = Vector((0, 0, .62)) + n * .58; ps.append(tube("fu", [p, p + n * .16 + b * .08, p + n * .24 + b * .24], [.030, .022, .008], D("grau"), 5))
    for s in (-1, 1): ps += [sphere("au", (s * .20, -.56, .78), .15, D("auge"), 16, 12), sphere("pu", (s * .18, -.69, .77), .07, D("iris"), 12, 8)]
    ps += [tube("fl", [(.35, -.3, 1.05), (.5, -.35, 1.25), (.42, -.4, 1.42)], .018, D("rot"), 5)]; ganz("wollmaus", ps, ground=None, fest=False, dist=.4)
    # Socke, liegt krumm da und ist ein Huegel zum Draufspringen
    pts = [(-1.9, .5, .36), (-1.2, .15, .42), (-.4, 0, .50), (.4, -.05, .55), (1.0, .0, .55), (1.45, .35, .52), (1.6, .9, .48), (1.55, 1.5, .42)]; ps = [schlauch(fein3(pts, 5), [.40 + .14 * S(PI * min(1, i / 32)) for i in range(5 * 7 + 1)], D("gelb_streif"), 22), sphere("fe", (1.15, .05, .56), .56, D("rot"), 20, 14), sphere("sp", (1.55, 1.5, .44), .44, D("rot"), 20, 14)] + [torus("bd", (-1.9 - .1 * i, .56 + .05 * i, .36), .36, .07, D("rot_strick"), 20, 8, Euler((0, PI / 2, -.35))) for i in range(3)]; ganz("altesocke", ps, ground=0., dist=.8)
    ps = []; z = 0.
    for i, (c, w, h) in enumerate((("blau", 0.06, .34), ("rot", -.12, .46), ("gruen", .20, .30))):
        b = [q_((0, 0, 0), (2.3 - .15 * i, 1.7 - .1 * i, .05), D(c), .02), q_((0, 0, h - .05), (2.3 - .15 * i, 1.7 - .1 * i, .05), D(c), .02), q_((.03, 0, .05), (2.16 - .15 * i, 1.6 - .1 * i, h - .10), D("papier"), 0), M(lathe("rk", [(0, 0), (h / 2, 0), (h / 2, 1.7 - .1 * i), (0, 1.7 - .1 * i)], D(c), 14), T(-1.15 + .075 * i, .85 - .05 * i, h / 2) @ Rx(PI / 2))] + [brett((.45, -.851 + .05 * i, h / 2), (.5, .02, h * .4), D("gold_satin"), .004)]; [M(q, T(0, 0, z) @ Rz(w)) for q in b]; ps += b; z += h
    ganz("buchstapel", ps, ground=0., dist=.6)
    ps = [q_((0, 0, .30), (2.5, 1.15, .50), lack("rot"), .16), q_((-.15, 0, .78), (1.35, 1.0, .55), lack("rot"), .20), q_((-.15, 0, .86), (1.38, .82, .36), D("glas"), .08), q_((-.15, 0, .86), (1.12, 1.03, .36), D("glas"), .06), q_((0, 0, .26), (2.6, 1.0, .10), BR(), .03), lathe("sl", [(0, 0), (.06, 0), (.06, .55), (0, .55)], BR(), 10, (-1.3, 0, .55))]
    for x in (-.78, .80):
        for s in (-1, 1): ps += [M(lathe("rd", [(0, -.10), (.28, -.10), (.34, -.05), (.34, .05), (.28, .10), (0, .10)], D("iris"), 26), T(x, s * .56, .34) @ Rx(PI / 2)), M(lathe("rn", [(0, 0), (.15, 0), (.10, .05), (0, .06)], BR(), 18), T(x, s * .66, .34) @ Rx(s * -PI / 2 * -1 if s > 0 else PI / 2))]
    ps += [sphere("sw", (1.24, s * .36, .56), (.06, .13, .13), D("leucht"), 14, 10) for s in (-1, 1)] + [torus("sk", (-1.3, 0, 1.02), .16, .045, BR(), 16, 8, Euler((PI / 2, 0, 0))), torus("sk", (-1.3, 0, .74), .16, .045, BR(), 16, 8, Euler((PI / 2, 0, 0)))]; ganz("blechauto", ps, ground=0., dist=.6)
def fein3(P, k):
    o = []; Q = [Vector(p) for p in P]; Q = [2 * Q[0] - Q[1]] + Q + [2 * Q[-1] - Q[-2]]
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for j in range(k): t = j / k; o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return o + [Q[-2]]
def bodokette():
    """Bodos Leuchtsterne: ein einzelner Stern mit Nase und Backen (Ursprung = Oese oben) und die leere Kordel mit fuenf Haken (Ursprung = Mitte zwischen den beiden Naegeln)"""
    st = [M(sternform(.40, .22, .17, D("leucht")), T(0, 0, -.44)), torus("oe", (0, 0, -.02), .055, .018, BR(), 16, 6, Euler((PI / 2, 0, 0)))] + [tube("ok", [(0, 0, -.07), (0, 0, -.14)], .022, BR(), 6)]
    st += [sphere("au", (s * .10, -.095, -.42), (.030, .014, .042), D("holzdunkel"), 10, 8) for s in (-1, 1)] + [tube("mu", [(.075 * C(a), -.098, -.50 + .035 * S(a)) for a in np.linspace(PI + .3, math.tau - .3, 9)], .011, D("holzdunkel"), 6)] + [sphere("ba", (s * .165, -.085, -.485), (.035, .012, .026), D("koralle"), 10, 6) for s in (-1, 1)]
    ganz("bodostern", st, ground=None, fest=False, dist=.3); reset()
    f = lambda y: (.0, y, -.95 * (1 - (y / 3.6) ** 2)); ps = [tube("ko", [f(y) for y in np.linspace(-3.6, 3.6, 40)], .032, D("gold_satin"), 8)]
    for s in (-1, 1): ps += [M(lathe("na", [(0, 0), (.10, 0), (.10, .03), (.03, .05), (.025, .22), (0, .22)], BR(), 14), T(.12, s * 3.6, 0) @ Ry(-PI / 2)), sphere("kn", (0, s * 3.6, 0), .075, D("gold_satin"), 12, 8)]
    for i in range(5): y = -2.6 + 1.3 * i; x, _, z = f(y); ps.append(torus("ha", (x, y, z - .06), .045, .014, BR(), 14, 6, Euler((0, PI / 2, 0))))
    ganz("bodokette", ps, ground=None, fest=False, dist=.3)
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
