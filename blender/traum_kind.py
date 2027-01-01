"""Schlummerland, Kinderzimmer: Waende, Mobile, Domino, Murmelbahn, Brummkreisel, Aufklappbuch, Spielzeugkiste.  blender -b --python traum_kind.py -- waende mobile domino murmel brummbert buch kiste     Vorn = -y"""
import os, sys, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_ufer import *
FARB = ("rot", "blau", "gelb", "gruen", "rosa")
def klotz_(c, s, m, zeichen=None, yaw=0., zm="creme"):
    """Bauklotz mit vertieftem Feld und erhabenem Zeichen auf allen vier Seiten; c = Mitte unten"""
    w, d, h = s; ps = [q_((0, 0, 0), (w, d, h), lack(m), min(w, d, h) * .07)]
    for k in range(4):
        b = w if k % 2 == 0 else d; t = d if k % 2 == 0 else w; r = ring_([(x, -t / 2 - .006, h / 2 + z) for x, z in umriss(b * .76, h * .76, 7., 36)], min(b, h) * .022, NATUR(), 5); M(r, Rz(k * PI / 2)); ps.append(r)
        if zeichen: o = schrift(zeichen[k % len(zeichen)], h * .50, lack(zm), .03, .006, "LilitaOne"); ps.append(M(o, Rz(k * PI / 2) @ T(0, -t / 2 - .005, h / 2)))
    [M(p, T(*c) @ Rz(yaw)) for p in ps]; return ps
def waende():
    # Wand mit Tapete, Sockel, Bordüre und Fenster; 16 m breit, 15 m hoch. Aus der Ferne sieht man, dass es nur Kulisse ist: hinten Latten
    for nm, fen in (("kindwand0", False), ("kindwand1", True)):
        W, H = 16., 15.; ps = []
        if fen:
            x0, x1, z0, z1 = -3.6, 3.6, 4.6, 11.8
            ps += [brett((-(W / 2 + 3.6) / 2, 0, H / 2), (W / 2 - 3.6, .5, H), D("himmel_stern"), .02), brett(((W / 2 + 3.6) / 2, 0, H / 2), (W / 2 - 3.6, .5, H), D("himmel_stern"), .02), brett((0, 0, z0 / 2), (7.2, .5, z0), D("himmel_stern"), .02), brett((0, 0, (z1 + H) / 2), (7.2, .5, H - z1), D("himmel_stern"), .02)]
            ps += [brett((s * 3.75, 0, 8.2), (.55, .95, 8.1), lack("creme"), .08) for s in (-1, 1)] + [brett((0, 0, 12.1), (8.6, 1.0, .6), lack("creme"), .08), brett((0, -.35, 4.4), (8.8, 1.7, .42), lack("creme"), .08), brett((0, 0, 8.2), (.28, .30, 7.2), lack("creme"), .05), brett((0, 0, 8.2), (7.2, .30, .28), lack("creme"), .05)]
            ps += [tube("st", [(-5.2, -.95, 12.75), (5.2, -.95, 12.75)], .13, lack("gelb"), 12)] + [sphere("sk", (s * 5.35, -.95, 12.75), .28, lack("rot"), 16, 12) for s in (-1, 1)] + [brett((s * 4.8, -.55, 12.75), (.16, .9, .3), lack("gelb"), .03) for s in (-1, 1)]
            for s in (-1, 1): ps.append(tuch(lambda u, v, s=s: (s * (5.0 - u * (2.1 - 1.3 * S(PI * min(1, v * 1.55)))), -.95 - .20 * S(u * 34) * (.5 + .5 * v) - .05, 12.72 - v * 8.9), 56, 18, D("rosa_punkt"), .06))
            for s in (-1, 1): ps.append(torus("rb", (s * 4.25, -1.0, 7.6), .78, .10, D("gold_satin"), 24, 8))
            ps += klotz_((-2.3, -.75, 4.61), (.9, .9, .9), "rot", "N", .2) + klotz_((2.2, -.7, 4.61), (.9, .9, .9), "blau", "A", -.3)
        else: ps.append(brett((0, 0, H / 2), (W, .5, H), D("himmel_stern"), .02))
        ps += [brett((0, -.30, .75), (W, .22, 1.5), lack("creme"), .06), brett((0, -.36, 1.56), (W, .34, .20), lack("creme"), .05), brett((0, -.30, 13.3), (W, .10, 1.5), D("gelb_punkt"), .02), brett((0, -.33, 14.12), (W, .16, .16), lack("rot"), .03), brett((0, -.33, 12.5), (W, .16, .14), lack("rot"), .03), brett((0, -.10, 15.06), (W, .95, .34), lack("creme"), .06)]
        ps += [brett((x, .42, H / 2), (.35, .35, H), NATUR(), .03) for x in (-6.8, -2.3, 2.3, 6.8)] + [brett((0, .42, z), (W, .3, .35), NATUR(), .03) for z in ((1.5, 13.8) if fen else (1.5, 7.5, 13.8))]
        if not fen:          # Bilderrahmen und Messlatte
            for x, z, w, h, c, b in ((-4.6, 8.6, 3.4, 2.8, "gelb", "rakete"), (.4, 9.4, 2.6, 3.2, "rot", "mond"), (4.9, 8.2, 3.2, 3.6, "gruen", "schiff")):
                ps += [netzgitter(12, 12, lambda u, v, x=x, z=z, w=w, h=h: (x + (u - .5) * w, -.345, z + (v - .5) * h), D("creme"))] + [brett((x + s * w / 2, -.36, z), (.26, .24, h + .26), lack(c), .05) for s in (-1, 1)] + [brett((x, -.36, z + s * h / 2), (w + .26, .24, .26), lack(c), .05) for s in (-1, 1)]; y = -.365
                if b == "rakete": ps += [lathe("ra", [(0, -.8), (.34, -.8), (.40, 0), (.28, .55), (0, 1.0)], lack("rot"), 20, (0, 0, 0)), sphere("rf", (0, -.36, .15), (.16, .08, .16), D("himmel"), 14, 8)]; [M(q, T(x, y, z) @ Matrix.Diagonal((1, .12, 1, 1)) @ Ry(.35)) for q in ps[-2:]]; ps += [sphere("ss", (x + a, y, z + b_), (.07, .03, .07), lack("gelb"), 8, 6) for a, b_ in ((-1.2, .8), (1.2, -.7), (1.25, .9), (-1.1, -.9), (-.4, 1.0))]
                elif b == "mond": ps += [M(lathe("mo", [(0, -.03), (.85, -.03), (.85, .03), (0, .04)], lack("gelb"), 32), T(x, y, z) @ Rx(PI / 2)), M(lathe("m2", [(0, -.03), (.72, -.03), (.72, .05), (0, .05)], D("creme"), 32), T(x + .36, y - .012, z + .12) @ Rx(PI / 2))] + [sphere("ss", (x + a, y, z + b_), (.08, .03, .08), lack("blau"), 8, 6) for a, b_ in ((.7, .9), (.9, -.7), (-.8, 1.2))]
                else: ps += [M(obj("sf", [(-.95, 0, 0), (.95, 0, 0), (.62, 0, -.55), (-.62, 0, -.55)], [(0, 1, 2, 3)], lack("blau")), T(x, y + .01, z - .35)), obj("se", [(x - .05, y, z - .2), (x - .05, y, z + 1.1), (x - .9, y, z - .2)], [(0, 1, 2)], D("rosa")), obj("s2", [(x + .08, y, z - .2), (x + .08, y, z + .9), (x + .75, y, z - .2)], [(0, 1, 2)], D("gelb"))]; [mod(q, "SOLIDIFY", thickness=.04, offset=0.) for q in ps[-3:]]; ps.append(tube("we", [(x - 1.3 + .26 * i, y, z - 1.0 + .08 * S(i * 1.6)) for i in range(11)], .04, D("himmel"), 6))
            ps += [brett((7.1, -.29, 4.6), (1.1, .09, 5.8), lack("gelb"), .03)] + [brett((7.1 - .30 + (.10 if i % 5 == 0 else 0), -.345, 2.0 + i * .27), (.46 if i % 5 == 0 else .26, .03, .04), D("holzdunkel"), .004) for i in range(20)] + [M(schrift(str(t), .5, lack("rot"), .012, .003, "LilitaOne"), T(7.32, -.34, z)) for t, z in ((1, 3.35 - .0), (2, 4.70), (3, 6.05))]
        fertig(nm, ps, dist=1.6)
def mobile():
    def platte(nm, um, m, dick=.34, deko=()):
        """flaches Kissen in einer Form, haengt an drei Kordeln von der Mitte oben"""
        n = len(um); L = [(0., .90), (.05, .985), (dick / 2, 1.0), (dick - .05, .985), (dick, .90)]; v = [(x * s, y * s, z - dick) for z, s in L for x, y in um]; f = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(len(L) - 1) for i in range(n)] + [list(range(n))[::-1], list(range(4 * n, 5 * n))]
        o = obj(nm, v, f, D(m)); ps = [o, ring_([(x * 1.0, y * 1.0, -dick / 2) for x, y in um], .055, D("gold_satin"), 6)] + list(deko); R = .74 * min(math.hypot(x, y) for x, y in um) + .25
        for a in (0.5, 2.6, 4.7): i = min(range(n), key=lambda j: abs((math.atan2(um[j][1], um[j][0]) - a + PI) % math.tau - PI)); x, y = um[i]; ps += [tube("ko", [(x * .93, y * .93, 0), (x * .5, y * .5, 2.4), (0, 0, 4.2)], .032, D("rosa_satin"), 6), sphere("kk", (x * .93, y * .93, .03), .10, lack("gelb"), 10, 8)]
        ps.append(torus("ri", (0, 0, 4.34), .15, .035, BR(), 18, 6, Euler((PI / 2, 0, 0)))); fertig(nm, ps, ground=None)
    fl = lambda x, y, r, c: lathe("fl", [(r, 0), (r * .9, .022), (0, .028)], D(c), 20, (x, y, 0))
    kr = [(1.75 * C(a), 1.75 * S(a)) for a in np.linspace(0, math.tau, 49)[:-1]]; platte("mobile_mond", kr, "gelb", deko=[fl(.5, .4, .34, "creme"), fl(-.6, -.2, .24, "creme"), fl(.1, -.85, .2, "creme"), fl(-.3, .9, .18, "creme")])
    st = [];
    for i in range(10): a = PI / 2 + i * PI / 5; r = 1.95 if i % 2 == 0 else 1.28; st.append((r * C(a), r * S(a)))
    sw = [];
    for i in range(10): a, b, c = Vector((*st[i - 1], 0)), Vector((*st[i], 0)), Vector((*st[(i + 1) % 10], 0)); t0, t1 = b.lerp(a, .4), b.lerp(c, .4); sw += [(t0 * (1 - t) ** 2 + b * 2 * t * (1 - t) + t1 * t * t).to_2d()[:] for t in (0, .25, .5, .75)]
    platte("mobile_stern", sw, "rosa_stern"); wo = [((1.62 + .17 * abs(S(a * 3))) * C(a) * 1.08, (1.50 + .17 * abs(S(a * 3))) * S(a)) for a in np.linspace(0, math.tau, 61)[:-1]]; platte("mobile_wolke", wo, "creme_strick"); hz = umriss(3.3, 3.0, 2.6, 52); platte("mobile_fisch", hz, "blau_punkt")
    # Kreuz aus zwei Holzstangen (Laenge 1 m je Arm wird im Spiel gestreckt), Nabe, Motor, Galgen
    ps = [lathe("na", [(0, -.5), (.35, -.5), (.55, -.3), (.55, .2), (.35, .45), (.2, .7), (0, .7)], lack("rot"), 28)] + [torus("nr", (0, 0, -.05), .56, .05, BR(), 30, 8)]; fertig("mobile_nabe", ps, False, ground=None)
    ps = [M(lathe("ar", [(0, 0), (.16, 0), (.13, .1), (.13, 6.9), (.16, 7.0), (0, 7.0)], lack("creme"), 14), Ry(PI / 2)), sphere("kg", (7.05, 0, 0), .26, lack("rot"), 16, 12)] + [M(torus("bb", (0, 0, 0), .145, .035, D("rosa_satin"), 16, 6), T(x, 0, 0) @ Ry(PI / 2)) for x in np.arange(.8, 6.8, .75)]; fertig("mobile_arm", ps, False, ground=None)
    ps = [lathe("fu", [(0, 0), (2.4, 0), (2.5, .15), (2.3, .5), (.9, .8), (.55, 1.2), (.45, 1.6), (0, 1.6)], lack("blau"), 40), tube("ma", [(0, 0, 1.4), (0, 0, 24.5), (0, -.8, 27.4), (0, -2.8, 29.4), (0, -5.6, 30.0), (0, -13.5, 30.0)], .42, lack("creme"), 20)]; ps += [torus("sr", (0, 0, z), .47, .10, lack(c), 28, 8) for z, c in ((1.7, "rot"), (8., "gelb"), (15., "rosa"), (22., "gruen"))] + [sphere("sp", (0, -13.6, 30.0), .62, lack("rot"), 22, 16), lathe("mo", [(0, 0), (.9, 0), (1.05, .15), (1.05, .9), (.9, 1.05), (.3, 1.15), (0, 1.15)], lack("blau"), 32, (0, -13.5, 28.35)), M(torus("sc", (0, 0, 0), .32, .07, BR(), 22, 8), T(0, -14.75, 28.9) @ Rx(PI / 2)), tube("sa", [(0, -14.4, 28.9), (0, -14.8, 28.9)], .06, BR(), 8)]; fertig("mobile_galgen", ps)
def domino():
    for h in (3, 4, 5, 6):
        W, TI = 2.5, .95; ps = [q_((0, 0, 0), (W, TI, h), lack("creme"), .14)]
        for s in (-1, 1):
            ps.append(brett((0, s * (TI / 2 + .004), h / 2), (W * .80, .03, .09), D("holzdunkel"), .01))
            for k, n in ((0, h - 2), (1, (h * 3) % 6 + 1)):
                q = h / 4; P = {1: [(0, 0)], 2: [(-1, 1), (1, -1)], 3: [(-1, 1), (0, 0), (1, -1)], 4: [(-1, 1), (1, 1), (-1, -1), (1, -1)], 5: [(-1, 1), (1, 1), (0, 0), (-1, -1), (1, -1)], 6: [(-1, 1), (1, 1), (-1, 0), (1, 0), (-1, -1), (1, -1)]}[n]
                for a, b in P: ps.append(M(lathe("au", [(0, .012), (.20, .012), (.23, .002), (.23, -.03)], lack(("rot", "blau", "gruen", "gelb")[h - 3]), 18), T(a * .62, s * TI / 2, q + k * h / 2 + b * min(.42, q * .52)) @ Rx(s * -PI / 2)))
        ps.append(brett((0, 0, h + .012), (W * .78, TI * .55, .03), D(("koralle_cord", "blau_cord", "mint_cord", "gelb_cord")[h - 3]), .01)); fertig("domino%d" % h, ps)
MURMEL = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "level", "murmel.json"))) if os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "level", "murmel.json")) else None
def murmel():
    R = 1.5; o = sphere("gl", (0, 0, 0), R, D("klarglas"), 48, 32); ps = [o]
    for k in range(4): a0 = k * PI / 2; ps.append(M(tuch(lambda u, v, a0=a0: ((.15 + 1.12 * v * S(PI * (.08 + .84 * u))) * C(a0 + u * 2.6 + v * .5), (.15 + 1.12 * v * S(PI * (.08 + .84 * u))) * S(a0 + u * 2.6 + v * .5), (u - .5) * 2.35), 26, 6, D(("blau", "koralle", "gelb", "mint")[k]), .05), Rx(.3)))
    fertig("murmel", ps, False, ground=None, dist=.01, rays=4)
    # Bahn: zwei Holzschienen mit Schwellen und Stuetzen, folgt genau dem Weg aus level/murmel.json (x, hoch, z im Spiel)
    P = [Vector((x, -z, y)) for x, y, z in MURMEL["bahn"]]; N = len(P); ps = [[], [], [], []]; T_ = [(P[min(N - 1, i + 1)] - P[max(0, i - 1)]).normalized() for i in range(N)]; q = [t.cross(Vector((0, 0, 1))).normalized() for t in T_]
    k = lambda i: min(3, i * 4 // N)
    for part in range(4):
        a, b = part * N // 4, min(N - 1, (part + 1) * N // 4)
        for s in (-1, 1): ps[part] += [tube("sc", [P[i] + q[i] * s * 1.02 + Vector((0, 0, -R + .46)) for i in range(a, b + 1)], .19, lack("rot" if s < 0 else "blau"), 10), tube("sr", [P[i] + q[i] * s * 1.22 + Vector((0, 0, -R + .30)) for i in range(a, b + 1)], .11, lack("gelb"), 8)]
    for i in range(2, N - 1, 4):
        m = P[i] + Vector((0, 0, -R + .10)); ps[k(i)].append(box("sw", m, (2.9, .34, .18), NATUR(), .03, 1, Matrix((q[i], T_[i], q[i].cross(T_[i]))).transposed().to_euler()))
    for i, unten in MURMEL["stuetzen"]:
        m = P[i] + Vector((0, 0, -R)); h = m.z - unten; z0 = Vector((m.x, m.y, unten)); ps[k(i)] += [lathe("fu", [(0, 0), (.75, 0), (.78, .1), (.5, .3), (.26, .5), (.24, h - .5), (.45, h - .2), (.45, h), (0, h)], lack(FARB[i % 5]), 18, z0)] + [torus("fr", z0 + Vector((0, 0, h * f)), .27, .06, lack("creme"), 18, 6) for f in (.33, .66) if h > 3]
    for j, p in enumerate(ps): fertig("murmelbahn%d" % j, p, ground=None, dist=1.0, rays=10)
    # Hindernisse: Balken quer, Tor mit zwei Kloetzen, Pendel
    # Ursprung der Hindernisse: 1.5 unter der Murmelmitte, dort liegt der Querbalken unter den Schienen
    fuss = lambda w: [brett((0, 0, .0), (w, .5, .34), NATUR(), .05)]
    ps = fuss(5.4) + [brett((s * 2.3, 0, 2.75), (.55, .55, 5.6), lack("gelb"), .05) for s in (-1, 1)] + [brett((0, 0, 3.45), (4.9, .46, .46), lack("rot"), .06)] + [sphere("kn", (s * 2.3, 0, 5.72), .33, lack("blau"), 16, 12) for s in (-1, 1)]; fertig("murmel_balken", ps, ground=None)
    reset(); ps = fuss(6.2) + [brett((s * 2.75, 0, 4.9), (.5, .5, 10.0), lack("blau"), .05) for s in (-1, 1)] + [brett((0, 0, 9.9), (6.4, .6, .6), lack("gelb"), .06), M(lathe("lg", [(0, -.5), (.3, -.5), (.3, .5), (0, .5)], BR(), 18), T(0, 0, 9.5) @ Rx(PI / 2))] + [sphere("kn", (s * 2.75, 0, 10.1), .36, lack("rot"), 16, 12) for s in (-1, 1)]; fertig("murmel_galgen", ps, ground=None)
    reset(); ps = [brett((0, 0, -2.5), (.10, .10, 5.0), BR(), .02)]; o = lathe("pe", [(0, -.28), (.9, -.28), (1.0, -.1), (1.0, .1), (.9, .28), (0, .28)], lack("rosa"), 32); M(o, T(0, 0, -5.9) @ Rx(PI / 2)); ps += [o] + [M(lathe("pr", [(.5, 0), (.62, .05), (.74, 0)], lack("gelb"), 30), T(0, s * .28, -5.9) @ Rx(-s * PI / 2)) for s in (-1, 1)]; fertig("murmel_pendel", ps, False, ground=None)
def teppich():
    """runder Spielteppich, 21 m, mit Ringen und Randfransen"""
    ps = []; 
    for i, (r0, r1, m) in enumerate(((0, 2.2, "gelb_cord"), (2.2, 4.4, "creme"), (4.4, 7.0, "blau_cord"), (7.0, 9.2, "creme"), (9.2, 10.4, "rot_cord"))): ps.append(netzgitter(96, 4, lambda u, v, r0=r0, r1=r1: ((r0 + (r1 - r0) * v) * C(-u * math.tau), (r0 + (r1 - r0) * v) * S(-u * math.tau), .075), D(m)))
    ps.append(lathe("rd", [(10.4, .075), (10.46, .05), (10.46, 0)], D("rot_cord"), 96)); ps += [torus("nt", (0, 0, .075), r, .035, D("rosa_satin"), 96, 6) for r in (2.2, 4.4, 7.0, 9.2, 10.38)]
    for k in range(8): a = k * PI / 4; ps.append(M(tuch(lambda u, v: ((u - .5) * 1.5 * (1 - v), -8.9 + v * 1.7, .095), 6, 4, D("gelb" if k % 2 else "koralle"), .02), Rz(a)))
    ps += [M(tuch(lambda u, v: ((u - .5) * .22, -10.44 - v * .5, .05 - .035 * v), 2, 2, D("creme"), .02), Rz(k * math.tau / 90)) for k in range(90)]; fertig("spielteppich", ps, False)
def brummbert():
    """Brummkreisel mit Gesicht. Teile: brummbert (dreht sich), augen_boese, augen_wirr, maul, kopf (Druckknopf oben)"""
    R = 1.5; pr = [(0, 0), (.10, .02), (.16, .22), (.34, .46), (.95, .86), (1.38, 1.30), (1.5, 1.72), (1.44, 2.05), (1.12, 2.42), (.62, 2.66), (.34, 2.74), (0, 2.76)]
    def r_(z): return np.interp(z, [p[1] for p in pr], [p[0] for p in pr])
    ps = []; Z = [0, .22, .46, .86, 1.30, 2.14, 2.42, 2.76]; C_ = (BR(), BR(), lack("blau"), lack("gelb"), lack("rot"), lack("gelb"), lack("blau"))
    for i in range(7): zz = np.linspace(Z[i], Z[i + 1], 8); ps.append(lathe("k%d" % i, [(float(r_(z)), z) for z in zz], C_[i], 56))
    ps += [torus("kr", (0, 0, z), float(r_(z)) + .01, .045, BR(), 56, 8) for z in (.86, 1.30, 2.14, 2.42)]
    for k in range(16): a = k * math.tau / 16; z = 1.08; r = float(r_(z)); ps.append(M(box("ro", (0, 0, 0), (.16, .05, .28), lack("creme") if k % 2 else lack("rot"), .02, 1, Euler((.72, 0, 0))), Rz(a) @ T(0, -r - .0, z)))
    for k in range(10): a = k * math.tau / 10; z = 2.28; r = float(r_(z)); ps.append(M(sphere("pk", (0, 0, 0), (.13, .04, .11), lack("creme"), 12, 8), Rz(a) @ T(0, -r, z) @ Rx(-.65)))
    kopf = [lathe("st", [(0, 2.74), (.13, 2.74), (.13, 3.20), (0, 3.20)], BR(), 18), lathe("kn", [(0, 3.16), (.40, 3.16), (.52, 3.24), (.55, 3.40), (.46, 3.54), (.25, 3.62), (0, 3.64)], lack("rot"), 32), torus("kt", (0, 0, 3.2), .44, .05, BR(), 28, 8)]
    v = lambda x, z, d=.0: (x, -math.sqrt(max(.01, float(r_(z)) ** 2 - x * x)) - d, z)
    boese = []; wirr = []
    for s in (-1, 1):
        p = v(s * .40, 1.80); boese += [sphere("ew", (p[0], p[1] + .06, p[2]), (.27, .16, .25), D("auge"), 24, 16), sphere("pu", v(s * .34, 1.76, .10), (.10, .05, .12), D("iris"), 16, 12), sphere("gl", v(s * .34 + .04, 1.82, .15), (.03, .015, .035), D("auge"), 8, 6), tube("br", [v(s * .12, 1.88, .12), v(s * .38, 2.04, .13), v(s * .68, 2.16, .05)], [.055, .070, .03], D("holzdunkel"), 10)]
        wirr += [sphere("ew", (p[0], p[1] + .06, p[2]), (.27, .16, .25), D("auge"), 24, 16), tube("sp", [v(s * .40 + .20 * (1 - t) * C(t * 15), 1.80 + .19 * (1 - t) * S(t * 15), .115 + .03 * t) for t in np.linspace(0, .95, 44)], .018, D("iris"), 6), tube("br", [v(s * .14, 2.08, .08), v(s * .40, 2.18, .08), v(s * .66, 2.08, .05)], [.03, .05, .03], D("holzdunkel"), 10)]
    maul = [sphere("ma", v(0, 1.47, -.05), (.34, .12, .11), D("mund"), 24, 14)] + [brett(v(x, 1.52, .04), (.11, .05, .09), D("auge"), .012) for x in (-.18, -.06, .06, .18)] + [tube("li", [v(.35 * C(a), 1.47 + .12 * S(a), .05) for a in np.linspace(0, math.tau, 29)], .025, lack("rot"), 7)]
    o = [join(ps, "brummbert")]; bake_ao(o[0], dist=.6, rays=14); wear(o[0]); o[0].name = "brummbert"
    for n, q in (("kopf", kopf), ("augen_boese", boese), ("augen_wirr", wirr), ("maul", maul)): e = join(q, n); bake_ao(e, dist=.2, rays=10); wear(e); e.name = n; o.append(e)
    export("brummbert", o)
    reset(); k = .34; ps = [lathe("k%d" % i, [(float(r_(z)) * k, z * k) for z in np.linspace(Z[i], Z[i + 1], 6)], (BR(), BR(), lack("gruen"), lack("creme"), lack("rosa"), lack("creme"), lack("gruen"))[i], 28) for i in range(7)] + [lathe("st", [(0, .93), (.045, .93), (.045, 1.10), (.15, 1.10), (.16, 1.16), (.08, 1.22), (0, 1.22)], BR(), 16)]
    for s in (-1, 1): ps += [sphere("ew", (s * .13, -.44, .62), (.09, .05, .085), D("auge"), 14, 10), sphere("pu", (s * .115, -.487, .61), (.035, .02, .04), D("iris"), 10, 8), tube("br", [(s * .04, -.50, .66), (s * .22, -.46, .74)], .02, D("holzdunkel"), 6)]
    fertig("brummkind", ps, False, dist=.3)
# ---------------------------------------------------------------- Aufklappbuch
P = lambda c: D("pappe" + c)
def karton(pt, z0=0., dick=.10, m="creme", y=0., rand="creme"):
    """ausgeschnittene Pappe: Umriss in x/z, steht auf z0, vorn bei y"""
    n = len(pt); o = obj("kt", [(x, y + d, z + z0) for d in (0, dick) for x, z in pt], [list(range(n)), list(range(n, 2 * n))[::-1]], P(m), False); r = obj("kr", [(x, y + d, z + z0) for d in (0, dick) for x, z in pt], [(i + n, (i + 1) % n + n, (i + 1) % n, i) for i in range(n)], P(rand), False); return [o, r]
def rund(x, z, r, n=20, ry=None, a0=0., a1=math.tau): return [(x + r * C(a), z + (ry or r) * S(a)) for a in np.linspace(a0, a1, n + 1)[:n if a1 - a0 >= math.tau - .01 else None]]
def kiste_(w, d, h, m, lasche=True):
    """Pappkasten: gefaltete Kanten, oben begehbar, unten mit Klebelaschen"""
    ps = [q_((0, 0, 0), (w, d, h), P(m), .025), q_((0, 0, h), (w + .16, d + .16, .07), P("creme"), .02)]
    if lasche: ps += [q_((0, s * (d / 2 + .16), 0), (w * .86, .34, .03), P("creme"), .01) for s in (-1, 1)]
    return ps
def punkt(x, z, r, m, y, ry=None): return M(lathe("pk", [(r, 0), (r * .98, .025), (0, .025)], P(m), 24), T(x, y, z) @ Rx(PI / 2) @ Matrix.Diagonal((1, (ry or r) / r, 1, 1)))
def strich(pt, m, y, b=.035): return tube("sr", [(x, y, z) for x, z in pt], b, P(m), 5)
def buch():
    # Buch liegt offen, Ruecken in der Mitte (laengs y). Oben 20 x 12 m, Seiten leicht gewoelbt
    W, TI = 10., 12.; ps = [q_((s * (W / 2 + .25), 0, 0), (W + .1, TI + .8, .22), P("rot"), .08) for s in (-1, 1)] + [q_((0, 0, 0), (.9, TI + .8, .16), P("rot"), .05)]
    for s in (-1, 1):
        f = lambda u, v, s=s: (s * (.05 + u * W), s * (v - .5) * TI, .22 + .62 * (min(1, u * 9) ** .6) * (1 - .10 * u)); ps.append(netzgitter(24, 3, f, P("creme")))
        ps += [obj("se", [(s * (.05 + u * W), t * TI / 2, z) for u in np.linspace(0, 1, 25) for z in (.20, .22 + .62 * (min(1, u * 9) ** .6) * (1 - .10 * u))], [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(24)], P("gelb"), False) for t in (-1, 1)] + [obj("sa", [(s * (.05 + W), y, z) for y in (-TI / 2, TI / 2) for z in (.20, .78)], [(0, 1, 3, 2)], P("gelb"), False)]
        ps += [tube("bl", [(s * (.05 + W) + s * .006, -TI / 2, z), (s * (.05 + W) + s * .006, TI / 2, z)], .010, P("braun"), 4) for z in np.arange(.28, .76, .09)] + [tube("bl", [(s * (.9 + u * (W - .9)), t * (TI / 2 + .006), z) for u in (0, 1)], .010, P("braun"), 4) for z in np.arange(.28, .74, .09) for t in (-1, 1)]
    ps += [M(tuch(lambda u, v: ((u - .5) * .55, -6.0 - v * 2.6, .80 - 1.05 * v ** .7 * .74), 4, 12, D("rot_satin"), .03), T(.6, 0, 0))]; fertig("buch", ps, dist=1.2)
    def blatt_(): o = netzgitter(30, 3, lambda u, v: (u * 10., (v - .5) * 12., 0), P("creme")); mod(o, "SOLIDIFY", thickness=.05, offset=0.); return [o, tube("br", [(.3, 0, .0), (.3, .01, .0)], .01, P("braun"), 4)]
    reset(); fertig("buchseite", blatt_(), False, ground=None, dist=.01, rays=4)
    # Umblaetterlasche
    reset(); ps = karton([(-.9, 0), (.9, 0), (.9, 1.1), (.55, 1.5), (-.55, 1.5), (-.9, 1.1)], 0, .12, "rot", -.06) + [M(torus("ri", (0, 0, 0), .26, .05, BR(), 20, 8), T(0, -.08, .95) @ Rx(PI / 2))] + [strich([(-.45, .42), (.30, .42)], "creme", -.075, .05), strich([(.10, .60), (.32, .42), (.10, .24)], "creme", -.075, .05)]; fertig("pop_lasche", ps, False, dist=.3)
    zinn = lambda w, h, n: [(-w / 2, 0)] + sum([[(-w / 2 + w * (2 * i) / (2 * n - 1), h + .55), (-w / 2 + w * (2 * i + 1) / (2 * n - 1), h + .55)] + ([(-w / 2 + w * (2 * i + 1) / (2 * n - 1), h), (-w / 2 + w * (2 * i + 2) / (2 * n - 1), h)] if i < n - 1 else []) for i in range(n)], []) + [(w / 2, 0)]
    def steine(w, h, y, seed, m="creme"):
        r = random.Random(seed); return [strich([(x, z), (x + .42, z), (x + .42, z + .20), (x, z + .20), (x, z)], m, y, .018) for x, z in ((r.uniform(-w / 2 + .2, w / 2 - .65), r.uniform(.3, max(.4, h - .5))) for _ in range(int(w * h * .55)))]
    fens = lambda x, z, y, m="nacht", b=.28: karton([(x - b, z), (x + b, z)] + rund(x, z + .5, b, 8, None, 0, PI), 0, .04, m, y - .03) + [strich([(x - b - .05, z)] + [(x + b + .05, z)] + [(x + (b + .05) * C(a), z + .5 + (b + .05) * S(a)) for a in np.linspace(0, PI, 9)] + [(x - b - .05, z)], "creme", y - .035, .03)]
    fahne = lambda x, z, m: [tube("fs", [(x, .05, z), (x, .05, z + 1.5)], .035, P("braun"), 6)] + karton([(x, z + .85), (x + .95, z + 1.15), (x, z + 1.45)], 0, .03, m, .035)
    # Seite 1: Schloss
    reset(); ps = karton(zinn(6., 4.6, 6), 0, .12, "grau", 0) + karton(zinn(2.6, 7.2, 3) , 0, .12, "rosa", -.5) + [M(q, T(-4.6, -.25, 0)) for q in karton(zinn(2.2, 6.0, 3), 0, .12, "himmel", 0) + fens(0, 3.6, 0) + steine(2.0, 3.2, -.01, 3) + karton([(-1.35, 6.4), (1.35, 6.4), (0, 8.8)], 0, .12, "blau", -.06) + fahne(0, 8.7, "gelb")] + [M(q, T(4.6, -.25, 0)) for q in karton(zinn(2.2, 5.4, 3), 0, .12, "gelb", 0) + fens(0, 3.0, 0) + steine(2.0, 2.6, -.01, 4, "orange") + karton([(-1.35, 5.8), (1.35, 5.8), (0, 8.0)], 0, .12, "rot", -.06) + fahne(0, 7.9, "blau")]
    ps += steine(5.6, 4.4, -.01, 7) + steine(2.3, 3.0, -.51, 8) + fens(0, 4.6, -.5) + karton([(-.75, 0), (.75, 0)] + rund(0, 1.5, .75, 12, None, 0, PI), 0, .05, "braun", -.56) + [strich([(x, .05), (x, 1.5 + math.sqrt(.5625 - x * x) - .05)], "nacht", -.57, .02) for x in (-.4, 0, .4)] + karton([(-1.6, 7.7), (1.6, 7.7), (0, 10.4)], 0, .12, "rot", -.56) + fahne(0, 10.2, "rosa") + [q_((x, .5, 0), (.12, 1.0, 1.6), P("creme"), .02) for x in (-2.4, 2.4, -4.6, 4.6)]
    fertig("pop_schloss", ps, False, dist=.8)
    for i, (h, m, sm) in enumerate(((1.5, "grau", "creme"), (3.0, "rosa", "creme"), (4.5, "gelb", "orange"), (5.6, "himmel", "creme"))):
        reset(); ps = kiste_(2.5, 1.9, h, m) + steine(2.3, h, -.96, i) + fens(0, h * .42, -.95, "nacht", .26) + sum([[q_((x, y, h + .07), (.44, .16, .30), P(m), .02)] for x in (-1.02, 1.02) for y in (.85,)], []); fertig("pop_turm%d" % i, ps)
    # Seite 2: Wald
    reset(); ps = []
    for i, (x, h, r, m, y) in enumerate(((-7.0, 6.2, 1.9, "gruen", .2), (-4.0, 7.4, 2.2, "gruen", -.1), (-.6, 6.4, 2.1, "gelb", .25), (2.6, 7.8, 2.3, "gruen", -.15), (5.6, 6.0, 1.9, "orange", .2), (7.6, 7.0, 1.7, "gruen", -.1))): ps += karton([(x - .28, 0), (x + .28, 0), (x + .20, h - r), (x - .20, h - r)], 0, .10, "braun", y) + karton([(x + (r + .16 * S(a * 9)) * C(a), h - .2 + (r + .16 * S(a * 9)) * S(a)) for a in np.linspace(0, math.tau, 61)[:-1]], 0, .10, m, y - .11) + [strich([(x + r * .5 * C(a), h - .2 + r * .5 * S(a)), (x + r * .72 * C(a + .3), h - .2 + r * .72 * S(a + .3)), (x + r * .5 * C(a + .6), h - .2 + r * .5 * S(a + .6))], "creme", y - .125, .03) for a in (.4, 1.7, 3.1, 4.6)]
    ps += karton([(-9, 0), (9, 0), (9, 1.0)] + [(9 - i * .3, 1.1 + .35 * abs(S(i * .8))) for i in range(1, 60)] + [(-9, 1.0)], 0, .10, "gruen", -.55) + [q_((x, .6, 0), (.12, 1.0, 1.2), P("creme"), .02) for x in (-6, -1, 4, 7)] + [punkt(x, 1.0, .10, "rot", -.56) for x in (-7.4, -5.1, -2.2, 1.1, 3.9, 6.8)]; fertig("pop_wald", ps, False, dist=.8)
    for i, (h, m) in enumerate(((1.4, "gruen"), (2.9, "orange"), (4.4, "gruen"), (5.8, "gelb"))):
        reset(); ps = [q_((0, 0, 0), (.62, .62, h - .75), P("braun"), .03), q_((0, 0, h - .78), (2.4, 2.0, .78), P(m), .10), q_((0, 0, h), (2.56, 2.16, .07), P("creme"), .02)] + [strich([(-.9 + .6 * k, h - .55), (-.7 + .6 * k, h - .38), (-.5 + .6 * k, h - .55)], "creme", -1.02, .03) for k in range(4)] + [q_((0, s * .48, 0), (.9, .36, .03), P("creme"), .01) for s in (-1, 1)] + [punkt(0, (h - .8) * .55, .17, "nacht", -.32, .22)] * (h > 2); fertig("pop_baum%d" % i, ps)
    # Seite 3: Meer
    reset(); wl = lambda y0, h, ph, m, y: karton([(-9, 0), (9, 0)] + [(9 - i * .2, y0 + h * (1 - abs(((i * .2 + ph) % 2.4) / 1.2 - 1)) ** 1.6) for i in range(91)], 0, .10, m, y); ps = wl(4.4, 1.1, .2, "himmel", .45) + wl(3.0, 1.1, 1.3, "blau", 0) + karton(rund(5.6, 7.4, 1.15, 30), 0, .1, "gelb", .8) + sum([karton([(5.6 + 1.32 * C(a - .11), 7.4 + 1.32 * S(a - .11)), (5.6 + 1.9 * C(a), 7.4 + 1.9 * S(a)), (5.6 + 1.32 * C(a + .11), 7.4 + 1.32 * S(a + .11))], 0, .1, "orange", .8) for a in np.linspace(0, math.tau, 13)[:-1]], []) + [q_((x, .9, 0), (.12, .9, 2.2), P("creme"), .02) for x in (-6, 0, 6)] + [q_((5.6, .95, 0), (.22, .12, 6.4), P("creme"), .02)]
    for x, z, s in ((-5.5, 7.0, 1.), (-1.5, 7.9, .8)): ps += karton([(x - 1.5 * s, z)] + rund(x - .8 * s, z + .25 * s, .6 * s, 7, None, PI, PI * .35) + rund(x + .1 * s, z + .55 * s, .8 * s, 7, None, PI * .8, PI * .2) + rund(x + .95 * s, z + .25 * s, .55 * s, 7, None, PI * .6, 0) + [(x + 1.5 * s, z)], 0, .08, "creme", .7) + [q_((x, .76, 0), (.16, .08, z + .1), P("creme"), .01)]
    fertig("pop_meer", ps, False, dist=.8)
    reset(); ps = karton([(-1.7, 0), (1.7, 0)] + [(1.7 - i * .1, .95 + .45 * (1 - abs(((i * .1) % 1.13) / .565 - 1)) ** 1.6) for i in range(35)], 0, .08, "blau", -.75) + karton([(-1.7, 0), (1.7, 0)] + [(1.7 - i * .1, .95 + .45 * (1 - abs(((i * .1 + .5) % 1.13) / .565 - 1)) ** 1.6) for i in range(35)], 0, .08, "himmel", .70) + [q_((0, 0, 0), (3.1, 1.36, 1.05), P("blau"), .03), q_((0, 0, 1.05), (3.2, 1.34, .07), P("creme"), .02)]; fertig("pop_welle", ps)
    reset(); rumpf = [(-2.2, 1.35), (-1.6, 0), (1.5, 0), (2.5, 1.35)]; ps = karton(rumpf, 0, .10, "rot", -.95, "creme") + karton(rumpf, 0, .10, "rot", .85, "creme") + [q_((.05, 0, .25), (3.0, 1.75, .9), P("rot"), .03), q_((.1, 0, 1.15), (4.0, 1.75, .09), P("braun"), .02), tube("ma", [(.1, .55, 1.2), (.1, .55, 5.0)], .09, P("braun"), 10)] + karton([(.25, 1.9), (2.1, 1.9), (.25, 4.7)], 0, .05, "creme", .52) + karton([(-.05, 2.1), (-1.5, 2.1), (-.05, 4.3)], 0, .05, "gelb", .52) + [strich([(-1.9, 1.05), (2.2, 1.05)], "creme", -.96, .05)] + [punkt(x, .62, .17, "creme", -.95) for x in (-.9, 0, .9)] + karton([(.1, 4.85), (.95, 4.62), (.1, 4.4)], 0, .03, "blau", .53); fertig("pop_schiff", ps)
    reset(); wa = [(2.6 * (1 - .16 * max(0, C(a)) ** 2) * C(a), 1.1 + (1.25 if S(a) > 0 else .95) * S(a) * (1 - .35 * max(0, C(a)) ** 1.5)) for a in np.linspace(0, math.tau, 49)[:-1]]; fl = [(2.0, 1.0), (3.1, 1.9), (3.9, 2.6), (3.6, 1.75), (4.1, 1.1), (3.0, 1.1)]; ps = karton(wa, 0, .10, "blau", -.85) + karton(wa, 0, .10, "blau", .75) + karton(fl, 0, .08, "blau", 0) + [q_((-.25, 0, .5), (3.6, 1.6, 1.72), P("blau"), .05), q_((-.25, 0, 2.22), (3.2, 1.7, .08), P("creme"), .02), punkt(-1.6, 1.35, .17, "creme", -.86), punkt(-1.62, 1.33, .08, "nacht", -.875), strich([(-2.3, .85), (-1.7, .60), (-.9, .62), (-.3, .9)], "creme", -.87, .035)] + [strich([(-1.9 + i * .35, .22 + .03 * i), (-1.8 + i * .38, .48)], "creme", -.865, .02) for i in range(7)]; fertig("pop_wal", ps)
    # Seite 4: All mit Rakete
    reset(); ps = karton([(-9, 0), (9, 0), (9, 6.4), (6.6, 8.1), (2.2, 9.2), (-2.2, 9.2), (-6.6, 8.1), (-9, 6.4)], 0, .12, "nacht", .6); r = random.Random(5)
    for _ in range(44): x, z = r.uniform(-8.6, 8.6), r.uniform(.8, 7.4); ps.append(punkt(x, z, r.uniform(.04, .09), "gelb", .6))
    ps += karton(rund(-6.2, 6.0, 1.3, 30), 0, .08, "orange", .35) + [strich([(-8.2, 5.5), (-6.2, 5.75), (-4.3, 6.6)], "gelb", .30, .09)] + karton(rund(6.4, 5.6, .9, 26), 0, .08, "rosa", .35) + [punkt(6.1, 5.9, .2, "rot", .35), punkt(6.7, 5.3, .15, "rot", .35)] + [q_((x, 1.1, 0), (.12, 1.0, 2.2), P("creme"), .02) for x in (-6, 0, 6)]; fertig("pop_all", ps, False, dist=.8)
    reset(); ps = [lathe("ra", [(0, .9), (.85, .9), (1.05, 1.4), (1.2, 2.8), (1.12, 4.4), (.78, 5.7), (.32, 6.6), (0, 6.9)], P("creme"), 10), lathe("sp", [(.79, 5.68), (.34, 6.62), (.0, 6.95)], P("rot"), 10), lathe("du", [(0, .55), (.72, .55), (.60, .95), (0, .95)], P("grau"), 10), torus("ri", (0, 0, 1.45), 1.07, .07, P("rot"), 10, 6), torus("r2", (0, 0, 4.4), 1.13, .07, P("rot"), 10, 6), M(lathe("fe", [(0, .0), (.42, .0), (.42, .06), (0, .08)], P("himmel"), 24), T(0, -1.10, 3.4) @ Rx(PI / 2)), M(torus("fr", (0, 0, 0), .44, .07, P("gelb"), 24, 6), T(0, -1.13, 3.4) @ Rx(PI / 2))] + sum([[M(q, Rz(a)) for q in karton([(.9, 2.3), (2.0, 1.0), (2.0, 0), (.85, 1.0)], 0, .09, "rot", -.045)] for a in (.52, 2.61, 4.71)], []); fertig("pop_rakete", ps)
    for i, (h, m) in enumerate(((1.4, "orange"), (2.9, "rosa"), (4.4, "himmel"), (5.9, "gelb"))):
        reset(); ps = [tube("st", [(0, 0, 0), (0, 0, h - .5)], .11, P("creme"), 8), q_((0, 0, 0), (1.0, 1.0, .04), P("creme"), .01), lathe("pl", [(0, h - 1.0), (.55, h - .92), (1.0, h - .55), (1.22, h - .12), (1.25, h), (0, h + .01)], P(m), 14), lathe("de", [(0, h + .01), (1.3, h), (1.3, h + .07), (0, h + .07)], P("creme"), 14)] + [torus("rg", (0, 0, h - .35), 1.30, .05, P("gelb"), 24, 6)]; fertig("pop_planet%d" % i, ps)
def kiste():
    # Spielzeugkiste, offen; Ball, Stapelringe, Buntstifte, Bauklotztuerme, Holzeisenbahn
    W, TI, H = 6.4, 4.0, 3.0; ps = [brett((0, s * TI / 2, H / 2 + .2), (W, .26, H), lack("blau"), .06) for s in (-1, 1)] + [brett((s * W / 2, 0, H / 2 + .2), (.26, TI, H), lack("blau"), .06) for s in (-1, 1)] + [brett((0, 0, .35), (W, TI, .3), lack("blau"), .05)] + [brett((0, s * (TI / 2 + .03), .32), (W + .3, .34, .30), lack("gelb"), .05) for s in (-1, 1)] + [brett((0, s * (TI / 2 + .02), H + .1), (W + .3, .36, .28), lack("gelb"), .05) for s in (-1, 1)] + [brett((s * (W / 2 + .02), 0, H + .1), (.36, TI + .3, .28), lack("gelb"), .05) for s in (-1, 1)]
    dk = [brett((0, 0, 0), (W + .4, .30, TI + .3), lack("blau"), .06)] + [brett((0, -.17, 0), (W - 1.0, .08, TI - .9), lack("rosa"), .03)]; [M(q, T(0, TI / 2 + 1.05, H + 2.0) @ Rx(-.42)) for q in dk]; ps += dk + [M(schrift("Spielsachen", .95, lack("creme"), .04, .008, "LilitaOne"), T(0, -TI / 2 - .14, 1.35))] + [sphere("el", (x, -TI / 2 - .15, z), .07, BR(), 10, 8) for x in (-3., 3.) for z in (.9, 2.6)]
    ps += [sphere("b1", (-1.5, .1, 3.0), 1.05, D("rot_punkt"), 28, 20), sphere("b2", (1.9, .5, 2.95), .8, D("gelb_strick"), 24, 16)] + klotz_((.4, -.5, 2.2), (1.3, 1.3, 1.3), "gruen", "B", .5) + klotz_((.1, .9, 2.5), (1.2, 1.2, 1.2), "rosa", "C", -.3); ps += [brett((0, 0, 2.1), (W - .3, TI - .3, .2), D("schatten"), .01)]; fertig("spielkiste", ps)
    reset(); ps = []; 
    for k in range(6): ps.append(netzgitter(10, 16, lambda u, v, k=k: tuple(Vector((C(k * PI / 3 + u * PI / 3) * S(v * PI), S(k * PI / 3 + u * PI / 3) * S(v * PI), C(v * PI) + 1)) * 1.6), D(("rot", "creme", "blau", "creme", "gelb", "creme")[k])))
    ps += [sphere("po", (0, 0, 3.2), (.42, .42, .05), D("rot_cord"), 20, 8)]; fertig("stoffball", ps)
    reset(); ps = [lathe("fu", [(0, 0), (1.7, 0), (1.8, .1), (1.7, .35), (.3, .4), (.26, 4.4), (0, 4.4)], lack("creme"), 36)]; z = .36
    for c, r in (("rot", 1.55), ("gelb", 1.35), ("gruen", 1.16), ("blau", .98), ("rosa", .82)): ps.append(torus("ri", (0, 0, z + .38), r - .42, .40, lack(c), 40, 16)); z += .74
    ps.append(sphere("sp", (0, 0, 4.5), .48, lack("rot"), 22, 16)); fertig("stapelringe", ps)
    for i, c in enumerate(("rot", "blau", "gruen")):
        reset(); ps = [M(lathe("bs", [(0, 0), (.44, 0), (.44, .1), (.44, 6.4), (.40, 6.44)], lack(c), 6), Ry(PI / 2)), M(lathe("bh", [(.42, 6.4), (.14, 7.3)], NATUR(), 18), Ry(PI / 2)), M(lathe("bm", [(.145, 7.28), (.04, 7.62), (0, 7.64)], lack(c), 14), Ry(PI / 2)), M(lathe("be", [(0, -.14), (.36, -.12), (.46, 0), (.46, .28), (.44, .3)], lack("gelb"), 18), Ry(PI / 2))]; [M(q, T(-3.6, 0, .385)) for q in ps]; fertig("buntstift%d" % i, ps)
    for i, (K) in enumerate(((("rot", "NILO"), ("blau", "ABCD"), ("gelb", "XYZW")), (("gruen", "1234"), ("rosa", "MIRA"), ("blau", "5678")), (("gelb", "SZHG"), ("rot", "TUVR")))):
        reset(); ps = []; r = random.Random(i); z = 0
        for c, t in K: w = (2.0, 1.85, 1.7)[K.index((c, t))]; ps += klotz_((r.uniform(-.12, .12), r.uniform(-.12, .12), z), (w, w, w), c, t, r.uniform(-.35, .35)); z += w
        fertig("klotzturm%d" % i, ps)
    for c in ("rot", "blau", "gelb", "gruen"): reset(); fertig("klotz_" + c, klotz_((0, 0, 0), (1.6, 1.6, 1.6), c, {"rot": "BUHT", "blau": "ABCD", "gelb": "1234", "gruen": "XYZW"}[c]), False)
    reset(); fertig("klotzbruecke", [q_((0, 0, 2.6), (4.6, 1.6, .9), lack("rosa"), .08)] + klotz_((-1.5, 0, 0), (1.5, 1.5, 2.6), "gelb", "A") + klotz_((1.5, 0, 0), (1.5, 1.5, 2.6), "blau", "O"))
def zug():
    rad = lambda x, y, r, c: [M(lathe("ra", [(0, -.10), (r, -.10), (r + .03, -.06), (r + .03, .06), (r, .10), (0, .10)], lack(c), 22), T(x, y, r + .16) @ Rx(PI / 2)), M(lathe("rn", [(0, .10), (.12, .10), (.10, .17), (0, .18)], BR(), 12), T(x, y, r + .16) @ Rx(PI / 2 if y < 0 else -PI / 2))]
    def wagen(c, l): return [q_((0, 0, .42), (l, 1.5, .30), NATUR(), .05)] + sum([rad(sx * l * .32, sy * .80, .36, c) for sx in (-1, 1) for sy in (-1, 1)], []) + [sphere("kp", (s * (l / 2 + .12), 0, .56), .13, BR(), 12, 8) for s in (-1, 1)]
    reset(); ps = wagen("rot", 3.4) + [M(lathe("ke", [(0, -1.25), (.55, -1.25), (.60, -1.2), (.60, .5), (0, .5)], lack("rot"), 28), T(.35, 0, 1.28) @ Ry(PI / 2)), q_((-1.05, 0, .72), (1.25, 1.36, 1.75), lack("blau"), .06), q_((-1.05, 0, 2.47), (1.6, 1.7, .18), lack("gelb"), .07), lathe("sl", [(0, 1.7), (.20, 1.7), (.20, 2.35), (.34, 2.55), (.34, 2.68), (.22, 2.68), (.20, 2.5), (0, 2.5)], lack("gelb"), 20, (.95, 0, 0)), sphere("do", (.15, 0, 1.88), (.24, .24, .20), BR(), 18, 12)] + [M(torus("kr", (0, 0, 0), .605, .035, BR(), 28, 6), T(x, 0, 1.28) @ Ry(PI / 2)) for x in (-.3, .35, 1.0)]
    ps += [q_((-1.05, s * .69, 1.45), (.74, .04, .66), D("himmel"), .03) for s in (-1, 1)] + [sphere("la", (1.66, 0, 1.28), (.10, .26, .26), D("leucht"), 18, 12)]; fertig("holzlok", ps, False)
    for i, c in enumerate(("blau", "gruen")):
        reset(); ps = wagen(c, 2.8) + [q_((0, s * .70, .72), (2.7, .10, .60), lack(c), .03) for s in (-1, 1)] + [q_((s * 1.30, 0, .72), (.10, 1.4, .60), lack(c), .03) for s in (-1, 1)]; ps += (klotz_((-.6, 0, .72), (.95, .95, .95), "gelb", "R", .2) + klotz_((.6, .05, .72), (.9, .9, .9), "rot", "S", -.3)) if i == 0 else kissen((0, 0, .72), 2.3, 1.2, .8, D("lila_stern"), D("gold_satin"), 3, 1., 14); fertig("holzwagen%d" % i, ps, False)
    reset(); R = 6.0; n = 9; W_ = PI / 6; ps = []
    for r0, r1, h in ((R - .95, R + .95, .10),):
        an = np.linspace(-W_ / 2, W_ / 2, n); v = [(r * S(a), R - r * C(a), z) for z in (0, h) for r in (r0, r1) for a in an]; f = [(i, i + 1, n + i + 1, n + i) for i in range(n - 1)] + [(2 * n + i, 3 * n + i, 3 * n + i + 1, 2 * n + i + 1) for i in range(n - 1)] + [(i, 2 * n + i, 2 * n + i + 1, i + 1) for i in range(n - 1)] + [(n + i, n + i + 1, 3 * n + i + 1, 3 * n + i) for i in range(n - 1)] + [(0, n, 3 * n, 2 * n), (n - 1, 3 * n - 1, 4 * n - 1, 2 * n - 1)]; ps.append(obj("bt", v, f, NATUR(), False))
    for r in (R - .80, R + .80): ps.append(tube("sn", [(r * S(a), R - r * C(a), .13) for a in np.linspace(-W_ / 2, W_ / 2, 9)], .07, lack("creme"), 8))
    fertig("schiene", ps, False, dist=.4)
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
