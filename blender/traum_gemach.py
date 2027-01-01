"""Gemach der Koenigin rund ums Himmelbett, alles so riesig wie das Bett.  blender -b --python traum_gemach.py -- kissenberg paravent waermflasche hocker"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_figuren import *
from traum_haus import ganz, teil, brett
from traum_tisch import griff, GM
def dreh(ps, m): return [M(p, m) for p in ps]
def kissenberg():
    """ausrangierte Kissen auf einem Haufen, man kann hinaufklettern"""
    ps = []; r = random.Random(4)
    plan = [(0, 0, -.22, 7.4, 6.6, 1.9, 12, 0, 0, "rosa_blume", "gold_satin"), (4.7, 2.0, -.22, 5.2, 4.6, 1.6, -24, 0, 0, "mint_karo", "creme_satin"), (-4.7, 1.3, -.22, 5.0, 4.8, 1.5, 38, 0, 0, "himmel_stern", "gold_satin"), (-.6, 1.0, 1.22, 5.6, 5.0, 1.6, -16, 1, -3, "creme_streif", "rot_satin"),
            (.3, 1.4, 2.28, 4.2, 4.0, 1.4, 27, -3, 2, "lila_punkt", "gold_satin"), (2.5, -3.5, .62, 3.8, 3.4, 1.1, 8, -40, 0, "gelb_karo", "creme_satin"), (-3.3, -3.0, .46, 3.4, 3.2, 1.0, -30, -38, 0, "koralle_punkt", "gold_satin")]
    for i, (x, y, z, w, d, h, a, kx, ky, m, k) in enumerate(plan):
        q = kissen((0, 0, 0), w, d, h, D(m), D(k), 60 + i, 1.1, 24); ps += dreh(q + sum([quaste((sx * w * .475, sy * d * .475, h * .5), .55, D(k), .11) for sx in (-1, 1) for sy in (-1, 1)], []), T(x, y, z) @ Rz(math.radians(a)) @ Rx(math.radians(kx)) @ Ry(math.radians(ky)))
    for o in ps:                                                                           # was tiefer haengt, liegt platt auf dem Boden
        bpy.context.view_layer.update(); w = o.matrix_world.copy(); i = w.inverted()
        for v in o.data.vertices:
            q = w @ v.co
            if q.z < .03: q.z = .03 * math.exp(min(0, q.z)); v.co = i @ q
    fertig("kissenberg", ps, True, (), 2.2, 16, 0.)
def paravent():
    """dreiteiliger Wandschirm, 8.4 m hoch, oben geschwungen; die Fluegel stehen im Zickzack"""
    W = 4.6; ps = []
    for k, (st, we) in enumerate((("nacht_stern", -28), ("creme_blume", 30), ("nacht_stern", -28))):
        t = []; bog = lambda u: 7.2 + (1.0 if k == 1 else .55) * C(u * PI / 2) ** 1.0
        n = 30; rand = [(-W / 2 + .18, .9)] + [((i / n * 2 - 1) * (W / 2 - .18), bog(i / n * 2 - 1)) for i in range(n + 1)] + [(W / 2 - .18, .9)]
        for s in (-1, 1): t += [q_((s * (W / 2 - .18), 0, .28), (.36, .34, 6.95), lack("gelb"), .07), sphere("fu", (s * (W / 2 - .18), 0, .16), .24, lack("rot"), 18, 12)] + knauf((s * (W / 2 - .18), 0, 7.2), .20, GM())
        t += [q_((0, 0, z), (W - .6, .26, .34), lack("gelb"), .05) for z in (.62, 2.35)] + [tube("bo", [(x, 0, z + .02) for x, z in rand[1:-1]], .17, lack("gelb"), 10)]
        # bespannte Flaeche: dicht gereihte Falten, mit Borte
        def fl(u, v): x = (u * 2 - 1) * (W / 2 - .34); z0, z1 = 2.66, bog(u * 2 - 1) - .10; return (x, .055 * S(u * math.tau * 15) * (1 - .25 * v), z0 + (z1 - z0) * v)
        t.append(tuch(fl, 120, 6, D(st), .03)); t.append(q_((0, .03, .96), (W - .7, .10, 1.42), lack("blau"), .03)); t.append(q_((0, -.05, 1.16), (W - 1.3, .10, 1.02), lack("creme"), .05)); t.append(M(stern(.40, .18, 0, .07, D("sterngold")), T(0, -.13, 1.67) @ Rx(PI / 2))); t.append(M(stern(.40, .18, 0, .07, D("sterngold")), T(0, .14, 1.67) @ Rx(-PI / 2)))
        t += [torus("bb", (0, 0, 0), 0.01, .005, D("gold_satin"), 6, 4)] if False else []
        w = math.radians(we); a = Vector((-W * 1.5 * C(math.radians(29)), 0, 0))
        for j in range(k): wj = math.radians((-28, 30, -28)[j]); a += Vector((C(wj), S(wj), 0)) * W
        mi = a + Vector((C(w), S(w), 0)) * W / 2; ps += dreh(t, T(mi.x, mi.y, 0) @ Rz(w))
        if k < 2: e = a + Vector((C(w), S(w), 0)) * W; ps += [lathe("sh", [(0, 0), (.10, 0), (.10, .9), (0, .9)], GM(), 14, (e.x, e.y, z)) for z in (1.5, 5.2)]
    # ein Morgenmantel haengt darueber
    def mantel(u, v): x = (u - .5) * (2.3 + .5 * v) ; y = -.30 - .10 * S(u * 19) * v - .05 * v; return (x, y, 7.95 - v * 4.1 + .10 * C(u * PI * 2))
    def hint(u, v): x = (u - .5) * (2.3 + .3 * v); return (x, .30 + .08 * S(u * 17) * v, 7.95 - v * 2.2 + .10 * C(u * PI * 2))
    def drueb(u, v): x = (u - .5) * 2.3; b = PI * v; return (x, -.30 * C(b), 7.95 + .26 * S(b) + .10 * C(u * PI * 2))
    c = Vector((-W * 1.5 * C(math.radians(29)), 0, 0)); w0, w1 = math.radians(-28), math.radians(30); mi = c + Vector((C(w0), S(w0), 0)) * W + Vector((C(w1), S(w1), 0)) * W / 2; mt = T(mi.x, mi.y, .28) @ Rz(w1)
    ps += dreh([tuch(mantel, 46, 18, D("rosa_satin"), .07), tuch(hint, 46, 10, D("rosa_satin"), .07), tuch(drueb, 46, 8, D("rosa_satin"), .07)] + [tube("sm", [mantel(u, 1) for u in np.linspace(0, 1, 40)], .17, D("wolle"), 9), tube("sk", [drueb(u, .5) for u in np.linspace(.02, .98, 20)], .06, D("gold_satin"), 7)], mt)
    fertig("paravent", ps, True, (), 1.8, 16, 0.)
def waermflasche():
    """Gummi-Waermflasche im Strickbezug, liegt flach, 6.6 m lang, Hals nach +y. Federt."""
    n = 64; v = []; f = []; L_ = 5.0; B_ = 3.7
    def um(a, k): x, y = C(a), S(a); e = 3.6; r = (abs(x) ** e + abs(y) ** e) ** (-1 / e); return (x * r * B_ / 2 * k, y * r * L_ / 2 * k)
    pr = [(.55, 0.), (.90, .05), (1.0, .32), (1.02, .55), (.98, .82), (.86, 1.06), (.62, 1.22), (.32, 1.30), (0.02, 1.32)]
    for k, z in pr:
        for i in range(n): a = math.tau * i / n; x, y = um(a, k); v.append((x, y, z + .035 * S(x * 2.1) * S(y * 1.7) * (z > .9)))
    f = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(pr) - 1) for i in range(n)]; f.append(tuple(range((len(pr) - 1) * n, len(pr) * n)))
    ps = [obj("wf", v, f, D("rot_strick"))]; ps.append(ring_([Vector((*um(math.tau * i / n, 1.03), .56)) for i in range(n)], .10, D("creme_strick"), 8))
    hals = [(0, 2.35, .62), (0, 2.75, .66), (0, 3.15, .70)]; ps += [tube("ha", hals, [.95, .66, .60], D("rot_strick"), 26), tube("kr", [(0, 3.0, .68), (0, 3.42, .72)], [.74, .80], D("creme_strick"), 26), tube("gu", [(0, 3.35, .72), (0, 3.72, .74)], [.50, .46], lack("rot"), 24), tube("sp", [(0, 3.66, .74), (0, 3.90, .75)], [.34, .34], lack("creme"), 20)]
    ps.append(tube("oe", fein([(-.30, 3.9, .75), (-.34, 4.2, .76), (0, 4.42, .77), (.34, 4.2, .76), (.30, 3.9, .75)], [.09] * 5)[0], .09, lack("creme"), 9))
    # aufgesticktes Herz und Bommelkordel
    he = [(.062 * 16 * S(t) ** 3, .062 * (13 * C(t) - 5 * C(2 * t) - 2 * C(3 * t) - C(4 * t)) - .15, 0) for t in np.linspace(0, math.tau, 61)[:-1]]
    def hoch(x, y): k = max(abs(x) / (B_ / 2), abs(y) / (L_ / 2)); return np.interp(k, [0.02, .32, .62, .86, .98], [1.32, 1.30, 1.22, 1.06, .82]) + .035 * S(x * 2.1) * S(y * 1.7)
    o = obj("hz", [(0, -.25, hoch(0, -.25) + .05)] + [(x * q, -.25 + (y + .25) * q, hoch(x * q, -.25 + (y + .25) * q) + .05) for q in (.35, .7, 1.) for x, y, _ in he], [(0, 1 + i, 1 + (i + 1) % 60) for i in range(60)] + [(1 + k * 60 + i, 1 + (k + 1) * 60 + i, 1 + (k + 1) * 60 + (i + 1) % 60, 1 + k * 60 + (i + 1) % 60) for k in range(2) for i in range(60)], D("creme_strick"))
    if sum(p.normal.z for p in o.data.polygons) < 0: [p.flip() for p in o.data.polygons]
    ps += [o, ring_([Vector((x, y, hoch(x, y) + .05)) for x, y, _ in he], .06, D("creme_strick"), 7)]
    for s in (-1, 1): ps += [tube("ko", fein([(s * .62, 2.95, .95), (s * 1.0, 2.9, .9), (s * 1.35, 3.25, .36), (s * 1.30, 3.7, .22)], [.06] * 4)[0], .06, D("creme_strick"), 7), bommel((s * 1.30, 3.85, .30), .30, D("wolle"), 11 + s)]
    fertig("waermflasche", ps, True, (), 1.2, 16, 0.)
def hocker():
    """Polsterhocker mit Fransen"""
    R = 3.0; H_ = 2.9; n = 72; v = []; pr = [(R * .96, .75), (R, .95), (R, 2.0), (R * 1.03, 2.25), (R * 1.02, 2.55), (R * .94, 2.80), (R * .78, 2.95), (R * .5, 3.02), (R * .22, 3.0), (.03, 2.90)]
    for r, z in pr:
        for i in range(n):
            a = math.tau * i / n; k = 1 + (.022 * abs(S(a * 12)) if .9 < z < 2.1 else 0); q = 0
            for j in range(6): b = math.tau * j / 6; q += .16 * math.exp(-((C(a) * r - C(b) * 1.55) ** 2 + (S(a) * r - S(b) * 1.55) ** 2) / .10) if z > 2.8 else 0
            v.append((C(a) * r * k, S(a) * r * k, z - q - (.12 if r < .1 else 0)))
    ps = [obj("ho", v, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(pr) - 1) for i in range(n)] + [tuple(range((len(pr) - 1) * n, len(pr) * n))], D("mint_satin"))]
    ps += [torus("h1", (0, 0, 2.12), R * 1.015, .09, D("gold_satin"), 72, 8), torus("h2", (0, 0, .92), R * .99, .10, D("gold_satin"), 72, 8)] + sum([knopf((C(b) * 1.55, S(b) * 1.55, 2.80), .17, D("gold_satin"), (0, 0, 1)) for b in np.linspace(0, math.tau, 7)[:-1]], [])
    ps += [lathe("bo", [(0, .55), (R * .9, .55), (R * .93, .80), (0, .80)], lack("gelb"), 40)] + [lathe("hf", [(0, 0), (.20, 0), (.30, .10), (.36, .28), (.26, .46), (.40, .62), (0, .62)], lack("gelb"), 22, (C(a) * 2.15, S(a) * 2.15, 0)) for a in (PI / 4, PI * .75, PI * 1.25, PI * 1.75)]
    for i in range(90): a = math.tau * i / 90; ps.append(tube("fr", [(C(a) * R * 1.0, S(a) * R * 1.0, .86), (C(a) * R * 1.015, S(a) * R * 1.015, .58), (C(a) * R * 1.0, S(a) * R * 1.0, .30 + .04 * (i % 2))], [.045, .062, .03], D("gold_satin"), 6))
    fertig("hocker", ps, True, (), 1.6, 16, 0.)
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
