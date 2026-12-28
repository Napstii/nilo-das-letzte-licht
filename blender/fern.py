"""Alles, was draussen auf dem Wasser und am Himmel lebt: Aufziehwal, Badeente, Papierboot, Ballon, Boje, Fisch, Drachen, ferne Inseln."""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from env import M, leafblobs, big_button
from suess import done, at, Z
S, C, PI = math.sin, math.cos, math.pi
def wal():
    n, m = 40, 24; v, f = [], []; blue, cr, tin, red = M("bblue"), mat("n_cream", (.8, .72, .56)), M("tin"), M("bred")
    for i in range(n + 1):
        t = i / n; y = -3.2 + 7.2 * t; r = 1.75 * math.sin(PI * min(1, t * 1.05 + .06) ** .62) ** .75 * (1 - .15 * t) + .05; zc = .35 + .9 * max(0, t - .55) ** 1.6 * 2.2
        for j in range(m): a = math.tau * j / m; v.append((S(a) * r, y, zc + C(a) * r * .86))
    for i in range(n): f += [[i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j] for j in range(m)]
    f += [list(range(m))[::-1], [n * m + j for j in range(m)]]; b = obj("b", v, f, blue); weld(b); b.data.materials.append(cr)
    for p in b.data.polygons: p.material_index = 1 if p.center.z < .35 + .9 * max(0, (p.center.y + 3.2) / 7.2 - .55) ** 1.6 * 2.2 - .55 else 0
    ps = [b, tube("s", [(S(a) * 1.79 * .98, -.2, .35 + C(a) * 1.79 * .86) for a in np_lin(0, math.tau, 40)], .03, M("brass"), 6)]
    for s in (-1, 1): ps += [sphere("e", (s * 1.42, -1.75, .75), .17, M("ink"), 14, 10), torus("er", (s * 1.42, -1.75, .75), .21, .05, M("brass"), 20, 8, Euler((0, PI / 2, .25 * s))), at(sphere("fl", (0, 0, 0), (1.05, .42, .10), blue, 20, 10), (s * 2.1, -.5, -.1), Euler((0, s * .35, s * .4)))]
    ps += [tube("k", [(0, .3, 1.7), (0, .3, 2.35)], .07, tin, 10)] + [torus("kw", (s * .24, .3, 2.45), .19, .055, tin, 20, 8, Euler((PI / 2, 0, 0))) for s in (-1, 1)]; o = join(ps, "leib")
    fl = join([at(sphere("f", (0, 0, 0), (1.0, .5, .09), blue, 22, 10), (s * .75, .35, 0), Euler((0, 0, s * .55))) for s in (-1, 1)], "fluke"); bake_ao(o, [fl], dist=.8); wear(o); bake_ao(fl, dist=.5); wear(fl); fl.location = (0, 3.85, 1.25); export("wal", [o, fl])
def np_lin(a, b, n): return [a + (b - a) * i / (n - 1) for i in range(n)]
def ente():
    y, r = M("mustard"), M("bred"); b = sphere("b", (0, 0, .35), (.62, .85, .52), y, 32, 22)
    for v in b.data.vertices: t = max(0, v.co.y - .25); v.co.z += t * t * 1.1
    ps = [b, sphere("h", (0, -.52, 1.05), (.42, .42, .40), y, 28, 20), at(sphere("sn", (0, 0, 0), (.20, .24, .07), r, 18, 10), (0, -.95, 1.0), Euler((.1, 0, 0)))] + [q for s in (-1, 1) for q in (sphere("e", (s * .20, -.86, 1.16), (.06, .04, .07), M("ink"), 12, 8), at(sphere("fl", (0, 0, 0), (.10, .44, .26), y, 18, 12), (s * .60, .12, .48), Euler((-.25, 0, s * .15))))]
    done("ente", ps, False, None, .6)
def papierboot():
    v = [(-.0, -1.5, .9), (0, 1.5, .9), (-.55, 0, 0), (.55, 0, 0), (0, -.75, 0), (0, .75, 0), (-.62, 0, .62), (.62, 0, .62), (0, 0, 1.55), (0, -.42, .45), (0, .42, .45)]; f = [[0, 4, 2, 6], [0, 7, 3, 4], [1, 6, 2, 5], [1, 5, 3, 7], [4, 3, 5, 2], [9, 7, 8], [9, 8, 6], [10, 8, 7], [10, 6, 8]]
    o = obj("p", v, f, M("paper"), False); mod(o, "SOLIDIFY", thickness=.025); o.data.shade_flat(); done("papierboot", [o, tube("li", [(-.30, -.55, .47), (-.45, -.2, .40)], .012, M("bblue"), 5)], False, None, .5)
def ballon():
    n, m = 48, 30; v, f = [], []
    for j in range(m + 1):
        t = j / m; r = 3.1 * (math.sin(PI * (t ** .72) * .955 + .045 * PI)) ** .9 if t < 1 else 0; z = 2.6 + 7.4 * t
        for k in range(n): a = math.tau * k / n; q = r * (1 + .035 * abs(S(a * 6))) ; v.append((C(a) * q, S(a) * q, z))
    mi = []
    for j in range(m):
        for k in range(n): f.append([j * n + k, j * n + (k + 1) % n, (j + 1) * n + (k + 1) % n, (j + 1) * n + k]); mi.append((k // 4) % 3 if j % 30 < 26 else 1)
    o = obj("h", v, f, M("cloth")); [o.data.materials.append(q) for q in (M("bred"), M("mustard"))]; [setattr(p, "material_index", i) for p, i in zip(o.data.polygons, mi)]; weld(o)
    ps = [o, box("k", (0, 0, .45), (1.15, 1.15, .95), M("wood"), .08), torus("r", (0, 0, .95), .72, .07, M("wood"), 24, 8)] + [tube("s", [(x * .5, y * .5, .95), (x * .75, y * .75, 2.75)], .02, M("thread"), 5) for x in (-1, 1) for y in (-1, 1)] + [sphere("sa", (x * .65, y * .3, .35), (.13, .13, .22), M("cloth"), 10, 8) for x in (-1, 1) for y in (-1, 1)]; done("ballon", ps, False, None, 1.2)
def boje():
    r, w, i = M("bred"), mat("n_cream", (.8, .72, .56)), M("iron"); ps = [lathe("b", [(0, -.5), (.7, -.4), (.95, 0), (.9, .3), (.55, .42), (0, .45)], r, 32), torus("t", (0, 0, .05), .95, .10, w, 32, 10)] + [tube("s", [(C(a) * .5, S(a) * .5, .4), (C(a) * .20, S(a) * .20, 1.9)], .04, i, 6) for a in np_lin(0, math.tau, 5)[:-1]] + [torus("tr", (0, 0, 1.2), .36, .025, i, 20, 6), lathe("d", [(0, 2.35), (.24, 2.3), (.26, 2.2), (0, 2.2)][::-1], r, 20)]; g = lathe("glas", [(0, 1.88), (.17, 1.9), (.18, 2.2), (0, 2.2)], M("glass"), 16); done("boje", ps, False, None, .6, extra=(g,))
def fisch():
    b = sphere("b", (0, 0, 0), (.09, .30, .15), M("tin"), 18, 12); ps = [b, obj("s", [(0, .26, 0), (0, .48, .17), (0, .42, 0), (0, .48, -.15)], [[0, 1, 2], [0, 2, 3]], M("bred")), obj("r", [(0, -.05, .13), (0, .10, .27), (0, .16, .11)], [[0, 1, 2]], M("bred"))] + [sphere("e", (s * .075, -.18, .04), .025, M("ink"), 8, 6) for s in (-1, 1)]; [mod(q, "SOLIDIFY", thickness=.015) for q in ps[1:3]]; done("fisch", ps, False, None, .3)
def drachen():
    v = [(0, 0, 1.5), (.95, 0, .55), (0, 0, -1.2), (-.95, 0, .55), (0, -.06, .5)]; o = obj("d", v, [[0, 4, 1], [1, 4, 2], [2, 4, 3], [3, 4, 0]], M("bred"), False); o.data.materials.append(M("mustard")); [setattr(p, "material_index", i % 2) for i, p in enumerate(o.data.polygons)]; mod(o, "SOLIDIFY", thickness=.03); ps = [o, tube("st", [(0, .04, 1.5), (0, .04, -1.2)], .03, M("wood"), 6), tube("sq", [(-.95, .04, .55), (.95, .04, .55)], .03, M("wood"), 6)] + [sphere("e", (s * .27, -.10, .65), (.09, .03, .11), M("ink"), 10, 8) for s in (-1, 1)]; done("drachen", ps, False, None, .3)
def ferninseln():
    for i, (rx, ry, h) in enumerate(((22, 15, 17), (30, 18, 11), (13, 11, 24))):
        n = 64; v, f = [(0, 0, h)], []; pr = [(.18, .97), (.36, .86), (.50, .74), (.60, .55), (.70, .42), (.82, .22), (.93, .10), (1., 0.), (1.05, -.12)]; s = Vector((i * 7.7, 2, 4))
        for r, z in pr:
            for k in range(n): a = math.tau * k / n; w = 1 + .32 * noise.noise(Vector((C(a) * 1.4, S(a) * 1.4, i * 3))); q = Vector((C(a) * r * rx * w, S(a) * r * ry * w, z * h)); q.z += noise.fractal(q * .16 + s, 1, 2.1, 3) * h * .13 * min(1, z * 4); v.append(q)
        for k in range(n): f.append([0, 1 + k, 1 + (k + 1) % n]); f += [[1 + j * n + k, 1 + (j + 1) * n + k, 1 + (j + 1) * n + (k + 1) % n, 1 + j * n + (k + 1) % n] for j in range(len(pr) - 1)]
        o = obj("i", v, f, M("island")); 
        if o.data.polygons[0].normal.z < 0: o.data.flip_normals()
        bake_ao(o, ground=0., dist=6., mask=lambda q: (1. if q.co.z < h * .05 else 0, 0)); r = random.Random(i + 2); cr = [((0, 0, 0), 1)]; b = []
        for k in range(13 if i < 2 else 7):
            a, q = r.random() * math.tau, r.uniform(.05, .5); b.append(((C(a) * q * rx, S(a) * q * ry, h * (1.0 - q * .62) + .8), r.uniform(1.6, 2.8)))
        lf = leafblobs(b, 9, 1.35, i); 
        o.name = f"ferninsel{i}"; ex = [o, lf]
        if i == 0: t = join([lathe("t", [(1.5, 0), (1.0, 6)], M("white"), 20), lathe("d", [(1.35, 6), (1.2, 6.4), (0, 8)], M("red"), 20), lathe("rr", [(1.32, 2), (1.18, 3.6)], M("red"), 20)], "turmchen"); bake_ao(t, dist=2); t.data.transform(Matrix.Translation((rx * .62, 0, h * .30))); ex.append(t)
        export(f"ferninsel{i}", ex); [bpy.data.objects.remove(x) for x in ex]
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
