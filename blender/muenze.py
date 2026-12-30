"""Die rote Sammelmuenze: gepraegtes Messing, rot emailliert, mit Nilos Laterne auf beiden Seiten.  blender -b --python muenze.py -- muenze_rot"""
import math, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zirkus_neu import M, T, Rx, Ry
from lib import mat, lathe, tube, sphere, torus, box, join, bake_ao, export, reset, obj, apply
from mathutils import Matrix, Euler
PI = math.pi; C, S = math.cos, math.sin
def muenze_rot():
    g, r = mat("m_gold", (.95, .62, .16), 1., .24), mat("muenze_email", (.72, .02, .03), 0, .18)
    # Koerper liegt in der xy-Ebene und wird am Ende aufgestellt; Praegung geht durch, also beidseitig gleich
    k = lathe("k", [(0, -.024), (.205, -.024), (.214, -.030), (.219, -.042), (.232, -.050), (.252, -.050), (.266, -.040), (.270, -.022), (.270, .022), (.266, .040), (.252, .050), (.232, .050), (.219, .042), (.214, .030), (.205, .024), (0, .024)], g, 72)
    ps = [k, lathe("e", [(0, -.031), (.196, -.031), (.2055, -.0275), (.2055, .0275), (.196, .031), (0, .031)], r, 72)]
    for i in range(48): a = math.tau * i / 48; ps.append(box("ri", (C(a) * .2695, S(a) * .2695, 0), (.008, .0125, .058), g, .003, 1, Euler((0, 0, a))))       # Raendelung
    for s in (-1, 1):
        for i in range(24): a = math.tau * (i + .5) / 24; ps.append(sphere("pe", (C(a) * .190, S(a) * .190, s * .031), (.0062, .0062, .0052), g, 10, 6))                  # Perlrand
    def platte(pts, d, bev=.007):                                                                      # gepraegte Form mit gerundeten Kanten, d = halbe Dicke
        n = len(pts); o = obj("pl", [(x, y, -d) for x, y in pts] + [(x, y, d) for x, y in pts], [list(range(n))[::-1], list(range(n, 2 * n))] + [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)], g)
        m = o.modifiers.new("b", "BEVEL"); m.width = bev; m.segments = 3; m.limit_method = "ANGLE"; m.angle_limit = .9; apply(o); return o
    def beid(p): return p + [(-x, y) for x, y in p[::-1]]
    dach = beid([(.020, .118), (.026, .104), (.050, .092), (.086, .066), (.108, .044), (.106, .030)][::-1]); boden = beid([(.050, -.092), (.082, -.104), (.090, -.118), (.084, -.132)][::-1])
    fl = [(.030 * S(t) * (1 - .30 * C(t)) * (1.0 if C(t) < 0 else (1 - C(t) ** 3)) + (.007 * C(t) if C(t) > 0 else 0), -.034 - .038 * (-C(t)) * (1 if C(t) < 0 else 1.35)) for t in [math.tau * i / 26 for i in range(26)]]
    ps += [platte(dach, .043), platte(boden, .043), platte(fl[::-1], .041, .006), M(torus("bu", (0, 0, 0), .025, .0085, g, 30, 10), T(0, .143, 0) @ Matrix.Diagonal((1, 1, 4.9, 1)))]
    for x in (-1, 1): ps.append(M(tube("st", [(x * (.052 + .040 * C(t)), -.032 + .070 * S(t), 0) for t in [(-1.42 + 2.84 * j / 16) for j in range(17)]], .0078, g, 10), Matrix.Diagonal((1, 1, 5.2, 1))))
    o = join(ps, "muenze_rot"); o.data.transform(Matrix.Rotation(PI / 2, 4, "X")); bake_ao(o, rays=40, dist=.10); export("muenze_rot", [o])
def flammenglas():
    """Extra-Leben im Laden: ein Einmachglas mit Buegelverschluss, darin brennt ein Flaemmchen auf einem Docht"""
    gl, em, br, st, wa, fl = mat("glas_einmach", (.8, .9, .95), 0, .05), mat("muenze_email", (.72, .02, .03), 0, .18), mat("n_brass", (.8, .52, .2), 1., .3), mat("n_steel", (.6, .6, .62), 1., .3), mat("n_cream", (.92, .84, .68), 0, .5), mat("n_glow", (1, .7, .3), 0, .4)
    glas = lathe("gl", [(0, .012), (.105, .012), (.122, .022), (.128, .045), (.128, .205), (.120, .232), (.098, .250), (.098, .268), (.104, .272), (.104, .282)], gl, 48)
    ps = [lathe("bo", [(0, 0), (.108, 0), (.118, .006), (.120, .016), (.110, .024), (0, .026)], br, 48),
          lathe("de", [(.108, .280), (.118, .284), (.120, .296), (.116, .308), (.090, .318), (.050, .326), (0, .328)], em, 48), torus("gu", (0, 0, .281), .106, .008, mat("n_boot", (.48, .10, .045), 0, .34), 48, 10),
          lathe("kn", [(0, .326), (.016, .326), (.012, .340), (.022, .352), (.020, .366), (0, .372)], br, 24), torus("dr", (0, 0, .258), .1015, .0042, st, 48, 8),
          lathe("wa", [(0, .024), (.056, .024), (.060, .032), (.058, .070), (.052, .082), (.030, .078), (0, .074)], wa, 36), tube("do", [(0, 0, .072), (.002, 0, .092), (.005, 0, .102)], .0042, mat("t_black", (.03, .03, .04), 0, .5), 8)]
    for s in (-1, 1): ps.append(tube("bu", [(s * .104, .012, .258), (s * .122, .030, .275), (s * .122, .030, .305), (s * .080, .020, .330), (0, .012, .338)], .0040, st, 8))
    ps += [tube("bv", [(-.020, .112, .262), (-.020, .132, .240), (0, .138, .222), (.020, .132, .240), (.020, .112, .262)], .0040, st, 8), sphere("pf", (.076, .010, .044), (.010, .010, .022), wa, 12, 8)]
    for i in range(6): a = math.tau * i / 6 + .3; ps.append(M(sphere("re", (0, 0, 0), .0075, st, 12, 8), T(C(a) * .1205, S(a) * .1205, .296)))
    fr = [(0, .094), (.012, .098), (.024, .112), (.029, .130), (.026, .150), (.017, .172), (.008, .192), (.0, .206)]; f = lathe("fl", fr, fl, 28)
    for v in f.data.vertices: v.co.x += .010 * math.sin((v.co.z - .094) * 34) * (v.co.z - .094) / .11
    k = join(ps, "koerper"); bake_ao(k, rays=32, dist=.15, ground=0.); bake_ao(f, rays=4, dist=.01); f.name = "flamme"; glas.name = "glas"; bake_ao(glas, rays=4, dist=.01); export("flammenglas", [k, f, glas])
for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
