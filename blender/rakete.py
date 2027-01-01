"""Der Leuchtturm als Rakete: Triebwerk, Flossen, Startplatte, Baustelle, Steuerraum.  blender -b --python rakete.py -- triebwerk flosse ...
Der Turm ist unten 4.0 breit (Radius) und wird je Meter Hoehe 0.055 schmaler; Ursprung aller Turmteile ist die Turmmitte am Boden"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
import bmesh
from aqua_burg import stueck, schneide
from zirkus import schrift
from cyber_figuren import rb
from traum_teile import fein
ROT = lambda: mat("p_rot", (.6, .05, .03), 0, .35); WEI = lambda: mat("p_weiss", (.9, .88, .82), 0, .4); EIS = lambda: mat("m_iron", (.1, .1, .12), .8, .5); MES = lambda: mat("n_brass", (.8, .52, .2), 1., .3); KUP = lambda: mat("y_kupfer", (.75, .36, .2), 1., .3); HOL = lambda: mat("p_wood", (.7, .46, .25), 0, .42); SCH = lambda: mat("t_black", (.03, .03, .04), 0, .5); NAV = lambda: mat("p_navy", (.04, .085, .19), 0, .36); ZIE = lambda: mat("m_brick", (.5, .4, .34), 0, .9); STA = lambda: mat("n_steel", (.5, .5, .52), 1., .35); GELB = lambda: mat("p_gelb", (.9, .6, .1), 0, .4); CRE = lambda: mat("p_creme", (.9, .84, .7), 0, .4)
def bild(w, h, y, stoff, X):
    """Bild, liegt in der Ebene x/z und schaut nach -y"""
    o = obj("bi", [(-w / 2, y, -h / 2), (w / 2, y, -h / 2), (w / 2, y, h / 2), (-w / 2, y, h / 2)], [(0, 1, 2, 3)], mat(stoff), False); l = o.data.uv_layers.new(name="Fest")
    for p in o.data.loops: l.data[p.index].uv = [(0, 1), (1, 1), (1, 0), (0, 0)][p.vertex_index] if KIPP else [(.002, .002), (.998, .002), (.998, .998), (.002, .998)][p.vertex_index]
    return M(o, X)
KIPP = False
def wand(z): return 4.0 - .055 * z
def form(pts, d, m, b=.05, segs=3, ecken=()):
    """Umriss (r, z) als Platte der Dicke d, steht in der Ebene x = r, y quer"""
    n = len(pts); a = sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n)); q = pts if a > 0 else pts[::-1]
    o = obj("fo", [(r, -d / 2, z) for r, z in q] + [(r, d / 2, z) for r, z in q], [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)], m, False)
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); mod(o, "BEVEL", width=b, segments=segs, limit_method="ANGLE", angle_limit=.9); return o
def bo(p0, p1, p2, n=10): return [tuple((1 - t) ** 2 * np.array(p0) + 2 * t * (1 - t) * np.array(p1) + t * t * np.array(p2)) for t in np.linspace(0, 1, n)]
def nieten(R, z, n, r=.07, m=None, ab=0.): return [M(sphere("ni", (0, 0, 0), (r, r, r * .55), m or STA(), 12, 7), Rz(math.tau * i / n + ab) @ T(R, 0, z) @ Ry(PI / 2)) for i in range(n)]
def duese(r0, r1, h, z):
    """Glocke aus Kupfer, innen schwarz, mit Ringen"""
    w = [(r0 + (r1 - r0) * (t ** .62), -h * t) for t in np.linspace(0, 1, 14)]; k = r1 * .05
    o = [lathe("gl", [(a - k, b) for a, b in w][::-1] + [(a, b) for a, b in w] + [(0, .02)], KUP(), 48), lathe("in", [(a - k * 1.15, b + .01) for a, b in w][::-1] + [(0, -.02)], SCH(), 48), torus("rd", (0, 0, -h), r1 - k * .5, k * .9, MES(), 48, 10)]
    for t in (.16, .34, .54, .76): o.append(torus("rg", (0, 0, -h * t), r0 + (r1 - r0) * t ** .62 + k * .1, k * .55, MES(), 48, 8))
    return [M(x, T(0, 0, z)) for x in o]
def triebwerk():
    """haengt unter dem Turm, sonst unsichtbar im Boden"""
    ps = [lathe("pl", [(0, -1.0), (4.9, -1.0), (5.15, -.78), (5.25, -.45), (0, -.45)], EIS(), 72), torus("kr", (0, 0, -.98), 4.9, .10, MES(), 72, 10), lathe("st", [(0, -1.55), (1.15, -1.55), (1.5, -1.0), (0, -1.0)], STA(), 48)]
    ps += [M(sphere("ni", (0, 0, 0), (.09, .09, .05), STA(), 12, 7), Rz(math.tau * i / 36) @ T(4.45, 0, -1.01)) for i in range(36)]
    ps += duese(.62, 1.75, 2.5, -1.5)
    for i in range(4):
        a = math.tau * i / 4 + PI / 4; X = T(3.1 * C(a), 3.1 * S(a), 0); ps += [M(x, X) for x in duese(.30, .82, 1.45, -1.28)] + [M(lathe("fl", [(0, -1.32), (.42, -1.32), (.55, -1.0), (0, -1.0)], STA(), 30), X)]
        for d in (-.34, .34): ps.append(tube("le", fein([(.75 * C(a + d), .75 * S(a + d), -1.3), (1.5 * C(a + d * .8), 1.5 * S(a + d * .8), -1.62), (2.3 * C(a + d * .5), 2.3 * S(a + d * .5), -1.55), (2.75 * C(a + d * .25), 2.75 * S(a + d * .25), -1.22)], [.09] * 4, 5)[0], .085, KUP(), 14))
    for i in range(8): a = math.tau * i / 8 + PI / 8; ps.append(M(rb((0, 0, 0), (1.5, .16, .22), EIS(), .03), Rz(a) @ T(4.0, 0, -1.2)))
    fertig("turm_triebwerk", ps, False, [], 1.6, 16, None)
def flosse_(ab=0.):
    """rote Blechflosse mit weissem Streifen, Gummifuss und Nieten; x zeigt vom Turm weg"""
    i0, i1 = (wand(2.4) - .42, 2.4), (wand(9.6) - .42, 9.6)
    um = [i1, (wand(9.6) + .10, 9.75)] + bo((wand(9.4) + .12, 9.6), (4.9, 7.6), (6.1, 4.4), 12) + bo((6.1, 4.4), (6.95, 2.3), (7.05, .55), 9)[1:] + [(6.45, .50)] + bo((6.4, .9), (6.1, 2.3), (5.0, 2.55), 9) + [i0]
    ps = [form(um, .34, ROT(), .11, 4)]
    def st(a, b): return [(r, z) for r, z in [(wand(a) + .02, a), (wand(b) + .02, b)]]
    # Streifen folgt der Aussenkante
    k0 = bo((wand(9.4) + .12, 9.6), (4.9, 7.6), (6.1, 4.4), 12)[2:] + bo((6.1, 4.4), (6.95, 2.3), (7.05, .55), 9)[1:7]; inn = [(r - .78, z - .22) for r, z in k0]; aus = [(r - .36, z - .10) for r, z in k0]
    for s in (-1, 1): ps.append(M(form(aus + inn[::-1], .03, WEI(), .008, 1), T(0, s * .172, 0)))
    for s in (-1, 1):
        for r, z in [(r - .17, z - .05) for r, z in bo((wand(9.0) + .3, 9.0), (4.9, 7.6), (6.1, 4.4), 9)[1:] + bo((6.1, 4.4), (6.95, 2.3), (7.05, .55), 6)[1:5]]: ps.append(M(sphere("ni", (0, 0, 0), (.052, .052, .030), MES(), 12, 7), T(r, s * .17, z) @ Rx(PI / 2)))
    ps += [lathe("fu", [(0, 0), (.50, 0), (.56, .05), (.56, .16), (.46, .24), (.30, .30), (.26, .62), (0, .62)], SCH(), 36, (6.75, 0, 0)), lathe("fr", [(.28, .28), (.36, .30), (.36, .42), (.28, .44)], MES(), 36, (6.75, 0, 0))]
    return ps
def flosse(): fertig("turm_flosse", flosse_(), False, [box("fl%d-colonly" % i, ((a + b) / 2, 0, (c + d) / 2), (b - a, .36, d - c), ROT(), 0) for i, (a, b, c, d) in enumerate(((6.1, 7.2, 0, 2.6), (3.6, 6.6, 2.4, 5.2), (3.4, 5.1, 5.2, 8.6)))], 1.2, 18, None)
def schlitz():
    """Rahmen, durch den die Flosse aus der Turmwand faehrt"""
    nei = math.atan(.055); z0, z1 = 2.1, 9.95; L = z1 - z0; X = T(wand((z0 + z1) / 2) + .02, 0, (z0 + z1) / 2) @ Ry(-nei)
    ps = [M(rb((0, 0, -L / 2), (.10, .50, L), SCH(), .01), X)] + [M(rb((.05, s * .33, -L / 2 - .10), (.16, .18, L + .20), EIS(), .03), X) for s in (-1, 1)] + [M(rb((.06, 0, z), (.20, .88, .20), EIS(), .04), X) for z in (-L / 2 - .14, L / 2 - .05)]
    ps += [M(sphere("ni", (0, 0, 0), (.05, .05, .03), MES(), 12, 7), X @ T(.13, s * .33, -L / 2 + .25 + i * (L - .5) / 9) @ Ry(PI / 2)) for s in (-1, 1) for i in range(10)]
    fertig("turm_schlitz", ps, False, [], .5, 18, None)
def startplatte():
    """liegt unter dem Turm, man sieht sie erst, wenn er abhebt"""
    ps = [lathe("pl", [(0, -1.2), (6.2, -1.2), (6.3, -.05), (6.15, .08), (0, .08)], EIS(), 80), torus("rg", (0, 0, .08), 5.75, .09, GELB(), 80, 8)]
    for i in range(24): a = math.tau * i / 24; ps.append(M(rb((0, 0, .075), (.55, .26, .02), GELB() if i % 2 else SCH(), .004), Rz(a) @ T(5.35, 0, 0)))
    for x, y, r in [(0, 0, 1.95)] + [(3.1 * C(a), 3.1 * S(a), 1.0) for a in np.arange(4) * PI / 2 + PI / 4]: ps += [lathe("lo", [(0, .082), (r, .082), (r, .088), (0, .088)], SCH(), 48, (x, y, 0)), torus("lr", (x, y, .09), r, .07, STA(), 48, 8)]
    fertig("startplatte", ps, False, [lathe("pl-colonly", [(0, -.6), (6.25, -.6), (6.15, .08), (0, .08)], EIS(), 40)], .5, 12, None)
def leiter(h, b=.42, m=None): return [rb((s * b / 2, 0, 0), (.06, .05, h), m or HOL(), .014) for s in (-1, 1)] + [tube("sp", [(-b / 2, 0, z), (b / 2, 0, z)], .020, m or HOL(), 10) for z in np.arange(.28, h - .1, .30)]
def brett_(c, s, m=None): return rb(c, s, m or HOL(), .012)
def geruest():
    """Holzgeruest in drei Stockwerken, steht an der Turmwand (Wand bei -y): mit Leitern, Flaschenzug, Farbeimern"""
    ps = []; r = np.random.default_rng(5); H = [2.5, 5.0, 7.5]; B, D = 4.6, 1.35
    for x in (-B / 2, 0, B / 2):
        for y in (-D / 2, D / 2): z = {(0, -1): .43, (1, -1): .36, (0, 1): .12, (1, 1): .0}[(int(x != 0), int(np.sign(y)))]; ps += [tube("mast", [(x, y, z), (x + r.uniform(-.02, .02), y, 4.4), (x, y, 8.5 if y > 0 else 7.9)], .065, HOL(), 12), lathe("ft", [(0, 0), (.13, 0), (.13, .05), (0, .05)], EIS(), 18, (x, y, z))]                     # innen stehen die Masten auf dem Steinsockel
    for z in H:
        for y in (-D / 2, D / 2): ps.append(tube("ri", [(-B / 2 - .25, y, z - .10), (B / 2 + .25, y, z - .10)], .052, HOL(), 10))
        for x in (-B / 2, 0, B / 2): ps.append(tube("qu", [(x, -D / 2 - .2, z - .02), (x, D / 2 + .2, z - .02)], .048, HOL(), 10))
        for i in range(5):
            if z == H[1] and i == 4: continue
            y = -D / 2 + .13 + i * .275; ps.append(M(brett_((0, 0, 0), (B + .5 + r.uniform(-.12, .12), .25, .055)), T(r.uniform(-.06, .06), y, z + .03) @ Rz(r.uniform(-.008, .008))))
        for q in (.55, 1.0): ps.append(tube("gel", [(-B / 2 - .2, D / 2 + .07, z + q), (B / 2 + .2, D / 2 + .07, z + q)], .038, HOL(), 10))
        for x in (-B / 2, 0, B / 2):
            for y in (-D / 2, D / 2): ps.append(torus("se", (x, y, z - .07), .078, .020, mat("t_thread"), 18, 6)); ps.append(torus("se", (x, y, z - .11), .078, .020, mat("t_thread"), 18, 6))
    for a, b in (((-B / 2, D / 2 + .05, .2), (0, D / 2 + .05, 2.3)), ((B / 2, D / 2 + .05, 2.7), (0, D / 2 + .05, 4.8)), ((-B / 2, D / 2 + .05, 5.2), (0, D / 2 + .05, 7.3))): ps.append(tube("kr", [a, b], .040, HOL(), 10))
    for k, (x, z0) in enumerate(((1.55, 0), (-1.5, 2.56), (1.5, 5.06))): ps += [M(q, T(x, D / 2 + .30 if k == 0 else .25, z0) @ Rx(.13 if k == 0 else .0)) for q in leiter(3.3)]
    ps += [tube("au", [(-B / 2, -.1, 8.1), (-B / 2, 1.9, 8.35)], .055, HOL(), 10), torus("ro", (-B / 2, 1.75, 8.10), .15, .045, EIS(), 24, 10, Euler((0, PI / 2, 0))), tube("sl", [(-B / 2, 1.90, 8.1), (-B / 2, 1.90, 1.52)], .018, mat("t_thread"), 7), tube("sl", [(-B / 2, 1.60, 8.1), (-B / 2, .75, 2.65)], .018, mat("t_thread"), 7)]
    ei = lathe("ei", [(0, 0), (.19, 0), (.26, .40), (.245, .40), (.18, .03), (0, .03)], STA(), 30); ps += [M(ei, T(-B / 2, 1.90, 1.05)), tube("hk", [(-B / 2 + .25, 1.90, 1.44), (-B / 2 + .12, 1.90, 1.56), (-B / 2, 1.90, 1.60), (-B / 2 - .12, 1.90, 1.56), (-B / 2 - .25, 1.90, 1.44)], .012, EIS(), 7)]
    for x, y, z, m in ((-1.9, .2, 2.56, ROT()), (.9, -.2, 5.06, WEI())): ps += [lathe("fe", [(0, 0), (.15, 0), (.155, .02), (.155, .27), (.165, .285), (.14, .285), (.14, .24), (0, .24)], STA(), 28, (x, y, z)), lathe("fa", [(0, .241), (.139, .241), (.139, .246), (0, .246)], m, 28, (x, y, z)), tube("pi", [(x + .03, y, z + .18), (x + .24, y + .02, z + .46)], [.022, .016], HOL(), 10), rb((x - .01, y, z + .18), (.07, .03, .10), m, .01)]
    ps += [rb((-.6, .15, 7.56), (.62, .30, .24), ROT(), .02), tube("gr", [(-.8, .15, 7.80), (-.8, .15, 7.92), (-.4, .15, 7.92), (-.4, .15, 7.80)], .018, EIS(), 8)]
    col = [box("g%d-colonly" % i, (0, 0, z + .0), (B + .5, D + .1, .12), HOL(), 0) for i, z in enumerate(H)] + [box("p%d-colonly" % (i * 2 + j), (x, y, 3.9), (.16, .16, 7.8), HOL(), 0) for i, x in enumerate((-B / 2, 0, B / 2)) for j, y in enumerate((-D / 2, D / 2))] + [box("gel%d-colonly" % i, (0, D / 2 + .07, z + .55), (B + .4, .08, 1.0), HOL(), 0) for i, z in enumerate(H)]
    fertig("geruest", ps, False, col, .8, 14, 0.)
def bock():
    """zwei Saegeboecke, darauf liegt die vierte Flosse und wartet"""
    ps = []
    for x in (-1.9, 1.9):
        ps.append(rb((x, 0, .78), (.14, 1.9, .12), HOL(), .015))
        for y in (-.75, .75):
            for s in (-1, 1): ps.append(M(rb((0, 0, 0), (.08, .09, .86), HOL(), .012), T(x + s * .30, y, 0) @ Ry(-s * .32)))
            ps.append(rb((x, y, .30), (.56, .05, .08), HOL(), .01))
    f = [M(o, T(-4.9, -4.6, 1.07) @ Matrix([(0, 0, 1, 0), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)])) for o in flosse_()]                     # Laenge laeuft quer ueber beide Boecke
    fertig("flosse_bock", ps + f, False, [box("fb%d-colonly" % i, ((a + b) / 2, (c + d) / 2, .62), (b - a, d - c, 1.24), HOL(), 0) for i, (a, b, c, d) in enumerate(((-2.4, 1, -1.2, 1.9), (1, 4.8, -1.5, .5), (-4.9, -2.4, .6, 2.7)))], .8, 14, 0.)
def tank():
    """grosser Blechtank auf einer Holzwiege, Schlauch liegt daneben aufgerollt"""
    R = 1.05; L = 3.4; prof = [(0, -L / 2 - .42)] + [(R * S(t), -L / 2 - .42 * C(t)) for t in np.linspace(.25, PI / 2, 7)] + [(R, -L / 2 + .5), (R, L / 2 - .5)] + [(R * C(t), L / 2 + .42 * S(t)) for t in np.linspace(0, PI / 2 - .25, 7)] + [(0, L / 2 + .42)]
    X = T(0, 0, R + .42) @ Ry(PI / 2); ps = [M(lathe("ta", prof, WEI(), 56), X)]
    for z in (-1.28, 1.28): ps += [M(lathe("ba", [(R - .01, z - .10), (R + .035, z - .09), (R + .035, z + .09), (R - .01, z + .10)], ROT(), 56), X)] + [M(x, X) for x in nieten(R + .03, z, 20, .034, MES())]
    for x in (-1.25, 1.25):
        ps += [form([(1.15 * s, .0) for s in (-1, 1)] + [(1.15, .30)] + [(1.02 * S(t), R + .42 - 1.02 * C(t)) for t in np.linspace(.95, -.95, 14)] + [(-1.15, .30)], .24, HOL(), .02, 2)]; M(ps[-1], T(x, 0, 0) @ Rz(PI / 2))
    ps += [lathe("st", [(.0, 0), (.24, 0), (.24, .16), (.30, .18), (.30, .26), (0, .30)], MES(), 32, (.45, 0, 2 * R + .40)), M(torus("ra", (0, 0, 0), .22, .030, ROT(), 30, 9), T(-.55, 0, 2 * R + .72)), tube("sp", [(-.55, 0, 2 * R + .38), (-.55, 0, 2 * R + .72)], .035, STA(), 12)] + [tube("s2", [(-.55 - .2 * C(a), -.2 * S(a), 2 * R + .72), (-.55 + .2 * C(a), .2 * S(a), 2 * R + .72)], .015, ROT(), 8) for a in (0, PI / 3, 2 * PI / 3)]
    ps.append(M(schrift("LICHT", 1.15, ROT(), .02, .004, "Bungee"), T(0, -R - .012, R + .30)))
    sp = [(-2.5 + (.42 + .028 * i / 18) * C(i * math.tau / 18), -1.5 + (.42 + .028 * i / 18) * S(i * math.tau / 18), .06 + .0052 * i) for i in range(70)]; ps.append(tube("schl", sp + [(-1.95, -1.2, .30), (-1.9, -.7, .40), (-1.95, -.2, .9), (-1.95, 0, R + .42)], .050, SCH(), 10)); ps.append(M(lathe("an", [(0, -.12), (.14, -.12), (.14, .10), (0, .10)], MES(), 24), T(-2.02, 0, R + .42) @ Ry(PI / 2)))
    fertig("lichttank", ps, False, [box("ta-colonly", (0, 0, 1.25), (4.1, 2.1, 2.5), WEI(), 0)], .9, 16, 0.)
def werkzeug():
    """Holzkiste mit Werkzeug, Riesenschrauben, Zahnrad, Schraubenschluessel"""
    ps = []
    for s in (-1, 1): ps += [rb((0, s * .30, .0), (1.1, .05, .34), ROT(), .012), rb((s * .53, 0, .0), (.05, .60, .34 if s > 0 else .34), ROT(), .012)]
    ps += [rb((0, 0, 0), (1.06, .60, .05), ROT(), .01), tube("gr", [(-.53, 0, .30), (-.53, 0, .62), (.53, 0, .62), (.53, 0, .30)], .026, HOL(), 10)]
    ps += [M(x, T(-.22, .05, .12) @ Ry(.35) @ Rx(-.2)) for x in (rb((0, 0, 0), (.035, .045, .60), HOL(), .012), rb((0, 0, .58), (.24, .09, .09), EIS(), .02))]
    ps += [M(x, T(.20, -.02, .10) @ Ry(-.42) @ Rx(.12)) for x in (rb((0, 0, 0), (.05, .018, .55), STA(), .008), torus("ma", (0, 0, .62), .075, .024, STA(), 20, 8, Euler((PI / 2, 0, 0))))]
    ps.append(M(lathe("sd", [(0, 0), (.045, 0), (.05, .22), (.03, .25), (.012, .26), (.012, .55), (0, .56)], GELB(), 18), T(.02, .12, .15) @ Ry(.1)))
    for i, (x, y, w) in enumerate(((1.15, .15, .4), (1.45, -.30, 1.9), (.95, -.55, 2.9))):                                       # Schrauben so gross wie Nilos Arm
        g = [lathe("ko", [(0, 0), (.13, 0), (.13, .10), (.10, .13), (0, .13)], MES(), 6), lathe("sc", [(0, .12)] + [(.060 + .012 * (j % 2), .13 + j * .018) for j in range(24)] + [(.03, .58), (0, .60)], MES(), 20)]; ps += [M(q, T(x, y, .075 if i else .08) @ Rz(w) @ Ry(PI / 2 - .08)) for q in g]
    za = [(.40 * C(a) * k, .40 * S(a) * k) for i in range(14) for a, k in ((math.tau * (i + .0) / 14, 1.), (math.tau * (i + .30) / 14, 1.), (math.tau * (i + .40) / 14, 1.16), (math.tau * (i + .62) / 14, 1.16), (math.tau * (i + .72) / 14, 1.))]
    ra = form(za, .12, KUP(), .012, 2); na = M(lathe("na", [(0, -.10), (.11, -.10), (.11, .10), (0, .10)], STA(), 24), Rx(PI / 2)); ps += [M(x, T(-1.02, -.12, .455) @ Rz(.5) @ Rx(-.24) @ Ry(.1)) for x in (ra, na)]
    w = [M(x, T(.1, -.95, .035) @ Rz(.35) @ Rx(-PI / 2)) for x in (rb((0, 0, -.55), (.13, .05, 1.1), STA(), .02), torus("wr", (0, 0, .66), .15, .05, STA(), 26, 8, Euler((PI / 2, 0, 0))), rb((-.13, 0, -.80), (.08, .05, .28), STA(), .02), rb((.13, 0, -.80), (.08, .05, .28), STA(), .02), rb((0, 0, -.60), (.34, .05, .12), STA(), .02))]; ps += w
    fertig("werkzeug", ps, False, [box("wz-colonly", (0, 0, .24), (1.15, .66, .48), ROT(), 0)], .4, 18, 0.)
def plan():
    """Zeichenbrett mit Miras Bauplan"""
    ps = []; X = T(0, 0, 1.02) @ Rx(-.32)
    ps += [M(rb((0, .03, -.62), (1.9, .05, 1.28), HOL(), .012), X)]; ps.append(bild(1.72, 1.10, -.006, "a_bauplan", X @ T(0, 0, .02)))
    for x in (-.80, .80): ps.append(M(sphere("zw", (x, -.008, .51), (.022, .014, .022), ROT(), 14, 9), X))
    ps += [M(rb((0, -.03, -.66), (1.9, .11, .045), HOL(), .01), X), M(tube("bl", [(-.3, -.05, -.60), (.0, -.05, -.60)], .014, GELB(), 8), X)]
    for s in (-1, 1): ps.append(tube("be", [(s * .74, -.245, 0), (s * .60, .345, 1.78)], [.032, .026], HOL(), 10))
    ps += [tube("bh", [(0, 1.05, 0), (0, .335, 1.66)], [.032, .026], HOL(), 10), tube("qs", [(-.70, -.06, .55), (.70, -.06, .55)], .020, HOL(), 9), tube("qh", [(-.61, .30, 1.66), (.61, .30, 1.66)], .024, HOL(), 9)]
    fertig("bauplan", ps, False, [box("bp-colonly", (0, .25, .95), (1.8, 1.1, 1.9), HOL(), 0)], .5, 20, 0.)
# ---------------------------------------------------------------- Steuerraum
RA = 3.9
def uhr(r, m=None, t=.6, rot=7):
    """Rundinstrument, zeigt nach +z"""
    ps = [lathe("zi", [(0, 0), (r * 1.12, 0), (r * 1.12, .05), (r * 1.02, .065), (r * .97, .045), (0, .045)], MES(), 40), lathe("zb", [(0, .045), (r * .96, .045), (r * .96, .048), (0, .048)], CRE(), 36)]
    ps += [M(rb((0, 0, 0), (r * .05, r * .17, .004), ROT() if i > rot else SCH(), 0), Rz(2.2 - i * .44) @ T(0, r * .78, .048)) for i in range(11)] + [M(rb((0, r * .30, 0), (r * .075, r * .75, .006), ROT(), .002), T(0, 0, .054) @ Rz(t)), sphere("zn", (0, 0, .056), (r * .11, r * .11, .016), SCH(), 16, 8)]; return ps
def steuerraum():
    """runder Kellerraum unter dem Turm. Tuer bei +y (dort fehlt die Wand), Steuerpult bei -y"""
    ps = []; H = 4.3; n = 64; lu = .245                                                                                    # halber Winkel der Tueroeffnung
    def bogenwand(r0, r1, z0, z1, a0, a1, m, k=56): aa = np.linspace(a0, a1, k); v = [(r * C(a), r * S(a), z) for a in aa for r, z in ((r0, z0), (r0, z1), (r1, z1), (r1, z0))]; f = [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(k - 1) for j in range(4)] + [(0, 1, 2, 3)[::-1], tuple((k - 1) * 4 + j for j in range(4))]; o = obj("wa", v, f, m, False); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); return o
    ps += [bogenwand(RA, RA + .5, 0, H, PI / 2 + lu, PI / 2 - lu + math.tau, ZIE()), bogenwand(RA, RA + .5, 2.35, H, PI / 2 - lu, PI / 2 + lu, ZIE(), 8)]
    ps += [bogenwand(RA - .07, RA + .02, 0, 1.15, PI / 2 + lu + .02, PI / 2 - lu - .02 + math.tau, mat("m_wood")), bogenwand(RA - .11, RA + .02, 1.15, 1.25, PI / 2 + lu + .02, PI / 2 - lu - .02 + math.tau, HOL()), bogenwand(RA - .11, RA + .02, 0, .16, PI / 2 + lu + .02, PI / 2 - lu - .02 + math.tau, HOL())]
    for i in range(34): a = PI / 2 + lu + .1 + (math.tau - 2 * lu - .2) * i / 33; ps.append(M(rb((0, 0, .16), (.04, .07, 1.0), HOL(), .008), Rz(a) @ T(RA - .07, 0, 0)))
    for s in (-1, 1): ps.append(M(rb((0, 0, 0), (.34, .16, 2.42), HOL(), .025), Rz(PI / 2 + s * (lu + .010)) @ T(RA + .02, 0, 0)))
    ps.append(rb((0, RA * C(lu) + .03, 2.34), (2.2, .34, .18), HOL(), .025))
    # Dielen und Kupferleiste im Boden
    for i in range(27): x = -3.9 + i * .30; L = 2 * math.sqrt(max(0, (RA + .25) ** 2 - x * x)); ps.append(rb((x, 0, -.08), (.292, L, .08), mat("m_wood"), .006))
    ps += [torus("kl", (0, -.6, .004), 1.28, .022, MES(), 56, 6), lathe("fl", [(RA + .2, -.10), (RA + 1.9, -.10), (RA + 1.9, 0), (RA + .2, 0)], ZIE(), 12, (0, 0, 0))]; fl = ps.pop(); bpy.data.objects.remove(fl)
    ps.append(rb((0, RA + 1.55, -.09), (2.6, 2.9, .09), ZIE(), .01))
    for q in (-1, 1): ps.append(rb((q * 1.24, RA + 2.72, -.05), (.30, 5.1, 5.4), ZIE(), .01))
    for i in range(9): ps.append(rb((0, RA + 2.55 + i * .30, i * .27), (2.3, .34, .27), ZIE(), .018))
    ps += [rb((0, RA + 1.3, 2.62), (2.6, 2.3, .22), ZIE(), .01), M(rb((0, 0, 0), (2.6, 3.6, .22), ZIE(), .01), T(0, RA + 3.9, 3.72) @ Rx(.72)), rb((0, RA + 5.3, 0), (2.8, .2, 5.6), ZIE(), .01)]
    for q in (-1, 1): ps.append(tube("ha", [(q * 1.02, RA + 2.3, .95), (q * 1.02, RA + 5.0, 3.38)], .035, HOL(), 10))
    ps += [lathe("la", [(0, 0), (.13, 0), (.10, .07), (.04, .11), (0, .12)], MES(), 20, (0, RA + 1.5, 2.50)), sphere("lk", (0, RA + 1.5, 2.44), .095, mat("o_birne", (1., .78, .42), 0, .35, 2.), 18, 12)]
    # Decke: Balkenstern mit Nachthimmel dahinter
    ps.append(lathe("de", [(0, H + .9), (1.6, H + .78), (3.0, H + .42), (RA + .1, H - .02), (RA + .1, H + 1.1), (0, H + 1.1)], NAV(), 56))
    for i in range(8): a = math.tau * i / 8 + PI / 8; P = [(RA + .02, H - .18), (3.0, H + .22), (1.6, H + .58), (.3, H + .74)]; ps.append(tube("ba", fein([(r * C(a), r * S(a), z) for r, z in P], [.10, .10, .09, .09], 4)[0], .095, HOL(), 12))
    ps.append(lathe("kn", [(0, H + .46), (.22, H + .50), (.34, H + .62), (.30, H + .84), (0, H + .86)], MES(), 32)); r = np.random.default_rng(3)
    for i in range(70):
        a = r.uniform(0, math.tau); q = r.uniform(.5, 3.6); z = np.interp(q, [0, 1.6, 3.0, RA], [H + .9, H + .78, H + .42, H - .02]) - .012; g = r.uniform(.018, .045); ps.append(sphere("sn", (q * C(a), q * S(a), z), (g, g, g * .4), mat("a_sternlicht", (1., .85, .5), 0, .4, 2.), 8, 5))
    # Steuerpult im Halbkreis
    a0, a1 = -PI / 2 - 1.05, -PI / 2 + 1.05; ps += [bogenwand(2.45, 3.05, .10, .88, a0, a1, ROT(), 30), bogenwand(2.38, 3.10, 0, .12, a0, a1, SCH(), 30), bogenwand(2.36, 3.12, .86, .94, a0, a1, HOL(), 30)]
    k = 30; aa = np.linspace(a0, a1, k); Q = [(2.50, .93), (3.08, 1.34), (3.08, .93)]; v = [(rr * C(a), rr * S(a), z) for a in aa for rr, z in Q]; f = [(i * 3 + j, i * 3 + (j + 1) % 3, i * 3 + 3 + (j + 1) % 3, i * 3 + 3 + j) for i in range(k - 1) for j in range(3)] + [(2, 1, 0), tuple((k - 1) * 3 + j for j in range(3))]; o = obj("pu", v, f, CRE(), False); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); ps.append(o)
    nei = math.atan2(.41, .58); 
    # Blick des Steuernden geht nach aussen: Instrumente liegen auf der Schraege, oben ist aussen
    def auf(a, u, o): return M(o, T(0, 0, 0) @ Rz(a - PI / 2) @ T(0, 2.79 + u * C(nei), 1.137 + u * S(nei)) @ Rx(nei))
    for w, t, rr in ((-.86, .9, .17), (-.52, -.5, .17), (.52, 1.4, .17), (.86, .2, .17)): ps += [auf(-PI / 2 + w, .06, o) for o in uhr(rr, None, t)]
    for w in np.linspace(-1.0, 1.0, 19): ps.append(auf(-PI / 2 + w, -.25, lathe("kn", [(0, 0), (.030, 0), (.034, .02), (.026, .045), (0, .05)], [ROT(), GELB(), MES()][int(abs(w) * 9.5) % 3], 16)))
    for i, w in enumerate((-.29, -.22, .22, .29)): ps += [auf(-PI / 2 + w, .10, o) for o in (rb((0, 0, 0), (.09, .20, .02), SCH(), .006), tube("sh", [(0, 0, .02), (0, .05 if i % 2 else -.05, .12)], .012, STA(), 10), sphere("sk", (0, .055 if i % 2 else -.055, .13), .026, [ROT(), WEI()][i % 2], 14, 9))]
    ps += [auf(-PI / 2, -.02, o) for o in (rb((0, 0, 0), (.44, .46, .03), SCH(), .012), rb((0, 0, .025), (.07, .38, .008), EIS(), .002))]                       # Platz fuer den Starthebel
    ps.append(auf(-PI / 2, .262, M(rb((0, 0, 0), (.42, .012, .11), MES(), .008), Rx(-nei) @ T(0, .02, -.03))))
    ps.append(auf(-PI / 2, .262, M(schrift("START", .085, ROT(), .004, .001, "Bungee"), Rx(-nei) @ T(0, .010, .025))))
    # Schemel vor dem Pult, damit auch Kleine an den Hebel kommen
    ps += [rb((0, -1.98, .30), (.95, .56, .07), HOL(), .018)] + [M(rb((0, 0, 0), (.07, .07, .32), HOL(), .012), T(x * .38, -1.98 + y * .20, 0) @ Ry(x * .10)) for x in (-1, 1) for y in (-1, 1)] + [rb((0, -1.98, .12), (.72, .05, .06), HOL(), .01)]
    for w in (-1.12, 1.12): a = -PI / 2 + w; ps += [tube("ro", fein([(2.75 * C(a), 2.75 * S(a), .2), (2.95 * C(a + w * .06), 2.95 * S(a + w * .06), .5), (3.6 * C(a + w * .10), 3.6 * S(a + w * .10), .8), (3.72 * C(a + w * .10), 3.72 * S(a + w * .10), 1.6), (3.72 * C(a + w * .10), 3.72 * S(a + w * .10), 3.6), (3.4 * C(a + w * .10), 3.4 * S(a + w * .10), 4.3)], [.09] * 6, 5)[0], .085, KUP(), 16)]
    # Steuerrad auf seinem Fuss, leicht rechts
    X = T(-1.05, -1.42, 0) @ Rz(-.42); ps += [M(o, X) for o in (lathe("fu", [(0, 0), (.30, 0), (.30, .05), (.16, .12), (.10, .30), (.09, .95), (.14, 1.05), (.14, 1.18), (0, 1.22)], HOL(), 32), lathe("fm", [(.10, .28), (.125, .30), (.125, .36), (.10, .38)], MES(), 32))]
    Y = X @ T(0, .20, 1.10) @ Rx(-PI / 2 - .18); ps += [M(o, Y) for o in [torus("ra", (0, 0, 0), .46, .040, HOL(), 48, 12), torus("ri", (0, 0, .034), .46, .012, MES(), 48, 6), lathe("nb", [(0, -.10), (.10, -.10), (.11, .04), (.07, .07), (0, .08)], MES(), 28), tube("ac", [(0, 0, -.2), (0, 0, 0)], .04, STA(), 12)] + [M(tube("sp", [(0, .06, 0), (0, .46, 0), (0, .52, 0), (0, .60, 0), (0, .68, 0)], [.022, .026, .020, .030, .022], HOL(), 12), Rz(math.tau * i / 8)) for i in range(8)]]
    # Gemaelde der Insel und Sternkarte an der Wand, leicht nach vorn geneigt
    def rahmen(a, z, w, h, stoff, m, nr): X = Rz(a - PI / 2) @ T(0, RA - .16, z) @ Rx(.05); return [bild(w, h, -.018, stoff, X), M(rb((0, .02, -h / 2), (w, .05, h), HOL(), .01), X)] + [M(rb((s * (w / 2 + .05), .0, -h / 2 - .11), (.13, .10, h + .22), m, .025), X) for s in (-1, 1)] + [M(rb((0, .0, z_), (w + .2, .105, .13), m, .025), X) for z_ in (-h / 2 - .11, h / 2 - .02)]
    ps += rahmen(-PI / 2 + .98, 2.55, 1.5, 1.05, "a_inselbild", MES(), "i"); ps += rahmen(-PI / 2, 2.72, 1.9, 1.30, "a_sternkarte", HOL(), "s")
    # Regal mit Buechern, Helm-Lampe, alter Sessel
    a = PI + .15; X = Rz(a - PI / 2) @ T(0, RA - .30, 0) @ Rz(PI); ps += [M(rb((s * .62, 0, 0), (.06, .36, 2.3), HOL(), .012), X) for s in (-1, 1)] + [M(rb((0, 0, z), (1.24, .36, .05), HOL(), .008), X) for z in (.18, .72, 1.26, 1.80, 2.26)]
    for z in (.23, .77, 1.31, 1.85):
        x = -.55
        while x < (.50 if z != 1.31 else .1): b = r.uniform(.045, .10); h = r.uniform(.26, .40); ps.append(M(rb((x + b / 2, -.02, 0), (b - .004, .24, h), [ROT(), NAV(), mat("p_gruen"), CRE(), mat("p_wood")][r.integers(5)], .006), X @ T(0, 0, z) @ Ry(r.uniform(-.03, .03)))); x += b
    ps += [M(o, X @ T(.36, -.02, 1.31)) for o in (sphere("gl", (0, 0, .22), .15, NAV(), 28, 18), torus("gr", (0, 0, .22), .175, .010, MES(), 32, 6, Euler((PI / 2, .4, 0))), lathe("gf", [(0, 0), (.10, 0), (.03, .04), (.02, .08), (0, .08)], MES(), 20))]
    X = T(1.75, .55, 0) @ Rz(-2.35); le = mat("n_boot", (.48, .10, .045), 0, .34); ps += [M(o, X) for o in [rb((0, 0, .34), (.84, .74, .20), le, .08, 4), M(rb((0, 0, 0), (.84, .20, .95), le, .09, 4), T(0, .34, .42) @ Rx(-.16)), lathe("ss", [(0, 0), (.34, 0), (.34, .05), (.07, .08), (.06, .36), (0, .36)], EIS(), 28)] + [rb((s * .42, .02, .44), (.13, .62, .20), le, .06, 4) for s in (-1, 1)]]
    fertig("steuerraum", ps, False, [], .9, 12, None)
def steuertuer():
    """Stueck Ziegelwand, das zur Seite faehrt"""
    lu = .245; k = 10; aa = np.linspace(PI / 2 - lu + .004, PI / 2 + lu - .004, k); v = [(r * C(a), r * S(a), z) for a in aa for r, z in ((RA + .03, .01), (RA + .03, 2.33), (RA + .47, 2.33), (RA + .47, .01))]; f = [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(k - 1) for j in range(4)] + [(3, 2, 1, 0), tuple((k - 1) * 4 + j for j in range(4))]
    o = obj("tu", v, f, ZIE(), False); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); fertig("steuerraum_tuer", [o], False, [], .5, 16, None)
def starthebel():
    """grosser Messinghebel mit rotem Knauf, Ursprung ist das Gelenk"""
    ps = [tube("st", [(0, 0, 0), (0, 0, .52)], [.032, .026], MES(), 16), sphere("kn", (0, 0, .58), (.085, .085, .085), ROT(), 28, 20), lathe("kr", [(0, .46), (.045, .46), (.060, .49), (.045, .52), (0, .52)], MES(), 24), M(lathe("ge", [(0, -.09), (.075, -.09), (.075, .09), (0, .09)], STA(), 26), Ry(PI / 2))]
    ps += [rb((0, -.035, .18), (.10, .02, .16), SCH(), .006), rb((0, -.046, .20), (.06, .006, .12), ROT(), .002)]; fertig("starthebel", ps, False, [], .4, 20, None)
haupt(globals())
