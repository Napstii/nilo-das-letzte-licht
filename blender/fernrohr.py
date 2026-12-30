"""Miras altes Hafenfernrohr und der Tritt, auf dem Nilo steht.  blender -b --python fernrohr.py -- fernrohr tritt
Hoehe des Drehpunkts H, Neigung 17 Grad: Das Okular liegt bei (0, OKULAR_Y, OKULAR_Z), die Griffstange bei GRIFF. Darauf passen die
Bewegungen "durchs" in nilo.py und mira.py."""
import math, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cyber_common import *
from zirkus_neu import M, T, Rx, Ry
from lib import mat, lathe, tube, sphere, torus, box, join, bake_ao, wear, export, reset
from mathutils import Matrix, Vector, Euler
PI = math.pi
H = 1.98; NEIG = .30; G = 1.15
def fertig_(name, ps): o = join(ps, name); bake_ao(o, rays=28, dist=.4, ground=0.); wear(o); export(name, [o])
def fernrohr_hoch():
    """dasselbe Rohr mit weit ausgezogenen Beinen, fuer Mira"""
    global H, GRIFF; H += .25; GRIFF = (GRIFF[0], GRIFF[1] + .25); fernrohr("fernrohr_hoch")
def fernrohr(name="fernrohr"):
    br, ho, st, na, le = mat("n_brass", (.8, .52, .2), 1., .3), mat("p_wood", (.7, .46, .25), 0, .42), mat("t_black", (.03, .03, .04), 0, .5), mat("p_navy", (.04, .085, .19), 0, .36), mat("n_boot", (.48, .10, .045), 0, .34)
    K = T(0, 0, H) @ Rx(PI / 2 - NEIG) @ Matrix.Scale(G, 4)
    ps = [M(lathe("ro", [(.0, -.612), (.040, -.612), (.044, -.620), (.066, -.620), (.074, -.612), (.077, -.596), (.077, -.560), (.070, -.548), (.055, -.535), (.055, -.30), (.070, -.29), (.070, -.24), (.075, -.22), (.075, .10), (.092, .11), (.092, .17), (.096, .19), (.096, .72), (.115, .74), (.120, .80), (.120, .90), (.108, .90), (.104, .82), (0, .82)], br, 40), K),
          M(lathe("gu", [(.0, -.6135), (.041, -.6135)], st, 28), K), M(lathe("le", [(.0975, .22), (.100, .24), (.100, .66), (.0975, .68)], na, 40), K)]
    for z in (.245, .655): ps.append(M(torus("na", (0, 0, z), .1005, .0022, le, 40, 6), K))                              # Ledernaht am Bezug
    for i in range(18): a = math.tau * i / 18; ps.append(M(box("ri", (math.cos(a) * .0715, math.sin(a) * .0715, -.265), (.008, .008, .040), br, .002, 1, Euler((0, 0, a))), K))      # Raendelung am Schaerfering
    for a in (0, PI): ps.append(M(sphere("sc", (math.cos(a) * .078, math.sin(a) * .078, -.06), .011, st, 12, 8), K))
    # Gabel, Drehkopf, Klemmschraube
    ps += [lathe("ko", [(0, H - .42), (.10, H - .42), (.125, H - .385), (.115, H - .30), (.062, H - .245), (.050, H - .20), (0, H - .20)], br, 32), torus("kr", (0, 0, H - .345), .122, .008, st, 32, 8)]
    for s in (-1, 1): ps += [tube("ga", [(0, 0, H - .225), (s * .070, 0, H - .205), (s * .108, 0, H - .14), (s * .110, 0, H + .01)], [.024, .022, .017, .017], br, 14), M(lathe("bo", [(0, -.010), (.026, -.010), (.030, 0), (.030, .012), (.022, .020), (0, .020)], st, 20), T(s * .118, 0, H) @ Ry(s * PI / 2))]
    # Griffstange: Wer durchschaut, haelt sich mit beiden Haenden daran fest und dreht das Rohr
    gy, gz = GRIFF; ps += [tube("gs", [(.03, .05, H - .30), (.03, .26, H - .42), (.03, gy - .12, gz + .12), (.03, gy, gz)], [.017, .015, .015, .017], br, 14), tube("gq", [(-.17, gy, gz), (.03, gy, gz), (.23, gy, gz)], .014, br, 14), sphere("gm", (.03, gy, gz), .026, br, 18, 12)]
    for s in (-1, 1):
        x = .03 + s * .155; ps += [M(lathe("gh", [(0, -.052), (.017, -.052), (.023, -.042), (.021, -.015), (.024, .015), (.022, .040), (.016, .052), (0, .052)], ho, 22), T(x, gy, gz) @ Ry(PI / 2)), sphere("gk", (.03 + s * .212, gy, gz), .017, br, 14, 10)]
    for i in range(3):                                                                                              # Holzstativ mit ausziehbaren Beinen, Feststellern und Gummifuessen
        w = math.tau * i / 3 + PI / 2; e = Vector((math.cos(w) * .60, math.sin(w) * .60, .03)); o = Vector((math.cos(w) * .085, math.sin(w) * .085, H - .37)); q = lambda t: tuple(o.lerp(e, t)); quer = Vector((-math.sin(w), math.cos(w), 0)) * .032
        for s in (-1, 1): ps.append(tube("b1", [tuple(Vector(q(0)) + quer * s), tuple(Vector(q(.56)) + quer * s)], .0165, ho, 10))
        ps += [tube("b2", [q(.40), q(.97)], .021, ho, 12), tube("mu", [q(.965), q(.985)], .026, br, 12), sphere("fu", q(1.), .030, st, 12, 8), sphere("go", q(0.), .040, br, 14, 10)]
        d = (e - o).normalized()
        for t in (.42, .55): ps.append(box("sp", q(t), (.108, .050, .030), br, .008, 2, d.to_track_quat("Z", "X").to_euler() if False else Matrix((quer.normalized(), d.cross(quer.normalized()), d)).transposed().to_euler()))
        ps.append(tube("fl", [tuple(Vector(q(.55)) + Vector((math.cos(w), math.sin(w), .3)) * .02), tuple(Vector(q(.55)) + Vector((math.cos(w), math.sin(w), .3)) * .058)], [.010, .014], st, 10))
    kl = 1.02; ring = [(math.cos(math.tau * i / 3 + PI / 2) * .345, math.sin(math.tau * i / 3 + PI / 2) * .345, H - .37 - (H - .40) * .505) for i in range(3)]      # Kette zwischen den Beinen
    for i in range(3):
        a, b = Vector(ring[i]), Vector(ring[(i + 1) % 3]); ps.append(tube("ke", [tuple(a.lerp(b, t) - Vector((0, 0, .11 * math.sin(PI * t)))) for t in [k / 8 for k in range(9)]], .0055, br, 6))
    fertig_(name, ps)
OKULAR = (0., .612 * G * math.cos(NEIG), H - .612 * G * math.sin(NEIG)); GRIFF = (.70, 1.267)
TRITT = .80
def tritt():
    """Trittleiter mit zwei Stufen aus Holz, oben mit Gummimatte. Standflaeche oben bei TRITT, Mitte im Ursprung, Aufstieg von +Y"""
    ho, st, br, ro = mat("p_wood", (.7, .46, .25), 0, .42), mat("t_black", (.03, .03, .04), 0, .5), mat("n_brass", (.8, .52, .2), 1., .3), mat("n_boot", (.48, .10, .045), 0, .34); ps = []
    for s in (-1, 1):
        x = s * .245; ps += [tube("v", [(x, -.17, .015), (x, -.13, TRITT - .05)], .026, ho, 12), tube("h", [(x, .17, .015), (x, .13, TRITT - .05)], .026, ho, 12), tube("vo", [(x, .47, .015), (x, .44, .39)], .026, ho, 12), box("w1", (x, .285, .365), (.030, .36, .055), ho, .010), box("w2", (x, 0, TRITT - .075), (.032, .30, .060), ho, .010), tube("sr", [(x, .43, .05), (x, .165, .06)], .015, ho, 10)]
        for y, z in ((-.17, .015), (.17, .015), (.47, .015)): ps.append(sphere("fu", (x, y, z + .004), (.032, .032, .020), st, 12, 8))
        for y, z in ((.285 - .13, .365), (.285 + .13, .365), (-.10, TRITT - .075), (.10, TRITT - .075)): ps.append(M(lathe("sc", [(0, 0), (.012, 0), (.012, .003), (.007, .007), (0, .008)], br, 14), T(x + s * .015, y, z) @ Ry(s * PI / 2)))
    for y, z, t in ((0, TRITT, .36), (.31, .41, .26)):
        n = 4 if t > .3 else 3; b = t / n
        for i in range(n): ps.append(box("la", (0, y - t / 2 + b * (i + .5), z - .027), (.56, b - .008, .030), ho, .008))
        ps.append(box("ma", (0, y, z - .008), (.44, t - .07, .016), ro, .006))
        for i in range(7): ps.append(box("ri", (-.18 + .06 * i, y, z + .0015), (.022, t - .10, .006), st, .002, 1))
    ps.append(tube("qu", [(-.245, -.155, .32), (.245, -.155, .32)], .015, ho, 10))
    fertig_("tritt", ps)
def ankerleine():
    """Tau mit kleinem Klappanker: haelt das Ballonboot fest. Ursprung = Kante am Heck, haengt nach -Z, nach aussen ist +Y"""
    ho, st, hw = mat("p_wood", (.7, .46, .25), 0, .42), mat("n_steel", (.55, .54, .52), 1., .4), mat("n_cream", (.86, .78, .64), 0, .5); ps = []; bahn = [(0, -.10, .015), (0, -.02, .035), (0, .055, .02), (0, .075, -.10), (0, .07, -.7), (.02, .09, -1.35), (0, .08, -1.92)]
    for k in range(3): ps.append(tube("ta", [(x + .0085 * math.cos(i * 1.9 + k * math.tau / 3), y + .0085 * math.sin(i * 1.9 + k * math.tau / 3), z) for i, (x, y, z) in enumerate([tuple(Vector(bahn[j]).lerp(Vector(bahn[j + 1]), t / 7)) for j in range(6) for t in range(7)] + [bahn[-1]])], .0105, hw, 7))
    ps += [torus("oe", (0, .08, -1.965), .042, .010, st, 20, 8, Euler((0, PI / 2, 0))), tube("sch", [(0, .08, -2.0), (0, .08, -2.42)], .017, st, 10), tube("sto", [(-.13, .08, -2.06), (.13, .08, -2.06)], .013, st, 10), sphere("sk", (-.13, .08, -2.06), .020, st, 10, 8), sphere("sk", (.13, .08, -2.06), .020, st, 10, 8)]
    ps.append(tube("arm", [(0, .08 - .17, -2.27), (0, .08 - .12, -2.38), (0, .08, -2.435), (0, .08 + .12, -2.38), (0, .08 + .17, -2.27)], [.010, .017, .021, .017, .010], st, 10))
    for s in (-1, 1): ps.append(box("fl", (0, .08 + s * .155, -2.285), (.085, .016, .075), st, .006, 2, Euler((s * .75, 0, 0))))
    fertig_("ankerleine", ps)
if __name__ == "__main__":
    for g in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[g]()
