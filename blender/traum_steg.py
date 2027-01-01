"""Anleger im Schlummerland: ein riesiges Buegelbrett mit Buegeleisen.  blender -b --python traum_steg.py -- buegelsteg"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_figuren import *
from traum_haus import ganz, teil, brett
from traum_tisch import griff, GM
def dreh(ps, m): return [M(p, m) for p in ps]
L_ = 13.4; B_ = 1.62
def halb(s, k=1.0):
    """halbe Breite: hinten fast eckig, vorn die lange runde Nase"""
    if s < .7: return B_ * k * (1 - (1 - s / .7) ** 2.6) ** (1 / 2.6)
    if s < 7.6: return B_ * k
    t = min(1, (s - 7.6) / (L_ - 7.6)); return B_ * k * max(0, 1 - t ** 2.3) ** .60
def buegeleisen():
    """liegt: Spitze nach +x, Sohle bei z 0; 1.9 m lang"""
    n = 44; ps = []
    def um(k, e=1.0):
        r = []
        for i in range(n):
            a = math.tau * i / n; u = C(a); x = u * .95; h = .52 * (1 - max(0, (u + .25) / 1.25) ** 2.0) ** .8 if u > -.25 else .52 * (1 - max(0, (-u - .25) / .75) ** 5) ** .5; r.append(((x + .06) * k - .06, (1 if S(a) >= 0 else -1) * h * k * e if abs(S(a)) > 1e-6 else 0))
        return r
    def koerper(prof, m):
        v = []; [v.extend([(x, y, z) for x, y in um(k)]) for k, z in prof]; f = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(prof) - 1) for i in range(n)]
        f += [tuple(range(n))[::-1], tuple(range((len(prof) - 1) * n, len(prof) * n))]; return obj("eis", v, f, m)
    ps.append(koerper([(.97, 0), (1.0, .02), (1.0, .09), (.97, .11)], D("weisslack")))
    ps.append(koerper([(.94, .11), (.95, .14), (.94, .30), (.88, .42), (.76, .50), (.55, .54)], lack("rot")))
    ps += [ring_([Vector((x, y, .125)) for x, y in um(.965)], .020, GM(), 7)]
    # Griff, Waehlrad, Kabeltuelle
    gr = fein([(-.66, 0, .46), (-.74, 0, .74), (-.52, 0, .95), (0, 0, 1.00), (.36, 0, .88), (.50, 0, .50)], [.095, .10, .115, .12, .11, .095]); ps.append(tube("hg", gr[0], gr[1], lack("dunkel"), 16))
    ps += [lathe("rad", [(0, 0), (.20, 0), (.20, .05), (.17, .08), (0, .08)], lack("creme"), 28, (-.06, 0, .53)), lathe("ra2", [(0, 0), (.05, 0), (.05, .06), (0, .07)], GM(), 14, (-.06, 0, .60))]
    return ps
def buegelsteg():
    """13.4 m lang, 3.2 m breit; Landseite bei y 0, Nase nach -y, Oberkante .44 ueber dem Boden"""
    ps = []; st = [0.] + [.7 * (i / 9) ** 1.8 for i in range(1, 10)] + list(np.linspace(.95, 7.6, 24)) + [7.6 + (L_ - 7.6) * (1 - (1 - i / 26) ** 1.7) for i in range(1, 27)]; n = 48; v = []
    def quer(hw, a, h0, h1, k): x, z = C(a), S(a); e = 6.; r = (abs(x) ** e + abs(z) ** e) ** (-1 / e); return x * r * hw * k, h0 + (z * r * .5 + .5) * (h1 - h0)
    for s in st:
        hw = max(halb(s), .012)
        for i in range(n): x, z = quer(hw, math.tau * i / n, .10, .40, 1.0); v.append((x, -s, z + (.045 * (1 - (x / hw) ** 4) + .012 * S(s * 2.3) * S(x * 2.1) if z > .3 else 0) * min(1, hw / .5)))
    f = [(j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n) for j in range(len(st) - 1) for i in range(n)] + [tuple(range(n)), tuple(range((len(st) - 1) * n, len(st) * n))[::-1]]
    o = obj("bezug", v, f, D("himmel_blume")); ps.append(o)
    if sum(p.normal.z * p.area for p in o.data.polygons if p.center.z > .35) < 0: [p.flip() for p in o.data.polygons]
    rand = [(halb(s) + .01, -s) for s in st[1:-1]] + [(0, -L_ - .01)] + [(-halb(s) - .01, -s) for s in st[1:-1]][::-1] + [(0, .01)]
    ps += [ring_([Vector((x, y, .385)) for x, y in rand], .045, D("rot_satin"), 8), ring_([Vector((x, y, .13)) for x, y in rand], .060, D("creme_strick"), 8)]
    # Traggestell darunter
    pl = [(x * .86, y * .97 - .2, z) for z in (-.02, .11) for x, y in rand]; m = len(rand); ps.append(obj("pl", pl, [tuple(range(m)), tuple(range(m, 2 * m))[::-1]] + [(i, i + m, (i + 1) % m + m, (i + 1) % m) for i in range(m)], lack("creme")))
    if sum(p.normal.z * p.area for p in ps[-1].data.polygons if p.center.z > .1) < 0: [p.flip() for p in ps[-1].data.polygons]
    for s in (-1, 1):
        ps += [tube("la", [(s * 1.02, -2.9, -.08), (s * 1.02, -7.0, -4.5)], .115, lack("blau"), 14), tube("lb", [(s * .74, -10.4, -.08), (s * .74, -4.6, -4.5)], .115, lack("blau"), 14)]
        ps += [lathe("gl", [(0, 0), (.17, 0), (.17, .10), (.10, .15), (0, .15)], GM(), 18, (0, 0, 0))] and [M(lathe("gl", [(0, 0), (.20, 0), (.20, .12), (.12, .18), (0, .18)], GM(), 18, (0, 0, 0)), T(s * 1.10, -6.0, -3.43) @ Ry(s * PI / 2))]
    ps += [tube("q", [(-1.2, y, z), (1.2, y, z)], .085, lack("blau"), 12) for y, z in ((-2.9, -.10), (-6.8, -4.28), (-4.85, -4.31))] + [tube("q2", [(-.95, -10.4, -.10), (.95, -10.4, -.10)], .085, lack("blau"), 12), tube("ac", [(-1.12, -6.0, -3.43), (1.12, -6.0, -3.43)], .075, GM(), 12)]
    # Geschirrtuch als Auftritt
    def tt(u, v):
        x = (u - .5) * 2.5; s = -1.25 + v * 3.1; z = .035 if s < -1.1 else float(np.interp(s, [-1.1, .05, .35, 2.0], [.035, .40, .452, .470])); return (x + .05 * S(v * 9), -s, z + .010 * S(u * 23 + v * 4) * (s < -.2))
    ps += [tuch(tt, 30, 34, D("rot_karo"), .035)]; ps += [tube("fr", [((i / 21 - .5) * 2.46, 1.25, .035), ((i / 21 - .5) * 2.46 + .02 * S(i * 3), 1.44, .022)], .018, D("creme_strick"), 5) for i in range(22)]
    # Buegeleisen steht hochkant als Poller, das Tau liegt um den Griff
    e = buegeleisen(); tau = D("wolle"); e += [torus("tau", (-.02 + k * .14 - .2, 0, .985 - .02 * k), .155, .050, tau, 20, 8, rot=(0, PI / 2, 0)) for k in range(3)] if False else [M(torus("tau", (0, 0, 0), .165, .050, tau, 22, 9), T(-.26 + k * .105, 0, .985) @ Ry(PI / 2 + .12 * (k - 1))) for k in range(3)]
    e += [tube("ende", *fein([(-.05, .16, .98), (.02, .34, .90), (-.30, .46, .70), (-.72, .50, .52), (-.90, .62, .44), (-.915, .95, .30), (-.915, 1.06, -.05), (-.915, .72, -.20)], [.05] * 8), tau, 8)]
    ps += dreh(e, T(-.55, -11.2, .44 + .935) @ Rz(math.radians(200)) @ Ry(-PI / 2))
    fertig("buegelsteg", ps, True, (), 1.8, 16, -99.)
gruppe = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["buegelsteg"]
for g_ in gruppe: globals()[g_](); print("fertig", g_)
