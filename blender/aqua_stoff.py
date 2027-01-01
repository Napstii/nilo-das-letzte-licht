"""Plastik, Gummi, Messing und Ton fuers Aquarialand. Wird von allen aqua_*.py benutzt"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_stoff import *
import aqua_common as ac
A_ = lambda n: mat("a_" + n, (.6, .6, .6), 0, .35)          # harter Kunststoff, Metall, Glas
Q_ = lambda n: mat("q_" + n, (.6, .6, .6), 0, .6)           # Gummi, weicher Kunststoff
ME = lambda: A_("messing")
def grat(pts, r, m): return tube("na", pts, r, m, 7)          # Formnaht
def spritz(c, r, m, d=.012):
    """kleiner runder Angusspunkt, wie an jedem Plastikspielzeug"""
    return M(lathe("sp", [(0, 0), (r, 0), (r, d * .6), (r * .8, d), (0, d)], m, 14), T(*c) @ Rx(PI / 2))
def rohr(pts, r, m, segs=18, flansch=None, innen=None):
    """Rohr mit Flanschringen an den Enden (flansch = Material)"""
    o = [tube("ro", pts, r, m, segs, innen is None)]
    for a, b in ((0, 1), (-1, -2)):
        if flansch: p, q = Vector(pts[a]), Vector(pts[b]); d = (q - p).normalized(); o.append(M(lathe("fl", [(r * .9, 0), (r * 1.22, 0), (r * 1.26, r * .05), (r * 1.26, r * .25), (r * 1.2, r * .3), (r * .98, r * .3)], flansch, 28), Matrix.Translation(p) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4()))
    return o
def sweep(pts, prof, m, zu=False):
    """Profil (Liste 2D) entlang eines waagerecht laufenden Pfads, aufrecht"""
    n, k = len(pts), len(prof); P = [Vector(p) for p in pts]; v = []; f = []
    for i, p in enumerate(P):
        t = (P[(i + 1) % n if zu else min(n - 1, i + 1)] - P[(i - 1) % n if zu else max(0, i - 1)]); t.z = 0; t.normalize(); s = Vector((t.y, -t.x, 0)); v += [p + s * a + Vector((0, 0, b)) for a, b in prof]
    for i in range(n if zu else n - 1):
        for j in range(k): a, b = i * k, ((i + 1) % n) * k; f.append((a + j, a + (j + 1) % k, b + (j + 1) % k, b + j))
    if not zu: f += [tuple(range(k))[::-1], tuple((n - 1) * k + j for j in range(k))]
    return obj("sw", v, f, m)
def haupt(ns):
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); ns[n]()
