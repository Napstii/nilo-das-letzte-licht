"""Mira als Spielfigur: gedrechseltes Holz, Wollhaar, Brille. 2.4 m hoch (Nilo ist 1.35 m). Teilt Aussehen und Masse mit den Erinnerungsbildern."""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from acting import *
from memories import WOOD
S, C, PI = math.sin, math.cos, math.pi; K = 2.38
LIMB = {"s": (.142 * K, 0, .565 * K), "e": (.215 * K, .02 * K, .44 * K), "h": (.235 * K, -.055 * K, .315 * K), "pole": (.8, .55, -.35)}
def build():
    M = lambda n, c, **k: mat(n, c, k.get("m", 0), k.get("r", .5)); wd, navy, cr, br, red = M("p_wood", WOOD), M("p_navy", (.035, .075, .16)), M("n_cream", (.86, .78, .62)), M("n_brass", (.83, .53, .22), m=1, r=.3), M("t_red", (.55, .07, .04)); yarn, ink, gl = M("p_yarn", (.56, .55, .54), r=.95), M("n_eye", (.02, .015, .015), r=.1), M("n_white", (1, 1, 1))
    P = []
    def add(o, w): o.data.transform(Matrix.Scale(K, 4)); weight(o, w); P.append(o); return o
    add(lathe("body", [(0, .035), (.195, .035), (.205, .055), (.195, .09), (.165, .30), (.158, .36), (0, .36)], navy, 56), "hips"); add(torus("t1", (0, 0, .075), .200, .010, cr, 56, 8), "hips")
    up = lathe("up", [(.150, .33), (.158, .36), (.150, .42), (.140, .54), (.118, .62), (.07, .665), (0, .67)], navy, 56); add(up, "chest"); add(lathe("col", [(.06, .635), (.098, .640), (.105, .665), (.095, .69), (.05, .695)], cr, 40), "chest"); add(torus("belt", (0, 0, .352), .1595, .011, red, 56, 8), "hips")
    for z in (.41, .48, .55): add(sphere("bt", (0, -.150 + (z - .41) * .12, z), .0125, br, 14, 10), "chest")
    add(box("po", (.085, -.128, .445), (.055, .016, .055), navy, .006, 2, Euler((-.12, 0, .55))), "chest")            # Brusttasche mit Schraubenzieher
    add(tube("sd", [(.083, -.140, .46), (.085, -.132, .53)], .0085, red, 10), "chest")
    H = Vector((0, 0, .815))
    def hd(o, w="head"): o.data.transform(Matrix.Translation(H)); add(o, w)
    hd(sphere("hh", (0, 0, 0), (.150, .148, .156), wd, 48, 32)); hd(sphere("ns", (0, -.152, -.018), .021, red, 16, 12))
    for s, n in ((1, "eye.L"), (-1, "eye.R")):
        hd(sphere("ey", (s * .052, -.139, .014), (.0125, .007, .0165), ink, 14, 10), n); hd(sphere("eh", (s * .052 + .004, -.1455, .021), (.0032, .002, .004), gl, 8, 6), n); hd(torus("gl", (s * .053, -.153, .012), .036, .0036, br, 32, 8, Euler((PI / 2 + .05, 0, s * .28)))); hd(tube("gs", [(s * .086, -.143, .016), (s * .135, -.085, .020), (s * .152, -.02, .020)], .003, br, 6))
        hd(tube("bw", [(s * .024, -.147, .064), (s * .052, -.147, .073), (s * .080, -.134, .066)], [.004, .0075, .004], yarn, 8), "brow"); hd(sphere("ck", (s * .083, -.121, -.030), (.022, .006, .017), M("p_cheek", (.72, .30, .18)), 14, 10, Euler((0, 0, s * .6))))
    hd(tube("gb", [(-.020, -.160, .014), (0, -.163, .019), (.020, -.160, .014)], .003, br, 6)); hd(tube("mo", [(.032 * u, -.1385 + .008 * u * u, -.066 + .011 * u * u) for u in (-1, -.5, 0, .5, 1)], [.002, .0036, .0038, .0036, .002], red, 8), "mouth")
    for i in range(11):
        for s in (1, -1): f = i / 10; hd(tube("yr", [(s * .010, -.104 + i * .021, .126 + .034 * S(f * 2.7)), (s * .085, -.100 + i * .022, .114 + .016 * S(f * 3)), (s * .146, -.054 + i * .019, .045 - .004 * i), (s * (.152 - .0035 * i), -.012 + i * .015, -.035 - .006 * i)], [.015, .019, .019, .010], yarn, 8))
    bk = sphere("bk", (0, .026, .012), (.157, .142, .152), yarn, 40, 26)
    for v in bk.data.vertices: v.co *= 1 + .016 * S(math.atan2(v.co.x, v.co.z - .15) * 26)                      # gekaemmte Straehnen bis zum Dutt
    hd(bk)
    for i in range(19):                                                                                              # Straehnen vom Dutt rundherum bis in den Nacken
        w = math.radians(-108 + 12 * i); q = lambda e, k=1.015: (.157 * k * C(math.radians(e)) * S(w), .026 + .142 * k * C(math.radians(e)) * C(w), .012 + .152 * k * S(math.radians(e)))
        hd(tube("yb", [(S(w) * .030, .065 + C(w) * .030, .168), q(58), q(34, 1.03), q(8, 1.03), q(-16, 1.02), q(-36, .99)], [.012, .016, .0205, .0215, .018, .010], yarn, 8))
    for i in range(3): hd(torus("bn", (0, .065, .165 + .026 * i), .052 - .013 * i, .024, yarn, 26, 10))
    hd(tube("nd", [(-.10, .09, .15), (.10, .03, .235)], .0055, red, 8))
    B = {"root": ((0, 0, 0), (0, 0, .2), None), "hips": ((0, 0, .06 * K), (0, 0, .2 * K), "root"), "chest": ((0, 0, .35 * K), (0, 0, .6 * K), "hips"), "head": ((0, 0, .68 * K), (0, 0, .9 * K), "chest"), "eye.L": ((.052 * K, -.14 * K, .829 * K), (.052 * K, -.14 * K, .86 * K), "head"), "eye.R": ((-.052 * K, -.14 * K, .829 * K), (-.052 * K, -.14 * K, .86 * K), "head"), "brow": ((0, -.14 * K, .88 * K), (0, -.14 * K, .91 * K), "head"), "mouth": ((0, -.14 * K, .75 * K), (0, -.14 * K, .77 * K), "head")}
    for s, n in ((1, ".L"), (-1, ".R")):
        sh, el, ha = [Vector((s * q[0], q[1], q[2])) / K for q in (LIMB["s"], LIMB["e"], LIMB["h"])]; B.update({"arm" + n: (sh * K, el * K, "chest"), "fore" + n: (el * K, ha * K, "arm" + n), "hand" + n: (ha * K, (ha + (ha - el) * .5) * K, "fore" + n)})
        add(sphere("sj", sh, .043, navy, 18, 14), "arm" + n); add(sphere("nl", sh + Vector((s * .040, -.004, .002)), .013, br, 12, 8), "arm" + n); add(tube("ua", [sh, sh.lerp(el, .5), el], [.040, .041, .037], navy, 18), "arm" + n); add(sphere("ej", el, .0375, navy, 16, 12), "fore" + n); w = (ha - el).normalized()
        add(tube("fa", [el, el.lerp(ha, .6), ha], [.037, .038, .043], navy, 18), "fore" + n); add(torus("cf", ha, .040, .0085, cr, 24, 8, w.to_track_quat("Z", "Y").to_euler()), "fore" + n); add(sphere("hd", ha + w * .036, (.036, .036, .040), wd, 18, 14), "hand" + n); add(tube("th", [ha + w * .03 + Vector((-s * .012, -.018, 0)), ha + w * .038 + Vector((-s * .022, -.040, .002)), ha + w * .052 + Vector((-s * .022, -.048, 0))], [.014, .015, .009], wd, 10), "hand" + n)
    o = join(P, "Mira"); bake_ao(o, rays=28, dist=.7, ground=0.); wear(o); a = rig("MiraRig", B); bind(o, a); return a, o
def anims(a):
    N = {"@ik": (0, 0, 0), "@HL": {"l": (.20 * K, -.13 * K, .37 * K)}, "@HR": {"l": (-.20 * K, -.13 * K, .37 * K)}, "@hk": (1, 1, 0)}
    H = lambda L, R: {"@HL": {"l": tuple(x * K for x in L)}, "@HR": {"l": tuple(x * K for x in R)}}
    ey = lambda k: {"eye.L": {"s": (1, 1, k)}, "eye.R": {"s": (1, 1, k)}}; smile = {"mouth": {"s": (1.45, 1, 1.5)}}
    A = lambda n, d, ks, **k: act(a, n, d, ks, N, limb=LIMB, **k)
    # rudern: Bauch vor, ziehen, zurueck. Boot bewegt sich im Spiel dazu
    f = {"chest": (24, 0, 0), "head": (-16, 0, 0), **H((.17, -.27, .47), (-.17, -.27, .47))}; b = {"chest": (-10, 0, 0), "head": (6, 0, 0), **H((.16, -.15, .45), (-.16, -.15, .45))}
    A("row-loop", 2.4, [(0, f), (.9, b), (1.25, {**b, **H((.16, -.16, .52), (-.16, -.16, .52))}), (2.4, f)], hold=0)
    wv = lambda x, z: {"chest": (-4, 4, 6), "head": (-7, 7, 4), **H((.17, -.20, .44), (x, -.10, z)), "brow": {"l": (0, 0, .012)}, **smile}
    A("wave", 3.6, [(0, b), (.55, wv(-.20, .74))] + [(.55 + .27 * (i + 1), wv(-.15 if i % 2 else -.26, .735)) for i in range(8)] + [(3.1, wv(-.20, .70)), (3.6, {"chest": (4, 0, 0), "head": (2, 0, 0)})], blinks=(.3, 1.9), hold=.4)
    # aufschauen zum Licht: Rudern hoert auf, Kopf hebt sich, Hand ans Herz
    A("see", 5.0, [(0, b), (.9, {"chest": (6, 0, 0), "head": (8, 0, 0)}), (1.7, {"chest": (-3, 0, 0), "head": (-20, 0, 0), "brow": {"l": (0, 0, .022)}, **ey(1.15)}), (3.0, {"chest": (-3, 0, 0), "head": (-21, 4, 0), "brow": {"l": (0, 0, .022)}, **H((.05, -.20, .52), (-.18, -.15, .40)), **ey(1.1)}), (5.0, {"chest": (-3, 0, 0), "head": (-21, 4, 0), "brow": {"l": (0, 0, .015)}, **H((.05, -.20, .52), (-.18, -.15, .40)), **smile})], blinks=(1.3, 2.6, 4.2))
    # ans Fernrohr gebeugt: rechtes Auge am Glas, beide Haende an der Griffstange (Masse in fernrohr.py)
    dr = lambda h=0, z=0, k=.12, l=(.20, -.30, .40), r=(-.10, -.30, .40): {"chest": (20, 0, 0), "head": (-39 + h, 2 + z, 15), "eye.L": {"s": (1, 1, k)}, "eye.R": {"s": (1, 1, 1)}, "brow": {"l": (0, 0, .010)}, **H(l, r)}
    import nilo_warten as nw; HL, HR = Vector((.20, -.30, .40)), Vector((-.10, -.30, .40)); ziel = lambda e: (Vector((.185, .70, 1.517)) + e, Vector((-.125, .70, 1.517)) + e)
    for _ in range(30):
        q = {b: ({"r": v} if isinstance(v, tuple) else dict(v)) for b, v in dr().items() if b[0] != "@"}; nw.pose(a, nw.hands(q, tuple(HL * K), tuple(HR * K), 1, 1, LIMB)); b = a.pose.bones["head"]; e = b.matrix @ b.bone.matrix_local.inverted() @ Vector((-.124, -.392, 1.96)); L_, R_ = ziel(Vector((e.x, e.y - .672, 0)))
        HL += (L_ - nw.hand(a, ".L")) / K; HR += (R_ - nw.hand(a, ".R")) / K
    nw.messe("MIRA", a, (-.124, -.392, 1.96), (-.27, -.96, -.05)); h_ = {"l": tuple(HL), "r": tuple(HR)}; A("durchs", 5.0, [(0, dr(**h_)), (1.7, dr(-1, 1, .12, **h_)), (3.4, dr(.8, -1, .2, **h_)), (5.0, dr(**h_))], hold=0)
    low = {"hips": {"l": (0, 0, -.30), "r": (6, 0, 0)}, "chest": (20, 0, 0), "head": (12, 0, 0)}                     # beugt sich zu Nilo herunter
    # begruessen: schaut herunter, legt den Kopf schief, ueberlegt, lacht
    A("meet", 7.0, [(0, {"head": (18, 0, 0), "chest": (6, 0, 0)}), (1.2, {"head": (24, 0, 0), "chest": (10, 0, 0)}), (2.2, {**low, "head": (14, 9, 0), "brow": {"l": (0, 0, -.012)}}), (4.0, {**low, "head": (14, 11, 4), "brow": {"l": (0, 0, -.014)}}), (4.5, {**low, "head": (10, -3, 0), "brow": {"l": (0, 0, .024)}, **smile, **ey(1.1)}, e_over), (7.0, {**low, "head": (13, -5, 0), "brow": {"l": (0, 0, .014)}, **smile})], blinks=(.8, 2.9, 3.5, 5.6))
    A("bend-loop", 4.0, [(0, {**low, **smile}), (2, {**low, "head": (14, 4, 0), **smile}), (4, {**low, **smile})], blinks=(1.4, 3.2), hold=0)
    # aufziehen: gleiche Zeiten wie Nilos "wound": 7 Umdrehungen ab 1.3 s, je .62 s
    y = -.225; g = lambda z, x=0.: {**low, **H((.09, -.17, .33), (-.02 + x, y, z)), **smile}; ks = [(0, {**low, **smile}), (1.0, g(.36)), (1.3, g(.36))]; t = 1.3
    for n in range(7): ks += [(t + .24, {**g(.33 if n % 2 else .385, .025 * (-1) ** n), "chest": (22, 0, 3 * (-1) ** n)}, e_out), (t + .52, g(.36))]; t += .62
    A("wind", 7.6, ks + [(6.3, {**low, **smile, **H((.09, -.17, .33), (-.05, -.24, .46))}), (6.7, {**low, **smile, **H((.09, -.17, .33), (-.05, -.24, .43))}), (7.6, {**low, **smile, "head": (14, 6, 0), **H((.09, -.17, .33), (-.05, -.24, .44))})], blinks=(.7, 3.1, 5.9), hold=.5)
    A("idle-loop", 5., [(0, {}), (2.5, {"chest": (2.5, 1.5, 0), "head": (2, -2, 3)}), (5, {})], blinks=(1.2, 3.8), hold=0); set_pose(a, {})
if __name__ == "__main__":
    reset(); a, o = build(); anims(a); export("mira", [a, o], True)
