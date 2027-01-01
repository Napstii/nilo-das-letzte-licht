"""Schlummerland, Mondwerft: der genaehte Mond auf seiner Achse, Gerueste, Sternkarten, Sternschnuppen, Werkstatt von Anton.  blender -b --python traum_mond.py -- mond tuerme ...     Vorn = -y"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_haus import *
RM = 9.0                                   # Halbmesser des Mondes, im Spiel genauso (scripts/ent/mondlauf.gd)
def balken(a, b, s, m, rund=.03):
    """Kantholz von a nach b, Querschnitt s x s"""
    a, b = Vector(a), Vector(b); d = b - a; o = q_((0, 0, 0), (s, s, d.length), m, rund); z = d.normalized(); x = Vector((0, 0, 1)).cross(z); x = x.normalized() if x.length > .01 else Vector((1, 0, 0)); y = z.cross(x); return M(o, Matrix.Translation(a) @ Matrix((x, y, z)).transposed().to_4x4())
def sternform(r, r2, d, m, n=5, rund=.05, kissen_=True):
    """Stern mit gewoelbter Vorder- und Rueckseite, liegt in der x-z-Ebene, Dicke d in y"""
    k = []; N = n * 2
    for i in range(N): a = math.tau * i / N + PI / 2; q = r if i % 2 == 0 else r2; k.append((C(a) * q, S(a) * q))
    P = []
    for i in range(N):                     # Spitzen abrunden
        a, b, c = Vector(k[i - 1]), Vector(k[i]), Vector(k[(i + 1) % N]); w = .22 if i % 2 == 0 else .30
        P += [b.lerp(a, w), (b.lerp(a, w * .36) + b.lerp(c, w * .36)) * .5, b.lerp(c, w)]
    n_ = len(P); v = []; f = []; R_ = [(1.0, 0.0), (.93, .55), (.72, .86), (.40, .98), (.0, 1.0)]
    for s in (-1, 1):
        for q, h in R_[:-1]: v += [(p.x * q, s * d / 2 * h, p.y * q) for p in P]
        v.append((0, s * d / 2, 0))
    L = len(R_) - 1; H = L * n_ + 1
    for s in (0, 1):
        for j in range(L - 1):
            for i in range(n_): a, b, c, e = s * H + j * n_ + i, s * H + j * n_ + (i + 1) % n_, s * H + (j + 1) * n_ + (i + 1) % n_, s * H + (j + 1) * n_ + i; f.append((a, b, c, e) if s == 0 else (e, c, b, a))
        for i in range(n_): a, b, c = s * H + (L - 1) * n_ + i, s * H + (L - 1) * n_ + (i + 1) % n_, s * H + L * n_; f.append((a, b, c) if s == 0 else (c, b, a))
    o = obj("st", v, f, m); weld(o, 1e-4); aussen(o); return o
def rad_(r, b, m, n=18, sp=6):
    """Zahnrad aus Holz, Achse y"""
    k = []; v = []; f = []
    for i in range(n * 4): a = math.tau * i / (n * 4); q = r if i % 4 in (1, 2) else r * .87; k.append((C(a) * q, S(a) * q))
    N = len(k); ri = r * .66
    for y in (-b / 2, b / 2): v += [(x, y, z) for x, z in k] + [(C(math.tau * i / N) * ri, y, S(math.tau * i / N) * ri) for i in range(N)]
    for i in range(N): j = (i + 1) % N; f += [(i, j, N + j, N + i), (3 * N + i, 3 * N + j, 2 * N + j, 2 * N + i), (i, 2 * N + i, 2 * N + j, j), (N + j, 3 * N + j, 3 * N + i, N + i)]
    o = obj("zr", v, f, m, False); aussen(o); ps = [o]
    for i in range(sp): a = PI * i / sp; ps.append(balken((C(a) * ri * 1.02, 0, S(a) * ri * 1.02), (-C(a) * ri * 1.02, 0, -S(a) * ri * 1.02), b * .55, lack("natur"), .02))
    return ps + [M(lathe("zn", [(0, -b * .8), (r * .2, -b * .8), (r * .24, -b * .5), (r * .24, b * .5), (r * .2, b * .8), (0, b * .8)], BR(), 24), Rx(PI / 2))]
# ---------------------------------------------------------------- Der Mond
def mond():
    """Kugel um den Ursprung, Achse x. Aus gelben Stoffbahnen genaeht, aufgestickte Krater, ein Gesicht nach vorn, Messingkappen an den Enden der Achse"""
    o = sphere("mk", (0, 0, 0), RM - .05, D("mondstoff"), 96, 64, Matrix.Rotation(PI / 2, 3, "Y").to_euler()); ps = [o]
    def auf(w, h, r=RM): return Vector((r * S(h), -r * C(h) * C(w), r * C(h) * S(w)))      # w rund um die Achse (0 = vorn, 90 = oben), h zum Pol
    for k in range(12): w = math.tau * k / 12; ps.append(tube("na", [auf(w, h, RM + .0) for h in np.linspace(-1.42, 1.42, 40)], .045, D("gelb"), 6, False))          # Bahnen
    for k in range(12):
        w = math.tau * k / 12
        for h in np.linspace(-1.35, 1.35, 44): a = auf(w - .018, h, RM + .03); b = auf(w + .018, h + .012, RM + .03); ps.append(tube("nf", [a, (a + b) * .5 * 1.004, b], .028, D("braun"), 5))      # Stiche quer ueber die Naht
    def scheibe(w, h, r, m, hoch=.05, ring=None):
        n = auf(w, h, 1.); x = Vector((1, 0, 0)).cross(n) if abs(n.x) < .9 else Vector((0, 0, 1)).cross(n); x.normalize(); y = n.cross(x); v = [n * (RM + hoch)]; f = []; N = 40; K = 5
        for j in range(1, K + 1):
            for i in range(N): a = math.tau * i / N; q = r * j / K * (1 + .05 * S(a * 3 + w) * (j == K)); p = (n * RM + (x * C(a) + y * S(a)) * q).normalized() * (RM + (hoch if j < K else -.02)); v.append(p)
        f += [(0, 1 + i, 1 + (i + 1) % N) for i in range(N)] + [(1 + (j - 1) * N + i, 1 + j * N + i, 1 + j * N + (i + 1) % N, 1 + (j - 1) * N + (i + 1) % N) for j in range(1, K) for i in range(N)]
        s = obj("kr", v, f, m); aussen(s); out = [s]
        if ring: out.append(ring_([(n * RM + (x * C(a) + y * S(a)) * r * 1.0).normalized() * (RM + .05) for a in np.linspace(0, math.tau, 48, False)], .10, ring, 8))
        return out
    r = random.Random(11); da = []
    for k in range(60):
        w, h, q = r.uniform(.75, 6.05), r.uniform(-1.0, 1.0), r.uniform(.45, 1.35); p = auf(w, h)
        if all((p - a).length > q + b + .5 for a, b in da) and len(da) < 17: da.append((p, q)); ps += scheibe(w, h, q, D(("gelb_cord", "gelb_strick", "creme_strick")[k % 3]), .04, D("gelb_satin" if k % 2 else "creme_satin"))
    # Gesicht, leicht nach oben geneigt: gestickte Augen, Backen, Laecheln
    def linie(pts, d, m): return tube("gs", [auf(w, h, RM + .07) for w, h in pts], d, m, 10)
    for s in (-1, 1):
        ps += scheibe(.10, s * .36, .92, D("rosa_strick"), .05); ps.append(linie([(.36 - .10 * C((t - .5) * 2.6) + .03, s * (.24 + .16 * (t - .5) * 2)) for t in np.linspace(0, 1, 16)], .11, D("braun")))
        for t in (.1, .36, .64, .9): w0, h0 = .36 - .10 * C((t - .5) * 2.6) + .03, s * (.24 + .16 * (t - .5) * 2); ps.append(linie([(w0, h0), (w0 - .07, h0 + s * (t - .45) * .07)], .06, D("braun")))
    ps.append(linie([(-.02 - .10 * C((t - .5) * 2.4), (t - .5) * .34) for t in np.linspace(0, 1, 16)], .10, D("koralle")))
    M(ps[-1], Matrix()); ps += [M(lathe("po", [(0, RM - .9), (2.3, RM - .55), (2.35, RM - .35), (2.0, RM - .05), (1.2, RM + .18), (1.15, RM + .6), (.9, RM + .75), (0, RM + .75)], BR(), 48), Ry(s * PI / 2)) for s in (-1, 1)]
    for s in (-1, 1): ps += [M(sphere("ni", (1.75 * C(a), 1.75 * S(a), RM + .02), .13, BR(), 10, 6), Ry(s * PI / 2)) for a in np.linspace(0, math.tau, 12, False)]
    b = teil("mond_kugel", ps, .5, 10); export("mond_kugel", [b]); reset()
# ---------------------------------------------------------------- Zwei Tuerme, die die Achse tragen. Achse liegt auf Hoehe H und zeigt nach +x (zum Mond); Boden bei z = 0
def tuerme():
    for nr, H in ((0, 17.), (1, 19.)):
        ps = []; col = []; W = lack("creme"); R_ = lack("rot" if nr == 0 else "blau"); u, o = 2.1, 1.45; top = H + 1.1
        def ecke(s, t, z): k = u + (o - u) * z / top; return Vector((s * k, t * k, z))
        for s in (-1, 1):
            for t in (-1, 1): ps += [balken(ecke(s, t, 0), ecke(s, t, top), .42, W, .04), q_((s * u, t * u, 0), (.95, .95, .34), lack("dunkel"), .06), sphere("sk", ecke(s, t, top + .24), .22, BR(), 14, 9)]
        eb = [0.3, H * .25, H * .5, H * .75, H - 1.3]
        for z in eb[1:]:
            k = u + (o - u) * z / top; ps += [q_((s * k, 0, z - .18), (.26, 2 * k, .30), R_, .03) for s in (-1, 1)] + [q_((0, s * k, z - .18), (2 * k, .26, .30), R_, .03) for s in (-1, 1)]
        for a, b in zip(eb, eb[1:]):
            for s in (-1, 1): ps += [balken(ecke(s, -1, a + .2), ecke(s, 1, b - .3), .15, lack("natur"), .02), balken(ecke(s, 1, a + .2) + Vector((.0, 0, 0)), ecke(s, -1, b - .3), .15, lack("natur"), .02), balken(ecke(-1, s, a + .2), ecke(1, s, b - .3), .15, lack("natur"), .02), balken(ecke(1, s, a + .2), ecke(-1, s, b - .3), .15, lack("natur"), .02)]
        # oben: Dielenboden, auf dem man steht, und der Lagerbock
        ps += bohlen(-2.6, 1.2, -2.3, 2.3, H + 1.5, None, .46, .14) + [q_((x, 0, H + 1.1), (.26, 4.5, .26), R_, .03) for x in (-2.3, -.6, .95)]
        ps += [q_((1.55, 0, H - 1.2), (.7, 2.2, 1.0), W, .06), M(lathe("lg", [(0, -.42), (.95, -.42), (1.02, -.34), (1.02, .34), (.95, .42), (0, .42)], BR(), 36), T(1.62, 0, H) @ Ry(PI / 2)), M(lathe("lw", [(0, 0), (.42, 0), (.42, 2.4), (0, 2.4)], mat("n_steel"), 24), T(1.5, 0, H) @ Ry(PI / 2))]
        ps += gelaender([(-2.45, 2.1, H + 1.5), (-2.45, -2.1, H + 1.5)], "weiss", 1.0, .6) + gelaender([(-2.3, 2.15, H + 1.5), (1.0, 2.15, H + 1.5)], "weiss", 1.0, .6) if nr else []
        col += [q_((0, 0, 0), (3.9, 3.9, H + .9), W, 0), q_((-.7, 0, H + .9), (3.8, 4.6, .6), W, 0), q_((1.6, 0, H - 1.2), (.9, 2.2, 2.2), W, 0)]
        rd = teil("rad", [M(q, Rz(PI / 2)) for q in rad_(2.3, .34, R_, 20, 4)]); rd.location = (-2.2 if False else 2.55, 0, H)
        ganz("mondturm%d" % nr, ps, [rd], col, 1.4)
# ---------------------------------------------------------------- Gerueste
def geruest():
    for nr, h in ((0, 3.2), (1, 6.4)):
        B, L = 3.4, 4.6; ps = []; m = lack("natur"); z_ = [0, 3.2, 6.4][: 2 + nr]
        for s in (-1, 1):
            for t in (-1, 1): ps += [q_((s * (L / 2 - .25), t * (B / 2 - .25), 0), (.24, .24, h - .2), m, .03), q_((s * (L / 2 - .25), t * (B / 2 - .25), 0), (.55, .55, .12), lack("dunkel"), .03)]
            for a, b in zip(z_, z_[1:]): ps += [balken((-L / 2 + .25, s * (B / 2 - .25), a + .3), (L / 2 - .25, s * (B / 2 - .25), b - .35), .12, lack("gelb"), .02), balken((s * (L / 2 - .25), -B / 2 + .25, a + .3), (s * (L / 2 - .25), B / 2 - .25, b - .35), .12, lack("gelb"), .02)]
        for z in z_[1:]:
            ps += bohlen(-L / 2, L / 2, -B / 2, B / 2, z, None, .42, .12) + [q_((s * (L / 2 - .25), 0, z - .34), (.20, B - .1, .22), m, .03) for s in (-1, 1)]
        for s in (-1, 1):
            for t in (-1, 1): ps.append(torus("sl", (s * (L / 2 - .25), t * (B / 2 - .25), h - .55), .19, .045, D("creme_strick"), 14, 6))
        ps += [M(q, T(L / 2 - 1.1, -B / 2 + .5, h)) for q in eimer_("blau" if nr else "rosa")]
        ganz("mondgeruest%d" % nr, ps, (), [q_((0, 0, z - .34), (L, B, .34), m, 0) for z in z_[1:]] + [q_((s * (L / 2 - .25), t * (B / 2 - .25), 0), (.3, .3, h - .3), m, 0) for s in (-1, 1) for t in (-1, 1)], 1.2)
    # Malerbrett an vier Ballons
    ps = bohlen(-1.9, 1.9, -1.05, 1.05, 0, None, .42, .14) + [q_((s * 1.55, 0, -.32), (.2, 2.0, .2), lack("rot"), .03) for s in (-1, 1)]
    for i, (s, t) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))): c = ("rot", "gelb", "himmel", "rosa")[i]; z = 4.4 + .35 * (i % 3); p = Vector((s * 2.15, t * 1.35, z)); ps += [tube("bs", [(s * 1.7, t * .95, -.05), (s * 1.95, t * 1.15, z * .5), p - Vector((0, 0, .95))], .025, D("creme"), 5), sphere("bb", p, (.80, .80, .98), D(c + "_satin"), 22, 14), lathe("bk", [(0, 0), (.14, 0), (.03, .16), (0, .16)], D(c + "_satin"), 10, p - Vector((0, 0, 1.08))), torus("bo", (s * 1.7, t * .95, 0), .09, .02, BR(), 12, 6)]
    ganz("malerbrett", ps, (), [q_((0, 0, -.14), (3.8, 2.1, .14), D("creme"), 0)], .8, ground=None)
    # Galgen, an dem oben ein Stern-Ring haengt (nur der Arm, steht auf einem Pfosten von 6 m)
    ps = [q_((0, 0, 0), (.9, .9, .25), lack("dunkel"), .05), q_((0, 0, 0), (.34, .34, 6.2), lack("creme"), .04), balken((0, 0, 5.9), (0, -3.0, 5.9), .28, lack("creme"), .04), balken((0, -.1, 4.4), (0, -1.7, 5.85), .2, lack("rot"), .03), torus("go", (0, -2.8, 5.74), .10, .03, BR(), 14, 6, None)]; ganz("mondgalgen", ps, (), [q_((0, 0, 0), (.5, .5, 6.2), D("creme"), 0)], .8)
    # Ring am Galgen (Ursprung = Ringmitte) und Ringe an Sternballons
    def ring0(): r_ = [torus("rr", (0, 0, 0), .55, .08, BR(), 32, 10)]; M(r_[0], Rx(PI / 2)); return r_
    ganz("galgenring", ring0() + [tube("sg", [(0, 0, .55), (0, 0, 1.22)], .035, D("creme_strick"), 6), sphere("sb", (0, 0, .62), .10, BR(), 10, 7)], (), None, .4, ground=None, fest=False)
    for i, (c1, c2) in enumerate((("gelb_satin", "himmel_satin"), ("rosa_satin", "gelb_satin"))):
        ps = ring0() + [sphere("sb", (0, 0, .62), .10, BR(), 10, 7)]
        for s, c, z, q in ((-1, c1, 3.3, 1.), (1, c2, 2.75, .8)):
            x = s * .62; ps += [tube("bs", [(0, 0, .64), (x * .6, 0, 1.3), (x, 0, z - .78 * q)], .02, D("creme"), 5), M(sternform(1.0 * q, .56 * q, .74 * q, D(c)), T(x, s * .12, z) @ Ry(.15 * s)), lathe("bk", [(0, 0), (.12, 0), (.03, .14), (0, .14)], D(c), 10, (x, s * .06, z - .86 * q))]
        ganz("mondring%d" % i, ps, (), None, .5, ground=None, fest=False)
def eimer_(c="blau"): return [lathe("ei", [(0, 0), (.26, 0), (.34, .46), (.37, .46), (.37, .50), (.32, .50), (.31, .40), (0, .40)], lack(c), 22), lathe("ef", [(0, .41), (.31, .41), (0, .42)], D("sterngold"), 20), tube("eh", [(.36 * C(a), 0, .46 + .36 * S(a)) for a in np.linspace(0, PI, 12)], .018, BR(), 6), balken((.1, .12, .3), (.42, .2, .95), .05, lack("natur"), .01), sphere("ed", (-.20, -.335, .36), (.05, .02, .11), D("sterngold"), 8, 6)]
# ---------------------------------------------------------------- Sternkarte zum Darueberlaufen
def karte():
    R_ = 1.0
    ps = [lathe("kt", [(0, 0), (.965, 0), (.97, .018), (0, .020)], D("nacht_punkt"), 72)]
    for nm, r in (("sternkarte0", 7.2), ("sternkarte1", 9.6)):
        ps = [lathe("kt", [(0, .10), (r - .4, .10), (r - .35, .08)], D("nacht"), 96), lathe("kr", [(r - .55, 0), (r - .52, .16), (r - .40, .24), (r - .12, .24), (r, .12), (r, 0)], lack("natur"), 96), ring_([((r - .62) * C(a), (r - .62) * S(a), .12) for a in np.linspace(0, math.tau, 96, False)], .045, BR(), 6)]
        for k in range(36): a = math.tau * k / 36; l = .5 if k % 3 == 0 else .25; ps.append(tube("st", [((r - .75) * C(a), (r - .75) * S(a), .112), ((r - .75 - l) * C(a), (r - .75 - l) * S(a), .112)], .022, D("creme"), 4))
        for q in (.34, .64): ps.append(ring_([(r * q * C(a), r * q * S(a), .105) for a in np.linspace(0, math.tau, 72, False)], .014, D("himmel"), 4))
        for k in range(8): a = math.tau * k / 8 + .2; ps += [sphere("bn", ((r - .26) * C(a), (r - .26) * S(a), .24), (.10, .10, .05), BR(), 10, 6)]
        ganz(nm, ps, (), [lathe("kc", [(0, 0), (r, 0), (r, .12), (r - .12, .24), (r - .40, .24), (r - .52, .14), (r - .55, .10), (0, .10)], D("nacht"), 40)], .5)
    # Sternnagel: Messingteller, darauf der Stern (bewegliches Teil, leuchtet im Spiel auf)
    st = teil("stern", [M(sternform(.46, .24, .20, D("sterngold")), Rx(PI / 2))]); st.location = (0, 0, .20); ganz("sternnagel", [lathe("sn", [(0, 0), (.58, 0), (.60, .04), (.52, .09), (.20, .10), (0, .10)], BR(), 32)], [st], None, .3, fest=False)
    pf = obj("pf", [(x, y, z) for z in (0, .05) for x, y in ((0, -.45), (.38, .10), (.14, .02), (.14, .42), (-.14, .42), (-.14, .02), (-.38, .10))], [tuple(range(7)), tuple(range(13, 6, -1))] + [(i + 7, (i + 1) % 7 + 7, (i + 1) % 7, i) for i in range(7)], lack("rot"), False); aussen(pf); ganz("sternpfeil", [pf], (), None, .2, fest=False)
# ---------------------------------------------------------------- Sternschnuppen und Pantoffel
def schnuppen():
    ps = [sternform(.72, .40, .46, D("sterngold"))] + [sphere("au", (s * .15, -.222, .05), (.05, .03, .08), D("braun"), 12, 9) for s in (-1, 1)] + [sphere("ag", (s * .15 - .015, -.250, .08), (.016, .008, .02), D("creme"), 8, 6) for s in (-1, 1)] + [sphere("ba", (s * .25, -.200, -.07), (.06, .02, .045), D("rosa"), 10, 8) for s in (-1, 1)] + [tube("mu", [(.10 * C(a), -.246 + .01 * abs(C(a)), -.06 - .08 * S(a)) for a in np.linspace(0, PI, 9)], .017, D("braun"), 6)]
    for i, (c, x) in enumerate((("rosa_satin", -.22), ("himmel_satin", 0.), ("gelb_satin", .22))): L = 2.3 - .5 * abs(i - 1); ps.append(tuch(lambda u, v, x=x, L=L, i=i: (x + (u - .5) * .20 * (1 - v * .5), .05 + .16 * S(v * 7 + i) * v, .35 + v * L), 4, 18, D(c), .012))
    ganz("sternschnuppe", ps, (), None, .5, ground=None, fest=False)
    so = [(x, y) for x, y in umriss(.62, 1.5, 2.6, 40)]; n = len(so); v = [(x * (1. if y > -.1 else .96), y, z) for z in (0, .09) for x, y in so]; o = obj("so", v, [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)], D("braun_cord"), False); aussen(o)
    k = netzgitter(20, 12, lambda u, t: (.325 * C(PI * u) * max(0, 1 - ((.02 + .725 * t) / .755) ** 2.6) ** (1 / 2.6), -.02 - .725 * t, .07 + .40 * S(PI * u) ** .7 * (1 - t ** 2.6) ** .5), D("rot_karo")); mod(k, "SOLIDIFY", thickness=.05, offset=0) if False else None
    ps = [o, k, ring_([(.33 * C(PI * u), -.02, .07 + .40 * S(PI * u) ** .7) for u in np.linspace(0, 1, 16)] + [(-.30 + .6 * u, -.06, .12) for u in np.linspace(.1, .9, 6)], .05, D("wolle"), 8), bommel((0, -.50, .38), .13, D("wolle"), 3), obj("il", [(x * .88, y * .92, .098) for x, y in umriss(.62, 1.5, 2.6, 40)], [tuple(range(40))], D("creme_strick"))]; ganz("pantoffel", ps, (), None, .4, ground=None, fest=False)
def gong():
    """Sterngong: ein Messingstern in einem Halbmond aus Holz"""
    N = 40; v = []; f = []
    for y in (-.16, .16):
        for i in range(N + 1): a = -PI * .28 - PI * 1.44 * i / N; r1 = 2.0; c2 = (.62, .30); r2 = 1.72; v.append((C(a) * r1, y, S(a) * r1)); x = Vector((C(a), S(a))); q = Vector((C(a) * r1, S(a) * r1)); d = (Vector((0, .28)) - q); w = .62 * S(PI * i / N) ** .8 + .03; d.normalize(); q += d * w; v.append((q.x, y, q.y))
    K = 2 * (N + 1)
    for i in range(N): a = 2 * i; f += [(a, a + 2, a + 3, a + 1), (K + a + 1, K + a + 3, K + a + 2, K + a), (a, K + a, K + a + 2, a + 2), (a + 3, K + a + 3, K + a + 1, a + 1)]
    f += [(0, 1, K + 1, K), (2 * N + 1, 2 * N, K + 2 * N, K + 2 * N + 1)]; h = obj("hm", v, f, lack("gelb")); aussen(h); mod(h, "BEVEL", width=.04, segments=2); apply(h); M(h, T(0, 0, 2.55))
    ps = [h, q_((0, 0, 0), (1.9, 1.1, .24), lack("dunkel"), .06), q_((0, 0, .2), (.5, .44, .55), lack("gelb"), .05)]; g = teil("gong", [M(sternform(.92, .52, .16, BR()), T(0, 0, -1.05)), *[tube("gs", [(s * .11, 0, -.48), (s * .24, 0, .31 - s * .06)], .022, D("creme"), 5) for s in (-1, 1)]]); g.location = (.05, 0, 3.55)
    ps += [balken((-.5, 0, 4.0), (.62, 0, 3.72), .09, BR(), .02), M(lathe("kl", [(0, 0), (.05, 0), (.05, .9), (0, .9)], lack("natur"), 10), T(.72, -.36, .20) @ Ry(.28)), sphere("kk", (.98, -.36, 1.10), .18, D("rot_satin"), 16, 10)]
    ganz("sterngong", ps, [g], [q_((0, 0, 0), (1.9, 1.1, .3), D("creme"), 0), q_((0, 0, 0), (1.2, .5, 4.3), D("creme"), 0)], .8)
# ---------------------------------------------------------------- Werkstatt
def werkstatt():
    ps = bohlen(-2.1, 2.1, -.75, .75, 1.25, lack("natur"), .30, .14) + [q_((s * 1.8, t * .5, 0), (.22, .22, 1.12), lack("dunkel"), .03) for s in (-1, 1) for t in (-1, 1)] + [q_((0, t * .5, .35), (3.5, .12, .16), lack("dunkel"), .02) for t in (-1, 1)] + [brett((0, .78, 2.1), (4.2, .10, 1.6), lack("blau"), .04)]
    ps += [M(sternform(.42, .23, .16, D("sterngold")), T(-1.2, -.1, 1.34) @ Rx(PI / 2)), M(sternform(.42, .23, .14, D("himmel_punkt")), T(-.25, -.2, 1.33) @ Rz(.4) @ Rx(PI / 2)), lathe("sp", [(0, 1.25), (.16, 1.25), (.16, 1.29), (.07, 1.32), (.07, 1.56), (.16, 1.59), (.16, 1.63), (0, 1.63)], lack("rot"), 18, (.55, .15, 0)), lathe("sg", [(.08, 1.34), (.13, 1.38), (.13, 1.50), (.08, 1.54)], D("gelb_strick"), 18, (.55, .15, 0))]
    ps += [M(sternform(.30, .17, .08, D(c)), T(x, .70, z) @ Rz(0)) for c, x, z in (("gelb_cord", -1.5, 2.35), ("rosa_cord", -.8, 2.1), ("himmel_cord", -.1, 2.4))]
    for i, x in enumerate((.7, 1.0, 1.3, 1.65)): L = .5 + .1 * (i % 3); ps += [balken((x, .69, 2.5), (x, .69, 2.5 - L), .06, lack(("rot", "natur", "gelb", "blau")[i]), .01), (sphere("wk", (x, .69, 2.5 - L - .08), (.09, .05, .14), mat("n_steel"), 10, 8) if i % 2 else q_((x, .69, 2.5 - L - .07), (.24, .09, .12), mat("n_steel"), .02)), sphere("wn", (x, .655, 2.45), .035, BR(), 8, 6)]
    ps += [M(q, T(1.55, -.1, 1.25) @ Matrix.Scale(.8, 4)) for q in eimer_("rosa")]; ganz("mondwerkbank", ps, (), [q_((0, 0, 0), (4.3, 1.7, 1.25), D("creme"), 0), q_((0, .78, 1.25), (4.2, .2, 1.65), D("creme"), 0)], .8)
    ps = []; r = random.Random(4)                                                 # Kiste voller Sterne
    for s in (-1, 1): ps += [brett((s * .95, 0, z), (.10, 1.5, .29), lack("natur"), .03) for z in (.18, .49, .80)] + [brett((0, s * .72, z), (2.0, .10, .29), lack("natur"), .03) for z in (.18, .49, .80)] + [brett((s * .98, t * .72, .5), (.18, .18, 1.06), lack("rot"), .03) for t in (-1, 1)]
    ps.append(brett((0, 0, .08), (1.9, 1.4, .1), lack("natur"), .01)); ps.append(brett((0, 0, .55), (1.85, 1.35, .3), D("braun"), .02))
    for k in range(16): a = k * 2.4; q = .16 * math.sqrt(k); ps.append(M(sternform(.34, .19, .16, D(("sterngold", "gelb_satin", "sterngold", "rosa_satin")[k % 4])), T(C(a) * q * .82, S(a) * q * .50, .80 + .18 * (1 - q / .7)) @ Rz(a) @ Rx(PI / 2 + r.uniform(-.5, .5)) @ Ry(r.uniform(0, 1))))
    ganz("sternkiste", ps, (), [q_((0, 0, 0), (2.1, 1.6, 1.05), D("creme"), 0)], .6)
    # Leine, an der frisch gestrichene Sterne und Halbmonde trocknen
    L = 7.0; ps = [q_((s * L / 2, 0, 0), (.24, .24, 3.5), lack("creme"), .04) for s in (-1, 1)] + [q_((s * L / 2, 0, 0), (.7, .7, .16), lack("dunkel"), .04) for s in (-1, 1)] + [sphere("lk", (s * L / 2, 0, 3.6), .17, BR(), 12, 8) for s in (-1, 1)]; sz = lambda u: 3.3 - .42 * (1 - (2 * u - 1) ** 2); ps.append(tube("ls", [(L * (u - .5), 0, sz(u)) for u in np.linspace(0, 1, 24)], .03, D("creme_strick"), 6))
    for k, u in enumerate((.14, .32, .5, .68, .86)):
        x = L * (u - .5); z = sz(u)
        if k % 2: ps += [M(sternform(.46, .25, .16, D("sterngold" if k == 1 else "gelb_satin")), T(x, 0, z - .62)), tube("lf", [(x, 0, z), (x, 0, z - .2)], .016, D("braun"), 5)]
        else:
            n = 26; v = []; f = []
            for y in (-.08, .08):
                for i in range(n + 1): a = PI * .5 + PI * 1.0 * i / n; v.append((C(a) * .55, y, S(a) * .55)); v.append((C(a) * .55 + .62 * (1 - abs(2 * i / n - 1) ** 2) * .55, y, S(a) * .55 * (1 - .02)))
            K = 2 * (n + 1)
            for i in range(n): a = 2 * i; f += [(a, a + 2, a + 3, a + 1), (K + a + 1, K + a + 3, K + a + 2, K + a), (a, K + a, K + a + 2, a + 2), (a + 3, K + a + 3, K + a + 1, a + 1)]
            o = obj("hm", v, f, D(("gelb_cord", "creme_cord", "rosa_cord")[k // 2])); aussen(o); M(o, T(x + .2, 0, z - .72) @ Ry(-.2)); ps += [o, tube("lf", [(x, 0, z), (x + .09, 0, z - .18)], .016, D("braun"), 5)]
        ps.append(brett((x, 0, z + .02), (.08, .09, .22), lack("natur"), .01))
    ganz("mondleine", ps, (), [q_((s * L / 2, 0, 0), (.3, .3, 3.6), D("creme"), 0) for s in (-1, 1)], .6)
    # grosses Fernrohr auf Dreibein
    ps = [balken((C(a) * .95, S(a) * .95, 0), (C(a) * .12, S(a) * .12, 1.75), .10, lack("dunkel"), .02) for a in (.5, 2.6, 4.7)] + [sphere("fk", (0, 0, 1.82), .17, BR(), 14, 10)]; fr = [lathe("fr", [(0, -1.3), (.17, -1.3), (.19, -1.2), (.15, -1.12), (.15, -.5), (.23, -.5), (.23, .4), (.30, .42), (.30, 1.25), (.37, 1.28), (.37, 1.42), (.31, 1.42), (.29, 1.30), (0, 1.28)], lack("blau"), 28)] + [torus("ff", (0, 0, z), q, .028, BR(), 28, 6) for z, q in ((-.5, .2), (.41, .28), (1.27, .34), (-1.2, .18))]; [M(q, T(0, 0, 2.1) @ Rx(.95)) for q in fr]; ganz("mondfernrohr", ps + fr, (), [q_((0, 0, 0), (1.5, 1.5, 1.4), D("creme"), 0), M(q_((0, 0, -1.3), (.6, .6, 2.7), D("creme"), 0), T(0, 0, 2.1) @ Rx(.95))], .6)
# ---------------------------------------------------------------- Was auf dem Mond steht, wenn er rollt. Unterkante etwas tiefer, weil der Boden gewoelbt ist
def mondsachen():
    ps = [lathe("ih", [(1.28, -.20), (1.30, .10), (1.24, .50), (1.02, .95), (.62, 1.28), (0, 1.40)], D("creme_strick"), 36), lathe("ir", [(1.34, -.20), (1.42, -.02), (1.34, .14), (1.20, .10)], D("rosa_strick"), 36), lathe("im", [(1.05, .98), (.72, 1.30), (.40, 1.62), (.12, 1.92), (0, 1.95)], D("blau_stern"), 30), torus("ik", (0, 0, 1.0), 1.03, .13, D("wolle"), 30, 8), bommel((.05, 0, 2.02), .22, D("wolle"), 4)]
    for s in (-1, 1): ps += [sphere("if", (s * .62, -1.05, .62), (.20, .08, .20), D("fenster"), 18, 10), M(torus("iw", (0, 0, 0), .21, .045, lack("rot"), 20, 6), T(s * .62, -1.07, .62) @ Rz(s * .52) @ Rx(PI / 2))]
    ps += [M(bogenplatte("it", .62, .85, 0, .12, lack("blau")), T(0, -1.27, -.12)), sphere("ig", (.18, -1.37, .30), .04, BR(), 8, 6)]; ganz("mondhaus", ps, (), None, .6, fest=False)
    ps = []
    for k in range(5): x = -1.6 + .8 * k; z0 = -x * x / 18 - .12; ps += [q_((x, 0, z0), (.22, .16, 1.12), lack(("rot", "creme")[k % 2]), .04), lathe("zk", [(0, 0), (.13, 0), (.02, .22), (0, .22)], lack("gelb"), 10, (x, 0, z0 + 1.12))]
    ps += [tube("zl", [(x, -.10, z - x * x / 18) for x in np.linspace(-1.8, 1.8, 14)], .055, lack("natur"), 8) for z in (.35, .75)]; ganz("mondzaun", ps, (), None, .5, fest=False)
    ps = []; 
    for i, (c, w) in enumerate((("rosa_karo", 1.7), ("mint_punkt", 1.55), ("gelb_stern", 1.4), ("himmel_karo", 1.2), ("koralle_punkt", 1.0))): ps += kissen((.05 * (i % 2), .04 * (i % 3), -.16 + .46 * i), w, w * .9, .56, D(c), D("creme"), i + 3, .8, 14, Rz(.5 * i))
    ganz("mondstapel", ps, (), None, .6, fest=False)
    ps = [lathe("fs", [(0, -.2), (.06, -.2), (.05, 3.0), (0, 3.0)], lack("creme"), 12), sphere("fk", (0, 0, 3.08), .12, BR(), 12, 8), tuch(lambda u, v: (.06 + u * 1.5, .12 * S(u * 6) * u, 2.0 + v * .9), 14, 8, D("rot_stern"), .02), lathe("fh", [(.0, .02), (.5, -.12), (.46, .06), (.2, .16), (0, .18)], D("gelb_strick"), 20)]; ganz("mondfahne", ps, (), None, .5, fest=False)
# ENDE
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
