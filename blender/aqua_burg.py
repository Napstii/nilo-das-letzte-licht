"""Plastikschloss fuers Aquarium: Mauern, Tuerme, Flutkammern, Glockenwand, Zahnradschacht. Masse x/y/z in Metern, y = -z im Spiel"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
from traum_teile import fein
BU = lambda: A_("burg")
B2 = lambda: A_("burg2")
B3 = lambda: A_("burg3")
def schneide(o, *ks):
    """Loecher hinein, die Schnittflaechen behalten den Stoff des Schneidkoerpers"""
    for k in ks:
        md = o.modifiers.new("b", "BOOLEAN"); md.object = k; md.operation = "DIFFERENCE"; md.solver = "EXACT"
        if hasattr(md, "material_mode"): md.material_mode = "TRANSFER"
        apply(o); bpy.data.objects.remove(k)
    return o
def zyl(c, r, l, d="y", segs=40, m=None): o = lathe("zy", [(0, -l / 2), (r, -l / 2), (r, l / 2), (0, l / 2)], m or BU(), segs); return M(o, T(*c) @ {"y": Rx(PI / 2), "x": Ry(PI / 2), "z": Matrix()}[d])
def spiel(x0, x1, z0, z1, u0, u1, m, b=.05, segs=2):
    """Quader in Spielrichtungen: x, z (Sueden = +), Hoehe u"""
    return box("qu", ((x0 + x1) / 2, -(z0 + z1) / 2, (u0 + u1) / 2), (x1 - x0, z1 - z0, u1 - u0), m, b, segs)
def bogen(b, h, d, m, n=14):
    """Torform als Koerper, unten bei z 0, Dicke d entlang y"""
    r = b / 2; U = [(-r, 0), (r, 0)] + [(r * C(a), h - r + r * S(a)) for a in np.linspace(0, PI, n)]; k = len(U)
    return obj("bg", [(x, y, z) for y in (-d / 2, d / 2) for x, z in U], [tuple(range(k)), tuple(range(k, 2 * k))[::-1]] + [(i, i + k, (i + 1) % k + k, (i + 1) % k) for i in range(k)], m, False)
def bogensteine(b, h, d, m, stark=.55, n=9, pf=True):
    """Keilsteine um einen Torbogen und Steine an den Seiten, stehen etwas vor"""
    r = b / 2; ps = []
    for i in range(n):
        a0, a1 = PI * i / n + .018, PI * (i + 1) / n - .018; s = stark * (1.28 if i == n // 2 else 1.); V = [(q * C(a), y, h - r + q * S(a)) for y in (-d / 2, d / 2) for q, a in ((r, a0), (r + s, a0), (r + s, a1), (r, a1))]
        o = obj("ks", V, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], m, False); mod(o, "BEVEL", width=.045, segments=2); ps.append(o)
    if pf:
        k = max(1, round((h - r) / .8)); q = (h - r) / k
        for s in (-1, 1): ps += [box("ps", (s * (r + stark * (.5 if i % 2 else .62)), 0, q * (i + .5)), (stark * (1. if i % 2 else 1.24), d, q - .05), m, .045, 2) for i in range(k)]
    return ps
def fenster(b, h, tief, licht=True):
    """Bogenfenster mit Steinrahmen und Sprossen, schaut nach -y, Rueckseite bei y = tief"""
    ps = [M(bogen(b, h, .08, D("leucht") if licht else A_("glas_tuerkis")), T(0, tief, 0))] + bogensteine(b, h, .30, B2(), .24, 7) + [box("fb", (0, -.10, -.10), (b + .75, .55, .20), B2(), .04)]
    return ps + [box("sp", (0, tief - .08, h / 2 - .05), (.07, .07, h - .06), A_("messing"), .015, 1)] + [box("sp", (0, tief - .08, z), (b - .05, .06, .07), A_("messing"), .015, 1) for z in np.arange(.55, h - b * .35, .62)]
def schlitz(h=1.5):
    """Schiessscharte: dunkler Spalt im hellen Rahmen"""
    return [box("sc", (0, -.02, h / 2), (.26, .10, h), A_("schwarz"), .02, 1)] + [box("sr", (s * .25, -.06, h / 2), (.22, .20, h + .36), B2(), .04) for s in (-1, 1)] + [box("sr", (0, -.06, z), (.72, .22, .22), B2(), .04) for z in (-.09, h + .09)]
def stell(ps, w, r=0., z=0., x=0., y=0.): X = T(x, y, z) @ Rz(w) @ T(0, -r, 0); [M(p, X) for p in ps]; return ps
def zinnen(l, z, d, b=1.25, luecke=.95, h=1.1, stark=.52):
    """Zinnenreihen auf beiden Seiten einer Mauer der Laenge l entlang x"""
    n = max(1, round((l + luecke) / (b + luecke))); q = l / n; ps = []
    for i in range(n):
        x = (i + .5) * q
        for s in (-1, 1): ps += [box("zi", (x, s * (d / 2 - stark / 2 + .12), z + h / 2), (q * .58, stark, h), BU(), .05), box("zk", (x, s * (d / 2 - stark / 2 + .12), z + h + .07), (q * .58 + .14, stark + .14, .16), B2(), .05)]
    return ps
def mauer(a, b, h=6.5, d=2.4, scharten=True, unten=-1.6):
    """Mauer von a nach b (Blenderorte), oben Wehrgang mit Zinnen"""
    a, b = Vector((*a, 0)), Vector((*b, 0)); v = b - a; l = v.length; X = Matrix.Translation(a) @ Rz(math.atan2(v.y, v.x))
    prof = [(-d / 2 - .55, unten), (-d / 2 - .50, .55), (-d / 2, 1.15), (-d / 2, h), (d / 2, h), (d / 2, 1.15), (d / 2 + .50, .55), (d / 2 + .55, unten)]; n = 8
    k = obj("ma", [(x, y, z) for x in (0, l) for y, z in prof], [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)], BU(), False); ps = [k, box("gs", (l / 2, 0, h + .02), (l, d + .46, .34), B2(), .07)] + zinnen(l, h + .18, d + .3)
    if scharten:
        for x in np.arange(3.0, l - 1.6, 4.6):
            for s in (0, PI): q = schlitz(); [M(o, T(x, 0, 2.5) @ Rz(s) @ T(0, -d / 2, 0)) for o in q]; ps += q
    [M(p, X) for p in ps]; return ps
def zinnenkranz(r, z, n, b=.55, h=1.1):
    ps = []
    for i in range(n): a = math.tau * i / n; w = math.tau * r / n * .56; X = Rz(a) @ T(0, -r, z); ps += [M(box("zi", (0, 0, h / 2), (w, b, h), BU(), .05), X), M(box("zk", (0, 0, h + .07), (w + .14, b + .14, .16), B2(), .05), X)]
    return ps
def dach(r, z, h, m="tuerkis", rand=.5, fahne="rot", flagge=2.2):
    """Kegeldach aus Schindelreihen, goldene Kugel und Wimpel"""
    R = r + rand; L = math.hypot(R, h); n = max(4, round(L / .95)); V, F_, MI = [], [], []; w = math.atan2(h, R); ps = [lathe("dk", [(0, z - .25), (R - .15, z - .25), (R + .02, z - .16), (R - .06, z - .02), (.02, z + h - .12), (0, z + h - .12)], A_("blau"), 64)]; r_ = random.Random(3)
    for i in range(n):
        t = i / n; q = R * (1 - t); k = max(7, round(math.tau * q / .92)); sb = math.tau * q / k * .52; lg = L / n * 1.28
        for j in range(k):
            a = math.tau * (j + .5 * (i % 2)) / k; e = min(1., (1 - t) * 3) ; U = [(-sb, lg), (-sb * 1.0, .30 * lg), (-sb * .74, .09 * lg), (0, 0), (sb * .74, .09 * lg), (sb, .30 * lg), (sb, lg)]; b0 = len(V); hh = .10 + r_.uniform(0, .035)
            for o_ in (.015, 1.):
                for x, y in U: s = t * L + y - .10; q2 = max(0., R * (1 - s / L)); up = z + h * s / L; f = (hh * (1 - y / lg * .75)) * o_ + .02; x2 = x * min(1., q2 / max(q, .01) + .10); V.append((C(a) * (q2 + f * S(w)) - S(a) * x2, S(a) * (q2 + f * S(w)) + C(a) * x2, up + f * C(w)))
            F_ += [tuple(b0 + 7 + i_ for i_ in range(7)), tuple(b0 + i_ for i_ in range(7))[::-1]] + [(b0 + i_, b0 + (i_ + 1) % 7, b0 + 7 + (i_ + 1) % 7, b0 + 7 + i_) for i_ in range(7)]; MI += [0 if r_.random() > .14 else 1] * 9
    o = obj("sd", V, F_, A_(m), False); o.data.materials.append(A_({"tuerkis": "blau", "koralle": "orange", "blau": "tuerkis"}.get(m, "blau"))); [setattr(p, "material_index", MI[i]) for i, p in enumerate(o.data.polygons)]; ps.append(o)
    ps += [lathe("sp", [(.0, z + h - .30), (.34, z + h - .30), (.30, z + h + .05), (.14, z + h + .15), (.10, z + h + .30), (.24, z + h + .46), (.24, z + h + .62), (.08, z + h + .78), (.05, z + h + .8), (.05, z + h + .8 + flagge), (0, z + h + .85 + flagge)], ME(), 24), sphere("ku", (0, 0, z + h + .9 + flagge), .11, ME(), 16, 10)]
    if fahne: P = netzgitter(14, 5, lambda u, v: (.05 + u * flagge * .95, .10 * S(u * 7) * u, z + h + .8 + flagge * (.98 - .30 * (1 - v) * (1 - u * .96) - u * .15 - v * 0. - (1 - u) * .18 * (1 - v))), A_(fahne)); mod(P, "SOLIDIFY", thickness=.035, offset=0); ps.append(P)
    return ps
def rundturm(r, h, dachh=0., m="tuerkis", unten=-1.8, fen=(), fahne="rot", n=0):
    """Voller Eckturm: Fuss, Baender, Zinnenkranz oder Kegeldach"""
    ps = [lathe("rt", [(0, unten), (r + .75, unten), (r + .68, .5), (r + .05, 1.35), (r, 1.4), (r, h - 1.4), (r + .10, h - 1.3), (r + .55, h - .45), (r + .55, h), (0, h)], BU(), 56)] + [torus("bd", (0, 0, z), r + .02, .14, B2(), 56, 8) for z in (1.55, h * .55)] + [torus("bd", (0, 0, h - .02), r + .52, .15, B2(), 56, 8)]
    kn = n or round(math.tau * r / 1.15); ps += [M(lathe("ks", [(0, 0), (.16, .05), (.22, .35), (.22, .62), (0, .66)], B2(), 10), Rz(math.tau * i / kn) @ T(0, -r - .22, h - 1.32)) for i in range(kn)]
    ps += dach(r + .5, h + .12, dachh, m, .30, fahne) if dachh else zinnenkranz(r + .26, h + .1, max(6, round(math.tau * r / 2.1)))
    for a, z in fen: ps += stell(fenster(.95, 1.9, -.02), a, r + .06, z)
    return ps
def stueck(ps, name, dist=.6, boden=None): o = join(ps, name) if len(ps) > 1 else ps[0]; o.name = name; apply(o); bake_ao(o, (), 14, dist, ground=boden); wear(o); return o
def burghof():
    """Hof fuer Hauklotz. Ursprung im Spiel (-62, 7, -12); Mauern rundum, Tor im Sueden. Glockenwand, Zahnradturm und grosser Turm schliessen die Luecken"""
    o = lambda x, z: (x + 62., -(z + 12.)); P = []
    def tl(name, ps): fertig(name, ps, True, (), 1.8, 14, None)
    ps = mauer(o(-75.5, 13.2), o(-64.8, 14)) + mauer(o(-55.2, 14), o(-45.6, 14)); tl("burg_sued", ps)
    reset(); ps = mauer(o(-41, 8.2), o(-42.3, -17.8)) + stell(rundturm(2.9, 9.6, 6.4, "koralle", fen=((-2.2, 5.6), (.9, 5.6))), 0., 0., 0., *o(-42.5, -20)) ; tl("burg_ost", ps)
    reset(); ps = mauer(o(-45.2, -20.4), o(-66.6, -23.4)); tl("burg_nord", ps)
    reset(); ps = mauer(o(-79.6, -22.0), o(-82, 5.8)); tl("burg_west", ps)
    # Torhaus: zwei runde Tuerme, Bogen mit Fallgitter, Wappen
    reset(); ps = []
    for s in (-1, 1): ps += stell(rundturm(2.15, 10.2, 5.2, "tuerkis", fen=((0., 6.2),), fahne="gelb"), 0., 0., 0., s * 4.9, 0.)
    k = box("tk", (0, 0, 3.6), (6.4, 3.0, 10.4), BU(), 0); k = schneide(k, M(bogen(4.6, 5.2, 4., B3()), T(0, 0, -.02))); ps += [k, box("tg", (0, 0, 8.86), (6.6, 3.5, .34), B2(), .07)] + [M(q, T(-3.1, 0, 0)) for q in zinnen(6.2, 9.0, 3.2)]
    for s in (-1, 1): q = bogensteine(4.6, 5.2, .5, B2(), .62, 11); [M(w_, T(0, s * 1.5, 0)) for w_ in q]; ps += q
    ps += [box("gi", (x, 0, 4.05), (.16, .16, 2.3), ME(), .03, 1) for x in np.arange(-1.9, 1.95, .633)] + [M(lathe("gs", [(0, 0), (.10, .26), (0, .27)], ME(), 8), T(x, 0, 2.66)) for x in np.arange(-1.9, 1.95, .633)] + [box("gq", (0, 0, z), (4.5, .13, .15), ME(), .03, 1) for z in (3.1, 3.75, 4.4)]
    U = [(0, 1.5), (.95, 1.25), (.95, .1), (.62, -.62), (0, -1.15), (-.62, -.62), (-.95, .1), (-.95, 1.25)]; sh = obj("wp", [(x, y, z) for y in (-.14, .0) for x, z in U], [tuple(range(8)), tuple(range(8, 16))[::-1]] + [(i, i + 8, (i + 1) % 8 + 8, (i + 1) % 8) for i in range(8)], A_("blau"), False); mod(sh, "BEVEL", width=.03, segments=2); W = [sh, ring_([(x * 1.0, -.15, z * 1.0) for x, z in U], .06, ME(), 6)]
    fi = sphere("fk", (-.05, -.18, .22), (.50, .10, .30), A_("gelb"), 24, 14); W += [fi, obj("fs", [(.38, -.18, .22), (.74, -.18, .54), (.66, -.18, .22), (.74, -.18, -.10)], [(0, 1, 2, 3)], A_("gelb"), False), sphere("fa", (-.30, -.27, .30), .055, A_("schwarz"), 12, 8)]; mod(W[3], "SOLIDIFY", thickness=.10, offset=0)
    [M(q, T(0, -1.62, 7.1) @ Matrix.Scale(.92, 4)) for q in W]; ps += W + [q_((0, 0, -.42), (4.9, 4.4, .46), B2(), .08)]; fertig("torhaus", ps, True, (), 1.8, 14, None)
def hauptturm():
    """Grosser Turm, innen hohl und trocken. Aussen r 13, innen 11.2; Tuer zum Hof (-y gedreht beim Hinstellen). Balkone bei 3.6, 17 und 26"""
    R, r, H = 13., 11.2, 30.
    o = lathe("wt", [(0, -2.6), (R + 1.0, -2.6), (R + .9, .7), (R, 1.9), (R, H - 2.4), (R + .12, H - 2.2), (R + .9, H - .7), (R + .9, H), (0, H)], BU(), 96); o = schneide(o, lathe("hw", [(0, 0), (r, 0), (r, H - .4), (0, H - .4)], B3(), 96)); sl = o.data.materials; sl.append(B2()); n2 = len(sl) - 1
    for f in o.data.polygons:
        c = f.center
        if math.hypot(c.x, c.y) < r and abs(c.z) < .01: f.material_index = n2
    o = schneide(o, M(bogen(3.0, 2.8, 5., B3()), T(0, -12, 0))); ps = [o]; q = bogensteine(3., 2.8, .5, B2(), .55, 9); [M(w, T(0, -R - .12, 0)) for w in q]; ps += q; q = bogensteine(3., 2.8, .4, B2(), .5, 9); [M(w, T(0, -r + .10, 0)) for w in q]; ps += q
    ps += [torus("bd", (0, 0, z), R + .02, .2, B2(), 96, 8) for z in (2.0, 11.5, 21.)] + [torus("bd", (0, 0, H), R + .86, .22, B2(), 96, 8)] + [torus("bi", (0, 0, z), r + .05, .17, B2(), 96, 7) for z in (8.2, 15.4, 22.8)]
    n = 44; ps += [M(lathe("ks", [(0, 0), (.24, .08), (.34, .6), (.34, 1.1), (0, 1.15)], B2(), 10), Rz(math.tau * i / n) @ T(0, -R - .38, H - 2.0)) for i in range(n)]
    for i, (a, z) in enumerate(((.9, 5.5), (2.3, 9.), (-1., 8.), (-2.2, 13.5), (.35, 14.5), (1.7, 17.), (-1.6, 19.), (3.0, 21.5), (.1, 23.6), (-.6, 16.), (1.1, 24.), (-2.6, 24.))): ps += stell(fenster(1.5, 3.0, -.02), a, R + .06, z)
    ps += dach(R + .9, H + .1, 13., "tuerkis", .35, "rot", 3.2)
    for a, z1, z2, c in ((2.55, 13.5, 22.5, "koralle"), (-.95, 17.5, 27.5, "koralle"), (.85, 15.5, 25.0, "koralle")):      # angehaengte Ecktuermchen
        g = [lathe("et", [(0, z1 - 4.2), (.5, z1 - 4.0), (.75, z1 - 3.3), (1.25, z1 - 2.4), (1.45, z1 - 1.6), (2.05, z1 - .7), (2.15, z1), (2.15, z2), (0, z2)], BU(), 40), sphere("ek", (0, 0, z1 - 4.3), .42, ME(), 20, 12)] + [torus("eb", (0, 0, z), q, .13, B2(), 40, 8) for z, q in ((z1, 2.17), (z1 - 1.6, 1.46), (z2 - 1.2, 2.17), (z2, 2.25))] + dach(2.3, z2 + .1, 4.6, c, .30, "gelb", 1.6)
        for w_ in (-.7, .7): g += stell(fenster(.9, 1.9, -.02), w_, 2.20, (z1 + z2) / 2 - .4)
        ps += stell(g, a, R + .55, 0.)
    for a, z in ((1.2, H + 2.6), (-1.5, H + 2.6), (3.0, H + 2.6)):        # Dachgauben
        g = [box("ga", (0, 0, .9), (2.2, 3.4, 2.6), BU(), .05)] + [M(w, T(0, -1.74, .2)) for w in fenster(1.1, 1.7, -.02)]; d_ = obj("gd", [(-1.5, -2.1, 2.1), (1.5, -2.1, 2.1), (0, -2.1, 3.5), (-1.5, 2.2, 2.1), (1.5, 2.2, 2.1), (0, 2.2, 3.5)], [(0, 1, 2), (5, 4, 3), (0, 2, 5, 3), (1, 4, 5, 2), (0, 3, 4, 1)], A_("blau"), False); mod(d_, "BEVEL", width=.06, segments=2); g.append(d_); ps += stell(g, a, 10.3, z)
    fertig("hauptturm", ps, True, (), 2.6, 14, None)
    # Einbauten: Balkone auf Kragsteinen, Bodenmosaik, Wandteppiche
    reset(); ps = []
    for a0, z, br, ti in ((.35, 3.6, 1.05, 2.5), (3.35, 17., 1.15, 2.7), (.9, 26., 1.0, 2.6)):
        k = 22; U = [(q, t) for t in np.linspace(-br / 2, br / 2, k) for q in (r - ti, r + .1)]; V = [(S(a0 + t) * q, -C(a0 + t) * q, z - d_) for d_ in (.0, .46) for q, t in U]; n_ = 2 * k; F_ = []
        for i in range(k - 1): a, b, c, d = 2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2; F_ += [(a, b, c, d), (d + n_, c + n_, b + n_, a + n_), (a, d, d + n_, a + n_), (b, b + n_, c + n_, c)]
        F_ += [(0, n_, n_ + 1, 1), (n_ - 2, n_ - 1, 2 * n_ - 1, 2 * n_ - 2)]; o = obj("ba", V, F_, B2(), False); mod(o, "BEVEL", width=.07, segments=2, limit_method="ANGLE"); ps.append(o)
        ps.append(tube("kt", [(S(a0 + t) * (r - ti + .03), -C(a0 + t) * (r - ti + .03), z - .12) for t in np.linspace(-br / 2, br / 2, 24)], .11, A_("gelb"), 8))
        for t in np.linspace(-br / 2 + .12, br / 2 - .12, 4): K = obj("kr", [(x, y, h_) for x in (-.24, .24) for y, h_ in ((0, 0), (-ti * .78, 0), (-ti * .70, -.42), (-.30, -1.5), (0, -1.9))], [(0, 1, 2, 3, 4), (9, 8, 7, 6, 5)] + [(i, i + 5, (i + 1) % 5 + 5, (i + 1) % 5) for i in range(5)], BU(), False); aussen(K); mod(K, "BEVEL", width=.05, segments=2); M(K, Rz(a0 + t) @ T(0, -r, z - .44) @ Rz(PI)); ps.append(K)
    for i, (q, w, c) in enumerate(((1.2, 1.2, "gelb"), (3.2, .8, "koralle"), (5.4, .8, "creme"), (7.6, .8, "tuerkis"), (9.8, .9, "koralle"))): ps.append(lathe("mo", [(q - w / 2 if i else 0, .0), (q - w / 2 if i else 0, .05), (q + w / 2, .05), (q + w / 2, .0)], A_(c), 72))
    for i, a in enumerate((1.35, 2.35, 4.35, 5.35)):                          # lange Wimpel
        c = ("koralle", "tuerkis", "gelb", "lila" if False else "blau")[i]; P = netzgitter(7, 30, lambda u, v: ((u - .5) * 2.4, -.13 - .07 * (.8 + S(v * 9 + u * 2)) * v + ((u - .5) * 2.4) ** 2 / 22.4, 13.2 - v * 7.4 + (abs(u - .5) * 1.8 - .9) * (1 if v > .999 else 0)), A_(c)); mod(P, "SOLIDIFY", thickness=.05, offset=0); g = [P, tube("st", [(-1.45, -.19, 13.25), (1.45, -.19, 13.25)], .09, ME(), 10)] + [sphere("sk", (s * 1.5, -.19, 13.25), .15, ME(), 12, 8) for s in (-1, 1)]; [M(x, Rz(a) @ T(0, -r + .12, 0)) for x in g]; ps += g
    ps += [box("bk", (0, 0, 29.32), (.5, 22.2, .5), D("holzdunkel"), .05), box("bk", (0, 0, 29.30), (22.2, .5, .46), D("holzdunkel"), .05)]
    fertig("turm_innen", ps, True, (), 2.2, 14, 0.)
def flutbau():
    """Flutkammern. Ursprung (-43, 7, -38) im Spiel. K1 und K2 vorn (Sueden), der hohe Doppelschacht hinten"""
    V_, I = BU(), B3(); ps = []
    a = spiel(-14.2, 13.2, -5.6, 5.2, -6.5, 12.4, V_, 0); a = schneide(a, spiel(-13, -4, -5, 4, 0, 11, I, 0), spiel(-3.4, 12, -5, 4, 0, 11, I, 0), spiel(-10, -7.4, 3.8, 6, 0, 2.2, I, 0), spiel(-4.2, -3.2, -2, 1, 8.6, 10.8, I, 0), spiel(9.8, 11.8, -6.2, -4.8, 8.6, 10.8, I, 0))
    b = spiel(-7.2, 13.2, -14.9, -5.6, -6.5, 21.4, V_, 0); b = schneide(b, spiel(4, 12, -14, -6.2, 0, 20, I, 0), spiel(-6, 3.4, -14, -6.2, 0, 20, I, 0), spiel(9.8, 11.8, -6.4, -5.4, 8.6, 10.8, I, 0), spiel(3.2, 4.2, -11.6, -8.6, 15.4, 18.2, I, 0), zyl((-6.7, 10, 16.44), 1.02, 2.4, "x", 40, I)); ps += [a, b]
    # Simse innen, Trennwaende, Kanten in Gelb
    def sims(x0, x1, z0, z1, u, kante):
        q = [spiel(x0, x1, z0, z1, u - .5, u, B2(), .06)]; e = {"o": ((x1, z0), (x1, z1)), "w": ((x0, z0), (x0, z1)), "s": ((x0, z1), (x1, z1)), "n": ((x0, z0), (x1, z0))}
        return q + [tube("ke", [(e[k][0][0], -e[k][0][1], u - .10), (e[k][1][0], -e[k][1][1], u - .10)], .10, A_("gelb"), 8) for k in kante]
    ps += sims(-6.4, -3.9, -5, 4, 8.6, "w") + sims(-3.5, -1.2, -5, 4, 8.6, "o") + sims(9.6, 12.1, -5, 4, 8.6, "w") + sims(8.8, 12.1, -8.6, -6.1, 8.6, "wn") + sims(3.9, 5.8, -12, -8.2, 15.4, "o") + sims(1.5, 3.5, -12, -8.2, 15.4, "w") + sims(-6.1, -3.8, -14, -6.2, 15.4, "o")
    for x0, x1, z0, z1, u0, u1, k in ((1.1, 1.7, -5, 4, 4.2, 11, "u"), (6.2, 6.8, -5, 4, 0, 7.0, "o"), (-1.7, -1.1, -14, -6.2, 11, 20, "u")):
        ps.append(spiel(x0, x1, z0 - .05, z1 + .05, u0, u1, BU(), .03)); xm = (x0 + x1) / 2; ps += [tube("tk", [(xm, -z0, u0 if k == "u" else u1), (xm, -z1, u0 if k == "u" else u1)], .36, A_("gelb"), 10)]
    # Rahmen um Durchgaenge, Pegelleisten
    for x, z, w, b_, u, h_ in ((-8.7, 5.2, 0, 2.6, 0, 2.2), (-8.7, 4.0, PI, 2.6, 0, 2.2)):
        ps += [M(box("rp", (s * (b_ / 2 + .2), -.06, h_ / 2), (.4, .36, h_), B2(), .05), T(x, -z, u) @ Rz(w)) for s in (-1, 1)] + [M(box("rs", (0, -.06, h_ + .22), (b_ + 1., .42, .44), B2(), .05), T(x, -z, u) @ Rz(w))]
    def pegel(x, z, w, hoch, von=1):
        g = [box("pl", (0, -.03, hoch / 2), (.55, .07, hoch), A_("weiss"), .02, 1)] + [box("ps", (-.13 if k % 2 else -.06, -.075, k * .5), (.20 if k % 2 else .34, .03, .07), A_("rot"), .008, 1) for k in range(1, int(hoch * 2))] + [M(schrift(str(k), .30, A_("schwarz"), .012, .003, "Bungee"), T(.15, -.07, k - .11)) for k in range(von, int(hoch))]; [M(o, T(x, -z, 0) @ Rz(w)) for o in g]; return g
    import glob
    ps += pegel(-12.97, -1.0, PI / 2, 10.) + pegel(-.6, -4.97, PI, 10.) + pegel(8.6, -4.97, PI, 10.) + pegel(6.5, -13.97, PI, 19.) + pegel(.6, -13.97, PI, 19.)
    # aussen: Gesims, Zinnen, Rohre, Fenster, Daecher
    ps += [spiel(-14.5, 13.5, -5.3, 5.5, 12.4, 12.75, B2(), .07), spiel(-7.5, 13.5, -15.2, -5.3, 21.4, 21.75, B2(), .07)]
    for x0, z0, x1, z1, u in ((-14.2, 5.0, 13.2, 5.0, 12.75), (-14., -5.3, -14., 5.0, 12.75), (13.0, 5.0, 13.0, -5.0, 12.75), (-7.2, -14.7, 13.2, -14.7, 21.75), (-7., -5.8, -7., -14.9, 21.75), (13., -14.9, 13., -5.8, 21.75), (13.2, -5.8, -7.2, -5.8, 21.75)):
        v = Vector((x1 - x0, -(z1 - z0), 0)); l = v.length; n = max(1, round(l / 2.2)); w = math.atan2(v.y, v.x)
        for i in range(n): X = T(x0, -z0, u) @ Rz(w) @ T((i + .5) * l / n, 0, 0); ps += [M(box("zi", (0, 0, .55), (1.25, .52, 1.1), BU(), .05), X), M(box("zk", (0, 0, 1.17), (1.39, .66, .16), B2(), .05), X)]
    for x, u in ((-3.0, 6.6), (1.2, 6.6), (5.4, 6.6), (9.6, 6.6)): ps += stell(fenster(1.3, 2.8, -.02), 0, 0, u, x, -5.28)
    for x, u in ((-1.0, 15.4), (3.0, 15.4), (7.0, 15.4)): ps += stell(fenster(1.2, 2.8, -.02), PI, 0, u, x, 14.98)
    for z, u in ((-8.5, 15.0), (-12.2, 15.0), (0., 6.0)): ps += stell(fenster(1.2, 2.8, -.02), PI / 2, 0, u, 13.28, -z)
    P, q = fein([(-14.2, 2.0, 3.0), (-15.6, 2.0, 3.0), (-16., 2.0, 3.6), (-16., 2.0, 9.6), (-15.6, 2.0, 10.2), (-14.2, 2.0, 10.2)], [.42] * 6, 6); ps += rohr(P, .42, A_("rot"), 20, ME()); P, q = fein([(-7.2, 8.5, 2.0), (-9.0, 8.5, 2.0), (-9.6, 8.5, 2.7), (-9.6, 8.5, 18.4), (-9.0, 8.5, 19.1), (-7.2, 8.5, 19.1)], [.55] * 6, 6); ps += rohr(P, .55, A_("gelb"), 20, ME())
    ps += [torus("sb", (-9.6, 8.5, z), .58, .09, ME(), 26, 7) for z in (6., 11., 16.)] + [box("sh", (-8.4, 8.5, z), (2.2, .22, .22), ME(), .04) for z in (6., 11., 16.)]
    f = lathe("fe", [(0, -7.2), (17.5, -7.2), (16.4, -4.6), (15., -3.0), (14.2, -2.2), (0, -2.2)], A_("fels"), 72); M(f, T(0, 4.6, 0) @ Matrix.Diagonal((1.12, .86, 1, 1))); displace(f, 1.1, .30, 5); displace(f, .30, 1.1, 8); ps.append(f)
    fertig("flutbau", ps, True, (), 2.2, 14, None)
def flutteile():
    """Handrad auf Standrohr (Teil rad dreht), Schott (faehrt hoch und runter), Ausstiegsklappe"""
    RO, MS, W = A_("rot"), ME(), A_("weiss"); fu = [lathe("st", [(0, 0), (.42, 0), (.44, .05), (.42, .12), (.20, .16), (.17, .22), (.17, .78), (.24, .82), (.24, .92), (0, .95)], A_("blau"), 30)] + [M(lathe("sr", [(0, .12), (.045, .12), (.045, .155), (0, .16)], MS, 6), T(C(a) * .32, S(a) * .32, 0)) for a in np.arange(6) * PI / 3] + [M(lathe("mk", [(0, 0), (.15, 0), (.15, .34), (.19, .36), (.19, .42), (0, .42)], MS, 22), T(0, 0, .58) @ Rx(PI / 2)), M(lathe("uh", [(0, 0), (.24, 0), (.26, .03), (.26, .09), (.22, .11), (0, .10)], W, 28), T(0, -.42, .58) @ Rx(PI / 2) @ T(0, 0, 0)), lathe("sp", [(.06, .9), (.055, 1.12), (0, 1.12)], MS, 14)]
    ze = M(box("ze", (0, -.545, .64), (.035, .02, .17), RO, .006, 1), T(0, 0, 0)); rad = [torus("ra", (0, 0, 1.14), .40, .062, RO, 40, 10), lathe("na", [(0, 1.08), (.12, 1.08), (.12, 1.20), (.07, 1.24), (0, 1.25)], RO, 20)] + [tube("sp", [(0, 0, 1.14), (C(a) * .40, S(a) * .40, 1.14)], .042, RO, 8) for a in np.arange(5) * math.tau / 5]
    export("flutventil", [stueck(fu, "fuss", .6, 0.), stueck(rad, "rad"), stueck([ze], "zeiger")])
    reset(); MS = ME(); ps = [q_((0, 0, 0), (2.9, .20, 2.7), A_("gelb"), .06)] + [box("rb", (x, s * .11, 1.35), (.16, .10, 2.6), A_("orange"), .03) for x in (-1.15, -.38, .38, 1.15) for s in (-1, 1)] + [box("rb", (0, s * .12, z), (2.8, .11, .18), A_("orange"), .03) for z in (.25, 1.35, 2.45) for s in (-1, 1)] + [sphere("ni", (x, s * .17, z), .05, MS, 10, 6) for x in (-1.15, -.38, .38, 1.15) for z in (.25, 1.35, 2.45) for s in (-1, 1)]; fertig("schott", ps, False, (), .8, 14, None)
    reset(); MS = ME(); K = [M(lathe("kd", [(0, 0), (1.05, 0), (1.08, .04), (1.06, .16), (.80, .24), (0, .30)], A_("rot"), 44), T(0, 0, 0)), torus("kg", (0, 0, .34), .36, .06, MS, 28, 8)] + [box("kh", (s * .36, 0, .26), (.10, .12, .20), MS, .02) for s in (-1, 1)] + [lathe("ks", [(0, .14), (.06, .14), (.06, .20), (0, .21)], MS, 8, (C(a) * .92, S(a) * .92, 0)) for a in np.arange(10) * math.tau / 10]; [M(o, Rx(PI / 2)) for o in K]; K = stueck(K, "deckel")
    R_ = [M(torus("kr", (0, 0, 0), 1.12, .13, MS, 48, 10), Rx(PI / 2))]; export("klappe", [stueck(R_, "rahmen"), K])
def glocken():
    """Glockenwand (Breite 13, Hoehe 19) mit fuenf offenen Boegen; fuenf Glocken; Spieluhr"""
    U = [(-6.8, 0), (6.8, 0), (6.8, 9.2), (6.2, 9.9), (4.7, 10.3), (4.4, 11.0), (4.4, 15.0), (3.6, 16.0), (2.4, 16.5), (1.5, 17.8), (0, 18.6), (-1.5, 17.8), (-2.4, 16.5), (-3.6, 16.0), (-4.4, 15.0), (-4.4, 11.0), (-4.7, 10.3), (-6.2, 9.9), (-6.8, 9.2)]; k = len(U); d = 1.0
    o = obj("gw", [(x, y, z if z else -5.) for y in (-d, d) for x, z in U], [tuple(range(k)), tuple(range(k, 2 * k))[::-1]] + [(i, i + k, (i + 1) % k + k, (i + 1) % k) for i in range(k)], BU(), False); L = [(-4.35, 3.6), (0, 3.6), (4.35, 3.6), (-2.2, 10.6), (2.2, 10.6)]
    o = schneide(o, *[M(bogen(2.9, 4.3, 4., B3()), T(x, 0, z)) for x, z in L]); ps = [o, ring_([(x, 0, max(z, -.5)) for x, z in U[2:]], .0, B2(), 4) if False else tube("kr", [(x, 0, z) for x, z in U[2:]], .55, B2(), 10)]
    for x, z in L:
        for s in (-1, 1): q = bogensteine(2.9, 4.3, .34, B2(), .36, 9); [M(w, T(x, s * (d + .02), z)) for w in q]; ps += q
        ps += [box("so", (x, 0, z - .14), (3.9, 2.5, .28), B2(), .05), box("bk", (x, 0, z + 3.55), (3.0, .34, .34), D("holzdunkel"), .04)]
    ps += [box("so", (0, 0, -2.08), (10.8, 3.2, 5.86), B2(), .12), box("so", (0, 0, 9.05), (13.6, 2.5, .30), B2(), .07)]; ps += [lathe("sk", [(.0, 18.4), (.5, 18.4), (.42, 18.9), (.16, 19.1), (.30, 19.4), (.30, 19.7), (0, 19.9)], ME(), 24)]
    for s in (-1, 1): ps += stell(rundturm(1.25, 11.2, 3.6, "koralle", fen=(), fahne=None, n=9), 0, 0, 0, s * 7.4, 0) + [lathe("tf", [(0, -5.), (2.2, -5.), (1.95, -.2), (1.7, .4), (0, .4)], B2(), 36, (s * 7.4, 0, 0))]
    fertig("glockenwand", ps, True, (), 1.8, 14, None)
    for i, (c, g) in enumerate((("blau", 1.0), ("tuerkis", .90), ("gelb", .80), ("orange", .71), ("rot", .62))):
        reset(); MS = ME(); ps = [lathe("gl", [(0, -.10), (.16, -.10), (.34, -.16), (.50, -.34), (.58, -.66), (.66, -1.10), (.82, -1.46), (1.02, -1.66), (1.04, -1.74), (.96, -1.76), (.86, -1.66), (.68, -1.44), (.56, -1.10), (.46, -.60), (0, -.30)], A_(c), 52)] + [torus("gb", (0, 0, -1.20 + q * .13), .715 - q * .032 if True else 0, .030, A_("creme"), 48, 7) for q in range(i + 1)] + [torus("gr", (0, 0, .02), .15, .05, MS, 22, 8, Euler((PI / 2, 0, 0))), tube("kl", [(0, 0, -.35), (0, 0, -1.52)], .035, MS, 8), sphere("kk", (0, 0, -1.62), .17, MS, 18, 12)]
        [M(o_, Matrix.Scale(g, 4)) for o_ in ps]; fertig("glocke%d" % i, ps, False, (), .9, 14, None)
    reset(); MS = ME(); ps = [q_((0, 0, 0), (2.3, 1.5, .16), D("natur"), .05), q_((0, 0, .14), (2.1, 1.3, .34), A_("rot"), .05), box("bs", (-.86, 0, .86), (.14, .7, .9), MS, .03), box("bs", (.86, 0, .86), (.14, .7, .9), MS, .03), q_((0, -.52, .46), (1.5, .30, .10), MS, .02)] + [box("ka", (-.66 + j * .11, -.33, .60), (.07, .42, .03), A_("silber"), .008, 1) for j in range(13)] + [q_((0, .52, .46), (1.5, .12, .9), A_("rot"), .04)]
    W_ = [M(lathe("wa", [(0, -.76), (.34, -.76), (.34, .76), (0, .76)], MS, 40), T(0, .06, .94) @ Ry(PI / 2))]; r = random.Random(5)
    W_ += [M(lathe("no", [(0, 0), (.022, 0), (.016, .05), (0, .055)], A_("silber"), 6), T(-.66 + r.randrange(13) * .11, .06, .94) @ Rx(r.uniform(0, 6.3)) @ T(0, 0, .335)) for _ in range(64)]; W_ += [M(tube("ku", [(.86, 0, 0), (1.14, 0, 0), (1.14, 0, .36), (1.34, 0, .36)], .04, MS, 9), T(0, .06, .94)), M(sphere("kn", (1.40, 0, .36), (.11, .075, .075), A_("rot"), 14, 10), T(0, .06, .94))]
    F = stueck(ps, "kasten", .6, 0.); WA = stueck([M(o_, T(0, -.06, -.94)) for o_ in W_], "walze", .2); WA.location = (0, .06, .94); export("spieluhr_aqua", [F, WA])
def zahnturm():
    """Zahnradschacht: aussen r 6.4, innen 5, Hoehe 28; Tuer unten bei -y, Ausstieg oben bei +y. Raeder als eigene Modelle"""
    R, r, H = 6.4, 5., 28.
    o = lathe("zt", [(0, -3.), (R + .8, -3.), (R + .7, .6), (R, 1.5), (R, H - 1.7), (R + .6, H - .6), (R + .6, H), (0, H)], BU(), 72); o = schneide(o, lathe("hw", [(0, 0), (r, 0), (r, H - .6), (0, H - .6)], B3(), 72))
    o = schneide(o, M(bogen(3.0, 3.2, 4., B3()), T(0, -5.7, 0)), zyl((0, 5.7, H - 2.6), 1.02, 4., "y", 40, B3())); ps = [o]
    for y, w in ((-R - .08, 1), (-r + .08, 1)): q = bogensteine(3., 3.2, .4, B2(), .5, 9); [M(w_, T(0, y, 0)) for w_ in q]; ps += q
    ps += [torus("bd", (0, 0, z), R + .02, .17, B2(), 72, 8) for z in (1.7, 9.6, 18.6)] + [torus("bd", (0, 0, H), R + .55, .18, B2(), 72, 8)] + [torus("bi", (0, 0, z), r + .04, .15, A_("messing"), 72, 7) for z in (5.1, 12.1, 19.1)] + [tube("ax", [(0, 0, 0), (0, 0, H - .5)], .42, ME(), 22), lathe("af", [(0, 0), (1.1, 0), (1.15, .08), (1.0, .28), (.55, .40), (.5, .6), (0, .6)], A_("rot"), 36)]
    for a, z in ((1.4, 4.), (-1.6, 7.4), (.4, 11.5), (2.4, 13.5), (-.8, 16.5), (1.3, 20.), (-2.2, 21.5)): ps += stell(fenster(1.2, 2.6, -.02), a, R + .06, z)
    ps += dach(R + .6, H + .1, 9., "koralle", .32, "gelb", 2.6)
    # ein stehendes Schmuckzahnrad aussen an der Wand
    Z = [lathe("zr", [(.30, -.16), (1.5, -.16), (1.5, .16), (.30, .16)], ME(), 48)] + [M(box("zz", (0, 1.62, 0), (.34, .40, .30), ME(), .05), Rz(i * math.tau / 16)) for i in range(16)] + [lathe("zn", [(0, -.24), (.34, -.24), (.34, .24), (0, .24)], A_("rot"), 24)]; [M(q, Rz(.25) @ T(0, -R - .32, 6.4) @ Rx(PI / 2)) for q in Z]; ps += Z
    Z = [lathe("zr", [(.2, -.14), (.95, -.14), (.95, .14), (.2, .14)], A_("gelb"), 40)] + [M(box("zz", (0, 1.04, 0), (.30, .32, .26), A_("gelb"), .05), Rz(i * math.tau / 11)) for i in range(11)] + [lathe("zn", [(0, -.22), (.24, -.22), (.24, .22), (0, .22)], A_("rot"), 20)]; [M(q, Rz(.25 + .40) @ T(0, -R - .32, 7.5) @ Rx(PI / 2)) for q in Z]; ps += Z
    fertig("zahnturm", ps, True, (), 2.2, 14, None)
    for nr, (c, c2, luecke) in enumerate((("rot", "creme", 80.), ("tuerkis", "gelb", 80.), ("rot", "creme", 62.), ("tuerkis", "gelb", 62.))):
        reset(); g = math.radians(luecke); MS = ME(); n = 46; w = np.linspace(g / 2, math.tau - g / 2, n); r0, r1, d = .46, 4.88, .36; V = []; F_ = []
        pr = [(r0, d), (1.3, d), (1.45, d * .62), (3.5, d * .62), (3.65, d), (r1, d), (r1, -d), (3.65, -d), (3.5, -d * .62), (1.45, -d * .62), (1.3, -d), (r0, -d)]; k = len(pr)
        for a in w: V += [(q * C(a), q * S(a), z) for q, z in pr]
        for i in range(n - 1): F_ += [(i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j) for j in range(k)]
        F_ += [tuple(range(k))[::-1], tuple((n - 1) * k + j for j in range(k))]; S_ = obj("sb", V, F_, A_(c), True); aussen(S_); ps = [S_]
        for i in range(30):                                                  # Zaehne am Rand, Naben, Nieten
            a = g / 2 + (math.tau - g) * (i + .5) / 30; ps.append(M(box("zz", (4.62, 0, 0), (.50, .46, 2 * d + .16), A_(c2), .05), Rz(a)))
        for a in np.linspace(g / 2 + .45, math.tau - g / 2 - .45, 6): ps += [M(box("sp", (2.5, 0, 0), (2.4, .46, 2 * d + .08), A_(c2), .08), Rz(a))]
        for s in (-1, 1):                                                    # gelb-schwarze Kanten an der Luecke
            a = s * g / 2; ps += [M(box("wk", (r0 + .25 + j * .46, s * .10, 0), (.44, .22, 2 * d + .12), A_("gelb" if j % 2 else "schwarz"), .03), Rz(a)) for j in range(9)]
        ps += [lathe("nb", [(.44, -.62), (.95, -.62), (1.05, -.5), (1.05, .5), (.95, .62), (.44, .62)], MS, 36)]
        fertig("zahnrad_aqua%d" % nr, ps, False, (), 1.0, 14, None)
if __name__ == "__main__": haupt(globals())
