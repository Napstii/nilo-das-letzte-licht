"""Tiere und Gegner vom Aquarialand.  blender -b --python aqua_tiere.py -- kugelfisch muraene seeigel krabbe laternenfisch qualle anemone schwarm wels hauklotz schrubb
Vorn = -y. Lose Teile heissen so, wie der Code sie bewegt (schwanz, kiefer, flosse_l …)"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zirkus_figuren import *
from aqua_stoff import *
from traum_teile import fein
from aqua_figuren import auge, schluessel, flosse, schere, verlauf, SW, WE
from aqua_kies import schneide
NEON = lambda n, c: mat("neon_" + n, c, 0, .2, 2.)
def leucht(o): ca = o.data.color_attributes.get("Color") or o.data.color_attributes.new("Color", "BYTE_COLOR", "POINT"); ca.data.foreach_set("color", [1.] * len(ca.data) * 4); return o
def teil_(name, ps, ort=(0, 0, 0), dist=.4, rays=14, neon=False):
    """loses Teil mit eigenem Drehpunkt; ps liegen schon relativ dazu"""
    o = join(ps, name) if len(ps) > 1 else ps[0]; apply(o); [leucht(o) if neon else (bake_ao(o, dist=dist, rays=rays), wear(o))]; o.name = name; o.location = ort; return o
def kugelpunkte(n): g = PI * (3 - math.sqrt(5)); return [Vector((C(g * i) * math.sqrt(1 - z * z), S(g * i) * math.sqrt(1 - z * z), z)) for i in range(n) for z in (1 - 2 * (i + .5) / n,)]
def kugelfisch():
    """Aufziehfisch: schlank und prall als zwei Netze, Augen rutschen mit. Nummer nur beim Billard"""
    for nr, (c1, c2) in enumerate((("gelb", "orange"), ("tuerkis", "blau"), ("rosa", "pink"), ("gras", "gruen"), ("lila", "blau"))):
        reset(); H = A_("weiss")
        def leib(r, bauch, name, st):
            o = sphere("ko", (0, 0, 0), r, Q_(c1), 44, 30); o.data.materials.append(H); o.data.materials.append(Q_(c2))
            for p_ in o.data.polygons:
                c = p_.center; n_ = Vector((c.x / r[0], c.y / r[1], c.z / r[2])); p_.material_index = 1 if n_.z < bauch else 0
            ps = [o]; q_r = random.Random(nr + 3)
            for i in range(30 if name == "prall" else 22):          # runde Tupfen, leicht erhaben
                v = Vector((q_r.gauss(0, 1), q_r.gauss(0, 1), abs(q_r.gauss(0, 1)) + .15)).normalized()
                if v.y < -.72 or v.z < .12: continue
                g = q_r.uniform(.10, .20) * (r[0] + r[1]) * .5; p = Vector((v.x * r[0], v.y * r[1], v.z * r[2])); nn = Vector((v.x / r[0], v.y / r[1], v.z / r[2])).normalized(); ps.append(M(sphere("tu", (0, 0, 0), (g, g * q_r.uniform(.7, 1), g * .16), Q_(c2), 16, 8), T(*(p - nn * g * .07)) @ nn.to_track_quat("Z", "Y").to_matrix().to_4x4()))
            for v in kugelpunkte(st):
                if v.y < -.80 or (abs(v.x) > .55 and v.y < -.45 and v.z > -.1 and v.z < .75): continue
                p = Vector((v.x * r[0], v.y * r[1], v.z * r[2])); h = .26 if name == "prall" else .07; M_ = T(*p) @ v.to_track_quat("Z", "Y").to_matrix().to_4x4(); ps.append(M(lathe("st", [(.050 if h > .1 else .03, -.02), (.034 if h > .1 else .02, h * .45), (.010, h * .95), (0, h)], Q_(c2) if v.z > bauch else A_("creme"), 8), M_))
            return teil_(name, ps, dist=.35)
        a = leib((.36, .58, .40), -.25, "schlank", 46); b = leib((.90, .92, .88), -.20, "prall", 92)
        mu = [M(torus("mu", (0, 0, 0), .085, .036, Q_("rot"), 22, 9), T(0, -.03, -.06) @ Rx(PI / 2)), M(lathe("mi", [(0, .012), (.07, 0), (0, .02)], SW(), 16), T(0, -.03, -.06) @ Rx(PI / 2))]
        f = type("F", (), {"P": [], "add": lambda s, o, w: (s.P.append(o), o)[1]})(); [auge(f, (s * .24, .10, .12), .145, iris="braun", lid=Q_(c1), zu=.20, blick=(-s * .01, 0), dr=.7) for s in (-1, 1)]; au = teil_("gesicht", f.P + mu, (0, -.56, 0), .2)
        sw = teil_("schwanz", [flosse([(0, -.06, .07), (0, .16, .16), (0, .36, .32), (0, .44, .24), (0, .38, .0), (0, .44, -.24), (0, .36, -.32), (0, .16, -.16), (0, -.06, -.07)], Q_(c2), .045), lathe("sg", [(0, -.11), (.05, -.11), (.05, .11), (0, .11)], ME(), 12)], (0, .58, 0), .2)
        fl = [teil_("flosse_" + n, [flosse([(0, -.06, .02), (s * .20, .02, .10), (s * .30, .14, .02), (s * .24, .16, -.10), (0, .06, -.06)], Q_(c2), .04)], (s * .33, -.10, -.05), .2) for s, n in ((1, "l"), (-1, "r"))]; sl = teil_("schluessel", schluessel((0, 0, 0), .95, d=(0, 0, 1)), (0, .05, .38), .2)
        zi = [M(lathe("nk", [(0, 0), (.19, 0), (.18, .03), (0, .035)], WE(), 26), T(s * 0, 0, 0)) for s in (1,)] + [M(schrift(str(nr + 1), .27, SW(), .012, 0, "Bungee"), T(0, -.0, .036) @ Rx(-PI / 2) @ Matrix())]; nu = teil_("nummer", zi, (0, .34, .78), .1); nu.rotation_euler = (-.42, 0, 0); export("kugelfisch%d" % nr, [a, b, au, sw, *fl, sl, nu])
def muraene():
    """Springteufel im Rohr: Kopf mit Kiefer auf einem Faltenschlauch, der sich streckt (hals: 1 m lang in -y)"""
    for nr, (c1, c2) in enumerate((("lila", "gelb"), ("gruen", "gelb"))):
        reset(); ko = sphere("ko", (0, -.30, .05), (.40, .74, .36), Q_(c1), 40, 26)
        for v in ko.data.vertices: c = v.co; c.z += .10 * S(max(0, -c.y) * 1.6); c.z = max(c.z, -.05 - .0) if c.y < -.25 else c.z
        ps = [ko] + [sphere("fl", (.40 * C(a) * .93, -.25 + y, .05 + .36 * S(a) * .95), r, Q_(c2), 14, 8) for a, y, r in ((.5, .2, (.05, .09, .07)), (.9, -.1, (.07, .07, .05)), (2.3, .1, (.06, .08, .06)), (2.7, -.15, (.05, .07, .06)), (1.5, .25, (.08, .08, .04)))]
        f = type("F", (), {"P": [], "add": lambda s, o, w: (s.P.append(o), o)[1]})(); [auge(f, (s * .22, -.62, .36), .135, iris="gras", lid=Q_(c1), zu=.36, blick=(-s * .012, -.01), dr=.8) for s in (-1, 1)]; ps += f.P + [tube("br", [(s * .08, -.72, .46), (s * .22, -.72, .56), (s * .36, -.62, .56)], [.02, .03, .012], Q_(c2), 8) for s in (-1, 1)]
        ps += [M(lathe("za", [(.045, 0), (.035, -.10), (.0, -.20)], A_("creme"), 10), T(x, y, -.02)) for x, y in ((-.24, -.72), (-.12, -.90), (.12, -.90), (.24, -.72), (-.30, -.50), (.30, -.50))] + [torus("kr", (0, .30, .05), .36, .07, Q_(c2), 32, 10, Euler((PI / 2, 0, 0)))] + [sphere("nl", (s * .09, -1.0, .15), (.028, .02, .024), SW(), 10, 7) for s in (-1, 1)]
        ps.append(flosse([(0, .30, .36), (0, .05, .62), (0, -.20, .56), (0, -.42, .42)], Q_(c2), .05)); k = teil_("kopf", ps, dist=.5)
        u = sphere("ki", (0, -.42, 0), (.34, .58, .17), Q_(c1), 32, 18); [setattr(v.co, "z", min(v.co.z, .03)) for v in u.data.vertices]; z = sphere("zu", (0, -.45, .04), (.17, .40, .05), Q_("rot"), 20, 10)
        ki = teil_("kiefer", [u, z] + [M(lathe("za", [(.04, 0), (.03, .08), (0, .16)], A_("creme"), 10), T(x, y, .02)) for x, y in ((-.22, -.66), (-.08, -.88), (.08, -.88), (.22, -.66), (.27, -.44), (-.27, -.44))], (0, .0, -.10), .4)
        pr = [(.28, 0)]; n = 10
        for i in range(n): pr += [(.34, (i + .25) / n), (.355, (i + .5) / n), (.34, (i + .75) / n), (.27, (i + 1) / n)]
        h = lathe("ha", pr, Q_(c1), 32); [p_ for p_ in ()]; h.data.materials.append(Q_(c2)); [setattr(p_, "material_index", 1) for p_ in h.data.polygons if int(p_.center.z * n) % 3 == 1]; M(h, Rx(-PI / 2)); hs = teil_("hals", [h], dist=.2); export("muraene%d" % nr, [k, ki, hs])
    reset(); fertig("muraenenrohr", [M(o, Rx(PI / 2)) for o in [lathe("ro", [(.62, -1.6), (.62, .0), (.78, .03), (.80, .20), (.74, .26), (.54, .26), (.50, .18), (.50, -1.6)], A_("grau"), 40), lathe("bo", [(0, -1.5), (.5, -1.5)], SW(), 24), torus("rr", (0, 0, -.35), .63, .04, A_("grau"), 36, 8), torus("rr", (0, 0, -.7), .63, .04, A_("grau"), 36, 8)] + [M(lathe("sc", [(0, 0), (.06, 0), (.06, .04), (0, .06)], A_("alu"), 6), T(C(a) * .66, S(a) * .66, .25)) for a in np.arange(8) * PI / 4]], True, (), .6, 14, None)
def seeigel():
    for nr, (c1, c2) in enumerate((("lila", "pink"), ("nacht", "koralle"), ("schwarz", "gelb"))):
        reset(); ps = [sphere("ko", (0, 0, 0), (.42, .42, .40), Q_(c1), 30, 20)]
        for i, v in enumerate(kugelpunkte(64)):
            if v.y < -.86 or nr == 2 and abs(v.z) > .74: continue
            h = .30 + .07 * S(i * 2.3); X = T(*(v * .40)) @ v.to_track_quat("Z", "Y").to_matrix().to_4x4(); ps += [M(lathe("st", [(.050, -.02), (.036, h * .5), (.024, h * .8)], Q_(c1), 7), X), M(lathe("sp", [(.024, h * .8), (.018, h), (0, h + .03)], Q_(c2), 7), X)]
        if nr == 2:                # Die Acht vom Billard: oben und unten ein weisses Feld mit Zahl
            from zirkus import schrift
            for s in (1, -1): X = Matrix() if s > 0 else Rx(PI); ps += [M(lathe("fe", [(0, .36), (.26, .36), (.26, .41), (.24, .425), (0, .425)], Q_("weiss"), 30), X), M(schrift("8", .95, Q_("schwarz"), .02, 0, "Bungee"), X @ T(0, 0, .43) @ Rx(-PI / 2))]
        f = type("F", (), {"P": [], "add": lambda s, o, w: (s.P.append(o), o)[1]})(); [auge(f, (s * .12, -.38, .06), .10, iris="orange", lid=Q_(c1), zu=.30, blick=(-s * .01, 0), dr=.7) for s in (-1, 1)]; ps += f.P + [tube("mu", [(-.07, -.425, -.12), (0, -.435, -.10), (.07, -.425, -.12)], .014, A_("rot"), 7)]; export("seeigel%d" % nr, [teil_("koerper", ps, dist=.3)])
    reset(); ps = [sphere("ku", (0, 0, -z), .050, A_("silber"), 12, 8) for z in np.arange(.05, 1., .125)] + [tube("dr", [(0, 0, 0), (0, 0, -1)], .014, A_("silber"), 6)]; export("perlkette", [teil_("kette", ps, dist=.1, rays=8)])
def krabbe():
    """Zwickkrabbe: Blech und Gummi, laeuft seitwaerts, schnappt nach oben"""
    f = Figur(); A = f.add; R_ = A_("rot"); O_ = A_("orange"); H = A_("creme")
    p = sphere("pa", (0, 0, .48), (.56, .42, .27), R_, 40, 26); [setattr(v.co, "z", .48 + (v.co.z - .48) * (.62 if v.co.z < .48 else 1)) for v in p.data.vertices]; A(p, "body"); A(sphere("ba", (0, -.02, .42), (.50, .385, .16), H, 32, 16), "body"); A(torus("rn", (0, 0, 0), .5, .030, O_, 44, 8), "body"); f.P[-1].data.transform(T(0, 0, .475) @ Matrix.Diagonal((1.12, .84, 1, 1))); [A(sphere("pu", (x, y, .48 + .27 * math.sqrt(max(0, 1 - (x / .56) ** 2 - (y / .42) ** 2)) - .005), (.07, .06, .025), O_, 14, 8), "body") for x, y in ((-.24, .02), (.24, .02), (0, .16), (-.13, .22), (.13, .22))]
    for s in (-1, 1): A(tube("st", [(s * .15, -.28, .62), (s * .18, -.31, .78), (s * .19, -.32, .88)], [.045, .036, .042], R_, 10), "head"); auge(f, (s * .19, -.33, .97), .125, "head", "gelb", R_, .32, (-s * .012, -.008), dr=.85); A(tube("br", [(s * .06, -.44, 1.04), (s * .19, -.45, 1.11), (s * .32, -.40, 1.14)], [.014, .022, .010], A_("nacht"), 7), "brow")
    A(tube("mu", [(-.13, -.395, .46), (-.05, -.42, .49), (.05, -.42, .49), (.13, -.395, .46)], .020, A_("nacht"), 8), "mouth"); [A(M(lathe("za", [(.022, 0), (0, -.05)], WE(), 6), T(x, -.42, .485)), "mouth") for x in (-.06, .06)]
    for s, n in ((1, ".L"), (-1, ".R")):
        P, q = fein([(s * .46, -.16, .48), (s * .70, -.22, .58), (s * .72, -.38, .66)], [.085, .070, .085], 4); A(tube("ar", P, q, R_, 12), "arm" + n); schere(f, (s * .72, -.46, .68), 1.75 if s < 0 else 1.45, "arm" + n, R_)
        for i, (y, a) in enumerate(((-.16, -.30), (0, 0), (.15, .30))): P, q = fein([(s * .44, y, .40), (s * .72, y + a * .5, .52), (s * .88, y + a * .9, .24), (s * .95, y + a * 1.0, .0)], [.055, .050, .038, .012], 4); A(tube("be", P, q, O_ if i % 2 else R_, 9), "b%d" % i + n)
    [A(o, "key") for o in schluessel((0, .36, .56), 1.1, d=(0, .9, .45))]
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, .35), (0, 0, .7), "root"), "head": ((0, -.28, .62), (0, -.3, .9), "body"), "brow": ((0, -.44, 1.06), (0, -.44, 1.16), "head"), "mouth": ((0, -.4, .48), (0, -.4, .56), "body"), "key": ((0, .36, .56), (0, .6, .68), "body")}
    for s, n in ((1, ".L"), (-1, ".R")): B_.update({"eye" + n: ((s * .19, -.43, .97), (s * .19, -.43, 1.07), "head"), "arm" + n: ((s * .46, -.16, .48), (s * .72, -.38, .66), "body"), "schere" + n: ((s * .70, -.52, .70), (s * .70, -.8, .74), "arm" + n)}); [B_.update({"b%d" % i + n: ((s * .44, y, .40), (s * .88, y, .24), "root")}) for i, y in enumerate((-.16, 0, .15))]
    def be(t, k, z=1, auf=0.):
        d = {}
        for s, n in ((1, ".L"), (-1, ".R")):
            for i in range(3): u = T_(t) * z + i * 2.1 + (PI if s < 0 else 0); d["b%d" % i + n] = {"r": (0, -s * (max(0, S(u)) * k + auf), k * .6 * C(u))}
        return d
    sc = lambda a, b=None: {"schere.L": {"r": (0, 0, a)}, "schere.R": {"r": (0, 0, -(a if b is None else b))}}; ke = lambda t, z=1: {"key": {"r": (0, 360 * t * z, 0)}}; bl = lambda t: {"eye.L": {"s": (1, 1, 1 - .92 * max(0, 1 - abs(t - .5) / .04))}, "eye.R": {"s": (1, 1, 1 - .92 * max(0, 1 - abs(t - .5) / .04))}}
    f.fertig("zwickkrabbe", B_, [("idle-loop", 1.8, lambda t: {**be(t, 0), **sc(8 + 8 * S(T_(t))), **ke(t), **bl(t), "body": {"l": (0, 0, .025 * S(T_(t)))}, "head": {"r": (0, 0, 8 * S(T_(t)))}}), ("walk-loop", .5, lambda t: {**be(t, 30), **sc(10 + 10 * S(T_(t))), **ke(t, 2), "body": {"l": (0, 0, .05 * abs(S(T_(t)))), "r": (0, 4 * S(T_(t)), 0)}}), ("chase-loop", .34, lambda t: {**be(t, 40), **sc(28 * abs(S(T_(t)))), **ke(t, 2), "body": {"l": (0, 0, .07 * abs(S(T_(t)))), "r": (0, 6 * S(T_(t)), 0)}, "arm.L": {"r": (-22, 0, 0)}, "arm.R": {"r": (-22, 0, 0)}, "brow": {"l": (0, 0, -.03)}}),
        ("alert", .5, lambda t: {**be(0, 0), **sc(34), "body": {"l": (0, 0, .16 * S(PI * t))}, "arm.L": {"r": (-48 * ease(t), 0, 0)}, "arm.R": {"r": (-48 * ease(t), 0, 0)}, "head": {"s": (1, 1, 1 + .35 * S(PI * t))}}), ("ducken", .5, lambda t: {**be(0, 0, 1, -14 * ease(t)), **sc(40 * ease(t)), "body": {"l": (0, 0, -.16 * ease(t)), "s": (1 + .06 * ease(t), 1, 1 - .10 * ease(t))}, "arm.L": {"r": (-66 * ease(t), 0, 12 * ease(t))}, "arm.R": {"r": (-66 * ease(t), 0, -12 * ease(t))}, "head": {"r": (-26 * ease(t), 0, 0)}}), ("schnapp-loop", .22, lambda t: {**be(t, 30, 1, 20), **sc(42 * (.5 + .5 * C(T_(t)))), "arm.L": {"r": (-84, 0, 10)}, "arm.R": {"r": (-84, 0, -10)}, "head": {"r": (-24, 0, 0)}, "mouth": {"s": (1.1, 1, 1.8)}}),
        ("dizzy-loop", 1.0, lambda t: {**be(t, 12), **sc(30), "body": {"r": (8 * S(T_(t)), 8 * C(T_(t)), 0)}, "head": {"r": (10 * C(T_(t)), 0, 16 * S(T_(t)))}, "arm.L": {"r": (20, 0, 0)}, "arm.R": {"r": (20, 0, 0)}, "eye.L": {"s": (1.1, 1, .45)}, "eye.R": {"s": (1.1, 1, .45)}}), ("squash", .36, lambda t: {**be(0, 0, 1, -30 * ease(t)), "body": {"l": (0, 0, -.28 * ease(t)), "s": (1.25, 1.25, 1 - .55 * ease(t))}, "head": {"s": (1, 1, 1 - .6 * ease(t))}, "arm.L": {"r": (28 * ease(t), 0, 30 * ease(t))}, "arm.R": {"r": (28 * ease(t), 0, -30 * ease(t))}}), ("jubel-loop", .6, lambda t: {**be(t, 24), **sc(38 * abs(S(T_(t) * 2))), "root": {"l": (0, 0, .28 * abs(S(PI * t)))}, "arm.L": {"r": (-74 + 10 * S(T_(t)), 0, 0)}, "arm.R": {"r": (-74 - 10 * S(T_(t)), 0, 0)}, "mouth": {"s": (1.2, 1, 2)}}), ("paddel-loop", .8, lambda t: {**be(t, 26, 1, -10), **sc(16 + 12 * S(T_(t))), "body": {"r": (4 * S(T_(t)), 0, 0)}, "arm.L": {"r": (-18 * S(T_(t)), 0, 20)}, "arm.R": {"r": (18 * S(T_(t)), 0, -20)}}), ("wurf", .5, lambda t: {**be(t, 20), **sc(10), "arm.L": {"r": (-80 * S(PI * t), 0, 0)}, "arm.R": {"r": (-80 * S(PI * t), 0, 0)}, "body": {"r": (-14 * S(PI * t), 0, 0)}})])
    reset(); ps = [tube("sr", [(C(a + t) * .86, S(a + t) * .70, 0) for t in np.linspace(0, PI / 4, 7)], .17, Q_("weiss" if i % 2 else "gelb"), 14, False) for i, a in enumerate(np.arange(8) * PI / 4)]; fertig("krabbenring", ps, False, (), .4, 10, None)
def laternenfisch():
    reset(); c = Q_("nacht"); ko = sphere("ko", (0, .05, 0), (.58, .80, .62), c, 44, 30); displace(ko, .05, 2.2, 4)
    for v in ko.data.vertices: q = v.co; q.z = max(q.z, -.05 + .10 * abs(q.x)) if q.y < -.30 else q.z
    f = type("F", (), {"P": [], "add": lambda s, o, w: (s.P.append(o), o)[1]})(); [auge(f, (s * .33, -.44, .32), .125, iris="gelb", lid=c, zu=.34, blick=(-s * .012, 0), dr=.8) for s in (-1, 1)]
    ps = [ko] + f.P + [tube("br", [(s * .18, -.60, .40), (s * .34, -.58, .48), (s * .50, -.44, .46)], [.02, .032, .012], Q_("lila"), 8) for s in (-1, 1)] + [M(lathe("za", [(.045, .02), (.030, -.12), (0, -.24)], A_("creme"), 9), T(.50 * S(a), -.28 - .44 * C(a), -.02) @ Ry(.0)) for a in np.linspace(-1.15, 1.15, 9)] + [flosse([(0, -.05, .56), (0, .25, .92), (0, .55, .78), (0, .60, .34)], Q_("lila"), .05)] + [sphere("fl", (s * .50, .25 + d, .18 - d), (.05, .09, .09), Q_("lila"), 12, 8) for s in (-1, 1) for d in (-.12, .14)]
    k = teil_("koerper", ps, dist=.5); u = sphere("ki", (0, -.36, 0), (.56, .56, .30), c, 36, 20); [setattr(v.co, "z", min(v.co.z, .04)) for v in u.data.vertices]; ki = teil_("kiefer", [u, sphere("zu", (0, -.30, .05), (.34, .38, .05), Q_("pink"), 20, 8)] + [M(lathe("za", [(.045, -.02), (.030, .14), (0, .27)], A_("creme"), 9), T(.49 * S(a), -.36 - .48 * C(a), .02)) for a in np.linspace(-1.05, 1.05, 8)], (0, .05, -.14), .4)
    sw = teil_("schwanz", [flosse([(0, -.1, .12), (0, .2, .22), (0, .46, .44), (0, .50, .0), (0, .46, -.44), (0, .2, -.22), (0, -.1, -.12)], Q_("lila"), .05), lathe("sg", [(0, -.14), (.055, -.14), (.055, .14), (0, .14)], ME(), 12)], (0, .84, 0), .2); fl = [teil_("flosse_" + n, [flosse([(0, -.10, .04), (s * .28, 0, .10), (s * .40, .18, .0), (s * .30, .22, -.12), (0, .10, -.08)], Q_("lila"), .05)], (s * .54, .05, -.10), .2) for s, n in ((1, "l"), (-1, "r"))]
    P, q = fein([(0, 0, 0), (0, -.10, .42), (0, -.42, .66), (0, -.82, .58), (0, -.96, .40)], [.035, .026, .020, .016, .014], 6); an = teil_("angel", [tube("an", P, q, ME(), 8), lathe("fa", [(.045, .10), (.055, .04), (.05, 0), (0, 0)], ME(), 14, (0, -.96, .30))], (0, -.28, .56), .2); bi = teil_("neon_lampe", [lathe("bi", [(0, -.15), (.09, -.12), (.13, -.02), (.11, .08), (.05, .13), (0, .13)], NEON("birne", (1, .78, .4)), 20)], (0, -1.24, .84), neon=True); sl = teil_("schluessel", schluessel((0, 0, 0), 1.1, d=(1, 0, 0)), (.56, .22, .05), .2)
    export("laternenfisch", [k, ki, sw, *fl, an, bi, sl])
def qualle():
    """Lampenqualle: Glocke aus Weichplastik, Gluehbirne drin, Gummifransen"""
    for nr, c in enumerate(("rosa", "blau")):
        reset(); N = 56; pr = [(.78 * S(a), .78 * C(a)) for a in np.linspace(0, PI / 2, 16)] + [(.72 * S(a), .70 * C(a)) for a in np.linspace(PI / 2, 0, 14)]; g = lathe("gl", pr, mat("a_qualle" if nr == 0 else "a_qualle_blau", (.9, .5, .7), 0, .2), N)
        for v in g.data.vertices: a = math.atan2(v.co.y, v.co.x); r = math.hypot(v.co.x, v.co.y); v.co.z += .06 * C(a * 8) * max(0, 1 - v.co.z / .35) * (r > .5)
        gl = teil_("glocke", [g, torus("ra", (0, 0, .02), .76, .035, Q_(c if nr == 0 else "himmel"), 48, 8)], dist=.3); bi = teil_("neon_birne", [lathe("bi", [(0, .05), (.10, .07), (.19, .18), (.20, .30), (.12, .44), (.08, .52), (0, .52)], NEON("qualle%d" % nr, (1, .55, .8) if nr == 0 else (.45, .8, 1)), 22)], neon=True); fa = [lathe("fa", [(0, .50), (.10, .50), (.105, .54), (.10, .58), (.105, .62), (.06, .70), (0, .70)], ME(), 18)]
        te = []
        for i in range(10): a = i * math.tau / 10; L = 1.5 + .5 * S(i * 2.4); P, q = fein([(C(a) * .70, S(a) * .70, .02), (C(a) * .66 + .05 * S(i), S(a) * .66, -L * .35), (C(a) * .58, S(a) * .58 + .08 * C(i * 2), -L * .7), (C(a + .2) * .62, S(a + .2) * .62, -L)], [.045, .036, .026, .010], 5); te.append(tube("te", P, q, Q_(c if nr == 0 else "himmel"), 7))
        for i in range(4): a = i * PI / 2 + .4; P, q = fein([(C(a) * .15, S(a) * .15, .10), (C(a) * .20, S(a) * .20, -.35), (C(a + .8) * .16, S(a + .8) * .16, -.8), (C(a + 1.4) * .22, S(a + 1.4) * .22, -1.15)], [.08, .10, .07, .02], 5); te.append(tube("tb", P, q, Q_("creme"), 8))
        export("qualle%d" % nr, [gl, bi, teil_("fassung", fa, dist=.1), teil_("tentakel", te, dist=.3, rays=10)])
def anemone():
    for nr, (c1, c2, c3) in enumerate((("lila", "pink", "rosa"), ("gruen", "mint", "creme"), ("orange", "koralle", "gelb"))):
        reset(); r = random.Random(nr); fu = lathe("fu", [(0, 0), (1.15, 0), (1.10, .12), (.82, .30), (.74, .62), (.90, .82), (.95, .92), (.80, .98), (0, .94)], Q_(c1), 40); displace(fu, .05, 2., nr); ps = []
        for k in range(3):
            n = (12, 18, 24)[k]
            for i in range(n):
                a = math.tau * i / n + k * .17; d = (.28, .55, .82)[k]; h = (1.15, 1.0, .80)[k] * r.uniform(.85, 1.15); w = (.15, .45, .85)[k]; P, q = fein([(C(a) * d, S(a) * d, 0), (C(a) * (d + w * .25), S(a) * (d + w * .25), h * .5), (C(a + .12) * (d + w * .7), S(a + .12) * (d + w * .7), h * .9), (C(a + .2) * (d + w), S(a + .2) * (d + w), h)], [.085, .070, .055, .050], 4); ps.append(tube("te", P, q, Q_(c2), 9)); ps.append(sphere("ku", P[-1], .078, Q_(c3), 12, 8))
        mu = sphere("mu", (0, 0, .02), (.30, .30, .08), Q_(c3), 20, 8); export("anemone%d" % nr, [teil_("fuss", [fu], dist=.6), teil_("arme", ps + [mu], (0, 0, .92), .4, 10)])
def schwarm():
    """kleine Blechfische fuer Schwaerme: wenige Flaechen, trotzdem rund"""
    for nr, (c1, c2, st) in enumerate((("orange", "weiss", 1), ("gelb", "blau", 2), ("himmel", "gelb", 0), ("pink", "gelb", 0))):
        reset(); n, m = 12, 12; v = []
        for j in range(n + 1): t = j / n; r = (S(PI * min(1, t * 1.03) ** .75) ** .9) * (.15 if nr != 1 else .20) + .006; v += [(C(a) * r * .5, -.30 + .60 * t, S(a) * r) for a in np.linspace(0, math.tau, m + 1)[:-1]]
        o = obj("ko", v, [tuple(range(m))[::-1], tuple(range(n * m, (n + 1) * m))] + [(j * m + i, j * m + (i + 1) % m, (j + 1) * m + (i + 1) % m, (j + 1) * m + i) for j in range(n) for i in range(m)], A_(c1)); o.data.materials.append(A_(c2))
        for p_ in o.data.polygons: y = p_.center.y; p_.material_index = 1 if (st == 1 and (abs(y + .13) < .035 or abs(y - .10) < .035)) or (st == 2 and abs(p_.center.z - .02) < .05) or (st == 0 and p_.center.z < -.03) else 0
        ps = [o] + [flosse([(0, .24, .02), (0, .40, .13), (0, .43, .10), (0, .37, 0), (0, .43, -.10), (0, .40, -.13), (0, .24, -.02)], A_(c1 if st == 1 else c2), .014), flosse([(0, -.10, .12), (0, .02, .22), (0, .14, .17), (0, .16, .08)], A_(c1 if st == 1 else c2), .012)] + [sphere("au", (s * .055, -.20, .03), (.02, .034, .034), A_("weiss"), 10, 7) for s in (-1, 1)] + [sphere("pu", (s * .070, -.205, .03), (.010, .018, .018), SW(), 8, 5) for s in (-1, 1)]
        export("schwarmfisch%d" % nr, [teil_("fisch", ps, dist=.15, rays=8)])
def wels():
    """Der alte Wels: 11 m lang, mit Flicken und Bartfaeden. Griff am Ruecken, da haelt Nilo sich fest"""
    f = Figur(); A = f.add; G = Q_("braun"); H = A_("creme"); n, m = 54, 30; L0, L1 = -4.6, 6.2; v = []
    br = lambda y: np.interp(y, (-4.6, -4.2, -3.2, -2.0, 0, 2.5, 4.6, 6.2), (.25, 1.15, 1.55, 1.50, 1.15, .72, .36, .16)); ho = lambda y: np.interp(y, (-4.6, -4.2, -3.2, -2.0, 0, 2.5, 4.6, 6.2), (.16, .55, .90, 1.12, 1.02, .78, .48, .30))
    for j in range(n + 1): y = L0 + (L1 - L0) * (j / n) ** 1.0; v += [(C(a) * br(y), y, S(a) * ho(y) * (.72 if S(a) < 0 else 1)) for a in np.linspace(0, math.tau, m + 1)[:-1]]
    o = obj("ko", v, [tuple(range(m))[::-1], tuple(range(n * m, (n + 1) * m))] + [(j * m + i, j * m + (i + 1) % m, (j + 1) * m + (i + 1) % m, (j + 1) * m + i) for j in range(n) for i in range(m)], G); o.data.materials.append(H); [setattr(p_, "material_index", 1) for p_ in o.data.polygons if p_.center.z < -.35 * ho(p_.center.y) + .05]
    KN = [("b%d" % i, y) for i, y in enumerate((-1.2, .6, 2.2, 3.8, 5.2))]
    def w(c):
        y = c.y; ys = [-2.4] + [k[1] for k in KN]; ns = ["body"] + [k[0] for k in KN]
        if y <= ys[0]: return {"body": 1.}
        for i in range(len(ys) - 1):
            if y <= ys[i + 1]: q = (y - ys[i]) / (ys[i + 1] - ys[i]); q = q * q * (3 - 2 * q); return {ns[i]: 1 - q, ns[i + 1]: q}
        return {ns[-1]: 1.}
    A(o, w); A(tube("mu", [(x, L0 + .55 - .62 * math.sqrt(max(0, 1 - (x / 1.3) ** 2)) + .05, -.12 - .10 * abs(x)) for x in np.linspace(-1.12, 1.12, 15)], .055, Q_("rosa"), 9), "mouth")
    for s in (-1, 1):
        auge(f, (s * .92, -3.72, .66), .30, "head", "orange", G, .50, (-s * .02, -.05), dr=.8); A(tube("ba", *fein([(s * .95, -4.35, .02), (s * 1.7, -5.0, .30), (s * 2.5, -4.9, .0), (s * 3.1, -4.2, -.5)], [.10, .075, .05, .015], 6), G, 9), "bart.L" if s > 0 else "bart.R"); A(tube("bk", *fein([(s * .4, -4.35, -.38), (s * .55, -4.7, -.9), (s * .5, -4.5, -1.3)], [.06, .045, .01], 5), G, 8), "head")
        A(tube("br", [(s * .55, -4.02, 1.02), (s * .95, -3.95, 1.12), (s * 1.32, -3.70, .98)], [.05, .08, .03], Q_("grau"), 9), "brow"); fl = flosse([(0, -.5, 0), (s * .9, -.2, -.12), (s * 1.35, .55, -.30), (s * .9, .75, -.25), (0, .4, 0)], G, .14); M(fl, T(s * 1.35, -2.2, -.35)); A(fl, "flosse.L" if s > 0 else "flosse.R")
    A(flosse([(0, -1.9, 1.0), (0, -1.3, 1.95), (0, -.6, 1.75), (0, -.2, .95)], G, .16), "body"); sw = flosse([(0, 5.4, .30), (0, 6.5, 1.15), (0, 7.3, 1.25), (0, 7.1, .2), (0, 7.2, -.9), (0, 6.4, -.75), (0, 5.4, -.26)], G, .14); A(sw, "b4")
    fl = netzgitter(8, 8, lambda u, t: ((u - .5) * 1.0, 1.0 + t * 1.0, ho(1.0 + t) * math.sqrt(max(0, 1 - ((u - .5) * 1.0 / br(1.0 + t)) ** 2)) + .012), Q_("tuerkis")); mod(fl, "SOLIDIFY", thickness=.03); A(fl, w); [A(tube("na", [(x, y, ho(y) * math.sqrt(1 - (x / br(y)) ** 2) + .05) for x, y in ((a - .06, b - .05), (a + .06, b + .05))], .014, A_("weiss"), 5), w) for a, b in [(-.5, 1.1 + i * .2) for i in range(5)] + [(.5, 1.1 + i * .2) for i in range(5)]]
    A(tube("gr", [(-.34, -2.95, 1.02), (-.30, -2.95, 1.34), (.30, -2.95, 1.34), (.34, -2.95, 1.02)], .055, A_("rot"), 12), "body"); [A(lathe("gp", [(0, 0), (.16, 0), (.15, .05), (0, .06)], A_("rot"), 18, (s * .34, -2.95, 1.0)), "body") for s in (-1, 1)]; A(torus("gu", (0, 0, 0), 1, .05, A_("rot"), 44, 8), "body"); f.P[-1].data.transform(T(0, -2.95, .0) @ Matrix.Diagonal((1.56, 1, 1.0, 1)) @ Rx(PI / 2)); [setattr(q.co, "z", q.co.z * (.74 if q.co.z < 0 else 1.0)) for q in f.P[-1].data.vertices]
    B_ = {"root": ((0, 0, 0), (0, 0, .5), None), "body": ((0, -1.8, 0), (0, -2.8, 0), "root"), "head": ((0, -3.2, .2), (0, -4.2, .2), "body"), "mouth": ((0, -4.2, -.1), (0, -4.6, -.1), "head"), "brow": ((0, -3.9, 1.), (0, -3.9, 1.3), "head")}
    for s, n in ((1, ".L"), (-1, ".R")): B_.update({"eye" + n: ((s * .92, -3.95, .66), (s * .92, -3.95, .9), "head"), "bart" + n: ((s * .95, -4.3, .02), (s * 2., -4.8, .1), "head"), "flosse" + n: ((s * 1.35, -2.2, -.35), (s * 2.4, -2., -.5), "body")})
    pa = "root"
    for i, (k, y) in enumerate(KN): B_[k] = ((0, -2.2 if i == 0 else KN[i - 1][1], 0), (0, y, 0), pa); pa = k
    def sc(t, a, z=1, auf=0.): return {**{k: {"r": (auf, 0, a * (.5 + .35 * i) * S(T_(t) * z - i * .9))} for i, (k, _) in enumerate(KN)}, "body": {"r": (0, 0, -a * .35 * S(T_(t) * z))}, "bart.L": {"r": (0, 0, 10 * S(T_(t) * z + 1))}, "bart.R": {"r": (0, 0, 10 * S(T_(t) * z + 2))}, "flosse.L": {"r": (0, 14 * S(T_(t) * z), 0)}, "flosse.R": {"r": (0, -14 * S(T_(t) * z), 0)}}
    zu = {"eye.L": {"s": (1, 1, .12)}, "eye.R": {"s": (1, 1, .12)}}
    f.fertig("wels", B_, [("schwimm-loop", 1.4, lambda t: sc(t, 11)), ("schnell-loop", .7, lambda t: {**sc(t, 17), "brow": {"l": (0, 0, -.06)}}), ("schlaf-loop", 3.6, lambda t: {**sc(t, 1.5), **zu, "body": {"s": (1 + .015 * S(T_(t)), 1, 1 + .03 * S(T_(t)))}, "mouth": {"s": (1, 1, 1 + .4 * max(0, S(T_(t))))}}), ("wach", 1.0, lambda t: {**sc(t, 6), "eye.L": {"s": (1, 1, .12 + .95 * ease(min(1, t * 2)))}, "eye.R": {"s": (1, 1, .12 + .95 * ease(min(1, t * 2)))}, "head": {"r": (-14 * S(PI * t), 0, 0)}}), ("buckel-loop", .5, lambda t: {**sc(t, 20, 1, 9 * C(T_(t))), "body": {"r": (12 * S(T_(t)), 0, 0)}, "brow": {"l": (0, 0, -.08)}})])
def hauklotz():
    """Hauklotz, der Hummer: Panzer aus Plastik mit Nieten, Scheren wie Hauloetze, hinten ein weicher Gummischwanz"""
    f = Figur(); A = f.add; P_ = A_("blau"); D_ = A_("nacht"); R_ = A_("rot"); W_ = Q_("koralle"); MS = ME()
    k = sphere("ko", (0, -.2, 1.35), (1.02, 1.35, .80), P_, 48, 32); [setattr(v.co, "z", max(v.co.z, .85)) for v in k.data.vertices]; A(k, "body"); A(sphere("bu", (0, -.1, 1.0), (.90, 1.2, .36), A_("creme"), 32, 16), "body"); [A(M(torus("rf", (0, 0, 0), 1., .055, D_, 48, 8), T(0, y, 1.35) @ Matrix.Diagonal((1.03 * q, 1, .81 * q, 1)) @ Rx(PI / 2)), "body") for y, q in ((-.75, .92), (-.05, 1.0), (.62, .80))]
    for y, q in ((-.75, .92), (-.05, 1.0), (.62, .80)): [A(sphere("ni", (1.04 * q * C(a), y, 1.35 + .84 * q * S(a)), .055, MS, 12, 8), "body") for a in np.linspace(.25, PI - .25, 7)]
    A(tube("do", *fein([(0, -1.0, 1.95), (0, -1.7, 1.95), (0, -2.1, 2.15)], [.16, .10, .01], 5), D_, 12), "head"); kf = sphere("kf", (0, -1.25, 1.45), (.72, .52, .50), P_, 36, 24); A(kf, "head")
    for s in (-1, 1): A(tube("st", [(s * .36, -1.45, 1.78), (s * .44, -1.56, 2.05)], [.11, .09], P_, 12), "head"); auge(f, (s * .45, -1.60, 2.22), .24, "head", "rot", P_, .36, (-s * .02, -.02), dr=.85); A(tube("br", [(s * .18, -1.84, 2.26), (s * .46, -1.86, 2.44), (s * .74, -1.74, 2.52)], [.04, .06, .02], D_, 8), "brow"); A(tube("an", *fein([(s * .25, -1.65, 1.62), (s * .9, -2.6, 2.6), (s * 1.8, -2.2, 3.5), (s * 2.5, -.9, 3.3)], [.06, .045, .03, .008], 7), R_, 8), "fuehler")
    A(tube("mu", [(-.34, -1.70, 1.22), (-.12, -1.78, 1.30), (.12, -1.78, 1.30), (.34, -1.70, 1.22)], .045, R_, 9), "mouth"); [A(tube("bt", [(s * .2, -1.72, 1.28), (s * .45, -1.9, 1.05), (s * .40, -1.95, .85)], [.06, .045, .01], D_, 8), "mouth") for s in (-1, 1)]
    zs = ((.95, 1.28, .62, .56), (1.45, 1.18, .56, .50), (1.92, 1.06, .50, .44), (2.34, .94, .43, .38))          # Gummischwanz: vier weiche Glieder, hier tut es weh
    for i, (y, z, rx, rz) in enumerate(zs): A(sphere("sg", (0, y, z), (rx, .36, rz), W_, 32, 20), "s%d" % i); A(M(torus("sr", (0, 0, 0), 1, .05, Q_("rosa"), 36, 7), T(0, y + .02, z) @ Matrix.Diagonal((rx * 1.0, 1, rz * 1.0, 1)) @ Rx(PI / 2)), "s%d" % i)
    [A(M(flosse([(-.10, 0, 0), (.10, 0, 0), (.26, .42, 0), (.18, .80, 0), (-.18, .80, 0), (-.26, .42, 0)], W_, .09), T(0, 2.55, .88) @ Rz(a)), "s3") for a in (-.9, -.45, 0, .45, .9)]
    [A(M(tube("pf", [(-.13, 0, 0), (.13, 0, 0)], .045, A_("creme"), 9), T(0, 1.68, 1.70) @ Rz(a) @ Rx(-.1)), "s1") for a in (.78, -.78)]                    # Pflasterkreuz
    for s, n in ((1, ".L"), (-1, ".R")):
        A(tube("ar", *fein([(s * .85, -.85, 1.25), (s * 1.50, -1.15, 1.45), (s * 1.75, -1.75, 1.45)], [.22, .19, .24], 5), P_, 16), "arm" + n); c = Vector((s * 1.80, -2.25, 1.45)); b = rb((c.x, c.y, c.z - .50), (.95, 1.15, 1.0), R_, .20); A(b, "arm" + n); [A(rb((c.x, c.y + d, c.z - .53), (1.0, .10, 1.06), D_, .03), "arm" + n) for d in (-.30, .34)]; [A(sphere("ni", (c.x + a * .36, c.y + d, c.z + .53), .05, MS, 10, 7), "arm" + n) for a in (-1, 1) for d in (-.30, .34)]
        A(tube("sf", *fein([c + Vector((s * .24, -.50, .0)), c + Vector((s * .34, -1.0, .0)), c + Vector((s * .05, -1.45, .05))], [.34, .26, .05], 6), R_, 16), "arm" + n); A(tube("sb", *fein([c + Vector((-s * .22, -.50, .0)), c + Vector((-s * .34, -.95, .0)), c + Vector((-s * .08, -1.35, .05))], [.24, .19, .04], 6), R_, 14), "schere" + n); [A(sphere("za", c + Vector((s * (.10 - .02 * i), -.75 - .2 * i, .12)), .07, A_("creme"), 9, 6), "arm" + n) for i in range(3)]
        for i, (y, a) in enumerate(((-.55, -.5), (.0, 0), (.5, .5))): A(tube("be", *fein([(s * .8, y, 1.05), (s * 1.45, y + a * .5, 1.35), (s * 1.85, y + a, .7), (s * 2.0, y + a * 1.2, .0)], [.13, .12, .09, .03], 5), D_ if i % 2 else P_, 11), "b%d" % i + n)
    B_ = {"root": ((0, 0, 0), (0, 0, .4), None), "body": ((0, 0, .9), (0, 0, 1.6), "root"), "head": ((0, -.95, 1.45), (0, -1.6, 1.5), "body"), "mouth": ((0, -1.7, 1.25), (0, -1.7, 1.4), "head"), "brow": ((0, -1.84, 2.3), (0, -1.84, 2.5), "head"), "fuehler": ((0, -1.6, 1.62), (0, -2.0, 2.2), "head")}; pa = "body"
    for i, (y, z, _, _) in enumerate(zs): B_["s%d" % i] = ((0, y - .28, z + .05), (0, y + .2, z), pa); pa = "s%d" % i
    for s, n in ((1, ".L"), (-1, ".R")): B_.update({"eye" + n: ((s * .45, -1.80, 2.22), (s * .45, -1.80, 2.42), "head"), "arm" + n: ((s * .85, -.85, 1.25), (s * 1.75, -1.75, 1.45), "body"), "schere" + n: ((s * 1.60, -2.70, 1.45), (s * 1.55, -3.3, 1.5), "arm" + n)}); [B_.update({"b%d" % i + n: ((s * .8, y, 1.05), (s * 1.85, y, .7), "root")}) for i, y in enumerate((-.55, 0., .5))]
    def be(t, k, z=1):
        d = {}
        for s, n in ((1, ".L"), (-1, ".R")):
            for i in range(3): u = T_(t) * z + i * 2.1 + (PI if s < 0 else 0); d["b%d" % i + n] = {"r": (0, -s * max(0, S(u)) * k, k * .8 * C(u))}
        return d
    sw = lambda t, a, z=1, b=0.: {"s%d" % i: {"r": (b + a * S(T_(t) * z - i * .7), 0, 0)} for i in range(4)}; sc = lambda a, b=None: {"schere.L": {"r": (0, 0, a)}, "schere.R": {"r": (0, 0, -(a if b is None else b))}}; fu = lambda t, z=1: {"fuehler": {"r": (5 * S(T_(t) * z), 0, 6 * C(T_(t) * z))}}
    def hau(s):
        n, o = (".L", ".R") if s > 0 else (".R", ".L")
        return lambda t: {**be(0, 0), **fu(t), **sw(0, 0, 1, 3), **keys(t, [(0, {"arm" + n: {"r": (-0, 0, 0)}}), (.42, {"arm" + n: {"r": (-74, 0, s * 8)}, "body": {"r": (-7, 0, -s * 8), "l": (0, 0, .15)}, "schere" + n: {"r": (0, 0, s * 20)}}), (.52, {"arm" + n: {"r": (-78, 0, s * 8)}, "body": {"r": (-8, 0, -s * 9), "l": (0, 0, .18)}, "schere" + n: {"r": (0, 0, s * 20)}}), (.66, {"arm" + n: {"r": (36, 0, -s * 4)}, "body": {"r": (14, 0, s * 8), "l": (0, 0, -.18)}}), (.8, {"arm" + n: {"r": (33, 0, -s * 4)}, "body": {"r": (12, 0, s * 8), "l": (0, 0, -.15)}}), (1, {"arm" + n: {"r": (34, 0, -s * 4)}, "body": {"r": (12, 0, s * 8), "l": (0, 0, -.15)}})])}
    def fest(s): n = ".L" if s > 0 else ".R"; return lambda t: {**be(t, 14, 2), **fu(t, 2), **sw(t, 8, 2), "arm" + n: {"r": (34 + 3 * S(T_(t) * 2), 0, -s * 4)}, "body": {"r": (12 - 5 * abs(S(T_(t))), 0, s * 8 + 4 * S(T_(t) * 2)), "l": (0, .05 * abs(S(T_(t))), -.15)}, "head": {"r": (-10, 0, 10 * S(T_(t)))}, "brow": {"l": (0, 0, .05)}}
    f.fertig("hauklotz", B_, [("idle-loop", 2.0, lambda t: {**be(t, 0), **fu(t), **sw(t, 6), **sc(6 + 8 * S(T_(t))), "body": {"l": (0, 0, .06 * S(T_(t)))}, "arm.L": {"r": (-4 * S(T_(t)), 0, 0)}, "arm.R": {"r": (-4 * S(T_(t) + 1), 0, 0)}}), ("walk-loop", .7, lambda t: {**be(t, 24), **fu(t), **sw(t, 8), **sc(10), "body": {"l": (0, 0, .08 * abs(S(T_(t)))), "r": (0, 3 * S(T_(t)), 0)}, "arm.L": {"r": (-8 * S(T_(t)), 0, 0)}, "arm.R": {"r": (8 * S(T_(t)), 0, 0)}}),
        ("droh", 1.0, lambda t: {**be(0, 0), **fu(t, 2), **sw(t, 4, 1, -6), **sc(30 * abs(S(T_(t) * 1.5))), "body": {"r": (-12 * S(PI * t), 0, 0), "l": (0, 0, .25 * S(PI * t))}, "arm.L": {"r": (-60 * S(PI * t), 0, 10)}, "arm.R": {"r": (-60 * S(PI * t), 0, -10)}, "mouth": {"s": (1.1, 1, 1.8)}}), ("hau_l", 1.1, hau(1)), ("hau_r", 1.1, hau(-1)), ("fest_l-loop", .8, fest(1)), ("fest_r-loop", .8, fest(-1)),
        ("rueck-loop", .5, lambda t: {**be(0, 0), **fu(t, 2), **{"s%d" % i: {"r": (-34 * (.5 + .5 * S(T_(t))), 0, 0)} for i in range(4)}, "arm.L": {"r": (6, 0, -24)}, "arm.R": {"r": (6, 0, 24)}, "body": {"r": (6, 0, 0), "l": (0, 0, .35)}, **{"b%d" % i + n: {"r": (0, (18 if n == ".L" else -18), 0)} for i in range(3) for n in (".L", ".R")}}), ("dreh-loop", .55, lambda t: {**be(t, 20), **sw(t, 3), **sc(24), "arm.L": {"r": (-0, 0, 34)}, "arm.R": {"r": (-0, 0, -34)}, "root": {"r": (0, 0, 360 * t)}, "body": {"l": (0, 0, .2)}}),
        ("treffer", .7, lambda t: {**be(0, 0), **sw(t, 20, 2), **sc(30), "body": {"r": (18 * S(PI * t), 0, 10 * S(T_(t) * 2)), "l": (0, 0, .4 * S(PI * t))}, "arm.L": {"r": (-40 * S(PI * t), 0, 20)}, "arm.R": {"r": (-40 * S(PI * t), 0, -20)}, "eye.L": {"s": (1.15, 1, .3)}, "eye.R": {"s": (1.15, 1, .3)}, "mouth": {"s": (1, 1, 2.2)}}), ("matt-loop", 1.8, lambda t: {**be(0, 0), **fu(t), **sw(t, 3, 1, 8), "body": {"l": (0, 0, -.30 + .03 * S(T_(t))), "r": (6, 0, 0)}, "arm.L": {"r": (26, 0, 8)}, "arm.R": {"r": (26, 0, -8)}, "head": {"r": (14, 0, 6 * S(T_(t)))}, "eye.L": {"s": (1, 1, .5)}, "eye.R": {"s": (1, 1, .5)}, "brow": {"l": (0, 0, .07)}})])
def schrubb():
    """Schrubb, der Magnetputzer: Innenteil mit Schwamm zur Scheibe (+y = Scheibe), Gesicht nach innen, oben der Griff"""
    reset(); R_ = A_("rot"); S_ = A_("nacht"); ko = rb((0, 0, 0), (3.2, 1.05, 2.1), R_, .30); ps = [ko, rb((0, .0, .22), (3.28, .30, 1.66), S_, .10), rb((0, .62, .10), (3.0, .34, 1.9), A_("schwamm_gruen"), .10)]; [M(o, T(0, 0, 0)) for o in ps]
    ps += [tube("gf", *fein([(-.95, 0, 2.0), (-.90, -.02, 2.55), (.90, -.02, 2.55), (.95, 0, 2.0)], [.17] * 4, 6), S_, 14)] + [torus("gr", (x, -.02, 2.55), .185, .03, R_, 20, 7, Euler((0, PI / 2, 0))) for x in (-.5, -.25, 0, .25, .5)] + [lathe("sc", [(0, 0), (.10, 0), (.10, .03), (0, .05)], A_("alu"), 16, (0, 0, 0))]; M(ps[-1], T(-1.32, -.53, 1.78) @ Rx(PI / 2)); ps += [M(lathe("sc", [(0, 0), (.10, 0), (.10, .03), (0, .05)], A_("alu"), 16), T(x, -.53, z) @ Rx(PI / 2)) for x, z in ((1.32, 1.78), (-1.32, .32), (1.32, .32))]
    for s in (-1, 1): ps.append(M(tube("hu", [(.34 * C(a), 0, .34 * S(a)) for a in np.linspace(PI * 1.0, PI * 2.0, 12)], .12, A_("silber"), 12), T(s * 1.05, -.60, .62) @ Matrix())); ps += [M(lathe("po", [(0, 0), (.125, 0), (.125, .16), (0, .17)], WE(), 16), T(s * 1.05 + d, -.60, .62)) for d in (-.34, .34)]      # Hufeisenmagnete als Backen
    f = type("F", (), {"P": [], "add": lambda s, o, w: (s.P.append(o), o)[1]})(); [auge(f, (s * .46, -.50, 1.34), .34, iris="gelb", lid=S_, zu=.34, blick=(-s * .03, 0), dr=.6) for s in (-1, 1)]; a = teil_("koerper", ps, dist=.8); b = teil_("augen", f.P, dist=.3)
    br = teil_("brauen", [tube("br", [(s * .12, -.84, 1.60), (s * .48, -.86, 1.80), (s * .86, -.76, 1.90)], [.06, .09, .04], S_, 9) for s in (-1, 1)], dist=.2); mu = teil_("mund", [rb((0, 0, -.16), (.95, .10, .32), S_, .08), rb((0, -.05, .02), (.80, .05, .11), A_("weiss"), .02), rb((0, -.05, -.13), (.80, .05, .11), A_("weiss"), .02)], (0, -.52, .66), .2); sh = teil_("schaum", [sphere("sc", (C(i * 2.4) * 1.5, .62 + .1 * S(i), 1.05 + S(i * 2.4) * .95), .16 + .07 * S(i * 1.7), A_("weiss"), 14, 9) for i in range(34)], dist=.2); export("schrubb", [a, b, br, mu, sh])
    reset(); ps = [lathe("na", [(0, .30), (.30, .32), (.75, .16), (1.15, .02), (1.18, .06), (.80, .26), (.34, .48), (.26, .62), (.30, .78), (.16, .86), (0, .87)], Q_("tuerkis"), 44), torus("nr", (0, 0, .70), .27, .06, Q_("weiss"), 24, 9)]; fertig("saugnapf", ps, False, (), .6, 14, None)
if __name__ == "__main__": haupt(globals())
