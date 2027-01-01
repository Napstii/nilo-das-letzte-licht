"""Himmelbett: Koenigin Daunela, ihr Bett, die Wachen, der Nachtschirm, die Rodelbahn.  blender -b --python traum_boss.py -- daunela himmelbett wachen schirm rodelbahn"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_figuren import *

def daunela():
    """Uebermuedete Stoffpuppe, fast neun Meter hoch. Steckt bis zur Huefte unter der Decke"""
    f = Figur(); A = f.add; H = D("creme"); KL = D("lila_satin"); GO = D("gold_satin"); HA = D("koralle_strick"); SP_ = D("creme_punkt")
    # Nachthemd: Rumpf mit Passe, Sternen und Spitzenkragen
    ru = lathe("ru", [(0, -.6), (2.35, -.6), (2.42, .3), (2.2, 1.4), (1.85, 2.5), (1.62, 3.3), (1.42, 4.0), (.95, 4.55), (.55, 4.75), (0, 4.8)], KL, 56)
    for v in ru.data.vertices: a = math.atan2(v.co.y, v.co.x); k = max(0, 1 - v.co.z / 3.2); r = 1 + .045 * k * S(a * 14); v.co.x *= r; v.co.y *= r * .82
    ru.data.update(); weight(ru, lambda c: {"brust": min(1, max(0, (c.z - 1.2) / 1.8)), "body": 1 - min(1, max(0, (c.z - 1.2) / 1.8))}); f.P.append(ru)
    FR = lambda x, z: -math.sqrt(max(.05, np.interp(z, (-.6, .3, 1.4, 2.5, 3.3, 4.0, 4.55), (2.35, 2.42, 2.2, 1.85, 1.62, 1.42, .95)) ** 2 - x * x)) * .82
    for x, z, r_, w in ((-.9, 2.9, .22, .3), (.85, 2.4, .26, -.2), (-.35, 1.9, .24, .1), (1.2, 1.4, .25, .4), (-1.3, 1.5, .26, -.4), (.3, 1.0, .24, .2), (.05, 3.25, .0, 0)):
        if r_: A(M(stern(r_, r_ * .45, 0, .05, GO), T(x, FR(x, z) - .02, z) @ Rx(PI / 2) @ Rz(w)), "brust" if z > 2.2 else "body")
    [A(o, "brust") for z in (3.0, 3.55, 4.05) for o in knopf((0, FR(0, z) - .02, z), .13, GO)]
    k = 96
    for R0, R1, z0, z1, m in ((.80, 1.75, 4.62, 4.05, SP_), (.72, 1.30, 4.72, 4.42, D("weisslack") if False else H)):
        v = [((R0 + (R1 - R0) * t) * C(a) * (1 + .05 * t * S(a * 15)), (R0 + (R1 - R0) * t) * S(a) * .86 * (1 + .05 * t * S(a * 15)), z0 + (z1 - z0) * t ** 1.3 + .06 * t * C(a * 15)) for t in (0, .35, .7, 1) for a in np.linspace(0, math.tau, k + 1)[:-1]]; o = obj("kr", v, [(j * k + (i + 1) % k, j * k + i, (j + 1) * k + i, (j + 1) * k + (i + 1) % k) for j in range(3) for i in range(k)], m); mod(o, "SOLIDIFY", thickness=.05); A(o, "brust")
    # Schlafmaske haengt um den Hals
    A(M(tube("sg", [(C(a) * 1.02, S(a) * .92, 0) for a in np.linspace(-PI * .9, PI * -.1 + math.tau * 0, 3)] and [(-.8, .2, .28), (-1.05, -.6, .10), (-.70, -1.42, -.12), (.70, -1.42, -.12), (1.05, -.6, .10), (.8, .2, .28)], .05, D("nacht"), 8), T(0, 0, 4.42)), "brust")
    for s in (-1, 1): A(M(sphere("sm", (0, 0, 0), (.46, .10, .30), D("nacht_satin"), 24, 14), T(s * .40, -1.56, 4.22) @ Rx(-.35) @ Rz(s * -.16)), "brust"); A(tube("sw", [(s * .40 + C(a) * .26, -1.68, 4.17 - S(a) * .10) for a in np.linspace(.2, PI - .2, 8)], .022, GO, 6), "brust")
    # Kopf
    Z = 6.35; c, r = (0, -.05, Z), (1.82, 1.62, 1.66); A(sphere("kf", c, r, H, 60, 40), "head"); F = auge_flaeche(c, r); hk = sphere("hk", c, (r[0] * 1.03, r[1] * 1.03, r[2] * 1.03), HA, 48, 32); import bmesh; b_ = bmesh.new(); b_.from_mesh(hk.data); bmesh.ops.bisect_plane(b_, geom=b_.verts[:] + b_.edges[:] + b_.faces[:], plane_co=(0, -1.0, Z + 1.05), plane_no=(0, .75, 1.0), clear_inner=True); b_.to_mesh(hk.data); b_.free(); A(hk, "head"); A(tube("hn", [(0, 0, 4.5), (0, 0, 5.1)], .55, H, 20), "head")
    for s, n in ((1, ".L"), (-1, ".R")):
        x, z = s * .66, Z + .14; y = F(.66, z) + .34; A(sphere("ew", (x, y, z), (.47, .48, .54), WS(), 32, 22), "head"); A(sphere("ir", (x - s * .05, y - .405, z - .05), (.27, .095, .31), D("lila"), 24, 14), "eye" + n); A(sphere("pu", (x - s * .05, y - .465, z - .05), (.165, .05, .195), PU(), 20, 12), "eye" + n); A(sphere("gl", (x + .06, y - .505, z + .07), (.065, .025, .07), WS(), 10, 8), "eye" + n)
        li = sphere("li", (x, y, z), (.505, .525, .580), H, 32, 22); import bmesh; b = bmesh.new(); b.from_mesh(li.data); bmesh.ops.bisect_plane(b, geom=b.verts[:] + b.edges[:] + b.faces[:], plane_co=(x, y, z), plane_no=(0, 0, 1), clear_inner=True); b.to_mesh(li.data); b.free(); mod(li, "SOLIDIFY", thickness=.035); A(li, "lid" + n); [A(tube("wi", [(x + C(a) * .50, y - S(a) * .52, z + .01), (x + C(a) * .60, y - S(a) * .68, z + .02), (x + C(a) * .66, y - S(a) * .78, z + .10)], [.030, .024, .006], PU(), 6), "lid" + n) for a in ((.35, .8, 1.25, 1.7) if s > 0 else (PI - .35, PI - .8, PI - 1.25, PI - 1.7))]
        [A(tube("ri", [(x + C(a) * (.52 + .09 * q), F(min(1.5, abs(x + C(a) * .55)), z - .3) - .015 + .05 * abs(C(a)), z - .10 - S(a) * (.52 + .10 * q)) for a in np.linspace(.5, PI - .5, 11)], .028, D("lila"), 7), "head") for q in (0, 1)]
        A(tube("br", [(s * .22, F(.22, Z + .82) - .05, Z + .78), (s * .62, F(.62, Z + .92) - .07, Z + .95), (s * 1.10, F(1.1, Z + .84) - .02, Z + .86)], [.07, .115, .04], HA, 12), "brow"); A(sphere("bk", (s * 1.02, F(1.02, Z - .52) + .08, Z - .50), (.33, .12, .25), D("rosa"), 22, 14), "head"); [A(o, "head") for o in naht([(s * .80, F(.8, Z - .42) - .045, Z - .42), (s * 1.18, F(1.18, Z - .56) - .03, Z - .56)], D("koralle"), 3, .022, .10)]
    [A(o, "head") for o in knopf((0, F(0, Z - .26) - .0, Z - .26), .19, D("holzrot"))]
    # Mund: im Ruhezustand ein Strich aus Lippen. Zum Oeffnen ziehen zwei Knochen die Mitte der Lippen auseinander, die Ecken bleiben am Kopf
    ZM = Z - .76; MB = .66; fm = lambda x, z: F(x, z) - .022; bu = lambda x: max(0, C(PI / 2 * min(1, abs(x) / MB))) ** .8
    def zieh(o, oben):
        """oben(co) = Anteil, der an der Oberlippe haengt"""
        weight(o, lambda c: (lambda w, q: {"lippe": w * q, "mouth": w * (1 - q), "head": 1 - w})(bu(c.x), oben(c))); f.P.append(o)
    U = np.linspace(-1, 1, 25); V = np.linspace(0, 1, 7)
    zieh(obj("mi", [(u * MB, fm(u * MB, ZM) - .36 * v * (1 - v) * bu(u * MB), ZM + .012 - .024 * v) for v in V for u in U], [(j * 25 + i, (j + 1) * 25 + i, (j + 1) * 25 + i + 1, j * 25 + i + 1) for j in range(6) for i in range(24)], D("mund")), lambda c: min(1, max(0, (c.z - ZM + .012) / .024)))
    zieh(obj("zu", [(u * .34, fm(u * .34, ZM) - .030 - .36 * (1 - v * .5) * v * .5 - .035 * (1 - u * u) * S(PI * v), ZM - .012 + .011 * v * math.sqrt(max(0, 1 - u * u))) for v in np.linspace(0, 1, 6) for u in np.linspace(-1, 1, 13)], [(j * 13 + i, j * 13 + i + 1, (j + 1) * 13 + i + 1, (j + 1) * 13 + i) for j in range(5) for i in range(12)], D("zunge")), lambda c: min(1, max(0, (c.z - ZM + .012) / .024)))
    zieh(tube("ol", [(x, fm(x, ZM) - .02, ZM + .045 + .03 * (1 - (x / MB) ** 2) - .045 * max(0, 1 - abs(x) / .16)) for x in np.linspace(-MB, MB, 21)], [.045 + .035 * (1 - abs(u) ** 2.5) for u in np.linspace(-1, 1, 21)], D("koralle"), 12), lambda c: 1.)
    zieh(tube("ul", [(x, fm(x, ZM) - .02, ZM - .050 - .02 * (1 - (x / MB) ** 2)) for x in np.linspace(-MB, MB, 21)], [.045 + .048 * (1 - abs(u) ** 2.5) for u in np.linspace(-1, 1, 21)], D("koralle"), 12), lambda c: 0.)
    # Haare aus dicker Wolle: Scheitel, zwei Schnecken, Zoepfe mit Schleifen
    for i in range(-9, 10):
        a = i * .165; p = [(S(a) * 1.55, F(min(1.5, abs(S(a) * 1.55)), Z + 1.05) * .62, Z + 1.05 - .55 * abs(S(a)) ** 2), (S(a) * 1.72, .15, Z + 1.35 - .72 * abs(S(a)) ** 2), (S(a) * 1.70, .95, Z + .85 - .6 * abs(S(a)) ** 2), (S(a) * 1.35, 1.42, Z - .1), (S(a) * 1.0, 1.45, Z - 1.0)]; q, rr = fein(p, [.10, .17, .19, .18, .13], 4); A(schlauch(q, rr, HA, 10), "head")
    for s, n in ((1, ".L"), (-1, ".R")):
        zp = fein([(s * .15, -1.42, Z + 1.02), (s * .75, -1.36, Z + 1.02), (s * 1.42, -.80, Z + .62), (s * 1.86, -.10, Z + .20)], [.16, .22, .24, .22], 5); A(schlauch(*zp, HA, 12), "head"); A(schlauch(*fein([(s * .15, -1.18, Z + 1.24), (s * .80, -1.05, Z + 1.26), (s * 1.50, -.45, Z + .85), (s * 1.92, .10, Z + .30)], [.16, .22, .24, .22], 5), HA, 12), "head")
        ce = Vector((s * 2.02, .05, Z + .02)); sp = [ce + Vector((s * (.30 - .10 * k / 40), C(k * .42) * (.60 - .42 * k / 40), S(k * .42) * (.60 - .42 * k / 40))) for k in range(41)]; A(schlauch(sp, [.20] * 41, HA, 10), "zopf" + n); A(sphere("sk", ce + Vector((s * .10, 0, 0)), (.26, .62, .62), HA, 24, 16), "zopf" + n)
        for j in range(4): A(sphere("zf", (s * (2.15 + .05 * j), .02, Z - .85 - .46 * j), (.27 - .03 * j, .27 - .03 * j, .30), HA, 16, 12), "zopf" + n)
        A(torus("zg", (s * 2.31, .02, Z - 2.48), .13, .06, D("mint_satin"), 18, 8), "zopf" + n); [A(M(sphere("zs", (e * .24, 0, 0), (.26, .10, .17), D("mint_satin"), 18, 12), T(s * 2.31, -.16, Z - 2.46) @ Ry(e * .2)), "zopf" + n) for e in (-1, 1)]; [A(tube("zz", [(s * 2.31 + e, .02, Z - 2.5), (s * 2.31 + e * 2, 0, Z - 2.95)], [.07, .02], HA, 7), "zopf" + n) for e in (-.09, 0, .09)]
    # Krone aus Goldfilz, schief, darin Miras Birne
    KR = T(.10, .12, Z + 1.36) @ Ry(.12); n = 80; v = []
    for j, (rr, zz) in enumerate(((1.02, 0), (1.05, .20), (1.10, .48), (1.16, 0))):
        for i in range(n): a = math.tau * i / n; z_ = zz if j < 3 else .52 + .62 * (1 - abs(((i / n * 7) % 1) * 2 - 1)) ** 1.0; v.append((C(a) * rr, S(a) * rr * .92, z_))
    o = obj("kn", v, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(3) for i in range(n)], GO); mod(o, "SOLIDIFY", thickness=.09); A(M(o, KR), "krone"); A(M(ring_([(C(a) * 1.05, S(a) * .97, .06) for a in np.linspace(0, math.tau, 50)[:-1]], .11, D("rot"), 9), KR), "krone")
    for i in range(7): a = math.tau * (i + .5) / 7; A(M(sphere("kk", (C(a) * 1.17, S(a) * 1.08, 1.20), .125, D(("holzrot", "mint_satin", "himmel")[i % 3]), 14, 10), KR), "krone"); [A(M(x, KR), "krone") for x in knopf((C(a) * 1.10, S(a) * 1.02, .34), .12, D(("mint_satin", "himmel", "holzrot")[i % 3]), (C(a), S(a), 0))]
    A(M(lathe("kp", [(0, .02), (.98, .02), (.95, .22), (.70, .34), (0, .38)], D("rot"), 36), KR), "krone"); A(M(lathe("fa", [(0, .34), (.34, .34), (.34, .44), (.30, .47), (.34, .50), (.30, .53), (.34, .56), (.30, .60), (0, .60)], GM(), 26), KR), "krone"); bi = lathe("bi", [(.29, .58), (.32, .68), (.50, .92), (.62, 1.20), (.58, 1.48), (.40, 1.70), (.16, 1.80), (0, 1.82)], D("leucht"), 30)
    M(bi, KR)
    # Arme: Puffaermel, Unterarm, Faustling
    for s, n in ((1, ".L"), (-1, ".R")):
        A(sphere("pa", (s * 1.95, 0, 3.75), (.88, .80, .80), KL, 30, 20), "arm" + n); displace(f.P[-1], .06, 1.6, 4); A(torus("ab", (s * 2.55, -.08, 3.15), .46, .10, GO, 28, 8, Euler((0, s * -.75, 0))), "arm" + n)
        q, rr = fein([(s * 2.35, -.05, 3.35), (s * 3.0, -.20, 2.55), (s * 3.35, -.45, 1.75)], [.42, .40, .38], 5); A(tube("oa", q, rr, H, 20), "arm" + n); A(sphere("el", (s * 3.35, -.45, 1.75), .40, H, 20, 14), "unter" + n); q, rr = fein([(s * 3.35, -.45, 1.75), (s * 3.45, -1.20, 1.15), (s * 3.30, -2.10, .85)], [.39, .37, .36], 5); A(tube("ua", q, rr, H, 20), "unter" + n); A(torus("hb", (s * 3.28, -2.18, .84), .38, .11, D("rosa_satin"), 26, 9, Euler((PI / 2 - .2, 0, 0))), "hand" + n)
        h = Vector((s * 3.22, -2.85, .80)); A(sphere("ha", h, (.66, .74, .46), H, 28, 20), "hand" + n); [A(tube("fi", fein([h + Vector((i * .36, -.40, 0)), h + Vector((i * .44, -.92, .02)), h + Vector((i * .46, -1.30, -.08))], [.26, .25, .18], 4)[0], fein([h] * 3, [.26, .25, .18], 4)[1], H, 14), "hand" + n) for i in (-1, 0, 1)]; A(tube("da", fein([h + Vector((-s * .45, .10, .05)), h + Vector((-s * .86, -.22, .12)), h + Vector((-s * 1.02, -.58, .08))], [.24, .23, .16], 4)[0], fein([h] * 3, [.24, .23, .16], 4)[1], H, 14), "hand" + n); [A(o, "hand" + n) for i in (-.5, .5) for o in naht([h + Vector((i * .36, -.30, .44)), h + Vector((i * .40, -.70, .33))], D("koralle"), 3, .020, .09)]
    B_ = {"root": ((0, 0, 0), (0, 0, .5), None), "body": ((0, 0, 0), (0, 0, 1.6), "root"), "brust": ((0, 0, 1.6), (0, 0, 4.4), "body"), "head": ((0, 0, 4.7), (0, 0, 6.2), "brust"), "brow": ((0, -1.6, Z + .85), (0, -1.6, Z + 1.1), "head"), "mouth": ((0, -1.5, ZM - .02), (0, -1.5, ZM - .3), "head"), "lippe": ((0, -1.5, ZM + .02), (0, -1.5, ZM + .3), "head"), "krone": ((.1, .12, Z + 1.36), (.1, .12, Z + 2), "head")}
    for s, n in ((1, ".L"), (-1, ".R")): y = F(.66, Z + .14) + .34; B_.update({"eye" + n: ((s * .61, y, Z + .09), (s * .61, y, Z + .4), "head"), "lid" + n: ((s * .66, y, Z + .14), (s * .66, y, Z + .5), "head"), "zopf" + n: ((s * 1.95, .05, Z + .4), (s * 2.2, .05, Z - 1), "head"), "arm" + n: ((s * 1.75, 0, 3.75), (s * 3.35, -.45, 1.75), "brust"), "unter" + n: ((s * 3.35, -.45, 1.75), (s * 3.3, -2.1, .85), "arm" + n), "hand" + n: ((s * 3.28, -2.18, .84), (s * 3.2, -3.2, .8), "unter" + n)})
    L = lambda k, a=0: {"lid.L": {"r": (k, 0, a)}, "lid.R": {"r": (k, 0, -a)}}                                    # k: 0 halb offen, -45 wach, 75 zu
    def z(*d):
        o = {}
        for x in d: o.update(x)
        return o
    at = lambda t, k=1.: {"body": {"s": (1 + .010 * k * S(T_(t)), 1 + .014 * k * S(T_(t)), 1 + .010 * k * S(T_(t)))}, "zopf.L": {"r": (3 * S(T_(t) - 1), 0, 0)}, "zopf.R": {"r": (3 * S(T_(t) - 1.4), 0, 0)}}
    bz = lambda t, t0, k: k + (92 - k) * max(0, 1 - abs(t - t0) / .035); arm = lambda l=(0, 0, 0), r=(0, 0, 0), ul=(0, 0, 0), ur=(0, 0, 0): {"arm.L": {"r": l}, "arm.R": {"r": r}, "unter.L": {"r": ul}, "unter.R": {"r": ur}}; RU = arm((-12, 4, 0), (-12, -4, 0)); MU = lambda k: {"mouth": {"l": (0, F(0, ZM - .020 * k) - F(0, ZM) - .0022 * k, -.020 * k)}, "lippe": {"l": (0, F(0, ZM + .0042 * k) - F(0, ZM) - .0026 * k, .0042 * k)}}
    # HOCH: Arme hoch, KH: Hand zum Klatschen hoch, MH: Hand vor den Mund; SP spiegelt auf die linke Seite
    HOCH = arm((-128, -23, 36), (-128, 23, -36), (23, 13, 33), (23, -13, -33)); KH = ((-124, 21, -37), (31, -11, -31)); MH = ((-43, 33, 25), (-2, -136, 8)); SP = lambda q: tuple((x, -y, -z_) for x, y, z_ in q); wut_ = lambda q: {"brow": {"l": (0, 0, -.16 * q)}}
    ak = [("idle-loop", 3.2, lambda t: z(at(t), RU, L(bz(t, .5, -12)), {"head": {"r": (2 * S(T_(t)), 3 * S(T_(t) - .7), 5 * S(T_(t)))}}, MU(2))),
        ("redet-loop", 1.4, lambda t: z(at(t), {"head": {"r": (5 * S(T_(t) * 2), 5 * S(T_(t)), 6 * S(T_(t) + 1))}, "brust": {"r": (3 * S(T_(t)), 0, 0)}}, arm((-34 + 10 * S(T_(t) * 2), 14, 0), (-26 + 8 * S(T_(t) + 1), -14, 0), (-30, 0, 0), (-30, 0, 0)), L(bz(t, .7, -20)), MU(4 + 14 * abs(S(T_(t) * 3))))),
        ("gaehn", 2.6, lambda t: keys(t, [(0, z(RU, L(-12), MU(2))), (.30, z({"head": {"r": (-20, 5, 0)}, "brust": {"r": (-9, 0, 0), "s": (1.04, 1.04, 1.03)}}, arm((-10, 10, 0), MH[0], (0, 0, 0), MH[1]), L(92), MU(34))), (.68, z({"head": {"r": (-23, -5, 0)}, "brust": {"r": (-10, 0, 0), "s": (1.05, 1.05, 1.03)}}, arm((-12, 12, 0), (-46, 34, 25), (0, 0, 0), (-4, -136, 8)), L(92), MU(38))), (.86, z({"head": {"r": (4, 0, 14)}}, RU, L(-40), MU(2), wut_(1))), (1, z(RU, L(-12), MU(2)))])),
        ("nick", 1.0, lambda t: keys(t, [(0, z(RU, L(-12), MU(2))), (.4, z({"head": {"r": (18, 6, 0)}, "brust": {"r": (8, 0, 0)}}, RU, L(50), MU(6))), (.55, z({"head": {"r": (6, 4, 0)}, "brust": {"r": (5, 0, 0)}}, RU, L(20), MU(4))), (1, z({"head": {"r": (33, 8, 0)}, "brust": {"r": (15, 0, 0)}}, arm((8, 0, 0), (8, 0, 0)), L(92), MU(9)))])),
        ("schlaf-loop", 3.0, lambda t: z({"head": {"r": (33 + 1.8 * S(T_(t)), 8, 0)}, "brust": {"r": (15, 0, 0), "s": (1 + .02 * S(T_(t)), 1 + .02 * S(T_(t)), 1)}, "zopf.L": {"r": (-26, 0, 0)}, "zopf.R": {"r": (-26, 0, 0)}}, arm((8, 0, 0), (8, 0, 0)), L(92), MU(9 + 5 * S(T_(t))))),
        ("wach", .7, lambda t: keys(t, [(0, z({"head": {"r": (33, 8, 0)}, "brust": {"r": (15, 0, 0)}}, L(92), MU(9))), (.3, z({"head": {"r": (-16, 0, 0)}, "brust": {"r": (-8, 0, 0)}, "krone": {"l": (0, 0, .35)}}, arm((-50, 30, 0), (-50, -30, 0)), L(-45), MU(22))), (1, z(RU, L(-30), MU(2), wut_(1)))])),
        ("wurf.R", 1.3, lambda t: keys(t, [(0, z(RU, L(-25), MU(2))), (.42, z({"brust": {"r": (-6, 0, -28)}, "head": {"r": (0, 0, 18)}}, arm((-30, 16, 0), (-172, -34, 0), (-20, 0, 0), (-54, 0, 0)), L(-35), MU(6), wut_(1))), (.60, z({"brust": {"r": (16, 0, 30)}, "head": {"r": (-6, 0, -16)}}, arm((20, 16, 0), (-58, -4, 0), (0, 0, 0), (-4, 0, 0)), L(-40), MU(18), wut_(1))), (1, z(RU, L(-12), MU(2)))])),
        ("wurf.L", 1.3, lambda t: keys(t, [(0, z(RU, L(-25), MU(2))), (.42, z({"brust": {"r": (-6, 0, 28)}, "head": {"r": (0, 0, -18)}}, arm((-172, 34, 0), (-30, -16, 0), (-54, 0, 0), (-20, 0, 0)), L(-35), MU(6), wut_(1))), (.60, z({"brust": {"r": (16, 0, -30)}, "head": {"r": (-6, 0, 16)}}, arm((-58, 4, 0), (20, -16, 0), (-4, 0, 0), (0, 0, 0)), L(-40), MU(18), wut_(1))), (1, z(RU, L(-12), MU(2)))])),
        ("welle", 1.6, lambda t: keys(t, [(0, z(RU, L(-25), MU(2))), (.18, z({"brust": {"r": (14, 0, 0)}, "head": {"r": (-8, 0, 0)}}, arm((14, 6, 0), (14, -6, 0)), L(-30), wut_(1))), (.48, z({"brust": {"r": (-12, 0, 0)}, "head": {"r": (-4, 0, 0)}, "root": {"l": (0, 0, .35)}}, HOCH, L(-40), MU(12), wut_(1))), (.62, z({"brust": {"r": (24, 0, 0)}, "head": {"r": (-14, 0, 0)}}, arm((-38, 4, 0), (-38, -4, 0)), L(-40), MU(20), wut_(1))), (1, z(RU, L(-12), MU(2)))])),
        ("klatsch.R", 1.5, lambda t: keys(t, [(0, z(RU, L(-25), MU(2))), (.40, z({"brust": {"r": (-8, -6, -16)}, "head": {"r": (4, 0, 12)}}, arm((0, 8, 0), KH[0], (0, 0, 0), KH[1]), L(-35), MU(5), wut_(1))), (.52, z({"brust": {"r": (30, 0, 10)}, "head": {"r": (-16, 0, -6)}}, arm((10, 8, 0), (-66, 6, 0), (0, 0, 0), (18, 0, 0)), L(-40), MU(18), wut_(1))), (.70, z({"brust": {"r": (30, 0, 10)}, "head": {"r": (-14, 0, -6)}}, arm((10, 8, 0), (-65, 6, 0), (0, 0, 0), (18, 0, 0)), L(-30), MU(6), wut_(1))), (1, z(RU, L(-12), MU(2)))])),
        ("klatsch.L", 1.5, lambda t: keys(t, [(0, z(RU, L(-25), MU(2))), (.40, z({"brust": {"r": (-8, 6, 16)}, "head": {"r": (4, 0, -12)}}, arm(SP(KH)[0], (0, -8, 0), SP(KH)[1], (0, 0, 0)), L(-35), MU(5), wut_(1))), (.52, z({"brust": {"r": (30, 0, -10)}, "head": {"r": (-16, 0, 6)}}, arm((-66, -6, 0), (10, -8, 0), (18, 0, 0), (0, 0, 0)), L(-40), MU(18), wut_(1))), (.70, z({"brust": {"r": (30, 0, -10)}, "head": {"r": (-14, 0, 6)}}, arm((-65, -6, 0), (10, -8, 0), (18, 0, 0), (0, 0, 0)), L(-30), MU(6), wut_(1))), (1, z(RU, L(-12), MU(2)))])),
        ("treffer", 1.2, lambda t: keys(t, [(0, z({"head": {"r": (33, 8, 0)}, "brust": {"r": (15, 0, 0)}}, L(92))), (.12, z({"head": {"r": (30, 0, 0), "s": (1.12, 1.12, .78)}, "brust": {"r": (10, 0, 0), "s": (1.08, 1.08, .86)}, "krone": {"r": (0, 24, 0)}}, L(-45), MU(30))), (.34, z({"head": {"r": (-18, 12, 0), "s": (.96, .96, 1.08)}, "krone": {"r": (0, -14, 0), "l": (0, 0, .5)}}, arm((-120, 50, 0), (-120, -50, 0)), L(-45), MU(34))), (.65, z({"head": {"r": (-8, -12, 0)}}, arm((-90, 40, 0), (-90, -40, 0)), L(-45), MU(20), wut_(1))), (1, z(RU, L(-30), MU(4), wut_(1)))])),
        ("wut-loop", .8, lambda t: z({"root": {"l": (0, 0, .5 * abs(S(T_(t))))}, "head": {"r": (-6, 9 * S(T_(t)), 8 * S(T_(t)))}, "zopf.L": {"r": (0, 26 * S(T_(t)), 0)}, "zopf.R": {"r": (0, 26 * S(T_(t)), 0)}}, arm((-96 + 62 * S(T_(t)), 14, 0), (-96 - 62 * S(T_(t)), -14, 0), (-28, 0, 0), (-28, 0, 0)), L(-45), MU(22 + 10 * S(T_(t) * 2)), wut_(1.3))),
        ("huepf-loop", 1.2, lambda t: (lambda k: z({"root": {"l": (0, 0, 1.7 * k)}, "body": {"s": (1 + .08 * (1 - k) ** 4, 1 + .08 * (1 - k) ** 4, 1 - .10 * (1 - k) ** 4)}, "head": {"r": (-8 + 16 * (1 - k), 0, 0)}, "zopf.L": {"r": (0, -50 * k, 0)}, "zopf.R": {"r": (0, 50 * k, 0)}, "krone": {"l": (0, 0, .25 * k)}}, arm((-60 - 40 * k, 40 + 20 * k, 0), (-60 - 40 * k, -40 - 20 * k, 0)), L(-45), MU(8 + 18 * k), wut_(1.2)))(abs(S(PI * t)))),
        ("legt", 3.4, lambda t: keys(t, [(0, z(RU, L(20), MU(2))), (.25, z({"head": {"r": (-22, 0, 0)}, "brust": {"r": (-8, 0, 0)}}, arm((-30, 40, 0), MH[0], (0, 0, 0), MH[1]), L(92), MU(38))), (.45, z({"head": {"r": (8, 0, 0)}}, RU, L(55), MU(4))), (1, z({"root": {"l": (0, .5, -1.0), "r": (-43, 0, 0)}, "head": {"r": (6, 24, 12)}}, arm((14, -6, 0), (14, 6, 0), (-8, 0, -34), (-8, 0, 34)), L(92), MU(4)))])),
        ("liegt-loop", 4.0, lambda t: z({"root": {"l": (0, .5, -1.0), "r": (-43, 0, 0)}, "head": {"r": (6 + 1.5 * S(T_(t)), 24, 12)}, "brust": {"s": (1 + .022 * S(T_(t)), 1 + .035 * S(T_(t)), 1)}}, arm((14, -6, 0), (14, 6, 0), (-8, 0, -34), (-8, 0, 34)), L(92), MU(4 + 6 * max(0, S(T_(t))))))]
    f.fertig("daunela", B_, ak, [("birne", [bi], "krone")])
def himmelbett():
    """30 x 34 m, Oberkante der Matratze bei 8 m. Die Decke der Koenigin ist ein eigenes Modell"""
    W_, T_ = 30., 34.; HO = lack("blau"); GO = D("gold_satin"); ps = []; dk = []
    ps += [box("se", (s * 14.6, 0, 3.6), (.9, 33.2, 1.9), HO, .18, 3) for s in (-1, 1)] + [box("sf", (0, 16.6, 3.6), (29.2, .9, 1.9), HO, .18, 3), box("sk", (0, -16.6, 3.6), (29.2, .9, 1.9), HO, .18, 3)] + [box("bo", (0, 0, 3.0), (28.6, 32.6, .5), D("natur"), .04, 1)] + [box("zi", (0, -17.10, 3.6), (22, .16, .9), lack("gelb"), .05, 2)]
    ps += [M(q, T(0, -17.16, 3.6 + (i % 2) * .0) @ T(-9 + 3 * i, 0, 0) @ Rx(PI / 2)) for i in range(7) for q in [stern(.46, .21, 0, .12, GM())]]
    ps += matratze((0, 0, 4.4), 29.6, 33.4, 3.55, D("creme_streif"), D("drillich"), D("gold_satin"), D("lila"), 16., .55, 120, .12, 3.4)
    o_ = len(ps)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 15.0, sy * 17.0; H_ = 25.0; pr = [(0, 0), (1.35, 0), (1.45, .5), (1.05, .9), (1.25, 1.5), (.85, 2.2), (.95, 5.4), (1.15, 6.0), (.80, 6.6), (.62, 8.6), (.80, 11.), (.92, 14.), (.74, 17.), (.60, 20.), (.85, 21.0), (.62, 21.8), (.95, 22.6), (.95, 24.6), (.7, 25.), (0, 25.)]; ps.append(lathe("pf", pr, HO, 30, (x, y, 0))); ps += [torus("pr", (x, y, z), r, .13, GM(), 32, 9) for z, r in ((1.0, 1.05), (6.0, 1.12), (14., .92), (21.0, .84), (23.6, .96))] + knauf((x, y, 24.95), 1.0, GM())
    # Kopfteil und Fussteil
    kt = bogenplatte("kt", 27.6, 9.0, 0, .8, HO, 40); [setattr(v.co, "z", 9.0 + (v.co.z - 9.0) * .42 if v.co.z > 9.0 else v.co.z) for v in kt.data.vertices]; mod(kt, "BEVEL", width=.18, segments=2); ps.append(M(kt, T(0, 17.0, 4.2))); po = bogenplatte("po", 24.4, 7.6, 0, .6, D("rosa_satin"), 40); [setattr(v.co, "z", 7.6 + (v.co.z - 7.6) * .40 if v.co.z > 7.6 else v.co.z) for v in po.data.vertices]; ps.append(M(po, T(0, 16.55, 4.6)))
    for i in range(-4, 5):
        for j in range(4): x = i * 2.7 + (1.35 if j % 2 else 0); z = 9.0 + 1.75 * j; (abs(x) < 11.4) and ps.extend(knopf((x, 16.24, z), .30, GO)); (abs(x) < 10.4 and j < 3) and ps.extend([tube("rq", [(x, 16.22, z), (x + e * 1.35, 16.10, z + 1.75)], .05, D("rosa"), 5) for e in (-1, 1)])
    # Berg aus Kopfkissen hinter der Koenigin
    for i, (x, z, w, h, st_, kp, ro) in enumerate(((-7.5, 8.0, 9.5, 6.2, "himmel_stern", "gold_satin", .12), (7.5, 8.0, 9.5, 6.2, "mint_blume", "creme", -.12), (0, 8.0, 10.5, 6.6, "rosa_punkt", "gold_satin", 0), (-11.0, 8.0, 5.0, 3.8, "gelb_karo", "creme", .3), (11.2, 8.0, 5.0, 3.8, "lila_stern", "gold_satin", -.3))): ps += kissen((x, 14.6 - (.0 if i < 3 else 1.6), z + h * .43), w, h, 2.3, D(st_), D(kp), 20 + i, 1., 22, T(0, 0, 0) @ Rz(ro) @ Rx(1.22))
    # Stufen am Fussende: herausgezogene Schubladen, mal links, mal rechts
    sch = []
    for i, (x, z, r_) in enumerate(((-6.0, .15, 5.4), (-2.0, 1.75, 4.2), (2.6, 3.35, 3.4), (7.0, 4.95, 2.6), (11.0, 6.35, 1.9))): y0 = -17.2 - r_ + 1.4; sch += [q_((x, y0 - 1.4 - .12, z - .0), (4.3, .30, 1.62), lack("rosa"), .08), sphere("gr", (x, y0 - 1.75, z + .80), .24, GM(), 16, 12)] + [q_((x + s * 2.0, y0 + r_ / 2 - 1.2, z), (.22, r_ + .6, 1.45), D("natur"), .04) for s in (-1, 1)] + [q_((x, y0 + r_ / 2 - 1.2, z), (4.0, r_ + .6, .22), D("natur"), .02)] + matratze((x, y0 + r_ / 2 - 1.25, z + .2), 3.7, r_ + .3, 1.42, D(("rot_punkt", "blau_karo", "gelb_blume", "mint_streif", "himmel_stern")[i]), D("creme"), D("creme"), None, 6., .22, 40, .02, 1.6)
    ps += sch
    aus("himmelbett", ps, (), True, 0., 4., 10)
def baldachin():
    """Dach mit Volant und Quasten"""
    ps = []
    def ba(u, v): x, y = (2 * u - 1) * 15.8, (2 * v - 1) * 17.8; r = max(abs(x) / 15.8, abs(y) / 17.8); return (x, y, .6 + 2.6 * (1 - r ** 2.2) + .18 * S(x * 1.1) * S(y * 1.1) * (1 - r))
    ps.append(tuch(ba, 40, 44, D("nacht_grossstern"), .30)); pe = [(-15.8, -17.8), (15.8, -17.8), (15.8, 17.8), (-15.8, 17.8), (-15.8, -17.8)]; 
    for (x0, y0), (x1, y1) in zip(pe, pe[1:]):
        L_ = math.hypot(x1 - x0, y1 - y0); n = round(L_ / 2.6); ps.append(tuch(lambda u, v: (x0 + (x1 - x0) * u + (y1 - y0) / L_ * .22 * S(u * n * math.tau) * v, y0 + (y1 - y0) * u - (x1 - x0) / L_ * .22 * S(u * n * math.tau) * v, .75 - v * (1.6 + .75 * abs(S(u * n * PI)))), n * 7, 5, D("lila_satin"), .10)); ps.append(tube("bo", [(x0, y0, .72), (x1, y1, .72)], .24, D("gold_satin"), 10)); ps.append(tube("fr", [(x0 + (x1 - x0) * u, y0 + (y1 - y0) * u, .72 - 1.65 - .75 * abs(S(u * n * PI))) for u in np.linspace(0, 1, n * 7 + 1)], .11, D("gold_satin"), 7)); [ps.extend(quaste((x0 + (x1 - x0) * (k + .5) / n, y0 + (y1 - y0) * (k + .5) / n, -1.75), 1.0, D("gold_satin"), .20)) for k in range(0, n, 2)]
    ps += knauf((0, 0, 3.15), 1.2, GM()); fertig("baldachin", ps, True, (), 4., 10, None)
def vorhang():
    """am Pfosten, oben breit, in der Mitte gerafft"""
    ps = [tuch(lambda u, v: ((u - .5) * (5.6 * (1 - .82 * S(PI * min(1, v * 1.0)) ** 1.2) + .2) + 1.9 * (1 - S(PI * v) ** .8), .55 * S(u * 30) * (.35 + .65 * abs(1 - 2 * v)) , 15.4 * (1 - v)), 60, 26, D("lila_satin"), .10), torus("kr", (0, 0, 7.7), .75, .22, D("gold_satin"), 26, 9)] + quaste((.5, -.8, 7.6), 1.5, D("gold_satin"), .28); fertig("vorhang", ps, False, (), 3., 14, None)
def koenigsdecke():
    """reicht ihr bis zur Huefte, liegt auf der Matratze (z = 0)"""
    def de(u, v):
        x, y = (2 * u - 1) * 14.7, 9.0 - v * 7.6; q = math.exp(-((x / 2.8) ** 2 + ((y - 7.5) / 3.2) ** 2)); z = .48 + 2.07 * q + .10 * S(x * 1.7 + y) * S(y * 1.9) + .12 * abs(S(x * .9)) - .45 * max(0, abs(x) - 13.6) - (.5 * ease((v - .90) / .10) if v > .9 else 0); return (x, y, max(.06, z))
    ps = [tuch(de, 64, 36, D("nacht_grossstern"), .30), tube("um", [(x, 1.35 + .10 * S(x * 2), .30) for x in np.linspace(-14.7, 14.7, 50)], .32, D("creme_punkt"), 10)]; fertig("koenigsdecke", ps, True, (), 2., 14, 0.)
def wachen():
    """zwei Bettpfosten mit Helm und Bettpfanne als Schild; die Kordel dazwischen faellt, sobald genug Lichter da sind"""
    f = Figur(); A = f.add; H = lack("rot"); A(lathe("ko", [(0, 0), (.46, 0), (.50, .10), (.36, .20), (.44, .34), (.30, .50), (.36, 1.1), (.44, 1.6), (.34, 2.0), (.26, 2.1), (0, 2.12)], H, 32), "body"); [A(torus("ri", (0, 0, z), r, .035, GM(), 32, 7), "body") for z, r in ((.20, .37), (.50, .31), (1.98, .35))]
    c, r = (0, 0, 2.48), (.46, .44, .44); A(sphere("kf", c, r, D("natur"), 32, 22), "head"); F = auge_flaeche(c, r)
    for s in (-1, 1): glubsch(f, (s * .17, F(.17, 2.52) + .03, 2.52), .115, "head", D("natur"), .40, (-s * .01, -.01)); A(tube("br", [(s * .06, F(.06, 2.69) - .02, 2.665), (s * .18, F(.18, 2.70) - .03, 2.70), (s * .30, F(.30, 2.68) - .01, 2.66)], [.022, .036, .014], D("holzdunkel"), 8), "brow"); [A(tube("sb", [(0, F(0, 2.34) - .05, 2.355), (s * .12, F(.12, 2.33) - .06, 2.33), (s * .26, F(.26, 2.35) - .03, 2.40)], [.045, .055, .012], D("wolle"), 9), "head")]
    A(sphere("na", (0, F(0, 2.42) - .03, 2.42), (.07, .08, .07), D("koralle"), 16, 12), "head"); A(tube("mu", [(-.08, F(.08, 2.25) - .015, 2.245), (.08, F(.08, 2.25) - .015, 2.245)], .02, D("mund"), 7), "mouth"); A(lathe("he", [(.44, 2.62), (.50, 2.62), (.48, 2.70), (.44, 2.84), (.30, 2.98), (.10, 3.05), (0, 3.06)], mat("n_steel"), 32), "head"); A(torus("hr", (0, 0, 2.64), .48, .035, GM(), 34, 7), "head"); A(tube("hz", [(0, 0, 3.02), (0, 0, 3.22), (.03, .16, 3.42), (.06, .42, 3.38)], [.04, .06, .10, .03], D("rosa_strick"), 10), "head")
    for s, n in ((1, ".L"), (-1, ".R")): stoffarm(f, [(s * .36, 0, 1.72), (s * .62, -.04, 1.42), (s * .58, -.30, 1.20)], .075, H, "arm" + n); handschuh(f, (s * .58, -.36, 1.16), "arm" + n, s, WS(), 1.25)
    A(tube("sp", [(-.60, -.40, .05), (-.60, -.40, 2.9)], .035, D("natur"), 9), "arm.R"); A(M(sphere("wb", (0, 0, 0), (.26, .10, .30), D("wolle"), 18, 12), T(-.60, -.40, 3.1)), "arm.R"); A(M(lathe("sc", [(0, -.05), (.40, -.05), (.46, -.02), (.46, .03), (.38, .02), (0, .05)], GM(), 34), T(.60, -.55, 1.16) @ Rx(PI / 2)), "arm.L"); A(M(stern(.20, .09, 0, .03, D("nacht")), T(.60, -.60, 1.16) @ Rx(PI / 2)), "arm.L")
    f.fertig("bettwache", knochen((.3, 1.9), 2.12, (.36, 1.72), 1.1, (.2, .3), (.17, -.42, 2.52), (-.44, 2.245), 2.68), leute2(.5))
    ps = [tube("ko", [(-1.9 + 3.8 * t, 0, 1.45 - .55 * 4 * t * (1 - t)) for t in np.linspace(0, 1, 20)], .085, D("rot_satin"), 10)] + quaste((0, 0, .88), .5, D("gold_satin"), .10) + [sphere("ke", (s * 1.9, 0, 1.45), .13, GM(), 14, 10) for s in (-1, 1)]; fertig("absperrkordel", ps, False, (), 1., 12, 0.)
def schirm():
    """Nachtschirm: aussen Mitternachtsblau mit Goldkante, innen gestickte Sterne. Einmal offen (im Spiel aufgefaltet), einmal zu als Aufsatz"""
    def dach(R, h, z0, dick=.012, m=None):
        ps = []; N = 8; 
        def p(u, v): a = (u * N); k = a - math.floor(a); w = 1 - .16 * (4 * k * (1 - k)) * v ** 1.6; r = R * v * w; return (C(math.tau * u) * r, S(math.tau * u) * r, z0 + h * (1 - v ** 1.9) - .06 * R * (4 * k * (1 - k)) * v ** 2 * 0)
        ps.append(tuch(p, 64, 12, m or D("nacht_satin"), dick)); return ps, p
    ps, p = dach(1.55, .72, .0); st_ = random.Random(6)
    for i in range(8):
        a = math.tau * i / 8; ps.append(tube("ri", [(C(a) * 1.55 * v, S(a) * 1.55 * v, .72 * (1 - v ** 1.9) - .025) for v in np.linspace(.04, 1, 10)], .014, GM(), 6)); ps.append(sphere("sp", (C(a) * 1.57, S(a) * 1.57, -.01), .035, GM(), 10, 8)); ps.append(tube("st", [(C(a) * .06, S(a) * .06, .12), (C(a) * .72, S(a) * .72, .72 * (1 - (.72 / 1.55) ** 1.9) - .03)], .010, GM(), 5))
    ps.append(ring_([Vector(p(i / 96, 1)) for i in range(96)], .028, D("gold_satin"), 7))
    for i in range(26):
        u, v = st_.random(), st_.uniform(.25, .92); q = Vector(p(u, v)); e1 = (Vector(p(u, min(1, v + .02))) - Vector(p(u, v - .02))).normalized(); e2 = (Vector(p(u + .004, v)) - Vector(p(u - .004, v))).normalized(); n = e1.cross(e2).normalized(); n = -n if n.z > 0 else n; X = Matrix((e2, n.cross(e2), n)).transposed().to_4x4(); X.translation = q + n * .012; ps.append(M(stern(st_.uniform(.05, .10), .03, 0, .006, D("nachtleucht")), X))
    ps += [tube("sk", [(0, 0, -.95), (0, 0, .80)], .024, D("natur"), 10), lathe("sz", [(.03, .72), (.045, .74), (.03, .80), (.012, .92), (0, .94)], GM(), 14), tube("gr", [(0, 0, -.95), (0, 0, -1.12), (.05, 0, -1.21), (.13, 0, -1.21), (.17, 0, -1.13)], .034, D("holzrot"), 10), torus("gk", (0, 0, -.93), .035, .012, GM(), 16, 6)]; fertig("nachtschirm", ps, False, (), .8, 16, None)
    # Aufsatz an N0L1
    import n0l1 as nl; reset(); m = nl.mats(); H = lambda *p: Vector(p) - nl.HALT; W_ = H(-.215, .350, .640); nb = D("nacht_satin")
    P = [box("block", (0, .004, -.012), (.070, .052, .040), m["messing"], .010, 2), box("riegel", (0, .036, -.012), (.034, .014, .020), m["rot"], .004, 2), tube("rohr", [p for p, _ in nl.bogen([H(-.02, .30, .312), H(-.150, .335, .318), H(-.215, .345, .400), H(-.215, .345, .50)], 24)], .017, m["stahl"], 14)]
    n = 48; pr = [(.022, -.10), (.030, -.085), (.060, -.055), (.066, .02), (.058, .12), (.040, .23), (.020, .31), (.012, .33)]; v = []
    for j, (r_, z) in enumerate(pr): v += [(C(a) * r_ * (1 + .20 * S(a * 8 + z * 9) * (1 if 0 < j < 7 else 0)), S(a) * r_ * (1 + .20 * S(a * 8 + z * 9) * (1 if 0 < j < 7 else 0)), z) for a in np.linspace(0, math.tau, n + 1)[:-1]]
    u = [obj("zu", v, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(pr) - 1) for i in range(n)], nb), torus("ba", (0, 0, .03), .070, .009, D("gold_satin"), 30, 8), lathe("sp", [(0, .32), (.016, .32), (.020, .335), (.010, .36), (.004, .41), (0, .415)], m["messing"], 16), tube("st", [(0, 0, -.17), (0, 0, -.08)], .011, D("natur"), 9), lathe("ho", [(.030, -.14), (.044, -.13), (.046, -.09), (.036, -.08)], m["messing"], 22)] + [M(stern(.020, .009, 0, .004, m["messing"]), Rz(a) @ T(0, -.071, .03) @ Rx(PI / 2)) for a in (0,)]
    [M(o, T(*W_) @ Rx(-.22)) for o in u]; P += u; o = join(P, "automat"); bake_ao(o, rays=30, dist=.2); wear(o); o.name = "automat"
    Q = [M(lathe("na", [(0, -.02), (.024, -.02), (.028, 0), (.022, .02), (0, .024)], m["rot"], 18), Rx(PI / 2))]; lauf = join(Q, "lauf"); bake_ao(lauf, rays=16, dist=.12); wear(lauf); lauf.name = "lauf"; lauf.location = W_ + Vector((0, -.09, -.10)); export("aufsatz_schirm", [o, lauf]); lauf.hide_render = True
    # Bildchen: der offene Schirm von schraeg unten
    bpy.data.objects.remove(o); ps, p = dach(.30, .15, .0, .004); ps += [tube("ri", [(C(a) * .30 * v, S(a) * .30 * v, .15 * (1 - v ** 1.9) - .006) for v in np.linspace(.04, 1, 10)], .004, m["messing"], 6) for a in np.arange(8) * PI / 4] + [ring_([Vector(p(i / 96, 1)) for i in range(96)], .008, D("gold_satin"), 6), tube("sk", [(0, 0, -.28), (0, 0, .17)], .008, D("natur"), 8), tube("gr", [(0, 0, -.28), (0, 0, -.33), (.02, 0, -.355), (.045, 0, -.35), (.055, 0, -.325)], .011, m["rot"], 8), sphere("sz", (0, 0, .18), .012, m["messing"], 10, 8)]
    for a, v_ in ((.3, .6), (1.1, .75), (1.9, .5), (2.7, .8), (3.6, .6), (4.5, .78), (5.4, .55)): q = Vector(p(a / math.tau, v_)); ps.append(M(stern(.034, .015, 0, .004, m["gelb"] if "gelb" in m else D("leucht")), T(q.x, q.y, q.z + .008) @ Rz(a) @ Ry(.55 * v_)))
    o = join(ps, "bild"); bake_ao(o, rays=16, dist=.2); wear(o); M(o, T(-.29, 0, .74) @ Ry(.34) @ Rx(.42)); mat("r_glas", (.75, .92, .95), 0, .05)
    F = dict(d_nacht_satin=(.05, .08, .42), d_nacht=(.05, .08, .42), d_nacht_stern=(.05, .08, .42), d_gold_satin=(.90, .55, .10), d_natur=(.55, .34, .16), d_holzrot=(.70, .10, .08), d_leucht=(1., .80, .30), d_nachtleucht=(1., .80, .30))
    for q in bpy.data.materials:
        if q.name in F and q.node_tree: next(n for n in q.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (*F[q.name], 1)
    nl.bildchen("schirm", [o])
GRIFF = (-.446, .512)        # Griffstange: y, z im Kissen; Nilo sitzt bei y -.16, z .33
BOECKE = (30, 62, 94, 126, 180, 211, 246, 316, 348, 375, 414, 436)              # Meter von oben, an denen die Bahn auf einem Bock steht
def rodelbahn():
    """Bahn aus Bettlaken: Wanne 5.6 m breit auf Holzreifen; Luecken mit Sternen- und Sonnenstuecken, am Ende eine Schanze auf Holzboecken. Schreibt level/rodel.json"""
    import traum_common as tc, json
    from traum_mond import balken
    PW, L = tc.rodel_fein(); P = [Vector((x, -z, y)) for x, y, z, _ in PW]; n = len(P); dl = L / (n - 1); q = [(-2.95, 1.05), (-2.80, 1.10), (-2.55, .62), (-1.9, .18), (-1.0, .02), (0, 0), (1.0, .02), (1.9, .18), (2.55, .62), (2.80, 1.10), (2.95, 1.05)]; F_ = []
    json.dump({"laenge": round(L, 2), "bahn": [[round(v, 3) for v in p] for p in PW], "luecken": tc.RODEL_LUECKEN, "boecke": [[round(v, 2) for v in PW[int(round(a / dl))][:3]] for a in BOECKE]}, open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "level", "rodel.json"), "w")); print("RODEL", round(L, 1), n)
    for i in range(n):
        t = (P[min(n - 1, i + 1)] - P[max(0, i - 1)]).normalized(); s = t.cross(Vector((0, 0, 1))).normalized(); u = s.cross(t); w = PW[i][3]; F_.append((t, s * C(w) - u * S(w), u * C(w) + s * S(w)))
    O = lambda i, x, z: P[i] + F_[i][1] * x + F_[i][2] * z; m = len(q); idx = lambda a: int(round(a / dl)); lu = [(idx(a), idx(b), art) for a, b, art in tc.RODEL_LUECKEN]; frei = lambda i: any(a < i < b for a, b, _ in lu)
    boecke = [i for i in (idx(a) for a in BOECKE)] + [n - 2, n - 5]
    def wanne(i0, i1, stoff, kante, holz=True):
        v = [O(i, x, z) for i in range(i0, i1 + 1) for x, z in q]; N = i1 - i0; o = obj("ba", v, [(i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j) for i in range(N) for j in range(m - 1)], D(stoff), True); uv_fest(o, lambda w: (q[w % m][0] + 3, (i0 + w // m) * dl))
        if sum(p.normal.z for p in o.data.polygons) < 0: [p.flip() for p in o.data.polygons]
        r_ = o.copy(); r_.data = o.data.copy(); bpy.context.collection.objects.link(r_); [p.flip() for p in r_.data.polygons]; r_.data.transform(T(0, 0, -.05)); r_.data.materials.clear(); r_.data.materials.append(D("drillich"))
        ps = [o, r_] + [tube("ka", [O(i, s * 2.88, 1.10) for i in range(i0, i1 + 1)], .16, D(kante[s > 0]), 8) for s in (-1, 1)]
        if holz:
            for i in range(i0 + 1, i1, 4): ps.append(tube("re", [O(i, x * 1.04, z - .16) for x, z in q[1:-1]], .11, D("natur"), 7))
        return ps
    teile, a = [], 0
    for g0, g1, _ in lu: teile.append((a, g0)); a = g1
    teile.append((a, n - 1)); k = 0
    for a, b in teile:
        st = max(1, round((b - a) / 55))
        for j in range(st):
            i0, i1 = a + (b - a) * j // st, a + (b - a) * (j + 1) // st; ps = wanne(i0, i1, "himmel_streif", ("koralle_satin", "gold_satin"))
            for i, jj in ((a, j == 0), (b, j == st - 1)):
                if jj: ps.append(tube("en", [O(i, x, z + (.03 if i else -.13 + .16 * min(1, abs(x) / 2.6) ** 4)) for x, z in q], .15, D("gold_satin"), 9)); ps += sum([quaste(tuple(O(i, s * 2.88, 1.05)), .7, D("gold_satin"), .13) for s in (-1, 1)], [])
            for i in boecke:                                                                       # Holzboecke: unterwegs auf Wolken, unter der Schanze auf der Wiese
                if not (i0 <= i < i1 or i == i1 == n - 1): continue
                wiese = i > n - 8; l, r = O(i, -2.2, -.05), O(i, 2.2, -.05); u = 8.3 if wiese else P[i].z - 5.0; s_ = F_[i][1].copy(); s_.z = 0; s_.normalize(); au = .35 if wiese else .9
                fl, fr = Vector((l.x, l.y, u)) - s_ * au, Vector((r.x, r.y, u)) + s_ * au; an = lambda a_, b_, w_: tuple(a_.lerp(b_, (w_ - a_.z) / (b_.z - a_.z)))
                ps += [balken(tuple(l), tuple(fl), .30, lack("creme"), .04), balken(tuple(r), tuple(fr), .30, lack("creme"), .04)]
                if wiese: ps += [balken(an(l, fl, 9.95), an(r, fr, 9.95), .20, lack("rot"), .03)]
                else: ps += [balken(an(l, fl, u + 2.6), an(r, fr, u + 2.6), .22, lack("rot"), .03), balken(an(l, fl, u + .7), an(r, fr, u + 2.5), .18, lack("gelb"), .03), balken(an(r, fr, u + .7), an(l, fl, u + 2.5), .18, lack("gelb"), .03)]
            o = join(ps, "rodel%d" % k); bake_ao(o, dist=1.2, rays=10); wear(o); o.name = "rodel%d-col" % k; export("rodel%d" % k, [o]); bpy.data.objects.remove(o); k += 1
    print("RODELTEILE", k)
    for nr, (a, b, art) in enumerate(lu):
        ps = wanne(a, b, *(("rodel_nacht", ("rodel_nachtkante",) * 2) if art == "nacht" else ("rodel_tag", ("rodel_tagkante",) * 2)), False); o = join(ps, "x"); bake_ao(o, dist=1.2, rays=10); wear(o); o.name = "rodelstueck%d" % nr; export("rodelstueck%d" % nr, [o]); bpy.data.objects.remove(o)
        ps = []; nm = D("naht_nacht" if art == "nacht" else "naht_tag")
        for x, z in ((-2.88, 1.10), (0, .02), (2.88, 1.10)):
            for i in range(a, b): ps.append(tube("nh", [O(i, x, z).lerp(O(i + 1, x, z), f) for f in (.12, .68)], .075, nm, 6))
        o = join(ps, "y"); o.name = "rodelnaht%d" % nr; export("rodelnaht%d" % nr, [o]); bpy.data.objects.remove(o)
def rodelzeug():
    """Kissen zum Rodeln, Startpodest, Landekissen, Wolkenlift, Ringe"""
    for nr, (st, ko) in enumerate((("rot_karo", "gold_satin"), ("blau_punkt", "creme_satin"))):      # Nilos Kissen mit Griffstange am Lederriemen, Kunos Kissen ohne
        ps = kissen((0, 0, 0), 1.46, 1.62, .36, D(st), D(ko), 31 + nr, .8, 20, zipfel=.05) + sum([quaste((s * .70, t_ * .78, .20), .26, D(ko), .05) for s in (-1, 1) for t_ in (-1, 1)], [])
        if nr == 0:
            g = (0, GRIFF[0], GRIFF[1]); ps += [lathe("gr", [(0, -.21), (.030, -.21), (.036, -.19), (.024, -.15), (.024, .15), (.036, .19), (.030, .21), (0, .21)], lack("gelb"), 14)]; M(ps[-1], T(*g) @ Ry(PI / 2))
            for s in (-1, 1): ps.append(tube("ri", fein([(s * .165, g[1], g[2]), (s * .20, g[1] - .10, g[2] - .09), (s * .25, -.66, .30), (s * .27, -.745, .20)], [.02] * 4)[0], .019, D("leder"), 7))
        fertig("rodelkissen" if nr == 0 else "rodelkissen1", ps, False, (), .8, 14, 0.)
    from traum_ufer import schild, tt_glocke, brett                                                      # Startpodest: vorn (-y) geht es hinaus auf die Bahn, hinten drei Stufen
    ps = [brett((0, 1.45, .64), (6.6, 2.9, 1.24), D("himmel_streif"), .05), brett((0, 1.45, 1.235), (6.8, 3.1, .09), lack("natur"), .03)]
    for i, z in enumerate((.92, .61, .30)): ps += [brett((0, 3.18 + .46 * i, z / 2), (3.2, .48, z), lack("creme"), .03), brett((0, 3.18 + .46 * i, z + .02), (3.3, .54, .06), lack("natur"), .02)]
    for s in (-1, 1): ps += pfosten_((s * 3.12, .25, 1.27), 4.7, .17, lack("rot" if s < 0 else "blau"), D("gold_satin")) + pfosten_((s * 3.12, 2.75, 1.27), 1.35, .11, lack("creme"), D("gold_satin")) + [tube("gl", [(s * 3.12, .25 + 2.5 * k / 10, 2.3 - .22 * (1 - (k / 5 - 1) ** 2)) for k in range(11)], .055, D("koralle_satin"), 8)]
    ps += schild("Kissenrennen", 4.7, 1.0, (0, .25, 4.95), "blau", "creme", "Pacifico", .84) + schild("Kissenrennen", 4.7, 1.0, (0, .35, 4.95), "blau", "creme", "Pacifico", .84, PI) + [tube("st", [(s * 3.12, .25, 5.2), (s * 2.30, .25, 5.2)], .035, BR(), 8) for s in (-1, 1)] + tt_glocke((2.35, .9, 1.27))
    for k in range(13): x = -2.9 + 5.8 * k / 12; z = 4.05 - .45 * (1 - ((x) / 2.9) ** 2); ps.append(obj("wi", [(x - .17, .24, z), (x + .17, .24, z), (x, .22, z - .42), (x - .17, .27, z), (x + .17, .27, z), (x, .25, z - .42)], [(0, 2, 1), (3, 4, 5), (0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5)], D(("rosa_punkt", "gelb_karo", "mint_streif", "himmel_stern")[k % 4])))
    ps.append(tube("le", [(x, .255, 4.05 - .45 * (1 - (x / 2.9) ** 2)) for x in np.linspace(-3.05, 3.05, 24)], .022, D("creme_satin"), 6)); fertig("rodeltor", ps, True, (), 1.2, 12)
    ps = kissen((0, 0, 0), 7.6, 6.8, 1.75, D("mint_punkt"), D("gold_satin"), 41, 1.0, 30, zipfel=.07) + kissen((-4.2, .9, -.1), 2.9, 2.5, .95, D("rosa_streif"), D("creme_satin"), 42, 1.1, 16, T(0, 0, 0) @ Rz(.5) @ Ry(.28)) + kissen((4.1, -.8, -.1), 3.1, 2.6, .90, D("himmel_stern"), D("gold_satin"), 43, 1.1, 16, Rz(-.7) @ Ry(-.25)) + kissen((.9, 3.9, -.05), 2.7, 2.3, .85, D("gelb_karo"), D("rot_satin"), 44, 1.1, 16, Rz(.2) @ Rx(.22))
    for p in [ps[0]]:
        for v in p.data.vertices: r = math.hypot(v.co.x, v.co.y); v.co.z -= .42 * math.exp(-(r / 1.9) ** 2) * (1 if v.co.z > .9 else 0)
    ps += sum([quaste((s * 3.62, t_ * 3.24, .9), .55, D("gold_satin"), .10) for s in (-1, 1) for t_ in (-1, 1)], []); fertig("landekissen", ps, True, (), 1.2, 14)
    ps = [sphere("wk", (x, y_, z), r, mat("wolke_platte"), 18, 12) for x, y_, z, r in ((-.75, 0, .30, .48), (.75, .05, .30, .50), (0, -.35, .28, .52), (0, .45, .32, .50), (-.35, .1, .42, .50), (.40, 0, .42, .48))]; fertig("rodelwolke", ps, False, (), .6, 10, 0.)
    ps = [torus("ri", (0, 0, 0), 1.75, .13, D("gold_satin"), 44, 10), torus("r2", (0, 0, 0), 1.58, .045, D("leucht"), 44, 8)] + [M(stern(.24, .11, 0, .07, D("leucht")), Rz(a) @ T(0, 1.98, 0)) for a in np.arange(5) * math.tau / 5]; [M(p, Rx(PI / 2)) for p in ps]; fertig("traumring", ps, False, (), .6, 10, None)
def kampf():
    """Was im Kampf dazugehoert: Kissenrollen als Bettkante, die Welle in der Decke, Stehlampen, grosse Kissen, eine Daune"""
    for nr, (L_, m, r_) in enumerate(((8.0, "blau_karo", .78), (7.0, "rosa_streif", .78))):
        n = 40; k = 28; v = []
        for j in range(k + 1):
            u = j / k; e = min(u, 1 - u) * L_; f_ = min(1, (e / .5)) ** .45 if e < .5 else 1.; x = (u - .5) * L_
            for i in range(n): a = math.tau * i / n; r = r_ * (.18 + .82 * f_) * (1 + .035 * S(a * 9 + j) * (1 - f_) + .018 * S(x * 2.3) * S(a * 3)); v.append((x, C(a) * r, r_ * .94 + S(a) * r * (.94 if S(a) > 0 else .96)))
        o = obj("ro", v, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(k) for i in range(n)], D(m)); ps = [o]
        for s_ in (-1, 1): ps += [torus("rk", (s_ * (L_ / 2 - .36), 0, r_ * .95), r_ * .90, .055, D("gold_satin"), 34, 8, Euler((0, PI / 2, 0)))] + knopf((s_ * (L_ / 2 + .005), 0, r_ * .95), .20, D("rot"), (s_, 0, 0))
        fertig("bettrolle%d" % nr, ps, True, (), 1.2, 16, 0.)
    def welle(name, B_, H_, T__):
        """Huegel, der unter der Decke durchlaeuft: laeuft nach vorn (-y), hinten flacher"""
        def w(u, v):
            x = (u - .5) * B_; t = (v - .5) * 2; rand = min(1, min(u, 1 - u) * B_ / 1.3); q = (1 + C(PI * min(1, abs(t) ** (1.0 if t < 0 else .85)))) / 2; h = H_ * q * (.25 + .75 * S(PI / 2 * rand)) * (1 + .05 * S(x * 1.1)); return (x, t * T__ - .32 * q * H_ + .10 * S(x * .9), h + .05)
        o = tuch(w, int(B_ * 3), 22, D("nacht_grossstern"), .0 + .05); ps = [o] + [tube("sa", [w(u, v) for u in np.linspace(.004, .996, int(B_ * 2))], .10, D("creme_punkt"), 8) for v in (.02, .98)]; fertig(name, ps, False, (), 1.2, 12, None)
    welle("deckenwelle", 28.6, 1.15, 1.7); welle("deckenwelle_halb", 14.6, 2.7, 2.3)
    # Stehlampe mit Fransenschirm; Birne als eigenes Netz, damit sie ausgehen kann
    ps = [lathe("fu", [(0, 0), (.62, 0), (.66, .07), (.60, .16), (.34, .26), (.16, .34), (.11, .55), (.15, .66), (.09, .78), (.075, 1.9), (.13, 2.0), (.07, 2.12), (.06, 2.55), (0, 2.55)], lack("rot"), 30), torus("fr", (0, 0, .10), .645, .035, GM(), 34, 8), torus("sr", (0, 0, .66), .145, .03, GM(), 20, 7)]; n = 48
    def sch(u, v): a = u * math.tau; r = (.98 - .46 * v ** .85) * (1 + .022 * S(a * 16) * (1 - v * .5)); return (C(a) * r, S(a) * r, 2.18 + 1.0 * v)
    ps.append(tuch(sch, 64, 8, D("gelb_karo"), .03)); ps += [ring_([Vector(sch(i / 64, v)) for i in range(64)], .034, D("gold_satin"), 7) for v in (0, 1)]
    for i in range(32): a = math.tau * i / 32; q = Vector(sch(i / 32, 0)); ps.append(tube("fn", [q, q + Vector((C(a) * .03, S(a) * .03, -.10)), q + Vector((C(a) * .01, S(a) * .01, -.24 - .02 * (i % 2)))], [.020, .026, .012], D("gold_satin"), 6))
    ps += [tube("ar", [(C(a) * .06, S(a) * .06, 2.5), (C(a) * .50, S(a) * .50, 3.14)], .016, GM(), 6) for a in (0, math.tau / 3, math.tau * 2 / 3)] + [tube("zk", [(.20, -.10, 2.45), (.21, -.11, 2.05), (.20, -.11, 1.72)], .012, GM(), 6), sphere("zg", (.20, -.11, 1.68), .05, D("holzrot"), 12, 8)] + [lathe("fa", [(.10, 2.46), (.12, 2.50), (.10, 2.54), (.12, 2.58), (.10, 2.62), (0, 2.62)], GM(), 16)]
    bi = lathe("birne", [(.09, 2.60), (.11, 2.66), (.20, 2.78), (.24, 2.90), (.20, 3.02), (.10, 3.10), (0, 3.12)], D("leucht"), 20); fertig("wachlampe", ps, False, (bi,), .8, 20, 0.)
    for i, (c_, k_) in enumerate((("blau_stern", "gold_satin"), ("rosa_punkt", "creme"), ("mint_blume", "creme"))): fertig("bettkissen%d" % i, kissen((0, 0, -.5), 2.8, 2.4, 1.0, D(c_), D(k_), 30 + i, 1., 22), False, (), 1.2, 14, None)
    # Daune: gebogener Kiel, zwei Fahnen
    K = [Vector((.02 * S(t * 2), 0, 0)) + Vector((.34 * (t - .5), 0, .10 * (t - .5) ** 2)) for t in np.linspace(0, 1, 9)]; v = []; f_ = []
    for j, q in enumerate(K): t = j / 8; b_ = .075 * math.sqrt(max(0, S(PI * min(1, .12 + t * .88)))) * (1.15 - .5 * t); v += [(q.x - b_ * .5, -b_, q.z + b_ * .5), tuple(q), (q.x - b_ * .5, b_, q.z + b_ * .5)]
    for j in range(8): a = j * 3; f_ += [(a, a + 3, a + 4, a + 1), (a + 1, a + 4, a + 5, a + 2)]
    o = obj("fa", v, f_, D("weisslack")); mod(o, "SOLIDIFY", thickness=.006); ps = [o, tube("ki", [K[0] + Vector((-.06, 0, .01))] + K, .006, D("creme"), 5)]; fertig("daune", ps, False, (), .2, 10, None)
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
