"""Modelle fuers Schlummerland.  blender -b --python traum_teile.py -- haeuser strasse weiche turm bruecken ...      Vorn = -y"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_stoff import *
FE = lambda: D("fenster")
def tuer_(x, y, z, b=1.5, h=2.3, c="blau", yaw=0.):
    """runde Holztuer mit Rahmen, Brettern und Messingknauf"""
    M_ = T(x, y, z) @ Rz(yaw); q = b / 2; ps = [bogenplatte("tu", b, h - q, -.05, .10, lack(c)), bogenrand("tr", b + .16, h - q, -.07, .10, lack("gelb") if c != "gelb" else lack("rot"))]
    ps += [tube("fu", [(i * b / 4, -.105, .05), (i * b / 4, -.105, h - q + math.sqrt(max(0, q * q - (i * b / 4) ** 2)) - .06)], .012, D("holzdunkel"), 6) for i in (-1, 0, 1)]
    ps += [sphere("kn", (b * .33, -.17, h * .42), .075, BR(), 12, 8), lathe("ks", [(0, 0), (.10, 0), (.08, .03), (0, .03)], BR(), 14, (0, 0, 0))]; M(ps[-1], T(b * .33, -.10, h * .42) @ Rx(PI / 2)); ps += [torus("gu", (0, 0, 0), .24, .035, lack("gelb") if c != "gelb" else lack("rot"), 20, 8), lathe("gg", [(0, .0), (.22, .0), (.20, .03), (0, .05)], FE(), 18)]; [M(p, T(0, -.10, h * .72) @ Rx(PI / 2)) for p in ps[-2:]]
    [M(p, M_) for p in ps]; return ps
def fenster_(x, y, z, r=.55, yaw=0., c="blau", kipp=0.):
    """rundes Fenster mit Sprossen und Gardinchen"""
    ps = [lathe("fg", [(0, .02), (r * .96, .02), (r * .96, -.10)], FE(), 24), torus("fr", (0, 0, .03), r, r * .13, lack(c), 28, 8), box("s1", (0, 0, .045), (r * 1.9, .055, .05), lack(c), .01, 1), box("s2", (0, 0, .045), (.055, r * 1.9, .05), lack(c), .01, 1)]
    for s in (-1, 1): ps.append(netzgitter(6, 5, lambda u, v, s=s: (s * r * (.98 - u * .62 * (1 - .35 * v)), r * (.86 - v * 1.45) * (1 - .15 * (1 - u)), .035 + .03 * S(u * 16)), D("creme_punkt")))
    [M(p, T(x, y, z) @ Rz(yaw) @ Rx(PI / 2 + kipp)) for p in ps]; return ps

def fein(pt, rr, k=4):
    P = [Vector(p) for p in pt]; o, r = [], []
    for i in range(len(P) - 1):
        a, b, c, d = P[max(0, i - 1)], P[i], P[i + 1], P[min(len(P) - 1, i + 2)]
        for j in range(k): t = j / k; o.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)); r.append(rr[i] + (rr[i + 1] - rr[i]) * t)
    return o + [P[-1]], r + [rr[-1]]
def haeuser():
    # 0: drei Matratzen, darauf ein riesiges Kopfkissen als Dach
    ps = []; F = (("blau_blume", "drillich"), ("rosa_streif", "drillich"), ("mint_karo", "drillich"))
    for i, (o, s) in enumerate(F): ps += matratze(((-.10, .12, 0)[i], (.05, -.05, .05)[i], .32 + 1.12 * i), 6.2 - .15 * i, 5.4 - .1 * i, 1.12, D(o), D(s), D("creme"), None, 6., .22, 48, .08)
    for x in (-2.6, 2.6): ps += [lathe("fu", [(0, 0), (.16, 0), (.22, .10), (.16, .22), (.28, .32), (0, .34)], lack("rot"), 16, (x, y, 0)) for y in (-2.2, 2.2)]
    ps += kissen((0, 0, 3.52), 8.0, 7.2, 2.5, D("lila_stern"), D("gold_satin"), 3, 1., 26); [ps.extend(quaste((s * 3.72, t * 3.34, 4.62), .62, D("gold_satin"), .13)) for s in (-1, 1) for t in (-1, 1)]
    ps += tuer_(0, -2.86, .30, 1.6, 2.5, "blau"); ps += fenster_(-2.0, -2.84, 2.05, .52, 0, "gelb") + fenster_(2.0, -2.84, 2.05, .52, 0, "gelb") + fenster_(3.18, 0, 2.1, .60, PI / 2, "gelb") + fenster_(-3.18, 0, 2.1, .60, -PI / 2, "gelb")
    ps += kissen((0, -3.55, .0), 2.2, 1.3, .30, D("koralle_cord"), D("creme"), 5, .6, 12); sp = [(1.9 + (.06 + .042 * a) * C(a), 1.2 + (.06 + .042 * a) * S(a)) for a in np.linspace(0, 5 * math.tau * .72, 70)]; o = obj("ro", [(x, y, z) for z in (4.9, 7.35) for x, y in sp], [(i, i + 1, 70 + i + 1, 70 + i) for i in range(69)], D("koralle_karo")); mod(o, "SOLIDIFY", thickness=.09, offset=0.); ps.append(o); ps += [torus("bd", (1.9, 1.2, z), 1.07, .06, D("gold_satin"), 28, 8) for z in (6.1,)]
    fertig("traumhaus0", ps)
    # 1: Lampenschirm mit Nachtmuetze
    ps = []; n = 72; v, f = [], []
    for j, (r, z) in enumerate(((2.75, .30), (2.9, .5), (2.62, 1.6), (2.42, 2.8), (2.36, 3.5))):
        for i in range(n): k = 1 + (.018 if i % 2 else -.018); v.append((C(math.tau * i / n) * r * k, S(math.tau * i / n) * r * k, z))
    f = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(4) for i in range(n)]; ps.append(obj("sch", v, f, D("creme_strick"), False)); ps += [torus("b1", (0, 0, .42), 2.86, .13, D("rosa_satin"), 48, 10), lathe("so", [(0, 0), (3.0, 0), (3.1, .12), (2.95, .30), (0, .32)], lack("rosa"), 40)]
    pt = [(0, 0, 3.55), (0, 0, 4.5), (.10, 0, 5.4), (.55, -.10, 6.25), (1.35, -.25, 6.75), (2.3, -.4, 6.55), (3.0, -.5, 5.75), (3.2, -.55, 4.95)]; rr = [2.55, 2.25, 1.85, 1.42, 1.02, .68, .42, .26]; pt, rr = fein(pt, rr); ps.append(schlauch(pt, rr, D("blau_streif"), 30)); displace(ps[-1], .10, .7, 3)
    ps.append(torus("kr", (0, 0, 3.55), 2.52, .46, D("wolle"), 44, 14)); displace(ps[-1], .09, 2.2, 2); ps.append(bommel((3.2, -.55, 4.55), .52, D("wolle"), 4)); ps += tuer_(0, -2.92, .30, 1.45, 2.3, "gelb")
    for a in (.95, -.95, 2.3, -2.3): r = 2.55; ps += fenster_(S(a) * r, -C(a) * r, 1.95, .48, a, "weiss" if False else "rosa", -.10)
    ps += kissen((0, -3.6, 0), 2.0, 1.2, .28, D("mint_cord"), D("creme"), 8, .6, 12); fertig("traumhaus1", ps)
    # 2: Deckenhoehle zwischen vier Bettpfosten
    ps = []; [ps.extend(pfosten_((s * 2.7, t * 2.3, 0), 3.4, .20, lack("gruen"), BR())) for s in (-1, 1) for t in (-1, 1)]; ps += pfosten_((0, 2.35, 0), 4.7, .17, lack("gruen"), BR()) + pfosten_((0, -2.35, 3.25), 1.45, .13, lack("gruen"), BR()) + [tube("qb", [(-2.7, -2.3, 3.22), (2.7, -2.3, 3.22)], .09, lack("gruen"), 10)]; ps.append(tube("fi", [(0, -2.9, 4.55), (0, 2.9, 4.55)], .09, lack("gelb"), 10))
    def dach(u, v):
        x = (2 * u - 1) * 3.35; y = (2 * v - 1) * 3.0; a = abs(x); z = 4.68 - 1.28 * min(1, a / 2.75) ** 1.15 - .22 * S(PI * min(1, a / 2.75)) * (1 - .4 * abs(2 * v - 1)); z -= max(0, a - 2.75) * 1.25; z -= .30 * max(0, abs(y) - 2.6) / .4 * (.6 + .4 * C(x * 6)); return (x * (1 - .10 * max(0, a - 2.75)), y, z + .03 * S(y * 3.4 + a * 2))
    ps.append(tuch(dach, 34, 26, D("koralle_blume"), .07))
    def wand(u, v, s): y = (2 * u - 1) * 2.35; return (s * (2.78 + .10 * S(y * 9) * (.4 + v)), y, 3.35 - 3.30 * v)
    ps += [tuch(lambda u, v, s=s: wand(u, v, s), 40, 6, D("himmel_streif"), .05) for s in (-1, 1)]; ps.append(tuch(lambda u, v: ((2 * u - 1) * 2.75, 2.36 + .09 * S(u * 40) * (.4 + v), min(4.5, 3.45 + 1.05 * (1 - abs(2 * u - 1))) * (1 - v) + .05 * v), 44, 7, D("himmel_streif"), .05))
    for s in (-1, 1): ps.append(tuch(lambda u, v, s=s: (s * (2.62 - u * (1.75 - 1.05 * S(PI * min(1, v * 1.5)) * .9)), -2.34 - .08 * S(u * 26), min(4.45, 3.40 + .85 * u) * (1 - v) + .05), 16, 12, D("himmel_streif"), .05)); ps.append(torus("rb", (s * 2.30, -2.38, 1.35), .36, .05, D("gold_satin"), 20, 8))
    ps += matratze((0, .6, .02), 4.0, 2.8, .5, D("gelb_karo"), D("drillich"), D("creme"), None, 6., .14, 40, .05) + kissen((-.9, 1.3, .50), 1.5, 1.0, .5, D("rosa_punkt"), D("creme"), 6, 1., 14) + kissen((.8, 1.35, .50), 1.4, 1.0, .5, D("mint_stern"), D("creme"), 7, 1., 14, Rz(.2))
    K_ = [(x, -2.75, 4.2 - .95 * min(1, abs(x) / 2.7) - .16 * (1 - (((x + 2.7) % .9) / .45 - 1) ** 2)) for x in np.linspace(-2.7, 2.7, 37)]; ps.append(tube("lk", K_, .018, D("creme"), 6)); ps += [sphere("bi", (p[0], p[1], p[2] - .09), .075, D("leucht"), 10, 8) for i, p in enumerate(K_) if i % 3 == 0]; ps.append(sphere("la", (0, .4, 3.4), .26, D("leucht"), 16, 12)); ps.append(tube("lt", [(0, .4, 3.6), (0, .4, 4.5)], .02, D("creme"), 6)); fertig("traumhaus2", ps)
    # 3: Kommode, deren Schubladen offen stehen (vier Stufen)
    ps = [q_((0, .3, .35), (5.6, 3.2, 6.0), lack("rosa"), .12), q_((0, .28, 6.35), (6.0, 3.6, .28), lack("weiss") if False else D("weisslack"), .10)]; [ps.append(lathe("fu", [(0, 0), (.18, 0), (.26, .12), (.18, .26), (.30, .38), (0, .40)], D("weisslack"), 16, (s * 2.4, t, 0))) for s in (-1, 1) for t in (-1.0, 1.6)]
    raus = (2.05, .10, 1.65, .10); 
    for i in range(4):
        z = .55 + 1.46 * i
        for s in (-1, 1):
            a = (raus[i] if s < 0 else (.08, 1.85, .08, 1.45)[i]); ps += [q_((s * 1.36, -1.36 - a, z), (2.5, .20, 1.30), D("weisslack"), .06), sphere("kn", (s * 1.36, -1.54 - a, z + .66), .13, BR(), 14, 10), torus("rs", (s * 1.36, -1.47 - a, z + .66), .0001 + .15, .03, BR(), 16, 6, Euler((PI / 2, 0, 0)))]
            if a > .5: ps += [q_((s * 1.36, -.60 - a / 2 - .1, z + .02), (2.34, a + 1.2, .10), D("natur"), .02), q_((s * 1.36 - 1.16, -.60 - a / 2 - .1, z), (.10, a + 1.2, 1.16), D("natur"), .02), q_((s * 1.36 + 1.16, -.60 - a / 2 - .1, z), (.10, a + 1.2, 1.16), D("natur"), .02)] + kissen((s * 1.36, -1.30 - a / 2 + .28, z + .55), 2.26, a + .30, .86, D(("rot_punkt", "blau_karo", "gelb_blume", "mint_streif")[(i + (s > 0)) % 4]), None, i, .6, 12, None, .02)
    fertig("kommode", ps)

def strasse():
    # Nachttischlampe als Strassenlaterne
    for i, (c, st) in enumerate((("rosa_punkt", "blau"), ("himmel_stern", "rot"), ("gelb_karo", "gruen"))):
        ps = [lathe("fu", [(0, 0), (.55, 0), (.58, .08), (.40, .18), (.16, .30), (.12, .9), (.17, 1.0), (.12, 1.1), (.09, 2.6), (.14, 2.7), (.09, 2.8), (.07, 3.35), (0, 3.35)], lack(st), 22)]; n = 40; v = [(C(math.tau * j / n) * r * (1 + (.02 if j % 2 else -.02)), S(math.tau * j / n) * r * (1 + (.02 if j % 2 else -.02)), z) for r, z in ((.86, 2.75), (.70, 3.2), (.50, 3.85)) for j in range(n)]; o = obj("sch", v, [(k * n + j, k * n + (j + 1) % n, (k + 1) * n + (j + 1) % n, (k + 1) * n + j) for k in range(2) for j in range(n)], D(c)); mod(o, "SOLIDIFY", thickness=.03, offset=0.); ps.append(o); ps += [torus("r1", (0, 0, 2.76), .86, .04, D("gold_satin"), 32, 8), torus("r2", (0, 0, 3.85), .50, .035, D("gold_satin"), 26, 8), sphere("bi", (0, 0, 3.15), .20, D("leucht"), 16, 12)] + quaste((.45, -.45, 2.72), .30, D("gold_satin"), .05); ps.append(tube("zk", [(.45, -.45, 3.3), (.45, -.45, 2.72)], .010, BR(), 5)); fertig("nachtlampe%d" % i, ps)
    # Waescheleine mit Laken: Pfosten einzeln, Laken je Feld
    ps = pfosten_((0, 0, 0), 4.2, .15, lack("blau"), BR()) + [tube("qu", [(0, -.75, 3.75), (0, .75, 3.75)], .06, lack("blau"), 8)] + [sphere("qe", (0, s * .75, 3.75), .09, BR(), 10, 8) for s in (-1, 1)]; fertig("leinenpfosten", ps)
    for i, c in enumerate(("creme_blume", "rosa_streif", "mint_karo", "himmel_punkt")):
        ps = [tuch(lambda u, v: ((2 * u - 1) * 1.7, .16 * S(u * 9 + i) * v + .05 * S(u * 23) * v, -.05 - v * 2.5 - .10 * S(PI * u) * (1 - v)), 26, 14, D(c), .035)]
        for x in (-1.6, 0, 1.6): z = -.05 - .10 * S(PI * (x / 3.4 + .5)); ps += [box("kl", (x, -.045, z + .02), (.06, .035, .24), lack("gelb"), .01, 1), box("kl", (x, .045, z + .02), (.06, .035, .24), lack("gelb"), .01, 1)]
        fertig("laken%d" % i, ps, False, ground=None)
    # Zaun aus Haekelnadeln, Wegweiser, Bank aus Matratze
    ps = [lathe("st", [(0, 0), (.09, 0), (.10, 1.15), (.06, 1.22), (.13, 1.30), (.10, 1.42), (0, 1.46)], lack(c), 12, (x, 0, 0)) for x, c in ((-1., "rosa"), (1., "blau"))] + [tube("la", [(-1.0, 0, z), (-.5, .04, z - .05), (0, 0, z - .08), (.5, -.04, z - .05), (1.0, 0, z)], .055, D("wolle"), 8) for z in (.95, .52)]; fertig("wollzaun", ps)
    ps = pfosten_((-1.25, .35, 0), 1.5, .11, lack("rot"), BR()) + pfosten_((1.25, .35, 0), 1.5, .11, lack("rot"), BR()) + pfosten_((-1.25, -.35, 0), .55, .11, lack("rot")) + pfosten_((1.25, -.35, 0), .55, .11, lack("rot")) + matratze((0, 0, .42), 2.6, .92, .28, D("blau_karo"), D("drillich"), D("creme"), BR(), 6., .10, 40, .03) + kissen((-.55, .30, .72), 1.0, .72, .34, D("gelb_stern"), D("creme"), 3, 1., 12, Rx(1.15)) + kissen((.55, .30, .72), 1.0, .72, .34, D("rosa_blume"), D("creme"), 4, 1., 12, Rx(1.15)); fertig("bettbank", ps)
    ps = pfosten_((0, 0, 0), 2.9, .13, lack("gelb"), BR()); 
    fertig("schildpfosten", ps)

def weiche():
    for i, (c, k, w, d, h) in enumerate((("rosa_blume", "creme", 2.6, 2.6, .95), ("blau_stern", "gold_satin", 3.0, 2.4, 1.0), ("mint_karo", "creme", 2.4, 2.4, .90), ("gelb_punkt", "rot", 2.8, 2.3, .95), ("lila_streif", "gold_satin", 2.7, 2.7, 1.0))):
        fertig("kissen%d" % i, kissen((0, 0, 0), w, d, h, D(c), D(k), i, 1., 20) + (sum([quaste((s * w * .475, t * d * .475, h * .5), .34, D(k), .06) for s in (-1, 1) for t in (-1, 1)], []) if i in (1, 4) else []))
    fertig("wurfkissen", kissen((0, 0, -.18), .95, .80, .36, D("rosa_streif"), D("creme"), 9, 1., 12), False, ground=None)
    fertig("wurfkissen_blau", kissen((0, 0, -.18), .95, .80, .36, D("blau_stern"), D("creme"), 11, 1., 12), False, ground=None)
    # Garnrolle, Wollknaeuel mit Stricknadeln, Nadelkissen, Knopfstapel
    for i, c in enumerate(("rot", "mint", "lila")):
        ps = [lathe("ro", [(0, 0), (1.0, 0), (1.05, .06), (1.0, .22), (.62, .34), (.50, .40)], D("natur"), 32), lathe("rb", [(.50, 1.60), (.62, 1.66), (1.0, 1.78), (1.05, 1.94), (1.0, 2.0), (.22, 2.0), (.22, 1.9), (0, 1.9)], D("natur"), 32)]; pr = []; [pr.extend([(.80 - .03 * abs(k - 8) / 8, .36 + .078 * k), (.85 - .03 * abs(k - 8) / 8, .36 + .078 * k + .039)]) for k in range(16)]; ps.append(lathe("ga", [(.3, .36)] + pr + [(.3, 1.64)], D(c), 28)); ps.append(tube("fa", [(.82, 0, .9), (1.1, -.35, .5), (1.35, -.5, .03), (1.8, -.3, .03), (2.2, -.7, .03)], .03, D(c), 6)); fertig("garnrolle%d" % i, ps)
    for i, c in enumerate(("koralle", "himmel", "gelb")):
        ps = [sphere("kn", (0, 0, .95), .93, D(c + "_strick"), 24, 16)]; r = random.Random(i)
        for k in range(22): q = Euler((r.uniform(0, 3.1), r.uniform(0, 3.1), 0)); ps.append(torus("fd", (0, 0, .95), .93 + r.uniform(0, .05), .035, D(c), 34, 5, q))
        ps.append(tube("en", [(.6, -.7, .4), (.95, -1.0, .04), (1.5, -1.1, .04), (1.9, -.8, .04), (2.3, -1.1, .04)], .035, D(c), 6))
        for s, m_ in ((-1, "blau"), (1, "rot")): a = Vector((s * .55, .1, 1.1)); d = Vector((s * .62, .25, 1.35)).normalized(); ps += [tube("na", [a - d * .9, a + d * 1.75], .05, D("natur"), 8), sphere("nk", a + d * 1.8, .12, lack(m_), 12, 8)]
        fertig("wollknaeuel%d" % i, ps)
    ps = [sphere("nk", (0, 0, .55), (1.1, 1.1, .75), D("rot"), 28, 16)] + [tube("nf", [(C(a) * .06, S(a) * .06, 1.30), (C(a) * .72, S(a) * .72, 1.02), (C(a) * 1.10, S(a) * 1.10, .55), (C(a) * .9, S(a) * .9, .10)], .028, D("gruen"), 5) for a in np.linspace(0, math.tau, 9)[:-1]] + [lathe("bl", [(0, 1.28), (.16, 1.28), (.12, 1.36), (0, 1.38)], D("gruen"), 12)]
    for k in range(11): a = k * 2.4; r_ = .25 + .06 * k; d = Vector((C(a) * r_, S(a) * r_, 1.1)).normalized(); p = Vector((C(a) * r_ * .8, S(a) * r_ * .8, 1.05)); ps += [tube("sn", [p, p + d * .75], .012, mat("n_steel"), 5), sphere("sk", p + d * .78, .055, lack(("gelb", "blau", "rosa", "gruen")[k % 4]), 10, 8)]
    fertig("nadelkissen", ps)
    ps = []; z = 0
    for k, (c, r_) in enumerate((("blau", 1.0), ("gelb", .85), ("rot", .92), ("gruen", .7))): x = (0, .10, -.08, .05)[k]; ps.append(lathe("kp", [(0, 0), (r_ * .92, 0), (r_, .06), (r_, .16), (r_ * .92, .24), (r_ * .80, .20), (r_ * .74, .15), (0, .15)], lack(c), 30, (x, 0, z))); ps += [lathe("lo", [(0, .152), (.09, .152), (0, .153)], D("holzdunkel"), 10, (x + a, b, z)) for a in (-.2, .2) for b in (-.2, .2)]; z += .24
    fertig("knopfstapel", ps)
    # Haekelblumen, Wollgras und Farn aus Filz fuer die Wiesen
    for i, (c, m_) in enumerate((("rosa", "gelb"), ("himmel", "creme"), ("koralle", "gelb"), ("lila", "gelb"))):
        ps = [tube("st", [(0, 0, 0), (.03, 0, .3), (0, .02, .62)], .022, D("gruen"), 6)]; [ps.append(M(sphere("bb", (.17, 0, 0), (.13, .085, .03), D(c + "_strick"), 8, 4), T(0, .02, .64) @ Rz(math.tau * k / 6) @ Ry(-.25))) for k in range(6)]; ps.append(sphere("mi", (0, .02, .66), (.075, .075, .05), D(m_), 8, 5)); ps += [M(sphere("bl", (.14, 0, 0), (.14, .05, .015), D("gruen_strick"), 6, 4), T(.02, 0, .16 + .1 * k) @ Rz(k * 2.6) @ Ry(-.5)) for k in range(2)]; fertig("haekelblume%d" % i, ps, False, dist=.4)
    r = random.Random(3); ps = []
    for k in range(9): a = r.uniform(0, 6.28); l = r.uniform(.45, .85); e = (C(a) * l * .42, S(a) * l * .42, l); ps += [tube("hh", [(C(a) * .04, S(a) * .04, 0), (e[0] * .4, e[1] * .4, l * .55), e], .012, D("gruen"), 4), bommel(e, r.uniform(.07, .12), D("wolle"), k)]
    fertig("wollgras", ps, False, dist=.4)
    r = random.Random(8); ps = [bommel((r.uniform(-.55, .55), r.uniform(-.45, .45), r.uniform(.30, .62)), r.uniform(.36, .58), D(("gruen", "mint")[k % 2]), k) for k in range(7)] + [bommel((r.uniform(-.7, .7), r.uniform(-.6, .6), r.uniform(.5, 1.0)), .09, D("rosa"), k) for k in range(9)]; fertig("bommelbusch", ps, False, dist=.6)

def turm():
    """Turm aus neun Matratzen wie bei der Prinzessin auf der Erbse; oben ein Bettchen"""
    ps = []; r = random.Random(4); C_ = ("rosa_blume", "blau_karo", "gelb_streif", "mint_punkt", "lila_stern", "koralle_karo", "himmel_blume", "creme_streif", "rot_punkt")
    for i, c in enumerate(C_): ps += [M(q, T(r.uniform(-.10, .10), r.uniform(-.10, .10), 1.5 * i) @ Rz(r.uniform(-.05, .05))) for q in matratze((0, 0, 0), 6.8 - .12 * i, 5.8 - .1 * i, 1.5, D(c), D(("drillich", c)[i % 2]), D("creme"), None, 5., .30, 56, .12)]
    z = 13.5; ps += [q_((0, 2.1, z), (3.0, .18, 1.9), lack("gelb"), .06)] + pfosten_((-1.5, 2.1, z), 2.2, .12, lack("gelb"), BR()) + pfosten_((1.5, 2.1, z), 2.2, .12, lack("gelb"), BR()) + kissen((0, 1.35, z), 2.2, 1.3, .7, D("rosa_punkt"), D("gold_satin"), 2, 1., 16); ps.append(sphere("er", (0, -.0, z + .16), .20, D("gruen"), 16, 12)); fertig("erbsenturm", ps)
def platten():
    def wo(ps, name, extra=(), flach=.0):
        o = join(ps, name); bake_ao(o, dist=.9, rays=16); wear(o); o.name = name; out = [o]
        for n, q in extra: e = join(q, n); bake_ao(e, dist=.3, rays=10); wear(e); e.name = n; out.append(e)
        export(name, out)
    def wolke_(R, seed, hoch=.9, n=11):
        r = random.Random(seed); mb = bpy.data.metaballs.new("m"); mb.resolution = .16; mb.threshold = .5; q = bpy.data.objects.new("m", mb); bpy.context.scene.collection.objects.link(q)
        for k in range(n): a = k * 2.4; d = R * .62 * math.sqrt((k + .5) / n) * 1.12; e = mb.elements.new(); e.co = (C(a) * d, S(a) * d, -.62 * hoch + r.uniform(-.12, .1)); e.radius = r.uniform(.95, 1.25) * R * .42
        bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(q.evaluated_get(bpy.context.evaluated_depsgraph_get())); o = bpy.data.objects.new("w", me); bpy.context.scene.collection.objects.link(o); bpy.data.objects.remove(q)
        rr = max(math.hypot(v.co.x, v.co.y) for v in me.vertices)
        for v in me.vertices: v.co.x *= R / rr; v.co.y *= R / rr; v.co.z = v.co.z if v.co.z < -.10 else -.10 + (v.co.z + .10) * .18
        top = max(v.co.z for v in me.vertices); 
        for v in me.vertices: v.co.z -= top - .03
        me.materials.clear(); me.materials.append(mat("wolke_platte")); me.shade_smooth(); return o
    for i, R in enumerate((1.7, 2.4)): wo([wolke_(R, i)], "wolkentritt%d" % i)
    o = wolke_(2.1, 5, 1.2, 13); ey = [sphere("ey", (s * .62, -1.86, -.62), (.34, .16, .38), D("weisslack"), 20, 14) for s in (-1, 1)] + [sphere("pu", (s * .60, -2.0, -.62), (.17, .06, .20), K("schwarz"), 16, 12) for s in (-1, 1)] + [sphere("gl", (s * .60 + .06, -2.05, -.54), (.05, .03, .06), D("weisslack"), 8, 6) for s in (-1, 1)]
    li = [tube("li", [(s * .62 + C(a) * .32, -2.0 + .06 * abs(C(a)), -.60 - S(a) * .16) for a in np.linspace(0, PI, 10)], .045, D("lila"), 8) for s in (-1, 1)] + [tube("wi", [(s * .62 + dx * .3, -2.02, -.60 - .13), (s * .62 + dx * .42, -2.10, -.60 - .28)], .025, D("lila"), 5) for s in (-1, 1) for dx in (-.7, 0, .7)]
    from mathutils.bvhtree import BVHTree; bv = BVHTree.FromPolygons([v.co for v in o.data.vertices], [p.vertices for p in o.data.polygons]); vorn = lambda x, z: (bv.ray_cast(Vector((x, -6, z)), Vector((0, 1, 0)))[0] or Vector((x, -1.4, z))).y
    ey = [sphere("ey", (s * .62, vorn(s * .62, -.62) - .02, -.62), (.34, .16, .38), D("weisslack"), 20, 14) for s in (-1, 1)]; yo = {s: vorn(s * .62, -.62) - .02 for s in (-1, 1)}; ey += [sphere("pu", (s * .60, yo[s] - .14, -.62), (.17, .06, .20), K("schwarz"), 16, 12) for s in (-1, 1)] + [sphere("gl", (s * .60 + .06, yo[s] - .19, -.54), (.05, .03, .06), D("weisslack"), 8, 6) for s in (-1, 1)]
    li = [tube("li", [(s * .62 + C(a) * .32, vorn(s * .62 + C(a) * .32, -.60 - S(a) * .16) - .03, -.60 - S(a) * .16) for a in np.linspace(0, PI, 10)], .045, D("lila"), 8) for s in (-1, 1)] + [tube("wi", [(s * .62 + dx * .3, vorn(s * .62 + dx * .3, -.73) - .03, -.73), (s * .62 + dx * .42, vorn(s * .62 + dx * .42, -.88) - .06, -.88)], .025, D("lila"), 5) for s in (-1, 1) for dx in (-.7, 0, .7)]
    auf_ = lambda x, z, d=.05: (x, vorn(x, z) - d, z)
    br = [tube("br", [auf_(s * .98, -.16), auf_(s * .62, -.20, .12), auf_(s * .27, -.33, .12)], .07, D("lila"), 8) for s in (-1, 1)]; mu = [tube("mu", [auf_(-.26, -1.14), auf_(-.12, -1.08), auf_(0, -1.06), auf_(.12, -1.08), auf_(.26, -1.14)], .05, D("lila"), 8)]; wo([o], "wachwolke", (("augen", ey), ("lider", li), ("brauen", br), ("mund", mu)))
    # Sternplatte (nur nachts fest) und Tagplatte (nur im Hellen)
    def stern(R, r_, n, h, m, z=0., e=.14):
        pt = []
        for k in range(2 * n): a = PI / 2 + PI * k / n; q = R if k % 2 == 0 else r_; pt.append(Vector((C(a) * q, S(a) * q, 0)))
        fe = []; N = len(pt)
        for k in range(N): a, b, c = pt[k - 1], pt[k], pt[(k + 1) % N]; t0, t1 = b.lerp(a, .32), b.lerp(c, .32); fe += [t0 * (1 - t) ** 2 + b * 2 * t * (1 - t) + t1 * t * t for t in np.linspace(0, 1, 7)]
        L = [(0., 1 - .09 / R), (e * .4, 1.), (h - e, 1.), (h - e * .35, 1 - .06 / R), (h, 1 - .20 / R)]; v = [(p.x * s, p.y * s, z + z_) for z_, s in L for p in fe] + [(0, 0, z), (0, 0, z + h + .02)]; m_ = len(fe); f = [(k * m_ + i, k * m_ + (i + 1) % m_, (k + 1) * m_ + (i + 1) % m_, (k + 1) * m_ + i) for k in range(len(L) - 1) for i in range(m_)] + [((i + 1) % m_, i, len(v) - 2) for i in range(m_)] + [((len(L) - 1) * m_ + i, (len(L) - 1) * m_ + (i + 1) % m_, len(v) - 1) for i in range(m_)]; return obj("st", v, f, m), fe
    o, fe = stern(2.25, 1.42, 5, .34, D("nacht")); ko = ring_([(p.x * .985, p.y * .985, .30) for p in fe], .055, D("sterngold")); nx = [ring_([(p.x * k, p.y * k, .355) for p in fe], .024, D("sterngold"), 5) for k in (.72, .52)]; g = [M(q, T(0, 0, .345)) for q in (stern(.62, .27, 5, .05, D("leucht"), 0., .02)[0],)]; [M(q, T(0, 0, -.34)) for q in [o, ko] + nx + g]; wo([o, ko] + nx + g, "sternplatte")
    o, fe = stern(2.15, 1.72, 12, .34, D("holzgelb")); ko = ring_([(p.x * .985, p.y * .985, .30) for p in fe], .055, D("creme")); g = [lathe("so", [(1.05, .335), (1.0, .375), (.9, .36), (0, .37)], D("leucht"), 32)]; [M(q, T(0, 0, -.34)) for q in [o, ko] + g]; wo([o, ko] + g, "tagplatte")
def naehte():
    """Umriss der Stern- und Sonnenplatte aus einzelnen Stichen: So sieht man, wo sie erscheinen, solange sie nicht fest sind"""
    for name, (ra, ri, n), farbe in (("sternnaht", (2.05, 1.30, 5), "d_naht_nacht"), ("tagnaht", (2.02, 1.62, 12), "d_naht_tag")):
        pt = [Vector((C(PI / 2 + PI * k / n) * (ra if k % 2 == 0 else ri), S(PI / 2 + PI * k / n) * (ra if k % 2 == 0 else ri), 0)) for k in range(2 * n)]; P = []; N = len(pt); ps = []; L = [0.]
        for k in range(N): a, b, c = pt[k - 1], pt[k], pt[(k + 1) % N]; t0, t1 = b.lerp(a, .32), b.lerp(c, .32); P += [t0 * (1 - t) ** 2 + b * 2 * t * (1 - t) + t1 * t * t for t in np.linspace(0, 1, 7)]
        for a, b in zip(P, P[1:] + P[:1]): L.append(L[-1] + (b - a).length)
        def bei(s):
            s %= L[-1]; k = next(i for i in range(len(P)) if L[i + 1] >= s); return P[k].lerp(P[(k + 1) % len(P)], (s - L[k]) / max(1e-6, L[k + 1] - L[k]))
        m = int(L[-1] / .62); st_ = L[-1] / m
        for k in range(m): ps.append(schlauch([bei(k * st_ + q * st_ * .62) + Vector((0, 0, z)) for q, z in ((0, -.02), (.2, .02), (.5, .035), (.8, .02), (1, -.02))], [.02, .055, .06, .055, .02], mat(farbe), 8))
        [M(p, T(0, 0, -.17)) for p in ps]; fertig(name, ps, False, ground=None)
    reset(); r = random.Random(4); b = sphere("fl", (0, 0, 0), .30, D("grau_strick"), 20, 14); displace(b, .10, 3.2, 3); ps = [b]
    for k in range(7): a = r.random() * math.tau; h = r.uniform(-.8, .8); d = Vector((C(a) * math.sqrt(1 - h * h), S(a) * math.sqrt(1 - h * h), h)); ps.append(schlauch([d * .24, d * .36 + Vector((0, 0, .03)), d * .40 + d.orthogonal() * .10], [.03, .022, .008], D(r.choice(("grau_strick", "rosa_strick", "himmel_strick"))), 6))
    fertig("flusenball", ps, False, ground=None)
def nadel():
    L = 4.6; pr = [(0, -L), (.05, -L + .25), (.14, -L + 1.2), (.24, -L + 2.6), (.30, -.4), (.32, L - 2.4), (.30, L - 1.9)]; ps = [M(lathe("na", pr, mat("n_steel"), 20), Rx(PI / 2))]                       # Spitze zeigt nach +y
    for s in (-1, 1): ps.append(tube("oe", [(0, -L + 1.95, 0), (s * .24, -L + 1.6, 0), (s * .30, -L + 1.1, 0), (s * .24, -L + .6, 0), (0, -L + .30, 0)], [.24, .17, .14, .17, .20], mat("n_steel"), 12))
    ps.append(sphere("en", (0, -L + .28, 0), .21, mat("n_steel"), 14, 10)); ps += [tube("fa", [(0, -L + 1.0, -.5), (0, -L + 1.05, 0), (.02, -L + .9, .42), (0, -L + .1, .30), (0, -L - .5, .0)], .085, D("koralle_strick"), 10)]; fertig("riesennadel", ps, False, ground=None)
    ps = [torus("re", (0, 0, 0), 2.6, .14, D("natur"), 48, 12), torus("ri", (0, 0, .08), 2.42, .10, D("natur"), 48, 10), q_((0, 2.78, -.16), (.5, .34, .32), BR(), .04)]; [M(p, Rx(PI / 2)) for p in ps]; fertig("stickrahmen", ps, True, ground=None)
    fertig("fadenstich", [M(schlauch([(0, 0, z) for z in (-.8, -.5, 0, .5, .8)], [.02, .085, .095, .085, .02], D("koralle_strick"), 10), Rx(PI / 2))], False, ground=None)
# Oberkante der Kissen und der Lauflaeche liegt an beiden Enden genau auf der Decke. Die letzten 1.35 m sind waagerecht, sonst steht die Mattenkante als Stufe im Weg
def bruecken(nur=None):
    """Kissen auf zwei Seilen; Hoehen kommen aus dem Lageplan. Einzeln: bruecken_0 bis bruecken_3 laufen nebeneinander"""
    import traum_common as tc
    ST = ("rosa_blume", "blau_stern", "mint_karo", "gelb_punkt", "lila_streif", "koralle_cord", "himmel_blume")
    for n, (a, b, pf, F) in list(tc.BRK.items())[nur::4] if nur is not None else tc.BRK.items():
        (xa, y0, za), (xb, y1, zb) = tc.bruecken_ende(n); A, B = Vector((xa, -za, y0)), Vector((xb, -zb, y1)); L = (B - A).length; m = round(L / 1.32); s = .7 if n == "bruecke_osten" else min(1.5, L * .035); fl = 1.35 / L; ho = lambda c: y0 + (y1 - y0) * c - s * 4 * c * (1 - c); P = lambda t: Vector((A.x + (B.x - A.x) * t, A.y + (B.y - A.y) * t, ho(min(1, max(0, (t - fl) / (1 - 2 * fl)))))); ps, col = [], []; q = Vector((B.x - A.x, B.y - A.y, 0)).normalized(); w = Vector((-q.y, q.x, 0)); yaw = math.atan2(q.y, q.x) - PI / 2
        for i in range(m): t = (i + .5) / m; d = (P(min(1, t + .01)) - P(max(0, t - .01))).normalized(); ps += kissen((0, 0, -.40), 2.75, 1.42, .42, D(F[i % len(F)] if F else ST[(i * 3) % 7]), D("creme"), i, .9, 10, None, .05); [M(o, T(*P(t)) @ Rz(yaw) @ Rx(math.asin(d.z))) for o in ps[-2:]]
        for sd in (-1, 1):
            e = [P(k / 40) + w * sd * 1.18 + Vector((0, 0, -.26)) for k in range(41)]; ps.append(tube("se", e, .06, D("wolle"), 8)); h = [P(k / 40) + w * sd * 1.45 + Vector((0, 0, .95 - .10 * abs(S(k * PI / 4)))) for k in range(41)]; ps.append(tube("gl", h, .035, D("koralle"), 7)); ps += [tube("hg", [h[k], e[k]], .022, D("wolle"), 5) for k in range(4, 40, 4)]
            for t, y in ((0, y0), (1, y1)): p = P(t) + w * sd * 1.45; ps += [M(o, T(p.x, p.y, p.z - .5)) for o in pfosten_((0, 0, 0), 1.62, .11, lack(pf), BR())]
        v = [P(k / 30) + w * sd * 1.36 + Vector((0, 0, z)) for z in (.0, -.42) for k in range(31) for sd in (-1, 1)]; f = [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(30)] + [(62 + 2 * k + 2, 62 + 2 * k + 3, 62 + 2 * k + 1, 62 + 2 * k) for k in range(30)] + [(2 * k, 2 * k + 2, 64 + 2 * k, 62 + 2 * k) for k in range(30)] + [(2 * k + 3, 2 * k + 1, 63 + 2 * k, 65 + 2 * k) for k in range(30)]
        c = obj("weg-colonly", v, [q_[::-1] for q_ in f], D("creme")); c.data.name = "weg-colonly"; o = join(ps, n); bake_ao(o, dist=.8, rays=12); wear(o); o.name = n; export(n, [o, c]); [bpy.data.objects.remove(x) for x in (o, c)]; [bpy.data.meshes.remove(m_) for m_ in list(bpy.data.meshes) if not m_.users]
def himmelstreppe():
    """30 Matratzen"""
    N = 30; ps = []; z0, z1 = -61.2, -90.4; y0, y1 = 14.0, 25.95; col = []
    for i in range(N):
        t = i / (N - 1); z = z0 + (z1 - z0) * t; y = y0 + (y1 - y0) * (i + 1) / N; ps += matratze((0, -z, y - .62), 6.4 - .3 * S(PI * t), 1.35, .62, D(("nacht_stern", "lila_satin")[i % 2]), D("nacht"), D("gold_satin"), None, 7., .11, 36, .04, 1.5)
        if i % 5 == 0:
            for s in (-1, 1): ps += pfosten_((s * 3.45, -z, y - .7), 2.3, .13, lack("weiss") if False else D("weisslack"), BR())
        if i % 5 == 0 and i + 5 < N + 1:
            zb = z0 + (z1 - z0) * min(1, (i + 5) / (N - 1)); yb = y0 + (y1 - y0) * min(N, i + 6) / N
            for s in (-1, 1): ps.append(tube("ge", [(s * 3.45, -(z + (zb - z) * k), y + (yb - y) * k + 1.35 - .45 * 4 * k * (1 - k)) for k in np.linspace(0, 1, 10)], .07, D("rosa_satin"), 8))
    v = [(s * 3.2, -(z0 + .55 + (z1 - z0 - 1.1) * t), y0 + .02 + (y1 - y0) * t + dz) for dz in (.0, -.6) for t in (0, 1) for s in (-1, 1)]; c = obj("weg-colonly", v, [(0, 1, 3, 2), (6, 7, 5, 4), (0, 2, 6, 4), (3, 1, 5, 7), (1, 0, 4, 5), (2, 3, 7, 6)], D("creme")); o = join(ps, "himmelstreppe"); bake_ao(o, dist=.8, rays=10); wear(o); o.name = "himmelstreppe"; export("himmelstreppe", [o, c])

# je zwei Bruecken
def bruecken_0(): bruecken(0)
def bruecken_1(): bruecken(1)
def bruecken_2(): bruecken(2)
def bruecken_3(): bruecken(3)

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
