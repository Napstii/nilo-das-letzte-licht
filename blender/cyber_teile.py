"""Baukasten fuer die Bin-Bin-Insel: Kaesten, Neon, Bildschirme, Dachkram, Bauteile"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zirkus_neu import *
YC = {"schwarz": (.022, .024, .034), "weiss": (.8, .82, .86), "grau": (.2, .22, .27), "hell": (.46, .5, .58), "blau": (.025, .11, .52), "tief": (.018, .034, .115), "pink": (.8, .045, .28), "tuerkis": (.015, .46, .5), "gelb": (.92, .56, .03), "orange": (.9, .22, .025), "gruen": (.05, .46, .14), "violett": (.23, .055, .52), "rot": (.68, .035, .035), "platine": (.008, .105, .07), "creme": (.8, .72, .55), "braun": (.24, .12, .05), "haut": (.8, .52, .34)}
NC = {"pink": (1., .02, .4), "tuerkis": (0., .72, 1.), "gelb": (1., .62, .02), "gruen": (0., 1., .3), "orange": (1., .26, 0.), "violett": (.42, .04, 1.), "rot": (1., .02, .03), "weiss": (.75, .88, 1.), "blau": (.02, .16, 1.)}
def Y(n): return mat("y_" + n, YC.get(n, (.6, .6, .65)), .9 if n in ("alu", "dunkel", "kupfer", "goldkontakt") else 0, .35)
def NE(n): return mat("neon_" + n, NC[n], 0, .2, 2.)
def HO(n): return mat("holo_" + n, NC[n], 0, .2, 1.)
def FA(n): return mat("fassade_" + n, (.05, .06, .1), .2, .4)
LED = lambda: mat("led", (.05, 1., .4), 0, .2, 1.)
GLAS = lambda: mat("y_glas", (.5, .8, 1.), 0, .05)
GUM = lambda: mat("y_gummi", (.02, .02, .02), 0, .8)
def q_(c, s, m, bev=.04):
    """Kasten mit gebrochenen Kanten und glatten Flaechen; c = Mitte unten"""
    x, y, z = s[0] / 2, s[1] / 2, s[2]; b = min(bev, x * .9, y * .9, z * .45); cx, cy, cz = c
    if b <= 0: v = [(-x, -y, 0), (x, -y, 0), (x, y, 0), (-x, y, 0), (-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)]; f = [[0, 3, 2, 1], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]
    else:
        R_ = lambda a, b_, z_: [(-a, -b_, z_), (a, -b_, z_), (a, b_, z_), (-a, b_, z_)]
        E = lambda z_, i: [(-x + (b if i else 0), -y + b * (0 if i else 1), z_)]
        o8 = lambda z_: [(-x + b, -y, z_), (x - b, -y, z_), (x, -y + b, z_), (x, y - b, z_), (x - b, y, z_), (-x + b, y, z_), (-x, y - b, z_), (-x, -y + b, z_)]
        v = R_(x - b, y - b, 0) + o8(b) + o8(z - b) + R_(x - b, y - b, z); f = [[0, 3, 2, 1], [20, 21, 22, 23]] + [[4 + i, 4 + (i + 1) % 8, 12 + (i + 1) % 8, 12 + i] for i in range(8)]
        for u, o, flip in ((0, 4, True), (20, 12, False)):
            for i in range(4): a, b2 = o + 2 * i, o + 2 * i + 1; n = (i + 1) % 4; q = [u + i, u + n, b2, a]; t = [u + n, o + (2 * i + 2) % 8, b2]; f += [q if flip else q[::-1], t if flip else t[::-1]]
    return obj("q", [(a + cx, b_ + cy, c_ + cz) for a, b_, c_ in v], f, m, False)
def streben(pts, r, m, segs=6): return tube("s", pts, r, m, segs)
def neon(pts, c, r=.05, segs=6): return tube("n", pts, r, NE(c), segs)
def rahmen(x, y, z, c, r=.05, cx=0, cy=0): return neon([(cx - x, cy - y, z), (cx + x, cy - y, z), (cx + x, cy + y, z), (cx - x, cy + y, z), (cx - x, cy - y, z)], c, r)
_sn = [0]
def schirm(w, h, p, yaw=0., kipp=0., rand="schwarz", dick=.18, art="schirm"):
    """Bildschirm; schaut bei yaw = 0 nach vorn (-y). Das Bild behaelt seine Form: ist die Flaeche breiter als das Bild, laeuft dessen Rand weiter. Gibt (Rahmenteile, Bildflaeche) zurueck. p = Mitte"""
    M_ = T(*p) @ Rz(yaw) @ Rx(kipp); a, b = w / 2, h / 2; f = w / h / {"schirm": 1., "schirm_breit": 2., "schirm_druck": 4.}[art]; u, v = max(0., f - 1) / 2, max(0., 1 / f - 1) / 2; o = obj("schirm", [(-a, -.02, -b), (a, -.02, -b), (a, -.02, b), (-a, -.02, b)], [[0, 1, 2, 3]], mat(art, (.1, .4, .6), 0, .2, 1.), False, [(-u, -v), (1 + u, -v), (1 + u, 1 + v), (-u, 1 + v)]); M(o, M_); e = .10 if w > 2 else .05
    ps = [q_((0, dick / 2 + .0, -b - e), (w + 2 * e, dick, h + 2 * e), Y(rand), .03)]
    ps += [q_((s * (a + e / 2), -.03, -b - e), (e, .1, h + 2 * e), Y(rand), .02) for s in (-1, 1)] + [q_((0, -.03, s * (b + e / 2) - e / 2), (w, .1, e), Y(rand), .02) for s in (-1, 1)]; return [M(q, M_) for q in ps], o
def aus(name, ps, schirme=(), col=True, ground=0., dist=1.2, rays=14, extra=(), lampen=None):
    """Haupt-Netz, Bildschirme als eigene Netze schirm0, schirm1, ..., dazu bewegliche Teile"""
    ps = [p for q in ps for p in (q if isinstance(q, list) else [q])]; o = join(ps, name); bake_ao(o, extra, ground=ground, dist=dist, rays=rays); wear(o); out = [o]
    for q in extra: bake_ao(q, [o], dist=dist, rays=rays); wear(q); out.append(q)
    for i, s in enumerate(schirme):
        s.name = s.data.name = "schirm%d" % i; ca = s.data.color_attributes.new("Color", "BYTE_COLOR", "POINT"); ca.data.foreach_set("color", [1.] * len(s.data.vertices) * 4); out.append(s)
    if lampen: out.append(join(lampen, "lampen"))
    o.name = name + ("-col" if col else ""); export(name, out); [bpy.data.objects.remove(q) for q in out]
def luefter(p, r, n=7, c="schwarz"):
    """Dachluefter, liegend"""
    x, y, z = p; ps = [q_((x, y, z), (2 * r + .3, 2 * r + .3, .35), Y("grau"), .05), lathe("lk", [(r * .98, .35), (r * .98, .36), (r * .92, .37), (r * .92, .2), (0, .2)], Y("schwarz"), 24, p), lathe("ln", [(0, .30), (r * .28, .30), (r * .24, .36), (0, .37)], Y(c), 14, p)]
    for i in range(n): a = math.tau * i / n; ps.append(M(obj("fl", [(r * .22, -.06 * r, .24), (r * .88, -.22 * r, .22), (r * .88, .16 * r, .33), (r * .22, .10 * r, .33)], [[0, 1, 2, 3]], Y(c), False), T(x, y, z) @ Rz(a)))
    ps += [streben([(x - r, y, z + .37), (x + r, y, z + .37)], .022, Y("alu"), 5), streben([(x, y - r, z + .37), (x, y + r, z + .37)], .022, Y("alu"), 5), torus("lr", (x, y, z + .37), r * .6, .02, Y("alu"), 20, 5)]; return ps
def antenne(p, h, c="rot"): x, y, z = p; return [lathe("a", [(0, 0), (.22, 0), (.18, .15), (.05, .25), (.035, h), (0, h)], Y("alu"), 8, p), sphere("ab", (x, y, z + h + .06), .09, NE(c), 8, 6)] + [streben([(x - .35 * k, y, z + h * (.92 - .16 * i)), (x + .35 * k, y, z + h * (.92 - .16 * i))], .02, Y("alu"), 5) for i, k in enumerate((.6, .8, 1.))]
def schuessel(p, r, yaw=0.): return [M(q, T(*p) @ Rz(yaw) @ T(0, 0, r * .9) @ Rx(-.9)) for q in (lathe("sc", [(0, 0), (r * .4, .05 * r), (r * .75, .20 * r), (r, .42 * r), (r * .97, .44 * r), (r * .72, .24 * r), (0, .06 * r)], Y("weiss"), 22), tube("sa", [(0, 0, .05 * r), (0, 0, .7 * r)], .03, Y("dunkel"), 6), sphere("sk", (0, 0, .74 * r), .07, NE("rot"), 8, 6))] + [streben([p, (p[0], p[1], p[2] + r * .9)], .06, Y("dunkel"), 8)]
def chip(p, w, d, h, pins=6, c="schwarz", m2="goldkontakt", schrift_=None):
    """Baustein mit Beinchen"""
    x, y, z = p; ps = [q_((x, y, z + .10), (w, d, h - .10), Y(c), .07), lathe("nk", [(0, h + .001), (min(w, d) * .06, h + .001), (min(w, d) * .06, h + .012), (0, h + .012)], Y("grau"), 12, (x - w * .38, y - d * .34, z))]
    for s in (-1, 1):
        for i in range(pins): u = (i - (pins - 1) / 2) * w / pins; b = w / pins * .42; ps.append(obj("pi", [(x + u + e * b / 2, y + s * k, z + zz) for e in (-1, 1) for k, zz in ((d / 2 - .02, h * .52), (d / 2 + h * .35, h * .52), (d / 2 + h * .5, .05), (d / 2 + h * .85, .05), (d / 2 + h * .85, 0.), (d / 2 + h * .42, 0.), (d / 2 + h * .29, h * .44), (d / 2 - .02, h * .44))], [list(range(8))[::-1] if s < 0 else list(range(8)), list(range(8, 16)) if s < 0 else list(range(8, 16))[::-1]] + [[k, (k + 1) % 8, (k + 1) % 8 + 8, k + 8] if s < 0 else [k + 8, (k + 1) % 8 + 8, (k + 1) % 8, k] for k in range(8)], Y(m2), False))
    return ps
def dachkram(x0, x1, y0, y1, z, seed, n=6, frei=()):
    """Klimageraete, Kisten, Rohre, Antennen; frei = Rechtecke, die leer bleiben"""
    r = random.Random(seed); ps = []; bel = [*frei]
    for i in range(n * 4):
        if n <= 0: break
        a = r.choice("LLKKRAAS"); g = {"L": 1.0, "K": .7, "R": .9, "A": .35, "S": .8}[a]; x, y = r.uniform(x0 + g, x1 - g), r.uniform(y0 + g, y1 - g)
        if any(b[0] - g < x < b[2] + g and b[1] - g < y < b[3] + g for b in bel): continue
        bel.append((x - g, y - g, x + g, y + g)); n -= 1
        if a == "L": ps += luefter((x, y, z), g * .8, 7, r.choice(("tuerkis", "orange", "schwarz")))
        elif a == "K": h = r.uniform(.5, 1.1); ps += [q_((x, y, z), (1.2, .8, h), Y(r.choice(("grau", "tief", "violett"))), .05)] + [q_((x - .4 + .2 * k, y - .41, z + h * .55), (.09, .03, .09), LED(), 0) for k in range(4)] + [q_((x, y, z + h), (.9, .5, .06), Y("dunkel"), .02)]
        elif a == "R": ps += [tube("ro", [(x - .8, y, z), (x - .8, y, z + .5), (x - .6, y, z + .7), (x + .6, y, z + .7), (x + .8, y, z + .5), (x + .8, y, z)], .13, Y("kupfer"), 9)]
        elif a == "A": ps += antenne((x, y, z), r.uniform(1.8, 3.4), r.choice(("rot", "tuerkis", "pink")))
        else: ps += schuessel((x, y, z), .8, r.uniform(0, 6))
    return ps
def turm(b, t, h, fa, x=0., y=0., z=0., sims=8., ecke="dunkel", bruest=.35, neon_=None, fuss=0.):
    """Haus: Fassade, Eckpfeiler, Gesimse, Brüstung. Oberseite der Dachflaeche bei z + h"""
    ps = [q_((x, y, z), (b, t, h), FA(fa), 0), q_((x, y, z + h - .02), (b - .3, t - .3, .04), Y("grau"), 0)]
    ps += [q_((x + sx * (b / 2 - .02), y + sy * (t / 2 - .02), z), (.42, .42, h), Y(ecke), .06) for sx in (-1, 1) for sy in (-1, 1)]
    zz = list(np.arange(sims, h - 1, sims)); ps += [w for q in zz for w in ring4(b + .36, t + .36, .26, x, y, z + q, ecke)] + [w for w in ring4(b + .5, t + .5, bruest + .3, x, y, z + h - .3, ecke, .34)]
    if neon_: ps += [rahmen(b / 2 + .27, t / 2 + .27, z + q + .13, neon_, .045, x, y) for q in zz + [h - .08]]
    return ps
def ring4(b, t, h, x, y, z, m, d=.30): return [q_((x + s * (b / 2 - d / 2), y, z), (d, t, h), Y(m), .04) for s in (-1, 1)] + [q_((x, y + s * (t / 2 - d / 2), z), (b - 2 * d + .02, d, h), Y(m), .04) for s in (-1, 1)]
def tuer(x, y, z, b=1.8, h=2.6, c="tuerkis", yaw=0.):
    M_ = T(x, y, z) @ Rz(yaw); ps = [q_((0, .02, 0), (b, .12, h), Y("schwarz"), .03), q_((0, -.05, .06), (.04, .04, h - .1), Y("dunkel"), 0), q_((0, -.55, h + .12), (b + .9, 1.2, .16), Y("dunkel"), .04), neon([(-b / 2 - .08, -.09, 0), (-b / 2 - .08, -.09, h + .05), (b / 2 + .08, -.09, h + .05), (b / 2 + .08, -.09, 0)], c, .045), neon([(-b / 2 - .4, -1.13, h + .2), (b / 2 + .4, -1.13, h + .2)], c, .04)] + [q_((s * b * .25, -.05, .3), (b * .34, .04, h - .6), GLAS(), 0) for s in (-1, 1)]
    return [M(q, M_) for q in ps]
